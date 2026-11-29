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
<%@ include file="/WEB-INF/views/store/navigation.jspf" %>
<main>
<%@ include file="/WEB-INF/views/store/hero.jspf" %>
<%@ include file="/WEB-INF/views/store/categories.jspf" %>
<%@ include file="/WEB-INF/views/store/products.jspf" %>
<%@ include file="/WEB-INF/views/store/collection.jspf" %>
</main>
<%@ include file="/WEB-INF/views/store/product-admin.jspf" %>
<%@ include file="/WEB-INF/views/store/footer.jspf" %>
<%@ include file="/WEB-INF/views/store/account-dialog.jspf" %>
<%@ include file="/WEB-INF/views/store/cart-panel.jspf" %>
<div id="toast" role="status" class="fixed bottom-6 left-1/2 z-[60] -translate-x-1/2 rounded-full bg-white px-5 py-3 text-xs font-bold text-[#101118] shadow-2xl transition-all pointer-events-none translate-y-4 opacity-0">
</div>
</div>
<%@ include file="/WEB-INF/views/store/cart-templates.jspf" %>
</body>
</html>
