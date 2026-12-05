#import "../clean-dhbw-typst-template/lib.typ": *
#import "../glossary.typ": glossary-entries

= Testprotokoll (B4)

Alle Tests laufen als eigenständige Skripte gegen die lokale Umgebung. Vor dem Protokolldurchlauf wurde der Datensatz mit `uv run python scripts/generate_testdata.py` erzeugt.

Alle Outputs sind im Anhang einsehbar unter folgender Nummerierung:

T1 Login (@protocol:login) \
T2 Abrechnung (@protocol:abrechnung) \
T3 Kohorte (@protocol:kohorte) \
T4 Freigabe (@protocol:freigabe) \
T5 Chiffrat-Swap (@protocol:chiffre) \ 
*Begründung:* Das Vertauschen zweier gültiger Chiffrate verändert keine Bytes, sodass jeder AES-GCM-Tag für sich weiter gültig bleibt und erst die Kontextbindung als Additional Authenticated Data (Zählpunkt und Zeitstempel) die verschobenen Chiffrate beim Entschlüsseln erkennt. \
T6 Audit (@protocol:audit) \ 
*Begründung:* Nach dem Abschneiden des Log-Endes bilden die verbleibenden Einträge weiterhin eine gültige Hash-Kette, weshalb nur der Abgleich des letzten Hashes mit dem externen Anker die Kürzung aufdeckt. \

== Bonus aus A2

TA2 Bonus Backup-Restore (@protocol:bonus)\