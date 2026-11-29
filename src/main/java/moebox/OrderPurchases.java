package moebox;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public final class OrderPurchases {
    private OrderPurchases() {
    }

    public static boolean contains(Connection connection, int userId, int productId) throws SQLException {
        String sql = "SELECT 1 FROM demo_orders o "
            + "JOIN demo_order_items i ON i.order_id=o.id "
            + "WHERE o.user_id=? AND i.product_id=? LIMIT 1";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, userId);
            statement.setInt(2, productId);
            try (ResultSet rows = statement.executeQuery()) {
                return rows.next();
            }
        }
    }
}
