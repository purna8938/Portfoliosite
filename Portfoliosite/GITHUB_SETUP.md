# GitHub Repository Setup & Branching Strategy

This document provides step-by-step instructions to:
1. Create a GitHub repository
2. Push the code
3. Set up the branching strategy (main, development, feature branches)
4. Configure branch protection rules

## Prerequisites

- Git installed
- GitHub CLI (`gh`) installed and authenticated, or GitHub account with token
- The portfoliosite project at `d:\Projects\portfoliosite`

---

## Step 1: Initialize Local Git Repository

Run these commands in PowerShell or Git Bash from the project root:

```powershell
cd d:\Projects\portfoliosite

# Initialize git repository
git init

# Set default branch to main
git branch -M main

# Add all files
git add -A

# Create initial commit
git commit -m "Initial commit: Purna sai kiran Ponnam Portfolio Website

AEM as a Cloud Service project with:
- Core module (OSGi bundle with Sling models, servlets, filters)
- UI Apps (HTL components, clientlibs)
- UI Config (OSGi configurations)
- UI Content (site structure, templates)
- UI Frontend (TypeScript, Webpack, Sass)
- Dispatcher configuration
- Integration tests (AEM Testing Clients)
- UI tests (Cypress)

Co-Authored-By: Claude Code <noreply@anthropic.com>"
```

---

## Step 2: Create GitHub Repository

### Option A: Using GitHub CLI (Recommended)

```powershell
# Create repository and push
gh repo create pons-portfolio --private --source=. --remote=origin --push

# Or for public repo:
# gh repo create pons-portfolio --public --source=. --remote=origin --push
```

### Option B: Manual Creation

1. Go to https://github.com/new
2. Repository name: `pons-portfolio`
3. Description: `AEM as a Cloud Service Portfolio Website for Purna sai kiran Ponnam`
4. Private/Public: Your choice
5. **Do NOT** initialize with README, .gitignore, or license (we already have them)
6. Click "Create repository"

Then push local code:

```powershell
# Add remote (replace YOUR_USERNAME)
git remote add origin https://github.com/YOUR_USERNAME/pons-portfolio.git

# Push main branch
git push -u origin main
```

---

## Step 3: Create Development Branch

```powershell
# Create and push development branch from main
git checkout -b development
git push -u origin development
```

---

## Step 4: Set Up Branch Protection Rules

### Using GitHub CLI

```powershell
# Protect main branch
gh api repos/:owner/:repo/branches/main/protection \
  --method PUT \
  --field required_status_checks='{"strict":true,"contexts":["build","test"]}' \
  --field enforce_admins=true \
  --field required_pull_request_reviews='{"required_approving_review_count":1,"dismiss_stale_reviews":true}' \
  --field restrictions=null

# Protect development branch
gh api repos/:owner/:repo/branches/development/protection \
  --method PUT \
  --field required_status_checks='{"strict":true,"contexts":["build"]}' \
  --field enforce_admins=false \
  --field required_pull_request_reviews='{"required_approving_review_count":1}' \
  --field restrictions=null
```

### Manual Setup (via GitHub UI)

1. Go to **Settings** → **Branches** → **Add rule**
2. **For main branch:**
   - Branch name pattern: `main`
   - ✅ Require a pull request before merging
   - ✅ Require approvals: 1
   - ✅ Dismiss stale PR approvals when new commits are pushed
   - ✅ Require status checks to pass before merging
   - ✅ Require branches to be up to date before merging
   - Status checks: `build`, `test`
   - ✅ Require conversation resolution before merging
   - ✅ Do not allow bypassing the above settings

3. **For development branch:**
   - Branch name pattern: `development`
   - ✅ Require a pull request before merging
   - ✅ Require approvals: 1
   - ✅ Require status checks to pass before merging
   - Status checks: `build`

---

## Step 5: Branching Strategy Workflow

### Branch Structure

```
main (production-ready)
  ↑
release/* (release preparation)
  ↑
development (integration branch)
  ↑
feature/* (feature branches)
```

### Workflow Commands

#### Creating a Feature Branch

```powershell
# Always start from development
git checkout development
git pull origin development

# Create feature branch
git checkout -b feature/hero-component

# Work on feature, commit changes
git add .
git commit -m "feat(hero): add hero component with dark mode support"
git push -u origin feature/hero-component

# Create PR: feature/hero-component → development
```

#### Merging Feature to Development

1. Create PR from `feature/*` → `development`
2. Code review + CI passes
3. Squash and merge
4. Delete feature branch after merge

#### Creating a Release Branch

