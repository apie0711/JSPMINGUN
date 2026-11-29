<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" session="false" %>
<%@ page import="java.util.List,java.util.Locale,java.sql.SQLException,moebox.ProductDao,moebox.ProductDao.Product" %>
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
String base = escape(request.getContextPath());
List<Product> products;
boolean databaseError = false;
try {
    products = new ProductDao().list();
} catch (SQLException error) {
    application.log("MOEBOX storefront query failed", error);
    products = List.of();
    databaseError = true;
}
%>
<!doctype html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>모에박스 | 애니 굿즈 쇼핑몰</title>
    <link rel="icon" href="<%= base %>/assets/favicon.png">
    <link rel="stylesheet" href="<%= base %>/assets/store.css">
    <script src="<%= base %>/assets/store.js" defer></script>
</head>
<body data-context="<%= base %>" data-database-error="<%= databaseError %>">
<div class="min-h-screen bg-[#faf9f6] text-[#191820] selection:bg-violet-200 selection:text-violet-950">
<div class="bg-[#7254d8] px-4 py-2 text-center text-[11px] font-bold tracking-[0.08em] text-white md:text-xs">신규 회원 가입 시 3,000원 쿠폰 즉시 지급<span class="mx-3 inline-block h-3 w-px bg-white/35 align-middle"></span>5만원 이상 무료배송</div>
<header class="sticky top-0 z-40 border-b border-black/6 bg-[#faf9f6]/88 backdrop-blur-xl">
<div class="mx-auto flex h-[72px] max-w-[1440px] items-center px-5 lg:px-9">
<button class="mr-4 lg:hidden" id="menu-toggle" aria-controls="mobile-menu" aria-expanded="false" aria-label="메뉴 열기"><svg class="" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 7h16M4 12h16M4 17h16"></path></svg>
</button><a href="#" class="group flex shrink-0 items-center gap-2" aria-label="모에박스 홈"><span class="grid h-8 w-8 rotate-45 place-items-center rounded-[9px] bg-gradient-to-br from-violet-500 to-[#ff6f8d] shadow-[0_7px_20px_rgba(114,84,216,.24)]"><span class="-rotate-45 text-[10px] font-black text-white">M</span></span><span class="text-xl font-black tracking-[-0.04em]">MOEBOX</span></a>
<nav class="ml-14 hidden items-center gap-8 text-sm font-semibold text-black/55 lg:flex"><a class="nav-link text-[#191820]" href="#new">NEW</a><a class="nav-link" href="#new">BEST</a><a class="nav-link" href="#category">카테고리</a><a class="nav-link" href="#exclusive">한정판</a><a class="nav-link" href="#exclusive">이벤트</a>
</nav>
<div class="ml-auto flex items-center gap-1 sm:gap-2">
<button class="icon-button" id="search-toggle" aria-controls="search-panel" aria-expanded="false" aria-label="검색"><svg class="" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="11" cy="11" r="7"></circle><path d="m20 20-4-4"></path></svg>
</button>
<button class="icon-button hidden sm:grid" data-open-account aria-label="로그인"><svg class="" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="4"></circle><path d="M4.5 21a7.5 7.5 0 0 1 15 0"></path></svg>
</button>
<button class="icon-button relative" id="cart-toggle" aria-label="장바구니"><svg class="" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 8h14l-1 13H6L5 8Z"></path><path d="M9 10V6a3 3 0 0 1 6 0v4"></path></svg><span id="cart-badge" hidden class="absolute right-0.5 top-0.5 grid h-4 min-w-4 place-items-center rounded-full bg-[#ff5475] px-1 text-[9px] font-black">1</span>
</button>
</div>
</div>
<div id="search-panel" hidden class="absolute left-0 right-0 top-full border-y border-black/8 bg-white p-4 shadow-xl">
<div class="mx-auto flex max-w-2xl items-center gap-3 rounded-xl border border-black/8 bg-[#f6f4f0] px-4"><svg class="text-black/40" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="11" cy="11" r="7"></circle><path d="m20 20-4-4"></path></svg><input id="search-input" aria-label="상품 검색" class="h-12 flex-1 bg-transparent text-sm outline-none placeholder:text-black/30" placeholder="찾고 싶은 캐릭터나 굿즈를 검색해보세요" value=""/>
<button id="search-close" class="text-xs font-bold text-violet-400">닫기</button>
</div>
</div>
<div id="mobile-menu" hidden class="border-t border-black/8 bg-white px-5 py-5 lg:hidden">
<nav class="grid gap-1 text-sm font-bold"><a href="#new" class="rounded-lg px-3 py-3 hover:bg-black/5">NEW</a><a href="#new" class="rounded-lg px-3 py-3 hover:bg-black/5">BEST</a><a href="#category" class="rounded-lg px-3 py-3 hover:bg-black/5">카테고리</a><a href="#exclusive" class="rounded-lg px-3 py-3 hover:bg-black/5">한정판</a><a href="#exclusive" class="rounded-lg px-3 py-3 hover:bg-black/5">이벤트</a>
<button class="mt-2 rounded-lg bg-[#191820] px-3 py-3 text-left text-white" data-open-account>로그인 / 회원가입</button>
</nav>
</div>
</header>
<main>
<section class="relative isolate min-h-[620px] overflow-hidden border-b border-black/5 bg-[#f2eefb] lg:min-h-[680px]">
<div class="absolute inset-y-0 right-0 w-full lg:w-[72%]"><img src="<%= base %>/assets/neon-heroes.png" alt="모에박스 오리지널 캐릭터 컬렉션" class="hero-image absolute inset-0 h-full w-full object-cover opacity-90"/>
<div class="absolute inset-0 bg-[linear-gradient(90deg,#f2eefb_0%,rgba(242,238,251,.96)_18%,rgba(242,238,251,.08)_68%,rgba(242,238,251,.22)_100%)]">
</div>
<div class="absolute inset-x-0 bottom-0 h-36 bg-gradient-to-t from-[#f2eefb] to-transparent">
</div>
</div>
<div class="relative mx-auto flex min-h-[620px] max-w-[1440px] items-center px-5 pb-20 pt-16 lg:min-h-[680px] lg:px-9">
<div class="max-w-[610px]">
<div class="mb-6 inline-flex items-center gap-2 rounded-full border border-violet-400/30 bg-violet-400/10 px-3 py-1.5 text-[11px] font-bold tracking-[.18em] text-violet-300 backdrop-blur"><span class="h-1.5 w-1.5 rounded-full bg-violet-500"></span>MOEBOX ORIGINAL 01</div>
<h1 class="shop-display shop-hero-title text-[48px] sm:text-[64px] lg:text-[76px]">좋아하는 세계를<br/><span class="text-gradient">내 방 한가운데.</span>
</h1>
<p class="mt-6 max-w-md text-sm leading-7 text-black/58 sm:text-base">취향을 깨우는 게임·애니메이션 굿즈 셀렉트 숍.<br class="hidden sm:block"/>모에박스에서 오직 나만의 컬렉션을 완성하세요.</p>
<div class="mt-9 flex flex-wrap gap-3"><a href="#new" class="primary-button">신상품 보러가기 <svg class="" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14"></path><path d="m14 7 5 5-5 5"></path></svg></a><a href="#category" class="secondary-button">카테고리 둘러보기</a>
</div>
<div class="mt-10 flex items-center gap-5 text-[10px] font-bold tracking-wider text-black/35"><span>ORIGINAL ART</span><i class="h-px w-7 bg-black/15"></i><span>LIMITED DROP</span><i class="h-px w-7 bg-black/15"></i><span>OFFICIAL MD</span>
</div>
</div>
</div>
<div class="absolute bottom-8 right-9 hidden items-center gap-3 text-[10px] font-bold tracking-[.2em] text-black/40 lg:flex">SCROLL TO EXPLORE <span class="h-px w-16 bg-black/20"></span>
</div>
</section>
<section id="category" class="mx-auto max-w-[1440px] px-5 py-20 lg:px-9 lg:py-28">
<div class="section-heading">
<div>
<p class="eyebrow">SHOP BY CATEGORY</p>
<h2>취향대로 골라봐</h2>
</div>
<button class="view-all" data-category="">전체 카테고리 <svg class="" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14"></path><path d="m14 7 5 5-5 5"></path></svg>
</button>
</div>
<div class="mt-9 grid grid-cols-2 gap-3 lg:grid-cols-4 lg:gap-5">
<button class="category-card group" data-category="피규어"><img src="<%= base %>/assets/neon-heroes.png" alt="" style="object-position:17% 21%"/>
<div class="absolute inset-0 bg-gradient-to-t from-[#080910] via-transparent to-white/5">
</div>
<div class="absolute inset-x-0 bottom-0 flex items-end justify-between p-4 text-left text-white sm:p-6">
<div>
<p class="text-[9px] font-bold tracking-[.18em] text-white/45 sm:text-[10px]">FIGURE</p>
<h3 class="shop-display mt-1 text-base sm:text-xl">피규어</h3>
</div><span class="grid h-8 w-8 place-items-center rounded-full bg-[#8b5cf6] opacity-0 transition-all duration-300 group-hover:opacity-100"><svg class="" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m9 18 6-6-6-6"></path></svg></span>
</div>
</button>
<button class="category-card group" data-category="아크릴 굿즈"><img src="<%= base %>/assets/neon-heroes.png" alt="" style="object-position:46% 48%"/>
<div class="absolute inset-0 bg-gradient-to-t from-[#080910] via-transparent to-white/5">
</div>
<div class="absolute inset-x-0 bottom-0 flex items-end justify-between p-4 text-left text-white sm:p-6">
<div>
<p class="text-[9px] font-bold tracking-[.18em] text-white/45 sm:text-[10px]">ACRYLIC</p>
<h3 class="shop-display mt-1 text-base sm:text-xl">아크릴 굿즈</h3>
</div><span class="grid h-8 w-8 place-items-center rounded-full bg-[#ff5874] opacity-0 transition-all duration-300 group-hover:opacity-100"><svg class="" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m9 18 6-6-6-6"></path></svg></span>
</div>
</button>
<button class="category-card group" data-category="패션 · 잡화"><img src="<%= base %>/assets/neon-heroes.png" alt="" style="object-position:78% 25%"/>
<div class="absolute inset-0 bg-gradient-to-t from-[#080910] via-transparent to-white/5">
</div>
<div class="absolute inset-x-0 bottom-0 flex items-end justify-between p-4 text-left text-white sm:p-6">
<div>
<p class="text-[9px] font-bold tracking-[.18em] text-white/45 sm:text-[10px]">FASHION</p>
<h3 class="shop-display mt-1 text-base sm:text-xl">패션 · 잡화</h3>
</div><span class="grid h-8 w-8 place-items-center rounded-full bg-[#34d399] opacity-0 transition-all duration-300 group-hover:opacity-100"><svg class="" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m9 18 6-6-6-6"></path></svg></span>
</div>
</button>
<button class="category-card group" data-category="포토카드"><img src="<%= base %>/assets/neon-heroes.png" alt="" style="object-position:60% 70%"/>
<div class="absolute inset-0 bg-gradient-to-t from-[#080910] via-transparent to-white/5">
</div>
<div class="absolute inset-x-0 bottom-0 flex items-end justify-between p-4 text-left text-white sm:p-6">
<div>
<p class="text-[9px] font-bold tracking-[.18em] text-white/45 sm:text-[10px]">PHOTO CARD</p>
<h3 class="shop-display mt-1 text-base sm:text-xl">포토 · 카드</h3>
</div><span class="grid h-8 w-8 place-items-center rounded-full bg-[#60a5fa] opacity-0 transition-all duration-300 group-hover:opacity-100"><svg class="" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m9 18 6-6-6-6"></path></svg></span>
</div>
</button>
</div>
</section>
<section id="new" class="border-y border-black/5 bg-white py-20 lg:py-28">
<div class="mx-auto max-w-[1440px] px-5 lg:px-9">
<div class="section-heading">
<div>
<p class="eyebrow">JUST DROPPED</p>
<h2 id="product-heading">새로 들어왔어요</h2>
</div>
<button class="view-all" data-category="">신상품 전체보기 <svg class="" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14"></path><path d="m14 7 5 5-5 5"></path></svg>
</button>
</div>
<div class="mt-9 grid grid-cols-2 gap-x-3 gap-y-9 lg:grid-cols-4 lg:gap-5">
<p id="product-status" class="col-span-full text-sm text-black/60" <% if (!products.isEmpty()) { %>hidden<% } %> role="status">
<%= databaseError ? "상품을 불러오지 못했어요. MySQL 연결을 확인해주세요." : "표시할 상품이 없어요." %>
</p>
<% for (Product product : products) {
    String position = safePosition(product.pos);
    String series = product.kind;
    String badge = "";
    String tone = "from-violet-700/70";
    switch (product.id) {
        case 1: series = "ORIGINAL SERIES"; badge = "NEW"; break;
        case 2: series = "MOEBOX EXCLUSIVE"; badge = "ONLY"; tone = "from-fuchsia-700/70"; break;
        case 3: series = "CYBER PLAYER"; badge = "BEST"; tone = "from-red-700/60"; break;
        case 4: series = "ORIGINAL SERIES"; tone = "from-indigo-700/60"; break;
        default: break;
    }
%>
<article class="product-card group" data-product-id="<%= product.id %>" data-kind="<%= escape(product.kind) %>" data-name="<%= escape(product.name) %>" data-price="<%= product.price %>" data-pos="<%= position %>">
<div class="relative aspect-[4/4.8] overflow-hidden rounded-[18px] bg-[#eeecf5] shadow-[0_12px_35px_rgba(39,32,70,.08)]">
<div class="absolute inset-0 bg-gradient-to-t <%= tone %> to-transparent opacity-55">
</div><img src="<%= base %>/assets/neon-heroes.png" alt="<%= escape(product.name) %>" style="object-position:<%= position %>" class="h-full w-full object-cover mix-blend-lighten transition duration-700 group-hover:scale-105"/>
<div class="absolute inset-0 bg-gradient-to-t from-[#0c0d14]/65 via-transparent to-transparent">
</div>
<% if (!badge.isEmpty()) { %><span class="absolute left-3 top-3 rounded bg-white px-2 py-1 text-[9px] font-black tracking-wider text-[#0a0b12]">
<%= badge %></span>
<% } %>
<button class="absolute right-3 top-3 grid h-9 w-9 place-items-center rounded-full border border-white/10 backdrop-blur-md transition bg-black/30 text-white/70 hover:bg-white hover:text-[#111]" data-like aria-pressed="false" aria-label="찜하기"><svg class="" width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20.8 5.7a5.4 5.4 0 0 0-7.6 0L12 6.9l-1.2-1.2a5.4 5.4 0 0 0-7.6 7.6L12 22l8.8-8.7a5.4 5.4 0 0 0 0-7.6Z"></path></svg>
</button>
<button data-add class="quick-add absolute bottom-3 left-3 right-3 flex h-11 items-center justify-center gap-2 rounded-lg bg-white text-xs font-black text-[#0a0b12] shadow-xl"><svg class="" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 8h14l-1 13H6L5 8Z"></path><path d="M9 10V6a3 3 0 0 1 6 0v4"></path></svg> 장바구니 담기</button>
</div>
<div class="pt-4">
<p class="text-[9px] font-bold tracking-[.14em] text-violet-400">
<%= escape(series) %>
</p>
<h3 class="mt-2 line-clamp-2 text-sm font-semibold leading-6 text-black/85 sm:text-[15px]">
<%= escape(product.name) %>
</h3>
<div class="mt-2 flex items-baseline gap-2"><span class="price-text text-sm font-extrabold sm:text-base">
<%= price(product.price) %></span>
<% if (product.oldPrice > 0) { %><span class="text-[11px] text-black/30 line-through">
<%= price(product.oldPrice) %></span>
<% } %>
</div>
</div>
</article>
<% } %>
</div>
</div>
</section>
<section id="exclusive" class="mx-auto max-w-[1440px] px-5 py-20 lg:px-9 lg:py-28">
<div class="relative min-h-[430px] overflow-hidden rounded-2xl border border-white/10 bg-[#171225]"><img src="<%= base %>/assets/neon-heroes.png" alt="모에박스 한정 컬렉션" class="absolute inset-0 h-full w-full object-cover object-[70%_40%] opacity-80"/>
<div class="absolute inset-0 bg-[linear-gradient(90deg,#151021_0%,rgba(21,16,33,.92)_35%,rgba(21,16,33,.08)_78%)]">
</div>
<div class="relative flex min-h-[430px] max-w-xl flex-col justify-center px-7 py-12 text-white sm:px-14">
<p class="eyebrow">MOEBOX EXCLUSIVE</p>
<h2 class="shop-display mt-3 text-4xl leading-tight sm:text-5xl">오직 여기서만,<br/>한정 드롭 컬렉션</h2>
<p class="mt-5 max-w-sm text-sm leading-6 text-white/55">매달 새로운 오리지널 아트워크와 굿즈를 공개합니다. 품절 후에는 다시 만날 수 없어요.</p>
<button class="primary-button mt-8 w-fit" data-category="키링">컬렉션 만나보기 <svg class="" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14"></path><path d="m14 7 5 5-5 5"></path></svg>
</button>
</div>
</div>
</section>
<section class="border-t border-black/5 bg-[#f4f1ea]">
<div class="mx-auto grid max-w-[1200px] grid-cols-1 divide-y divide-black/8 px-5 py-6 sm:grid-cols-3 sm:divide-x sm:divide-y-0 lg:px-9">
<div class="flex items-center gap-4 px-4 py-6 sm:justify-center"><svg class="text-violet-400" width="27" height="27" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 6h11v10H3z"></path><path d="M14 10h4l3 3v3h-7z"></path><circle cx="7" cy="18" r="2"></circle><circle cx="17" cy="18" r="2"></circle></svg>
<div>
<p class="text-sm font-bold">빠르고 안전한 배송</p>
<p class="mt-1 text-xs text-black/38">5만원 이상 구매 시 무료배송</p>
</div>
</div>
<div class="flex items-center gap-4 px-4 py-6 sm:justify-center"><svg class="text-violet-400" width="27" height="27" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3 5 6v5c0 4.7 2.8 8.2 7 10 4.2-1.8 7-5.3 7-10V6l-7-3Z"></path><path d="m9 12 2 2 4-4"></path></svg>
<div>
<p class="text-sm font-bold">정품만 취급</p>
<p class="mt-1 text-xs text-black/38">공식 라이선스 상품 100%</p>
</div>
</div>
<div class="flex items-center gap-4 px-4 py-6 sm:justify-center"><svg class="text-violet-400" width="27" height="27" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 7v5h-5"></path><path d="M4 17v-5h5"></path><path d="M18.5 12A7 7 0 0 0 6 7.5L4 10M5.5 12A7 7 0 0 0 18 16.5l2-2.5"></path></svg>
<div>
<p class="text-sm font-bold">간편한 교환·반품</p>
<p class="mt-1 text-xs text-black/38">수령 후 7일 이내 접수 가능</p>
</div>
</div>
</div>
</section>
</main>
<details id="admin" class="store-admin"><summary>상품 관리</summary>
<form id="admin-form" class="admin-form"><input type="hidden" name="id" value="0">
<label>관리자 키<input type="password" name="key" autocomplete="off" required="" value=""/>
</label>
<label>상품명<input name="name" required maxlength="120" value=""/>
</label>
<label>카테고리<select name="kind" required><option value="" selected="">선택</option><option>아크릴 굿즈</option><option>키링</option><option>포토카드</option><option>데스크 매트</option></select>
</label>
<label>판매가<input type="number" name="price" min="1" max="2147483647" required="" value=""/>
</label>
<label>정가 (선택)<input type="number" name="oldPrice" min="0" max="2147483647" value=""/>
</label>
<div class="admin-actions">
<button id="admin-save" class="primary-button">상품 등록</button>
<button id="admin-cancel" type="button" hidden>수정 취소</button>
</div>
</form>
<p id="admin-status" role="status">
</p>
<ul>
<% for (Product product : products) { %>
<li data-admin-id="<%= product.id %>" data-old-price="<%= product.oldPrice %>">
  <span>
<%= escape(product.name) %> · <%= price(product.price) %></span>
  <div class="admin-actions">
<button type="button" data-edit>수정</button>
<button type="button" data-delete>삭제</button>
</div>
</li>
<% } %>
</ul>
</details>
<footer class="border-t border-black/5 bg-[#faf9f6] px-5 pb-10 pt-14 lg:px-9">
<div class="mx-auto grid max-w-[1440px] gap-10 lg:grid-cols-[1.5fr_1fr_1fr_1fr]">
<div>
<div class="flex items-center gap-2 text-lg font-black"><span class="h-6 w-6 rotate-45 rounded-[7px] bg-gradient-to-br from-violet-500 to-[#ff4f7b]"></span><span>MOEBOX</span>
</div>
<p class="mt-5 max-w-xs text-xs leading-6 text-black/38">게임과 애니메이션을 사랑하는 사람들을 위한<br/>컬렉터블 라이프스타일 스토어.</p>
<div class="mt-5 flex gap-2">
<button class="social-button" aria-label="인스타그램"><svg class="" width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="3" width="18" height="18" rx="5"></rect><circle cx="12" cy="12" r="4"></circle><path d="M17.5 6.5h.01"></path></svg>
</button>
<button class="social-button" aria-label="유튜브"><svg class="" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M21 12c0 3.3-.4 5.3-1 6-.7.6-3.4 1-8 1s-7.3-.4-8-1c-.6-.7-1-2.7-1-6s.4-5.3 1-6c.7-.6 3.4-1 8-1s7.3.4 8 1c.6.7 1 2.7 1 6Z"></path><path d="m10 9 5 3-5 3Z"></path></svg>
</button>
</div>
</div>
<div>
<p class="text-[11px] font-black tracking-[.16em]">SHOP</p>
<ul class="mt-5 space-y-3 text-xs text-black/40">
<li><a href="#" class="hover:text-black">신상품</a>
</li>
<li><a href="#" class="hover:text-black">베스트</a>
</li>
<li><a href="#" class="hover:text-black">한정판</a>
</li>
<li><a href="#" class="hover:text-black">예약상품</a>
</li>
</ul>
</div>
<div>
<p class="text-[11px] font-black tracking-[.16em]">SUPPORT</p>
<ul class="mt-5 space-y-3 text-xs text-black/40">
<li><a href="#" class="hover:text-black">공지사항</a>
</li>
<li><a href="#" class="hover:text-black">자주 묻는 질문</a>
</li>
<li><a href="#" class="hover:text-black">배송·교환 안내</a>
</li>
<li><a href="#" class="hover:text-black">1:1 문의</a>
</li>
</ul>
</div>
<div>
<p class="text-[11px] font-black tracking-[.16em]">ABOUT</p>
<ul class="mt-5 space-y-3 text-xs text-black/40">
<li><a href="#" class="hover:text-black">브랜드 스토리</a>
</li>
<li><a href="#" class="hover:text-black">입점 문의</a>
</li>
<li><a href="#" class="hover:text-black">이용약관</a>
</li>
<li><a href="#" class="hover:text-black">개인정보처리방침</a>
</li>
</ul>
</div>
</div>
<div class="mx-auto mt-14 flex max-w-[1440px] flex-col gap-3 border-t border-black/7 pt-6 text-[10px] leading-5 text-black/30 sm:flex-row sm:items-center sm:justify-between">
<p>© 2025 MOEBOX. ALL RIGHTS RESERVED.</p>
<p>상호명 모에박스 · 대표 김모에 · 사업자등록번호 000-00-00000</p>
</div>
</footer>
<div id="account" role="dialog" aria-label="모에박스 계정" aria-modal="true" hidden class="fixed inset-0 z-50 grid place-items-center bg-black/75 p-4 backdrop-blur-sm">
<div class="relative w-full max-w-[430px] rounded-2xl border border-black/8 bg-white p-6 text-[#191820] shadow-2xl sm:p-8">
<button class="absolute right-5 top-5 text-black/40 hover:text-black" id="account-close" aria-label="닫기"><svg class="" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m6 6 12 12"></path><path d="M18 6 6 18"></path></svg>
</button>
<div class="mb-7 flex items-center gap-2 text-lg font-black"> MOEBOX</div>
<div class="flex border-b border-black/10">
<button class="auth-tab active" data-account-tab="login">로그인</button>
<button class="auth-tab" data-account-tab="signup">회원가입</button>
</div>
<form id="account-form" class="mt-6 space-y-3">
<label class="input-label">이메일<input type="email" maxLength="254" autoComplete="email" required="" name="email"/>
</label>
<label class="input-label">비밀번호<input type="password" minLength="8" maxLength="128" autoComplete="current-password" required="" name="password"/>
</label>
<label id="confirmation-row" class="input-label" hidden>비밀번호 확인<input type="password" name="confirmation" autocomplete="new-password">
</label>
<button id="account-submit" class="h-12 w-full rounded-lg bg-violet-600 text-sm font-extrabold text-white transition hover:bg-violet-500 disabled:opacity-50">로그인</button>
</form>
<div id="account-signed-in" hidden class="space-y-4">
<p id="account-email">
</p>
<button type="button" id="account-logout" class="primary-button">로그아웃</button>
</div>
<p id="account-error" role="alert" class="mt-3 text-sm text-red-800">
</p>
</div>
</div>
<div id="cart-panel" hidden role="dialog" aria-label="장바구니" aria-modal="true" class="fixed inset-0 z-50 transition pointer-events-auto" >
<div id="cart-backdrop" class="absolute inset-0 bg-black/70 backdrop-blur-sm transition-opacity opacity-100">
</div>
<aside class="absolute bottom-0 right-0 top-0 flex w-full max-w-[440px] flex-col border-l border-black/10 bg-white text-[#191820] shadow-2xl transition-transform duration-300 translate-x-0">
<div class="flex h-[72px] items-center justify-between border-b border-black/10 px-6">
<h2 class="text-lg font-extrabold">장바구니 <span id="cart-count" class="ml-1 text-sm text-violet-400">0</span>
</h2>
<button id="cart-close" aria-label="장바구니 닫기" class="text-black/50 hover:text-black"><svg class="" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m6 6 12 12"></path><path d="M18 6 6 18"></path></svg>
</button>
</div>
<div class="flex-1 overflow-y-auto p-6">
<div id="cart-lines" class="space-y-5">
</div>
</div>
<div class="border-t border-black/10 p-6">
<div class="flex justify-between text-sm"><span class="text-black/45">총 상품금액</span><strong id="cart-total" class="price-text text-lg">0원</strong>
</div>
<p class="mt-2 text-[10px] text-black/30">5만원 이상 구매 시 무료배송</p>
</div>
</aside>
</div>
<div id="toast" role="status" class="fixed bottom-6 left-1/2 z-[60] -translate-x-1/2 rounded-full bg-white px-5 py-3 text-xs font-bold text-[#101118] shadow-2xl transition-all pointer-events-none translate-y-4 opacity-0">
</div>
</div>
<template id="cart-template"><div class="flex gap-4"><div class="h-24 w-20 shrink-0 overflow-hidden rounded-lg bg-[#1c1d29]"><img data-cart-image alt="" class="h-full w-full object-cover"/></div><div class="min-w-0 flex-1"><p data-cart-kind class="truncate text-xs text-black/45"></p><h3 data-cart-name class="mt-1 truncate text-sm font-semibold"></h3><p data-cart-price class="price-text mt-2 text-sm font-bold"></p><div class="mt-2 flex h-7 w-fit items-center rounded-md border border-black/10"><button data-change="-1" aria-label="수량 줄이기" class="grid h-full w-8 place-items-center text-black/50 hover:text-black"><svg class="" width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 12h12"></path></svg></button><span data-cart-quantity class="w-7 text-center text-xs font-bold">0</span><button data-change="1" aria-label="수량 늘리기" class="grid h-full w-8 place-items-center text-black/50 hover:text-black"><svg class="" width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 12h12"></path><path d="M12 6v12"></path></svg></button></div></div></div></template>
<template id="empty-cart-template">
  <div class="grid h-full place-items-center text-center">
    <div>
      <svg class="mx-auto text-black/20" width="42" height="42" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 8h14l-1 13H6L5 8Z"></path><path d="M9 10V6a3 3 0 0 1 6 0v4"></path></svg>
      <p class="mt-4 text-sm font-bold">장바구니가 비어 있어요</p>
      <p class="mt-2 text-xs text-black/35">마음에 드는 굿즈를 담아보세요.</p>
    </div>
  </div>
</template>
</body>
</html>
