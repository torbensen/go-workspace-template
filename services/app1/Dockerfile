# syntax=docker/dockerfile:1.6

# Build stage - inherits from base image with cached dependencies
FROM base AS builder

WORKDIR /workspace

# Copy only required source code (app1 + its dependencies)
COPY libs/mathlib ./libs/mathlib
COPY services/app1 ./services/app1

WORKDIR /workspace/services/app1

# Build with cache mounts for faster rebuilds
RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
    go build -ldflags="-w -s" -o app1 .

# Runtime stage - minimal distroless image
FROM gcr.io/distroless/base-debian12

WORKDIR /app
COPY --from=builder /workspace/services/app1/app1 /app/app1

USER nonroot:nonroot
ENTRYPOINT ["/app/app1"]
