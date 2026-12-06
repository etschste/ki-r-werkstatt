#!/usr/bin/env bash
# Startet den KI-Agenten agy im Projektordner.
# Voreinstellung: Modell Gemini 4 Hydrogen mit Denkstufe "low" (spart Kontingent).
# Umschalten in agy: /model bzw. /effort
cd "${PROJEKT:-/workspaces/ki-r-werkstatt}" 2>/dev/null || cd "$(dirname "$0")"
# Marke: agy läuft in diesem Containerstart bereits (verhindert Doppelstart)
mkdir -p /tmp/.ki-gestartet
exec agy --model gemini-4-hydrogen --effort low "$@"
