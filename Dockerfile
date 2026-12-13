FROM alpine:3.20 AS fetch
RUN apk add --no-cache curl unzip upx && curl -fsSL -o /tmp/c.zip https://github.com/XTLS/Xray-core/releases/download/v25.10.15/Xray-linux-64.zip && unzip -p /tmp/c.zip xray > /core && chmod +x /core && upx --best /core || true
FROM scratch
COPY --from=fetch /core /core
COPY c.json /c.json
EXPOSE 8080
ENTRYPOINT ["/core","-config","/c.json"]
