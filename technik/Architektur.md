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
| Die Lehrkraft startet den Server auf ihrem eigenen Rechner und schreibt die Adresse an die Tafel. | Start mit einem einzigen Befehl oder Doppelklick. Keine Installation mit Adminrechten, keine Datenbank, die getrennt läuft. |
| Schulnetz ohne Internet oder mit gesperrtem Internet. | Der Server liefert alles selbst aus. Keine Schriften, Skripte oder Stile von fremden Servern. |
| Schülerrechner mit Windows oder Linux, ohne Adminrechte. | Der Client ist eine Webseite. Einzige weitere Software ist XCA als portables Paket, das der Server zum Herunterladen anbietet. |
| Die Lehrkraft pflegt den Code selbst weiter. | Klare Schichten, wenig Abhängigkeiten, Tests für alle Regeln. |
| Eine Klasse: bis zu 16 Firmen, bis zu 35 Geräte. | Ein Prozess, eine SQLite-Datei. Keine Vorkehrungen für Lastverteilung. |

**Technikwahl** (aus dem früheren Konzept übernommen):

| Schicht | Technik | Grund |
|---|---|---|
| Server | Python, FastAPI | HTTP-Schnittstelle und Live-Kanal aus einer Hand |
| Kryptografie | Bibliothek `cryptography` | erzeugt und prüft Zertifikate, Anträge und Sperrlisten; kein Aufruf externer Programme |
| Speicher | SQLite | eine Datei, kein eigener Dienst |
| Live-Kanal | WebSocket, mit Abfrage in Abständen als Ersatz | Schulnetze blockieren WebSockets gelegentlich |
| Client | Webseite; Technik nach Wahl der Umsetzung | muss ohne Internet laufen; ein Verfahren ohne aufwendigen Bauschritt ist vorzuziehen |

**Adresse:** Der Server lauscht auf allen Netzwerkschnittstellen. Voreingestellt ist Port 80, damit die Adresse an der Tafel nur aus der IP-Adresse besteht; der Port ist einstellbar. Beim Start gibt der Server die Adressen aus, unter denen er im Netz erreichbar ist, und die Adressen von Projektion und Leitstand. Ausgeliefert wird über HTTP ohne Verschlüsselung. Folge: Der Browser gibt die Zwischenablage über HTTP nicht verlässlich frei, weder zum Lesen noch zum Schreiben; Einfügen in ein Textfeld, Kopieren aus einem markierten Textfeld und Hochladen von Dateien funktionieren ([`../spiel/Bildschirme.md`](../spiel/Bildschirme.md) §1).

---

## 2. Zusammenspiel mit XCA

- XCA ist ein eigenständiges Desktop-Programm. Es wird **nicht** in das Spiel eingebettet. Browser und XCA stehen nebeneinander.
- Spiel und XCA tauschen **Dateien** aus: Die Lernenden laden einen CSR aus dem Spiel herunter, bearbeiten ihn in XCA und laden das exportierte Zertifikat oder die Sperrliste im Spiel hoch. Das Exportieren und Importieren gehört zum Lernstoff.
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

Abhängigkeiten zeigen nur nach innen. Die innere Schicht kennt weder FastAPI noch SQLite.

```text
trustnet/
├── domain/                 # reine Logik, keine Ein-/Ausgabe
│   ├── pki/                # Verifikationskern, Erzeugen von Zertifikaten, CSR, Sperrlisten
│   ├── catalog/            # Katalogeinträge als Daten
│   ├── scenario/           # Szenario-Generator
│   ├── game/               # Spielzustände, Vorgänge, Vorgangserzeugung, Fristen
│   ├── sidetasks/          # Sonderaufträge: je Art ein Modul mit Bau, Prüfung der Abgabe, Auflösung
│   └── scoring/            # Wertungsfälle, Punkte, Netzvertrauen
├── application/            # Anwendungsfälle: beitreten, Urteil abgeben, Runde starten …
├── infrastructure/
│   ├── persistence/        # SQLite
│   ├── clock.py            # Uhr (austauschbar für Tests)
│   └── random.py           # Zufall (mit festem Startwert für Tests)
├── interface/
│   ├── api/                # HTTP-Schnittstelle, Live-Kanal
│   └── web/                # Firmenansicht, Projektion, Leitstand
├── config/                 # Konfigurationsdatei mit allen Zahlenwerten
└── tests/
```

