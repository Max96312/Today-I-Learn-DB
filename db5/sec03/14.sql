-- ## 페이지 (Page) - 모든 I/O의 최소 단위

-- [06]
-- 페이지 크기 확인
SELECT @@innodb_page_size AS page_size_bytes;


-- [07]
-- KB 단위로 확인
SELECT @@innodb_page_size / 1024 AS page_size_kb;


-- ## 실제 테이블의 크기를 확인해 보자

-- [08]
-- 테이블별 데이터 크기와 페이지 수 계산
SELECT
    TABLE_NAME,
    TABLE_ROWS AS estimated_rows,
    ROUND(DATA_LENGTH / 1024 / 1024, 1) AS data_mb,
    ROUND(DATA_LENGTH / @@innodb_page_size) AS estimated_pages,
    ROUND(INDEX_LENGTH / 1024 / 1024, 1) AS index_mb,
    ROW_FORMAT
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'shop'
ORDER BY DATA_LENGTH DESC;