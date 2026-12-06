# da-04-bivariat.R
# Zweck: Lehrcode, Beispiele und Übungslösungen zu Kapitel 04 nachvollziehen.
# Quelle: chaps-deskriptiv/wima-da-04-bivariat.qmd
# Benötigte Daten: daten/Umfrage_THA_2026_03.xlsx.
# Ausführen mit Arbeitsverzeichnis = Repo-Wurzel, z.B. Rscript beispiele/da-04-bivariat.R

# ---- Pakete und Ausgabe ----
# p_load() lädt die Pakete; install = FALSE verhindert eine Installation.
pacman::p_load(tidyverse, rio, GGally, vcd, install = FALSE, update = FALSE)
# options() steuert die Konsolenausgabe; gerechnet wird mit voller Genauigkeit.
options(digits = 4, pillar.sigfig = 4, OutDec = ".", scipen = 999)
# number_options() setzt den Dezimalpunkt und unterdrückt Trenner an kleinen Achsenwerten.
scales::number_options(decimal.mark = ".", big.mark = "")

# ---- Kontingenztabelle ----
# Skriptabschnitt: Kontingenztabelle.
# Die Daten einlesen und die im Kapitel verwendete Teilmenge bilden.
# import() liest eine Datei passend zu ihrem Dateiformat ein.
# as_tibble() wandelt eine Tabelle in ein übersichtlich ausgegebenes Tibble um.
# filter() behält Zeilen, die die angegebenen Bedingungen erfüllen.
# c() fasst mehrere Werte zu einem Vektor zusammen.
# is.na() kennzeichnet fehlende Werte.
# with() wertet einen Ausdruck mit den Spaltennamen einer Tabelle aus.
# table() zählt die Häufigkeit jeder Ausprägung.
# addmargins() ergänzt die Randsummen einer Häufigkeitstabelle.
# round() rundet auf die angegebene Zahl von Nachkommastellen.
# prop.table() teilt Häufigkeiten durch die Gesamt- oder Randsumme.
Umfrage_roh = rio::import("daten/Umfrage_THA_2026_03.xlsx") %>% as_tibble()
# Wie im Skript: ET, MB und WP haben je einen, divers hat zwei Fragebögen.
# Die Filter dienen nur der Vergleichbarkeit mit den dortigen Grafiken.
Umfrage = Umfrage_roh %>%
  filter(!Studiengang %in% c("ET", "MB", "WP"), !Geschlecht %in% "divers")
tab_umfr = Umfrage %>%
  filter(!is.na(Studiengang)) %>%
  with(table(Geschlecht, Studiengang))
addmargins(tab_umfr)
round(prop.table(tab_umfr, margin = 2), 3)

# ---- Streuungsdiagramm ----
# Skriptabschnitt: Streuungsdiagramm.
# tibble() erstellt eine Tabelle aus gleich langen Spalten.
# mean() berechnet das arithmetische Mittel.
# ggplot() beginnt eine Grafik mit einem Datensatz.
# aes() ordnet Merkmale den Achsen, Farben oder anderen Darstellungen zu.
# geom_vline() zeichnet senkrechte Referenzlinien.
# geom_hline() zeichnet waagrechte Referenzlinien.
# geom_point() zeichnet einzelne Beobachtungen als Punkte.
# annotate() ergänzt einzelne Beschriftungen oder Markierungen.
# scale_x_continuous() legt Beschriftung und Einteilung einer numerischen x-Achse fest.
# scale_y_continuous() legt Beschriftung und Einteilung einer numerischen y-Achse fest.
# theme_minimal() gibt der Grafik eine schlichte Gestaltung.
D_bsp = tibble(x = c(2, 4, 3, 9, 7), y = c(4, 3, 6, 7, 8))
xq = mean(D_bsp$x); yq = mean(D_bsp$y)
ggplot(D_bsp, aes(x, y)) +
  geom_vline(xintercept = xq, colour = "#C0392B", alpha = 0.4) +
  geom_hline(yintercept = yq, colour = "#C0392B", alpha = 0.4) +
  geom_point(size = 2.5, colour = "#3A6EA5") +
  annotate("point", x = xq, y = yq, colour = "#C0392B", size = 3, shape = 4, stroke = 1.5) +
  annotate("text", x = xq + 0.2, y = yq + 0.4, label = "(bar(x)*','~bar(y))", parse = TRUE,
           colour = "#C0392B", hjust = 0) +
  scale_x_continuous(breaks = 1:10, limits = c(1, 10)) +
  scale_y_continuous(breaks = 1:9, limits = c(1, 9)) +
  theme_minimal()

