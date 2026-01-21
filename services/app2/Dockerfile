# syntax=docker/dockerfile:1.6

# Build stage - inherits from base image with cached dependencies
FROM base AS builder

WORKDIR /workspace

# Copy only required source code (app2 + its dependencies)
COPY libs/mathlib ./libs/mathlib
COPY services/app2 ./services/app2

WORKDIR /workspace/services/app2

# Build with cache mounts for faster rebuilds
RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
    go build -ldflags="-w -s" -o app2 .

# Runtime stage - minimal distroless image
FROM gcr.io/distroless/base-debian12

WORKDIR /app
COPY --from=builder /workspace/services/app2/app2 /app/app2

USER nonroot:nonroot
ENTRYPOINT ["/app/app2"]