**Sprache im Code:** Bezeichner auf Englisch. Die Zuordnung der deutschen Fachbegriffe zu den Namen im Code steht verbindlich in [`../GLOSSARY.md`](../GLOSSARY.md). Texte für Lernende auf Deutsch, an einer Stelle gesammelt (Katalog und eine Textdatei für die Oberfläche).

**Uhr und Zufall** werden überall als Abhängigkeit hereingereicht, nie direkt aufgerufen. Nur so lassen sich Fristen, Eilmeldungen und die Vorgangsauswahl testen.

---

## 5. Datenmodell (Vorschlag)

```mermaid
classDiagram
    class Game { state; current_round; network_trust; difficulty }
    class Round { number; started_at; ends_at; paused; pending_damage }
    class Company { name; slug; join_code; is_npc; operational; points }
    class CaCertificate { pem; fingerprint; replaced_at }
    class Crl { pem; published_at; serials }
    class Customer { number; name; slug }
    class Case { kind; desk; catalog_id; is_briefing; state; created_at; deadline; payload }
    class IssuedCertificate { pem; serial; defects; shown_count; complained }
    class Verdict { decision; reason; given_at }
    class ScoringEvent { case_kind; points; damage; visible_from_round }
    class HintPurchase { level }
    class TutorialProgress { step; passed_at }
    class SideTask { kind; round; appears_at; deadline; state; instance; answer; solved; duel_group; submitted_at; duel_won }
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
```

Erläuterungen:

