<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" session="false" trimDirectiveWhitespaces="true" %>
<%@ page import="com.google.gson.Gson,com.google.gson.JsonParseException,java.sql.PreparedStatement,java.sql.ResultSet,java.util.HashSet,java.util.Map,java.util.Set,moebox.ProductDao" %>
<%@ include file="/WEB-INF/db.jsp" %>
<%!
private static class FavoriteChange {
    int productId;
    Boolean liked;
}
%>
<%
response.setHeader("Cache-Control", "no-store");
request.setCharacterEncoding("UTF-8");
Gson json = new Gson();
boolean read = "GET".equals(request.getMethod());
if (!read && !"POST".equals(request.getMethod())) {
    response.setStatus(405);
    response.setHeader("Allow", "GET, POST");
    return;
}

javax.servlet.http.HttpSession current = request.getSession(false);
Integer userId = current == null ? null : (Integer) current.getAttribute("userId");
if (userId == null) {
    if (!read) response.setStatus(401);
    out.print(json.toJson(read ? Map.of("signedIn", false, "products", java.util.List.of())
                              : Map.of("error", "프로필에서 로그인하면 상품을 찜할 수 있어요.")));
    return;
}

try (Connection connection = openDatabase()) {
    if (!read) {
        String contentType = request.getContentType();
        if (contentType == null || !contentType.split(";", 2)[0].trim().equalsIgnoreCase("application/json")) {
            response.setStatus(415);
            out.print(json.toJson(Map.of("error", "JSON 요청이 필요해요.")));
            return;
        }
        FavoriteChange change = json.fromJson(request.getReader(), FavoriteChange.class);
        if (change == null || change.productId <= 0 || change.liked == null) {
            throw new IllegalArgumentException();
        }
        String sql = change.liked
            ? "INSERT INTO product_favorites (user_id, product_id) SELECT ?, id FROM products WHERE id=? "
                + "ON DUPLICATE KEY UPDATE user_id=product_favorites.user_id"
            : "DELETE FROM product_favorites WHERE user_id=? AND product_id=?";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, userId);
            statement.setInt(2, change.productId);
            statement.executeUpdate();
        }
    }
    Set<Integer> ids = new HashSet<>();
    try (PreparedStatement statement = connection.prepareStatement(
            "SELECT product_id FROM product_favorites WHERE user_id=?")) {
        statement.setInt(1, userId);
        try (ResultSet rows = statement.executeQuery()) {
            while (rows.next()) ids.add(rows.getInt(1));
        }
    }
    java.util.List<ProductDao.Product> favorites = ids.isEmpty() ? java.util.List.of()
        : new ProductDao(this::openDatabase).list().stream()
            .filter(product -> ids.contains(product.id)).collect(java.util.stream.Collectors.toList());
    out.print(json.toJson(Map.of("signedIn", true, "products", favorites)));
} catch (IllegalArgumentException | JsonParseException error) {
    response.setStatus(400);
    out.print(json.toJson(Map.of("error", "상품 정보를 확인해주세요.")));
} catch (SQLException error) {
    application.log("MOEBOX favorites failed", error);
    response.setStatus(500);
    out.print(json.toJson(Map.of("error", "찜 목록을 불러오지 못했어요.")));
}
%>
