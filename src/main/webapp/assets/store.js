'use strict';

const byId = (id) => document.getElementById(id);
const context = document.body.dataset.context;
const cards = [...document.querySelectorAll('[data-product-id]')];
const products = new Map(cards.map((card) => [Number(card.dataset.productId), card.dataset]));
const money = new Intl.NumberFormat('ko-KR');

async function request(resource, { method = 'GET', body, key, id } = {}) {
  const endpoint = context + '/api/' + resource + '.jsp';
  const url = id ? endpoint + '?id=' + encodeURIComponent(id) : endpoint;
  const headers = { Accept: 'application/json' };
  if (body) headers['Content-Type'] = 'application/json';
  if (key) headers['X-Admin-Key'] = key;

  const response = await fetch(url, {
    method,
    headers,
    body: body ? JSON.stringify(body) : undefined,
  });
  const data = await response.json().catch(() => null);
  if (!response.ok || data === null) {
    throw new Error(data?.error || '요청을 처리할 수 없어요.');
  }
  return data;
}

const menu = byId('mobile-menu');
const menuToggle = byId('menu-toggle');
const search = byId('search-panel');
const searchToggle = byId('search-toggle');
const searchInput = byId('search-input');
const searchHeading = byId('product-heading');
const productStatus = byId('product-status');
let category = '';

function setPanel(panel, button, open) {
  panel.hidden = !open;
  button.setAttribute('aria-expanded', String(open));
}

menuToggle.addEventListener('click', () => setPanel(menu, menuToggle, menu.hidden));
menu.querySelectorAll('a').forEach((link) => {
  link.addEventListener('click', () => setPanel(menu, menuToggle, false));
});
searchToggle.addEventListener('click', () => {
  setPanel(search, searchToggle, search.hidden);
  if (!search.hidden) searchInput.focus();
});
byId('search-close').addEventListener('click', () => {
  setPanel(search, searchToggle, false);
  searchToggle.focus();
});

function filterProducts() {
  const query = searchInput.value.trim().toLocaleLowerCase('ko-KR');
  let count = 0;
  for (const card of cards) {
    const { name, kind } = card.dataset;
    const categoryMatches = !category || kind === category
      || (category === '패션 · 잡화' && ['키링', '데스크 매트'].includes(kind));
    card.hidden = !categoryMatches || !(name + ' ' + kind).toLocaleLowerCase('ko-KR').includes(query);
    if (!card.hidden) count++;
  }
  searchHeading.textContent = query ? '검색 결과' : category || '새로 들어왔어요';
  productStatus.hidden = count > 0;
}

function showProducts() {
  byId('new').scrollIntoView();
}

searchInput.addEventListener('input', () => {
  category = '';
  filterProducts();
});
searchInput.addEventListener('keydown', (event) => {
  if (event.key === 'Enter') {
    setPanel(search, searchToggle, false);
    showProducts();
  }
});
document.querySelectorAll('[data-category]').forEach((button) => {
  button.addEventListener('click', () => {
    category = button.dataset.category;
    searchInput.value = '';
    filterProducts();
    showProducts();
  });
});
document.querySelectorAll('[data-like]').forEach((button) => {
  button.addEventListener('click', () => {
    const liked = button.getAttribute('aria-pressed') === 'true';
    button.setAttribute('aria-pressed', String(!liked));
    button.setAttribute('aria-label', liked ? '찜하기' : '찜 취소');
  });
});

let toastTimer;
function announce(message) {
  const toast = byId('toast');
  toast.textContent = message;
  toast.classList.add('is-visible');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => toast.classList.remove('is-visible'), 1800);
}

const cartPanel = byId('cart-panel');
const cartLines = byId('cart-lines');
const cartToggle = byId('cart-toggle');
const cartClose = byId('cart-close');
let cartQueue = Promise.resolve();

