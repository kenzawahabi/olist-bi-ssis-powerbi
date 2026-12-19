-- 05 : chargement des dimensions (exécuté par le package SSIS 02_Load_Dimensions).
-- Chaque requête est rejouable : WHERE NOT EXISTS évite les doublons. DimGeography doit passer en premier.
USE OlistDW;
GO
INSERT INTO dbo.DimGeography (City, State)
SELECT DISTINCT c.city, c.state
FROM (SELECT customer_city AS city, customer_state AS state FROM OlistStaging.dbo.stg_customers
      UNION
      SELECT seller_city, seller_state FROM OlistStaging.dbo.stg_sellers) c
WHERE NOT EXISTS (SELECT 1 FROM dbo.DimGeography g WHERE g.City = c.city AND g.State = c.state);

INSERT INTO dbo.DimCustomer (CustomerBK, CustomerUniqueId, ZipPrefix, GeoKey)
SELECT s.customer_id, s.customer_unique_id, s.customer_zip_code_prefix, g.GeoKey
FROM OlistStaging.dbo.stg_customers s
LEFT JOIN dbo.DimGeography g ON g.City = s.customer_city AND g.State = s.customer_state
WHERE NOT EXISTS (SELECT 1 FROM dbo.DimCustomer d WHERE d.CustomerBK = s.customer_id);

INSERT INTO dbo.DimProduct (ProductBK, CategoryPT, CategoryEN)
SELECT p.product_id,
       ISNULL(NULLIF(p.product_category_name,''), 'inconnu'),
       ISNULL(t.product_category_name_english, ISNULL(NULLIF(p.product_category_name,''), 'unknown'))
FROM OlistStaging.dbo.stg_products p
LEFT JOIN OlistStaging.dbo.stg_category_translation t ON t.product_category_name = p.product_category_name
WHERE NOT EXISTS (SELECT 1 FROM dbo.DimProduct d WHERE d.ProductBK = p.product_id);

INSERT INTO dbo.DimSeller (SellerBK, ZipPrefix, GeoKey)
SELECT s.seller_id, s.seller_zip_code_prefix, g.GeoKey
FROM OlistStaging.dbo.stg_sellers s
LEFT JOIN dbo.DimGeography g ON g.City = s.seller_city AND g.State = s.seller_state
WHERE NOT EXISTS (SELECT 1 FROM dbo.DimSeller d WHERE d.SellerBK = s.seller_id);

INSERT INTO dbo.DimPaymentType (PaymentType)
SELECT DISTINCT p.payment_type FROM OlistStaging.dbo.stg_payments p
WHERE p.payment_type IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM dbo.DimPaymentType d WHERE d.PaymentType = p.payment_type);

INSERT INTO dbo.DimOrderStatus (OrderStatus)
SELECT DISTINCT o.order_status FROM OlistStaging.dbo.stg_orders o
WHERE o.order_status IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM dbo.DimOrderStatus d WHERE d.OrderStatus = o.order_status);
GO
