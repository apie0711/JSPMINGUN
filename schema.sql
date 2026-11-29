CREATE DATABASE IF NOT EXISTS moebox CHARACTER SET utf8mb4;
USE moebox;

CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    kind VARCHAR(40) NOT NULL,
    price INT NOT NULL CHECK (price > 0),
    old_price INT NOT NULL DEFAULT 0 CHECK (old_price >= 0),
    image_position VARCHAR(16) NOT NULL DEFAULT '50% 50%'
);

INSERT INTO products (name, kind, price, old_price, image_position) VALUES
('네온 블레이드 아크릴 스탠드', '아크릴 굿즈', 28000, 32000, '22% 26%'),
('루미 코스믹 랜덤 키링', '키링', 12000, 0, '48% 53%'),
('카이 제로 프레임 포토카드 SET', '포토카드', 18000, 22000, '78% 37%'),
('미드나잇 파티 데스크 매트', '데스크 매트', 36000, 0, '48% 70%');

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(254) NOT NULL UNIQUE,
    password_salt BINARY(16) NOT NULL,
    password_hash BINARY(32) NOT NULL
);