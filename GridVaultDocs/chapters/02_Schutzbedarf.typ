#import "../clean-dhbw-typst-template/lib.typ": *
#import "../glossary.typ": glossary-entries

= Schutzbedarf und Risiken der Datenaggregation (B2)

== CIA-Tabelle

// kompakte Darstellung wie in Kapitel B1
#show table: set text(size: 9pt)

#figure(
  table(
  columns: (1.2fr, 1.3fr, 1.3fr, 1.3fr),
  stroke: 0.5pt,
  inset: (x: 4pt, y: 4pt),
  align: (x, y) => if y == 0 { center } else { left },
  table.header([Datenklasse], [Confidentiality], [Integrity], [Availability]),
  [Vertragsstammdaten (Name, Adresse, ...)], [*Hoch* \ Daten identifizieren Kunden unmittelbar aber es ergeben sich noch keine Verhaltensprofile], [*Hoch* \ Manipulierte Adresse führt zu falschen Abrechnungen], [*Hoch* \ Ohne Stammdaten kann keine Zuordnung zwischen Zählpunkt und Kunde mehr stattfinden und Betrieb stockt.],
  [Lastgangdaten \ (Stundenwerte)], [*Sehr Hoch* \ StündlichConfidentialitye Lastgänge verraten Gewohnheiten von Menschen wie beispielsweise ob jemand zuhause ist. -> Nützliche Infos für Einbrüche], [*Hoch* \ Falsche Werte verfälschen Rechnungen wodurch falsche Rechnungen geschrieben werden], [*Mittel* \ Fehlende Werte zwischendrin können aus Zählerstand dennoch ermittelt werden. Nur schlecht für Netzanalyse],
  [Abrechnungsdaten (Verbrauchssumme, ...)], [*Mittel* \ Monatssumme zeigt Verbrauchsverhalten weiterhin nur nicht stundenaktuell], [*Sehr Hoch* \ Abrechnungen sind rechtsverbindliche Forderungen -> Falschabrechnung muss ausgeschlossen werden], [*Hoch* \ Abrechnungen müssen fristgerecht entstehen, sonst verzögert sich der Zahlungseingang],
),
caption: [CIA-Tabelle der drei Datenklassen]
)
#pagebreak()
\
== Lastgang vs. Monatssumme

Der stündliche Lastgang ist wesentlich sensibler, da er auf genaue Gewohnheitsmuster und Tagesabläufe eines Menschen Rückschlüsse ziehen lässt. Beispielsweise kann genau gesehen werden zu welchen Uhrzeiten ein Mensch bei der Arbeit ist und das Haus / die Wohnung damit perfekt für einen Einbruch wäre. Hier schlägt der DSGVO-Grundsatz der Datenminimierung nach Art. 5 Abs. 1 ein. Die Daten müssen gemäß dem Zweck erhoben werden. Für den Abrechnungszweck ist lediglich die Summe notwendig. \ Technisch entschlüsselt das Gateway die Stundenwerte nur intern, um die Summe zu bilden und gibt der Abrechnungs-Rolle ausschließlich Summe und Betrag aus.

\
== Re-Identifikation trotz k-Anonymität

Die Re-Identifikation ist bei einer frei wählbaren Kohortenkonstellation
durch einfache Subtraktion möglich.

Angenommen es gibt: \
*Abfrage $A_1$* 
` ∈ {"SWN-001", "SWN-002", "SWN-003", "SWN-004"}`\
*Abfrage $A_2$* ` ∈ {"SWN-002", "SWN-003", "SWN-004"}`\

Die Bedingung `n ≥ k` gilt, da bei $A_1$ $n = 4 >= k = 3$ und bei
$A_2$ $n = 3 >= k = 3$ gegeben ist. \ 

Durch Subtraktion von $A_1 - A_2$ erhalten wir
nun die Menge $A_3 =$ `{"SWN-001"}` -> d. h. die Werte eines einzelnen Haushalts.

Die gewählte Implementierung verhindert diese Re-Identifikation dadurch,
dass Kohorten nicht frei wählbar sind. Es muss immer der Operand *PLZ*
übergeben werden, über den summiert wird. Somit sind alle einer PLZ
enthalten, und es gibt kein Paar von zulässigen Abfragen, bei denen eine
Kohorte eine echte Teilmenge der anderen ist.
#pagebreak()
== Gegenmaßnahmen

*1. Feste Kohorten*

Die Summation wird vom System vorgegeben (z. B. immer gesamte PLZ-Gruppen, wie implementiert), sodass ein Analyst keine eigenen Zählpunkt-Mengen kombinieren und keine zwei Mengen mit nur einem Haushalt Unterschied erzeugen kann. Dies hat praktisch keine Auswirkung auf die grobe Netzplanung. Nur feinere räumliche Analysen werden eingeschränkt.

*2. Abfragebudget*

Jeder Analyst erhält ein begrenztes Kontingent an Abfragen über dasselbe Gebiet/Zeitfenster, wodurch theoretisch keine systematischen Abfragen möglich sind. Allerdings ist es möglich die Ergebnisse zwischenzuspeichern, bis das Kontingent wieder frei ist um weitere Abfragen zu starten. Der Nutzen ist also sehr begrenzt.