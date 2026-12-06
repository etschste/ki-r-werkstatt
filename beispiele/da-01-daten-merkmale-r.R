# da-01-daten-merkmale-r.R
# Zweck: Lehrcode, Beispiele und Übungslösungen zu Kapitel 01 nachvollziehen.
# Quelle: chaps-deskriptiv/wima-da-01-r.qmd
# Benötigte Daten: daten/Umfrage_THA_2026_03.xlsx; biopics und mtcars aus R-Paketen.
# Ausführen mit Arbeitsverzeichnis = Repo-Wurzel, z.B. Rscript beispiele/da-01-daten-merkmale-r.R

# ---- Pakete und Ausgabe ----
# p_load() lädt die Pakete; install = FALSE verhindert eine Installation.
pacman::p_load(tidyverse, rio, readxl, gt, fivethirtyeight, skimr, install = FALSE, update = FALSE)
# options() steuert die Konsolenausgabe; gerechnet wird mit voller Genauigkeit.
options(digits = 4, pillar.sigfig = 4, OutDec = ".", scipen = 999)
# number_options() setzt den Dezimalpunkt und unterdrückt Trenner an kleinen Achsenwerten.
scales::number_options(decimal.mark = ".", big.mark = "")

# ---- R und RStudio ----
# Skriptabschnitt: R und RStudio.
# c() fasst mehrere Werte zu einem Vektor zusammen.
# mean() berechnet das arithmetische Mittel.
alter = c(19, 21, 20, 22, 20, 27)
mean(alter)
alter[2]
alter[alter > 20]

# ---- Data Frames ----
# Skriptabschnitt: Data Frames.
# data.frame() verbindet gleich lange Vektoren zu einer Tabelle.
kurs = data.frame(Name  = c("Ida", "Jan", "Kim"),
                  Alter = c(20, 23, 21),
                  Note  = c(1.7, 3.0, 2.3))
kurs[2, 3]
kurs[, "Alter"]
kurs$Note
kurs[kurs$Note < 2.5, ]

# ---- Data Frames anlegen und auswählen ----
# Skriptabschnitt: Data Frames anlegen und auswählen.
# Namen und Matrikelnummern in diesen kleinen Tabellen sind erfundene Übungsdaten.
namen     = c("Arno", "Bert", "Carl", "Doro", "Edda", "Fred")
alter     = c(19, 21, 20, 22, 20, 27)
matrnr    = c(101010, 101007, 200000, 123456, 654321, 111111)
note      = c(1.0, 5.0, 2.3, 2.7, 1.3, 4.0)
bestanden = (note < 4.3)
Studierende = data.frame(Name = namen, Alter = alter,
                         Matrikelnummer = matrnr, Note = note,
                         Bestanden = bestanden)
Studierende

# Bestimmte Zeilen und Spalten über Positionen oder Bedingungen auswählen.
Studierende[1, 3]
Studierende[1:3, c(1, 4)]
Studierende[2, ]
Studierende[, 4]
Studierende$Note
Studierende[, 3:5]
Studierende[note < 4, ]

# Die Übungsdaten der Kinder als eigene Tabelle anlegen.
Kinder = data.frame(
  Alter       = c(6, 7, 6, 7, 8, 7, 8),
  Geschlecht  = c("m", "m", "w", "w", "m", "w", "w"),
  Taschengeld = c(12, 18, 14, 20, 26, 20, 20),
  Fahrrad     = c("ja", "ja", "nein", "ja", "ja", "ja", "nein")
)

# Für Kinder bis sieben Jahre Alter und Taschengeld auswählen.
Kinder[Kinder$Alter <= 7, c("Alter", "Taschengeld")]

# sum() addiert die Werte eines Vektors.
sum(Kinder[Kinder$Fahrrad == "ja", "Taschengeld"])

# ---- Skalenniveaus in R: Faktoren ----
# Skriptabschnitt: Skalenniveaus in R: Faktoren.
# ordered() erzeugt einen Faktor mit festgelegter Rangfolge.
zufr = c("mittel", "hoch", "gering", "hoch")
ordered(zufr)
ordered(zufr, levels = c("gering", "mittel", "hoch"))

