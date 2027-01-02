-- ## range - 인덱스 범위 스캔

-- [25]
-- PK 범위 조회 -> type: range
EXPLAIN SELECT * FROM product WHERE product_id BETWEEN 1 AND 1000;


-- [26]
-- IN 조건 -> type: range
EXPLAIN SELECT * FROM product WHERE category_id IN (20, 21);


-- [27]
-- range: 1000건 범위 -> 빠르다
SELECT * FROM product WHERE product_id BETWEEN 1 AND 1000;


-- ## index - 풀 인덱스 스캔

-- [28]
-- member_id만 조회 -> 인덱스(idx_orders_member_id)만으로 해결
EXPLAIN SELECT member_id FROM orders;


-- ## ALL - 풀 테이블 스캔

-- [29]
-- product_name 컬럼에는 인덱스가 없다 -> 풀 테이블 스캔
EXPLAIN SELECT * FROM product WHERE product_name = '상품_999999';


-- [30]
-- member 테이블의 member_name에도 인덱스가 없다
EXPLAIN SELECT * FROM member WHERE member_name LIKE '사용자1%';


-- [31]
-- ALL: 인덱스 없는 컬럼 검색 -> 느리다
SELECT * FROM product WHERE product_name = '상품_999999';


-- ## index vs ALL - 무엇이 다른가

-- [32]
-- index (커버링): member_id만 읽음 -> ALL보다 빠를 수 있다
SELECT member_id FROM orders;

-- ALL: 전체 컬럼을 읽어야 한다
SELECT * FROM orders WHERE order_status = 'CANCELLED';


-- [33]
-- index (커버링): member_id만 읽음 -> ALL보다 빠를 수 있다
EXPLAIN ANALYZE SELECT member_id FROM orders;

-- ALL: 전체 컬럼을 읽어야 한다
EXPLAIN ANALYZE SELECT * FROM orders WHERE order_status = 'CANCELLED';


-- ## 접근 유형 성능 등급표

-- [34]
-- system 예시: 행이 1개인 임시 테이블을 서브쿼리로 사용
EXPLAIN SELECT * FROM (SELECT 1) AS t;