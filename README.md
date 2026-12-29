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

Then start everything with a test video:

```bash
tool/dev.sh
```

Open <http://localhost:8082>. Press Ctrl+C to stop Serverpod, and stop the media
server with `docker compose -f deploy/compose.yaml down`.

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
