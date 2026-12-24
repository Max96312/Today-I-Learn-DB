DROP TABLE IF EXISTS daily_sales_stats;

CREATE TABLE daily_sales_stats (
  stat_date DATE NOT NULL,
  total_order_count INT NOT NULL DEFAULT 0,
  total_sales_amount BIGINT NOT NULL DEFAULT 0,
  PRIMARY KEY (stat_date)
);

-- 1월 1일 00시부터 1월 2일 00시 직전까지의 데이터 (1월 1일 전체)
INSERT INTO daily_sales_stats (stat_date, total_order_count, total_sales_amount)
SELECT
  DATE(order_date),
  COUNT(*),
  SUM(total_amount)
FROM orders
WHERE order_date >= '2026-01-01 00:00:00'
  AND order_date < '2026-01-02 00:00:00'
  AND order_status = 'COMPLETED'
GROUP BY DATE(order_date);

SELECT * FROM daily_sales_stats;

SELECT * FROM daily_sales_stats
WHERE stat_date = '2026-01-01';