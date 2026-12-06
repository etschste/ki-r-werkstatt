# R-Beispiele zur Datenanalyse

Die Dateien begleiten die sechs Kapitel des Skripts. Jeder Abschnitt nennt den
zugehörigen Abschnittstitel. Jede Datei läuft eigenständig von oben nach unten.

| Datei | Inhalt | Benötigte Daten in `daten/` |
| --- | --- | --- |
| [da-01-daten-merkmale-r.R](da-01-daten-merkmale-r.R) | Vektoren, Data Frames, Faktoren, Import, Tidyverse, Häufigkeiten und Quiz-Pipelines | `Umfrage_THA_2026_03.xlsx` |
| [da-02-univariat.R](da-02-univariat.R) | Häufigkeiten, Diagramme, Verteilungsfunktion, Quantile, Lage und Streuung | `Umfrage_THA_2026_03.xlsx` |
| [da-03-konzentration.R](da-03-konzentration.R) | Lorenzkurven, Gini und weitere Konzentrationsmaße | `Umfrage_THA_2026_03.xlsx`, `wid_sptinc992j_deciles_2023_selected.csv` |
| [da-04-bivariat.R](da-04-bivariat.R) | Kontingenztabellen, Streudiagramme, Korrelation und Mosaikplot | `Umfrage_THA_2026_03.xlsx` |
| [da-05-regression.R](da-05-regression.R) | Bundesliga, lineare Regression, Prognose, Residuen und Cook-Distanz | `bundesliga.txt` |
| [da-06-preisindizes.R](da-06-preisindizes.R) | Laspeyres, Paasche, Fisher, Marshall-Edgeworth, Lowe und Inflation | Keine Dateien |

Das Arbeitsverzeichnis muss die Repo-Wurzel sein, also der Ordner mit `daten/`,
`beispiele/` und `quarto/`. Beispiel für einen Aufruf im Terminal:

```bash
Rscript beispiele/da-01-daten-merkmale-r.R
```

Die Pakete stehen oben in jeder Datei. `pacman::p_load()` lädt sie mit
`install = FALSE, update = FALSE`; fehlende Pakete werden nicht installiert.
Kapitel 1 verwendet zusätzlich die Paketdaten `biopics` und `mtcars`, Kapitel 5
verwendet `anscombe`. Kleine Personentabellen sind erfundene Übungsdaten.

Übernommen sind die sichtbaren Rechenwege und Lösungen aus
`wima-da-01-r.qmd` bis `wima-da-06-preisindizes.qmd`. Für die eingebundenen
R-Quizaufgaben gibt es feste Varianten mit Quellenhinweis. Rechenwege aus
Statistikübungen werden mit ihren angegebenen Daten nachvollzogen. Interne
Darstellungsfunktionen und die Quiz-Erzeugung gehören nicht zu diesen Beispielen.

In Kapitel 2 bis 4 folgt die Umfrage-Teilmenge den Filtern des Skripts; die
jeweilige Begründung steht im Code. Bei Kennzahlen wird ausdrücklich zwischen
Standardabweichungen mit Nenner `n` und `n - 1` unterschieden. Quantile werden
mit `type = 2` berechnet. Gewöhnliche ggplot-Boxplots verwenden Typ 7; der
Boxplot zur Quantilsübung erhält deshalb ausdrücklich berechnete Typ-2-Werte.

Zahlen werden erst für die Ausgabe gerundet. Tabellen (tabelle() aus R/tabelle.R, Paket tinytable) verwenden vier gültige
Ziffern, Dezimalpunkte und ab fünf Stellen schmale Leerzeichen. Identifikatoren
wie die erfundenen Matrikelnummern bleiben unverändert. Im Rscript-Lauf können
Grafiken in `Rplots.pdf` entstehen; in RStudio erscheinen sie im Grafikbereich.

Die Quarto-Beispiele bauen darauf auf:

- `../quarto/01-minimal.qmd`: ein Chunk mit einer Häufigkeitstabelle, Ausgabe HTML.
- `../quarto/02-datenbericht.qmd`: Tabelle, Grafik und Inline-R, Ausgabe HTML oder Typst-PDF.
- `../quarto/03-hausarbeit.qmd`: Hausarbeitsvorlage mit Abbildung und Literatur aus `../quarto/literatur.bib`, Ausgabe Typst-PDF.

Aus der Repo-Wurzel rendern:

```bash
quarto render quarto/01-minimal.qmd
quarto render quarto/02-datenbericht.qmd
quarto render quarto/02-datenbericht.qmd --to typst
quarto render quarto/03-hausarbeit.qmd
```

In den Quarto-Dateien beziehen sich Datenpfade auf den Dokumentordner und
beginnen deshalb mit `../daten/`. Ändern Sie für eine eigene Hausarbeit die
Titelseitenangaben und ergänzen Sie Ihre Fragestellung und Interpretation.
