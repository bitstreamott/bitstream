#!/usr/bin/env bash
# Bitstream provisioning for Ubuntu 22.04 / 24.04 and Debian 12. INTERNAL: people
# run deploy/install.sh, which installs the panel; the setup wizard then runs this
# script through bs-setupd (database, Redis, this server as a node, firewall), and
# the panel runs it over SSH on new nodes. Every run is safe to repeat.
#
#   sudo ./bs-provision.sh --role both                      control + node on one host
#   sudo ./bs-provision.sh --role control
#   sudo ./bs-provision.sh --node --join <token> --control https://panel.example.com:8443 [--domain edge1.example.com]
#   sudo ./bs-provision.sh --role proxy --join <token> --control https://panel.example.com:8443   proxy edge (no ffmpeg)
#   sudo ./bs-provision.sh --role edge --join <token> --control https://control.example.com:8443   panel proxy (bs-edge only)
#   sudo ./bs-provision.sh --role license                   platform license server (not for panel owners)
#   ./bs-provision.sh --dry-run --version v1.2.0             print the release asset URLs and exit
#
# Binaries, the web panel and the deploy files come from the GitHub Releases of
# bitstreamott/bitstream (latest, or --version), checked against SHA256SUMS.
# --binaries DIR or --release-url TARBALL use local or other builds instead.
# Safe to run again: secrets are kept, configs are updated in place, existing
# Postgres/Redis/ffmpeg installs are reused.
set -euo pipefail

PREFIX=/opt/bitstream
ROLE=""
JOIN_TOKEN=""
CONTROL_URL=""
FFMPEG_LIST=""          # empty = manifest default, "all", "none", or "4.4,8.1"
FFMPEG_FORCE=0
FIREWALL=on             # on | rules (add rules, do not enable ufw) | off
DO_SYSCTL=1
SKIP_BINARIES=0
BIN_DIR=""
RELEASE_URL=""
REPO=${BS_RELEASE_REPO:-bitstreamott/bitstream}
VERSION=""             # empty = latest release
DRY_RUN=0
MEMORY_MAX=""
PUBLIC_HOST=""
NODE_DOMAIN=""          # node: public domain viewers are sent to (--domain)
PORT_MBPS=""            # node: port speed of the hosting plan, for the capacity test (--port-mbps)
PG_PORT_OPT=""          # control: PostgreSQL port for a new local database (--pg-port)
ASSUME_YES=0
PROXY=0                 # --role proxy: a node without ffmpeg, tuned for many connections
# External services (control). Empty = local Postgres / Redis installed here.
# bs-setupd passes secrets in the environment, never on the command line.
DB_URL="${PROVISION_DB_URL:-}"; DB_DIRECT_URL="${PROVISION_DB_DIRECT_URL:-}"; DB_CA=""; PGBOUNCER=0
REDIS_ADDR=""; REDIS_USER=""; REDIS_PASSWORD="${PROVISION_REDIS_PASSWORD:-}"; REDIS_TLS=0; REDIS_CA=""
SPA_ORIGINS=""
FORCE_OS=0

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  sed -n '2,17p' "$0" 2>/dev/null | sed 's/^# \{0,1\}//'
  cat <<'EOF'

Options:
  --role control|node|both|license|proxy   what to install (asked when omitted on a terminal);
                                      proxy is a node that fronts other nodes: no ffmpeg, proxy tuning.
                                      The panel makes it a proxy from the join token (Servers > Add proxy).
                                      edge is a panel proxy (bs-edge): it hides the control IP behind
                                      Cloudflare. Only the binary and a unit: no ffmpeg, no database.
  --node                              same as --role node
  --join TOKEN --control URL          enroll this node with a control plane (URL of the 8443 node API)
  --ffmpeg LIST                       ffmpeg builds for nodes: "all", "none" or e.g. "4.4,7.1,latest"
                                      (default: the manifest "default" list); --ffmpeg-force re-downloads
  --firewall on|rules|off             ufw: enable with rules (default), only add rules, or leave alone
  --no-sysctl                         do not write /etc/sysctl.d/90-bitstream.conf
  --binaries DIR                      where bs-control, bs-node, bs-license are (default: <release>/bin)
  --skip-binaries                     do not copy binaries; start only what is already in /opt/bitstream/bin
  --version TAG                       release to install, like v1.2.0 (default: the latest release)
  --repo OWNER/NAME                   GitHub repository with the releases (default bitstreamott/bitstream)
  --dry-run                           print the release asset URLs it would fetch and exit
  --release-url URL                   download and use a release tarball instead (bin/, web/, deploy/)
  --memory-max SIZE                   systemd MemoryMax for bs-control and bs-node (e.g. 2G)
  --public-host HOST                  public name or IP of this host (default: detected primary IP)
  --domain NAME                       node: its public domain (e.g. edge1.example.com); asked on a terminal
  --port-mbps N                       node: port speed of the hosting plan in Mb/s, for the capacity test
  --pg-port N                         control: PostgreSQL port of a new install (default 12458; a PostgreSQL already here keeps its port)
  --db-url DSN                        control: external Postgres 14+ (sslmode=verify-full or require); default local
  --db-ca FILE                        CA bundle of the external Postgres (database.ca_file)
  --db-direct-url DSN                 direct Postgres URL for migrations and backups, when --db-url is a pooler
  --pgbouncer                         --db-url is PgBouncer in transaction pooling (exec_mode cache_describe)
  --redis-addr HOST:PORT              control: external Redis (default local, recommended: it is on the play path)
  --redis-user U --redis-password P   Redis ACL user and password
  --redis-tls [--redis-ca FILE]       TLS to Redis, optionally with a private CA
  --spa-origins LIST                  panel origins on another host, e.g. https://panel.example.com (Cloudflare Pages)
  --force-os                          try anyway on an untested distribution
  -y, --yes                           never ask
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --role) ROLE="${2:-}"; shift ;;
    --node) ROLE=node ;;
    --join) JOIN_TOKEN="${2:-}"; shift ;;
    --control) CONTROL_URL="${2:-}"; shift ;;
    --ffmpeg) FFMPEG_LIST="${2:-}"; shift ;;
    --ffmpeg-force) FFMPEG_FORCE=1 ;;
    --firewall) FIREWALL="${2:-}"; shift ;;
    --no-firewall) FIREWALL=off ;;
    --no-sysctl) DO_SYSCTL=0 ;;
    --binaries) BIN_DIR="${2:-}"; shift ;;
    --skip-binaries) SKIP_BINARIES=1 ;;
    --release-url) RELEASE_URL="${2:-}"; shift ;;
    --version) VERSION="${2:-}"; shift ;;
    --repo) REPO="${2:-}"; shift ;;
    --dry-run) DRY_RUN=1 ;;
    --memory-max) MEMORY_MAX="${2:-}"; shift ;;
    --public-host) PUBLIC_HOST="${2:-}"; shift ;;
    --domain) NODE_DOMAIN="${2:-}"; shift ;;
    --port-mbps) PORT_MBPS="${2:-}"; shift ;;
    --pg-port) PG_PORT_OPT="${2:-}"; shift ;;
    --db-url) DB_URL="${2:-}"; shift ;;
    --db-direct-url) DB_DIRECT_URL="${2:-}"; shift ;;
    --db-ca) DB_CA="${2:-}"; shift ;;
    --pgbouncer) PGBOUNCER=1 ;;
    --redis-addr) REDIS_ADDR="${2:-}"; shift ;;
    --redis-user) REDIS_USER="${2:-}"; shift ;;
    --redis-password) REDIS_PASSWORD="${2:-}"; shift ;;
    --redis-tls) REDIS_TLS=1 ;;
    --redis-ca) REDIS_CA="${2:-}"; shift ;;
    --spa-origins) SPA_ORIGINS="${2:-}"; shift ;;
    --force-os) FORCE_OS=1 ;;
    -y|--yes) ASSUME_YES=1 ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown option $1 (see --help)" ;;
  esac
  shift
done

