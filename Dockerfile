# syntax=docker/dockerfile:1
FROM --platform=$BUILDPLATFORM golang:1.25-alpine AS builder
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY main.go .
RUN CGO_ENABLED=0 GOOS=${TARGETOS:-linux} GOARCH=${TARGETARCH:-amd64} \
    go build -ldflags="-w -s" -o /server .

FROM alpine:latest
RUN apk add --no-cache ca-certificates tzdata
WORKDIR /app
COPY --from=builder /server /app/server
RUN mkdir -p /app/dist
ENV PORT=8000
ENV TZ=Europe/London
EXPOSE 8000
HEALTHCHECK CMD wget -q --spider http://localhost:8000/healthz || exit 1
ENTRYPOINT ["/app/server"]
