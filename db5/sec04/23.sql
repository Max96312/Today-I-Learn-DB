-- ## rows - 조사할 추정 행 수

-- [49]
EXPLAIN SELECT * FROM orders WHERE member_id = 2940001;


-- [50]
-- 실제 행 수 확인
SELECT COUNT(*) FROM orders WHERE member_id = 2940001;


-- [51]
-- 인덱스가 없는 ordered_at 조건으로 특정 하루 범위 조회
EXPLAIN SELECT * FROM orders
WHERE ordered_at BETWEEN '2026-03-01 00:00:00' AND '2026-03-02 00:00:00';


-- [52]
-- 실제 행 수 확인
SELECT COUNT(*) FROM orders 
WHERE ordered_at BETWEEN '2026-03-01 00:00:00' AND '2026-03-02 00:00:00';


-- [53]
EXPLAIN SELECT * FROM orders o
JOIN order_item oi ON oi.order_id = o.order_id
WHERE o.member_id = 2940001;


-- ## filtered - 조건 필터링 비율

-- [54]
-- member_id 조건만 있는 경우
EXPLAIN SELECT * FROM orders WHERE member_id = 2940001;


-- [55]
-- member_id + order_status 조건이 있는 경우
EXPLAIN SELECT * FROM orders
WHERE member_id = 2940001 AND order_status = 'DELIVERED';