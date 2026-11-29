USE moebox;

CREATE TABLE IF NOT EXISTS community_images (
    id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    media_type VARCHAR(32) NOT NULL,
    image_data MEDIUMBLOB NOT NULL,
    FOREIGN KEY (post_id) REFERENCES community_posts(id) ON DELETE CASCADE,
    INDEX community_images_post_id (post_id, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
