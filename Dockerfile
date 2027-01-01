# The server with the web app in it. README.md explains how to run it.
FROM dart:3.14.5 AS build
RUN dart pub global activate jaspr_cli 0.23.5
ENV PATH="$PATH:/root/.pub-cache/bin"
WORKDIR /src

# Packages are only fetched again when these files change.
COPY pubspec.yaml pubspec.lock ./
COPY fuglekasse_client/pubspec.yaml fuglekasse_client/
COPY fuglekasse_server/pubspec.yaml fuglekasse_server/
COPY fuglekasse_web/pubspec.yaml fuglekasse_web/
RUN dart pub get --enforce-lockfile

COPY . .
RUN tool/build_web.sh
RUN cd fuglekasse_server && dart build cli --target bin/main.dart --output /out

# ffmpeg takes the pictures and looks for movement.
FROM debian:trixie-slim AS ffmpeg
COPY tool/build_ffmpeg.sh /
RUN /build_ffmpeg.sh

FROM debian:trixie-slim
RUN --mount=from=ffmpeg,source=/out,target=/ffmpeg apt-get update \
  && apt-get install -y --no-install-recommends ca-certificates /ffmpeg/ffmpeg.deb \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY --from=build /out/bundle/ ./
COPY --from=build /src/fuglekasse_server/config/ config/
COPY --from=build /src/fuglekasse_server/migrations/ migrations/
COPY --from=build /src/fuglekasse_server/web/ web/
# Not used in Docker. An LXC container gets everything from this image, see lxc.sh.
COPY manage.sh lxc.sh lxc/
COPY deploy/ lxc/deploy/

# Mount a folder at /bilder, or the pictures are lost with the container. The
# server runs as user 1000, which must be able to write there.
RUN install -d -o 1000 -g 1000 /bilder
USER 1000:1000
ENV PICTURE_DIR=/bilder \
  SERVERPOD_RUN_MODE=production \
  SERVERPOD_APPLY_MIGRATIONS=true

# 8080 is the API and 8082 the web app. Serverpod's Insights, on 8081, should
# not be reachable from outside.
EXPOSE 8080 8082
ENTRYPOINT ["/app/bin/main"]
