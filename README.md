# Fuglekasse

Live video and pictures from bird boxes. It runs as three containers:

| Container | Does |
|---|---|
| `ghcr.io/grotan1/fuglekasse` | The web app, the admin page and the API |
| `bluenviron/mediamtx` | Gets video from the cameras and sends it to viewers |
| `postgres` | Stores boxes, cameras and settings |

See [FUGLEKASSE_PLAN.md](FUGLEKASSE_PLAN.md) for the design and what comes next.

## Before you start

You need:

- A machine with Docker and an amd64 processor, on the same network as the cameras.
- A folder for the pictures. User 1000 must be able to write there.
- Three addresses with HTTPS, and a reverse proxy, such as Traefik or Caddy,
  that sends them to these ports. The proxy must allow WebSockets.

| Address, for example | Port | Used for |
|---|---|---|
| `fuglekasse.example.com` | 8082 | Web app |
| `api.fuglekasse.example.com` | 8080 | API |
| `video.fuglekasse.example.com` | 8888 | Video |

Use subdomains of the same domain, or signing in does not work.

## Start it

1. Make the picture folder:

   ```bash
   sudo install -d -o 1000 -g 1000 /mnt/disk/fuglekasse
   ```

2. Make the file `deploy/.env` with random passwords. It is not in git:

   ```bash
   (umask 077; cat > deploy/.env <<EOF
   WEB_HOST=fuglekasse.example.com
   API_HOST=api.fuglekasse.example.com
   VIDEO_HOST=video.fuglekasse.example.com
   PICTURE_FOLDER=/mnt/disk/fuglekasse
   ADMIN_EMAIL=you@example.com
   ADMIN_PASSWORD=$(openssl rand -hex 16)
   DATABASE_PASSWORD=$(openssl rand -hex 32)
   SERVICE_SECRET=$(openssl rand -hex 32)
   CAMERA_PASSWORD_KEY=$(openssl rand -hex 32)
   MEDIAMTX_PASSWORD=$(openssl rand -hex 32)
   EMAIL_PEPPER=$(openssl rand -hex 32)
   JWT_KEY=$(openssl rand -hex 32)
   JWT_PEPPER=$(openssl rand -hex 32)
   EOF
   )
   ```

   Then change the addresses, the folder and the email in it to your own.

3. Sign in to GitHub's registry, if the image is private. The password is a
   GitHub token with the permission `read:packages`:

   ```bash
   docker login ghcr.io -u grotan1
   ```

4. Start the containers:

   ```bash
   docker compose -f deploy/compose.container.yaml up -d
   ```

Open the web address and choose **Administrer** at the bottom of the page. Sign in
with `ADMIN_EMAIL` and `ADMIN_PASSWORD`, and add a box and its camera.

## Where pictures are stored

The server stores pictures in `/bilder` inside the container, and
[compose.container.yaml](deploy/compose.container.yaml) mounts `PICTURE_FOLDER`
there. Without a mounted folder, the pictures are lost when the container is
replaced.

To use another path, mount it and enter it under **Innstillinger** on the admin
page, as it is inside the container. Pictures that are already stored are moved
there. How often pictures are taken and how long they are kept is set there too.

## Update

```bash
docker compose -f deploy/compose.container.yaml pull
docker compose -f deploy/compose.container.yaml up -d
```

The database is updated when the server starts. Every push to `main` makes a new
`latest`. To stay on one version, set `VERSION` in `deploy/.env` to a tag from
GitHub, such as `sha-3f9d1fc`.

## Back up

Keep a copy of all three:

- The database:
  `docker compose -f deploy/compose.container.yaml exec -T postgres pg_dump -U fuglekasse fuglekasse > fuglekasse.sql`
- The picture folder.
- `deploy/.env`. Without `CAMERA_PASSWORD_KEY`, the saved camera passwords
  cannot be read.

## Good to know

- Only open the three ports above to others. Port 8081 of the server and ports
  8554 and 9997 of MediaMTX are for internal use, and are not published.
- Run only one copy of the server.
- Sound from the cameras is not sent to visitors, unless you turn it on for a
  camera on the admin page.
- To change the admin login, change it in `deploy/.env` and run `up -d` again.
- See what the server is doing with
  `docker compose -f deploy/compose.container.yaml logs -f server`.
