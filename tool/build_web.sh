#!/usr/bin/env bash
# Builds the Jaspr app and puts it where Serverpod serves it from.
# Extra arguments go to jaspr build, for example --dart-define=API_URL=...
set -euo pipefail
cd "$(dirname "$0")/.."

(cd fuglekasse_web && jaspr build "$@")
rm -rf fuglekasse_server/web/app
mkdir -p fuglekasse_server/web
cp -r fuglekasse_web/build/jaspr fuglekasse_server/web/app
