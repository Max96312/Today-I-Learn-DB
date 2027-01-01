-- ## 공통 데이터 입력

-- [04]
-- 카테고리: 10개 대분류, 각 4~5개 소분류 = 약 50건
-- 설계 의도: 조인 실습 시 작은 테이블 역할, 카테고리 편중 분포의 기준
INSERT INTO category (category_id, category_name, parent_id, depth) VALUES
-- 대분류 (depth=0)
(1,  '전자기기',     NULL, 0),
(2,  '의류',         NULL, 0),
(3,  '식품',         NULL, 0),
(4,  '가구/인테리어', NULL, 0),
(5,  '도서',         NULL, 0),
(6,  '스포츠/레저',   NULL, 0),
(7,  '뷰티',         NULL, 0),
(8,  '완구/취미',     NULL, 0),
(9,  '생활용품',      NULL, 0),
(10, '반려동물',      NULL, 0),
-- 소분류 (depth=1) - 전자기기
(11, '스마트폰',      1, 1),
(12, '노트북',        1, 1),
(13, '태블릿',        1, 1),
(14, '이어폰/헤드셋', 1, 1),
(15, '스마트워치',    1, 1),
-- 소분류 - 의류
(16, '상의',          2, 1),
(17, '하의',          2, 1),
(18, '아우터',        2, 1),
(19, '원피스/스커트',  2, 1),
-- 소분류 - 식품
(20, '과일/채소',     3, 1),
(21, '정육/수산',     3, 1),
(22, '가공식품',      3, 1),
(23, '음료',          3, 1),
-- 소분류 - 가구/인테리어
(24, '침대/매트리스', 4, 1),
(25, '소파',          4, 1),
(26, '책상/의자',     4, 1),
(27, '수납/정리',     4, 1),
-- 소분류 - 도서
(28, 'IT/프로그래밍', 5, 1),
(29, '소설',          5, 1),
(30, '자기계발',      5, 1),
(31, '만화',          5, 1),
-- 소분류 - 스포츠/레저
(32, '운동화/스니커즈', 6, 1),
(33, '헬스/요가',      6, 1),
(34, '캠핑',           6, 1),
(35, '자전거',         6, 1),
-- 소분류 - 뷰티
(36, '스킨케어',       7, 1),
(37, '메이크업',       7, 1),
(38, '향수',           7, 1),
-- 소분류 - 완구/취미
(39, '레고/블록',      8, 1),
(40, '보드게임',       8, 1),
(41, '피규어/프라모델', 8, 1),
-- 소분류 - 생활용품
(42, '주방용품',       9, 1),
(43, '욕실용품',       9, 1),
(44, '청소용품',       9, 1),
-- 소분류 - 반려동물
(45, '강아지',         10, 1),
(46, '고양이',         10, 1),
(47, '소동물/기타',    10, 1);


-- ## 대량 회원 데이터 생성 프로시저

-- [05]
DELIMITER $$

