-- EDA Marketing Campaign

SELECT *
FROM marketing_campaign;

-- a. Dimensioni e struttura tabella
-- Quante righe ha la tabella?
SELECT COUNT(*)
FROM marketing_campaign;

-- Come sono strutturate la tabella e le sue colonne?
DESCRIBE marketing_campaign;

-- Quante colonne ha la tabella?
SELECT COUNT(*) col_n
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'marketing_campaign';

-- b. Statistiche descrittive
-- Quali sono il massimo, il minimo e la media della colonna presa in esame?
SELECT MAX(Income), MIN(Income), AVG(Income)
FROM marketing_campaign;
-- Stipendi molto divergenti tra MAX e MIN

-- Quale è la mediana?
-- Due CTE: una per contare da income più basso a più alto con ROW_NUMBER(ORDER BY)
-- e onteggio righe totali con window function per evitare GROUP BY
-- una per prendere i valori nelle posizioni della mediana tramite WHERE e FLOOR
WITH cte_mediana AS (
	SELECT Income, ROW_NUMBER() OVER(ORDER BY Income) row_n, COUNT(Income) OVER() count_n
    FROM marketing_campaign
),
cte_range AS(
	SELECT Income range_mediana
	FROM cte_mediana
	WHERE row_n IN (FLOOR(count_n/2), FLOOR((count_n/2) + 1))
)
SELECT MAX(Income) max_income, MIN(Income) min_income, AVG(Income) avg_income, AVG(range_mediana) mediana
FROM marketing_campaign, cte_range; # Cross-join

/* ------------------------------ */

-- Statistiche age
WITH cte_mediana AS (
	SELECT age, ROW_NUMBER() OVER(ORDER BY age) row_n, COUNT(age) OVER() count_n
    FROM marketing_campaign
),
cte_range AS(
	SELECT age range_mediana
	FROM cte_mediana
	WHERE row_n IN (FLOOR(count_n/2), FLOOR((count_n/2) + 1))
)
SELECT MAX(age) max_age, MIN(age) min_age, AVG(age) avg_age, AVG(range_mediana) mediana
FROM marketing_campaign, cte_range;

/* ------------------------------ */

-- Statistiche total_spent
WITH cte_mediana AS (
	SELECT total_spent, ROW_NUMBER() OVER(ORDER BY total_spent) row_n, COUNT(total_spent) OVER() count_n
    FROM marketing_campaign
),
cte_range AS(
	SELECT total_spent range_mediana
	FROM cte_mediana
	WHERE row_n IN (FLOOR(count_n/2), FLOOR((count_n/2) + 1))
)
SELECT MAX(total_spent) max_total_spent,
MIN(total_spent) min_total_spent,
AVG(total_spent) avg_total_spent,
AVG(range_mediana) mediana
FROM marketing_campaign, cte_range;

/* ------------------------------ */

-- Statistiche recency
WITH cte_mediana AS (
	SELECT recency, ROW_NUMBER() OVER(ORDER BY recency) row_n, COUNT(recency) OVER() count_n
    FROM marketing_campaign
),
cte_range AS(
	SELECT recency range_mediana
	FROM cte_mediana
	WHERE row_n IN (FLOOR(count_n/2), FLOOR((count_n/2) + 1))
)
SELECT MAX(recency) max_recency,
MIN(recency) min_recency,
AVG(recency) avg_recency,
AVG(range_mediana) mediana
FROM marketing_campaign, cte_range;

-- c. Distribuzione per categoria
-- Distribuzione in valore assoluto
SELECT Education, COUNT(*) total_customers
FROM marketing_campaign
GROUP BY Education
ORDER BY 2 DESC;

-- Distribuzione in percentuale
SELECT Education, (COUNT(*)/(SELECT COUNT(*) FROM marketing_campaign) * 100) total_percentage
FROM marketing_campaign
GROUP BY Education
ORDER BY 2 DESC;

-- Insieme
SELECT Education, COUNT(*) total_customers, (COUNT(*)/(SELECT COUNT(*) FROM marketing_campaign) * 100) total_percentage
FROM marketing_campaign
GROUP BY Education
ORDER BY 2 DESC;

-- Comportamenti di acquisto
SELECT AVG(NumDealsPurchases),
AVG(NumWebPurchases),
AVG(NumCatalogPurchases),
AVG(NumStorePurchases),
AVG(NumWebVisitsMonth)
FROM marketing_campaign;

