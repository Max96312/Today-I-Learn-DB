-- 1. 테이블 초기화 (기존 테이블 삭제 후 재생성)
DROP TABLE IF EXISTS daily_sales_stats;
DROP TABLE IF EXISTS orders;

-- 통계 테이블 생성
CREATE TABLE daily_sales_stats (
  stat_date DATE NOT NULL,
  total_order_count INT NOT NULL DEFAULT 0,
  total_sales_amount BIGINT NOT NULL DEFAULT 0,
  PRIMARY KEY (stat_date)
);

-- 주문 테이블 생성
CREATE TABLE orders (
  order_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  customer_id BIGINT NOT NULL,
  total_amount INT NOT NULL,
  order_status VARCHAR(20) NOT NULL,
  order_date DATETIME NOT NULL
);

CREATE INDEX idx_orders_order_date ON orders (order_date);
-- 2. 과거 데이터 입력 (통계 테이블)
-- 1월 1일 ~ 1월 3일 데이터는 이미 배치가 돌아서 통계 테이블에 요약되어 있다고 가정한다.
INSERT INTO daily_sales_stats (stat_date, total_order_count, total_sales_amount)
VALUES
('2026-01-01', 3, 50000),
('2026-01-02', 2, 80000),
('2026-01-03', 1, 45000);

-- 3. 오늘 실시간 데이터 입력 (주문 테이블)
-- 1월 4일(오늘) 주문은 아직 배치가 돌지 않았으므로 원본 orders 테이블에만 존재한다.
INSERT INTO orders (customer_id, total_amount, order_status, order_date)
VALUES
(10, 60000, 'COMPLETED', '2026-01-04 10:00:00'), -- 오늘 오전 주문 1
(11, 20000, 'COMPLETED', '2026-01-04 11:30:00'); -- 오늘 오전 주문 2

-- 1. 과거 데이터 (통계 테이블 조회)
SELECT
  stat_date,
  total_order_count,
  total_sales_amount
FROM daily_sales_stats
WHERE stat_date >= '2026-01-01' AND stat_date < '2026-01-04'
UNION ALL

-- 2. 오늘 실시간 데이터 (원본 테이블 직접 집계)
SELECT
  DATE(order_date) as stat_date,
  COUNT(*) as total_order_count,
  SUM(total_amount) as total_sales_amount
FROM orders
WHERE order_date >= '2026-01-04 00:00:00'
  AND order_status = 'COMPLETED'
GROUP BY DATE(order_date);

SELECT
  DATE_FORMAT(stat_date, '%Y-%m') as stat_month,
  SUM(total_order_count) AS monthly_order_count,
  SUM(total_sales_amount) AS monthly_sales_amount
FROM (
  -- 1. 과거 데이터 (통계 테이블)

  SELECT
    stat_date,
    total_order_count,
    total_sales_amount
  FROM daily_sales_stats
  WHERE stat_date >= '2026-01-01' AND stat_date < '2026-01-04'
 
  UNION ALL
 
  -- 2. 오늘 실시간 데이터 (원본 테이블)
  SELECT
    DATE(order_date) as stat_date,
    COUNT(*) as total_order_count,
    SUM(total_amount) as total_sales_amount
  FROM orders
  WHERE order_date >= '2026-01-04 00:00:00'
    AND order_status = 'COMPLETED'
  GROUP BY DATE(order_date)
) AS hybrid_table
GROUP BY DATE_FORMAT(stat_date, '%Y-%m');