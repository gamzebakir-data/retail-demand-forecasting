SELECT r."Promotion" AS promosyon,
       COUNT(*)                          AS gun_sayisi,
       ROUND(AVG(r."Demand"), 0)         AS ort_talep,
       ROUND(AVG(r."Units Sold"), 0)     AS ort_satis,
       ROUND(AVG(r."Inventory Level"), 0) AS ort_stok,
       ROUND(AVG(r."Units Ordered"), 0)  AS ort_siparis
FROM sales_raw r
GROUP BY r."Promotion"; 