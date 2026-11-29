USE moebox;

INSERT INTO products (name, kind, price, image_file)
SELECT '배그 연사석궁 아크릴 키링', '한정판', 13900, 'limited-pubg-crossbow-keyring.webp'
WHERE NOT EXISTS (
    SELECT 1 FROM products WHERE image_file = 'limited-pubg-crossbow-keyring.webp'
);
