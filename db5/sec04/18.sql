-- ## EXPLAIN 실행하기

-- [10]
-- 기본 EXPLAIN
EXPLAIN SELECT * FROM member WHERE member_id = 1;


-- ## 3가지 출력 형식

-- [11]
-- FORMAT을 생략하면 TRADITIONAL (테이블 형식)
EXPLAIN SELECT * FROM member WHERE member_id = 1;


-- [12]
EXPLAIN FORMAT=JSON SELECT * FROM member WHERE member_id = 1;


-- [13]
EXPLAIN FORMAT=TREE SELECT * FROM member WHERE member_id = 1;


-- ## EXPLAIN 읽는 순서

-- [14]
-- 단순 SELECT -> select_type: SIMPLE
EXPLAIN SELECT * FROM product WHERE product_id = 100;


-- [15]
-- 조인 쿼리 -> 테이블마다 한 줄씩 출력된다
EXPLAIN SELECT o.order_id, o.ordered_at, m.member_name, m.email
FROM orders o
JOIN member m ON o.member_id = m.member_id
WHERE o.order_id = 100;


-- [16]
-- 서브쿼리가 있는 경우
EXPLAIN SELECT * FROM member
WHERE member_id = (SELECT member_id FROM orders WHERE order_id = 100);


-- ## SHOW WARNINGS 활용

-- [17]
EXPLAIN SELECT * FROM member WHERE member_id = 1;
SHOW WARNINGS;


-- [18]
/* select#1 */
select '1' AS `member_id`,
       'user0@shop.com' AS `email`,
       '사용자0' AS `member_name`,
       'BRONZE' AS `grade`,
       '010-9861-6309' AS `phone`,
       '1992-02-27' AS `birth_date`,
       '2023-11-04 12:33:48' AS `created_at`,
       '2026-04-03 12:33:48' AS `updated_at`
from `shop`.`member`
where true
