USE moebox;

SET @nickname_ddl = IF(
    EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
           WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'nickname'),
    'DO 0',
    'ALTER TABLE users ADD COLUMN nickname VARCHAR(24) CHARACTER SET utf8mb4 DEFAULT NULL'
);
PREPARE nickname_ddl FROM @nickname_ddl;
EXECUTE nickname_ddl;
DEALLOCATE PREPARE nickname_ddl;
