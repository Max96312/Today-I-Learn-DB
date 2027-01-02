-- ## 인덱스를 선택하는 경우

-- [35]
-- product_id와 member_id에 각각 인덱스가 있어 둘 다 후보가 된다
EXPLAIN SELECT * FROM review WHERE product_id = 100 AND member_id = 1500000;


-- ## 인덱스를 선택하지 않는 경우

-- [36]
-- possible_keys에 있지만 key가 NULL
EXPLAIN SELECT * FROM product WHERE category_id > 0;


-- ## 후보에 없지만 인덱스 사용

-- [37]
-- WHERE 조건 없이 인덱스 컬럼만 조회
EXPLAIN SELECT member_id FROM orders;