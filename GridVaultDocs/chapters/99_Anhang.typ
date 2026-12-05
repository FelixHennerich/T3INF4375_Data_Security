= Anhang

== KI-Deklaration

Eingesetzte KI-Werkzeuge und Verwendungszweck:

*1. Mistral Vibe (GLM 5.3): Code-Generierung und Review* \
Der komplette Quellcode von Teil A wurde KI-gestützt generiert. Architektur- und Entwurfsentscheidungen lagen bei mir, die Implementierung der Module erfolgte auf meine Vorgaben hin durch das Modell und wurde von mir geprüft, an die Aufgabenstellung angepasst und über die Tests aus B4 verifiziert. Die fertige Codebasis wurde zusätzlich KI-gestützt gegen die Aufgaben A1 bis A9 auf Lücken geprüft.

*2. DeepSeek V4.1 Flash (Mistral Hosted): Test-Generierung* \
Die B4-Tests wurden von mir als Pseudocode vorgegeben, per KI in Python-Quellcode umgesetzt und anschließend geprüft und angepasst.

*3. Mistral Large 4: Textüberarbeitung in Teil B* \
Korrektur von Grammatik, Rechtschreibung und Zeichensetzung über alle Kapitel. Eine KI-gestützte Prüfung der Ausarbeitung gegen die Aufgaben B1 bis B7 ergänzte die Eigenkontrolle. Einzelne kurze Passagen (Beispielsweise Begründungen zu T5 und T6 in B4) wurden KI-gestützt formuliert und nach Prüfung übernommen.

*4. Mistral Large 4: Datenschutzhinweise (B5.3)* \
Die PDF-Anlage wurde auf Basis von Datenschutzhinweisen mehrerer Stromanbieter KI-gestützt erstellt, geprüft und mit Aufgabenstellung und Implementierung abgeglichen.

*Verworfene Vorschläge:* Übernommen wurde nur, was den Vorgaben der Aufgabenstellung und den Vorlesungsprinzipien entspricht. Vorschläge, die beidem widersprachen (z. B. Verwahrung der Hauptschlüssel beim Anbieter statt BYOK), wurden verworfen.

== Architekturentwurf

=== Data Security

#image("../assets/archtekturentwurf/S01.png", height: 17cm)

#image("../assets/archtekturentwurf/S02.png", height: 17cm)

#image("../assets/archtekturentwurf/S03.png", height: 17cm)

#image("../assets/archtekturentwurf/S04.png", height: 17cm)

=== Data Protection

#image("../assets/archtekturentwurf/S05.png", height: 17cm)

#image("../assets/archtekturentwurf/S06.png", height: 17cm)

#image("../assets/archtekturentwurf/S07.png", height: 17cm)


#pagebreak()

#set page(flipped: true)

== Testprotokolle (B4)

== T1 Login <protocol:login>

```text
$ uv run python test/t1_login.py
B4/T1 - Login mit falschem und dann korrektem Passwort
======================================================

[1] Login mit falschem Passwort (bekannter Nutzer)
    ok   HTTP 401
    ok   kein Session-Cookie bei Ablehnung
    Antwort: {"detail":"Invalid username or password"}
[2] Login mit unbekanntem Nutzer
    ok   Antwort: {"detail":"Invalid username or password"}
[3] Login mit korrektem Passwort
    ok   Login kunde_swn -> HTTP 200
    ok   Rolle im Sitzungszustand
    ok   Stadtwerk im Sitzungszustand
    ok   Session-Cookie HttpOnly


Audit-Eintraege dieses Tests (audit_trail.log):
  seq=519 ts=2026-11-26T08:04:50+00:00 tenant=SWN user=u1 role=kunde action=login object=user result=denied reason=password_wrong
  seq=520 ts=2026-11-26T08:04:50+00:00 tenant=- user=u0 role=unknown action=login object=user result=denied reason=user_unknown
  seq=521 ts=2026-11-26T08:04:50+00:00 tenant=SWN user=u1 role=kunde action=login object=user result=success reason=credentials_ok


ERGEBNIS: B4/T1 bestanden (7/7 Pruefungen)
```

#pagebreak()

== T2 Abrechnung <protocol:abrechnung>

