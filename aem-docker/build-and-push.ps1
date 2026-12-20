<#
.SYNOPSIS
    Build and push AEM container images for local development or GHCR (Podman or Docker)

.DESCRIPTION
    This script builds AEM Author, Publish, and Dispatcher container images.
    It copies the AEM SDK Quickstart JAR from the configured path, builds images
    with Podman or Docker, and optionally pushes them to GitHub Container Registry (GHCR).

.PARAMETER Mode
    'local' - Build for local use only (default)
    'push'  - Build and push to GHCR (requires GHCR_USERNAME in .env and registry login)

.PARAMETER SkipDispatcher
    Skip validating, building, and pushing the Dispatcher image

.EXAMPLE
    .\build-and-push.ps1 local
    .\build-and-push.ps1 push
    .\build-and-push.ps1 push -SkipDispatcher
#>

param(
    [ValidateSet('local', 'push')]
    [string]$Mode = 'local',
    [switch]$SkipDispatcher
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
                    $existing = [Environment]::GetEnvironmentVariable($varName)
                    $value = if ($existing) { $existing } else { $default }
                } else {
                    $existing = [Environment]::GetEnvironmentVariable($ref)
                    if ($existing) { $value = $existing }
                }
            }
            Set-Item -Path "Env:$name" -Value $value
        }
    }
}

function Write-Log {
    param([string]$Level, [string]$Message)
    $colors = @{
        'INFO'  = 'Green'
        'WARN'  = 'Yellow'
        'ERROR' = 'Red'
    }
    Write-Host "[$Level] $Message" -ForegroundColor $colors[$Level]
}

function Get-ContainerCli {
    if ($env:CONTAINER_CLI) {
        if (Get-Command $env:CONTAINER_CLI -ErrorAction SilentlyContinue) {
            return $env:CONTAINER_CLI
        }
        Write-Log 'ERROR' "Configured CONTAINER_CLI '$env:CONTAINER_CLI' not found in PATH"
        exit 1
    }
    if (Get-Command 'podman' -ErrorAction SilentlyContinue) { return 'podman' }
    if (Get-Command 'docker' -ErrorAction SilentlyContinue) { return 'docker' }
    Write-Log 'ERROR' "Neither 'podman' nor 'docker' was found in PATH"
    exit 1
}

function Get-ImagePrefix {
    if ($env:GHCR_USERNAME) {
        return "ghcr.io/$($env:GHCR_USERNAME.ToLowerInvariant())/"
    }
    return ''
}

function Invoke-ContainerCli {
    param(
        [string]$Cli,
        [string[]]$Arguments
    )
    & $Cli @Arguments
    if ($LASTEXITCODE -ne 0) {
        Write-Log 'ERROR' "$Cli $($Arguments[0]) failed with exit code $LASTEXITCODE"
        exit $LASTEXITCODE
    }
}

