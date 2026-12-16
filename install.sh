#!/usr/bin/env bash
# RedLinePanel — branded installer for the supplied reseller panel (Ubuntu 22/24).
set -Eeuo pipefail
DIR=/usr/local/rpanel
SERVICE=rpanel
HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CHANNEL=https://t.me/RedLineVpn
if [[ -t 1 && ${TERM:-dumb} != dumb && -z ${NO_COLOR:-} ]]; then
  RED=$'\033[1;31m'; WHITE=$'\033[1;37m'; GREEN=$'\033[1;32m'; YELLOW=$'\033[1;33m'; CYAN=$'\033[1;36m'; DIM=$'\033[2m'; RESET=$'\033[0m'
else
  RED=''; WHITE=''; GREEN=''; YELLOW=''; CYAN=''; DIM=''; RESET=''
fi
trap 'printf "%s" "$RESET"' EXIT
trap 'printf "\n%s[ERROR]%s Installation stopped at line %s.\n" "$RED" "$RESET" "$LINENO" >&2' ERR
line() { printf '%s%s%s\n' "$RED" '============================================================' "$RESET"; }
step() { printf '\n%s[%s]%s %s%s%s\n' "$RED" "$1" "$RESET" "$WHITE" "$2" "$RESET"; }
ok() { printf '%s[ OK ]%s %s\n' "$GREEN" "$RESET" "$*"; }
warn() { printf '%s[WARN]%s %s\n' "$YELLOW" "$RESET" "$*" >&2; }
die() { printf '%s[FAIL]%s %s\n' "$RED" "$RESET" "$*" >&2; exit 1; }
ask() { printf '%s > %s%s%s ' "$RED" "$CYAN" "$1" "$RESET"; }
run_setup() {
  printf '%s' "$CYAN"
  local rc=0
  "$DIR/rpanel" -config "$DIR/config.json" setup || rc=$?
  printf '%s\n' "$RESET"
  return "$rc"
}

line
printf '%s\n' "$RED"
cat <<'BANNER'
  ____          _ _     _            ____                  _
 |  _ \ ___  __| | |   (_)_ __   ___|  _ \ __ _ _ __   ___| |
 | |_) / _ \/ _` | |   | | '_ \ / _ \ |_) / _` | '_ \ / _ \ |
 |  _ <  __/ (_| | |___| | | | |  __/  __/ (_| | | | |  __/ |
 |_| \_\___|\__,_|_____|_|_| |_|\___|_|   \__,_|_| |_|\___|_|
BANNER
printf '%s%s  3X-UI Reseller Management | Core 2.13.0%s\n' "$RESET" "$WHITE" "$RESET"
printf '  %sTelegram:%s @RedLineVpn\n  %sChannel:%s  %s\n' "$CYAN" "$RESET" "$CYAN" "$RESET" "$CHANNEL"
printf '  %sProject:%s  https://github.com/mani1234mk/RedLinePanel\n' "$CYAN" "$RESET"
line

step 01 'System checks / بررسی سیستم'
[[ $(id -u) == 0 ]] || die 'Run as root: sudo bash install.sh'
for cmd in systemctl install sha256sum python3 ss; do
  command -v "$cmd" >/dev/null || die "Missing dependency: $cmd"
done
case "$(uname -m)" in
  x86_64|amd64) BIN=rpanel-linux-amd64 ;;
  aarch64|arm64) BIN=rpanel-linux-arm64 ;;
  *) die "Unsupported architecture: $(uname -m)" ;;
esac
[[ -f "$HERE/$BIN" && -f "$HERE/SHA256SUMS" ]] || die 'Extract or clone the full project first; install.sh alone is not sufficient.'
(cd "$HERE" && grep -F "  $BIN" SHA256SUMS | sha256sum --check --status) || die 'Binary checksum verification failed.'
ok "Architecture: $(uname -m) | Binary integrity verified"

step 02 'Install core / نصب هسته'
umask 077
mkdir -p "$DIR/certs"
if [[ -f "$DIR/config.json" ]]; then
  ok 'Existing configuration detected; preserving config.json, data.json and certificates.'
fi
if systemctl is-active --quiet "$SERVICE"; then systemctl stop "$SERVICE"; fi
install -m 755 "$HERE/$BIN" "$DIR/rpanel"
install -m 755 "$HERE/redlinepanel" /usr/local/bin/redlinepanel
# Legacy CLI: retain its original behavior for existing scripts and automation.
cat > /usr/local/bin/rpanel <<'WRAPPER'
#!/bin/sh
cd /usr/local/rpanel && exec /usr/local/rpanel/rpanel -config /usr/local/rpanel/config.json "$@"
WRAPPER
chmod 755 /usr/local/bin/rpanel
cd "$DIR"
ok 'Core and management command installed.'

step 03 'Initial setup / تنظیمات اتصال'
if [[ ! -f config.json ]]; then
  printf '%s  آدرس و توکن 3x-ui، دامنه‌ها و پورت را وارد کنید.%s\n' "$DIM" "$RESET"
  run_setup || die 'Core setup failed.'
else
  ok 'Existing configuration retained.'