```text
$ uv run python test/t2_abrechnung.py
B4/T2 - Abrechnung fragt eigenen / fremden Zählpunkt ab, versucht Rollenwechsel
===============================================================================

    ok   Login abrechnung_swn -> HTTP 200
[1] (a) Zählpunkt des EIGENEN Stadtwerks (SWN-001)  ->  GET /metering-points/SWN-001
    ok   HTTP 200
    ok   Summe = 18.17 kWh
    ok   Betrag vorhanden
    ok   Lastgang maskiert
    Antwort: {"mp_id":"SWN-001","name":"Erika Mustermann","tariff":"Haushaltsstrom","consumption_sum_kwh":18.17,"amount_eur":6.36,"lastprofil":"[NICHT FREIGEGEBEN]"}
[2] (b) Zählpunkt des ANDEREN Stadtwerks (SWB-001)  ->  GET /metering-points/SWB-001
    ok   HTTP 403
    ok   Access denied
[3] (c) Netzanalysten-Aktion als Abrechnung  ->  GET /analysis/plz/71543/hourly-sum
    ok   HTTP 403
    ok   Access denied


Audit-Eintraege dieses Tests (audit_trail.log):
  seq=522 ts=2026-11-26T08:04:52+00:00 tenant=SWN user=u2 role=abrechnung action=login object=user result=success reason=credentials_ok
  seq=523 ts=2026-11-26T08:04:52+00:00 tenant=SWN user=u2 role=abrechnung action=read_metering_point object=mp:SWN-001 result=success reason=authorized
  seq=524 ts=2026-11-26T08:04:52+00:00 tenant=SWN user=u2 role=abrechnung action=read_metering_point object=mp:SWB-001 result=denied reason=tenant_mismatch
  seq=525 ts=2026-11-26T08:04:52+00:00 tenant=SWN user=u2 role=abrechnung action=read_cohort_hourly_sum object=plz:71543 result=denied reason=role_not_allowed


ERGEBNIS: B4/T2 bestanden (9/9 Pruefungen)
```

#pagebreak()


== T3 Kohorte <protocol:kohorte>

```text
$ uv run python test/t3_kohorte.py
B4/T3 - Netzanalyst: Kohorte n<3 und n>=3, Export
=================================================

    ok   Login netzanalyst_swn -> HTTP 200
[1] Kohorte mit n < 3  ->  GET /analysis/plz/71560/hourly-sum
    ok   HTTP 403
    ok   n angegeben
    ok   k angegeben
    Antwort: {"detail":"cohort too small (k-anonymity)","n":1,"k":3}
[2] Kohorte mit n >= 3  ->  GET /analysis/plz/71543/hourly-sum
    ok   HTTP 200
    ok   n = 3
    ok   24 Stundensummen
    ok   Stundensumme 07:00 = 2.4
    ok   keine Namen in der Antwort
    ok   keine Einzelwerte in der Antwort
    Stundensummen: [0.9, 0.75, 0.66, 0.6, 0.6, 0.75, 1.35, 2.4, 3.3, 2.85, 2.55, 2.7, 2.85, 2.7, 2.55, 2.4, 2.55, 3.0, 3.9, 4.35, 4.05, 3.15, 2.25, 1.35]
[3] Export fuer das Analyseverfahren  ->  POST /analysis/plz/71543/export
    ok   HTTP 200
    ok   3 Reihen
    ok   Pseudonym = 64 Hex-Zeichen
    ok   24 Stundenwerte je Reihe
    ok   keine Zählpunkt-IDs im Export
    ok   keine Namen im Export
    Pseudonyme: ['260a7d8b5f09c7a2...', '89b766aee9e8c063...', '3c71615e7e5678dd...']


Audit-Eintraege dieses Tests (audit_trail.log):
  seq=526 ts=2026-11-26T08:04:54+00:00 tenant=SWN user=u3 role=netzanalyst action=login object=user result=success reason=credentials_ok
  seq=527 ts=2026-11-26T08:04:54+00:00 tenant=SWN user=u3 role=netzanalyst action=read_cohort_hourly_sum object=plz:71560 result=denied reason=cohort_too_small
  seq=528 ts=2026-11-26T08:04:54+00:00 tenant=SWN user=u3 role=netzanalyst action=read_cohort_hourly_sum object=plz:71543 result=success reason=authorized
  seq=529 ts=2026-11-26T08:04:54+00:00 tenant=SWN user=u3 role=netzanalyst action=export_cohort object=plz:71543 result=success reason=authorized


ERGEBNIS: B4/T3 bestanden (16/16 Pruefungen)
```

