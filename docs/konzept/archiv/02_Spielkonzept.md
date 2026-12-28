# Spielkonzept – „TrustNet": Eine Klasse betreibt das Vertrauensnetz

**Lerngruppe:** Fachinformatiker Systemintegration, 3. Ausbildungsjahr, Blockunterricht.
**Spielform:** Klassenspiel mit verdeckten Rollen (evidenzbasiertes Social-Deduction-Spiel), dynamische Teamzahl.
**Werkzeug:** XCA in einem Fenster, Spiel-Client (Browser) im zweiten Fenster.
**Voraussetzung:** symmetrische/asymmetrische Verschlüsselung und die Grundidee einer Signatur sind bekannt, aber noch nicht praktisch angewendet.
**Zeitrahmen:** Spiel **60–90 min** (Zielwert 75 min); Tutorial als **Vorbereitung** vorgelagert, Reflexion als **Nachbereitung** (Details in 03_Lernsituation.md).

---

## 1. Spielidee und Narrativ

Die Klasse betreibt gemeinsam das **Vertrauensnetz „TrustNet"** — eine fiktive digitale Wirtschaft, in der nichts ohne geprüfte Identität funktioniert. Jedes Team führt eine **Zertifizierungsstelle (CA)** als kleines Unternehmen unter einem **Firmenpseudonym**. CAs stellen Zertifikate für Kunden aus, prüfen fremde Zertifikate und reagieren auf Sicherheitsvorfälle.

Der Clou: **Eine (oder wenige) dieser Firmen sind insgeheim eine „Schattenstelle"** — eine illegitime CA, gespielt von einem verdeckten Schüler-Team. Sie stellt heimlich fehlerhafte Zertifikate aus und versucht, sie ins Netz zu schleusen, ohne aufzufliegen. Alle anderen Teams müssen die Schattenstelle **anhand kryptografischer Beweise entlarven**, bevor die Zeit abläuft. Es ist ein Verräter-Spiel — aber die Anklage zählt nur mit Beweis, nicht mit Bauchgefühl.

---

## 2. Bezug zu den Kompetenzen (Kurzüberblick)

| Kompetenzbereich | im Spiel gefördert durch |
|---|---|
| Fachwissen | Aufbau einer PKI, Funktion von Root/Sub-CA, Zertifikatsketten, Sperrung (CRL), X.509-Extensions, CA-Distrust |
| Fertigkeit | Schlüssel-/Zertifikatserzeugung in XCA, Signieren von CSR, Export in PEM, Ketten- und Sperrprüfung |
| Personale Kompetenz | Teamarbeit, evidenzbasiertes Argumentieren, kritische Prüfung, Entscheidung unter Zeitdruck und Unsicherheit |

> Vollständige SchuCu-Tabelle, Rahmenlehrplan-Abgleich und Bewertung: siehe **03_Lernsituation.md**.

---

## 3. Rollen (skaliert mit der Klassengröße, alle pseudonym)

```mermaid
flowchart TB
    Root["🏛️ TrustNet Root<br/>(verdecktes Schüler-Team, ehrlich)<br/>signiert Sub-CAs, widerruft im Showdown"]
    SubA["🏢 Firma A (Sub-CA)"]
    SubB["🏢 Firma B (Sub-CA)"]
    SubN["🏢 Firma n (Sub-CA)"]
    Shadow["🕶️ eine dieser Firmen<br/>ist insgeheim die Schattenstelle"]
    NPC["🤖 NPC-Kunden (Server)"]
    Root --> SubA
    Root --> SubB
    Root --> SubN
    NPC -.Aufträge.-> SubA
    NPC -.Aufträge.-> SubB
    Shadow -.identisch zu einer der Firmen.- SubA
```