# ---- Datentypen und Faktoren ----
# Skriptabschnitt: Datentypen und Faktoren.
# Auch hier sind alle Personendaten erfunden.
# is.numeric() prüft, ob Werte als Zahlen gespeichert sind.
# as.numeric() wandelt Werte in Zahlen um.
# is.factor() prüft, ob ein Merkmal ein Faktor ist.
# factor() speichert Kategorien und ihre möglichen Ausprägungen.
Merkmal1 = c(1, 2, 3, 2, 1, 2, 3)
Merkmal2 = c("2.1", 1, 3, "-3e2", 2000, "-0.2", "-.3")
Merkmal3 = c("gut", "gut", "katastrophal", "mittel", "katastrophal",
             "gut", "mittel")
is.numeric(Merkmal1)
is.numeric(Merkmal2)
Merkmal2 = as.numeric(Merkmal2)
Merkmal2
is.numeric(Merkmal2)
is.factor(Merkmal3)
Merkmal3 = factor(Merkmal3)
is.factor(Merkmal3)
Merkmal3
Merkmal3 = ordered(Merkmal3)
Merkmal3
Merkmal3 = ordered(Merkmal3, levels = c("katastrophal", "mittel", "gut"))
Merkmal3

# Die zweite erfundene Studierendentabelle für die Faktorenübung anlegen.
namen      = c("Arno", "Bert", "Carl", "Doro", "Edda", "Franz")
geschlecht = c(0, 0, 0, 1, 1, 0)
alter      = c(19, 21, 20, 22, 20, 27)
note       = c("sehr gut", "durchgefallen", "gut", "gut", "sehr gut", "gut")
Studierende = data.frame(Name = namen, Alter = alter,
                         Geschlecht = geschlecht, Note = note)

# str() zeigt Aufbau und Datentypen eines Objekts.
str(Studierende)
Studierende$Geschlecht = factor(Studierende$Geschlecht)
Studierende$Note = ordered(Studierende$Note,
                           levels = c("durchgefallen", "gut", "sehr gut"))
str(Studierende)

# Die Geschlechtskategorien verständlich beschriften.
Studierende$Geschlecht = factor(Studierende$Geschlecht, labels = c("Mann", "Frau"))
Studierende

# nrow() zählt die Zeilen einer Tabelle.
# ncol() zählt die Spalten einer Tabelle.
# row.names() liest oder setzt Zeilennamen.
# order() liefert die Positionen für eine sortierte Reihenfolge.
nrow(Studierende)
ncol(Studierende)
row.names(Studierende) = Studierende$Name
Studierende$Name = NULL
Studierende
Studierende[order(Studierende$Alter), ]
Studierende[order(Studierende$Note), ]
Studierende[order(Studierende$Note, decreasing = TRUE), ]

# rbind() hängt Tabellen oder Vektoren zeilenweise aneinander.
Studierende = rbind(
  Studierende,
  data.frame(Alter = 26, Geschlecht = "Frau", Note = "sehr gut",
             row.names = "Gerlinde")
)
Studierende

# ---- Skalenniveaus in R: Faktoren ----
# Skriptabschnitt: Skalenniveaus in R: Faktoren.
# Alternative Umwandlungen aus dem Text ausprobieren.
# is.ordered() prüft, ob ein Faktor eine Rangfolge besitzt.
# as.factor() wandelt Werte in einen ungeordneten Faktor um.
# as.ordered() wandelt Werte in einen geordneten Faktor um.
# cbind() fügt Spalten nebeneinander zusammen.
is.ordered(Studierende$Note)
as.factor(c("rot", "blau", "rot"))
as.ordered(Studierende$Note)
# Eine zusätzliche Spalte an einen Data Frame hängen.
cbind(kurs, Bestanden = kurs$Note <= 4)

# ---- Das Tidyverse ----
# Skriptabschnitt: Das Tidyverse.
# import() liest eine Datei passend zu ihrem Dateiformat ein.
# as_tibble() wandelt eine Tabelle in ein übersichtlich ausgegebenes Tibble um.
Umfrage = rio::import("daten/Umfrage_THA_2026_03.xlsx") %>% as_tibble()

# filter() behält Zeilen, die die angegebenen Bedingungen erfüllen.
# select() wählt Spalten aus und kann sie dabei umbenennen.
# arrange() sortiert Tabellenzeilen nach den angegebenen Spalten.
# desc() kehrt die Sortierrichtung um.
Umfrage %>%
  filter(Jahrgang == 2026, Alter > 22) %>%
  select(Alter, Geschlecht, AnzSchuhe, Essgewohnheiten) %>%
  arrange(desc(AnzSchuhe))

