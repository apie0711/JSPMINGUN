USE moebox;

CREATE TABLE IF NOT EXISTS user_profile_photos (
    user_id INT PRIMARY KEY,
    media_type VARCHAR(32) NOT NULL,
    image_data MEDIUMBLOB NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
