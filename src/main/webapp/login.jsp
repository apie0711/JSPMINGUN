<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" session="false" %>
<%@ page import="java.util.List,java.util.Locale,java.sql.SQLException,moebox.ProductDao,moebox.ProductDao.Product" %>
<%@ include file="/WEB-INF/db.jsp" %>
<%
String activePage = "login";
String pageTitle = "마이페이지";
%>
<%!
private static String escape(String value) {
    if (value == null) return "";
    return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
        .replace(String.valueOf((char) 34), "&quot;").replace("'", "&#39;");
}

private static String pageParameter(String value, int limit) {
    String cleaned = value == null ? "" : value.strip();
    return cleaned.substring(0, Math.min(cleaned.length(), limit));
}

private static String price(int value) {
    return String.format(Locale.KOREA, "%,d원", value);
}

private static String safePosition(String value) {
    return value != null && value.matches("[0-9]{1,3}% [0-9]{1,3}%") ? value : "50% 50%";
}
%>
<%
response.setHeader("Cache-Control", "no-store");
String base = escape(request.getContextPath());
List<Product> products = List.of();
boolean databaseError = false;
try {
    if (List.of("home", "new", "best", "collection", "admin").contains(activePage)) {
        products = new ProductDao(this::openDatabase).list();
    }
} catch (SQLException error) {
    application.log("MOEBOX storefront query failed", error);
    products = List.of();
    databaseError = true;
}
%>
<%
String searchTerm = pageParameter(request.getParameter("q"), 120);
String categoryName = pageParameter(request.getParameter("category"), 40);
List<Product> displayProducts = new java.util.ArrayList<>(products);
String productsTitle = "새로 들어왔어요";
String productsEyebrow = "JUST DROPPED";
if ("new".equals(activePage)) {
    String normalizedQuery = searchTerm.toLowerCase(Locale.ROOT);
    String selectedCategory = categoryName;
    displayProducts.removeIf(p -> {
        boolean matchesCategory = selectedCategory.isEmpty() || selectedCategory.equals(p.kind)
            || ("패션 · 잡화".equals(selectedCategory) && List.of("키링", "데스크 매트").contains(p.kind));
        return !matchesCategory || !(p.name + " " + p.kind).toLowerCase(Locale.ROOT).contains(normalizedQuery);
    });
    displayProducts.sort(java.util.Comparator.comparingInt((Product p) -> p.id).reversed());
    if (!searchTerm.isEmpty()) productsTitle = "검색 결과 · " + searchTerm;
    else if (!categoryName.isEmpty()) productsTitle = categoryName;
} else if ("best".equals(activePage)) {
    displayProducts.removeIf(p -> p.id != 3);
    productsTitle = "베스트 상품";
    productsEyebrow = "BEST PICKS";
} else if ("collection".equals(activePage)) {
    displayProducts.removeIf(p -> p.id != 2);
    productsTitle = "한정 컬렉션 상품";
    productsEyebrow = "MOEBOX EXCLUSIVE";
}
%>
<!doctype html>
<html lang="ko">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title><%= pageTitle %> | 모에박스</title>
        <link rel="icon" href="<%= base %>/assets/favicon.png">
        <link rel="stylesheet" href="<%= base %>/assets/store.css">
        <link rel="stylesheet" href="<%= base %>/assets/site.css">
        <link rel="stylesheet" href="<%= base %>/assets/pages/login.css?v=2">
        <link rel="stylesheet" href="<%= base %>/assets/theme.css">
        <script src="<%= base %>/assets/theme.js"></script>
        <script src="<%= base %>/assets/navigation.js" defer></script>
        <script src="<%= base %>/assets/store.js" defer></script>
    </head>
    <body data-context="<%= base %>" data-page="<%= activePage %>">
        <div class="min-h-screen bg-[#faf9f6] text-[#191820] selection:bg-violet-200 selection:text-violet-950">

            <%
