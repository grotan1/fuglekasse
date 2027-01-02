# Fuglekasse: plan

Live video from bird boxes, watchable in a browser. Serverpod backend, Jaspr web app, optional Flutter apps later.

_Written 2026-12-29. Versions and compatibility notes were checked on that date._

## 1. Goal

**First usable version:** open a web page, see a list of boxes with live video from each, click one, watch it large a few seconds behind, and look through recent still pictures. The box sends one stream however many people watch.

**Later:** motion detection, private boxes, time-lapse, recordings, sighting notes, mobile apps.

**Not planned:** two-way audio, pan/tilt control, social features, payments.

### Assumptions to confirm

| # | Assumption | If it is wrong |
|---|---|---|
| 1 | "Bird cages" means outdoor nest boxes (*fuglekasser*) with wild birds | Indoor cages are easier: no weatherproofing, simpler power and lighting. The software is unchanged. |
| 2 | 1–5 cameras, up to about 150 viewers at once in total | Add a CDN, see section 2 |
| 3 | Boxes have power and Wi-Fi or Ethernet | Battery/solar/4G means on-demand streaming or snapshots only, so decide before buying hardware |
| 4 | Boxes can be public or private; only you add boxes | Letting others register their own boxes needs onboarding, quotas and moderation |
| 5 | Hosted at home on the 500/500 Mbit/s fibre line, in the existing k3s cluster | See section 8 |
| 6 | The boxes are on the same home network as the cluster | A box elsewhere pushes its stream in over the internet, see section 5 |

motionEye runs today in an LXC container on Proxmox. The camera type decides how much can be reused, see section 4.

## 2. Architecture

Two rules shape the design:

1. **One stream from each box.** The media server copies it to the viewers, so the box and its Wi-Fi never notice how many are watching.
2. **Video never passes through Serverpod.** Serverpod decides who may watch what, and stores everything else.

```
 BIRD BOX                HOMELAB (k3s cluster)                      VIEWERS

 Pi or IP camera         ┌──────────────────┐
 + IR light     ─ RTSP ► │ MediaMTX         │ ── HLS over HTTPS ──►  <video> in browser
               1 stream  │ media server     │    1 stream per viewer
                         └───┬────────▲─────┘
                  "allowed?" │        │ status, snapshots
                         ┌───▼────────┴─────┐
                         │ Serverpod        │ ◄─ API + WebSocket ─►  Jaspr web app
                         │ API, auth, jobs, │                        (Flutter later)
                         │ serves Jaspr app │
                         └───┬──────────────┘
                             ▼
                         PostgreSQL + file storage

 Traefik, which comes with k3s, receives all HTTPS traffic from outside.
```

| Part | Choice | Why |
|---|---|---|
| Backend | Serverpod 4.2.0 | Your choice. Typed client, auth, streaming methods and scheduled jobs are built in |
| Web | Jaspr 0.23.5, client mode | Your choice. See section 3 |
| Media server | MediaMTX 1.23.0 | One binary. Reads Pi cameras and RTSP cameras, and asks Serverpod for permission |
| Live protocol | HLS, low-latency variant (MediaMTX default) | Ordinary HTTPS, so no extra ports and no firewall problems for viewers. A CDN can be added later without a new player |
| Database | PostgreSQL 16+ | Minimum version for Serverpod 4 |
| Hosting | k3s with Traefik and cert-manager | Already in the homelab. Traefik routes traffic, cert-manager handles the certificates |
| Mobile (optional) | Flutter with `video_player` | Plays HLS, and reuses the same generated client |

Redis is not needed while there is a single Serverpod instance.

### Bandwidth

Every viewer uses about 2 Mbit/s of upload from the home line.

| Viewers at once | Upload | Share of 500 Mbit/s |
|---|---|---|
| 5 | 10 Mbit/s | 2 % |
| 50 | 100 Mbit/s | 20 % |
| 150 | 300 Mbit/s | 60 % |
| 250 | 500 Mbit/s | Full |

Treat **about 150 simultaneous viewers** as the practical limit, which leaves room for everything else in the house.

### If it outgrows the fibre line

Put a CDN (a network of caching servers) in front of the video. The server then sends a few copies, and the CDN delivers to everyone. The player stays the same. What changes:

- Set `hlsVariant: fmp4`, because low-latency playlists cannot be cached. By estimate, the delay grows to roughly 6–12 seconds.
- MediaMTX can no longer check each viewer. Private boxes need signed CDN addresses issued by Serverpod.
- At bunny.net's listed $0.01/GB for Europe, it costs about $0.01 per viewer-hour.

Another option for a public box is to forward the stream to YouTube Live, which is free but brings their player, ads and rules.

## 3. Using Jaspr with Serverpod 4

