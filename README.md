# Fuglekasse

Live video and pictures from bird boxes. It runs as three containers:

| Container | Does |
|---|---|
| `ghcr.io/grotan1/fuglekasse` | The web app, the admin page and the API |
| `bluenviron/mediamtx` | Gets video from the cameras and sends it to viewers |
| `postgres` | Stores boxes, cameras and settings |

See [FUGLEKASSE_PLAN.md](FUGLEKASSE_PLAN.md) for the design and what comes next.

## Install

### 1. Check that you have what you need

- A Linux machine with an amd64 processor, on the same network as the cameras.
- [Docker Engine](https://docs.docker.com/engine/install/) with Docker Compose.
  Both of these must answer:

  ```bash
  docker info
  docker compose version
  ```

- A domain name, and ports 80 and 443 open from the internet to your reverse
  proxy.
- For each camera: its IP address, username and password. It must send H.264.

### 2. Choose three addresses

They must be subdomains of the same domain, or signing in does not work. Make
all three point to your reverse proxy in DNS.

| Address, for example | Port | Used for |
|---|---|---|
| `fuglekasse.example.com` | 8082 | Web page |
| `api.fuglekasse.example.com` | 8080 | API |
| `video.fuglekasse.example.com` | 8888 | Video |

### 3. Get the files

```bash
git clone https://github.com/grotan1/fuglekasse.git
cd fuglekasse
```

### 4. Run the install script

```bash
./install.sh
```

It asks for the three addresses, a folder for the pictures and your email. Then
it makes random passwords, downloads the containers, starts them and waits until
they are ready. The answers and passwords are saved in `deploy/.env`, which is
not in git.

If something goes wrong, fix it and run the script again. It keeps the settings
it has already saved.

### 5. Set up HTTPS

Your reverse proxy must send each address to its port, and allow WebSockets. If
you do not have a proxy, [Caddy](https://caddyserver.com/docs/install) is an easy
one, since it gets the certificates by itself. When it runs on the same machine,
this is all it needs in `/etc/caddy/Caddyfile`:

```
fuglekasse.example.com {
	reverse_proxy localhost:8082
}
api.fuglekasse.example.com {
	reverse_proxy localhost:8080
}
video.fuglekasse.example.com {
	reverse_proxy localhost:8888
}
```

Load it with `sudo systemctl reload caddy`.

### 6. Sign in

Open the web page and choose **Administrer** at the bottom. The email and
password are here:

```bash
grep ADMIN_ deploy/.env
```

### 7. Add a bird box and its camera

1. Choose **Legg til kasse**, and give the box a name.
2. Turn on **Vis kassen for alle** if visitors should see it. It is hidden until
   you do.
3. Choose **Lagre og legg til kamera**, and enter the IP address, username and
   password of the camera.
4. Choose **Finn video**, and pick one of the videos that the camera has. This
   uses ONVIF, which may have to be turned on in the camera's own settings.
   Without it, enter the whole RTSP address from the manual instead.
5. Choose **Test tilkoblingen**. When you see a picture, save the camera.

The video is on the web page after a few seconds.

## Everyday use

| Command | Does |
|---|---|
| `./manage.sh status` | Shows what is running |
| `./manage.sh logs server` | Follows the log. Also `mediamtx` and `postgres` |
| `./manage.sh stop` | Stops everything. Nothing is deleted |
| `./manage.sh start` | Starts it, also after a change in `deploy/.env` |
| `./manage.sh restart` | Stops and starts |
| `./manage.sh update` | Gets the newest version |
| `./manage.sh backup` | Saves the database and the settings |
| `./manage.sh restore FOLDER` | Goes back to a backup |

The containers start by themselves when the machine does, unless you stopped
them. To change an address or the admin login, change it in `deploy/.env` and run
`./manage.sh start`. Do not change `DATABASE_PASSWORD` or `CAMERA_PASSWORD_KEY`
there: the database keeps the old one, and saved camera passwords cannot be read
with another key.

## Where pictures are stored

The server stores pictures in `/bilder` inside the container, and
[compose.container.yaml](deploy/compose.container.yaml) mounts `PICTURE_FOLDER`
there. Without a mounted folder, the pictures are lost when the container is
replaced. User 1000 must be able to write in the folder.

To use another path, mount it and enter it under **Innstillinger** on the admin
page, as it is inside the container. Pictures that are already stored are moved
there. How often pictures are taken and how long they are kept is set there too.

## Update

```bash
./manage.sh backup
git pull
./manage.sh update
```

The database is updated when the server starts. Every push to `main` makes a new
`latest`. To use a certain version, and stay on it, give a tag from GitHub:

```bash
./manage.sh update sha-d4aa81b
```

`./manage.sh update latest` follows the newest again. An older version may not
work with a database that a newer one has updated. Then restore a backup from
before the update.

## Back up

`./manage.sh backup` makes a folder in `backups/`, or in another folder that you
name. It has the database and a copy of `deploy/.env`, with all the passwords, so
keep it safe. Copy it to another machine, together with the picture folder, which
is not included.

To go back to a backup:

```bash
./manage.sh restore backups/2026-12-31-120000
```

To move to a new machine, copy the picture folder and the backup there, and do
this in place of step 4:

```bash
cp backups/2026-12-31-120000/env deploy/.env
./install.sh
./manage.sh restore backups/2026-12-31-120000
```

## Good to know

- Only open the three ports above to others. Port 8081 of the server and ports
  8554 and 9997 of MediaMTX are for internal use, and are not published.
- Run only one copy of the server.
- Sound from the cameras is not sent to visitors, unless you turn it on for a
  camera on the admin page.
