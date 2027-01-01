#!/usr/bin/env bash
# Installs Fuglekasse in Docker. See README.md. It can be run again: settings
# that exist are kept.
set -euo pipefail
cd "$(dirname "$0")"

settings=deploy/.env

fail() {
  echo "$*" >&2
  exit 1
}

# ask NAME QUESTION DEFAULT PATTERN HELP puts the answer in the variable NAME.
ask() {
  local answer
  while true; do
    read -r -p "$2${3:+ [$3]}: " answer || fail "Stopped. Nothing was installed."
    answer=${answer:-$3}
    [[ $answer =~ $4 ]] && break
    echo "  $5"
  done
  printf -v "$1" '%s' "$answer"
}

random() {
  od -An -N "$1" -tx1 /dev/urandom | tr -d ' \n'
}

# The value of a saved setting.
setting() {
  sed -n "s/^$1=//p" "$settings" | tail -n 1 | tr -d "'\""
}

compose() {
  docker compose -f deploy/compose.container.yaml "$@"
}

make_settings() {
  local web proxies port listen folder email
  local ip='([0-9]{1,3}\.){3}[0-9]{1,3}(/[0-9]{1,2})?'
  local host='^([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z0-9-]+$'
  local host_help='Write only the name in small letters, such as fuglekasse.example.com'

  echo "Five questions. Press Enter to use the answer in brackets."
  echo
  ask web "Address that visitors open, without https:// (such as fuglekasse.example.com)" "" "$host" "$host_help"
  echo
  echo "Where does your own reverse proxy run? Only that one is let in."
  echo "  On this machine:     press Enter"
  echo "  On another machine:  write its IP address, such as 192.168.1.11"
  echo "  On several machines: write the IP address of each, such as 192.168.1.11,192.168.1.12"
  echo "                       If they share an extra address, for example with keepalived,"
  echo "                       leave that one out. They connect from their own addresses."
  ask proxies "IP address of your reverse proxy" 127.0.0.1 "^$ip( *, *$ip)*\$" \
    "Write an IP address, or several with commas between them, such as 192.168.1.11,192.168.1.12"
  ask port "Free port on this machine, which your reverse proxy sends visitors to" 8080 '^[1-9][0-9]{1,4}$' "Write a number, such as 8080"
  proxies=${proxies// /}
  # Only open to the network when a proxy is there.
  listen=0.0.0.0:$port
  [[ $proxies == 127.0.0.1 ]] && listen=127.0.0.1:$port
  echo
  ask folder "Folder on this machine for the pictures" /srv/fuglekasse "^/[^'\"\$\\:]+$" "Write the whole path, starting with /"
  ask email "Your email, to sign in to the admin page with" "" "^[^[:space:]@'\"\$\\]+@[^[:space:]@'\"\$\\]+$" "That is not an email address"

  # Only the owner may read it, since it has all the passwords.
  (
    umask 077
    cat >"$settings.new" <<EOF
WEB_HOST=$web
PROXIES=$proxies
LISTEN=$listen
PICTURE_FOLDER='$folder'
ADMIN_EMAIL='$email'
ADMIN_PASSWORD=$(random 12)
DATABASE_PASSWORD=$(random 32)
SERVICE_SECRET=$(random 32)
CAMERA_PASSWORD_KEY=$(random 32)
MEDIAMTX_PASSWORD=$(random 32)
EMAIL_PEPPER=$(random 32)
JWT_KEY=$(random 32)
JWT_PEPPER=$(random 32)
EOF
  )
  mv "$settings.new" "$settings"
  echo
  echo "Saved the settings and new passwords in $settings"
}

make_folder() {
  [[ -d $1 ]] && return
  # The server runs as user 1000.
  if [[ $(id -u) == 1000 ]] && mkdir -p "$1" 2>/dev/null; then return; fi
  echo "Making the folder $1"
  if [[ $(id -u) == 0 ]]; then
    install -d -o 1000 -g 1000 "$1"
  else
    sudo install -d -o 1000 -g 1000 "$1"
  fi
}

[[ $(uname -m) == x86_64 ]] || fail "Fuglekasse needs an amd64 (x86_64) processor. This one is $(uname -m)."
command -v docker >/dev/null || fail "Docker is missing. See https://docs.docker.com/engine/install/"
docker compose version >/dev/null 2>&1 || fail "Docker Compose is missing. See https://docs.docker.com/compose/install/"
docker info >/dev/null 2>&1 || fail "Docker does not answer. Is it running, and may you use it? Try again with sudo."

if [[ -f $settings ]]; then
  echo "Using the settings that are already in $settings"
elif docker volume inspect "${COMPOSE_PROJECT_NAME:-fuglekasse-server}_database" >/dev/null 2>&1; then
  fail "There is a database from before, but $settings with its password is missing.
Copy the settings back from a backup: cp backups/DATE/env $settings"
else
  make_settings
fi

# Settings from an older version do not have this one.
[[ -n $(setting SERVER_DATABASE_PASSWORD) ]] || echo "SERVER_DATABASE_PASSWORD=$(random 32)" >>"$settings"

folder=$(setting PICTURE_FOLDER)
make_folder "$folder"
compose pull

if ! compose run --rm --no-deps -T --entrypoint test server -w /bilder </dev/null; then
  fail "The server runs as user 1000, which cannot write in $folder. Give it access with
  sudo chown 1000:1000 '$folder'
and run ./install.sh again."
fi

./manage.sh start

cat <<EOF

What is left:
  1. Make your reverse proxy send https://$(setting WEB_HOST) to
     port $(setting LISTEN | cut -d: -f2) on this machine. See step 5 in README.md.
  2. Open the web page, choose Manage at the bottom, and sign in.
     The email and password are ADMIN_EMAIL and ADMIN_PASSWORD in $settings
EOF
