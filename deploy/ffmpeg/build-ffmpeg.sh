#!/usr/bin/env bash
# Builds a lean ffmpeg/ffprobe for copy-only use (no encoders) from source.
# Used when no working prebuilt binary exists for a version (e.g. 4.4: the
# public static 4.4 builds segfault on MPEG-TS input on current kernels/glibc).
#
#   build-ffmpeg.sh <version> [prefix] [sha256 of the source]
#   build-ffmpeg.sh 4.4.5 /opt/bitstream/ffmpeg/4.4
#
# Needs: build-essential nasm pkg-config libssl-dev (installed if missing on apt systems).
set -euo pipefail
VER="${1:?version, e.g. 4.4.5}"
PREFIX="${2:-/opt/bitstream/ffmpeg/${VER%.*}}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

if command -v apt-get >/dev/null; then
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq build-essential nasm pkg-config libssl-dev curl xz-utils >/dev/null
fi

curl -sSLf "https://ffmpeg.org/releases/ffmpeg-${VER}.tar.xz" -o "$WORK/src.tar.xz"
[ -z "${3:-}" ] || echo "$3  $WORK/src.tar.xz" | sha256sum -c --quiet -
tar -xJf "$WORK/src.tar.xz" -C "$WORK"
cd "$WORK/ffmpeg-${VER}"

# Copy mode only needs demuxers/muxers/parsers/bsfs/protocols. A few decoders
# stay so probing can read resolution, profiles and audio layout.
./configure --prefix="$PREFIX" --disable-debug --disable-doc --disable-ffplay \
  --disable-autodetect --enable-openssl --enable-version3 \
  --disable-encoders --disable-decoders --disable-hwaccels --disable-filters --disable-devices \
  --enable-decoder=h264,hevc,mpeg2video,mpeg4,aac,aac_latm,ac3,eac3,mp2,mp3,opus,dvb_subtitle,dvb_teletext \
  --enable-filter=aresample,anull,null,concat,copy,scale \
  --enable-encoder=aac \
  >/dev/null
make -j"$(nproc)" >/dev/null 2>&1
make install >/dev/null
"$PREFIX/bin/ffmpeg" -hide_banner -version | head -1
