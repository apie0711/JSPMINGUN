USE moebox;

SET @needs_new_arrival = NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'products' AND COLUMN_NAME = 'is_new'
);
SET @new_arrival_ddl = IF(@needs_new_arrival,
    'ALTER TABLE products ADD COLUMN is_new BOOLEAN NOT NULL DEFAULT FALSE',
    'DO 0'
);
PREPARE new_arrival_ddl FROM @new_arrival_ddl;
EXECUTE new_arrival_ddl;
DEALLOCATE PREPARE new_arrival_ddl;

UPDATE products SET is_new = TRUE
WHERE @needs_new_arrival AND name IN (
    '별빛 학원 고양이 아크릴 키링',
    '심야 골목상점 아크릴 스탠드',
    '사카모토 데이즈 레이서 아크릴 키링 랜덤 단품'
);
