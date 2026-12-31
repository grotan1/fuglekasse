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

compose() {
  docker compose -f deploy/compose.container.yaml "$@"
}

make_settings() {
  local web api video folder email
  local host='^([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z0-9-]+$'
  local host_help='Write only the name in small letters, such as fuglekasse.example.com'

  echo "Three addresses are needed. Press Enter to use the one in brackets."
  ask web "Web page" "" "$host" "$host_help"
  ask api "API" "api.$web" "$host" "$host_help"
  ask video "Video" "video.$web" "$host" "$host_help"
  echo
  ask folder "Folder for the pictures" /srv/fuglekasse "^/[^'\"\$\\:]+$" "Write the whole path, starting with /"
  ask email "Your email, to sign in with" "" "^[^[:space:]@'\"\$\\]+@[^[:space:]@'\"\$\\]+$" "That is not an email address"

  # Only the owner may read it, since it has all the passwords.
  (
    umask 077
    cat >"$settings.new" <<EOF
WEB_HOST=$web
API_HOST=$api
VIDEO_HOST=$video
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

folder=$(sed -n 's/^PICTURE_FOLDER=//p' "$settings" | tail -n 1 | tr -d "'\"")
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
  1. Send the three addresses to this machine with HTTPS. See step 5 in README.md.
  2. Open the web page, choose Administrer at the bottom, and sign in.
     The email and password are ADMIN_EMAIL and ADMIN_PASSWORD in $settings
EOF
