# Purna sai kiran Ponnam Portfolio - Setup Guide

This guide covers the complete setup, development, and deployment process for the portfolio website built on AEM as a Cloud Service.

---

## 📋 Prerequisites

| Tool | Version | Purpose |
|------|---------|---------|
| **Java** | 21 (LTS) | Required by AEM Cloud Manager |
| **Maven** | 3.9+ | Build tool |
| **Node.js** | 24.11.0 | Frontend build (configured in pom.xml) |
| **npm** | 10.9.0 | Package manager |
| **Git** | Latest | Version control |
| **AEM SDK** | Latest | Local development & testing |

> **Note**: The project uses `frontend-maven-plugin` which downloads Node.js/npm automatically during build. Manual installation is optional but recommended for frontend development.

---

## 🚀 Quick Start

### 1. Clone & Build
```bash
# Clone the repository
git clone <repository-url>
cd portfoliosite

# Full build (all modules)
mvn clean install

# Build & deploy to local AEM SDK
mvn clean install -PautoInstallSinglePackage
```

### 2. Start Local AEM SDK
```bash
# Download AEM SDK from Adobe (requires Adobe ID)
# Start Author instance
java -jar aem-sdk-quickstart-xxx.jar -r author -p 4502

# Start Publish instance (optional)
java -jar aem-sdk-quickstart-xxx.jar -r publish -p 4503
```

### 3. Access the Site
| Environment | URL | Credentials |
|-------------|-----|-------------|
| **Author** | http://localhost:4502 | admin / admin |
| **Publish** | http://localhost:4503 | admin / admin |
| **Portfolio Page** | http://localhost:4502/content/portfoliosite/us/en.html | - |
| **Editor** | http://localhost:4502/editor.html/content/portfoliosite/us/en.html | - |

---

## 🏗️ Project Structure

```
portfoliosite/
├── 📁 all/                      # Combined deployment package
├── 📁 core/                     # Java OSGi bundle (Sling Models, Services)
├── 📁 dispatcher/               # Dispatcher/CDN configuration
├── 📁 it.tests/                 # Integration tests (AEM Testing Clients)
├── 📁 ui.apps/                  # AEM Components, Templates, Clientlibs
├── 📁 ui.apps.structure/        # Repository structure definition
├── 📁 ui.config/                # OSGi configurations (author/publish)
├── 📁 ui.content/               # Sample content (pages, assets, experience fragments)
├── 📁 ui.frontend/              # Webpack + TypeScript + SCSS frontend
├── 📁 ui.tests/                 # Cypress UI tests
├── 📄 pom.xml                   # Parent POM
├── 📄 SETUP.md                  # This file
├── 📄 PORTFOLIO_PLAN.md         # Project plan & progress tracking
└── 📄 README.md                 # Original AEM archetype README
```

### Module Details

| Module | Packaging | Description |
|--------|-----------|-------------|
| `core` | `bundle` | Java services, Sling Models, business logic |
| `ui.apps` | `content-package` | Components, templates, clientlibs under `/apps` |
| `ui.content` | `content-package` | Sample pages, assets, experience fragments under `/content` |
| `ui.config` | `content-package` | OSGi configs under `/apps/portfoliosite/osgiconfig` |
| `ui.frontend` | `pom` | Webpack build → outputs to `ui.apps` clientlibs |
| `all` | `content-package` | Embeds all packages for single deployment |
| `dispatcher` | `pom` | Apache/Dispatcher config for CDN/caching |
| `it.tests` | `pom` | Server-side integration tests |
| `ui.tests` | `pom` | Cypress browser-based UI tests |

---

## 💻 Development Workflow

### Frontend Development (Recommended)

```bash
cd ui.frontend

# Install dependencies (first time)
npm ci

# Start dev server with hot reload
npm start
# → Opens http://localhost:8080 with webpack-dev-server

# Or use AEM sync for live reload in AEM
npm run watch
# → Starts: webpack-dev-server + chokidar + aemsync
```

**Workflow:**
1. Edit `.ts`/`.scss` files in `ui.frontend/src/main/webpack/site/`
2. Changes auto-compile & sync to `ui.apps/src/main/content/jcr_root/apps/ponsportfolio/clientlibs/`
3. Refresh AEM page to see changes

