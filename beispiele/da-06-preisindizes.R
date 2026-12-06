# da-06-preisindizes.R
# Zweck: Lehrcode, Beispiele und Übungslösungen zu Kapitel 06 nachvollziehen.
# Quelle: chaps-deskriptiv/wima-da-06-preisindizes.qmd
# Benötigte Daten: Keine Dateien; Preise und Mengen stehen direkt im Code.
# Ausführen mit Arbeitsverzeichnis = Repo-Wurzel, z.B. Rscript beispiele/da-06-preisindizes.R

# ---- Pakete und Ausgabe ----
# p_load() lädt die Pakete; install = FALSE verhindert eine Installation.
pacman::p_load(tidyverse, install = FALSE, update = FALSE)
# options() steuert die Konsolenausgabe; gerechnet wird mit voller Genauigkeit.
options(digits = 4, pillar.sigfig = 4, OutDec = ".", scipen = 999)
# number_options() setzt den Dezimalpunkt und unterdrückt Trenner an kleinen Achsenwerten.
scales::number_options(decimal.mark = ".", big.mark = "")

# ---- Beispiel: Kartoffeln und Kaffee ----
# Skriptabschnitt: Beispiel: Kartoffeln und Kaffee; Preismesszahl und Notation.
# c() fasst Preise und Mengen beider Güter zu Vektoren zusammen.
p0 = c(0.04, 3.00)
q0 = c(3.58, 0.25)
pt = c(1.50, 1.20)
qt = c(1.25, 1.31)
# Die Preismesszahl vergleicht den neuen mit dem alten Preis jedes Guts.
pt / p0

# ---- Laspeyres und Paasche ----
# Skriptabschnitt: Laspeyres und Paasche.
# sum() addiert die Einzelkosten; jeweils derselbe Warenkorb steht im Zähler und Nenner.
L = sum(pt * q0) / sum(p0 * q0)
P = sum(pt * qt) / sum(p0 * qt)
c(Laspeyres = L, Paasche = P)

# ---- Weitere Preisindizes ----
# Skriptabschnitt: Weitere Preisindizes.
# sqrt() zieht die Quadratwurzel für das geometrische Mittel nach Fisher.
q_lowe = (q0 + qt) / 2
c(Fisher = sqrt(L * P),
  MarshallEdgeworth = sum(pt * (q0 + qt)) / sum(p0 * (q0 + qt)),
  Lowe = sum(pt * q_lowe) / sum(p0 * q_lowe))

# ---- Preisindizes für zwei Güter ----
# Skriptabschnitt: Preisindizes für zwei Güter.
# Zeilen stehen für Güter, Spalten für die fünf Zeitpunkte.
# rbind() hängt Tabellen oder Vektoren zeilenweise aneinander.
# rowMeans() berechnet den Mittelwert jeder Zeile.
# range() liefert den kleinsten und den größten Wert.
p_pi = rbind(c(2.5, 3, 2, 3.5, 4), c(3, 2, 4, 4, 3))
q_pi = rbind(c(5, 4, 6, 3, 2), c(6, 10, 5, 4, 10))
# Basis ist Zeitpunkt 1, Bericht ist Zeitpunkt 5.
L_pi = sum(p_pi[, 5] * q_pi[, 1]) / sum(p_pi[, 1] * q_pi[, 1])
P_pi = sum(p_pi[, 5] * q_pi[, 5]) / sum(p_pi[, 1] * q_pi[, 5])
q_me = q_pi[, 1] + q_pi[, 5]
ME_pi = sum(p_pi[, 5] * q_me) / sum(p_pi[, 1] * q_me)
qm_pi = rowMeans(q_pi)
LO_pi = sum(p_pi[, 5] * qm_pi) / sum(p_pi[, 1] * qm_pi)
c(Laspeyres = L_pi, Paasche = P_pi, Fisher = sqrt(L_pi * P_pi),
  MarshallEdgeworth = ME_pi, Lowe = LO_pi)
# Der Laspeyres-Index liegt zwischen den Preismesszahlen.
range(p_pi[, 5] / p_pi[, 1])

# ---- Preisindizes und Inflation ----
# Skriptabschnitt: Preisindizes und Inflation.
# Für das historische Rechenbeispiel das Berichtsjahr ausdrücklich festlegen.
# Die Preise sind Lehrdaten aus dem Skript, keine aktuelle Preiserhebung.
berichtsjahr = 2026
n_jahre = berichtsjahr - 1950
c(Gesamte_Preissteigerung_Prozent = 100 * (L - 1),
  Jaehrliche_Preissteigerung_Prozent = 100 * (L^(1 / n_jahre) - 1))

# ---- Preisindex und Regression ----
# Skriptabschnitt: Preisindex und Regression.
# lm() schätzt ein lineares Regressionsmodell mit der angegebenen Formel.
# coef() entnimmt die geschätzten Modellkoeffizienten.
# predict() berechnet Modellvorhersagen für neue Merkmalswerte.
# data.frame() verbindet gleich lange Vektoren zu einer Tabelle.
x = c(2, 2, 3, 3, 5)
y = c(4, 5, 8, 7, 8)
modell = lm(y ~ x)
coef(modell)
predict(modell, newdata = data.frame(x = 6))
# Alle Laspeyres-Indizes lassen sich mit dem Basiswarenkorb berechnen.
(x * 9 + y * 8) / (x[1] * 9 + y[1] * 8)
# Nur für Zeitpunkt 4 ist zusätzlich der aktuelle Warenkorb bekannt.
(x[4] * 12 + y[4] * 9) / (x[1] * 12 + y[1] * 9)
# Die Prognose bei x = 6 liegt außerhalb der beobachteten Preise von 2 bis 5.
range(x)
