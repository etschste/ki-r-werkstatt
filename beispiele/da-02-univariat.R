# da-02-univariat.R
# Zweck: Lehrcode, Beispiele und Übungslösungen zu Kapitel 02 nachvollziehen.
# Quelle: chaps-deskriptiv/wima-da-02-univariat.qmd
# Benötigte Daten: daten/Umfrage_THA_2026_03.xlsx.
# Ausführen mit Arbeitsverzeichnis = Repo-Wurzel, z.B. Rscript beispiele/da-02-univariat.R

# ---- Pakete und Ausgabe ----
# p_load() lädt die Pakete; install = FALSE verhindert eine Installation.
pacman::p_load(tidyverse, rio, gt, patchwork, install = FALSE, update = FALSE)
# options() steuert die Konsolenausgabe; gerechnet wird mit voller Genauigkeit.
options(digits = 4, pillar.sigfig = 4, OutDec = ".", scipen = 999)
# number_options() setzt den Dezimalpunkt und unterdrückt Trenner an kleinen Achsenwerten.
scales::number_options(decimal.mark = ".", big.mark = "")

# ---- Häufigkeiten ----
# Skriptabschnitt: Häufigkeiten.
# Die Daten einlesen und die im Kapitel verwendete Teilmenge bilden.
# import() liest eine Datei passend zu ihrem Dateiformat ein.
# as_tibble() wandelt eine Tabelle in ein übersichtlich ausgegebenes Tibble um.
# filter() behält Zeilen, die die angegebenen Bedingungen erfüllen.
# c() fasst mehrere Werte zu einem Vektor zusammen.
# rep() wiederholt Werte mit den angegebenen Häufigkeiten.
# tibble() erstellt eine Tabelle aus gleich langen Spalten.
# count() zählt Zeilen je Ausprägung oder Merkmalskombination.
# mutate() berechnet neue Spalten oder verändert vorhandene.
# cumsum() bildet fortlaufende Summen.
# sum() addiert die Werte eines Vektors.
Umfrage_roh = rio::import("daten/Umfrage_THA_2026_03.xlsx") %>% as_tibble()
# Wie im Skript: ET, MB und WP haben je einen, divers hat zwei Fragebögen.
# Die Filter dienen nur der Vergleichbarkeit mit den dortigen Grafiken.
Umfrage = Umfrage_roh %>%
  filter(!Studiengang %in% c("ET", "MB", "WP"), !Geschlecht %in% "divers")
# Die Semester-Urliste enthält die im Skript angegebenen Häufigkeiten.
x_semester = rep(1:7, c(1, 1, 2, 12, 17, 9, 8))
tibble(Semester = x_semester) %>%
  count(Semester, name = "h") %>%
  mutate(H = cumsum(h), f = h / sum(h), F = cumsum(f))

# ---- Grafische Darstellung von Häufigkeiten ----
# Skriptabschnitt: Grafische Darstellung von Häufigkeiten.
# is.na() kennzeichnet fehlende Werte.
# ggplot() beginnt eine Grafik mit einem Datensatz.
# aes() ordnet Merkmale den Achsen, Farben oder anderen Darstellungen zu.
# geom_bar() zählt Beobachtungen und zeichnet daraus Balken.
# labs() setzt Achsenbeschriftungen, Legendentitel und Grafiktitel.
# theme_minimal() gibt der Grafik eine schlichte Gestaltung.
Umfrage %>%
  filter(!is.na(Studiengang)) %>%
  ggplot(aes(x = Studiengang)) +
  geom_bar(fill = "#3A6EA5", width = 0.6) +
  labs(y = "Anzahl Fragebögen") +
  theme_minimal()

