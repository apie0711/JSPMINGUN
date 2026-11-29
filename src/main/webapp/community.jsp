<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.UUID" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.io.IOException" %>
<%@ page import="javax.servlet.http.Part" %>
<%@ page import="moebox.CommunityImages" %>
<%@ page import="moebox.CommunityDao" %>
<%@ page import="moebox.CommunityDao.Post" %>
<%@ page import="moebox.CommunityDao.Comment" %>
<%@ page import="moebox.ProductDao" %>
<%@ page import="moebox.ProductDao.Product" %>
<%@ include file="/WEB-INF/db.jsp" %>
<%!
private static String esc(String s) {
    return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
        .replace(String.valueOf((char) 34), "&quot;").replace("'", "&#39;");
}
private static int number(String s) {
    try { return Math.max(0, Integer.parseInt(s)); }
    catch (NumberFormatException e) { return 0; }
}
private static String required(String value, int limit) {
    if (value == null || value.isBlank() || value.strip().length() > limit) {
        throw new IllegalArgumentException("입력 내용을 확인해주세요. 제목은 120자, 글은 4,000자, 댓글은 600자까지 쓸 수 있어요.");
    }
    return value.strip();
}
private static List<CommunityImages.Upload> readImages(javax.servlet.http.HttpServletRequest request)
        throws IOException, javax.servlet.ServletException {
    List<CommunityImages.Upload> images = new ArrayList<>();
    String type = request.getContentType();
    if (type == null || !type.startsWith("multipart/form-data")) {
        return images;
    }
    for (Part part : request.getParts()) {
        if (!"images".equals(part.getName()) || part.getSize() == 0) {
            continue;
        }
        if (images.size() >= CommunityImages.MAX_FILES) {
            throw new IllegalArgumentException("이미지를 최대 5장 첨부할 수 있어요.");
        }
        try (java.io.InputStream input = part.getInputStream()) {
            images.add(CommunityImages.read(input));
        }
    }
    return images;
}

private static int rating(String value) {
    int parsed = number(value);
    if (parsed < 1 || parsed > 5) throw new IllegalArgumentException("별점을 선택해주세요.");
    return parsed;
}
%>
<%
request.setCharacterEncoding("UTF-8");
response.setHeader("Cache-Control", "no-store");
String base = request.getContextPath();
String board = base + "/community.jsp";
Integer member = (Integer) session.getAttribute("userId");
String token = (String) session.getAttribute("communityToken");
if (token == null) {
    token = UUID.randomUUID().toString();
    session.setAttribute("communityToken", token);
}
if ("POST".equals(request.getMethod())
        && request.getContentType() != null
        && request.getContentType().startsWith("multipart/form-data")) {
    try {
        request.getParts();
    } catch (IllegalStateException | IOException | javax.servlet.ServletException invalidUpload) {
        response.sendError(413, "이미지는 한 장당 4MB, 최대 5장까지 첨부할 수 있어요.");
        return;
    }
}
String kind = "review".equals(request.getParameter("kind")) ? "review" : "topic";
boolean popular = "popular".equals(request.getParameter("sort"));
String sort = popular ? "popular" : "latest";
int id = number(request.getParameter("id"));
int pageNumber = Math.max(1, Math.min(100000, number(request.getParameter("p"))));
String view = request.getParameter("view");
boolean write = "write".equals(view) && member != null && id == 0;
boolean edit = "edit".equals(view);
String error = null;
CommunityDao dao = new CommunityDao(this::openDatabase);
ProductDao productDao = new ProductDao(this::openDatabase);
Post post = null;
List<Post> posts = List.of();
List<Comment> comments = List.of();
List<Integer> imageIds = List.of();
List<Product> products = List.of();