**Do not use the `jaspr_serverpod` package.** Its latest version (0.6.1) requires Serverpod below 3.0, so it cannot be installed with 4.2.0.

Instead, build Jaspr as a **client-side app** that talks to Serverpod through the generated `fuglekasse_client` package, just as a Flutter app would. Serverpod serves the built files with its `SpaRoute`, so there is no separate web process to run.

Verified with a small test app: `jaspr` 0.23.5, `jaspr_router` 0.9.0, `serverpod_client` 4.2.0 and `serverpod_auth_idp_client` 4.2.0 resolve together, analyze cleanly and compile to JavaScript (566 kB unminified). It was not run in a browser or against a live server; phase 1 covers that.

What this costs:

- **No server-rendered HTML.** Search engines see an almost empty page. Link previews work, see section 5. If more is needed, Jaspr can be moved to server mode later. The components can mostly stay as they are.
- **Sign-in UI is ours to build.** Serverpod's ready-made sign-in widgets are Flutter-only. The auth client itself is plain Dart: we supply a browser storage class and a sign-in form.

## 4. Camera hardware

Start with **one** box and prove it before buying more.

| Item | Suggestion | Note |
|---|---|---|
| Computer | Raspberry Pi Zero 2 W or Pi 4 | Both have a hardware H.264 encoder. The Pi 5 does not, so it encodes on the CPU |
| Camera | Camera Module 3 **Wide NoIR** | It must focus at 10–25 cm. Many fixed-focus modules are blurry that close |
| Light | 940 nm infrared LEDs, dimmed | Much less visible glow than 850 nm. Never use white light in an active nest |
| Power | Wired 5 V, or PoE with a splitter | Wi-Fi inside a wooden box is fine if the signal is good, so measure it on site first |
| Mounting | In the lid, behind a clear panel | Keep electronics and cables away from the birds, and leave ventilation |

**Reusing the motionEye setup.** motionEye can stay in its LXC container while the new system is built. A network (IP/RTSP) camera is the best fit for k3s, because any node can read it. A USB camera ties the media server to the machine it is plugged into, so for USB, run a small MediaMTX there and let the cluster read its stream.

Only one program can use a Pi or USB camera at a time, so MediaMTX takes over the camera and motionEye reads the stream from MediaMTX as a network camera. That keeps today's motion detection and recordings running while the new system is built. An IP camera can often be read by both at once.

An ordinary IP camera with RTSP also works: MediaMTX can pull from it. Choose H.264 without B-frames and avoid H.265, which many browsers cannot play.

**Timing matters more than software here.** Tits inspect boxes in late winter and nest in spring. Aim to have the camera mounted by the end of February 2027, then leave the box alone. If the software is late, the Pi can record locally in the meantime.

### Stream settings

Start at 1280×720, 15–20 fps, 2 Mbit/s, one keyframe every 2 seconds, no audio.

- One camera at 2 Mbit/s produces about **21.6 GB per day**. That is the disk space needed to record it around the clock.

## 5. How the main flows work

### Camera to server
**Same network:** the server's MediaMTX reads the camera over RTSP. For a Pi, that means a small MediaMTX on the Pi with `source: rpiCamera`. Nothing from the camera is exposed to the internet.

**Box somewhere else:** the Pi pushes its stream to the server over WHIP (`whips://…`) with a secret token per camera. Nothing needs to be opened on the router at the box, but the server needs UDP 8189 open. If the link is unreliable, switch to SRT, which handles packet loss better.

