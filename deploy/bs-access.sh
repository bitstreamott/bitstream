#!/usr/bin/env bash
# bs-access: reach the panel when its domain or Cloudflare is down. Run as root
# on the panel server.
#
#   bs-access allow IP [TIME]   let IP open the panel directly for TIME
#                               (30m, 1h, 12h, 2d, 7d; default 1h, at most 7d)
#   bs-access remove IP         end it now
#   bs-access list              who is allowed and until when
#   bs-access myip              the address you are connected from over SSH
#   bs-access code              the panel address with its access code
#                               (also: bs-access link)
#   bs-access code new          a new access code (the old address stops working)
#
# An allowed IP gets past the panel lockdown, the "only by domain" rule and the
# panel IP list, on http://<server IP>:<panel port>. Sign in still needs the
# password and 2FA. The list is a plain file read by bs-control and bs-lockdown.
set -euo pipefail

FILE=${BS_ACCESS_FILE:-/opt/bitstream/data/control/emergency-access}
ENV=/opt/bitstream/etc/control.env

die() { printf 'bs-access: %s\n' "$*" >&2; exit 1; }
[ "$(id -u)" = 0 ] || die "run as root"

seconds() {
  case "$1" in
    *m) n=${1%m}; m=60 ;; *h) n=${1%h}; m=3600 ;; *d) n=${1%d}; m=86400 ;; *) n=x ;;
  esac
  case "$n" in ''|*[!0-9]*) die "time is like 30m, 2h or 2d" ;; esac
  s=$((n * m)); [ "$s" -ge 60 ] && [ "$s" -le 604800 ] || die "time must be from 1m to 7d"
  echo "$s"
}

check_ip() {
  case "$1" in */*|*-*|*,*|'') die "one IP address only, without / or ranges" ;; esac
  printf '%s' "$1" | grep -Eq '^([0-9]{1,3}\.){3}[0-9]{1,3}$|^[0-9A-Fa-f:]+$' || die "not an IP address: $1"
}

# keep: drop expired lines and IP $1.
keep() {
  local now; now=$(date +%s)
  [ -f "$FILE" ] || return 0
  awk -v ip="$1" -v now="$now" 'NF == 2 && $1 != ip && $2 > now' "$FILE"
}

apply() { # new content on stdin
  local tmp; tmp=$(mktemp)
  cat >"$tmp"; install -m 0644 "$tmp" "$FILE"; rm -f "$tmp"
  [ -x /opt/bitstream/bin/bs-lockdown ] && /opt/bitstream/bin/bs-lockdown sync || true
}

port() { local l; l=$(sed -n 's/^BS_HTTP_LISTEN=.*://p' "$ENV" 2>/dev/null | tail -1); echo "${l:-2082}"; }
code() { sed -n 's/^BS_HTTP_ACCESS_CODE=//p' "$ENV" 2>/dev/null | tail -1; }
server_ip() { ip -4 route get 1.1.1.1 2>/dev/null | awk '{for (i=1;i<NF;i++) if ($i=="src") {print $(i+1); exit}}'; }
address() { local c; c=$(code); echo "http://$(server_ip):$(port)/${c:+$c/}"; }
tls_port() { sed -n 's/^BS_HTTP_TLS_LISTEN=.*://p' "$ENV" 2>/dev/null | tail -1; }
# panel_domain: the admin panel domain saved in the panel (local database only).
panel_domain() {
  local dsn pg
  dsn=$(sed -n 's/^BS_DATABASE_URL=//p' "$ENV" 2>/dev/null | tail -1)
  case "$dsn" in *host=/var/run/postgresql*) ;; *) return 0 ;; esac
  pg=$(printf '%s' "$dsn" | sed -n 's/.*port=\([0-9]*\).*/\1/p')
  runuser -u postgres -- psql -p "${pg:-5432}" -d bitstream -qtA -c "SELECT value#>>'{}' FROM settings WHERE key='domains.admin_panel'" 2>/dev/null || true
}
# show_links: the addresses that open the panel now.
show_links() {
  local c d t; c=$(code); d=$(panel_domain); t=$(tls_port)
  if [ -n "$d" ]; then
    if [ -n "$t" ]; then echo "Panel: https://$d:$t/${c:+$c/}"; else echo "Panel: http://$d:$(port)/${c:+$c/}"; fi
    echo "By IP (only if the domain is down, after 'bs-access allow <your IP>'): $(address)"
  else
    echo "Panel: $(address)"
  fi
}

case "${1:-}" in
  allow)
    ip=${2:-}; check_ip "$ip"; s=$(seconds "${3:-1h}")
    until=$(( $(date +%s) + s ))
    { keep "$ip"; echo "$ip $until"; } | apply
    echo "$ip may open the panel until $(date -d "@$until" '+%Y-%m-%d %H:%M %Z')."
    echo "Open: $(address)"
    echo "End it sooner: bs-access remove $ip"
    ;;
  remove)
    ip=${2:-}; check_ip "$ip"; keep "$ip" | apply; echo "$ip removed." ;;
  list)
    lines=$(keep "")
    if [ -z "$lines" ]; then echo "No IP is allowed."; else
      printf '%s\n' "$lines" | while read -r ip until; do echo "$ip  until $(date -d "@$until" '+%Y-%m-%d %H:%M %Z')"; done
    fi ;;
  code)
    if [ "${2:-}" = new ]; then
      c=$(od -An -N8 -tx1 /dev/urandom | tr -dc 0-9a-f)
      if grep -q '^BS_HTTP_ACCESS_CODE=' "$ENV"; then sed -i "s/^BS_HTTP_ACCESS_CODE=.*/BS_HTTP_ACCESS_CODE=$c/" "$ENV"
      else echo "BS_HTTP_ACCESS_CODE=$c" >>"$ENV"; fi
      systemctl restart bs-control
      echo "New access code. The old address no longer opens the panel."
    fi
    show_links ;;
  link)
    show_links ;;
  myip)
    set -- ${SSH_CLIENT:-}; [ -n "${1:-}" ] && echo "$1" || die "not in an SSH session" ;;
  *)
    sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