String[][] navLinks = {
    {"new", "new.jsp", "NEW"}, {"best", "best.jsp", "BEST"},
    {"categories", "categories.jsp", "카테고리"}, {"collection", "collection.jsp", "한정판"},
    {"my-box", "my-box.jsp", "My Box"}, {"community", "community.jsp", "커뮤니티"}
};
%>
            <div class="site-top">
                <div class="bg-[#7254d8] px-4 py-2 text-center text-[11px] font-bold tracking-[0.08em]
                    text-white md:text-xs">신규 회원 가입 시 3,000원 쿠폰 즉시 지급<span class="mx-3 inline-block h-3 w-px bg-white/35 align-middle"></span>5만원 이상 무료배송</div>
                <header class="site-header border-b border-black/6 bg-[#faf9f6]/88 backdrop-blur-xl">
                    <div class="mx-auto flex h-[72px] max-w-[1440px] items-center px-5 lg:px-9">
                        <button
                            class="mr-4 lg:hidden"
                            type="button"
                            id="menu-toggle"
                            aria-controls="mobile-menu"
                            aria-expanded="false"
                            aria-label="메뉴 열기"><svg
                            class=""
                            width="20"
                            height="20"
                            viewBox="0 0 24 24"
                            fill="none"
                            stroke="currentColor"
                            stroke-width="1.8"
                            stroke-linecap="round"
                            stroke-linejoin="round"
                            aria-hidden="true"><path d="M4 7h16M4 12h16M4 17h16"></path></svg></button>
                        <a
                            href="<%= base %>/home.jsp"
                            class="group flex shrink-0 items-center gap-2"
                            aria-label="모에박스 홈">
                            <span class="grid h-8 w-8 rotate-45 place-items-center rounded-[9px] bg-gradient-to-br
                                from-violet-500 to-[#ff6f8d] shadow-[0_7px_20px_rgba(114,84,216,.24)]">
                            <span class="-rotate-45 text-[10px] font-black text-white">M</span>
                        </span>
                            <span class="text-xl font-black tracking-[-0.04em]">MOEBOX</span></a>
                        <%@ include file="/WEB-INF/theme-toggle.jspf" %>
                        <nav
                            class="ml-14 hidden items-center gap-8 text-sm font-semibold text-black/55 lg:flex"
                            aria-label="주 메뉴">
                            <% for (String[] link : navLinks) { %>
                            <a
                                class="nav-link"
                                href="<%= base %>/<%= link[1] %>"
                                <%= activePage.equals(link[0]) ? "aria-current=\"page\"" : "" %>><%= link[2] %></a>
                            <% } %>
                        </nav>
                        <div class="ml-auto flex items-center gap-1 sm:gap-2">
                            <button
                                class="icon-button"
                                type="button"
                                id="search-toggle"
                                aria-controls="search-panel"
                                aria-expanded="false"
                                aria-label="검색"><svg
                                class=""
                                width="20"
                                height="20"
                                viewBox="0 0 24 24"
                                fill="none"
                                stroke="currentColor"
                                stroke-width="1.8"
                                stroke-linecap="round"
                                stroke-linejoin="round"
                                aria-hidden="true">
                                    <circle cx="11" cy="11" r="7"></circle>
                                    <path d="m20 20-4-4"></path></svg></button>
                            <a
                                class="icon-button hidden sm:grid"
                                href="<%= base %>/login.jsp"
                                aria-label="마이페이지">
                                <svg
                                class=""
                                width="20"
                                height="20"
                                viewBox="0 0 24 24"
                                fill="none"
                                stroke="currentColor"
                                stroke-width="1.8"
                                stroke-linecap="round"
                                stroke-linejoin="round"
                                aria-hidden="true">
                                    <circle cx="12" cy="8" r="4"></circle>
                                    <path d="M4.5 21a7.5 7.5 0 0 1 15 0"></path></svg></a>
                            <a
                                class="icon-button relative"
                                href="<%= base %>/cart.jsp"
                                aria-label="장바구니">
                                <svg
                                class=""
                                width="20"
                                height="20"
                                viewBox="0 0 24 24"
                                fill="none"
                                stroke="currentColor"
                                stroke-width="1.8"
                                stroke-linecap="round"
                                stroke-linejoin="round"
                                aria-hidden="true">
                                    <path d="M5 8h14l-1 13H6L5 8Z"></path>
                                    <path d="M9 10V6a3 3 0 0 1 6 0v4"></path>
                                </svg>
                                    <span
                                id="cart-badge"
                                hidden="hidden"
                                class="absolute right-0.5 top-0.5 grid h-4 min-w-4 place-items-center rounded-full
                                    bg-[#ff5475] px-1 text-[9px] font-black"></span></a>
                        </div>
                    </div>
                    <div
                        id="search-panel"
                        hidden="hidden"
                        class="absolute left-0 right-0 top-full border-y border-black/8 bg-white p-4 shadow-xl">
                        <form
                            method="get"
                            action="<%= base %>/new.jsp"
                            class="mx-auto flex max-w-2xl items-center gap-3 rounded-xl border border-black/8 bg-[#f6f4f0] px-4">
                            <input
                                name="q"
                                id="search-input"
                                maxlength="120"
                                aria-label="상품 검색"
                                class="h-12 flex-1 bg-transparent text-sm outline-none placeholder:text-black/30"
                                placeholder="찾고 싶은 굿즈를 검색해보세요">
                            <button class="text-xs font-bold text-violet-400">검색</button>
                        </form>
                    </div>
                    <div id="mobile-menu" hidden="hidden" class="border-t border-black/8 bg-white px-5 py-5 lg:hidden">
                        <nav class="grid gap-1 text-sm font-bold" aria-label="모바일 주 메뉴">
                            <% for (String[] link : navLinks) { %>
                            <a
                                class="rounded-lg px-3 py-3 hover:bg-black/5"
                                href="<%= base %>/<%= link[1] %>"
                                <%= activePage.equals(link[0]) ? "aria-current=\"page\"" : "" %>><%= link[2] %></a>
                            <% } %>
                            <a
                                class="mt-2 rounded-lg bg-[#191820] px-3 py-3 text-left text-white"
                                href="<%= base %>/login.jsp">마이페이지</a>
                        </nav>
                    </div>
                </header>
            </div>
            <main id="main-content">
                <section id="account" class="standalone-account">
                    <div id="account-auth" class="relative mx-auto w-full max-w-[430px] rounded-2xl border border-black/8 bg-white p-6 text-[#191820] shadow-2xl sm:p-8">

                        <div class="mb-7 flex items-center gap-2 text-lg font-black"> MOEBOX</div>
                        <%
boolean signupPage = "signup".equals(activePage);
String returnQuery = "community".equals(request.getParameter("return"))
    ? "?return=community&amp;kind=" + ("review".equals(request.getParameter("kind")) ? "review" : "topic")
    : "";
String returnId = request.getParameter("id");
if ("my-box".equals(request.getParameter("next"))) returnQuery = "?next=my-box";
if (!returnQuery.isEmpty() && returnId != null && returnId.matches("[1-9][0-9]{0,9}")) {
    returnQuery += "&amp;id=" + returnId;
}
%>
                        <nav id="account-tabs" class="flex border-b border-black/10" aria-label="계정 메뉴">
                            <a
                                class="auth-tab text-center <%= signupPage ? "" : "active" %>"
                                href="<%= base %>/login.jsp<%= returnQuery %>">로그인</a>
                            <a
                                class="auth-tab text-center <%= signupPage ? "active" : "" %>"
                                href="<%= base %>/signup.jsp<%= returnQuery %>">회원가입</a>
                        </nav>
                        <form id="account-form" method="post" data-action="<%= signupPage ? "signup" : "login" %>" class="mt-6 space-y-3">
                            <label class="input-label">이메일<input
                                type="email"
                                maxLength="254"
                                autoComplete="email"
                                required=""
                                name="email"/>
                            </label>
                            <label class="input-label">비밀번호<input
                                type="password"
                                minLength="8"
                                maxLength="128"
                                autocomplete="<%= signupPage ? "new-password" : "current-password" %>"
                                required=""
                                name="password"/>
                            </label>
                            <% if (signupPage) { %>
                            <label class="input-label">프로필 사진 (선택)
                                <input id="signup-photo" type="file" accept="image/jpeg,image/png,image/gif">
                            </label>
                            <label class="input-label">비밀번호 확인<input type="password" name="confirmation" autocomplete="new-password" required="required">
                            </label>
                            <% } %>
                            <button
                                id="account-submit"
                                class="h-12 w-full rounded-lg bg-violet-600 text-sm font-extrabold text-white
                                    transition hover:bg-violet-500 disabled:opacity-50"><%= signupPage ? "회원가입 완료" : "로그인" %></button>
                        </form>
                    </div>
                    <div id="account-signed-in" class="account-dashboard" hidden="hidden">
                        <h1 class="account-title shop-display">마이페이지</h1>
                        <div class="account-layout">
                            <nav class="account-menu" aria-label="마이페이지 메뉴">
                                <a href="#orders-title">주문·배송</a>
                                <a href="#favorites-title">찜한 상품</a>
                                <a href="#coupon-title">쿠폰 보관함</a>
                                <a href="#profile-title">내 프로필</a>
                                <a href="<%= base %>/my-box.jsp">My Box</a>
                            </nav>
                            <div class="account-content">
                                <section class="account-profile" aria-labelledby="profile-title">
                                    <div class="account-identity">
                                        <h2 id="profile-title">내 프로필</h2>
<%
HttpSession mediaSession = request.getSession(true);
String mediaToken;
synchronized (mediaSession) {
    mediaToken = (String) mediaSession.getAttribute("storeMediaToken");
    if (mediaToken == null) {
        mediaToken = java.util.UUID.randomUUID().toString();
        mediaSession.setAttribute("storeMediaToken", mediaToken);
    }
}
%>
                                        <img hidden="hidden" width="80" height="80" src="<%= base %>/store-media"
                                            alt="내 프로필 사진" style="border-radius:50%;object-fit:cover"
                                            onerror="this.hidden=true" onload="this.hidden=false" id="profile-photo">
                                        <% if ("updated".equals(request.getParameter("photo"))) { %>
                                        <p role="status">프로필 사진을 저장했어요.</p>
                                        <% } else if ("retry".equals(request.getParameter("photo"))) { %>
                                        <p role="status">회원가입은 완료됐어요. 프로필 수정에서 사진을 다시 올려주세요.</p>
                                        <% } %>
                                        <p id="profile-nickname"></p>
                                        <p id="account-email"></p>
                                    </div>
                                    <div class="account-profile-actions">
                                        <details>
                                            <summary>프로필 수정</summary>
                                            <form id="profile-form" class="mt-2 space-y-2">
                                                <label class="block" for="profile-input">닉네임</label>
                                                <input id="profile-input" name="nickname" class="w-full rounded-lg border border-black/10 px-3 py-2" minlength="2" maxlength="24" required="required">
                                                <button class="primary-button" type="submit">저장</button>
                                            </form>
                                        <form id="profile-photo-form" method="post" enctype="multipart/form-data" action="<%= base %>/store-media">
                                            <input type="hidden" name="action" value="profile">
                                            <input type="hidden" name="token" value="<%= mediaToken %>">
                                            <label>프로필 사진
                                                <input type="file" name="photo" accept="image/jpeg,image/png,image/gif" required="required">
                                            </label>
                                            <button type="submit" class="primary-button">사진 저장</button>
                                        </form>
                                        </details>
                                        <button type="button" id="account-logout">로그아웃</button>
                                    </div>
                                    <p class="account-profile-status" id="profile-status" role="status"></p>
                                </section>
                                <section class="account-favorites" aria-labelledby="orders-title">
                                    <h2 id="orders-title">주문·배송</h2>
                                    <p id="order-status" role="status"></p>
                                    <ul id="account-orders"></ul>
                                </section>
                                <%@ include file="/WEB-INF/favorites.jspf" %>
                                <section class="account-favorites" aria-labelledby="coupon-title">
                                    <h2 id="coupon-title">쿠폰 보관함</h2>
                                    <div class="account-coupon">
                                        <p>신규 회원 가입 쿠폰</p>
                                        <strong>3,000원</strong>
                                        <small>시연용 쿠폰</small>
                                    </div>
                                </section>
                            </div>
                        </div>
                    </div>
                        <p id="account-error" role="alert" class="mt-3 text-sm text-red-800">
                        </p>
                </section>
            </main>
            <footer class="border-t border-black/5 bg-[#faf9f6] px-5 pb-10 pt-14 lg:px-9">
                <div class="mx-auto grid max-w-[1440px] gap-10 lg:grid-cols-[1.5fr_1fr_1fr_1fr]">
                    <div>
                        <a
                            href="<%= base %>/home.jsp"
                            class="flex items-center gap-2 text-lg font-black">
                            <span class="h-6 w-6 rotate-45 rounded-[7px] bg-gradient-to-br from-violet-500 to-[#ff4f7b]"></span>MOEBOX
                        </a>
                        <p class="mt-5 max-w-xs text-xs leading-6 text-black/60">게임과 애니메이션을 좋아하는 사람들을 위한 굿즈 숍.</p>
                    </div>
                    <nav aria-label="쇼핑 메뉴">
                        <p class="text-[11px] font-black tracking-[.16em]">SHOP</p>
                        <ul class="mt-5 space-y-3 text-xs text-black/60">
                            <li>
                                <a href="<%= base %>/new.jsp">신상품</a>
                            </li>
                            <li>
                                <a href="<%= base %>/best.jsp">베스트</a>
                            </li>
                            <li>
                                <a href="<%= base %>/collection.jsp">한정판</a>
                            </li>
                            <li>
                                <a href="<%= base %>/my-box.jsp">My Box</a>
                            </li>
                        </ul>
                    </nav>
                    <nav aria-label="커뮤니티 메뉴">
                        <p class="text-[11px] font-black tracking-[.16em]">COMMUNITY</p>
                        <ul class="mt-5 space-y-3 text-xs text-black/60">
                            <li>
                                <a href="<%= base %>/community.jsp">자유게시판</a>
                            </li>
                            <li>
                                <a href="<%= base %>/new.jsp?view=all">상품 목록</a>
                            </li>
                        </ul>
                    </nav>
                    <nav aria-label="사이트 안내">
                        <p class="text-[11px] font-black tracking-[.16em]">ABOUT</p>
                        <ul class="mt-5 space-y-3 text-xs text-black/60">
                            <li>
                                <a href="<%= base %>/support.jsp">쇼핑몰 안내</a>
                            </li>
                            <li>
                                <a href="<%= base %>/login.jsp">마이페이지</a>
                            </li>
                            <li>
                                <a href="<%= base %>/admin.jsp">상품 관리</a>
                            </li>
                        </ul>
                    </nav>
                </div>
            </footer>
            <div
                id="toast"
                role="status"
                class="fixed bottom-6 left-1/2 z-[60] -translate-x-1/2 rounded-full bg-white px-5
                    py-3 text-xs font-bold text-[#101118] shadow-2xl transition-all
                    pointer-events-none translate-y-4 opacity-0">
            </div>
        </div>
        <script src="<%= base %>/assets/profile-photo.js" defer></script>
    </body>
</html>
