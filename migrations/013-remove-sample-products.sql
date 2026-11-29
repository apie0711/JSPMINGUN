USE moebox;

DELETE FROM products
WHERE (id = 1 AND name = '네온 블레이드 아크릴 스탠드')
   OR (id = 3 AND name = '카이 제로 프레임 포토카드 SET');