# count() zählt Zeilen je Ausprägung oder Merkmalskombination.
# pivot_wider() macht aus Ausprägungen neue Spalten.
Umfrage %>%
  filter(Jahrgang >= 2024) %>%
  count(Jahrgang, Geschlecht) %>%
  pivot_wider(names_from = Geschlecht, values_from = n, values_fill = 0)

# mutate() berechnet neue Spalten oder verändert vorhandene.
# ggplot() beginnt eine Grafik mit einem Datensatz.
# aes() ordnet Merkmale den Achsen, Farben oder anderen Darstellungen zu.
# geom_jitter() versetzt Punkte leicht, damit gleiche Werte sichtbar bleiben.
# labs() setzt Achsenbeschriftungen, Legendentitel und Grafiktitel.
# theme_minimal() gibt der Grafik eine schlichte Gestaltung.
# Für die Grafik fehlende Körpergrößen ausdrücklich ausschließen.
# drop_na() entfernt Zeilen mit Lücken in den angegebenen Spalten.
Umfrage %>%
  drop_na(Groesse, GroesseV, GroesseM) %>%
  mutate(GroesseEltern = (GroesseM + GroesseV) / 2) %>%
  ggplot(aes(x = GroesseEltern, y = Groesse, colour = Geschlecht)) +
  geom_jitter(alpha = 0.3) +
  labs(x = "mittlere Größe der Eltern (cm)", y = "eigene Größe (cm)") +
  theme_minimal()

# ---- Eine publikationsreife Tabelle mit gt ----
# Skriptabschnitt: Eine publikationsreife Tabelle mit gt.
# slice() wählt Zeilen anhand ihrer Position aus.
# gt() bereitet eine Datentabelle für die Darstellung auf.
# tab_header() setzt die Tabellenüberschrift.
# tab_spanner() fasst mehrere Spalten unter einer Überschrift zusammen.
# fmt_number() formatiert Zahlen; min_sep_threshold = 2 gruppiert erst ab fünf Stellen.
# where() wählt Spalten anhand einer Eigenschaft wie is.numeric aus.
# cols_align() richtet Tabelleninhalte aus.
# tab_options() legt hier horizontale Rahmenlinien im Booktabs-Stil fest.
Umfrage %>%
  mutate(Gesamt = AusgKomm + AusgSchuhe) %>%
  arrange(desc(Gesamt)) %>%
  select(Gesamt, Kommunikation = AusgKomm, Schuhe = AusgSchuhe,
         Alter, Geschlecht, Farbe) %>%
  slice(1:10) %>%
  gt() %>%
  tab_header(title = "Top 10: Ausgaben für Kommunikation und Schuhe") %>%
  tab_spanner(label = "Ausgaben (Euro)", columns = c(Gesamt, Kommunikation, Schuhe)) %>%
  fmt_number(columns = where(is.numeric), n_sigfig = 4, dec_mark = ".",
             sep_mark = "\U202F", min_sep_threshold = 2) %>%
  cols_align(align = "center", columns = c(Geschlecht, Farbe)) %>%
  tab_options(
    table.border.top.style = "solid", table.border.top.color = "black",
    table.border.bottom.style = "solid", table.border.bottom.color = "black",
    table.border.left.style = "none", table.border.right.style = "none",
    column_labels.border.top.style = "none",
    column_labels.border.bottom.style = "solid",
    column_labels.border.bottom.color = "black",
    table_body.hlines.style = "none", table_body.vlines.style = "none",
    table_body.border.bottom.style = "none", stub.border.style = "none"
  )

# ---- Daten in Röhren ----
# Skriptabschnitt: Daten in Röhren.
# glimpse() zeigt Datentypen und Beispielwerte für jede Spalte.
glimpse(biopics)

# format() erzeugt aus Werten Text mit dem gewünschten Zahlenformat.
# signif() rundet auf die angegebene Zahl gültiger Ziffern.
biopics %>%
  filter(year_release == 2014 & box_office > 50e6) %>%
  select(Titel = title, handelt.von = subject,
         Typ = type_of_subject, Umsatz.Kinokasse = box_office) %>%
  arrange(Umsatz.Kinokasse) %>%
  mutate(Umsatz.Kinokasse = format(signif(Umsatz.Kinokasse, 4),
    big.mark = "\U202F", decimal.mark = ".", scientific = FALSE, trim = TRUE))

