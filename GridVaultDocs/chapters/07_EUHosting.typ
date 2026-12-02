#import "../clean-dhbw-typst-template/lib.typ": *
#import "../glossary.typ": glossary-entries

= EU-Hosting und US-Anbieter (B7)

== EU-Hosting und US-Zugriff

Vor Beauftragung der METO-HUB Ltd. ist eine Auftragsverarbeitungsvereinbarung nach Art. 28 Abs. 3 DSGVO zu schließen. Die METO-HUB betreibt die Plattform und die Backups ausschließlich nach Vorgaben der Stadtwerke und entscheidet damit nicht selbst über Zwecke und Mittel. Chiffrate bleiben personenbezogene Daten, die Verschlüsselung ändert daran nichts. Zu prüfen sind die Auswahl des Anbieters nach Art. 28 Abs. 1 DSGVO (Zertifizierungen, Referenzen, Notfallkonzepte), der Inhalt der AVV (Gegenstand, Dauer, Zweck, Datenkategorien, Weisungsrecht, Vertraulichkeit, TOM nach Art. 32 DSGVO, Auditrechte, Rückgabe und Löschung nach Vertragsende) und der Abgleich mit der Architektur: mandanteneigene Schlüssel außerhalb der Plattform, mandantengetrennte Verschlüsselung, Gateway-Prüfkette, Audit-Trail sowie ein Supportzugang nur bei Bedarf, befristet und protokolliert, ohne Lesezugriff. Auch Rechenzentren und Backup-Standorte müssen in der EU liegen.

Irland liegt in der EU, das Hosting ist also kein Drittlandtransfer. Entscheidend ist aber, wer tatsächlich zugreifen kann. Übt die METO AG konzerninterne Zugriffe aus (Fernwartung, zentrale Identitätsverwaltung, Monitoring, Log-Aggregation), liegt darin eine Übermittlung in ein Drittland (Art. 44 DSGVO). Solche Zugriffsrechte sind vertraglich zu untersagen und technisch zu unterbinden. Noch zu klären ist, über welche Kanäle die METO AG Fernzugriffsrechte besitzt, ob sie nach dem EU-US Data Privacy Framework zertifiziert ist und ob die METO-HUB konzerninterne Zugriffe wirksam ausschließen kann.

Datenbank und Backups enthalten nur Chiffrate, dort ist kein Klartextzugriff möglich. Klartext entsteht flüchtig in der Anwendungsschicht. Das Gateway entschlüsselt die Stundenwerte im Prozessspeicher, um sie autorisierten Nutzern auszuliefern. Ein Betriebssystemzugriff auf die PaaS-Instanz oder die TLS-Terminierung, also der Plattformbetrieb und damit potenziell die METO AG, wäre die Stelle, an der Klartext mitlesbar wäre.
== AVV und Drittlandtransfer

== Drittlandtransfer
