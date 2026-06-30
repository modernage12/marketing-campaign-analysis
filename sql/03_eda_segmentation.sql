-- EDA parte 2

-- La spesa media varia per fascia d'età?
-- Uso di CASE-WHEN-THEN per raggruppamento in fasce di età
SELECT 
CASE 
	WHEN age <= 50 THEN 'Adulti'
    WHEN age <= 70 THEN 'Adulti senior'
    WHEN age > 70 THEN 'Anziani'
END AS fascia_età, AVG(total_spent) spesa_media
FROM marketing_campaign
GROUP BY fascia_età
ORDER BY spesa_media DESC;

-- Gli anziani(età > 70), sono quelli che spendono maggiormente, ultimi invece gli adulti (30-50).
-- Cliente medio (57 anni) rientra nella fascia Adulti senior.
-- La spesa maggiore degli anziani potrebbe essere dovuta al fatto che non hanno più figli a carico
-- permettendogli di spendere di più.

-- La spesa media varia per fascia di reddito?
SELECT
CASE 
	WHEN Income <= 40000 THEN 'Bassa'
    WHEN Income <= 65000 THEN 'Media'
    WHEN Income > 65000 THEN 'Alta'
END AS fascia_di_reddito, ROUND(AVG(total_spent), 1) spesa_media
FROM marketing_campaign
GROUP BY fascia_di_reddito
ORDER BY 2 DESC;

-- 

-- I clienti con figli hanno comportamenti d'acquisto diversi?
SELECT
CASE 
	WHEN have_children = 0 THEN 'No Children'
    WHEN have_children > 0 THEN 'With Children'
END AS with_children,
AVG(total_spent) avg_spent
FROM marketing_campaign
GROUP BY have_children
ORDER BY 2 DESC;

-- Come previsto anche dall'analisi precedente, i consumatori senza figli spendono di più di quelli con
-- quasi 3x di più. Da un punto di vista di marketing, può essere interessante valutare strategie con focus su questo target
-- per massimizzare il ROI.

-- Quale canale d'acquisto prevale per segmento di istruzione?
SELECT *
FROM marketing_campaign;

-- NumWebPurchases NumCatalogPurchases NumStorePurchases
SELECT Education, AVG(NumWebPurchases) web, AVG(NumCatalogPurchases) catalog, AVG(NumStorePurchases) store
FROM marketing_campaign
GROUP BY Education
ORDER BY 1 ASC;

-- Lo store è il canale che sempre per la maggiore per ogni segmento di istruzione, seguito dal sito web
-- Il catalog invece non riesce mai, in nessun segmento, a superare nè il sito, nè lo store
-- Da un punto di vista di marketing, il canale catalog è da rivalutare o comunque non prediligere
-- Lo store invece potrebbe essere oggetto di focus delle campagne di marketing.
-- I PhD invece spendono generalmente di più su tutti gli store rispetto a tutti gli altri.

-- La spesa per categoria di prodotto varia per stato civile?
-- MntWines MntFruits MntMeatProducts MntFishProducts MntSweetProducts MntGoldProds
SELECT Marital_status,
AVG(MntWines) wines,
AVG(MntFruits) fruit,
AVG(MntMeatProducts) meat,
AVG(MntFishProducts) fish,
AVG(MntSweetProducts) sweet,
AVG(MntGoldProds) gold
FROM marketing_campaign
GROUP BY Marital_status
ORDER BY 1;

-- La categoria vino è quella che va per la maggiore, notando che su Single e Widow ha la stessa spesa media di
-- married e together, quindi persone single spendono quanto una coppia in vino.
-- Widow sono quelli che consumano più vino, probabilmente anziani, che visti prima sono nella fascia alta di spesa e non hanno figli a carico
-- Quindi anziani probabile target premium e ad alto ROI.

-- IN breve: cliente ideale è anziano, vedovo, income alto, istruzione alta, senza figli a carico, che compra principalmente in store.
