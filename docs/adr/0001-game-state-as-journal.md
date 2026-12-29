# Spielstand als Schrittprotokoll

Der Server speichert den Spielstand nicht als Abbild seiner Objekte, sondern als Protokoll: jeden Schritt, der das Spiel ändert, mit Zeitpunkt, Zufallsstartwert und den Werten, die von außen kamen (fertige Schlüssel, Zählerstände der Sonderauftrags-Ziehung). Nach einem Neustart spielt er die Schritte mit gestellter Uhr und demselben Zufall erneut ab.

**Warum:** Der Spielzustand besteht aus rund dreißig Klassen, die aufeinander verweisen; ein Abbild bräuchte Speichercode für jede davon, und jede neue Regel müsste ihn mitziehen. Alle Änderungen laufen dagegen durch eine Stelle (`GameService`), und Uhr und Zufall werden der Spiellogik ohnehin übergeben.

**Was das kostet:**

- Die Spiellogik muss bei gleichen Eingaben immer dasselbe tun. Uhr und Zufall dürfen nie direkt gelesen werden, und eine Abfrage darf nichts ändern, was nicht als Schritt gespeichert wird.
- Ein laufendes Spiel lässt sich mit einer geänderten Programmversion nur fortsetzen, wenn deren Regeln für die gespeicherten Schritte dasselbe ergeben. Jeder Schritt trägt deshalb eine Kontrollzahl; stimmt sie nicht, beginnt der Server ein neues Spiel und sagt es, statt einen falschen Stand zu zeigen.
- Die Zahlenwerte der Konfiguration gelten für ein ganzes Spiel. Geänderte Werte wirken ab „Neues Spiel".
- Der Neustart dauert umso länger, je mehr gespielt wurde.
