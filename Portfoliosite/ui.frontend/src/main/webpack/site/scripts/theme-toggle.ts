/**
 * Theme Toggle Module
 * Handles dark/light theme switching with localStorage persistence
 * and system preference detection
 */

type Theme = 'light' | 'dark';

const THEME_KEY = 'pons-portfolio-theme';
const THEME_ATTR = 'data-theme';

/**
 * Get the stored theme preference or detect system preference
 */
function getInitialTheme(): Theme {
  // Check localStorage first
  const stored = localStorage.getItem(THEME_KEY) as Theme | null;
  if (stored === 'light' || stored === 'dark') {
    return stored;
  }

  // Fall back to system preference
  if (window.matchMedia('(prefers-color-scheme: dark)').matches) {
    return 'dark';
  }

  return 'light';
}

/**
 * Apply theme to document
 */
function applyTheme(theme: Theme): void {
  document.documentElement.setAttribute(THEME_ATTR, theme);
  localStorage.setItem(THEME_KEY, theme);

  // Dispatch custom event for other modules to listen
  window.dispatchEvent(new CustomEvent('themechange', { detail: { theme } }));
}

/**
 * Toggle theme between light and dark
 */
function toggleTheme(): void {
  const currentTheme = document.documentElement.getAttribute(THEME_ATTR) as Theme;
  const newTheme = currentTheme === 'dark' ? 'light' : 'dark';
  applyTheme(newTheme);
}

/**
 * Initialize theme toggle
 */
export function initThemeToggle(): void {
  // Apply initial theme immediately to prevent flash
  const initialTheme = getInitialTheme();
  applyTheme(initialTheme);

  // Create toggle button
  createToggleButton();

  // Listen for system theme changes
  const mediaQuery = window.matchMedia('(prefers-color-scheme: dark)');
  mediaQuery.addEventListener('change', (e) => {
    // Only auto-switch if user hasn't set a preference
    if (!localStorage.getItem(THEME_KEY)) {
      applyTheme(e.matches ? 'dark' : 'light');
      updateToggleButton(e.matches ? 'dark' : 'light');
    }
  });

  // Listen for theme changes from other tabs
  window.addEventListener('storage', (e) => {
    if (e.key === THEME_KEY && e.newValue) {
      applyTheme(e.newValue as Theme);
      updateToggleButton(e.newValue as Theme);
    }
  });
}

/**
 * Create theme toggle button
 */
function createToggleButton(): void {
  // Check if button already exists
  if (document.getElementById('theme-toggle')) return;

  const button = document.createElement('button');
  button.id = 'theme-toggle';
  button.type = 'button';
  button.setAttribute('aria-label', 'Toggle theme');
  button.setAttribute('aria-pressed', 'false');
  button.className = 'theme-toggle';
  button.innerHTML = `
    <svg class="theme-toggle__icon theme-toggle__icon--sun" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
      <circle cx="12" cy="12" r="5"/>
      <line x1="12" y1="1" x2="12" y2="3"/>
      <line x1="12" y1="21" x2="12" y2="23"/>
      <line x1="4.22" y1="4.22" x2="5.64" y2="5.64"/>
      <line x1="18.36" y1="18.36" x2="19.78" y2="19.78"/>
      <line x1="1" y1="12" x2="3" y2="12"/>
      <line x1="21" y1="12" x2="23" y2="12"/>
      <line x1="4.22" y1="19.78" x2="5.64" y2="18.36"/>
      <line x1="18.36" y1="5.64" x2="19.78" y2="4.22"/>
    </svg>
    <svg class="theme-toggle__icon theme-toggle__icon--moon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
      <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/>
    </svg>
  `;

  // Add click handler
  button.addEventListener('click', () => {
    toggleTheme();
    updateToggleButton();
  });

  // Add keyboard support
  button.addEventListener('keydown', (e) => {
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault();
      toggleTheme();
      updateToggleButton();
    }
  });

  // Insert into navigation or header
  const header = document.querySelector('header, .header, nav, .nav, [role="banner"]');
  if (header) {
    // Try to find a nav container or append to header
    const nav = header.querySelector('nav, .nav, .navigation, [role="navigation"]') || header;
    nav.appendChild(button);
  } else {
    // Fallback: append to body
    document.body.appendChild(button);
  }

  // Initial update
  updateToggleButton();
}

/**
 * Update toggle button appearance based on current theme
 */
function updateToggleButton(theme?: Theme): void {
  const button = document.getElementById('theme-toggle');
  if (!button) return;

  const currentTheme = theme || document.documentElement.getAttribute(THEME_ATTR) as Theme;
  const isDark = currentTheme === 'dark';

  button.setAttribute('aria-pressed', String(isDark));
  button.setAttribute('aria-label', isDark ? 'Switch to light mode' : 'Switch to dark mode');

  // The CSS will handle showing/hiding icons based on [data-theme]
}