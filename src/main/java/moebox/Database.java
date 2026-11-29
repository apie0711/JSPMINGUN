package moebox;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Properties;

public final class Database {
    private Database() {}

    public static Connection open() throws SQLException {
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
}
