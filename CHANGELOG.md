# Changelog

Eine Zeile je nennenswerter Änderung, nach Version gruppiert. Einzelheiten stehen in der Git-Historie.

## Unveröffentlicht

- MIT-Lizenz, Anleitung zum Mitmachen und README mit Vorstellung, Benutzerhandbuch und Entwicklerteil
- Sonderaufträge „Original finden“ und „Schadensradius“, das Duell zwischen Firmen und der Einbruchsversuch, bei dem sie einander angreifen
- Das Spiel übersteht Neustart und Absturz des Servers; Programmordner, der ohne Installation startet, mit Kurzanleitung für die Lehrkraft
- Hinweise in drei Stufen, sechs Sonderaufträge (je Runde einer) und vollständiger Leitstand: Firma anhalten, Rundendauer, freie Wahl der nächsten Runde, Verlauf mit Speichern als Datei, neues Spiel
- Tutorial: Schritte 0.1 bis 0.8 mit Sofortprüfung und Werkbank-Stationen „Signieren von Hand“ und „Prüfen von Hand“ an den eigenen Zertifikaten; Fortschritt an der Projektion und im Leitstand
- Runde 4: Sperrlisten veröffentlichen und abrufen, Eilmeldung über einen gestohlenen Schlüssel, gesperrte und gestohlene Zertifikate an der Pforte, Reklamationen mit Sperrpflicht
- Runden 2 und 3: Anträge für TLS-Clients, Ablehnen mit Grund, „CSR einsehen“, die Angriffe Z1 bis Z4 und N1 bis N6 mit getarnten Varianten und drei Schwierigkeitsstufen
- Wertung und Abrechnung: Punkte, Netzvertrauen mit Netzausfall, Dienstanweisungen und Einweisungsfälle, Auflösung jedes Urteils mit Kettenbild, Abrechnung in Schritten an der Projektion, Endstand; alle Zahlenwerte stehen in einer Konfigurationsdatei
- Pforte: Verbindungsanfragen prüfen und mit Grund abweisen, Signaturprüfung von Hand an der Werkbank, die Angriffe K1 bis K3 und Reklamationen beim Aussteller; der Leitstand zeigt alle Urteile
- Schalter: Kundenanträge mit Plätzen und Fristen, Zertifikate einreichen mit Annahmeprüfung und stiller Prüfung; der Leitstand zeigt die Mängel
- XCA-Bezeichnungen in der Anleitung auf Deutsch, umschaltbar auf Englisch
- Betriebsaufnahme: CSR einreichen, Zertifikate herunterladen, Import bestätigen; die Lehrkraft kann sie im Leitstand zurücksetzen und den Beitrittscode anzeigen
- Verzeichnis mit Root, Schüler- und Nachbarfirmen und vollständiger Zertifikatsansicht
- Verifikationskern: Zertifikate, Anträge und Sperrlisten lesen und bauen, Prüfliste mit allen zehn Punkten
- TrustNet Root und Nachbarfirmen entstehen beim ersten Start und bleiben in einer SQLite-Datei erhalten
- „Firma verlassen“: Wer versehentlich gegründet hat, kommt zurück zum Beitritt; eine leere Firma verschwindet vor der ersten Runde
- Verlässlicher im Klassennetz: tote Verbindungen werden erkannt, langsame Netze zeigen Daten, der Leitstand sucht Adressen neu und schützt vor Doppelklicks
- Firmenansicht mit Gründen und Beitreten, Projektion mit Adresse und QR-Code und Leitstand mit den Spielschritten, alle mit Live-Aktualisierung
- Anmutung einer Wirtschaftssimulation um 1990: Theme und Grundelemente des Clients
- Markierter Text lässt sich auch über HTTP kopieren
- Server: Firmen gründen und per Beitrittscode beitreten, Spielzustände mit Rundenuhr, Leitstand mit Kennwort, Projektion und Live-Kanal
- Serverstart mit Optionen für Port, Kennwort und Ordner; XCA-Paket wird zum Herunterladen angeboten
- Server liefert den Client auf Port 4211 aus, mit Prüfseite für Text und Dateien
- Technik auf Dart (Server) und Flutter Web (Client) umgestellt
- Melos-Projekt mit den Paketen `server`, `client` und `shared` angelegt
- Spielkonzept nach `docs/konzept/` verschoben
- Projektregeln in `.claude/rules/` eingeführt
- Serverstart festgelegt: Leitstand öffnet sich von selbst, Projektion zeigt Adresse und QR-Code
