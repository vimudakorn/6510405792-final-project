# Development Dockerfile with hot reload
FROM golang:1.26-alpine AS builder

# Install git, ca-certificates, and build dependencies (before go install for TLS / VCS)
RUN sed -i 's/https/http/g' /etc/apk/repositories && \
    apk add --no-cache git ca-certificates gcc musl-dev && \
    sed -i 's/http/https/g' /etc/apk/repositories

# Install air into /usr/local/bin (GOBIN avoids empty GOPATH → "/bin/air" on some setups)
RUN go install github.com/air-verse/air@v1.63.4

# Set working directory
WORKDIR /app

# Copy go mod files and local replace target (go.mod replace ./third_party/socketio-v4)
COPY go.mod go.sum ./
COPY third_party/socketio-v4 ./third_party/socketio-v4

# Download dependencies
RUN go mod download

# Copy source code and air config
COPY . .

# Expose ports
EXPOSE 8080
EXPOSE 8081

# Absolute path: .env via compose can set PATH without /usr/local/bin and break lookup of "air"
CMD ["air"]