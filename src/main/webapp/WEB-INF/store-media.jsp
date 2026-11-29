<%@ page pageEncoding="UTF-8" session="false" trimDirectiveWhitespaces="true" %>
<%@ page import="java.sql.*,java.util.*,javax.servlet.http.Part,moebox.CommunityDao,moebox.CommunityImages" %>
<%@ include file="/WEB-INF/db.jsp" %>
<%
response.setHeader("Cache-Control", "no-store");
HttpSession current = request.getSession(false);
Integer member = current == null ? null : (Integer) current.getAttribute("userId");

if ("GET".equals(request.getMethod())) {
    if (member == null) {
        response.sendError(404);
        return;
    }
    try (Connection connection = openDatabase();
         PreparedStatement select = connection.prepareStatement(
             "SELECT media_type, image_data FROM user_profile_photos WHERE user_id=?")) {
        select.setInt(1, member);
        try (ResultSet image = select.executeQuery()) {
            if (!image.next()) {
                response.sendError(404);
                return;
            }
            byte[] content = image.getBytes("image_data");
            response.setContentType(image.getString("media_type"));
            response.setHeader("X-Content-Type-Options", "nosniff");
            response.setContentLength(content.length);
            out.clear();
            response.getOutputStream().write(content);
            return;
        }
    } catch (SQLException failure) {
        application.log("Profile photo read failed", failure);
        response.sendError(500);
        return;
    }
}

if (!"POST".equals(request.getMethod()) || member == null
        || current.getAttribute("storeMediaToken") == null
        || !current.getAttribute("storeMediaToken").equals(request.getParameter("token"))) {
    response.sendError(403);
    return;
}

String destination;
try {
    List<CommunityImages.Upload> images = new ArrayList<>();
    Collection<?> parts = (Collection<?>) request.getAttribute("storeMediaParts");
    for (Object entry : parts) {
        Part part = (Part) entry;
        if (!"photo".equals(part.getName()) || part.getSize() == 0) {
            continue;
        }
        if (images.size() >= CommunityImages.MAX_FILES) {
            throw new IllegalArgumentException();
        }
        try (java.io.InputStream input = part.getInputStream()) {
            images.add(CommunityImages.read(input));
        }
    }

    if ("profile".equals(request.getParameter("action"))) {
        if (images.size() != 1) {
            throw new IllegalArgumentException();
        }
        CommunityImages.Upload image = images.get(0);
        try (Connection connection = openDatabase();
             PreparedStatement save = connection.prepareStatement(
                 "INSERT INTO user_profile_photos (user_id, media_type, image_data) VALUES (?, ?, ?) "
                 + "ON DUPLICATE KEY UPDATE media_type=?, image_data=?")) {
            save.setInt(1, member);
            save.setString(2, image.type);
            save.setBytes(3, image.data);
            save.setString(4, image.type);
            save.setBytes(5, image.data);
            save.executeUpdate();
        }
        destination = "/login.jsp?photo=updated#profile-title";
    } else if ("review".equals(request.getParameter("action"))) {
        int product = Integer.parseInt(request.getParameter("product"));
        int rating = Integer.parseInt(request.getParameter("rating"));
        String title = Objects.toString(request.getParameter("title"), "").strip();
        String body = Objects.toString(request.getParameter("body"), "").strip();
        if (product <= 0 || rating < 1 || rating > 5 || title.isEmpty() || title.length() > 120
                || body.isEmpty() || body.length() > 4000) {
            throw new IllegalArgumentException();
        }
        try (Connection connection = openDatabase()) {
            if (!moebox.OrderPurchases.contains(connection, member, product)) {
                response.sendError(403, "이 상품을 구매한 회원만 후기를 작성할 수 있어요.");
                return;
            }
        }
        new CommunityDao(this::openDatabase).addPost(member, "review", product, rating, title, body, images);
        destination = "/product.jsp?id=" + product + "&tab=reviews#product-tabs";
    } else {
        response.sendError(400);
        return;
    }
} catch (IllegalArgumentException invalid) {
    response.sendError(400, "입력값을 확인해주세요. 사진은 JPG, PNG, GIF만 첨부할 수 있어요.");
    return;
} catch (SQLException failure) {
    application.log("MOEBOX media save failed", failure);
    if (failure.getErrorCode() == 1146 && "profile".equals(request.getParameter("action"))) {
        response.sendError(503, "프로필 사진 테이블을 찾을 수 없어요. 004-user-profile-photos.sql을 실행해주세요.");
    } else {
        response.sendError(500, "사진 또는 후기를 저장하지 못했어요.");
    }
    return;
}
response.setStatus(303);
response.setHeader("Location", request.getContextPath() + destination);
%>