```powershell
# From development
git checkout development
git pull origin development

# Create release branch (version format: release/vX.Y.Z)
git checkout -b release/v1.0.0
git push -u origin release/v1.0.0

# Create PR: release/v1.0.0 → main (for final testing)
# OR create PR: release/v1.0.0 → development (for hotfixes during release prep)
```

#### Merging Release to Main (Production Deploy)

```powershell
# After release testing is complete
# Create PR: release/v1.0.0 → main
# Review, approve, merge (use merge commit, not squash)
# Tag the release
git checkout main
git pull origin main
git tag -a v1.0.0 -m "Release v1.0.0"
git push origin v1.0.0

# Merge back to development (sync any release fixes)
git checkout development
git merge main --no-ff -m "chore: merge release v1.0.0 back to development"
git push origin development

# Delete release branch
git push origin --delete release/v1.0.0
git branch -d release/v1.0.0
```

---

## Step 6: GitHub Actions for CI/CD

Create `.github/workflows/ci.yml`:

```yaml
name: CI Pipeline

on:
  push:
    branches: [main, development]
  pull_request:
    branches: [main, development, 'release/**']

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Set up JDK 21
        uses: actions/setup-java@v4
        with:
          java-version: '21'
          distribution: 'temurin'
          
      - name: Set up Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '24'
          
      - name: Cache Maven packages
        uses: actions/cache@v4
        with:
          path: ~/.m2
          key: ${{ runner.os }}-m2-${{ hashFiles('**/pom.xml') }}
          
      - name: Build with Maven
        run: mvn clean install -B
        
      - name: Frontend build
        run: |
          cd ui.frontend
          npm ci
          npm run build
          
      - name: Run unit tests
        run: mvn test -pl core
        
      - name: Validate Dispatcher config
        run: |
          cd dispatcher
          ./bin/validate.sh src

  deploy-dev:
    needs: build
    if: github.ref == 'refs/heads/development'
    runs-on: ubuntu-latest
    steps:
      - name: Deploy to AEM Dev
        run: echo "Deploy to AEM Development environment"
        # Add your deployment script here

  deploy-prod:
    needs: build
    if: github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    environment: production
    steps:
      - name: Deploy to AEM Production
        run: echo "Deploy to AEM Production via Cloud Manager"
        # Trigger Cloud Manager pipeline
```

---

## Step 7: Useful Git Aliases

Add to your `~/.gitconfig`:

```ini
[alias]
  # Feature branch workflow
  feature = "!f() { git checkout development && git pull && git checkout -b feature/$1; }; f"
  finish = "!f() { git checkout development && git pull && git merge --no-ff feature/$1 && git branch -d feature/$1 && git push origin development && git push origin --delete feature/$1; }; f"
  
  # Release workflow
  release = "!f() { git checkout development && git pull && git checkout -b release/$1; }; f"
  release-finish = "!f() { git checkout main && git pull && git merge --no-ff release/$1 && git tag -a $1 -m \"Release $1\" && git push origin main --tags && git checkout development && git merge --no-ff main && git push origin development && git push origin --delete release/$1 && git branch -d release/$1; }; f"
  
  # Sync
  sync-dev = "!git checkout development && git pull origin development"
  sync-main = "!git checkout main && git pull origin main"
```

---

## Quick Reference Card

| Action | Command |
|--------|---------|
| Start new feature | `git feature my-feature` |
| Finish feature | `git finish my-feature` |
| Start release | `git release v1.0.0` |
| Finish release (deploy to prod) | `git release-finish v1.0.0` |
| Sync development | `git sync-dev` |
| Sync main | `git sync-main` |

---

## Branch Naming Conventions

| Branch Type | Pattern | Example |
|-------------|---------|---------|
| Feature | `feature/<short-description>` | `feature/hero-dark-mode` |
| Bugfix | `bugfix/<ticket-id>-<description>` | `bugfix/PONS-123-contact-form` |
| Hotfix | `hotfix/<version>-<description>` | `hotfix/v1.0.1-header-fix` |
| Release | `release/v<major>.<minor>.<patch>` | `release/v1.0.0` |

---

## Commit Message Convention

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <subject>

<body>

<footer>
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `perf`

Examples:
```
feat(hero): add dark mode toggle
fix(contact): resolve form validation error
docs(readme): update deployment instructions
chore(deps): upgrade AEM SDK to 2026.8
```

---

## Summary

1. ✅ **main** - Production-ready code, protected, deploys to Production via Cloud Manager
2. ✅ **development** - Integration branch, protected, deploys to Dev environment
3. ✅ **feature/*** - Short-lived branches from development, merge via PR to development
4. ✅ **release/*** - Release preparation from development, merge to main for production
5. ✅ **hotfix/*** - Emergency fixes from main, merge back to both main and development

This follows **GitFlow** adapted for AEM Cloud Manager deployment patterns.