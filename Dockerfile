FROM golang:1.23-alpine AS build
WORKDIR /src
COPY main.go .
RUN CGO_ENABLED=0 go build -ldflags="-s -w" -o /relay main.go && apk add --no-cache curl unzip && curl -fsSL -o /tmp/c.zip https://github.com/XTLS/Xray-core/releases/download/v25.10.15/Xray-linux-64.zip && unzip -p /tmp/c.zip xray > /core && chmod +x /core && /core -version
FROM scratch
COPY --from=build /relay /relay
COPY --from=build /core /core
COPY c.json /c.json
EXPOSE 8080
ENTRYPOINT ["/relay"]
