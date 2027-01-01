#!/usr/bin/env bash
# Installs Fuglekasse without Docker. See README.md.
#
# On a Proxmox host, this makes an LXC container and installs Fuglekasse in it. In a
# Debian 13 container that exists, it only installs. It can be run again there:
# settings that exist are kept.
#
# manage.sh also reads this file, for what it has to do in another way without Docker.
set -euo pipefail

image=ghcr.io/grotan1/fuglekasse
home=/opt/fuglekasse
services=(fuglekasse-mediamtx fuglekasse-server fuglekasse-gateway)

fail() {
  echo "$*" >&2
  exit 1
}

# ---- Used by manage.sh. It runs in $home, and has "settings" and "setting". ----

sql() {
  runuser -u postgres -- psql -q -v ON_ERROR_STOP=1 -d "$@"
}

dump_database() {
  runuser -u postgres -- pg_dump --no-owner fuglekasse
}

start_database() {
  systemctl start postgresql
  local tries=0
  until runuser -u postgres -- pg_isready -q; do
    ((++tries < 30)) || fail "The database does not start. See: journalctl -u 'postgresql@*'"
    sleep 1
  done
  if [[ -z $(sql postgres -Atc "SELECT 1 FROM pg_database WHERE datname = 'fuglekasse'") ]]; then
    sql postgres -c "CREATE DATABASE fuglekasse"
  fi
}

# write_variables FILE NAME=VALUE... makes a file that systemd reads. Some of them have
# passwords, so only root may read it.
write_variables() {
  local file=$1 variable value
  shift
  (
    umask 077
    for variable in "$@"; do
      # shellcheck disable=SC2001 # Clearer than the same in bash.
      value=$(sed 's/[\\"`$]/\\&/g' <<<"${variable#*=}")
      echo "${variable%%=*}=\"$value\""
    done >"$file.new"
  )
  mv "$file.new" "$file"
}

