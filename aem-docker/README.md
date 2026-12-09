# AEM Local Docker Setup

Local Docker Compose scaffold for AEM as a Cloud Service SDK author, publish, and Dispatcher. The AEM SDK and Dispatcher SDK are Adobe-licensed downloads; this project does not include or redistribute them.

## Features

- **Author** instance at `http://localhost:4502`
- **Publish** instance at `http://localhost:4503`
- **Dispatcher** at `http://localhost:8080`
- Configurable memory (heap) for author and publish
- Configurable ports via environment variables
- Build and push to GitHub Container Registry (GHCR)
- GitHub Actions workflow for automated builds

## Requirements

- Docker Desktop with Docker Compose v2
- Access to Adobe Software Distribution to download the AEM as a Cloud Service SDK
- A Dispatcher SDK version compatible with the downloaded AEM SDK
- GitHub account (for GHCR push)

## Quick Start

### 1. Prepare Local SDK Files

1. Download the AEM as a Cloud Service SDK from [Adobe Software Distribution](https://experience.adobe.com/#/downloads/content/software-distribution/en/aemcloud.html)
2. Copy its Quickstart JAR to a known location on your machine
3. Copy its `license.properties` to `runtime/license.properties` in this project
4. Download the matching Dispatcher Tools package. Use the `docker_run` helper included with that package to identify the Adobe Dispatcher image and tag for that SDK version
5. Add your site's Cloud Dispatcher configuration to `dispatcher/config` (from an AEM project generated with the AEM Project Archetype)

### 2. Configure Environment

```bash
# Copy the example environment file
cp .env.example .env
```

Edit `.env` with your settings:

```env
# GHCR Registry (your GitHub username or org)
GHCR_USERNAME=purna8938

# Enable GHCR push
PUSH_TO_GHCR=true

# Path to your AEM SDK Quickstart JAR (absolute path)
# Windows example: C:/Users/username/Downloads/aem-sdk-quickstart.jar
# Linux/Mac example: /home/username/Downloads/aem-sdk-quickstart.jar
AEM_SDK_PATH=/path/to/your/aem-sdk-quickstart.jar

# Memory settings (in MB)
AEM_AUTHOR_HEAP_MB=4096
AEM_PUBLISH_HEAP_MB=4096

# Ports (host:container)
AEM_AUTHOR_PORT=4502
AEM_PUBLISH_PORT=4503
DISPATCHER_PORT=8080

# Dispatcher base image (from Dispatcher SDK docker_run helper)
DISPATCHER_BASE_IMAGE=adobe/dispatcher-publish:2.0.0
```

### 3. Build and Run

#### Option A: Using the build script (recommended)

```bash
# Build for local use only
./build-and-push.sh local

# Build and push to GHCR
./build-and-push.sh push
```

On Windows PowerShell:
```powershell
# Build for local use only
.\build-and-push.ps1 local

# Build and push to GHCR
.\build-and-push.ps1 push
```

#### Option B: Using Docker Compose directly

```bash
# Build images
docker compose build

# Start containers
docker compose up -d

# Check status
docker compose ps
```

### 4. Access AEM

- **Author**: http://localhost:4502 (admin/admin)
- **Publish**: http://localhost:4503
- **Dispatcher**: http://localhost:8080

## Configuration Reference

### Environment Variables (`.env`)

| Variable | Description | Default |
|----------|-------------|---------|
| `AEM_IMAGE_TAG` | Local image tag | `local` |
| `GHCR_USERNAME` | GitHub username/org for GHCR | (required for push) |
| `PUSH_TO_GHCR` | Enable GHCR push | `false` |
| `AEM_SDK_PATH` | Absolute path to AEM SDK Quickstart JAR | (required) |
| `JAVA_RUNTIME_IMAGE` | Java base image | `eclipse-temurin:21-jre` |
| `AEM_AUTHOR_HEAP_MB` | Author heap size in MB | `4096` |
| `AEM_PUBLISH_HEAP_MB` | Publish heap size in MB | `4096` |
| `AEM_AUTHOR_PORT` | Author host port | `4502` |
| `AEM_PUBLISH_PORT` | Publish host port | `4503` |
| `DISPATCHER_PORT` | Dispatcher host port | `8080` |
| `DISPATCHER_BASE_IMAGE` | Adobe Dispatcher image from SDK | (required) |

### Memory Settings

The heap size is configured via `AEM_AUTHOR_HEAP_MB` and `AEM_PUBLISH_HEAP_MB` (in MB). The JVM uses G1GC with `-Xms` and `-Xmx` set to the same value for consistent performance.

Recommended minimums:
- Development: 2048 MB (2 GB)
- Standard: 4096 MB (4 GB)
- Heavy usage: 8192 MB (8 GB)

### Ports

All ports are configurable. The container ports remain fixed (4502, 4503, 80), but host ports can be changed via environment variables.

## GHCR Push Setup

### Local Push

1. Set `GHCR_USERNAME` and `PUSH_TO_GHCR=true` in `.env`
2. Login to GHCR:
   ```bash
   echo $GITHUB_TOKEN | docker login ghcr.io -u USERNAME --password-stdin
   ```
3. Run build script:
   ```bash
   ./build-and-push.sh push
   ```

### GitHub Actions Automated Build

The workflow at `.github/workflows/build-and-push.yml` builds on:
- Push to `main` branch
- Tag push (`v*`)
- Manual trigger

#### Required GitHub Secrets

Add these in your repository settings (Settings → Secrets and variables → Actions):

| Secret | Description |
|--------|-------------|
| `AEM_SDK_JAR` | Base64-encoded AEM SDK Quickstart JAR |
| `AEM_LICENSE_PROPERTIES` | Content of license.properties |
| `DISPATCHER_BASE_IMAGE` | Dispatcher image (e.g., `adobe/dispatcher-publish:2.0.0`) |

To base64-encode your JAR:
```bash
base64 -w 0 aem-sdk-quickstart.jar
```

## Project Structure

```
aem-docker/
├── .env                    # Your local config (not committed)
├── .env.example            # Example config
├── .gitignore
├── .dockerignore
├── compose.yaml            # Docker Compose configuration
├── build-and-push.sh       # Linux/macOS build script
├── build-and-push.ps1      # Windows PowerShell build script
├── README.md
├── docker/
│   └── aem/
│       ├── Dockerfile      # AEM author/publish Dockerfile
│       └── start-aem.sh    # AEM startup script
├── dispatcher/
│   ├── Dockerfile          # Dispatcher Dockerfile
│   └── config/             # Dispatcher configuration (your project)
│       └── .gitkeep
├── runtime/                # Runtime files (not committed)
│   ├── aem-sdk-quickstart.jar  # Copied from AEM_SDK_PATH
│   └── license.properties      # Your license file
└── .github/
    └── workflows/
        └── build-and-push.yml  # GitHub Actions workflow
```

## Common Operations

### View Logs

```bash
# All services
docker compose logs -f

# Specific service
docker compose logs -f author
```

### Stop Containers

```bash
# Stop without removing data
docker compose down

# Stop and remove volumes (fresh start)
docker compose down -v
```

### Reset Author/Publish

```bash
# Stop and remove volumes
docker compose down -v

# Rebuild and start
docker compose build
docker compose up -d
```

### Shell into Container

```bash
docker compose exec author bash
docker compose exec publish bash
```

## Troubleshooting

### "AEM_SDK_PATH not set"
Ensure `.env` has `AEM_SDK_PATH` pointing to your Quickstart JAR.

### "DISPATCHER_BASE_IMAGE not set"
Run the Dispatcher SDK's `docker_run` helper to get the correct image name and tag.

### Out of Memory
Increase `AEM_AUTHOR_HEAP_MB` and `AEM_PUBLISH_HEAP_MB` in `.env`. Ensure Docker Desktop has enough memory allocated (Settings → Resources → Advanced).

### Port Conflicts
Change `AEM_AUTHOR_PORT`, `AEM_PUBLISH_PORT`, or `DISPATCHER_PORT` in `.env`.

### GHCR Push Denied
Ensure you're logged in: `docker login ghcr.io -u USERNAME`
Check that `GHCR_USERNAME` matches your GitHub username/org exactly.

## References

- [AEM as a Cloud Service SDK](https://experienceleague.adobe.com/en/docs/experience-manager-cloud-service/content/implementing/developing/aem-as-a-cloud-service-sdk)
- [Adobe Software Distribution](https://experience.adobe.com/#/downloads/content/software-distribution/en/aemcloud.html)
- [Dispatcher Tools](https://experienceleague.adobe.com/en/docs/experience-manager-cloud-service/content/implementing/content-delivery/disp-overview)
- [GHCR Documentation](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry)