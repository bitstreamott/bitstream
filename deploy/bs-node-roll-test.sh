#!/usr/bin/env bash
# Check of bs-node-roll.sh with a fake systemctl. Run as root in a container:
#   docker run --rm -v "$PWD/deploy:/d:ro" ubuntu:24.04 bash /d/bs-node-roll-test.sh
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
export PREFIX=$W/p UNITS=$W/u RUN=$W/run
mkdir -p "$PREFIX"/{bin,etc,data/node,data/node-b} "$UNITS" "$RUN" "$W/fake"
id bs-node >/dev/null 2>&1 || useradd -r bs-node
cat >"$W/fake/systemctl" <<'F'
#!/usr/bin/env bash
echo "$*" >>"$RUN/log"
u=${*: -1}
case "$1" in
  is-active) [ -e "$RUN/$u" ] ;;
  start|restart) touch "$RUN/$u" ;;
  stop) rm -f "$RUN/$u" ;;
esac
F
printf '#!/bin/sh\nexit 0\n' >"$W/fake/ss"; cp "$W/fake/ss" "$W/fake/ufw"; chmod +x "$W/fake/"*
export PATH=$W/fake:$PATH
v() { mkdir -p "$W/$1"; echo "$1" >"$W/$1/bs-node"; cp "$here/systemd/bs-node.service" "$W/$1/"; }
roll() { : >"$RUN/log"; bash "$here/bs-node-roll.sh" "$@"; }
is() { [ "$(cat "$PREFIX/$1" 2>/dev/null || echo none)" = "$2" ] || { echo "FAIL line ${BASH_LINENO[0]}: $1 is not $2"; exit 1; }; }
untouched() { ! grep -qE "^(stop|restart|start) $1\$" "$RUN/log" || { echo "FAIL line ${BASH_LINENO[0]}: $1 was touched"; exit 1; }; }
v v1; v v2; v v3; v v4; v v5

rc=0; roll "$W/v1" || rc=$?; [ $rc = 3 ] || { echo "FAIL: no node must give 3"; exit 1; }
cp "$W/v1/bs-node" "$PREFIX/bin/bs-node"; echo id-a >"$PREFIX/data/node/node.json"; touch "$RUN/bs-node"
roll "$W/v1"; untouched bs-node; is bin/bs-node-b none          # same version
roll "$W/v2"; untouched bs-node; is bin/bs-node-b v2            # starts beside
echo id-b >"$PREFIX/data/node-b/node.json"; touch "$PREFIX/data/node-b/waiting"
roll "$W/v3"; untouched bs-node; is bin/bs-node-b v3            # replaces the waiting one
is data/node-b/node.json id-b
rm "$PREFIX/data/node-b/waiting"                                # the update starts
roll "$W/v4"; untouched bs-node; untouched bs-node-b; is next/bs-node v4
roll "$W/v5"; untouched bs-node; untouched bs-node-b; is next/bs-node v5
roll --next;  untouched bs-node; untouched bs-node-b; is next/bs-node v5
touch "$PREFIX/data/node/retired"; rm "$RUN/bs-node"            # the update ends
roll --next;  untouched bs-node-b; is bin/bs-node v5; is bin/bs-node-b v3; is next/bs-node none
[ ! -e "$PREFIX/data/node/retired" ] && [ -e "$RUN/bs-node" ]
grep -q "BS_ROLL_FROM=$PREFIX/data/node-b" "$PREFIX/etc/node-slot-a.env"
echo ok
