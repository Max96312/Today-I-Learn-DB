-- ## 2계층: 파서 (Parser)

-- [02]
-- 의도적으로 잘못된 SQL: SELECT를 SELET으로 오타
SELET * FROM product;


-- ## 5계층: 스토리지 엔진 (Storage Engine)

-- [03]
-- 현재 서버에서 사용 가능한 스토리지 엔진 목록
SHOW ENGINES;


-- ## 하나의 쿼리로 5계층을 따라가 보자

-- [04]
-- 이 쿼리가 5계층을 거치는 과정을 추적한다
SELECT * FROM product WHERE product_id = 1;