<#
.SYNOPSIS
    Build and push AEM Docker images for local development or GHCR

.DESCRIPTION
    This script builds AEM Author, Publish, and Dispatcher Docker images.
    It copies the AEM SDK Quickstart JAR from the configured path, builds images,
    and optionally pushes them to GitHub Container Registry (GHCR).

.PARAMETER Mode
    'local' - Build for local use only (default)
    'push'  - Build and push to GHCR (requires GHCR_USERNAME in .env and docker login)

.EXAMPLE
    .\build-and-push.ps1 local
    .\build-and-push.ps1 push
#>

param(
    [ValidateSet('local', 'push')]
    [string]$Mode = 'local'
)

$ErrorActionPreference = 'Stop'
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $ScriptDir

# Load environment variables from .env
if (Test-Path '.env') {
    $envContent = Get-Content '.env' -Raw
    foreach ($line in $envContent -split "`n") {
        $line = $line.Trim()
        if ($line -and !$line.StartsWith('#') -and $line.Contains('=')) {
            $parts = $line.Split('=', 2)
            $name = $parts[0].Trim()
            $value = $parts[1].Trim().Trim('"', "'")
            if ($value -match '^\$\{([^}]+)\}$') {
                # Handle variable references like ${VAR:-default}
                $ref = $Matches[1]
                if ($ref -match '^([^:]+):-(.+)$') {
                    $varName = $Matches[1]
                    $default = $Matches[2]
                    $value = if (Test-Path "env:$varName") { $env:$varName } else { $default }
                } elseif (Test-Path "env:$ref") {
                    $value = $env:$ref
                }
            }
            $env:$name = $value
        }
    }
}

function Write-Log {
    param([string]$Level, [string]$Message)
    $colors = @{
        'INFO' = 'Green'
        'WARN' = 'Yellow'
        'ERROR' = 'Red'
    }
    $color = $colors[$Level]
    Write-Host "[$Level] $Message" -ForegroundColor $color
}

function Validate-Environment {
    if (-not $env:AEM_SDK_PATH) {
        Write-Log 'ERROR' "AEM_SDK_PATH is not set in .env"
        Write-Log 'ERROR' "Please set AEM_SDK_PATH to the absolute path of your AEM SDK Quickstart JAR"
        exit 1
    }

    if (-not (Test-Path $env:AEM_SDK_PATH)) {
        Write-Log 'ERROR' "AEM SDK JAR not found at: $env:AEM_SDK_PATH"
        exit 1
    }

    if ($Mode -eq 'push') {
        if (-not $env:GHCR_USERNAME) {
            Write-Log 'ERROR' "GHCR_USERNAME is not set in .env"
            exit 1
        }
        if ($env:PUSH_TO_GHCR -ne 'true') {
            Write-Log 'WARN' "PUSH_TO_GHCR is not set to 'true', but push mode requested"
        }
    }

    if (-not $env:DISPATCHER_BASE_IMAGE -or $env:DISPATCHER_BASE_IMAGE -like '*REPLACE_WITH_MATCHING_SDK_VERSION*') {
        Write-Log 'ERROR' "DISPATCHER_BASE_IMAGE is not properly set in .env"
        Write-Log 'ERROR' "Please set it to the exact image from your Dispatcher SDK's docker_run helper"
        exit 1
    }
}

function Copy-SDK {
    Write-Log 'INFO' "Copying AEM SDK from $env:AEM_SDK_PATH to ./runtime/aem-sdk-quickstart.jar"
    New-Item -ItemType Directory -Force -Path 'runtime' | Out-Null
    Copy-Item $env:AEM_SDK_PATH -Destination './runtime/aem-sdk-quickstart.jar' -Force

    if (-not (Test-Path './runtime/license.properties')) {
        Write-Log 'WARN' "license.properties not found in ./runtime/"
        Write-Log 'WARN' "Please copy your license.properties to ./runtime/license.properties"
    }
}

function Build-Images {
    $tag = if ($env:AEM_IMAGE_TAG) { $env:AEM_IMAGE_TAG } else { 'local' }

    if ($Mode -eq 'push') {
        Write-Log 'INFO' "Building images for GHCR (ghcr.io/$env:GHCR_USERNAME)..."
        docker compose build --push
    } else {
        Write-Log 'INFO' "Building images locally (local/aem-*:$tag)..."
        docker compose build
    }
}

function Push-Images {
    if ($Mode -ne 'push') { return }

    Write-Log 'INFO' "Pushing images to GHCR..."

    $tag = if ($env:AEM_IMAGE_TAG) { $env:AEM_IMAGE_TAG } else { 'local' }
    $services = @('author', 'publish', 'dispatcher')

    foreach ($service in $services) {
        $localImage = "local/aem-${service}:${tag}"
        $ghcrImage = "ghcr.io/${env:GHCR_USERNAME}/aem-${service}:${tag}"

        Write-Log 'INFO' "Tagging $localImage -> $ghcrImage"
        docker tag $localImage $ghcrImage

        Write-Log 'INFO' "Pushing $ghcrImage"
        docker push $ghcrImage
    }

    Write-Log 'INFO' "All images pushed to GHCR successfully!"
}

# Main
Write-Log 'INFO' "Starting AEM Docker build (mode: $Mode)"

Validate-Environment
Copy-SDK
Build-Images
Push-Images

Write-Log 'INFO' "Build completed successfully!"

if ($Mode -eq 'local') {
    Write-Host ""
    Write-Log 'INFO' "To start the containers:"
    Write-Host "  docker compose up -d"
    Write-Host ""
    Write-Log 'INFO' "To check status:"
    Write-Host "  docker compose ps"
    Write-Host ""
    Write-Log 'INFO' "Access URLs:"
    $authorPort = if ($env:AEM_AUTHOR_PORT) { $env:AEM_AUTHOR_PORT } else { '4502' }
    $publishPort = if ($env:AEM_PUBLISH_PORT) { $env:AEM_PUBLISH_PORT } else { '4503' }
    $dispatcherPort = if ($env:DISPATCHER_PORT) { $env:DISPATCHER_PORT } else { '8080' }
    Write-Host "  Author:     http://localhost:$authorPort"
    Write-Host "  Publish:    http://localhost:$publishPort"
    Write-Host "  Dispatcher: http://localhost:$dispatcherPort"
}