| Rolle | Anzahl | Aufgabe | Sichtbar? |
|---|---|---|---|
| **TrustNet Root** | 1 Schüler-Team | Wurzelzertifikat, signiert Sub-CAs, vollzieht im Showdown den Widerruf | pseudonym, ehrlich |
| **Sub-CA / Firma** | Mehrheit der Teams | Kunden-CSR signieren, fremde Zertifikate prüfen, Verdacht melden | pseudonym |
| **Schattenstelle** | 1–2 dieser Firmen | wie Sub-CA, aber stellt heimlich Schad-Zertifikate aus | als Firma sichtbar, Rolle verdeckt |
| **NPC-Kunde** | Server | erzeugt Aufträge automatisch → klassengrößenunabhängig | – |

**Wichtig:** Auch die **Root ist pseudonym** und ehrlich. Wäre sie bekannt, könnte man dieses Team vorab aus dem Verdacht ausschließen. Die Root selbst ist im Grundspiel **nicht** die Schattenstelle (siehe Varianten in §12).

**Teamgröße:** 2 Lernende pro Firma (eine/r bedient XCA, eine/r Spiel und Dokumentation; Rollen wechseln).

---

## 4. Anonymität und geheime Rollen

Damit das Verräter-Spiel funktioniert, darf niemand wissen, welche Person hinter welcher Firma sitzt.

