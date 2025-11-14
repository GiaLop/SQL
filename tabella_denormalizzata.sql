SELECT 
	-- Indicatori di base: 
		-- id_cliente ed età del cliente.
	DISTINCT cln.id_cliente, 
    ROUND(DATEDIFF(CURRENT_DATE(),cln.data_nascita)/365,0) AS eta,
    
    -- Indicatori sulle transazioni:
		-- 1. Numero di transazioni in uscita su tutti i conti,
		-- 2. Numero di transazioni in entrata su tutti i conti,
		-- 3. Importo totale transato in uscita su tutti i conti,
		-- 4. Importo totale transato in entrata su tutti i conti.
    COUNT(CASE WHEN trs.id_tipo_trans IN (3,4,5,6,7) THEN trs.id_tipo_trans END) AS 'n_trans_negative',
    COUNT(CASE WHEN trs.id_tipo_trans IN (0,1,2) THEN trs.id_tipo_trans END) AS 'n_trans_positive',
	ROUND(SUM(CASE WHEN trs.id_tipo_trans IN (3,4,5,6,7) THEN trs.importo ELSE 0 END),2) AS 'tot_importi_negativi',
    ROUND(SUM(CASE WHEN trs.id_tipo_trans IN (0,1,2) THEN trs.importo ELSE 0 END),2) AS 'tot_importi_positivi', 
    
    -- Indicatori sui conti:
		-- 1. Numero totale di conti posseduti,
		-- 2. Numero di conti posseduti per tipologia 
    COUNT(cnt.id_conto) AS tot_conti_posseduti, 
    COUNT(CASE WHEN cnt.id_tipo_conto = 0 THEN cnt.id_tipo_conto END) AS conto_base, 
    COUNT(CASE WHEN cnt.id_tipo_conto = 1 THEN cnt.id_tipo_conto END) AS conto_business, 
    COUNT(CASE WHEN cnt.id_tipo_conto = 2 THEN cnt.id_tipo_conto END) AS conto_privati, 
    COUNT(CASE WHEN cnt.id_tipo_conto = 3 THEN cnt.id_tipo_conto END) AS conto_famiglie,
    
    -- Indicatori sulle transazioni per tipologia di conto:
		-- 1. Numero di transazioni in uscita per tipologia di conto,
		-- 2. Numero di transazioni in entrata per tipologia di conto,
		-- 3. Importo transato in uscita per tipologia di conto,
		-- 4. Importo transato in entrata per tipologia di conto.
    COUNT(CASE WHEN trs.id_tipo_trans IN (3,4,5,6,7) AND cnt.id_tipo_conto = 0 THEN trs.id_tipo_trans END) AS 'n_trans_neg_conto_base',
    COUNT(CASE WHEN trs.id_tipo_trans IN (3,4,5,6,7) AND cnt.id_tipo_conto = 1 THEN trs.id_tipo_trans END) AS 'n_trans_neg_conto_business',
    COUNT(CASE WHEN trs.id_tipo_trans IN (3,4,5,6,7) AND cnt.id_tipo_conto = 2 THEN trs.id_tipo_trans END) AS 'n_trans_neg_conto_privati',
    COUNT(CASE WHEN trs.id_tipo_trans IN (3,4,5,6,7) AND cnt.id_tipo_conto = 3 THEN trs.id_tipo_trans END) AS 'n_trans_neg_conto_famiglie',
    COUNT(CASE WHEN trs.id_tipo_trans IN (0,1,2) AND cnt.id_tipo_conto = 0 THEN trs.id_tipo_trans END) AS 'n_trans_pos_conto_base',
    COUNT(CASE WHEN trs.id_tipo_trans IN (0,1,2) AND cnt.id_tipo_conto = 1 THEN trs.id_tipo_trans END) AS 'n_trans_pos_conto_business',
    COUNT(CASE WHEN trs.id_tipo_trans IN (0,1,2) AND cnt.id_tipo_conto = 2 THEN trs.id_tipo_trans END) AS 'n_trans_pos_conto_privati',
    COUNT(CASE WHEN trs.id_tipo_trans IN (0,1,2) AND cnt.id_tipo_conto = 3 THEN trs.id_tipo_trans END) AS 'n_trans_pos_conto_famiglie',
    ROUND(SUM(CASE WHEN trs.id_tipo_trans IN (3,4,5,6,7) AND cnt.id_tipo_conto = 0 THEN trs.importo ELSE 0 END),2) AS 'tot_importi_neg_conto_base',
    ROUND(SUM(CASE WHEN trs.id_tipo_trans IN (3,4,5,6,7) AND cnt.id_tipo_conto = 1 THEN trs.importo ELSE 0 END),2) AS 'tot_importi_neg_conto_business',
    ROUND(SUM(CASE WHEN trs.id_tipo_trans IN (3,4,5,6,7) AND cnt.id_tipo_conto = 2 THEN trs.importo ELSE 0 END),2) AS 'tot_importi_neg_conto_privati',
    ROUND(SUM(CASE WHEN trs.id_tipo_trans IN (3,4,5,6,7) AND cnt.id_tipo_conto = 3 THEN trs.importo ELSE 0 END),2) AS 'tot_importi_neg_conto_famiglie',
    ROUND(SUM(CASE WHEN trs.id_tipo_trans IN (0,1,2) AND cnt.id_tipo_conto = 0 THEN trs.importo ELSE 0 END),2) AS 'tot_importi_pos_conto_base',
	ROUND(SUM(CASE WHEN trs.id_tipo_trans IN (0,1,2) AND cnt.id_tipo_conto = 1 THEN trs.importo ELSE 0 END),2) AS 'tot_importi_pos_conto_business',
    ROUND(SUM(CASE WHEN trs.id_tipo_trans IN (0,1,2) AND cnt.id_tipo_conto = 2 THEN trs.importo ELSE 0 END),2) AS 'tot_importi_pos_conto_privati',
	ROUND(SUM(CASE WHEN trs.id_tipo_trans IN (0,1,2) AND cnt.id_tipo_conto = 3 THEN trs.importo ELSE 0 END),2) AS 'tot_importi_pos_conto_famiglie'
-- Scelta come tabella iniziale quella 'cliente',
FROM banca.cliente AS cln
-- effettuati LEFT JOIN con le tabelle 'conto' e 'transazioni' per ottenere le info su tutti i clienti
LEFT JOIN banca.conto AS cnt 
ON cln.id_cliente = cnt.id_cliente
LEFT JOIN banca.transazioni AS trs
ON cnt.id_conto = trs.id_conto 
-- raggruppo le info per id_cliente in modo da ottenere ogni info per ogni cliente 
GROUP BY 1;