# --- GitHub release assets -------------------------------------------------------
# Asset names carry no version, so releases/latest/download works:
#   bs-control-linux-ARCH, bs-node-linux-ARCH, bs-license-linux-ARCH, bs-edge-linux-ARCH,
#   bitstream-web.tar.gz (the SPA), bitstream-deploy.tar.gz (systemd units,
#   ffmpeg manifest and build script, this installer), SHA256SUMS.
release_base() {
  if [ -n "$VERSION" ]; then echo "https://github.com/$REPO/releases/download/$VERSION"
  else echo "https://github.com/$REPO/releases/latest/download"; fi
}
# release_assets ROLE ARCH: the files this role needs.
release_assets() {
  local r=$1 a=$2
  echo SHA256SUMS bitstream-deploy.tar.gz
  case "$r" in
    control) echo "bs-control-linux-$a" bitstream-web.tar.gz ;;
    node) echo "bs-node-linux-$a" ;;
    both) echo "bs-control-linux-$a" "bs-node-linux-$a" bitstream-web.tar.gz ;;
    license) echo "bs-license-linux-$a" ;;
    proxy) echo "bs-node-linux-$a" ;;
    edge) echo "bs-edge-linux-$a" ;;
    *) echo "bs-control-linux-$a" "bs-node-linux-$a" "bs-license-linux-$a" "bs-edge-linux-$a" bitstream-web.tar.gz ;;
  esac
}
# fetch_release DIR: download and verify the assets for $ROLE/$ARCH into DIR.
fetch_release() {
  local d=$1 base f sum
  base=$(release_base)
  mkdir -p "$d"
  log "downloading release ${VERSION:-latest} from github.com/$REPO"
  curl -fsSL --retry 3 -o "$d/SHA256SUMS" "$base/SHA256SUMS" || die "cannot download $base/SHA256SUMS (wrong --version?)"
  for f in $(release_assets "$ROLE" "$ARCH"); do
    [ "$f" = SHA256SUMS ] && continue
    curl -fsSL --retry 3 -o "$d/$f" "$base/$f" || die "cannot download $base/$f"
    sum=$(awk -v f="$f" '$2 == f || $2 == "*"f {print $1}' "$d/SHA256SUMS")
    [ -n "$sum" ] || die "$f is not listed in SHA256SUMS"
    echo "$sum  $d/$f" | sha256sum -c --quiet - || die "checksum mismatch for $f"
  done
  log "checksums OK"
}

if [ "$DRY_RUN" = 1 ]; then
  ARCH=$(dpkg --print-architecture 2>/dev/null || uname -m)
  case "$ARCH" in x86_64) ARCH=amd64 ;; aarch64) ARCH=arm64 ;; esac
  for f in $(release_assets "${ROLE:-all}" "$ARCH"); do echo "$(release_base)/$f"; done
  exit 0
fi

[ "$(id -u)" -eq 0 ] || die "run as root (sudo)"

# --- environment checks -------------------------------------------------------

# Read in a subshell: os-release sets VERSION, which would replace --version.
IFS='|' read -r ID VERSION_ID VERSION_CODENAME PRETTY_NAME <<<"$(. /etc/os-release; echo "${ID:-}|${VERSION_ID:-}|${VERSION_CODENAME:-}|${PRETTY_NAME:-}")"
case "${ID}:${VERSION_ID}" in
  ubuntu:22.04|ubuntu:24.04|debian:12) ;;
  ubuntu:26.04) warn "Ubuntu 26.04 is not tested yet" ;;
  *) [ "$FORCE_OS" = 1 ] || die "unsupported OS ${PRETTY_NAME:-unknown}; tested on Ubuntu 22.04/24.04 and Debian 12 (use --force-os to try)";;
esac
ARCH=$(dpkg --print-architecture)
case "$ARCH" in amd64|arm64) ;; *) die "unsupported architecture $ARCH" ;; esac
MEM_MB=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo)

if [ -n "$JOIN_TOKEN" ] && [ -z "$ROLE" ]; then ROLE=node; fi
if [ -z "$ROLE" ]; then
  if [ "$ASSUME_YES" = 0 ] && [ -r /dev/tty ]; then
    printf 'What should this server run?\n  1) control only (recommended for the main server)\n  2) node only\n  3) control + node on one server (test lab only)\n  4) license server (platform only)\nChoice [1]: '
    read -r c </dev/tty || c=1
    case "${c:-1}" in 1) ROLE=control ;; 2) ROLE=node ;; 3) ROLE=both ;; 4) ROLE=license ;; *) die "invalid choice" ;; esac
  else
    ROLE=both
  fi
fi
# A proxy is a node without ffmpeg: the join token tells the panel its role.
if [ "$ROLE" = proxy ]; then ROLE=node; PROXY=1; [ -n "$FFMPEG_LIST" ] || FFMPEG_LIST=none; fi
case "$ROLE" in control|node|both|license|edge) ;; *) die "--role must be control, node, both, license, proxy or edge" ;; esac
if [ "$ROLE" = both ]; then
  [ -n "${BS_FROM_WIZARD:-}" ] || warn "role 'both' is for a test lab: streaming load on this server slows the panel, and one failure stops everything. Use --role control plus separate nodes for customers."
fi
# Control: local or external Postgres and Redis (asked on a terminal, Enter keeps local).
if [ "$ROLE" = control ] && [ "$ASSUME_YES" = 0 ] && [ -r /dev/tty ] && [ -z "$DB_URL$REDIS_ADDR" ]; then
  printf 'External PostgreSQL URL (Enter for a local one on this server): ' >/dev/tty
  read -r DB_URL </dev/tty || DB_URL=""
  if [ -n "$DB_URL" ]; then
    printf 'CA file for it (Enter if none): ' >/dev/tty; read -r DB_CA </dev/tty || DB_CA=""
    printf 'Is that URL PgBouncer in transaction mode? [y/N]: ' >/dev/tty; read -r c </dev/tty || c=""
    case "$c" in y|Y) PGBOUNCER=1 ;; esac
    # Optional for a plain server. A Neon "-pooler" host derives its own.
    printf 'Direct PostgreSQL URL, for migrations and backups (Enter if none): ' >/dev/tty; read -r DB_DIRECT_URL </dev/tty || true
  fi
  printf 'External Redis host:port (Enter for a local one, recommended): ' >/dev/tty
  read -r REDIS_ADDR </dev/tty || REDIS_ADDR=""
  if [ -n "$REDIS_ADDR" ]; then
    printf 'Redis user (Enter if none): ' >/dev/tty; read -r REDIS_USER </dev/tty || true
    printf 'Redis password: ' >/dev/tty; read -rs REDIS_PASSWORD </dev/tty || true; echo >/dev/tty
    printf 'Use TLS for Redis? [y/N]: ' >/dev/tty; read -r c </dev/tty || c=""
    case "$c" in y|Y) REDIS_TLS=1 ;; esac
  fi
fi
case "$ROLE" in control|both) ;; *) [ -z "$DB_URL$REDIS_ADDR" ] || die "--db-url and --redis-addr are for --role control or both" ;; esac
# External services chosen on an earlier run stay external: a later run (this
# server becomes a node, firewall on) must not install a local copy.
EXT_DB=0; EXT_REDIS=0
cur_db=$(sed -n 's/^BS_DATABASE_URL=//p' "$PREFIX/etc/control.env" 2>/dev/null | tail -1 || true)
cur_redis=$(sed -n 's/^BS_REDIS_ADDR=//p' "$PREFIX/etc/control.env" 2>/dev/null | tail -1 || true)
# Local means the loopback address (password login) or the local socket (peer login).
if [ -n "$DB_URL" ] || { [ -n "$cur_db" ] && ! printf '%s' "$cur_db" | grep -qE '@127\.0\.0\.1:|host=/var/run/postgresql'; }; then EXT_DB=1; fi
if [ -n "$REDIS_ADDR" ] || { [ -n "$cur_redis" ] && [ "$cur_redis" != 127.0.0.1:6379 ]; }; then EXT_REDIS=1; fi
if [ "$PGBOUNCER" = 1 ] && [ -z "$DB_DIRECT_URL" ]; then die "--pgbouncer needs --db-direct-url (migrations take a session lock a transaction pooler cannot keep)"; fi
for f in "$DB_CA" "$REDIS_CA"; do [ -z "$f" ] || [ -r "$f" ] || die "cannot read $f"; done
has_role() { [ "$ROLE" = "$1" ] || { [ "$ROLE" = both ] && { [ "$1" = control ] || [ "$1" = node ]; }; }; }
if [ "$ROLE" = node ] && [ -n "$JOIN_TOKEN" ] && [ -z "$CONTROL_URL" ]; then die "--join needs --control <url>"; fi
# A node on its own machine: ask for its public domain (optional, Enter skips).
if [ "$ROLE" = node ] && [ -n "$JOIN_TOKEN" ] && [ -z "$NODE_DOMAIN" ] && [ "$ASSUME_YES" = 0 ] && [ -r /dev/tty ]; then
  printf 'Public domain of this server (like edge1.example.com, Enter to skip): ' >/dev/tty
  read -r NODE_DOMAIN </dev/tty || NODE_DOMAIN=""
