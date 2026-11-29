package moebox;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CommunityDao {
    private final ProductDao database = new ProductDao();

    public static class Post {
        public int id, author, productId, rating, comments;
        public String kind, productName, title, body;
        public Timestamp createdAt;
    }

    public static class Comment {
        public int id, author;
        public String body;
        public Timestamp createdAt;
    }

    private static final String POST_COLUMNS =
        "SELECT p.*, pr.name AS product_name, " +
        "(SELECT COUNT(*) FROM community_comments c WHERE c.post_id=p.id) AS comment_count " +
        "FROM community_posts p LEFT JOIN products pr ON p.product_id=pr.id ";

    private static Post readPost(ResultSet row) throws SQLException {
        Post post = new Post();
        post.id = row.getInt("id");
        post.author = row.getInt("author_id");
        post.productId = row.getInt("product_id");
        post.rating = row.getInt("rating");
        post.comments = row.getInt("comment_count");
        post.kind = row.getString("kind");
        post.productName = row.getString("product_name");
        post.title = row.getString("title");
        post.body = row.getString("body");
        post.createdAt = row.getTimestamp("created_at");
        return post;
    }

    public List<Post> list(String kind, int offset) throws SQLException {
        List<Post> posts = new ArrayList<>();
        try (Connection connection = database.connect();
             PreparedStatement statement = connection.prepareStatement(
                 POST_COLUMNS + "WHERE p.kind=? ORDER BY p.id DESC LIMIT 21 OFFSET ?")) {
            statement.setString(1, kind);
            statement.setInt(2, offset);
            try (ResultSet row = statement.executeQuery()) {
                while (row.next()) posts.add(readPost(row));
            }
        }
        return posts;
    }

    public Post find(int id) throws SQLException {
        try (Connection connection = database.connect();
             PreparedStatement statement = connection.prepareStatement(POST_COLUMNS + "WHERE p.id=?")) {
            statement.setInt(1, id);
            try (ResultSet row = statement.executeQuery()) {
                return row.next() ? readPost(row) : null;
            }
        }
    }

    public List<Comment> comments(int postId) throws SQLException {
        List<Comment> comments = new ArrayList<>();
        try (Connection connection = database.connect();
             PreparedStatement statement = connection.prepareStatement(
                 "SELECT id, author_id, body, created_at FROM community_comments WHERE post_id=? ORDER BY id")) {
            statement.setInt(1, postId);
            try (ResultSet row = statement.executeQuery()) {
                while (row.next()) {
                    Comment comment = new Comment();
                    comment.id = row.getInt("id");
                    comment.author = row.getInt("author_id");
                    comment.body = row.getString("body");
                    comment.createdAt = row.getTimestamp("created_at");
                    comments.add(comment);
                }
            }
        }
        return comments;
    }

    public int addPost(int author, String kind, int productId, int rating, String title, String body)
        throws SQLException {
        try (Connection connection = database.connect();
             PreparedStatement statement = connection.prepareStatement(
                 "INSERT INTO community_posts (author_id, kind, product_id, rating, title, body) VALUES (?,?,?,?,?,?)",
                 Statement.RETURN_GENERATED_KEYS)) {
            statement.setInt(1, author);
            statement.setString(2, kind);
            if ("review".equals(kind)) {
                statement.setInt(3, productId);
                statement.setInt(4, rating);
            } else {
                statement.setNull(3, Types.INTEGER);
                statement.setNull(4, Types.TINYINT);
            }
            statement.setString(5, title);
            statement.setString(6, body);
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (keys.next()) return keys.getInt(1);
                throw new SQLException("Missing community post id");
            }
        }
    }

    public boolean editPost(int id, int author, String title, String body, int rating) throws SQLException {
        return write("UPDATE community_posts SET title=?, body=?, rating=? WHERE id=? AND author_id=?",
            title, body, rating == 0 ? null : rating, id, author);
    }

    public boolean deletePost(int id, int author) throws SQLException {
        return write("DELETE FROM community_posts WHERE id=? AND author_id=?", id, author);
    }

    public void addComment(int postId, int author, String body) throws SQLException {
        write("INSERT INTO community_comments (post_id, author_id, body) VALUES (?,?,?)", postId, author, body);
    }

    public boolean editComment(int postId, int id, int author, String body) throws SQLException {
        return write("UPDATE community_comments SET body=? WHERE post_id=? AND id=? AND author_id=?",
            body, postId, id, author);
    }

    public boolean deleteComment(int postId, int id, int author) throws SQLException {
        return write("DELETE FROM community_comments WHERE post_id=? AND id=? AND author_id=?", postId, id, author);
    }

    private boolean write(String sql, Object... values) throws SQLException {
        try (Connection connection = database.connect();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            for (int i = 0; i < values.length; i++) statement.setObject(i + 1, values[i]);
            return statement.executeUpdate() > 0;
        }
    }
}