try {
    if ("POST".equals(request.getMethod())) {
        if (member == null || !token.equals(request.getParameter("token"))) {
            response.sendError(403);
            return;
        }
        String action = request.getParameter("action");
        if ("create".equals(action)) {
            int product = number(request.getParameter("product"));
            int stars = "review".equals(kind) ? rating(request.getParameter("rating")) : 0;
            if ("review".equals(kind) && !productDao.exists(product)) {
                throw new IllegalArgumentException("후기를 남길 상품을 선택해주세요.");
            }
            id = dao.addPost(member, kind, product, stars, required(request.getParameter("title"), 120),
                required(request.getParameter("body"), 4000),
                "topic".equals(kind) ? readImages(request) : List.of());
        } else {
            post = dao.find(id);
            if (post == null) { response.sendError(404); return; }
            kind = post.kind;
            int commentId = number(request.getParameter("comment"));
            boolean changed = true;
            if ("edit".equals(action) || "delete".equals(action)) {
                if (post.author != member) { response.sendError(403); return; }
                if ("edit".equals(action)) {
                    int stars = "review".equals(kind) ? rating(request.getParameter("rating")) : 0;
                    changed = dao.editPost(id, member, required(request.getParameter("title"), 120),
                        required(request.getParameter("body"), 4000), stars,
                        "topic".equals(kind) ? readImages(request) : List.of());
                } else {
                    changed = dao.deletePost(id, member);
                    id = 0;
                }
            } else if ("comment".equals(action)) {
                dao.addComment(id, member, required(request.getParameter("body"), 600));
            } else if ("edit-comment".equals(action)) {
                changed = dao.editComment(id, commentId, member, required(request.getParameter("body"), 600));
            } else if ("delete-comment".equals(action)) {
                changed = dao.deleteComment(id, commentId, member);
            } else {
                response.sendError(400);
                return;
            }
            if (!changed) { response.sendError(404); return; }
        }
        response.setStatus(303);
        response.setHeader("Location", board + (id > 0 ? "?id=" + id + "&sort=" + sort : "?kind=" + kind + "&sort=" + sort));
        return;
    } else if (!"GET".equals(request.getMethod())) {
        response.setHeader("Allow", "GET, POST");
        response.sendError(405);
        return;
    }
} catch (IllegalArgumentException invalid) {
    response.setStatus(400);
    error = invalid.getMessage();
} catch (SQLException failure) {
    application.log("Community write failed", failure);
    response.setStatus(500);
    error = "저장하지 못했어요. 잠시 후 다시 시도해주세요.";
}

