#!/bin/sh
# trigger: remoud redeploy 2026-12-04
# Generic xray entrypoint for Docker-based PaaS.
# Env vars (all set by the platform or by `runway app config set` / deploy env):
#   PORT       - port the platform gives the container (default 8080)
#   UUID       - VLESS client UUID (REQUIRED)
#   TRANSPORT  - ws | xhttp | tcp  (default ws)
#   WSPATH     - WS/XHTTP path (default /ws for ws, /xhttp for xhttp)
#   XRAY_VERSION - xray version to bake in at build time (Dockerfile ARG, default 25.10.15)
# Examples:
#   TRANSPORT=ws    WSPATH=/ws       -> VLESS+WS+TLS (Eurobase, Zode, Blaxel, Upstash)
#   TRANSPORT=xhttp WSPATH=/xhttp    -> VLESS+XHTTP+TLS (Runway: WS upgrade fails at edge)
#   TRANSPORT=tcp                     -> VLESS+TCP+TLS (raw TCP platforms)
set -eu
PORT="${PORT:-8080}"
UUID="${UUID:?UUID env var is required}"
TRANSPORT="${TRANSPORT:-ws}"
# Enumerated transports (see templates/cases.py). Invalid value -> list all cases and exit.
case "$TRANSPORT" in
  ws|xhttp|tcp) ;;
  
  *)
    echo "invalid TRANSPORT='$TRANSPORT'. Valid cases:" >&2
    echo "  ws    - VLESS+WS+TLS /ws (default; Eurobase, Zode, Blaxel, Upstash)" >&2
    echo "  xhttp - VLESS+XHTTP+TLS /xhttp (edge returns 101 but strict clients get 'bad handshake', e.g. Runway)" >&2
    echo "  tcp   - VLESS+TCP+TLS, no path (raw TCP platforms, edge terminates TLS)" >&2
    exit 2
    ;;
esac
if [ "$TRANSPORT" = "ws" ]; then
  WSPATH="${WSPATH:-/ws}"
elif [ "$TRANSPORT" = "xhttp" ]; then
  WSPATH="${WSPATH:-/xhttp}"
else
  WSPATH="${WSPATH:-/}"
fi

if [ "$TRANSPORT" = "xhttp" ]; then
  STREAM="{\"network\": \"xhttp\", \"xhttpSettings\": {\"path\": \"$WSPATH\", \"mode\": \"auto\"}}"
elif [ "$TRANSPORT" = "tcp" ]; then
  # Plain TCP inbound; TLS is terminated by the platform edge.
  STREAM='{"network": "tcp"}'
else
  STREAM="{\"network\": \"ws\", \"wsSettings\": {\"path\": \"$WSPATH\"}}"
fi

cat > /tmp/xray-config.json <<EOF
{
  "log": {"loglevel": "warning"},
  "inbounds": [{
    "port": $PORT, "listen": "0.0.0.0", "protocol": "vless",
    "settings": {"clients": [{"id": "$UUID"}], "decryption": "none"},
    "streamSettings": $STREAM
  }],
  "outbounds": [{"protocol": "freedom", "tag": "direct"}]
}
EOF
echo "xray starting: transport=$TRANSPORT path=$WSPATH port=$PORT"
exec /app/xray -config /tmp/xray-config.json