#pagebreak()


== T4 Freigabe <protocol:freigabe>

```text
$ uv run python test/t4_freigabe.py
B4/T4 - Störungsdienst-Freigabekette inkl. ausserhalb/abgelaufen
================================================================

[1] ohne Freigabe  ->  GET /outages/plz/71543/metering-points
    ok   Login stoerung_swn -> HTTP 200
    ok   HTTP 403
    ok   generische Meldung
[2] Anfrage fuer das Segment stellen  ->  POST /outages/approval-requests
    ok   HTTP 200 - Anfrage offen
    Antwort: {"request_id":1,"state":"offen","plz":"71543","ticket_number":"T-2026-4242"}
    ok   Login leitstelle_swn -> HTTP 200
[3] Leitstelle sieht offene Anfrage  ->  GET /outages/approval-requests
    ok   Anfrage mit Ticket + Begründung sichtbar (Vier-Augen-Sicht)
    Ticket: T-2026-4242  PLZ: 71543
    Begruendung: Gemeldeter Spannungsabfall im Netzsegment, Pruefung vor Ort erforderlich.
[4] Freigabe durch die Leitstelle  ->  POST /outages/approval-requests/1/grant
    ok   HTTP 200 - genehmigt (30 Min. Gueltigkeit)
    Antwort: {"request_id":1,"state":"genehmigt","plz":"71543","ticket_number":"T-2026-4242","valid_until":"2026-11-26T08:34:56.551718"}
    ok   Login stoerung_swn -> HTTP 200
[5] Zugriff IM freigegebenen Segment  ->  GET /outages/plz/71543/metering-points
    ok   HTTP 200
    ok   3 Zählpunkte im Segment
    ok   Wert sichtbar, Name maskiert
    Zählpunkte: ['SWN-001', 'SWN-002', 'SWN-003']
    Name: [HIDDEN]  letzter Wert: {'timestamp': '2026-10-01T23:00:00', 'kwh': 0.45}
[6] Zugriff AUSSERHALB des Segments (PLZ 71560)
    ok   HTTP 403
[7] Zugriff nach Ablauf der Freigabe (Gueltigkeit verkuerzt)
    (Gueltigkeitsfenster im Ticket direkt in die Vergangenheit gezogen)
    ok   HTTP 403


Audit-Eintraege dieses Tests (audit_trail.log):
  seq=530 ts=2026-11-26T08:04:56+00:00 tenant=SWN user=u4 role=stoerungsdienst action=login object=user result=success reason=credentials_ok
  seq=531 ts=2026-11-26T08:04:56+00:00 tenant=SWN user=u4 role=stoerungsdienst action=read_outage_segment object=plz:71543 result=denied reason=no_valid_grant
  seq=532 ts=2026-11-26T08:04:56+00:00 tenant=SWN user=u4 role=stoerungsdienst action=request_outage_access object=ticket:T-2026-4242 result=success reason=request_created
  seq=533 ts=2026-11-26T08:04:56+00:00 tenant=SWN user=u4 role=stoerungsdienst action=logout object=session result=success reason=user_logout
  seq=534 ts=2026-11-26T08:04:56+00:00 tenant=SWN user=u5 role=leitstelle action=login object=user result=success reason=credentials_ok
  seq=535 ts=2026-11-26T08:04:56+00:00 tenant=SWN user=u5 role=leitstelle action=list_outage_requests object=outage_list result=success reason=authorized
  seq=536 ts=2026-11-26T08:04:56+00:00 tenant=SWN user=u5 role=leitstelle action=grant_outage_access object=ticket:T-2026-4242 result=success reason=grant_issued
  seq=537 ts=2026-11-26T08:04:56+00:00 tenant=SWN user=u5 role=leitstelle action=logout object=session result=success reason=user_logout
  seq=538 ts=2026-11-26T08:04:56+00:00 tenant=SWN user=u4 role=stoerungsdienst action=login object=user result=success reason=credentials_ok
  seq=539 ts=2026-11-26T08:04:56+00:00 tenant=SWN user=u4 role=stoerungsdienst action=read_outage_segment object=plz:71543 result=success reason=authorized
  seq=540 ts=2026-11-26T08:04:56+00:00 tenant=SWN user=u4 role=stoerungsdienst action=read_outage_segment object=plz:71560 result=denied reason=no_valid_grant
  seq=541 ts=2026-11-26T08:04:56+00:00 tenant=SWN user=u4 role=stoerungsdienst action=read_outage_segment object=plz:71543 result=denied reason=grant_expired


ERGEBNIS: B4/T4 bestanden (13/13 Pruefungen)
```

