package moebox;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ProductDao {
    public static class Product {
        public int id;
        public String name;
        public String kind;
        public int price;
        public int oldPrice;
        public String pos;

        public boolean isValid() {
            return name != null && !name.isBlank() && name.length() <= 120
                && kind != null && List.of("아크릴 굿즈", "키링", "포토카드", "데스크 매트").contains(kind)
                && price > 0 && (oldPrice == 0 || oldPrice > price);
        }
    }

    Connection connect() throws SQLException {
        String url = System.getenv("MOEBOX_DB_URL");
        String user = System.getenv("MOEBOX_DB_USER");
        String password = System.getenv("MOEBOX_DB_PASSWORD");
        if (url == null || user == null || password == null) {
            throw new SQLException("Missing MOEBOX database settings");
        }
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException error) {
            throw new SQLException("Missing MySQL driver", error);
        }
        return DriverManager.getConnection(url, user, password);
    }

    public List<Product> list() throws SQLException {
        List<Product> products = new ArrayList<>();
        try (Connection connection = connect();
             PreparedStatement statement = connection.prepareStatement(
                 "SELECT id, name, kind, price, old_price, image_position FROM products ORDER BY id");
             ResultSet rows = statement.executeQuery()) {
            while (rows.next()) {
                Product product = new Product();
                product.id = rows.getInt("id");
                product.name = rows.getString("name");
                product.kind = rows.getString("kind");
                product.price = rows.getInt("price");
                product.oldPrice = rows.getInt("old_price");
                product.pos = rows.getString("image_position");
                products.add(product);
            }
        }
        return products;
    }

    public boolean save(Product product, boolean update) throws SQLException {
        String sql = update
            ? "UPDATE products SET name=?, kind=?, price=?, old_price=? WHERE id=?"
            : "INSERT INTO products (name, kind, price, old_price) VALUES (?, ?, ?, ?)";
        try (Connection connection = connect();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, product.name.strip());
            statement.setString(2, product.kind);
            statement.setInt(3, product.price);
            statement.setInt(4, product.oldPrice);
            if (update) statement.setInt(5, product.id);
            return statement.executeUpdate() > 0;
        }
    }

    public boolean exists(int id) throws SQLException {
        try (Connection connection = connect();
             PreparedStatement statement = connection.prepareStatement("SELECT 1 FROM products WHERE id=?")) {
            statement.setInt(1, id);
            try (ResultSet rows = statement.executeQuery()) {
                return rows.next();
            }
        }
    }

    public boolean delete(int id) throws SQLException {
        try (Connection connection = connect();
             PreparedStatement statement = connection.prepareStatement("DELETE FROM products WHERE id=?")) {
            statement.setInt(1, id);
            return statement.executeUpdate() > 0;
        }
    }
}