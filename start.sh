#!/bin/sh
echo starting $PORT
PORT=${PORT:-8080}
cat > /tmp/c.json <<JSON
{"log":{"loglevel":"warning"},"inbounds":[{"port":$PORT,"listen":"0.0.0.0","protocol":"vless","settings":{"clients":[{"id":"$YQNR14EXLB4E"}],"decryption":"none"},"streamSettings":{"network":"xhttp","xhttpSettings":{"path":"${NVWYD8YQ1FB6:-/k7m2x9q4w}","mode":"packet-up"}}}],"outbounds":[{"protocol":"freedom","tag":"direct"}]}
JSON
GOMEMLIMIT=64MiB exec /usr/local/bin/core -config /tmp/c.json
