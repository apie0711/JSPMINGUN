"use strict";
var siteMenu = document.getElementById("mobile-menu");
var siteSearch = document.getElementById("search-panel");
var siteMenuToggle = document.getElementById("menu-toggle");
var siteSearchToggle = document.getElementById("search-toggle");
function showNavigationPanel(panel, toggle, open) {
  panel.hidden = !open;
  toggle.setAttribute("aria-expanded", String(open));
}
siteMenuToggle.addEventListener("click", function () {
  showNavigationPanel(siteSearch, siteSearchToggle, false);
  showNavigationPanel(siteMenu, siteMenuToggle, siteMenu.hidden);
});
siteSearchToggle.addEventListener("click", function () {
  showNavigationPanel(siteMenu, siteMenuToggle, false);
  showNavigationPanel(siteSearch, siteSearchToggle, siteSearch.hidden);
  if (!siteSearch.hidden) document.getElementById("search-input").focus();
});
document.addEventListener("keydown", function (event) {
  if (event.key !== "Escape") return;
  if (!siteSearch.hidden) {
    showNavigationPanel(siteSearch, siteSearchToggle, false);
    siteSearchToggle.focus();
  } else if (!siteMenu.hidden) {
    showNavigationPanel(siteMenu, siteMenuToggle, false);
    siteMenuToggle.focus();
  }
});
function updateCartBadge(count) {
  var badge = document.getElementById("cart-badge");
  badge.textContent = count;
  badge.hidden = count === 0;
}
if (!document.body.dataset.page) {
  fetch(document.body.dataset.context + "/api/cart.jsp")
    .then(function (response) {
      return response.ok ? response.json() : {};
    })
    .then(function (cart) {
      return updateCartBadge(
        Object.values(cart).reduce(function (sum, n) {
          return sum + n;
        }, 0)
      );
    })
    .catch(function () {});
}
