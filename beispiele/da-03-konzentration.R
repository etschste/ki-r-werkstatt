# da-03-konzentration.R
# Zweck: Lehrcode, Beispiele und Übungslösungen zu Kapitel 03 nachvollziehen.
# Quelle: chaps-deskriptiv/wima-da-03-konzentration.qmd
# Benötigte Daten: daten/Umfrage_THA_2026_03.xlsx und daten/wid_sptinc992j_deciles_2023_selected.csv.
# Ausführen mit Arbeitsverzeichnis = Repo-Wurzel, z.B. Rscript beispiele/da-03-konzentration.R

# ---- Pakete und Ausgabe ----
# p_load() lädt die Pakete; install = FALSE verhindert eine Installation.
pacman::p_load(tidyverse, rio, gt, install = FALSE, update = FALSE)
# options() steuert die Konsolenausgabe; gerechnet wird mit voller Genauigkeit.
options(digits = 4, pillar.sigfig = 4, OutDec = ".", scipen = 999)
# number_options() setzt den Dezimalpunkt und unterdrückt Trenner an kleinen Achsenwerten.
scales::number_options(decimal.mark = ".", big.mark = "")

# ---- Lorenzkurve ----
# Skriptabschnitt: Lorenzkurve.
# Unternehmenswerte aufsteigend sortieren und kumulieren.
# c() fasst mehrere Werte zu einem Vektor zusammen.
# tibble() erstellt eine Tabelle aus gleich langen Spalten.
# sort() ordnet Werte aufsteigend.
# mutate() berechnet neue Spalten oder verändert vorhandene.
# row_number() nummeriert die Zeilen innerhalb der aktuellen Gruppe.
# sum() addiert die Werte eines Vektors.
# n() zählt die Zeilen der aktuellen Gruppe.
# cumsum() bildet fortlaufende Summen.
# select() wählt Spalten aus und kann sie dabei umbenennen.
# add_row() ergänzt eine Tabelle um eine Zeile.
# ggplot() beginnt eine Grafik mit einem Datensatz.
# aes() ordnet Merkmale den Achsen, Farben oder anderen Darstellungen zu.
# geom_line() verbindet Punkte in der Reihenfolge ihrer x-Werte.
# geom_point() zeichnet einzelne Beobachtungen als Punkte.
# geom_abline() zeichnet eine Gerade aus Steigung und Achsenabschnitt.
# coord_equal() verwendet auf beiden Achsen denselben Maßstab.
# labs() setzt Achsenbeschriftungen, Legendentitel und Grafiktitel.
# theme_minimal() gibt der Grafik eine schlichte Gestaltung.
x_markt = c(6, 3, 11, 2, 3)
lorenz = tibble(x = sort(x_markt)) %>%
  mutate(k = row_number(), p = x / sum(x), u = k / n(), v = cumsum(p))
lorenz
# Den Ursprung ergänzen; die Diagonale beschreibt Gleichverteilung.
lorenz %>% select(u, v) %>% add_row(u = 0, v = 0, .before = 1) %>%
  ggplot(aes(u, v)) + geom_line(colour = "#C0392B") + geom_point() +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed") +
  coord_equal() + labs(x = "Anteil der Unternehmen", y = "Anteil am Umsatz") +
  theme_minimal()

# ---- Lorenzkurven vergleichen ----
# Skriptabschnitt: Lorenzkurven vergleichen.
# Die zwei Vergleichspaare des Skripts zusammenstellen.
# bind_rows() hängt Tabellen untereinander und ergänzt fehlende Spalten.
# group_by() legt Gruppen für nachfolgende Berechnungen fest.
# arrange() sortiert Tabellenzeilen nach den angegebenen Spalten.
# ungroup() hebt die Gruppierung wieder auf.
# distinct() behält unterschiedliche Merkmalskombinationen einmal.
# facet_wrap() teilt eine Grafik nach Gruppen in Teilgrafiken auf.
vergleich = bind_rows(
  tibble(Beispiel = "Eine Kurve dominiert", Kurve = "A", x = c(1, 2, 3, 14, 30)),
  tibble(Beispiel = "Eine Kurve dominiert", Kurve = "B", x = c(3, 6, 8, 10, 14)),
  tibble(Beispiel = "Kurven schneiden sich", Kurve = "A", x = c(0.1, 0.2, 0, 1.3, 4, 4, 10, 12, 13, 15)),
  tibble(Beispiel = "Kurven schneiden sich", Kurve = "B", x = c(1, 1, 1, 1, 1, 1, 1, 10, 7))) %>%
  group_by(Beispiel, Kurve) %>% arrange(x, .by_group = TRUE) %>%
  mutate(u = row_number() / n(), v = cumsum(x) / sum(x)) %>% ungroup()
