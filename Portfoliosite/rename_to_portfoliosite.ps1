#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Renames 'portfoliosite' to 'portfoliosite' across the entire AEM project
.DESCRIPTION
    This script updates all references from 'portfoliosite' to 'portfoliosite' including:
    - Directory names
    - File contents (XML, Java, JSON, properties, etc.)
    - Package names in Java files
    - Maven coordinates
    - AEM paths (/apps, /content, /conf)
#>

param(
    [string]$ProjectRoot = "D:\Projects\portfoliosite",
    [string]$OldName = "portfoliosite",
    [string]$NewName = "portfoliosite",
    [string]$OldPackage = "com.ponsportfolio.portfoliosite",
    [string]$NewPackage = "com.ponsportfolio.portfoliosite",
    [string]$OldGroupId = "com.ponsportfolio",
    [string]$NewGroupId = "com.ponsportfolio",
    [string]$OldArtifactId = "portfoliosite",
    [string]$NewArtifactId = "portfoliosite",
    [string]$OldAppTitle = "Pons Portfolio",
    [string]$NewAppTitle = "Pons Portfolio",
    [string]$OldComponentGroup = "Pons Portfolio",
    [string]$NewComponentGroup = "Pons Portfolio"
)

Set-Location $ProjectRoot

Write-Host "=== Renaming $OldName to $NewName ===" -ForegroundColor Green
Write-Host "Project Root: $ProjectRoot" -ForegroundColor Cyan

# Files to skip (binary, generated, etc.)
$SkipExtensions = @('.jar', '.war', '.ear', '.class', '.png', '.jpg', '.jpeg', '.gif', '.ico', '.svg', '.woff', '.woff2', '.ttf', '.eot', '.map', '.min.js', '.min.css')
$SkipPaths = @('node_modules', 'target', '.git', 'bin', 'obj', '.vscode', '.idea')

function Should-Skip($path) {
    $ext = [IO.Path]::GetExtension($path)
    if ($SkipExtensions -contains $ext) { return $true }
    foreach ($skip in $SkipPaths) {
        if ($path -like "*\$skip\*" -or $path -like "*\$skip") { return $true }
    }
    return $false
}

# 1. Rename directories (bottom-up to handle nested dirs)
Write-Host "`n=== Step 1: Renaming directories ===" -ForegroundColor Yellow
$dirs = Get-ChildItem -Recurse -Directory | Where-Object { $_.Name -like "*$OldName*" } | Sort-Object { $_.FullName.Length } -Descending
foreach ($dir in $dirs) {
    $newPath = $dir.FullName.Replace($OldName, $NewName)
    if ($dir.FullName -ne $newPath) {
        try {
            Rename-Item -Path $dir.FullName -NewName $dir.Name.Replace($OldName, $NewName) -Force -ErrorAction Stop
            Write-Host "  Renamed dir: $($dir.FullName) -> $newPath" -ForegroundColor Cyan
        } catch {
            Write-Warning "  Failed to rename dir: $($dir.FullName) - $($_.Exception.Message)"
        }
    }
}

# 2. Update file contents
Write-Host "`n=== Step 2: Updating file contents ===" -ForegroundColor Yellow
$files = Get-ChildItem -Recurse -File | Where-Object { -not (Should-Skip $_.FullName) }
$updatedCount = 0
foreach ($file in $files) {
    try {
        $content = Get-Content -Path $file.FullName -Raw -ErrorAction Stop
        $originalContent = $content

        # Replace various patterns
        $content = $content -replace [regex]::Escape($OldName), $NewName
        $content = $content -replace [regex]::Escape($OldPackage), $NewPackage
        $content = $content -replace [regex]::Escape($OldGroupId), $NewGroupId
        $content = $content -replace [regex]::Escape($OldArtifactId), $NewArtifactId
        $content = $content -replace [regex]::Escape($OldAppTitle), $NewAppTitle
        $content = $content -replace [regex]::Escape($OldComponentGroup), $NewComponentGroup

        # Handle specific patterns
        $content = $content -replace "mycompany\.portfoliosite", "ponsportfolio.portfoliosite"
        $content = $content -replace "com\.mycompany", "com.ponsportfolio"

        if ($content -ne $originalContent) {
            Set-Content -Path $file.FullName -Value $content -Encoding UTF8 -ErrorAction Stop
            $updatedCount++
            Write-Host "  Updated: $($file.FullName)" -ForegroundColor Cyan
        }
    } catch {
        Write-Warning "  Failed to update: $($file.FullName) - $($_.Exception.Message)"
    }
}
Write-Host "  Total files updated: $updatedCount" -ForegroundColor Green

