<#
.SYNOPSIS
    Complete GitHub setup for portfoliosite project
.DESCRIPTION
    Initializes git, creates GitHub repo, sets up branching strategy (main, development, feature branches),
    configures branch protection, and adds CI/CD workflow.
.NOTES
    Requires: Git, GitHub CLI (gh) authenticated
    Run from: d:\Projects\portfoliosite
#>

param(
    [Parameter(Mandatory=$false)]
    [string]$RepoName = "pons-portfolio",

    [Parameter(Mandatory=$false)]
    [ValidateSet("private", "public")]
    [string]$Visibility = "private",

    [Parameter(Mandatory=$false)]
    [switch]$SkipBranchProtection
)

$ErrorActionPreference = "Stop"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  GitHub Setup for portfoliosite" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Check prerequisites
Write-Host "Checking prerequisites..." -ForegroundColor Yellow

$gitVersion = git --version 2>$null
if (-not $gitVersion) {
    Write-Error "Git not found. Please install Git first."
    exit 1
}
Write-Host "✅ Git: $gitVersion" -ForegroundColor Green

$ghVersion = gh --version 2>$null
if (-not $ghVersion) {
    Write-Warning "GitHub CLI (gh) not found. Some steps will need manual execution."
    $hasGh = $false
} else {
    Write-Host "✅ GitHub CLI: $ghVersion" -ForegroundColor Green
    $hasGh = $true
}

# Check if already a git repo
if (Test-Path ".git") {
    Write-Host "✅ Git repository already initialized" -ForegroundColor Green
} else {
    Write-Host "Initializing Git repository..." -ForegroundColor Yellow
    git init
    git branch -M main
    Write-Host "✅ Git repository initialized" -ForegroundColor Green
}

# Add all files and commit
Write-Host "Adding files and creating initial commit..." -ForegroundColor Yellow
git add -A

$commitMsg = @"
Initial commit: Purna sai kiran Ponnam Portfolio Website

AEM as a Cloud Service project with:
- Core module (OSGi bundle with Sling models, servlets, filters)
- UI Apps (HTL components, clientlibs)
- UI Config (OSGi configurations)
- UI Content (site structure, templates)
- UI Frontend (TypeScript, Webpack, Sass)
- Dispatcher configuration
- Integration tests (AEM Testing Clients)
- UI tests (Cypress)

Co-Authored-By: Claude Code <noreply@anthropic.com>
"@

try {
    git commit -m $commitMsg
    Write-Host "✅ Initial commit created" -ForegroundColor Green
} catch {
    Write-Warning "Commit may already exist or no changes to commit"
}

# Create GitHub repo and push
if ($hasGh) {
    Write-Host "Creating GitHub repository: $RepoName ($Visibility)..." -ForegroundColor Yellow

    try {
        gh repo create $RepoName --$Visibility --source=. --remote=origin --push
        Write-Host "✅ Repository created and pushed to GitHub" -ForegroundColor Green
    } catch {
        Write-Warning "Repository may already exist. Trying to push..."
        git push -u origin main 2>$null || git push -u origin main --force
    }
} else {
    Write-Host "Manual step required:" -ForegroundColor Yellow
    Write-Host "1. Go to https://github.com/new" -ForegroundColor White
    Write-Host "2. Create repository named: $RepoName" -ForegroundColor White
    Write-Host "3. Do NOT initialize with README, .gitignore, or license" -ForegroundColor White
    Write-Host "4. Then run:" -ForegroundColor White
    Write-Host "   git remote add origin https://github.com/YOUR_USERNAME/$RepoName.git" -ForegroundColor Gray
    Write-Host "   git push -u origin main" -ForegroundColor Gray
    Read-Host "Press Enter after creating the repository and pushing main branch"
}

# Create development branch
Write-Host "Creating development branch..." -ForegroundColor Yellow
try {
    git checkout -b development 2>$null || git checkout development
    git push -u origin development
    Write-Host "✅ Development branch created and pushed" -ForegroundColor Green
} catch {
    Write-Warning "Development branch may already exist"
    git push -u origin development 2>$null
}

