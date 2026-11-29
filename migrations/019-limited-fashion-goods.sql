USE moebox;

INSERT INTO products (name, kind, price, image_file)
SELECT goods.name, '한정판', goods.price, goods.image_file
FROM (
    SELECT '주술회전 반다이 옷코츠 유타의 약혼 반지' AS name, 349000 AS price,
           'limited-yuta-engagement-ring.webp' AS image_file
    UNION ALL SELECT '마법소녀 마도카 마기카 반다이 멜트 젬 링 - 와스', 349000, 'limited-madoka-was-ring.webp'
    UNION ALL SELECT '블루 아카이브 SuperGroupies 콜라보 남성용 아우터 코트 - 히나', 420000, 'limited-hina-coat.webp'
) AS goods
WHERE NOT EXISTS (
    SELECT 1 FROM products WHERE products.image_file = goods.image_file
);
