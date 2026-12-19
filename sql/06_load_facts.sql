-- 06 : chargement des faits (package SSIS 03_Load_Facts). Rechargement complet à chaque exécution.
USE OlistDW;
GO
TRUNCATE TABLE dbo.FactSales;
INSERT INTO dbo.FactSales
  (OrderBK, OrderItemNo, DateKey, CustomerKey, ProductKey, SellerKey, OrderStatusKey, Price, Freight)
SELECT oi.order_id, oi.order_item_id,
       YEAR(o.order_purchase_timestamp)*10000 + MONTH(o.order_purchase_timestamp)*100 + DAY(o.order_purchase_timestamp),
       c.CustomerKey, p.ProductKey, s.SellerKey, st.OrderStatusKey, oi.price, oi.freight_value
FROM OlistStaging.dbo.stg_order_items oi
LEFT JOIN OlistStaging.dbo.stg_orders o ON o.order_id = oi.order_id
LEFT JOIN dbo.DimCustomer c ON c.CustomerBK = o.customer_id
LEFT JOIN dbo.DimProduct p ON p.ProductBK = oi.product_id
LEFT JOIN dbo.DimSeller s ON s.SellerBK = oi.seller_id
LEFT JOIN dbo.DimOrderStatus st ON st.OrderStatus = o.order_status;

TRUNCATE TABLE dbo.FactPayments;
INSERT INTO dbo.FactPayments
  (OrderBK, PaymentSeq, DateKey, CustomerKey, PaymentTypeKey, Installments, PaymentValue)
SELECT pay.order_id, pay.payment_sequential,
       YEAR(o.order_purchase_timestamp)*10000 + MONTH(o.order_purchase_timestamp)*100 + DAY(o.order_purchase_timestamp),
       c.CustomerKey, pt.PaymentTypeKey, pay.payment_installments, pay.payment_value
FROM OlistStaging.dbo.stg_payments pay
LEFT JOIN OlistStaging.dbo.stg_orders o ON o.order_id = pay.order_id
LEFT JOIN dbo.DimCustomer c ON c.CustomerBK = o.customer_id
LEFT JOIN dbo.DimPaymentType pt ON pt.PaymentType = pay.payment_type;

TRUNCATE TABLE dbo.FactReviews;
INSERT INTO dbo.FactReviews (ReviewBK, OrderBK, DateKey, CustomerKey, ReviewScore, DeliveryDays)
SELECT r.review_id, r.order_id,
       YEAR(r.review_creation_date)*10000 + MONTH(r.review_creation_date)*100 + DAY(r.review_creation_date),
       c.CustomerKey, r.review_score,
       DATEDIFF(DAY, o.order_purchase_timestamp, o.order_delivered_customer_date)
FROM OlistStaging.dbo.stg_reviews r
LEFT JOIN OlistStaging.dbo.stg_orders o ON o.order_id = r.order_id
LEFT JOIN dbo.DimCustomer c ON c.CustomerBK = o.customer_id;

TRUNCATE TABLE dbo.RefObjectifs;
INSERT INTO dbo.RefObjectifs (Annee, Mois, ObjectifCA)
SELECT Annee, Mois, Objectif_CA FROM OlistStaging.dbo.stg_objectifs;
GO
