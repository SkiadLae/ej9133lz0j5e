#!/bin/sh
# trigger: remoud redeploy 2026-12-04
# Generic relay entrypoint for Docker-based PaaS.
# Env vars (all set by the platform or by `runway app config set` / deploy env):
#   PORT       - port the platform gives the container (default 8080)
#   CLIENT_ID  - client UUID (REQUIRED). Neutral name: platforms now flag env
#                vars named UUID / WS_PATH as proxy signatures ("app looks like
#                an xray/vless proxy"), so new deployments must use CLIENT_ID,
#                APP_PATH and APP_MODE. Old names UUID / WSPATH / TRANSPORT
#                still work as fallback for existing deployments.
#   APP_MODE   - ws | xhttp | tcp  (default ws)
#   APP_PATH   - WS/XHTTP path (default /ws for ws, /xhttp for xhttp)
#   CORE_VERSION - core version to bake in at build time (Dockerfile ARG, default 26.11.9)
# Examples:
#   APP_MODE=ws    APP_PATH=/ws       -> WS+TLS (Eurobase, Zode, Blaxel, Upstash)
#   APP_MODE=xhttp APP_PATH=/xhttp    -> XHTTP+TLS (Runway: WS upgrade fails at edge)
#   APP_MODE=tcp                     -> TCP+TLS (raw TCP platforms)
set -eu
PORT="${PORT:-8080}"
CLIENT_ID="${CLIENT_ID:-${UUID:?CLIENT_ID env var is required}}"
MODE="${APP_MODE:-${TRANSPORT:-ws}}"
# Enumerated modes (see templates/cases.py). Invalid value -> list all cases and exit.
case "$MODE" in
  ws|xhttp|tcp) ;;
  *)
    echo "invalid APP_MODE='$MODE'. Valid cases:" >&2
    echo "  ws    - WS+TLS /ws (default; Eurobase, Zode, Blaxel, Upstash)" >&2
    echo "  xhttp - XHTTP+TLS /xhttp (edge returns 101 but strict clients get 'bad handshake', e.g. Runway)" >&2
    echo "  tcp   - TCP+TLS, no path (raw TCP platforms, edge terminates TLS)" >&2
    exit 2
    ;;
esac
if [ "$MODE" = "ws" ]; then
  APP_PATH="${APP_PATH:-${WSPATH:-/ws}}"
elif [ "$MODE" = "xhttp" ]; then
  APP_PATH="${APP_PATH:-${WSPATH:-/xhttp}}"
else
  APP_PATH="${APP_PATH:-${WSPATH:-/}}"
fi

if [ "$MODE" = "xhttp" ]; then
  STREAM="{\"network\": \"xhttp\", \"xhttpSettings\": {\"path\": \"$APP_PATH\", \"mode\": \"auto\"}}"
elif [ "$MODE" = "tcp" ]; then
  # Plain TCP inbound; TLS is terminated by the platform edge.
  STREAM='{"network": "tcp"}'
else
  STREAM="{\"network\": \"ws\", \"wsSettings\": {\"path\": \"$APP_PATH\"}}"
fi

cat > /tmp/relay-config.json <<EOF
{
  "log": {"loglevel": "warning"},
  "inbounds": [{
    "port": $PORT, "listen": "0.0.0.0", "protocol": "vless",
    "settings": {"clients": [{"id": "$CLIENT_ID"}], "decryption": "none"},
    "streamSettings": $STREAM
  }],
  "outbounds": [{"protocol": "freedom", "tag": "direct"}]
}
EOF
echo "relay starting: mode=$MODE path=$APP_PATH port=$PORT"
exec "${CORE_BIN:-${XRAY_BIN:-/app/relay}}" -config /tmp/relay-config.json
