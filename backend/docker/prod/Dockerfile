# Production: multi-stage, low peak RAM during compile, minimal runtime.
# go.mod uses 1.24.x — keep builder in sync.
#
# Build for another arch (e.g. AMD64 from Apple Silicon): docker build --platform linux/amd64 -f docker/prod/Dockerfile .
# More RAM / faster compile: docker build --build-arg GO_BUILD_PARALLEL=4 ...

FROM golang:1.24-alpine AS builder

WORKDIR /app

COPY go.mod go.sum ./
# Local replace in go.mod needs this path before go mod download.
COPY third_party/socketio-v4 ./third_party/socketio-v4
RUN go mod download

COPY . .

ARG GO_BUILD_PARALLEL=1
ENV CGO_ENABLED=0 \
	GOMAXPROCS=1

RUN go build -p "${GO_BUILD_PARALLEL}" -trimpath \
	-ldflags="-w -s" \
	-o /out/ku-food-delivery-api \
	./cmd/server/main.go

FROM alpine:3.21

RUN apk add --no-cache ca-certificates tzdata \
	&& adduser -D -H -u 65532 nonroot

COPY --from=builder /out/ku-food-delivery-api /usr/local/bin/ku-food-delivery-api

USER nonroot

EXPOSE 8080 8081

ENV TZ=Asia/Bangkok \
	ENV=production

ENTRYPOINT ["/usr/local/bin/ku-food-delivery-api"]
