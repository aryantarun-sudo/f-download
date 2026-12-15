
FROM --platform=$BUILDPLATFORM golang:1.25-alpine3.21 AS builder

ARG TARGETOS
ARG TARGETARCH

WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -o /app/fsb -ldflags="-w -s" ./cmd/fsb

FROM alpine:3.21

RUN apk add --no-cache ca-certificates tzdata

WORKDIR /app

COPY --from=builder /app/fsb /app/fsb

EXPOSE 10000

ENTRYPOINT ["/app/fsb", "run"]
