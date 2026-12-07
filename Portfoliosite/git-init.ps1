# Git initialization script for portfoliosite

# Initialize git repository
git init

# Set default branch to main
git branch -M main

# Add all files
git add -A

# Commit initial commit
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

# Show status
git status
git log --oneline -3