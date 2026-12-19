-- 03 : tables de staging (typées). Elles sont remplies par le package SSIS 01_Source_To_Staging.
USE OlistStaging;
GO
DROP TABLE IF EXISTS dbo.stg_orders, dbo.stg_customers, dbo.stg_order_items,
  dbo.stg_payments, dbo.stg_products, dbo.stg_sellers, dbo.stg_reviews,
  dbo.stg_geolocation, dbo.stg_category_translation, dbo.stg_objectifs;
GO
CREATE TABLE dbo.stg_orders (
  order_id VARCHAR(50), customer_id VARCHAR(50), order_status VARCHAR(20),
  order_purchase_timestamp DATETIME, order_delivered_customer_date DATETIME,
  order_estimated_delivery_date DATETIME);
CREATE TABLE dbo.stg_customers (
  customer_id VARCHAR(50), customer_unique_id VARCHAR(50),
  customer_zip_code_prefix VARCHAR(10), customer_city VARCHAR(100), customer_state CHAR(2));
CREATE TABLE dbo.stg_order_items (
  order_id VARCHAR(50), order_item_id INT, product_id VARCHAR(50), seller_id VARCHAR(50),
  price DECIMAL(10,2), freight_value DECIMAL(10,2));
CREATE TABLE dbo.stg_payments (
  order_id VARCHAR(50), payment_sequential INT, payment_type VARCHAR(30),
  payment_installments INT, payment_value DECIMAL(10,2));
CREATE TABLE dbo.stg_products (product_id VARCHAR(50), product_category_name VARCHAR(100));
CREATE TABLE dbo.stg_sellers (
  seller_id VARCHAR(50), seller_zip_code_prefix VARCHAR(10),
  seller_city VARCHAR(100), seller_state CHAR(2));
CREATE TABLE dbo.stg_reviews (
  review_id VARCHAR(50), order_id VARCHAR(50), review_score INT, review_creation_date DATETIME);
CREATE TABLE dbo.stg_geolocation (
  zip_prefix VARCHAR(10), lat FLOAT, lng FLOAT, city VARCHAR(100), state CHAR(2));
CREATE TABLE dbo.stg_category_translation (
  product_category_name VARCHAR(100), product_category_name_english VARCHAR(100));
CREATE TABLE dbo.stg_objectifs (Annee INT, Mois INT, Objectif_CA DECIMAL(14,2));
GO
