<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" session="false" %>
<%@ page import="java.util.List,java.util.ArrayList,java.util.UUID,java.sql.PreparedStatement,java.sql.ResultSet,moebox.CommunityImages,javax.servlet.ServletException,javax.servlet.http.Part" %>
<%@ include file="/WEB-INF/db.jsp" %>
<%!
private static String escape(String value) {
    return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
        .replace(String.valueOf((char) 34), "&quot;").replace("'", "&#39;");
}

private static class Entry {
    final int id;
    final String name;

    Entry(int id, String name) {
        this.id = id;
        this.name = name;
    }
}
%>
<%
response.setHeader("Cache-Control", "private, no-store");
request.setCharacterEncoding("UTF-8");
String base = escape(request.getContextPath());
String activePage = "my-box";
String pageTitle = "My Box";
javax.servlet.http.HttpSession current = request.getSession(false);
Integer userId = current == null ? null : (Integer) current.getAttribute("userId");
String token = "";
String message = "";
List<Entry> entries = new ArrayList<>();
boolean loadFailed = false;
boolean upload = "POST".equals(request.getMethod());
boolean editMode = !upload && "edit".equals(request.getParameter("mode"));
int selectedId = 0;
if (editMode) {
    try {
        selectedId = Integer.parseInt(request.getParameter("itemId"));
    } catch (NumberFormatException ignored) {}
}