# Jeder Kurve ihren Ursprung hinzufügen.
bind_rows(vergleich, distinct(vergleich, Beispiel, Kurve) %>% mutate(u = 0, v = 0)) %>%
  ggplot(aes(u, v, colour = Kurve)) + geom_line() +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed") +
  facet_wrap(~ Beispiel) + coord_equal() + theme_minimal()

# ---- Lorenzkurven der Einkommensverteilung ----
# Skriptabschnitt: Lorenzkurven der Einkommensverteilung.
# Die Dezilanteile aus der lokalen WID-Datei einlesen.
# import() liest eine Datei passend zu ihrem Dateiformat ein.
# as_tibble() wandelt eine Tabelle in ein übersichtlich ausgegebenes Tibble um.
# inner_join() verbindet Tabellen über übereinstimmende Schlüsselwerte.
# summarise() verdichtet Daten zu Kennzahlen.
# gt() bereitet eine Datentabelle für die Darstellung auf.
# fmt_number() formatiert Zahlen; min_sep_threshold = 2 gruppiert erst ab fünf Stellen.
# where() wählt Spalten anhand einer Eigenschaft wie is.numeric aus.
# tab_options() legt hier horizontale Rahmenlinien im Booktabs-Stil fest.
wid = rio::import("daten/wid_sptinc992j_deciles_2023_selected.csv") %>% as_tibble()
kurven = tibble(country = c("US", "SE", "ZA", "DE"),
                Land = c("USA", "Schweden", "Südafrika", "Deutschland"),
                Kurve = c("A", "B", "C", "D"))
wid = wid %>% inner_join(kurven, by = "country") %>%
  arrange(Land, decile_nr) %>% group_by(Land, Kurve) %>%
  mutate(u = (decile_nr + 1) / 10, v = cumsum(value)) %>% ungroup()
# Anteile bis zum jeweiligen Dezil aufsummieren und den Ursprung ergänzen.
bind_rows(wid, distinct(wid, Land, Kurve) %>% mutate(u = 0, v = 0)) %>%
  ggplot(aes(u, v, colour = Land)) + geom_line() + geom_point() +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed") +
  coord_equal() + labs(x = "Anteil der Bevölkerung", y = "Anteil am Einkommen") +
  theme_minimal()
# Der Gini aus Dezilen unterschätzt Ungleichheit innerhalb der Dezile.
wid %>% group_by(Kurve, Land) %>%
  summarise(unten50 = sum(value[decile_nr < 5]),
            oben10 = value[decile_nr == 9],
            G = (2 * sum((decile_nr + 1) * value / sum(value)) - 11) / 10,
            .groups = "drop") %>% arrange(G) %>% gt() %>%
  fmt_number(columns = where(is.numeric), n_sigfig = 4, dec_mark = ".",
             sep_mark = "\U202F", min_sep_threshold = 2) %>%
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

