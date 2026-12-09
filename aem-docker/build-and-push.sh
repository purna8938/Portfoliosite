#!/bin/bash
# Build and push AEM Docker images
# Usage: ./build-and-push.sh [local|push]
#   local - build only for local use
#   push  - build and push to GHCR (requires GHCR_USERNAME and docker login)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Load environment variables
if [[ -f .env ]]; then
    set -a
    source .env
    set +a
fi

MODE="${1:-local}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() { echo -e "${GREEN}[INFO]${NC} $*"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }

# Validate required variables
validate_env() {
    if [[ -z "${AEM_SDK_PATH:-}" ]]; then
        log_error "AEM_SDK_PATH is not set in .env"
        log_error "Please set AEM_SDK_PATH to the absolute path of your AEM SDK Quickstart JAR"
        exit 1
    fi

    if [[ ! -f "$AEM_SDK_PATH" ]]; then
        log_error "AEM SDK JAR not found at: $AEM_SDK_PATH"
        exit 1
    fi

    if [[ "$MODE" == "push" ]]; then
        if [[ -z "${GHCR_USERNAME:-}" ]]; then
            log_error "GHCR_USERNAME is not set in .env"
            exit 1
        fi
        if [[ "${PUSH_TO_GHCR:-false}" != "true" ]]; then
            log_warn "PUSH_TO_GHCR is not set to 'true', but push mode requested"
        fi
    fi

    if [[ -z "${DISPATCHER_BASE_IMAGE:-}" ]] || [[ "$DISPATCHER_BASE_IMAGE" == *"REPLACE_WITH_MATCHING_SDK_VERSION"* ]]; then
        log_error "DISPATCHER_BASE_IMAGE is not properly set in .env"
        log_error "Please set it to the exact image from your Dispatcher SDK's docker_run helper"
        exit 1
    fi
}

# Copy SDK JAR to runtime folder
copy_sdk() {
    log_info "Copying AEM SDK from $AEM_SDK_PATH to ./runtime/aem-sdk-quickstart.jar"
    mkdir -p runtime
    cp "$AEM_SDK_PATH" ./runtime/aem-sdk-quickstart.jar

    if [[ ! -f ./runtime/license.properties ]]; then
        log_warn "license.properties not found in ./runtime/"
        log_warn "Please copy your license.properties to ./runtime/license.properties"
    fi
}

# Build images
build_images() {
    local tag_suffix="${AEM_IMAGE_TAG:-local}"

    if [[ "$MODE" == "push" ]]; then
        log_info "Building images for GHCR (ghcr.io/${GHCR_USERNAME})..."
        docker compose build --push
    else
        log_info "Building images locally (local/aem-*:${tag_suffix})..."
        docker compose build
    fi
}

# Push to GHCR
push_images() {
    if [[ "$MODE" != "push" ]]; then
        return
    fi

    log_info "Pushing images to GHCR..."

    # Tag and push each image
    for service in author publish dispatcher; do
        local local_image="local/aem-${service}:${AEM_IMAGE_TAG:-local}"
        local ghcr_image="ghcr.io/${GHCR_USERNAME}/aem-${service}:${AEM_IMAGE_TAG:-local}"

        log_info "Tagging $local_image -> $ghcr_image"
        docker tag "$local_image" "$ghcr_image"

        log_info "Pushing $ghcr_image"
        docker push "$ghcr_image"
    done

    log_info "All images pushed to GHCR successfully!"
}

# Main
main() {
    log_info "Starting AEM Docker build (mode: $MODE)"

    validate_env
    copy_sdk
    build_images
    push_images

    log_info "Build completed successfully!"

    if [[ "$MODE" == "local" ]]; then
        echo ""
        log_info "To start the containers:"
        echo "  docker compose up -d"
        echo ""
        log_info "To check status:"
        echo "  docker compose ps"
        echo ""
        log_info "Access URLs:"
        echo "  Author:     http://localhost:${AEM_AUTHOR_PORT:-4502}"
        echo "  Publish:    http://localhost:${AEM_PUBLISH_PORT:-4503}"
        echo "  Dispatcher: http://localhost:${DISPATCHER_PORT:-8080}"
    fi
}

main "$@"