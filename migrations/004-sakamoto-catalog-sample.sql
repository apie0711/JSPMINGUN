USE moebox;

-- 도키도키굿즈 상품 244723의 판매가를 참고한 과제용 카탈로그 데이터.
INSERT INTO products (name, kind, price, image_file)
SELECT '사카모토 데이즈 레이서 아크릴 키링 랜덤 단품', '키링', 10500, 'sakamoto-racer-keyring.webp'
WHERE NOT EXISTS (
    SELECT 1 FROM products WHERE name = '사카모토 데이즈 레이서 아크릴 키링 랜덤 단품'
);
