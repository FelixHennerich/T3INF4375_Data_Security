#import "../clean-dhbw-typst-template/lib.typ": *
#import "../glossary.typ": glossary-entries

= Löschung, Berechtigungen und Datenpanne (B6)

== Löschkonzept

#pagebreak()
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

== Rechte und Rollen

== Datenschutzvorfall
