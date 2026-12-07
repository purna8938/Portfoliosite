# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is an **AEM as a Cloud Service** project using the Java stack for **Purna sai kiran Ponnam Portfolio Website**. It's built with Maven and deployed via Adobe Cloud Manager using Full Stack Pipelines.

**Key Technologies:**
- Java 21 (defined in `.cloudmanager/java-version`)
- AEM SDK API 2026.8.27673
- Core WCM Components 2.28.0
- AEM Forms SDK API 2026.06.27
- Node.js 24.11.0 / npm 10.9.0 (via frontend-maven-plugin)
- TypeScript 4.8.2, Webpack 5.76, Sass

## Module Structure

| Module | Type | Purpose |
|--------|------|---------|
| `core` | OSGi bundle | Backend services, Sling models, servlets, filters, listeners, scheduled tasks |
| `ui.apps` | FileVault package | Components, templates, clientlibs, HTL scripts under `/apps` |
| `ui.apps.structure` | FileVault package | Repository structure definition (empty) |
| `ui.config` | FileVault package | OSGi configurations |
| `ui.content` | FileVault package | Mutable content (site structure, templates, sample assets) |
| `ui.frontend` | Webpack/TypeScript | Frontend build → clientlibs in `ui.apps` |
| `dispatcher` | Config | Cloud-optimized Dispatcher config (caching, security) |
| `it.tests` | Integration tests | AEM Testing Clients, run in Cloud Manager |
| `ui.tests` | UI tests | Cypress E2E tests, run in Cloud Manager |
| `all` | FileVault package | Aggregates all packages for deployment |

**Component Group:** `Pons Portfolio`

**Package Structure:** `com.ponsportfolio.ponsportfolio` (custom) alongside legacy `com.ponsportfolio.portfoliosite`

## Common Commands

### Build & Deploy
```bash
# Full build (all modules)
mvn clean install

# Build and deploy to local AEM SDK (author)
mvn clean install -PautoInstallSinglePackage

# Build and deploy to local AEM SDK (publish)
mvn clean install -PautoInstallSinglePackagePublish

# Deploy single OSGi bundle (core)
mvn clean install -pl core -PautoInstallBundle

# Deploy single content package (ui.apps)
mvn clean install -pl ui.apps -PautoInstallPackage

# Deploy to specific port
mvn clean install -PautoInstallSinglePackage -Daem.port=4503
```

### Frontend Development
```bash
cd ui.frontend
npm run build          # Production build (webpack.prod.js + clientlib)
npm run dev            # Development build (webpack.dev.js + clientlib)
npm start              # Webpack dev server with hot reload
npm run watch          # Parallel: start + chokidar + aemsync
npm run sync           # One-time sync to ui.apps
```

### Testing
```bash
# Unit tests (core module)
mvn clean test -pl core

# Integration tests (requires running AEM)
mvn clean verify -Plocal -pl it.tests

# UI tests (Cypress)
cd ui.tests/test-module
npm install
npm run test           # or: npx cypress run
```

### Dispatcher Validation
```bash
cd dispatcher
./bin/validate.sh src
```

### Code Quality
```bash
# Static analysis (runs automatically with mvn clean install)
mvn clean install -pl analyse  # if analyse module exists
```

## Architecture Notes

### Core Module (Java/OSGi)
- **Sling Models** in `com.ponsportfolio.ponsportfolio.core.models`: HeroModel, AboutModel, ExperienceModel, ProjectModel, BlogModel, ContactModel
- **Servlets**: SimpleServlet (legacy), custom servlets
- **Filters**: LoggingFilter
- **Listeners**: SimpleResourceListener
- **Schedulers**: SimpleScheduledTask
- Uses BND for OSGi bundle generation with Sling Models scanner plugin

### UI Apps (HTL Components)
Located under `ui.apps/src/main/content/jcr_root/apps/`:
- **Custom components**: hero, about, experience, projects, blog, contact, navigation, container
- **Adaptive Forms components**: 30+ form components under `adaptiveForm/`
- **Forms Portal**: draftsandsubmissions, portallister, searchlister, link
- **Core component overlays**: teaser, button, accordion, breadcrumb, search, contentfragmentlist, form components

### Frontend (ui.frontend)
- **Entry**: `src/main/webpack/site/main.ts` + `main.scss`
- **Components**: SCSS partials per component (`_hero.scss`, `_about.scss`, etc.)
- **Scripts**: `theme-toggle.ts` for dark/light mode
- **Output**: Compiled to `ui.apps` clientlibs via `aem-clientlib-generator`
- **Dev server**: Proxies to AEM for live development

### Dispatcher Configuration
- `dispatcher/src/conf.d/`: Apache/Dispatcher config
- Includes caching rules, security headers, rewrite rules
- Validated with Dispatcher SDK

### AEM Forms Integration
- Forms Core Components OOTB in AEMaaCS
- Custom Adaptive Form components with templates
- Themes: fsi, public, manufacturing, easel, healthcare, wknd

## Key Configuration Files

| File | Purpose |
|------|---------|
| `pom.xml` | Parent POM with all modules, dependency management, profiles |
| `core/pom.xml` | Core bundle config, BND plugin, test dependencies |
| `ui.frontend/package.json` | Frontend build scripts, dependencies |
| `.cloudmanager/java-version` | Java version for Cloud Manager (21) |
| `dispatcher/src/conf.d/` | Dispatcher config |

## Development Workflow

1. **Local development**: Start AEM SDK Quickstart, run `mvn clean install -PautoInstallSinglePackage`
2. **Frontend**: `cd ui.frontend && npm run watch` for live reload
3. **Code changes**: Java changes require rebuild; HTL/frontend changes auto-refresh via webpack dev server
4. **Testing**: Run unit tests locally; integration/UI tests run in Cloud Manager pipelines

## Important Resources

- [AEM as a Cloud Service SDK](https://experienceleague.adobe.com/en/docs/experience-manager-cloud-service/content/implementing/developing/aem-as-a-cloud-service-sdk)
- [Core Components](https://experienceleague.adobe.com/en/docs/experience-manager-core-components/using/introduction)
- [HTL Scripting](https://experienceleague.adobe.com/en/docs/experience-manager-htl/content/getting-started)
- [Dispatcher Tools](https://experienceleague.adobe.com/en/docs/experience-manager-cloud-service/content/implementing/content-delivery/validation-debug)
- [AEM Forms](https://experienceleague.adobe.com/en/docs/experience-manager-cloud-service/content/forms/forms-overview/home)