# arrange() sortiert Tabellenzeilen nach den angegebenen Spalten.
# desc() kehrt die Sortierrichtung um.
# factor() speichert Kategorien und ihre möglichen Ausprägungen.
# geom_col() zeichnet Balken für bereits berechnete Werte.
# coord_polar() stellt die Grafik in Polarkoordinaten dar.
# scale_fill_manual() legt Füllfarben für Kategorien fest.
# paste0() verbindet Texte ohne zusätzliches Trennzeichen.
# signif() rundet auf die angegebene Zahl gültiger Ziffern.
# theme_void() entfernt Achsen und Hintergrundelemente.
# round() rundet die Sektorwinkel auf ganze Grad.
farben_tab = Umfrage %>% count(Farbe) %>% mutate(f = n / sum(n), Winkel = f * 360) %>%
  arrange(desc(n)) %>% mutate(Farbe = factor(Farbe, levels = Farbe))
ggplot(farben_tab, aes(x = "", y = n, fill = Farbe)) +
  geom_col(width = 1, colour = "white") +
  coord_polar(theta = "y", direction = -1) +
  scale_fill_manual(values = c(schwarz = "grey20", weiß = "grey92", silber = "#A9B0B7",
                               blau = "#3A6EA5", rot = "#C0392B", gelb = "#F5D76E"),
                    labels = paste0(farben_tab$Farbe, " (", round(farben_tab$Winkel), " Grad)")) +
  theme_void() + labs(fill = "Farbe (Winkel)")

# ---- Gestapelte und gruppierte Balken ----
# Skriptabschnitt: Gestapelte und gruppierte Balken.
# plot_layout() steuert die Anordnung kombinierter Grafiken.
basis = Umfrage %>%
  filter(!is.na(Studiengang)) %>%
  ggplot(aes(x = Studiengang, fill = Geschlecht)) +
  scale_fill_manual(values = c(Frau = "#E07B39", Mann = "#3A6EA5")) +
  theme_minimal()
(basis + geom_bar()) + (basis + geom_bar(position = "dodge")) +
  plot_layout(guides = "collect")

# ---- Verkaufszahlen ----
# Skriptabschnitt: Verkaufszahlen.
Verkauf = tibble(Tag = 1:30,
                 Anzahl = c(5, 2, 3, 0, 0, 1, 3, 6, 0, 2, 1, 0, 1, 0, 2,
                            3, 5, 1, 0, 0, 3, 5, 3, 1, 0, 0, 0, 6, 3, 1))
Verkauf %>%
  count(Anzahl, name = "h") %>%
  mutate(H = cumsum(h), f = signif(h / sum(h), 4), F = signif(H / sum(h), 4))

# scale_x_continuous() legt Beschriftung und Einteilung einer numerischen x-Achse fest.
Verkauf %>%
  ggplot(aes(x = Anzahl)) +
  geom_bar(fill = "#3A6EA5", width = 0.6) +
  scale_x_continuous(breaks = 0:6) +
  labs(x = "Verkäufe pro Tag", y = "Anzahl Tage") +
  theme_minimal()

# ---- Histogramm ----
# Skriptabschnitt: Histogramm.
# Klassenbreiten bei der Berechnung der Dichte berücksichtigen.
# after_stat() verwendet eine von der Grafikebene berechnete Größe.
# geom_histogram() fasst metrische Werte zu Klassen zusammen.
entf = c(0, 1, 2, 3, 4, 5, 6, 7, 10, 14, 15, 30)
tibble(Klasse = c("[0; 5)", "[5; 15)", "[15; 30]"),
       h = c(5, 5, 2), Breite = c(5, 10, 15)) %>%
  mutate(f = h / sum(h), Hoehe = f / Breite)
tibble(x = entf) %>%
  ggplot(aes(x, y = after_stat(density))) +
  geom_histogram(breaks = c(0, 5, 15, 30), closed = "left",
                 colour = "grey30", fill = "#3A6EA5", alpha = 0.7) +
  labs(x = "Entfernung (km)", y = "Höhe (Dichte)") +
  theme_minimal()