fi
# Read JSON without printing any credentials or relying on JSON formatting.
json_field() {
  python3 - "$1" <<'PY'
import json, sys
with open('config.json', encoding='utf-8') as f:
    data = json.load(f)
v = data.get(sys.argv[1], '')
print(v if isinstance(v, str) else '')
PY
}
PANEL=$(json_field panel_domain)
SUB=$(json_field sub_domain)
LISTEN=$(json_field listen)
PORT=${LISTEN##*:}
CERT=$(json_field cert_file)
[[ "$PORT" =~ ^[0-9]{1,5}$ ]] && (( 10#$PORT >= 1 && 10#$PORT <= 65535 )) || die 'Invalid listen port in config.json; check redlinepanel setup.'
ok "Listen port: $PORT"

step 04 'SSL / گواهی امنیتی'
if [[ -z "$CERT" && -n "$PANEL" ]]; then
  printf '  %sدامنه‌ها باید به IP این سرور اشاره کنند؛ Cloudflare: DNS only. پورت 80 آزاد باشد.%s\n' "$DIM" "$RESET"
  printf '  Panel: %s\n  Subscription: %s\n' "$PANEL" "${SUB:-$PANEL}"
  ask 'گواهی رایگان Let’s Encrypt دریافت شود؟ [y/N]:'
  read -r ans || ans=n
  if [[ $ans == [yY] ]]; then
    if ! command -v socat >/dev/null; then
      apt-get install -y socat || die 'Could not install socat.'
    fi
    ACME="$HOME/.acme.sh/acme.sh"
    if [[ ! -x "$ACME" ]]; then
      command -v curl >/dev/null || die 'curl is required for SSL setup.'
      # Official acme.sh installer used by the original package.
      curl -fsSL https://get.acme.sh | sh -s email="admin@$PANEL"
    fi
    DOMS=(-d "$PANEL")
    [[ -z "$SUB" || "$SUB" == "$PANEL" ]] || DOMS+=(-d "$SUB")
    if "$ACME" --issue --standalone "${DOMS[@]}" --server letsencrypt --keylength ec-256; then :; else warn 'Certificate issuance did not report success; checking for an existing certificate.'; fi
    if "$ACME" --install-cert -d "$PANEL" --ecc --key-file "$DIR/certs/key.pem" --fullchain-file "$DIR/certs/fullchain.pem" --reloadcmd 'systemctl restart rpanel'; then
      python3 - <<'PY'
import json, os, tempfile
p='config.json'
with open(p, encoding='utf-8') as f: d=json.load(f)
d['cert_file']='/usr/local/rpanel/certs/fullchain.pem'
d['key_file']='/usr/local/rpanel/certs/key.pem'
fd, tmp = tempfile.mkstemp(dir='.', prefix='.config-')
try:
    os.fchmod(fd, 0o600)
    with os.fdopen(fd, 'w', encoding='utf-8') as f: json.dump(d,f,ensure_ascii=False,indent=2); f.write('\n')
    os.replace(tmp,p)
finally:
    if os.path.exists(tmp): os.unlink(tmp)
PY
      ok 'SSL certificate installed.'
    else
      warn 'SSL installation failed; do not enter credentials over HTTP. Re-run the installer to retry.'
    fi
  fi
elif [[ -n "$CERT" ]]; then
  ok 'Existing SSL configuration retained.'
fi
CERT=$(json_field cert_file)
[[ -n "$CERT" ]] || warn 'No SSL certificate is configured. Do not expose or log in to this panel over plain HTTP.'

step 05 'Administrator / مدیر کل'
if ! grep -q '"username": *"[^"]' data.json 2>/dev/null; then
  while :; do
    ask 'نام کاربری مدیر:'
    read -r AU || die 'Input closed.'
    [[ -n "$AU" ]] && break
    warn 'Username cannot be empty.'
  done
  while :; do
    ask 'رمز مدیر (حداقل ۸ کاراکتر):'
    read -r -s AP || die 'Input closed.'; printf '\n'
    [[ ${#AP} -ge 8 ]] && break
    warn 'Password must be at least 8 characters.'
  done
  "$DIR/rpanel" -config "$DIR/config.json" set-admin "$AU" "$AP"
  unset AP
  ok 'Administrator configured.'
else
  ok 'Existing administrator data retained.'
fi

step 06 'Service / راه‌اندازی سرویس'
cat > /etc/systemd/system/rpanel.service <<UNIT
[Unit]
Description=RedLinePanel reseller management (RedLineVpn)
After=network-online.target
Wants=network-online.target

[Service]
WorkingDirectory=$DIR
ExecStart=$DIR/rpanel -config $DIR/config.json
Restart=always
RestartSec=3
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
Alias=redlinepanel.service
UNIT
if ss -ltn | grep -qE ":${PORT}[[:space:]]"; then
  warn "Port $PORT may be occupied. Use redlinepanel setup to change it."
fi
systemctl daemon-reload
systemctl enable "$SERVICE" >/dev/null
systemctl restart "$SERVICE"
if [[ -n "$CERT" ]] && command -v ufw >/dev/null && ufw status | grep -q 'Status: active'; then
  if ufw allow "$PORT"/tcp >/dev/null; then ok "Firewall: TCP $PORT allowed"; else warn 'Could not update UFW.'; fi
elif [[ -z "$CERT" ]]; then
  warn 'No automatic firewall opening without SSL; existing firewall rules are unchanged.'
fi
sleep 1
systemctl is-active --quiet "$SERVICE" || die 'Service did not start. Run: redlinepanel logs'
ok 'RedLinePanel service is active.'

step 07 'Connection check / تست اتصال'
if "$DIR/rpanel" -config "$DIR/config.json" check; then ok 'Core connection check completed.'; else warn 'Connection check failed; run redlinepanel check to troubleshoot.'; fi
SCHEME=http; [[ -z "$CERT" ]] || SCHEME=https
printf '\n'; line
printf '%s  REDLINEPANEL | INSTALLATION COMPLETE%s\n' "$GREEN" "$RESET"
printf '  Panel:    %s%s://%s:%s%s\n' "$WHITE" "$SCHEME" "${PANEL:-SERVER-IP}" "$PORT" "$RESET"
printf '  Manage:   %sredlinepanel%s\n' "$CYAN" "$RESET"
printf '  Telegram: @RedLineVpn | %s\n' "$CHANNEL"
line