-- 회원 대량 생성 프로시저
-- 설계 의도: 300만 건의 회원 데이터를 배치 단위로 생성한다
--            현실적 분포(등급, 가입일 편중)를 반영한다
--            등급은 member_id 범위로 결정하여 주문 생성 시 등급별 편중을 보장한다
--            BRONZE(70%): ID 1~p*0.70 / SILVER(20%): ~p*0.90 / GOLD(8%): ~p*0.98 / VIP(2%): ~p
-- 실행 시간: 약 5~15분 (하드웨어에 따라 다름)
CREATE PROCEDURE sp_generate_members(IN p_count INT)
BEGIN
    DECLARE v_i INT DEFAULT 0;
    DECLARE v_batch_size INT DEFAULT 5000;
    DECLARE v_grade VARCHAR(20);
    DECLARE v_gender CHAR(1);
    DECLARE v_rand DOUBLE;
    DECLARE v_days_ago INT;
    -- 기준 시점 고정: 수강 시점에 관계없이 동일한 데이터 분포를 재현하기 위함
    DECLARE v_base_date DATETIME DEFAULT '2026-04-01 00:00:00';

    -- 배치 INSERT를 위해 autocommit 끄기
    SET autocommit = 0;

    WHILE v_i < p_count DO

        -- 등급 분포: member_id 범위로 결정 (BRONZE 70%, SILVER 20%, GOLD 8%, VIP 2%)
        -- 주문 생성 프로시저(sp_generate_orders)에서 ID 범위로 등급별 주문 편중을 제어하므로
        -- 반드시 RAND()가 아닌 v_i 위치 기반으로 등급을 배정해야 한다
        SET v_grade = CASE
            WHEN v_i < p_count * 0.70 THEN 'BRONZE'
            WHEN v_i < p_count * 0.90 THEN 'SILVER'
            WHEN v_i < p_count * 0.98 THEN 'GOLD'
            ELSE 'VIP'
        END;

        -- 성별 분포: M/F 50/50 (선택도 실습용)
        -- RAND()가 아닌 v_i 짝수/홀수로 결정 → 실행 시마다 동일한 결과(재현성 확보)
        IF v_i % 2 = 0 THEN SET v_gender = 'M'; ELSE SET v_gender = 'F'; END IF;

        -- 가입일 분포: 최근 6개월 40% 편중
        SET v_rand = RAND();
        IF v_rand < 0.40 THEN
            SET v_days_ago = FLOOR(RAND() * 180);        -- 최근 6개월
        ELSE
            SET v_days_ago = 180 + FLOOR(RAND() * 915);  -- 6개월~3년 전
        END IF;

        INSERT INTO member (email, member_name, grade, phone, birth_date, gender, created_at)
        VALUES (
            CONCAT('user', v_i, '@shop.com'),
            CONCAT('사용자', v_i),
            v_grade,
            CONCAT('010-', LPAD(FLOOR(RAND() * 10000), 4, '0'), '-', LPAD(FLOOR(RAND() * 10000), 4, '0')),
            DATE_SUB('2000-01-01', INTERVAL FLOOR(RAND() * 14600) DAY),
            v_gender,
            DATE_SUB(v_base_date, INTERVAL v_days_ago DAY)
        );

        SET v_i = v_i + 1;

        -- 배치 커밋
        IF v_i % v_batch_size = 0 THEN
            COMMIT;
        END IF;
    END WHILE;

    COMMIT;
    SET autocommit = 1;
END$$

DELIMITER ;


-- ## 대량 상품 데이터 생성 프로시저

-- [06]
DELIMITER $$

-- 상품 대량 생성 프로시저
-- 설계 의도: 500만 건 상품 데이터. 카테고리 편중(전자기기/의류 각 20%)
--            가격은 로그 정규 분포로 현실적인 편차를 만든다
CREATE PROCEDURE sp_generate_products(IN p_count INT)
BEGIN
    DECLARE v_i INT DEFAULT 0;
    DECLARE v_batch_size INT DEFAULT 5000;
    DECLARE v_category_id BIGINT;
    DECLARE v_price INT;
    DECLARE v_status VARCHAR(20);
    DECLARE v_rand DOUBLE;
    -- 기준 시점 고정: 수강 시점에 관계없이 동일한 데이터 분포를 재현하기 위함
    DECLARE v_base_date DATETIME DEFAULT '2026-04-01 00:00:00';

    -- 소분류 카테고리 ID 목록: 11~47 (37개)
    -- 전자기기(11~15), 의류(16~19) 편중

    SET autocommit = 0;

    WHILE v_i < p_count DO
        SET v_rand = RAND();

        -- 카테고리 분포: 전자기기 20%, 의류 20%, 나머지 균등
        IF v_rand < 0.20 THEN
            SET v_category_id = 11 + FLOOR(RAND() * 5);      -- 전자기기 소분류
        ELSEIF v_rand < 0.40 THEN
            SET v_category_id = 16 + FLOOR(RAND() * 4);      -- 의류 소분류
        ELSE
            -- 나머지 소분류(20~47) 중 균등
            SET v_category_id = 20 + FLOOR(RAND() * 28);
        END IF;

        -- 가격: 로그 정규 분포 (약 3,000 ~ 60,000원, 중앙값 약 13,000원)
        SET v_price = GREATEST(1000,
            LEAST(2000000,
                ROUND(EXP(RAND() * 3.0 + 8.0) / 100) * 100
            )
        );

        -- 상태: ACTIVE 85%, INACTIVE 10%, SOLD_OUT 5%
        SET v_rand = RAND();
        SET v_status = CASE
            WHEN v_rand < 0.85 THEN 'ACTIVE'
            WHEN v_rand < 0.95 THEN 'INACTIVE'
            ELSE 'SOLD_OUT'
        END;

        INSERT INTO product (category_id, product_name, price, stock, product_status, created_at)
        VALUES (
            v_category_id,
            CONCAT('상품_', v_i),
            v_price,
            FLOOR(RAND() * 1000),
            v_status,
            DATE_SUB(v_base_date, INTERVAL FLOOR(RAND() * 1095) DAY)
        );

        SET v_i = v_i + 1;

        IF v_i % v_batch_size = 0 THEN
            COMMIT;
        END IF;
    END WHILE;

    COMMIT;
    SET autocommit = 1;
