USE moebox;

INSERT INTO products (name, kind, price, image_file)
SELECT figure.name, '피규어', figure.price, figure.image_file
FROM (
    SELECT '후류 이누야샤 무츄토 피규어' AS name, 26000 AS price, 'inuyasha-muchuto.webp' AS image_file
    UNION ALL SELECT '후류 진격의 거인 무츄토 피규어 - 진격의 거인', 26000, 'attack-titan-muchuto.webp'
    UNION ALL SELECT '블루 아카이브 아츠 상하이 스케일 피규어 - 수영복 미카', 197000, 'mika-swimsuit-scale.webp'
    UNION ALL SELECT '승리의 여신 니케 타이토 스피릿테일 1/6 스케일 피규어 - 바이퍼', 338600, 'nikke-viper-scale.webp'
    UNION ALL SELECT '마블 아이언맨 ZD TOYS 4인치 피규어 - MK50', 11000, 'iron-man-mk50.webp'
    UNION ALL SELECT '마블 스파이더맨 ZD TOYS 14인치 피규어 - 스파이더맨', 38500, 'spider-man-zd-toys.webp'
    UNION ALL SELECT '마블 가디언즈 오브 갤럭시 ZD TOYS 1/10 스케일 피규어 - 스타로드', 38500, 'star-lord-zd-toys.webp'
) AS figure
WHERE NOT EXISTS (
    SELECT 1 FROM products WHERE products.image_file = figure.image_file
);