try {
    if (id > 0) {
        post = dao.find(id);
        if (post == null) { response.sendError(404); return; }
        kind = post.kind;
        if (edit && (member == null || post.author != member)) { response.sendError(403); return; }
        comments = dao.comments(id);
        imageIds = new CommunityImages(this::openDatabase).ids(id);
    } else if (write && "review".equals(kind)) {
        products = productDao.list();
    } else if (!write) {
        posts = dao.list(kind, (pageNumber - 1) * 20, popular);
    }
} catch (SQLException failure) {
    application.log("Community read failed", failure);
    response.setStatus(500);
    error = "커뮤니티를 불러오지 못했어요.";
}
boolean review = "review".equals(kind);
boolean form = write || (post != null && edit);
String heading = review ? "상품 후기" : "자유게시판";
%>
<% String activePage = "community"; %>
<!doctype html>
<html lang="ko">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title><%= heading %> | 모에박스</title>
        <link rel="icon" href="<%= base %>/assets/favicon.png">
        <link rel="stylesheet" href="<%= base %>/assets/store.css">
        <link rel="stylesheet" href="<%= base %>/assets/site.css">
        <link rel="stylesheet" href="<%= base %>/assets/pages/community.css">
        <link rel="stylesheet" href="<%= base %>/assets/theme.css">
        <script src="<%= base %>/assets/theme.js"></script>
        <script src="<%= base %>/assets/navigation.js" defer></script>
    </head>
    <body class="community-page" data-context="<%= base %>">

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
        <main class="community-main">
            <nav class="community-tabs" aria-label="커뮤니티 메뉴">
                <a href="<%= board %>?kind=topic" <%= review ? "" : "aria-current=\"page\"" %>>자유게시판</a>
                <a href="<%= board %>?kind=review" <%= review ? "aria-current=\"page\"" : "" %>>상품 후기</a>
            </nav>
            <main class="community-main">
                <% if (error != null) { %>
                <p class="community-error" role="alert"><%= esc(error) %></p>
                <% } %>

                <% if (form) { %>
                <h1 class="shop-display"><%= edit ? "글 수정" : review ? "후기 쓰기" : "글 쓰기" %></h1>
                <form class="community-form" method="post" enctype="multipart/form-data"
                    action="<%= board %>?kind=<%= kind %>&amp;sort=<%= sort %>&amp;view=<%= edit ? "edit&amp;id=" + id : "write" %>">
                    <input type="hidden" name="token" value="<%= esc(token) %>">
                    <input type="hidden" name="action" value="<%= edit ? "edit" : "create" %>">
                    <% if (review) { %>
                    <% if (edit) { %>
                    <p class="community-meta">상품 · <%= post.productName == null ? "삭제된 상품" : esc(post.productName) %></p>
                    <% } else { %>
                    <label>상품
                        <select name="product" required>
                            <option value="">상품 선택</option>
                            <% for (Product product : products) { %>
                            <option value="<%= product.id %>" <%= number(request.getParameter("product")) == product.id ? "selected" : "" %>><%= esc(product.name) %></option>
                            <% } %>
                        </select>
                    </label>
                    <% } %>
                    <label>별점
                        <select name="rating" required>
                            <option value="">별점 선택</option>
                            <% for (int stars = 5; stars >= 1; stars--) { %>
                            <option value="<%= stars %>" <%= (error != null ? number(request.getParameter("rating")) : edit ? post.rating : 0) == stars ? "selected" : "" %>><%= stars %> / 5</option>
                            <% } %>
                        </select>
                    </label>
                    <% } %>
                    <label>제목<input name="title" maxlength="120" required value="<%= esc(error != null ? request.getParameter("title") : edit ? post.title : "") %>">
                    </label>
                    <label>내용<textarea name="body" rows="8" maxlength="4000" required><%= esc(error != null ? request.getParameter("body") : edit ? post.body : "") %></textarea>
                    </label>
                    <% if (!review) { %>
                        <label>
                            이미지 첨부
                            <input type="file" name="images" accept="image/jpeg,image/png,image/gif" multiple>
                        </label>
                        <p class="community-meta">JPG, PNG, GIF · 한 장당 최대 4MB · 최대 5장. 가장 최근에 추가한 이미지가 먼저 표시돼요.</p>
                        <% if (edit && !imageIds.isEmpty()) { %>
                            <p class="community-meta">현재 첨부 이미지 <%= imageIds.size() %>장</p>
                        <% } %>
                    <% } %>
                    <button class="primary-button">저장</button>
                </form>
                <% } else if (post != null) { %>
                <article class="community-card">
                    <% if (review) { %>
                    <p class="community-rating">★ <%= post.rating %> / 5 · <%= post.productName == null ? "삭제된 상품" : esc(post.productName) %></p>
                    <% } %>
                    <h1 class="shop-display"><%= esc(post.title) %></h1>
                    <p class="community-meta"><%= esc(post.nickname == null ? "회원 " + post.author : post.nickname) %> · <time><%= post.createdAt.toLocalDateTime().toLocalDate() %></time></p>
                    <p class="community-body"><%= esc(post.body) %></p>
                    <% if (!imageIds.isEmpty()) { %>
                        <div class="community-images" aria-label="첨부 이미지">
                            <% for (int i = 0; i < imageIds.size(); i++) { %>
                                <figure>
                                    <img
                                        src="<%= base %>/community-image.jsp?id=<%= imageIds.get(i) %>"
                                        alt="첨부 이미지 <%= i + 1 %>"
                                        loading="lazy">
                                    <figcaption class="community-meta">이미지 <%= i + 1 %></figcaption>
                                </figure>
                            <% } %>
                        </div>
                    <% } %>
                    <% if (member != null && post.author == member) { %>
                    <div class="community-actions">
                        <a href="<%= board %>?id=<%= id %>&amp;sort=<%= sort %>&amp;view=edit">수정</a>
                        <form
                            method="post"
                            action="<%= board %>?id=<%= id %>&amp;sort=<%= sort %>"
                            onsubmit="return confirm('글과 댓글을 삭제할까요?')">
                            <input type="hidden" name="token" value="<%= esc(token) %>">
                            <button name="action" value="delete">삭제</button>
                        </form>
                    </div>
                    <% } %>
                </article>
                <section class="community-comments" aria-labelledby="comments">
                    <h2 id="comments" class="shop-display">댓글 <%= comments.size() %></h2>
                    <% if (comments.isEmpty()) { %><p class="community-meta">아직 댓글이 없어요.</p><% } %>
                    <% for (Comment comment : comments) { %>
                    <article class="community-comment">
                        <p class="community-meta"><%= esc(comment.nickname == null ? "회원 " + comment.author : comment.nickname) %> · <time><%= comment.createdAt.toLocalDateTime().toLocalDate() %></time></p>
                        <p class="community-body"><%= esc(comment.body) %></p>
                        <% if (member != null && comment.author == member) { %>
                        <div class="community-actions">
                            <details>
                                <summary>수정</summary>
                                <form
                                    class="community-form"
                                    method="post"
                                    action="<%= board %>?id=<%= id %>&amp;sort=<%= sort %>">
                                    <input type="hidden" name="token" value="<%= esc(token) %>">
                                    <input type="hidden" name="comment" value="<%= comment.id %>">
                                    <label>댓글 내용<textarea name="body" rows="2" maxlength="600" required><%= esc(comment.body) %></textarea>
                                    </label>
                                    <button class="primary-button" name="action" value="edit-comment">댓글 저장</button>
                                </form>
                            </details>
                            <form
                                method="post"
                                action="<%= board %>?id=<%= id %>&amp;sort=<%= sort %>"
                                onsubmit="return confirm('댓글을 삭제할까요?')">
                                <input type="hidden" name="token" value="<%= esc(token) %>">
                                <input type="hidden" name="comment" value="<%= comment.id %>">
                                <button name="action" value="delete-comment">삭제</button>
                            </form>
                        </div>
                        <% } %>
                    </article>
                    <% } %>
                    <% if (member != null) { %>
                    <form
                        class="community-form"
                        method="post"
                        action="<%= board %>?id=<%= id %>&amp;sort=<%= sort %>">
                        <input type="hidden" name="token" value="<%= esc(token) %>">
                        <label>댓글<textarea name="body" maxlength="600" rows="3" required></textarea>
                        </label>
                        <button class="primary-button" name="action" value="comment">댓글 등록</button>
                    </form>
                    <% } else { %>
                    <a
                        class="community-login"
                        href="<%= base %>/login.jsp?return=community&amp;id=<%= id %>">로그인하고 댓글 쓰기</a>
                    <% } %>
                </section>
                <% } else { %>
                <div class="community-heading">
                    <h1 class="shop-display"><%= heading %></h1>
                    <% if (member != null) { %>
                    <a
                        class="primary-button"
                        href="<%= board %>?kind=<%= kind %>&amp;view=write"><%= review ? "후기 쓰기" : "글 쓰기" %></a>
                    <% } else { %>
                    <a
                        class="primary-button"
                        href="<%= base %>/login.jsp?return=community&amp;kind=<%= kind %>">로그인하고 글 쓰기</a>
                    <% } %>
                </div>
                <% if (posts.isEmpty()) { %>
                <p class="community-card community-meta"><%= review ? "아직 등록된 상품 후기가 없어요." : "아직 등록된 게시글이 없어요." %></p>
                <% } %>
                <nav class="community-sort" aria-label="게시글 정렬">
                    <a href="?kind=<%= kind %>&amp;sort=latest" <%= popular ? "" : "aria-current=\"page\"" %>>
                        최신순
                    </a>
                    <a href="?kind=<%= kind %>&amp;sort=popular" <%= popular ? "aria-current=\"page\"" : "" %>>
                        인기순
                    </a>
                </nav>
                <ul class="community-list">
                    <% for (int i = 0; i < Math.min(20, posts.size()); i++) {
                Post item = posts.get(i);
            %>
                    <li>
                        <a href="<%= board %>?id=<%= item.id %>&amp;sort=<%= sort %>">
                            <% if (review) { %><span class="community-rating">★ <%= item.rating %> / 5 · <%= item.productName == null ? "삭제된 상품" : esc(item.productName) %></span><% } %>
                            <strong>
                                <span class="community-meta"><%= (pageNumber - 1) * 20 + i + 1 %>.</span> <%= esc(item.title) %></strong>
                            <span class="community-meta"><%= esc(item.nickname == null ? "회원 " + item.author : item.nickname) %> · <%= item.createdAt.toLocalDateTime().toLocalDate() %> · 댓글 <%= item.comments %></span>
                        </a>
                    </li>
                    <% } %>
                </ul>
                <nav class="community-actions" aria-label="페이지">
                    <% if (pageNumber > 1) { %><a href="?kind=<%= kind %>&amp;sort=<%= sort %>&amp;p=<%= pageNumber - 1 %>">이전</a><% } %>
                    <% if (posts.size() > 20 && pageNumber < 100000) { %><a href="?kind=<%= kind %>&amp;sort=<%= sort %>&amp;p=<%= pageNumber + 1 %>">다음</a><% } %>
                </nav>
                <% } %>
                <% if (post != null || form) { %><a
                    class="community-back"
                    href="<%= board %>?kind=<%= kind %>&amp;sort=<%= sort %>">목록으로</a><% } %>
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

        </body>
    </html>
