-- 1. Siła nabywcza w 2025 roku 
SELECT m.miasto,
	m.wojewodztwo,
	w.wynagrodzenie_brutto,
	b.stopa_bezrobocia,
	c.mediana_ceny_m2,
	ROUND((w.wynagrodzenie_brutto * 12.0 / c.mediana_ceny_m2), 2) AS m2_za_roczna_pensje
FROM miasta AS m
INNER JOIN wynagrodzenia AS w ON m.kod_teryt = w.kod_teryt
INNER JOIN bezrobocie AS b ON w.kod_teryt = b.kod_teryt AND w.rok = b.rok 
INNER JOIN ceny_mieszkan AS c ON w.kod_teryt = c.kod_teryt AND w.rok = c.rok
WHERE w.rok = 2025
ORDER BY m2_za_roczna_pensje DESC;

-- 2. Dynamika wynagrodzeń rok do roku (YoY) w latach 2020-2025
WITH poprzedni_rok AS (
	SELECT m.miasto,
	w.rok,
	w.wynagrodzenie_brutto,
	LAG(w.wynagrodzenie_brutto) OVER (
			PARTITION BY m.kod_teryt
			ORDER BY w.rok) AS pensja_poprzedni_rok
	FROM miasta AS m 
	INNER JOIN wynagrodzenia AS w ON m.kod_teryt = w.kod_teryt)
SELECT miasto,
	rok,
	wynagrodzenie_brutto,
	pensja_poprzedni_rok,
	ROUND((wynagrodzenie_brutto - pensja_poprzedni_rok) / pensja_poprzedni_rok * 100.0, 2) 
	AS zmiana_pensji_proc
FROM poprzedni_rok
WHERE pensja_poprzedni_rok IS NOT NULL 
ORDER BY miasto, rok;

-- 3. Dynamika cen mieszkań rok do roku (YoY) w latach 2020-2025
WITH poprzedni_rok AS (
	SELECT m.miasto,
	c.rok,
	c.mediana_ceny_m2,
	LAG(c.mediana_ceny_m2) OVER ( 
		PARTITION BY m.kod_teryt
		ORDER BY c.rok) AS mediana_poprzedni_rok
	FROM miasta AS m 
	INNER JOIN ceny_mieszkan AS c ON m.kod_teryt = c.kod_teryt)
SELECT miasto,
	rok,
	mediana_ceny_m2,
	mediana_poprzedni_rok,
	ROUND(((mediana_ceny_m2 - mediana_poprzedni_rok) / mediana_poprzedni_rok) * 100.0, 2) 
	AS zmiana_cen_proc
FROM poprzedni_rok
WHERE mediana_poprzedni_rok IS NOT NULL 
ORDER BY zmiana_cen_proc DESC
LIMIT 10;


	