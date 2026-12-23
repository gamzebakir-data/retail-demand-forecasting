SELECT
  (SELECT COUNT(*) FROM sales_raw)      AS satir,
  (SELECT COUNT(*) FROM stores)         AS magaza,
  (SELECT COUNT(*) FROM store_products) AS cift;