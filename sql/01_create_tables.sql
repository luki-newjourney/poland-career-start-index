-- włączenie kluczy obcych
PRAGMA foreign_keys = ON;

-- tabela wymiarów: 16 miast wojewódzkich Polski
CREATE TABLE miasta (
	kod_teryt TEXT PRIMARY KEY,
	miasto TEXT NOT NULL,
	wojewodztwo TEXT NOT NULL
);

-- tabela faktów: wynagrodzenia ludzi w Polsce w latach 2020-2025 w zalżności od miasta wojewódzkiego 
CREATE TABLE wynagrodzenia (
	kod_teryt TEXT NOT NULL,
	rok INTEGER NOT NULL,
	wynagrodzenie_brutto REAL NOT NULL,
	PRIMARY KEY (kod_teryt, rok),
	FOREIGN KEY (kod_teryt) REFERENCES miasta(kod_teryt)
);

-- tabela faktów: stopa bezrobocia w Polsce w latach 2020-2025 w zależności od województwa 
CREATE TABLE bezrobocie (
	kod_teryt TEXT NOT NULL,
	rok INTEGER NOT NULL,
	stopa_bezrobocia REAL NOT NULL,
	PRIMARY KEY (kod_teryt, rok),
	FOREIGN KEY (kod_teryt) REFERENCES miasta(kod_teryt)
);

-- tabela faktów: mediana cen mieszkań w Polsce w latach 2020-2025 w zalżności od województwa
CREATE TABLE ceny_mieszkan (
	kod_teryt TEXT NOT NULL, 
	rok INTEGER NOT NULL,
	mediana_ceny_m2 REAL NOT NULL,
	PRIMARY KEY (kod_teryt, rok),
	FOREIGN KEY (kod_teryt) REFERENCES miasta(kod_teryt)
);


	