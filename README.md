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
| `PICTURE_DIR` | `snapshots` |
| `PICTURE_INTERVAL_SECONDS` | `300` |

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
