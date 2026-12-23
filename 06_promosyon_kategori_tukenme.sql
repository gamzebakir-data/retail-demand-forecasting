SELECT p.category,
       r."Promotion" AS promosyon,
       COUNT(*) AS gun_sayisi,
       ROUND(100.0 * SUM(CASE WHEN r."Units Sold" >= r."Inventory Level"
                               AND r."Inventory Level" > 0 THEN 1 ELSE 0 END)
             / COUNT(*), 1) AS tukenme_yuzde
FROM sales_raw r
JOIN store_products p
  ON r."Store ID" = p.store_id AND r."Product ID" = p.product_id
GROUP BY p.category, r."Promotion"
ORDER BY p.category, promosyon;