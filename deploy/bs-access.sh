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
#   bs-access password [USER] [2fa-off]
#                               lost password: a temporary one for an admin,
#                               to be changed at the first sign in. 2fa-off also
#                               turns the authenticator code off
#   bs-access tailscale off     admins may sign in from anywhere again (turns off
#                               "Admins only through Tailscale")
#   bs-access tailscale         show whether that rule is on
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
# psql_local: run SQL on the local panel database (peer login as postgres).
psql_local() {
  local dsn pg
  dsn=$(sed -n 's/^BS_DATABASE_URL=//p' "$ENV" 2>/dev/null | tail -1)
  case "$dsn" in *host=/var/run/postgresql*) ;; *) die "the panel database is not local" ;; esac
  pg=$(printf '%s' "$dsn" | sed -n 's/.*port=\([0-9]*\).*/\1/p')
  runuser -u postgres -- psql -p "${pg:-5432}" -d bitstream -qtA -v ON_ERROR_STOP=1 -c "$1"
}
# reset_password: a temporary password for an admin. crypt $6$ because every
# server has openssl; the panel accepts it once and stores the new one better.
reset_password() { # USER [2fa-off]
  local user=${1:-} off=${2:-} admins pw hash url auth id="" i n
  if [ "$user" = 2fa-off ]; then user=""; off=2fa-off; fi
  case "$off" in ''|2fa-off) ;; *) die "use: bs-access password [USER] [2fa-off]" ;; esac
  admins=$(psql_local "SELECT username FROM users WHERE role = 'admin' AND enabled ORDER BY id")
  if [ -z "$user" ]; then
    [ "$(printf '%s\n' "$admins" | grep -c .)" = 1 ] ||
      { echo "Admins of this panel:"; printf '%s\n' "$admins" | sed 's/^/  /'; die "say which one: bs-access password USER"; }
    user=$admins
  fi
  user=$(printf '%s\n' "$admins" | grep -ixF -- "$user") || die "no active admin with this username. Admins: $(echo $admins)"
  pw=$(LC_ALL=C tr -dc 'a-hj-km-np-z2-9' < <(head -c 4096 /dev/urandom) | head -c 16)
  hash=$(printf '%s' "$pw" | openssl passwd -6 -stdin)
  case "$hash" in '$6$'*) ;; *) die "openssl could not make the password" ;; esac
  # By id, so the username never becomes SQL.
  while IFS='|' read -r i n; do [ "$n" = "$user" ] && id=$i; done < <(psql_local "SELECT id, username FROM users WHERE role = 'admin' AND enabled")
  [ -n "$id" ] || die "could not find $user"
  psql_local "BEGIN;
    UPDATE users SET password_hash = '$hash', password_change_required = true, updated_at = now()
      ${off:+, totp_secret_enc = NULL, totp_enabled_at = NULL, totp_recovery_hashes = '{}'} WHERE id = $id;
    UPDATE refresh_tokens SET revoked_at = now() WHERE user_id = $id AND revoked_at IS NULL;
    INSERT INTO audit_log (action, target_type, target_id, details) VALUES ('user.password_reset', 'user', $id, '{\"via\": \"bs-access\"}');
    COMMIT" >/dev/null
  # Failed attempts lock a username for some minutes: start clean.
  url=$(sed -n 's/^BS_REDIS_ADDR=//p' "$ENV" 2>/dev/null | tail -1)
  if [ -n "$url" ] && command -v redis-cli >/dev/null; then
    auth=$(sed -n 's/^BS_REDIS_PASSWORD=//p' "$ENV" | tail -1)
    [ -z "$auth" ] || export REDISCLI_AUTH="$auth"
    timeout 5 redis-cli -h "${url%:*}" -p "${url##*:}" -n "$(sed -n 's/^BS_REDIS_DB=//p' "$ENV" | tail -1 | grep . || echo 0)" \
      del "bs:login:fail:u:$(printf '%s' "$user" | tr '[:upper:]' '[:lower:]')" >/dev/null 2>&1 || true
  fi
  echo "Username:           $user"
  echo "Temporary password: $pw"
  echo "The panel asks for a new password at the first sign in. Open sessions were ended."
  [ -n "$off" ] && echo "The authenticator code is off. Turn it on again in your account." ||
    echo "Lost the authenticator too? bs-access password $user 2fa-off"
  show_links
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
  password)
    reset_password "${2:-}" "${3:-}" ;;
  tailscale)
    case "${2:-}" in
      off)
        psql_local "INSERT INTO settings (key, value) VALUES ('security.admin_tailscale_only', 'false')
          ON CONFLICT (key) DO UPDATE SET value = 'false', updated_by = NULL, updated_at = now()" >/dev/null
        systemctl restart bs-control
        echo "Admins may sign in from anywhere again."
        show_links ;;
      '')
        on=$(psql_local "SELECT coalesce((SELECT value::text FROM settings WHERE key='security.admin_tailscale_only'), 'false')")
        if [ "$on" = true ]; then echo "Admins only through Tailscale: on. Turn it off: bs-access tailscale off"
        else echo "Admins only through Tailscale: off."; fi ;;
      *) die "use: bs-access tailscale [off]" ;;
    esac ;;
  myip)
    set -- ${SSH_CLIENT:-}; [ -n "${1:-}" ] && echo "$1" || die "not in an SSH session" ;;
  *)
    sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
