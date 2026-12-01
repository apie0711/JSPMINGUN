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
        public Boolean newArrival;
        public boolean best;
        private String imageFile;

        public boolean hasPhoto() {
            return "uploaded".equals(imageFile) || (imageFile != null && imageFile.matches("[a-z0-9-]+\\.webp"));
        }

        public String imagePath() {
            if ("uploaded".equals(imageFile)) return "/product-image.jsp?id=" + id;
            return hasPhoto() ? "/assets/products/" + imageFile : "/assets/neon-heroes.png";
        }

        public boolean isValid() {
            return name != null && !name.isBlank() && name.length() <= 120
                && kind != null && List.of("피규어", "아크릴 굿즈", "키링", "포토카드", "데스크 매트", "한정판").contains(kind)
                && price > 0 && (oldPrice == 0 || oldPrice > price);
        }
    }

    @FunctionalInterface
    public interface ConnectionFactory {
        Connection open() throws SQLException;
    }

    private final ConnectionFactory connections;

    public ProductDao(ConnectionFactory connections) {
        this.connections = connections;
    }

    Connection connect() throws SQLException {
        return connections.open();
    }

    public List<Product> list() throws SQLException {
        List<Product> products = new ArrayList<>();
        try (Connection connection = connect();
             PreparedStatement statement = connection.prepareStatement(
                 "SELECT * FROM products ORDER BY id");
             ResultSet rows = statement.executeQuery()) {
            ResultSetMetaData columns = rows.getMetaData();
            int photoColumn = 0;
            int newArrivalColumn = 0;
            int bestColumn = 0;
            for (int column = 1; column <= columns.getColumnCount(); column++) {
                if ("image_file".equalsIgnoreCase(columns.getColumnLabel(column))) {
                    photoColumn = column;
                } else if ("is_new".equalsIgnoreCase(columns.getColumnLabel(column))) {
                    newArrivalColumn = column;
                } else if ("is_best".equalsIgnoreCase(columns.getColumnLabel(column))) {
                    bestColumn = column;
                }
            }
            while (rows.next()) {
                Product product = new Product();
                product.id = rows.getInt("id");
                product.name = rows.getString("name");
                product.kind = rows.getString("kind");
                product.price = rows.getInt("price");
                product.oldPrice = rows.getInt("old_price");
                product.pos = rows.getString("image_position");
                product.imageFile = photoColumn == 0 ? null : rows.getString(photoColumn);
                product.newArrival = newArrivalColumn != 0 && rows.getBoolean(newArrivalColumn);
                product.best = bestColumn != 0 && rows.getBoolean(bestColumn);
                products.add(product);
            }
        }
        return products;
    }

    public boolean save(Product product, boolean update) throws SQLException {
        return save(product, update, null);
    }

    public boolean save(Product product, boolean update, CommunityImages.Upload image) throws SQLException {
        boolean setNewArrival = product.newArrival != null;
        String sql = update
            ? "UPDATE products SET name=?, kind=?, price=?, old_price=?"
                + (setNewArrival ? ", is_new=?" : "")
                + (image != null ? ", image_file='uploaded'" : "") + " WHERE id=?"
            : "INSERT INTO products (name, kind, price, old_price"
                + (setNewArrival ? ", is_new" : "") + (image != null ? ", image_file" : "")
                + ") VALUES (?, ?, ?, ?" + (setNewArrival ? ", ?" : "")
                + (image != null ? ", 'uploaded'" : "") + ")";
        try (Connection connection = connect();
             PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            statement.setString(1, product.name.strip());
            statement.setString(2, product.kind);
            statement.setInt(3, product.price);
            statement.setInt(4, product.oldPrice);
            if (setNewArrival) statement.setBoolean(5, product.newArrival);
            if (update) statement.setInt(setNewArrival ? 6 : 5, product.id);
            if (image == null) return statement.executeUpdate() > 0;

            connection.setAutoCommit(false);
            try {
                if (statement.executeUpdate() == 0) {
                    connection.rollback();
                    return false;
                }
                int productId = product.id;
                if (!update) {
                    try (ResultSet keys = statement.getGeneratedKeys()) {
                        if (!keys.next()) throw new SQLException("Missing generated product ID");
                        productId = keys.getInt(1);
                    }
                }
                try (PreparedStatement photo = connection.prepareStatement(
                         "INSERT INTO product_images (product_id, media_type, image_data) VALUES (?, ?, ?) AS incoming "
                             + "ON DUPLICATE KEY UPDATE media_type=incoming.media_type, image_data=incoming.image_data")) {
                    photo.setInt(1, productId);
                    photo.setString(2, image.type);
                    photo.setBytes(3, image.data);
                    photo.executeUpdate();
                }
                connection.commit();
                return true;
            } catch (SQLException error) {
                connection.rollback();
                throw error;
            }
        }
    }

    public CommunityImages.Upload findImage(int id) throws SQLException {
        try (Connection connection = connect();
             PreparedStatement statement = connection.prepareStatement(
                 "SELECT media_type, image_data FROM product_images WHERE product_id=?")) {
            statement.setInt(1, id);
            try (ResultSet rows = statement.executeQuery()) {
                return rows.next() ? new CommunityImages.Upload(rows.getString(1), rows.getBytes(2)) : null;
            }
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
