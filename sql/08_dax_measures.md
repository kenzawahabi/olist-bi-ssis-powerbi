# Mesures DAX (Power BI)

```DAX
CA = SUM(FactSales[Price])
Nb Commandes = DISTINCTCOUNT(FactSales[OrderBK])
Panier Moyen = DIVIDE([CA], [Nb Commandes])
Frais de port = SUM(FactSales[Freight])
Nb Clients = CALCULATE(DISTINCTCOUNT(DimCustomer[CustomerUniqueId]), FactSales)
CA N-1 = CALCULATE([CA], SAMEPERIODLASTYEAR(DimDate[FullDate]))
Evolution % =
VAR prec = [CA N-1]
RETURN IF(prec < 1000000, BLANK(), DIVIDE([CA] - prec, prec))
Total Paiements = SUM(FactPayments[PaymentValue])
Note Moyenne = AVERAGE(FactReviews[ReviewScore])
Delai Livraison Moyen = AVERAGE(FactReviews[DeliveryDays])
Nb Avis = COUNTROWS(FactReviews)
Pct Avis Negatifs =
DIVIDE(CALCULATE(COUNTROWS(FactReviews), FactReviews[ReviewScore] <= 2), COUNTROWS(FactReviews))
Objectif =
CALCULATE(
    SUM(RefObjectifs[ObjectifCA]),
    TREATAS(VALUES(DimDate[Year]), RefObjectifs[Annee]),
    TREATAS(VALUES(DimDate[Month]), RefObjectifs[Mois]))
Realise vs Objectif % = DIVIDE([CA], [Objectif])
Clients Recurrents =
COUNTROWS(FILTER(VALUES(DimCustomer[CustomerUniqueId]),
    CALCULATE(DISTINCTCOUNT(FactSales[OrderBK])) > 1))
Taux Fidelite = DIVIDE([Clients Recurrents], [Nb Clients])
Clients 2017 et 2018 =
VAR c17 = CALCULATETABLE(SUMMARIZE(FactSales, DimCustomer[CustomerUniqueId]),
    REMOVEFILTERS(DimDate), DimDate[Year] = 2017)
VAR c18 = CALCULATETABLE(SUMMARIZE(FactSales, DimCustomer[CustomerUniqueId]),
    REMOVEFILTERS(DimDate), DimDate[Year] = 2018)
RETURN COUNTROWS(INTERSECT(c17, c18))
```