# ---- Datenimport aus Dateien ----
# Skriptabschnitt: Datenimport aus Dateien.
# Die Übersicht ohne Mini-Grafiken vermeidet Sonderzeichen in der Konsole.
# Die lokale Excel-Datei auf zwei Wegen einlesen.
# read_excel() liest eine lokale Excel-Datei ein.
# head() zeigt die ersten Elemente oder Zeilen.
# skim_without_charts() fasst Merkmale und fehlende Werte ohne Mini-Grafiken zusammen.
Umfrage = readxl::read_excel("daten/Umfrage_THA_2026_03.xlsx")
Umfrage = rio::import("daten/Umfrage_THA_2026_03.xlsx") %>% as_tibble()
glimpse(Umfrage)
head(Umfrage)
skim_without_charts(Umfrage)

# ---- Häufigkeiten, Kennzahlen und fehlende Werte ----
# Skriptabschnitt: Häufigkeiten, Kennzahlen und fehlende Werte.
# table() zählt die Häufigkeit jeder Ausprägung.
# prop.table() teilt Häufigkeiten durch die Gesamt- oder Randsumme.
# names() liest oder setzt die Namen von Vektorelementen.
# as.vector() macht aus einem Objekt einen einfachen Vektor.
# signif() rundet auf die angegebene Zahl gültiger Ziffern.
# cumsum() bildet fortlaufende Summen.
Umfrage = rio::import("daten/Umfrage_THA_2026_03.xlsx")
h = table(Umfrage$Alter)
f = prop.table(h)
tab = data.frame(Alter = names(h), h = as.vector(h), f = signif(as.vector(f), 4),
                 H = cumsum(as.vector(h)), F = signif(cumsum(as.vector(f)), 4))
head(tab, 12)

# Die Zufriedenheit in die fachlich richtige Reihenfolge bringen.
Umfrage$MatheZufr = ordered(Umfrage$MatheZufr,
  levels = c("unzufrieden", "geht so", "zufrieden", "sehr zufrieden"))
table(Umfrage$MatheZufr, useNA = "ifany")

# summarise() verdichtet Daten zu Kennzahlen.
# across() wendet dieselbe Berechnung auf mehrere Spalten an.
# list() bündelt mehrere Objekte, hier mehrere Berechnungsvorschriften.
# median() ermittelt den mittleren Wert der sortierten Daten.
# pivot_longer() fasst mehrere Spalten in einem längeren Tabellenformat zusammen.
# everything() wählt alle Spalten aus.
Umfrage %>%
  summarise(across(where(is.numeric),
                   list(Median = ~ median(.x, na.rm = TRUE),
                        Mittel = ~ mean(.x, na.rm = TRUE)))) %>%
  pivot_longer(everything(), names_to = c("Merkmal", ".value"), names_sep = "_")

# sort() ordnet Werte aufsteigend.
# na.omit() entfernt fehlende Werte.
# length() zählt die Elemente eines Vektors.
zufr = sort(na.omit(Umfrage$MatheZufr))
n = length(zufr)
n
zufr[c(n / 2, n / 2 + 1)]

# ---- Häufigkeiten, Kennzahlen und fehlende Werte ----
# Skriptabschnitt: Häufigkeiten, Kennzahlen und fehlende Werte.
# Fehlende Werte erkennen und bei Kennzahlen gezielt auslassen.
# is.na() kennzeichnet fehlende Werte.
# which.max() gibt die Position des ersten größten Werts zurück.
sum(is.na(Umfrage$Alter))
mean(Umfrage$Alter, na.rm = TRUE)
median(Umfrage$Alter, na.rm = TRUE)
# Den häufigsten Alterswert bestimmen.
as.numeric(names(which.max(table(Umfrage$Alter))))

# ---- Data Frames und Faktoren ----
# Skriptabschnitt: Data Frames und Faktoren.
# Quizquelle: e2f_R_dataframe_faktoren.Rmd; feste Variante ohne Zufallsauswahl.
# Feste Übungsdaten für die sichtbaren Codefragen verwenden.
# tibble() erstellt eine Tabelle aus gleich langen Spalten.
# pull() entnimmt eine Tabellenspalte als Vektor.
# levels() zeigt die möglichen Ausprägungen eines Faktors.
d = tibble(Gruppe = c("Blau", "Rot", "Gelb", "Blau", "Rot"),
           Alter = c(7, 13, 10, 12, 15),
           Bewertung = c("mittel", "hoch", "gering", "hoch", "mittel"),
           Taschengeld = c(10, 30, 20, 25, 40))