# ---- Zwei Histogramme überlagern ----
# Skriptabschnitt: Zwei Histogramme überlagern.
# coord_cartesian() legt den sichtbaren Ausschnitt einer Grafik fest.
# na.rm = TRUE lässt fehlende Größen je Histogramm ausdrücklich aus.
ggplot(Umfrage) +
  geom_histogram(aes(x = GroesseV, fill = "Vater", y = after_stat(density)),
                 binwidth = 5, alpha = 0.4, na.rm = TRUE) +
  geom_histogram(aes(x = GroesseM, fill = "Mutter", y = after_stat(density)),
                 binwidth = 5, alpha = 0.4, na.rm = TRUE) +
  scale_fill_manual(values = c(Vater = "#3A6EA5", Mutter = "#E07B39")) +
  coord_cartesian(xlim = c(140, 210)) +
  labs(x = "Größe (cm)", y = "Dichte", fill = NULL) +
  theme_minimal()

# ---- Empirische Verteilungsfunktion ----
# Skriptabschnitt: Empirische Verteilungsfunktion.
alter16 = c(33, 33, 33, 33, 33, 34, 34, 34, 34, 35, 35, 35, 36, 36, 37, 37)
tibble(Alter = alter16) %>% count(Alter, name = "h") %>% mutate(F = cumsum(h) / 16)

# ecdf() erstellt eine Funktion für die kumulierten relativen Häufigkeiten.
# F_alter() wertet die zuvor erstellte Verteilungsfunktion an den angegebenen Stellen aus.
F_alter = ecdf(alter16)
F_alter(c(30, 33, 34.5, 40))

# ---- Empirische Verteilungsfunktion ----
# Skriptabschnitt: Empirische Verteilungsfunktion.
# Die kumulierten Anteile als Treppenfunktion darstellen.
# stat_ecdf() zeichnet die empirische Verteilungsfunktion aus den Rohdaten.
tibble(Alter = alter16) %>% ggplot(aes(Alter)) +
  stat_ecdf(geom = "step") + labs(y = "F(x)") + theme_minimal()

# ---- Empirische Quantile ----
# Skriptabschnitt: Empirische Quantile.
# type = 2 entspricht der Quantilsdefinition des Skripts.
# quantile() berechnet Quantile; type = 2 verwendet die Definition des Skripts.
quantile(alter16, probs = c(0.25, 0.3125, 0.5, 0.75, 0.9), type = 2)

# ---- Lagemaße ----
# Skriptabschnitt: Lagemaße.
# names() liest oder setzt die Namen von Vektorelementen.
# which.max() gibt die Position des ersten größten Werts zurück.
# table() zählt die Häufigkeit jeder Ausprägung.
# median() ermittelt den mittleren Wert der sortierten Daten.
# mean() berechnet das arithmetische Mittel.
x_bsp = c(1, 1, 1, 1, 2, 2, 2, 4)
names(which.max(table(x_bsp)))
median(x_bsp)
mean(x_bsp)

# ---- Wie viele Werte liegen innerhalb einer Standardabweichung? ----
# Skriptabschnitt: Wie viele Werte liegen innerhalb einer Standardabweichung?.
# na.omit() entfernt fehlende Werte.
# sqrt() zieht die Quadratwurzel.
# geom_vline() zeichnet senkrechte Referenzlinien.
# geom_jitter() versetzt Punkte leicht, damit gleiche Werte sichtbar bleiben.
# abs() bildet den Betrag einer Zahl.
gv = na.omit(Umfrage$GroesseV)
m_gv = mean(gv); s_gv = sqrt(mean((gv - m_gv)^2))
ggplot(tibble(x = gv), aes(x = x, y = "")) +
  geom_vline(xintercept = m_gv + c(-1, 1) * s_gv, colour = "#C0392B", linewidth = 1.5, alpha = 0.4) +
  geom_vline(xintercept = m_gv, colour = "#2E8B57", linewidth = 1.5, alpha = 0.6) +
  geom_jitter(alpha = 0.15, size = 0.5, height = 0.3) +
  labs(x = "Größe des Vaters (cm)", y = NULL) + theme_minimal()
mean(abs(gv - m_gv) < s_gv)