# ---- Streuungsdiagramm-Matrix ----
# Skriptabschnitt: Streuungsdiagramm-Matrix.
# select() wählt Spalten aus und kann sie dabei umbenennen.
# drop_na() entfernt Zeilen mit fehlenden Angaben in den ausgewählten Spalten.
# ggpairs() stellt Verteilungen und Zusammenhänge mehrerer Merkmale gemeinsam dar.
Umfrage %>%
  select(Groesse, GroesseV, GroesseM, Geschlecht) %>%
  drop_na() %>%
  ggpairs(aes(alpha = 0.3, colour = Geschlecht)) +
  theme_minimal()

# ---- Korrelationskoeffizient nach Bravais-Pearson ----
# Skriptabschnitt: Korrelationskoeffizient nach Bravais-Pearson.
# sqrt() zieht die Quadratwurzel.
# cor() berechnet eine Korrelation, standardmäßig nach Bravais-Pearson.
sxy = mean(D_bsp$x * D_bsp$y) - xq * yq
sx = sqrt(mean((D_bsp$x - xq)^2)); sy = sqrt(mean((D_bsp$y - yq)^2))
r_bsp = sxy / (sx * sy)
r_bsp
cor(D_bsp$x, D_bsp$y)

# ---- Rangkorrelation nach Spearman ----
# Skriptabschnitt: Rangkorrelation nach Spearman.
# rank() berechnet Ränge und mittelt sie bei gleichen Werten.
preis = c(1200, 899, 500, 400, 350, 199, 39.5)
qual  = c(1, 3, 3, 3, 2, 4, 4)
cor(preis, qual, method = "spearman")
# Bindungen erhalten mit rank() den mittleren Rang.
rank(preis)
rank(qual)
cor(rank(preis), rank(qual))

# ---- Zwei Personen bewerten fünf Produkte ----
# Skriptabschnitt: Zwei Personen bewerten fünf Produkte.
Person1 = c(5, 2, 3, 4, 2)
Person2 = c(1, 1, 4, 2, 5)
cor(Person1, Person2, method = "spearman")

# ---- Zwei Personen bewerten fünf Produkte ----
# Skriptabschnitt: Zwei Personen bewerten fünf Produkte.
# Den Rechenweg über zentrierte Ränge nachvollziehen.
# sum() addiert die Werte eines Vektors.
r1 = rank(Person1)
r2 = rank(Person2)
d1 = r1 - mean(r1)
d2 = r2 - mean(r2)
tibble(Person1, Person2, r1, r2, Produkt = d1 * d2)
sum(d1 * d2) / sqrt(sum(d1^2) * sum(d2^2))

