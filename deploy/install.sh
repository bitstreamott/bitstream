#!/usr/bin/env bash
# Bitstream installer for Ubuntu 22.04 / 24.04 and Debian 12, amd64 or arm64.
# Ubuntu 26.04 is accepted but not tested yet.
#
#   curl -fsSL https://raw.githubusercontent.com/bitstreamott/bitstream/main/deploy/install.sh | sudo bash
#
# It installs the panel and opens its setup wizard. Everything else (database,
# Redis, streaming on this server, firewall, Cloudflare, more servers) is chosen
# and installed from the wizard. On a server that is already installed it
# upgrades Bitstream and changes no other Bitstream setting.
#
# Before anything else it updates the system packages (apt-get upgrade). It never
# moves the server to a new Ubuntu or Debian release.
#
# Options:
#   --version v1.2.0   install this release instead of the latest
#   --dry-run          print what would be downloaded and done, change nothing
#   -h, --help         this help
set -euo pipefail

PREFIX=/opt/bitstream
REPO=bitstreamott/bitstream
VERSION=""
DRY_RUN=0

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

while [ $# -gt 0 ]; do
  case "$1" in
    --version) VERSION="${2:-}"; [ -n "$VERSION" ] || die "--version needs a release, like v1.2.0"; shift ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help) sed -n '2,14p' "$0" 2>/dev/null | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) die "unknown option $1. Only --version and --dry-run exist: the rest is set up in the panel." ;;
  esac
  shift
done

ARCH=$(dpkg --print-architecture 2>/dev/null || uname -m)
case "$ARCH" in x86_64) ARCH=amd64 ;; aarch64) ARCH=arm64 ;; esac

# The tag behind "latest", so the panel and the node bundle know their version.
if [ -z "$VERSION" ]; then
  VERSION=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$REPO/releases/latest" | sed -n 's#.*/tag/##p')
  [ -n "$VERSION" ] || die "cannot find the latest release of $REPO"
fi
# BS_RELEASE_BASE: internal, for tests against a local copy of a release.
BASE=${BS_RELEASE_BASE:-https://github.com/$REPO/releases/download/$VERSION}
BINS="bs-control bs-setupd bs-node bs-edge"
ASSETS="SHA256SUMS bitstream-deploy.tar.gz bitstream-web.tar.gz"
for b in $BINS; do ASSETS="$ASSETS $b-linux-$ARCH"; done

INSTALLED=0
[ -f "$PREFIX/etc/control.env" ] && grep -q '^BS_DATABASE_URL=.' "$PREFIX/etc/control.env" && INSTALLED=1

if [ "$DRY_RUN" = 1 ]; then
  echo "First: apt-get update and apt-get upgrade (system packages, same release)."
  echo "Release $VERSION for $ARCH:"
  for f in $ASSETS; do echo "  $BASE/$f"; done
  if [ "$INSTALLED" = 1 ]; then echo "This server is set up: the files above replace the installed ones, then the services restart."
  else echo "Then: panel and setup helper under $PREFIX, setup wizard on port 8080."; fi
  exit 0
fi

[ "$(id -u)" -eq 0 ] || die "run as root (sudo)"
. /etc/os-release
case "${ID}:${VERSION_ID}" in
  ubuntu:22.04|ubuntu:24.04|debian:12) ;;
  ubuntu:26.04) warn "Ubuntu 26.04 is not tested yet. For a server with real clients, use Ubuntu 24.04." ;;
  *) die "unsupported system ${PRETTY_NAME:-unknown}. Bitstream runs on Ubuntu 22.04, Ubuntu 24.04 or Debian 12." ;;
esac
case "$ARCH" in amd64|arm64) ;; *) die "unsupported architecture $ARCH (amd64 or arm64)" ;; esac
command -v curl >/dev/null && command -v systemctl >/dev/null || die "curl and systemd are needed"

# --- system update ----------------------------------------------------------------
# Security fixes first. Only packages of this release: a release upgrade
# (do-release-upgrade) can break a server and is left to the owner.

log "updating system packages (this can take a few minutes)"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq || die "apt-get update failed. Check the server's internet and apt sources."
apt-get -y -qq -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold upgrade >/dev/null ||
  die "apt-get upgrade failed. Run it by hand to see why: apt-get upgrade"
[ -f /var/run/reboot-required ] && warn "the update needs a reboot. Bitstream works now; reboot when it suits you."

# --- download and check ----------------------------------------------------------

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
log "downloading Bitstream $VERSION ($ARCH)"
curl -fsSL --retry 3 -o "$TMP/SHA256SUMS" "$BASE/SHA256SUMS" || die "cannot download $BASE/SHA256SUMS (does release $VERSION exist?)"
grep -q "bs-setupd-linux-$ARCH" "$TMP/SHA256SUMS" ||
  die "release $VERSION is older than the panel installer. Install a newer release with --version."
