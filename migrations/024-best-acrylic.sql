USE moebox;

SET @best_ddl = IF(
    EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
           WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'products' AND COLUMN_NAME = 'is_best'),
    'DO 0',
    'ALTER TABLE products ADD COLUMN is_best BOOLEAN NOT NULL DEFAULT FALSE'
);
PREPARE best_ddl FROM @best_ddl;
EXECUTE best_ddl;
DEALLOCATE PREPARE best_ddl;

INSERT INTO products (name, kind, price, image_file, is_best)
SELECT goods.name, '아크릴 굿즈', 19000, goods.image_file, TRUE
FROM (
    SELECT '블루 아카이브 하카리 아츠코 아크릴 스탠드' AS name, 'best-atsuko-acrylic.webp' AS image_file
    UNION ALL SELECT '블루 아카이브 스나오오카미 시로코 아크릴 스탠드', 'best-shiroko-acrylic.webp'
) AS goods
WHERE NOT EXISTS (
    SELECT 1 FROM products WHERE products.image_file = goods.image_file
);
