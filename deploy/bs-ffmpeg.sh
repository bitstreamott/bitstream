#!/usr/bin/env bash
# Installs the ffmpeg builds of ffmpeg-manifest.json, each in its own folder.
# bs-provision.sh sources this file. Run on its own it is the root helper of
# bs-node-ffmpeg.service: bs-node (unprivileged) leaves ffmpeg-request.json in
# the tune directory, this installs (or, with "remove", deletes) that version and writes ffmpeg-status.json.
# Only versions of the manifest are accepted. Running channels are not touched.
#
#   bs-ffmpeg.sh [DIR]        DIR defaults to /opt/bitstream/data/tune

ffmpeg_install() {
  local v=$1 dest=$PREFIX/ffmpeg/$1
  if [ "$FFMPEG_FORCE" = 0 ] && [ -x "$dest/bin/ffmpeg" ] && "$dest/bin/ffmpeg" -hide_banner -version >/dev/null 2>&1; then
    log "ffmpeg $v already installed ($("$dest/bin/ffmpeg" -hide_banner -version | head -1 | cut -d' ' -f3))"
    return 0
  fi
  local entry url layout sum sumurl file
  entry=$(jq -c --arg v "$v" --arg a "$ARCH" '.builds[] | select(.version == $v) | {layout, b: .[$a]}' "$MANIFEST")
  [ -n "$entry" ] || die "ffmpeg $v is not in $MANIFEST"
  layout=$(jq -r '.layout' <<<"$entry")
  if [ "$layout" = source ]; then
    # No prebuilt binary that works (see build-ffmpeg.sh); compile a lean copy-only build.
    local srcver srcsum
    srcver=$(jq -r --arg v "$v" '.builds[] | select(.version == $v) | .source_version' "$MANIFEST")
    srcsum=$(jq -r --arg v "$v" '.builds[] | select(.version == $v) | .source_sha256 // empty' "$MANIFEST")
    log "building ffmpeg $srcver from source (a few minutes)"
    rm -rf "$dest.new"
    bash "$(dirname "$MANIFEST")/ffmpeg/build-ffmpeg.sh" "$srcver" "$dest.new" "$srcsum" >/dev/null || die "ffmpeg $v build failed"
    rm -rf "$dest.old"; [ -d "$dest" ] && mv "$dest" "$dest.old"
    mv "$dest.new" "$dest"; rm -rf "$dest.old"; chmod -R a+rX "$dest"
    return 0
  fi
  url=$(jq -r '.b.url // empty' <<<"$entry")
  sum=$(jq -r '.b.sha256 // empty' <<<"$entry"); sumurl=$(jq -r '.b.sha256_url // empty' <<<"$entry")
  [ -n "$url" ] || die "ffmpeg $v has no $ARCH build in the manifest"
  file=$(basename "$url")
  log "downloading ffmpeg $v ($file)"
  curl -fL --retry 3 -sS -o "$TMP/$file" "$url"
  if [ -z "$sum" ] && [ -n "$sumurl" ]; then
    sum=$(curl -fsSL --retry 3 "$sumurl" | awk -v f="$file" '$2 == f || $2 == "*"f {print $1}')
  fi
  if [ -n "$sum" ]; then
    echo "$sum  $TMP/$file" | sha256sum -c --quiet - || die "checksum mismatch for $file"
  else
    warn "no checksum published for $file; installed unverified"
  fi
  local x="$TMP/ff-$v"; rm -rf "$x"; mkdir -p "$x"
  tar -xJf "$TMP/$file" -C "$x" --strip-components=1
  if [ "$layout" = flat ]; then mkdir -p "$x/bin"; mv "$x/ffmpeg" "$x/ffprobe" "$x/bin/"; fi
  "$x/bin/ffmpeg" -hide_banner -version >/dev/null || die "ffmpeg $v does not run on this host"
  # Swap in place so a running node never sees a half-extracted build.
  rm -rf "$dest.new" "$dest.old"; mv "$x" "$dest.new"
  [ -d "$dest" ] && mv "$dest" "$dest.old"
  mv "$dest.new" "$dest"; rm -rf "$dest.old" "$TMP/$file"
  chmod -R a+rX "$dest"
}

# Never the last one. A channel that runs keeps the program it opened.
ffmpeg_remove() {
  local v=$1 other
  for other in "$PREFIX"/ffmpeg/*/bin/ffmpeg; do
    [ "$other" = "$PREFIX/ffmpeg/$v/bin/ffmpeg" ] && continue
    case $other in *.new/*|*.old/*) continue ;; esac
    [ -x "$other" ] && { rm -rf "${PREFIX:?}/ffmpeg/$v"; return 0; }
  done
  die "ffmpeg $v is the only one on this server"
}

[ "${BASH_SOURCE[0]}" = "$0" ] || return 0

set -euo pipefail
umask 022
PREFIX=${PREFIX:-/opt/bitstream}
DIR=${1:-$PREFIX/data/tune}
MANIFEST=$(cd "$(dirname "$0")" && pwd)/ffmpeg-manifest.json
FFMPEG_FORCE=0
case "$(uname -m)" in x86_64) ARCH=amd64 ;; aarch64|arm64) ARCH=arm64 ;; *) ARCH=unknown ;; esac
WHY="the installer stopped"
log() { printf '==> %s\n' "$*"; }
die() { WHY=$*; printf 'error: %s\n' "$*" >&2; exit 1; }
warn() { die "$*"; } # here a build without a checksum is not installed

# bs-node can write in DIR: a new file moved into place never follows a link
# left there, and the sticky bit keeps bs-node from replacing the result.
status() {
  local t; t=$(mktemp "$DIR/.ffmpeg-status.XXXXXX")
  jq -nc --arg v "$V" --arg s "$1" --arg e "${2:-}" '{version: $v, state: $s, error: $e, at: (now | todate)}' >"$t"
  chmod 0644 "$t"; mv -fT "$t" "$DIR/ffmpeg-status.json"
}

REQ=$DIR/ffmpeg-request.json
[ -f "$REQ" ] && [ ! -L "$REQ" ] || exit 0
V=$(head -c 4096 "$REQ" | jq -r '.version | strings' 2>/dev/null) || V=""
if ! [[ $V =~ ^[0-9]{1,2}\.[0-9]{1,2}$ ]] || ! jq -e --arg v "$V" 'any(.builds[]; .version == $v)' "$MANIFEST" >/dev/null; then
  V=""; status error "this version is not in the list"; exit 1
fi
TMP=$(mktemp -d)
trap 'rc=$?; rm -rf "$TMP"; [ $rc = 0 ] || { rm -rf "$PREFIX/ffmpeg/$V.new"; status error "$WHY"; }' EXIT
status running
if jq -e '.remove == true' "$REQ" >/dev/null 2>&1; then
  ffmpeg_remove "$V"
else
  WHY="the download or the build of ffmpeg $V failed"
  ffmpeg_install "$V"
fi
status done
