USE moebox;

INSERT INTO products (name, kind, price, image_file)
SELECT '어둠의 실력자가 되고 싶어서! POP UP PARADE BEACH QUEENS L 피규어 - 베타',
       '피규어', 86000, 'beta-beach-queens.webp'
WHERE NOT EXISTS (
    SELECT 1 FROM products WHERE image_file = 'beta-beach-queens.webp'
);
