<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" session="false" %>
<%@ page import="java.util.List,java.util.Locale,java.sql.SQLException,java.sql.Connection,java.sql.PreparedStatement,java.sql.ResultSet,java.util.ArrayList,java.util.UUID,javax.servlet.http.HttpSession,moebox.CommunityDao.Post,moebox.ProductDao,moebox.ProductDao.Product" %>
<%@ include file="/WEB-INF/db.jsp" %>
<%
String activePage = "product";
String pageTitle = "상품 상세";
%>
<%!
private static String escape(String value) {
    if (value == null) return "";
    return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
        .replace(String.valueOf((char) 34), "&quot;").replace("'", "&#39;");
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
request.setCharacterEncoding("UTF-8");
String base = escape(request.getContextPath());
boolean databaseError = false;
Product detail = null;
try {
    int id = Integer.parseInt(request.getParameter("id"));
    if (id > 0) detail = new ProductDao(this::openDatabase).list().stream().filter(product -> product.id == id).findFirst().orElse(null);
} catch (NumberFormatException ignored) {
    // Invalid IDs use the same page as missing products.
} catch (SQLException failure) {
    application.log("Product lookup failed", failure);
    databaseError = true;
}
String selectedTab = request.getParameter("tab");
if (!"reviews".equals(selectedTab) && !"questions".equals(selectedTab)) {
    selectedTab = "details";
}
HttpSession viewer = request.getSession(false);
Integer member = viewer == null ? null : (Integer) viewer.getAttribute("userId");
String questionError = null;
String question = "";
List<String> questions = new ArrayList<>();
String questionToken = "";
if (detail != null && "questions".equals(selectedTab)) {
    if (member != null) {
        synchronized (viewer) {
            questionToken = (String) viewer.getAttribute("productQuestionToken");
            if (questionToken == null) {
                questionToken = UUID.randomUUID().toString();
                viewer.setAttribute("productQuestionToken", questionToken);
            }
        }
    }
    boolean submitQuestion = "POST".equals(request.getMethod());
    if (submitQuestion) {
        if (member == null || !questionToken.equals(request.getParameter("token"))) {
            response.sendError(403);
            return;
        }
        question = request.getParameter("question");
        question = question == null ? "" : question.strip();
        if (question.isEmpty() || question.length() > 1000) {
            response.setStatus(400);
            questionError = "질문을 1~1000자로 입력해주세요.";
        }
    }
    try (Connection connection = openDatabase()) {
        if (submitQuestion && questionError == null) {
            try (PreparedStatement insert = connection.prepareStatement(
                    "INSERT INTO product_questions (product_id, author_id, question) VALUES (?, ?, ?)")) {
                insert.setInt(1, detail.id);
                insert.setInt(2, member);
                insert.setString(3, question);
                insert.executeUpdate();
            }
            response.setStatus(303);
            response.setHeader("Location", request.getContextPath() + "/product.jsp?id=" + detail.id + "&tab=questions#product-tabs");
            return;
        }
        try (PreparedStatement select = connection.prepareStatement(
                "SELECT question FROM product_questions WHERE product_id=? ORDER BY id DESC")) {
            select.setInt(1, detail.id);
            try (ResultSet rows = select.executeQuery()) {
                while (rows.next()) {
                    questions.add(rows.getString("question"));
                }
            }
        }
    } catch (SQLException failure) {
        application.log("Product Q&A request failed", failure);
        questionError = "상품 Q&A를 처리하지 못했어요. 잠시 후 다시 시도해주세요.";
    }
} else if ("POST".equals(request.getMethod())) {
    response.sendError(400);
    return;
}
List<Post> reviews = List.of();
java.util.Map<Integer, List<Integer>> reviewPhotos = new java.util.HashMap<>();
boolean reviewError = false;
if (detail == null) {
    response.setStatus(databaseError ? 500 : 404);
} else {
    pageTitle = detail.name;
    try {
        reviews = new ArrayList<>();
        try (Connection connection = openDatabase();
             PreparedStatement select = connection.prepareStatement(
                 "SELECT p.id, p.title, p.body, p.rating, i.id AS image_id FROM community_posts p "
                 + "LEFT JOIN community_images i ON i.post_id=p.id WHERE p.kind='review' AND p.product_id=? ORDER BY p.id DESC, i.id DESC")) {
            select.setInt(1, detail.id);
            try (ResultSet rows = select.executeQuery()) {
                while (rows.next()) {
                    Post review = new Post();
                    review.id = rows.getInt("id");
                    review.title = rows.getString("title");
                    review.body = rows.getString("body");
                    review.rating = rows.getInt("rating");
                    if (!reviewPhotos.containsKey(review.id)) {
                        reviewPhotos.put(review.id, new ArrayList<>());
                        reviews.add(review);
                    }
                    int imageId = rows.getInt("image_id");
                    if (imageId > 0) {
                        reviewPhotos.get(review.id).add(imageId);
                    }
                }
            }
        }
    } catch (SQLException failure) {
        application.log("Product reviews lookup failed", failure);
        reviewError = true;
    }
}
String description = "";
String detailNote = "";
if (detail != null) {
    description = java.util.Map.of(
        "아크릴 굿즈", "책상이나 선반에 전시하기 좋은 아크릴 굿즈예요.",
        "키링", "열쇠나 가방에 달아 즐길 수 있는 키링이에요.",
        "포토카드", "바인더에 보관하거나 전시할 수 있는 포토카드예요.",
        "데스크 매트", "키보드와 마우스를 놓는 책상 위에 펼쳐 쓰는 데스크 매트예요."
    ).getOrDefault(detail.kind, "모에박스에서 판매하는 굿즈예요.");
    description = java.util.Map.of(
        "네온 블레이드 아크릴 스탠드", "네온빛 검을 든 블레이드를 책상 위에 세워보세요. 피규어 옆이나 모니터 아래에 두면 작은 공간에도 캐릭터가 눈에 띄어요.",
        "루미 코스믹 랜덤 키링", "우주 테마의 루미를 가방에 달고 다닐 수 있는 랜덤 키링이에요. 어떤 디자인을 만나게 될지는 개봉할 때 확인할 수 있어요.",
        "카이 제로 프레임 포토카드 SET", "카이의 제로 프레임 콘셉트를 담은 포토카드 세트예요. 좋아하는 카드는 투명 홀더에 끼워 책상 위에 전시해 보세요.",
        "미드나잇 파티 데스크 매트", "한밤의 파티 테마를 책상 위에 펼치는 데스크 매트예요. 키보드와 마우스를 올려두는 자리에 그림이 더해져요."
    ).getOrDefault(detail.name, description);
    if (detail.name.contains("사카모토 데이즈") && detail.name.contains("레이서")
            && detail.name.contains("키링")) {
        description = "레이서 콘셉트로 꾸민 사카모토 데이즈 캐릭터를 담은 아크릴 키링이에요. 타원형 프레임 안의 캐릭터 일러스트가 포인트라 가방 지퍼나 파우치에 달기 좋아요.";
    }
    detailNote = java.util.Map.of(
        "네온 블레이드 아크릴 스탠드", "부드러운 천으로 가볍게 닦아 관리해 주세요.",
        "루미 코스믹 랜덤 키링", "랜덤 상품이라 원하는 디자인을 지정해 주문할 수 없어요.",
        "카이 제로 프레임 포토카드 SET", "모서리가 구겨지지 않도록 슬리브에 넣어 보관해 보세요.",
        "미드나잇 파티 데스크 매트", "구매 전에 매트를 놓을 자리의 가로와 세로 공간을 확인해 주세요."
    ).getOrDefault(detail.name, "구성이나 크기가 궁금하면 상품 Q&A에 질문을 남겨주세요.");
    if (detail.name.contains("랜덤") && detail.name.contains("단품")) {
        detailNote = "랜덤 단품으로, 개봉하면 어떤 디자인이 들어 있는지 확인할 수 있어요.";
    }
}
%>
<%
boolean canReview = false;
boolean purchaseCheckFailed = false;
if (detail != null && member != null && "reviews".equals(selectedTab)) {
    try (Connection connection = openDatabase()) {
        canReview = moebox.OrderPurchases.contains(connection, member, detail.id);
    } catch (SQLException failure) {
        application.log("Review purchase check failed", failure);
        purchaseCheckFailed = true;
    }
}
double averageRating = reviews.stream().mapToInt(review -> review.rating).average().orElse(0);
String ratingText = String.format(Locale.KOREA, "%.1f", averageRating);
%>
<!doctype html>
<html lang="ko">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title><%= escape(pageTitle) %> | 모에박스</title>
        <link rel="icon" href="<%= base %>/assets/favicon.png">
        <link rel="stylesheet" href="<%= base %>/assets/store.css">
        <link rel="stylesheet" href="<%= base %>/assets/site.css">
        <link rel="stylesheet" href="<%= base %>/assets/pages/product.css">
        <link rel="stylesheet" href="<%= base %>/assets/theme.css">
        <link rel="stylesheet" href="<%= base %>/assets/pages/product-tabs.css">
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
                <section class="site-info">
                    <a class="detail-back" href="<%= base %>/new.jsp?view=all">← 상품 목록</a>
                    <% if (detail == null) { %>
                    <h1 class="shop-display"><%= databaseError ? "상품을 불러오지 못했어요" : "상품을 찾을 수 없어요" %></h1>
                    <% } else { %>
                    <div class="product-detail" data-product-id="<%= detail.id %>">
                        <img
                            src="<%= base %><%= detail.imagePath() %>"
                            alt="<%= escape(detail.name) %>"
                            style="object-position:<%= detail.hasPhoto() ? "50% 50%" : safePosition(detail.pos) %>">
                        <div>
                            <p class="eyebrow"><%= escape(detail.kind) %></p>
                            <h1 class="shop-display"><%= escape(detail.name) %></h1>
                            <% if (!reviewError) { %>
                            <a class="product-rating-summary" href="?id=<%= detail.id %>&amp;tab=reviews#product-tabs">
                                <span aria-hidden="true">★</span>
                                <% if (reviews.isEmpty()) { %>
                                첫 후기를 기다리고 있어요
                                <% } else { %>
                                <strong><%= ratingText %> / 5</strong> · 후기 <%= reviews.size() %>개
                                <% } %>
                            </a>
                            <% } %>
                            <p class="detail-price price-text">
                                <strong><%= price(detail.price) %></strong>
                                <% if (detail.oldPrice > detail.price) { %><del><%= price(detail.oldPrice) %></del><% } %>
                            </p>
                            <button type="button" data-add class="primary-button">장바구니 담기</button>
                            <a href="<%= base %>/cart.jsp" class="secondary-button">장바구니 보기</a>
                        </div>
                    </div>
                    <nav id="product-tabs" class="product-tabs" aria-label="상품 정보 메뉴">
                        <% for (String tab : List.of("details", "reviews", "questions")) { %>
                        <a href="?id=<%= detail.id %>&amp;tab=<%= tab %>#product-tabs"
                            <%= selectedTab.equals(tab) ? "aria-current=\"page\"" : "" %>>
                            <%= "details".equals(tab) ? "상세정보" : "reviews".equals(tab) ? "상품 후기 (" + reviews.size() + ")" : "상품 Q&amp;A" %>
                        </a>
                        <% } %>
                    </nav>
                    <% if ("details".equals(selectedTab)) { %>
                    <section class="product-tab-content">
                            <h2>상품 상세정보</h2>
                            <p><%= escape(description) %></p>
                            <dl class="detail-specs">
                                <dt>상품 번호</dt>
                                <dd><%= detail.id %></dd>
                                <dt>카테고리</dt>
                                <dd><%= escape(detail.kind) %></dd>
                            </dl>
                        <p><%= escape(detailNote) %></p>
                    </section>
                    <% } else if ("reviews".equals(selectedTab)) { %>
                    <section class="product-reviews" aria-labelledby="reviews-heading">
                        <h2 id="reviews-heading">상품 후기</h2>
                        <% if (canReview) { %>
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
                        <details class="product-review-form">
                            <summary>후기 쓰기</summary>
                            <form class="product-question-form" method="post" enctype="multipart/form-data"
                                action="<%= base %>/store-media">
                                <input type="hidden" name="action" value="review">
                                <input type="hidden" name="token" value="<%= mediaToken %>">
                                <input type="hidden" name="product" value="<%= detail.id %>">
                                <label>별점
                                    <select name="rating" required="required">
                                        <% for (int stars = 5; stars >= 1; stars--) { %>
                                        <option value="<%= stars %>"><%= stars %> / 5</option>
                                        <% } %>
                                    </select>
                                </label>
                                <label>제목 <input name="title" maxlength="120" required="required"></label>
                                <label for="review-content">후기 내용</label>
                                <textarea id="review-content" name="body" maxlength="4000" rows="5" required="required"></textarea>
                                <label>사진 (최대 5장, 장당 4MB)
                                    <input type="file" name="photo" accept="image/jpeg,image/png,image/gif" multiple="multiple">
                                </label>
                                <button class="primary-button" type="submit">후기 등록</button>
                            </form>
                        </details>
                        <% } else if (member == null) { %>
                        <a class="secondary-button" href="<%= base %>/login.jsp">로그인하고 후기 쓰기</a>
                        <% } else { %>
                        <p><%= purchaseCheckFailed ? "구매 내역을 확인하지 못했어요." : "이 상품을 구매한 회원만 후기를 작성할 수 있어요." %></p>
                        <% } %>
                        <% if (reviewError) { %>
                        <p>후기를 불러오지 못했어요.</p>
                        <% } else if (reviews.isEmpty()) { %>
                        <p>아직 등록된 후기가 없어요.</p>
                        <% } else { %>
                        <% for (Post review : reviews) { %>
                        <article class="product-review-card">
                            <p class="product-review-stars" aria-label="별점 <%= review.rating %> / 5">
                                <span aria-hidden="true"><%= "★★★★★".substring(0, review.rating) %><%= "☆☆☆☆☆".substring(review.rating) %></span>
                            </p>
                            <h3><%= escape(review.title) %></h3>
                            <p class="review-body"><%= escape(review.body) %></p>
                            <div class="product-review-photos">
                                <% for (int photo : reviewPhotos.get(review.id)) { %>
                                <a href="<%= base %>/community-image.jsp?id=<%= photo %>">
                                    <img src="<%= base %>/community-image.jsp?id=<%= photo %>" alt="후기 첨부 사진" loading="lazy">
                                </a>
                                <% } %>
                            </div>
                        </article>
                        <% } %>
                        <% } %>
                    </section>
                    <% } else { %>
                    <section class="product-reviews" aria-labelledby="questions-heading">
                        <h2 id="questions-heading">상품 Q&amp;A</h2>
                        <p>구성, 크기 등 이 상품에 대해 궁금한 점을 남겨주세요. 질문은 공개돼요.</p>
                        <% if (member != null) { %>
                        <form class="product-question-form" method="post"
                            action="?id=<%= detail.id %>&amp;tab=questions#product-tabs">
                            <input type="hidden" name="token" value="<%= escape(questionToken) %>">
                            <label for="product-question">질문 내용</label>
                            <textarea id="product-question" name="question" maxlength="1000" rows="4"
                                required="required"><%= escape(question) %></textarea>
                            <button type="submit" class="primary-button">질문 등록</button>
                        </form>
                        <% } else { %>
                        <a class="secondary-button"
                            href="<%= base %>/login.jsp">로그인하고 질문하기</a>
                        <% } %>
                        <% if (questionError != null) { %>
                        <p role="alert"><%= escape(questionError) %></p>
                        <% } else if (questions.isEmpty()) { %>
                        <p>아직 등록된 질문이 없어요.</p>
                        <% } %>
                        <% for (String item : questions) { %>
                        <article><p class="review-body"><strong>Q.</strong> <%= escape(item) %></p></article>
                        <% } %>
                    </section>
                    <% } %>
                    <% } %>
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
    </body>
</html>
