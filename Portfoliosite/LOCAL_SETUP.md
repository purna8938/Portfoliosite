# Local Development Setup — Purna sai kiran Ponnam Portfolio Website

This guide covers setting up the AEM as a Cloud Service project locally for development.

---

## Prerequisites

| Tool | Version | Install |
|------|---------|---------|
| **Java** | 21 (Temurin/OpenJDK) | `winget install EclipseAdoptium.Temurin.21.JDK` or [adoptium.net](https://adoptium.net) |
| **Maven** | 3.9+ | `winget install Apache.Maven` or [maven.apache.org](https://maven.apache.org/download.cgi) |
| **Node.js** | 24.11.0 | `winget install OpenJS.NodeJS` or use **nvm**: `nvm install 24.11.0` |
| **npm** | 10.9.0 | Comes with Node.js |
| **Git** | Latest | `winget install Git.Git` |
| **AEM SDK** | Latest Quickstart | Download from [Software Distribution](https://experience.adobe.com/#/downloads/content/software-distribution/en/aemcloud.html) |

> **Verify versions:**
> ```bash
> java -version          # 21.x
> mvn -version           # 3.9+
> node -v                # v24.11.0
> npm -v                 # 10.9.0
> ```

---

## 1. Clone & Configure

```bash
# Clone the repository
git clone https://github.com/purna8938/ponsportfolio.git
cd ponsportfolio

# Enable long paths (required for OSGi config filenames on Windows)
git config --global core.longpaths true

# Set Git identity (if not already set)
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

---

## 2. Start Local AEM Author Instance

```bash
# Create a folder for AEM SDK
mkdir -p ~/aem-sdk/author
cd ~/aem-sdk/author

# Download AEM SDK Quickstart JAR from Adobe Software Distribution
# Place it here as: aem-sdk-quickstart.jar

# Start Author on port 4502
java -jar aem-sdk-quickstart.jar -r author -p 4502 -gui

# Wait for startup (~2-3 minutes). Access at http://localhost:4502
# Default credentials: admin / admin (change on first login)
```

**Optional: Start Publish instance (port 4503)**
```bash
mkdir -p ~/aem-sdk/publish
cd ~/aem-sdk/publish
# Copy or download the same JAR
java -jar aem-sdk-quickstart.jar -r publish -p 4503 -gui
```

---

## 3. Build & Deploy Full Project

```bash
cd /d/Projects/Portfoliosite  # or your clone path

# Full build + deploy to local Author
mvn clean install -PautoInstallSinglePackage

# Deploy to local Publish (if running)
mvn clean install -PautoInstallSinglePackagePublish
```

**Deploy single modules (faster iteration):**

| Module | Command |
|--------|---------|
| Core bundle (Java) | `mvn clean install -pl core -PautoInstallBundle` |
| UI apps (components, clientlibs) | `mvn clean install -pl ui.apps -PautoInstallPackage` |
| UI config (OSGi configs) | `mvn clean install -pl ui.config -PautoInstallPackage` |
| UI content (templates, sample pages) | `mvn clean install -pl ui.content -PautoInstallPackage` |

**Deploy to custom port:**
```bash
mvn clean install -PautoInstallSinglePackage -Daem.port=4503
```

---

## 4. Frontend Development (ui.frontend)

The frontend uses Webpack + TypeScript + Sass, compiled to AEM clientlibs in `ui.apps`.

```bash
cd ui.frontend

# Install dependencies (first time)
npm install

# Production build → writes to ui.apps/clientlibs
npm run build

# Development build with source maps
npm run dev

# Live development with hot reload (proxies to AEM)
npm start
# Opens http://localhost:3000 (proxies to http://localhost:4502)

# Watch mode: parallel webpack + chokidar + aemsync
npm run watch

# One-time sync to ui.apps (no watch)
npm run sync
```

**Frontend structure:**
```
ui.frontend/
├── src/main/webpack/site/
│   ├── main.ts           # Entry point
│   ├── main.scss         # Global styles
│   ├── components/       # SCSS partials (_hero.scss, _about.scss, etc.)
│   └── scripts/
│       └── theme-toggle.ts
├── webpack.common.js
├── webpack.dev.js
├── webpack.prod.js
└── package.json
```

---

## 5. Run Tests

```bash
# Unit tests (core module)
mvn clean test -pl core

# Integration tests (requires running AEM Author)
mvn clean verify -Plocal -pl it.tests

# UI tests (Cypress)
cd ui.tests/test-module
npm install
npm run test        # or: npx cypress run
```

---

## 6. Dispatcher Validation (Local)

```bash
cd dispatcher
./bin/validate.sh src
```

---

## 7. Project Structure Overview

```
Portfoliosite/
├── core/                    # OSGi bundle (Java)
│   └── src/main/java/com/ponsportfolio/ponsportfolio/core/
│       ├── models/          # Sling Models: HeroModel, AboutModel, ExperienceModel, ProjectModel, BlogModel, ContactModel
│       ├── servlets/        # Custom servlets
│       ├── filters/         # LoggingFilter
│       ├── listeners/       # SimpleResourceListener
│       └── schedulers/      # SimpleScheduledTask
│
├── ui.apps/                 # Components, templates, clientlibs (/apps)
│   └── src/main/content/jcr_root/apps/portfoliosite/
│       ├── components/      # hero, about, experience, projects, blog, contact, navigation, container
│       ├── clientlibs/      # clientlib-site, clientlib-dependencies
│       └── adaptiveForm/    # 30+ form components
│
├── ui.apps.structure/       # Repository structure (empty)
├── ui.config/               # OSGi configurations
├── ui.content/              # Mutable content (site structure, templates, assets)
├── ui.frontend/             # Webpack/TypeScript frontend
├── dispatcher/              # Dispatcher config (caching, security, rewrites)
├── it.tests/                # Integration tests (AEM Testing Clients)
├── ui.tests/                # Cypress E2E tests
└── all/                     # Aggregator package for deployment
```

---

## 8. Common Development Workflows

### Java/Backend Changes
```bash
# Modify code in core/src/main/java/...
mvn clean install -pl core -PautoInstallBundle
# Bundle updates in ~5-10s via Felix Console (http://localhost:4502/system/console/bundles)
```

### HTL/Component Changes
```bash
# Modify files in ui.apps/src/main/content/jcr_root/apps/portfoliosite/components/...
mvn clean install -pl ui.apps -PautoInstallPackage
# Or use CRXDE Lite (http://localhost:4502/crx/de) for quick edits
```

### Frontend Changes (CSS/JS)
```bash
cd ui.frontend
npm run watch   # Auto-compiles + syncs to ui.apps on save
# Browser auto-refreshes via webpack dev server
```

### OSGi Config Changes
```bash
# Modify files in ui.config/src/main/content/jcr_root/apps/portfoliosite/osgiconfig/config/
mvn clean install -pl ui.config -PautoInstallPackage
```

---

## 9. Useful URLs (Local Author)

| Tool | URL |
|------|-----|
| AEM Author | http://localhost:4502 |
| CRXDE Lite | http://localhost:4502/crx/de |
| Felix Console (Bundles) | http://localhost:4502/system/console/bundles |
| Felix Console (Config) | http://localhost:4502/system/console/configMgr |
| Component Library | http://localhost:4502/libs/wcm/core/content/components/libraries.html |
| Package Manager | http://localhost:4502/crx/packmgr |

---

## 10. Troubleshooting

### "Filename too long" on Windows
```bash
git config --global core.longpaths true
# Or run as Admin:
# Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' -Name 'LongPathsEnabled' -Value 1 -Type DWord -Force
```

### Port 4502 already in use
```bash
# Find and kill process
netstat -ano | findstr :4502
taskkill /PID <PID> /F
```

### Maven build fails (dependency issues)
```bash
# Force update snapshots
mvn clean install -U -PautoInstallSinglePackage

# Skip tests for quick build
mvn clean install -DskipTests -PautoInstallSinglePackage
```

### Frontend not syncing
```bash
cd ui.frontend
npm run sync   # Manual one-time sync
# Check aem-clientlib-generator output in ui.apps/clientlibs/
```

### AEM SDK license error
- Accept license on first startup via GUI, or pass `-Dsling.run.modes=author,nosamplecontent -DLICENSE_ACCEPTED=true`

---

## 11. Cloud Manager Deployment

This project deploys via **Full Stack Pipeline** in Adobe Cloud Manager.

```bash
# Local validation before pushing
mvn clean install  # Runs all tests, code quality checks

# Push to main → triggers Cloud Manager pipeline
git push origin main
```

**Pipeline stages:**
1. Build & Unit Tests
2. Code Quality (SonarQube, OakPAL, Dispatcher validation)
3. Integration Tests (it.tests)
4. UI Tests (ui.tests)
5. Deploy to Stage
6. Deploy to Production

---

## 12. Key Configuration Files

| File | Purpose |
|------|---------|
| `pom.xml` | Parent POM, modules, profiles, dependency management |
| `core/pom.xml` | Bundle config, BND plugin, test deps |
| `ui.frontend/package.json` | Frontend scripts, dependencies |
| `.cloudmanager/java-version` | Java version for Cloud Manager (21) |
| `dispatcher/src/conf.d/` | Apache/Dispatcher config |

---

## 13. Resources

- [AEM as a Cloud Service SDK](https://experienceleague.adobe.com/en/docs/experience-manager-cloud-service/content/implementing/developing/aem-as-a-cloud-service-sdk)
- [Core Components](https://experienceleague.adobe.com/en/docs/experience-manager-core-components/using/introduction)
- [HTL Scripting](https://experienceleague.adobe.com/en/docs/experience-manager-htl/content/getting-started)
- [Dispatcher Tools](https://experienceleague.adobe.com/en/docs/experience-manager-cloud-service/content/implementing/content-delivery/validation-debug)
- [AEM Forms](https://experienceleague.adobe.com/en/docs/experience-manager-cloud-service/content/forms/forms-overview/home)
- [Maven AEM Plugin](https://github.com/wcm-io-maven-plugins/maven-aem-plugin)

---

## Quick Reference Card

```bash
# Start AEM Author
java -jar ~/aem-sdk/author/aem-sdk-quickstart.jar -r author -p 4502

# Full deploy
cd /d/Projects/Portfoliosite && mvn clean install -PautoInstallSinglePackage

# Frontend dev
cd ui.frontend && npm run watch

# Core only
mvn clean install -pl core -PautoInstallBundle

# UI apps only
mvn clean install -pl ui.apps -PautoInstallPackage

# Run tests
mvn clean test -pl core
mvn clean verify -Plocal -pl it.tests
```