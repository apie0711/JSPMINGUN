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
const checkoutButton = byId('checkout-button');
let cartQueue = Promise.resolve();
let checkoutPending = false;
let canCheckout = false;

function updateCheckoutButton() {
  if (checkoutButton) checkoutButton.disabled = checkoutPending || !canCheckout;
}

function drawCart(cart) {
  if (!cartPanel) {
    updateCartBadge(Object.values(cart).reduce((sum, n) => sum + n, 0));
    return;
  }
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
  updateCartBadge(count);
  byId('cart-total').textContent = money.format(total) + '원';
  canCheckout = count > 0;
  updateCheckoutButton();
}

function queueCart(body, showMessage = false) {
  cartQueue = cartQueue.then(async () => {
    const cart = await request('cart', { method: body ? 'POST' : 'GET', body });
    drawCart(cart);
    if (showMessage) announce('상품을 장바구니에 담았어요');
  }).catch((error) => {
    if (body || cartPanel) announce(error.message);
  });
}

document.querySelectorAll('[data-add]').forEach((button) => {
  button.addEventListener('click', () => {
    queueCart({ id: Number(button.closest('[data-product-id]').dataset.productId), change: 1 }, true);
  });
});
if (cartPanel) {
  cartLines.addEventListener('click', (event) => {
    const button = event.target.closest('[data-change]');
    if (button && !checkoutPending) queueCart({ id: Number(button.dataset.cartId), change: Number(button.dataset.change) });
  });
  checkoutButton.addEventListener('click', () => {
    if (checkoutPending || !canCheckout) return;
    const errorNotice = byId('checkout-error');
    errorNotice.textContent = '';
    checkoutPending = true;
    updateCheckoutButton();

    cartQueue = cartQueue.then(async () => {
      const result = await request('cart', { method: 'POST', body: { action: 'checkout' } });
      drawCart(result.cart);
      byId('checkout-receipt').textContent = '상품 ' + result.itemCount + '개 · ' + money.format(result.total) + '원';
      byId('checkout-complete').showModal();
    }).catch((error) => {
      errorNotice.textContent = error.message;
    }).finally(() => {
      checkoutPending = false;
      updateCheckoutButton();
    });
  });
  cartQueue = request('products').then((items) => {
    for (const product of items) products.set(product.id, product);
  }).catch((error) => announce(error.message));
}
queueCart();

const account = byId('account');
if (account) initializeAccount();

function initializeAccount() {
  const accountForm = byId('account-form');
  const accountTabs = byId('account-tabs');
  const accountError = byId('account-error');
  const accountSubmit = byId('account-submit');
  const accountMode = accountForm.dataset.action;

  function showAccountEmail(email) {
    const signedIn = Boolean(email);
    byId('account-email').textContent = email;
    byId('account-signed-in').hidden = !signedIn;
    accountTabs.hidden = signedIn;
    accountForm.hidden = signedIn;
  }

  request('account').then(({ email }) => showAccountEmail(email)).catch((error) => {
    accountError.textContent = error.message;
  });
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
      announce('로그아웃했어요');
    } catch (error) {
      accountError.textContent = error.message;
    } finally {
      button.disabled = false;
    }
  });
}

const admin = byId('admin');
if (admin) initializeAdmin();

function initializeAdmin() {
  const adminForm = byId('admin-form');
  const adminStatus = byId('admin-status');
  const adminCancel = byId('admin-cancel');
  const adminSave = byId('admin-save');
  let adminBusy = false;

  function editProduct(id) {
    const row = id ? document.querySelector('[data-admin-id="' + id + '"]') : null;
    const product = row?.dataset;
    const form = adminForm.elements;
    form.id.value = id || '0';
    form.namedItem('name').value = product?.name || '';
    form.kind.value = product?.kind || '';
    form.price.value = product?.price || '';
    form.oldPrice.value = product?.oldPrice || '';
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
    } else if (window.confirm(button.closest('[data-admin-id]').dataset.name + ' 상품을 삭제할까요?')) {
      void mutateProduct('DELETE', undefined, id);
    }
  });
  if (window.location.hash === '#admin') {
    admin.open = true;
    adminStatus.textContent = sessionStorage.getItem('moebox-admin-status') || '';
    sessionStorage.removeItem('moebox-admin-status');
  }

}

function resumeCommunity() {
  const query = new URLSearchParams(location.search);
  if (query.get('return') !== 'community') return false;
  const id = query.get('id');
  const kind = query.get('kind') === 'review' ? 'review' : 'topic';
  location.assign(context + '/community.jsp?' + (id && /^[1-9][0-9]*$/.test(id) ? 'id=' + id : 'kind=' + kind));
  return true;
}