# 3. Rename files that contain old name in filename
Write-Host "`n=== Step 3: Renaming files with old name ===" -ForegroundColor Yellow
$filesToRename = Get-ChildItem -Recurse -File | Where-Object { $_.Name -like "*$OldName*" -and -not (Should-Skip $_.FullName) }
foreach ($file in $filesToRename) {
    $newName = $file.Name.Replace($OldName, $NewName)
    $newPath = Join-Path $file.DirectoryName $newName
    try {
        Rename-Item -Path $file.FullName -NewName $newName -Force -ErrorAction Stop
        Write-Host "  Renamed file: $($file.FullName) -> $newPath" -ForegroundColor Cyan
    } catch {
        Write-Warning "  Failed to rename file: $($file.FullName) - $($_.Exception.Message)"
    }
}

# 4. Update Java package directory structure
Write-Host "`n=== Step 4: Restructuring Java package directories ===" -ForegroundColor Yellow
$javaSrcDirs = @(
    "core\src\main\java",
    "core\src\test\java",
    "it.tests\src\main\java",
    "it.tests\src\test\java",
    "ui.tests\test-module\cypress"
)

foreach ($srcDir in $javaSrcDirs) {
    $fullPath = Join-Path $ProjectRoot $srcDir
    if (Test-Path $fullPath) {
        $oldPkgPath = Join-Path $fullPath "com\mycompany\portfoliosite"
        $newPkgPath = Join-Path $fullPath "com\ponsportfolio\portfoliosite"

        if (Test-Path $oldPkgPath) {
            # Create new package directory structure
            $newPkgDir = Split-Path $newPkgPath -Parent
            if (-not (Test-Path $newPkgDir)) {
                New-Item -ItemType Directory -Path $newPkgDir -Force | Out-Null
            }

            # Move contents
            $items = Get-ChildItem -Path $oldPkgPath -Recurse -Force
            foreach ($item in $items) {
                $relPath = $item.FullName.Substring($oldPkgPath.Length + 1)
                $destPath = Join-Path $newPkgPath $relPath
                $destDir = Split-Path $destPath -Parent
                if (-not (Test-Path $destDir)) {
                    New-Item -ItemType Directory -Path $destDir -Force | Out-Null
                }
                Move-Item -Path $item.FullName -Destination $destPath -Force
            }

            # Remove old empty directories
            Remove-Item -Path (Join-Path $fullPath "com\mycompany\portfoliosite") -Recurse -Force -ErrorAction SilentlyContinue
            Remove-Item -Path (Join-Path $fullPath "com\mycompany") -Recurse -Force -ErrorAction SilentlyContinue

            Write-Host "  Restructured Java packages in: $srcDir" -ForegroundColor Cyan
        }
    }
}

# 5. Verify changes
Write-Host "`n=== Step 5: Verification ===" -ForegroundColor Yellow
$remaining = Get-ChildItem -Recurse -File | Where-Object { -not (Should-Skip $_.FullName) } | ForEach-Object {
    $content = Get-Content -Path $_.FullName -Raw -ErrorAction SilentlyContinue
    if ($content -match [regex]::Escape($OldName)) { $_.FullName }
}
if ($remaining) {
    Write-Warning "Files still containing '$OldName':"
    $remaining | ForEach-Object { Write-Warning "  $_" }
} else {
    Write-Host "  No remaining references to '$OldName' found!" -ForegroundColor Green
}

Write-Host "`n=== Rename Complete ===" -ForegroundColor Green
Write-Host "Please review changes and run 'mvn clean install' to verify build." -ForegroundColor Cyan