# ---- Lage und Streuung mit Taschenrechner und R ----
# Skriptabschnitt: Lage und Streuung mit Taschenrechner und R.
# Die empirische Standardabweichung verwendet den Nenner n.
# sd() berechnet die Standardabweichung mit Nenner n - 1.
# var() berechnet die Varianz mit Nenner n - 1.
# select() wählt Spalten aus und kann sie dabei umbenennen.
# drop_na() entfernt Zeilen mit fehlenden Angaben in den ausgewählten Spalten.
# summarise() verdichtet Daten zu Kennzahlen.
# across() wendet dieselbe Berechnung auf mehrere Spalten an.
# everything() wählt alle Spalten aus.
# list() bündelt mehrere Objekte, hier mehrere Berechnungsvorschriften.
# pivot_longer() fasst mehrere Spalten in einem längeren Tabellenformat zusammen.
# gt() bereitet eine Datentabelle für die Darstellung auf.
# fmt_number() formatiert Zahlen; min_sep_threshold = 2 gruppiert erst ab fünf Stellen.
# where() wählt Spalten anhand einer Eigenschaft wie is.numeric aus.
# tab_options() legt hier horizontale Rahmenlinien im Booktabs-Stil fest.
sqrt(mean((x_bsp - mean(x_bsp))^2))
# sd() und var() verwenden dagegen den Nenner n - 1.
sd(x_bsp)
var(x_bsp)
Umfrage %>%
  select(Alter, AlterV, AlterM, Geschwister, AnzSchuhe, AusgSchuhe) %>%
  drop_na() %>%
  summarise(across(everything(), list(
    `arithm. Mittel`        = ~ mean(.x),
    Median                  = ~ median(.x),
    `mittl. quadr. Abw.`    = ~ mean((.x - mean(.x))^2),
    Standardabweichung      = ~ sqrt(mean((.x - mean(.x))^2)),
    Variationskoeffizient   = ~ sqrt(mean((.x - mean(.x))^2)) / mean(.x)
  ))) %>%
  pivot_longer(everything(), names_to = c(".value", "Kennzahl"), names_sep = "_") %>%
  gt() %>%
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

# ---- Großbestellungen einer Bäckerei ----
# Skriptabschnitt: Großbestellungen einer Bäckerei.
# Eine passende Urliste aus der Lösung prüfen.
# max() liefert den größten Wert.
# min() liefert den kleinsten Wert.
urliste_bk = c(2, 2, 2, 3, 3, 8, 9, 9, 10)
c(Summe = sum(urliste_bk), Median = median(urliste_bk),
  Spannweite = max(urliste_bk) - min(urliste_bk))
# Die zweite Urliste in Häufigkeiten und Sektorwinkel umrechnen.
x_bk = c(2, 2, 3, 3, 3, 4, 5, 8, 8, 10)
tab_bk = tibble(x = x_bk) %>% count(x, name = "h") %>%
  mutate(f = h / sum(h), Winkel = 360 * f)
tab_bk
# Ein Kreisdiagramm und die Verteilungsfunktion vergleichen.
ggplot(tab_bk, aes(x = "", y = h, fill = factor(x))) +
  geom_col(width = 1, colour = "white") + coord_polar(theta = "y") +
  labs(fill = "Bestellungen") + theme_void()
tibble(x = x_bk) %>% ggplot(aes(x)) +
  stat_ecdf(geom = "step") + theme_minimal()

# ---- Lageparameter und Histogramm ----
# Skriptabschnitt: Lageparameter und Histogramm.
x_lp = rep(c(1, 2, 3, 4, 7), times = c(4, 4, 6, 4, 2))
mqa_lp = mean((x_lp - mean(x_lp))^2)
hk_lp = c(sum(x_lp < 3), sum(x_lp >= 3 & x_lp < 4), sum(x_lp >= 4))
hoehe_lp = hk_lp / 20 / c(3, 1, 3)
c(Mittel = mean(x_lp), Median = median(x_lp), Varianz = mqa_lp)
hoehe_lp
tibble(x = x_lp) %>%
  ggplot(aes(x, y = after_stat(density))) +
  geom_histogram(breaks = c(0, 3, 4, 7), closed = "left",
                 colour = "grey30", fill = "#3A6EA5", alpha = 0.7) +
  labs(y = "Höhe") + theme_minimal()

