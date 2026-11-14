(function () {
  const root = document.documentElement;
  const STORAGE_KEY = "forge-theme";
  const THEMES = ["dark", "light"];
  const DEFAULT_THEME = "dark";

  const readSaved = () => {
    try {
      const saved = localStorage.getItem(STORAGE_KEY);
      return THEMES.includes(saved) ? saved : DEFAULT_THEME;
    } catch (error) {
      return DEFAULT_THEME;
    }
  };

  const save = (theme) => {
    try {
      localStorage.setItem(STORAGE_KEY, theme);
    } catch (error) {
      // Storage can be blocked (private mode); the toggle still works for this page view.
    }
  };

  // The toggle is a "Dark mode" switch, so it is pressed while the dark theme is on.
  const syncToggles = () => {
    const isDark = root.getAttribute("data-bs-theme") === "dark";

    document.querySelectorAll("[data-theme-toggle]").forEach((toggle) => {
      toggle.setAttribute("aria-pressed", String(isDark));
    });
  };

  // Runs in <head> so the saved theme is applied before the page is drawn.
  root.setAttribute("data-bs-theme", readSaved());
  document.addEventListener("DOMContentLoaded", syncToggles);

  document.addEventListener("click", (event) => {
    if (!event.target.closest("[data-theme-toggle]")) {
      return;
    }

    const next = root.getAttribute("data-bs-theme") === "dark" ? "light" : "dark";

    root.setAttribute("data-bs-theme", next);
    save(next);
    syncToggles();
  });
})();
