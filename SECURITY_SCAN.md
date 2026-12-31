# Security scan

Scanned 2026-12-31, version `fc09b7e`. Written for whoever runs or develops
Fuglekasse.

**Summary:** nothing was found that lets a stranger sign in, see a hidden box,
read files or get at the cameras. The weak side was availability: one machine could
keep everyone else out, and anyone who knew the admin's email could lock the admin
out. Everything that was found is fixed, apart from two:

- Number 5: far fewer now, but some packages still have known weaknesses that Debian
  has not fixed.
- Number 2: several addresses together can still lock the admin out for a while.

The fixes were tested with the same attacks.

The numbered texts below describe how it was before each fix. Findings 7, 8 and 11 to 17
were fixed in version 0.9.1, and most of 5 in 0.9.2.

## Findings

| # | Severity | Finding | Status |
|---|---|---|---|
| 1 | High | One machine can use up all connections | Fixed |
| 2 | Medium | Anyone who knows the admin's email can lock the admin out | Fixed for one attacker |
| 3 | Medium | No security headers on the web page | Fixed |
| 4 | Medium | Three ports without encryption are open on all networks | Fixed |
| 5 | Medium | The server image has packages with known weaknesses and no fix yet | Mostly fixed |
| 6 | Low | The internal sign-in check for MediaMTX is on the public port | Fixed |
| 7 | Low | The response time shows whether an email has an account | Fixed |
| 8 | Low | The containers have more rights than they need | Fixed |
| 9 | Low | Logs can fill the disk, and do not show who failed to sign in | Fixed |
| 10 | Low | Other websites can show the live video | Fixed |
| 11 | Low | A stolen access token works for up to 10 minutes after signing out | Fixed |
| 12 | Low | Camera passwords are visible in the process list | Fixed |
| 13 | Low | The database user is a superuser | Fixed |
| 14 | Low | Build steps and images are pinned by name, not by content | Fixed |
| 15 | Low | The development server listens on all networks | Fixed |
| 16 | Info | A zero character in the text gives error 500 | Fixed |
| 17 | Info | A hidden box can show its status for a moment | Fixed |
| 18 | High | About ten sign-ins at once block the database | Fixed |

### 1. One machine can use up all connections (high)

The server container may have 1024 files and connections open at once, and there
is no limit per visitor. With 1000 live status connections from one address, the
server logged `ProcessFdQuotaExceeded` and stopped accepting new ones. With 1100
unfinished requests, the web page did not answer for at least 6 seconds. Those
are cleaned up after a while, but live connections stay as long as the client
wants. The server also needs open files to take pictures.

The same lack of limits lets one person show any number of viewers on a box.

**Fixed:** the gateway allows 50 live connections and 300 requests at a time from one
address, and 300 API requests in 10 seconds. Unfinished requests stop there, and
are dropped after 10 seconds. The containers may have 65536 files open. With 1250 live connections, another visitor got
an answer in 12 ms, and with 1100 unfinished requests in 8 ms. An attack from very
many addresses can still fill the server or the internet line.

### 2. Anyone who knows the admin's email can lock the admin out (medium)

After 5 wrong passwords in 5 minutes, sign-in is refused for that email from
everywhere, also with the right password. Tested. Someone can keep that up. The
limit does stop password guessing, and an admin who is already signed in is not
affected.

**Fixed:** the gateway allows 20 attempts from one address in 5 minutes, and the limit
per email is raised to 50. The limit counts every way to write the sign-in address.
Versions `48e2581` and `7fa2e7c` had a gateway with nginx that missed two of them, so
do not use those. After 30 wrong attempts from one address, the admin
could still sign in from another. Someone with several addresses can still do it. Use
a long password, such as the one from `install.sh`.

### 3. No security headers on the web page (medium)

`Content-Security-Policy`, `X-Content-Type-Options`, `Referrer-Policy` and
protection against being shown inside another page are missing. No way to inject
scripts was found: the web app has no raw HTML, and the page shows names as text.
But if one is ever found, nothing else stops it, and the access token of the
admin is in the browser's `localStorage`, where scripts can read it.

**Fixed:** the gateway sends the headers. Scripts, video and requests are only allowed
from the site's own address, and no other page can show it in a frame.

### 4. Three ports without encryption are open on all networks (medium)

`compose.container.yaml` publishes 8080, 8082 and 8888 on every network card.
Anyone on the same network can go around the HTTPS proxy, and a password sent
there can be read on the way. Docker also opens ports past firewalls such as
`ufw`.

