package moebox;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CommunityDao {
    private final ProductDao database;

    public CommunityDao(ProductDao.ConnectionFactory connections) {
        this.database = new ProductDao(connections);
    }

    public static class Post {
        public int id, author, productId, rating, comments;
        public String kind, productName, title, body, nickname;
        public Timestamp createdAt;
    }

    public static class Comment {
        public int id, author;
        public String body, nickname;
        public Timestamp createdAt;
    }

    private static final String POST_COLUMNS =
        "SELECT p.*, pr.name AS product_name, u.nickname, " +
        "(SELECT COUNT(*) FROM community_comments c WHERE c.post_id=p.id) AS comment_count " +
        "FROM community_posts p JOIN users u ON p.author_id=u.id LEFT JOIN products pr ON p.product_id=pr.id ";

    private static Post readPost(ResultSet row) throws SQLException {
        Post post = new Post();
        post.id = row.getInt("id");
        post.author = row.getInt("author_id");
        post.nickname = row.getString("nickname");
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

    public List<Post> list(String kind, int offset, boolean popular) throws SQLException {
        List<Post> posts = new ArrayList<>();
        String order = popular ? "comment_count DESC, p.id DESC" : "p.id DESC";
        try (Connection connection = database.connect();
             PreparedStatement statement = connection.prepareStatement(
                 POST_COLUMNS + "WHERE p.kind=? ORDER BY " + order + " LIMIT 21 OFFSET ?")) {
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
                 "SELECT c.id, c.author_id, c.body, c.created_at, u.nickname FROM community_comments c "
                     + "JOIN users u ON c.author_id=u.id WHERE c.post_id=? ORDER BY c.id")) {
            statement.setInt(1, postId);
            try (ResultSet row = statement.executeQuery()) {
                while (row.next()) {
                    Comment comment = new Comment();
                    comment.id = row.getInt("id");
                    comment.author = row.getInt("author_id");
                    comment.nickname = row.getString("nickname");
                    comment.body = row.getString("body");
                    comment.createdAt = row.getTimestamp("created_at");
                    comments.add(comment);
                }
            }
        }
        return comments;
    }

    public int addPost(int author, String kind, int productId, int rating, String title, String body,
                       List<CommunityImages.Upload> images) throws SQLException {
        String sql = "INSERT INTO community_posts (author_id, kind, product_id, rating, title, body) VALUES (?,?,?,?,?,?)";
        try (Connection connection = database.connect()) {
            connection.setAutoCommit(false);
            try (PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                statement.setInt(1, author);
                statement.setString(2, kind);
                statement.setObject(3, "review".equals(kind) ? productId : null);
                statement.setObject(4, "review".equals(kind) ? rating : null);
                statement.setString(5, title);
                statement.setString(6, body);
                statement.executeUpdate();

                int id;
                try (ResultSet keys = statement.getGeneratedKeys()) {
                    if (!keys.next()) throw new SQLException("Missing community post id");
                    id = keys.getInt(1);
                }
                CommunityImages.append(connection, id, images);
                connection.commit();
                return id;
            } catch (SQLException | RuntimeException error) {
                connection.rollback();
                throw error;
            }
        }
    }

    public boolean editPost(int id, int author, String title, String body, int rating,
                            List<CommunityImages.Upload> images) throws SQLException {
        String lock = "SELECT id FROM community_posts WHERE id=? AND author_id=? FOR UPDATE";
        String update = "UPDATE community_posts SET title=?, body=?, rating=? WHERE id=? AND author_id=?";
        try (Connection connection = database.connect()) {
            connection.setAutoCommit(false);
            try (PreparedStatement statement = connection.prepareStatement(lock)) {
                statement.setInt(1, id);
                statement.setInt(2, author);
                try (ResultSet result = statement.executeQuery()) {
                    if (!result.next()) {
                        connection.rollback();
                        return false;
                    }
                }
                try (PreparedStatement edit = connection.prepareStatement(update)) {
                    edit.setString(1, title);
                    edit.setString(2, body);
                    edit.setObject(3, rating == 0 ? null : rating);
                    edit.setInt(4, id);
                    edit.setInt(5, author);
                    edit.executeUpdate();
                }
                CommunityImages.append(connection, id, images);
                connection.commit();
                return true;
            } catch (SQLException | RuntimeException error) {
                connection.rollback();
                throw error;
            }
        }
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
