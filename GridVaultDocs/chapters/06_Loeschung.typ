#import "../clean-dhbw-typst-template/lib.typ": *
#import "../glossary.typ": glossary-entries

= Löschung, Berechtigungen und Datenpanne (B6)

== Löschkonzept

Diese Aufgabe wurde tabellarisch in @appendix:löschkonzept bearbeitet.

Wie die Simulation aus A6 (`scripts/backup_restore_simulation.py`) zeigt, werden nach einer Backup-Wiederherstellung der Löschlauf erneut angewendet und die vernichteten Datenschlüssel nicht mit wiederhergestellt, sodass wiedererstandene Chiffrate dauerhaft unlesbar bleiben.

== Rechte und Rollen


#show table: set text(size: 8pt)

#figure(
  table(
  columns: (1.0fr, 1.1fr, 1.3fr, 1.1fr, 1.2fr),
  stroke: 0.4pt,
  inset: (x: 4pt, y: 4pt),
  align: (x, y) => if y == 0 { center } else { left },
  table.header([Fall], [Soll laut Matrix], [Ist in GridVault], [Entscheidende Prüfung], [Mögliche Abweichung]),
  [*Verweigert:* Abrechnung liest Zählpunkt des anderen Stadtwerks],
  [Abrechnung sieht nur Zählpunkte des eigenen Stadtwerks],
  [HTTP 403, generische Meldung; Audit-Grund `tenant_mismatch`],
  [Mandantenvergleich in der Gateway-Kette: Mandant des Objekts $=$ Mandant der Session],
  [Innerhalb des eigenen Stadtwerks keine weitere Einschränkung (kein Buchungskreis/Team); produktiv wäre eine Feinsteuerung zu ergänzen],
  [*Verweigert:* Störungsdienst liest Segment ohne Freigabe],
  [Zugang nur bei Bedarf und nur mit Freigabe durch die Leitstelle],
  [HTTP 403 `no_valid_grant`; außerhalb des freigegebenen Segments und nach Ablauf ebenfalls 403],
  [Objektprüfung gegen das Grant-Ticket: `state`$=$genehmigt, PLZ exakt die beantragte, `valid_until` nicht abgelaufen],
  [Die Notfall-Begründung ist Freitext und wird nicht maschinenlesbar gegen das Segment geprüft; die Entscheidung liegt allein bei der Leitstelle],
  [*Erfolgreiche* Störungsfreigabe mit Segmentzugriff],
  [Leitstelle prüft und gibt frei (Vier-Augen); Störungsdienst sieht aktuelle Messwerte des betroffenen Segments],
  [Anfrage offen $arrow$ genehmigt (30 Min.); 3 Zählpunkte mit letztem Wert, Name maskiert `[HIDDEN]`],
  [Vier-Augen-Prüfung: Anfragesteller $!=$ Genehmiger, nur offene Anfragen; Grant befristet und segmentgebunden],
  [Kein aktiver Widerruf vor Ablauf durch die Leitstelle; abgelaufene Grants bleiben als genehmigt stehen (vgl. B6.1 Tickets)],
),
caption: [Vergleich zweier verweigerter Zugriffe und einer Störungsfreigabe mit der Soll-Matrix],
)


== Datenschutzvorfall


#text(fill:red)[*Annahme:* In GridVault gibt es, soweit ich das sehe, keine Support-Rolle mit Lesezugriff, der Supportdienst des Providers ist technisch auf die Plattformtechnik beschränkt. Für die Bewertung wird daher angenommen, dass es ein solches Konto (z. B. ein technisches Administrationskonto des Betreibers, dem zusätzlich eine lesende Rolle zugewiesen wurde) gibt und der Export darüber lief.]

Unter dieser Annahme liegt eine Verletzung der Vertraulichkeit personenbezogener Daten vor (Art. 33 Abs. 1 DSGVO). Ein unbefugter Dritter hat Lastgänge von 20 Haushalten exportiert. Da sich daraus Anwesenheit und Tagesrhythmus ablesen lassen und der Verbleib der Daten beim Angreifer unkontrollierbar ist, ist ein Risiko für die Betroffenen nicht unwahrscheinlich. Die Meldung an die Aufsichtsbehörde ist daher erforderlich, binnen 72 Stunden ab Bekanntwerden; die fehlende Veröffentlichung ist nur ein Umstand der Risikoabschätzung.
Da ein hohes Risiko vorliegt, müssen auch die Betroffenen informiert werden.


#show table: set text(size: 8pt)

#figure(
  table(
  columns: (1.1fr, 1.5fr, 1.4fr),
  stroke: 0.4pt,
  inset: (x: 4pt, y: 4pt),
  align: (x, y) => if y == 0 { center } else { left },
  table.header([Maßnahme (Teil A)], [Wirkung auf den Vorfall], [Verbleibende Schwachstelle]),
  [Verschlüsselung at rest mit mandanteneigenen Schlüsseln],
  [Begrenzung: Zugriff über Datenbankdatei oder Backup liefert nur unbrauchbare Chiffrate],
  [Schützt nicht vor einem kompromittierten Konto, das über die Anwendung abfragt;],
  [Revisionssicherer Audit-Trail als Hash-Kette mit externem Anker (A5), datenarme Einträge (A8)],
  [Aufklärung: Der Vorfall wurde erst durch den Audit-Trail erkannt; Manipulation oder Kürzung der Spuren ist erkennbar. Die Einträge enthalten keine Klartextwerte.],
  [Verhindert nicht, dokumentiert nur. Log und Anker liegen im Prototyp auf derselben Maschine; produktiv WORM. Zugriffe außerhalb des Gateways erscheinen nicht im Log],
),
caption: [Zwei umgesetzte Schutzmaßnahmen mit Wirkung und verbleibender Schwachstelle],
)

Ergänzend begrenzen die kurze Session-Gültigkeit (30 Minuten) und die befristeten Störungsfreigaben das Zeitfenster.