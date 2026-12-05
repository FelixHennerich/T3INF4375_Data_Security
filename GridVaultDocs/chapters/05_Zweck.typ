#import "../clean-dhbw-typst-template/lib.typ": *
#import "../glossary.typ": glossary-entries

= Zwecke, Rechtsgrundlagen und Transparenz (B5)

== Zwecke und Rechtsgrundlagen

#show table: set text(size: 9pt)

#figure(
  table(
  columns: (1.4fr, 0.75fr, 0.75fr, 2.1fr),
  stroke: 0.5pt,
  inset: (x: 4pt, y: 4pt),
  align: (x, y) => if y == 0 { center } else if x == 1 { center } else if x == 2 {center} else {left},
  table.header([Datenfeld], [Abrechnung], [Netzplanung], [Kurze Begründung]),
  [Zählpunkt-ID (`mp_id`)], [X], [X], [Es muss die Zuordnung zwischen Zählpunkt und Wert möglich sein. Weder Rechnungen noch Netzbetrachtung sind ohne möglich.],
  [Stadtwerk / Mandant (`tenant_id`)], [X], [X], [Zuordnung zur korrekten Rechnungsstelle oder Netzverantwortlichkeit],
  [PLZ (`plz`)], [], [X], [Rechnung ist vertragsbezogen, deswegen ist die PLZ egal. Analysen (Kohorten) laufen aber über die PLZ],
  [Tarif (`tariff`)], [X], [], [Preis ist für Rechnung relevant aber für die Netzauflastung egal.],
  [Name (`enc_name`)], [X], [], [Rechnung muss korrekt adressiert sein. Netzanalyst darf nur pseudonymisierte Daten bekommen.],
  [Adresse (`enc_address`)], [X], [], [Zustellung der Rechnung für Abrechnung. Analyst darf nicht genaue Adresse, nur PLZ-Gebiete sehen.],
  [Zuordnung zum Kundenkonto (`customer_user_id`)], [X], [], [Verknüpft Zählpunkt und Vertrag für Abrechnung. In der Analyse durch HMAC pseudonymisiert],
  [Stundenwert (`enc_value`)], [(X)], [X], [Abrechnung benötigt nur die Summe, nicht jeden Stundenwert. Netzplanung muss aber den genauen Verlauf der Stundenwerte sehen können.],
  [Zeitstempel (`timestamp`)], [], [X], [Abrechnung muss nur über die Rechnungsperiode aggregieren und muss die Zeitstempel nicht sehen. Netzanalyse hingegen muss genau planen zu welcher Zeit welche Last wo ist.],
),
caption: [Erforderlichkeit der Datenfelder für Abrechnung und Netzplanung],
)

#pagebreak()
*Rechtsgrundlage:*

Für die *Abrechnung* kommt als Rechtsgrundlage Art. 6 Abs. 1 lit. b DSGVO in Betracht, da die Verbrauchsdaten zur Erfüllung des Stromliefervertrags benötigt werden. 

Für die *Netzplanung* dagegen Art. 6 Abs. 1 lit. f DSGVO, weil der sichere und stabile Netzbetrieb ein berechtigtes Interesse darstellt, bei einem als Netz-Sektor tätigen Stadtwerk ggf. auch lit. e. Da im Sachverhalt nicht eindeutig ist, ob das Stadtwerk Lieferant und Netzbetreiber zugleich ist, wird hierzu die ausdrücklich gekennzeichnete Annahme getroffen, dass beides in einem klassischen Konzern gilt, die Rollen aber organisatorisch getrennt sind.


== Pseudonyme Exporte

Ja, aus Sicht der Stadtwerke handelt es sich bei den pseudonymisierten Exporten weiterhin um personenbezogene Daten. Zwar enthält der Export keine Namen, sondern nur HMACs und Stundenwerte, doch die Pseudonymisierung erfolgt in GridVault mit einem mandanteneigenen HMAC-Schlüssel, der beim jeweiligen Stadtwerk liegt. Ein Stadtwerk kann damit jederzeit die Zuordnung Pseudonym $->$ Zählpunkt $->$ Kunde wiederherstellen. 

Aus Sicht eines Dritten ohne Zugang zum Stadtwerkschlüssel wären die Exporte nicht unmittelbar personenbezogen.

Eine unmittelbare Folge ist, dass auch die Verarbeitung in der Analyseumgebung eine Verarbeitung personenbezogener Daten ist und daher einer eigenen Rechtsgrundlage bedarf; zudem ist sie den Kunden in der Datenschutzerklärung anzukündigen.



== Kundeninformation

Kunden werden durch einen gemeinsamen Datenschutzhinweis für Webseite und Stromvertrag informiert (Art. 13 DSGVO). Der Hinweis nennt Zwecke, Rechtsgrundlagen und Empfänger einschließlich Zweck und Empfänger der Analyseexporte. Auch eine Anonymisierung rechtfertigt keine beliebige Weiternutzung, da der Anonymisierungsvorgang selbst zweckgebunden ist (Art. 5 Abs. 1 lit. a und b DSGVO).

Die Bearbeitung einer Auskunftsanfrage zu GridVault-Daten läuft beim eigenen Stadtwerk: Nach Prüfung der Identität (Art. 12 Abs. 6 DSGVO) stellt es die zum Zählpunkt gespeicherten Daten (Vertragsstammdaten, Lastgang, Abrechnungsdaten) samt Verarbeitungszwecken, Empfängern und Speicherdauer zusammen und antwortet binnen eines Monats (Art. 12 Abs. 3, Art. 15 DSGVO). Der vollständige Hinweis ist als separate PDF-Anlage beigefügt.