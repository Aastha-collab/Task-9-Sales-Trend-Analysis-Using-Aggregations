# Task-9-Sales-Trend-Analysis-Using-Aggregations

#  Project Overview

This project focuses on analyzing **online sales trends** using SQL.
I have used the `online_sales` table containing order-level transaction data.
The main objectives are to:

1. Aggregate **monthly revenue** and **order volume**
2. Handle **duplicate order line-items** and **NULL values** correctly
3. Identify **top revenue-generating months**
4. Optimize queries for large datasets

This analysis is essential for **business trend forecasting**, **seasonality detection**, and **revenue reporting**.

---

#  Database Schema

Worked with a single table: **`online_sales`**

| Column      | Data Type     | Description                                                                  |
| ----------- | ------------- | ---------------------------------------------------------------------------- |
| id          | INT (PK)      | Auto-increment unique row ID                                                 |
| order\_id   | VARCHAR       | Unique identifier for each order (may repeat if order has multiple products) |
| order\_date | DATETIME      | Date and time when the order was placed                                      |
| amount      | DECIMAL(12,2) | Revenue amount for this line-item                                            |
| product\_id | VARCHAR       | Product identifier                                                           |
| created\_at | TIMESTAMP     | Record creation time                                                         |

---

###  ER Diagram

![View ER Diagram](https://github.com/Aastha-collab/Task-9-Sales-Trend-Analysis-Using-Aggregations/blob/9b01206cefa81ab5ca38fbfa125363290d163e5f/Sales%20analysis%20ER.png)

> 🔹 Since this task involves only one table, the diagram is simple (no relationships with other tables).

---

#  Steps Performed

### 1. Data Preparation

* Created database `sales_analysis` and table `online_sales`.
* Inserted sample transaction data.
* Added **indexes** on `order_date` and `order_id` for query optimization.

### 2. Data Cleaning

* Checked **NULL values** (`amount` field can sometimes be NULL).
* Checked for **duplicate order\_id** entries (multi-line orders).
* Applied `COALESCE(amount, 0)` when treating NULL as 0 revenue.

### 3. Aggregation & Analysis

* Extracted **Year** and **Month** using `EXTRACT(YEAR FROM order_date)` and `EXTRACT(MONTH FROM order_date)`.
* Calculated **monthly revenue** (`SUM(amount)`) and **order volume** (`COUNT(DISTINCT order_id)`).
* Used `GROUP BY` to bucket results by month/year.
* Applied `ORDER BY` to sort chronologically or by revenue.
* Used `LIMIT` with `ORDER BY revenue DESC` to find **top 5 months**.
* Formatted results for readability (`YYYY-MM` using `DATE_FORMAT` or `TO_CHAR`).

---

#  Key Queries

### Monthly Revenue & Order Count

```sql
SELECT
    EXTRACT(YEAR FROM order_date) AS year,
    EXTRACT(MONTH FROM order_date) AS month,
    SUM(amount) AS total_revenue,
    COUNT(DISTINCT order_id) AS order_count
FROM online_sales
GROUP BY EXTRACT(YEAR FROM order_date), EXTRACT(MONTH FROM order_date)
ORDER BY year, month;
```
![View Table Schema](https://github.com/Aastha-collab/Task-9-Sales-Trend-Analysis-Using-Aggregations/blob/96435f172f56994fc2cc99f479f3936c20cba4bb/Rev%20%26%20order.png)

### Filter for 2023 Only

```sql
SELECT
    EXTRACT(MONTH FROM order_date) AS month,
    SUM(amount) AS total_revenue,
    COUNT(DISTINCT order_id) AS order_count
FROM online_sales
WHERE EXTRACT(YEAR FROM order_date) = 2023
GROUP BY EXTRACT(MONTH FROM order_date)
ORDER BY month;
```
![View Table Schema](https://github.com/Aastha-collab/Task-9-Sales-Trend-Analysis-Using-Aggregations/blob/96435f172f56994fc2cc99f479f3936c20cba4bb/Filter.png)

### Top 5 Revenue-Generating Months

```sql
SELECT
    EXTRACT(YEAR FROM order_date) AS year,
    EXTRACT(MONTH FROM order_date) AS month,
    SUM(amount) AS total_revenue
FROM online_sales
GROUP BY EXTRACT(YEAR FROM order_date), EXTRACT(MONTH FROM order_date)
ORDER BY total_revenue DESC
LIMIT 5;
```
![View Table Schema](https://github.com/Aastha-collab/Task-9-Sales-Trend-Analysis-Using-Aggregations/blob/96435f172f56994fc2cc99f479f3936c20cba4bb/Top%20performing%20month.png)
---

#  Insights

1. **Revenue Trends**

   * Monthly aggregation shows clear seasonality in orders and revenue.
   * Some months contribute significantly higher revenue due to promotions or festive seasons.

2. **Order Volume vs Revenue**

   * Not all high-order-volume months bring high revenue.
   * Indicates influence of **average order value (AOV)**.

3. **Top 5 Months**

   * Pinpoints peak sales months — useful for **inventory planning** and **marketing campaigns**.

4. **NULLs & Data Quality**

   * Revenue sums ignore NULLs by default.
   * Important to decide if NULL = 0 (e.g., canceled orders) or should be excluded.

---
