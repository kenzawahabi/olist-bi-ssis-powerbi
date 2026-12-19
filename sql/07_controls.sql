-- 07 : 7 contrôles de réconciliation staging -> entrepôt (package SSIS 04_Controls).
-- Résultats historisés dans dbo.ControlLog.
USE OlistDW;
GO
INSERT INTO dbo.ControlLog (CheckName, SourceValue, DWValue, Status, RunDate)
SELECT CheckName, SourceValue, DWValue,
       CASE WHEN ABS(SourceValue - DWValue) < 0.01 THEN 'OK' ELSE 'ERREUR' END,
       GETDATE()
FROM (VALUES
 ('1 - Commandes avec articles',
   (SELECT CAST(COUNT(DISTINCT order_id) AS DECIMAL(18,2)) FROM OlistStaging.dbo.stg_order_items),
   (SELECT CAST(COUNT(DISTINCT OrderBK) AS DECIMAL(18,2)) FROM dbo.FactSales)),
 ('2 - Lignes d''articles',
   (SELECT CAST(COUNT(*) AS DECIMAL(18,2)) FROM OlistStaging.dbo.stg_order_items),
   (SELECT CAST(COUNT(*) AS DECIMAL(18,2)) FROM dbo.FactSales)),
 ('3 - Chiffre d''affaires (prix)',
   (SELECT CAST(SUM(price) AS DECIMAL(18,2)) FROM OlistStaging.dbo.stg_order_items),
   (SELECT CAST(SUM(Price) AS DECIMAL(18,2)) FROM dbo.FactSales)),
 ('4 - Total des paiements',
   (SELECT CAST(SUM(payment_value) AS DECIMAL(18,2)) FROM OlistStaging.dbo.stg_payments),
   (SELECT CAST(SUM(PaymentValue) AS DECIMAL(18,2)) FROM dbo.FactPayments)),
 ('5 - Nombre d''avis',
   (SELECT CAST(COUNT(*) AS DECIMAL(18,2)) FROM OlistStaging.dbo.stg_reviews),
   (SELECT CAST(COUNT(*) AS DECIMAL(18,2)) FROM dbo.FactReviews)),
 ('6 - Nombre de clients',
   (SELECT CAST(COUNT(*) AS DECIMAL(18,2)) FROM OlistStaging.dbo.stg_customers),
   (SELECT CAST(COUNT(*) AS DECIMAL(18,2)) FROM dbo.DimCustomer)),
 ('7 - Cles orphelines (doit etre 0)',
   CAST(0 AS DECIMAL(18,2)),
   (SELECT CAST(
      (SELECT COUNT(*) FROM dbo.FactSales WHERE CustomerKey IS NULL OR ProductKey IS NULL OR SellerKey IS NULL OR DateKey IS NULL)
    + (SELECT COUNT(*) FROM dbo.FactPayments WHERE CustomerKey IS NULL OR PaymentTypeKey IS NULL)
    + (SELECT COUNT(*) FROM dbo.FactReviews WHERE CustomerKey IS NULL)
    AS DECIMAL(18,2))))
) v(CheckName, SourceValue, DWValue);
GO
SELECT * FROM dbo.ControlLog ORDER BY ControlId DESC;
