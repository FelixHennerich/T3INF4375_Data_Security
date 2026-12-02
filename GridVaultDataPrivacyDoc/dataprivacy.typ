// Gemeinsamer Datenschutzhinweis der Stadtwerke Neckartal (SWN) und
// Stadtwerke Bergland (SWB) - PDF-Anlage zu Aufgabe B5.3 (GridVault).
//   typst compile dataprivacy.typ

#let klärfarbe = rgb("#8a5600")
#let anpFarbe = rgb("#0e4c75")

// Noch zu klärende Angabe (Aufgabenstellung: kennzeichnen)
#let zuKlaeren(body) = block(
  width: 100%, fill: rgb("#fdf3e3"),
  inset: (x: 8pt, y: 6pt), radius: 2pt, above: 1.1em,
)[#text(fill: klärfarbe)[*Noch zu klären:*] #body]

// Gezielt an GridVault angepasste Stelle (Aufgabenstellung: zwei markieren)
#let anpassung(n, body) = block(
  width: 100%, fill: rgb("#eaf2fb"),
  inset: (x: 8pt, y: 6pt), radius: 2pt, above: 1.1em,
)[#text(fill: anpFarbe)[*Gezielt angepasste Stelle #n.*] #body]

= Verantwortliche


SWN und SWB betreiben die gemeinsame Datenplattform *GridVault* und legen deren Zwecke und wesentliche Funktionen gemeinsam fest; sie sind insoweit *gemeinsam verantwortlich* (Art. 26 DSGVO). Ihr Vertragsstadtwerk ist Ihre zentrale Anlaufstelle für alle Rechte. Die Nennung „wir" umfasst beide Stadtwerke.

#zuKlaeren[Namentliche Benennung und gesonderte Kontaktkanäle der Datenschutzbeauftragten beider Stadtwerke.]

= Welche Daten wir zu welchem Zweck verarbeiten

#set text(size: 9pt)
#table(
  columns: (1fr, 1.5fr, 1fr),
  stroke: 0.5pt, inset: (x: 4pt, y: 4pt), align: left,
  table.header([*Zweck*], [*Daten*], [*Rechtsgrundlage*]),
  [Stromliefervertrag, Messung, Abrechnung, Kundenportal],
  [Vertragsstammdaten (Name, Anschrift, Zählpunkt-ID, PLZ, Tarif); Lastgangdaten (je Zählpunkt 24 Stundenwerte je Tag); Abrechnungsdaten (Verbrauchssumme, Rechnungsbetrag); Zugangsdaten (nur als Argon2- bzw. Token-Hash)],
  [Art. 6 Abs. 1 lit. b DSGVO],
  [Netzplanung und Lastprognose],
  [Aggregate auf PLZ-Ebene; pseudonymisierte Analyseexporte (Abschnitt 3)],
  [Art. 6 Abs. 1 lit. f DSGVO (Annahme, siehe unten)],
  [Störungsbehebung im Netz],
  [Messwerte einzelner Zähler; Zugriff nur einzelfallbezogen und befristet nach Freigabe durch unsere 24/7-Leitstelle],
  [Art. 6 Abs. 1 lit. f DSGVO],
  [IT-Sicherheit (datenarme, protokollierte Zugriffe) und Bereitstellung der Webseite (Server-Logdaten; keine Cookies)],
  [Zeitpunkt, Rolle, Zählpunkt-ID; keine Klartextwerte; gekürzte IP-Adresse],
  [Art. 6 Abs. 1 lit. f DSGVO i. V. m. Art. 32 DSGVO],
)
#set text(size: 10pt)

Lastgangdaten erlauben Rückschlüsse auf Anwesenheit und Tagesrhythmus. Sie werden deshalb verschlüsselt (AES-256-GCM) und mandantengetrennt gespeichert; der Zugriff ist rollenbasiert auf das erforderliche Minimum beschränkt. Gegenüber Verarbeitungen auf Basis berechtigter Interessen (lit. f) haben Sie ein Widerspruchsrecht.

#zuKlaeren[Ob die Netzplanung als Aufgabe im öffentlichen Interesse (lit. e) statt als berechtigtes Interesse (lit. f) zu qualifizieren ist, hängt von der Trennung der Rollen Lieferant/Netzbetreiber ab (ausdrückliche Annahme: lit. f).]

