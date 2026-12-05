-- test na liczbę wierszy w każdej tabeli (oczekiwane: 16, 96, 96, 96)
SELECT 'miasta' AS tabela, COUNT(*) AS liczba_wierszy 
FROM miasta 
UNION ALL 
SELECT 'wynagrodzenia', COUNT(*) 
FROM wynagrodzenia
UNION ALL 
SELECT 'bezrobocie', COUNT(*)
FROM bezrobocie
UNION ALL 
SELECT 'ceny_mieszkan', COUNT(*) 
FROM ceny_mieszkan;

-- test na prawidłowe wczytanie się liczb (przy użyciu funkcji MIN, MAX, AVG)

-- zakres wartości dla tabeli wynagrodzenia:
SELECT MIN(wynagrodzenie_brutto) AS min_pensja, 
	ROUND(AVG(wynagrodzenie_brutto), 2) AS sr_pensja,
	MAX(wynagrodzenie_brutto) AS max_pensja
FROM wynagrodzenia;

-- zakres wartości dla tabeli bezrobocie:
SELECT MIN(stopa_bezrobocia) AS min_stopa, 
	ROUND(AVG(stopa_bezrobocia), 2) AS sr_stopa,
	MAX(stopa_bezrobocia) AS max_stopa
FROM bezrobocie;

-- zakres wartości dla tabeli ceny_mieszkan:
SELECT MIN(mediana_ceny_m2) AS min_cena, 
	ROUND(AVG(mediana_ceny_m2), 2) AS sr_cena,
	MAX(mediana_ceny_m2) AS max_cena
FROM ceny_mieszkan;

-- test łączenia 4 tabel (oczekiwane: 4 razy po 96) 
SELECT COUNT(*) AS polaczone_wiersze,
	COUNT(w.wynagrodzenie_brutto) AS wypelnione_pensje,
	COUNT(b.stopa_bezrobocia) AS wypelnione_bezrobocie,
	COUNT(c.mediana_ceny_m2) AS wypelnione_ceny
FROM miasta AS m
INNER JOIN wynagrodzenia AS w ON m.kod_teryt = w.kod_teryt
INNER JOIN bezrobocie AS b ON w.kod_teryt = b.kod_teryt AND w.rok = b.rok
INNER JOIN ceny_mieszkan AS c ON w.kod_teryt = c.kod_teryt AND w.rok = c.rok; 