# ---- Bierkonsum ----
# Skriptabschnitt: Bierkonsum.
x = c(3, 10, 1, 2, 3, 0, 2, 1, 0, 3)
c(Median = median(x), Mittel = mean(x), SP = max(x) - min(x),
  s2 = mean((x - mean(x))^2), s = sqrt(mean((x - mean(x))^2)),
  V = sqrt(mean((x - mean(x))^2)) / mean(x))

# ---- Körpergröße von Fußballspielern ----
# Skriptabschnitt: Körpergröße von Fußballspielern.
# head() zeigt die ersten Elemente oder Zeilen.
# tail() wählt die letzten Elemente eines Vektors aus.
# diff() berechnet Differenzen benachbarter Werte.
# geom_rect() zeichnet Rechtecke aus ihren Grenzen.
grenzen_fb = c(150, 160, 170, 175, 180, 190, 210)
h_fb = c(5, 35, 47, 38, 101, 27)
n_fb = sum(h_fb)
m_fb = (head(grenzen_fb, -1) + tail(grenzen_fb, -1)) / 2
b_fb = diff(grenzen_fb)
hoehe_fb = h_fb / (n_fb * b_fb)
x_fb = rep(m_fb, h_fb)
mittel_fb = mean(x_fb)
median_fb = median(x_fb)
s_fb = sqrt(mean((x_fb - mittel_fb)^2))
H_fb = cumsum(h_fb)
# Klassenmitten liefern nur Näherungen für Lage und Streuung.
c(Mittel = mittel_fb, Median = median_fb, Standardabweichung = s_fb)
tibble(links = head(grenzen_fb, -1), rechts = tail(grenzen_fb, -1), hoehe = hoehe_fb) %>%
  ggplot() +
  geom_rect(aes(xmin = links, xmax = rechts, ymin = 0, ymax = hoehe),
            colour = "grey30", fill = "#3A6EA5", alpha = 0.7) +
  scale_x_continuous(breaks = grenzen_fb) +
  labs(x = "Körpergröße (cm)", y = "Höhe") + theme_minimal()

# ---- Gewichtszunahme an Weihnachten ----
# Skriptabschnitt: Gewichtszunahme an Weihnachten.
x_wn = c(-1, 1, 1, 1.5, 2, 2, 2, 2, 2, 6)
m_wn = mean(x_wn); s2_wn = mean((x_wn - m_wn)^2)
c(Mittel = m_wn, Varianz = s2_wn, Median = median(x_wn))
tibble(x = x_wn) %>% ggplot(aes(x)) +
  stat_ecdf(geom = "step") + labs(x = "Gewichtszunahme (kg)") + theme_minimal()

# ---- Boxplots ----
# Skriptabschnitt: Boxplots.
# geom_boxplot() verwendet standardmäßig Quantile vom Typ 7; unten wird Typ 2 ausdrücklich berechnet.
# geom_boxplot() zeichnet einen Boxplot; ohne eigene Kennzahlen nutzt es Quantile vom Typ 7.
# theme() passt einzelne Gestaltungselemente einer Grafik an.
# Für diesen Boxplot nur vollständige Größen- und Geschlechtsangaben verwenden.
Umfrage %>%
  drop_na(Groesse, Geschlecht) %>%
  ggplot(aes(x = Groesse, y = Geschlecht, fill = Geschlecht)) +
  geom_boxplot(alpha = 0.5) +
  scale_fill_manual(values = c(Frau = "#E07B39", Mann = "#3A6EA5")) +
  labs(x = "Körpergröße (cm)", y = NULL) +
  theme_minimal() + theme(legend.position = "none")