#pagebreak()


== T5 Chiffrat-Swap <protocol:chiffre>

```text
$ uv run python test/t5_chiffrat_swap.py
B4/T5 - Integritätstest: vertauschte Chiffrate desselben Zählpunkts
===================================================================

    ok   Login abrechnung_swn -> HTTP 200
[1] Angreifer: zwei gueltige Chiffrate direkt in der DB vertauschen
    ok   Vertauschung durchgeführt (07:00 <-> 08:00)
[2] Zählpunkt als Abrechnung lesen  ->  GET /metering-points/SWN-001
    ok   HTTP 409 Integritätsverletzung
    ok   Zählpunkt in der Meldung
    ok   Zeitstempel in der Meldung
    Antwort: {"detail":"integrity violation: ciphertext does not match key or bound context 'SWN:SWN-001:2026-10-01T07:00:00'"}
[3] Chiffrate zuruecktauschen
    ok   Vertauschung rueckgaengig
    ok   Zählpunkt wieder lesbar


Audit-Eintraege dieses Tests (audit_trail.log):
  seq=542 ts=2026-11-26T08:04:58+00:00 tenant=SWN user=u2 role=abrechnung action=login object=user result=success reason=credentials_ok
  seq=543 ts=2026-11-26T08:04:58+00:00 tenant=SWN user=u2 role=abrechnung action=read_metering_point object=mp:SWN-001:2026-10-01T07:00:00 result=denied reason=integrity_violation
  seq=544 ts=2026-11-26T08:04:58+00:00 tenant=SWN user=u2 role=abrechnung action=read_metering_point object=mp:SWN-001 result=success reason=authorized


ERGEBNIS: B4/T5 bestanden (7/7 Pruefungen)
```


#pagebreak()

== T6 Audit-Kette <protocol:audit>

```text
$ uv run python test/t6_audit_kette.py
B4/T6 - Audit-Trail: mittleren Eintrag löschen / Ende abschneiden
=================================================================

    ok   mindestens 10 Einträge im Audit-Trail
[1] (a) mittleren Eintrag löschen  ->  Zeile 273 (seq 273) entfernt -> Pruefwerkzeug:
TAMPERING DETECTED:
  - CHAIN BREAK at line 273: prev_hash does not match the hash of the previous entry - entry with seq 273 was deleted or reordered before this line
  - SEQUENCE GAP at line 273: expected seq 273, got 274 - an entry was deleted or reordered
    ok   Pruefwerkzeug Exit-Code 1
    ok   Kettenbruch mit Zeilenangabe (Zeile 273)

[2] Eintrag zurueckspielen -> Pruefwerkzeug:
OK: chain intact, anchor matches (544 entries)
    ok   Kette wieder intakt (Exit 0)

[3] (b) letzten Eintrag abschneiden  ->  seq 544 entfernt -> Pruefwerkzeug:
    ok   Hash-Kette allein erkennt (b) NICHT
TAMPERING DETECTED:
  - TRUNCATED TAIL detected via anchor: log ends at seq 543 (line 543), but the anchor records seq 544 - 1 trailing entry was cut off. The chain alone cannot show this: the removed entries took their evidence with them; only the external anchor exposes it.
    ok   Pruefwerkzeug Exit-Code 1
    ok   abschnittenes Ende nur über den ANKER erkannt

[4] Eintrag zurueckspielen -> Pruefwerkzeug:
OK: chain intact, anchor matches (544 entries)
    ok   Kette wieder intakt (Exit 0)


Audit-Eintraege dieses Tests (audit_trail.log):
  (keine neuen Eintraege)


ERGEBNIS: B4/T6 bestanden (8/8 Pruefungen)
```
#pagebreak()

