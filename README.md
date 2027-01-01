<img src="fuglekasse_web/web/icon.svg" alt="A great tit looking out of a bird box" width="96">

# Fuglekasse

Live video and pictures from bird boxes, on your own server. The web page is in
English and Norwegian.

![A bird box with live video from two cameras, one of them in a small window](docs/bird-box.png)

| Front page | Admin page |
|---|---|
| ![Two bird boxes with live video](docs/front-page.png) | ![Boxes with their cameras](docs/admin.png) |

| On a phone, in dark mode | Looking through the pictures |
|---|---|
| <img src="docs/phone.png" alt="A bird box on a phone" width="300"> | <img src="docs/phone-picture.png" alt="One picture, with the others in a strip below" width="300"> |

The birds in these pictures are drawn, and play as video from test cameras.

## How it works

It runs as four containers:

| Container | Does |
|---|---|
| `haproxy` | The gateway, a reverse proxy that is included. Puts everything behind one address, and limits how much each visitor can ask for |
| `ghcr.io/grotan1/fuglekasse` | The web app, the admin page and the API |
| `bluenviron/mediamtx` | Gets video from the cameras and sends it to viewers |
| `postgres` | Stores boxes, cameras and settings |

Visitors go through two proxies:

```
Visitor ── HTTPS ──> your reverse proxy ── HTTP ──> gateway ──┬─ /        web page
                                                              ├─ /api/    API
                                                              └─ /video/  video
```

- **Your reverse proxy** is not included. It has the domain name and the certificate,
  and can run on the same machine or on others. Step 5 shows how to set it up.
- **The gateway** is included and needs no setup. It is the only container that can be
  reached from outside, and it only answers your reverse proxy.

See [FUGLEKASSE_PLAN.md](FUGLEKASSE_PLAN.md) for the design and what comes next.

## Install

### 1. Check that you have what you need