END$$

DELIMITER ;


-- ## 대량 주문 데이터 생성 프로시저

-- [07]
DELIMITER $$

-- 주문 + 주문상세 대량 생성 프로시저
-- 설계 의도: 500만 주문 + 1,000만 주문상세
--            VIP 회원일수록 주문이 많고, 인기 상품이 편중되는 현실적 분포
CREATE PROCEDURE sp_generate_orders(IN p_count INT)
BEGIN
    DECLARE v_i INT DEFAULT 0;
    DECLARE v_batch_size INT DEFAULT 2000;
    DECLARE v_member_id BIGINT;
    DECLARE v_item_count INT;
    DECLARE v_product_id BIGINT;
    DECLARE v_unit_price INT;
    DECLARE v_total INT;
    DECLARE v_order_id BIGINT;
    DECLARE v_j INT;
    DECLARE v_status VARCHAR(20);
    DECLARE v_rand DOUBLE;
    DECLARE v_days_ago INT;
    DECLARE v_max_member BIGINT;
    DECLARE v_max_product BIGINT;
    -- 기준 시점 고정: 수강 시점에 관계없이 동일한 데이터 분포를 재현하기 위함
    DECLARE v_base_date DATETIME DEFAULT '2026-04-01 00:00:00';

    SELECT MAX(member_id) INTO v_max_member FROM member;
    SELECT MAX(product_id) INTO v_max_product FROM product;

    SET autocommit = 0;

    WHILE v_i < p_count DO
        -- 회원 선택: 등급별 4단계 분기 (VIP ~10건, GOLD ~5건, SILVER ~2건, BRONZE ~1건)
        -- member_id 범위 = 등급 (sp_generate_members에서 보장)
        --   BRONZE: 1 ~ max*0.70 / SILVER: ~max*0.90 / GOLD: ~max*0.98 / VIP: ~max
        SET v_rand = RAND();
        IF v_rand < 0.12 THEN
            -- VIP (주문의 12%): member_id 상위 2% 구간
            SET v_member_id = FLOOR(RAND() * FLOOR(v_max_member * 0.02))
                            + FLOOR(v_max_member * 0.98) + 1;
        ELSEIF v_rand < 0.35 THEN
            -- GOLD (주문의 23%): member_id 상위 2~10% 구간
            SET v_member_id = FLOOR(RAND() * FLOOR(v_max_member * 0.08))
                            + FLOOR(v_max_member * 0.90) + 1;
        ELSEIF v_rand < 0.59 THEN
            -- SILVER (주문의 24%): member_id 상위 10~30% 구간
            SET v_member_id = FLOOR(RAND() * FLOOR(v_max_member * 0.20))
                            + FLOOR(v_max_member * 0.70) + 1;
        ELSE
            -- BRONZE (주문의 41%): member_id 하위 70% 구간
            SET v_member_id = FLOOR(RAND() * FLOOR(v_max_member * 0.70)) + 1;
        END IF;

        -- 주문일 분포: 최근 6개월 50% 편중
        SET v_rand = RAND();
        IF v_rand < 0.50 THEN
            SET v_days_ago = FLOOR(RAND() * 180);
        ELSE
            SET v_days_ago = 180 + FLOOR(RAND() * 915);
        END IF;

        -- 주문 상태
        SET v_rand = RAND();
        SET v_status = CASE
            WHEN v_rand < 0.60 THEN 'DELIVERED'
            WHEN v_rand < 0.70 THEN 'SHIPPED'
            WHEN v_rand < 0.80 THEN 'PAID'
            WHEN v_rand < 0.90 THEN 'ORDERED'
            ELSE 'CANCELLED'
        END;

        -- 주문 INSERT
        INSERT INTO orders (member_id, order_status, total_price, ordered_at)
        VALUES (v_member_id, v_status, 0,
                DATE_SUB(v_base_date, INTERVAL v_days_ago DAY)
                + INTERVAL FLOOR(RAND() * 86400) SECOND);

        SET v_order_id = LAST_INSERT_ID();

        -- 주문 상세: 1~5건, 평균 ~1.8건
        SET v_item_count = 1 + FLOOR(RAND() * RAND() * 5);
        SET v_total = 0;
        SET v_j = 0;

        WHILE v_j < v_item_count DO
            -- 상품 선택: 인기 상품(상위 1%) 편중
            SET v_rand = RAND();
            IF v_rand < 0.30 THEN
                -- 상위 1% 인기 상품
                SET v_product_id = FLOOR(RAND() * (v_max_product * 0.01)) + 1;
            ELSE
                SET v_product_id = FLOOR(RAND() * v_max_product) + 1;
            END IF;

            SET v_unit_price = GREATEST(1000, ROUND(EXP(RAND() * 3.0 + 8.0) / 100) * 100);

            INSERT INTO order_item (order_id, product_id, quantity, unit_price)
            VALUES (v_order_id, v_product_id, 1 + FLOOR(RAND() * 3), v_unit_price);

            SET v_total = v_total + v_unit_price;
            SET v_j = v_j + 1;
        END WHILE;

        -- 주문 총액 갱신
        UPDATE orders SET total_price = v_total WHERE order_id = v_order_id;

        SET v_i = v_i + 1;

        IF v_i % v_batch_size = 0 THEN
            COMMIT;
        END IF;
    END WHILE;

    COMMIT;
    SET autocommit = 1;