# ---- Kontingenzkoeffizient ----
# Skriptabschnitt: Kontingenzkoeffizient.
# matrix() ordnet Werte in einer rechteckigen Zahlenmatrix an.
# outer() bildet hier alle Produkte der Zeilen- und Spaltensummen.
# rowSums() summiert die Werte jeder Zeile.
# colSums() summiert die Werte jeder Spalte.
# min() liefert den kleinsten Wert.
# dim() liefert die Anzahl von Zeilen und Spalten einer Matrix.
# list() bündelt mehrere Objekte, hier mehrere Berechnungsvorschriften.
# assocstats() berechnet Zusammenhangsmaße für eine Kontingenztabelle.
tab = matrix(c(264, 90, 6, 2, 34, 4), nrow = 2, byrow = TRUE)
n = sum(tab)
e = outer(rowSums(tab), colSums(tab)) / n
chi2 = sum((tab - e)^2 / e)
K = sqrt(chi2 / (chi2 + n))
M = min(dim(tab))
c(chi2 = chi2, K = K, K_normiert = K / sqrt((M - 1) / M))
# Den erwarteten Häufigkeiten Namen geben und die Paketausgabe vergleichen.
unfall = matrix(c(264, 90, 6, 2, 34, 4), nrow = 2, byrow = TRUE,
                dimnames = list(c("angegurtet", "nicht angegurtet"),
                                c("leicht", "schwer", "tot")))
e
vcd::assocstats(unfall)

# ---- Mosaikplot ----
# Skriptabschnitt: Mosaikplot.
# as.table() kennzeichnet eine Matrix als Häufigkeitstabelle.
# names() liest oder setzt die Namen von Vektorelementen.
# dimnames() liest oder setzt die Beschriftungen der Matrixdimensionen.
# mosaic() stellt Häufigkeiten durch Rechteckflächen dar.
tab_u = as.table(unfall)
names(dimnames(tab_u)) = c("Gurt", "Verletzung")
mosaic(tab_u, shade = TRUE, legend = TRUE)

# ---- Fußballfans und Bierkonsum ----
# Skriptabschnitt: Fußballfans und Bierkonsum.
# Zeilen sind Konsumklassen, Spalten der Fanstatus.
bier = matrix(c(20, 120, 210, 200, 145, 65, 150, 90), ncol = 2, byrow = TRUE,
              dimnames = list(c("[0; 1]", "(1; 3)", "[3; 7)", "mind. 7"), c("Fan", "kein Fan")))
addmargins(bier)
prop.table(bier, margin = 2)
# Erwartete Häufigkeiten und Kontingenzkoeffizienten selbst berechnen.
e = outer(rowSums(bier), colSums(bier)) / sum(bier)
e
chi2 = sum((bier - e)^2 / e)
K = sqrt(chi2 / (chi2 + sum(bier)))
c(chi2 = chi2, K = K, K_normiert = K / sqrt(1 / 2))

# ---- Mensa-Bewertung ----
# Skriptabschnitt: Mensa-Bewertung.
Mensa = matrix(c(0, 6, 3, 1,
                 5, 9, 1, 0,
                 5, 5, 6, 9), nrow = 3, byrow = TRUE)
e = outer(rowSums(Mensa), colSums(Mensa)) / sum(Mensa)
chi2 = sum((Mensa - e)^2 / e)
K = sqrt(chi2 / (chi2 + sum(Mensa)))
K / sqrt(2 / 3)

# ---- Neue Mitarbeitende ----
# Skriptabschnitt: Neue Mitarbeitende.
# as.numeric() wandelt Werte in Zahlen um.
# which.max() gibt die Position des ersten größten Werts zurück.
# median() ermittelt den mittleren Wert der sortierten Daten.
# sort() ordnet Werte aufsteigend.
dauer_ma = c(9, 10, 10, 11, 12, 13, 14, 15, 16, 17, 19, 22)
note_ma = c(4, 2, 4, 4, 2, 2, 1, 3, 2, 3, 3, 2)
m_ma = mean(dauer_ma); s2_ma = mean((dauer_ma - m_ma)^2)
# Nur für die metrische Ausbildungsdauer alle Kennzahlen berechnen.
c(Modus = as.numeric(names(which.max(table(dauer_ma)))), Median = median(dauer_ma),
  Mittel = m_ma, Varianz = s2_ma, Variationskoeffizient = sqrt(s2_ma) / m_ma)
# Bei ordinalen Noten die beiden mittleren Werte getrennt angeben.
sort(note_ma)[6:7]
# Für Dauer und Note eignet sich die Rangkorrelation.
cor(dauer_ma, note_ma, method = "spearman")
