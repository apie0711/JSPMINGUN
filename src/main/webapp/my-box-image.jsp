<%@ page pageEncoding="UTF-8" session="false" trimDirectiveWhitespaces="true" %>
<%@ page import="java.sql.PreparedStatement,java.sql.ResultSet" %>
<%@ include file="/WEB-INF/db.jsp" %>
<%
response.setHeader("Cache-Control", "private, no-store");
response.setHeader("X-Content-Type-Options", "nosniff");
javax.servlet.http.HttpSession current = request.getSession(false);
Integer userId = current == null ? null : (Integer) current.getAttribute("userId");
int id;
try {
    id = Integer.parseInt(request.getParameter("id"));
} catch (NumberFormatException error) {
    response.sendError(404);
    return;
}
if (userId == null || id <= 0) {
    response.sendError(404);
    return;
}
try (Connection db = openDatabase();
     PreparedStatement statement = db.prepareStatement(
         "SELECT media_type, image_data FROM collection_items WHERE id=? AND user_id=?")) {
    statement.setInt(1, id);
    statement.setInt(2, userId);
    try (ResultSet item = statement.executeQuery()) {
        if (!item.next()) {
            response.sendError(404);
            return;
        }
        byte[] image = item.getBytes("image_data");
        response.setContentType(item.getString("media_type"));
        response.setContentLength(image.length);
        out.clear();
        response.getOutputStream().write(image);
        response.getOutputStream().flush();
    }
} catch (SQLException error) {
    application.log("My Box image query failed", error);
    response.sendError(500);
}
%>
