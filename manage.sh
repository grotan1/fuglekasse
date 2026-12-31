#!/usr/bin/env bash
# Runs Fuglekasse in Docker. See README.md.
set -euo pipefail
cd "$(dirname "$0")"

settings=deploy/.env

usage() {
  cat <<'EOF'
Usage: ./manage.sh COMMAND

  start             Start, or start again with changed settings
  stop              Stop. Nothing is deleted
  restart           Stop and start
  status            Show what is running
  logs [NAME]       Follow the log of gateway, server, mediamtx
                    or postgres
  update [VERSION]  Get the newest version, or change to another one,
                    such as dev, sha-2d1cbd6 or latest
  backup [FOLDER]   Save the database and the settings, but not the pictures
  restore FOLDER    Replace the database with one from a backup
EOF
}

fail() {
  echo "$*" >&2
  exit 1
}

compose() {
  docker compose -f deploy/compose.container.yaml "$@"
}

# The value of a setting in the given file.
setting() {
  sed -n "s/^$1=//p" "$2" | tail -n 1 | tr -d "'\""
}

start() {
  if ! compose up -d --wait --wait-timeout 180; then
    echo
    compose logs --tail 20 server
    fail "Fuglekasse did not start. The last lines from the server are above."
  fi
  echo "Fuglekasse is running: https://$(setting WEB_HOST "$settings")"
}

update() {
  local version=${1:-}
  if [[ -n $version ]]; then
    [[ $version =~ ^[A-Za-z0-9_][A-Za-z0-9_.-]*$ ]] || fail "Not a version: $version"
    # Not saved until it is known to exist.
    VERSION=$version compose pull
    sed -i '/^VERSION=/d' "$settings"
    echo "VERSION=$version" >>"$settings"
  else
    compose pull
  fi
  start
}

backup() {
  local folder
  folder=${1:-backups}/$(date +%Y-%m-%d-%H%M%S)
  # The settings have passwords in them.
  umask 077
  mkdir -p "$folder"
  if ! compose exec -T postgres pg_dump -U fuglekasse --no-owner fuglekasse >"$folder/database.sql"; then
    rm -r "$folder"
    fail "No backup was made. Is Fuglekasse running?"
  fi
  cp "$settings" "$folder/env"
  echo "Saved the database and the settings in $folder"
  echo "The pictures are not included. Copy this folder too: $(setting PICTURE_FOLDER "$settings")"
}

restore() {
  local folder=${1:-} answer
  [[ -n $folder ]] || fail "Say which backup, for example: ./manage.sh restore backups/2026-12-31-120000"
  [[ -s $folder/database.sql && -s $folder/env ]] || fail "There is no backup in $folder"
  if [[ $(setting CAMERA_PASSWORD_KEY "$folder/env") != "$(setting CAMERA_PASSWORD_KEY "$settings")" ]]; then
    fail "The backup has another CAMERA_PASSWORD_KEY than $settings, so the camera passwords
in it could not be read. Copy that line from $folder/env first."
  fi
  echo "This replaces all boxes, cameras and settings with those from $folder."
  read -r -p "Type yes to go on: " answer || true
  [[ $answer == yes ]] || fail "Nothing was changed."

  local sql=(compose exec -T postgres psql -q -U fuglekasse -v ON_ERROR_STOP=1)
  compose up -d --wait postgres
  # Read into a new database first, so that a damaged backup changes nothing.
  "${sql[@]}" -d postgres -c 'DROP DATABASE IF EXISTS restored' -c 'CREATE DATABASE restored'
  if ! "${sql[@]}" -d restored --single-transaction <"$folder/database.sql" >/dev/null; then
    "${sql[@]}" -d postgres -c 'DROP DATABASE restored'
    fail "The backup could not be read. Nothing was changed."
  fi
  compose stop server
  "${sql[@]}" -d postgres --single-transaction \
    -c 'ALTER DATABASE fuglekasse RENAME TO replaced' \
    -c 'ALTER DATABASE restored RENAME TO fuglekasse'
  "${sql[@]}" -d postgres -c 'DROP DATABASE replaced'
  start
}

command=${1:-help}
shift || true
case $command in
  help | -h | --help)
    usage
    exit
    ;;
  start | stop | restart | status | logs | update | backup | restore) ;;
  *)
    usage >&2
    exit 1
    ;;
esac

[[ -f $settings ]] || fail "Fuglekasse is not installed here. Run ./install.sh first."

case $command in
  stop) compose stop ;;
  restart)
    compose stop
    start
    ;;
  status) compose ps --all ;;
  logs) compose logs --follow --tail 100 "$@" ;;
  *) "$command" "$@" ;;
esac