for f in $ASSETS; do
  [ "$f" = SHA256SUMS ] && continue
  curl -fsSL --retry 3 -o "$TMP/$f" "$BASE/$f" || die "cannot download $BASE/$f"
  sum=$(awk -v f="$f" '$2 == f || $2 == "*"f {print $1}' "$TMP/SHA256SUMS")
  [ -n "$sum" ] || die "$f is not listed in SHA256SUMS"
  echo "$sum  $TMP/$f" | sha256sum -c --quiet - || die "checksum mismatch for $f"
done
log "checksums OK"

# The whole release stays in dist: the wizard installs from it, never from a URL.
D=$PREFIX/dist
rm -rf "$D.new"
install -d -m 0755 "$PREFIX" "$D.new/bin" "$D.new/web"
for b in $BINS; do install -m 0755 "$TMP/$b-linux-$ARCH" "$D.new/bin/$b"; done
tar -xzf "$TMP/bitstream-web.tar.gz" -C "$D.new/web"
tar -xzf "$TMP/bitstream-deploy.tar.gz" -C "$D.new"
echo "$VERSION" >"$D.new/VERSION"
chmod -R a+rX,go-w "$D.new"
rm -rf "$D"; mv "$D.new" "$D"

# --- already set up: upgrade and stop ---------------------------------------------------

if [ "$INSTALLED" = 1 ]; then
  role=control
  [ -f /etc/systemd/system/bs-node.service ] && role=both
  fw=rules
  command -v ufw >/dev/null && ufw status 2>/dev/null | grep -q "Status: active" && fw=on
  [ -f /etc/systemd/system/bs-lockdown.timer ] || fw=off
  log "upgrading this server (role $role)"
  bash "$D/deploy/bs-provision.sh" --role "$role" -y --firewall "$fw" --binaries "$D/bin"
  install -m 0755 "$D/bin/bs-setupd" "$PREFIX/bin/bs-setupd"
  install -m 0644 "$D/deploy/systemd/bs-setupd.service" /etc/systemd/system/
  systemctl daemon-reload && systemctl enable bs-setupd >/dev/null 2>&1 && systemctl restart bs-setupd
  log "done: Bitstream $VERSION"
  exit 0
fi

# --- first install: the panel in setup mode -------------------------------------------

getent group bitstream >/dev/null || groupadd --system bitstream
if ! id bs-control >/dev/null 2>&1; then
  useradd --system --home-dir "$PREFIX" --no-create-home --shell /usr/sbin/nologin --user-group bs-control
fi
usermod -a -G bitstream bs-control
install -d -m 0755 "$PREFIX/bin"
install -d -m 0750 -o root -g bitstream "$PREFIX/etc" "$PREFIX/data"
install -d -m 1770 -o root -g bitstream "$PREFIX/logs"
install -d -m 0700 -o bs-control -g bs-control "$PREFIX/data/control"
for b in bs-control bs-setupd; do install -m 0755 "$D/bin/$b" "$PREFIX/bin/$b"; done
rm -rf "$PREFIX/web"; cp -r "$D/web" "$PREFIX/web"

# No database yet: bs-control starts in setup mode and serves only the wizard.
f=$PREFIX/etc/control.env
if [ ! -f "$f" ]; then
  cat >"$f" <<EOF
BS_SETUP_MODE=1
BS_DATA_DIR=$PREFIX/data/control
BS_HTTP_LISTEN=:8080
BS_HTTP_SPA_DIR=$PREFIX/web
EOF
fi
chown root:root "$f"; chmod 0600 "$f"

install -m 0644 "$D/deploy/systemd/bs-control.service" "$D/deploy/systemd/bs-setupd.service" /etc/systemd/system/
systemctl daemon-reload
systemctl enable bs-setupd bs-control >/dev/null 2>&1
systemctl restart bs-setupd bs-control

# --- how to continue ------------------------------------------------------------------

for _ in $(seq 1 30); do [ -s "$PREFIX/data/control/setup.code" ] && break; sleep 1; done
host=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for (i=1;i<NF;i++) if ($i=="src") {print $(i+1); exit}}')
host=${host:-$(hostname -f)}
echo
log "Bitstream $VERSION is installed. Finish in the panel:"
echo "   Open:        http://${host}:8080/setup"
if [ -s "$PREFIX/data/control/setup.code" ]; then
  echo "   Setup code:  $(cat "$PREFIX/data/control/setup.code")"
else
  warn "the panel did not start yet. See: journalctl -u bs-control -n 50"
fi
echo "   The wizard installs the database, protects the server and teaches you the panel."
echo "   Get your free license key first: https://bitstreamott.com/get-license"
echo
echo "   The panel has no HTTPS yet. For a safer setup, open it through an SSH tunnel:"
echo "     ssh -L 8080:127.0.0.1:8080 root@${host}   then   http://127.0.0.1:8080/setup (no code needed)"
