-- Create DB & user
CREATE DATABASE IF NOT EXISTS sales_analysis;
USE sales_analysis;

-- Create table
DROP TABLE IF EXISTS online_sales;
CREATE TABLE online_sales (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_id VARCHAR(100) NOT NULL,        
  order_date DATETIME NOT NULL,
  amount DECIMAL(12,2),                  
  product_id VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Helpful indexes for analytics queries
CREATE INDEX idx_order_date ON online_sales(order_date);
CREATE INDEX idx_order_id ON online_sales(order_id);
CREATE INDEX idx_orderdate_orderid ON online_sales(order_date, order_id);

-- idx_order_date helps range scans by date; idx_order_id helps aggregations by order; 
-- idx_orderdate_orderid can be useful for some grouped queries and covering index scenarios.

-- Inserting small sample data
INSERT INTO 
online_sales (order_id, order_date, amount, product_id) 
VALUES
('ORD-001', '2023-01-05 10:15:00', 120.50, 'P-100'),
('ORD-002', '2023-01-11 14:22:00', 45.00,  'P-200'),
('ORD-002', '2023-01-11 14:22:00', 30.00,  'P-201'),  
('ORD-003', '2023-02-03 09:00:00', 300.00, 'P-300'),
('ORD-004', '2023-02-17 16:30:00', NULL,   'P-300'),  
('ORD-005', '2023-03-10 12:00:00', 150.00, 'P-101'),
('ORD-006', '2023-03-15 13:10:00', 200.00, 'P-105'),
('ORD-007', '2023-03-21 11:00:00', 75.00,  'P-200'),
('ORD-008', '2023-04-02 09:05:00', 250.00, 'P-400'),
('ORD-009', '2022-12-30 18:00:00', 500.00, 'P-999'),
('ORD-010', '2023-01-31 23:55:00', 90.00,  'P-110');

-- Basic inspection & nulls / duplicates checks
-- Total rows
SELECT COUNT(*) AS total_rows, 
COUNT(DISTINCT order_id) AS distinct_orders 
FROM online_sales;

-- Null counts per column
SELECT 
  SUM(amount IS NULL) AS amount_nulls,
  SUM(order_date IS NULL) AS order_date_nulls,
  SUM(product_id IS NULL) AS product_nulls
FROM online_sales;

-- Show orders that have multiple lines (duplicates by order_id)
SELECT order_id, COUNT(*) AS line, SUM(COALESCE(amount,0)) AS sum_amount
FROM online_sales
GROUP BY order_id
HAVING COUNT(*) > 1;

-- 1. Extract Year & Month
SELECT 
    EXTRACT(YEAR FROM order_date) AS year,
    EXTRACT(MONTH FROM order_date) AS month
FROM online_sales
LIMIT 5;

-- 2. Aggregate Revenue & Orders
SELECT
    EXTRACT(YEAR FROM order_date) AS year,
    EXTRACT(MONTH FROM order_date) AS month,
    SUM(amount) AS total_revenue,
    COUNT(DISTINCT order_id) AS order_count
FROM online_sales
GROUP BY EXTRACT(YEAR FROM order_date), EXTRACT(MONTH FROM order_date);

-- 3. Sort Results Chronologically
SELECT
    EXTRACT(YEAR FROM order_date) AS year,
    EXTRACT(MONTH FROM order_date) AS month,
    SUM(amount) AS total_revenue,
    COUNT(DISTINCT order_id) AS order_count
FROM online_sales
GROUP BY EXTRACT(YEAR FROM order_date), EXTRACT(MONTH FROM order_date)
ORDER BY year ASC, month ASC;

-- 4. Filter for a Specific Year (e.g., 2023)
SELECT
    EXTRACT(YEAR FROM order_date) AS year,
    EXTRACT(MONTH FROM order_date) AS month,
    SUM(amount) AS total_revenue,
    COUNT(DISTINCT order_id) AS order_count
FROM online_sales
WHERE EXTRACT(YEAR FROM order_date) = 2023
GROUP BY EXTRACT(YEAR FROM order_date), EXTRACT(MONTH FROM order_date)
ORDER BY month ASC;

-- 5. Top Performing Months
SELECT
    EXTRACT(YEAR FROM order_date) AS year,
    EXTRACT(MONTH FROM order_date) AS month,
    SUM(amount) AS total_revenue
FROM online_sales
GROUP BY EXTRACT(YEAR FROM order_date), EXTRACT(MONTH FROM order_date)
ORDER BY total_revenue DESC
LIMIT 5;

-- 6. Better Readability (Format YYYY-MM)
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS years_month,
    SUM(amount) AS total_revenue,
    COUNT(DISTINCT order_id) AS order_count
FROM online_sales
GROUP BY years_month
ORDER BY years_month;

-- END -- 