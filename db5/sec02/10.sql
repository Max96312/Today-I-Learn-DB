-- ## 테이블 크기 확인

-- [22]
SELECT
    TABLE_NAME,
    TABLE_ROWS AS estimated_rows,
    ROUND(DATA_LENGTH / 1024 / 1024, 1) AS data_mb,
    ROUND(INDEX_LENGTH / 1024 / 1024, 1) AS index_mb
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'shop'
ORDER BY DATA_LENGTH DESC;


-- ## 느린 쿼리 확인

-- [23]
-- 상품명으로 검색 (product_name 컬럼에는 인덱스가 없다)
SELECT * FROM product WHERE product_name = '상품_999999';


-- [24]
-- PK로 검색 (product_id는 기본 키이므로 인덱스가 있다)
SELECT * FROM product WHERE product_id = 1000000;
