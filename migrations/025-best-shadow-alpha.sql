USE moebox;

UPDATE products
SET image_file = 'best-eminence-shadow.webp', is_best = TRUE
WHERE kind = '아크릴 굿즈' AND image_file = 'eminence-shadow-acrylic.webp';

UPDATE products
SET image_file = 'best-eminence-alpha.webp', is_best = TRUE
WHERE kind = '아크릴 굿즈' AND image_file = 'eminence-alpha-acrylic.webp';
