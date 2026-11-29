<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" session="false" %>
<%@ page import="java.util.List,java.util.Locale,java.sql.SQLException,moebox.ProductDao,moebox.ProductDao.Product" %>
<% String activePage = "product"; String pageTitle = "상품 상세"; %>
<%@ include file="/WEB-INF/views/store/request.jspf" %>
<%
Product detail = null;
try {
    int id = Integer.parseInt(request.getParameter("id"));
    if (id > 0) detail = new ProductDao().list().stream().filter(product -> product.id == id).findFirst().orElse(null);
} catch (NumberFormatException ignored) {
    // Invalid IDs use the same page as missing products.
} catch (SQLException failure) {
    application.log("Product lookup failed", failure);
    databaseError = true;
}
if (detail == null) response.setStatus(databaseError ? 500 : 404);
%>
<%@ include file="/WEB-INF/views/store/page-start.jspf" %>
<%@ include file="/WEB-INF/views/store/product-detail.jspf" %>
<%@ include file="/WEB-INF/views/store/page-end.jspf" %>
