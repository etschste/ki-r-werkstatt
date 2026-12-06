# da-05-regression.R
# Zweck: Lehrcode, Beispiele und Übungslösungen zu Kapitel 05 nachvollziehen.
# Quelle: chaps-deskriptiv/wima-da-05-regression.qmd
# Benötigte Daten: daten/bundesliga.txt; anscombe aus R.
# Ausführen mit Arbeitsverzeichnis = Repo-Wurzel, z.B. Rscript beispiele/da-05-regression.R

# ---- Pakete und Ausgabe ----
# p_load() lädt die Pakete; install = FALSE verhindert eine Installation.
pacman::p_load(tidyverse, rio, gt, ggrepel, patchwork, install = FALSE, update = FALSE)
# options() steuert die Konsolenausgabe; gerechnet wird mit voller Genauigkeit.
options(digits = 4, pillar.sigfig = 4, OutDec = ".", scipen = 999)
# number_options() setzt den Dezimalpunkt und unterdrückt Trenner an kleinen Achsenwerten.
scales::number_options(decimal.mark = ".", big.mark = "")
# interactive() erkennt die Konsole; beim Rscript-Lauf schreibt cairo_pdf()
# eine PDF mit Unicode-Schrift, damit schmale Leerzeichen korrekt erscheinen.
if (!interactive()) options(device = grDevices::cairo_pdf)

# ---- Beispiel: Etat und Punkte in der Bundesliga ----
# Skriptabschnitt: Beispiel: Etat und Punkte in der Bundesliga.
# Die Semikolondatei einlesen und Dezimalkommas vereinheitlichen.
# import() liest eine Datei passend zu ihrem Dateiformat ein.
# mutate() berechnet neue Spalten oder verändert vorhandene.
# across() wendet dieselbe Berechnung auf mehrere Spalten an.
# everything() wählt alle Spalten aus.
# str_remove_all() entfernt alle Treffer eines Suchmusters aus Text.
# str_replace() ersetzt den ersten Treffer eines Suchmusters.
# as.numeric() wandelt die ausgewählten Spalten in Zahlen um.
# matches() wählt Spalten anhand eines Suchmusters im Namen aus.
# as_tibble() wandelt eine Tabelle in ein übersichtlich ausgegebenes Tibble um.
# select() wählt Spalten aus und kann sie dabei umbenennen.
# round() rundet auf die angegebene Zahl von Nachkommastellen.
# arrange() sortiert Tabellenzeilen nach den angegebenen Spalten.
# desc() kehrt die Sortierrichtung um.
# ggplot() beginnt eine Grafik mit einem Datensatz.
# aes() ordnet Merkmale den Achsen, Farben oder anderen Darstellungen zu.
# geom_point() zeichnet einzelne Beobachtungen als Punkte.
# geom_text_repel() platziert Beschriftungen möglichst ohne Überlappungen.
# labs() setzt Achsenbeschriftungen, Legendentitel und Grafiktitel.
# theme_minimal() gibt der Grafik eine schlichte Gestaltung.
BL0809 = rio::import("daten/bundesliga.txt") |>
  mutate(across(everything(), ~ str_remove_all(.x, "\\s") |> str_replace(",", "."))) |>
  mutate(across(matches("Etat|Punkte"), as.numeric)) |>
  as_tibble() |> select(Verein, Etat, Punkte) |>
  mutate(Etat = round(Etat, 0)) |> arrange(desc(Etat))
BL0809 |>
  ggplot(aes(x = Etat, y = Punkte, label = Verein)) +
  geom_point(colour = "#C0392B", size = 2) +
  geom_text_repel(size = 3, colour = "grey30") +
  labs(x = "Etat (Mio. Euro)", y = "Punkte") +
  theme_minimal()

# ---- Modell und Methode der kleinsten Quadrate ----
# Skriptabschnitt: Modell und Methode der kleinsten Quadrate.
# Steigung und Achsenabschnitt mit den Formeln aus dem Skript berechnen.
# length() zählt die Elemente eines Vektors.
# sum() addiert die Werte eines Vektors.
# mean() berechnet das arithmetische Mittel.
# c() fasst mehrere Werte zu einem Vektor zusammen.
# lm() schätzt ein lineares Regressionsmodell mit der angegebenen Formel.
# coef() entnimmt die geschätzten Modellkoeffizienten.
# predict() berechnet Modellvorhersagen für neue Merkmalswerte.
# tibble() erstellt eine Tabelle aus gleich langen Spalten.
# range() liefert den kleinsten und den größten Wert.
# fitted() liefert die geschätzten Werte für die beobachteten Daten.
# residuals() berechnet die Abweichungen zwischen Beobachtung und Modellwert.
# geom_segment() zeichnet Linien zwischen Start- und Endpunkten.
# geom_abline() zeichnet eine Gerade aus Steigung und Achsenabschnitt.
x_bl = BL0809$Etat
y_bl = BL0809$Punkte
n_bl = length(x_bl)
b_bl = (sum(x_bl * y_bl) - n_bl * mean(x_bl) * mean(y_bl)) /
  (sum(x_bl^2) - n_bl * mean(x_bl)^2)
