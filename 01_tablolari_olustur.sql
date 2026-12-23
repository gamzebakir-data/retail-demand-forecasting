CREATE TABLE stores AS
SELECT DISTINCT "Store ID" AS store_id, Region AS region
FROM sales_raw;

CREATE TABLE store_products AS
SELECT DISTINCT "Store ID" AS store_id, "Product ID" AS product_id, Category AS category
FROM sales_raw;

SELECT COUNT(*) FROM sales_raw;
SELECT COUNT(*) FROM stores;
SELECT COUNT(*) FROM store_products;


