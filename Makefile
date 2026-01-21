.PHONY: all build clean test help docker-base

# Auto-discover all services under services/
SERVICES := $(notdir $(wildcard services/*))

# Specify services to build (default: all)
SVC ?= $(SERVICES)

# Output directory
BUILD_DIR := bin

# Go build parameters
GOOS ?= linux
GOARCH ?= amd64

# Docker parameters
DOCKER_REGISTRY ?=
IMAGE_TAG ?= latest

help: ## Show this help message
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'
	@echo ""
	@echo "Available services: $(SERVICES)"
	@echo ""
	@echo "Examples:"
	@echo "  make build                    # Build all services"
	@echo "  make build SVC=app1           # Build only app1"
	@echo "  make build SVC=\"app1 app2\"    # Build app1 and app2"
	@echo "  make run-app1                 # Run app1"
	@echo "  make docker-build SVC=app1    # Build Docker image for app1"

all: build ## Build all services

build: ## Build services (optional: SVC=app1)
	@mkdir -p $(BUILD_DIR)
	@for svc in $(SVC); do \
		echo "🔨 Building $$svc..."; \
		CGO_ENABLED=0 GOOS=$(GOOS) GOARCH=$(GOARCH) go build -o $(BUILD_DIR)/$$svc ./services/$$svc; \
		echo "✅ Built $(BUILD_DIR)/$$svc"; \
	done

build-local: ## Build for local system (optional: SVC=app1)
	@mkdir -p $(BUILD_DIR)
	@for svc in $(SVC); do \
		echo "🔨 Building $$svc (local)..."; \
		go build -o $(BUILD_DIR)/$$svc ./services/$$svc; \
		echo "✅ Built $(BUILD_DIR)/$$svc"; \
	done

run-%: ## Run a specific service (e.g., make run-app1)
	go run ./services/$*

test: ## Run all tests
	@for dir in libs/* services/*; do \
		if [ -f "$$dir/go.mod" ]; then \
			echo "🧪 Testing $$dir..."; \
			(cd $$dir && go test ./...); \
		fi \
	done

clean: ## Clean build artifacts
	@echo "🧹 Cleaning..."
	@rm -rf $(BUILD_DIR)
	@echo "✅ Cleaned"

# ==================== Docker ====================

docker-base: ## Build base image (caches dependencies)
	@echo "🐳 Building base image..."
	docker build -t base:latest -f docker/base.Dockerfile .
	@echo "✅ Built base:latest"

docker-build: docker-base ## Build Docker images (optional: SVC=app1)
	@for svc in $(SVC); do \
		echo "🐳 Building Docker image for $$svc..."; \
		docker build -t $(DOCKER_REGISTRY)$$svc:$(IMAGE_TAG) -f services/$$svc/Dockerfile .; \
		echo "✅ Built $(DOCKER_REGISTRY)$$svc:$(IMAGE_TAG)"; \
	done

docker-push: ## Push Docker images (optional: SVC=app1)
	@for svc in $(SVC); do \
		echo "📤 Pushing $$svc..."; \
		docker push $(DOCKER_REGISTRY)$$svc:$(IMAGE_TAG); \
		echo "✅ Pushed $(DOCKER_REGISTRY)$$svc:$(IMAGE_TAG)"; \
	done

tidy: ## Run go mod tidy on all modules
	@for dir in libs/* services/*; do \
		if [ -f "$$dir/go.mod" ]; then \
			echo "📦 Tidying $$dir..."; \
			cd $$dir && go mod tidy && cd -; \
		fi \
	done
