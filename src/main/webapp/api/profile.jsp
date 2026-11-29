<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" session="false" trimDirectiveWhitespaces="true" %>
<%@ page import="com.google.gson.Gson,com.google.gson.JsonParseException,java.sql.PreparedStatement,java.sql.ResultSet,java.util.Map" %>
<%@ include file="/WEB-INF/db.jsp" %>
<%!
private static class ProfileInput {
    String nickname;
}
%>
<%
response.setHeader("Cache-Control", "private, no-store");
request.setCharacterEncoding("UTF-8");
Gson json = new Gson();
boolean read = "GET".equals(request.getMethod());
if (!read && !"POST".equals(request.getMethod())) {
    response.setHeader("Allow", "GET, POST");
    response.sendError(405);
    return;
}
javax.servlet.http.HttpSession current = request.getSession(false);
Integer userId = current == null ? null : (Integer) current.getAttribute("userId");
if (userId == null) {
    response.sendError(401);
    return;
}
if (!read && (request.getContentType() == null || !request.getContentType().split(";", 2)[0].trim().equalsIgnoreCase("application/json"))) {
    response.sendError(415);
    return;
}
try (Connection db = openDatabase()) {
    String nickname;
    if (read) {
        try (PreparedStatement query = db.prepareStatement("SELECT nickname FROM users WHERE id=?")) {
            query.setInt(1, userId);
            try (ResultSet row = query.executeQuery()) {
                nickname = row.next() ? row.getString(1) : null;
            }
        }
    } else {
        ProfileInput input = json.fromJson(request.getReader(), ProfileInput.class);
        nickname = input == null || input.nickname == null ? "" : input.nickname.strip();
        if (nickname.length() < 2 || nickname.length() > 24 || nickname.matches("(?s).*[\\p{Cc}\\p{Cf}].*")) {
            throw new IllegalArgumentException();
        }
        try (PreparedStatement update = db.prepareStatement("UPDATE users SET nickname=? WHERE id=?")) {
            update.setString(1, nickname);
            update.setInt(2, userId);
            update.executeUpdate();
        }
    }
    out.print(json.toJson(Map.of("nickname", nickname == null ? "" : nickname)));
} catch (IllegalArgumentException | JsonParseException error) {
    response.setStatus(400);
    out.print(json.toJson(Map.of("error", "닉네임을 2~24자로 입력해주세요.")));
} catch (SQLException error) {
    application.log("Profile request failed", error);
    response.setStatus(500);
    out.print(json.toJson(Map.of("error", "프로필을 처리하지 못했어요.")));
}
%>