function drawCart(cart) {
  const fragment = document.createDocumentFragment();
  let count = 0;
  let total = 0;
  for (const [id, quantity] of Object.entries(cart)) {
    const product = products.get(Number(id));
    if (!product) continue;
    count += quantity;
    total += Number(product.price) * quantity;

    const line = byId('cart-template').content.cloneNode(true);
    const image = line.querySelector('[data-cart-image]');
    image.src = context + '/assets/neon-heroes.png';
    image.style.objectPosition = product.pos;
    line.querySelector('[data-cart-kind]').textContent = product.kind;
    line.querySelector('[data-cart-name]').textContent = product.name;
    line.querySelector('[data-cart-price]').textContent = money.format(product.price) + '원';
    line.querySelector('[data-cart-quantity]').textContent = quantity;
    line.querySelectorAll('[data-change]').forEach((button) => {
      button.dataset.cartId = id;
    });
    fragment.append(line);
  }
  if (!count) {
    fragment.append(byId('empty-cart-template').content.cloneNode(true));
  }
  cartLines.replaceChildren(fragment);
  byId('cart-count').textContent = count;
  const badge = byId('cart-badge');
  badge.hidden = count === 0;
  badge.textContent = count;
  byId('cart-total').textContent = money.format(total) + '원';
}

function queueCart(body, showMessage = false) {
  cartQueue = cartQueue.then(async () => {
    const cart = await request('cart', { method: body ? 'POST' : 'GET', body });
    drawCart(cart);
    if (showMessage) announce('상품을 장바구니에 담았어요');
  }).catch((error) => {
    if (body || !cartPanel.hidden) announce(error.message);
  });
}

document.querySelectorAll('[data-add]').forEach((button) => {
  button.addEventListener('click', () => {
    queueCart({ id: Number(button.closest('[data-product-id]').dataset.productId), change: 1 }, true);
  });
});
cartLines.addEventListener('click', (event) => {
  const button = event.target.closest('[data-change]');
  if (button) queueCart({ id: Number(button.dataset.cartId), change: Number(button.dataset.change) });
});

function hideCart() {
  cartPanel.hidden = true;
  cartToggle.focus();
}
cartToggle.addEventListener('click', () => {
  cartPanel.hidden = false;
  cartClose.focus();
  queueCart();
});
byId('cart-backdrop').addEventListener('click', hideCart);
cartClose.addEventListener('click', hideCart);
queueCart();

const account = byId('account');
const accountForm = byId('account-form');
const accountTabs = [...account.querySelectorAll('[data-account-tab]')];
const accountError = byId('account-error');
const accountSubmit = byId('account-submit');
let accountMode = 'login';
let accountOpener;

function showAccountEmail(email) {
  const signedIn = Boolean(email);
  byId('account-email').textContent = email;
  byId('account-signed-in').hidden = !signedIn;
  accountTabs[0].parentElement.hidden = signedIn;
  accountForm.hidden = signedIn;
  document.querySelector('header button[data-open-account]').setAttribute('aria-label', signedIn ? '내 계정' : '로그인');
}

function setAccountTab(mode) {
  accountMode = mode;
  const signingUp = mode === 'signup';
  accountTabs.forEach((tab) => tab.classList.toggle('active', tab.dataset.accountTab === mode));
  byId('confirmation-row').hidden = !signingUp;
  accountForm.elements.confirmation.required = signingUp;
  accountForm.elements.password.autocomplete = signingUp ? 'new-password' : 'current-password';
  accountSubmit.textContent = signingUp ? '회원가입 완료' : '로그인';
  accountError.textContent = '';
}

