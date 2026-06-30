SELECT *
FROM marketing_campaign;

-- Modifico nome colonna ID
ALTER TABLE marketing_campaign
RENAME COLUMN ï»¿ID TO `ID`;

-- Controllo duplicati, uso ID per identificarli
-- Test query
SELECT `ID`, ROW_NUMBER() OVER(PARTITION BY `ID`)
FROM marketing_campaign;

-- Creo CTE per poter filtrare e manipolare
WITH Duplicates AS (
	SELECT `ID`, ROW_NUMBER() OVER(PARTITION BY `ID`) row_n
	FROM marketing_campaign
)
SELECT *
FROM Duplicates
WHERE row_n > 1;

-- Nessun duplicato (nessun valore row_n > 1)
-- ERRORE: MI SONO DIMENTICATO DI FARE UNA COPIA DEL DATASET, E' LA PRIMA COSA CHE VA FATTA SEMPRE

-- Fase 2: formattazione e standardizzazione dati

-- Converto Year_Birth in età
-- Check query
SELECT DISTINCT Year_Birth, (2026 - Year_Birth) age
FROM marketing_campaign
ORDER BY age;

-- Outliers: 1900, 1899 e 1893, li elimino prima
-- Check query
SELECT DISTINCT Year_Birth
FROM marketing_campaign
WHERE Year_Birth < 1901;

-- Elimino
DELETE FROM marketing_campaign
WHERE Year_Birth < 1901;

-- Aggiungo colonna age
ALTER TABLE marketing_campaign
ADD COLUMN ( age INT );

-- Riempio la colonna age
UPDATE marketing_campaign
SET age = (2026 - Year_Birth);

-- Check query
SELECT DISTINCT age
FROM marketing_campaign
ORDER BY age ASC;

SELECT *
FROM marketing_campaign;

-- Check formattazione Education
SELECT DISTINCT Education
FROM marketing_campaign;

-- Usciti fuori 2n Cycle e un NULL (lo lascio)
-- Sistemo 2n Cycle
-- Check query
SELECT Education
FROM marketing_campaign
WHERE Education = '2n Cycle';

-- Sistemo
UPDATE marketing_campaign
SET Education = '2nd Cycle'
WHERE Education = '2n Cycle';

-- Check formattazione Marital_Status
SELECT DISTINCT Marital_Status
FROM marketing_campaign;

-- Ci sono valori assurdi come Alone, YOLO e Absurd, li elimino
-- Check query
SELECT Marital_Status
FROM marketing_campaign
WHERE Marital_Status = 'Alone' OR Marital_Status = 'Absurd' OR Marital_Status = 'YOLO';

-- Elimino
DELETE
FROM marketing_campaign
WHERE Marital_Status = 'Alone' OR Marital_Status = 'Absurd' OR Marital_Status = 'YOLO';

SELECT *
FROM marketing_campaign;

-- Check colonna Income
SELECT DISTINCT Income
FROM marketing_campaign
ORDER BY Income ASC;
-- Alcuni Null, anche in altre colonne, le vedrò nella fase 3

-- Check kidhome e teenhome, potrei sommarli in un'unica colonna "totale_children" e "have_children" boolean
SELECT DISTINCT Kidhome
FROM marketing_campaign;

SELECT DISTINCT Teenhome
FROM marketing_campaign;

-- Anche qui null da controllare

-- Creo colonne total_children e have_children
ALTER TABLE marketing_campaign
ADD COLUMN (
	total_children INT,
    have_children BOOL
);

-- Le riempio
UPDATE marketing_campaign
SET total_children = (Kidhome + Teenhome),
	have_children = (Kidhome > 0) OR (Teenhome > 0); # 0 se non hanno figli, 1 se hanno figli
    
SELECT DISTINCT total_children, have_children
FROM marketing_campaign;

SELECT *
FROM marketing_campaign;

-- Dt_customer è da quanto è cliente, sarebbe utile trarne gli anni da quanto è cliente
-- Creo colonna apposita e poi la riempio
ALTER TABLE marketing_campaign
ADD COLUMN years_as_customer INT;

SELECT DISTINCT(YEAR(Dt_Customer)), years_as_customer
FROM marketing_campaign;

-- La riempio
UPDATE marketing_campaign
SET years_as_customer = 2026 - YEAR(Dt_Customer);

SELECT DISTINCT(YEAR(Dt_Customer)), years_as_customer
FROM marketing_campaign
ORDER BY years_as_customer ASC;

SELECT *
FROM marketing_campaign;

-- Potrei aggiungere una colonna total_spent per il totale dei prodotti acquistati per cliente
ALTER TABLE marketing_campaign
ADD COLUMN total_spent INT;

-- Riempio la colonna
-- Check query
SELECT total_spent
FROM marketing_campaign;

-- Check formula
SELECT `ID`, (MntWines + MntFruits + MntMeatProducts + MntFishProducts + MntSweetProducts + MntGoldProds) AS total
FROM marketing_campaign;

UPDATE marketing_campaign
SET total_spent = (MntWines + MntFruits + MntMeatProducts + MntFishProducts + MntSweetProducts + MntGoldProds);

