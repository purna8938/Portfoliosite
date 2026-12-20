<#
.SYNOPSIS
    Pull and start/stop AEM Author and Publish containers using Podman or Docker.

.DESCRIPTION
    Reads port, memory, and GHCR settings from .env in this folder and manages
    aem-author and aem-publish containers without needing podman-compose.

.PARAMETER Action
    'up'     - Start (or create) Author and Publish containers (default)
    'pull'   - Pull Author and Publish images from GHCR
    'down'   - Stop and remove Author and Publish containers (keeps data volumes)
    'status' - Show container status

.EXAMPLE
    .\start-aem.ps1 pull
    .\start-aem.ps1 up
    .\start-aem.ps1 status
    .\start-aem.ps1 down
#>

param(
    [ValidateSet('up', 'pull', 'down', 'status')]
    [string]$Action = 'up'
)

$ErrorActionPreference = 'Stop'
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $ScriptDir

# Load environment variables from .env if present
if (Test-Path '.env') {
    foreach ($line in (Get-Content '.env' -Raw) -split "`n") {
        $line = $line.Trim()
        if ($line -and !$line.StartsWith('#') -and $line.Contains('=')) {
            $parts = $line.Split('=', 2)
            $name = $parts[0].Trim()
            $value = $parts[1].Trim().Trim('"', "'")
            Set-Item -Path "Env:$name" -Value $value
        }
    }
}

function Get-ContainerCli {
    if ($env:CONTAINER_CLI -and (Get-Command $env:CONTAINER_CLI -ErrorAction SilentlyContinue)) {
        return $env:CONTAINER_CLI
    }
    if (Get-Command 'podman' -ErrorAction SilentlyContinue) { return 'podman' }
    if (Get-Command 'docker' -ErrorAction SilentlyContinue) { return 'docker' }
    Write-Error "Neither 'podman' nor 'docker' was found in PATH."
    exit 1
}

function Invoke-Cli {
    param([string]$Cli, [string[]]$Arguments)
    & $Cli @Arguments
    if ($LASTEXITCODE -ne 0) {
        Write-Error "$Cli $($Arguments[0]) failed with exit code $LASTEXITCODE"
        exit $LASTEXITCODE
    }
}

$cli = Get-ContainerCli
$ghcrUser = if ($env:GHCR_USERNAME) { $env:GHCR_USERNAME.ToLowerInvariant() } else { 'purna8938' }
$tag = if ($env:AEM_IMAGE_TAG) { $env:AEM_IMAGE_TAG } else { 'locals' }

$authorImage = if ($env:AEM_AUTHOR_IMAGE) { $env:AEM_AUTHOR_IMAGE } else { "ghcr.io/$ghcrUser/aem-author:$tag" }
$publishImage = if ($env:AEM_PUBLISH_IMAGE) { $env:AEM_PUBLISH_IMAGE } else { "ghcr.io/$ghcrUser/aem-publish:$tag" }

$authorPort = if ($env:AEM_AUTHOR_PORT) { $env:AEM_AUTHOR_PORT } else { '4502' }
$publishPort = if ($env:AEM_PUBLISH_PORT) { $env:AEM_PUBLISH_PORT } else { '4503' }
$authorDebugPort = if ($env:AEM_AUTHOR_DEBUG_PORT) { $env:AEM_AUTHOR_DEBUG_PORT } else { '5005' }
$publishDebugPort = if ($env:AEM_PUBLISH_DEBUG_PORT) { $env:AEM_PUBLISH_DEBUG_PORT } else { '5006' }
$authorHeap = if ($env:AEM_AUTHOR_HEAP_MB) { $env:AEM_AUTHOR_HEAP_MB } else { '4096' }
$publishHeap = if ($env:AEM_PUBLISH_HEAP_MB) { $env:AEM_PUBLISH_HEAP_MB } else { '4096' }

switch ($Action) {
    'pull' {
        Write-Host "[INFO] Pulling $authorImage using $cli..." -ForegroundColor Green
        Invoke-Cli -Cli $cli -Arguments @('pull', $authorImage)
        Write-Host "[INFO] Pulling $publishImage using $cli..." -ForegroundColor Green
        Invoke-Cli -Cli $cli -Arguments @('pull', $publishImage)
    }
    'up' {
        foreach ($name in @('aem-author', 'aem-publish')) {
            & $cli rm -f $name 2>$null | Out-Null
        }

        $podmanOpts = if ($cli -eq 'podman') { @('--cgroups=disabled') } else { @() }

        Write-Host "[INFO] Starting aem-author on port $authorPort (debug: $authorDebugPort, heap: ${authorHeap}MB)..." -ForegroundColor Green
        Invoke-Cli -Cli $cli -Arguments (@(
            'run', '-d', '--name', 'aem-author',
            '-p', "${authorPort}:${authorPort}",
            '-p', "${authorDebugPort}:${authorDebugPort}",
            '-e', 'AEM_RUN_MODES=author,local',
            '-e', "AEM_PORT=$authorPort",
            '-e', "AEM_DEBUG_PORT=$authorDebugPort",
            '-e', "JAVA_HEAP_MB=$authorHeap",
            '-v', 'author-data:/opt/aem/author/crx-quickstart'
        ) + $podmanOpts + @($authorImage))

        Write-Host "[INFO] Starting aem-publish on port $publishPort (debug: $publishDebugPort, heap: ${publishHeap}MB)..." -ForegroundColor Green
        Invoke-Cli -Cli $cli -Arguments (@(
            'run', '-d', '--name', 'aem-publish',
            '-p', "${publishPort}:${publishPort}",
            '-p', "${publishDebugPort}:${publishDebugPort}",
            '-e', 'AEM_RUN_MODES=publish,local',
            '-e', "AEM_PORT=$publishPort",
            '-e', "AEM_DEBUG_PORT=$publishDebugPort",
            '-e', "JAVA_HEAP_MB=$publishHeap",
            '-v', 'publish-data:/opt/aem/publish/crx-quickstart'
        ) + $podmanOpts + @($publishImage))

        Write-Host ""
        Write-Host "Author:  http://localhost:$authorPort (debug: $authorDebugPort)" -ForegroundColor Cyan
        Write-Host "Publish: http://localhost:$publishPort (debug: $publishDebugPort)" -ForegroundColor Cyan
    }
    'down' {
        foreach ($name in @('aem-author', 'aem-publish')) {
            Write-Host "[INFO] Stopping and removing $name..." -ForegroundColor Yellow
            & $cli rm -f $name 2>$null | Out-Null
        }
    }
    'status' {
        & $cli ps -a --filter 'name=aem-'
    }
}
