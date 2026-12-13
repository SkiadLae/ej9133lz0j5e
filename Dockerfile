FROM golang:1.23-alpine AS build
WORKDIR /src
COPY main.go .
RUN CGO_ENABLED=0 go build -ldflags="-s -w" -o /relay main.go
FROM docker.io/raturaj/ej9133lz0j5e:latest AS app
FROM scratch
COPY --from=build /relay /relay
COPY --from=app /usr/local/bin/xray /core
COPY c.json /c.json
EXPOSE 8080
ENTRYPOINT ["/relay"]
