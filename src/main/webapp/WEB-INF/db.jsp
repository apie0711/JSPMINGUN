<%@ page pageEncoding="UTF-8" %>
<%@ page import="java.sql.Connection,java.sql.DriverManager,java.sql.SQLException" %>
<%!
private Connection openDatabase() throws SQLException {
    String url = System.getenv("MOEBOX_DB_URL");
    String user = System.getenv("MOEBOX_DB_USER");
    String password = System.getenv("MOEBOX_DB_PASSWORD");

    if (url == null || url.isBlank()) {
        url = "jdbc:mysql://localhost:3306/moebox";
    }
    if (user == null || user.isBlank() || password == null) {
        throw new SQLException("Set MOEBOX_DB_USER and MOEBOX_DB_PASSWORD.");
    }

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(url, user, password);
    } catch (ClassNotFoundException error) {
        throw new SQLException("MySQL JDBC driver was not found.", error);
    }
}
%>
