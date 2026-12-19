-- 02 : simulation de l'ERP. Chargement des CSV Olist dans OlistSource.
-- Toutes les colonnes sont en texte : les conversions de types se font au passage vers le staging (TRY_CAST).
-- Adapter le chemin des fichiers (ici C:\Temp\csv, un dossier lisible par le service SQL Server).
USE OlistSource;
GO
DROP TABLE IF EXISTS dbo.customers, dbo.orders, dbo.order_items, dbo.order_payments, dbo.products, dbo.sellers;
GO
CREATE TABLE dbo.customers (customer_id NVARCHAR(100), customer_unique_id NVARCHAR(100),
  customer_zip_code_prefix NVARCHAR(100), customer_city NVARCHAR(100), customer_state NVARCHAR(100));
CREATE TABLE dbo.orders (order_id NVARCHAR(100), customer_id NVARCHAR(100), order_status NVARCHAR(100),
  order_purchase_timestamp NVARCHAR(100), order_approved_at NVARCHAR(100),
  order_delivered_carrier_date NVARCHAR(100), order_delivered_customer_date NVARCHAR(100),
  order_estimated_delivery_date NVARCHAR(100));
CREATE TABLE dbo.order_items (order_id NVARCHAR(100), order_item_id NVARCHAR(100),
  product_id NVARCHAR(100), seller_id NVARCHAR(100), shipping_limit_date NVARCHAR(100),
  price NVARCHAR(100), freight_value NVARCHAR(100));
CREATE TABLE dbo.order_payments (order_id NVARCHAR(100), payment_sequential NVARCHAR(100),
  payment_type NVARCHAR(100), payment_installments NVARCHAR(100), payment_value NVARCHAR(100));
CREATE TABLE dbo.products (product_id NVARCHAR(100), product_category_name NVARCHAR(100),
  product_name_lenght NVARCHAR(100), product_description_lenght NVARCHAR(100),
  product_photos_qty NVARCHAR(100), product_weight_g NVARCHAR(100), product_length_cm NVARCHAR(100),
  product_height_cm NVARCHAR(100), product_width_cm NVARCHAR(100));
CREATE TABLE dbo.sellers (seller_id NVARCHAR(100), seller_zip_code_prefix NVARCHAR(100),
  seller_city NVARCHAR(100), seller_state NVARCHAR(100));
GO
BULK INSERT dbo.customers FROM 'C:\Temp\csv\olist_customers_dataset.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', TABLOCK);
BULK INSERT dbo.orders FROM 'C:\Temp\csv\olist_orders_dataset.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', TABLOCK);
BULK INSERT dbo.order_items FROM 'C:\Temp\csv\olist_order_items_dataset.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', TABLOCK);
BULK INSERT dbo.order_payments FROM 'C:\Temp\csv\olist_order_payments_dataset.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', TABLOCK);
BULK INSERT dbo.products FROM 'C:\Temp\csv\olist_products_dataset.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', TABLOCK);
BULK INSERT dbo.sellers FROM 'C:\Temp\csv\olist_sellers_dataset.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', TABLOCK);
GO
-- Attendu : 99441 / 99441 / 112650 / 103886 / 32951 / 3095
SELECT 'customers' t, COUNT(*) n FROM customers UNION ALL
SELECT 'orders', COUNT(*) FROM orders UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items UNION ALL
SELECT 'order_payments', COUNT(*) FROM order_payments UNION ALL
SELECT 'products', COUNT(*) FROM products UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers;
