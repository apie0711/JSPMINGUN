USE moebox;

CREATE TABLE IF NOT EXISTS demo_orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    payment_method ENUM('card', 'bank') NOT NULL,
    total BIGINT NOT NULL,
    item_count BIGINT NOT NULL,
    delivery_date DATE NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX demo_orders_user_id (user_id, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
