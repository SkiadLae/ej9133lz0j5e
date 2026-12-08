# Generic relay Dockerfile for Docker-based PaaS (Runway, Bitsreef, Hostingsurge, ...).
# One image, transport chosen at runtime by env vars (see entrypoint.sh).
# Single-stage: download + extract the core in the final image (no COPY --from),
# so a stale kaniko cache layer can never break the cross-stage copy.
ARG CORE_VERSION=26.11.9
FROM alpine:latest
ARG CORE_VERSION
RUN apk add --no-cache ca-certificates curl unzip \
 && mkdir -p /app \
 && curl -fSL -o /tmp/pkg.zip https://github.com/XTLS/Xray-core/releases/download/v${CORE_VERSION}/Xray-linux-64.zip \
 && unzip -o /tmp/pkg.zip -d /tmp/pkg \
 && test -x /tmp/pkg/xray \
 && cp /tmp/pkg/xray /app/relay \
 && chmod +x /app/relay \
 && rm -rf /tmp/pkg.zip /tmp/pkg \
 && chown -R 65534:65534 /app
COPY entrypoint.sh /app/entrypoint.sh
RUN chmod 755 /app/entrypoint.sh && chmod 755 /app
WORKDIR /app
USER 65534:65534
EXPOSE 8080
ENTRYPOINT ["/app/entrypoint.sh"]
