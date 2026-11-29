USE moebox;

INSERT INTO products (name, kind, price, image_file)
SELECT goods.name, '아크릴 굿즈', goods.price, goods.image_file
FROM (
    SELECT '블루 아카이브 FOX소대 캐릭터 아크릴 스탠드' AS name, 18000 AS price, 'blue-archive-fox-squad.webp' AS image_file
    UNION ALL SELECT '블루 아카이브 미확인 미스터리 업데이트 캐릭터 아크릴 스탠드' AS name, 18000 AS price, 'blue-archive-mystery-update.webp' AS image_file
    UNION ALL SELECT '블루 아카이브 드레스 캐릭터 아크릴 스탠드' AS name, 18000 AS price, 'blue-archive-dress-characters.webp' AS image_file
    UNION ALL SELECT '블루 아카이브 데카그라마톤 캐릭터 홀로그램 아크릴 스탠드' AS name, 20000 AS price, 'blue-archive-decagrammaton.webp' AS image_file
    UNION ALL SELECT '블루 아카이브 맘스터치 콜라보 아크릴 스탠드' AS name, 18000 AS price, 'blue-archive-moms-touch.webp' AS image_file
    UNION ALL SELECT '블루 아카이브 사운드 아카이브 The Orchestra 아크릴 스탠드' AS name, 18000 AS price, 'blue-archive-sound-archive.webp' AS image_file
    UNION ALL SELECT '블루 아카이브 토키 (바니걸) 아크릴 스탠드' AS name, 18000 AS price, 'blue-archive-toki-bunny.webp' AS image_file
    UNION ALL SELECT '블루 아카이브 아리스 (메이드) 아크릴 스탠드' AS name, 18000 AS price, 'blue-archive-aris-maid.webp' AS image_file
    UNION ALL SELECT '블루 아카이브 미카 글리픽 아크릴 스탠드' AS name, 36000 AS price, 'blue-archive-mika-glitter.webp' AS image_file
    UNION ALL SELECT '블루 아카이브 미카 아크릴 스탠드' AS name, 19000 AS price, 'blue-archive-mika-acrylic.webp' AS image_file
    UNION ALL SELECT '블루 아카이브 우트나피쉬팀 아크릴 스탠드' AS name, 19000 AS price, 'blue-archive-utnapishtim.webp' AS image_file
    UNION ALL SELECT '블루 아카이브 캐릭터 아크릴 스탠드' AS name, 19000 AS price, 'blue-archive-character-acrylic.webp' AS image_file
) AS goods
WHERE NOT EXISTS (
    SELECT 1 FROM products WHERE products.image_file = goods.image_file
);
