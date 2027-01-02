-- ## const - 상수처럼 빠르다

-- [19]
-- PK로 1건 조회
EXPLAIN SELECT * FROM member WHERE member_id = 1;


-- [20]
-- 유니크 인덱스로 조회
EXPLAIN SELECT * FROM member WHERE email = 'user1@shop.com';


-- [21]
-- const 접근: 300만 건 테이블에서 즉시
SELECT * FROM member WHERE member_id = 1;


-- ## eq_ref - 조인에서의 const

-- [22]
-- 최근 100건의 주문과 회원 정보 조인
EXPLAIN SELECT o.order_id, o.ordered_at, m.member_name, m.email
FROM orders o
JOIN member m ON o.member_id = m.member_id
WHERE o.order_id BETWEEN 1 AND 100;


-- ## ref - 비유니크 인덱스 동등 조건

-- [23]
-- category_id 인덱스 (비유니크) -> type: ref
EXPLAIN SELECT * FROM product WHERE category_id = 11;


-- [24]
-- member_id 인덱스 (비유니크) -> type: ref
EXPLAIN SELECT * FROM orders WHERE member_id = 1000;