function closeAccount() {
  account.hidden = true;
  accountOpener?.focus();
}
document.querySelectorAll('[data-open-account]').forEach((button) => {
  button.addEventListener('click', async () => {
    accountOpener = button;
    setPanel(menu, menuToggle, false);
    account.hidden = false;
    accountError.textContent = '';
    byId('account-close').focus();
    try {
      const { email } = await request('account');
      showAccountEmail(email);
    } catch (error) {
      accountError.textContent = error.message;
    }
  });
});
byId('account-close').addEventListener('click', closeAccount);
account.addEventListener('click', (event) => {
  if (event.target === account) closeAccount();
});
accountTabs.forEach((tab) => tab.addEventListener('click', () => setAccountTab(tab.dataset.accountTab)));
accountForm.addEventListener('submit', async (event) => {
  event.preventDefault();
  const { email, password, confirmation } = Object.fromEntries(new FormData(accountForm));
  if (accountMode === 'signup' && password !== confirmation) {
    accountError.textContent = '비밀번호가 일치하지 않아요.';
    return;
  }
  accountSubmit.disabled = true;
  accountError.textContent = '';
  const action = accountMode;
  try {
    await cartQueue;
    const result = await request('account', { method: 'POST', body: { action, email, password } });
    showAccountEmail(result.email);
    accountForm.reset();
    if (resumeCommunity()) return;
    closeAccount();
    announce(action === 'signup' ? '가입을 완료했어요' : '로그인했어요');
  } catch (error) {
    accountError.textContent = error.message;
  } finally {
    accountSubmit.disabled = false;
  }
});
byId('account-logout').addEventListener('click', async (event) => {
  const button = event.currentTarget;
  button.disabled = true;
  try {
    await cartQueue;
    await request('account', { method: 'POST', body: { action: 'logout' } });
    showAccountEmail('');
    drawCart({});
    closeAccount();
    announce('로그아웃했어요');
  } catch (error) {
    accountError.textContent = error.message;
  } finally {
    button.disabled = false;
  }
});
document.addEventListener('keydown', (event) => {
  if (event.key !== 'Escape') return;
  if (!account.hidden) closeAccount();
  else if (!cartPanel.hidden) hideCart();
  else if (!search.hidden) setPanel(search, searchToggle, false);
  else if (!menu.hidden) setPanel(menu, menuToggle, false);
});

const admin = byId('admin');
const adminForm = byId('admin-form');
const adminStatus = byId('admin-status');
const adminCancel = byId('admin-cancel');
const adminSave = byId('admin-save');
let adminBusy = false;

function editProduct(id) {
  const product = products.get(id);
  const form = adminForm.elements;
  form.id.value = id || '0';
  form.namedItem('name').value = product?.name || '';
  form.kind.value = product?.kind || '';
  form.price.value = product?.price || '';
  form.oldPrice.value = id ? document.querySelector('[data-admin-id="' + id + '"]').dataset.oldPrice || '' : '';
  adminSave.textContent = id ? '수정 저장' : '상품 등록';
  adminCancel.hidden = !id;
  adminStatus.textContent = '';
}

async function mutateProduct(method, body, id) {
  if (adminBusy) return;
  const key = adminForm.elements.key.value.trim();
  if (!key) {
    adminStatus.textContent = '관리자 키를 입력해주세요.';
    adminForm.elements.key.focus();
    return;
  }
  adminBusy = true;
  adminSave.disabled = true;
  try {
    await request('products', { method, body, key, id });
    sessionStorage.setItem('moebox-admin-status', '상품 정보를 저장했어요.');
    window.location.hash = 'admin';
    window.location.reload();
  } catch (error) {
    adminStatus.textContent = error.message;
    adminBusy = false;
    adminSave.disabled = false;
  }
}

adminForm.addEventListener('submit', (event) => {
  event.preventDefault();
  const form = Object.fromEntries(new FormData(adminForm));
  const id = Number(form.id);
  const body = { id, name: form.name, kind: form.kind, price: Number(form.price), oldPrice: Number(form.oldPrice) };
  void mutateProduct(id ? 'PUT' : 'POST', body);
});
adminCancel.addEventListener('click', () => editProduct(0));
admin.addEventListener('click', (event) => {
  const button = event.target.closest('[data-edit], [data-delete]');
  if (!button || adminBusy) return;
  const id = Number(button.closest('[data-admin-id]').dataset.adminId);
  if (button.hasAttribute('data-edit')) {
    editProduct(id);
    adminForm.elements.namedItem('name').focus();
  } else if (window.confirm(products.get(id).name + ' 상품을 삭제할까요?')) {
    void mutateProduct('DELETE', undefined, id);
  }
});
if (window.location.hash === '#admin') {
  admin.open = true;
  adminStatus.textContent = sessionStorage.getItem('moebox-admin-status') || '';
  sessionStorage.removeItem('moebox-admin-status');
}

function resumeCommunity() {
  const query = new URLSearchParams(location.search);
  if (query.get('return') !== 'community') return false;
  const id = query.get('id');
  const kind = query.get('kind') === 'review' ? 'review' : 'topic';
  location.assign(context + '/community.jsp?' + (id && /^[1-9][0-9]*$/.test(id) ? 'id=' + id : 'kind=' + kind));
  return true;
}

if (location.hash === '#login') {
  document.querySelector('header button[data-open-account]').click();
}
