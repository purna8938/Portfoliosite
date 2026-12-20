#!/bin/bash
# Build and push AEM container images (Podman or Docker)
# Usage: ./build-and-push.sh [local|push] [--skip-dispatcher]
#   local             - build only for local use
#   push              - build and push to GHCR (requires GHCR_USERNAME and registry login)
#   --skip-dispatcher - skip validating, building, and pushing the Dispatcher image

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Load environment variables
if [[ -f .env ]]; then
    set -a
    source .env
    set +a
fi

MODE="local"
SKIP_DISPATCHER=false
for arg in "$@"; do
    case "$arg" in
        local|push) MODE="$arg" ;;
        --skip-dispatcher) SKIP_DISPATCHER=true ;;
        *)
            echo "Unknown argument: $arg" >&2
            exit 1
            ;;
    esac
done

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() { echo -e "${GREEN}[INFO]${NC} $*"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }

detect_cli() {
    if [[ -n "${CONTAINER_CLI:-}" ]]; then
        if command -v "$CONTAINER_CLI" >/dev/null 2>&1; then
            echo "$CONTAINER_CLI"
            return
        fi
        log_error "Configured CONTAINER_CLI '$CONTAINER_CLI' not found in PATH"
        exit 1
    fi

    if command -v podman >/dev/null 2>&1; then
        echo "podman"
    elif command -v docker >/dev/null 2>&1; then
        echo "docker"
    else
        log_error "Neither 'podman' nor 'docker' was found in PATH"
        exit 1
    fi
}

image_prefix() {
    if [[ -n "${GHCR_USERNAME:-}" ]]; then
        local lower_user
        lower_user="$(printf '%s' "$GHCR_USERNAME" | tr '[:upper:]' '[:lower:]')"
        echo "ghcr.io/${lower_user}/"
    fi
}

# Validate required variables
validate_env() {
    if [[ -z "${AEM_SDK_PATH:-}" ]]; then
        log_error "AEM_SDK_PATH is not set in .env"
        log_error "Set AEM_SDK_PATH to your AEM SDK .zip, extracted SDK folder, or Quickstart .jar"
        exit 1
    fi

    if [[ ! -e "$AEM_SDK_PATH" ]]; then
        log_error "AEM SDK path not found: $AEM_SDK_PATH"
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

    if [[ "$SKIP_DISPATCHER" != "true" ]]; then
        if [[ -z "${DISPATCHER_BASE_IMAGE:-}" ]] || [[ "$DISPATCHER_BASE_IMAGE" == *"REPLACE_WITH_MATCHING_SDK_VERSION"* ]]; then
            log_error "DISPATCHER_BASE_IMAGE is not properly set in .env"
            log_error "Please set it to the exact image from your Dispatcher SDK's docker_run helper (or pass --skip-dispatcher)"
            exit 1
        fi
    fi
}

resolve_sdk_jar() {
    local sdk_path="$1"
    local jar_path=""

    if [[ -f "$sdk_path" ]]; then
        case "$sdk_path" in
            *.jar)
                echo "$sdk_path"
                return
                ;;
            *.zip)
                local extract_dir="./runtime/extracted"
                rm -rf "$extract_dir"
                mkdir -p "$extract_dir"
                log_info "Extracting AEM SDK zip $sdk_path..." >&2
                unzip -q -o "$sdk_path" -d "$extract_dir"
                jar_path="$(find "$extract_dir" -type f -name 'aem-sdk-quickstart-*.jar' | head -n 1)"
                if [[ -z "$jar_path" ]]; then
                    jar_path="$(find "$extract_dir" -type f -name '*.jar' | head -n 1)"
                fi
                ;;
            *)
                log_error "Unsupported AEM_SDK_PATH file type. Provide a .jar, .zip, or SDK folder."
                exit 1
                ;;
        esac
    elif [[ -d "$sdk_path" ]]; then
        jar_path="$(find "$sdk_path" -type f -name 'aem-sdk-quickstart-*.jar' | head -n 1)"
        if [[ -z "$jar_path" ]]; then
            jar_path="$(find "$sdk_path" -type f -name '*.jar' | head -n 1)"
        fi
    fi

    if [[ -z "$jar_path" ]]; then
        log_error "No Quickstart .jar found in: $sdk_path"
        exit 1
    fi
    echo "$jar_path"
}

