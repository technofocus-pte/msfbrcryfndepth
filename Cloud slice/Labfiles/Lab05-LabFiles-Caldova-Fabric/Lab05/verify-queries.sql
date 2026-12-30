-- Caldova Pharmacy Pulse: check the Delta tables in the CaldovaPharmacyLH lakehouse
-- Run in the SQL analytics endpoint (New SQL query). Expected results are in the comments.

-- 1. Row count per table
--    calendar 182 | products 36 | sales 53498 | sites 12 | targets 2092
SELECT 'calendar' AS table_name, COUNT(*) AS row_count FROM calendar
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'sales',    COUNT(*) FROM sales
UNION ALL SELECT 'sites',    COUNT(*) FROM sites
UNION ALL SELECT 'targets',  COUNT(*) FROM targets
ORDER BY table_name;

-- 2. Totals that the semantic model must match later
--    total_sales 7184452.00 | total_cost 4178197.46 | units 163364 | sales_target 7469160.09
SELECT
    CAST((SELECT SUM(SalesAmount) FROM sales)   AS DECIMAL(18,2)) AS total_sales,
    CAST((SELECT SUM(CostAmount)  FROM sales)   AS DECIMAL(18,2)) AS total_cost,
    (SELECT SUM(Units) FROM sales)                                AS units,
    CAST((SELECT SUM(SalesTarget) FROM targets) AS DECIMAL(18,2)) AS sales_target;