- A Linux machine with an amd64 processor, on a network that can reach the cameras.
- [Docker Engine](https://docs.docker.com/engine/install/) with Docker Compose.
  Both of these must answer:

  ```bash
  docker info
  docker compose version
  ```

- A domain name, and your own reverse proxy for HTTPS, with ports 80 and 443 open to
  it from the internet. Step 5 shows an easy one if you do not have any.
- For each camera: its IP address, username and password. It must send H.264.

### 2. Choose an address

Choose the address that visitors will open, for example `fuglekasse.example.com`,
and make it point to your reverse proxy in DNS. The web page, the API and the video
all use this one.

### 3. Get the files

```bash
git clone https://github.com/grotan1/fuglekasse.git
cd fuglekasse
```

### 4. Run the install script

```bash
./install.sh
```

It asks five questions:

| Question | What to answer | For example |
|---|---|---|
| Address that visitors open | The address from step 2, without `https://` | `fuglekasse.example.com` |
| IP address of your reverse proxy | Depends on where it runs, see below | `192.168.1.11` |
| Free port on this machine | The port that your reverse proxy sends visitors to | `8080` |
| Folder for the pictures | A folder on this machine with room for them. It is made if it does not exist | `/srv/fuglekasse` |
| Your email | What you sign in to the admin page with. Nothing is sent to it | `you@example.com` |

The gateway only lets your own reverse proxy in, so it must know which IP address the
proxy connects from:

| Your reverse proxy runs on | Answer |
|---|---|
| This machine | Press Enter |
| Another machine | The IP address of that machine: `192.168.1.11` |
| Several machines | The IP address of each one: `192.168.1.11,192.168.1.12` |

If several machines share an extra IP address, for example with keepalived, leave that
one out. The proxies connect from their own addresses.

Then the script makes random passwords, downloads the containers, starts them and
waits until they are ready. The answers and passwords are saved in `deploy/.env`,
which is not in git.

If something goes wrong, fix it and run the script again. It keeps the settings
it has already saved.

### 5. Set up HTTPS

Make your own reverse proxy send the address to the gateway: this machine, on the port
from step 4. One entry is enough, since the gateway sorts out the rest.
It must allow WebSockets, and pass on the visitor's address in `X-Forwarded-For`,
since there are limits per visitor. With several proxies, set up all of them the same
way.

If you do not have a proxy, [Caddy](https://caddyserver.com/docs/install) is an easy
one. It does both, and gets the certificate by itself. When it runs on the same
machine, this is all it needs in `/etc/caddy/Caddyfile`:

```
fuglekasse.example.com {
	reverse_proxy 127.0.0.1:8080
}
```

Load it with `sudo systemctl reload caddy`.

### 6. Sign in

Open the web page and choose **Manage** at the bottom. The email and
password are here:

```bash
grep ADMIN_ deploy/.env
```

### 7. Add a bird box and its camera

1. Choose **Add box**, and give the box a name.
2. Turn on **Show the box to everyone** if visitors should see it. It is hidden until
   you do.
3. Choose **Save and add camera**, and enter the IP address, username and
   password of the camera.
4. Choose **Find video**, and pick one of the videos that the camera has. This
   uses ONVIF, which may have to be turned on in the camera's own settings.
   Without it, enter the whole RTSP address from the manual instead.
5. Choose **Test the connection**. When you see a picture, save the camera.

The video is on the web page after a few seconds.

## Everyday use

| Command | Does |
|---|---|
| `./manage.sh status` | Shows what is running |
| `./manage.sh logs server` | Follows the log. Also `gateway`, `mediamtx` and `postgres` |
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

To use another path, mount it and enter it under **Settings** on the admin
page, as it is inside the container. Pictures that are already stored are moved
there. How often pictures are taken and how long they are kept is set there too.

## Update

```bash
./manage.sh backup
git pull
./manage.sh update
```

The database is updated when the server starts. Always use `./manage.sh` and not
`docker compose` to start it, since the script makes the database and the settings ready.

### Versions

| Version | What it is |
|---|---|
| `latest` | The newest finished version, from the branch `main`. Built again every week to get security updates |
| `1.2.3` | A certain release, from the git tag `v1.2.3` |
| `1.2.3-20270131` | The same release with the security updates of that date |
| `dev` | What is being worked on, from the branch `dev`. It can have mistakes |
| `sha-2d1cbd6` | A certain commit, from either branch |

What is new in each version is on the
[release page](https://github.com/grotan1/fuglekasse/releases), also which security
fixes a weekly build brings. A week without updates makes no new version.

To change to one of them and stay on it, give its name:

```bash
./manage.sh update sha-2d1cbd6
```

`./manage.sh update latest` follows the newest again. The files in this folder should
be from the same version, so run `git switch dev` before you try `dev`, and
`git switch main` before you go back.

An older version may not work with a database that a newer one has updated. Then
restore a backup from before the update.

### Release a new version

Work is done on `dev`. When it is ready, move `main` up to it and give it a number:

```bash
git switch main
git pull
git merge --ff-only origin/dev
git tag -m "Version 1.2.3" v1.2.3
git push origin main v1.2.3
git switch dev
```

GitHub runs the tests first, and makes no image if they fail. Then it writes the
release page, with the first line of each commit since the last version, and what is
new in the packages from Debian. The text can be changed there afterwards.

## Languages

The web page starts in the language of the visitor's browser, or in English if it
has no texts for that one. Visitors can choose another at the top, and it is
remembered. Names and descriptions of boxes and cameras are shown as you wrote them.

To add a language:

1. Copy [english.dart](fuglekasse_web/lib/texts/english.dart) to a new file in the
   same folder, give the class a new name, and translate the texts.
2. Add the class to `languages` in
   [language.dart](fuglekasse_web/lib/language.dart).

The build fails if a text is missing, so nothing can be forgotten.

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

- The gateway only answers the reverse proxies in `PROXIES` in `deploy/.env`. To add
  one, write it there, with commas between them, and run `./manage.sh start`. If the
  first proxy was on this machine, also change `LISTEN` from `127.0.0.1:8080` to
  `0.0.0.0:8080`.
- Nothing is encrypted between the proxies and the gateway, so keep them on a network
  you trust. The other containers cannot be reached from outside.
- The gateway logs requests that failed, with the visitor's address:
  `./manage.sh logs gateway`.
- Run only one copy of the server.
- Sound from the cameras is not sent to visitors, unless you turn it on for a
  camera on the admin page.

## License

The code in this repository has the [MIT license](LICENSE). The container image
also has other programs and libraries in it, with their own licenses. One of them is
the server part of [Serverpod](https://github.com/serverpod/serverpod), which has the
Server Side Public License. Read that one before you offer Fuglekasse to others as a
paid service.
