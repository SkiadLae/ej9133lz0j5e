#!/bin/sh
# Generic relay entrypoint for Docker-based PaaS.
# Env var names are generated per deployment by gen-deploy.py, so they
# differ on every deployment and cannot be listed in advance as proxy
# signatures. Do not hardcode a fixed neutral name here.
# Env vars (all set by the platform; names come from env-mapping.json):
#   PORT       - port the platform gives the container (default 8080)
#   DRD5C6WTT2U7 - client id (REQUIRED)
#   EXVFF64ZVIYG   - ws | xhttp | tcp  (default ws)
#   I8P2NIUP41OL   - WS/XHTTP path (default /7qpm7hik for ws, /olldyvit for xhttp)
#   TXBYYFWGLT2S - core version to bake in at build time (Dockerfile ARG)
# Examples (with the generated names substituted):
#   EXVFF64ZVIYG=ws    I8P2NIUP41OL=/7qpm7hik       -> WS+TLS
#   EXVFF64ZVIYG=xhttp I8P2NIUP41OL=/olldyvit    -> XHTTP+TLS
#   EXVFF64ZVIYG=tcp                     -> TCP+TLS
set -eu
PORT="${PORT:-8080}"
CID="${DRD5C6WTT2U7:?DRD5C6WTT2U7 env var is required}"
MD="${EXVFF64ZVIYG:-ws}"
# Enumerated modes (see templates/cases.py). Invalid value -> list all cases and exit.
case "$MD" in
  ws|xhttp|tcp) ;;
  *)
    echo "invalid EXVFF64ZVIYG='$MD'. Valid cases:" >&2
    echo "  ws    - WS+TLS /7qpm7hik (default)" >&2
    echo "  xhttp - XHTTP+TLS /olldyvit (edge returns 101 but strict clients get 'bad handshake')" >&2
    echo "  tcp   - TCP+TLS, no path (raw TCP platforms, edge terminates TLS)" >&2
    exit 2
    ;;
esac
if [ "$MD" = "ws" ]; then
  PTH="${I8P2NIUP41OL:-/7qpm7hik}"
elif [ "$MD" = "xhttp" ]; then
  PTH="${I8P2NIUP41OL:-/olldyvit}"
else
  PTH="${I8P2NIUP41OL:-/}"
fi

if [ "$MD" = "xhttp" ]; then
  STREAM="{\"network\": \"xhttp\", \"xhttpSettings\": {\"path\": \"$PTH\", \"mode\": \"auto\"}}"
elif [ "$MD" = "tcp" ]; then
  # Plain TCP inbound; TLS is terminated by the platform edge.
  STREAM='{"network": "tcp"}'
else
  STREAM="{\"network\": \"ws\", \"wsSettings\": {\"path\": \"$PTH\"}}"
fi

cat > /tmp/588phrq0.json <<EOF
{
  "log": {"loglevel": "warning"},
  "inbounds": [{
    "port": $PORT, "listen": "0.0.0.0", "protocol": "vless",
    "settings": {"clients": [{"id": "$CID"}], "decryption": "none"},
    "streamSettings": $STREAM
  }],
  "outbounds": [{"protocol": "freedom", "tag": "direct"}]
}
EOF
echo "relay starting: mode=$MD path=$PTH port=$PORT"
exec "/app/78fbq1j3" -config /tmp/588phrq0.json