if (upload && userId == null) {
    response.sendRedirect(base + "/login.jsp?next=my-box");
    return;
}
if (userId != null) {
    synchronized (current) {
        token = (String) current.getAttribute("myBoxToken");
        if (token == null) {
            token = UUID.randomUUID().toString();
            current.setAttribute("myBoxToken", token);
        }
    }
    if (upload) {
        try {
            Part photo = request.getPart("photo");
            if (!token.equals(request.getParameter("token"))) {
                response.sendError(403);
                return;
            }
            String name = request.getParameter("name");
            name = name == null ? "" : name.strip();
            String itemId = request.getParameter("itemId");
            boolean editing = itemId != null && !itemId.isBlank();
            editMode = editing;
            int id = editing ? Integer.parseInt(itemId) : 0;
            selectedId = id;
            boolean hasPhoto = photo != null && photo.getSize() > 0;
            if (name.isEmpty() || name.length() > 120 || (!editing && !hasPhoto)) {
                throw new IllegalArgumentException("굿즈 이름과 사진을 입력해주세요.");
            }
            CommunityImages.Upload image = null;
            if (hasPhoto) {
                try (InputStream input = photo.getInputStream()) {
                    image = CommunityImages.read(input);
                }
            }
            String sql = editing
                ? "UPDATE collection_items SET name=?" + (hasPhoto ? ", media_type=?, image_data=?" : "")
                    + " WHERE user_id=? AND id=?"
                : "INSERT INTO collection_items (name, media_type, image_data, user_id) VALUES (?, ?, ?, ?)";
            try (Connection db = openDatabase(); PreparedStatement statement = db.prepareStatement(sql)) {
                int parameter = 1;
                statement.setString(parameter++, name);
                if (image != null) {
                    statement.setString(parameter++, image.type);
                    statement.setBytes(parameter++, image.data);
                }
                statement.setInt(parameter++, userId);
                if (editing) statement.setInt(parameter, id);
                if (statement.executeUpdate() == 0) {
                    response.sendError(404);
                    return;
                }
            }
            response.sendRedirect(base + (editing ? "/my-box.jsp?mode=edit&updated=1&itemId=" + id
                                                  : "/my-box.jsp?added=1"));
            return;
        } catch (IllegalArgumentException error) {
            response.setStatus(400);
            message = error.getMessage();
        } catch (IllegalStateException | ServletException error) {
            response.setStatus(400);
            message = "JPG, PNG, GIF 사진 한 장을 4MB 이하로 첨부해주세요.";
        } catch (SQLException | IOException error) {
            application.log("My Box upload failed", error);
            response.setStatus(500);
            message = "사진을 저장하지 못했어요. 다시 시도해주세요.";
        }
    }
    try (Connection db = openDatabase(); PreparedStatement statement = db.prepareStatement(
            "SELECT id, name FROM collection_items WHERE user_id=? ORDER BY id DESC")) {
        statement.setInt(1, userId);
        try (ResultSet rows = statement.executeQuery()) {
            while (rows.next()) entries.add(new Entry(rows.getInt("id"), rows.getString("name")));
        }
    } catch (SQLException error) {
        application.log("My Box collection query failed", error);
        loadFailed = true;
    }
}
Entry selectedItem = null;
for (Entry item : entries) {
    if (item.id == selectedId) {
        selectedItem = item;
        break;
    }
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
        <link rel="stylesheet" href="<%= base %>/assets/pages/my-box.css">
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
            <main id="main-content" class="my-box">
                <header class="my-box-heading">
                    <h1 class="shop-display">My Box</h1>
                    <p>내가 모은 굿즈를 사진으로 기록하는 나만의 컬렉션</p>
                </header>
                <% if (userId == null) { %>
                    <section class="my-box-panel">
                        <h2>나의 굿즈 컬렉션</h2>
                        <p>로그인하면 굿즈 사진을 올리고 내 컬렉션을 볼 수 있어요.</p>
                        <a class="primary-button" href="<%= base %>/login.jsp?next=my-box">로그인</a>
                    </section>
                <% } else { %>
                    <section class="my-box-panel">
                        <nav class="my-box-modes" aria-label="굿즈 관리 모드">
                            <a href="<%= base %>/my-box.jsp" <%= editMode ? "" : "aria-current=\"page\"" %>>굿즈 추가</a>
                            <a href="<%= base %>/my-box.jsp?mode=edit" <%= editMode ? "aria-current=\"page\"" : "" %>>굿즈 수정</a>
                        </nav>
                        <% if (!editMode) { %>
                        <form method="post" enctype="multipart/form-data" action="<%= base %>/my-box.jsp">
                            <input type="hidden" name="token" value="<%= escape(token) %>">
                            <label>굿즈 이름<input name="name" maxlength="120" required></label>
                            <label>사진<input type="file" name="photo" accept="image/jpeg,image/png,image/gif" required></label>
                            <button class="primary-button" type="submit">컬렉션에 추가</button>
                        </form>
                        <% } else if (entries.isEmpty()) { %>
                            <p>수정할 굿즈가 없어요.</p>
                        <% } else { %>
                            <form class="my-box-picker" method="get" action="<%= base %>/my-box.jsp">
                                <input type="hidden" name="mode" value="edit">
                                <label>수정할 굿즈
                                    <select name="itemId" required onchange="this.form.requestSubmit()">
                                        <option value="">선택하세요</option>
                                        <% for (Entry item : entries) { %>
                                            <option value="<%= item.id %>" <%= item.id == selectedId ? "selected" : "" %>><%= escape(item.name) %></option>
                                        <% } %>
                                    </select>
                                </label>
                                <noscript><button class="primary-button" type="submit">선택</button></noscript>
                            </form>
                            <% if (selectedItem != null) { %>
                                <form method="post" enctype="multipart/form-data" action="<%= base %>/my-box.jsp">
                                    <input type="hidden" name="token" value="<%= escape(token) %>">
                                    <input type="hidden" name="itemId" value="<%= selectedItem.id %>">
                                    <label>굿즈 이름<input name="name" value="<%= escape(selectedItem.name) %>" maxlength="120" required></label>
                                    <label>새 사진 (선택)<input type="file" name="photo" accept="image/jpeg,image/png,image/gif"></label>
                                    <button class="primary-button" type="submit">변경 저장</button>
                                </form>
                            <% } %>
                        <% } %>
                        <p class="my-box-hint">JPG, PNG, GIF · 최대 4MB</p>
                        <% if (!message.isEmpty()) { %><p role="alert"><%= escape(message) %></p><% } %>
                        <% if ("1".equals(request.getParameter("added"))) { %><p role="status">굿즈를 추가했어요.</p><% } %>
                        <% if ("1".equals(request.getParameter("updated"))) { %><p role="status">굿즈를 수정했어요.</p><% } %>
                    </section>
                    <section class="my-box-gallery" aria-labelledby="collection-heading">
                        <h2 id="collection-heading">나의 굿즈 <span><%= entries.size() %>개</span></h2>
                        <% if (loadFailed) { %>
                            <p role="alert">컬렉션을 불러오지 못했어요.</p>
                        <% } else if (entries.isEmpty()) { %>
                            <p>첫 번째 굿즈 사진을 올려보세요.</p>
                        <% } else { %>
                            <ul>
                                <% for (Entry item : entries) { %>
                                    <li>
                                        <img src="<%= base %>/my-box-image.jsp?id=<%= item.id %>" alt="<%= escape(item.name) %>" loading="lazy">
                                        <h3><%= escape(item.name) %></h3>
                                    </li>
                                <% } %>
                            </ul>
                        <% } %>
                    </section>
                <% } %>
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