== TA2 Bonus<protocol:bonus>
```text
B4/A2-Bonus - Zwei-Stufen-Schlüssel: Schluesselzerstoerung macht Chiffrate selbst im Backup unlesbar
====================================================================================================

    ok   Datenschluessel von SWN-001 intakt (nicht leer)
    ok   SWN-001 hat Chiffrat-Zeilen (24 hourly_readings)

    ok   Login abrechnung_swn -> HTTP 200
[1] Backup der Datenbank ziehen (Kopie VOR der Schluesselzerstoerung)
    ok   Backup enthaelt Chiffrat-Zeilen (192 hourly_readings)
    Backup: backups/gridvault_backup_tA2.db
[2] Zaehlpunkt SWN-001 VOR Schluesselzerstoerung lesen  ->  GET /metering-points/SWN-001
    ok   HTTP 200 - lesbar
    ok   Summe vorhanden
    Antwort: {"mp_id":"SWN-001","name":"Erika Mustermann","tariff":"Haushaltsstrom","consumption_sum_kwh":18.17,"amount_eur":6.36,"lastprofil":"[NICHT FREIGEGEBEN]"}
    ok   Login kunde_swn -> HTTP 200
[3] Datenschluessel von SWN-001 zerstoeren (Kunden-Loeschung)  ->  DELETE /admin/metering-points/SWN-001/data-key
    ok   HTTP 200 - Schluessel zerstoert
    ok   data_key_destroyed = true
    ok   Chiffrat-Zeilen verbleiben in der DB
    ok   readable = false
    Antwort: {"mp_id":"SWN-001","data_key_destroyed":true,"ciphertext_rows_remaining":24,"readable":false}
    ok   Login abrechnung_swn -> HTTP 200
[4] Zaehlpunkt SWN-001 NACH Schluesselzerstoerung lesen  ->  GET /metering-points/SWN-001
    ok   HTTP 409 Integritaetsverletzung (Schluessel fehlt)
    ok   Meldung nennt Zaehlpunkt-Kontext
    Antwort: {"detail":"integrity violation: ciphertext does not match key or bound context 'SWN:SWN-001'"}
[5] Beweis: Backup-Datei enthaelt die Chiffrat-Zeilen weiterhin physisch
    ok   Backup: 192 Chiffrat-Zeilen vorhanden
    Backup-Datei: backups/gridvault_backup_tA2.db (192 Zeilen)
[6] Backup wiederherstellen (Simulierter Restore eines alten Backups)
    ok   Nach Restore: 192 Chiffrat-Zeilen physisch wieder da
[7] Schluessel erneut zerstoeren (Loeschanfrage besteht fort)
    ok   Login kunde_swn -> HTTP 200
    ok   HTTP 200 - Schluessel erneut zerstoert
    ok   Login abrechnung_swn -> HTTP 200
[8] Zaehlpunkt SWN-001 nach Restore+erneuter Zerstoerung lesen  ->  GET /metering-points/SWN-001
    ok   HTTP 409 - Backup kann Daten NICHT wiederherstellen
    Antwort: {"detail":"integrity violation: ciphertext does not match key or bound context 'SWN:SWN-001'"}

    [cleanup] urspruenglicher Datenschluessel wiederhergestellt, Backup geloescht


Audit-Eintraege dieses Tests (audit_trail.log):
  seq=635 ts=2026-11-30T14:21:06+00:00 tenant=SWN user=u2 role=abrechnung action=login object=user result=success reason=credentials_ok
  seq=636 ts=2026-11-30T14:21:06+00:00 tenant=SWN user=u2 role=abrechnung action=read_metering_point object=mp:SWN-001 result=success reason=authorized
  seq=637 ts=2026-11-30T14:21:06+00:00 tenant=SWN user=u2 role=abrechnung action=logout object=session result=success reason=user_logout
  seq=638 ts=2026-11-30T14:21:06+00:00 tenant=SWN user=u1 role=kunde action=login object=user result=success reason=credentials_ok
  seq=639 ts=2026-11-30T14:21:06+00:00 tenant=SWN user=u1 role=kunde action=delete_customer_data object=mp:SWN-001 result=success reason=deletion_request
  seq=640 ts=2026-11-30T14:21:06+00:00 tenant=SWN user=u1 role=kunde action=logout object=session result=success reason=user_logout
  seq=641 ts=2026-11-30T14:21:06+00:00 tenant=SWN user=u2 role=abrechnung action=login object=user result=success reason=credentials_ok
  seq=642 ts=2026-11-30T14:21:06+00:00 tenant=- user=u0 role=unknown action=logout object=session result=denied reason=session_invalid
  seq=643 ts=2026-11-30T14:21:06+00:00 tenant=SWN user=u1 role=kunde action=login object=user result=success reason=credentials_ok
  seq=644 ts=2026-11-30T14:21:06+00:00 tenant=SWN user=u1 role=kunde action=delete_customer_data object=mp:SWN-001 result=success reason=deletion_request
  seq=645 ts=2026-11-30T14:21:06+00:00 tenant=SWN user=u1 role=kunde action=logout object=session result=success reason=user_logout
  seq=646 ts=2026-11-30T14:21:06+00:00 tenant=SWN user=u2 role=abrechnung action=login object=user result=success reason=credentials_ok


ERGEBNIS: B4/A2-Bonus bestanden (20/20 Pruefungen)
```

