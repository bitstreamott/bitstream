#!/usr/bin/env bash
# bs-lockdown: keeps ufw on the control host in line with the panel lockdown
# ("accept only from panel proxies", Panel proxies page).
#
#   bs-lockdown sync     what the timer runs every minute: follow the panel
#   bs-lockdown off      emergency: open the public ports now and hold them
#                        open (the timer does nothing) until "resume"
#   bs-lockdown resume   follow the panel again
#   bs-lockdown status
#
# bs-control writes the allowlist every 30 s (data/control/edges/allowlist):
# "lockdown=on|off", then one "<ip> edge|node|db" per line. With the
# lockdown on, 80, 443, the panel port (4580) and 8443 are closed to everyone but those
# addresses (edges and direct nodes reach 8443; db hosts get any port). SSH
# rules are never touched. When the panel rolls the lockdown back (not
# confirmed in 5 minutes, or no proxy for 10 minutes) the file says off and
# the next run opens the ports again: that is the safety net.
set -euo pipefail

LIST=${BS_LOCKDOWN_LIST:-/opt/bitstream/data/control/edges/allowlist}
STATE=${BS_LOCKDOWN_STATE:-/opt/bitstream/data/lockdown.applied}
HOLD=${BS_LOCKDOWN_HOLD:-/opt/bitstream/data/lockdown.hold}
RESCUE=${BS_ACCESS_FILE:-/opt/bitstream/data/control/emergency-access}
TAG='bitstream lockdown'
PANEL=$(sed -n 's/^BS_HTTP_LISTEN=.*://p' /opt/bitstream/etc/control.env 2>/dev/null | tail -1)
PORTS="80 443 ${PANEL:-4580} 8443"

log() { printf 'bs-lockdown: %s\n' "$*"; }

want_on() { [ -f "$LIST" ] && grep -qx 'lockdown=on' "$LIST"; }

# rule IP KIND -> ufw arguments after allow/delete allow
rule() {
  case "$2" in
    db) echo "from $1 comment" ;;
    rescue) echo "from $1 to any port ${PANEL:-4580} proto tcp comment" ;; # bs-access allow
    *) echo "from $1 to any port 8443 proto tcp comment" ;;
  esac
}

open_ports() {
  local p ip kind
  for p in $PORTS; do ufw allow "$p/tcp" comment 'bitstream control' >/dev/null; done
  if [ -f "$STATE" ]; then
    while read -r ip kind; do
      # shellcheck disable=SC2046
      ufw --force delete allow $(rule "$ip" "$kind" | sed 's/ comment$//') >/dev/null 2>&1 || true
    done <"$STATE"
    rm -f "$STATE"
  fi
}

close_ports() {
  local new ip kind p
  new=$(mktemp)
  { grep -E '^[0-9A-Fa-f:.]+ (edge|node|db)$' "$LIST" || true
    # bs-access: IPs the owner let in from the server, until their end time.
    [ -f "$RESCUE" ] && awk -v now="$(date +%s)" 'NF == 2 && $2 > now {print $1 " rescue"}' "$RESCUE"
  } | sort -u >"$new"
  if ! grep -q ' edge$' "$new"; then
    log "no proxy address in the allowlist: leaving the ports open"
    rm -f "$new"; return 0
  fi
  # Allow first, close after: never a moment with nothing open.
  while read -r ip kind; do
    # shellcheck disable=SC2046
    ufw allow $(rule "$ip" "$kind") "$TAG" >/dev/null
  done <"$new"
  if [ -f "$STATE" ]; then
    while read -r ip kind; do
      grep -qx "$ip $kind" "$new" && continue
      # shellcheck disable=SC2046
      ufw --force delete allow $(rule "$ip" "$kind" | sed 's/ comment$//') >/dev/null 2>&1 || true
    done <"$STATE"
  fi
  for p in $PORTS; do ufw --force delete allow "$p/tcp" >/dev/null 2>&1 || true; done
  install -m 0600 "$new" "$STATE"; rm -f "$new"
}

case "${1:-sync}" in
  sync)
    [ -f "$HOLD" ] && exit 0
    ufw status | grep -q "Status: active" || exit 0
    if want_on; then close_ports; elif [ -f "$STATE" ]; then open_ports; log "lockdown off: public ports open"; fi
    ;;
  off)
    touch "$HOLD"; open_ports; log "public ports open and held. Run 'bs-lockdown resume' to follow the panel again." ;;
  resume)
    rm -f "$HOLD"; exec "$0" sync ;;
  status)
    if [ -f "$HOLD" ]; then echo "held open"; elif [ -f "$STATE" ]; then echo "closed to:"; cat "$STATE"; else echo "open"; fi ;;
  *)
    sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
