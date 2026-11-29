USE moebox;

INSERT INTO products (name, kind, price, image_file)
SELECT goods.name, '한정판', goods.price, goods.image_file
FROM (
    SELECT '블루 아카이브 세이아의 Tea Party 패키지' AS name, 78000 AS price, 'limited-seia-tea-party.webp' AS image_file
    UNION ALL SELECT '블루 아카이브 리오의 합리적인 패키지', 29000, 'limited-rio-package.webp'
    UNION ALL SELECT '블루 아카이브 아리스 & 케이 메모리얼 패키지', 55000, 'limited-aris-kei.webp'
    UNION ALL SELECT '블루 아카이브 데카그라마톤 헤드기어 수면안대', 15000, 'limited-decagrammaton-eye-mask.webp'
) AS goods
WHERE NOT EXISTS (
    SELECT 1 FROM products WHERE products.image_file = goods.image_file
);
