# go-workspace-template

[![Go Version](https://img.shields.io/badge/Go-1.18+-00ADD8?style=flat&logo=go)](https://go.dev/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A production-ready **Go Workspace** (multi-module monorepo) template demonstrating best practices for organizing microservices and shared libraries.

## 🎯 What is Go Workspace?

[Go Workspaces](https://go.dev/doc/tutorial/workspaces) (introduced in Go 1.18) allow you to work on multiple modules simultaneously without publishing them. This solves the pain of:

- **No more `replace` directives** - The `go.work` file handles local module resolution automatically
- **Seamless multi-module development** - Edit a library and immediately use changes in dependent services
- **Clean separation** - Each module has its own `go.mod`, keeping dependencies isolated

## 📁 Project Structure

```
.
├── go.work                 # Workspace configuration
├── Makefile                # Build automation
├── docker/
│   └── base.Dockerfile     # Shared base image (caches dependencies)
├── libs/                   # Shared libraries
│   └── mathlib/
│       ├── go.mod
│       └── math.go
└── services/               # Microservices
    ├── app1/
    │   ├── go.mod
    │   ├── main.go
    │   └── Dockerfile
    └── app2/
        ├── go.mod
        ├── main.go
        └── Dockerfile
```

## 🚀 Quick Start

### Prerequisites

- Go 1.18+ (workspace support)
- Docker (optional, for containerization)
- Make

### Initialize Workspace

```bash
# Clone the template
git clone https://github.com/torbensen/go-workspace-template.git
cd go-workspace-template

# Verify workspace configuration
cat go.work
```

The `go.work` file defines which modules are part of the workspace:

```go
go 1.21

use (
    ./libs/mathlib
    ./services/app1
    ./services/app2
)
```

### Run Services

```bash
# Run app1
make run-app1

# Run app2
make run-app2
```

### Build Services

```bash
# Build all services (Linux binary)
make build

# Build specific service
make build SVC=app1

# Build for local system
make build-local
```

### Docker

```bash
# Build Docker image for a service
make docker-build SVC=app1

# Build all Docker images
make docker-build

# Push to registry
make docker-push DOCKER_REGISTRY=myrepo/ IMAGE_TAG=v1.0.0
```

## 🛠 Available Commands

| Command | Description |
|---------|-------------|
| `make help` | Show all available commands |
| `make build` | Build all services (cross-compile for Linux) |
| `make build SVC=app1` | Build specific service(s) |
| `make build-local` | Build for local system |
| `make run-app1` | Run app1 locally |
| `make test` | Run all tests |
| `make clean` | Remove build artifacts |
| `make docker-base` | Build base Docker image |
| `make docker-build` | Build all Docker images |
| `make docker-build SVC=app1` | Build specific Docker image |
| `make docker-push` | Push images to registry |
| `make tidy` | Run `go mod tidy` on all modules |

## 📦 Adding a New Service

1. **Create service directory:**

```bash
mkdir -p services/app3
```

2. **Initialize module:**

```bash
cd services/app3
go mod init example.com/services/app3
```

3. **Add to workspace:**

```bash
cd ../..
go work use ./services/app3
```

4. **Create main.go:**

```go
package main

import (
    "fmt"
    "example.com/mathlib"
)

func main() {
    fmt.Printf("2 + 3 = %d\n", mathlib.Add(2, 3))
}
```

5. **Create Dockerfile** (copy from existing service and modify)

6. **Update `docker/base.Dockerfile`** to include the new `go.mod`:

```dockerfile
# Add this line in the "services" section of docker/base.Dockerfile
COPY services/app3/go.mod ./services/app3/
```

> **Why?** The base image caches dependency downloads. Without adding the new `go.mod`, Docker won't know about the new service's dependencies, and builds will fail or miss cache optimization.

That's it! The Makefile auto-discovers services - no changes needed there.

## 📚 Adding a New Library

1. **Create library directory:**

```bash
mkdir -p libs/newlib
cd libs/newlib
go mod init example.com/newlib
```

2. **Add to workspace:**

```bash
go work use ./libs/newlib
```

3. **Use in services** - just import it:

```go
import "example.com/newlib"
```

## 🐳 Docker Build Architecture

This template uses a **multi-stage build** strategy for optimal caching:

```
┌─────────────────────────────────────────────────────┐
│  docker/base.Dockerfile                             │
│  ┌───────────────────────────────────────────────┐  │
│  │  1. Copy go.work + all go.mod files           │  │
│  │  2. Download dependencies (cached layer)      │  │
│  └───────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────┐
│  services/app1/Dockerfile                           │
│  ┌───────────────────────────────────────────────┐  │
│  │  FROM base AS builder                         │  │
│  │  - Copy only app1 + required libs source      │  │
│  │  - Build binary                               │  │
│  └───────────────────────────────────────────────┘  │
│  ┌───────────────────────────────────────────────┐  │
│  │  FROM distroless (runtime)                    │  │
│  │  - Copy binary only (~10MB final image)       │  │
│  └───────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────┘
```

**Benefits:**
- 🚀 Fast rebuilds - dependency layer cached
- 📦 Small images - distroless runtime (~10MB)
- 🔒 Secure - no shell, minimal attack surface
- 💾 BuildKit cache mounts for go mod and build cache

## 🔧 How Go Workspace Works

### The `go.work` File

```go
go 1.21

use (
    ./libs/mathlib
    ./services/app1
    ./services/app2
)
```

When Go encounters an import like `example.com/mathlib`, it first checks `go.work` to see if there's a local module that provides it. If found, it uses the local code instead of fetching from the network.

### Key Commands

| Command | Description |
|---------|-------------|
| `go work init` | Create a new workspace |
| `go work use ./path` | Add a module to workspace |
| `go work sync` | Sync workspace dependencies |
| `go work edit` | Edit go.work file |

### Best Practices

1. **Don't commit `go.work` to shared repos** - It's for local development. Add it to `.gitignore` if this is a library meant to be imported.

2. **Do commit `go.work` for monorepos** - For application monorepos like this template, committing `go.work` ensures consistent builds.

3. **Keep modules focused** - Each module should have a single responsibility.

4. **Use meaningful module paths** - Even for local development, use proper module paths like `example.com/mylib`.

## 🔄 Customizing for Your Project

After cloning, update the module paths to match your project:

```bash
# Example: Change example.com to your GitHub path
find . -name "go.mod" -exec sed -i '' 's/example.com/github.com\/yourusername\/yourproject/g' {} \;
find . -name "*.go" -exec sed -i '' 's/example.com/github.com\/yourusername\/yourproject/g' {} \;
```

## 📄 License

MIT License - feel free to use this template for your projects. See [LICENSE](LICENSE) for details.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit issues and pull requests.

---

**⭐ If you find this template useful, please consider giving it a star!**