fi
NODE_DOMAIN=$(printf '%s' "$NODE_DOMAIN" | tr 'A-Z' 'a-z' | sed 's/\.$//')
case "$PORT_MBPS" in ""|[1-9]|[1-9][0-9]|[1-9][0-9][0-9]|[1-9][0-9][0-9][0-9]|[1-9][0-9][0-9][0-9][0-9]|[1-9][0-9][0-9][0-9][0-9][0-9]) ;;
  *) die "--port-mbps must be a number of Mb/s, like 1000" ;;
esac
if [ -n "$NODE_DOMAIN" ] && ! printf '%s' "$NODE_DOMAIN" | grep -Eq '^([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z][a-z0-9-]*[a-z0-9]$'; then
  die "--domain $NODE_DOMAIN is not a domain like edge1.example.com (no http://, no port)"
fi
case "$FIREWALL" in on|rules|off) ;; *) die "--firewall must be on, rules or off" ;; esac

# --- source tree (release or checkout) ------------------------------------------

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
SRC=""
here="${BASH_SOURCE[0]:-}"
if [ -n "$here" ] && [ -f "$here" ] && [ -d "$(dirname "$here")/systemd" ]; then SRC="$(cd "$(dirname "$here")/.." && pwd)"; fi
if [ -n "$RELEASE_URL" ]; then
  log "downloading release $RELEASE_URL"
  curl -fsSL --retry 3 -o "$TMP/release.tar.gz" "$RELEASE_URL"
  mkdir -p "$TMP/release" && tar -xzf "$TMP/release.tar.gz" -C "$TMP/release"
  SRC=$(dirname "$(find "$TMP/release" -path '*/deploy/bs-provision.sh' | head -1)")/..
elif [ -z "$BIN_DIR" ] && [ "$SKIP_BINARIES" = 0 ]; then
  # Default: GitHub release assets, laid out like a release tarball in $TMP/gh.
  fetch_release "$TMP/dl"
  G=$TMP/gh; mkdir -p "$G/bin"
  for b in bs-control bs-node bs-license bs-edge; do
    [ -f "$TMP/dl/$b-linux-$ARCH" ] && install -m 0755 "$TMP/dl/$b-linux-$ARCH" "$G/bin/$b"
  done
  if [ -f "$TMP/dl/bitstream-web.tar.gz" ]; then mkdir -p "$G/web" && tar -xzf "$TMP/dl/bitstream-web.tar.gz" -C "$G/web"; fi
  # Deploy files from the same release, so units and binaries always match.
  tar -xzf "$TMP/dl/bitstream-deploy.tar.gz" -C "$G"
  SRC=$G
fi
[ -n "$SRC" ] && [ -d "$SRC/deploy/systemd" ] || die "cannot find deploy/systemd; run from a checkout of bitstreamott/bitstream or let the installer download a release"
SRC=$(cd "$SRC" && pwd)
[ -n "$BIN_DIR" ] || BIN_DIR="$SRC/bin"
MANIFEST="$SRC/deploy/ffmpeg-manifest.json"

if [ -z "$PUBLIC_HOST" ]; then
  PUBLIC_HOST=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for (i=1;i<NF;i++) if ($i=="src") {print $(i+1); exit}}')
  [ -n "$PUBLIC_HOST" ] || PUBLIC_HOST=$(hostname -f)
fi

log "installing role '$ROLE' on ${PRETTY_NAME} ($ARCH, ${MEM_MB} MB RAM), source $SRC"

# --- helpers ----------------------------------------------------------------------

