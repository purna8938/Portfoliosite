
// Stylesheets
import "./main.scss";

// Javascript or Typescript
import { initThemeToggle } from "./scripts/theme-toggle";

// Initialize theme toggle on DOM ready
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initThemeToggle);
} else {
  initThemeToggle();
}
