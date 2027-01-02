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

It runs as four containers in Docker, or as four services in one
[LXC container on Proxmox](#install-on-proxmox-without-docker):

| Part | Does |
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
- **The gateway** is included and needs no setup. It is the only part that can be
  reached from outside, and it only answers your reverse proxy.

See [FUGLEKASSE_PLAN.md](FUGLEKASSE_PLAN.md) for the design and what comes next.

## Install with Docker

To run it on Proxmox without Docker, go to
[Install on Proxmox](#install-on-proxmox-without-docker).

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

You can change the password on the admin page, under **Settings**. Then the one in
`deploy/.env` is not used any more, and your other devices are signed out.

If you forget the password, write a new one after `ADMIN_PASSWORD=` in `deploy/.env`,
with at least 12 characters, and run `./manage.sh start`. It must be another one than
what stands there, since the server only looks for a change.

### 7. Add a bird box and its camera

1. Choose **Add box**, and give the box a name.
2. Turn on **Show the box to everyone** if visitors should see it. It is hidden until
   you do. You can still see a hidden box yourself, when you are signed in.
3. Choose **Save and add camera**, and enter the IP address, username and
   password of the camera.
4. Choose **Find video**, and pick one of the videos that the camera has. This
   uses ONVIF, which may have to be turned on in the camera's own settings.
   Without ONVIF, enter the whole RTSP address from the manual instead. If the camera
   has a small video too, it is filled in under **Look for movement**, see
   [Give the server less to do](#give-the-server-less-to-do).
5. Choose **Test the connection**. When you see a picture, save the camera.

The video is on the web page after a few seconds.

## Install on Proxmox, without Docker

[lxc.sh](lxc.sh) makes an unprivileged LXC container with Debian 13, and installs
everything in it as ordinary services. It needs Proxmox VE on an amd64 processor, and is
tested on version 9.

1. Choose an address for visitors, as in [step 2](#2-choose-an-address) above.
2. Open the shell of the Proxmox host as root, and run:

   ```bash
   wget https://raw.githubusercontent.com/grotan1/fuglekasse/main/lxc.sh
   bash lxc.sh
   ```

3. Answer the questions. Nothing is made before all of them are answered.

   | Question | What to answer | For example |
   |---|---|---|
   | Number of the container | Press Enter for the next free one | `105` |
   | Storage for its disk | One from the list that is shown, with the free space on each | `local-lvm` |
   | Size of its disk in GB | 20 is enough for most, if the pictures are kept there too | `20` |
   | Folder on this host for the pictures | Press Enter to keep them on the container's own disk, or see below | `/tank/fuglekasse` |
   | Network bridge | One from the list that is shown. It must reach the cameras and your reverse proxy | `vmbr0` |
   | IP address of the new container | Its own address, not the one of your proxy. Write a free address with the size of the network, or `dhcp` to let your router choose. Then reserve it in the router, since it must stay the same | `192.168.1.50/24` |
   | IP address of your router | Only asked with a fixed address | `192.168.1.1` |
   | Address that visitors open | The address from 1, without `https://` | `fuglekasse.example.com` |
   | IP address of your reverse proxy | The IP address of the machine it runs on. With two or more, as in an HA setup, write the address of each, but not one that they share | `192.168.1.11,192.168.1.12` |
   | Your email | What you sign in to the admin page with. Nothing is sent to it | `you@example.com` |
   | Update Debian automatically | See [Automatic updates](#automatic-updates) | `yes` |
   | Update Fuglekasse automatically | See [Automatic updates](#automatic-updates) | `yes` |
   | User name and password | A user to log in to the container with, see [Log in to the container](#log-in-to-the-container). Press Enter for none | `kari` |

4. After a minute or two it shows where your reverse proxy should send visitors, and the
   password for the admin page. Go on with [step 5](#5-set-up-https) above. The proxy
   runs on another machine now, so use the address of the container there and not
   `127.0.0.1`.

If it stops on the way, it shows the command that goes on from there.

In a Debian 13 container that you already have, run the same script inside it. The
container needs the option *Nesting*.

### Use it

Go into the container with `pct enter 105` in the shell of the Proxmox host. The rest of
this page works there too, with these differences:

| In Docker | In the LXC container |
|---|---|
| The folder with `manage.sh` | `/opt/fuglekasse` |
| `git pull` before an update | Not needed. `./manage.sh update` gets everything |
| Pictures are in `/bilder` | Pictures are in `/srv/fuglekasse` |
| Weekly versions bring security updates | They also do here, but only for Fuglekasse. The database and the gateway get theirs from Debian |

`./manage.sh stop` keeps it stopped after a restart of the container too, until you run
`./manage.sh start`.

### Log in to the container

If you chose a user name when you installed, log in with it in the **Console** of the
Proxmox web page, or with SSH. Put `sudo` first to do something as root:

```bash
sudo /opt/fuglekasse/manage.sh status
```

Anyone on your network can try to log in with SSH, so choose a good password.

Root has no password, and cannot log in there. `pct enter` on the Proxmox host always
works. To make a user later, go in that way and run this, with a name of your own:

```bash
apt install sudo
adduser kari
adduser kari sudo
```

The password for the admin page is another one, in `/opt/fuglekasse/deploy/.env`.

`ls` shows folders in blue, programs in green and links in light blue. `ll` shows
everything with details, `la` also hidden files, and `l` a short list. A container from
before version 0.13.0 gets this when you run `bash /opt/fuglekasse/lxc.sh` in it after an
update. That keeps all settings.

### Automatic updates

The script asks about two kinds. Both look for updates every day:

| Setting in `deploy/.env` | Updates |
|---|---|
| `UPDATE_DEBIAN` | Debian with the database and the gateway: security updates and other fixes, but never a new main version of Debian |
| `UPDATE_FUGLEKASSE` | Fuglekasse, between 3 and 4 at night |

To change your mind, write `yes` or `no` there and run `./manage.sh start`. A container
from before version 0.12.0 does not have these lines. It updates Debian but not
Fuglekasse, until you add them.

When there is a new version of Fuglekasse, it makes a backup in `backups/automatic`,
where the newest seven are kept, and then updates. The video is gone for a few seconds.
If the new version does not start, it goes back to the one before and to that backup,
and waits for the next version. Nothing is stopped on nights without a new version.

It follows the version that was chosen last, which is `latest` unless you chose another.
With a certain release, such as `0.12.0`, there is never anything new.
`./manage.sh stop` also turns it off, until you run `./manage.sh start`.

`./manage.sh logs update` shows what it has done. To run it now:

```bash
systemctl start fuglekasse-update
```

### Pictures in a folder on the host

The script makes the folder if it does not exist. One that exists must belong to user
101000, which is user 1000 in the container:

```bash
chown 101000:101000 /tank/fuglekasse
```

Proxmox does not include this folder when it backs up the container, so back it up
yourself. Pictures on the container's own disk are included.

### Move from Docker to LXC

1. Run `./manage.sh backup` in the Docker install, and then `./manage.sh stop`.
2. Install in LXC as above.
3. Copy the backup to `/opt/fuglekasse/backups/` in the container, and the pictures to
   its picture folder. They must belong to user 1000 there.
4. Copy the line `CAMERA_PASSWORD_KEY` from the file `env` in the backup to
   `/opt/fuglekasse/deploy/.env`, in place of the one there.
5. Run `./manage.sh restore backups/NAME` in `/opt/fuglekasse`.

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

It starts by itself when the machine does, unless you stopped it. To change an address
or the email of the admin, change it in `deploy/.env` and run `./manage.sh start`. With a
new email, the password is the one in `deploy/.env` again. Do not change
`DATABASE_PASSWORD` or `CAMERA_PASSWORD_KEY` there: the database keeps the old one, and
saved passwords for cameras and the mail server cannot be read with another key.

## Look back at a day

The page of each box has a part called **Day by day**. It plays the pictures of a day
like a film, and shows in which hours something moved. Choose an hour in the chart to go
to it. It works for all days that have pictures, also from before this was added.

To change it for a box, choose **Edit box** on the admin page:

- **Show “Day by day”**: turn it off to leave this part out.
- **Pictures in the film**: how close together they are. The film of a whole day then
  takes from 12 seconds, with a picture every 15 minutes, to 2 minutes, with one every
  minute. Every 5 minutes is the usual, and takes 24 seconds.

The film cannot have more pictures than are taken, so **Take pictures regularly** must be
at least as often. Of older days, only one picture per hour is kept unless you change that
for the box.

## Choose what is saved

Everything is on the admin page, in three places:

| Where | What you choose there |
|---|---|
| **Edit camera** | How it films: connection, sound, and whether it looks for movement |
| **Edit box** | What is saved and shown: pictures, video clips, how long they are kept, and who sees them |
| **Settings** | What is common to all boxes: the folder, the space on the disk, alerts and your password |

For each box you can take pictures regularly, when something moves, or both. **Look for
movement** must be on for the camera to get pictures and clips of movement. The form of the
box tells you if it is not.

## Give the server less to do

Looking for movement is what uses the most of the processor. Most cameras also send a
small video, and the server can look at that one instead. In a test it then used about a
fifth as much. Live video, pictures and clips are still taken from the large one.

New cameras get this when you choose **Find video**. For a camera you already have:

1. Choose **Edit camera** on the admin page, and then **Find video**. The address is filled
   in under **Look for movement**. You can also enter it yourself.
2. Choose **Test the connection**, and save.

The form tells if the small video is in use. If it does not work, the large one is used.
That also happens if the large video has more than 6 seconds between its key frames (also
called I-frames), which the pictures of movement are made from. You can usually change
that in the camera's own settings.

## Write a diary

The page of each box has a part called **Diary** for what has happened there, such as the
first egg. Visitors do not see it until there is something in it. It is closed until you
click on it, and shows how many entries are new since you last opened it in that browser.

Sign in, open the page of the box, and open a picture or a clip. Choose **Add to the
diary**, then what happened, and write a line if you want to. Choose **Edit** to change or
delete it later.

Pictures and clips in the diary are not deleted when they get old. If you delete one
yourself, what you wrote stays in the diary without it.

## Save video clips

The server can save a short video clip each time something moves. Choose **Edit box** on
the admin page, turn on **Save video clips when something moves**, and choose how long a
clip can be, the time between clips, and how long they are kept. It is off until you do.

The clips have their own part below the pictures on the page of the box. Each starts about
5 seconds before the movement, and ends 5 seconds after it. They have no sound. The
camera must also have **Look for movement** turned on.

Clips need much more space than pictures. This is for clips of 20 seconds, if something
moves all day and there are 5 minutes between the clips:

| Video from the camera | One clip | Most in a day |
|---|---|---|
| 2 Mbit/s | 5 MB | 1.4 GB |
| 8 Mbit/s | 20 MB | 5.8 GB |

No clips are saved when the disk has less space left than **Least free space on the disk**
under **Settings**, which is 5 GB unless you change it.

## Delete pictures and clips

Old pictures and clips are deleted by themselves, except those in the diary. How long they
are kept is chosen for each box. To delete one yourself, sign in and open the page of the
box. Each picture and clip then has a ✕, and one that fills the window has a bin. It
cannot be undone.

Pages that others have open stop showing the picture at once, and the list of boxes
within a minute. Someone who has already seen it can still have a copy in their browser.

## Share a link

Copy the address of a box and send it to others. Messenger, Facebook and other apps then
show the name of the box, its description and the newest picture. A box without a
description gets a short text, in the language you have chosen for the alerts in
**Settings**.

A box that is hidden from visitors only shows "Fuglekasse", so its name and pictures are
not given away. But those who made a preview while the box was open to everyone can keep
the name and the picture after you hide it.

Many services keep a preview for a while, so the picture can be older than the newest
one on the page.

## Get alerts by email

The server can send an email when a camera has sent no video for 10 minutes, when it
works again, and when the disk with the pictures has little space left. It sends them
through a mail server that you have an account on, such as the one of your email
provider.

On the admin page, open **Settings**, turn on **Send me alerts** and fill in:

| Field | What to enter | For Gmail |
|---|---|---|
| Send them to | Your email address | `you@gmail.com` |
| Mail server (SMTP) | The one your provider has for sending | `smtp.gmail.com` |
| Encryption and port | What your provider says. Often STARTTLS and 587, or SSL/TLS and 465 | STARTTLS, `587` |
| Username | Often your email address | `you@gmail.com` |
| Password | The one for the mail server | An [app password](https://support.google.com/accounts/answer/185833), not your usual one |

Choose **Send a test alert**. When you get it, save the settings. The password is
stored encrypted, and is never sent back to the browser.

Each problem gives one alert, however long it lasts. Cameras that are paused give none.
If the whole server or its internet line is down, no alert can be sent.

## Where pictures and clips are stored

This is for Docker. For LXC, see
[Pictures in a folder on the host](#pictures-in-a-folder-on-the-host).

The server stores pictures and video clips in `/bilder` inside the container, and
[compose.container.yaml](deploy/compose.container.yaml) mounts `PICTURE_FOLDER`
there. Without a mounted folder, the pictures are lost when the container is
replaced. User 1000 must be able to write in the folder.

To use another path, mount it and enter it under **Settings** on the admin
page, as it is inside the container. What is already stored is moved there. How long
pictures are kept is set there too.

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

### Keep the libraries up to date

Dependabot looks for new versions once a month, and opens pull requests against `dev`.
GitHub runs the tests on each and tries to build the image. What it looks for, and what
it cannot see, is in [dependabot.yml](.github/dependabot.yml).

An update of Serverpod also needs new generated code, and often a database migration.
Get the branch of the pull request and do this before it is merged:

```bash
dart pub global activate serverpod_cli 4.2.0 # The version in the pull request
cd fuglekasse_server
serverpod generate
serverpod create-migration
```

Fixes for known security holes come at once, and always against `main`. After merging
one, bring it to `dev` too, or the next release cannot be made:

```bash
git switch dev
git pull
git merge origin/main
git push
```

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

Alerts are written by the server, and have their own texts in
[alert_texts.dart](fuglekasse_server/lib/src/alerts/alert_texts.dart). The same goes for
link previews, in
[link_preview_texts.dart](fuglekasse_server/lib/src/link_previews/link_preview_texts.dart).
Until the new language is added to both and to `AlertLanguage`, they use one of the
others.

## Back up

`./manage.sh backup` makes a folder in `backups/`, or in another folder that you
name. It has the database and a copy of `deploy/.env`, with all the passwords, so
keep it safe. Copy it to another machine, together with the picture folder, which
is not included.

To go back to a backup:

```bash
./manage.sh restore backups/2026-12-31-120000
```

Then the password for the admin page is also the one from that time.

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
  you trust. The other parts cannot be reached from outside.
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