export DEBIAN_FRONTEND=noninteractive
# needrestart prints a service list after every apt install: not useful in the setup log.
export NEEDRESTART_SUSPEND=1
APT_UPDATED=0
apt_install() {
  local missing=()
  for p in "$@"; do dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q "ok installed" || missing+=("$p"); done
  [ ${#missing[@]} -eq 0 ] && return 0
  if [ "$APT_UPDATED" = 0 ]; then apt-get -o DPkg::Lock::Timeout=600 update -qq; APT_UPDATED=1; fi
  log "apt install ${missing[*]}"
  apt-get -o DPkg::Lock::Timeout=600 install -y -qq --no-install-recommends "${missing[@]}" >/dev/null
}

rand() { head -c 48 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c "${1:-32}"; }
clamp() { local v=$1 lo=$2 hi=$3; [ "$v" -lt "$lo" ] && v=$lo; [ "$v" -gt "$hi" ] && v=$hi; echo "$v"; }

# env_set FILE KEY VALUE: replace or append one KEY=VALUE, keep other lines
# (an admin's own additions survive re-runs).
env_set() {
  local f=$1 k=$2 v=$3
  touch "$f"
  if grep -q "^${k}=" "$f"; then
    local esc; esc=$(printf '%s' "$v" | sed 's/[&|\\]/\\&/g')
    sed -i "s|^${k}=.*|${k}=${esc}|" "$f"
  else
    printf '%s=%s\n' "$k" "$v" >>"$f"
  fi
}
# panel_port: plain HTTP port of the panel and client API (BS_HTTP_LISTEN), 2082 by default.
panel_port() { local l; l=$(env_get "$PREFIX/etc/control.env" BS_HTTP_LISTEN); l=${l##*:}; echo "${l:-2082}"; }
# tls_port: HTTPS port (BS_HTTP_TLS_LISTEN), 2083 on new installs, empty when off.
tls_port() { local l; l=$(env_get "$PREFIX/etc/control.env" BS_HTTP_TLS_LISTEN); echo "${l##*:}"; }
tls_suffix() { local p; p=$(tls_port); [ -z "$p" ] || [ "$p" = 443 ] || echo ":$p"; }
# panel_path: "/<access code>/" or "/".
panel_path() { local c; c=$(env_get "$PREFIX/etc/control.env" BS_HTTP_ACCESS_CODE); echo "/${c:+$c/}"; }
env_get() { [ -f "$1" ] && sed -n "s/^$2=//p" "$1" | tail -1 || true; }

# write_if_changed FILE (content on stdin): returns 0 when the file changed.
write_if_changed() {
  local f=$1 new="$TMP/new.$$"
  cat >"$new"
  if [ -f "$f" ] && cmp -s "$new" "$f"; then rm -f "$new"; return 1; fi
  install -m "${2:-0644}" "$new" "$f"; rm -f "$new"; return 0
}

# Installer-owned secrets, root only. Reused on every run so passwords in
# env files, Postgres and Redis always agree.
SECRETS=$PREFIX/etc/.install-secrets
secret() {
  local k=$1 v
  v=$(env_get "$SECRETS" "$k")
  if [ -z "$v" ]; then v=$(rand 32); env_set "$SECRETS" "$k" "$v"; fi
  printf '%s' "$v"
}

# --- panel edge (bs-edge): a minimal install, then stop -----------------------------

# A panel proxy needs nothing but its binary, a unit and the web ports. It
# keeps only its identity (data/edge); its settings come from the control.
install_edge() {
  local f=$PREFIX/etc/edge.env
  [ -f "$PREFIX/data/edge/node.json" ] || [ -n "$JOIN_TOKEN" ] || die "--role edge needs --join <token> (Panel proxies > Add)"
  [ -n "$CONTROL_URL" ] || [ -n "$(env_get "$f" BS_EDGE_CONTROL)" ] || die "--role edge needs --control <url of the control node API>"
  apt_install ca-certificates curl
  [ "$FIREWALL" != off ] && apt_install ufw
  getent group bitstream >/dev/null || groupadd --system bitstream
  id bs-edge >/dev/null 2>&1 || useradd --system --home-dir "$PREFIX" --no-create-home --shell /usr/sbin/nologin --user-group bs-edge
  install -d -m 0755 "$PREFIX" "$PREFIX/bin"
  install -d -m 0750 -o root -g bitstream "$PREFIX/etc" "$PREFIX/data"
  usermod -a -G bitstream bs-edge
  install -d -m 0700 -o bs-edge -g bs-edge "$PREFIX/data/edge"
  if [ "$SKIP_BINARIES" = 0 ]; then
    [ -f "$BIN_DIR/bs-edge" ] || die "$BIN_DIR/bs-edge not found (build it with deploy/build.sh)"
    install -m 0755 "$BIN_DIR/bs-edge" "$PREFIX/bin/bs-edge.new" && mv -f "$PREFIX/bin/bs-edge.new" "$PREFIX/bin/bs-edge"
  fi
  [ -n "$CONTROL_URL" ] && env_set "$f" BS_EDGE_CONTROL "$CONTROL_URL"
  [ -n "$JOIN_TOKEN" ] && env_set "$f" BS_EDGE_JOIN "$JOIN_TOKEN"
  env_set "$f" BS_EDGE_STATE "$PREFIX/data/edge"
  chown root:bs-edge "$f"; chmod 0640 "$f"
  install -m 0644 "$SRC/deploy/systemd/bs-edge.service" /etc/systemd/system/bs-edge.service
  systemctl daemon-reload
  systemctl enable bs-edge >/dev/null 2>&1
  systemctl restart bs-edge
  if [ "$FIREWALL" != off ]; then
    local p
    for p in $( (sshd -T 2>/dev/null | awk '$1 == "port" {print $2}'; echo 22) | sort -u); do ufw allow "$p/tcp" comment 'ssh' >/dev/null; done
    # 80/443 for Cloudflare, 8443 for node channels relayed to the control.
    for p in 80 443 8443; do ufw allow "$p/tcp" comment 'bitstream edge' >/dev/null; done
    [ "$FIREWALL" = on ] && ! ufw status | grep -q "Status: active" && ufw --force enable >/dev/null
  fi
  sleep 2
  log "bs-edge $(systemctl is-active bs-edge 2>/dev/null || true). It shows up in the panel (Panel proxies) within 10 seconds."
  echo "   Point nothing at this server by hand: the panel puts it in the panel DNS record (proxied) when it is online."
}
if [ "$ROLE" = edge ]; then install_edge; exit 0; fi

# --- base: packages, user, directories --------------------------------------------

apt_install ca-certificates curl jq xz-utils tar iproute2 procps
[ "$FIREWALL" != off ] && apt_install ufw

# One system user per service (bs-control, bs-node, bs-license), so an
# ffmpeg exploit on the node cannot read the control master key or the
# license admin key. The shared group "bitstream" only lets them enter etc/ and
# data/ and write logs/; each data dir and env file belongs to its service.
if ! getent group bitstream >/dev/null; then groupadd --system bitstream; fi
svc_user() {
  local u=$1
  if ! id "$u" >/dev/null 2>&1; then
    log "creating system user $u"
    useradd --system --home-dir "$PREFIX" --no-create-home --shell /usr/sbin/nologin --user-group "$u"
  fi
  usermod -a -G bitstream "$u"
}
has_role control && svc_user bs-control
has_role node    && svc_user bs-node
has_role license && svc_user bs-license
install -d -m 0755 "$PREFIX" "$PREFIX/bin" "$PREFIX/ffmpeg"
install -d -m 0750 -o root -g bitstream "$PREFIX/etc" "$PREFIX/data"
install -d -m 1770 -o root -g bitstream "$PREFIX/logs"
touch "$SECRETS" && chmod 0600 "$SECRETS"
# chown -R also migrates installs from before the split (one "bitstream" user).
svc_dir() { install -d -m 0700 -o "$1" -g "$1" "${@:2}"; chown -R "$1:$1" "$2"; }
has_role control && svc_dir bs-control "$PREFIX/data/control"
has_role node    && svc_dir bs-node "$PREFIX/data/node" "$PREFIX/data/node/work"
# VOD and archive dirs: node_dirs, once node.env is written.
# Tuning requests: bs-node writes request.json, the root helper
# (bs-node-tune.service) answers with result.json. Root owns the directory
# (bs-node cannot swap it for a symlink) and the sticky bit stops bs-node
# from replacing the helper's result.
has_role node    && install -d -m 1770 -o root -g bs-node "$PREFIX/data/tune"
# Reboot requests from the panel owner: bs-node writes data/power/reboot,
# bs-node-power.service (root) reboots when the request is fresh.
has_role node    && install -d -m 1770 -o root -g bs-node "$PREFIX/data/power"
has_role license && svc_dir bs-license "$PREFIX/data/license"
# Role both: the setup wizard ("Use this server") leaves a one-time join
# token here for the bs-node on this host. Only the two service users get
# in; setgid makes the token file readable by the bs-node group.
JOIN_FILE=""
if [ "$ROLE" = both ]; then
  install -d -m 2770 -o bs-control -g bs-node "$PREFIX/data/join"
  JOIN_FILE=$PREFIX/data/join/local.token
fi

# --- kernel tuning ------------------------------------------------------------------

# Nodes get a profile sized for their RAM, cores and link speed from the
# bs-node tuning helper (tune_node, after the binary is installed); this
# static file is for control-only hosts and the fallback when it fails.
static_sysctl() {
  # Why each line: a streaming box holds tens of thousands of long-lived TCP
  # connections (viewers, upstream sources, relays). Defaults are sized for
  # desktops: 4096 accept backlog, 64k fds, small socket buffers.
  write_if_changed /etc/sysctl.d/90-bitstream.conf <<'EOF' && log "wrote /etc/sysctl.d/90-bitstream.conf" || true
# Bitstream (deploy/bs-provision.sh). Remove this file to go back to defaults.
# Accept queue for bursts of new viewers (zapping, app restarts).
net.core.somaxconn = 65535
net.ipv4.tcp_max_syn_backlog = 65535
net.core.netdev_max_backlog = 65536
# File handles: every viewer, source and ffmpeg pipe is one.
fs.file-max = 2097152
fs.nr_open = 2097152
# Outgoing connections (sources, relays, proxy mode) need many local ports
# and fast reuse of TIME_WAIT sockets; tw_reuse only affects outgoing ones.
net.ipv4.ip_local_port_range = 1024 65535
net.ipv4.tcp_tw_reuse = 1
net.ipv4.tcp_fin_timeout = 15
# Room for tens of thousands of closing connections (node restarts, HLS
# reconnects). Nodes also get net.ipv4.tcp_mem sized to RAM from the helper.
net.ipv4.tcp_max_orphans = 262144
net.ipv4.tcp_max_tw_buckets = 262144
# Bigger buffers for high bitrate streams over long distances.
net.core.rmem_max = 16777216
net.core.wmem_max = 16777216
net.ipv4.tcp_rmem = 4096 131072 16777216
net.ipv4.tcp_wmem = 4096 131072 16777216
# Streams pause (ads, low motion); do not shrink the window after idle.
net.ipv4.tcp_slow_start_after_idle = 0
# Drop dead viewers in ~5 min instead of ~2 h.
net.ipv4.tcp_keepalive_time = 120
net.ipv4.tcp_keepalive_intvl = 30
net.ipv4.tcp_keepalive_probes = 4
# BBR + fq: steadier throughput to viewers on lossy last miles.
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
vm.swappiness = 10
EOF
  modprobe tcp_bbr 2>/dev/null || true
  sysctl -q -p /etc/sysctl.d/90-bitstream.conf >/dev/null 2>&1 || warn "some sysctl keys were rejected by this kernel (see: sysctl -p /etc/sysctl.d/90-bitstream.conf)"
}
if [ "$DO_SYSCTL" = 1 ] && [ "$ROLE" != license ] && ! has_role node; then static_sysctl; fi

# Node: install the root helper units and apply the computed profile. Every
# key and its range is checked by the helper (core/internal/node/tune);
# `bs-node tune show` prints current and recommended values.
tune_node() {
  local u
  for u in bs-node-tune.path bs-node-tune.service bs-node-power.path bs-node-power.service; do install -m 0644 "$SRC/deploy/systemd/$u" "/etc/systemd/system/$u"; done
  systemctl daemon-reload
  systemctl enable bs-node-tune.path bs-node-tune.service bs-node-power.path >/dev/null 2>&1 || true
  systemctl start bs-node-tune.path bs-node-power.path >/dev/null 2>&1 || true
  [ "$DO_SYSCTL" = 1 ] || return 0
  modprobe tcp_bbr 2>/dev/null || true
  local profile=""; [ "$PROXY" = 1 ] && profile=proxy
  if [ -x "$PREFIX/bin/bs-node" ] && runuser -u bs-node -- "$PREFIX/bin/bs-node" tune request -dir "$PREFIX/data/tune" -profile "$profile" >/dev/null &&
    systemctl start bs-node-tune.service; then
    log "applied the node tuning profile ($(grep -c ' = ' /etc/sysctl.d/90-bitstream.conf 2>/dev/null || echo 0) keys in /etc/sysctl.d/90-bitstream.conf)"
  else
    warn "the tuning helper failed (journalctl -u bs-node-tune); using the static profile"
    static_sysctl
  fi
}

# --- PostgreSQL ------------------------------------------------------------------------

PG_VER=""; PG_PORT=5432
setup_postgres() {
  local fresh=0
  if ! command -v pg_lsclusters >/dev/null || [ -z "$(pg_lsclusters -h 2>/dev/null)" ]; then
    apt_install gnupg lsb-release
    if ! apt-cache show postgresql-18 >/dev/null 2>&1; then
      log "adding the PostgreSQL apt repository (PGDG) for version 18"
      install -d /usr/share/postgresql-common/pgdg
      curl -fsSL -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc https://www.postgresql.org/media/keys/ACCC4CF8.asc
      # apt checks signatures as the _apt user: the key must be world readable
      # (bs-setupd runs with a strict umask).
      chmod 0644 /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc
      echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] https://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main" \
        >/etc/apt/sources.list.d/pgdg.list
      chmod 0644 /etc/apt/sources.list.d/pgdg.list
      APT_UPDATED=0
    fi
    apt_install postgresql-18
    fresh=1
  else
    log "reusing existing PostgreSQL: $(pg_lsclusters -h | awk '{print $1"/"$2" port "$3" "$4}' | head -1)"
  fi
  PG_VER=$(pg_lsclusters -h | awk 'NR==1 {print $1}')
  local cluster; cluster=$(pg_lsclusters -h | awk 'NR==1 {print $2}')
  PG_PORT=$(pg_lsclusters -h | awk 'NR==1 {print $3}')
  # install.sh --pg-port leaves the choice in control.env; only a new cluster takes it.
  [ -n "$PG_PORT_OPT" ] || [ -n "$(env_get "$PREFIX/etc/control.env" BS_DATABASE_URL)" ] || PG_PORT_OPT=$(env_get "$PREFIX/etc/control.env" BS_PG_PORT)
  # A PostgreSQL installed now gets 12458, not 5432: bots try 5432 all day. One
  # that was here before keeps its port (other programs may use it).
  [ -n "$PG_PORT_OPT" ] || [ "$fresh" = 0 ] || PG_PORT_OPT=12458
  if [ -n "$PG_PORT_OPT" ]; then
    case "$PG_PORT_OPT" in *[!0-9]*) die "--pg-port: use a number from 1024 to 65535" ;; esac
    [ "$PG_PORT_OPT" -ge 1024 ] && [ "$PG_PORT_OPT" -le 65535 ] || die "--pg-port: use a number from 1024 to 65535"
    PG_PORT=$PG_PORT_OPT
  fi
  [ "${PG_VER%%.*}" -ge 14 ] || warn "PostgreSQL $PG_VER is older than tested (18)"

  # Memory: Postgres shares the box with Redis, bs-control and often bs-node
  # (ring buffers). shared_buffers 1/4 of RAM alone, 1/8 when a node runs here.
  local div=4; has_role node && div=8; [ "$ROLE" = license ] && div=16
  local sb ecs mwm wm
  sb=$(clamp $((MEM_MB / div)) 64 4096)
  ecs=$(clamp $((MEM_MB / 2)) 128 32768)
  mwm=$(clamp $((MEM_MB / 16)) 32 1024)
  wm=4; [ "$MEM_MB" -ge 4096 ] && wm=8; [ "$MEM_MB" -ge 16384 ] && wm=16
  local conf=/etc/postgresql/$PG_VER/$cluster/conf.d/90-bitstream.conf
  install -d "$(dirname "$conf")"
  if write_if_changed "$conf" <<EOF
# Bitstream (deploy/bs-provision.sh), sized for ${MEM_MB} MB RAM, role ${ROLE}.
listen_addresses = 'localhost'
port = ${PG_PORT}
max_connections = 100
shared_buffers = ${sb}MB
effective_cache_size = ${ecs}MB
maintenance_work_mem = ${mwm}MB
work_mem = ${wm}MB
wal_compression = on
max_wal_size = 1GB
checkpoint_completion_target = 0.9
random_page_cost = 1.1
effective_io_concurrency = 200
EOF
  then
    log "PostgreSQL tuned (shared_buffers ${sb}MB), restarting"
    systemctl restart "postgresql@${PG_VER}-${cluster}"
  fi
  systemctl enable --now postgresql >/dev/null 2>&1 || true
  # The panel logs in over the local socket as its system user: no password
  # anywhere (peer). Written once; after that bs-setupd keeps the block (it also
  # holds the external accesses chosen in the panel).
  local hba=/etc/postgresql/$PG_VER/$cluster/pg_hba.conf ident=/etc/postgresql/$PG_VER/$cluster/pg_ident.conf
  local mark="# BEGIN bitstream (bs-setupd and bs-provision.sh keep this block)"
  if has_role control && [ -f "$hba" ] && ! grep -qF "$mark" "$hba"; then
    { printf '%s
' "$mark" "local   bitstream   bitstream   peer map=bitstream" "# END bitstream" ""; cat "$hba"; } >"$hba.bs-new"
    chown --reference="$hba" "$hba.bs-new"; chmod --reference="$hba" "$hba.bs-new"; mv "$hba.bs-new" "$hba"
    grep -qF "$mark" "$ident" 2>/dev/null || printf '
%s
%s
%s
' "$mark" "bitstream   bs-control   bitstream" "# END bitstream" >>"$ident"
    systemctl reload "postgresql@${PG_VER}-${cluster}" || systemctl reload postgresql
    log "PostgreSQL: the panel logs in without a password (peer, local socket only)"
  fi
}

# pg_ensure ROLE DB PASSWORD: idempotent role + database.
pg_ensure() {
  local r=$1 db=$2 pw=$3
  psql_root() { runuser -u postgres -- psql -p "$PG_PORT" -v ON_ERROR_STOP=1 -qtA "$@"; }
  if [ "$(psql_root -c "SELECT 1 FROM pg_roles WHERE rolname='$r'")" != 1 ]; then
    psql_root -c "CREATE ROLE \"$r\" LOGIN"
  fi
  if [ -n "$pw" ]; then psql_root -c "ALTER ROLE \"$r\" WITH LOGIN PASSWORD '$pw'"
  else psql_root -c "ALTER ROLE \"$r\" WITH LOGIN PASSWORD NULL"; fi
  if [ "$(psql_root -c "SELECT 1 FROM pg_database WHERE datname='$db'")" != 1 ]; then
    psql_root -c "CREATE DATABASE \"$db\" OWNER \"$r\" ENCODING 'UTF8' TEMPLATE template0"
    log "created database $db"
  fi
}

# --- Redis -------------------------------------------------------------------------------

setup_redis() {
  apt_install redis-server
  local pw mm conf=/etc/redis/bitstream.conf
  pw=$(secret REDIS_PASSWORD)
  mm=$(clamp $((MEM_MB / 10)) 64 2048)
  # Persistence decision: none. Redis only holds live state with TTLs
  # (sessions, connection slots, rate limits, node stats); Postgres is the
  # source of truth. After a Redis restart nodes re-report their sessions
  # via heartbeat (docs/ARCHITECTURE.md), so RDB/AOF would only add disk I/O
  # and fork latency. noeviction: silently evicting a connection slot would
  # break line limits; better to fail loudly.
  if write_if_changed "$conf" 0640 <<EOF
# Bitstream (deploy/bs-provision.sh). Included at the end of redis.conf, so it wins.
bind 127.0.0.1
protected-mode yes
port 6379
requirepass ${pw}
maxmemory ${mm}mb
maxmemory-policy noeviction
save ""
appendonly no
tcp-keepalive 60
EOF
  then
    chown redis:redis "$conf"
    grep -q "^include $conf" /etc/redis/redis.conf || printf '\ninclude %s\n' "$conf" >>/etc/redis/redis.conf
    log "Redis configured (maxmemory ${mm}mb, no persistence), restarting"
    systemctl restart redis-server
  fi
  systemctl enable --now redis-server >/dev/null 2>&1 || true
}

# --- ffmpeg builds (nodes) -----------------------------------------------------------------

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
    local srcver; srcver=$(jq -r --arg v "$v" '.builds[] | select(.version == $v) | .source_version' "$MANIFEST")
    log "building ffmpeg $srcver from source (a few minutes)"
    rm -rf "$dest.new"
    bash "$SRC/deploy/ffmpeg/build-ffmpeg.sh" "$srcver" "$dest.new" >/dev/null || die "ffmpeg $v build failed"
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

setup_ffmpeg() {
  local list=$FFMPEG_LIST
  [ "$list" = none ] && { log "skipping ffmpeg (--ffmpeg none)"; return; }
  [ -z "$list" ] && list=$(jq -r '.default | join(",")' "$MANIFEST")
  [ "$list" = all ] && list=$(jq -r '[.builds[].version] | join(",")' "$MANIFEST")
  local v
  for v in ${list//,/ }; do ffmpeg_install "$v"; done
  # Builds already on disk but not requested are kept (node reports them all).
  log "ffmpeg builds on this host: $(cd "$PREFIX/ffmpeg" && ls -d */ 2>/dev/null | tr -d / | tr '\n' ' ')"
}

# --- configs --------------------------------------------------------------------------------

setup_control_env() {
  local f=$PREFIX/etc/control.env pw rpw
  pw=$(secret PG_CONTROL_PASSWORD); rpw=$(secret REDIS_PASSWORD)
  # A new local database uses peer login (no password). An install that already
  # has a password login keeps it: the owner can switch in the panel.
  local cur peer=0; cur=$(env_get "$f" BS_DATABASE_URL)
  if [ -z "$DB_URL" ] && { [ -z "$cur" ] || printf '%s' "$cur" | grep -q 'host=/'; }; then peer=1; fi
  if [ "$EXT_DB" != 1 ]; then
    if [ "$peer" = 1 ]; then pg_ensure bitstream bitstream ""; else pg_ensure bitstream bitstream "$pw"; fi
  fi
  # The panel had no database until now (deploy/install.sh): leave setup mode.
  [ -f "$f" ] && sed -i '/^BS_SETUP_MODE=/d' "$f"
  env_set "$f" BS_DATA_DIR "$PREFIX/data/control"
  # New install: everything on 2082 (HTTP) and 2083 (HTTPS), ports Cloudflare
  # proxies, the panel under a random access code. An install that has a
  # panel port keeps its ports and its address.
  if [ -z "$(env_get "$f" BS_HTTP_LISTEN)" ]; then
    env_set "$f" BS_HTTP_LISTEN ":2082"
    env_set "$f" BS_HTTP_TLS_LISTEN ":2083"
    env_set "$f" BS_HTTP_ACCESS_CODE "$(od -An -N8 -tx1 /dev/urandom | tr -dc 0-9a-f)"
  fi
  env_set "$f" BS_NODE_API_LISTEN ":8443"
  [ -n "$(env_get "$f" BS_NODE_API_PUBLIC_URL)" ] || env_set "$f" BS_NODE_API_PUBLIC_URL "https://${PUBLIC_HOST}:8443"
  [ -n "$(env_get "$f" BS_NODE_API_HOSTS)" ] || env_set "$f" BS_NODE_API_HOSTS "$PUBLIC_HOST"
  if [ -n "$DB_URL" ]; then
    env_set "$f" BS_DATABASE_URL "$DB_URL"
    env_set "$f" BS_DATABASE_DIRECT_URL "$DB_DIRECT_URL"
    env_set "$f" BS_DATABASE_CA_FILE "$DB_CA"
    [ "$PGBOUNCER" = 1 ] && env_set "$f" BS_DATABASE_EXEC_MODE cache_describe || env_set "$f" BS_DATABASE_EXEC_MODE ""
  elif [ "$peer" = 1 ]; then
    env_set "$f" BS_DATABASE_URL "postgres://bitstream@/bitstream?host=/var/run/postgresql&port=${PG_PORT}&sslmode=disable"
  elif printf '%s' "$cur" | grep -q '@127.0.0.1:'; then
    env_set "$f" BS_DATABASE_URL "postgres://bitstream:${pw}@127.0.0.1:${PG_PORT}/bitstream?sslmode=disable"
  fi
  if [ -n "$REDIS_ADDR" ]; then
    env_set "$f" BS_REDIS_ADDR "$REDIS_ADDR"
    env_set "$f" BS_REDIS_USERNAME "$REDIS_USER"
    env_set "$f" BS_REDIS_PASSWORD "$REDIS_PASSWORD"
    [ "$REDIS_TLS" = 1 ] && env_set "$f" BS_REDIS_TLS true || env_set "$f" BS_REDIS_TLS false
    env_set "$f" BS_REDIS_CA_FILE "$REDIS_CA"
  elif [ -z "$(env_get "$f" BS_REDIS_ADDR)" ] || [ "$(env_get "$f" BS_REDIS_ADDR)" = "127.0.0.1:6379" ]; then
    env_set "$f" BS_REDIS_ADDR "127.0.0.1:6379"
    env_set "$f" BS_REDIS_PASSWORD "$rpw"
  fi
  [ -n "$SPA_ORIGINS" ] && env_set "$f" BS_HTTP_SPA_ORIGINS "$SPA_ORIGINS"
  [ -d "$PREFIX/web" ] && env_set "$f" BS_HTTP_SPA_DIR "$PREFIX/web"
  if [ -n "$JOIN_FILE" ]; then env_set "$f" BS_NODE_API_LOCAL_JOIN_FILE "$JOIN_FILE"; fi
  fetch_geoip "$f"
  # Holds DSNs and passwords: root only. systemd reads it before dropping to bs-control.
  chown root:root "$f"; chmod 0600 "$f"
}

# check_control_deps: bs-control -check against the written config, before the
# service starts. Stops on a failed connection, warns on slow ones.
check_control_deps() {
  local out
  # Read control.env line by line like systemd does. Never source it: values
  # such as the socket DSN (...?host=/var/run/postgresql&port=...) hold "&".
  if ! out=$(while IFS= read -r l; do case "$l" in ''|'#'*) continue ;; esac; export "$l"; done <"$PREFIX/etc/control.env"
    runuser -u bs-control -- "$PREFIX/bin/bs-control" -check 2>&1); then
    printf '%s\n' "$out" >&2
    die "bs-control cannot reach its database or Redis (see above). Fix the URL, the password or the firewall and run the installer again."
  fi
  log "database and Redis reachable: $(printf '%s' "$out" | jq -c '{pg: .postgres.version, pg_ms: .postgres.latency_ms, pg_tls: .postgres.tls, redis_ms: .redis.latency_ms}' 2>/dev/null)"
  printf '%s' "$out" | jq -e '.postgres.slow' >/dev/null 2>&1 && warn "PostgreSQL is more than 20 ms away: the panel will feel slow. Put it in the same region."
  printf '%s' "$out" | jq -e '.redis.slow' >/dev/null 2>&1 && warn "Redis is more than 5 ms away: every viewer waits for it when a stream opens. Local Redis is recommended."
  return 0
}

# Free DB-IP Lite databases (CC BY 4.0) so flags and country rules work from day one. MaxMind
# files are never shipped. Not fatal: offline installs get them from the panel's weekly update.
fetch_geoip() {
  local f=$1 dir=$PREFIX/data/control/geoip kind m ok
  mkdir -p "$dir"
  for kind in country asn; do
    [ -s "$dir/$kind.mmdb" ] && continue
    ok=0
    # This month's file appears in the first days of the month; fall back to last month.
    for m in "$(date -u +%Y-%m)" "$(date -u -d "$(date -u +%Y-%m-01) -1 month" +%Y-%m)"; do
      if curl -fsSL --retry 2 --max-time 300 -o "$TMP/$kind.mmdb.gz" "https://download.db-ip.com/free/dbip-$kind-lite-$m.mmdb.gz" && gunzip -f "$TMP/$kind.mmdb.gz"; then
        install -m 0644 "$TMP/$kind.mmdb" "$dir/$kind.mmdb.new" && mv -f "$dir/$kind.mmdb.new" "$dir/$kind.mmdb"
        ok=1; break
      fi
    done
    if [ "$ok" = 1 ]; then log "GeoIP $kind database installed (DB-IP Lite, $m)"
    else warn "GeoIP $kind database not downloaded; the panel tries again on its own (Settings, IP location)"; fi
  done
  chown -R bs-control:bs-control "$dir"
  env_set "$f" BS_GEOIP_COUNTRY_DB "$dir/country.mmdb"
  env_set "$f" BS_GEOIP_ASN_DB "$dir/asn.mmdb"
}

setup_node_env() {
  local f=$PREFIX/etc/node.env
  # Viewers on the standard ports (80 and 443), so links carry no port. An
  # install that already has ports keeps them.
  [ -n "$(env_get "$f" BS_LISTEN)" ] || env_set "$f" BS_LISTEN ":80"
  env_set "$f" BS_STATE_DIR "$PREFIX/data/node"
  env_set "$f" BS_WORK_DIR "$PREFIX/data/node/work"
  # The unit is ProtectSystem=strict: the built-in /var/lib default is read-only.
  [ -n "$(env_get "$f" BS_ARCHIVE_DIR)" ] || env_set "$f" BS_ARCHIVE_DIR "$PREFIX/data/node/archive"
  env_set "$f" BS_FFMPEG_GLOBS "$PREFIX/ffmpeg/*/bin/ffmpeg"
  if [ -n "$CONTROL_URL" ]; then env_set "$f" BS_CONTROL_URL "$CONTROL_URL"
  elif [ "$ROLE" = both ] && [ -z "$(env_get "$f" BS_CONTROL_URL)" ]; then env_set "$f" BS_CONTROL_URL "https://127.0.0.1:8443"; fi
  [ -n "$JOIN_TOKEN" ] && env_set "$f" BS_JOIN_TOKEN "$JOIN_TOKEN"
  # HTTPS for viewers: the control pushes certificates over the node channel.
  [ -n "$(env_get "$f" BS_LISTEN_TLS)" ] || env_set "$f" BS_LISTEN_TLS ":443"
  env_set "$f" BS_TUNE_DIR "$PREFIX/data/tune"
  [ -n "$NODE_DOMAIN" ] && env_set "$f" BS_PUBLIC_HOST "$NODE_DOMAIN"
  [ -n "$PORT_MBPS" ] && env_set "$f" BS_PORT_MBPS "$PORT_MBPS"
  if [ -n "$JOIN_FILE" ]; then env_set "$f" BS_JOIN_TOKEN_FILE "$JOIN_FILE"; fi
  chown root:bs-node "$f"; chmod 0640 "$f"
}

# Folders bs-node writes besides data/node, logs, join and tune (already in
# the unit): vod_dir (VOD download/reprocess jobs) and archive_dir (TV
# archive, read back by timeshift). media_roots are only read. A proxy runs
# no ffmpeg jobs, so it gets neither. Only the folder itself is chowned:
# admins may keep their own files inside. NODE_RW goes into the unit.
NODE_RW=()
node_dirs() {
  [ "$PROXY" = 1 ] && return
  local f=$PREFIX/etc/node.env vod arc d
  vod=$(env_get "$f" BS_VOD_DIR); vod=${vod:-/opt/bitstream/media/vod} # config.Defaults
  arc=$(env_get "$f" BS_ARCHIVE_DIR)
  install -d -m 0755 "$PREFIX/media"
  for d in "$vod" "$arc"; do
    [ -n "$d" ] || continue
    install -d -m 0750 -o bs-node -g bs-node "$d"
    NODE_RW+=("$d")
  done
}

setup_license_env() {
  local f=$PREFIX/etc/license.env pw
  pw=$(secret PG_LICENSE_PASSWORD)
  pg_ensure bitstream_license bitstream_license "$pw"
  env_set "$f" BS_LICENSE_LISTEN ":8070"
  env_set "$f" BS_LICENSE_DATA_DIR "$PREFIX/data/license"
  env_set "$f" BS_LICENSE_DATABASE_URL "postgres://bitstream_license:${pw}@127.0.0.1:${PG_PORT}/bitstream_license?sslmode=disable"
  chown root:bs-license "$f"; chmod 0640 "$f"
}

# --- binaries and services ----------------------------------------------------------------------

# --- gradual update of bs-node ---
# A restart cuts every viewer. So an upgrade starts the new version next to
# the running one, in the other slot (bs-node or bs-node-b), and the panel
# moves the viewers over. The one left behind stops for good: a file named
# "retired" in its state directory, which also holds after a reboot.
slot_dir() { if [ "$1" = bs-node ]; then echo "$PREFIX/data/node"; else echo "$PREFIX/data/node-b"; fi; }
slot_env() { if [ "$1" = bs-node ]; then echo "$PREFIX/etc/node-slot-a.env"; else echo "$PREFIX/etc/node-slot-b.env"; fi; }
# live_nodes: the units that serve viewers now. Two during an update.
live_nodes() {
  local u
  for u in bs-node bs-node-b; do
    [ ! -e "$(slot_dir "$u")/retired" ] && [ -f "$(slot_dir "$u")/node.json" ] && systemctl is-active --quiet "$u" && echo "$u"
  done
  return 0
}

# free_pair: ports for the new version until it takes the usual ones. All of
# them pass through Cloudflare.
free_pair() {
  local p used
  used=$(ss -Hltn | awk '{print $4}' | sed 's/.*://')
  for p in "2052 2053" "2086 2087" "2095 2096"; do
    grep -qxE "${p% *}|${p#* }" <<<"$used" || { echo "$p"; return; }
  done
  return 1
}

# write_node_unit UNIT: bs-node.service, or the second slot made from it.
write_node_unit() {
  local u=$1 f="/etc/systemd/system/$1.service" d
  install -m 0644 "$SRC/deploy/systemd/bs-node.service" "$f"
  [ "$u" = bs-node ] || sed -i 's|/bin/bs-node$|/bin/bs-node-b|; s|node-slot-a\.env|node-slot-b.env|' "$f"
  # Custom vod_dir or archive_dir go into the unit's own ReadWritePaths. The
  # unit is copied fresh each run, so this stays idempotent.
  for d in "${NODE_RW[@]}"; do
    grep -Eq "^ReadWritePaths=.*[ =-]$d( |\$)" "$f" || sed -i "s|^ReadWritePaths=.*|& -$d|" "$f"
  done
}

roll_node() { # LIVE UNIT
  local live=$1 new=bs-node-b dir from env pair p
  [ "$live" = bs-node-b ] && new=bs-node
  dir=$(slot_dir "$new"); from=$(slot_dir "$live"); env=$(slot_env "$new")
  if ! pair=$(free_pair); then
    warn "no free ports for the new version of bs-node (2052/2053, 2086/2087, 2095/2096). The running version stays."
    return 0
  fi
  systemctl disable "$new" >/dev/null 2>&1 || true
  systemctl stop "$new" 2>/dev/null || true
  install -d -m 0700 -o bs-node -g bs-node "$dir" "$dir/work"
  # Only the identity of the version that left. Its folder may hold the archive.
  rm -f "$dir/retired" "$dir"/{node.json,cert.pem,key.pem,ca.pem}
  [ -f "$from/capacity.json" ] && install -m 0600 -o bs-node -g bs-node "$from/capacity.json" "$dir/capacity.json"
  install -m 0755 "$BIN_DIR/bs-node" "$PREFIX/bin/$new.new" && mv -f "$PREFIX/bin/$new.new" "$PREFIX/bin/$new"
  : >"$env"
  env_set "$env" BS_LISTEN ":${pair% *}"
  env_set "$env" BS_LISTEN_TLS ":${pair#* }"
  env_set "$env" BS_STATE_DIR "$dir"
  env_set "$env" BS_WORK_DIR "$dir/work"
  env_set "$env" BS_ROLL_FROM "$from"
  chown root:bs-node "$env"; chmod 0640 "$env"
  write_node_unit "$new"
  if [ -f /etc/systemd/system/$live.service.d/memory.conf ]; then
    install -D -m 0644 "/etc/systemd/system/$live.service.d/memory.conf" "/etc/systemd/system/$new.service.d/memory.conf"
  fi
  if [ "$FIREWALL" != off ]; then for p in $pair; do ufw allow "$p/tcp" comment 'bitstream node' >/dev/null; done; fi
  systemctl daemon-reload
  systemctl enable "$new" >/dev/null 2>&1
  systemctl start "$new"
  STARTED+=("$new")
  log "the new bs-node waits next to the running one (ports ${pair/ /, }). Nobody was disconnected."
  log "to start the update: panel, Servers, open this server, Start update"
}

# upgrade_node: true when a running node was handled without a restart.
upgrade_node() {
  local live
  [ "$PROXY" = 0 ] && [ "$SKIP_BINARIES" = 0 ] && [ -z "$JOIN_TOKEN" ] && [ -f "$BIN_DIR/bs-node" ] || return 1
  live=$(live_nodes)
  case "$live" in
    "") return 1 ;;
    *$'\n'*) warn "bs-node: an update is already in progress. End it in the panel (Servers), then run this again for the new version." ;;
    *)
      if cmp -s "$BIN_DIR/bs-node" "$PREFIX/bin/$live"; then log "bs-node is already this version: not restarted"
      else roll_node "$live"; fi ;;
  esac
}

