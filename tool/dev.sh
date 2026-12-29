#!/usr/bin/env bash
# Starts everything for local development: the media server, a test camera, the
# web app and Serverpod with its database.
# Extra arguments go to serverpod start.
set -euo pipefail
cd "$(dirname "$0")/.."

passwords=fuglekasse_server/config/passwords.yaml
if [ ! -f "$passwords" ]; then
  echo "Creating $passwords with random passwords for this machine."
  secret() { openssl rand -hex 32; }
  (
    umask 077
    for mode in development test; do
      echo "$mode:"
      echo "  adminEmail: 'admin@fuglekasse.local'"
      for name in adminPassword cameraPasswordKey mediaMtxPassword \
        database serviceSecret emailSecretHashPepper \
        jwtHmacSha512PrivateKey jwtRefreshTokenHashPepper; do
        echo "  $name: '$(secret)'"
      done
    done > "$passwords"
  )
fi

dart pub get
docker compose -f deploy/compose.yaml up -d --remove-orphans
tool/build_web.sh

echo "Web app: http://localhost:8082"
echo "Admin page: http://localhost:8082/admin"
echo "The login is adminEmail and adminPassword in $passwords"
cd fuglekasse_server
exec serverpod start --no-docker --no-flutter "$@"
