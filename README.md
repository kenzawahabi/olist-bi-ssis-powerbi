# Olist BI : du fichier brut au tableau de bord

Chaîne Business Intelligence complète construite de bout en bout sur le dataset e-commerce **Olist** (Brésil, environ 100 000 commandes) :

**SQL Server → SSIS → Power BI**

![Synthèse direction](images/page1_synthese.png)

## Objectif

Montrer une chaîne décisionnelle complète : ingestion de sources hétérogènes, zone de staging, entrepôt de données en étoile, contrôles qualité automatisés et tableau de bord orienté décision.

## Architecture

```
 Sources (3 types)               Staging              Entrepôt (DW)           Restitution
┌────────────────────┐        ┌──────────┐        ┌────────────────┐       ┌───────────┐
│ Base ERP (SQL)     │        │          │        │ 7 dimensions   │       │           │
│ Fichiers CSV       │ ─SSIS─▶│ OlistStg │ ─SSIS─▶│ 3 tables de    │──────▶│ Power BI  │
│ Fichiers Excel     │        │          │        │ faits          │       │ 4 pages   │
└────────────────────┘        └──────────┘        └────────────────┘       └───────────┘
   OlistSource                 OlistStaging            OlistDW
```

## Stack

| Couche | Outil |
|---|---|
| Stockage | SQL Server 2022 (3 bases : source, staging, entrepôt) |
| ETL | SSIS (4 packages orchestrés par un package maître) |
| Restitution | Power BI Desktop, DAX |

## Sources de données

| Type | Contenu |
|---|---|
| Base ERP (OlistSource) | customers, orders, order_items, order_payments, products, sellers |
| Fichiers CSV | avis clients (`order_reviews`), traduction des catégories |
| Fichiers Excel | objectifs de ventes mensuels (**fictifs**, créés pour la démonstration) |

Dataset : *Brazilian E-Commerce Public Dataset by Olist* (Kaggle, licence CC BY-NC-SA 4.0). Les fichiers bruts ne sont pas versionnés dans ce dépôt.

## Modèle en étoile

![Schéma en étoile](images/schema_etoile.png)

**7 dimensions** : `DimDate`, `DimCustomer`, `DimProduct`, `DimSeller`, `DimGeography`, `DimPaymentType`, `DimOrderStatus`.

**3 tables de faits**, chacune avec un grain défini avant sa construction :

| Table | Grain (1 ligne = ...) | Mesures |
|---|---|---|
| `FactSales` | un article de commande | prix, frais de port |
| `FactPayments` | un paiement | montant, échéances |
| `FactReviews` | un avis | note, délai de livraison |

Une table `RefObjectifs` porte les objectifs mensuels pour le suivi objectifs vs réalisé.

## Packages SSIS

| Package | Rôle |
|---|---|
| `01_Source_To_Staging` | vide puis charge le staging depuis la base, les CSV et les Excel/CSV d'objectifs |
| `02_Load_Dimensions` | charge les dimensions (rejouable, sans doublons) |
| `03_Load_Facts` | charge les faits en récupérant les clés de substitution |
| `04_Controls` | exécute les 7 contrôles de réconciliation |
| `00_Master` | orchestre les 4 packages dans le bon ordre |

![Package maître](images/ssis_master.png)

## Contrôles de réconciliation

7 contrôles automatiques entre staging et entrepôt, historisés dans `OlistDW.dbo.ControlLog` : commandes, lignes d'articles, chiffre d'affaires, paiements, avis, clients et clés orphelines.

![Contrôles](images/controles.png)

## Tableau de bord Power BI

| Page | Contenu |
|---|---|
| Synthèse direction | KPI, évolution mensuelle, top catégories, réalisé vs objectif |
| Ventes et catégories | répartition du CA, détail par catégorie, paiements, statuts |
| Géographie | ventes par État et par ville |
| Clients et satisfaction | notes, délais de livraison, fidélité, clients uniques |

![Ventes](images/page2_ventes.png)
![Géographie](images/page3_geographie.png)
![Clients](images/page4_clients.png)

Les mesures DAX sont dans [`sql/08_dax_measures.md`](sql/08_dax_measures.md).

## Trois leçons retenues

1. **Le choix du grain change tous les calculs.** Une commande de 3 articles n'a qu'une seule note de satisfaction : la note est donc dans `FactReviews`, et non dans la table des ventes, sinon elle serait comptée 3 fois.
2. **Contrôler les totaux après chaque chargement.** Les 7 contrôles de réconciliation évitent de découvrir les erreurs dans le dashboard.
3. **Un nombre de clients uniques ne s'additionne pas d'une année à l'autre.** Dans ce modèle, 669 clients ont acheté à la fois en 2017 et en 2018 : la somme des clients annuels dépasse le total de clients distincts. La mesure `Nb Clients` utilise `DISTINCTCOUNT`, et la page *Clients et satisfaction* le démontre.

## Points d'attention

- **Années partielles** : 2016 ne contient que quelques mois et 2018 s'arrête en cours d'année. `Evolution %` est masquée quand la base de comparaison est trop faible.
- **Objectifs fictifs** : le fichier d'objectifs est inventé pour illustrer le suivi objectifs vs réalisé.
- **Géolocalisation** : la table `olist_geolocation_dataset` (environ 1 million de lignes, nombreux doublons) n'est pas chargée. La dimension géographie est construite à partir des villes et États des clients et des vendeurs.
- **Excel** : le pilote ACE 64 bits n'était pas compatible avec Office 32 bits sur ma machine. Les fichiers Excel sont donc fournis aussi au format CSV pour le chargement SSIS.
- **Catégorie `unknown`** : quelques produits n'ont pas de catégorie dans les données d'origine.

## Reproduire le projet

1. Installer SQL Server (Developer), SSMS, Visual Studio avec l'extension *SQL Server Integration Services Projects*, et Power BI Desktop.
2. Télécharger le dataset Olist sur Kaggle et copier les CSV dans un dossier lisible par SQL Server (par exemple `C:\Temp\csv`).
3. Exécuter dans l'ordre `sql/01_create_databases.sql`, `02_source_load.sql`, `03_staging_tables.sql`, `04_dw_tables.sql`.
4. Ouvrir la solution SSIS (`ssis/`), adapter les connexions (`Source`, `Staging`, `DW`) et les chemins des fichiers, puis exécuter `00_Master.dtsx`.
5. Ouvrir `powerbi/Olist_BI.pbix`, mettre à jour la source (serveur et base `OlistDW`) puis actualiser.

Les scripts `05` à `07` contiennent le code SQL exécuté par les packages SSIS 02, 03 et 04.

## Structure du dépôt

```
├── README.md
├── sql/        scripts de création, chargements, contrôles, mesures DAX
├── ssis/       projet Visual Studio (packages .dtsx)
├── powerbi/    rapport .pbix
└── images/     captures d'écran
```

## Auteur

wahabi kenza