**Fixed:** only the gateway has a published port. It answers only the reverse proxies
in `PROXIES`, and listens on `127.0.0.1` when the proxy is on the same machine. There
is still no encryption between a proxy on another machine and the gateway.

### 5. Packages with known weaknesses in the server image (medium)

| Image | Critical | High | Fix available |
|---|---|---|---|
| Fuglekasse server (Debian 13) | 3 | 42 | None yet |
| `postgres:17-alpine` | 1 | 32 | Yes, but not yet in the official image |
| `bluenviron/mediamtx:1.23.0` | 0 | 0 | |
| `haproxy:3.4-alpine` (new) | 0 | 1 | Yes, but not yet in the official image |

The numbers for the server are different weaknesses, not packages. The critical
ones are in `libmbedcrypto16` (CVE-2026-115490, CVE-2026-116375) and `libxml2`
(CVE-2026-6653), which come with `ffmpeg`. Fuglekasse only uses `ffmpeg` for RTSP
and JPEG from cameras the admin has added, so they are hard to reach. A camera
that has been taken over is the most likely way in. In the database image, most
are in `gosu`, a small program that only runs at start.

`latest` is built again every week, so it gets fixes from Debian when they exist. Run
`./manage.sh update` now and then to get them, also for the other containers.

**Mostly fixed:** Fuglekasse builds its own `ffmpeg` from Debian's source, with only
what it needs. That removed about 200 packages, and `libmbedcrypto16` and `libxml2`
with them:

| Server image | Before | Now |
|---|---|---|
| Critical | 3 | 0 |
| High | 42 | 17 |
| All known weaknesses | 452 | 229 |
| Packages | 287 | 81 |
| Size | 781 MB | 163 MB |

The 17 are in basic parts of Debian, such as `util-linux`, `perl-base` and
`libsqlite3-0`, and Debian has no fix yet. Of the 229, 83 are listed for `ffmpeg`,
because scanners only look at its version. 66 of those are in files that are not built.
Most of the rest need formats or settings that Fuglekasse does not use, but at least one
applies: a camera that has been taken over can keep one CPU core busy by sending
`ffmpeg` in circles (CVE-2026-107696).