d %>% slice(3) %>% pull(Alter)
d %>% filter(Gruppe == "Blau") %>% pull(Taschengeld) %>% sum()
d %>% filter(Alter <= 12) %>% nrow()
d %>% pull(Alter) %>% mean()
d %>% pull(Gruppe) %>% factor() %>% levels()
d %>% pull(Bewertung) %>%
  ordered(levels = c("gering", "mittel", "hoch")) %>% levels()
d %>% filter(Alter <= 12) %>% select(Gruppe, Taschengeld)

# ---- Code und Wirkung zuordnen ----
# Skriptabschnitt: Code und Wirkung zuordnen.
# Quizquelle: e2f_R_tidyverse_Zuordnung.Rmd; feste Filtergrenzen.
# Die vier sichtbaren Befehlstypen mit der lokalen Umfrage ausführen.
Umfrage %>% filter(Jahrgang == 2026, AnzSchuhe > 10) %>%
  select(Alter, Geschlecht, AnzSchuhe) %>% arrange(desc(AnzSchuhe))
Umfrage %>% count(Geschlecht, Jahrgang)
Umfrage %>% filter(Alter > 22) %>%
  mutate(AusgGesamt = AusgKomm + AusgSchuhe) %>%
  select(Alter, Geschlecht, Jahrgang, AusgGesamt) %>% arrange(AusgGesamt)
Umfrage %>% count(Geschlecht, Jahrgang) %>%
  pivot_wider(names_from = Geschlecht, values_from = n, values_fill = 0)

# ---- Tidyverse-Pipelines ----
# Skriptabschnitt: Tidyverse-Pipelines.
# Quizquelle: e2f_R_tidyverse_Zuordnung2.Rmd; feste Daten statt generierter Varianten.
# Zeilenauswahl über Bedingungen und über Positionen vergleichen.
DF = Umfrage %>% select(Geschlecht, Alter, AnzSchuhe)
DF %>% filter(Alter > 20, Alter < 25) %>%
  select(Geschlecht, Alter, AnzSchuhe) %>% arrange(Alter, AnzSchuhe)
DF %>% slice(3:7) %>%
  select(Geschlecht, AnzSchuhe, Alter) %>% arrange(AnzSchuhe, Alter)

# ---- Grafiken mit ggplot2 zuordnen ----
# Skriptabschnitt: Grafiken mit ggplot2 zuordnen.
# Quizquelle: e2f_R_tidyverse_ggplot_Zuordnung.Rmd; feste mtcars-Variante.
# Ein Variablenpaar ohne Gruppierung zeichnen.
# theme_dark() gestaltet die Grafik mit dunklem Hintergrund.
# ggtitle() setzt Titel und optional Untertitel einer Grafik.
mtcars_sub = as_tibble(mtcars)
mtcars_sub %>% ggplot(aes(wt, mpg)) +
  geom_jitter(size = 3, alpha = 0.7) +
  labs(x = "Gewicht (1000 lbs)", y = "Meilen pro Gallone")
# Filter, Farbgruppen, Gestaltung und Titel ergänzen.
mtcars_sub %>% filter(mpg > 20) %>% mutate(Zylinder = factor(cyl)) %>%
  ggplot(aes(wt, mpg, colour = Zylinder)) +
  geom_jitter(size = 3, alpha = 0.7) + theme_dark() +
  ggtitle("Gewicht und Kraftstoffverbrauch") +
  labs(x = "Gewicht (1000 lbs)", y = "Meilen pro Gallone")
# Das zweite Variablenpaar aus derselben Quizvariante betrachten.
mtcars_sub %>% mutate(Zylinder = factor(cyl)) %>%
  ggplot(aes(hp, qsec, colour = Zylinder)) +
  geom_jitter(size = 3, alpha = 0.7) + theme_minimal() +
  labs(x = "Motorleistung (PS)", y = "Viertelmeile (Sekunden)",
       title = "Leistung und Beschleunigung")
