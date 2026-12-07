# Clean Project Structure

This document defines the **correct** project structure for the Purna sai kiran Ponnam Portfolio AEM project.

---

## ✅ Correct Structure (What Should Exist)

```
portfoliosite/
├── .cloudmanager/              # Cloud Manager configuration
│   └── java-version            # Java version for pipelines (21)
├── .github/                    # GitHub workflows (if any)
├── all/                        # Combined deployment package
│   ├── pom.xml
│   └── src/main/content/jcr_root/
├── core/                       # Java OSGi Bundle
│   ├── pom.xml
│   └── src/
│       ├── main/
│       │   ├── java/
│       │   │   └── com/ponsportfolio/ponsportfolio/core/
│       │   │       ├── models/          # Sling Models (Hero, About, Experience, Project, Blog, Contact)
│       │   │       ├── services/        # OSGi Services
│       │   │       └── servlets/        # Servlets
│       │   └── resources/
│       │       └── META-INF/
│       │           └── vault/
│       └── test/
│           └── java/
├── dispatcher/                 # Dispatcher/CDN Configuration
│   ├── pom.xml
│   ├── src/
│   │   └── conf.d/
│   │       ├── available_vhosts/
│   │       ├── dispatcher_vhost.conf
│   │       ├── enabled_vhosts/
│   │       ├── filters/
│   │       ├── rewrites/
│   │       └── variables/
│   └── bin/validate.sh
├── it.tests/                   # Integration Tests
│   ├── pom.xml
│   └── src/
│       └── test/
│           └── java/
│               └── com/ponsportfolio/ponsportfolio/it/tests/
├── ui.apps/                    # AEM Components & Templates (/apps)
│   ├── pom.xml
│   └── src/
│       ├── main/
│       │   └── content/
│       │       └── jcr_root/
│       │           ├── apps/
│       │           │   ├── portfoliosite/          # Project-specific components
│       │           │   │   ├── components/
│       │           │   │   │   ├── page/           # Page component (extends Core)
│       │           │   │   │   └── container/      # Container component
│       │           │   │   ├── clientlibs/         # Client libraries
│       │           │   │   │   └── base/           # Base clientlib (ponsportfolio.base)
│       │           │   │   ├── templates/          # Page templates
│       │           │   │   └── osgiconfig/         # OSGi configs (if any)
│       │           │   └── ponsportfolio/          # Portfolio-specific components
│       │           │       └── components/
│       │           │           ├── hero/
│       │           │           ├── about/
│       │           │           ├── experience/
│       │           │           ├── projects/
│       │           │           ├── blog/
│       │           │           ├── contact/
│       │           │           └── navigation/
│       │           └── conf/
│       │               └── portfoliosite/
│       │                   └── settings/
│       │                       └── wcm/
│       │                           ├── templates/
│       │                           └── policies/
│       └── test/
│           └── content/
├── ui.apps.structure/          # Repository Structure Package
│   ├── pom.xml
│   └── src/
│       └── main/
│           └── content/
│               └── jcr_root/
│                   ├── apps/
│                   ├── conf/
│                   └── content/
├── ui.config/                  # OSGi Configurations
│   ├── pom.xml
│   └── src/
│       └── main/
│           └── content/
│               └── jcr_root/
│                   └── apps/
│                       └── portfoliosite/
│                           └── osgiconfig/
│                               ├── config/
│                               ├── config.author/
│                               └── config.publish/
├── ui.content/                 # Sample Content (/content, /content/dam)
│   ├── pom.xml
│   └── src/
│       └── main/
│           └── content/
│               └── jcr_root/
│                   ├── content/
│                   │   ├── portfoliosite/
│                   │   │   └── us/
│                   │   │       └── en/             # Home page
│                   │   │           ├── .content.xml
│                   │   │           └── _jcr_content/
│                   │   │               └── root/
│                   │   │                   └── container/
│                   │   │                       ├── hero/
│                   │   │                       ├── about/
│                   │   │                       ├── experience/
│                   │   │                       ├── projects/
│                   │   │                       ├── blog/
│                   │   │                       └── contact/
│                   │   ├── dam/
│                   │   │   └── ponsportfolio/      # Portfolio assets
│                   │   └── experience-fragments/
│                   │       └── portfoliosite/
│                   │           ├── header/
│                   │           └── footer/
│                   └── apps/
│                       └── portfoliosite/
├── ui.frontend/                # Frontend Build (Webpack + TypeScript + SCSS)
│   ├── pom.xml
│   ├── package.json
│   ├── webpack.common.js
│   ├── webpack.dev.js
│   ├── webpack.prod.js
│   ├── tsconfig.json
│   ├── .eslintrc.js
│   ├── .babelrc
│   └── src/
│       └── main/
│           └── webpack/
│               ├── site/
│               │   ├── main.ts                     # Entry point
│               │   ├── main.scss                   # Main stylesheet
│               │   ├── _variables.scss             # Design tokens (colors, spacing, breakpoints)
│               │   ├── _base.scss                  # Base styles
│               │   ├── _layout.scss                # Layout utilities
│               │   ├── _typography.scss            # Typography
│               │   ├── components/                 # Component styles
│               │   │   ├── _hero.scss
│               │   │   ├── _about.scss
│               │   │   ├── _experience.scss
│               │   │   ├── _projects.scss
│               │   │   ├── _blog.scss
│               │   │   ├── _contact.scss
│               │   │   ├── _theme-toggle.scss
│               │   │   └── _navigation.scss
│               │   └── scripts/                    # TypeScript modules
│               │       ├── theme-toggle.ts
│               │       └── navigation.ts
│               ├── static/
│               │   └── index.html                  # Dev server template
│               ├── resources/
│               │   ├── images/
│               │   └── fonts/
│               └── components/                     # Core component overrides
│                   ├── _button.scss
│                   ├── _image.scss
│                   ├── _text.scss
│                   └── ... (other core component styles)
├── ui.tests/                   # Cypress UI Tests
│   ├── pom.xml
│   ├── package.json
│   ├── cypress.config.ts
│   └── cypress/
│       ├── e2e/
│       ├── support/
│       └── fixtures/
├── SETUP.md                    # Setup & Development Guide
├── PROJECT_STRUCTURE.md        # This file
├── PORTFOLIO_PLAN.md           # Project Plan & Progress
├── README.md                   # Original AEM Archetype README
├── LICENSE                     # Apache License 2.0
├── AGENTS.md                   # Agent instructions
├── CLAUDE.md                   # Claude Code instructions
├── archetype.properties        # Archetype properties
└── pom.xml                     # Parent POM
```

