USE moebox;

INSERT INTO products (name, kind, price, image_file)
SELECT '어둠의 실력자가 되고 싶어서! 섀도우 아크릴 스탠드 - 보라색 받침대 Ver.',
       '아크릴 굿즈', 20000, 'eminence-shadow-purple-base.webp'
WHERE NOT EXISTS (
    SELECT 1 FROM products WHERE image_file = 'eminence-shadow-purple-base.webp'
);
