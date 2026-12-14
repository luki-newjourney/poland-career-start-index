> 🇬🇧 **[English version available here](README.md)**

# Indeks Startu Zawodowego w Polsce (2020–2025)

Kompleksowy projekt analityczny (**SQLite + Power BI**), oceniający najlepsze polskie miasta wojewódzkie na start kariery zawodowej. Projekt łączy oficjalne dane makroekonomiczne i mieszkaniowe (GUS) w autorski **indeks syntetyczny w skali 0–100**, porównujący 16 miast wojewódzkich na przestrzeni 6 lat (2020–2025).

---

## Cel biznesowy

Młodzi profesjonaliści i absolwenci studiów wybierający miasto na start kariery rzadko kierują się wyłącznie wysokością zarobków. Wysokie płace w największych metropoliach są często niwelowane przez wysokie koszty mieszkań, podczas gdy tańsze miasta miewają słabszy rynek pracy.

Projekt odpowiada na praktyczne pytanie: **Które polskie miasta wojewódzkie oferują najlepszy balans między wynagrodzeniami, dostępnością mieszkań i stabilnością rynku pracy — oraz jak ten układ zmienił się w latach 2020–2025?**

---

## Podgląd dashboardu

### Strona 1: Ranking miast i przegląd (2025)
![Ranking i przegląd](images/dashboard_page1_ranking.png)

### Strona 2: Trendy 5-letnie i dostępność mieszkań (2020–2025)
![Trendy 2020-2025](images/dashboard_page2_trends.png)

---

## Kluczowe wnioski biznesowe

1. **Katowice grają w osobnej lidze:** Choć ścisła czołówka pozostawała wyjątkowo stabilna przez cały badany okres (Katowice, Warszawa i Poznań), **Katowice (`79,42 pkt` w 2025 r.)** utrzymywały rok do roku przewagę **10–20 punktów** nad drugim miejscem (`+15,0 pkt` nad Warszawą z wynikiem `64,42` w 2025 r.). To jedyne miasto łączące wysokie zarobki, niskie bezrobocie i relatywnie przystępne ceny mieszkań.
2. **Bydgoszcz to największa wschodząca gwiazda:** Mimo utrzymania się w kategorii *Solidny wybór*, **Bydgoszcz** zanotowała największy 5-letni awans w kraju (**`+11,15 pkt`**, z `44,95` do `56,10`), napędzany systematycznym wzrostem wynagrodzeń przy zachowaniu atrakcyjnych cen za m².
3. **Wrocław z największym spadkiem:** **Wrocław** stracił najwięcej punktów w całym 5-letnim oknie (**`-6,92 pkt`**, z `58,36` do `51,44`), głównie z powodu szybkiego wzrostu cen mieszkań, który wyprzedził lokalną dynamikę płac na tle pozostałych miast.
4. **Dołek siły nabywczej w 2022 r. i późniejsze odbicie:** We wszystkich 16 miastach średnia siła nabywcza osiągnęła minimum w **2022 roku (`11,16 m²` za roczną pensję brutto)**, po czym odbiła do **`11,59 m²` w 2025 roku**. W całym okresie 2020–2025 średnie wynagrodzenia brutto rosły procentowo minimalnie szybciej (`+71,0%`, `+4 118 zł`) niż mediana cen mieszkań (`+67,8%`, `+4 240 zł/m²`). Ze względu na użycie kwot brutto (bez podatków i składek) oraz pominięcie kosztów kredytu hipotecznego realna bariera zakupu pierwszego mieszkania nadal pozostaje jednak wysoka.
5. **Wyraźny podział regionalny:** Dolna kategoria (*Wymagający rynek*, `< 45 pkt`) koncentruje się w miastach wschodniej Polski (**Białystok `29,58`**, **Lublin `36,06`**, **Rzeszów `43,43`**) oraz w **Kielcach (`32,81`)** i **Łodzi (`38,97`)**, gdzie niższe ceny mieszkań nie rekompensują niższych płac i wyższego bezrobocia.

---

## Metodologia

