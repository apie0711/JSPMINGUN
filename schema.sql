CREATE DATABASE IF NOT EXISTS moebox CHARACTER SET utf8mb4;
USE moebox;

CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    kind VARCHAR(40) NOT NULL,
    price INT NOT NULL CHECK (price > 0),
    old_price INT NOT NULL DEFAULT 0 CHECK (old_price >= 0),
    image_position VARCHAR(16) NOT NULL DEFAULT '50% 50%',
    image_file VARCHAR(80) DEFAULT NULL
);

INSERT INTO products (id, name, kind, price, old_price, image_position) VALUES
(4, '미드나잇 파티 데스크 매트', '데스크 매트', 36000, 0, '48% 70%');

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(254) NOT NULL UNIQUE,
    password_salt BINARY(16) NOT NULL,
    password_hash BINARY(32) NOT NULL
);

USE moebox;

CREATE TABLE IF NOT EXISTS community_posts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    author_id INT NOT NULL,
    product_id INT NULL,
    kind ENUM('topic', 'review') NOT NULL,
    rating TINYINT NULL,
    title VARCHAR(120) NOT NULL,
    body TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (author_id) REFERENCES users(id),
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL,
    CHECK ((kind = 'topic' AND rating IS NULL) OR
           (kind = 'review' AND rating IS NOT NULL AND rating BETWEEN 1 AND 5)),
    INDEX community_posts_kind_id (kind, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS community_comments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    author_id INT NOT NULL,
    body VARCHAR(600) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES community_posts(id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES users(id),
    INDEX community_comments_post_id (post_id, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


USE moebox;

CREATE TABLE IF NOT EXISTS community_images (
    id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    media_type VARCHAR(32) NOT NULL,
    image_data MEDIUMBLOB NOT NULL,
    FOREIGN KEY (post_id) REFERENCES community_posts(id) ON DELETE CASCADE,
    INDEX community_images_post_id (post_id, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS product_images (
    product_id INT PRIMARY KEY,
    media_type VARCHAR(32) NOT NULL,
    image_data MEDIUMBLOB NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
