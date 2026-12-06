#!/usr/bin/env bash
# Führt alle Beispielskripte aus und rendert alle Quarto-Beispiele.
# Aufruf im Container aus dem Projektordner:  bash tests/alle_pruefen.sh
set -u
cd "$(dirname "$0")/.." || exit 1
fehler=0
log=$(mktemp -d)

echo "== Werkzeuge"
R --version | head -1
quarto --version
quarto typst --version 2>/dev/null | head -1
agy --version 2>/dev/null || echo "agy: nicht gefunden"

echo "== R-Skripte"
for f in beispiele/*.R; do
  if Rscript "$f" > "$log/$(basename "$f").log" 2>&1; then
    echo "OK      $f"
  else
    echo "FEHLER  $f  (Ende des Protokolls:)"; tail -15 "$log/$(basename "$f").log"; fehler=$((fehler+1))
  fi
done
rm -f Rplots.pdf

echo "== Quarto"
for f in quarto/*.qmd; do
  if quarto render "$f" > "$log/$(basename "$f").log" 2>&1; then
    echo "OK      $f"
  else
    echo "FEHLER  $f  (Ende des Protokolls:)"; tail -15 "$log/$(basename "$f").log"; fehler=$((fehler+1))
  fi
done
ls quarto/*.html quarto/*.pdf 2>/dev/null

echo "== Ergebnis: $fehler Fehler"
exit $fehler
