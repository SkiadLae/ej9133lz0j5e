# Generic xray Dockerfile for Docker-based PaaS (Runway, Bitsreef, Hostingsurge, ...).
# One image, transport chosen at runtime by env vars (see entrypoint.sh).
# Build: docker build -t ej9133lz0j5e .  (or let the platform build it from the repo)
# Run:   PORT + UUID env vars are required; TRANSPORT/WSPATH optional.
ARG XRAY_VERSION=26.11.9
FROM alpine:latest AS xray-dl
ARG XRAY_VERSION
RUN apk add --no-cache curl unzip
RUN curl -fSL -o /tmp/xray.zip https://github.com/XTLS/Xray-core/releases/download/v${XRAY_VERSION}/Xray-linux-64.zip \
 && unzip -o /tmp/xray.zip -d /tmp/xray  \
 && test -x /tmp/xray/xray && chmod +x /tmp/xray/xray

FROM alpine:latest
RUN apk add --no-cache ca-certificates && mkdir -p /app && chown -R 65534:65534 /app
COPY --from=xray-dl /tmp/xray/xray /app/xray
COPY entrypoint.sh /app/entrypoint.sh
RUN chmod 755 /app/entrypoint.sh && chmod 755 /app
WORKDIR /app
USER 65534:65534
EXPOSE 8080
ENTRYPOINT ["/app/entrypoint.sh"]
