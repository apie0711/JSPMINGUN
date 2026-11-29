<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" session="false" trimDirectiveWhitespaces="true" %>
<%@ page import="com.google.gson.Gson,com.google.gson.JsonObject,com.google.gson.JsonParseException,java.util.Map,java.util.HashMap,moebox.ProductDao,java.sql.SQLException" %>
<%@ include file="/WEB-INF/db.jsp" %>
<%
response.setHeader("Cache-Control", "no-store");
request.setCharacterEncoding("UTF-8");
Gson json = new Gson();
boolean read = "GET".equals(request.getMethod());
if (!read && !"POST".equals(request.getMethod())) {
    response.setStatus(405);
    response.setHeader("Allow", "GET, POST");
    out.print(json.toJson(Map.of("error", "지원하지 않는 요청입니다.")));
    return;
}
if (!read && (request.getContentType() == null || !request.getContentType().startsWith("application/json"))) {
    response.setStatus(415);
    out.print(json.toJson(Map.of("error", "JSON 요청이 필요해요.")));
    return;
}
try {
    javax.servlet.http.HttpSession current = request.getSession(!read);
    if (current == null) {
        out.print("{}");
        return;
    }
    synchronized (current) {
        @SuppressWarnings("unchecked")
        Map<Integer, Integer> cart = (Map<Integer, Integer>) current.getAttribute("cart");
        if (cart == null) {
            cart = new HashMap<>();
            current.setAttribute("cart", cart);
        }
        if (!read) {
            JsonObject input = json.fromJson(request.getReader(), JsonObject.class);
            if (input.has("action") && "checkout".equals(input.get("action").getAsString())) {
                Integer userId = (Integer) current.getAttribute("userId");
                if (userId == null) {
                    response.setStatus(401);
                    out.print(json.toJson(Map.of("error", "마이페이지에서 로그인한 뒤 주문해주세요.")));
                    return;
                }
                String method = input.has("paymentMethod") ? input.get("paymentMethod").getAsString() : "card";
                if (!"card".equals(method) && !"bank".equals(method)) throw new IllegalArgumentException();
                if (cart.isEmpty()) {
                    response.setStatus(409);
                    out.print(json.toJson(Map.of("error", "장바구니가 비어 있어요.")));
                    return;
                }
                long total = 0;
                long itemCount = 0;
                for (ProductDao.Product product : new ProductDao(this::openDatabase).list()) {
                    int quantity = cart.getOrDefault(product.id, 0);
                    total += (long) product.price * quantity;
                    itemCount += quantity;
                }
                long requestedCount = cart.values().stream().mapToLong(Integer::longValue).sum();
                if (itemCount != requestedCount) {
                    response.setStatus(409);
                    out.print(json.toJson(Map.of("error", "판매가 종료된 상품이 있어 결제할 수 없어요.")));
                    return;
                }
                java.time.LocalDate delivery = java.time.LocalDate.now(java.time.ZoneId.of("Asia/Seoul"));
                for (int days = 0; days < 3;) {
                    delivery = delivery.plusDays(1);
                    if (delivery.getDayOfWeek().getValue() < 6) days++;
                }
                try (Connection db = openDatabase()) {
                    db.setAutoCommit(false);
                    try (java.sql.PreparedStatement save = db.prepareStatement(
                             "INSERT INTO demo_orders (user_id, payment_method, total, item_count, delivery_date) "
                             + "VALUES (?, ?, ?, ?, ?)", java.sql.Statement.RETURN_GENERATED_KEYS);
                         java.sql.PreparedStatement saveItem = db.prepareStatement(
                             "INSERT INTO demo_order_items (order_id, product_id, quantity) VALUES (?, ?, ?)")) {
                        save.setInt(1, userId);
                        save.setString(2, method);
                        save.setLong(3, total);
                        save.setLong(4, itemCount);
                        save.setDate(5, java.sql.Date.valueOf(delivery));
                        save.executeUpdate();

                        int orderId;
                        try (java.sql.ResultSet keys = save.getGeneratedKeys()) {
                            if (!keys.next()) {
                                throw new SQLException("Missing order id.");
                            }
                            orderId = keys.getInt(1);
                        }

                        for (Map.Entry<Integer, Integer> item : cart.entrySet()) {
                            saveItem.setInt(1, orderId);
                            saveItem.setInt(2, item.getKey());
                            saveItem.setInt(3, item.getValue());
                            saveItem.addBatch();
                        }
                        saveItem.executeBatch();
                        db.commit();
                    } catch (SQLException failure) {
                        db.rollback();
                        throw failure;
                    }
                }
                cart.clear();
                out.print(json.toJson(Map.of("cart", cart, "total", total, "itemCount", itemCount,
                    "paymentMethod", method, "deliveryDate", delivery.toString())));
                return;
            }
            int id = input.get("id").getAsInt();
            int change = input.get("change").getAsInt();
            if (id < 1 || (change != 1 && change != -1)) throw new IllegalArgumentException();
            if (change > 0 && !new ProductDao(this::openDatabase).exists(id)) {
                response.setStatus(404);
                out.print(json.toJson(Map.of("error", "상품을 찾을 수 없어요.")));
                return;
            }
            int quantity = Math.min(99, cart.getOrDefault(id, 0) + change);
            if (quantity > 0) cart.put(id, quantity);
            else cart.remove(id);
        }
        out.print(json.toJson(cart));
    }
} catch (JsonParseException | IllegalArgumentException | IllegalStateException | NullPointerException error) {
    response.setStatus(400);
    out.print(json.toJson(Map.of("error", "상품과 수량을 확인해주세요.")));
} catch (SQLException error) {
    application.log("MOEBOX cart request failed", error);
    response.setStatus(500);
    out.print(json.toJson(Map.of("error", "장바구니를 갱신하지 못했어요.")));
}
%>
