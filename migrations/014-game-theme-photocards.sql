USE moebox;

INSERT INTO products (name, kind, price, image_file)
SELECT card.name, '포토카드', card.price, card.image_file
FROM (
    SELECT '배그 에란겔 초원 테마 포토카드' AS name, 6900 AS price, 'photocard-erangel.webp' AS image_file
    UNION ALL SELECT '배그 미라마 사막 테마 포토카드', 6900, 'photocard-miramar.webp'
    UNION ALL SELECT '배그 비켄디 설원 테마 포토카드', 6900, 'photocard-vikendi.webp'
    UNION ALL SELECT '배그 석양의 보급 상자 테마 포토카드', 6900, 'photocard-airdrop.webp'
    UNION ALL SELECT '롤 T1 요네 테마 포토카드', 7900, 'photocard-yone.webp'
    UNION ALL SELECT '롤 K/DA 카이사 테마 포토카드', 7900, 'photocard-kaisa.webp'
    UNION ALL SELECT '롤 창공 바루스 테마 포토카드', 7900, 'photocard-varus.webp'
    UNION ALL SELECT '롤 한복 아리 테마 포토카드', 7900, 'photocard-ahri.webp'
    UNION ALL SELECT '롤 징크스 네온 테마 포토카드', 7900, 'photocard-jinx.webp'
    UNION ALL SELECT '롤 럭스 별빛 테마 포토카드', 7900, 'photocard-lux.webp'
    UNION ALL SELECT '롤 이즈리얼 탐험 테마 포토카드', 7900, 'photocard-ezreal.webp'
) AS card
WHERE NOT EXISTS (
    SELECT 1 FROM products WHERE products.image_file = card.image_file
);
