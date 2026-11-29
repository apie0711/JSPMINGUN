<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %>
<%@ page import="java.sql.SQLException,java.util.List,java.util.UUID,moebox.CommunityDao,moebox.CommunityDao.Post,moebox.CommunityDao.Comment,moebox.ProductDao,moebox.ProductDao.Product" %>
<%@ include file="/WEB-INF/views/community/request.jspf" %>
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
    <link rel="stylesheet" href="<%= base %>/assets/community.css">
    <script src="<%= base %>/assets/navigation.js" defer></script>
</head>
<body class="community-page" data-context="<%= base %>">
<%@ include file="/WEB-INF/views/common/navigation.jspf" %>
<main class="community-main">
<%@ include file="/WEB-INF/views/community/navigation.jspf" %>
<main class="community-main">
    <% if (error != null) { %>
        <p class="community-error" role="alert"><%= esc(error) %></p>
    <% } %>

    <% if (form) { %>
<%@ include file="/WEB-INF/views/community/post-form.jspf" %>
    <% } else if (post != null) { %>
<%@ include file="/WEB-INF/views/community/post-detail.jspf" %>
<%@ include file="/WEB-INF/views/community/comments.jspf" %>
    <% } else { %>
<%@ include file="/WEB-INF/views/community/post-list.jspf" %>
    <% } %>
    <% if (post != null || form) { %><a class="community-back" href="<%= board %>?kind=<%= kind %>">목록으로</a><% } %>
</main>
<%@ include file="/WEB-INF/views/store/footer.jspf" %>

</body>
</html>
