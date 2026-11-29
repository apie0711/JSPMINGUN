package moebox;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Base64;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebFilter("*.jsp")
public final class RememberLogin implements Filter {
    private static final String COOKIE = "MOEBOX_REMEMBER";
    private static final int LIFETIME = 30 * 24 * 60 * 60;
    private static final SecureRandom RANDOM = new SecureRandom();

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest http = (HttpServletRequest) request;
        HttpServletResponse result = (HttpServletResponse) response;
        HttpSession session = http.getSession(false);
        String token = token(http);
        if (token != null && (session == null || session.getAttribute("userId") == null)) {
            try (Connection db = Database.open(); PreparedStatement query = db.prepareStatement(
                    "SELECT users.id, users.email FROM remembered_logins JOIN users ON users.id=remembered_logins.user_id "
                    + "WHERE token_hash=? AND expires_at > UTC_TIMESTAMP()")) {
                query.setBytes(1, hash(token));
                try (ResultSet account = query.executeQuery()) {
                    if (account.next()) {
                        session = http.getSession(true);
                        http.changeSessionId();
                        session.setAttribute("userId", account.getInt("id"));
                        session.setAttribute("email", account.getString("email"));
                    } else {
                        setCookie(http, result, "", 0);
                    }
                }
            } catch (SQLException error) {
                http.getServletContext().log("Could not restore remembered login", error);
            }
        }
        chain.doFilter(request, response);
    }

    public static void issue(HttpServletRequest request, HttpServletResponse response, int userId) throws SQLException {
        byte[] random = new byte[32];
        RANDOM.nextBytes(random);
        String token = Base64.getUrlEncoder().withoutPadding().encodeToString(random);
        try (Connection db = Database.open(); PreparedStatement insert = db.prepareStatement(
                "INSERT INTO remembered_logins (token_hash, user_id, expires_at) VALUES (?, ?, UTC_TIMESTAMP() + INTERVAL 30 DAY)")) {
            insert.setBytes(1, hash(token));
            insert.setInt(2, userId);
            insert.executeUpdate();
        }
        setCookie(request, response, token, LIFETIME);
    }

    public static void forget(HttpServletRequest request, HttpServletResponse response) throws SQLException {
        String token = token(request);
        setCookie(request, response, "", 0);
        if (token == null) return;
        try (Connection db = Database.open(); PreparedStatement delete = db.prepareStatement(
                "DELETE FROM remembered_logins WHERE token_hash=?")) {
            delete.setBytes(1, hash(token));
            delete.executeUpdate();
        }
    }

    private static String token(HttpServletRequest request) {
        Cookie[] cookies = request.getCookies();
        if (cookies == null) return null;
        for (Cookie cookie : cookies) {
            if (COOKIE.equals(cookie.getName()) && cookie.getValue().matches("[A-Za-z0-9_-]{43}")) {
                return cookie.getValue();
            }
        }
        return null;
    }

    private static byte[] hash(String token) {
        try {
            return MessageDigest.getInstance("SHA-256").digest(token.getBytes(StandardCharsets.US_ASCII));
        } catch (NoSuchAlgorithmException error) {
            throw new IllegalStateException(error);
        }
    }

    private static void setCookie(HttpServletRequest request, HttpServletResponse response, String value, int age) {
        String path = request.getContextPath().isEmpty() ? "/" : request.getContextPath();
        response.addHeader("Set-Cookie", COOKIE + "=" + value + "; Path=" + path + "; Max-Age=" + age
            + "; HttpOnly; SameSite=Lax" + (request.isSecure() ? "; Secure" : ""));
    }
}
