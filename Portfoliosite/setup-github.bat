@echo off
REM GitHub Setup for portfoliosite - Batch file version
REM Run from: d:\Projects\portfoliosite

echo ==========================================
echo   GitHub Setup for portfoliosite
echo ==========================================
echo.

REM Check git
git --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Git not found. Please install Git first.
    pause
    exit /b 1
)
echo ✅ Git found

REM Check gh
gh --version >nul 2>&1
if errorlevel 1 (
    echo WARNING: GitHub CLI (gh) not found. Manual steps required.
    set HAS_GH=0
) else (
    echo ✅ GitHub CLI found
    set HAS_GH=1
)

REM Initialize git if needed
if not exist ".git" (
    echo Initializing Git repository...
    git init
    git branch -M main
    echo ✅ Git repository initialized
) else (
    echo ✅ Git repository already exists
)

REM Add and commit
echo Adding files and creating initial commit...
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

REM Create GitHub repo
if "%HAS_GH%"=="1" (
    echo Creating GitHub repository...
    gh repo create pons-portfolio --private --source=. --remote=origin --push
    if errorlevel 1 (
        echo Repository may exist, pushing main...
        git push -u origin main
    )
) else (
    echo.
    echo MANUAL STEP REQUIRED:
    echo 1. Go to https://github.com/new
    echo 2. Create repository named: pons-portfolio
    echo 3. Do NOT initialize with README, .gitignore, or license
    echo 4. Then run:
    echo    git remote add origin https://github.com/YOUR_USERNAME/pons-portfolio.git
    echo    git push -u origin main
    echo.
    pause
)

REM Create development branch
echo Creating development branch...
git checkout -b development 2>nul || git checkout development
git push -u origin development
git checkout main

echo.
echo ==========================================
echo   Setup Complete!
echo ==========================================
echo.
echo Branches created:
echo   ✅ main (production-ready)
echo   ✅ development (integration branch)
echo.
echo Next steps:
echo 1. Configure branch protection in GitHub UI (Settings > Branches)
echo 2. Configure Cloud Manager to deploy from 'main' branch
echo 3. Start coding: git checkout development && git pull && git checkout -b feature/your-feature
echo.
pause