# The same as compose.container.yaml does in Docker. Everything but the gateway only
# answers this machine.
# shellcheck disable=SC2154 # manage.sh has "settings".
write_services() {
  local web
  web=$(setting WEB_HOST "$settings")
  write_variables deploy/server.env \
    ONLY_THIS_MACHINE=true \
    SERVERPOD_HTTP_ADAPTER=io \
    SERVERPOD_RUN_MODE=production \
    SERVERPOD_APPLY_MIGRATIONS=true \
    SERVERPOD_API_SERVER_PORT=8090 \
    SERVERPOD_INSIGHTS_SERVER_PORT=8091 \
    SERVERPOD_WEB_SERVER_PORT=8092 \
    SERVERPOD_WEB_SERVER_PUBLIC_HOST="$web" \
    SERVERPOD_API_SERVER_PUBLIC_HOST="$web" \
    SERVERPOD_ALLOWED_ORIGINS="https://$web" \
    API_BASE_URL="https://$web/api/" \
    VIDEO_BASE_URL="https://$web/video" \
    PICTURE_DIR="$(setting PICTURE_FOLDER "$settings")" \
    SERVERPOD_DATABASE_HOST=127.0.0.1 \
    SERVERPOD_DATABASE_USER=server \
    SERVERPOD_DATABASE_PASSWORD="$(setting SERVER_DATABASE_PASSWORD "$settings")" \
    SERVERPOD_SERVICE_SECRET="$(setting SERVICE_SECRET "$settings")" \
    SERVERPOD_PASSWORD_adminEmail="$(setting ADMIN_EMAIL "$settings")" \
    SERVERPOD_PASSWORD_adminPassword="$(setting ADMIN_PASSWORD "$settings")" \
    SERVERPOD_PASSWORD_cameraPasswordKey="$(setting CAMERA_PASSWORD_KEY "$settings")" \
    SERVERPOD_PASSWORD_mediaMtxPassword="$(setting MEDIAMTX_PASSWORD "$settings")" \
    SERVERPOD_PASSWORD_emailSecretHashPepper="$(setting EMAIL_PEPPER "$settings")" \
    SERVERPOD_PASSWORD_jwtHmacSha512PrivateKey="$(setting JWT_KEY "$settings")" \
    SERVERPOD_PASSWORD_jwtRefreshTokenHashPepper="$(setting JWT_PEPPER "$settings")"
  write_variables deploy/mediamtx.env \
    MTX_HLSALLOWORIGINS="https://$web" \
    MTX_AUTHHTTPADDRESS=http://127.0.0.1:8092/internal/mediamtx/auth
  write_variables deploy/gateway.env \
    BIND="$(setting LISTEN "$settings")" \
    WEB=127.0.0.1:8092 API=127.0.0.1:8090 VIDEO=127.0.0.1:8888 \
    ALLOWED="$(setting PROXIES "$settings" | tr , ' ')"
  install -m 644 current/app/lxc/deploy/lxc/*.{service,timer} /etc/systemd/system/
  systemctl daemon-reload
}

# Installs from before these were settings have updates from Debian, and no others.
choose_updates() {
  local debian=1
  [[ $(setting UPDATE_DEBIAN "$settings") != no ]] || debian=0
  printf "APT::Periodic::%s \"$debian\";\n" Update-Package-Lists Unattended-Upgrade >/etc/apt/apt.conf.d/20auto-upgrades
  if [[ $(setting UPDATE_FUGLEKASSE "$settings") == yes ]]; then
    systemctl enable --quiet --now fuglekasse-update.timer
  else
    systemctl disable --quiet --now fuglekasse-update.timer
  fi
}

start_all() {
  write_services
  choose_updates
  systemctl enable --quiet "${services[@]}"
  systemctl restart "${services[@]}" || return
  local tries=0
  until curl -fsS -m 5 -o /dev/null http://127.0.0.1:8092/config.js 2>/dev/null; do
    ((++tries < 90)) || return
    sleep 2
  done
  systemctl is-active --quiet "${services[@]}"
}

# They do not start with the container either, until they are started again. An
# automatic update would start them.
stop_all() {
  systemctl disable --quiet --now fuglekasse-update.timer "${services[@]}"
}

stop_server() {
  systemctl stop fuglekasse-server
}

last_lines() {
  journalctl -u fuglekasse-server -n 20 -o cat --no-pager
}

status() {
  # The automatic update only runs at night, and is shown if it runs now or has failed.
  systemctl list-units --all --no-pager --no-legend --plain 'fuglekasse-*' 'postgresql@*' |
    grep -v '^fuglekasse-update\.service .* inactive '
}

logs() {
  local units=() name
  for name in "${@:-fuglekasse}"; do
    case $name in
      gateway | server | mediamtx | update) units+=(-u "fuglekasse-$name") ;;
      postgres) units+=(-u 'postgresql@*') ;;
      *) units+=(-u 'fuglekasse-*') ;;
    esac
  done
  journalctl -f -n 100 -o cat --no-hostname "${units[@]}"
}

# unpack IMAGE FOLDER PATH... gets these paths out of a container image. The image is
# checked against its own checksums on the way.
unpack() {
  local from=$1 to=$2 work layer path
  shift 2
  work=$(mktemp -d -p versions .get-XXXXXX)
  if ! skopeo copy --quiet --dest-decompress "docker://$from" "dir:$work"; then
    rm -r "$work"
    fail "Could not get $from"
  fi
  for layer in $(skopeo inspect --format '{{range .Layers}}{{println .}}{{end}}' "dir:$work"); do
    layer=$work/${layer#sha256:}
    tar -tf "$layer" >"$work/list"
    for path in "$@"; do
      # Most layers have none of them.
      if grep -qE "^$path(/|\$)" "$work/list"; then tar -xf "$layer" -C "$to" --no-same-owner "$path"; fi
    done
  done
  rm -r "$work"
}

# It can come from a session on the host, and skopeo warns if the folder is not here.
unset XDG_RUNTIME_DIR

# The checksum of a version, which says whether it is the one that is used.
find_version() {
  skopeo inspect --format '{{.Digest}}' "docker://$image:$1"
}

# Gets the same image as Docker does, and takes out what is needed here.
get_version() {
  local digest name mediamtx old folder
  echo "Getting version $1"
  mkdir -p versions
  digest=$(find_version "$1") ||
    fail "Could not find version $1. Nothing was changed."
  name=versions/${digest:7:12}
  if [[ ! -d $name ]]; then
    rm -rf versions/.new versions/.get-*
    mkdir versions/.new
    unpack "$image@$digest" versions/.new app usr/bin/ffmpeg usr/share/doc/ffmpeg
    if [[ ! -x versions/.new/app/lxc/manage.sh || ! -x versions/.new/usr/bin/ffmpeg ]]; then
      rm -r versions/.new
      fail "Version $1 cannot be used without Docker. Nothing was changed."
    fi
    # The one that this version is tested with. skopeo takes either a tag or a checksum.
    mediamtx=$(sed -n 's/^ *image: \(.*mediamtx\):.*\(@sha256:[0-9a-f]*\)$/\1\2/p' \
      versions/.new/app/lxc/deploy/compose.container.yaml)
    unpack "docker.io/$mediamtx" versions/.new mediamtx
    [[ -x versions/.new/mediamtx ]] || fail "Could not get the video server. Nothing was changed."
    mv versions/.new "$name"
  fi
  old=$(readlink current || true)
  ln -sfn "$name" current
  # The one before is kept, since this script can be from it.
  for folder in versions/*; do
    [[ $folder == "$name" || $folder == "$old" ]] || rm -r "$folder"
  done
}

# Runs every night, if that is chosen. Nothing is stopped when there is no new version.
auto_update() {
  local version digest name old backups folder
  version=$(setting VERSION "$settings")
  version=${version:-latest}
  digest=$(find_version "$version") || fail "Could not look for a new version."
  name=versions/${digest:7:12}
  old=$(readlink current)
  if [[ $name == "$old" ]]; then
    echo "There is nothing newer than what is used ($version)."
    return
  fi
  if [[ -f deploy/refused && $(<deploy/refused) == "$name" ]]; then
    echo "The newest version did not start last time, so it is not tried again. Waiting for the next."
    return
  fi

  ./manage.sh backup backups/automatic
  backups=(backups/automatic/*)
  # The newest seven are kept.
  for folder in "${backups[@]}"; do
    ((${#backups[@]} > 7)) || break
    rm -r "$folder"
    backups=("${backups[@]:1}")
  done
  ! ./manage.sh update "$version" || return 0

  [[ $(readlink current) != "$old" ]] || fail "The new version could not be fetched. Nothing was changed."
  echo "The new version does not work. Going back to the one before, and to the backup."
  echo "$name" >deploy/refused
  ln -sfn "$old" current
  ./manage.sh restore "${backups[-1]}" <<<yes || fail "The version before did not start either."
  fail "The new version did not start, so the one before is used. The reason is further up."
}

# The rest is for installing.
[[ ${BASH_SOURCE[0]} == "$0" ]] || return 0

# ask NAME QUESTION DEFAULT PATTERN HELP puts the answer in the variable NAME, unless
# it has a value already.
ask() {
  local answer=${!1:-}
  until [[ -n $answer && $answer =~ $4 ]]; do
    [[ -z $answer ]] || echo "  $5"
    read -r -p "$2${3:+ [$3]}: " answer || fail "Stopped."
    answer=${answer:-$3}
    [[ -n $answer ]] || echo "  $5"
  done
  printf -v "$1" '%s' "$answer"
}

random() {
  od -An -N "$1" -tx1 /dev/urandom | tr -d ' \n'
}

ip='([0-9]{1,3}\.){3}[0-9]{1,3}'

ask_about_fuglekasse() {
  ask WEB_HOST "Address that visitors open, without https:// (such as fuglekasse.example.com)" "" \
    '^([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z0-9-]+$' \
    "Write only the name in small letters, such as fuglekasse.example.com"
  # Answered already when the Proxmox host runs this script in the container.
  [[ -n ${PROXIES:-} ]] || cat <<'END'

Where does your reverse proxy run? Fuglekasse only answers that one, and refuses all others.
  On one machine:       write its IP address, such as 192.168.1.11
  On two or more (HA):  write the IP address of each, such as 192.168.1.11,192.168.1.12
                        If they share an extra address, for example with keepalived, leave
                        that one out. They connect from their own addresses.
END
  ask PROXIES "IP address of your reverse proxy" "" \
    "^$ip(/[0-9]{1,2})?( *, *$ip(/[0-9]{1,2})?)*\$" \
    "Write an IP address, such as 192.168.1.11, or several: 192.168.1.11,192.168.1.12"
  PROXIES=${PROXIES// /}
  [[ -n ${ADMIN_EMAIL:-} ]] || echo
  ask ADMIN_EMAIL "Your email, to sign in to the admin page with" "" \
    "^[^[:space:]@'\"\$\\]+@[^[:space:]@'\"\$\\]+$" "That is not an email address"
  [[ -n ${UPDATE_DEBIAN:-} && -n ${UPDATE_FUGLEKASSE:-} ]] || cat <<'END'

The container can look for updates every day, and install them by itself:
  Debian:      security updates and other fixes for the system and the database
  Fuglekasse:  new versions, at night. The video is gone for a few seconds. It makes a
               backup first, and goes back if the new version does not start
END
  ask UPDATE_DEBIAN "Update Debian automatically, yes or no" yes '^(yes|no)$' "Write yes or no"
  ask UPDATE_FUGLEKASSE "Update Fuglekasse automatically, yes or no" yes '^(yes|no)$' "Write yes or no"
}

# ---- On a Proxmox host ----

# ask_about_login puts a name in the variable user, or -, and a password in password.
ask_about_login() {
  local again
  cat <<'END'

You can make a user that logs in to the container, in the Console of the Proxmox web
page or with SSH. It can do everything there with sudo. Without one, you can still go
into the container from the shell of this host.
END
  while true; do
    user=
    ask user "User name, or - for none" - '^(-|[a-z][a-z0-9_-]{0,30})$' "Use small letters and numbers, and start with a letter"
    # These are in the container already, or will be.
    case $user in
      fuglekasse | postgres | haproxy | postfix | sshd | sudo) ;;
      *) (($(id -u "$user" 2>/dev/null || echo 1000) < 1000)) || break ;;
    esac
    echo "  The system uses that name itself. Choose another"
  done
  [[ $user != - ]] || return 0
  while true; do
    # It is not shown, and not trimmed.
    IFS= read -r -s -p "Password, at least 8 characters (is not shown): " password || fail "Stopped."
    echo
    if ((${#password} < 8)); then
      echo "  That is too short"
      continue
    fi
    IFS= read -r -s -p "The same password again: " again || fail "Stopped."
    echo
    [[ $password != "$again" ]] || break
    echo "  They are not the same. Try again"
  done
}

make_login() {
  # User 1000 is the one that owns the pictures. sudo itself is installed later.
  pct exec "$id" -- useradd --uid 1001 --user-group --create-home --shell /bin/bash --groups sudo "$user" &&
    # Not as an argument, since others on the machine can see those.
    printf '%s:%s\n' "$user" "$password" | pct exec "$id" -- chpasswd
}

# ask_which NAME QUESTION DEFAULT LIST shows a list, where each line is a name and what
# there is to say about it, and asks for one of the names.
ask_which() {
  local names name about first=$3
  names=$(cut -d ' ' -f 1 <<<"$4")
  grep -qxF -- "$first" <<<"$names" || first=${names%%$'\n'*}
  while read -r name about; do printf '  %-16s %s\n' "$name" "$about"; done <<<"$4"
  ask "$1" "$2" "$first" "^(${names//$'\n'/|})\$" "Choose one of: ${names//$'\n'/ }"
}

# The bridges of this host, with their addresses and network cards.
list_bridges() {
  local name port address cards
  {
    for name in /sys/class/net/*/bridge; do
      [[ ! -d $name ]] || basename "$(dirname "$name")"
    done
    # Open vSwitch has its own.
    ovs-vsctl list-br 2>/dev/null || true
    # Proxmox makes fwbr for its firewall, one for each machine.
  } | { grep -v '^fwbr' || true; } | sort -Vu | while read -r name; do
    address=$(ip -4 -o addr show dev "$name" | awk '{ print $4; exit }')
    cards=
    for port in "/sys/class/net/$name/brif"/*; do
      port=${port##*/}
      case $port in
        # These go to containers and virtual machines.
        '*' | veth* | tap* | fwpr*) ;;
        *) cards+=" $port" ;;
      esac
    done
    echo "$name ${address:-no address on this host}${cards:+, network card$cards}"
  done
}