---

## ❌ Directories to Remove (Artifacts from Previous Operations)

The following directories were created incorrectly (likely from a failed copy/extract operation with Windows paths containing colons). **These should be deleted:**

```
c:Usersppoor.geminiantigravityscratchportfoliositecoresrcmainjavacomponsportfolioponsportfoliocoremodels
c:Usersppoor.geminiantigravityscratchportfoliositecoresrctestjavacomponsportfolioponsportfoliocoremodels
c:Usersppoor.geminiantigravityscratchportfoliositecoresrctestjavacomponsportfolioponsportfoliocoretestcontext
c:Usersppoor.geminiantigravityscratchportfoliositeit.testssrcmainjavacomponsportfolioponsportfolioittests
c:Usersppoor.geminiantigravityscratchportfoliositeui.appssrcmaincontentjcr_rootappsponsportfolioclientlibsbase
c:Usersppoor.geminiantigravityscratchportfoliositeui.appssrcmaincontentjcr_rootappsponsportfoliocomponentsabout
c:Usersppoor.geminiantigravityscratchportfoliositeui.appssrcmaincontentjcr_rootappsponsportfoliocomponentsblog
c:Usersppoor.geminiantigravityscratchportfoliositeui.appssrcmaincontentjcr_rootappsponsportfoliocomponentscontact
c:Usersppoor.geminiantigravityscratchportfoliositeui.appssrcmaincontentjcr_rootappsponsportfoliocomponentscontainer
c:Usersppoor.geminiantigravityscratchportfoliositeui.appssrcmaincontentjcr_rootappsponsportfoliocomponentsexperience
c:Usersppoor.geminiantigravityscratchportfoliositeui.appssrcmaincontentjcr_rootappsponsportfoliocomponentshero
c:Usersppoor.geminiantigravityscratchportfoliositeui.appssrcmaincontentjcr_rootappsponsportfoliocomponentsnavigation
c:Usersppoor.geminiantigravityscratchportfoliositeui.appssrcmaincontentjcr_rootappsponsportfoliocomponentsprojects
c:Usersppoor.geminiantigravityscratchportfoliositeui.frontendsrcmainwebpacksitecomponents
c:Usersppoor.geminiantigravityscratchportfoliositeui.frontendsrcmainwebpacksitescripts
```

