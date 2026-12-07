# Quick Start: GitHub Setup for portfoliosite

## One-Command Setup (using GitHub CLI)

```powershell
cd d:\Projects\portfoliosite

# 1. Initialize git and create GitHub repo
git init && git branch -M main && git add -A && git commit -m "Initial commit: Purna sai kiran Ponnam Portfolio Website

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

# 2. Create repo and push (replace with your username)
gh repo create pons-portfolio --private --source=. --remote=origin --push

# 3. Create development branch
git checkout -b development && git push -u origin development

# 4. Set up branch protection (requires gh auth with admin:repo_hook scope)
gh api repos/:owner/pons-portfolio/branches/main/protection --method PUT --input .github/branch-protection.json
gh api repos/:owner/pons-portfolio/branches/development/protection --method PUT --input .github/branch-protection.json

# 5. Verify
gh repo view --web
```

---

## Manual Step-by-Step

### 1. Initialize Local Repository

```powershell
cd d:\Projects\portfoliosite
git init
git branch -M main
git add -A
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

### 2. Create GitHub Repository

**Option A: GitHub CLI**
```powershell
gh repo create pons-portfolio --private --source=. --remote=origin --push
```

**Option B: Web UI**
1. Go to https://github.com/new
2. Name: `pons-portfolio`
3. Private/Public: Your choice
4. **Don't** add README, .gitignore, license
5. Create repository
6. Then run:
```powershell
git remote add origin https://github.com/YOUR_USERNAME/pons-portfolio.git
git push -u origin main
```

### 3. Create Development Branch

```powershell
git checkout -b development
git push -u origin development
```

### 4. Configure Branch Protection

**Via GitHub UI (easiest):**
1. Go to Settings → Branches → "Add branch protection rule"
2. **For `main`:**
   - Branch pattern: `main`
   - ✅ Require PR before merge
   - ✅ Require 1 approval
   - ✅ Dismiss stale reviews
   - ✅ Require status checks: `Build & Test`, `Code Quality`
   - ✅ Require conversation resolution
   - ✅ Do not allow bypassing (enforce admins)

3. **For `development`:**
   - Branch pattern: `development`
   - ✅ Require PR before merge
   - ✅ Require 1 approval
   - ✅ Require status checks: `Build & Test`
   - ✅ Require conversation resolution

**Via Script:**
```powershell
# Make script executable and run
chmod +x setup-branch-protection.sh
./setup-branch-protection.sh YOUR_USERNAME pons-portfolio YOUR_GITHUB_TOKEN
```

### 5. Verify Setup

```powershell
# Check branches
git branch -a

# Check remotes
git remote -v

# View on GitHub
gh repo view --web
```

---

## Daily Workflow

### Start New Feature

```powershell
# 1. Sync development
git checkout development
git pull origin development

# 2. Create feature branch
git checkout -b feature/your-feature-name

# 3. Work, commit, push
git add .
git commit -m "feat(scope): your description"
git push -u origin feature/your-feature-name

# 4. Create PR: feature/your-feature-name → development
gh pr create --base development --title "feat: your feature" --body "Description"
```

### Finish Feature (after PR approved)

```powershell
# Via GitHub UI: Squash and merge, then delete branch
# Or via CLI:
gh pr merge --squash --delete-branch
```

### Create Release

```powershell
# 1. From development
git checkout development
git pull origin development

# 2. Create release branch
git checkout -b release/v1.0.0
git push -u origin release/v1.0.0

# 3. Test, fix bugs on release branch
# 4. Create PR: release/v1.0.0 → main
gh pr create --base main --title "Release v1.0.0" --body "Release notes"

# 5. After merge to main - tag and deploy
git checkout main
git pull origin main
git tag -a v1.0.0 -m "Release v1.0.0"
git push origin v1.0.0

# 6. Sync back to development
git checkout development
git merge main --no-ff -m "chore: merge release v1.0.0 to development"
git push origin development

# 7. Cleanup
git push origin --delete release/v1.0.0
git branch -d release/v1.0.0
```

---

## Branch Protection Verification

After setup, verify at:
- `https://github.com/YOUR_USERNAME/pons-portfolio/settings/branches`

You should see:
- ✅ `main` - Protected with all rules
- ✅ `development` - Protected with PR + build requirements

---

## GitHub Actions

The CI pipeline (`.github/workflows/ci.yml`) runs automatically on:
- Push to `main` or `development`
- Pull requests to `main`, `development`, or `release/**`

It will:
1. ✅ Build with Maven (Java 21)
2. ✅ Build frontend (Node 24)
3. ✅ Run unit tests
4. ✅ Validate Dispatcher config
5. ✅ Code quality checks (SpotBugs, Checkstyle)
6. ✅ Deploy to Dev on `development` push
7. ✅ Deploy to Prod on `main` push (via Cloud Manager)

---

## Troubleshooting

**Git not initialized:**
```powershell
git init
git branch -M main
```

**Remote already exists:**
```powershell
git remote remove origin
git remote add origin https://github.com/YOUR_USERNAME/pons-portfolio.git
```

**Push rejected (non-fast-forward):**
```powershell
git pull origin main --rebase
git push origin main
```

**Branch protection not applying:**
- Ensure token has `admin:repo_hook` scope
- Or configure manually in GitHub UI

---

## Files Created

| File | Purpose |
|------|---------|
| `GITHUB_SETUP.md` | Complete setup guide |
| `QUICKSTART.md` | This file - quick commands |
| `.github/workflows/ci.yml` | CI/CD pipeline |
| `.github/branch-protection.json` | Branch protection config |
| `setup-branch-protection.sh` | Script to apply protection via API |

---

## Next Steps

1. Run the quick start commands above
2. Configure AEM Cloud Manager to deploy from `main` branch
3. Add `GH_TOKEN` secret to GitHub repo for Cloud Manager integration
4. Set up environments in GitHub (development, production)
5. Configure Cloud Manager pipeline to trigger on `main` branch pushes