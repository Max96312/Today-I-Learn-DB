DROP DATABASE IF EXISTS shop;
-- ShopDB 데이터베이스 생성
CREATE DATABASE IF NOT EXISTS shop;
USE shop;

DROP TABLE IF EXISTS review;
DROP TABLE IF EXISTS order_item;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS product;
DROP TABLE IF EXISTS category;
DROP TABLE IF EXISTS member;

-- 회원 테이블: 약 300만 건
-- 설계 의도: 쇼핑몰의 핵심 엔터티. 이메일 유니크, 등급별 분포, 가입일 범위 검색 등
--          성능 실습에서 다양한 인덱스 패턴을 실험할 수 있도록 설계
CREATE TABLE member (
  member_id   BIGINT       NOT NULL AUTO_INCREMENT,
  email       VARCHAR(100) NOT NULL,
  member_name VARCHAR(50)  NOT NULL,
  grade       VARCHAR(20)  NOT NULL DEFAULT 'BRONZE'
              COMMENT 'BRONZE / SILVER / GOLD / VIP',
  phone       VARCHAR(20) NULL,
  birth_date  DATE        NULL,
  gender      CHAR(1)     NOT NULL COMMENT 'M / F (선택도 실습용, 50/50 분포)',
  created_at  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (member_id),
  UNIQUE KEY uk_member_email (email)
);

-- 카테고리 테이블: 약 50건 (소규모 코드 테이블)
-- 설계 의도: 조인 실습에서 작은 테이블 역할. 드라이빙 테이블 선택 실습 등
CREATE TABLE category (
  category_id   BIGINT       NOT NULL AUTO_INCREMENT,
  category_name VARCHAR(100) NOT NULL,
  parent_id     BIGINT       NULL COMMENT 'NULL이면 최상위 카테고리',
  depth         TINYINT      NOT NULL DEFAULT 0,
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (category_id),
  KEY idx_category_parent_id (parent_id),
  CONSTRAINT fk_category_parent FOREIGN KEY (parent_id) REFERENCES category (category_id)
);

-- 상품 테이블: 약 500만 건
-- 설계 의도: 카테고리별 검색, 가격 범위 검색, 상태 필터링 등
--          카테고리/가격/상태 조합의 복합 인덱스 설계 실습 대상
CREATE TABLE product (
  product_id     BIGINT       NOT NULL AUTO_INCREMENT,
  category_id    BIGINT       NOT NULL,
  product_name   VARCHAR(200) NOT NULL,
  price          INT          NOT NULL COMMENT '원 단위 정수',
  stock          INT          NOT NULL DEFAULT 0,
  product_status VARCHAR(20)  NOT NULL DEFAULT 'ACTIVE'
                 COMMENT 'ACTIVE / INACTIVE / SOLD_OUT',
  description    TEXT         NULL,
  created_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (product_id),
  KEY idx_product_category_id (category_id),
  CONSTRAINT fk_product_category FOREIGN KEY (category_id) REFERENCES category (category_id)
);

-- 주문 테이블: 약 500만 건
-- 설계 의도: 회원별 주문 조회, 날짜 범위 검색, 상태별 필터링 등
--          member_id + 날짜 복합 인덱스 설계, EXPLAIN rows 추정 오차 체험
-- 참고: order는 MySQL 예약어이므로 orders를 사용한다
CREATE TABLE orders (
  order_id      BIGINT      NOT NULL AUTO_INCREMENT,
  member_id     BIGINT      NOT NULL,
  order_status  VARCHAR(20) NOT NULL DEFAULT 'ORDERED'
                COMMENT 'ORDERED / PAID / SHIPPED / DELIVERED / CANCELLED',
  total_price   INT         NOT NULL DEFAULT 0 COMMENT '원 단위 정수',
  ordered_at    DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at    DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (order_id),
  KEY idx_orders_member_id (member_id),
  CONSTRAINT fk_orders_member FOREIGN KEY (member_id) REFERENCES member (member_id)
);

-- 주문 상세 테이블: 약 1,000만 건 (주문당 평균 ~1.8건)
-- 설계 의도: 다중 테이블 조인 실습, 상품별 판매 통계 등
CREATE TABLE order_item (
  order_item_id BIGINT NOT NULL AUTO_INCREMENT,
  order_id      BIGINT NOT NULL,
  product_id    BIGINT NOT NULL,
  quantity      INT    NOT NULL DEFAULT 1,
  unit_price    INT    NOT NULL COMMENT '주문 시점의 상품 단가',
  PRIMARY KEY (order_item_id),
  KEY idx_order_item_order_id (order_id),
  KEY idx_order_item_product_id (product_id),
  CONSTRAINT fk_order_item_order FOREIGN KEY (order_id) REFERENCES orders (order_id),
  CONSTRAINT fk_order_item_product FOREIGN KEY (product_id) REFERENCES product (product_id)
);

-- 리뷰 테이블: 약 300만 건
-- 설계 의도: GROUP BY + COUNT 실습, Using temporary 발생 체험 등
CREATE TABLE review (
  review_id  BIGINT   NOT NULL AUTO_INCREMENT,
  product_id BIGINT   NOT NULL,
  member_id  BIGINT   NOT NULL,
  rating     TINYINT  NOT NULL COMMENT '1~5 점',
  content    TEXT     NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (review_id),
  KEY idx_review_product_id (product_id),
  KEY idx_review_member_id (member_id),
  CONSTRAINT fk_review_product FOREIGN KEY (product_id) REFERENCES product (product_id),
  CONSTRAINT fk_review_member FOREIGN KEY (member_id) REFERENCES member (member_id)
);