### Watching
1. The browser calls `stream.open(boxId)` on Serverpod.
2. Serverpod checks access and returns the HLS address. For a private box it ends with `?access=…`, see [Private boxes](#private-boxes).
3. The player loads the stream from MediaMTX through Traefik. It uses `hls.js`, or the browser's own HLS player on iPhones that are too old for it.
4. MediaMTX asks Serverpod (`authMethod: http`) whether to allow the viewer.
5. On an error, the player asks for a new address and retries with increasing delay.

If Serverpod is down, new viewers are refused. That is the correct way to fail.

### Private boxes
The admin sees private boxes like any other, with "Hidden from visitors" below the name. Everyone else gets the same answer as for a box that does not exist.

Browsers do not tell who is signed in when they fetch a picture or a video, and Safari's own HLS player cannot send an `Authorization` header. So the addresses of these files end with `?access=…` when they are from a private box. It is made in `private_address.dart`, and:

- works for one picture, clip or camera only
- works until the end of the next day (UTC), and is the same all day, so that the browser can keep the pictures
- stops working when the admin signs out

Anyone who is given such an address can open it until then. MediaMTX passes it on to Serverpod, and adds it to the addresses of the playlists and the video parts. It asks only once per viewer, so a stream that is already playing goes on after the admin has signed out, until the player is closed.

### Link previews
Those who make previews of a link, such as Messenger and Facebook, only read the page and do not run the app. So `PageRoute` adds tags (Open Graph) to `index.html` for `/` and `/box/:slug`, with the name, the description and the newest picture of the box. They are made each time the page is opened.

A private box gets exactly the same page as one that does not exist, also when the admin asks. If the database does not answer, the page is sent without the tags, so that the app can tell what is wrong. There is no `<title>`, since the app adds its own.

### Adding a camera
The database is the master list of cameras. MediaMTX only gets a copy.

1. The admin enters a name, the box it belongs to, and the camera's IP address, username and password. "Find video" asks the camera over ONVIF which streams it has, and fills in the RTSP address of the chosen one. The address can also be typed, for cameras without ONVIF, such as a Pi.
2. "Test" makes Serverpod fetch one picture with `ffmpeg` and show it, before anything is saved.
3. Serverpod saves the camera, with the password encrypted, and adds it to MediaMTX through the control API. Other streams are not interrupted.
4. A sync job runs at startup, after each change and every 10 seconds. It adds, changes or removes cameras in MediaMTX until they match the database. Paths that are not in the database are removed.

The sync job is required: tested with MediaMTX 1.23.0, a camera added through the API worked at once but was gone after a restart.

ONVIF is only used for this. Searching the network for cameras needs multicast, which does not get out of a Docker or k3s network. The addresses a camera answers with are only used on the machine the admin entered, so that it cannot send the login elsewhere. Tested with the Reolink, which listed 2560×1920 at 30 and 640×480 at 15 pictures per second.

### Online status
The sync job also reads from MediaMTX how much video each camera has sent. A camera is online while that number grows. Changes are pushed to browsers through a Serverpod streaming method.

MediaMTX's own online status is not enough: tested with a frozen camera, it still said online after 40 seconds.

The viewer count is the number of open status connections in Serverpod.

### Alerts
Two jobs in Serverpod send alerts by email, through a mail server that the admin enters on the admin page. One looks at the cameras every minute, and the other at the disk with the pictures every 5 minutes.

- **Camera:** an alert after 10 minutes without video, and one when it has been back for 2 minutes. Time when the camera was paused or the server was off does not count. A camera that has never worked gives none.
- **Disk:** an alert when less than 5 GB is left (a setting), and one when there is 20 % more than that again.
- Alerts that are sent, and not over yet, are in the database, so a restart does not send them again. If the mail server cannot be reached, the next check tries again, and the admin page shows why.
- These are the only texts that the server writes itself, in the language chosen on the admin page.

Not covered: if the server or the internet line is down, nothing can be sent. That needs something outside the house that checks the web page.

### Still pictures
A Serverpod job runs `ffmpeg` against each online camera every 5 minutes, or as often as the admin has chosen for the box, and stores a full-size JPEG, a medium one, a small thumbnail and a database row. These are also used for the box list, the "last seen" picture for offline boxes, and time-lapses later.

Visitors see them below the live player, newest first:

| Choice | Shows |
|---|---|
| **Last 20** (default) | The 20 newest pictures |
| **Last 5 hours** | Everything from the last 5 hours, about 60 pictures plus any motion pictures |
| **Only movement** | Pictures taken because something moved |

Below them are the clips of movement, if the box has any.

The pictures are at most 1920 pixels wide.

- Clicking a thumbnail opens the full picture, with time taken and next/previous.
- The page loads thumbnails only, and full pictures when opened. The server returns at most 100 pictures at a time, with "Show more" for older ones.
- Pictures from private boxes go through the same access check as the video.

**Storage:** keep every picture for 14 days, then one per hour. This, how long the hourly ones are kept, how often pictures are taken and whether movement gives pictures is chosen for each box. The admin page also shows how much space the pictures use. With the Reolink, a picture was about 350 KB. Timed pictures then take about 100 MB per camera per day, and motion pictures at most 500 MB more.

### Video clips
The admin can turn this on for each box. Each movement then gives a clip, in addition to the pictures.

1. An `ffmpeg` for each camera copies the video without changing it, as MP4 in parts that each start with a whole picture. It uses about 1 % of a CPU core and 18 MB of memory.
2. The server keeps the last 5 seconds in memory. Nothing is written to the disk until something moves.
3. The clip ends 5 seconds after the last movement, or when it is as long as the admin has chosen (20 seconds). The length can be off by about half the time between two whole pictures from the camera.
4. The next clip from the same camera can start 5 minutes after the one before did (a choice for the box). A limit per hour would be used up in the first minutes by a bird that stays in the box.
5. `ffmpeg` makes an ordinary MP4 file of it, which browsers can jump around in. Safari needs the server to send parts of a file, which Serverpod's `StaticRoute` does.

Clips are deleted after 14 days (a choice for the box). None are made when the disk has less space left than the limit in the settings, which also gives an alert, since they fill it much faster than pictures do.

They have no sound. Many cameras send it in a format that browsers cannot play from a file.

MediaMTX can also record, but writes all video to the disk all the time, and needs a folder that it shares with the server. Then everyone would have to change how they run it.

### Day by day
The page of a box shows one day at a time for one camera: a time-lapse, and a chart of the minutes with movement in each hour. The browser says when the day starts and ends, since only it knows the visitor's time zone. The admin can turn this part off for each box, and then the server does not answer either.

- **Time-lapse:** the browser shows the still pictures one after another, at most one from every 5 minutes and 12 per second. The admin can choose every 15, 5, 2 or 1 minutes for each box. With one every minute, a day is 1440 pictures, or about 85 MB with the Reolink. No video is made, so the server needs no video encoder, earlier days work too, and the access check is the one for pictures. Each picture is also saved 960 pixels wide for this, which adds about a sixth to the space. Older pictures are sent in full size instead.
- **Chart:** a minute counts if something moved at any time in it, so that short visits show. An hour without pictures is shown as unknown and not as quiet, since the camera was probably off.

### The diary
The admin can note what happened in a picture or clip, such as the first egg. Visitors see it on the page of the box, newest first.

- It always starts from a picture or clip, so the time is right and there is something to see.
- Pictures and clips in the diary are not deleted when they get old.
- If the admin deletes the picture, what is written about it stays.
- The diary is closed at first, with the number of new entries beside its name. The browser remembers the highest id from the last time it was open, so the server does not need to know who has seen what.
- A picture can be in the diary only once. Adding it again changes what is there.

### Motion detection
A small detector per camera uses `ffmpeg` to look at two frames per second in low resolution, and measures how much of the picture changed since the previous one.

1. **Start:** more than 0.5 % of the picture changed in two frames in a row. The limit is set per camera.
2. **Ignored:** more than 60 % changed at once, and the 5 seconds after it. That is the light switching or the sun, not a bird.
3. **During:** save one still at the start, then at most one per minute (a choice for the box). The box can also leave out these pictures. The still comes from the same video, so it shows what moved.
4. **End:** no movement for 30 seconds. Start, end and amount of movement are saved as one event.
5. The web page shows "Movement now" through the same live channel as the online status.

A bird that sits in the box all day moves often. Without the limits in steps 3 and 4, it would fill the disk and the picture list.

Sensitivity is set per camera on the admin page, which shows the current amount of movement so that it is easy to adjust. Motion detection can also be turned off per camera, and then the form of the box says so.

If the camera also has a small video, and its address is filled in, the detector looks at that one instead. The server reads it straight from the camera, so there is no path in MediaMTX that a visitor could watch. The pictures of movement are then the key frames of the large video. The newest one can be from before the movement, so the server waits for the next. The large video is used for everything when the small one does not work, or when the key frames of the large one are more than 6 seconds apart. Then the small one is tried again after an hour. The form of the camera tells which video is in use.

**Tested 2026-12-29** with a synthetic video: a small moving object was detected for exactly the seconds it moved, picture noise gave no false alarms, and a light change was easy to tell apart. It used about 5 % of one CPU core per camera on the development machine.

**Tested the same day with a Reolink** outdoors at night (2560×1920, 30 fps):

- Noise changed at most 0.24 % of the picture with nothing moving. Shapes of 0.5 % of the picture and larger, laid over a recorded clip, always gave more than 0.5 %.
- The first event was a real car passing on the road.
- It used 27 % of one CPU core and 144 MB of memory. Nearly all of it is decoding the large video, so a small video from the camera makes it cheaper. See phase 7.

The detector starts as part of Serverpod. Move it to its own pod if it uses noticeable CPU. Keep motionEye's motion detection running alongside at first and compare the two.

Alternative considered: Frigate can recognise that something is a bird, but it is a large system of its own, and in a nest box nearly everything that moves is a bird.

## 6. Data model and API

| Table | Main fields |
|---|---|
| `Birdhouse` | name, slug, description, visibility (`public` / `private`), approximate area, whether to show day by day and how close together the pictures are there, minutes between pictures, whether movement gives pictures and the seconds between them, how long pictures are kept, whether to save clips, and their length, pause and days to keep. An owner is added in phase 4 |
| `Camera` | birdhouseId, streamPath (random), name, enabled, source address, address of the small video, username and encrypted password, online, lastSeenAt, motionEnabled, motionLimit. Cameras elsewhere will also need a publishTokenHash |
| `Snapshot` | cameraId, takenAt, fileKey, motionEventId (set when something moved) |
| `OpenAlert` | cameraId (null for the disk). One row for each problem the admin has been told about |
| `MotionEvent` | cameraId, startedAt, endedAt, peakChange |
| `Clip` | cameraId, startedAt, seconds, fileKey |
| `BirdhouseViewer` _(phase 4)_ | birdhouseId, userId |
| `DiaryEntry` | birdhouseId, kind (nest, firstEgg, eggs, hatched, fledged, visit, other), happenedAt, note, and snapshotId or clipId (empty when the picture has been deleted) |

| Endpoint | Methods | Access |
|---|---|---|
| `birdhouse` | `list`, `getBySlug` | Public boxes for everyone, private boxes for the admin. Owner and viewers come in phase 4 |
| `stream` | `open`, `watchStatus` (live updates) | Same rule |
| `snapshot` | `list` (newest N, optionally only motion, within a time, or before a picture) | Same rule |
| `clip` | `list` (newest N, or before a clip) | Same rule |
| `GET /pictures/<key>.jpg` | Web server route with the picture files | Same rule |
| `GET /clips/<key>.mp4` | Web server route with the clips and their pictures | Same rule |
| `account` | `signIn` | Everyone. There is no sign-up |
| `diary` | `list` (what has happened in a box) | Same rule |
| `history` | `day` (pictures for a time-lapse, and movement per hour) | Same rule |
| `admin` | `overview`, save and remove boxes and cameras (pausing is part of saving), `deletePicture`, `deleteClip`, `addToDiary`, `changeDiary`, `removeFromDiary`, `testCamera`, `testAlert` | Signed-in users with `Scope.admin` |
| `POST /internal/mediamtx/auth` | Web server route, not an endpoint | Inside the cluster only |

The viewing rule is in **one** place, `BirdhouseAccess`, and is used everywhere, including in the MediaMTX route. That route also lets Serverpod itself read video and use the control API, with a password of its own. It refuses everything else. MediaMTX asks once per viewer, so Serverpod disconnects the viewers when a box is made private.

### Web pages
`/` grid of boxes · `/box/:slug` live player, status, still pictures · `/login` · `/admin`

The pages are in Norwegian and English. All text is in `fuglekasse_web/lib/texts`, with one file per language. Apart from alerts and link previews, the server sends no text to show, only what went wrong as an `InputProblem` or `CameraProblem`, so a new language needs no change there.

The player is a Jaspr component around a `<video>` element, with `hls.js` called through Dart's JavaScript interop. The video must be `muted` and `playsinline`, otherwise it will not start automatically on iPhones.

## 7. Project layout

```
fuglekasse/
├── fuglekasse_server/     Serverpod: endpoints, models, jobs, serves the web build
├── fuglekasse_client/     Generated, do not edit
├── fuglekasse_web/        Jaspr app
├── tool/                  Start script, web build and load test
├── deploy/                compose.yaml and mediamtx.yml for local development
│   └── k8s/               Kubernetes manifests (Kustomize)
├── device/                Pi setup script and its mediamtx.yml
└── pubspec.yaml           Dart workspace
```

Local development needs no camera: `ffmpeg` loops a test video into a local MediaMTX. Run Jaspr on another port than Serverpod's API, since both default to 8080.

## 8. Hosting

Production runs in the k3s cluster, in Docker, or in an LXC container on Proxmox without Docker. `README.md` describes the last two. All use one address: `/` is the web app, `/api/` and `/v1/websocket` the API, and `/video/` is MediaMTX. In Docker and LXC, HAProxy (`deploy/gateway.cfg`) does this. It also limits requests per visitor and adds security headers, so k3s needs the same, either from Traefik or by running the gateway there too.

| Workload | Kind | Notes |
|---|---|---|
| Serverpod | Deployment, 1 replica | Also serves the Jaspr app. More replicas would need Redis, and care so that jobs do not run twice |
| MediaMTX | Deployment, 1 replica, `Recreate` | Holds viewer sessions in memory, so two copies behind one address would break playback |
| PostgreSQL | StatefulSet with a persistent volume, or an operator if the cluster already has one | Back up outside the cluster |
| Snapshots, and recordings later | Persistent volume, mounted at `/bilder` or another path chosen on the admin page | Recordings need about 21.6 GB per camera per day |

- **Images:** GitHub Actions runs the tests, builds the Serverpod image and pushes it to GitHub's registry. `dev` is for daily work and `main` for releases, see "Versions" in `README.md`. `latest` is built again every week, with a release page that says what Debian has fixed. `ffmpeg` is built from Debian's source with only what is needed (`tool/build_ffmpeg.sh`), so a new use of `ffmpeg` may need a new part there. The image is public, so the cluster needs no pull secret. Images must match the CPU type of the nodes (amd64 or arm64).
- **LXC:** `lxc.sh` makes the container and installs everything as systemd services (`deploy/lxc/`). Docker in LXC was left out, since Proxmox advises against it and updates can break it. The program and `ffmpeg` are taken out of the same image as Docker uses, and MediaMTX out of its own, so there is only one thing to build and test. PostgreSQL and HAProxy come from Debian. `manage.sh` does the same in both, and reads `lxc.sh` for what differs. The image has the scripts and the settings too, so an update brings all of it. A timer can update it every night, with a backup first and a way back if the new version does not start.
- **Secrets:** never in git as plain Kubernetes Secrets, since those are only base64-encoded. Create them by hand in the cluster, or use SOPS or Sealed Secrets.
- **Node restarts:** with one replica, video stops for a short time while a pod moves. The player reconnects by itself. k3s's default `local-path` storage ties a pod to one node, so moving it needs shared storage such as Longhorn or NFS.
- **Bandwidth:** all video leaves through the node that Traefik runs on, so that node needs a wired network connection.

**Check first:** the line needs a public IP address. If the provider shares one address between customers (CGNAT), ports cannot be forwarded. Ask for a public address, or use a small VPS as the entry point. If the address changes from time to time, use dynamic DNS.

| Port | Use | Open to the internet |
|---|---|---|
| 443 TCP | Web, API and video | Yes |
| 80 TCP | Certificates and redirect | Yes |
| 8189 UDP | Incoming video from boxes elsewhere | Only if there are such boxes. Does **not** go through Traefik |
| 8080 | The gateway in Docker and LXC, only for the reverse proxies | **No** |
| 8554, 8888 | RTSP and direct HLS in MediaMTX | **No** |
| 5432, 9997, Serverpod Insights | Database, MediaMTX API, admin | **No** |

Ports 80 and 443 are forwarded from the router to Traefik. The rest are reachable only inside the cluster, or not at all.

If port 8189 is used, it needs its own `LoadBalancer` service, because it bypasses Traefik. Also set `webrtcAdditionalHosts` to the public address. Otherwise the camera connects but no video arrives.

## 9. Security, privacy and the birds

- The cluster is on the home network and reachable from the internet. Forward only the ports above. Use a separate namespace with network policies, so that a break-in here does not reach other services in the homelab.
- Do not expose motionEye or the cameras directly to the internet.
- Tokens for boxes elsewhere are unique per box, stored hashed, and replaceable.
- Camera passwords are stored encrypted in the database, and only the encryption key is a cluster secret. Back up the key separately, since the passwords cannot be read without it.
- A saved password for a camera or the mail server is never sent back to the browser, not even to the admin. It can only be replaced, and is not used for another machine than the one it was saved for.
- Only accept `rtsp://` and `rtsps://` camera addresses, so the form cannot be used to reach other services in the homelab.
- MediaMTX's control API can show camera addresses with passwords. Allow only Serverpod to reach it.
- Limit login attempts per visitor, since the admin page is reachable from the internet. A limit per email alone lets a stranger lock the admin out. What is still worth knowing is in [SECURITY.md](SECURITY.md).
- The admin login is set with the secrets `adminEmail` and `adminPassword`. Changing them and restarting replaces the login and signs the old one out. The admin can also change the password on the admin page. The server remembers a hash of the last `adminPassword` it used (`admin_login`), so a restart only replaces the chosen password when the secret is new.
- Sign-in is kept in a cookie that scripts cannot read. Production needs `authCookie` and `allowedOrigins` in `config/production.yaml`.
- Do not route `/internal/*` in Traefik. Keep secrets out of git.
- Never publish exact box locations. Show a rough area only.
- Audio should be off, since a microphone outdoors can pick up neighbours' conversations. MediaMTX cannot remove it. The server therefore gets only the picture from each camera with `ffmpeg` and passes it on, unless sound is turned on for that camera. That uses about 1 % of a CPU core and 55 MB per camera. It also means that the video stops for some seconds when the server restarts.
- Point cameras into the box. A camera that also covers people, a path or a neighbour's property brings in privacy rules; check Datatilsynet's guidance first.
- Do not open the box or adjust the camera during nesting. Everything must be fixable remotely, including restart and lighting.

## 10. Phases

Each phase ends with something that can be checked.

### Phase 0: prove the video path
- [x] `git init`
- [x] Run MediaMTX locally with a test video and watch it in a browser
- [ ] Stream from the real camera, indoors, at 15 cm in the dark
- [ ] Connect motionEye to the MediaMTX stream, if it is to keep running
- [ ] Confirm a public IP address (compare the router's WAN address with a "what is my IP" site)
- [ ] Run MediaMTX in k3s with the real camera
- [ ] Forward 80 and 443 to Traefik, and watch over mobile data
- [x] Simulate 50 viewers locally and check CPU
- [ ] Simulate 50 viewers over the internet line and check upload

**Done when:** the real camera is sharp in the dark, has run for 24 hours, and plays on a phone outside your network while 50 simulated viewers are watching.

**Results 2026-12-29**, on the development machine with the test video:

| Viewers | Traffic | Stalls |
|---|---|---|
| 1 | 2.2 Mbit/s | 0 |
| 50 | 108 Mbit/s | 0 |
| 150 | 325 Mbit/s | 0 |

MediaMTX and the test video encoder together used under half a CPU core and about 135 MB of memory. Each run measured 20 seconds and did not leave the machine, so the fibre line and router are not tested yet.

```bash
docker compose -f deploy/compose.yaml up -d     # start, then open http://127.0.0.1:8888/test/
dart tool/hls_load_test.dart http://127.0.0.1:8888/test/index.m3u8 50 20
docker compose -f deploy/compose.yaml down      # stop
```

### Phase 1: walking skeleton (done 2026-12-29)
- [x] Serverpod and Jaspr projects in one Dart workspace
- [x] `Birdhouse` and `Camera` models, first migration, test data
- [x] `birdhouse.list` shown in Jaspr, served by Serverpod through `SpaRoute`
- [x] HLS player component playing the test video, which reconnects by itself

**Done when:** one command starts the stack, and clicking a box plays video. Checked in Chrome with `tool/dev.sh`. Safari on a Mac was tested later, and iPhone and iPad in Apple's simulator (27.3).

### Phase 2: first release, with admin page
- [x] Close public sign-up: the template lets anyone register an account
- [x] One admin account, created on the server without an email service, and a sign-in page in Jaspr
- [x] Admin page: add, edit, pause and remove boxes and cameras, with a test picture before saving
- [x] Encrypted camera passwords, and the job that keeps MediaMTX in sync with the database
- [x] The MediaMTX permission route
- [x] Online status with live updates (also when pictures are deleted, so that open pages stop showing them), automatic reconnect, clear "offline" state with last picture
- [x] Still picture job with thumbnails and automatic clean-up
- [x] Picture gallery under the player: last 20 and last 5 hours, where the admin can delete pictures
- [x] Try it with a real camera: a Reolink works. Its main stream measured about 8.5 Mbit/s (2560×1920, with sound), so lower that before going online
- [ ] Camera tokens, if any box is elsewhere
- [x] Image build in GitHub Actions, for amd64
- [ ] Manifests in `deploy/k8s`, HTTPS, database backup
- [x] Alert when a camera is offline for more than 10 minutes, and when the disk is filling up

**Done when:** a camera added on the admin page is live without editing any file and is still there after MediaMTX restarts, the admin functions refuse anyone who is not an admin, a public box is live on a real address, the stream of a box marked private is refused, and pulling the camera's power shows "offline" within 30 seconds and recovers by itself.

**Checked 2026-12-29** in Chrome on the development machine, with a test camera that has a login: everything above except the real address. A frozen camera showed as offline after 19 seconds, and the video came back by itself.

### Phase 3: motion detection
- [x] Detector with start, end and light-change rules, tested on a clip from a real camera
- [ ] Tune it inside the real nest box
- [x] Motion events and motion pictures, "Movement now" on the page, and the "Only motion" choice
- [x] Sensitivity and on/off per camera on the admin page
- [ ] Compare with motionEye for a week

**Done when:** over 24 hours with the real camera, an empty box gives no more than a couple of false alarms, test movements are all found, and a full day of activity stays within the picture limits.

### Phase 4: accounts and private boxes
- [ ] Accounts for other users (needs an email provider for codes)
- [x] The admin can see private boxes, with short-lived addresses for files and video
- [ ] Invited viewers
- [ ] Admin page for invited viewers

**Done when:** tests confirm that a stranger cannot reach a private box through the API, the snapshots or the stream.

### Phase 5: history
- [x] Daily time-lapse, and an activity chart per day from the motion events
- [x] A diary for each box: first egg, hatching, the young leaving
- [x] A short video clip of each movement, chosen for each box
- [x] Links to a box show its name and newest picture in Messenger, Facebook and others

### Phase 6 (optional): Flutter apps
- [ ] Create `fuglekasse_flutter` and add it to the workspace
- [ ] Box list and player for Android and iOS, using the existing client
- [ ] Push notifications ("box is active", "camera offline")

Worth doing mainly for notifications. The web app already works on phones and can be added to the home screen.

### Phase 7: look for movement in a smaller video
Most cameras also send a small video, often called the substream, for example 640×360. The detector only needs a picture that is 320 pixels wide, but until now it decoded the large video. That was nearly all of the 27 % of a CPU core that one camera used in the test in section 5.

- [x] Measure first: CPU and memory for one camera with the large and the small video, on the same machine. See below
- [x] Let the admin fill in the small video in the form of the camera. **Find video** suggests the smallest one that is at least 320 pixels wide, and **Test the connection** tries both
- [x] Save its address with the camera. The login is the same, and it must be on the same machine as the large video, so that the saved password is not sent elsewhere
- [x] Read it straight from the camera, and not through MediaMTX as first planned. Nobody else needs it, and then there is nothing to hide from visitors
- [x] Use the large video for live video, clips and all pictures, as now
- [x] Use the large video for the detector when the camera has no small one, or when the small one does not work. Show in the form which one is used
- [x] Check the sensitivity with test videos: the same limit fits both, also with much noise
- [x] Try it with real cameras: with two of them, the processor use of the whole LXC container went from 12 % to 3–4 %
- [ ] Check false alarms at night, and the pictures of movement, with the real cameras

**Measured 2027-01-01** with version 0.18.0 and test videos in the two formats the Reolink has, 2560×1920 at 30 pictures per second (8.5 Mbit/s) and 640×480 at 15 (0.5 Mbit/s):

| What | One CPU core | Memory |
|---|---|---|
| Detector with the large video, as before | 22.7 % | 96 MB |
| Detector with the small video | 1.8 % | 25 MB |
| Only the whole pictures (key frames) of the large video, one every 2 seconds | 3.0 % | 66 MB |

Both detectors saw the same movement, with the same numbers. With much more noise, neither gave a false alarm, and both found a thing of 0.5 % of the picture each time it moved.

**Pictures of movement:** the last row is how they are made now. Together with the small video it used 4.8 %, about a fifth of before. It is only done when the box saves pictures or clips of movement. A picture is ready 0.04 seconds after its key frame, both in H.264 and H.265.

**Known limit:** if the camera uses B-frames, the picture comes one key frame late and can be from before the movement. Cameras seldom use them, since they also delay the live video.

**Done when:** a camera with a small video uses clearly less CPU than before, test movements are still found, an empty box gives no more false alarms than with the large video, and pictures of movement are as sharp as now and show what moved.

## 11. Main risks

| Risk | What to do |
|---|---|
| Hardware is not ready before nesting season | Do phase 0 first, order parts now, record locally if needed |
| Blurry or overexposed picture at close range | Test at the real distance in the dark, and dim the LEDs |
| No public IP address on the fibre line | Check in phase 0. Ask the provider, or use a small VPS as entry point |
| More viewers than the line can carry | Alert on outgoing traffic, then lower the bitrate or add a CDN |
| Home power or internet outage takes the site down | Accept it for a hobby project |
| Weak Wi-Fi at the box | Measure before mounting, lower the bitrate, use Ethernet/PoE or SRT |
| A new version of a dependency breaks Serverpod | Commit `pubspec.lock`. `postgres` is held below 3.9.0, because that version breaks migrations in Serverpod 4.2.0 |
| Jaspr is pre-1.0 and may have breaking changes | Pin exact versions, and keep API and player logic out of the UI components |
| Disk fills with recordings and pictures | Automatic deletion from day one, plus a disk space alert |
| Too many false motion alarms in infrared light | Tune on real clips, adjust per camera, keep motionEye until it works well |

## 12. Decide first

1. Nest boxes or indoor cages? (assumption 1)
2. Is there power and network at the box? This decides the hardware.
3. Public, private, or both in the first release? The plan assumes one public box first.
4. Is the motionEye camera an IP camera or a USB camera passed through to the LXC container?
5. Is the box on the same network as the cluster? (assumption 6)
6. The cluster: CPU type of the nodes, storage, cert-manager, and is anything like Argo CD or Flux in use?

**Next step:** phase 0. It needs almost no code and answers the questions most likely to change this plan.

## References

- [Serverpod: single-page apps](https://docs.serverpod.dev/concepts/web-server/single-page-apps) · [streaming](https://docs.serverpod.dev/concepts/endpoints-and-apis/streaming) · [authentication](https://docs.serverpod.dev/concepts/authentication/setup)
- [Jaspr docs](https://docs.jaspr.site) · [jaspr_serverpod](https://pub.dev/packages/jaspr_serverpod) (not compatible, see section 3)
- MediaMTX: [authentication](https://github.com/bluenviron/mediamtx/blob/v1.23.0/docs/2-features/05-authentication.md) · [Raspberry Pi cameras](https://github.com/bluenviron/mediamtx/blob/v1.23.0/docs/3-publish/14-raspberry-pi-cameras.md) · [scaling with a CDN](https://github.com/bluenviron/mediamtx/blob/v1.23.0/docs/2-features/18-scalability.md#cdn) · [WebRTC connectivity](https://github.com/bluenviron/mediamtx/blob/v1.23.0/docs/2-features/25-webrtc-specific-features.md)
- Price: [bunny.net CDN](https://bunny.net/pricing/cdn/)