-- Re-check
SELECT total_spent
FROM marketing_campaign
ORDER BY total_spent ASC;

SELECT *
FROM marketing_campaign;

-- Check delle restanti colonne
SELECT DISTINCT NumDealsPurchases
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT NumWebPurchases
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT NumCatalogPurchases
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT NumStorePurchases
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT NumWebVisitsMonth
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT AcceptedCmp1
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT AcceptedCmp2
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT AcceptedCmp3
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT AcceptedCmp4
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT AcceptedCmp5
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT Complain
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT Response
FROM marketing_campaign
ORDER BY 1 ASC;

-- Fase 2 (Formattazione e standardizzazione) conclusa.
-- Fase 3: gestione Blank e NULL values

-- Check chiave: ID Blank o NULL vanno eliminati
SELECT `ID`
FROM marketing_campaign
WHERE (`ID` = '' AND `ID` != 0) OR `ID` IS NULL;

-- Escono due NULL un 0, controllo lo 0
-- Postumo: riscritto WHERE per non far uscire ID 0
SELECT *
FROM marketing_campaign
WHERE `ID` = 0;

-- Riga valida, ID valido
-- Rimuovo ID NULL
DELETE
FROM marketing_campaign
WHERE (`ID` = '' AND `ID` != 0) OR `ID` IS NULL;

-- Check query
SELECT *
FROM marketing_campaign;

-- Check blank o NULL nelle altre colonne
SELECT DISTINCT(Year_Birth)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(Education)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(Marital_status)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(Income)
FROM marketing_campaign
ORDER BY 1 DESC;

-- Valore Income outlier di 666666, controllo prima il consumatore
SELECT *
FROM marketing_campaign
WHERE Income = '666666';

-- Acquisti bassi, non credo sia affidabile, elimino
DELETE
FROM marketing_campaign
WHERE Income = '666666';


SELECT DISTINCT(Kidhome)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(Teenhome)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(Dt_Customer)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(Recency)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(MntWines)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(MntFruits)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(MntMeatProducts)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(MntFishProducts)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(MntSweetProducts)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(MntGoldProds)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(NumDealsPurchases)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(NumWebPurchases)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(NumCatalogPurchases)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(NumStorePurchases)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(NumWebVisitsMonth)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(AcceptedCmp1)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(AcceptedCmp2)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(AcceptedCmp3)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(AcceptedCmp4)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(AcceptedCmp5)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(Complain)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(Response)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(age)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(total_children)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(have_children)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(years_as_customer)
FROM marketing_campaign
ORDER BY 1 ASC;

SELECT DISTINCT(total_spent)
FROM marketing_campaign
ORDER BY 1 ASC;

-- Fase 3 conclusa, eliminati solo due righe con ID NULL
-- Fase 4: eliminazione colonne inutili
SELECT *
FROM marketing_campaign;

-- Elimino Z_CostContact e Z_Revenue, sono valori costanti e non ne vedo l'utilità
ALTER TABLE marketing_campaign
DROP COLUMN Z_CostContact,
DROP COLUMN Z_Revenue;

-- Data cleaning concluso

SELECT COUNT(*)
FROM marketing_campaign;

-- Consiglio per le prossime volte: su dataset grandi, ricorda che l'output è limitato a 1000 righe
-- quindi ricordalo e valuta gli ORDER BY e controlli dei valori delle colonne in base a ciò

-- IMPORTANTE: Dimenticato anche la fase di controllo dei tipi delle colonne (INT, FLOAT, TEXT etc.)
-- Risolvo ora
-- Dt_Customer da TEXT a DATE
ALTER TABLE marketing_campaign
MODIFY COLUMN Dt_Customer DATE;

-- Colonne AcceptedCmp da INT a TINYINT(1) che sarebbe BOOL
ALTER TABLE marketing_campaign
MODIFY COLUMN AcceptedCmp1 TINYINT(1);

ALTER TABLE marketing_campaign
MODIFY COLUMN AcceptedCmp2 TINYINT(1);

ALTER TABLE marketing_campaign
MODIFY COLUMN AcceptedCmp3 TINYINT(1);

ALTER TABLE marketing_campaign
MODIFY COLUMN AcceptedCmp4 TINYINT(1);

ALTER TABLE marketing_campaign
MODIFY COLUMN AcceptedCmp5 TINYINT(1);

-- Stessa cosa a Complain, Response
ALTER TABLE marketing_campaign
MODIFY COLUMN Complain TINYINT(1);

ALTER TABLE marketing_campaign
MODIFY COLUMN Response TINYINT(1);

-- Income a decimale per evitare troncamenti
ALTER TABLE marketing_campaign
MODIFY COLUMN Income FLOAT;

-- Ultimo accorgimento: creo una colonna total_offers_accepted per facilitare analisi dopo
ALTER TABLE marketing_campaign
ADD COLUMN total_offers_accepted INT;

UPDATE marketing_campaign
SET total_offers_accepted = (AcceptedCmp1 + AcceptedCmp2 + AcceptedCmp3 + AcceptedCmp4 + AcceptedCmp5);

SELECT DISTINCT(total_offers_accepted)
FROM marketing_campaign
ORDER BY 1 ASC;