# Copy SDK JAR into Adobe's author/publish runtime structure
copy_sdk() {
    local source_jar
    source_jar="$(resolve_sdk_jar "$AEM_SDK_PATH")"

    local author_port="${AEM_AUTHOR_PORT:-4502}"
    local publish_port="${AEM_PUBLISH_PORT:-4503}"
    local author_jar="./runtime/author/aem-author-p${author_port}.jar"
    local publish_jar="./runtime/publish/aem-publish-p${publish_port}.jar"

    mkdir -p ./runtime/author ./runtime/publish

    log_info "Using Quickstart JAR: $source_jar"
    log_info "Preparing Adobe runtime structure:"
    log_info "  $author_jar"
    log_info "  $publish_jar"

    cp "$source_jar" "$author_jar"
    cp "$source_jar" "$publish_jar"
}

# Build images
build_images() {
    local cli="$1"
    local tag="${AEM_IMAGE_TAG:-local}"
    local prefix
    prefix="$(image_prefix)"
    local java_image="${JAVA_RUNTIME_IMAGE:-docker.io/library/eclipse-temurin:21-jre}"
    local author_heap="${AEM_AUTHOR_HEAP_MB:-4096}"
    local publish_heap="${AEM_PUBLISH_HEAP_MB:-4096}"
    local author_port="${AEM_AUTHOR_PORT:-4502}"
    local publish_port="${AEM_PUBLISH_PORT:-4503}"

    local author_image="${prefix}aem-author:${tag}"
    local publish_image="${prefix}aem-publish:${tag}"
    local dispatcher_image="${prefix}aem-dispatcher:${tag}"

    log_info "Building $author_image using $cli..."
    "$cli" build -f docker/aem/Dockerfile -t "$author_image" \
        --build-arg "JAVA_RUNTIME_IMAGE=$java_image" \
        --build-arg "AEM_HEAP_MB=$author_heap" \
        --build-arg "AEM_ROLE=author" \
        --build-arg "AEM_PORT=$author_port" \
        .

    log_info "Building $publish_image using $cli..."
    "$cli" build -f docker/aem/Dockerfile -t "$publish_image" \
        --build-arg "JAVA_RUNTIME_IMAGE=$java_image" \
        --build-arg "AEM_HEAP_MB=$publish_heap" \
        --build-arg "AEM_ROLE=publish" \
        --build-arg "AEM_PORT=$publish_port" \
        .

    if [[ "$SKIP_DISPATCHER" != "true" ]]; then
        log_info "Building $dispatcher_image using $cli..."
        "$cli" build -f dispatcher/Dockerfile -t "$dispatcher_image" \
            --build-arg "DISPATCHER_BASE_IMAGE=$DISPATCHER_BASE_IMAGE" \
            .
    else
        log_warn "Skipping Dispatcher build (--skip-dispatcher)"
    fi
}

# Push to GHCR
push_images() {
    local cli="$1"
    if [[ "$MODE" != "push" ]]; then
        return
    fi

    log_info "Pushing images to GHCR using $cli..."

    local tag="${AEM_IMAGE_TAG:-local}"
    local prefix
    prefix="$(image_prefix)"

    local services=(author publish)
    if [[ "$SKIP_DISPATCHER" != "true" ]]; then
        services+=(dispatcher)
    fi

    for service in "${services[@]}"; do
        local ghcr_image="${prefix}aem-${service}:${tag}"
        log_info "Pushing $ghcr_image"
        "$cli" push "$ghcr_image"
    done

    log_info "All images pushed to GHCR successfully!"
}

# Main
main() {
    local cli
    cli="$(detect_cli)"
    log_info "Starting AEM container build (mode: $MODE, cli: $cli)"

    validate_env
    copy_sdk
    build_images "$cli"
    push_images "$cli"

    log_info "Build completed successfully!"

    if [[ "$MODE" == "local" ]]; then
        echo ""
        log_info "To start the containers:"
        echo "  $cli compose up -d"
        echo ""
        log_info "To check status:"
        echo "  $cli compose ps"
        echo ""
        log_info "Access URLs:"
        echo "  Author:     http://localhost:${AEM_AUTHOR_PORT:-4502}"
        echo "  Publish:    http://localhost:${AEM_PUBLISH_PORT:-4503}"
        if [[ "$SKIP_DISPATCHER" != "true" ]]; then
            echo "  Dispatcher: http://localhost:${DISPATCHER_PORT:-8080}"
        fi
    fi
}

main "$@"
