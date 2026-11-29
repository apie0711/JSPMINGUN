USE moebox;

CREATE TABLE IF NOT EXISTS demo_order_items (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id),
    CONSTRAINT demo_order_items_order_fk
        FOREIGN KEY (order_id) REFERENCES demo_orders(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
