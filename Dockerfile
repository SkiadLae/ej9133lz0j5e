# Generic xray Dockerfile for Docker-based PaaS (Runway, Bitsreef, Hostingsurge, ...).
# One image, transport chosen at runtime by env vars (see entrypoint.sh).
# Single-stage: download + extract xray in the final image (no COPY --from),
# so a stale kaniko cache layer can never break the cross-stage copy.
ARG XRAY_VERSION=26.11.9
FROM alpine:latest
ARG XRAY_VERSION
RUN apk add --no-cache ca-certificates curl unzip \
 && mkdir -p /app \
 && curl -fSL -o /tmp/xray.zip https://github.com/XTLS/Xray-core/releases/download/v${XRAY_VERSION}/Xray-linux-64.zip \
 && unzip -o /tmp/xray.zip -d /tmp/xray \
 && test -x /tmp/xray/xray \
 && cp /tmp/xray/xray /app/xray \
 && chmod +x /app/xray \
 && rm -rf /tmp/xray.zip /tmp/xray \
 && chown -R 65534:65534 /app
COPY entrypoint.sh /app/entrypoint.sh
RUN chmod 755 /app/entrypoint.sh && chmod 755 /app
WORKDIR /app
USER 65534:65534
EXPOSE 8080
ENTRYPOINT ["/app/entrypoint.sh"]
