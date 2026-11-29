<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" session="false" trimDirectiveWhitespaces="true" %>
<%@ page import="com.google.gson.Gson,com.google.gson.JsonObject,com.google.gson.JsonParseException,java.util.Map,java.util.Locale,java.sql.SQLException,java.security.GeneralSecurityException,moebox.AccountDao" %>
<%@ include file="/WEB-INF/db.jsp" %>
<%@ page import="moebox.RememberLogin" %>
<%
response.setHeader("Cache-Control", "no-store");
request.setCharacterEncoding("UTF-8");
Gson json = new Gson();
if ("GET".equals(request.getMethod())) {
    javax.servlet.http.HttpSession current = request.getSession(false);
    String email = current == null ? null : (String) current.getAttribute("email");
    out.print(json.toJson(Map.of("email", email == null ? "" : email)));
    return;
}
if (!"POST".equals(request.getMethod())) {
    response.setStatus(405);
    response.setHeader("Allow", "GET, POST");
    out.print(json.toJson(Map.of("error", "지원하지 않는 요청입니다.")));
    return;
}
if (request.getContentType() == null || !request.getContentType().startsWith("application/json")) {
    response.setStatus(415);
    out.print(json.toJson(Map.of("error", "JSON 요청이 필요해요.")));
    return;
}
try {
    JsonObject input = json.fromJson(request.getReader(), JsonObject.class);
    String action = input.get("action").getAsString();
    if ("logout".equals(action)) {
        javax.servlet.http.HttpSession current = request.getSession(false);
        if (current != null) current.invalidate();
        RememberLogin.forget(request, response);
        out.print(json.toJson(Map.of("email", "")));
        return;
    }
    if (!"login".equals(action) && !"signup".equals(action)) throw new IllegalArgumentException();
    String email = input.get("email").getAsString().strip().toLowerCase(Locale.ROOT);
    String password = input.get("password").getAsString();
    if (email.length() > 254 || !email.matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+")
        || password.length() < 8 || password.length() > 128) throw new IllegalArgumentException();
    AccountDao accounts = new AccountDao(this::openDatabase);
    int userId = "signup".equals(action) ? accounts.signup(email, password) : accounts.login(email, password);
    if (userId == 0) {
        response.setStatus(401);
        out.print(json.toJson(Map.of("error", "이메일이나 비밀번호가 올바르지 않아요.")));
        return;
    }
    RememberLogin.issue(request, response, userId);
    javax.servlet.http.HttpSession current = request.getSession(true);
    request.changeSessionId();
    current.setAttribute("userId", userId);
    current.setAttribute("email", email);
    out.print(json.toJson(Map.of("email", email)));
} catch (JsonParseException | IllegalArgumentException | IllegalStateException | NullPointerException error) {
    response.setStatus(400);
    out.print(json.toJson(Map.of("error", "이메일과 비밀번호(8~128자)를 확인해주세요.")));
} catch (SQLException error) {
    if (error.getErrorCode() == 1062) {
        response.setStatus(409);
        out.print(json.toJson(Map.of("error", "이미 가입된 이메일이에요.")));
    } else {
        application.log("MOEBOX account request failed", error);
        response.setStatus(500);
        out.print(json.toJson(Map.of("error", "계정 서버에 연결할 수 없어요.")));
    }
} catch (GeneralSecurityException error) {
    application.log("MOEBOX password hashing failed", error);
    response.setStatus(500);
    out.print(json.toJson(Map.of("error", "계정 요청을 처리하지 못했어요.")));
}
%>