* **Zakres:** 16 polskich miast wojewódzkich, dane roczne za lata **2020–2025** (`96` obserwacji miasto-rok).
* **Normalizacja (Min–Max, skala 0–100):** Liczona oddzielnie dla każdego roku przy użyciu funkcji okna SQL (`OVER (PARTITION BY rok)`), dzięki czemu miasta są porównywane względem siebie w tym samym roku, bez zniekształcenia przez inflację:
  * **Stymulanta** *(im więcej, tym lepiej)* — Średnie wynagrodzenie brutto: $\frac{x - \min}{\max - \min} \times 100$
  * **Destymulanty** *(im mniej, tym lepiej)* — Mediana ceny za m² i stopa bezrobocia: $\frac{\max - x}{\max - \min} \times 100$
* **Wagi indeksu syntetycznego:**
  * **40%** Wynagrodzenie brutto (`wynagrodzenie_brutto`)
  * **35%** Koszt mieszkania (`mediana_ceny_m2`)
  * **25%** Stopa bezrobocia (`stopa_bezrobocia`)
* **Kategorie miast:**
  * **Lider startu:** `≥ 60 pkt`
  * **Solidny wybór:** `45 – 59,99 pkt`
  * **Wymagający rynek:** `< 45 pkt`

---

## Stos technologiczny i architektura

* **SQLite (DB Browser for SQLite):** Projekt relacyjnego schematu bazy (`miasta`, `wynagrodzenia`, `bezrobocie`, `ceny_mieszkan`), analiza eksploracyjna (zmiany cen r/r z funkcją `LAG()`), wieloetapowy potok CTE, normalizacja Min–Max, ranking (`RANK()`), kategoryzacja (`CASE WHEN`) oraz widok analityczny (`vw_career_start_index`).
* **Power BI Desktop:** Konfiguracja typów danych w Power Query (zachowanie wiodących zer w kodach TERYT, konwersja ustawień regionalnych `.` na `,`), miary DAX (`AVERAGE`, `CALCULATE`, `COUNTROWS`, 5-letnia zmiana indeksu) oraz dwustronicowy interaktywny dashboard.

### Struktura repozytorium
```text
poland-career-start-index/
├── data_clean/
│   └── career_start_index.csv          # Wyeksportowany widok analityczny dla Power BI
├── images/
│   ├── dashboard_page1_ranking.png     # Zrzut ekranu Strony 1
│   └── dashboard_page2_trends.png      # Zrzut ekranu Strony 2
├── powerbi/
│   └── poland_career_start_index.pbix  # Interaktywny raport Power BI
├── sql/
│   ├── 01_create_tables.sql                   # Struktura tabel i schemat bazy
│   ├── 02_data_quality_checks.sql              # Zapytania walidujące jakość danych
│   ├── 03_exploratory_analysis.sql     # Siła nabywcza i zmiany cen r/r (LAG)
│   └── 04_career_start_index.sql       # Normalizacja Min-Max, CTE i widok analityczny
├── README.md                           # Dokumentacja projektu (EN)
└── README_PL.md                        # Dokumentacja projektu (PL)

---

## Ograniczenia i dalszy rozwój (v2.0)

Dla zachowania pełnej transparentności analitycznej obecny model ma kilka znanych ograniczeń, które wyznaczają kierunek rozwoju wersji 2.0:

* **Średnia zamiast mediany wynagrodzeń:** Oficjalne dane dla miast bazują na średniej arytmetycznej, którą mogą zawyżać obserwacje odstające (np. wysokie płace w IT czy finansach w Warszawie i Krakowie). Włączenie **mediany wynagrodzeń** lepiej oddałoby typowe zarobki na starcie kariery.
* **Wynagrodzenia brutto zamiast netto:** Obliczenia opierają się na stawkach brutto bez uwzględnienia progów podatkowych i składek, co utrudnia precyzyjną ocenę realnego dochodu do dyspozycji („na rękę”).
* **Zakup vs wynajem i koszt kredytu:** Zdecydowana większość absolwentów na początku kariery wynajmuje mieszkanie, a przy późniejszym zakupie korzysta z kredytu hipotecznego. Dodanie **mediany cen najmu** oraz **średniego oprocentowania kredytów hipotecznych** jeszcze mocniej przybliżyłoby indeks do realiów rynkowych.
* **Dodatkowe czynniki jakości życia:** Kolejne wersje mogłyby uwzględnić jakość komunikacji miejskiej, jakość powietrza czy liczbę ofert pracy na mieszkańca.
