#!/usr/bin/env bash
# Writes what has changed in the Debian packages from one image to another, and
# which known weaknesses that fixes. Writes nothing if the packages are the same.
#
#   tool/release_notes.sh ghcr.io/grotan1/fuglekasse:0.9.1 ghcr.io/grotan1/fuglekasse:latest
set -euo pipefail

work=$(mktemp -d)
trap 'rm -r "$work"' EXIT
for image in old new; do
  docker run --rm --entrypoint cat "$1" /var/lib/dpkg/status >"$work/$image.status"
  shift
done

# In a container, since the tools for this come with Debian. Its messages go to
# the log of the build.
docker run --rm -i -v "$work:/work:ro" debian:trixie-slim bash -s <<'EOS'
set -euo pipefail
{
  apt-get update
  apt-get install -y --no-install-recommends ca-certificates debsecan dpkg-dev
} >&2
cd "$(mktemp -d)"

for image in old new; do
  # Our own ffmpeg has the source of the version in Debian.
  mkdir "$image"
  sed '/^Version: /s/+fuglekasse$//' "/work/$image.status" >"$image/status"
  dpkg-query --admindir="$image" -Wf '${source:Package} ${source:Version} ${Package}\n' |
    sort -u >"$image.all"
  # Source package and version, since one source often makes several packages.
  cut -d ' ' -f 1,2 "$image.all" | sort -u >"$image.packages"
  debsecan --suite trixie --status "$image/status" >"$image.debsecan"
  # Source package and weakness.
  awk 'NR == FNR { source[$3] = $1; next } { print source[$2], $1 }' \
    "$image.all" "$image.debsecan" | sort -u >"$image.weak"
done
cmp -s old.packages new.packages && exit

comm -23 old.weak new.weak >fixed
join old.packages new.packages | awk '$2 != $3' >updated
join -v 1 old.packages new.packages >removed
join -v 2 old.packages new.packages >added

if [[ -s updated ]]; then
  echo '## Updates from Debian'
  echo
  echo '| Package | Before | Now | Weaknesses fixed |'
  echo '|---|---|---|---|'
  while read -r package before now; do
    fixes=$(awk -v package="$package" '$1 == package {
      printf "%s[%s](https://security-tracker.debian.org/tracker/%s)", comma, $2, $2
      comma = ", "
    }' fixed)
    echo "| [$package](https://tracker.debian.org/pkg/$package) | $before | $now | $fixes |"
  done <updated
  echo
fi
if [[ -s added ]]; then
  echo "New packages: $(cut -d ' ' -f 1 added | paste -sd , | sed 's/,/, /g')."
  echo
fi
if [[ -s removed ]]; then
  echo "$(wc -l <removed) packages are no longer included. They had" \
    "$(join removed fixed | cut -d ' ' -f 3 | sort -u | wc -l) known weaknesses."
  echo
fi

if [[ -s updated ]]; then
  echo '<details><summary>What Debian writes about the updates</summary>'
  echo
  written=0
  while read -r package before now; do
    binary=$(awk -v package="$package" '$1 == package { print $3; exit }' new.all)
    # GitHub has a limit for how long the notes can be.
    if ((written < 60000)) && apt-get changelog "$binary" >changelog 2>/dev/null &&
      sed -i '/^Get:1 /d' changelog &&
      dpkg-parsechangelog -l changelog --since "$before" -S Changes >changes 2>/dev/null; then
      text=$(sed -n '2,60 { s/^\.$//; p }' changes)
      (($(wc -l <changes) <= 60)) || text+=$'\n …'
      written=$((written + ${#text}))
      printf '**%s**\n\n~~~~text\n%s\n~~~~\n\n' "$package" "$text"
    fi
  done <updated
  echo '</details>'
fi
EOS