### Removal Command (Run from project root):
```powershell
# PowerShell (run as Administrator if needed)
Get-ChildItem | Where-Object { $_.Name -like "c:Users*" } | Remove-Item -Recurse -Force
```

```bash
# Git Bash / WSL
find . -maxdepth 1 -name "c:Users*" -type d -exec rm -rf {} +
```

> **Note**: These directories contain **no unique content** - they are duplicates of the proper module structures. The real source code is in the correctly named module directories (`core/`, `ui.apps/`, `ui.frontend/`, etc.).

---

## 🔍 Verification Checklist

After cleanup, verify the structure:

```bash
# Should show only these top-level directories:
ls -la
# all/  core/  dispatcher/  it.tests/  ui.apps/  ui.apps.structure/  ui.config/  ui.content/  ui.frontend/  ui.tests/

# Each module should have proper structure:
ls core/src/main/java/com/ponsportfolio/ponsportfolio/core/models/
# AboutModel.java  BlogModel.java  ContactModel.java  ExperienceModel.java  HeroModel.java  ProjectModel.java

ls ui.apps/src/main/content/jcr_root/apps/ponsportfolio/components/
# about/  blog/  contact/  container/  experience/  hero/  navigation/  projects/

ls ui.frontend/src/main/webpack/site/components/
# _about.scss  _blog.scss  _contact.scss  _experience.scss  _hero.scss  _navigation.scss  _projects.scss  _theme-toggle.scss
```

---

## 📦 Module Responsibilities

| Module | Responsibility | Output |
|--------|---------------|--------|
| **core** | Java business logic, Sling Models, OSGi Services | `core/target/ponsportfolio.core-*.jar` |
| **ui.apps** | Components, templates, clientlibs (from frontend) | `ui.apps/target/ponsportfolio.ui.apps-*.zip` |
| **ui.frontend** | Webpack build → CSS/JS → copies to ui.apps clientlibs | `ui.frontend/dist/clientlib-site/` |
| **ui.content** | Sample pages, assets, experience fragments | `ui.content/target/ponsportfolio.ui.content-*.zip` |
| **ui.config** | OSGi configurations (runmode-specific) | `ui.config/target/ponsportfolio.ui.config-*.zip` |
| **all** | Embeds all packages for single deployment | `all/target/ponsportfolio.all-*.zip` |
| **dispatcher** | Apache/Dispatcher config validation | Validated config for CDN |
| **it.tests** | Server-side integration tests | Test reports |
| **ui.tests** | Cypress browser-based UI tests | Test reports/screenshots |

---

## 🎯 Key Conventions

### Naming
- **Package prefix**: `com.ponsportfolio.ponsportfolio`
- **Component group**: `Pons Portfolio - Content`
- **Clientlib category**: `ponsportfolio.base`
- **Content path**: `/content/portfoliosite/us/en`
- **Asset path**: `/content/dam/ponsportfolio`

### File Organization
- **One component per directory** under `ui.apps/.../components/`
- **One SCSS file per component** under `ui.frontend/.../components/_<name>.scss`
- **One Sling Model per component** under `core/.../models/<Name>Model.java`
- **HTL template** named `<component>.html` in component directory

### Build Order (Maven Reactor)
```
1. core           (jar)
2. ui.frontend    (webpack → clientlibs copied to ui.apps)
3. ui.apps        (content-package with clientlibs)
4. ui.config      (content-package)
5. ui.content     (content-package)
6. ui.apps.structure (structure package)
7. all            (embeds all above)
8. dispatcher     (validated separately)
9. it.tests       (runs against deployed AEM)
10. ui.tests      (runs Cypress against deployed AEM)
```

---

## 📝 Maintenance

### Adding a New Component
1. Create Sling Model: `core/src/main/java/.../models/NewComponentModel.java`
2. Create HTL: `ui.apps/.../components/newcomponent/newcomponent.html`
3. Create SCSS: `ui.frontend/.../components/_newcomponent.scss`
4. Import SCSS in `ui.frontend/.../site/main.scss`
5. Add component to page template/policy if needed
6. Rebuild: `mvn clean install -pl core,ui.frontend,ui.apps`

### Updating Styles
1. Edit `ui.frontend/src/main/webpack/site/components/_<component>.scss`
2. For design tokens: edit `_variables.scss`
3. Test locally: `cd ui.frontend && npm run dev`
4. Build: `mvn clean install -pl ui.frontend,ui.apps`

---

*Last updated: December 2024*
