# TrustNet starten – Kurzanleitung für die Lehrkraft

Für den Unterrichtsablauf selbst gibt es den Lehrer-Ablaufplan. Hier steht nur, wie das Programm läuft.

## Einmal vorbereiten

1. Den Ordner `TrustNet` auf den Lehrerrechner kopieren, zum Beispiel auf den Desktop. Es wird nichts installiert, und Internet braucht das Spiel nicht.
2. Die ZIP-Datei von XCA (portable Fassung, Version 2.9.0) in den Unterordner `downloads` legen. Die Lernenden laden XCA dann direkt aus dem Spiel. Fehlt die Datei, fehlt im Spiel nur die Schaltfläche dafür.
3. Das Spiel einmal im Schulnetz starten und von einem Schülerrechner aus aufrufen.

## Starten

1. Im Ordner `TrustNet` auf **`TrustNet starten`** doppelklicken. Ein schwarzes Fenster öffnet sich, kurz danach der Leitstand im Browser. Der erste Start dauert einige Sekunden länger.
2. Meldet sich Windows mit „Der Computer wurde durch Windows geschützt", auf „Weitere Informationen" und dann „Trotzdem ausführen" klicken. Das Programm ist nicht signiert.
3. Fragt die Windows-Firewall nach, den Zugriff erlauben. Sonst erreichen die Schülerrechner das Spiel nicht. Verlangt Windows dafür ein Administratorkennwort, muss die Schul-IT eingehende Verbindungen auf Port 4211 freigeben.
4. Im Leitstand das **Kennwort** eingeben. Es steht im schwarzen Fenster und ist bei jedem Start neu.
5. Im Leitstand „Projektion öffnen" wählen und das neue Browserfenster auf den Beamer ziehen. Es zeigt die Adresse des Spiels und einen QR-Code.

Das schwarze Fenster bleibt während des Spiels offen. Es ist der Server.

## Die Schülerrechner kommen nicht auf die Seite

- Sind sie im selben Netz wie der Lehrerrechner? Gäste-WLANs trennen die Geräte oft voneinander.
- Hat der Lehrerrechner mehrere Netzwerkadressen, im Leitstand unter „Projektion" eine andere wählen. Wurde das Netzwerk erst nach dem Start verbunden, hilft „Adressen neu suchen".
- Steht `http://` vor der Adresse? Manche Browser ergänzen von sich aus `https://`; damit geht es nicht.
- Blockiert die Firewall? Siehe oben.

## Beenden und weiterspielen

- Zum Beenden das schwarze Fenster schließen.
- **Der Spielstand bleibt erhalten**, auch bei einem Absturz. Beim nächsten Start geht es dort weiter, wo ihr aufgehört habt. Eine laufende Runde ist dann pausiert, und ihr setzt sie im Leitstand fort. Die Schülerbrowser verbinden sich von selbst wieder; nur im Leitstand ist das neue Kennwort nötig.
- Hat der Lehrerrechner beim nächsten Termin eine andere Adresse oder sitzen die Teams an anderen Rechnern, öffnen sie die neue Adresse und treten ihrer Firma mit dem Beitrittscode wieder bei. Der Code steht im Leitstand in der Ansicht der Firma unter „Beitrittscode anzeigen".
- Für eine andere Klasse im Leitstand **„Neues Spiel"** wählen. Das löscht alle Firmen und Punkte. Wer die Ergebnisse noch braucht, speichert sie vorher unter „Verlauf" als Datei.

## Spielwerte ändern

Rundendauer, Schwierigkeit und Sonderaufträge stellt ihr im Leitstand ein. Alle übrigen Zahlen (Punkte, Fristen, Schaden) stehen mit Erklärungen in der Datei `trustnet.yaml`. Änderungen gelten ab dem nächsten neuen Spiel.

## Die Datei `trustnet.sqlite`

Sie entsteht beim ersten Start und enthält den Spielstand und die Schlüssel der gespielten Root. Nicht löschen und nicht weitergeben: Ohne sie sind alle ausgestellten Zertifikate wertlos. Für eine Sicherungskopie erst das Spiel beenden, dann die Datei kopieren. Die leere Datei `trustnet.sqlite.lock` daneben gehört dazu; sie verhindert, dass das Spiel doppelt läuft.