# ---- Geschwister in einer Schulklasse ----
# Skriptabschnitt: Geschwister in einer Schulklasse.
# rep() wiederholt Werte mit den angegebenen Häufigkeiten.
# length() zählt die Elemente eines Vektors.
# mean() berechnet das arithmetische Mittel.
# sqrt() zieht die Quadratwurzel.
# quantile() berechnet Quantile; type = 2 verwendet die Definition des Skripts.
# geom_boxplot() zeichnet einen Boxplot; ohne eigene Kennzahlen nutzt es Quantile vom Typ 7.
# scale_x_continuous() legt Beschriftung und Einteilung einer numerischen x-Achse fest.
a_gs = c(0, 1, 2, 3, 5, 6); h_gs = c(6, 4, 5, 2, 2, 1)
x_gs = rep(a_gs, h_gs); n_gs = length(x_gs)
u_gs = cumsum(h_gs) / n_gs
v_gs = cumsum(a_gs * h_gs) / sum(a_gs * h_gs)
m_gs = mean(x_gs); s_gs = sqrt(mean((x_gs - m_gs)^2))
q_gs = quantile(x_gs, c(0.25, 0.5, 0.75), type = 2)
# Die Werte aus der Lösung sichtbar ausgeben.
c(Mittel = m_gs, Standardabweichung = s_gs)
q_gs
tibble(a = a_gs, h = h_gs, u = u_gs, v = v_gs)
# Die Lorenzkurve beginnt auch bei Merkmalswerten von null im Ursprung.
tibble(u = c(0, u_gs), v = c(0, v_gs)) %>% ggplot(aes(u, v)) +
  geom_line() + geom_point() +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed") +
  coord_equal() + theme_minimal()
ggplot(tibble(x = rep(c(0, 1, 2, 3, 5, 6), c(6, 4, 5, 2, 2, 1))), aes(x = x, y = "")) +
  geom_boxplot(fill = "#3A6EA5", alpha = 0.4) +
  scale_x_continuous(breaks = 0:6) +
  labs(x = "Anzahl Geschwister", y = NULL) + theme_minimal()

# ---- Gini-Koeffizient ----
# Skriptabschnitt: Gini-Koeffizient.
x = c(1, 2, 2, 15)
p = sort(x) / sum(x)
n = length(x)
G = (2 * sum(1:n * p) - (n + 1)) / n
c(G = G, G_normiert = n / (n - 1) * G)

# ---- Gini-Koeffizient je Jahrgang der Umfrage ----
# Skriptabschnitt: Gini-Koeffizient je Jahrgang der Umfrage.
# Die Daten einlesen und die im Kapitel verwendete Teilmenge bilden.
# filter() behält Zeilen, die die angegebenen Bedingungen erfüllen.
# drop_na() entfernt Zeilen mit fehlenden Angaben in den ausgewählten Spalten.
# seq_along() erzeugt die Positionen eines Vektors.
Umfrage_roh = rio::import("daten/Umfrage_THA_2026_03.xlsx") %>% as_tibble()
# Wie im Skript: ET, MB und WP haben je einen, divers hat zwei Fragebögen.
# Die Filter dienen nur der Vergleichbarkeit mit den dortigen Grafiken.
Umfrage = Umfrage_roh %>%
  filter(!Studiengang %in% c("ET", "MB", "WP"), !Geschlecht %in% "divers")
# Die Formel je Jahrgang auf die Kommunikationsausgaben anwenden.
Umfrage %>% drop_na(AusgKomm) %>% group_by(Jahrgang) %>%
  summarise(Anzahl = n(),
            G = (2 * sum(seq_along(AusgKomm) * sort(AusgKomm) / sum(AusgKomm)) -
                   (n() + 1)) / n(), .groups = "drop") %>%
  mutate(G_normiert = Anzahl / (Anzahl - 1) * G) %>%
  ggplot(aes(Jahrgang, G_normiert)) + geom_line() + geom_point() +
  scale_x_continuous(breaks = 2014:2026) +
  labs(y = "Normierter Gini-Koeffizient") + theme_minimal()

# ---- Prosecco-Abend ----
# Skriptabschnitt: Prosecco-Abend.
# Die fehlende Menge aus der Gesamtsumme von 40 Gläsern bestimmen.
# count() zählt Zeilen je Ausprägung oder Merkmalskombination.
pia_ps = 40 - (3 * 0 + 3 * 3 + 4 * 5 + 8)
x_ps = sort(c(rep(0, 3), rep(3, 3), rep(5, 4), 8, pia_ps))
tibble(x = x_ps) %>% count(x, name = "h") %>%
  mutate(f = h / sum(h), F = cumsum(f))
