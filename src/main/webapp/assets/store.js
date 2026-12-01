"use strict";
var byId = function (id) {
  return document.getElementById(id);
};
var context = document.body.dataset.context;
var cards = Array.from(document.querySelectorAll("[data-product-id]"));
var products = new Map(
  cards.map(function (card) {
    return [Number(card.dataset.productId), card.dataset];
  })
);
var money = new Intl.NumberFormat("ko-KR");
function request(resource, options) {
  var endpoint = context + "/api/" + resource + ".jsp";
  var url = options && options.id ? endpoint + "?id=" + encodeURIComponent(options.id) : endpoint;
  var headers = { Accept: "application/json" };
  var body = options && options.body;
  var multipart = body instanceof FormData;
  if (body && !multipart) headers["Content-Type"] = "application/json";
  if (options && options.key) headers["X-Admin-Key"] = options.key;
  return fetch(url, {
    method: (options && options.method) || "GET",
    headers: headers,
    body: multipart ? body : body ? JSON.stringify(body) : undefined,
  }).then(function (response) {
    return response
      .json()
      .catch(function () {
        return null;
      })
      .then(function (data) {
        if (!response.ok || data === null) {
          throw new Error((data && data.error) || "요청을 처리할 수 없어요.");
        }
        return data;
      });
  });
}
var favoriteButtons = Array.from(document.querySelectorAll("[data-like]"));
var favoriteList = byId("favorite-products");
var favoriteStatus = byId("favorite-status");
var favoriteQueue = Promise.resolve();
function setFavoriteButton(button, liked) {
  button.setAttribute("aria-pressed", String(liked));
  button.setAttribute("aria-label", liked ? "찜 취소" : "찜하기");
  var icon = button.querySelector("svg");
  if (icon) {
    icon.setAttribute("fill", liked ? "currentColor" : "none");
  }
}
function drawFavorites(result) {
  var ids = new Set(result.products.map(function (product) { return product.id; }));
  favoriteButtons.forEach(function (button) {
    setFavoriteButton(button, ids.has(Number(button.closest("[data-product-id]").dataset.productId)));
  });
  if (!favoriteList) return;
  favoriteList.replaceChildren();
  favoriteStatus.textContent = ids.size ? "" : "아직 찜한 상품이 없어요.";
  result.products.forEach(function (product) {
    var entry = document.createElement("li");
    var link = document.createElement("a");
    link.href = context + "/product.jsp?id=" + product.id;
    link.textContent = product.name;
    var thumbnail = document.createElement("img");
    thumbnail.src = context + productPhotoPath(product);
    thumbnail.alt = "";
    link.prepend(thumbnail);
    var remove = document.createElement("button");
    remove.type = "button";
    remove.textContent = "찜 취소";
    remove.setAttribute("aria-label", product.name + " 찜 취소");
    remove.addEventListener("click", function () {
      changeFavorite(remove, product.id, false);
    });
    entry.append(link, remove);
    favoriteList.append(entry);
  });
}
function loadFavorites() {
  favoriteQueue = favoriteQueue.then(function () {
    return request("favorites").then(drawFavorites);
  }).catch(function (error) {
    if (favoriteStatus) favoriteStatus.textContent = error.message;
  });
}
function changeFavorite(button, productId, liked) {
  button.disabled = true;
  favoriteQueue = favoriteQueue.then(function () {
    return request("favorites", {
      method: "POST",
      body: { productId: productId, liked: liked === undefined
        ? button.getAttribute("aria-pressed") !== "true" : liked },
    }).then(drawFavorites);
  }).catch(function (error) {
    if (favoriteStatus) favoriteStatus.textContent = error.message;
    else announce(error.message);
  }).finally(function () {
    button.disabled = false;
  });
}
favoriteButtons.forEach(function (button) {
  button.addEventListener("click", function () {
    changeFavorite(button, Number(button.closest("[data-product-id]").dataset.productId));
  });
});
if (favoriteButtons.length) loadFavorites();
function productPhotoPath(product) {
  if (product.imageFile === "uploaded") return "/product-image.jsp?id=" + Number(product.id);
  if (/^[a-z0-9-]+\.webp$/.test(product.imageFile || "")) {
    return "/assets/products/" + product.imageFile;
  }
  return product.image || "/assets/neon-heroes.png";
}
var toastTimer;
function announce(message) {
  var toast = byId("toast");
  toast.textContent = message;
  toast.classList.add("is-visible");
  clearTimeout(toastTimer);
  toastTimer = setTimeout(function () {
    return toast.classList.remove("is-visible");
  }, 1800);
}
var cartPanel = byId("cart-panel");
var cartLines = byId("cart-lines");
var checkoutButton = byId("checkout-button");
var cartQueue = Promise.resolve();
var checkoutPending = false;
var canCheckout = false;
function updateCheckoutButton() {
  if (checkoutButton) checkoutButton.disabled = checkoutPending || !canCheckout;
}
function drawCart(cart) {
  if (!cartPanel) {
    updateCartBadge(
      Object.values(cart).reduce(function (sum, n) {
        return sum + n;
      }, 0)
    );
    return;
  }
  var fragment = document.createDocumentFragment();
  var count = 0;
  var total = 0;
  var _loop_1 = function (id, quantity) {
    var product = products.get(Number(id));
    if (!product) return "continue";
    count += quantity;
    total += Number(product.price) * quantity;
    var line = byId("cart-template").content.cloneNode(true);
    var image = line.querySelector("[data-cart-image]");
    var photoPath = productPhotoPath(product);
    image.src = context + photoPath;
    image.style.objectPosition = photoPath && photoPath.startsWith("/assets/products/")
      ? "50% 50%"
      : product.pos;
    line.querySelector("[data-cart-kind]").textContent = product.kind;
    line.querySelector("[data-cart-name]").textContent = product.name;
    line.querySelector("[data-cart-price]").textContent = money.format(product.price) + "원";
    line.querySelector("[data-cart-quantity]").textContent = quantity;
    line.querySelectorAll("[data-change]").forEach(function (button) {
      button.dataset.cartId = id;
    });
    fragment.append(line);
  };
  for (var _i = 0, _a = Object.entries(cart); _i < _a.length; _i++) {
    var _b = _a[_i],
      id = _b[0],
      quantity = _b[1];
    _loop_1(id, quantity);
  }
  if (!count) {
    fragment.append(byId("empty-cart-template").content.cloneNode(true));
  }
  cartLines.replaceChildren(fragment);
  byId("cart-count").textContent = count;
  updateCartBadge(count);
  byId("cart-total").textContent = money.format(total) + "원";
  canCheckout = count > 0;
  updateCheckoutButton();
}
function queueCart(body, showMessage) {
  if (showMessage === void 0) {
    showMessage = false;
  }
  cartQueue = cartQueue
    .then(function () {
      return request("cart", { method: body ? "POST" : "GET", body: body });
    })
    .then(function (cart) {
      drawCart(cart);
      if (showMessage) announce("상품을 장바구니에 담았어요");
    })
    .catch(function (error) {
      if (body || cartPanel) announce(error.message);
    });
}
document.querySelectorAll("[data-add]").forEach(function (button) {
  button.addEventListener("click", function () {
    queueCart(
      { id: Number(button.closest("[data-product-id]").dataset.productId), change: 1 },
      true
    );
  });
});
if (cartPanel) {
  cartLines.addEventListener("click", function (event) {
    var button = event.target.closest("[data-change]");
    if (button && !checkoutPending)
      queueCart({ id: Number(button.dataset.cartId), change: Number(button.dataset.change) });
  });
  checkoutButton.addEventListener("click", function () {
    if (checkoutPending || !canCheckout) return;
    var errorNotice = byId("checkout-error");
    errorNotice.textContent = "";
    checkoutPending = true;
    updateCheckoutButton();
    cartQueue = cartQueue
      .then(function () {
        return request("cart", { method: "POST", body: {
          action: "checkout", paymentMethod: byId("checkout-method").value
        } });
      })
      .then(function (result) {
        drawCart(result.cart);
        byId("checkout-receipt").textContent =
          "상품 " + result.itemCount + "개 · " + money.format(result.total) + "원 · "
          + paymentLabel(result.paymentMethod) + " · 배송 예정 " + result.deliveryDate;
        byId("checkout-complete").showModal();
      })
      .catch(function (error) {
        errorNotice.textContent = error.message;
      })
      .finally(function () {
        checkoutPending = false;
        updateCheckoutButton();
      });
  });
  cartQueue = request("products")
    .then(function (items) {
      for (var _i = 0, items_1 = items; _i < items_1.length; _i++) {
        var product = items_1[_i];
        products.set(product.id, product);
      }
    })
    .catch(function (error) {
      return announce(error.message);
    });
}
queueCart();
var account = byId("account");
if (account) initializeAccount();
function initializeAccount() {
  var accountForm = byId("account-form");
  var accountTabs = byId("account-tabs");
  var accountError = byId("account-error");
  var accountSubmit = byId("account-submit");
  var accountMode = accountForm.dataset.action;
  var orderList = byId("account-orders");
  var orderStatus = byId("order-status");
  var activeEmail = "";
  var profileForm = byId("profile-form");
  var profileInput = byId("profile-input");
  var profileName = byId("profile-nickname");
  var profileStatus = byId("profile-status");
  function showNickname(nickname) {
    profileName.textContent = nickname || "닉네임을 설정해주세요.";
    profileInput.value = nickname;
  }
  function loadProfile(email) {
    if (!profileForm) return;
    showNickname("");
    profileStatus.textContent = "";
    if (!email) return;
    request("profile").then(function (profile) {
      if (activeEmail === email) showNickname(profile.nickname);
    }).catch(function (error) {
      if (activeEmail === email) profileStatus.textContent = error.message;
    });
  }
  if (profileForm) {
    profileForm.addEventListener("submit", function (event) {
      event.preventDefault();
      var email = activeEmail;
      var button = profileForm.querySelector("button");
      button.disabled = true;
      request("profile", { method: "POST", body: { nickname: profileInput.value } })
        .then(function (profile) {
          if (activeEmail !== email) return;
          showNickname(profile.nickname);
          profileStatus.textContent = "닉네임을 저장했어요.";
        }).catch(function (error) {
          if (activeEmail === email) profileStatus.textContent = error.message;
        }).finally(function () { button.disabled = false; });
    });
  }
  function loadOrders(email) {
    if (!orderList) return;
    orderList.replaceChildren();
    orderStatus.textContent = email ? "주문 내역을 불러오는 중이에요." : "";
    if (!email) return;
    request("orders").then(function (orders) {
      if (activeEmail !== email) return;
      orderStatus.textContent = orders.length ? "" : "아직 주문 내역이 없어요.";
      orders.forEach(function (order) {
        var item = document.createElement("li");
        item.textContent = "모의 주문 #" + order.id + " · " + paymentLabel(order.paymentMethod)
          + " · " + money.format(order.total) + "원 · 배송 예정 " + order.deliveryDate;
        orderList.append(item);
      });
    }).catch(function (error) {
      if (activeEmail === email) orderStatus.textContent = error.message;
    });
  }
  function showAccountEmail(email) {
    activeEmail = email;
    loadProfile(email);
    loadOrders(email);
    var signedIn = Boolean(email);
    byId("account-email").textContent = email;
    byId("account-signed-in").hidden = !signedIn;
    if (byId("account-auth")) byId("account-auth").hidden = signedIn;
    accountTabs.hidden = signedIn;
    accountForm.hidden = signedIn;
    if (signedIn) loadFavorites();
    else if (favoriteList) favoriteList.replaceChildren();
  }
  request("account")
    .then(function (result) {
      return showAccountEmail(result.email);
    })
    .catch(function (error) {
      accountError.textContent = error.message;
    });
  accountForm.addEventListener("submit", function (event) {
    event.preventDefault();
    var fields = new FormData(accountForm);
    var email = fields.get("email");
    var password = fields.get("password");
    var confirmation = fields.get("confirmation");
    if (accountMode === "signup" && password !== confirmation) {
      accountError.textContent = "비밀번호가 일치하지 않아요.";
      return;
    }
    accountSubmit.disabled = true;
    accountError.textContent = "";
    var action = accountMode;
    cartQueue
      .then(function () {
        return request("account", {
          method: "POST",
          body: { action: action, email: email, password: password },
        });
      })
      .then(function (result) {
        showAccountEmail(result.email);
        accountForm.reset();
        if (new URLSearchParams(window.location.search).get("next") === "my-box") {
          window.location.assign(context + "/my-box.jsp");
          return;
        }
        if (resumeCommunity()) return;
        announce(action === "signup" ? "가입을 완료했어요" : "로그인했어요");
      })
      .catch(function (error) {
        accountError.textContent = error.message;
      })
      .finally(function () {
        accountSubmit.disabled = false;
      });
  });
  byId("account-logout").addEventListener("click", function (event) {
    var button = event.currentTarget;
    button.disabled = true;
    cartQueue
      .then(function () {
        return request("account", { method: "POST", body: { action: "logout" } });
      })
      .then(function () {
        showAccountEmail("");
        drawCart({});
        announce("로그아웃했어요");
      })
      .catch(function (error) {
        accountError.textContent = error.message;
      })
      .finally(function () {
        button.disabled = false;
      });
  });
}
function paymentLabel(method) {
  return method === "bank" ? "무통장입금" : "신용카드";
}
var admin = byId("admin");
if (admin) initializeAdmin();
function initializeAdmin() {
  var adminForm = byId("admin-form");
  var adminStatus = byId("admin-status");
  var adminCancel = byId("admin-cancel");
  var adminSave = byId("admin-save");
  var adminBusy = false;
  function editProduct(id) {
    var row = id ? document.querySelector('[data-admin-id="' + id + '"]') : null;
    var product = row ? row.dataset : {};
    var form = adminForm.elements;
    form.id.value = id || "0";
    form.namedItem("name").value = product.name || "";
    form.kind.value = product.kind || "";
    form.price.value = product.price || "";
    form.oldPrice.value = product.oldPrice || "";
    form.newArrival.checked = product.newArrival === "true";
    form.photo.value = "";
    adminSave.textContent = id ? "수정 저장" : "상품 등록";
    adminCancel.hidden = !id;
    adminStatus.textContent = "";
  }
  function mutateProduct(body, withPhoto) {
    if (adminBusy) return;
    var key = adminForm.elements.key.value.trim();
    if (!key) {
      adminStatus.textContent = "관리자 키를 입력해주세요.";
      adminForm.elements.key.focus();
      return;
    }
    adminBusy = true;
    adminSave.disabled = true;
    request("products", { method: "POST", body: body, key: key })
      .then(function () {
        sessionStorage.setItem("moebox-admin-status", withPhoto
          ? "상품과 이미지를 저장했어요."
          : "상품 정보를 저장했어요.");
        window.location.hash = "admin";
        window.location.reload();
      })
      .catch(function (error) {
        adminStatus.textContent = error.message;
        adminBusy = false;
        adminSave.disabled = false;
      });
  }
  adminForm.addEventListener("submit", function (event) {
    event.preventDefault();
    var form = Object.fromEntries(new FormData(adminForm));
    var id = Number(form.id);
    var body = {
      action: id ? "update" : "create",
      id: id,
      name: form.name,
      kind: form.kind,
      price: Number(form.price),
      oldPrice: Number(form.oldPrice),
      newArrival: form.newArrival === "on",
    };
    var photo = adminForm.elements.namedItem("photo").files[0];
    if (photo) {
      if (!photo.size || photo.size > 4 * 1024 * 1024) {
        adminStatus.textContent = "상품 이미지는 4MB까지 올릴 수 있어요.";
        return;
      }
      var upload = new FormData();
      upload.append("product", JSON.stringify(body));
      upload.append("photo", photo);
      body = upload;
    }
    void mutateProduct(body, Boolean(photo));
  });
  adminCancel.addEventListener("click", function () {
    return editProduct(0);
  });
  admin.addEventListener("click", function (event) {
    var button = event.target.closest("[data-edit], [data-delete]");
    if (!button || adminBusy) return;
    var id = Number(button.closest("[data-admin-id]").dataset.adminId);
    if (button.hasAttribute("data-edit")) {
      editProduct(id);
      adminForm.elements.namedItem("name").focus();
    } else if (
      window.confirm(button.closest("[data-admin-id]").dataset.name + " 상품을 삭제할까요?")
    ) {
      void mutateProduct({ action: "delete", id: id });
    }
  });
  if (window.location.hash === "#admin") {
    admin.open = true;
    adminStatus.textContent = sessionStorage.getItem("moebox-admin-status") || "";
    sessionStorage.removeItem("moebox-admin-status");
  }
}
function resumeCommunity() {
  var query = new URLSearchParams(location.search);
  if (query.get("return") !== "community") return false;
  var id = query.get("id");
  var kind = query.get("kind") === "review" ? "review" : "topic";
  location.assign(
    context + "/community.jsp?" + (id && /^[1-9][0-9]*$/.test(id) ? "id=" + id : "kind=" + kind)
  );
  return true;
}
