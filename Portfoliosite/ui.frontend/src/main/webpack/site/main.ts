
// Stylesheets
import "./main.scss";

// Components Styles
import "./components/hero";
import "./components/about";
import "./components/experience";
import "./components/projects";
import "./components/blog";
import "./components/contact";
import "./components/theme-toggle";

// Javascript or Typescript
import "./**/*.js";
import "./**/*.ts";
import '../components/**/*.js';

// Theme Toggle
import { initThemeToggle } from "./scripts/theme-toggle";

// Initialize theme toggle on DOM ready
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initThemeToggle);
} else {
  initThemeToggle();
}
