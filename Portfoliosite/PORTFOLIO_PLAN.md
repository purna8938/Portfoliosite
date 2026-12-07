# Portfolio Site Setup Plan for "Purna sai kiran Ponnam"

## Overview
Transform the existing AEM project into a modern portfolio website with:
- Hero, About, Experience, Projects, Blog, Contact sections
- Dark/Light theme toggle
- Responsive design
- AEM best practices

## Phase 1: Project Configuration
- [ ] Update pom.xml: groupId, artifactId, componentGroupName
- [ ] Update core module pom.xml
- [ ] Update ui.apps module pom.xml
- [ ] Update ui.frontend module pom.xml and package.json
- [ ] Update ui.content module pom.xml

## Phase 2: Custom Portfolio Components
Create new components in ui.apps/src/main/content/jcr_root/apps/ponsportfolio/components/:
- [ ] **Hero** - Full-screen intro with name, title, CTA, social links
- [ ] **About** - Bio, skills, profile image
- [ ] **Experience** - Timeline of work experience
- [ ] **Projects** - Project cards with images, tech stack, links
- [ ] **Blog** - Article cards with categories, dates
- [ ] **Contact** - Form + contact info + social links
- [ ] **Navigation** - Custom nav with theme toggle
- [ ] **Footer** - Copyright, social links, back to top

## Phase 3: Sling Models (Core Module)
Create Java models in core/src/main/java/com/ponsportfolio/core/models/:
- [ ] HeroModel
- [ ] AboutModel
- [ ] ExperienceModel
- [ ] ProjectModel
- [ ] BlogModel
- [ ] ContactModel

## Phase 4: Templates & Page Structure
- [ ] Create portfolio page template in ui.content
- [ ] Update page component to use new structure
- [ ] Create experience fragments for header/footer
- [ ] Set up navigation structure

## Phase 5: Frontend Styling (ui.frontend)
- [ ] Update _variables.scss with portfolio color scheme
- [ ] Create component SCSS files
- [ ] Implement dark/light theme CSS variables
- [ ] Add theme toggle JavaScript
- [ ] Responsive breakpoints
- [ ] Animations/transitions

## Phase 6: Content Setup
- [ ] Create site root page
- [ ] Create home page with all sections
- [ ] Add sample content for each section
- [ ] Configure navigation
- [ ] Set up experience fragments

## Phase 7: Theme Toggle Implementation
- [ ] CSS custom properties for themes
- [ ] JavaScript toggle with localStorage persistence
- [ ] System preference detection
- [ ] Smooth transitions

## Color Scheme (Customizable)
- Primary: #2563EB (Blue-600)
- Secondary: #0EA5E9 (Sky-500)
- Accent: #F59E0B (Amber-500)
- Dark bg: #0F172A (Slate-950)
- Dark surface: #1E293B (Slate-800)
- Light bg: #FFFFFF
- Light surface: #F8FAFC (Slate-50)