- **Case** ist der Vorgang. `kind`: Antrag, Reklamation, Eilmeldung, Verbindungsanfrage. `payload` enthält, was die Firma sieht (Anschreiben, Akte, CSR oder Ziel und Kette), **und getrennt davon**, was nur der Server weiß (richtiges Urteil, Mängel, richtige Gründe, privater Schlüssel des Kunden).
- **IssuedCertificate** ist ein von einer Schülerfirma hochgeladenes Zertifikat. `defects` ist das Ergebnis der stillen Prüfung. `shown_count` zählt die Vorlagen an anderen Pforten.
- **ScoringEvent** ist das Wertungsereignis. Punkte und Netzvertrauen sind immer die Summe der Ereignisse; es gibt keinen zweiten Speicherort, der davon abweichen könnte.
- **SideTask** ist ein Sonderauftrag einer Firma ([`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §14). `instance` enthält die Ausprägung, getrennt in das, was die Firma sieht, und die Lösung. `answer` ist der gemeinsame Bearbeitungsstand der Firma. **SideTaskDrawCount** zählt je Art, wie oft sie in früheren Spielen gezogen wurde, und bleibt bei „Neues Spiel" erhalten.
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

**Live-Kanal:** Der Server meldet den Clients, *dass* sich etwas geändert hat (zum Beispiel „Firmenpult geändert", „Spielzustand geändert", „Verzeichnis geändert"); der Client ruft daraufhin den Stand neu ab. Das hält den Live-Kanal einfach und macht den Ersatz durch regelmäßiges Abfragen (alle 2 Sekunden) gleichwertig.

---

## 7. Verifikationskern (Vorschlag für die Schnittstelle)

```python
def check_certificate(
    cert: Certificate,
    presented_chain: list[Certificate],   # von der Gegenseite mitgeschickt
    directory: DirectorySnapshot,          # Root, Firmen-CAs, Namensräume, Sperrlisten
    purpose: Purpose,                      # TLS_SERVER oder TLS_CLIENT
    target_host: str | None,               # nur an der Pforte
    request: RequestContext | None,        # nur am Schalter: Akte, Anschreiben-Name
    now: datetime,
) -> list[Defect]: ...
```

- Die Funktion ist rein: gleiche Eingaben, gleiches Ergebnis. Sie liest nichts selbst.
- Sie wird an vier Stellen benutzt: stille Prüfung am Schalter, Wertung an der Pforte, Sofortprüfung im Tutorial, Tests des Katalogs.
- Die Werkzeuge der Pforte („Signatur prüfen", „Zertifikat zerlegen") sind eigene, kleinere Funktionen desselben Moduls.

### 7.1 Werkbank und Kettenbild

Regeln: [`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §13. Beides sind reine Funktionen im Modul `domain/pki`, ohne Datenbank und ohne Spielzustand:

```python
@dataclass(frozen=True)
class SignatureSteps:
    digest_of_content: bytes          # SHA-256 über cert.tbs_certificate_bytes
    digest_from_signature: bytes | None   # None, wenn sich die Signatur nicht öffnen lässt
    raw_opened: bytes                 # was die RSA-Operation mit dem öffentlichen Schlüssel liefert
    matches: bool
    steps_available: bool             # False bei anderem Verfahren als SHA-256 mit RSA (PKCS#1 v1.5)

def signature_steps(cert: Certificate, key_cert: Certificate) -> SignatureSteps: ...

@dataclass(frozen=True)
class ChainLink:
    cert: Certificate
    origin: Origin                    # PRESENTED, SENT_ALONG, DIRECTORY
    issuer_found: bool
    signature_matches: bool | None    # None, wenn kein Aussteller gefunden
    defects: list[Defect]             # Mängel, die an diesem Zertifikat hängen

def trace_chain(cert, presented_chain, directory, defects: list[Defect]) -> list[ChainLink]: ...
```

Hinweise zur Umsetzung:

- **Signatur öffnen:** Bei RSA ist das die Rechnung `pow(signatur, e, n)` mit den Zahlen des öffentlichen Schlüssels. Hat das Ergebnis die Form einer PKCS#1-v1.5-Signatur (Auffüllung, dann die Kennung für SHA-256, dann 32 Bytes), sind diese 32 Bytes `digest_from_signature`. Sonst ist `digest_from_signature` leer, und die Werkbank zeigt den Anfang von `raw_opened` als „kein lesbares Ergebnis". Die Bibliothek `cryptography` bietet dafür `RSAPublicKey.recover_data_from_signature`; für die Anzeige des Datenmülls wird `pow` gebraucht. Ob die Methode in der eingesetzten Version vorhanden ist und was sie genau zurückgibt, ist in deren Dokumentation nachzulesen.
- **`matches`** muss immer dasselbe ergeben wie die gewöhnliche Signaturprüfung der Bibliothek. Dafür gibt es einen Test (§9). Als Vergleich dient die reine Prüfung der Signatur über den Inhalt mit dem öffentlichen Schlüssel (`public_key.verify(...)`), nicht eine Methode, die zusätzlich Aussteller- und Inhabernamen vergleicht – die Werkbank prüft bewusst auch gegen Zertifikate mit unpassendem Namen.
- **Manipulationsversuch** (Station B): Der veränderte Inhalt lässt sich bilden, indem das Zertifikat mit geänderter Basiseinschränkung und einem Wegwerfschlüssel neu gebaut und dessen `tbs_certificate_bytes` verwendet wird. Gespeichert wird davon nichts.
- **`trace_chain`** rechnet keine Mängel aus. Es bekommt die Mängel von `check_certificate` und ordnet sie den Gliedern zu.
- **Sonderaufträge** haben alle dieselbe Form, damit neue Arten ohne Änderung am Spielablauf dazukommen: `build(context, random) -> Instance` (Ausprägung mit sichtbarem Teil und Lösung), `check(instance, answer) -> bool` (gelöst?) und `resolve(instance, answer) -> Resolution` (Lösung, markierte Fehler, Erklärtext). Eine Art meldet sich mit Kennung und Mindestrunde in einem Verzeichnis der Arten an; die Ziehung ([`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §14.2) kennt nur dieses Verzeichnis.
- **Stand einer Station:** Der Server führt je Firma und Station, welcher Schritt erreicht ist und ob es einen Fehlgriff gab (`TutorialProgress`, ergänzt um `station`, `step`, `had_miss`). Die richtigen Antworten der Entscheidungen bleiben auf dem Server; der Client schickt die gewählte Antwort und erhält „richtig" oder die Erklärung.

---

## 8. Was der Client nie erfahren darf

Das Spiel lebt davon, dass die Auflösung erst in der Abrechnung kommt. Deshalb gilt:

- Antworten an die Firmenansicht enthalten während einer Runde **nie** das richtige Urteil, die Mängel, das Kettenbild, die Katalogkennung oder den Hinweis, ob ein Vorgang ein Angriff ist. Ausnahmen wie in [`../spiel/Bildschirme.md`](../spiel/Bildschirme.md) §1.
- Vorgänge erhalten zufällige Kennungen, aus denen sich nichts ablesen lässt.
- Seriennummern, Zeitstempel und Dateinamen von erzeugten Zertifikaten dürfen Angriffe nicht von zulässigen Vorgängen unterscheidbar machen.
- Die Lösung eines Sonderauftrags verlässt den Server erst mit der Auflösung nach der Abgabe.
- Private Schlüssel, die der Server hält, verlassen den Server nie.
- Die Schnittstelle prüft bei jeder Anfrage, dass der Vorgang zur anfragenden Firma gehört.

Dafür gibt es eigene Tests (§9).

---

## 9. Tests

| Ebene | Was geprüft wird |
|---|---|
| **Katalog** | Für jeden Eintrag aus [`Katalog.md`](../spiel/Katalog.md): Der Szenario-Generator baut den Vorgang, der Verifikationskern meldet genau die angegebenen Mängel. Für zulässige Vorgänge: kein Mangel. Auch für jede getarnte Variante. |
| **Verifikationskern** | Jeder Punkt der Prüfliste einzeln, mit einem Zertifikat, das nur diesen Punkt verletzt, und einem einwandfreien Gegenstück. |
| **Werkbank und Kettenbild** | `signature_steps`: `matches` stimmt für jedes Zertifikat des Katalogs und für die echten XCA-Exporte mit der Signaturprüfung der Bibliothek überein; falscher Schlüssel liefert kein lesbares Ergebnis; veränderter Inhalt liefert eine andere Prüfsumme. `trace_chain`: für K1, K2, K3 und Z3 und ein einwandfreies Zertifikat das erwartete Bild. Stationen: Durchlauf ohne Fehlgriff bringt die Punkte einmal, mit Fehlgriff oder beim zweiten Durchlauf nicht. |
| **Sonderaufträge** | Je Art: Die Musterlösung der gebauten Ausprägung gilt als gelöst, eine an einer Stelle veränderte nicht; zwei Ausprägungen mit verschiedenem Zufallsstartwert unterscheiden sich. Ziehung: keine Art zweimal je Spiel, Mindestrunde beachtet, seltener gezogene Arten zuerst. Ablauf: eine Abgabe, Frist, Pause, Rundenende – mit gestellter Uhr. Duell: Gruppenbildung bei gerader und ungerader Firmenzahl, gleiche Ausprägung und gleicher Zeitpunkt in der Gruppe, Sieg der ersten richtigen Abgabe, kein Sieger ohne richtige Abgabe. Einbruchsversuch: nur im Duell ziehbar; Zufallswahl nach Fristablauf; alle vier Kombinationen aus abgewehrt und eingedrungen; Dreiergruppe im Ring. |
| **Wertung** | Jede Zeile der Tabellen in [`Spielregeln.md`](../spiel/Spielregeln.md) §6 und jede Zeile der Punkttabelle im Game Design §8.2 als Testfall. |
| **Spielablauf** | Zustandswechsel, Fristen, Pause, Rundenende, Eilmeldung und Umlauf des gestohlenen Zertifikats – mit gestellter Uhr. |
| **Vorgangserzeugung** | Anteile und Wiederholungsregel – mit festem Zufallsstartwert. |
| **Geheimhaltung** | Antworten der Schnittstelle während einer Runde enthalten keine der in §8 genannten Angaben. |
| **Durchlauf** | Ein ganzes Spiel mit simulierten Firmen über die Schnittstelle: beitreten, Betriebsaufnahme, vier Runden mit Urteilen, Abrechnungen. Die simulierten Firmen stellen Zertifikate mit `cryptography` aus statt mit XCA. |

Zertifikate, wie XCA 2.9.0 sie tatsächlich erzeugt, weichen in Einzelheiten von selbst gebauten ab. Deshalb gehört ein kleiner Satz echter XCA-Exporte als Testdaten ins Projekt: ein CA-CSR, je ein Kundenzertifikat mit den Vorlagen TLS_server und TLS_client, eines mit der CA-Vorlage, eine Sperrliste. Sie müssen von Hand in XCA erzeugt werden (siehe §11).

---

## 10. Speicher und Wiederanlauf

- Der gesamte Spielstand liegt in einer SQLite-Datei neben dem Programm.
- Nach einem Absturz oder Neustart des Servers läuft das Spiel im gespeicherten Zustand weiter. Eine laufende Runde gilt nach dem Neustart als pausiert; die Lehrkraft setzt sie im Leitstand fort.
- Root und Nachbarfirmen werden beim ersten Start erzeugt und bleiben über „Neues Spiel" hinweg erhalten.

---

## 11. Offene technische Punkte

Diese Punkte lassen sich nur am echten System klären. Sie sind vor oder während der Umsetzung zu prüfen und das Ergebnis hier einzutragen.

| Punkt | Zu klären | Betrifft |
|---|---|---|
| CSR in XCA signieren | Übernimmt XCA 2.9.0 beim Signieren Erweiterungswünsche aus dem CSR, und lässt sich das abstellen? Wie heißt die Einstellung? | Z1; alternativer Name in ausgestellten Zertifikaten; Tutorial |
| Namensbeschränkung | Importiert XCA 2.9.0 ein CA-Zertifikat mit der Erweiterung Name Constraints (nicht kritisch) ohne Warnung, und signiert es damit Kundenzertifikate wie gewohnt? Falls nicht: Erweiterung weglassen; die Namensraum-Regel gilt dann allein durch das Verzeichnis. | Betriebsaufnahme (Spielregeln §2) |
| Vorlagen | Genaue Namen der mitgelieferten Vorlagen für TLS-Server und TLS-Client und welche Erweiterungen sie setzen | Prüfliste Punkte 4 und 5; Hinweistexte |
| Import in XCA | Klickpfade zum Importieren von CSR und Zertifikaten; Verhalten beim Import eines Root-Zertifikats | Tutorial, Betriebsaufnahme |
| Sperrliste | Exportformat und ob XCA beim Widerruf einen Grund verlangt | Runde 4 |
| Signaturverfahren | Signiert XCA 2.9.0 mit RSA-Schlüsseln und den mitgelieferten Vorlagen nach „SHA-256 mit RSA" (PKCS#1 v1.5)? Nur dann zeigt die Werkbank Einzelschritte für Schülerzertifikate. | Werkbank (Spielregeln §13.2) |
| Port 80 | Lässt sich Port 80 auf dem Lehrerrechner ohne Adminrechte öffnen, und fragt die Firewall nach? | Start; sonst anderer Port und Adresse mit Portangabe |
| WebSocket im Schulnetz | Funktioniert der Live-Kanal, oder greift der Ersatz? | Live-Kanal |
| Auslieferung | Wie startet die Lehrkraft den Server ohne Python-Installation (zum Beispiel als gepacktes Programm)? | letzter Meilenstein |
