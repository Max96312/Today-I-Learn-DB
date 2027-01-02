
-- ## "감"으로 대응하면 안된다

-- [01]
-- 서 대표가 불만을 터뜨린 바로 그 쿼리
-- 카테고리 + 가격 범위 + 상태 필터 + 생성일 정렬
-- '스마트폰', '노트북', '태블릿', '이어폰/헤드셋'
SELECT *
FROM product
WHERE category_id IN (11, 12, 13, 14) 
  AND price BETWEEN 10000 AND 50000
  AND product_status = 'ACTIVE'
ORDER BY created_at
LIMIT 20;


-- [02]
-- 실습에서는 카테고리의 범위를 스마트폰으로 한정
SELECT *
FROM product
WHERE category_id = 11 -- '스마트폰'
  AND price BETWEEN 10000 AND 50000
  AND product_status = 'ACTIVE'
ORDER BY created_at
LIMIT 20;


-- [03]
-- 인덱스 추가 전 용량 확인
SELECT
    TABLE_NAME,
    ROUND(DATA_LENGTH / 1024 / 1024, 1) AS data_mb,
    ROUND(INDEX_LENGTH / 1024 / 1024, 1) AS index_mb
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'shop' AND TABLE_NAME = 'product';


-- [04]
-- 감으로 인덱스 추가: "가격 검색이니까 가격에 인덱스를 걸자"
CREATE INDEX idx_product_price ON product (price);


-- [05]
ANALYZE TABLE product;


-- [06]
-- 인덱스 추가 후 용량 확인
SELECT
    TABLE_NAME,
    ROUND(DATA_LENGTH / 1024 / 1024, 1) AS data_mb,
    ROUND(INDEX_LENGTH / 1024 / 1024, 1) AS index_mb
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'shop' AND TABLE_NAME = 'product';


-- [07]
SELECT *
FROM product
WHERE category_id = 11 -- '스마트폰'
  AND price BETWEEN 10000 AND 50000
  AND product_status = 'ACTIVE'
ORDER BY created_at
LIMIT 20;

-- ## EXPLAIN 확인

-- [08]
EXPLAIN SELECT *
FROM product
WHERE category_id = 11 -- '스마트폰'
  AND price BETWEEN 10000 AND 50000
  AND product_status = 'ACTIVE'
ORDER BY created_at
LIMIT 20;


-- [09]
-- 효과 없는 인덱스 제거 (원상 복구)
DROP INDEX idx_product_price ON product;