= Pseudonymisierte und anonymisierte Auswertungen (Analyseexporte)

Für Netzplanung und Lastprognose erzeugen wir Exporte *ohne Klarnamen und Adressen*: Jeder Zählpunkt wird durch ein mit einem mandanteneigenen HMAC-Schlüssel erzeugtes Pseudonym ersetzt (der Schlüssel liegt ausschließlich beim eigenen Stadtwerk); enthalten sind nur Pseudonym, PLZ, Zeitstempel und Stundenwerte. Aggregate erstellen wir nur für Gruppen mit mindestens drei Zählpunkten; kleinere Gruppen werden abgelehnt. *Empfänger* ist ausschließlich die interne Analyseumgebung der Stadtwerke.

Auch vollständig anonymisierte Auswertungen verwenden wir nur für die vorgenannten Zwecke; eine beliebige weitergehende Nutzung findet nicht statt.

#anpassung(1)[Begründung: Beschreibt die konkrete Export-Logik von GridVault (HMAC-Pseudonymisierung mit mandanteneigenem Schlüssel, Kohorten-Aggregation mit $k >= 3$) statt einer generischen Formel. Kunden können so nachvollziehen, dass die Netzanalyse weder Namen noch einzelne Haushalte sieht und nur das eigene Stadtwerk re-identifizieren kann.]

#pagebreak()

= Empfänger und Drittland

- *METO-HUB Ltd., Irland:* betreibt die Plattform und die Backups als *Auftragsverarbeiter* (Art. 28 DSGVO) ausschließlich nach unseren Vorgaben.
- *Supportdienst des Providers:* Administriert die Plattformtechnik; Zugang nur bei Bedarf, befristet und protokolliert, kein fachlicher Lesezugriff auf Kunden- oder Lastgangdaten.
- *Interne Rollen* nach Need-to-know: Abrechnung sieht Name, Tarif und Verbrauchssumme, keine Stundenwerte; Netzanalyse nur Aggregate bzw. Pseudonyme; Störungsdienst nur nach Freigabe.

Eine Übermittlung in Drittländer findet derzeit nicht statt (Hosting in Irland, EU).

#zuKlaeren[Ob konzerninterne technische Zugriffsmöglichkeiten der US-Muttergesellschaft (METO AG) bestehen, die derzeit nicht eingebunden ist. Sollten Zugriffe eingerichtet werden, informieren wir Sie vorab und stellen die erforderlichen Garantien (z. B. EU-US Data Privacy Framework oder Standardvertragsklauseln) sicher.]

= Speicherdauer und Löschung

Wir speichern Ihre Daten nur so lange, wie der Zweck und gesetzliche Aufbewahrungspflichten es erfordern: Vertragsstammdaten bis Vertragsende (Belege zzgl. handels-/steuerrechtlicher Fristen), Lastgangdaten für Abrechnungszwecke nur für die Abrechnungsperiode, Backups laufen zyklisch.

Bei Löschentscheidungen und Vertragsende löschen wir Ihr Datenpaket per *Krypto-Shredding*: Das Schlüsselmaterial wird vernichtet, alle Chiffrate - auch in Backup-Kopien - werden dauerhaft unlesbar.

#anpassung(2)[Begründung: GridVault setzt die Kundenlöschung tatsächlich über die Vernichtung des mandanteneigenen Schlüsselmaterials um (BYOK)]

= Ihre Rechte und Auskunftsanfragen

Sie haben gegenüber Ihrem Stadtwerk die Rechte auf Auskunft (Art. 15), Berichtigung (Art. 16), Löschung (Art. 17, umgesetzt per Krypto-Shredding), Einschränkung der Verarbeitung (Art. 18), Datenübertragbarkeit (Art. 20), Widerspruch (Art. 21) sowie auf Widerruf erteilter Einwilligungen (Art. 7 Abs. 3 DSGVO). Die Ausübung ist kostenlos; wir antworten binnen eines Monats.

Richten Sie Auskunftsanfragen per Post, E-Mail oder über das Kundenportal an Ihr Vertragsstadtwerk. Nach Identitätsprüfung anhand der Vertragsdaten erhalten Sie eine Übersicht über Ihre Vertragsstammdaten, die gespeicherten Lastgänge und Abrechnungsdaten, Zwecke, Rechtsgrundlagen, Empfänger und geplante Löschfristen.