-- ## Using index - 긍정 신호

-- [56]
-- category_id만 조회 -> 인덱스만으로 해결
EXPLAIN SELECT category_id FROM product WHERE category_id = 11;


-- ## Using where - 중립 신호

-- [57]
-- 인덱스(category_id)로 검색 후, product_status는 서버에서 필터링
EXPLAIN SELECT * FROM product
WHERE category_id = 11 AND product_status = 'ACTIVE';


-- ## Using filesort - 경고 신호

-- [58]
-- category_id 조건으로 조회 후, 인덱스가 없는 price 기준으로 정렬 요청
EXPLAIN SELECT * FROM product
WHERE category_id = 11
ORDER BY price;


-- ## Using temporary - 위험 신호

-- [59]
-- idx_product_category_id 인덱스가 있는 category_id를 그룹핑하지만, 
-- 인덱스가 없는 집계 결과(cnt) 기준으로 내림차순 정렬을 요청하는 쿼리다.
EXPLAIN SELECT category_id, COUNT(*) AS cnt
FROM product
GROUP BY category_id
ORDER BY cnt DESC;