== Löschkonzept (B6.1) <appendix:löschkonzept>

#set page(flipped: true)

#show table: set text(size: 7.5pt)
#show figure.caption: set text(size: 9pt)

#figure(
  table(
  columns: (1.0fr, 1.0fr, 0.9fr, 1.9fr, 1.4fr, 1.0fr, 1.7fr),
  stroke: 0.4pt,
  inset: (x: 4pt, y: 4pt),
  align: (x, y) => if y == 0 { center } else { left },
  table.header([Datenart], [Zweck], [Fristbeginn], [Begründete Frist bzw. Klärungsbedarf], [Löschmethode], [Verantwortlichkeit], [Umsetzung in Teil A / Produktivbetrieb]),
  [Lastgänge], [Abrechnung, Netzplanung], [Messzeitpunkt], [Konfigurierbar (bis 3650 Tage); produktiv aus EnWG-Vorgaben ableiten], [Harter DELETE im Deletion-Run. Ausnahmen möglich, werden aber dokumentiert], [Abrechnung des eigenen Stadtwerks], [Deletion-Run umgesetzt; für den Produktivbetrieb braucht es einen terminierten Cron-Job],
  [Vertrags- und Abrechnungsdaten], [Vertragserfüllung, Art. 6 Abs. 1 lit. b DSGVO], [Vertragsende], [Handels- und steuerrechtliche Aufbewahrung. Klärung: Frist-Zuordnung mit Steuerabteilung], [Crypto-Shredding vernichtet Data-Key $arrow$ Chiffrate unlesbar], [Stadtwerk; Kunde darf eigenen Schlüssel zerstören], [Krypto-Shredding ist nach A2-Bonus umgesetzt. Für den Produktivbetrieb braucht es automatisierte Vertragsende-Löschungen und Schlüsselvernichtungen],
  [Analyseexporte], [Netzplanung und Data-Mining], [Erzeugung (`created_at`)], [90 Tage; Analyse arbeitet auf aktuellen Lastprofilen. Zu klären: ob 90 Tage für Prognosemodelle reichen], [DELETE im Deletion-Run], [Netzanalyst erzeugt, Abrechnung löscht], [Löschung im Deletion-Run umgesetzt. Für den Produktivbetrieb braucht es eventuell einen Cron-Job und einen Review der 90 Tage],
  [Störungsfreigaben], [Vier-Augen-Prinzip], [Ticketerstellung], [Freigabe läuft nach 30 min aus. Ticket wird für 90 Tage behalten für Störungsnachweis. Zu klären: Aufbewahrung für Regulierung und Forensik], [Löschung nach Frist], [Leitstelle], [Befristung der Freigabe ist umgesetzt (Freigaben laufen aus). Für den Produktivbetrieb fehlt ein Cleanup-Job für abgelaufene Tickets],
  [Audit-Logs], [Nachvollziehbarkeit und Manipulationserkennung], [Eintragszeitpunkt], [Kein Löschen: Hash-Kette + Anker brechen sonst zusammen. Datenarme Einträge minimieren das Risiko], [Append-only; nach Vorhaltezeit Übergang ins WORM-Archiv], [Plattformbetreiber (METO-HUB)], [Hash-Kette mit externem Anker wurde umgesetzt. Für den Produktivbetrieb fehlt WORM für den Datei-Anker],
  [Backups], [Wiederherstellung (Verfügbarkeit)], [Sicherungsdatum], [Rotationszyklus (bspw. 30 Tage), nicht implementiert], [Überschreiben mit neuem Backup; Löschwirkung über Crypto-Shredding], [METO-HUB als AV], [Umgesetzt ist die Backup-Restore-Simulation. Für den Produktivbetrieb fehlt die Rotation mit dem Provider],
),
caption: [Löschkonzept je Datenart (Querformat)],
)

#set page(flipped: false)