# GridVault

Backend für den Data-Security Programmentwurf (M2, Teil A): lokale HTTP-API

## Voraussetzungen

- Python 3.12+
- [uv](https://docs.astral.sh/uv/)

## Setup

```bash
uv sync                                    # Abhängigkeiten installieren
cp .env.example .env                       # lokale Konfiguration
```

## Testdaten generieren

Erzeugt Master-Keys (`keys/`, `hmac_keys/`) und den Testdatensatz
(2 Stadtwerke, 6 Benutzer, 8 Zählpunkte). Idempotent – setzt alle Tabellen neu auf:

```bash
uv run python scripts/generate_testdata.py
```

## FastAPI starten

```bash
uv run fastapi dev
```

Die API läuft dann unter <http://127.0.0.1:8000> (Swagger UI: `/docs`).

## Tests ausführen

Jeder B4-Test ist ein eigenständiges Skript in `test/` (läuft in-process, vorher Testdaten generieren). Exit-Code 0 = alle Checks bestanden:

```bash
uv run python test/t1_login.py
uv run python test/t2_abrechnung.py
uv run python test/t3_kohorte.py
uv run python test/t4_freigabe.py
uv run python test/t5_chiffrat_swap.py
uv run python test/t6_audit_kette.py

uv run python test/tA2_bonus.py
```
