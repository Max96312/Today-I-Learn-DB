-- ## 실전 계산 연습

-- [38]
-- member_id: BIGINT NOT NULL -> key_len = 8
EXPLAIN SELECT * FROM member WHERE member_id = 1;


-- [39]
-- email: VARCHAR(100) NOT NULL, utf8mb4 -> key_len = 100*4+2 = 402
EXPLAIN SELECT * FROM member WHERE email = 'user1@shop.com';


-- [40]
-- phone에 인덱스를 추가하고 확인
CREATE INDEX idx_member_phone ON member (phone);

EXPLAIN SELECT * FROM member WHERE phone = '010-1234-5678';


-- [41]
-- 확인 후 인덱스 제거
DROP INDEX idx_member_phone ON member;


-- [42]
-- 복합 인덱스 생성: (category_id BIGINT NOT NULL, product_status VARCHAR(20) NOT NULL, price INT NOT NULL)
CREATE INDEX idx_product_composite ON product (category_id, product_status, price);


-- [43]
-- 1) category_id만 사용
EXPLAIN SELECT * FROM product WHERE category_id = 11;


-- [44]
-- 2) category_id + product_status 사용
EXPLAIN SELECT * FROM product WHERE category_id = 11 AND product_status = 'ACTIVE';


-- [45]
-- 3) category_id + product_status + price 사용
EXPLAIN SELECT * FROM product WHERE category_id = 11 AND product_status = 'ACTIVE' AND price = 25000;


-- [46]
-- 확인 후 인덱스 제거
DROP INDEX idx_product_composite ON product;


-- ## ref - 인덱스 비교 대상

-- [47]
-- member_id 기본 키(PK)에 상수를 대입하여 검색
EXPLAIN SELECT * FROM member WHERE member_id = 1;


-- [48]
-- orders 테이블과 member 테이블을 member_id로 조인하여 검색
EXPLAIN SELECT * FROM orders o 
JOIN member m ON o.member_id = m.member_id;