a_bl = mean(y_bl) - b_bl * mean(x_bl)
c(Achsenabschnitt = a_bl, Steigung = b_bl)
# Dasselbe Modell mit lm() schätzen.
lm(Punkte ~ Etat, data = BL0809)
modell = lm(Punkte ~ Etat, data = BL0809)
coef(modell)
# Innerhalb des beobachteten Bereichs eine Vorhersage berechnen.
predict(modell, newdata = tibble(Etat = 30))
range(BL0809$Etat)
# Senkrechte Abstände zur Geraden sind Residuen.
BL0809 |> mutate(Modellwert = fitted(modell), Residuum = residuals(modell)) |>
  ggplot(aes(Etat, Punkte)) + geom_point() +
  geom_segment(aes(xend = Etat, yend = Modellwert), linetype = "dashed") +
  geom_abline(intercept = a_bl, slope = b_bl, colour = "#3A6EA5") +
  labs(x = "Etat (Mio. Euro)", y = "Punkte") + theme_minimal()

# ---- Bestimmtheitsmaß R^2 ----
# Skriptabschnitt: Bestimmtheitsmaß R^2.
# summary() fasst hier das geschätzte Regressionsmodell zusammen.
# cor() berechnet eine Korrelation, standardmäßig nach Bravais-Pearson.
summary(lm(Punkte ~ Etat, data = BL0809))$r.squared
cor(BL0809$Etat, BL0809$Punkte)^2

# ---- Daten immer ansehen: das Anscombe-Quartett ----
# Skriptabschnitt: Daten immer ansehen: das Anscombe-Quartett.
# Die vier eingebauten Datensätze in ein langes Format bringen.
# pivot_longer() fasst mehrere Spalten in einem längeren Tabellenformat zusammen.
# group_by() legt Gruppen für nachfolgende Berechnungen fest.
# summarise() verdichtet Daten zu Kennzahlen.
# gt() bereitet eine Datentabelle für die Darstellung auf.
# fmt_number() formatiert Zahlen; min_sep_threshold = 2 gruppiert erst ab fünf Stellen.
# where() wählt Spalten anhand einer Eigenschaft wie is.numeric aus.
# tab_options() legt hier horizontale Rahmenlinien im Booktabs-Stil fest.
# geom_smooth() ergänzt hier eine mit lm geschätzte Gerade.
# facet_wrap() teilt eine Grafik nach Gruppen in Teilgrafiken auf.
# paste() verbindet Texte mit einem Trennzeichen.
anscombe_long = as_tibble(anscombe) |>
  pivot_longer(everything(), names_to = c(".value", "k"), names_pattern = "([xy])([1-4])")
# Ähnliche Kennzahlen können sehr verschiedene Datenmuster verbergen.
anscombe_long |> group_by(k) |>
  summarise(a = coef(lm(y ~ x))[1], b = coef(lm(y ~ x))[2], R2 = cor(x, y)^2) |>
  gt() |>
  fmt_number(columns = where(is.numeric), n_sigfig = 4, dec_mark = ".",
             sep_mark = "\U202F", min_sep_threshold = 2) |>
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
anscombe_long |>
  ggplot(aes(x, y)) +
  geom_smooth(method = "lm", se = FALSE, colour = "#3A6EA5", linewidth = 0.9, formula = y ~ x) +
  geom_point(colour = "#C0392B", size = 2) +
  facet_wrap(~ paste("Datensatz", k)) +
  theme_minimal()

# ---- Regression mit dem Taschenrechner ----
# Skriptabschnitt: Regression mit dem Taschenrechner.
bsp = tibble(x = c(1, 1.5, 2, 3), y = c(2, 2.2, 3, 2.8))
co_bsp = coef(lm(y ~ x, data = bsp))
co_bsp

