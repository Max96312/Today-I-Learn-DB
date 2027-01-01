-- ## 느린 쿼리를 직접 체험해 보자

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