#!/bin/sh
# Starts the gateway in Docker. PROXIES has the addresses of the reverse proxies, with commas
# between them. Only those may connect, and they are trusted to say who the visitor
# is.
set -eu

# Connections from this machine itself come from Docker's own address.
this_machine=$(ip route | awk '/^default/ { print $3 }')

ALLOWED=
for proxy in $(echo "$PROXIES" | tr ',' ' '); do
  if [ "$proxy" = 127.0.0.1 ]; then proxy=$this_machine; fi
  ALLOWED="$ALLOWED $proxy"
done
export ALLOWED="${ALLOWED# }"
export BIND=:8080 WEB=server:8082 API=server:8080 VIDEO=mediamtx:8888
exec haproxy -W -db -f /gateway.cfg