# ---- Residuen prüfen ----
# Skriptabschnitt: Residuen prüfen.
# filter() behält Zeilen, die die angegebenen Bedingungen erfüllen.
# geom_hline() zeichnet waagrechte Referenzlinien.
anscombe_long |>
  filter(k %in% 1:2) |>
  group_by(k) |>
  mutate(yhat = fitted(lm(y ~ x)), e = y - yhat) |>
  ggplot(aes(yhat, e)) +
  geom_hline(yintercept = 0, linetype = "dashed", colour = "grey50") +
  geom_point(colour = "#C0392B", size = 2) +
  facet_wrap(~ paste("Datensatz", k)) +
  labs(x = "Modellwert", y = "Residuum") + theme_minimal()

# ---- Einflussreiche Punkte und Cook-Distanz ----
# Skriptabschnitt: Einflussreiche Punkte und Cook-Distanz.
# cooks.distance() misst den Einfluss einzelner Beobachtungen auf die Regression.
# geom_text() schreibt Beschriftungen an Datenpunkte.
# signif() rundet die Cook-Distanzen für die Beschriftung auf drei gültige Ziffern.
fit3 = lm(y3 ~ x3, data = anscombe)
tibble(x = anscombe$x3, y = anscombe$y3, D = cooks.distance(fit3)) |>
  ggplot(aes(x, y)) +
  geom_abline(intercept = coef(fit3)[1], slope = coef(fit3)[2], colour = "#3A6EA5") +
  geom_point(colour = "#C0392B", size = 2) +
  geom_text(aes(label = signif(D, 3)), nudge_x = 0.6, size = 3, colour = "grey30") +
  theme_minimal()

# ---- Scheinzusammenhänge und Kovariaten ----
# Skriptabschnitt: Scheinzusammenhänge und Kovariaten.
# set.seed() sorgt für wiederholbare Zufallszahlen.
# sample() zieht Werte zufällig aus den angegebenen Möglichkeiten.
# pmax() wählt für jede Position den größeren der angegebenen Werte.
# rnorm() erzeugt normalverteilte Zufallszahlen.
# factor() speichert Kategorien und ihre möglichen Ausprägungen.
# ggtitle() setzt Titel und optional Untertitel einer Grafik.
# scale_colour_manual() legt Linien- und Punktfarben für Kategorien fest.
# scale_y_continuous() legt Beschriftung und Einteilung einer numerischen y-Achse fest.
# ifelse() wählt für jeden Wert abhängig von einer Bedingung eine Ausgabe.
# abs() bildet den Betrag einer Zahl.
# format() erzeugt aus Werten Text mit dem gewünschten Zahlenformat.
# signif() rundet auf die angegebene Zahl gültiger Ziffern.
set.seed(42)
sim = tibble(Regel = sample(c(6, 7, 10), 600, replace = TRUE)) |>
  mutate(laenger = pmax(0, rnorm(600, 1.5, 1.2)),
         Studiendauer = Regel + laenger,
         Gehalt = 20000 + 4000 * Regel - 3000 * laenger + rnorm(600, 0, 3000),
         Regelstudienzeit = factor(Regel))
p_ohne = ggplot(sim, aes(Studiendauer, Gehalt)) +
  geom_point(alpha = 0.2) + geom_smooth(method = "lm", se = FALSE, colour = "#3A6EA5", formula = y ~ x) +
  theme_minimal() + ggtitle("ohne Kovariate")
p_mit = ggplot(sim, aes(Studiendauer, Gehalt, colour = Regelstudienzeit)) +
  geom_point(alpha = 0.2) + geom_smooth(method = "lm", se = FALSE, formula = y ~ x) +
  scale_colour_manual(values = c("#3A6EA5", "#E07B39", "#2E8B57")) +
  theme_minimal() + ggtitle("nach Regelstudienzeit")
# Achsenwerte auf vier gültige Ziffern runden; erst ab 10000 gruppieren.
(p_ohne + scale_y_continuous(labels = function(x) {
  ifelse(abs(x) >= 10000,
         format(signif(x, 4), big.mark = "\U202F", decimal.mark = ".", scientific = FALSE, trim = TRUE),
         format(signif(x, 4), big.mark = "", decimal.mark = ".", scientific = FALSE, trim = TRUE))
})) +
(p_mit + scale_y_continuous(labels = function(x) {
  ifelse(abs(x) >= 10000,
         format(signif(x, 4), big.mark = "\U202F", decimal.mark = ".", scientific = FALSE, trim = TRUE),
         format(signif(x, 4), big.mark = "", decimal.mark = ".", scientific = FALSE, trim = TRUE))
}))
