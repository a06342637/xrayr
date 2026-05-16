# Build
FROM --platform=$BUILDPLATFORM golang:1.25.3-alpine AS builder
WORKDIR /app
COPY . .
ARG TARGETOS
ARG TARGETARCH
ENV CGO_ENABLED=0
RUN go mod download
RUN GOOS="${TARGETOS:-$(go env GOOS)}" GOARCH="${TARGETARCH:-$(go env GOARCH)}" \
    go build -v -o XrayR -trimpath -ldflags "-s -w -buildid="

# Release
FROM alpine
RUN apk --update --no-cache add tzdata ca-certificates \
    && cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime
RUN mkdir /etc/XrayR/
COPY --from=builder /app/XrayR /usr/local/bin

ENTRYPOINT ["XrayR", "--config", "/etc/XrayR/config.yml"]
