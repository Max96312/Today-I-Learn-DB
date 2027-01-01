-- ## 추적 대상 쿼리

-- [09]
-- 회원 1명의 정보를 PK로 조회하는 단순한 쿼리
SELECT * FROM member WHERE member_id = 1;


-- ## 3단계: 옵티마이저의 실행 계획 수립

-- [10]
EXPLAIN SELECT * FROM member WHERE member_id = 1;


-- ## 버퍼 풀 히트율 확인하기

-- [11]
-- Buffer Pool 히트율 관련 상태 변수
SHOW GLOBAL STATUS LIKE 'Innodb_buffer_pool_read%';


-- [12]
-- Buffer Pool 히트율 계산
SELECT
    (1 - (
        (SELECT VARIABLE_VALUE FROM performance_schema.global_status
         WHERE VARIABLE_NAME = 'Innodb_buffer_pool_reads')
        /
        NULLIF((SELECT VARIABLE_VALUE FROM performance_schema.global_status
                WHERE VARIABLE_NAME = 'Innodb_buffer_pool_read_requests'), 0)
    )) * 100 AS hit_rate_pct;


-- ## 병목이 생기는 곳은 어디인가?

-- [13]
-- 인덱스를 사용할 수 없는 쿼리: LIKE '%10000%' (앞에 와일드카드)
SELECT * FROM product WHERE product_name LIKE '%10000%';


-- [14]
SELECT * FROM product WHERE product_id = 2500000;