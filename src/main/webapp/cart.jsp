<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" session="false" %>
<%@ page import="java.util.List,java.util.Locale,java.sql.SQLException,moebox.ProductDao,moebox.ProductDao.Product" %>
<%@ include file="/WEB-INF/db.jsp" %>
<%
String activePage = "cart";
String pageTitle = "장바구니";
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
        <link rel="stylesheet" href="<%= base %>/assets/pages/cart.css">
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
                                hidden
                                class="absolute right-0.5 top-0.5 grid h-4 min-w-4 place-items-center rounded-full
                                    bg-[#ff5475] px-1 text-[9px] font-black"></span></a>
                        </div>
                    </div>
                    <div
                        id="search-panel"
                        hidden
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
                    <div id="mobile-menu" hidden class="border-t border-black/8 bg-white px-5 py-5 lg:hidden">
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
                <section id="cart-panel" class="standalone-cart">

                    <aside class="cart-content">
                        <div class="flex h-[72px] items-center justify-between border-b border-black/10 px-6">
                            <h2 class="text-lg font-extrabold">장바구니 <span id="cart-count" class="ml-1 text-sm text-violet-400">0</span>
                            </h2>

                        </div>
                        <div class="flex-1 overflow-y-auto p-6">
                            <div id="cart-lines" class="space-y-5">
                            </div>
                        </div>
                        <div class="border-t border-black/10 p-6">
                            <div class="flex justify-between text-sm">
                                <span class="text-black/45">총 상품금액</span><strong id="cart-total" class="price-text text-lg">0원</strong>
                            </div>
                            <p class="mt-2 text-[10px] text-black/30">5만원 이상 구매 시 무료배송</p>
                            <label class="mt-4 block text-sm font-semibold" for="checkout-method">결제 수단</label>
                            <select id="checkout-method" class="mt-2 w-full rounded-lg border border-black/10 px-3 py-2">
                                <option value="card">신용카드 (모의)</option>
                                <option value="bank">무통장입금 (모의)</option>
                            </select>
                            <button
                                type="button"
                                id="checkout-button"
                                class="primary-button mt-5 w-full"
                                aria-describedby="checkout-note"
                                disabled>결제하기</button>
                            <p id="checkout-note" class="mt-2 text-xs text-black/60">시연용 주문입니다. 결제 정보 입력이나 입금 없이 진행됩니다.</p>
                            <p id="checkout-error" role="alert" class="text-sm text-red-800"></p>
                        </div>
                    </aside>
                </section>

                <dialog id="checkout-complete" aria-labelledby="checkout-title" class="checkout-complete">
                    <h2 id="checkout-title" class="shop-display">모의 주문 완료</h2>
                    <p id="checkout-receipt"></p>
                    <p>배송 예정일은 시연용이며 실제 상품은 발송되지 않아요.</p>
                    <p><a href="<%= base %>/login.jsp#orders-title">마이페이지에서 주문 보기</a></p>
                    <form method="dialog">
                        <button class="primary-button mt-5">확인</button>
                    </form>
                </dialog>
                <template id="cart-template">
                    <div class="flex gap-4">
                        <div class="h-24 w-20 shrink-0 overflow-hidden rounded-lg bg-[#1c1d29]">
                            <img data-cart-image alt="" class="h-full w-full object-cover"/>
                        </div>
                        <div class="min-w-0 flex-1">
                            <p data-cart-kind class="truncate text-xs text-black/45"></p>
                            <h3 data-cart-name class="mt-1 truncate text-sm font-semibold"></h3>
                            <p data-cart-price class="price-text mt-2 text-sm font-bold"></p>
                            <div class="mt-2 flex h-7 w-fit items-center rounded-md border border-black/10">
                                <button
                                    data-change="-1"
                                    aria-label="수량 줄이기"
                                    class="grid h-full w-8 place-items-center text-black/50 hover:text-black"><svg
                                    class=""
                                    width="13"
                                    height="13"
                                    viewBox="0 0 24 24"
                                    fill="none"
                                    stroke="currentColor"
                                    stroke-width="1.8"
                                    stroke-linecap="round"
                                    stroke-linejoin="round"
                                    aria-hidden="true">
                                        <path d="M6 12h12"></path>
                                    </svg>
                                    </button>
                                        <span data-cart-quantity class="w-7 text-center text-xs font-bold">0</span><button
                                    data-change="1"
                                    aria-label="수량 늘리기"
                                    class="grid h-full w-8 place-items-center text-black/50 hover:text-black"><svg
                                    class=""
                                    width="13"
                                    height="13"
                                    viewBox="0 0 24 24"
                                    fill="none"
                                    stroke="currentColor"
                                    stroke-width="1.8"
                                    stroke-linecap="round"
                                    stroke-linejoin="round"
                                    aria-hidden="true">
                                        <path d="M6 12h12"></path>
                                        <path d="M12 6v12"></path></svg></button>
                            </div>
                        </div>
                    </div>
                </template>
                <template id="empty-cart-template">
                    <div class="grid h-full place-items-center text-center">
                        <div>
                            <svg
                                class="mx-auto text-black/20"
                                width="42"
                                height="42"
                                viewBox="0 0 24 24"
                                fill="none"
                                stroke="currentColor"
                                stroke-width="1.8"
                                stroke-linecap="round"
                                stroke-linejoin="round"
                                aria-hidden="true">
                                    <path d="M5 8h14l-1 13H6L5 8Z"></path>
                                    <path d="M9 10V6a3 3 0 0 1 6 0v4"></path></svg>
                            <p class="mt-4 text-sm font-bold">장바구니가 비어 있어요</p>
                            <p class="mt-2 text-xs text-black/35">마음에 드는 굿즈를 담아보세요.</p>
                        </div>
                    </div>
                </template>
            </main>
            <footer class="border-t border-black/5 bg-[#faf9f6] px-5 pb-10 pt-14 lg:px-9">
                <div class="mx-auto grid max-w-[1440px] gap-10 lg:grid-cols-[1.5fr_1fr_1fr_1fr]">
                    <div>
                        <a
                            href="<%= base %>/home.jsp"
                            class="flex items-center gap-2 text-lg font-black">
                            <span class="h-6 w-6 rotate-45 rounded-[7px] bg-gradient-to-br from-violet-500 to-[#ff4f7b]"></span>MOEBOX
                        </a>
                        <p class="mt-5 max-w-xs text-xs leading-6 text-black/60">게임과 애니메이션을 좋아하는 사람들을 위한 굿즈 편집숍.</p>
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
                                <a href="<%= base %>/community.jsp?kind=review">상품 후기</a>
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
    </body>
</html>