### Backend Development

```bash
# Build only core bundle
mvn clean install -pl core -PautoInstallBundle

# Deploy single content package
mvn clean install -pl ui.apps -PautoInstallPackage
```

### Full Stack Development

```bash
# Build everything & deploy to local AEM
mvn clean install -PautoInstallSinglePackage
```

---

## 🎨 Portfolio Components

### Available Components (`ui.apps/src/main/content/jcr_root/apps/ponsportfolio/components/`)

| Component | Path | Sling Model | Description |
|-----------|------|-------------|-------------|
| **Hero** | `hero/` | `HeroModel` | Full-screen intro with name, title, CTA, social links |
| **About** | `about/` | `AboutModel` | Bio, skills tags, profile image, resume link |
| **Experience** | `experience/` | `ExperienceModel` | Timeline of work experience |
| **Projects** | `projects/` | `ProjectModel` | Project cards with images, tech stack, links |
| **Blog** | `blog/` | `BlogModel` | Article cards with categories, dates, read time |
| **Contact** | `contact/` | `ContactModel` | Form + contact info + social links |
| **Navigation** | `navigation/` | Core Component | Header navigation with theme toggle |
| **Container** | `container/` | Core Component | Responsive grid layout |

### Component Development

1. **Java Model** → `core/src/main/java/com/ponsportfolio/ponsportfolio/core/models/`
2. **HTL Template** → `ui.apps/.../components/<name>/<name>.html`
3. **Styles** → `ui.frontend/src/main/webpack/site/components/_<name>.scss`
4. **Register** → Add import in `ui.frontend/src/main/webpack/site/main.ts`

---

## 🌗 Theme System

### Dark/Light Mode Toggle
- **Location**: `ui.frontend/src/main/webpack/site/scripts/theme-toggle.ts`
- **Persistence**: localStorage + system preference detection
- **CSS Variables**: Defined in `_variables.scss`

### Customizing Colors
Edit `ui.frontend/src/main/webpack/site/_variables.scss`:

```scss
// Light mode (default)
$color-primary:         #2563EB;  // Blue-600
$color-bg-primary:      #FFFFFF;
$color-text-primary:    #0F172A;

// Dark mode overrides
[data-theme="dark"] {
  --color-primary:      #3B82F6;  // Blue-500
  --color-bg-primary:   #0F172A;
  --color-text-primary: #F8FAFC;
}
```

---

## 📦 Building & Deployment

### Local Development Profiles

| Profile | Command | Description |
|---------|---------|-------------|
| `autoInstallSinglePackage` | `mvn clean install -PautoInstallSinglePackage` | Deploys `all` package to author (port 4502) |
| `autoInstallSinglePackagePublish` | `mvn clean install -PautoInstallSinglePackagePublish` | Deploys to publish (port 4503) |
| `autoInstallBundle` | `mvn clean install -pl core -PautoInstallBundle` | Deploys only OSGi bundle |
| `autoInstallPackage` | `mvn clean install -pl ui.apps -PautoInstallPackage` | Deploys only ui.apps package |

### Frontend-Only Build
```bash
cd ui.frontend
npm run prod  # Production build
npm run dev   # Development build
```

### Dispatcher Validation
```bash
cd dispatcher
./bin/validate.sh src
```

---

## ☁️ Cloud Manager Deployment

### Pipeline Configuration
1. **Full Stack Pipeline** → Deploys `all` package
2. **Custom Functional Testing** → Runs `it.tests`
3. **Custom UI Testing** → Runs `ui.tests` (Cypress)

### Required Cloud Manager Settings
- **Java Version**: Defined in `.cloudmanager/java-version` (currently **21**)
- **Maven Version**: 3.9+
- **Node Version**: 24.11.0 (configured in root `pom.xml`)

### Environment Variables
Set in Cloud Manager pipeline variables:
| Variable | Description |
|----------|-------------|
| `AEM_AUTHOR_URL` | Author environment URL |
| `AEM_PUBLISH_URL` | Publish environment URL |
| `PIPELINE_CREDENTIALS` | Service account credentials |

---

## 🧪 Testing

### Unit Tests (Core)
```bash
mvn test -pl core
```

### Integration Tests
```bash
# Run against local AEM
mvn verify -pl it.tests -PintegrationTests
```

