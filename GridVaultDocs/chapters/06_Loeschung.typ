#import "../clean-dhbw-typst-template/lib.typ": *
#import "../glossary.typ": glossary-entries

= Löschung, Berechtigungen und Datenpanne (B6)

== Löschkonzept

#show table: set text(size: 8pt)

#figure(
  table(
  columns: (1.1fr, 1.3fr, 1.1fr, 1.6fr, 1.5fr, 1.1fr, 1.2fr),
  stroke: 0.5pt,
  inset: (x: 4pt, y: 4pt),
  align: (x, y) => if y == 0 { center } else { left },
  table.header([Datenart], [Zweck], [Fristbeginn], [Begründete Frist bzw. Klärungsbedarf], [Löschmethode], [Verantwortlichkeit], [Umsetzung in Teil A / Produktivbetrieb]),
  [Lastgänge], [Abrechnung, Netzplanung], [Messzeitpunkt], [3650 Tage EnWG-Vorgaben], [Harter DELETE im Deletion-Run. Außnahmen möglich aber werden dokumentiert], [Abrechnung des eigenen Stadtwerks], [Deletion-Run umgesetzt; Für Produktivbetrieb braucht es einen terminiterten Cron-Job],
  [Vertrags- und Abrechnungsdaten], [Vertragserfüllung Art. 6(1)b], [Vertragsende], [Handels und Steuerrechtliche Aufbewahrung. Klärung: Frist-Zuordnung mit Steuerabteilung], [Crypto-Shredding vernichtet Data-key -> Chriffrate unlesbar], [Stadtwerk; Kunde darf eigenen Key zerstören], [Krypto-Shredding ist nach A2-Bonus umgesetzt. Für Produktivbetrieb braucht es automatisierte Vertragsende-Löschungen und Schlüsselvernichtungen],
  [Analyseexporte], [Netzplanung und Data Mining], [Erzeugung (created_at)], [90 Tage; Analyse arbeitet auf aktuellen lastprofilen. Es muss geklärt werden ob 90 Tage für Prognosemodelle reichen], [DELETE im Deletion-Run], [Netzanalyst erzeug; Abrechnung löscht], [Löschung im Deletion-Run umgesetzt. Für Produktivbetrieb braucht es eventuell einen Cron-Job und einen Review der 90 Tage],
  [Störungsfreigaben], [Vier-Augenprinip], [Ticketerstellung], [Freigabe läuft nach 30 min aus. Ticket wird für 90 Tage behalten für Störungsnachweis. Geklärt werden muss die Aufbewahrung für Regulierungen und Forensik], [Löschung nach Frist], [Leitstelle], [Befristung der Freigabe ist umgesetzt (Freigaben laufen aus.) Für Produktivbetrieb fehlt ein Cleanup-Job für abgelaufene Tickets],
  [Audit-Logs], [Nachvollziehbarkeit und Manipulationserkennung], [Eintragszeitpunkt], [Kein Löschen: Hashkette + Anker brechen sonst zusammen. Datenarme Einträge verhindern DSGVO Verstoß], [Append-Only; Nach Vorhaltezeit Übertrag in WORM Archiv], [Plattformbetreiber (METO-HUB)], [Hashkette mit externem Anker wurde umgesetzt. Für Produktivbetrieb fehlt WORM für Datei-Anker],
  [Backups ], [Wiederherstellung (Verfügbarkeit)], [Sicherungsdatum], [Rotationszyklus (bspw. 30 Tage) Nicht implementiert!], [Überschreiben mit neuem Backup; Löschenwirkung über Crypto-Shredding], [METO-HUB als AV], [Umgesetzt ist die Backup Restore Simulation. Für den Produktivbetrieb fehlt die Rotation mit Provider],
),
caption: [Löschkonzept je Datenart],
)

== Rechte und Rollen

== Datenschutzvorfall