make_container() {
  local id storage storages disk bridge bridges address router='' pictures templates template cores options=() user password
  [[ -f $0 ]] || fail "Save this script to a file first, and run that. See README.md."
  echo "This makes an LXC container with Fuglekasse. Press Enter to use the answer in brackets."
  echo
  ask id "Number of the container" "$(pvesh get /cluster/nextid)" '^[1-9][0-9]{2,8}$' "Write a number from 100"
  if pct config "$id" >/dev/null 2>&1 || qm config "$id" >/dev/null 2>&1; then fail "$id is in use already."; fi
  storages=$(pvesm status --content rootdir --enabled 1 |
    awk 'NR > 1 && $3 == "active" { printf "%s %s, %d GB free\n", $1, $2, $6 / 1048576 }')
  [[ -n $storages ]] || fail "No storage in Proxmox is set up for containers."
  echo
  echo "These storages can have the disk of the container:"
  ask_which storage "Storage for its disk" local-lvm "$storages"
  ask disk "Size of its disk in GB" 20 '^[1-9][0-9]{1,4}$' "Write a number, at least 10"
  ask pictures "Folder on this host for the pictures, or - to keep them on that disk" - \
    "^(-|/[^'\"\$\\:,]+)\$" "Write the whole path, starting with /, or -"
  bridges=$(list_bridges)
  [[ -n $bridges ]] || fail "This host has no network bridge. Make one in Proxmox first."
  echo
  echo "These are the network bridges. Choose one that can reach the cameras and your reverse proxy:"
  ask_which bridge "Network bridge" vmbr0 "$bridges"
  echo
  cat <<'END'
The new container needs an IP address of its own on your network. This is not the address
of your reverse proxy, which comes later. It must stay the same, so choose one of these:
  Choose it yourself:       write a free address and the size of the network, such as
                            192.168.1.50/24 (most home networks have /24)
  Let your router choose:   write dhcp, and reserve the address in the router afterwards
END
  ask address "IP address of the new container" "" "^(dhcp|$ip/[0-9]{1,2})\$" "Write dhcp, or an address such as 192.168.1.50/24"
  if [[ $address != dhcp ]]; then
    ask router "IP address of your router" "" "^$ip\$" "Write an IP address, such as 192.168.1.1"
  fi
  echo
  ask_about_fuglekasse
  ask_about_login
  echo

  templates=$(pvesm status --content vztmpl --enabled 1 | awk 'NR > 1 && $3 == "active" { print $1; exit }')
  [[ -n $templates ]] || fail "No storage in Proxmox is set up for container templates."
  pveam update >/dev/null || echo "Could not update the list of templates. Going on with the old one."
  template=$(pveam available --section system | awk '$2 ~ /^debian-13-standard_.*amd64/ { print $2 }' | sort -V | tail -n 1)
  [[ -n $template ]] || fail "Proxmox has no template for Debian 13."
  pveam list "$templates" | grep -qF "$template" || pveam download "$templates" "$template"

  if [[ $pictures != - ]]; then
    # User 1000 in the container is 101000 on the host.
    [[ -d $pictures ]] || install -d -o 101000 -g 101000 "$pictures"
    options+=(--mp0 "$pictures,mp=/srv/fuglekasse")
  fi
  # Proxmox gives the container the host's own name server. One that runs on the host
  # itself cannot be reached from there.
  if [[ -n $router ]] && grep -qE '^nameserver +(127\.|::1)' /etc/resolv.conf; then
    options+=(--nameserver "$router")
  fi
  cores=$(nproc)
  echo "Making container $id"
  # nesting lets the services inside be shut off from each other. The memory is a limit,
  # and is not taken from the host before it is used.
  pct create "$id" "$templates:vztmpl/$template" \
    --hostname fuglekasse --unprivileged 1 --features nesting=1 --onboot 1 --timezone host \
    --cores $((cores < 4 ? cores : 4)) --memory 4096 --swap 512 --rootfs "$storage:$disk" \
    --net0 "name=eth0,bridge=$bridge,ip=$address${router:+,gw=$router}" "${options[@]}"
  pct start "$id"
  pct push "$id" "$0" /root/lxc.sh --perms 755
  [[ $user == - ]] || make_login || fail "Could not make the user $user. Start over by removing the container first:
  pct destroy $id --force"
  # The answers are saved in there at once, so that it can go on if something stops it.
  pct exec "$id" -- env WEB_HOST="$WEB_HOST" PROXIES="$PROXIES" ADMIN_EMAIL="$ADMIN_EMAIL" \
    UPDATE_DEBIAN="$UPDATE_DEBIAN" UPDATE_FUGLEKASSE="$UPDATE_FUGLEKASSE" VERSION="${VERSION:-}" bash /root/lxc.sh ||
    fail "
It stopped. Fix what is wrong, and go on with
  pct exec $id -- bash /root/lxc.sh
or start over by removing the container first:
  pct destroy $id --force"
  cat <<END

From this host, use it with
  pct exec $id -- $home/manage.sh status
or go into the container with: pct enter $id

END
  if [[ $user == - ]]; then
    cat <<'END'
The container has no root password, so the Console in the Proxmox web page does not let
you in. If you want to use that, run passwd in the container first.
END
  else
    cat <<END
In the Console of the Proxmox web page, or with SSH, log in as $user with the password
you chose, and use
  sudo $home/manage.sh status
END
  fi
}

