USE moebox;

START TRANSACTION;

UPDATE products
SET name = '이누야사 피규어'
WHERE kind = '피규어' AND image_file = 'inuyasha-muchuto.webp';

INSERT INTO products (name, kind, price, image_file)
SELECT figure.name, '피규어', figure.price, figure.image_file
FROM (
    SELECT '후류 블루 아카이브 오니카타 카요코 새해 Ver. 피규어' AS name,
           242000 AS price, 'kayoko-new-year.webp' AS image_file
    UNION ALL SELECT '세가 블루 아카이브 FIGURIZM 시로코 테러 피규어',
                     27000, 'shiroko-terror.webp'
) AS figure
WHERE NOT EXISTS (
    SELECT 1 FROM products WHERE products.image_file = figure.image_file
);

COMMIT;
