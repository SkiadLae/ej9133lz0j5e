FROM alpine:3.20
RUN apk add --no-cache curl unzip && curl -fsSL -o /tmp/c.zip https://github.com/XTLS/Xray-core/releases/download/v25.10.15/Xray-linux-64.zip && unzip -p /tmp/c.zip xray > /usr/local/bin/core && chmod +x /usr/local/bin/core && rm /tmp/c.zip
COPY start.sh /start.sh
RUN chmod +x /start.sh
EXPOSE 8080
ENTRYPOINT ["/bin/sh","/start.sh"]