END$$

DELIMITER ;


-- ## 대량 리뷰 데이터 생성 프로시저

-- [08]
DELIMITER $$

-- 리뷰 대량 생성 프로시저
-- 설계 의도: 300만 건. 인기 상품 편중, 평점 4~5점 60% 편중
CREATE PROCEDURE sp_generate_reviews(IN p_count INT)
BEGIN
    DECLARE v_i INT DEFAULT 0;
    DECLARE v_batch_size INT DEFAULT 5000;
    DECLARE v_product_id BIGINT;
    DECLARE v_member_id BIGINT;
    DECLARE v_rating TINYINT;
    DECLARE v_rand DOUBLE;
    DECLARE v_max_member BIGINT;
    DECLARE v_max_product BIGINT;
    -- 기준 시점 고정: 수강 시점에 관계없이 동일한 데이터 분포를 재현하기 위함
    DECLARE v_base_date DATETIME DEFAULT '2026-04-01 00:00:00';

    SELECT MAX(member_id) INTO v_max_member FROM member;
    SELECT MAX(product_id) INTO v_max_product FROM product;

    SET autocommit = 0;

    WHILE v_i < p_count DO
        -- 인기 상품 편중
        SET v_rand = RAND();
        IF v_rand < 0.40 THEN
            SET v_product_id = FLOOR(RAND() * (v_max_product * 0.05)) + 1;
        ELSE
            SET v_product_id = FLOOR(RAND() * v_max_product) + 1;
        END IF;

        SET v_member_id = FLOOR(RAND() * v_max_member) + 1;

        -- 평점 분포: 4~5점 60%
        SET v_rand = RAND();
        SET v_rating = CASE
            WHEN v_rand < 0.30 THEN 5
            WHEN v_rand < 0.60 THEN 4
            WHEN v_rand < 0.75 THEN 3
            WHEN v_rand < 0.90 THEN 2
            ELSE 1
        END;

        INSERT INTO review (product_id, member_id, rating, content, created_at)
        VALUES (
            v_product_id,
            v_member_id,
            v_rating,
            CASE WHEN RAND() < 0.5 THEN CONCAT('리뷰 내용 ', v_i) ELSE NULL END,
            DATE_SUB(v_base_date, INTERVAL FLOOR(RAND() * 1095) DAY)
        );

        SET v_i = v_i + 1;

        IF v_i % v_batch_size = 0 THEN
            COMMIT;
        END IF;
    END WHILE;

    COMMIT;
    SET autocommit = 1;
END$$

DELIMITER ;

-- [09]
-- =================================================================
-- ShopDB 전체 데이터 생성 스크립트
-- 실행 순서: 반드시 아래 순서대로 실행한다
-- 총 예상 시간: 10~60분 (하드웨어에 따라 다름)
-- =================================================================

USE shop;

-- 대량 데이터 생성 동안 외래 키 검증 해제 (성능 향상)
SET FOREIGN_KEY_CHECKS = 0;

-- 1단계: 카테고리 (위 INSERT 문 실행)
-- (카테고리 INSERT는 위 3.1절 참조)

-- 2단계: 회원 300만 건
CALL sp_generate_members(3000000);

-- 3단계: 상품 500만 건
CALL sp_generate_products(5000000);

-- 4단계: 주문 + 주문상세 (500만 주문, 약 1,000만 주문상세)
CALL sp_generate_orders(5000000);

-- 5단계: 리뷰 300만 건
CALL sp_generate_reviews(3000000);

-- 외래 키 검증 다시 활성화
SET FOREIGN_KEY_CHECKS = 1;

SELECT '=== ShopDB 데이터 생성 완료 ===' AS message;