- Der **Server vergibt zufällige Firmenpseudonyme** und die geheimen Rollen. Nur Server und Lehrkraft kennen die Zuordnung Firma ↔ Team ↔ Rechner.
- **Aller Austausch läuft über den Server** (CSR einreichen, Zertifikat empfangen, prüfen, melden) — niemand geht physisch zu einem Rechner.
- **Diskussion und Anklage** laufen über eine **pseudonyme Tafel** im Client (Beiträge erscheinen als „Firma X sagt…"), ergänzt durch offene Klassendiskussion in der Aufdeckungsphase.
- **Geheime Rollen** erhält jedes Team beim Start als private Einblendung im Client (Mehrheit: „Du bist eine ehrliche CA. Finde die Schattenstelle." / Verdeckt: „Du bist die Schattenstelle. Schleuse Schad-Zertifikate ein, ohne aufzufliegen.").

**Ehrliche Einschränkung:** In einem gemeinsamen Raum ist perfekte Anonymität nicht erreichbar (Bildschirm-Einblick, Timing). Maßnahmen: Sitzordnung/Sichtschutz, Regel „Firmennamen nicht verraten", Anklage nur über die Server-Tafel. Das verbleibende Raten ist Teil des Spielreizes.

---

## 5. Tutorial (Vorbereitung) – Einführung in XCA

Dem Spiel **vorgelagert**: Die Teams lernen XCA kennen und bauen ihre CA-Infrastruktur auf (Datenbank, Root, Sub-CA-Antrag, Signieren, Server-Zertifikat, Sperrung/CRL). Jeder Schritt wird im Client geführt und **automatisch geprüft**; ein bestandener Schritt schaltet den nächsten frei.

- **Auslieferung:** als **In-Game-Ablauf**, nicht als Papier-Arbeitsblatt.
- **Richtzeit:** ca. **75 min** (20-min-Refresher bei Vorkenntnissen).
- **Schritt-für-Schritt-Plan, Zeittaktung je Schritt, exakte XCA-2.9.0-Klickpfade, Prüfkriterien (P1–P6) und Differenzierung:** siehe **`Tutorial_InGame.md`** (Single Source – hier bewusst nicht wiederholt).

Didaktisch zentral: Das Tutorial macht **Signatur** und **Zertifikatskette** erstmals praktisch erfahrbar – genau diese Handgriffe sind später die Werkzeuge, um die Schattenstelle zu entlarven.

---

## 6. Spielablauf (Zielwert 75 min, Rahmen 60–90)

```mermaid
flowchart LR
    B["Briefing & Setup<br/>10 min"] --> R1["Runde 1<br/>Normalbetrieb & Beobachtung<br/>20 min"]
    R1 --> R2["Runde 2<br/>Audit & Verdacht<br/>20 min"]
    R2 --> A["Aufdeckung & Anklage<br/>15 min"]
    A --> S["Reveal & Showdown<br/>10 min"]
```

| Abschnitt | Inhalt | Sozialform | Zeit |
|---|---|---|---|
| Briefing & Setup | Pseudonyme & geheime Rollen verteilen, Trust-Anchor bestätigen | Plenum + Team | 10 min |
| Runde 1 – Normalbetrieb | Aufträge signieren; jedes Zertifikat geht zur Prüfung an andere Firmen; Schattenstelle schleust erste Schad-Zertifikate ein; **noch keine Anklage** | Partnerarbeit | 20 min |
| Runde 2 – Audit & Verdacht | schwerere Aufträge; Firmen reichen **Verdachtsmeldungen** ein (Zertifikat + benannter Mangel); Server bestätigt/verwirft sie | Partnerarbeit | 20 min |
| Aufdeckung & Anklage | Diskussion über die Server-Tafel; auf Basis **bestätigter** Beweise formelle Anklage einer Firma | Plenum | 15 min |
| Reveal & Showdown | Server lüftet die Zuordnung; bei korrekter Entlarvung **widerruft die Root die Sub-CA der Schattenstelle** und veröffentlicht die CRL | Plenum | 10 min |

> Das **Tutorial** ist *vorgelagerte Vorbereitung* (siehe §5) und nicht Teil dieser 75 min.

---

## 7. Aufgabentypen und Progression (einfach → schwer)

```mermaid
flowchart LR
    A["Stufe 1<br/>Einzelzertifikat<br/>signieren"] --> Bx["Stufe 2<br/>richtige Extensions<br/>(KeyUsage/SAN)"]
    Bx --> C["Stufe 3<br/>Kette aufbauen/<br/>prüfen"]
    C --> D["Stufe 4<br/>Sperrung & CRL"]
    D --> E["Stufe 5<br/>Schad-Zertifikat<br/>beweisen"]
```

| Stufe | Beispielauftrag | Zeitrahmen | Schwierigkeit |
|---|---|---|---|
| 1 | „Signiere den CSR von Kunde *Müller GmbH*." | 6 min | leicht |
| 2 | „Stelle ein TLS-Server-Zertifikat mit korrektem SAN und KeyUsage aus." | 8 min | mittel |
| 3 | „Validiere die Kette von Firma C bis zur Root." | 6 min | mittel |
| 4 | „Kunde meldet Schlüsselverlust — sperre das Zertifikat und veröffentliche die CRL." | 8 min | mittel/schwer |
| 5 | „Begründe mit Beweis, warum dieses Zertifikat ungültig ist." | 8 min | schwer |

Jede Aufgabe hat einen festen, im Client sichtbaren **Zeitrahmen**, damit sich niemand verzettelt; abgelaufene Aufträge geben reduzierte Punkte.

> **Auslieferung:** Auch die Spielaufträge sind **In-App-Inhalte** – sie erscheinen auf dem Auftragsboard des Clients, nicht als ausgeteilte Arbeitsblätter. Die Differenzierung erfolgt in der Implementierung: leichtere/schwerere Auftragsvarianten und abrufbare Hilfe-Hinweise statt separater Hilfe-/Zusatzblätter. Als einziges sinnvolles Papier bleibt eine knappe **Prüf-Referenzkarte** (Defekttypen + XCA-Kurzpfade), falls gewünscht.

---

## 8. Interaktion zwischen den Spielern

Hier entsteht das Gespräch in der Klasse:

- **Cross-Signing:** Sub-CAs lassen ihr Zertifikat von der Root signieren → server-vermittelte Aushandlung.
- **Gegenseitige Prüfung:** Jedes ausgestellte Zertifikat wird einer anderen Firma zur Validierung vorgelegt → genau hier entdeckt man Schad-Zertifikate.
- **Verdachtsmeldungen & Diskussion:** Firmen melden Verdacht (mit Beweis) und debattieren über die pseudonyme Tafel.
- **Showdown im Plenum:** Die gemeinsame Anklage und der Root-Widerruf sind ein Klassen-Ereignis.

```mermaid
sequenceDiagram
    participant K as Kunde (NPC/Firma)
    participant CA as Firma (Sub-CA)
    participant P as Prüfer (andere Firma)
    participant S as Server
    K->>CA: CSR einreichen
    CA->>CA: in XCA signieren, PEM exportieren
    CA->>S: Zertifikat einreichen
    S->>P: Zertifikat zur Prüfung zuweisen
    P->>S: Verdachtsmeldung (Zertifikat + Mangel)
    S->>S: objektiv verifizieren → bestätigt / verworfen
```

---

## 9. Die Schattenstelle: Was ist ein „Schad-Zertifikat"?

Die Entlarvung gelingt nur, wenn Mängel **objektiv** prüfbar sind. Die Schattenstelle stellt Zertifikate mit genau diesen (im Tutorial gelernten) Defekten aus:

| Defekt | Was die Prüfer-Firma feststellt | dahinterliegendes Lernziel |
|---|---|---|
| Kette führt nicht zur Root | Validierung gegen Trust-Store schlägt fehl | Vertrauensanker, Kettenprüfung |
| `CA:TRUE` auf einem Blatt-Zertifikat | unzulässige BasicConstraints | Bedeutung der Extensions, realer Angriffsvektor |
| falsche/fehlende KeyUsage/EKU | Zertifikat für den angegebenen Zweck ungültig | Verwendungszweck von Zertifikaten |
| Name außerhalb des erlaubten Namensraums | Subject/SAN nicht durch die CA gedeckt | Namensraum-Beschränkung, Mis-Issuance |
| gesperrt-und-neu-ausgestellt | Seriennummer/Identität trotz CRL erneut vergeben | Sinn der Sperrung |

**Bewusste Mehrdeutigkeit:** Auch ehrliche CAs dürfen sich gelegentlich *einen* Fehler leisten (der Server streut vereinzelt versehentliche Mängel ein). Erst ein **Muster** verrät die Schattenstelle — das erzeugt die zentrale Diskussion „Pech oder Absicht?".

### 9.1 Schwierigkeitssteuerung durch die Lehrkraft (Defekt-Konfiguration)

Damit das Spiel im 60–90-min-Rahmen bleibt, sind **nicht alle fünf Defekttypen gleichzeitig** aktiv — die Lernenden müssen pro Runde nur auf eine kleine, klar umrissene Menge achten. Die Lehrkraft stellt das im Server-Kontrollpanel ein:

| Einstellung | Wirkung |
|---|---|
| **Modus „fest"** | Lehrkraft wählt je Runde gezielt 1–3 Defekttypen (z. B. Runde 1 nur „Kette", Runde 2 „Extensions + Sperrung") |
| **Modus „Zufall"** | Server zieht die aktiven Defekttypen je Runde zufällig |
| **Anzahl aktiver Defekte/Runde** | Standard **2** (kürzer/leichter: 1; länger/schwerer: 3) |
| **Variation pro Runde** | aktive Defekte können je Runde wechseln (an/aus) |

**Empfehlung für die Zeiteinhaltung:** 2 aktive Defekttypen pro Runde, pro Runde wechselnd. Architektonisch sauber gelöst: Der Verifikations-Kern erkennt ohnehin *alle* Typen; die Lehrer-Einstellung ist reine Szenario-Konfiguration und wählt nur, welche die Schattenstelle produzieren darf und welche der Server als versehentliche Mängel einstreut (siehe 01_Technisches_Konzept.md, §6/§8). Es entsteht kein duplizierter Prüfcode.

---

## 10. Spielende, Siegbedingungen und Entlarvungskriterium

**Entlarvungskriterium:** Eine Firma ist *entlarvt*, wenn **≥ 3 bestätigte Verdachtsmeldungen** gegen sie vorliegen. Eine Meldung ist *bestätigt*, wenn der Server das angehängte Zertifikat objektiv als ungültig verifiziert. Da eine ehrliche CA keine Schad-Zertifikate besitzt, kann sie nicht „bestätigt" angeklagt werden — **Unschuldige sind strukturell geschützt**, eine reine Mehrheits-Abstimmung gibt es nicht.

```mermaid
flowchart TD
    Start["Spiel läuft"] --> Q{"≥ 3 bestätigte Meldungen<br/>gegen eine Firma?"}
    Q -- ja --> Win["Klasse gewinnt:<br/>Root widerruft Sub-CA der Schattenstelle"]
    Q -- nein --> T{"Zeit abgelaufen<br/>oder N Schad-Zertifikate akzeptiert?"}
    T -- "N akzeptiert / Zeit aus" --> Lose["Schattenstelle gewinnt"]
    T -- "noch Zeit" --> Start
```

| Seite | Sieg, wenn … |
|---|---|
| **Klasse (ehrliche CAs)** | die Schattenstelle vor Zeitablauf mit ≥ 3 bestätigten Meldungen entlarvt wird |
| **Schattenstelle** | N Schad-Zertifikate akzeptiert werden **oder** die Zeit abläuft, ohne dass die Schwelle erreicht ist |

**Showdown:** Bei korrekter Entlarvung führt die **Root-CA** den Widerruf des Sub-CA-Zertifikats der Schattenstelle in XCA durch und veröffentlicht die CRL — alle Zertifikate der Schattenstelle werden ungültig. Das demonstriert ein reales CA-Distrust-Ereignis.

---

## 11. Belohnungssystem (dem Spielziel untergeordnet)

Punkte ersetzen das Hauptziel nicht, sondern lenken das Verhalten:

| Größe | steigt durch | sinkt durch |
|---|---|---|
| **Punkte** | korrekt erledigte Aufträge (mehr bei höherer Stufe), **bestätigte** Verdachtsmeldungen | abgelaufene Aufträge |
| **Trust-Score** | korrekt ausgestellte/geprüfte Zertifikate | **Falschanklage** (gemeldetes Zertifikat ist in Wahrheit gültig), eigene Fehlausstellung |

Falschanklagen kosten also Trust-Score → das verhindert wahlloses Anklagen und zwingt zum Beweis. Ergänzend: **Abzeichen** für Tutorial-Meilensteine und ein **Live-Scoreboard** (über WebSocket). Der Score dient als Rangliste und Tiebreaker; über Sieg/Niederlage entscheidet allein die Entlarvung.

---

## 12. Skalierung und Varianten

| Klassengröße | Firmen (Sub-CA) | Root | Schattenstelle | Hinweis |
|---|---|---|---|---|
| klein (≤ 8) | 3 | 1 Schüler-Team | 1 | NPC-Kunden füllen Aufträge auf |
| mittel (12–18) | 5–7 | 1 Schüler-Team | 1 | mehr Cross-Signing und Prüfungen |
| groß (> 20) | 8+ | 1 Schüler-Team | 2 | zwei Schattenstellen, höhere Entlarvungsschwelle |

**Optionale Varianten (für erfahrene Gruppen):**

- **Kompromittierte Root:** die Root ist selbst die Schattenstelle — sehr schwierig und folgenreich, nur für geübte Klassen.
- **Mehrere Runden / Liga:** mehrere kurze Spiele mit wechselnden Rollen.

---

> **Querverweise:** Technik und Architektur in **01_Technisches_Konzept.md**; didaktischer Rahmen, SchuCu-Tabelle und Bewertung in **03_Lernsituation.md**.