# ---- Verteilungsfunktion, Quantile und Boxplot ----
# Skriptabschnitt: Verteilungsfunktion, Quantile und Boxplot.
# geom_point() zeichnet einzelne Beobachtungen als Punkte.
# coord_flip() vertauscht die dargestellten Achsen.
x = c(1, 2, 1, 2, 10, 10, 20, 1, 2, 1)
p = c(0.2, 0.25, 0.4, 0.5, 0.6, 0.75, 0.99)
quantile(x, probs = p, type = 2)
# Den Boxplot nach Typ 2 ohne Eingriff in ggplot2 aufbauen.
q = quantile(x, c(0.25, 0.5, 0.75), type = 2)
iqr = q[3] - q[1]
unterer_zaun = q[1] - 1.5 * iqr
oberer_zaun = q[3] + 1.5 * iqr
innen = x[x >= unterer_zaun & x <= oberer_zaun]
box = tibble(Gruppe = "Beispiel", unten = min(innen), q1 = q[1],
             median = q[2], q3 = q[3], oben = max(innen))
ggplot(box, aes(x = Gruppe, ymin = unten, lower = q1,
                middle = median, upper = q3, ymax = oben)) +
  geom_boxplot(stat = "identity", fill = "#3A6EA5", alpha = 0.4) +
  geom_point(data = tibble(Gruppe = "Beispiel", Wert = x[x < unterer_zaun | x > oberer_zaun]),
             aes(x = Gruppe, y = Wert), inherit.aes = FALSE) +
  coord_flip() + labs(x = NULL, y = "Wert") + theme_minimal()
# Dieselbe Urliste als empirische Verteilungsfunktion betrachten.
tibble(x = x) %>% ggplot(aes(x)) + stat_ecdf(geom = "step") + theme_minimal()

# ---- Grafiken mit ggplot2 ----
# Skriptabschnitt: Grafiken mit ggplot2.
d.Umfrage = import("daten/Umfrage_THA_2026_03.xlsx")
meine.Grafik = d.Umfrage %>%
  filter(Groesse > 100) %>%
  drop_na(GroesseV, GroesseM) %>%
  mutate(Durchschnitt.Eltern = 0.5 * (GroesseV + GroesseM)) %>%
  ggplot(aes(x = Durchschnitt.Eltern, y = Groesse, colour = Geschlecht))

# Zunächst die unveränderten Punkte zeichnen.
meine.Grafik + geom_point()

# ggtitle() setzt Titel und optional Untertitel einer Grafik.
# xlab() setzt die Beschriftung der x-Achse.
# ylab() setzt die Beschriftung der y-Achse.
# theme_bw() wählt eine Gestaltung mit weißem Hintergrund und Rahmen.
# scale_color_brewer() verwendet eine vorgegebene Farbpalette.
meine.Grafik +
  geom_jitter(size = 1.6, width = 0.8, alpha = 0.3) +
  ggtitle("Körpergröße", "Eltern/Kind") +
  xlab("Durchschnittsgröße von Vater und Mutter") +
  ylab("Größe des Kinds") +
  theme_bw() +
  scale_color_brewer(palette = "Set1")

# Die Schuhausgaben nach Studiengang und Geschlecht vergleichen.
d.Umfrage %>%
  select(AusgSchuhe, Geschlecht, Studiengang) %>%
  filter(!(Studiengang %in% c("ET", "MB", "WP"))) %>%
  filter(AusgSchuhe < 1000) %>%
  drop_na() %>%
  ggplot(aes(x = Studiengang, y = AusgSchuhe, fill = Geschlecht)) +
  geom_boxplot(alpha = 0.5) +
  ylab("Ausgaben für Schuhe") +
  theme_bw()

# facet_wrap() teilt eine Grafik nach Gruppen in Teilgrafiken auf.
# vars() benennt die Merkmale für Teilgrafiken.
d.Umfrage %>%
  select(AusgSchuhe, Geschlecht, Studiengang) %>%
  filter(!(Studiengang %in% c("ET", "MB", "WP"))) %>%
  filter(AusgSchuhe < 1000) %>%
  drop_na() %>%
  ggplot(aes(x = Studiengang, y = AusgSchuhe, fill = Studiengang)) +
  geom_boxplot(alpha = 0.5) +
  ylab("Ausgaben für Schuhe") +
  theme_bw() +
  facet_wrap(vars(Geschlecht))
