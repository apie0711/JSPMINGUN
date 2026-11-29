USE moebox;

CREATE TABLE IF NOT EXISTS remembered_logins (
    token_hash BINARY(32) PRIMARY KEY,
    user_id INT NOT NULL,
    expires_at DATETIME NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX remembered_logins_expiry (expires_at)
) ENGINE=InnoDB;
