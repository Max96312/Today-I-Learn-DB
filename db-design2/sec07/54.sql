-- 2025년 11월, 12월 데이터 강제 입력
INSERT INTO daily_sales_stats VALUES ('2025-11-01', 1, 10000);
INSERT INTO daily_sales_stats VALUES ('2025-11-02', 2, 15000);
INSERT INTO daily_sales_stats VALUES ('2025-12-01', 2, 20000);
INSERT INTO daily_sales_stats VALUES ('2025-12-02', 3, 21000);

SELECT
  DATE_FORMAT(stat_date, '%Y-%m') as stat_month,
  SUM(total_order_count) as monthly_order_count,
  SUM(total_sales_amount) as monthly_sales_amount
FROM daily_sales_stats
WHERE stat_date >= '2025-11-01' AND stat_date < '2026-02-01'
GROUP BY DATE_FORMAT(stat_date, '%Y-%m');

SELECT
  DATE_FORMAT(stat_date, '%Y') AS stat_year,
  SUM(total_order_count) AS yearly_order_count,
  SUM(total_sales_amount) AS yearly_sales_amount
FROM daily_sales_stats
WHERE stat_date >= '2025-01-01' AND stat_date < '2027-01-01'
GROUP BY DATE_FORMAT(stat_date, '%Y');