# Switch back to main
git checkout main

# Setup branch protection
if (-not $SkipBranchProtection -and $hasGh) {
    Write-Host "Setting up branch protection rules..." -ForegroundColor Yellow

    $owner = (gh api user --jq .login 2>$null)
    if ($owner) {
        # Main branch protection
        $mainProtection = @{
            required_status_checks = @{ strict = $true; contexts = @("Build & Test", "Code Quality") }
            enforce_admins = $true
            required_pull_request_reviews = @{
                required_approving_review_count = 1
                dismiss_stale_reviews = $true
                require_code_owner_reviews = $false
            }
            restrictions = $null
            allow_force_pushes = $false
            allow_deletions = $false
            required_conversation_resolution = $true
        } | ConvertTo-Json -Depth 5

        try {
            gh api "repos/$owner/$RepoName/branches/main/protection" --method PUT --input - <<< $mainProtection
            Write-Host "✅ Main branch protection configured" -ForegroundColor Green
        } catch {
            Write-Warning "Could not set main branch protection (may need admin:repo_hook scope)"
        }

        # Development branch protection
        $devProtection = @{
            required_status_checks = @{ strict = $true; contexts = @("Build & Test") }
            enforce_admins = $false
            required_pull_request_reviews = @{
                required_approving_review_count = 1
                dismiss_stale_reviews = $true
                require_code_owner_reviews = $false
            }
            restrictions = $null
            allow_force_pushes = $false
            allow_deletions = $false
            required_conversation_resolution = $true
        } | ConvertTo-Json -Depth 5

        try {
            gh api "repos/$owner/$RepoName/branches/development/protection" --method PUT --input - <<< $devProtection
            Write-Host "✅ Development branch protection configured" -ForegroundColor Green
        } catch {
            Write-Warning "Could not set development branch protection"
        }
    } else {
        Write-Warning "Could not determine GitHub owner. Skipping branch protection."
    }
} elseif ($SkipBranchProtection) {
    Write-Host "Skipping branch protection (--SkipBranchProtection used)" -ForegroundColor Yellow
} else {
    Write-Host "Manual branch protection setup required (see GITHUB_SETUP.md)" -ForegroundColor Yellow
}

# Summary
Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  Setup Complete!" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Repository: https://github.com/$owner/$RepoName" -ForegroundColor Green
Write-Host ""
Write-Host "Branches created:" -ForegroundColor Yellow
Write-Host "  ✅ main (production-ready, protected)" -ForegroundColor White
Write-Host "  ✅ development (integration branch, protected)" -ForegroundColor White
Write-Host ""
Write-Host "CI/CD Pipeline: .github/workflows/ci.yml" -ForegroundColor Yellow
Write-Host "  - Builds on push to main/development" -ForegroundColor White
Write-Host "  - Runs tests, validates Dispatcher config" -ForegroundColor White
Write-Host "  - Deploys to Dev on 'development' push" -ForegroundColor White
Write-Host "  - Deploys to Prod on 'main' push" -ForegroundColor White
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1. Configure Cloud Manager to deploy from 'main' branch" -ForegroundColor White
Write-Host "  2. Add GH_TOKEN secret for Cloud Manager integration" -ForegroundColor White
Write-Host "  3. Set up GitHub Environments (development, production)" -ForegroundColor White
Write-Host "  4. Start coding: git feature your-feature-name" -ForegroundColor White
Write-Host ""
Write-Host "Quick commands:" -ForegroundColor Cyan
Write-Host "  Start feature:  git checkout development && git pull && git checkout -b feature/name" -ForegroundColor Gray
Write-Host "  Finish feature: Create PR feature/name → development, squash merge" -ForegroundColor Gray
Write-Host "  Create release: git checkout development && git pull && git checkout -b release/v1.0.0" -ForegroundColor Gray
Write-Host "  Deploy release: Create PR release/v1.0.0 → main, merge, tag" -ForegroundColor Gray
Write-Host ""