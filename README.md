# Fuglekasse

Live video from bird boxes. The backend is Serverpod, the web app is Jaspr and
MediaMTX handles the video. See [FUGLEKASSE_PLAN.md](FUGLEKASSE_PLAN.md) for
the design and what comes next.

## Run it locally

You need Dart 3.12.2 or later, Docker, and these tools:

```bash
dart install serverpod_cli
dart install jaspr_cli
```

`ffmpeg` must be installed too, since the server uses it to take still pictures.

Then start everything with a test camera:

```bash
tool/dev.sh
```

Open <http://localhost:8082>. The admin page is at <http://localhost:8082/admin>.
The login is `adminEmail` and `adminPassword` under `development` in
`fuglekasse_server/config/passwords.yaml`, which is created the first time and is
not in git.

Press Ctrl+C to stop Serverpod, and stop the media
server with `docker compose -f deploy/compose.yaml down`.

The test camera shows a made-up nest where something moves during the first 10
seconds of every minute. Its address is `rtsp://127.0.0.1:8654/nest`, with
username `viewer` and password `test-camera`.

To see what happens when a camera loses power, use
`docker compose -f deploy/compose.yaml pause testcamera` and `unpause`.

## Settings

Passwords are in `config/passwords.yaml`, or in environment variables named
`SERVERPOD_PASSWORD_<name>`:

| Name | Use |
|---|---|
| `adminEmail`, `adminPassword` | The admin login. Change them and restart to replace it |
| `cameraPasswordKey` | Encrypts the camera passwords. They cannot be read without it, so back it up. `openssl rand -hex 32` |
| `mediaMtxPassword` | Serverpod's own login to MediaMTX. `openssl rand -hex 32` |

Other settings are environment variables:

| Name | Default |
|---|---|
| `VIDEO_BASE_URL`, where browsers get video | `http://localhost:8888` |
| `MEDIAMTX_API_URL` | `http://127.0.0.1:9997` |
| `MEDIAMTX_RTSP_URL` | `rtsp://127.0.0.1:8554` |
| `PICTURE_DIR`, used until a folder is chosen on the admin page | `snapshots` |

How often pictures are taken, how long they are kept and which folder they are
in is set on the admin page.

## The container image

GitHub Actions builds the server, with the web app in it, on every push to
`main`: `ghcr.io/grotan1/fuglekasse:latest`, and `:sha-…` for that exact version.
A git tag such as `v1.2.3` also gives `:1.2.3`. The image is for amd64.

It needs PostgreSQL and MediaMTX beside it, and updates the database by itself
when it starts. Run only one copy. In addition to the settings above, set:

| Name | Example |
|---|---|
| `SERVERPOD_WEB_SERVER_PUBLIC_HOST`, the web app, port 8082 | `fuglekasse.example.com` |
| `SERVERPOD_API_SERVER_PUBLIC_HOST`, the API, port 8080 | `api.fuglekasse.example.com` |
| `SERVERPOD_ALLOWED_ORIGINS`, where the web app is opened from | `https://fuglekasse.example.com` |
| `SERVERPOD_DATABASE_HOST`, and `_NAME` and `_USER` if not `fuglekasse` | `postgres` |
| `SERVERPOD_DATABASE_PASSWORD` | |
| `SERVERPOD_SERVICE_SECRET` | `openssl rand -hex 32`, as for the three below |
| `SERVERPOD_PASSWORD_emailSecretHashPepper` | |
| `SERVERPOD_PASSWORD_jwtHmacSha512PrivateKey` | |
| `SERVERPOD_PASSWORD_jwtRefreshTokenHashPepper` | |

Both addresses are expected to use HTTPS. Never expose port 8081.

The server only sees folders that are mounted in the container, and pictures in a
folder that is not mounted are lost when the container is replaced:

1. Mount a folder at `/bilder`, for example with
   `-v /mnt/disk/fuglekasse:/bilder`. User 1000 must be able to write there. In
   Kubernetes, `fsGroup: 1000` usually takes care of that.
2. To use another path, enter it on the admin page as it is inside the container.
   Pictures that are already stored are moved there.

To try it on this machine: `docker build -t fuglekasse .`

## Working on it

| Task | Command |
|---|---|
| Rebuild the web app | `tool/build_web.sh` |
| Web app with automatic reload | `cd fuglekasse_web && jaspr serve --port 8085` |
| Tests | `cd fuglekasse_server && dart test` |
| After changing a model or endpoint | `cd fuglekasse_server && serverpod generate` |
| After changing a database table | `cd fuglekasse_server && serverpod create-migration` |

`fuglekasse_client` and `fuglekasse_server/lib/src/generated` are generated. Do
not edit them.
