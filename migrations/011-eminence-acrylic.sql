USE moebox;

INSERT INTO products (name, kind, price, image_file)
SELECT goods.name, '아크릴 굿즈', goods.price, goods.image_file
FROM (
    SELECT '어둠의 실력자가 되고 싶어서! 알파 아크릴 스탠드' AS name, 18000 AS price, 'eminence-alpha-acrylic.webp' AS image_file
    UNION ALL SELECT '어둠의 실력자가 되고 싶어서! 베타 아크릴 스탠드' AS name, 18000 AS price, 'eminence-beta-acrylic.webp' AS image_file
    UNION ALL SELECT '어둠의 실력자가 되고 싶어서! 감마 아크릴 스탠드' AS name, 18000 AS price, 'eminence-gamma-acrylic.webp' AS image_file
    UNION ALL SELECT '어둠의 실력자가 되고 싶어서! 델타 아크릴 스탠드' AS name, 19000 AS price, 'eminence-delta-acrylic.webp' AS image_file
    UNION ALL SELECT '어둠의 실력자가 되고 싶어서! 입실론 아크릴 스탠드' AS name, 18000 AS price, 'eminence-epsilon-acrylic.webp' AS image_file
    UNION ALL SELECT '어둠의 실력자가 되고 싶어서! 제타 아크릴 스탠드' AS name, 19000 AS price, 'eminence-zeta-acrylic.webp' AS image_file
    UNION ALL SELECT '어둠의 실력자가 되고 싶어서! 에타 아크릴 스탠드' AS name, 19000 AS price, 'eminence-eta-acrylic.webp' AS image_file
    UNION ALL SELECT '어둠의 실력자가 되고 싶어서! 알렉시아 미드가르 아크릴 스탠드' AS name, 19000 AS price, 'eminence-alexia-acrylic.webp' AS image_file
    UNION ALL SELECT '어둠의 실력자가 되고 싶어서! 아이리스 미드가르 아크릴 스탠드' AS name, 20000 AS price, 'eminence-iris-acrylic.webp' AS image_file
    UNION ALL SELECT '어둠의 실력자가 되고 싶어서! 섀도우 아크릴 스탠드' AS name, 20000 AS price, 'eminence-shadow-acrylic.webp' AS image_file
) AS goods
WHERE NOT EXISTS (
    SELECT 1 FROM products WHERE products.image_file = goods.image_file
);
