package moebox;

import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.sql.*;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

public class AccountDao {
    private static final int ITERATIONS = 600_000;
    private static final SecureRandom RANDOM = new SecureRandom();
    private final ProductDao database;

    public AccountDao(ProductDao.ConnectionFactory connections) {
        this.database = new ProductDao(connections);
    }

    public int signup(String email, String password) throws SQLException, GeneralSecurityException {
        byte[] salt = new byte[16];
        RANDOM.nextBytes(salt);
        try (Connection connection = database.connect();
             PreparedStatement statement = connection.prepareStatement(
                 "INSERT INTO users (email, password_salt, password_hash) VALUES (?, ?, ?)",
                 Statement.RETURN_GENERATED_KEYS)) {
            statement.setString(1, email);
            statement.setBytes(2, salt);
            statement.setBytes(3, hash(password, salt));
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (keys.next()) return keys.getInt(1);
                throw new SQLException("Missing generated user id");
            }
        }
    }

    public int login(String email, String password) throws SQLException, GeneralSecurityException {
        try (Connection connection = database.connect();
             PreparedStatement statement = connection.prepareStatement(
                 "SELECT id, password_salt, password_hash FROM users WHERE email=?")) {
            statement.setString(1, email);
            try (ResultSet result = statement.executeQuery()) {
                if (!result.next()) {
                    hash(password, new byte[16]);
                    return 0;
                }
                return MessageDigest.isEqual(hash(password, result.getBytes("password_salt")),
                    result.getBytes("password_hash")) ? result.getInt("id") : 0;
            }
        }
    }

    private byte[] hash(String password, byte[] salt) throws GeneralSecurityException {
        PBEKeySpec spec = new PBEKeySpec(password.toCharArray(), salt, ITERATIONS, 256);
        try {
            return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded();
        } finally {
            spec.clearPassword();
        }
    }
}