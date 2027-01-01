#!/usr/bin/env bash
# Builds an ffmpeg with only what the server needs, as a package for Debian in
# /out. Used by the Dockerfile. Debian's own package has hundreds of formats, and
# brings about 200 other packages.
#
# The source comes from Debian, with its security fixes. The package keeps the name
# and version, so that programs that look for known weaknesses recognise it.
set -euo pipefail

sed -i 's/^Types: deb$/Types: deb deb-src/' /etc/apt/sources.list.d/debian.sources
apt-get update
apt-get install -y --no-install-recommends \
  build-essential ca-certificates dpkg-dev libssl-dev nasm pkg-config
mkdir -p /build /out
cd /build
apt-get source ffmpeg
cd ffmpeg-*/

# What the server asks ffmpeg to do is in lib/src/cameras, clips and motion.
# shellcheck disable=SC2054 # The commas belong to configure.
parts=(
  # Cameras, also encrypted (rtsps), the pipes to and from the server, and the
  # files with video clips.
  --enable-protocol=pipe,tcp,tls,rtp,udp,file
  --enable-demuxer=concat,rtsp,mjpeg,mov
  --enable-parser=h264,hevc,mjpeg,aac
  --enable-decoder=h264,hevc,mjpeg
  --enable-bsf=h264_mp4toannexb,hevc_mp4toannexb,extract_extradata
  # Pictures, video clips, video without sound, and measuring movement.
  --enable-encoder=mjpeg,wrapped_avframe
  --enable-muxer=mjpeg,mp4,rtsp,framecrc,null
  --enable-filter=scale,fps,split,gblur,format,tblend,lut,signalstats,metadata
)
if ! ./configure --prefix=/usr --disable-everything --disable-autodetect \
  --disable-doc --disable-debug --disable-ffplay --disable-ffprobe \
  --enable-version3 --enable-openssl --enable-pic \
  --extra-cflags='-fstack-protector-strong -D_FORTIFY_SOURCE=3' \
  --extra-ldflags='-Wl,-z,relro,-z,now' --extra-ldexeflags=-pie \
  "${parts[@]}"; then
  tail -n 30 ffbuild/config.log
  exit 1
fi
make -j"$(nproc)" ffmpeg

# configure only warns about names it does not know, so check that all is there.
for part in "${parts[@]}"; do
  kind=${part#--enable-}
  kind=${kind%%=*}
  for name in $(tr , ' ' <<< "${part#*=}"); do
    if ! grep -qx "#define CONFIG_${name^^}_${kind^^} 1" config_components.h; then
      echo "ffmpeg was built without the $kind $name" >&2
      exit 1
    fi
  done
done

package=/build/package
install -Ds ffmpeg "$package/usr/bin/ffmpeg"
install -Dm644 debian/copyright "$package/usr/share/doc/ffmpeg/copyright"
mkdir "$package/DEBIAN"
cat > "$package/DEBIAN/control" <<END
Package: ffmpeg
Version: $(dpkg-parsechangelog -S Version)+fuglekasse
Architecture: $(dpkg --print-architecture)
Maintainer: Fuglekasse <https://github.com/grotan1/fuglekasse>
Depends: $(dpkg-shlibdeps -O ffmpeg | sed 's/^shlibs:Depends=//')
Description: ffmpeg with only what Fuglekasse needs
END
dpkg-deb --root-owner-group --build "$package" /out/ffmpeg.deb
