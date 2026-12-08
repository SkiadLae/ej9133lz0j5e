# Generic relay Dockerfile for Docker-based PaaS (Runway, Bitsreef, Hostingsurge, ...).
# One image, transport chosen at runtime by env vars (see entrypoint.sh).
# Env var names are generated per deployment by gen-deploy.py; see
# env-mapping.json for this deployment's names. Do not hardcode a fixed
# neutral name here.
# Build: docker build -t ej9133lz0j5e .  (or let the platform build it from the repo)
# Run:   PORT + the generated client/path/mode env vars are required.
ARG TXBYYFWGLT2S=26.11.9
FROM alpine:latest AS core-dl
ARG TXBYYFWGLT2S
RUN apk add --no-cache curl unzip
RUN curl -L -o /tmp/pkg.zip https://github.com/XTLS/Xray-core/releases/download/v${TXBYYFWGLT2S}/Xray-linux-64.zip \
 && unzip -o /tmp/pkg.zip -d /tmp/pkg && chmod +x /tmp/pkg/xray

FROM alpine:latest
RUN apk add --no-cache ca-certificates && mkdir -p /app && chown -R 65534:65534 /app
COPY --from=core-dl /tmp/pkg/xray /app/78fbq1j3
COPY entrypoint.sh /app/entrypoint.sh
RUN chmod 755 /app/entrypoint.sh && chmod 755 /app
WORKDIR /app
USER 65534:65534
EXPOSE 8080
ENTRYPOINT ["/app/entrypoint.sh"]
