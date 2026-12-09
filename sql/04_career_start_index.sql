DROP VIEW IF EXISTS vw_career_start_index;
CREATE VIEW vw_career_start_index AS 
WITH widelki_roczne AS (
SELECT m.kod_teryt,
	m.miasto,
	m.wojewodztwo,
	w.rok,
	w.wynagrodzenie_brutto,
	b.stopa_bezrobocia,
	c.mediana_ceny_m2,
	MIN(w.wynagrodzenie_brutto) OVER (PARTITION BY w.rok) AS min_pensja,
	MAX(w.wynagrodzenie_brutto) OVER (PARTITION BY w.rok) AS max_pensja,
	MIN(b.stopa_bezrobocia) OVER (PARTITION BY w.rok) AS min_bezrobocie,
	MAX(b.stopa_bezrobocia) OVER (PARTITION BY w.rok) AS max_bezrobocie,
	MIN(c.mediana_ceny_m2) OVER (PARTITION BY w.rok) AS min_cena,
	MAX(c.mediana_ceny_m2) OVER (PARTITION BY w.rok) AS max_cena
FROM miasta AS m
INNER JOIN wynagrodzenia AS w ON m.kod_teryt = w.kod_teryt
INNER JOIN bezrobocie AS b ON b.kod_teryt = w.kod_teryt AND b.rok = w.rok
INNER JOIN ceny_mieszkan AS c ON c.kod_teryt = w.kod_teryt AND c.rok = w.rok),
	
	punkty_skladowe AS (
SELECT kod_teryt,
	miasto,
	wojewodztwo,
	rok,
	wynagrodzenie_brutto,
	stopa_bezrobocia,
	mediana_ceny_m2,
	(wynagrodzenie_brutto - min_pensja) / (max_pensja - min_pensja) * 100.0 AS pkt_pensja,
	(max_bezrobocie - stopa_bezrobocia) / (max_bezrobocie - min_bezrobocie) * 100.0 AS pkt_bezrobocie,
	(max_cena - mediana_ceny_m2) / (max_cena - min_cena) * 100.0 AS pkt_cena
FROM widelki_roczne),

	wynik_indeksu AS (
SELECT kod_teryt,
	miasto,
	wojewodztwo,
	rok,
	wynagrodzenie_brutto,
	stopa_bezrobocia,
	mediana_ceny_m2,
	ROUND(((wynagrodzenie_brutto * 12.0) / mediana_ceny_m2), 2) AS m2_za_roczna_pensje,
	ROUND(pkt_pensja, 2) AS pkt_pensja,
	ROUND(pkt_bezrobocie, 2) AS pkt_bezrobocie,
	ROUND(pkt_cena, 2) AS pkt_cena,
	ROUND((0.4 * pkt_pensja + 0.35 * pkt_cena + 0.25 * pkt_bezrobocie), 2) AS indeks_startu
FROM punkty_skladowe)

SELECT *,
	RANK () OVER (PARTITION BY rok ORDER BY indeks_startu DESC) AS pozycja_w_rankingu,
	CASE 
		WHEN indeks_startu >= 60 THEN 'Lider startu'
		WHEN indeks_startu >= 45 THEN 'Solidny wybór'
		ELSE 'Wymagający rynek'
	END AS kategoria_miasta 
FROM wynik_indeksu;

	
	
