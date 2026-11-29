package moebox;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;

public class CommunityImages {
    private final ProductDao database;

    public CommunityImages(ProductDao.ConnectionFactory connections) {
        this.database = new ProductDao(connections);
    }

    public static final int MAX_FILES = 5;
    private static final int MAX_BYTES = 4 * 1024 * 1024;

    public static class Upload {
        public final String type;
        public final byte[] data;

        private Upload(String type, byte[] data) {
            this.type = type;
            this.data = data;
        }
    }

    public static Upload read(InputStream input) throws IOException {
        byte[] data = input.readNBytes(MAX_BYTES + 1);
        if (data.length == 0 || data.length > MAX_BYTES) {
            throw new IllegalArgumentException("이미지는 한 장당 4MB까지 첨부할 수 있어요.");
        }
        try (ImageInputStream stream = ImageIO.createImageInputStream(new ByteArrayInputStream(data))) {
            if (stream == null) throw invalidImage();
            var readers = ImageIO.getImageReaders(stream);
            if (!readers.hasNext()) throw invalidImage();
            ImageReader reader = readers.next();
            try {
                String format = reader.getFormatName().toLowerCase(Locale.ROOT);
                String type;
                switch (format) {
                    case "jpg":
                    case "jpeg": type = "image/jpeg"; break;
                    case "png": type = "image/png"; break;
                    case "gif": type = "image/gif"; break;
                    default: throw invalidImage();
                }
                reader.setInput(stream);
                int width = reader.getWidth(0);
                int height = reader.getHeight(0);
                if (width < 1 || height < 1 || (long) width * height > 25_000_000) throw invalidImage();
                return new Upload(type, data);
            } finally {
                reader.dispose();
            }
        } catch (IOException error) {
            throw invalidImage();
        }
    }

    private static IllegalArgumentException invalidImage() {
        return new IllegalArgumentException("읽을 수 있는 JPG, PNG, GIF 이미지를 첨부해주세요.");
    }

    static void append(Connection connection, int postId, List<Upload> images) throws SQLException {
        if (images.isEmpty()) return;
        try (PreparedStatement count = connection.prepareStatement(
                "SELECT COUNT(*) FROM community_images WHERE post_id=?")) {
            count.setInt(1, postId);
            try (ResultSet result = count.executeQuery()) {
                result.next();
                if (result.getInt(1) + images.size() > MAX_FILES) {
                    throw new IllegalArgumentException("게시글 한 개에 이미지를 최대 5장 첨부할 수 있어요.");
                }
            }
        }
        try (PreparedStatement insert = connection.prepareStatement(
                "INSERT INTO community_images (post_id, media_type, image_data) VALUES (?, ?, ?)")) {
            for (Upload image : images) {
                insert.setInt(1, postId);
                insert.setString(2, image.type);
                insert.setBytes(3, image.data);
                insert.addBatch();
            }
            insert.executeBatch();
        }
    }

    public List<Integer> ids(int postId) throws SQLException {
        List<Integer> ids = new ArrayList<>();
        try (Connection connection = database.connect();
             PreparedStatement statement = connection.prepareStatement(
                 "SELECT id FROM community_images WHERE post_id=? ORDER BY id DESC")) {
            statement.setInt(1, postId);
            try (ResultSet rows = statement.executeQuery()) {
                while (rows.next()) ids.add(rows.getInt(1));
            }
        }
        return ids;
    }

    public Upload find(int id) throws SQLException {
        try (Connection connection = database.connect();
             PreparedStatement statement = connection.prepareStatement(
                 "SELECT media_type, image_data FROM community_images WHERE id=?")) {
            statement.setInt(1, id);
            try (ResultSet rows = statement.executeQuery()) {
                return rows.next() ? new Upload(rows.getString(1), rows.getBytes(2)) : null;
            }
        }
    }
}
