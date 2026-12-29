# TrustNet – Architektur

> **Zweck:** Dieses Dokument legt fest, wie das Spiel technisch aufgebaut ist: Rahmenbedingungen, Bausteine, Datenmodell, Schnittstellen und Teststrategie. Was das Spiel tut, steht in [`../spiel/Game_Design.md`](../spiel/Game_Design.md) und [`../spiel/Spielregeln.md`](../spiel/Spielregeln.md).
>
> **Verbindlichkeit:** Die Abschnitte 1 bis 4 und 8 bis 10 sind verbindlich. Datenmodell (§5) und Schnittstellen (§6, §7) sind ein durchdachter Vorschlag; die Umsetzung darf davon abweichen, wenn sie die Regeln vollständig abbildet und die Abweichung hier nachträgt.
>
> **Herkunft:** Die Untersuchung zu XCA (Einbetten, Datenaustausch) stammt aus dem früheren Konzept `archiv/01_Technisches_Konzept.md` und ist hier in §2 zusammengefasst.

---

## 1. Rahmenbedingungen

| Bedingung | Folge |
|---|---|
| Die Lehrkraft startet den Server auf ihrem eigenen Rechner und zeigt die Adresse am Beamer oder schreibt sie an die Tafel. | Start mit einem einzigen Befehl oder Doppelklick. Keine Installation mit Adminrechten, keine Datenbank, die getrennt läuft. |
| Schulnetz ohne Internet oder mit gesperrtem Internet. | Der Server liefert alles selbst aus. Keine Schriften, Skripte oder Stile von fremden Servern. |
| Schülerrechner mit Windows oder Linux, ohne Adminrechte. | Der Client läuft im Browser. Einzige weitere Software ist XCA als portables Paket, das der Server zum Herunterladen anbietet. |
| Die Lehrkraft pflegt den Code selbst weiter. | Klare Schichten, vorhandene gepflegte Pakete statt Eigenbau, Tests für alle Regeln. Das Projekt soll unter der MIT-Lizenz stehen; jedes Paket braucht eine damit vereinbare Lizenz. |
| Eine Klasse: bis zu 16 Firmen, bis zu 35 Geräte. | Ein Prozess, eine SQLite-Datei. Keine Vorkehrungen für Lastverteilung. |

**Technikwahl** (28.12.2026: Dart und Flutter statt Python und FastAPI, vom Auftraggeber entschieden):

| Schicht | Technik | Grund |
|---|---|---|
| Server | Dart, Paket `shelf` | HTTP-Schnittstelle, Live-Kanal und Auslieferung des Clients aus einer Hand; wird zu einem Programm ohne Installation kompiliert |
| Kryptografie | Paket `pointycastle` für RSA und SHA-256, dazu ein eigenes Modul für den Aufbau und das Zerlegen von Zertifikaten, Anträgen und Sperrlisten (§7.2) | reines Dart; kein Aufruf externer Programme im Spielbetrieb |
| Speicher | SQLite über das Paket `drift` | eine Datei, kein eigener Dienst; Tabellen und Abfragen sind typgeprüft, Schemaänderungen laufen über Migrationen |
| Live-Kanal | WebSocket, mit Abfrage in Abständen als Ersatz | Schulnetze blockieren WebSockets gelegentlich |
| Client | Flutter Web, Zustand mit `watch_it` | dieselbe Sprache wie der Server; Datentypen der Schnittstelle werden geteilt; `watch_it` benutzt der Auftraggeber auch in seinen anderen Projekten |
| Schnittstelle | JSON, Datentypen mit `dart_mappable` | Umwandlung wird erzeugt statt von Hand geschrieben |

**Grund für den Wechsel:** Der Auftraggeber pflegt den Code selbst und arbeitet mit Dart und Flutter. Preis dafür: Für Zertifikate gibt es in Dart keine so vollständige Bibliothek wie `cryptography` in Python; das eigene Modul (§7.2) muss deshalb besonders gründlich getestet werden. Ein Versuch am 28.12.2026 hat gezeigt, dass der Weg trägt: Root, Firmen-CA mit Namensbeschränkung, Kundenzertifikat und Sperrliste aus Dart wurden von OpenSSL angenommen.

**Client ohne Internet:** Flutter lädt Teile seiner Laufzeit und Schriften sonst von Servern bei Google nach. Deshalb gilt:

- Gebaut wird mit `flutter build web --no-web-resources-cdn`.
- Alle benutzten Schriften liegen im Projekt und sind im Theme ausdrücklich gesetzt ([`../spiel/Bildschirme.md`](../spiel/Bildschirme.md) §5.3). Sie müssen jedes Zeichen enthalten, das die Oberfläche benutzt, auch Pfeile und Zeichen wie ✗; für fehlende Zeichen versucht Flutter, eine Ersatzschrift aus dem Internet zu laden.
- Der erste Aufruf überträgt je Browser grob 4 MB. Der Server liefert komprimiert aus und erlaubt das Zwischenspeichern, sorgt aber dafür, dass nach einem Update kein alter Client weiterläuft.

**Adresse:** Der Server lauscht auf allen Netzwerkschnittstellen. Voreingestellt ist Port 4211, der feste TrustNet-Port; er ist einstellbar. Der oft benutzte Port 8080 ist gemieden, weil dort leicht schon ein anderes Programm lauscht. Port 80 würde die Adresse an der Tafel um die Portangabe verkürzen, ist aber auf manchen Rechnern belegt und unter Linux ohne Adminrechte gesperrt. Beim Start gibt der Server die Adressen aus, unter denen er im Netz erreichbar ist, und die Adressen von Projektion und Leitstand. Hat der Rechner mehrere Netzwerkadressen (WLAN, Kabel, virtuelle Adapter), wählt die Lehrkraft im Leitstand, welche die Projektion zeigt. Ausgeliefert wird über HTTP ohne Verschlüsselung. Folge: Der Browser gibt die Zwischenablage über HTTP nicht verlässlich frei, weder zum Lesen noch zum Schreiben; Einfügen in ein Textfeld, Kopieren aus einem markierten Textfeld und Hochladen von Dateien funktionieren ([`../spiel/Bildschirme.md`](../spiel/Bildschirme.md) §1).

