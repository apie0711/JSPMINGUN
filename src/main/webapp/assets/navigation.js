'use strict';

const siteMenu = document.getElementById('mobile-menu');
const siteSearch = document.getElementById('search-panel');
const siteMenuToggle = document.getElementById('menu-toggle');
const siteSearchToggle = document.getElementById('search-toggle');

function showNavigationPanel(panel, toggle, open) {
  panel.hidden = !open;
  toggle.setAttribute('aria-expanded', String(open));
}
siteMenuToggle.addEventListener('click', () => {
  showNavigationPanel(siteSearch, siteSearchToggle, false);
  showNavigationPanel(siteMenu, siteMenuToggle, siteMenu.hidden);
});
siteSearchToggle.addEventListener('click', () => {
  showNavigationPanel(siteMenu, siteMenuToggle, false);
  showNavigationPanel(siteSearch, siteSearchToggle, siteSearch.hidden);
  if (!siteSearch.hidden) document.getElementById('search-input').focus();
});
document.addEventListener('keydown', (event) => {
  if (event.key !== 'Escape') return;
  if (!siteSearch.hidden) {
    showNavigationPanel(siteSearch, siteSearchToggle, false);
    siteSearchToggle.focus();
  } else if (!siteMenu.hidden) {
    showNavigationPanel(siteMenu, siteMenuToggle, false);
    siteMenuToggle.focus();
  }
});

function updateCartBadge(count) {
  const badge = document.getElementById('cart-badge');
  badge.textContent = count;
  badge.hidden = count === 0;
}
if (!document.body.dataset.page) {
  fetch(document.body.dataset.context + '/api/cart.jsp')
    .then((response) => response.ok ? response.json() : {})
    .then((cart) => updateCartBadge(Object.values(cart).reduce((sum, n) => sum + n, 0)))
    .catch(() => {});
}