# ---- In the container ----

make_settings() {
  local name
  ask_about_fuglekasse
  (
    # Only root may read it, since it has all the passwords.
    umask 077
    {
      echo "WEB_HOST=$WEB_HOST"
      echo "PROXIES=$PROXIES"
      echo "LISTEN=0.0.0.0:8080"
      echo "PICTURE_FOLDER='/srv/fuglekasse'"
      echo "ADMIN_EMAIL='$ADMIN_EMAIL'"
      echo "ADMIN_PASSWORD=$(random 12)"
      for name in DATABASE_PASSWORD SERVER_DATABASE_PASSWORD SERVICE_SECRET CAMERA_PASSWORD_KEY \
        MEDIAMTX_PASSWORD EMAIL_PEPPER JWT_KEY JWT_PEPPER; do
        echo "$name=$(random 32)"
      done
      echo "UPDATE_DEBIAN=$UPDATE_DEBIAN"
      echo "UPDATE_FUGLEKASSE=$UPDATE_FUGLEKASSE"
      echo "VERSION=${VERSION:-latest}"
    } >deploy/.env.new
  )
  mv deploy/.env.new deploy/.env
}

setting() {
  sed -n "s/^$1=//p" deploy/.env | tail -n 1 | tr -d "'\""
}

install_here() {
  local tries=0 folder packages
  # shellcheck disable=SC1091
  [[ $(. /etc/os-release && echo "$ID $VERSION_ID") == "debian 13" ]] || fail "This needs Debian 13."
  [[ -d /run/systemd/system ]] || fail "This needs a container with systemd."
  mkdir -p "$home/deploy"
  cd "$home"
  if [[ -f deploy/.env ]]; then
    echo "Using the settings that are already in $home/deploy/.env"
  else
    make_settings
  fi

  until getent hosts deb.debian.org >/dev/null; do
    ((++tries < 30)) || fail "The container cannot reach the internet. Check its network."
    sleep 1
  done
  echo "Installing the packages from Debian"
  # The database gets its alphabet from here when it is made.
  export LANG=C.UTF-8 LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get upgrade -y -qq >/dev/null
  # PostgreSQL asks this package about itself before it is installed, so it comes first.
  apt-get install -y -qq --no-install-recommends postgresql-common >/dev/null
  packages=(ca-certificates curl haproxy postgresql skopeo unattended-upgrades)
  # Only if there is somebody who may use it.
  [[ -z $(getent group sudo | cut -d : -f 4) ]] || packages+=(sudo)
  apt-get install -y -qq --no-install-recommends "${packages[@]}" >/dev/null
  # Ours is another service.
  systemctl disable --quiet --now haproxy
  mkdir -p /etc/systemd/journald.conf.d
  printf '[Journal]\nSystemMaxUse=200M\n' >/etc/systemd/journald.conf.d/fuglekasse.conf
  systemctl restart systemd-journald

  # Debian leaves these out for root, and some of them for everyone. What somebody has in
  # their own .bashrc still counts.
  if ! grep -q '^# From Fuglekasse' /etc/bash.bashrc; then
    cat >>/etc/bash.bashrc <<'END'

# From Fuglekasse: colors that tell folders, programs and links apart, and short names.
eval "$(dircolors -b)"
alias ls='ls --color=auto' grep='grep --color=auto' diff='diff --color=auto'
alias ll='ls -alF' la='ls -A' l='ls -CF'
END
  fi

  # The same number as in Docker, if it is free, so that a folder fits both.
  id fuglekasse >/dev/null 2>&1 ||
    useradd --uid 1000 --user-group --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin fuglekasse 2>/dev/null ||
    useradd --system --user-group --home-dir /nonexistent --shell /usr/sbin/nologin fuglekasse
  folder=$(setting PICTURE_FOLDER)
  [[ -d $folder ]] || install -d -o fuglekasse -g fuglekasse "$folder"
  runuser -u fuglekasse -- test -w "$folder" ||
    fail "The server cannot write in $folder. If it is a folder on the Proxmox host, run this on the host:
  chown 101000:101000 FOLDER"

  get_version "$(setting VERSION)"
  ln -sfn current/app/lxc/manage.sh manage.sh
  ln -sfn current/app/lxc/lxc.sh lxc.sh
  ./manage.sh start
  cat <<END

What is left:
  1. Make your reverse proxy send https://$(setting WEB_HOST) to
     http://$(hostname -I | cut -d ' ' -f 1):$(setting LISTEN | sed 's/.*://'). See "Set up HTTPS" in README.md.
  2. Open the web page, choose Manage at the bottom, and sign in with
       $(setting ADMIN_EMAIL)
       $(setting ADMIN_PASSWORD)
     They are also in $home/deploy/.env. If you change the password on the admin
     page, under Settings, that one counts.
END
}

[[ $(id -u) == 0 ]] || fail "Run this as root."
[[ $(uname -m) == x86_64 ]] || fail "Fuglekasse needs an amd64 (x86_64) processor. This one is $(uname -m)."
if command -v pct >/dev/null; then
  make_container
else
  install_here
fi
