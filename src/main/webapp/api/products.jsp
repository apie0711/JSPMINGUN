<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" session="false" trimDirectiveWhitespaces="true" %>
<%@ page import="com.google.gson.Gson,com.google.gson.JsonParseException,java.util.Map,java.sql.SQLException,moebox.ProductDao,java.nio.charset.StandardCharsets,java.security.MessageDigest" %>
<%@ include file="/WEB-INF/db.jsp" %>
<%@ page import="com.google.gson.JsonObject" %>
<%@ page import="javax.servlet.http.Part,javax.servlet.ServletException,moebox.CommunityImages" %>
<%
response.setHeader("Cache-Control", "no-store");
request.setCharacterEncoding("UTF-8");
Gson json = new Gson();
ProductDao dao = new ProductDao(this::openDatabase);
String method = request.getMethod();

try {
    if ("GET".equals(method)) {
        out.print(json.toJson(dao.list()));
        return;
    }

    if (!"POST".equals(method)) {
        response.setStatus(405);
        response.setHeader("Allow", "GET, POST");
        out.print(json.toJson(Map.of("error", "지원하지 않는 요청입니다.")));
        return;
    }

    String configuredKey = System.getenv("MOEBOX_ADMIN_KEY");
    if (configuredKey == null || configuredKey.isBlank()) {
        String serverBase = System.getProperty("catalina.base");
        if (serverBase != null) {
            Path keyFile = Path.of(serverBase, "conf", "moebox-admin.key");
            if (Files.isRegularFile(keyFile)) {
                configuredKey = Files.readString(keyFile, StandardCharsets.UTF_8).strip();
            }
        }
    }
    String providedKey = request.getHeader("X-Admin-Key");
    if (configuredKey == null || configuredKey.isBlank() || providedKey == null
        || !MessageDigest.isEqual(configuredKey.getBytes(StandardCharsets.UTF_8),
                                 providedKey.getBytes(StandardCharsets.UTF_8))) {
        response.setStatus(403);
        out.print(json.toJson(Map.of("error", "관리자 키를 확인해주세요.")));
        return;
    }

    CommunityImages.Upload image = null;
    JsonObject input;
    String contentType = request.getContentType();
    if (contentType != null && contentType.startsWith("multipart/form-data")) {
        try {
            Part photo = request.getPart("photo");
            if (photo == null) throw new IllegalArgumentException("상품 이미지를 선택해주세요.");
            try (InputStream stream = photo.getInputStream()) {
                image = CommunityImages.read(stream);
            }
            input = json.fromJson(request.getParameter("product"), JsonObject.class);
        } catch (IllegalArgumentException error) {
            response.setStatus(400);
            out.print(json.toJson(Map.of("error", error.getMessage())));
            return;
        } catch (ServletException | IOException | IllegalStateException error) {
            response.setStatus(400);
            out.print(json.toJson(Map.of("error", "상품 이미지는 4MB까지 올릴 수 있어요.")));
            return;
        }
    } else {
        input = json.fromJson(request.getReader(), JsonObject.class);
    }
    if (input == null) throw new IllegalArgumentException();
    String action = input.has("action") ? input.get("action").getAsString() : "create";
    boolean changed;
    if ("delete".equals(action)) {
        if (image != null) throw new IllegalArgumentException();
        int id = input.has("id") ? input.get("id").getAsInt() : 0;
        if (id < 1) throw new IllegalArgumentException();
        changed = dao.delete(id);
    } else {
        if (!"create".equals(action) && !"update".equals(action)) throw new IllegalArgumentException();
        ProductDao.Product product = json.fromJson(input, ProductDao.Product.class);
        boolean update = "update".equals(action);
        if (product == null || !product.isValid() || (update && product.id < 1)) {
            throw new IllegalArgumentException();
        }
        changed = dao.save(product, update, image);
    }

    response.setStatus(changed ? ("create".equals(action) ? 201 : 200) : 404);
    out.print(json.toJson(changed ? Map.of("ok", true) : Map.of("error", "상품을 찾을 수 없어요.")));
} catch (JsonParseException | IllegalArgumentException | IllegalStateException | UnsupportedOperationException error) {
    response.setStatus(400);
    out.print(json.toJson(Map.of("error", "상품 정보와 가격을 확인해주세요.")));
} catch (SQLException error) {
    application.log("MOEBOX product request failed", error);
    response.setStatus(500);
    out.print(json.toJson(Map.of("error", "상품 데이터베이스에 연결할 수 없어요.")));
}
%>
