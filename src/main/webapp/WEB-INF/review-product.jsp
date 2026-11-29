<%@ page pageEncoding="UTF-8" session="false" trimDirectiveWhitespaces="true" %>
<%@ page import="java.sql.Connection,java.sql.PreparedStatement,java.sql.ResultSet,java.sql.SQLException" %>
<%@ include file="/WEB-INF/db.jsp" %>
<%
long postId = Long.parseLong(request.getParameter("id"));
try (Connection connection = openDatabase();
     PreparedStatement select = connection.prepareStatement(
         "SELECT product_id FROM community_posts WHERE id=? AND kind='review'")) {
    select.setLong(1, postId);
    try (ResultSet row = select.executeQuery()) {
        if (row.next()) {
            request.setAttribute("reviewProductId", row.getInt("product_id"));
        }
    }
} catch (SQLException failure) {
    throw new javax.servlet.ServletException("Could not check review route.", failure);
}
%>