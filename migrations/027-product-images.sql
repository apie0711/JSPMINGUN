USE moebox;

CREATE TABLE IF NOT EXISTS product_images (
    product_id INT PRIMARY KEY,
    media_type VARCHAR(32) NOT NULL,
    image_data MEDIUMBLOB NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
