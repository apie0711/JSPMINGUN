<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" session="false" %>
<%@ page import="com.google.gson.Gson,java.sql.PreparedStatement,java.sql.ResultSet,java.util.ArrayList,java.util.Map" %>
<%@ include file="/WEB-INF/db.jsp" %>
<%
response.setHeader("Cache-Control", "private, no-store");
if (!"GET".equals(request.getMethod())) {
    response.setHeader("Allow", "GET");
    response.sendError(405);
    return;
}
javax.servlet.http.HttpSession current = request.getSession(false);
Integer userId = current == null ? null : (Integer) current.getAttribute("userId");
if (userId == null) {
    response.sendError(401);
    return;
}
Gson json = new Gson();
try (Connection db = openDatabase(); PreparedStatement query = db.prepareStatement(
        "SELECT id, payment_method, total, item_count, delivery_date FROM demo_orders WHERE user_id=? ORDER BY id DESC")) {
    query.setInt(1, userId);
    ArrayList<Map<String, Object>> orders = new ArrayList<>();
    try (ResultSet rows = query.executeQuery()) {
        while (rows.next()) {
            orders.add(Map.of("id", rows.getInt("id"), "paymentMethod", rows.getString("payment_method"),
                "total", rows.getLong("total"), "itemCount", rows.getLong("item_count"),
                "deliveryDate", rows.getString("delivery_date")));
        }
    }
    out.print(json.toJson(orders));
} catch (SQLException error) {
    application.log("Could not load demo orders", error);
    response.setStatus(500);
    out.print(json.toJson(Map.of("error", "주문 내역을 불러오지 못했어요.")));
}
%>
