-- 04 : entrepôt de données (modèle en étoile : 7 dimensions, 3 tables de faits)
USE OlistDW;
GO
DROP TABLE IF EXISTS dbo.FactSales, dbo.FactPayments, dbo.FactReviews, dbo.RefObjectifs,
  dbo.DimDate, dbo.DimCustomer, dbo.DimProduct, dbo.DimSeller, dbo.DimGeography,
  dbo.DimPaymentType, dbo.DimOrderStatus, dbo.ControlLog;
GO
CREATE TABLE dbo.DimDate (
  DateKey INT PRIMARY KEY, FullDate DATE, [Year] INT, [Quarter] INT, [Month] INT,
  MonthName VARCHAR(20), DayOfMonth INT, [DayOfWeek] INT);
CREATE TABLE dbo.DimGeography (GeoKey INT IDENTITY(1,1) PRIMARY KEY, City VARCHAR(100), State CHAR(2));
CREATE TABLE dbo.DimCustomer (
  CustomerKey INT IDENTITY(1,1) PRIMARY KEY, CustomerBK VARCHAR(50),
  CustomerUniqueId VARCHAR(50), ZipPrefix VARCHAR(10), GeoKey INT);
CREATE TABLE dbo.DimProduct (
  ProductKey INT IDENTITY(1,1) PRIMARY KEY, ProductBK VARCHAR(50),
  CategoryPT VARCHAR(100), CategoryEN VARCHAR(100));
CREATE TABLE dbo.DimSeller (
  SellerKey INT IDENTITY(1,1) PRIMARY KEY, SellerBK VARCHAR(50), ZipPrefix VARCHAR(10), GeoKey INT);
CREATE TABLE dbo.DimPaymentType (PaymentTypeKey INT IDENTITY(1,1) PRIMARY KEY, PaymentType VARCHAR(30));
CREATE TABLE dbo.DimOrderStatus (OrderStatusKey INT IDENTITY(1,1) PRIMARY KEY, OrderStatus VARCHAR(20));

-- Grain : 1 ligne par article de commande
CREATE TABLE dbo.FactSales (
  SalesKey INT IDENTITY(1,1) PRIMARY KEY, OrderBK VARCHAR(50), OrderItemNo INT,
  DateKey INT, CustomerKey INT, ProductKey INT, SellerKey INT, OrderStatusKey INT,
  Price DECIMAL(10,2), Freight DECIMAL(10,2));
-- Grain : 1 ligne par paiement
CREATE TABLE dbo.FactPayments (
  PaymentKey INT IDENTITY(1,1) PRIMARY KEY, OrderBK VARCHAR(50), PaymentSeq INT,
  DateKey INT, CustomerKey INT, PaymentTypeKey INT, Installments INT, PaymentValue DECIMAL(10,2));
-- Grain : 1 ligne par avis (la note est au niveau de la commande, pas de l'article)
CREATE TABLE dbo.FactReviews (
  ReviewKey INT IDENTITY(1,1) PRIMARY KEY, ReviewBK VARCHAR(50), OrderBK VARCHAR(50),
  DateKey INT, CustomerKey INT, ReviewScore INT, DeliveryDays INT);

CREATE TABLE dbo.RefObjectifs (Annee INT, Mois INT, ObjectifCA DECIMAL(14,2));
CREATE TABLE dbo.ControlLog (
  ControlId INT IDENTITY(1,1) PRIMARY KEY, CheckName VARCHAR(100),
  SourceValue DECIMAL(18,2), DWValue DECIMAL(18,2), Status VARCHAR(10), RunDate DATETIME);
GO

-- Dimension Date générée (2016-2018)
;WITH d AS (
  SELECT CAST('2016-01-01' AS DATE) AS dt
  UNION ALL
  SELECT DATEADD(DAY, 1, dt) FROM d WHERE dt < '2018-12-31')
INSERT INTO dbo.DimDate (DateKey, FullDate, [Year], [Quarter], [Month], MonthName, DayOfMonth, [DayOfWeek])
SELECT CONVERT(INT, FORMAT(dt, 'yyyyMMdd')), dt, YEAR(dt), DATEPART(QUARTER, dt),
       MONTH(dt), DATENAME(MONTH, dt), DAY(dt), DATEPART(WEEKDAY, dt)
FROM d
OPTION (MAXRECURSION 0);
GO
