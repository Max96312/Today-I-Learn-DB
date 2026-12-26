DROP TABLE IF EXISTS intraday_sales_stats;

CREATE TABLE intraday_sales_stats (
  today_date DATE NOT NULL,
  total_order_count INT NOT NULL DEFAULT 0,
  total_sales_amount BIGINT NOT NULL DEFAULT 0,
  updated_at DATETIME,
  PRIMARY KEY (today_date)
);

SELECT count(*)
FROM intraday_sales_stats
WHERE today_date = '2026-01-02';

-- 상황 A. 데이터가 없는 경우 (New)
INSERT INTO intraday_sales_stats (today_date, total_order_count, total_sales_amount, updated_at)
SELECT
  DATE(order_date),
  COUNT(*),
  SUM(total_amount),
  '2026-01-02 00:05:00' -- NOW()를 사용해야 하지만, 예시에서는 직접 입력
FROM orders
WHERE order_date >= '2026-01-02' AND order_date < '2026-01-03'
  AND order_status = 'COMPLETED'
GROUP BY DATE(order_date);

-- 상황 B. 데이터가 이미 있는 경우 (Update)
SELECT count(*)
FROM intraday_sales_stats
WHERE today_date = '2026-01-02';

-- 애플리케이션에서 미리 계산된 값을 파라미터로 바인딩한다고 가정한다.
-- 여기서는 이해를 돕기 위해 서브쿼리를 사용해 값을 갱신한다.
UPDATE intraday_sales_stats
SET
  total_order_count = (SELECT COUNT(*) FROM orders WHERE order_date >= '2026-01-02' AND order_date < '2026-01-03' AND order_status = 'COMPLETED'),
  total_sales_amount = (SELECT SUM(total_amount) FROM orders WHERE order_date >= '2026-01-02' AND order_date < '2026-01-03' AND order_status = 'COMPLETED'),
  updated_at = '2026-01-02 00:10:00' -- NOW()를 사용해야 하지만, 예시에서는 직접 입력
WHERE today_date = '2026-01-02';

SELECT * FROM intraday_sales_stats;

DROP TABLE IF EXISTS intraday_sales_stats;

CREATE TABLE intraday_sales_stats (
  today_date DATE NOT NULL,
  total_order_count INT NOT NULL DEFAULT 0,
  total_sales_amount BIGINT NOT NULL DEFAULT 0,
  updated_at DATETIME,
  PRIMARY KEY (today_date)
);

INSERT INTO intraday_sales_stats (today_date, total_order_count, total_sales_amount, updated_at)
SELECT
  DATE(order_date),
  COUNT(*),
  SUM(total_amount),
  NOW()
FROM orders
WHERE order_date >= '2026-01-02'
  AND order_status = 'COMPLETED'
GROUP BY DATE(order_date)
ON DUPLICATE KEY UPDATE
  total_order_count = VALUES(total_order_count), -- 입력하려고 했던 바로 그 값 (New)
  total_sales_amount = VALUES(total_sales_amount), -- 입력하려고 했던 바로 그 값 (New)
  updated_at = VALUES(updated_at); -- 입력하려고 했던 바로 그 값 (New)

INSERT INTO intraday_sales_stats (today_date, total_order_count, total_sales_amount, updated_at)
SELECT * FROM (
  -- 1. 먼저 오늘치 데이터를 집계하는 서브쿼리를 만든다.
  SELECT
    DATE(order_date) as today_date,
    COUNT(*) as total_order_count,
    SUM(total_amount) as total_sales_amount,
    NOW() as updated_at
  FROM orders
  WHERE order_date >= '2026-01-02'
    AND order_status = 'COMPLETED'
  GROUP BY DATE(order_date)
) AS new_stats -- 2. 이 집계 결과(테이블)에 'new_stats'라는 별칭을 붙인다.
ON DUPLICATE KEY UPDATE
  total_order_count = new_stats.total_order_count, -- 서브쿼리의 값으로 덮어쓰기
  total_sales_amount = new_stats.total_sales_amount, -- 서브쿼리의 값으로 덮어쓰기
  updated_at = new_stats.updated_at; -- 서브쿼리의 시간으로 갱신

SELECT * FROM intraday_sales_stats;

SELECT * FROM intraday_sales_stats;