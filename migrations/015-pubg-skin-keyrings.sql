USE moebox;

INSERT INTO products (name, kind, price, image_file, is_new)
SELECT goods.name, '키링', 11900, goods.image_file, FALSE
FROM (
    SELECT '배그 메두사 베릴 M762 하늘색 Lv.10 테마 키링' AS name,
           'pubg-medusa-beryl-keyring.webp' AS image_file
    UNION ALL
    SELECT '배그 네온 드림 AUG Lv.10 테마 키링', 'pubg-neon-aug-keyring.webp'
) AS goods
WHERE NOT EXISTS (
    SELECT 1 FROM products WHERE products.image_file = goods.image_file
);
