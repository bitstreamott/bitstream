#!/usr/bin/env bash
# Puts a new bs-node on a server without cutting viewers. A restart cuts every
# one of them, so the new version starts next to the running one, in the other
# slot (bs-node or bs-node-b), and the panel moves the viewers over.
#
#   bs-node-roll.sh DIR [rules|off]   DIR holds bs-node and bs-node.service;
#                                     "off" leaves ufw alone. Exit 3: no
#                                     bs-node runs here, nothing was done.
#   bs-node-roll.sh --next            what bs-node-next.timer runs
#
# What happens to the new version:
#   one bs-node runs             it starts next to it and waits for the panel
#   one runs and another waits   it takes the place of the waiting one
#   viewers are moving           it is kept in next/ and starts when they are done
#
# Files in a state directory: "retired" means that version was replaced and
# must not run again (also after a reboot), "waiting" that nobody is on it yet.
# bs-provision.sh sources this file; bs-node writes both files.

PREFIX=${PREFIX:-/opt/bitstream}
UNITS=${UNITS:-/etc/systemd/system}
declare -F log >/dev/null || log() { printf '==> %s\n' "$*"; }
declare -F warn >/dev/null || warn() { printf 'warning: %s\n' "$*" >&2; }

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

# write_node_unit UNIT TEMPLATE: bs-node.service, or the second slot made from it.
write_node_unit() {
  local f="$UNITS/$1.service" d k
  install -m 0644 "$2" "$f"
  [ "$1" = bs-node ] || sed -i 's|/bin/bs-node$|/bin/bs-node-b|; s|node-slot-a\.env|node-slot-b.env|' "$f"
  # A custom vod_dir or archive_dir goes into the unit's own ReadWritePaths.
  # The unit is copied fresh each run, so this stays idempotent.
  for k in BS_VOD_DIR BS_ARCHIVE_DIR; do
    d=$(sed -n "s/^$k=//p" "$PREFIX/etc/node.env" 2>/dev/null | tail -1 || true)
    [ -n "$d" ] || continue
    grep -Eq "^ReadWritePaths=.*[ =-]$d( |\$)" "$f" || sed -i "s|^ReadWritePaths=.*|& -$d|" "$f"
  done
}

put_binary() { install -m 0755 "$1" "$PREFIX/bin/$2.new" && mv -f "$PREFIX/bin/$2.new" "$PREFIX/bin/$2"; }

forget_next() {
  rm -rf "$PREFIX/next"
  systemctl disable --now bs-node-next.timer >/dev/null 2>&1 || true
}

start_beside() { # LIVE_UNIT DIR FIREWALL
  local live=$1 src=$2 new=bs-node-b dir from env pair p
  [ "$live" = bs-node-b ] && new=bs-node
  dir=$(slot_dir "$new"); from=$(slot_dir "$live"); env=$(slot_env "$new")
  if ! pair=$(free_pair); then
    warn "no free ports for the new version of bs-node (2052/2053, 2086/2087, 2095/2096). The running version stays."
    return 1
  fi
  systemctl disable "$new" >/dev/null 2>&1 || true
  systemctl stop "$new" 2>/dev/null || true
  install -d -m 0700 -o bs-node -g bs-node "$dir" "$dir/work"
  # Only the identity of the version that left. Its folder may hold the archive.
  rm -f "$dir"/{retired,waiting,node.json,cert.pem,key.pem,ca.pem}
  [ -f "$from/capacity.json" ] && install -m 0600 -o bs-node -g bs-node "$from/capacity.json" "$dir/capacity.json"
  put_binary "$src/bs-node" "$new" || return 1
  cat >"$env" <<EOF
BS_LISTEN=:${pair% *}
BS_LISTEN_TLS=:${pair#* }
BS_STATE_DIR=$dir
BS_WORK_DIR=$dir/work
BS_ROLL_FROM=$from
EOF
  chown root:bs-node "$env"; chmod 0640 "$env"
  write_node_unit "$new" "$src/bs-node.service"
  if [ -f "$UNITS/$live.service.d/memory.conf" ]; then
    install -D -m 0644 "$UNITS/$live.service.d/memory.conf" "$UNITS/$new.service.d/memory.conf"
  fi
  if [ "$3" != off ]; then for p in $pair; do ufw allow "$p/tcp" comment 'bitstream node' >/dev/null; done; fi
  systemctl daemon-reload
  systemctl enable "$new" >/dev/null 2>&1
  systemctl start "$new"
  log "the new bs-node waits next to the running one (ports ${pair/ /, }). Nobody was disconnected."
  log "to start the update: panel, Servers, open this server, Start update"
}

keep_for_later() { # DIR FIREWALL
  install -d -m 0755 "$PREFIX/next"
  install -m 0755 "$1/bs-node" "$PREFIX/next/bs-node"
  install -m 0644 "$1/bs-node.service" "$PREFIX/next/bs-node.service"
  echo "$2" >"$PREFIX/next/firewall"
  install -m 0755 "${BASH_SOURCE[0]}" "$PREFIX/bin/bs-node-roll"
  cat >"$UNITS/bs-node-next.service" <<EOF
[Unit]
Description=Start the next bs-node version once the update in progress ends

[Service]
Type=oneshot
ExecStart=$PREFIX/bin/bs-node-roll --next
EOF
  cat >"$UNITS/bs-node-next.timer" <<EOF
[Unit]
Description=Look every minute whether the next bs-node version can start

[Timer]
OnActiveSec=1min
OnUnitActiveSec=1min
AccuracySec=5s

[Install]
WantedBy=timers.target
EOF
  systemctl daemon-reload
  systemctl enable --now bs-node-next.timer >/dev/null 2>&1
  log "viewers are moving to another version right now. This one is kept and starts next to it when they are done."
}

roll_node() { # DIR FIREWALL
  local live u waiting=""
  live=$(live_nodes)
  [ -n "$live" ] || return 3
  for u in $live; do
    if cmp -s "$1/bs-node" "$PREFIX/bin/$u"; then
      log "$u is already this version: not restarted"
      forget_next
      return 0
    fi
    [ -e "$(slot_dir "$u")/waiting" ] && waiting=$u
  done
  if [ -n "$waiting" ]; then
    # It keeps its identity and ports: only the program changes.
    put_binary "$1/bs-node" "$waiting" || return 1
    write_node_unit "$waiting" "$1/bs-node.service"
    systemctl daemon-reload
    systemctl restart "$waiting"
    log "the version that was waiting was replaced by this one. Nobody was disconnected."
  elif [ "$live" = "${live%$'\n'*}" ]; then
    start_beside "$live" "$1" "$2" || return 1
  else
    keep_for_later "$1" "$2"
    return 0
  fi
  forget_next
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  set -euo pipefail
  case "${1:-}" in
    --next)
      [ -f "$PREFIX/next/bs-node" ] || { forget_next; exit 0; }
      # Still two: their viewers are moving. None: the machine is starting.
      u=$(live_nodes)
      case "$u" in
        "") exit 0 ;;
        *$'\n'*) [ -e "$PREFIX/data/node/waiting" ] || [ -e "$PREFIX/data/node-b/waiting" ] || exit 0 ;;
      esac
      d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
      cp -p "$PREFIX/next/"* "$d/"
      roll_node "$d" "$(cat "$d/firewall")" ;;
    ""|-*) sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
    *) roll_node "$1" "${2:-rules}" ;;
  esac
fi
