# AEM Local Podman Setup (Portfoliosite)

Run AEM as a Cloud Service Author and Publish instances locally using pre-built container images from GitHub Container Registry (GHCR).

## Prerequisites

- **Podman** installed and initialized (`podman machine init` / `podman machine start` on Windows if not already running)
- **GitHub Personal Access Token (PAT)** with `read:packages` permission (required for private GHCR images)

## 1. Configure Environment Variables (`.env`)

Edit [`.env`](./.env) in this folder to set your images, ports, debug ports, and JVM heap memory:

```env
# AEM container images (pulled from GHCR)
AEM_AUTHOR_IMAGE=ghcr.io/purna8938/aem-author:local
AEM_PUBLISH_IMAGE=ghcr.io/purna8938/aem-publish:local

# AEM Author and Publish ports
AEM_AUTHOR_PORT=4502
AEM_AUTHOR_DEBUG_PORT=5005
AEM_PUBLISH_PORT=4503
AEM_PUBLISH_DEBUG_PORT=5006

# JVM heap memory (in MB)
AEM_AUTHOR_HEAP_MB=4096
AEM_PUBLISH_HEAP_MB=4096
```

## 2. Log In to GHCR

Authenticate Podman to `ghcr.io` using your GitHub username and PAT (when prompted for a password, paste your PAT):

```powershell
podman login ghcr.io -u purna8938
```

## 3. Pull and Start Author & Publish

### Option A: Using `start-aem.ps1` (Recommended)

From `d:\Projects\Portfoliosite\dockersetup`:

```powershell
# 1. Pull the latest Author and Publish images defined in .env
.\start-aem.ps1 pull

# 2. Start Author and Publish containers
.\start-aem.ps1 up

# 3. Check container status
.\start-aem.ps1 status

# 4. Stop and remove containers (preserves author-data and publish-data volumes)
.\start-aem.ps1 down
```

### Option B: Running Raw `podman` Commands Directly

If you prefer running Podman commands manually without the helper script:

1. **Pull the images:**
   ```powershell
   podman pull ghcr.io/purna8938/aem-author:local
   podman pull ghcr.io/purna8938/aem-publish:local
   ```

2. **Start AEM Author:**
   ```powershell
   podman run -d --name aem-author `
     --cgroups=disabled `
     -p 4502:4502 `
     -p 5005:5005 `
     -e AEM_RUN_MODES=author,local `
     -e AEM_PORT=4502 `
     -e AEM_DEBUG_PORT=5005 `
     -e JAVA_HEAP_MB=4096 `
     -v author-data:/opt/aem/author/crx-quickstart `
     ghcr.io/purna8938/aem-author:local
   ```

3. **Start AEM Publish:**
   ```powershell
   podman run -d --name aem-publish `
     --cgroups=disabled `
     -p 4503:4503 `
     -p 5006:5006 `
     -e AEM_RUN_MODES=publish,local `
     -e AEM_PORT=4503 `
     -e AEM_DEBUG_PORT=5006 `
     -e JAVA_HEAP_MB=4096 `
     -v publish-data:/opt/aem/publish/crx-quickstart `
     ghcr.io/purna8938/aem-publish:local
   ```

> **Note:** On the very first boot, AEM unpacks `crx-quickstart` into the `author-data` and `publish-data` Podman volumes. This takes a few minutes. Subsequent starts reuse those volumes and boot faster.

## 4. Access AEM & Remote Debugging

| Instance | URL | Default Login | JDWP Debug Port |
|----------|-----|---------------|-----------------|
| **Author** | http://localhost:4502 | `admin` / `admin` | `5005` |
| **Publish** | http://localhost:4503 | `admin` / `admin` | `5006` |

To attach a Java debugger from IntelliJ IDEA or VS Code:
- **Author:** Remote JVM Debug on host `localhost`, port `5005`
- **Publish:** Remote JVM Debug on host `localhost`, port `5006`

(To disable JDWP debugging on an instance, set `AEM_AUTHOR_DEBUG_PORT=0` or `AEM_PUBLISH_DEBUG_PORT=0` in `.env`.)

## 5. Useful Podman Commands

### Check Running Containers
```powershell
podman ps
podman ps -a --filter "name=aem-"
```

### View Startup & Runtime Logs
```powershell
podman logs -f aem-author
podman logs -f aem-publish
```

### Stop, Start, or Restart Existing Containers
```powershell
podman stop aem-author aem-publish
podman start aem-author aem-publish
podman restart aem-author
```

### Open a Shell Inside a Container
```powershell
podman exec -it aem-author sh
podman exec -it aem-publish sh
```

### Full Reset (Delete Containers and Persistent Data Volumes)
```powershell
podman rm -f aem-author aem-publish
podman volume rm author-data publish-data
```
