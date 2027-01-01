
-- ## 전체 건수 확인

-- [10]
SELECT
    (SELECT COUNT(*) FROM member) AS member_count,
    (SELECT COUNT(*) FROM product) AS product_count,
    (SELECT COUNT(*) FROM orders) AS order_count,
    (SELECT COUNT(*) FROM order_item) AS order_item_count,
    (SELECT COUNT(*) FROM review) AS review_count;


-- ## 등급별 회원 분포 + 주문 편중 확인

-- [11]
SELECT
    m.grade,
    COUNT(DISTINCT m.member_id) AS member_count,
    ROUND(COUNT(DISTINCT m.member_id) * 100.0 / (SELECT COUNT(*) FROM member), 1) AS member_pct,
    COUNT(o.order_id) AS total_orders,
    ROUND(COUNT(o.order_id) / COUNT(DISTINCT m.member_id), 1) AS avg_orders_per_member
FROM member m
LEFT JOIN orders o ON m.member_id = o.member_id
GROUP BY m.grade
ORDER BY FIELD(m.grade, 'BRONZE', 'SILVER', 'GOLD', 'VIP'); -- FIELD(): 지정한 순서대로 정렬


-- ## 등급 경계 member_id의 등급, 주문 수 확인

-- [12]
SELECT
    m.member_id,
    m.grade,
    COUNT(o.order_id) AS order_count
FROM member m
LEFT JOIN orders o ON m.member_id = o.member_id
WHERE m.member_id IN (1, 2100001, 2700001, 2940001)
GROUP BY m.member_id, m.grade
ORDER BY m.member_id;


-- ## 회원 가입일 편중 확인

-- [13]
SELECT
    CASE WHEN created_at >= DATE_SUB('2026-04-01', INTERVAL 6 MONTH)
         THEN '최근 6개월'
         ELSE '6개월 이전'
    END AS period,
    COUNT(*) AS cnt,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM member), 1) AS pct
FROM member
GROUP BY period
ORDER BY period DESC;


-- ## 상품 카테고리 편중 확인

-- [14]
SELECT
    CASE WHEN p.category_id BETWEEN 11 AND 15 THEN '전자기기'
         WHEN p.category_id BETWEEN 16 AND 19 THEN '의류'
         ELSE '기타'
    END AS category_group,
    COUNT(*) AS cnt,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM product), 1) AS pct
FROM product p
GROUP BY category_group;


-- ## 상품 상태 분포 확인

-- [15]
SELECT product_status, COUNT(*) AS cnt,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM product), 1) AS pct
FROM product
GROUP BY product_status;


-- ## 주문일 편중 확인

-- [16]
SELECT
    CASE WHEN ordered_at >= DATE_SUB('2026-04-01', INTERVAL 6 MONTH)
         THEN '최근 6개월'
         ELSE '6개월 이전'
    END AS period,
    COUNT(*) AS cnt,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 1) AS pct
FROM orders
GROUP BY period;


-- ## 주문 상태 분포 확인

-- [17]
SELECT order_status, COUNT(*) AS cnt,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 1) AS pct
FROM orders
GROUP BY order_status;


-- ## 리뷰 평점 분포 확인

-- [18]
SELECT
    rating,
    COUNT(*) AS cnt,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM review), 1) AS pct
FROM review
GROUP BY rating
ORDER BY rating;


-- ## 리뷰 인기 상품 집중도 확인

-- [19]
SELECT
    CASE WHEN product_id <= (SELECT MAX(product_id) FROM product) * 0.05
         THEN '상위 5% 상품'
         ELSE '나머지 95% 상품'
    END AS product_group,
    COUNT(*) AS review_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM review), 1) AS pct
FROM review
GROUP BY product_group;


-- ## 주문상세 평균 건수 확인

-- [20]
SELECT
    ROUND(COUNT(*) / (SELECT COUNT(*) FROM orders), 1) AS avg_items_per_order
FROM order_item;


-- ## 주문상세 인기 상품 편중 확인

-- [21]
SELECT
    CASE WHEN product_id <= (SELECT MAX(product_id) FROM product) * 0.01
         THEN '상위 1% 상품'
         ELSE '나머지 99% 상품'
    END AS product_group,
    COUNT(*) AS item_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM order_item), 1) AS pct
FROM order_item
GROUP BY product_group;