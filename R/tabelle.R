# tabelle(): schlichte Tabelle im Booktabs-Stil mit dem Paket tinytable
#
# Einbinden am Anfang eines Skripts (Arbeitsverzeichnis = Projektordner):
#   source("R/tabelle.R")
# In einem Quarto-Dokument im Ordner quarto/:
#   source("../R/tabelle.R")
#
# Was die Funktion macht:
# - Linien nur waagrecht: dick über dem Kopf und unter der letzten Zeile,
#   dünn unter dem Kopf (Booktabs-Stil), keine senkrechten Linien
# - Zahlen mit vier gültigen Ziffern und Dezimalpunkt
# - schmales Leerzeichen als Tausendertrenner, aber nur in Spalten,
#   in denen eine Zahl ab 10 000 vorkommt
# - Zahlenspalten rechtsbündig, Textspalten linksbündig, Spaltenköpfe zentriert
#
# Beispiel:
#   mtcars[1:5, 1:4] |> tabelle(caption = "Die ersten fünf Autos")
#   Spaltengruppe über den Spalten 1 bis 3:
#   mtcars[1:5, 1:4] |> tabelle(gruppen = list("Motor" = 1:3))
# Weitere Möglichkeiten von tinytable (Spaltengruppen, Farben, ...):
#   https://vincentarelbundock.github.io/tinytable/

pacman::p_load(tinytable, install = FALSE, update = FALSE)

tabelle = function(x, ziffern = 4, gruppen = NULL, ...) {
  x = as.data.frame(x)
  # Welche Spalten enthalten Zahlen? Welche davon Werte ab 10 000?
  zahl  = which(vapply(x, is.numeric, logical(1)))
  gross = zahl[vapply(x[zahl], function(s) any(abs(s) >= 10000, na.rm = TRUE), logical(1))]
  klein = setdiff(zahl, gross)

  # tt() erstellt die Tabelle; ... reicht z.B. caption = "..." weiter.
  t = tt(x, ...)
  # format_tt() formatiert die Zahlen: vier gültige Ziffern, Dezimalpunkt.
  if (length(klein)) t = format_tt(t, j = klein, digits = ziffern, num_fmt = "significant",
                                   num_mark_dec = ".", num_mark_big = "")
  if (length(gross)) t = format_tt(t, j = gross, digits = ziffern, num_fmt = "significant",
                                   num_mark_dec = ".", num_mark_big = "\U202F")
  # style_tt() richtet aus und setzt die Linien.
  text = setdiff(seq_along(x), zahl)
  if (length(text)) t = style_tt(t, j = text, align = "l")
  if (length(zahl)) t = style_tt(t, j = zahl, align = "r")
  # Kompakte Zeilen im HTML (wirkt nicht auf PDF/Typst)
  t = style_tt(t, i = -1:nrow(x), html_css = "padding-top: 2px; padding-bottom: 2px;")
  # Kein Zeilenumbruch in Köpfen, Zahlenspalten und der ersten Spalte (HTML)
  t = style_tt(t, i = -1:0, html_css = "white-space: nowrap;")
  t = style_tt(t, j = union(1, zahl), html_css = "white-space: nowrap;")
  t = style_tt(t, i = 0, align = "c")
  t = style_tt(t, i = 0, line = "b", line_width = 0.06, line_color = "black")
  t = style_tt(t, i = nrow(x), line = "b", line_width = 0.12, line_color = "black")
  # group_tt() fasst Spalten unter einer gemeinsamen Überschrift zusammen.
  # Die Gruppenzeile steht über dem Kopf und hat die Nummer -1.
  oben = 0
  if (!is.null(gruppen)) {
    t = group_tt(t, j = gruppen)
    t = style_tt(t, i = -1, align = "c")
    oben = -1
  }
  t = style_tt(t, i = oben, line = "t", line_width = 0.12, line_color = "black")
  t
}
