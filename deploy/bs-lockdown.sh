#!/usr/bin/env bash
# bs-lockdown: keeps ufw on the control host in line with the panel.
#
#   bs-lockdown sync     what the timer runs every minute: follow the panel
#   bs-lockdown off      emergency: open the public ports now and hold them
#                        open (the timer does nothing) until "resume"
#   bs-lockdown resume   follow the panel again
#   bs-lockdown status
#
# bs-control writes the allowlist every 30 s (data/control/edges/allowlist):
# "lockdown=on|off", "cloudflare=on|off", then one "<ip> edge|node|db" or
# "<cidr> cf" per line. Two modes close ports; SSH rules are never touched:
#
#   lockdown on    ("accept only from panel proxies"): the panel ports and 8443
#                  are closed to everyone but those addresses (edges and direct
#                  nodes reach 8443; db hosts get any port). When the panel
#                  rolls the lockdown back the file says off and the next run
#                  opens the ports again: that is the safety net.
#   cloudflare on  (the panel domain goes through the Cloudflare proxy): the
#                  panel ports (2082, 2083) accept only Cloudflare ranges.
#
# IPs let in with "bs-access allow" reach the panel ports in both modes.
set -euo pipefail

LIST=${BS_LOCKDOWN_LIST:-/opt/bitstream/data/control/edges/allowlist}
STATE=${BS_LOCKDOWN_STATE:-/opt/bitstream/data/lockdown.applied}
HOLD=${BS_LOCKDOWN_HOLD:-/opt/bitstream/data/lockdown.hold}
RESCUE=${BS_ACCESS_FILE:-/opt/bitstream/data/control/emergency-access}
ENV=${BS_CONTROL_ENV:-/opt/bitstream/etc/control.env}
TAG='bitstream lockdown'

port_of() { sed -n "s/^$1=.*://p" "$ENV" 2>/dev/null | tail -1; }
HTTP=$(port_of BS_HTTP_LISTEN); HTTP=${HTTP:-2082}
TLS=$(port_of BS_HTTP_TLS_LISTEN)
PANEL_PORTS="$HTTP${TLS:+ $TLS}"         # the panel and the client API
PORTS="$PANEL_PORTS 8443"                # what the modes may close
LEGACY=""                                # installs before v0.0.3 also had 80 and 443 open
[ "$HTTP" = 2082 ] || LEGACY="80 443"
MULTI=${PANEL_PORTS// /,}                # ufw: "port 2082,2083"

log() { printf 'bs-lockdown: %s\n' "$*"; }

mode() { # lockdown, cloudflare or off
  if [ -f "$LIST" ] && grep -qx 'lockdown=on' "$LIST"; then echo lockdown
  elif [ -f "$LIST" ] && grep -qx 'cloudflare=on' "$LIST"; then echo cloudflare
  else echo off; fi
}

# rule ADDR KIND -> ufw arguments after allow/delete allow
rule() {
  case "$2" in
    db) echo "from $1" ;;
    cf|rescue) echo "from $1 to any port $MULTI proto tcp" ;;
    *) echo "from $1 to any port 8443 proto tcp" ;;
  esac
}

rescue() { [ -f "$RESCUE" ] && awk -v now="$(date +%s)" 'NF == 2 && $2 > now {print $1 " rescue"}' "$RESCUE" || true; }

drop_state() { # remove the rules in STATE that are not in $1
  local ip kind
  [ -f "$STATE" ] || return 0
  while read -r ip kind; do
    [ -n "${1:-}" ] && grep -qx "$ip $kind" "$1" && continue
    # shellcheck disable=SC2046
    ufw --force delete allow $(rule "$ip" "$kind") >/dev/null 2>&1 || true
  done <"$STATE"
}

open_ports() {
  local p
  for p in $PORTS $LEGACY; do ufw allow "$p/tcp" comment 'bitstream control' >/dev/null; done
  drop_state ""
  rm -f "$STATE"
}

close_ports() { # $1: lockdown or cloudflare
  local new ip kind p shut
  new=$(mktemp)
  if [ "$1" = lockdown ]; then
    { grep -E '^[0-9A-Fa-f:.]+ (edge|node|db)$' "$LIST" || true; rescue; } | sort -u >"$new"
    if ! grep -q ' edge$' "$new"; then log "no proxy address in the allowlist: leaving the ports open"; rm -f "$new"; return 0; fi
    shut="$PORTS $LEGACY"
  else
    { grep -E '^[0-9A-Fa-f:.]+/[0-9]+ cf$' "$LIST" || true; rescue; } | sort -u >"$new"
    if ! grep -q ' cf$' "$new"; then log "no Cloudflare range in the allowlist: leaving the ports open"; rm -f "$new"; return 0; fi
    shut="$PANEL_PORTS $LEGACY"
  fi
  # Allow first, close after: never a moment with nothing open.
  while read -r ip kind; do
    # shellcheck disable=SC2046
    ufw allow $(rule "$ip" "$kind") comment "$TAG" >/dev/null
  done <"$new"
  drop_state "$new"
  for p in $PORTS $LEGACY; do
    case " $shut " in
      *" $p "*) ufw --force delete allow "$p/tcp" >/dev/null 2>&1 || true ;;
      *) ufw allow "$p/tcp" comment 'bitstream control' >/dev/null ;; # the other mode had closed it
    esac
  done
  install -m 0600 "$new" "$STATE"; rm -f "$new"
}

case "${1:-sync}" in
  sync)
    [ -f "$HOLD" ] && exit 0
    ufw status | grep -q "Status: active" || exit 0
    m=$(mode)
    if [ "$m" != off ]; then close_ports "$m"
    elif [ -f "$STATE" ]; then open_ports; log "public ports open"; fi
    ;;
  off)
    touch "$HOLD"; open_ports; log "public ports open and held. Run 'bs-lockdown resume' to follow the panel again." ;;
  resume)
    rm -f "$HOLD"; exec "$0" sync ;;
  status)
    if [ -f "$HOLD" ]; then echo "held open"; elif [ -f "$STATE" ]; then echo "mode $(mode), open to:"; cat "$STATE"; else echo "open"; fi ;;
  *)
    sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