### UI Tests (Cypress)
```bash
cd ui.tests
npm ci
npm run test:open    # Interactive mode
npm run test:headless # CI mode
```

---

## 🔧 Configuration

### OSGi Configurations (`ui.config/`)
```
ui.config/src/main/content/jcr_root/apps/portfoliosite/osgiconfig/
├── config/              # Common configs
├── config.author/       # Author-only configs
└── config.publish/      # Publish-only configs
```

Key configurations:
- **Log Manager** - Logging levels
- **Repository Initializer** - Repoinit scripts for users/groups/ACLs
- **Core Components** - Table of Contents servlet config

### Maven Settings (`~/.m2/settings.xml`)
Required for Adobe Maven repository:
```xml
<servers>
  <server>
    <id>adobe-public</id>
    <username>${env.ADOBE_MAVEN_USERNAME}</username>
    <password>${env.ADOBE_MAVEN_PASSWORD}</password>
  </server>
</servers>
<profiles>
  <profile>
    <id>adobe-public</id>
    <repositories>
      <repository>
        <id>adobe-public</id>
        <url>https://repo.adobe.com/nexus/content/groups/public/</url>
      </repository>
    </repositories>
  </profile>
</profiles>
<activeProfiles>
  <activeProfile>adobe-public</activeProfile>
</activeProfiles>
```

---

## 📝 Content Authoring

### Page Structure
```
/content/portfoliosite/us/en/
├── .content.xml          # Page properties
└── _jcr_content/
    └── root/
        └── container/    # Responsive grid
            ├── hero
            ├── about
            ├── experience
            ├── projects
            ├── blog
            └── contact
```

### Editing Content
1. Open **Editor**: http://localhost:4502/editor.html/content/portfoliosite/us/en.html
2. Click component → **Configure** (wrench icon)
3. Edit dialog fields → **Done**
4. **Publish** via Page Properties → **Publish Page**

### Adding Assets
- Upload images to `/content/dam/ponsportfolio/` via Assets console
- Reference in component dialogs via Path Browser

---

## 🐛 Troubleshooting

### Common Issues

| Issue | Solution |
|-------|----------|
| **Node version mismatch** | Delete `ui.frontend/node_modules` & `package-lock.json`, run `npm ci` |
| **Frontend build fails** | Run `mvn clean install -pl ui.frontend` to force fresh Node install |
| **AEM not starting** | Check Java 21 is default: `java -version` |
| **Package not deploying** | Verify AEM is running: `curl -u admin:admin http://localhost:4502/system/health` |
| **Styles not updating** | Clear browser cache, or use `?nocache=true` in URL |
| **Clientlib not found** | Rebuild: `mvn clean install -pl ui.apps,ui.frontend` |

### Debug Commands
```bash
# Check Maven dependencies
mvn dependency:tree -pl core

# Validate Dispatcher config
cd dispatcher && ./bin/validate.sh src

# View AEM logs
tail -f ~/aem-sdk/author/crx-quickstart/logs/error.log

# Check OSGi console
open http://localhost:4502/system/console/bundles
```

---

## 📚 Key Resources

| Resource | Link |
|----------|------|
| AEM as a Cloud Service Docs | https://experienceleague.adobe.com/docs/experience-manager-cloud-service.html |
| Core Components Reference | https://experienceleague.adobe.com/docs/experience-manager-core-components/using/introduction.html |
| HTL Specification | https://experienceleague.adobe.com/docs/experience-manager-htl/content/getting-started.html |
| Sling Models | https://sling.apache.org/documentation/bundles/models.html |
| AEM Project Archetype | https://github.com/adobe/aem-project-archetype |
| Dispatcher Tools | https://experienceleague.adobe.com/docs/experience-manager-cloud-service/content/implementing/content-delivery/validation-debug.html |

---

## 📄 License

Apache License 2.0 - See [LICENSE](LICENSE) for details.

---

## 👤 Author

**Purna sai kiran Ponnam**  
- GitHub: [@ponsportfolio](https://github.com/ponsportfolio)  
- LinkedIn: [ponsportfolio](https://linkedin.com/in/ponsportfolio)  
- Email: hello@ponsportfolio.com

---

*Last updated: December 2024*
