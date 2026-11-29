var profilePhoto = document.getElementById("profile-photo");
var accountDashboard = document.getElementById("account-signed-in");
if (profilePhoto && accountDashboard) {
  var photoUrl = new URL(profilePhoto.src);
  new MutationObserver(function () {
    if (accountDashboard.hidden) {
      profilePhoto.hidden = true;
      return;
    }
    photoUrl.searchParams.set("loaded", Date.now());
    profilePhoto.src = photoUrl.href;
  }).observe(accountDashboard, { attributes: true, attributeFilter: ["hidden"] });
}

var signupPhoto = document.getElementById("signup-photo");
var signupForm = document.getElementById("account-form");
var photoForm = document.getElementById("profile-photo-form");

if (signupPhoto && signupForm && photoForm) {
  signupForm.addEventListener("submit", function (event) {
    var photo = signupPhoto.files[0];
    if (!photo) return;

    event.preventDefault();
    event.stopImmediatePropagation();
    var error = document.getElementById("account-error");
    var submit = document.getElementById("account-submit");
    var fields = new FormData(signupForm);
    var password = fields.get("password");
    error.textContent = "";
    if (password !== fields.get("confirmation")) {
      error.textContent = "비밀번호가 일치하지 않아요.";
      return;
    }
    if (photo.size > 4 * 1024 * 1024) {
      error.textContent = "프로필 사진은 4MB 이하로 올려주세요.";
      return;
    }

    submit.disabled = true;
    fetch(document.body.dataset.context + "/api/account.jsp", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        action: "signup",
        email: fields.get("email"),
        password: password
      })
    }).then(function (account) {
      return account.json().then(function (result) {
        if (!account.ok) {
          error.textContent = result.error || "회원가입을 완료하지 못했어요.";
          return;
        }

        var upload = new FormData();
        upload.append("action", "profile");
        upload.append("token", photoForm.elements.token.value);
        upload.append("photo", photo);

        function finishSignup(saved) {
          location.assign(document.body.dataset.context + "/login.jsp?photo="
            + (saved ? "updated" : "retry") + "#profile-title");
        }

        return fetch(photoForm.action, {
          method: "POST",
          body: upload,
          redirect: "manual"
        }).then(function (response) {
          finishSignup(response.type === "opaqueredirect");
        }, function () {
          finishSignup(false);
        });
      });
    }).then(function () {
      submit.disabled = false;
    }, function () {
      submit.disabled = false;
      error.textContent = "요청을 확인하지 못했어요. 다시 시도하거나 로그인해 주세요.";
    });
  }, true);
}