STARTED=()
install_service() {
  local name=$1 bin=bs-$1 src=bs-$1
  if [ "$name" = node ]; then
    upgrade_node && return
    # After an update the second slot may be the one in use.
    [ -f "$PREFIX/data/node/retired" ] && bin=bs-node-b
  fi
  if [ "$SKIP_BINARIES" = 0 ]; then
    if [ -f "$BIN_DIR/$src" ]; then
      install -m 0755 "$BIN_DIR/$src" "$PREFIX/bin/$bin.new" && mv -f "$PREFIX/bin/$bin.new" "$PREFIX/bin/$bin"
      log "installed $bin ($(sha256sum "$PREFIX/bin/$bin" | cut -c1-12))"
    else
      warn "$BIN_DIR/$src not found; $bin not installed"
    fi
  fi
  if [ "$name" != node ]; then
    install -m 0644 "$SRC/deploy/systemd/$bin.service" "/etc/systemd/system/$bin.service"
  else
    write_node_unit "$bin"
    # Hand-made drop-in from the r20261129e release, now in the unit.
    rm -f "/etc/systemd/system/$bin.service.d/vod-dir.conf"
  fi
  if [ -n "$MEMORY_MAX" ] && [ "$name" != license ]; then
    install -d "/etc/systemd/system/$bin.service.d"
    printf '[Service]\nMemoryMax=%s\n' "$MEMORY_MAX" >"/etc/systemd/system/$bin.service.d/memory.conf"
  fi
  systemctl daemon-reload
  if [ ! -x "$PREFIX/bin/$bin" ]; then
    warn "$bin is not in $PREFIX/bin; unit installed but not started"
    return
  fi
  # A token file (role both) is fine: the node waits for the setup wizard.
  if [ "$name" = node ] && [ -z "$(env_get "$PREFIX/etc/node.env" BS_JOIN_TOKEN)" ] && [ -z "$(env_get "$PREFIX/etc/node.env" BS_JOIN_TOKEN_FILE)" ] &&
    [ -z "$(ls -A "$(slot_dir "$bin")" 2>/dev/null | grep -v '^work$')" ]; then
    # Not enabled: without a token it would crash-loop on every boot.
    systemctl disable "$bin" >/dev/null 2>&1 || true
    warn "bs-node is installed but has no join token yet. Create one in the panel (Servers > Add), then run: $0 --node --join <token> --control <url>"
    return
  fi
  [ "$name" = control ] && check_control_deps
  systemctl enable "$bin" >/dev/null 2>&1
  systemctl restart "$bin"
  STARTED+=("$bin")
}

