# Build
FROM golang:1.25.3-alpine AS builder
WORKDIR /app
COPY . .
ENV CGO_ENABLED=0
RUN go mod download
RUN go build -v -o bossdsa -trimpath -ldflags "-s -w -buildid="

# Release
FROM alpine
RUN apk --update --no-cache add tzdata ca-certificates \
    && cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime
RUN mkdir /etc/bossdsa/
COPY --from=builder /app/bossdsa /usr/local/bin

ENTRYPOINT ["bossdsa", "--config", "/etc/bossdsa/config.yml"]
