# KI-R-Werkstatt

Arbeitsumgebung für die Datenanalyse mit **R**, **Quarto** und dem KI-Agenten **agy** (Antigravity CLI) - Begleitmaterial zur Vorlesung Wirtschaftsmathematik/Datenanalyse (WING) an der TH Augsburg.

**Die ausführliche Anleitung (Installation unter Windows und macOS, erste Schritte, Hilfe bei Problemen) steht im Skript im Anhang "KI-R-Werkstatt".**

## Kurzstart

1. Docker Desktop und Visual Studio Code mit der Erweiterung *Dev Containers* installieren.
2. Oben auf **Code > Download ZIP** klicken, die ZIP-Datei entpacken.
3. Den entpackten Ordner in VS Code öffnen und *Reopen in Container* wählen.
4. Neues Terminal öffnen (Strg+Umschalt+ö, Mac: Ctrl+Umschalt+`): Dort startet der KI-Agent agy; mit dem THA-Konto anmelden.

Ohne Docker (auch iPad/Android): **Code > Codespaces > Create codespace on main**.

## Inhalt

| Ordner | Inhalt |
|---|---|
| `daten/` | Datensätze aus dem Skript |
| `beispiele/` | R-Skripte zu den Kapiteln |
| `quarto/` | Beispieldokumente (HTML und PDF über Typst) |
| `meine-arbeit/` | Ihre eigenen Dateien |
| `.devcontainer/` | Bauplan des Containers |
| `AGENTS.md` | Regeln für den KI-Agenten |

Hinweis: Was Sie dem KI-Agenten geben, wird an Google übertragen. Keine personenbezogenen oder vertraulichen Daten verwenden.
