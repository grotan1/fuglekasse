#!/bin/sh
# Starts the gateway. PROXIES has the addresses of the reverse proxies, with commas
# between them. Only those may connect, and they are trusted to say who the visitor
# is.
set -eu

# Connections from this machine itself come from Docker's own address.
this_machine=$(ip route | awk '/^default/ { print $3 }')

: >/tmp/trusted.conf
: >/tmp/allowed.conf
for proxy in $(echo "$PROXIES" | tr ',' ' '); do
  if [ "$proxy" = 127.0.0.1 ]; then proxy=$this_machine; fi
  echo "set_real_ip_from $proxy;" >>/tmp/trusted.conf
  echo "$proxy 1;" >>/tmp/allowed.conf
done
exec nginx -g 'daemon off;'