install_web() {
  [ "$SKIP_BINARIES" = 1 ] && return
  local web=""
  for d in "$SRC/web/dist" "$SRC/web"; do if [ -f "$d/index.html" ]; then web=$d; break; fi; done
  [ -n "$web" ] || return 0
  rm -rf "$PREFIX/web.new"; cp -r "$web" "$PREFIX/web.new"
  rm -rf "$PREFIX/web"; mv "$PREFIX/web.new" "$PREFIX/web"; chmod -R a+rX "$PREFIX/web"
  log "installed web SPA to $PREFIX/web"
}

# The panel installs nodes and proxies over SSH (Servers > Add > Install
# over SSH) by uploading this copy: the installer of this exact version and
# bs-node, never a URL. Kept root owned and read only for bs-control.
install_node_bundle() {
  [ "$SKIP_BINARIES" = 1 ] && return
  [ -x "$BIN_DIR/bs-node" ] || { warn "no bs-node in $BIN_DIR: installing nodes from the panel over SSH will not be available"; return 0; }
  local r="$PREFIX/release"
  rm -rf "$r.new"; install -d -m 0755 "$r.new/bin" "$r.new/deploy"
  install -m 0755 "$BIN_DIR/bs-node" "$r.new/bin/bs-node"
  [ -x "$BIN_DIR/bs-edge" ] && install -m 0755 "$BIN_DIR/bs-edge" "$r.new/bin/bs-edge" # panel proxies over SSH
  install -m 0755 "$SRC/deploy/bs-provision.sh" "$r.new/deploy/bs-provision.sh"
  install -m 0644 "$SRC/deploy/ffmpeg-manifest.json" "$r.new/deploy/ffmpeg-manifest.json"
  cp -r "$SRC/deploy/systemd" "$r.new/deploy/systemd"
  [ -f "$SRC/VERSION" ] && install -m 0644 "$SRC/VERSION" "$r.new/VERSION"
  chmod -R a+rX,go-w "$r.new"
  rm -rf "$r"; mv "$r.new" "$r"
  log "kept the node installer in $r (for installs from the panel)"
}