# Lage, Streuung und normierten Gini berechnen.
n_ps = length(x_ps)
G_ps = (2 * sum(seq_along(x_ps) * x_ps / sum(x_ps)) - (n_ps + 1)) / n_ps
c(Mittel = mean(x_ps), Standardabweichung = sqrt(mean((x_ps - mean(x_ps))^2)),
  G = G_ps, G_normiert = n_ps / (n_ps - 1) * G_ps)
tibble(u = c(0, seq_along(x_ps) / n_ps), v = c(0, cumsum(x_ps) / sum(x_ps))) %>%
  ggplot(aes(u, v)) + geom_line() + geom_point() +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed") +
  coord_equal() + theme_minimal()

# ---- Weitere Konzentrationsmaße ----
# Skriptabschnitt: Weitere Konzentrationsmaße.
# Marktanteile für das Beispiel mit vier Unternehmen bilden.
# tail() wählt die letzten Elemente eines Vektors aus.
# prod() multipliziert alle Werte eines Vektors.
x = c(1, 2, 2, 15)
p = x / sum(x)
c(CR2 = sum(tail(sort(p), 2)), Herfindahl = sum(p^2), Exponentialindex = prod(p^p))

# ---- Sieben Hersteller ----
# Skriptabschnitt: Sieben Hersteller.
# Produktionsmengen in Tausend Stück wie in der Übung verwenden.
# stat_ecdf() zeichnet die empirische Verteilungsfunktion aus den Rohdaten.
x_fi = c(15, 2, 3, 6, 6, 3, 5)
xs_fi = sort(x_fi)
n_fi = length(xs_fi)
p_fi = xs_fi / sum(xs_fi)
G_fi = (2 * sum(seq_along(xs_fi) * p_fi) - (n_fi + 1)) / n_fi
c(G = G_fi, G_normiert = n_fi / (n_fi - 1) * G_fi, CR2 = sum(tail(p_fi, 2)))
# Lorenzkoordinaten und Verteilungsfunktion berechnen.
tibble(k = seq_along(xs_fi), x = xs_fi,
       u = seq_along(xs_fi) / n_fi, v = cumsum(p_fi))
tibble(x = x_fi) %>% ggplot(aes(x)) +
  stat_ecdf(geom = "step") + labs(x = "Produktion (Tausend Stück)") + theme_minimal()

# ---- Premium-Hochzeitstorten ----
# Skriptabschnitt: Premium-Hochzeitstorten.
# Die unbekannte Häufigkeit aus insgesamt 20 Torten bestimmen.
a_ht = c(1, 2, 4, 5)
h3_ht = c(5, 3, 1)
h4_ht = (20 - sum(a_ht[1:3] * h3_ht)) / a_ht[4]
h_ht = c(h3_ht, h4_ht)
x_ht = rep(a_ht, h_ht)
p_ht = sort(x_ht) / sum(x_ht)
n_ht = length(x_ht)
G_ht = (2 * sum(seq_along(x_ht) * p_ht) - (n_ht + 1)) / n_ht
c(G = G_ht, G_normiert = n_ht / (n_ht - 1) * G_ht,
  Herfindahl = sum(p_ht^2), Exponentialindex = prod(p_ht^p_ht))
# Kumulierte Kunden- und Tortenanteile vergleichen.
tibble(a = a_ht, h = h_ht) %>%
  mutate(u = cumsum(h) / sum(h), v = cumsum(a * h) / sum(a * h))
tibble(u = c(0, cumsum(h_ht) / n_ht), v = c(0, cumsum(a_ht * h_ht) / 20)) %>%
  ggplot(aes(u, v)) + geom_line() + geom_point() +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed") +
  coord_equal() + labs(x = "Anteil der Kunden", y = "Anteil der Torten") + theme_minimal()
