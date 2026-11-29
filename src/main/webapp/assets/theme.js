"use strict";

(function () {
  var root = document.documentElement;
  var key = "moebox-theme";
  function applyTheme(theme) {
    root.dataset.theme = theme;
    document.querySelectorAll("[data-theme-toggle]").forEach(function (button) {
      button.setAttribute("aria-pressed", String(theme === "dark"));
    });
  }
  try {
    if (localStorage.getItem(key) === "dark") root.dataset.theme = "dark";
  } catch (error) {
    // The page can still switch themes when browser storage is unavailable.
  }
  document.addEventListener("DOMContentLoaded", function () {
    applyTheme(root.dataset.theme === "dark" ? "dark" : "light");
    document.querySelectorAll("[data-theme-toggle]").forEach(function (button) {
      button.addEventListener("click", function () {
        var theme = root.dataset.theme === "dark" ? "light" : "dark";
        applyTheme(theme);
        try { localStorage.setItem(key, theme); } catch (error) {}
      });
    });
  });
})();
