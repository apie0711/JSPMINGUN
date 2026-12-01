<%@ page pageEncoding="UTF-8" session="false" trimDirectiveWhitespaces="true" %>
<%@ page import="moebox.CommunityImages,moebox.ProductDao,java.sql.SQLException" %>
<%@ include file="/WEB-INF/db.jsp" %>
<%
int id;
try {
    id = Integer.parseInt(request.getParameter("id"));
} catch (NumberFormatException invalid) {
    response.sendError(404);
    return;
}
CommunityImages.Upload image;
try {
    image = id > 0 ? new ProductDao(this::openDatabase).findImage(id) : null;
} catch (SQLException failure) {
    application.log("Could not load product image", failure);
    response.sendError(500);
    return;
}
if (image == null) {
    response.sendError(404);
    return;
}
response.setContentType(image.type);
response.setContentLength(image.data.length);
response.setHeader("X-Content-Type-Options", "nosniff");
response.setHeader("Cache-Control", "no-store");
out.clear();
response.getOutputStream().write(image.data);
response.getOutputStream().flush();
%>
