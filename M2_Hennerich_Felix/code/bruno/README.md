# GridVault - Bruno Collection

Bereitete HTTP-Requests fuer alle geplanten Endpunkte (Stand: Milestone 2).
Nur `GET /health` ist live - alle anderen Requests matchen bereits die
Router-Stubs und werden mit den Milestones M4-M9 aktiv.

## Benutzung

1. Bruno oeffnen: **Collections -> Open Collection** -> diesen Ordner
   `bruno/` auswaehlen (kein Import, kein Kopieren noetig).
2. Oben rechts die Environment **Localhost** aktivieren.
3. Server starten: `uv run gridvault` (bzw. `uv run uvicorn
   gridvault.main:app --reload`) im Projektverzeichnis.

## Ablauf fuer B4-Tests (wenn M4-M9 implementiert sind)

- **T1**: `login_wrong_password` -> dann `login_kunde_swn` -> `whoami`.
- **T2**: `login_abrechnung_swn` -> `get_mp_billing_summary` (a),
  vorher `login_kunde_swn` -> `get_mp_own_kunde` (positivfall Kunde),
  `get_mp_other_tenant` (b, mit Abrechnungs-Session), Rollenwechsel:
  als Kunde den Analyse-Endpunkt aufrufen (c).
- **T3**: `login_netzanalyst_swn` -> `cohort_hourly_sum_n_ge_3`,
  `cohort_hourly_sum_small_cell`, `cohort_export`.
- **T4**: `login_stoerung_swn` -> `segment_read_without_grant` ->
  `create_approval_request` -> `login_leitstelle_swn` ->
  `list_open_requests` -> `grant_approval` (die erzeugte request_id wird
  per Post-Response-Script automatisch in `approvalRequestId`
  geschrieben) -> als Stoerungsdienst wieder einloggen ->
  `segment_read_in_segment` -> URL auf andere PLZ aendern -> nach
  Ablauf erneut.

## Sessions / Cookies

Der Login setzt ein HttpOnly-Session-Cookie. Bruno haelt Cookies im
Cookie-Jar pro Domain vor - nach `login_*` automatisch aktiv.
Zum Rollenwechsel: vorher `logout` senden (endet die Session sauber)
oder den Cookie-Jar leeren, dann mit dem naechsten Nutzer einloggen.

## Environment `Localhost.bru`

Enthaelt baseUrl, Testnutzer + Passwoerter, Zaehlpunkt-IDs und PLZ-Werte.
Die Werte sind der kanonische Testdatensatz, den
`scripts/generate_testdata.py` (M3) exakt so erzeugt - Passwoerter stehen
dann auch im README (A9).
