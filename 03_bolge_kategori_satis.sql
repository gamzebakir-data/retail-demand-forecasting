SELECT s.region, p.category,
       SUM(r."Units Sold")        AS toplam_satis,
       ROUND(AVG(r."Demand"), 1)  AS ort_talep
FROM sales_raw r
JOIN stores s
  ON r."Store ID" = s.store_id
JOIN store_products p
  ON r."Store ID" = p.store_id AND r."Product ID" = p.product_id
GROUP BY s.region, p.category
ORDER BY toplam_satis DESC;