# The panel lockdown ("accept only from panel proxies") drives ufw through
# bs-lockdown: every minute it reads the allowlist bs-control writes and
# closes the public ports to all but the proxies, the direct nodes and the
# database. If the panel rolls its lockdown back, the next run opens them.
install_lockdown() {
  install -m 0755 "$SRC/deploy/bs-access.sh" "$PREFIX/bin/bs-access"
  ln -sf "$PREFIX/bin/bs-access" /usr/local/bin/bs-access
  [ "$FIREWALL" = off ] && return
  install -m 0755 "$SRC/deploy/bs-lockdown.sh" "$PREFIX/bin/bs-lockdown"
  install -m 0644 "$SRC/deploy/systemd/bs-lockdown.service" "$SRC/deploy/systemd/bs-lockdown.timer" /etc/systemd/system/
  systemctl daemon-reload
  systemctl enable --now bs-lockdown.timer >/dev/null 2>&1 || warn "bs-lockdown.timer not started"
}

# --- firewall ----------------------------------------------------------------------------------------

setup_firewall() {
  [ "$FIREWALL" = off ] && return
  # SSH first, on every port sshd listens on, so enabling ufw never locks us out.
  local p ports
  ports=$( (sshd -T 2>/dev/null | awk '$1 == "port" {print $2}'; echo 22) | sort -u)
  for p in $ports; do ufw allow "$p/tcp" comment 'ssh' >/dev/null; done
  if has_role control; then
    # bs-lockdown narrows the panel ports to Cloudflare once the domain is proxied.
    for p in "$(panel_port)" $(tls_port) 8443; do ufw allow "$p/tcp" comment 'bitstream control' >/dev/null; done
  fi
  if has_role node; then
    # The viewer ports of node.env (80 and 443 on new installs).
    # Extra ports set later in the panel need: ufw allow <port>/tcp
    local nf=$PREFIX/etc/node.env np
    for np in "$(env_get "$nf" BS_LISTEN)" "$(env_get "$nf" BS_LISTEN_TLS)"; do
      np=${np##*:}; [ -n "$np" ] && ufw allow "$np/tcp" comment 'bitstream node' >/dev/null
    done
  fi
  has_role license && ufw allow 8070/tcp comment 'bitstream license' >/dev/null
  if [ "$FIREWALL" = on ] && ! ufw status | grep -q "Status: active"; then
    ufw --force enable >/dev/null
    log "ufw enabled (ssh ports: $(echo $ports))"
  else
    log "ufw rules added ($(ufw status | head -1))"
  fi
}

# --- run ---------------------------------------------------------------------------------------------------

# Web first: setup_control_env sets BS_HTTP_SPA_DIR only when $PREFIX/web exists.
has_role control && install_web
has_role control && install_node_bundle
has_role control && install_lockdown
if has_role license || { has_role control && [ "$EXT_DB" = 0 ]; }; then setup_postgres; fi
if has_role control; then [ "$EXT_REDIS" = 1 ] || setup_redis; setup_control_env; fi
if has_role license; then setup_license_env; fi
if has_role node; then setup_ffmpeg; setup_node_env; node_dirs; fi
has_role license && install_service license
has_role control && install_service control
has_role node && install_service node
has_role node && tune_node
setup_firewall

# --- summary ---------------------------------------------------------------------------------------------

sleep 2
echo
log "done. Installed under $PREFIX (configs in $PREFIX/etc, data in $PREFIX/data)"
for s in "${STARTED[@]}"; do
  printf '   %-12s %s\n' "$s" "$(systemctl is-active "$s" 2>/dev/null || true)"
done
# Run by the setup wizard (bs-setupd): the wizard itself shows what comes next.
if has_role control && [ -z "${BS_FROM_WIZARD:-}" ]; then
  echo
  # Until the wizard sets the domain there is no certificate: plain HTTP on
  # the IP. After it, https://<panel domain>:2083/<code>/ through Cloudflare.
  http="http://${PUBLIC_HOST}:$(panel_port)$(panel_path)"
  if [ -f "$PREFIX/data/control/setup.code" ]; then
    echo "   Open the setup wizard:  ${http}setup"
    echo "   One-time setup code:    $(cat "$PREFIX/data/control/setup.code")"
    echo "   Have the Global API Key and the email of a Cloudflare account ready: the wizard needs them."
    echo "   For safety, use a new Cloudflare account with only the domain of this panel."
    echo "   The key is at https://dash.cloudflare.com/profile/api-keys (Global API Key, View)."
    warn "the wizard runs over plain http:// until the domain and its certificate are set. To keep the password off the network, open it through an SSH tunnel:"
    echo "     ssh -L $(panel_port):127.0.0.1:$(panel_port) root@${PUBLIC_HOST}   then   http://127.0.0.1:$(panel_port)$(panel_path)setup (no setup code needed on loopback)"
  else
    echo "   Panel:  https://<panel domain>$(tls_suffix)$(panel_path)   (bs-access code shows the full address)"
  fi
fi
if has_role license; then
  echo
  echo "   License API:    http://${PUBLIC_HOST}:8070  (admin key: $PREFIX/data/license/admin.key)"
  echo "   Put HTTPS in front of it, then build panels with BS_LICENSE_URL=https://<that address> deploy/build.sh."
fi