function Validate-Environment {
    if (-not $env:AEM_SDK_PATH) {
        Write-Log 'ERROR' "AEM_SDK_PATH is not set in .env"
        Write-Log 'ERROR' "Set AEM_SDK_PATH to your AEM SDK .zip, extracted SDK folder, or Quickstart .jar"
        exit 1
    }

    if (-not (Test-Path $env:AEM_SDK_PATH)) {
        Write-Log 'ERROR' "AEM SDK path not found: $env:AEM_SDK_PATH"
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

    if (-not $SkipDispatcher) {
        if (-not $env:DISPATCHER_BASE_IMAGE -or $env:DISPATCHER_BASE_IMAGE -like '*REPLACE_WITH_MATCHING_SDK_VERSION*') {
            Write-Log 'ERROR' "DISPATCHER_BASE_IMAGE is not properly set in .env"
            Write-Log 'ERROR' "Please set it to the exact image from your Dispatcher SDK's docker_run helper (or pass -SkipDispatcher)"
            exit 1
        }
    }
}

function Resolve-SdkJar {
    param([string]$SdkPath)

    $item = Get-Item -LiteralPath $SdkPath
    if (-not $item.PSIsContainer) {
        if ($item.Extension -ieq '.jar') {
            return $item.FullName
        }
        if ($item.Extension -ieq '.zip') {
            $extractDir = Join-Path $ScriptDir 'runtime\extracted'
            if (Test-Path $extractDir) { Remove-Item -Recurse -Force $extractDir }
            New-Item -ItemType Directory -Force -Path $extractDir | Out-Null
            Write-Log 'INFO' "Extracting AEM SDK zip $SdkPath..."
            Expand-Archive -LiteralPath $item.FullName -DestinationPath $extractDir -Force
            $jar = Get-ChildItem -Path $extractDir -Recurse -Filter 'aem-sdk-quickstart-*.jar' | Select-Object -First 1
            if (-not $jar) {
                $jar = Get-ChildItem -Path $extractDir -Recurse -Filter '*.jar' | Select-Object -First 1
            }
            if (-not $jar) {
                Write-Log 'ERROR' "No Quickstart .jar found inside zip: $SdkPath"
                exit 1
            }
            return $jar.FullName
        }
        Write-Log 'ERROR' "Unsupported AEM_SDK_PATH file type '$($item.Extension)'. Provide a .jar, .zip, or SDK folder."
        exit 1
    }

    $jar = Get-ChildItem -Path $item.FullName -Recurse -Filter 'aem-sdk-quickstart-*.jar' | Select-Object -First 1
    if (-not $jar) {
        $jar = Get-ChildItem -Path $item.FullName -Recurse -Filter '*.jar' | Select-Object -First 1
    }
    if (-not $jar) {
        Write-Log 'ERROR' "No Quickstart .jar found inside folder: $SdkPath"
        exit 1
    }
    return $jar.FullName
}

function Copy-SDK {
    $sourceJar = Resolve-SdkJar -SdkPath $env:AEM_SDK_PATH
    $authorPort = if ($env:AEM_AUTHOR_PORT) { $env:AEM_AUTHOR_PORT } else { '4502' }
    $publishPort = if ($env:AEM_PUBLISH_PORT) { $env:AEM_PUBLISH_PORT } else { '4503' }

    $authorDir = './runtime/author'
    $publishDir = './runtime/publish'
    New-Item -ItemType Directory -Force -Path $authorDir | Out-Null
    New-Item -ItemType Directory -Force -Path $publishDir | Out-Null

    $authorJar = "$authorDir/aem-author-p${authorPort}.jar"
    $publishJar = "$publishDir/aem-publish-p${publishPort}.jar"

    Write-Log 'INFO' "Using Quickstart JAR: $sourceJar"
    Write-Log 'INFO' "Preparing Adobe runtime structure:"
    Write-Log 'INFO' "  $authorJar"
    Write-Log 'INFO' "  $publishJar"

    Copy-Item -LiteralPath $sourceJar -Destination $authorJar -Force
    Copy-Item -LiteralPath $sourceJar -Destination $publishJar -Force
}

function Build-Images {
    param([string]$Cli)

    $tag = if ($env:AEM_IMAGE_TAG) { $env:AEM_IMAGE_TAG } else { 'local' }
    $prefix = Get-ImagePrefix
    $javaImage = if ($env:JAVA_RUNTIME_IMAGE) { $env:JAVA_RUNTIME_IMAGE } else { 'docker.io/library/eclipse-temurin:21-jre' }
    $authorHeap = if ($env:AEM_AUTHOR_HEAP_MB) { $env:AEM_AUTHOR_HEAP_MB } else { '4096' }
    $publishHeap = if ($env:AEM_PUBLISH_HEAP_MB) { $env:AEM_PUBLISH_HEAP_MB } else { '4096' }
    $authorPort = if ($env:AEM_AUTHOR_PORT) { $env:AEM_AUTHOR_PORT } else { '4502' }
    $publishPort = if ($env:AEM_PUBLISH_PORT) { $env:AEM_PUBLISH_PORT } else { '4503' }

    $authorImage = "${prefix}aem-author:${tag}"
    $publishImage = "${prefix}aem-publish:${tag}"
    $dispatcherImage = "${prefix}aem-dispatcher:${tag}"

    Write-Log 'INFO' "Building $authorImage using $Cli..."
    Invoke-ContainerCli -Cli $Cli -Arguments @(
        'build', '-f', 'docker/aem/Dockerfile', '-t', $authorImage,
        '--build-arg', "JAVA_RUNTIME_IMAGE=$javaImage",
        '--build-arg', "AEM_HEAP_MB=$authorHeap",
        '--build-arg', 'AEM_ROLE=author',
        '--build-arg', "AEM_PORT=$authorPort",
        '.'
    )

    Write-Log 'INFO' "Building $publishImage using $Cli..."
    Invoke-ContainerCli -Cli $Cli -Arguments @(
        'build', '-f', 'docker/aem/Dockerfile', '-t', $publishImage,
        '--build-arg', "JAVA_RUNTIME_IMAGE=$javaImage",
        '--build-arg', "AEM_HEAP_MB=$publishHeap",
        '--build-arg', 'AEM_ROLE=publish',
        '--build-arg', "AEM_PORT=$publishPort",
        '.'
    )

    if (-not $SkipDispatcher) {
        Write-Log 'INFO' "Building $dispatcherImage using $Cli..."
        Invoke-ContainerCli -Cli $Cli -Arguments @(
            'build', '-f', 'dispatcher/Dockerfile', '-t', $dispatcherImage,
            '--build-arg', "DISPATCHER_BASE_IMAGE=$($env:DISPATCHER_BASE_IMAGE)",
            '.'
        )
    } else {
        Write-Log 'WARN' "Skipping Dispatcher build (-SkipDispatcher)"
    }
}

function Push-Images {
    param([string]$Cli)

    if ($Mode -ne 'push') { return }

    Write-Log 'INFO' "Pushing images to GHCR using $Cli..."

    $tag = if ($env:AEM_IMAGE_TAG) { $env:AEM_IMAGE_TAG } else { 'local' }
    $prefix = Get-ImagePrefix
    $services = if ($SkipDispatcher) { @('author', 'publish') } else { @('author', 'publish', 'dispatcher') }

    foreach ($service in $services) {
        $ghcrImage = "${prefix}aem-${service}:${tag}"
        Write-Log 'INFO' "Pushing $ghcrImage"
        Invoke-ContainerCli -Cli $Cli -Arguments @('push', $ghcrImage)
    }

    Write-Log 'INFO' "All images pushed to GHCR successfully!"
}

# Main
$cli = Get-ContainerCli
Write-Log 'INFO' "Starting AEM container build (mode: $Mode, cli: $cli)"

Validate-Environment
Copy-SDK
Build-Images -Cli $cli
Push-Images -Cli $cli

Write-Log 'INFO' "Build completed successfully!"

if ($Mode -eq 'local') {
    Write-Host ""
    Write-Log 'INFO' "To start the containers:"
    Write-Host "  $cli compose up -d"
    Write-Host ""
    Write-Log 'INFO' "To check status:"
    Write-Host "  $cli compose ps"
    Write-Host ""
    Write-Log 'INFO' "Access URLs:"
    $authorPort = if ($env:AEM_AUTHOR_PORT) { $env:AEM_AUTHOR_PORT } else { '4502' }
    $publishPort = if ($env:AEM_PUBLISH_PORT) { $env:AEM_PUBLISH_PORT } else { '4503' }
    $dispatcherPort = if ($env:DISPATCHER_PORT) { $env:DISPATCHER_PORT } else { '8080' }
    Write-Host "  Author:     http://localhost:$authorPort"
    Write-Host "  Publish:    http://localhost:$publishPort"
    if (-not $SkipDispatcher) {
        Write-Host "  Dispatcher: http://localhost:$dispatcherPort"
    }
}
