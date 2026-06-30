-- EDA Pt.3

-- Analisi Campagne

-- Chi risponde alle campagne?
SELECT AVG(total_spent), AVG(income), AVG(age), have_children
FROM marketing_campaign
WHERE response = 1 # chi risponde alla campagna
GROUP BY have_children;

WITH cte_response_yes AS (
	SELECT ROUND(AVG(total_spent), 1) total_spent_yes,
    ROUND(AVG(income), 1) income_yes,
    ROUND(AVG(age), 1) age_yes,
    CASE 
		WHEN have_children = 1 THEN 'Yes'
        WHEN have_children = 0 THEN 'No'
	END AS have_children
    FROM marketing_campaign
	WHERE response = 1 # chi risponde alla campagna
    GROUP BY have_children
),
cte_response_no AS (
	SELECT ROUND(AVG(total_spent), 1) total_spent_no,
    ROUND(AVG(income), 1) income_no,
    ROUND(AVG(age), 1) age_no,
    CASE 
		WHEN have_children = 1 THEN 'Yes'
        WHEN have_children = 0 THEN 'No'
	END AS have_children
	FROM marketing_campaign
	WHERE response = 0 # chi risponde alla campagna
    GROUP BY have_children
)
SELECT cte_response_yes.have_children,
total_spent_yes,
total_spent_no,
income_yes,
income_no,
age_yes,
age_no
FROM cte_response_yes
JOIN cte_response_no # Self join*
	ON cte_response_no.have_children = cte_response_yes.have_children;

# *Con cross-join genera quattro righe, dato che partiamo da due gruppi (yes e no).
# era quindi necessario il join

-- Esce fuori che chi ha figli, spende di meno in generale probabilmente per pensare al sostentamento dei figli
-- 1/3 di chi non ne ha, oltre che maggior stipendio.
-- In chi ha figli, abbiamo comunque differenza di spesa tra chi risponde e chi no, probabilmente dovuto
-- a fidelizzazione del cliente: preferisce comunque spendere di più nonostante i figli a carico
-- Infine l'età dimostra di non essere una discriminante, dato che risulta essere in entrambi i casi
-- molto simile e la stessa età media del cliente nel dataset.

-- Tasso di risposta per segmento demografico
-- Education
SELECT Education, 
COUNT(*) total_clients,
SUM(Response) total_response, # dato che è tra 0 e 1, usando SUM riesco ad contare direttamente chi ha risposto
ROUND((SUM(Response) / COUNT(*)) * 100) perc_response
FROM marketing_campaign
GROUP BY Education
ORDER BY 4 DESC;

-- PhD sono quelli che rispondo maggiormente alle campagne, probabilmente per income maggiore. 
-- Tuttavia i graduate sono quelli con il numero di persone maggiore con risposta rispetto a tutti gli altri
-- Quindi potremmo prendere loro come target oltre che a PhD.

-- Marital_status
SELECT Marital_status,
COUNT(*) total_clients, 
SUM(Response) total_response,
ROUND((SUM(Response) / COUNT(*)) * 100) perc_response
FROM marketing_campaign
GROUP BY Marital_status
ORDER BY 4 DESC;

-- Widow e Single rispondo maggiormente: potrebbe essere dovuto al fatto di non avere figli, meno confronto
-- decisionale rispetto ad una coppia, widow come visto prima è target premium che spende molto.

SELECT 
CASE
	WHEN Income < 40000 THEN 'Low'
    WHEN Income <= 65000 THEN 'Medium'
    WHEN Income > 65000 THEN 'High'
END AS income_range,
COUNT(*) total_clients, 
SUM(Response) total_response,
ROUND((SUM(Response) / COUNT(*)) * 100) perc_response
FROM marketing_campaign
GROUP BY income_range
ORDER BY 4 DESC;

-- High income hanno percentuale maggiore e anche total_response maggiore per ovvie ragioni
-- Paradossalmente Low e Medium income sono molto simili, anzi Low batte Medium

SELECT ROUND(AVG(Income), 1) avg_income,
ROUND(AVG(age), 1) avg_age,
ROUND(AVG(total_spent), 1) avg_spent
FROM marketing_campaign
WHERE AcceptedCmp2 = 1;

SELECT Education, 
COUNT(*) total_clients,
SUM(Response) total_response, # dato che è tra 0 e 1, usando SUM riesco ad contare direttamente chi ha risposto
ROUND((SUM(Response) / COUNT(*)) * 100) perc_response
FROM marketing_campaign
WHERE AcceptedCmp2 = 1
GROUP BY Education
ORDER BY 4 DESC;

SELECT Marital_status, 
COUNT(*) total_clients,
SUM(Response) total_response, # dato che è tra 0 e 1, usando SUM riesco ad contare direttamente chi ha risposto
ROUND((SUM(Response) / COUNT(*)) * 100) perc_response
FROM marketing_campaign
WHERE AcceptedCmp2 = 1
GROUP BY Marital_status
ORDER BY 4 DESC;