**Kein eigenes Serverfenster:** Der Server ist ein reines Dart-Programm ohne grafische Oberfläche. Alles, was die Lehrkraft sieht und bedient, steht im Leitstand; für den Beamer gibt es die Projektion. So bleibt es bei einer Oberfläche in einer Technik, und der Leitstand lässt sich auch von einem anderen Gerät aus öffnen. Nach dem Start öffnet der Server den Leitstand im Standardbrowser; das ist abschaltbar, und gelingt es nicht, genügt die ausgegebene Adresse. Sichtbar ist sonst nur das Konsolenfenster des Programms: Es zeigt Adressen und Fehlermeldungen; wer es schließt, beendet den Server.

---

## 2. Zusammenspiel mit XCA

- XCA ist ein eigenständiges Desktop-Programm. Es wird **nicht** in das Spiel eingebettet. Browser und XCA stehen nebeneinander.
- Spiel und XCA tauschen **Dateien** aus: Die Lernenden laden einen CSR aus dem Spiel herunter, bearbeiten ihn in XCA und laden das exportierte Zertifikat oder die Sperrliste im Spiel hoch. Das Exportieren und Importieren gehört zum Lernstoff.
- XCA wählt seine Sprache nach dem Betriebssystem. Die deutschen Bezeichnungen stehen in `lang/xca_de.ts` im Quelltext von XCA (Stand 2.9.0); neue Anleitungstexte von dort übernehmen, nicht selbst übersetzen.
- Das Spiel liest die XCA-Datenbank nicht und ruft XCA nicht auf.
- Angenommen werden PEM und DER, als Datei oder als eingefügter Text.
- Private Schlüssel werden beim Hochladen erkannt und abgewiesen ([`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §6.1).
- XCA 2.9.0 liegt als ZIP-Datei im Server und wird auf dem Beitrittsbildschirm angeboten. Die Datei gehört nicht ins Quellcode-Archiv; der Server erwartet sie in einem Ordner `downloads/` und zeigt die Schaltfläche nur, wenn sie vorhanden ist.

---

## 3. Bausteine

```mermaid
flowchart TB
    subgraph Clients
        F["Firmenansicht"]
        P["Projektion"]
        L["Leitstand"]
    end
    subgraph Server
        API["Schnittstelle<br/>HTTP + Live-Kanal"]
        SP["Spielablauf<br/>Zustände · Runden · Fristen"]
        VG["Vorgangserzeugung<br/>Auswahl · Taktung"]
        SG["Szenario-Generator<br/>baut Anträge, Zertifikate, Sperrlisten"]
        WE["Wertung<br/>Wertungsereignisse · Netzvertrauen"]
        VK["Verifikationskern<br/>Prüfliste → Mängel"]
        VZ["Verzeichnis<br/>Root · Firmen · Sperrlisten"]
        KA["Katalog<br/>Daten"]
        DB[("SQLite")]
    end
    F & P & L <--> API
    API --> SP
    SP --> VG --> SG
    SG --> KA
    SG --> VZ
    SP --> WE --> VK
    VK --> VZ
    SP & WE & VZ --> DB
```

| Baustein | Aufgabe | Kennt |
|---|---|---|
| **Verifikationskern** | Prüft ein Zertifikat gegen die Prüfliste ([`Spielregeln.md`](../spiel/Spielregeln.md) §5.2) und liefert die Liste der Mängel. Prüft außerdem CSR und Sperrlisten formal. | nur Kryptografie und die übergebenen Daten; keine Datenbank, kein Spielzustand |
| **Verzeichnis** | Hält Root, Sub-CA-Zertifikate, Namensräume und Sperrlisten aller Firmen. | Speicher |
| **Katalog** | Die Einträge aus [`Katalog.md`](../spiel/Katalog.md) als Daten: Bauanleitung, richtiges Urteil, Gründe, Texte. | nichts |
| **Szenario-Generator** | Baut zu einem Katalogeintrag die konkreten Schlüssel, Anträge, Zertifikate und Ketten. | Katalog, Verzeichnis, Kryptografie |
| **Vorgangserzeugung** | Entscheidet, welcher Vorgang als Nächstes an welchen Platz kommt ([`Spielregeln.md`](../spiel/Spielregeln.md) §4.4). | Spielzustand, Szenario-Generator, Zufall |
| **Wertung** | Bestimmt zu einem Urteil den Wertungsfall, schreibt Wertungsereignisse, berechnet Punkte und Netzvertrauen. | Verifikationskern, Regeln, Konfiguration |
| **Spielablauf** | Zustandsautomat des Spiels, Rundenzeit, Fristen, Pausen, Rundenende. | alle oben |
| **Schnittstelle** | Nimmt Anfragen entgegen, prüft Berechtigung, verteilt Änderungen an die Clients. | Spielablauf |

---

## 4. Schichten und Ordner

Drei Pakete in einem Archiv, verwaltet mit Melos (Dart-Workspace). Die Pakete heißen `trustnet_server`, `trustnet_client` und `trustnet_shared`. Ordner unterhalb von `lib/` entstehen, sobald sie gebraucht werden.

```text
<Projektordner>/
├── pubspec.yaml                    # Workspace und Melos-Skripte
├── docs/konzept/                   # Spielkonzept, Technik, Unterricht
└── packages/
    ├── server/                     # reines Dart, ohne Flutter
    │   ├── bin/                    # Startprogramm
    │   ├── lib/
    │   │   ├── domain/             # reine Logik, keine Ein-/Ausgabe
    │   │   │   ├── pki/            # Verifikationskern, Erzeugen und Zerlegen von Zertifikaten, CSR, Sperrlisten
    │   │   │   ├── catalog/        # Katalogeinträge als Daten
    │   │   │   ├── scenario/       # Szenario-Generator
    │   │   │   ├── game/           # Spielzustände, Vorgänge, Vorgangserzeugung, Fristen
    │   │   │   ├── sidetasks/      # Sonderaufträge: je Art ein Modul mit Bau, Prüfung der Abgabe, Auflösung
    │   │   │   ├── tutorial/       # Prüfpunkte des Tutorials, Durchläufe der Werkbank-Stationen
    │   │   │   └── scoring/        # Wertungsereignisse, Punkte, Netzvertrauen, Rangliste, Abrechnung
    │   │   ├── application/        # Anwendungsfälle: beitreten, Urteil abgeben, Runde starten …
    │   │   ├── infrastructure/
    │   │   │   └── persistence/    # SQLite mit Drift
    │   │   └── api/                # HTTP-Schnittstelle, Live-Kanal, Auslieferung des Clients
    │   ├── config/                 # Konfigurationsdatei (YAML) mit allen Zahlenwerten
    │   └── test/
    ├── client/                     # Flutter Web
    │   ├── lib/
    │   │   ├── company/            # Firmenansicht
    │   │   ├── projection/         # Projektion
    │   │   ├── console/            # Leitstand
    │   │   ├── server/             # Zugriff auf die Schnittstelle, Live-Aktualisierung
    │   │   ├── platform/           # was nur im Browser geht
    │   │   └── theme/              # Palette, Schriften, Kanten, Grundelemente
    │   ├── fonts/                  # mitgelieferte Schriften mit Lizenztexten
    │   └── test/
    └── shared/                     # Datentypen der Schnittstelle, reines Dart
```

- `server` und `client` hängen von `shared` ab, nie voneinander.
- **Schlüssel der Kunden** entstehen auf Vorrat in eigenen Isolates (`application`/`infrastructure`); `domain` holt sich fertige Schlüssel über eine eigene Schnittstelle und lässt einen Platz leer, solange keiner da ist. Der Vorrat wird schon vor der ersten Runde gefüllt.
- **Root, Nachbarfirmen und fremde CAs** bekommt der `GameService` als Werte (`Authorities`); `domain` kennt weder Dateien noch Drift. Geladen und gespeichert werden sie in `infrastructure/persistence`, ihre Schlüssel entstehen in einem eigenen Isolate. Die Regeln der Betriebsaufnahme liegen in `domain/game`, die Abbildung eines Zertifikats auf die Felder der Zertifikatsansicht in `application`.
- Innerhalb von `server` zeigen Abhängigkeiten nur nach innen. `domain` kennt weder `shelf` noch SQLite.
- **`shared` enthält nur, was der Client sehen darf:** Anfragen, Antworten und Aufzählungen der Schnittstelle. Katalog, Prüflogik, richtige Urteile und Lösungen liegen ausschließlich in `server`. Alles, was in `client` oder `shared` steht, wird an jeden Browser ausgeliefert und lässt sich dort lesen (§8).

**Sprache im Code:** Bezeichner auf Englisch. Die Zuordnung der deutschen Fachbegriffe zu den Namen im Code steht verbindlich in [`../../../GLOSSARY.md`](../../../GLOSSARY.md). Texte für Lernende auf Deutsch, an einer Stelle gesammelt (Katalog und eine Textdatei für die Oberfläche).

**Uhr und Zufall** werden überall als Abhängigkeit hereingereicht, nie direkt aufgerufen: `Clock` aus dem Paket `clock` und `Random` aus `dart:math`. Nur so lassen sich Fristen, Eilmeldungen und die Vorgangsauswahl testen.

---

## 5. Datenmodell (Vorschlag)

```mermaid
classDiagram
    class Game { state; currentRound; networkTrust; difficulty }
    class Round { number; startedAt; endsAt; paused; pendingDamage }
    class Company { name; slug; joinCode; isNpc; operational; points }
    class CaCertificate { pem; fingerprint; replacedAt }
    class Crl { pem; publishedAt; serials }
    class Customer { number; name; slug }
    class Case { kind; desk; catalogId; isBriefing; state; createdAt; deadline; payload }
    class IssuedCertificate { pem; serial; defects; shownCount; complained }
    class Verdict { decision; reason; givenAt }
    class ScoringEvent { caseKind; points; damage; visibleFromRound }
    class HintPurchase { level }
    class TutorialProgress { step; passedAt }
    class SideTask { kind; round; appearsAt; deadline; state; instance; answer; solved }
    class SideTaskGroup { companies; bonus; winners }
    class SideTaskDrawCount { kind; count }
    Game "1" --> "*" Round
    Game "1" --> "*" Company
    Company "1" --> "*" CaCertificate
    Company "1" --> "0..1" Crl
    Company "1" --> "*" Customer
    Company "1" --> "*" Case
    Case "1" --> "0..1" Verdict
    Case "1" --> "0..1" IssuedCertificate
    Case "1" --> "*" HintPurchase
    Company "1" --> "*" ScoringEvent
    Company "1" --> "*" TutorialProgress
    Company "1" --> "*" SideTask
    SideTaskGroup "0..1" --> "1..3" SideTask
```

Erläuterungen:

- **Case** ist der Vorgang. `kind`: Antrag, Reklamation, Eilmeldung, Verbindungsanfrage. `payload` enthält, was die Firma sieht (Anschreiben, Akte, CSR oder Ziel und Kette), **und getrennt davon**, was nur der Server weiß (richtiges Urteil, Mängel, richtige Gründe, privater Schlüssel des Kunden).
- **IssuedCertificate** ist ein von einer Schülerfirma hochgeladenes Zertifikat. `defects` ist das Ergebnis der stillen Prüfung. `shownCount` zählt die Vorlagen an anderen Pforten.
- **ScoringEvent** ist das Wertungsereignis. Punkte und Netzvertrauen sind immer die Summe der Ereignisse; es gibt keinen zweiten Speicherort, der davon abweichen könnte.
- **SideTask** ist ein Sonderauftrag einer Firma ([`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §14). `instance` enthält die Ausprägung, getrennt in das, was die Firma sieht, und die Lösung. `answer` ist der gemeinsame Bearbeitungsstand der Firma. **SideTaskGroup** verbindet im Duell die Sonderaufträge der Firmen, die gegeneinander spielen. **SideTaskDrawCount** zählt je Art, wie oft sie in früheren Spielen gezogen wurde, und bleibt bei „Neues Spiel" erhalten.
- Private Schlüssel, die der Server erzeugt (Root, Nachbarfirmen, Kunden, Angreifer), liegen unverschlüsselt in der SQLite-Datei. Das ist für ein Lernspiel im Klassennetz vertretbar; die Datei gehört nicht ins Quellcode-Archiv.

---

## 6. Schnittstelle (Vorschlag)

**Anmeldung:** Beim Gründen oder Beitreten erhält der Browser ein zufälliges Kennzeichen für die Firma und speichert es. Jede weitere Anfrage trägt es. Der Leitstand meldet sich mit dem Kennwort an, das beim Serverstart gesetzt oder ausgegeben wurde. Die Projektion braucht keine Anmeldung und zeigt nur, was alle sehen dürfen.

| Bereich | Vorgänge der Schnittstelle |
|---|---|
| Beitritt | Firma gründen · Firma beitreten · XCA herunterladen |
| Tutorial | Stand abrufen · Schritt einreichen · CSR zur Betriebsaufnahme einreichen · Werkbank-Station: Stand abrufen, Handgriff ausführen, Entscheidung abgeben |
| Firmenpult | Stand abrufen (Vorgänge, Punkte, Runde) · Vorgang abrufen · Zertifikat hochladen · Antrag ablehnen · vertrauen · abweisen · Hinweis freischalten · Sperrliste hochladen |
| Sonderauftrag | abrufen · Bearbeitungsstand speichern · abgeben · liegen lassen |
| Werkzeuge | Zertifikat zerlegen (Felder für die Zertifikatsansicht) · Signatur prüfen (liefert die Einzelwerte der Werkbank, §7.1) · Sperrliste einer Firma abrufen |
| Verzeichnis | Root und Firmen abrufen · Zertifikat herunterladen |
| Abrechnung | eigene Abrechnung einer Runde abrufen |
| Projektion | Stand abrufen |
| Leitstand | Zustandswechsel · Einstellungen · Übersicht je Firma · Firma anhalten und fortsetzen · Betriebsaufnahme zurücksetzen · neues Spiel |

**Live-Kanal:** Der Server meldet den Clients nur, *dass* sich etwas geändert hat, ohne Inhalt; der Client ruft daraufhin seinen Stand neu ab. Die Pfade und Datentypen stehen in `packages/shared`. Restzeiten überträgt der Server als Dauer, nicht als Uhrzeit, weil die Uhren der Schülerrechner falsch gehen können. Bei Ablehnung schickt er eine Kennung; den Text dazu kennt der Client. Das hält den Live-Kanal einfach und macht den Ersatz durch regelmäßiges Abfragen (alle 2 Sekunden) gleichwertig. Weil ein Browser eine tote Verbindung nicht von einer ruhigen unterscheiden kann, sendet der Server dieselbe Meldung auch alle 15 Sekunden; bleibt sie 40 Sekunden aus, schließt der Client den Kanal, fragt ab und verbindet neu.

---

## 7. Verifikationskern (Vorschlag für die Schnittstelle)

```dart
List<Defect> checkCertificate({
  required Certificate cert,
  required List<Certificate> presentedChain, // von der Gegenseite mitgeschickt
  required DirectorySnapshot directory,      // Root, Firmen-CAs, Namensräume, Sperrlisten
  required Purpose purpose,                  // tlsServer oder tlsClient
  required DateTime now,
  String? targetHost,                        // nur an der Pforte
  RequestContext? request,                   // nur am Schalter: Akte, Anschreiben-Name
});
```

- Die Funktion ist rein: gleiche Eingaben, gleiches Ergebnis. Sie liest nichts selbst.
- Sie wird an vier Stellen benutzt: stille Prüfung am Schalter, Wertung an der Pforte, Sofortprüfung im Tutorial, Tests des Katalogs.
- Die Werkzeuge der Pforte („Signatur prüfen", „Zertifikat zerlegen") sind eigene, kleinere Funktionen desselben Moduls.
- **Verzeichnis:** `DirectorySnapshot` enthält die Root und je Firma CA-Zertifikat, Namensraum und Sperrliste (`DirectoryCompany`), `RequestContext` den Teilbaum des Antragstellers und die Namen aus dem Anschreiben. `checkCertificate` prüft immer alle zehn Punkte; welche Mängel in der laufenden Runde wirken, entscheidet der Aufrufer.
- **Kettensuche:** Vertrauensanker ist nur die Root des Verzeichnisses. Ein Glied braucht passenden Namen und gültige Signatur. Es werden alle Wege durchsucht (höchstens acht Zertifikate lang, von den mitgeschickten zählen die ersten acht); `AUSSTELLER_KEINE_CA` entfällt, sobald ein vollständiger Weg in Ordnung ist. Die Signatur der Sperrliste prüft die Prüfliste nicht – das Verzeichnis enthält nur angenommene Listen.
- **Namensregel:** `hostNames` und `namesLieWithin` sind für Namensraum, Teilbaum und Prüfungen außerhalb der Prüfliste dieselben Funktionen.

### 7.1 Werkbank und Kettenbild

Regeln: [`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §13. Beides sind reine Funktionen im Modul `domain/pki`, ohne Datenbank und ohne Spielzustand:

```dart
class SignatureSteps {
  final Uint8List digestOfContent;        // SHA-256 über cert.tbsCertificateBytes
  final Uint8List? digestFromSignature;   // null, wenn sich die Signatur nicht öffnen lässt
  final Uint8List rawOpened;              // was die RSA-Operation mit dem öffentlichen Schlüssel liefert
  final bool matches;
  final bool stepsAvailable;              // false bei anderem Verfahren als SHA-256 mit RSA (PKCS#1 v1.5)
}

SignatureSteps signatureSteps(Certificate cert, Certificate keyCert);

class ChainLink {
  final Certificate cert;
  final Origin origin;                    // presented, sentAlong, directory
  final bool issuerFound;
  final bool? signatureMatches;           // null, wenn kein Aussteller gefunden
  final List<Defect> defects;             // Mängel, die an diesem Zertifikat hängen
}

List<ChainLink> traceChain(
  Certificate cert,
  List<Certificate> presentedChain,
  DirectorySnapshot directory,
  List<Defect> defects,
);
```

(Konstruktoren weggelassen.)

Hinweise zur Umsetzung:

- **Signatur öffnen:** Bei RSA ist das die Rechnung `signatur.modPow(e, n)` mit den Zahlen des öffentlichen Schlüssels (`BigInt`). Hat das Ergebnis die Form einer PKCS#1-v1.5-Signatur (Auffüllung, dann die Kennung für SHA-256, dann 32 Bytes), sind diese 32 Bytes `digestFromSignature`. Sonst ist `digestFromSignature` leer, und die Werkbank zeigt den Anfang von `rawOpened` als „kein lesbares Ergebnis". Führende Nullen gehen bei `BigInt` verloren und müssen bis zur Länge des Schlüssels ergänzt werden.
- **`matches`** muss immer dasselbe ergeben wie die gewöhnliche Signaturprüfung von `pointycastle` (`RSASigner`). Dafür gibt es einen Test (§9). Als Vergleich dient die reine Prüfung der Signatur über den Inhalt mit dem öffentlichen Schlüssel, nicht eine Methode, die zusätzlich Aussteller- und Inhabernamen vergleicht – die Werkbank prüft bewusst auch gegen Zertifikate mit unpassendem Namen.
- **Manipulationsversuch** (Station B): Der veränderte Inhalt lässt sich bilden, indem in den `tbsCertificateBytes` nur die Basiseinschränkung ersetzt wird; alles andere bleibt Byte für Byte gleich. Gespeichert wird davon nichts.
- **`traceChain`** rechnet keine Mängel aus. Es bekommt die Mängel von `checkCertificate` und ordnet sie den Gliedern zu.
- **Sonderaufträge** haben alle dieselbe Form, damit neue Arten ohne Änderung am Spielablauf dazukommen: `Instance build(context, random)` (Ausprägung mit sichtbarem Teil und Lösung), `bool check(instance, answer)` (gelöst?) und `Resolution resolve(instance, answer)` (Lösung, markierte Fehler, Erklärtext). Eine Art meldet sich mit Kennung und Mindestrunde in einem Verzeichnis der Arten an; die Ziehung ([`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §14.2) kennt nur dieses Verzeichnis.
- **Stand einer Station:** Der Server führt je Firma und Station, welcher Schritt erreicht ist (`StationRun`) und ob es je einen Fehlgriff gab (`StationProgress`). Die richtigen Antworten der Entscheidungen bleiben auf dem Server; der Client schickt die gewählte Antwort und erhält „richtig" oder die Erklärung.

### 7.2 Zertifikate lesen und bauen

Ein eigenes Modul in `domain/pki` baut und zerlegt Zertifikate, CSR und Sperrlisten im DER-Format. Nach außen zeigt es nur fachliche Typen (`Certificate`, `Csr`, `Crl`) und Funktionen zum Bauen, Lesen und Signieren; DER und `pointycastle` bleiben dahinter verborgen.

- **Umfang:** RSA, Signatur „SHA-256 mit RSA" und die Erweiterungen aus der Zertifikatsansicht ([`../spiel/Bildschirme.md`](../spiel/Bildschirme.md) §2.11), einschließlich Namensbeschränkung. Unbekannte Erweiterungen werden beim Lesen übergangen, nicht abgelehnt.
- **Inhalt unverändert behalten:** `tbsCertificateBytes` sind genau die Bytes aus der gelesenen Datei, nie eine Neukodierung. Sonst stimmt die Prüfsumme fremder Zertifikate nicht.
- **Fehlerhafte Eingaben** (abgeschnitten, falsche Längen, kein DER) führen zu einer verständlichen Ablehnung, nie zum Absturz des Servers.
- **Vorhandene Pakete:** `basic_utils` kann Teile davon, kennt aber in Version 5.8.2 keine Namensbeschränkung. Es darf als Hilfe dienen, aber nur hinter der Schnittstelle dieses Moduls.
- **DER:** `asn1lib` liest und schreibt die Elemente, `pointycastle` liefert RSA, Prüfsummen und Schlüsselerzeugung. Gelesen wird Ebene für Ebene mit `ASN1Object`, nicht mit `ASN1Parser`: Dieser scheitert (1.6.9) an T61- und BMP-Zeichenketten mit Umlauten. Zeichenketten und Zeiten dekodiert das Modul deshalb selbst. Für jede unbrauchbare Eingabe gibt es genau eine Ausnahme, `PkiException`; mehr als 64 KB werden nicht gelesen.
- **Fremde Verfahren:** SHA-1, SHA-384 und SHA-512 mit RSA werden geprüft, alle anderen Verfahren (PSS, EC) gelesen, ihre Signaturen gelten aber als nicht passend. Ebenso bei öffentlichen Exponenten über 32 Bit und Moduln über 8192 Bit, damit niemand den Server beschäftigen kann.
- **Private Schlüssel** erkennt `containsPrivateKey` in PEM und DER, unabhängig vom Lesen der Datei.
- **Schlüssel auf Vorrat:** Ein RSA-Schlüssel mit 2048 Bit braucht in Dart etwa 0,1 bis 0,3 Sekunden (gemessen am 28.12.2026). Der Server erzeugt Schlüssel deshalb im Hintergrund (eigenes Isolate) auf Vorrat, damit Vorgänge für 16 Firmen ohne Stocken erscheinen.

---

## 8. Was der Client nie erfahren darf

Das Spiel lebt davon, dass die Auflösung erst in der Abrechnung kommt. Deshalb gilt:

- Antworten an die Firmenansicht enthalten während einer Runde **nie** das richtige Urteil, die Mängel, das Kettenbild, die Katalogkennung oder den Hinweis, ob ein Vorgang ein Angriff ist. Ausnahmen wie in [`../spiel/Bildschirme.md`](../spiel/Bildschirme.md) §1.
- Vorgänge erhalten zufällige Kennungen, aus denen sich nichts ablesen lässt.
- Seriennummern, Zeitstempel, Machart, Namensraum und Dateinamen von erzeugten Zertifikaten dürfen Angriffe nicht von zulässigen Vorgängen unterscheidbar machen. Ein Test vergleicht die Machart mit einem echten XCA-Zertifikat.
- Die Lösung eines Sonderauftrags verlässt den Server erst mit der Auflösung nach der Abgabe.
- Private Schlüssel, die der Server hält, verlassen den Server nie.
- Katalog, Prüflogik und Lösungen stehen weder in `client` noch in `shared` (§4).
- Die Schnittstelle prüft bei jeder Anfrage, dass der Vorgang zur anfragenden Firma gehört.

Dafür gibt es eigene Tests (§9).

---

## 9. Tests

| Ebene | Was geprüft wird |
|---|---|
| **Katalog** | Für jeden Eintrag aus [`Katalog.md`](../spiel/Katalog.md): Der Szenario-Generator baut den Vorgang, der Verifikationskern meldet genau die angegebenen Mängel. Für zulässige Vorgänge: kein Mangel. Auch für jede getarnte Variante. |
| **Verifikationskern** | Jeder Punkt der Prüfliste einzeln, mit einem Zertifikat, das nur diesen Punkt verletzt, und einem einwandfreien Gegenstück. |
| **Zertifikate lesen und bauen** | Gebaute Zertifikate, CSR und Sperrlisten werden von OpenSSL angenommen und mit denselben Werten angezeigt; von OpenSSL gebaute und echte XCA-Exporte werden richtig gelesen; beschädigte Dateien werden abgelehnt. OpenSSL ist nur für diese Tests nötig, nicht für den Spielbetrieb. |
| **Werkbank und Kettenbild** | `signatureSteps`: `matches` stimmt für jedes Zertifikat des Katalogs und für die echten XCA-Exporte mit der Signaturprüfung von `pointycastle` überein; falscher Schlüssel liefert kein lesbares Ergebnis; veränderter Inhalt liefert eine andere Prüfsumme. `traceChain`: für K1, K2, K3 und Z3 und ein einwandfreies Zertifikat das erwartete Bild. Stationen: Durchlauf ohne Fehlgriff bringt die Punkte einmal, mit Fehlgriff oder beim zweiten Durchlauf nicht. |
| **Sonderaufträge** | Je Art: Die Musterlösung der gebauten Ausprägung gilt als gelöst, eine an einer Stelle veränderte nicht; zwei Ausprägungen mit verschiedenem Zufallsstartwert unterscheiden sich. Ziehung: keine Art zweimal je Spiel, Mindestrunde beachtet, seltener gezogene Arten zuerst. Ablauf: eine Abgabe, Frist, Pause, Rundenende – mit gestellter Uhr. Duell: Gruppenbildung bei gerader und ungerader Firmenzahl, gleiche Ausprägung und gleicher Zeitpunkt in der Gruppe, Sieg der ersten richtigen Abgabe, kein Sieger ohne richtige Abgabe. Einbruchsversuch: nur im Duell ziehbar; Zufallswahl nach Fristablauf; alle vier Kombinationen aus abgewehrt und eingedrungen; Dreiergruppe im Ring. |
| **Wertung** | Jede Zeile der Tabellen in [`Spielregeln.md`](../spiel/Spielregeln.md) §6 und jede Zeile der Punkttabelle im Game Design §8.2 als Testfall. |
| **Spielablauf** | Zustandswechsel, Fristen, Pause, Rundenende, Eilmeldung und Umlauf des gestohlenen Zertifikats – mit gestellter Uhr. |
| **Vorgangserzeugung** | Anteile und Wiederholungsregel – mit festem Zufallsstartwert. |
| **Geheimhaltung** | Antworten der Schnittstelle während einer Runde enthalten keine der in §8 genannten Angaben. `client` und `shared` hängen nicht von `server` ab. |
| **Client** | Widget-Tests für die Ansichten; der gebaute Client lädt im Browser ohne Internet und stellt keine Anfrage an fremde Server. |
| **Durchlauf** | Ein ganzes Spiel mit simulierten Firmen über die Schnittstelle: beitreten, Betriebsaufnahme, vier Runden mit Urteilen, Abrechnungen. Die simulierten Firmen stellen Zertifikate mit dem eigenen Modul (§7.2) aus statt mit XCA. |

Zertifikate, wie XCA 2.9.0 sie tatsächlich erzeugt, weichen in Einzelheiten von selbst gebauten ab. Deshalb gehört ein kleiner Satz echter XCA-Exporte als Testdaten ins Projekt: ein CA-CSR, je ein Kundenzertifikat mit den Vorlagen TLS_server und TLS_client, eines mit der CA-Vorlage, eine Sperrliste. Sie müssen von Hand in XCA erzeugt werden (siehe §11).

---

## 10. Speicher und Wiederanlauf

- **Datei:** In der SQLite-Datei (Startoption `--data-file`, Vorgabe `trustnet.sqlite`; Drift, Schemaversion 3) liegen Root, Nachbarfirmen, die fremde Root und Sub-CA für Angriffe sowie die Beispielkette der Werkbank-Stationen (Tabelle `authorities`), die Zähler der Ziehung (`side_task_draws`) und das laufende Spiel (`games`, `game_steps`). Dateien der Versionen 1 und 2 werden beim Start umgestellt.
- **Start:** Der Server belegt zuerst den Port, dann die Datei: Er sperrt bis zu seinem Ende `<Datei>.lock` daneben, denn zwei Server auf derselben Datei schrieben ihre Spiele durcheinander. Ist der Port oder die Datei vergeben, endet er mit Rückgabewert 69; nach einem Absturz gibt das Betriebssystem die Sperre frei, die leere Sperrdatei bleibt liegen. Fehlt die Datendatei, ist sie leer oder ohne Einträge (abgebrochener erster Start), werden Root, Nachbarfirmen, die fremden CAs und die Beispielkette erzeugt und in einer exklusiven Transaktion gespeichert; war ein zweiter Start schneller, gelten dessen Einträge. Keine Datei wird je gelöscht oder ersetzt: Ist sie beschädigt, unvollständig oder aus einer neueren Version, endet der Server mit einer Meldung und Rückgabewert 65, lässt sie sich nicht lesen oder schreiben, mit 74. Fehlen in einer älteren Datei nur die fremden CAs oder die Beispielkette, werden sie ergänzt. Das Zertifikat einer Nachbarfirma oder der fremden Sub-CA mit weniger als einem Jahr Restlaufzeit wird beim Start mit demselben Schlüssel neu ausgestellt, die Beispielkette als Ganzes. Liegt ein gespeichertes Spiel mit Schritten vor, geschieht das erst bei weniger als 30 Tagen, weil es sich mit anderen Zertifikaten nicht fortsetzen lässt.
- **Schrittprotokoll:** Das Spiel wird nicht als Abbild gespeichert, sondern als Folge seiner Schritte ([ADR 0001](../../adr/0001-game-state-as-journal.md)). Jede Änderung läuft im `GameService` durch einen Schritt von `RecordedGame`: Die Uhr des Spiels steht für den ganzen Schritt, der Zufall folgt mit SHA-256 aus einem neuen Startwert von 32 Bytes, und was von außen kommt (fertige Kundenschlüssel, Zählerstände der Ziehung, Signaturen des Servers), wird mitgeschrieben. Vergeht nur Zeit, entsteht ein Schritt nur, wenn sich dabei etwas geändert hat; Abfragen ändern nichts. Eine abgelehnte Anfrage ändert nichts und wird nicht gespeichert, auch nicht die Datei darin: Sie kann ein privater Schlüssel oder eine ganze XCA-Datenbank sein. Zufall, Zählerstände und Signaturen außerhalb eines Schritts sind ein Programmfehler, der sofort auffällt. Die Uhr des Spiels läuft nie zurück, auch wenn die des Computers gestellt wird.
- **Schreiben:** Niemand wartet darauf. Die Schritte werden der Reihe nach geschrieben; was sich nicht schreiben lässt, meldet der Server auf der Konsole und versucht es mit dem nächsten Schritt erneut, sodass nie eine Lücke entsteht. „Neues Spiel" verwirft, was vom alten noch nicht geschrieben ist. Bei einem Absturz fehlen höchstens die letzten Schritte.
- **Wiederanlauf:** Der Server spielt die Schritte erneut ab und zeigt dieselben Firmen, Vorgänge, Punkte und Runden; angemeldete Geräte bleiben angemeldet. Eine laufende Runde ist danach pausiert, als hätte die Lehrkraft beim letzten gespeicherten Schritt auf Pause gedrückt, und wird im Leitstand fortgesetzt. Der Leitstand meldet sich neu an: Seine Anmeldung, das Kennwort und die gewählte Adresse werden nicht gespeichert. Ein ganzes Spiel mit 15 Firmen und je 20 Vorgängen in vier Runden (rund 2200 Schritte, 5 MB) braucht dafür gebaut etwa 2 Sekunden.
- **Nicht fortsetzbar:** Der Kopf des Protokolls nennt Format, Konfiguration, Einstellungen und einen Fingerabdruck von Root, Nachbarfirmen und fremden CAs. Jeder Schritt trägt eine Kontrollzahl über seinen Inhalt, sein Ergebnis und die Kontrollzahl davor. Stimmt etwas davon beim Abspielen nicht (andere Programmversion, beschädigter Schritt, andere Root), beginnt der Server ein neues Spiel und nennt beim Start den Grund. Das alte Spiel bleibt unter seiner eigenen Nummer in der Datei. Das neue wird erst mit seinem ersten Schritt gespeichert; bis dahin versucht jeder Start das alte erneut, etwa mit der vorigen Programmversion.
- **Neues Spiel** im Leitstand löscht alle gespeicherten Spiele. Die Einstellungen des Leitstands bleiben.
- **Konfiguration:** Ein Spiel behält die Zahlenwerte, mit denen es begonnen hat, auch über einen Neustart. Eine geänderte `trustnet.yaml` gilt ab „Neues Spiel"; der Server sagt beim Start, wenn sie abweicht. Hat sich darin die Rundendauer oder die Vorgabe für Sonderaufträge geändert, geht sie dann der Einstellung im Leitstand vor.
- Root, Nachbarfirmen und fremde CAs werden beim ersten Start erzeugt und bleiben über „Neues Spiel" hinweg erhalten.

---

## 11. Offene technische Punkte

Diese Punkte lassen sich nur am echten System klären. Sie sind vor oder während der Umsetzung zu prüfen und das Ergebnis hier einzutragen.

| Punkt | Zu klären | Betrifft |
|---|---|---|
| CSR in XCA signieren | Im Quelltext von 2.9.0 nachgesehen: XCA setzt zuerst die Erweiterungen aus Vorlage und Reitern und kopiert dann aus dem Antrag nur solche, die noch fehlen. Mit übernommener Vorlage TLS_server bleibt der Wunsch `CA:TRUE` also wirkungslos (Vorlage setzt CA:FALSE), ohne Vorlage käme er ins Zertifikat; doppelte Erweiterungen entstehen nicht. Der Haken „Erweiterungen aus dem Zertifikatsantrag kopieren" (Copy extensions from the request) im Reiter „Herkunft" ist voreingestellt und lässt sich abschalten. Offen: am Programm bestätigen, auch das Zusammenspiel mit der gewählten Vorlage. | Z1; alternativer Name in ausgestellten Zertifikaten; Tutorial |
| Namensbeschränkung | Geklärt (29.12.2026): XCA signiert mit der Firmen-CA samt Name Constraints Kundenzertifikate wie gewohnt; OpenSSL und die Prüfliste nehmen die Kette an. Offen: ob beim Import eine Warnung erscheint. Ursprüngliche Frage: Importiert XCA 2.9.0 ein CA-Zertifikat mit der Erweiterung Name Constraints (nicht kritisch) ohne Warnung, und signiert es damit Kundenzertifikate wie gewohnt? Falls nicht: Erweiterung weglassen; die Namensraum-Regel gilt dann allein durch das Verzeichnis. | Betriebsaufnahme (Spielregeln §2) |
| Vorlagen | Geklärt für `[default] TLS_server` (29.12.2026): Basic Constraints CA:FALSE (kritisch), Schlüsselverwendung mit Digital Signature, Key Encipherment, Non Repudiation und Key Agreement, Zweck nur TLS-Server, SAN als Kopie des CN, dazu Netscape-Felder; Laufzeit ein Jahr. Die Vorlage wirkt erst nach „Alles übernehmen"; sonst warnt XCA, das Zertifikat enthalte keine Erweiterungen. Offen: `TLS_client` und `CA` | Prüfliste Punkte 4 und 5; Hinweistexte |
| Import in XCA | Klickpfade zum Importieren von CSR und Zertifikaten; Verhalten beim Import eines Root-Zertifikats | Tutorial, Betriebsaufnahme |
| Sperrliste | Exportformat und ob XCA beim Widerruf einen Grund verlangt | Runde 4 |
| Signaturverfahren | Geklärt (29.12.2026): ja, mit der Voreinstellung SHA256. Ursprüngliche Frage: Signiert XCA 2.9.0 mit RSA-Schlüsseln und den mitgelieferten Vorlagen nach „SHA-256 mit RSA" (PKCS#1 v1.5)? Nur dann zeigt die Werkbank Einzelschritte für Schülerzertifikate. | Werkbank (Spielregeln §13.2) |
| Firewall | Fragt die Firewall auf dem Lehrerrechner beim Start nach, und erreichen die Schülerrechner den Server auf Port 4211? | Start |
| WebSocket im Schulnetz | Funktioniert der Live-Kanal, oder greift der Ersatz? | Live-Kanal |
| Auslieferung | `dart build cli` erzeugt einen Programmordner (Programm und SQLite-Bibliothek), dazu kommen der gebaute Client und die Konfiguration. Zu klären: Startet er auf dem Lehrerrechner ohne Warnung von Windows oder Virenschutz? | letzter Meilenstein |
| Flutter im Schulnetz | Am Entwicklungsrechner geklärt (28.12.2026): Der Client lädt über HTTP unter der Netzwerkadresse und stellt keine Anfrage an fremde Server, auch nicht bei Zeichen, die in den Schriften fehlen. Der erste Aufruf überträgt komprimiert etwa 4 MB; 35 gleichzeitige erste Aufrufe hat der Server am selben Rechner in etwa 13 Sekunden bedient, ohne das Netz mitzumessen. Offen: Verhalten und Dauer auf Schülerrechnern im Schulnetz. | M1 |
| Bedienung in Flutter Web | Geklärt (28.12.2026): Text lässt sich markieren; der PEM-Text erscheint vollständig markiert im Textfeld; Datei auswählen, hineinziehen und herunterladen funktionieren, mit nachgestellten Dateien geprüft. Markierten Fließtext kopiert Flutter selbst nur über `navigator.clipboard`, und das gibt es über HTTP nicht; deshalb steht kopierbarer Text im Client immer in `CopyableArea`, das über das Paket `pasteboard` kopiert. Auf Handys und Tablets fehlt dieser Ersatz noch. Offen: Strg+C und Strg+V und echte Dateien von Hand; „Bewegung verringern". | M1; [`../spiel/Bildschirme.md`](../spiel/Bildschirme.md) §1, §5 |