The [release page](https://github.com/grotan1/fuglekasse/releases) shows which weaknesses
each weekly build fixes. It does not warn about new ones, so scan the image now and then.

### 6. The internal check for MediaMTX is on the public port (low)

`/internal/mediamtx/auth` answers on port 8082, together with the web page. The
code says it must not be reachable from the internet. It gives away nothing but
yes or no, and the password it checks has 256 random bits, but strangers should
not be able to try.

**Fixed:** the gateway answers 404 to everything under `/internal/`.

### 7. The response time shows whether an email has an account (low)

A wrong password took about 35 ms for the admin's email and 9 ms for unknown
ones. That helps someone find the email for finding 2. It is in Serverpod's own
code.

**Fixed:** a refused sign-in now always takes about 0.4 seconds. The gateway also only
allows 20 attempts from one address in 5 minutes.

### 8. The containers have more rights than they need (low)

The server runs as user 1000 and cannot change its own program. But MediaMTX runs
as root, no container drops Linux capabilities or sets `no-new-privileges`, and
none has a memory limit. All three share one network, so MediaMTX can reach the
database, though not without the password.

**Fixed:** no container runs as root or has Linux capabilities, all have
`no-new-privileges` and a memory limit, and all but the database have a read-only file
system. Only the server reaches the database. With more than about ten cameras, set
`SERVER_MEMORY` in `deploy/.env` to more than `4g`.

### 9. Logs (low)

Docker keeps logs without a size limit. The tests alone made about 1 MB in a few
minutes, and anyone can cause log lines. Failed sign-ins are logged without the
address they came from, so an attack is hard to trace or block.

**Fixed:** each container keeps at most 30 MB of logs. The gateway logs failed requests
with the visitor's address, so a tool such as fail2ban can use them. Requests that
work are not logged.

### 10. Other websites can show the live video (low)

MediaMTX accepts requests from any website. Someone can put the video of a public
box on their own page and use your bandwidth. Hidden boxes are not affected.

**Fixed:** MediaMTX only accepts the site's own address, and a header stops browsers
from showing video and pictures on other pages.

### 11. Access token after signing out (low)

The access token lasts 10 minutes and still works after signing out. The refresh
token is revoked at once, and an old one cannot be used again. This is normal for
this kind of token. Changing the admin password does not end it any sooner.

**Fixed:** the server now checks with each call that the sign-in still exists. A token
stopped working as soon as its user signed out, and other devices stayed signed in.

### 12. Camera passwords in the process list (low)

`ffmpeg` gets the camera address with the password as an argument. Other users on
the same machine can see it with `ps`, and so can anyone who may use Docker there.

**Fixed:** `ffmpeg` reads the address from a pipe. It still shows a password for
MediaMTX, but that is made for one camera only, and cannot be used for anything else.

### 13. The database user is a superuser (low)

The server signs in as the user that owns the whole database server. No way to
inject SQL was found, but if there were one, it could do more than read the
tables of Fuglekasse.

**Fixed:** the server signs in as `server`, which only owns the tables of Fuglekasse.
`manage.sh` makes this user, also in databases from before.

### 14. Pinned by name (low)

The GitHub Actions (`actions/checkout@v7` and others) and the base images are
pinned by tag. If someone takes over one of them, the next build uses the changed
version. The workflow may write to the package registry.

**Fixed:** the actions are pinned to a commit, and MediaMTX to its content. The official
images of Debian, Dart, PostgreSQL and HAProxy are still used by tag on purpose, so
that updates bring their security fixes. Pinned actions must be updated by hand.

### 15. The development server (low)

`serverpod start` listens on all networks on ports 8080, 8081 and 8082, without
encryption. This is only about the development machine.

**Fixed:** it only answers the machine it runs on.

### 16. A zero character gives error 500 (info)

`getBySlug` with `\u0000` in the text gives "Internal Server Error". The database
refuses the text. No details are shown, and nothing is damaged.

**Fixed:** such a box does not exist, and such an email cannot sign in.

### 17. A hidden box can show its status for a moment (info)

If a visitor opens a box in the same milliseconds as it is hidden, the visitor
may keep a status connection to it, with camera names and movement, but no video
or pictures. Found by reading `StreamEndpoint.watchStatus`, not reproduced.

**Fixed:** the status ends at once if the box was hidden while it was being opened.

### 18. About ten sign-ins at once block the database (high)

Found while the fixes were tested. Each sign-in uses two database connections. When
about ten came at the same time, they took all the connections and waited for each
other for 15 seconds. Everything that needed the database waited too, and some
sign-ins got error 500. No password was needed.

**Fixed:** the server handles one sign-in at a time. 60 at once from 60 addresses all
got a normal answer within 0.3 seconds, and another visitor waited 29 ms.

## What held up

| Area | Tested |
|---|---|
| Admin page | Six admin methods refused strangers with 401, and so was a forged token without a signature. Automatic tests cover every method, also for ordinary users |
| Accounts | Nobody can register. Serverpod's ready-made sign-up methods are not reachable |
| Hidden boxes | Name, stream and pictures all give nothing to strangers |
| Pictures | Random addresses, and access is checked for each picture |
| Files | `../` in several forms gave no files, neither from the web page nor `/pictures` |
| Camera address | Only RTSP. `file:`, `http:`, `concat:` and attempts to add options to `ffmpeg` are refused |
| ONVIF | Answers from the camera cannot send the login to another machine |
| Input | Wrong types, broken JSON and SQL in the text did nothing. Requests over 512 kB are refused |
| Other websites | Refused for the API and live connections. The sign-in cookie is `HttpOnly`, `Secure` and `SameSite=Lax` |
| Secrets | None in the git history (13 commits). None in the logs or in a copy of the database: admin password, camera password, tokens |
| Camera passwords | Encrypted with AES-256-GCM, and never sent back to the browser |
| Between containers | Serverpod Insights and the MediaMTX API refuse requests without their passwords |
| Dart packages | No known weaknesses |

## How it was done

- All server code that handles sign-in, access, files, `ffmpeg` and settings was
  read, together with the relevant parts of Serverpod 4.2.0.
- Trivy scanned the packages, the Dockerfile and the three images. Gitleaks
  scanned the git history.
- The containers were started from `compose.container.yaml` in a separate copy
  with their own passwords and database, and attacked from outside.

- After the fixes, the attacks were repeated, and sign-in, video, live status and
  pictures were checked in Chrome over HTTPS with Caddy in front.

**Not tested:** a real camera and other proxies than Caddy in this setup, Safari, Kubernetes, and
attacks from many real machines at once. The live video was only checked for finding 10.
A scan is not a guarantee, so repeat it when much has changed.

## Also worth knowing

- Everyone can see a box that is set to be shown. A camera that also shows a road,
  a neighbour or people may be subject to privacy rules, in Norway from
  Datatilsynet.
- There is one admin, and no second step when signing in. Keep `/admin` to the
  home network in the reverse proxy if you never need it from outside.
- Cameras send video and logins without encryption on the local network. Put them
  on their own network, without access to the internet.
