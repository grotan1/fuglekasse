#!/usr/bin/env bash
# Runs Fuglekasse, in Docker or in an LXC container. See README.md.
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

# What is different without Docker is replaced further down, by lxc.sh.

# sql DATABASE ... runs psql as the user that can do everything.
sql() {
  compose exec -T postgres psql -q -U fuglekasse -v ON_ERROR_STOP=1 -d "$@"
}

dump_database() {
  compose exec -T postgres pg_dump -U fuglekasse --no-owner fuglekasse
}

start_database() {
  compose up -d --wait postgres
}

# Starts the rest, and waits until it is ready.
start_all() {
  compose up -d --wait --wait-timeout 180
}

stop_all() {
  compose stop
}

stop_server() {
  compose stop server
}

last_lines() {
  compose logs --tail 20 server
}

# Gets a version, without using it yet.
get_version() {
  VERSION=$1 compose pull
}

status() {
  compose ps --all
}

logs() {
  compose logs --follow --tail 100 "$@"
}

# The value of a setting in the given file.
setting() {
  sed -n "s/^$1=//p" "$2" | tail -n 1 | tr -d "'\""
}

random() {
  od -An -N "$1" -tx1 /dev/urandom | tr -d ' \n'
}

# The server signs in to the database as the user "server", which only owns the
# tables of Fuglekasse. The user "fuglekasse" can do everything, and is only used
# in this script.
prepare_database() {
  start_database
  {
    echo "\\set password '$(setting SERVER_DATABASE_PASSWORD "$settings")'"
    cat <<'EOF'
SELECT 'CREATE ROLE server' WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'server') \gexec
ALTER ROLE server LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE PASSWORD :'password';
ALTER DATABASE fuglekasse OWNER TO server;
ALTER SCHEMA public OWNER TO server;
-- Tables come first, since they bring their own sequences along.
SELECT format('ALTER TABLE %s OWNER TO server', c.oid::regclass)
  FROM pg_class c
  WHERE c.relnamespace = 'public'::regnamespace AND c.relkind IN ('r', 'p', 'v', 'S')
    AND c.relowner <> 'server'::regrole
  ORDER BY c.relkind = 'S' \gexec
SELECT format('ALTER ROUTINE %s OWNER TO server', p.oid::regprocedure)
  FROM pg_proc p
  WHERE p.pronamespace = 'public'::regnamespace AND p.proowner <> 'server'::regrole
    AND NOT EXISTS (SELECT FROM pg_depend d WHERE d.objid = p.oid AND d.deptype = 'e') \gexec
EOF
  } | sql fuglekasse --single-transaction ||
    fail "The database could not be made ready."
}

start() {
  prepare_database
  if ! start_all; then
    echo
    last_lines
    fail "Fuglekasse did not start. The last lines from the server are above."
  fi
  echo "Fuglekasse is running: https://$(setting WEB_HOST "$settings")"
}

update() {
  local version=${1:-$(setting VERSION "$settings")}
  version=${version:-latest}
  [[ $version =~ ^[A-Za-z0-9_][A-Za-z0-9_.-]*$ ]] || fail "Not a version: $version"
  # Not saved until it is known to exist.
  get_version "$version"
  sed -i '/^VERSION=/d' "$settings"
  echo "VERSION=$version" >>"$settings"
  # Without Docker, this script can be a new one now.
  exec ./manage.sh start
}

backup() {
  local folder
  folder=${1:-backups}/$(date +%Y-%m-%d-%H%M%S)
  # The settings have passwords in them.
  umask 077
  mkdir -p "$folder"
  if ! dump_database >"$folder/database.sql"; then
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

  start_database
  # Read into a new database first, so that a damaged backup changes nothing.
  sql postgres -c 'DROP DATABASE IF EXISTS restored' -c 'CREATE DATABASE restored'
  if ! sql restored --single-transaction <"$folder/database.sql" >/dev/null; then
    sql postgres -c 'DROP DATABASE restored'
    fail "The backup could not be read. Nothing was changed."
  fi
  stop_server
  sql postgres --single-transaction \
    -c 'ALTER DATABASE fuglekasse RENAME TO replaced' \
    -c 'ALTER DATABASE restored RENAME TO fuglekasse'
  sql postgres -c 'DROP DATABASE replaced'
  start
}

# An LXC container has the version that is used here.
if [[ -L current ]]; then
  # shellcheck source=lxc.sh
  source ./lxc.sh
fi

command=${1:-help}
shift || true
case $command in
  help | -h | --help)
    usage
    exit
    ;;
  start | stop | restart | status | logs | update | backup | restore) ;;
  # Only for the timer in an LXC container.
  auto-update) [[ -L current ]] || fail "This is not for Docker." ;;
  *)
    usage >&2
    exit 1
    ;;
esac

[[ ! -L current || $(id -u) == 0 ]] || fail "Only root can do that here. Use: sudo $PWD/manage.sh $command"
[[ -f $settings ]] || fail "Fuglekasse is not installed here. Run ./install.sh first."
# Settings from an older version do not have this one.
[[ -n $(setting SERVER_DATABASE_PASSWORD "$settings") ]] ||
  echo "SERVER_DATABASE_PASSWORD=$(random 32)" >>"$settings"

case $command in
  stop) stop_all ;;
  restart)
    stop_all
    start
    ;;
  auto-update) auto_update ;;
  *) "$command" "$@" ;;
esac
