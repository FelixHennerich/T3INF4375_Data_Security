# GridVault

Backend für den Data-Security Programmentwurf (M2, Teil A): lokale HTTP-API (FastAPI, SQLite). Läuft komplett offline.

## Voraussetzungen

- Python 3.12+
- [uv](https://docs.astral.sh/uv/)

## Installation & Start

```bash
uv sync                                    # Abhängigkeiten installieren
cp .env.example .env                       # lokale Konfiguration
uv run python scripts/generate_testdata.py # Schlüssel + Testdaten erzeugen
uv run fastapi dev                         # API starten (http://127.0.0.1:8000, Swagger UI: /docs)
```

## Testdaten-Generator

`uv run python scripts/generate_testdata.py` legt fehlende Master-Keys (`keys/`, `hmac_keys/`) an und erzeugt den Datensatz: 2 Stadtwerke, 6 Benutzer (alle 5 Rollen), 8 Zählpunkte (4 je Stadtwerk) mit je 24 Stundenwerten als AES-256-GCM-Chiffrate. Idempotent – setzt alle Tabellen neu auf und verifiziert, dass Chiffrate nur unter dem eigenen Mandantenschlüssel entschlüsselbar sind.

## Testnutzer und Passwörter

| Nutzer            | Passwort               | Stadtwerk | Rolle                     |
| ----------------- | ---------------------- | --------- | ------------------------- |
| `kunde_swn`       | `Kunde-SWN-2026`       | SWN       | Kunde (Zählpunkt SWN-001) |
| `abrechnung_swn`  | `Abrechnung-SWN-2026`  | SWN       | Abrechnung                |
| `netzanalyst_swn` | `Netzanalyst-SWN-2026` | SWN       | Netzanalyst               |
| `stoerung_swn`    | `Stoerung-SWN-2026`    | SWN       | Störungsdienst            |
| `leitstelle_swn`  | `Leitstelle-SWN-2026`  | SWN       | Leitstelle                |
| `kunde_swb`       | `Kunde-SWB-2026`       | SWB       | Kunde (Zählpunkt SWB-001) |

## Tests (B4, T1–T6) reproduzieren

Jeder Test ist ein eigenständiges Skript in `test/` (läuft in-process, vorher Testdaten generieren). Exit-Code 0 = bestanden:

```bash
uv run python test/t1_login.py          # T1: Login falsch/korrekt, keine Nutzer-Enumeration
uv run python test/t2_abrechnung.py     # T2: Abrechnung eigener/fremder Mandant, Rollenwechsel
uv run python test/t3_kohorte.py        # T3: Kleinzellenschutz (n<k) und Export mit Pseudonymen
uv run python test/t4_freigabe.py      # T4: Störungsfreigabe-Kette inkl. Segment/Ablauf
uv run python test/t5_chiffrat_swap.py  # T5: vertauschte Chiffrate -> Integritätsverletzung
uv run python test/t6_audit_kette.py    # T6: gelöschter Eintrag / abgeschnittenes Ende

uv run python test/tA2_bonus.py         # A2-Bonus: Crypto-Shredding inkl. Backup-Restore
```

## Audit-Trail prüfen

`scripts/verify_audit.py` läuft ohne Login und unabhängig von der Anwendung. Es prüft die Hash-Kette von `audit_trail.log` vollständig und gleicht den letzten Eintrag mit dem externen Anker (`audit_anchor/`) ab – Exit-Code 0 = Kette und Anker intakt, 1 = Manipulation erkannt:

```bash
uv run python scripts/verify_audit.py
```

## Backup-Wiederherstellung (A6)

`scripts/backup_restore_simulation.py` demonstriert Löschlauf, Backup-Restore und erneutes Löschen (Chiffrate bleiben ohne vernichteten Datenschlüssel unlesbar):

```bash
uv run python scripts/backup_restore_simulation.py
```

## Bruno-Tests

Im Repository ist außerdem noch der `bruno/`Ordner aufzufinden. In diesem Ordner ist eine Bruno-Constellation mit einer Reihe an POST/GET/DELETE Anfragen um die API zu testen. Dafür ist die Open-Source Software "Bruno" Notwendig.

> Diese Tests sind etwas anschaulicher als die Python Testskripte, da man genau nachvollziehen kann was passiert.
