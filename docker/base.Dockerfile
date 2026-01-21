# syntax=docker/dockerfile:1.6

# Base image for Go workspace builds
# This layer caches go.mod files and downloads dependencies
# Rebuild only when go.mod files change

FROM golang:1.21-alpine AS base

WORKDIR /workspace

# 1. Copy go.work file
COPY go.work ./

# 2. Copy all go.mod files (dependency layer - highly cacheable)
# libs
COPY libs/mathlib/go.mod ./libs/mathlib/

# services (add new services here)
COPY services/app1/go.mod ./services/app1/
COPY services/app2/go.mod ./services/app2/

# 3. Download dependencies with build cache
RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    go mod download || true
