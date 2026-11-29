<%@ page pageEncoding="UTF-8" %>
<%@ page import="java.sql.Connection,java.sql.DriverManager,java.sql.SQLException,java.io.IOException,java.io.InputStream,java.nio.file.Files,java.nio.file.Path,java.util.Properties" %>
<%!
private Connection openDatabase() throws SQLException {
    String url = System.getenv("MOEBOX_DB_URL");
    String user = System.getenv("MOEBOX_DB_USER");
    String password = System.getenv("MOEBOX_DB_PASSWORD");

    if (url == null || url.isBlank()) {
        url = "jdbc:mysql://localhost:3306/moebox";
    }
    String configPath = System.getProperty("moebox.db.config");
    if ((user == null || user.isBlank() || password == null)
            && configPath != null && !configPath.isBlank()) {
        Properties config = new Properties();
        try (InputStream input = Files.newInputStream(Path.of(configPath))) {
            config.load(input);
        } catch (IOException error) {
            throw new SQLException("Could not read the MOEBOX DB configuration.", error);
        }
        if (user == null || user.isBlank()) {
            user = config.getProperty("user");
        }
        if (password == null) {
            password = config.getProperty("password");
        }
    }

    if (user == null || user.isBlank() || password == null) {
        throw new SQLException("Set MOEBOX_DB_USER and MOEBOX_DB_PASSWORD or configure moebox.db.config.");
    }

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(url, user, password);
    } catch (ClassNotFoundException error) {
        throw new SQLException("MySQL JDBC driver was not found.", error);
    }
}
%>
