USE moebox;

CREATE TABLE IF NOT EXISTS collection_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    name VARCHAR(120) NOT NULL,
    media_type VARCHAR(32) NOT NULL,
    image_data MEDIUMBLOB NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX collection_items_user_id (user_id, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
