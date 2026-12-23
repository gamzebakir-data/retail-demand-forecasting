SELECT p.category,
       ROUND(AVG(r."Inventory Level"), 0) AS ort_stok,
       ROUND(AVG(r."Units Sold"), 0)      AS ort_satis,
       ROUND(AVG(r."Units Ordered"), 0)   AS ort_siparis,
       ROUND(AVG(r."Inventory Level") / AVG(r."Units Sold"), 1) AS stok_gun_karsiligi
FROM sales_raw r
JOIN store_products p
  ON r."Store ID" = p.store_id AND r."Product ID" = p.product_id
GROUP BY p.category
ORDER BY stok_gun_karsiligi ASC;