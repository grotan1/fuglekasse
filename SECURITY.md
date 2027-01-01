# Security

## Versions that get fixes

Only the newest version gets fixes, so update with `./manage.sh update`.

## Report a problem

Please do not write about a security hole in a public issue. Choose
[Report a vulnerability](https://github.com/grotan1/fuglekasse/security/advisories/new)
instead, which only the maintainer can read. Tell which version you use, what you did
and what happened. Leave out your own passwords and addresses.

## Known limits

- Someone with several addresses can keep the admin from signing in for a while, by
  trying wrong passwords. One address alone cannot.
- The image has packages from Debian with known weaknesses that Debian has not fixed yet.
  It is built again every week, to get the fixes when they come.
- There is one admin, and no second step when signing in. Use a long password.

## Security scan

Claude Code, an AI tool that also helps write Fuglekasse, scanned it for version 0.18.0 on
1 January 2027. It found two problems, which are fixed in that version. It was not an
independent audit.
