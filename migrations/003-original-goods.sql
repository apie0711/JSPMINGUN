USE moebox;

SET @add_image_file = IF(
    EXISTS (
        SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'products' AND COLUMN_NAME = 'image_file'
    ),
    'DO 0',
    'ALTER TABLE products ADD COLUMN image_file VARCHAR(80) DEFAULT NULL'
);
PREPARE add_image_file FROM @add_image_file;
EXECUTE add_image_file;
DEALLOCATE PREPARE add_image_file;

START TRANSACTION;

INSERT INTO products (name, kind, price, old_price, image_position)
SELECT goods.name, goods.kind, goods.price, 0, goods.image_position
FROM (
    SELECT '최후의 보급 상자 키링' AS name, '키링' AS kind, 9900 AS price, '48% 53%' AS image_position
    UNION ALL SELECT '황혼 협곡 포토카드 4종 세트', '포토카드', 14900, '78% 37%'
    UNION ALL SELECT '펄스 레스큐 데스크 매트', '데스크 매트', 34900, '48% 70%'
    UNION ALL SELECT '별빛 학원 고양이 아크릴 키링', '키링', 8900, '48% 53%'
    UNION ALL SELECT '달그림자 비밀결사 아크릴 스탠드', '아크릴 굿즈', 24900, '22% 26%'
    UNION ALL SELECT '심야 골목상점 아크릴 스탠드', '아크릴 굿즈', 19900, '50% 50%'
) AS goods
WHERE NOT EXISTS (
    SELECT 1 FROM products AS existing WHERE existing.name = goods.name
);

UPDATE products
SET image_file = CASE name
    WHEN '최후의 보급 상자 키링' THEN 'supply.webp'
    WHEN '황혼 협곡 포토카드 4종 세트' THEN 'rift.webp'
    WHEN '펄스 레스큐 데스크 매트' THEN 'rescue.webp'
    WHEN '별빛 학원 고양이 아크릴 키링' THEN 'academy.webp'
    WHEN '달그림자 비밀결사 아크릴 스탠드' THEN 'shadow.webp'
    WHEN '심야 골목상점 아크릴 스탠드' THEN 'store.webp'
END
WHERE name IN (
    '최후의 보급 상자 키링',
    '황혼 협곡 포토카드 4종 세트',
    '펄스 레스큐 데스크 매트',
    '별빛 학원 고양이 아크릴 키링',
    '달그림자 비밀결사 아크릴 스탠드',
    '심야 골목상점 아크릴 스탠드'
);

COMMIT;
