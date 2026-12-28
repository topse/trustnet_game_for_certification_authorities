# Technisches Konzept – CA-Simulationsspiel „TrustNet"

**Kontext:** Lernsituation *Zertifikate am Beispiel einer Zertifizierungsstelle*, Fachinformatiker Systemintegration, 3. Ausbildungsjahr.
**Werkzeug:** [XCA – X Certificate and Key management](https://hohnstaedt.de/xca/)
**Spielform (festgelegt):** reines Klassenspiel, dynamische Spielerzahl, kein Einzelspieler.
**Rahmenbedingungen:** gemischte/unbekannte Client-Plattformen (Windows/Linux), Umsetzung durch die Lehrkraft selbst (wartbarer Code erforderlich).

---

## 1. Kernentscheidungen auf einen Blick

| Frage | Entscheidung | Begründung (Kurzfassung) |
|---|---|---|
| XCA als Fenster einbetten? | **Nein – nebeneinander betreiben** | Echtes Reparenting ist OS-abhängig und fragil; XCA ist eine eigenständige Qt-App. |
| Wie prüft das Spiel die Schüleraktionen? | **Einreichung von Artefakten (PEM), kryptografisch verifiziert** | Robust, von XCA entkoppelt, und „korrekt exportieren" ist selbst ein Lernziel. |
| Direktes Lesen der XCA-Datenbank? | **Optional, nur als Komfort im Tutorial** | XCAs `.xdb` ist lesbar, aber an Speicherzeitpunkt/Interna gekoppelt. |
| Mehrspieler-Modell | **Rollen-PKI über zentralen Server** | Bildet echte PKI-Rollen ab und erzwingt Kommunikation zwischen Teams. |
| Client | **Web-App (Browser)** | Löst die OS-Frage, per URL ausrollbar, läuft sauber neben XCA. |
| Backend | **Python + FastAPI + `cryptography`** | Beste X.509-Unterstützung, REST + WebSocket für Live-Spiel. |

---

## 2. Frage 1 – Lässt sich XCA als Fenster einbetten?

**Ergebnis: technisch möglich, aber nicht empfehlenswert. Stattdessen Side-by-Side-Betrieb.**

XCA ist eine eigenständige Qt-Desktop-Anwendung. Ein echtes Einbetten (das XCA-Fenster in die Spieloberfläche „reparenten") ginge nur über betriebssystemspezifische Window-Manager-Eingriffe (X11-XEmbed unter Linux, `SetParent` unter Windows). Das ist fragil, plattformabhängig und bei gemischten Clients nicht wartbar.

Saubere Lösung: **Zwei Fenster nebeneinander.** Das Spiel läuft im Browser, XCA in seinem eigenen Fenster. Ein kleines Launcher-Skript positioniert beide gekachelt.

```mermaid
flowchart LR
    subgraph Schuelerrechner["Schülerrechner (Windows oder Linux)"]
        direction LR
        Browser["Browser-Fenster<br/>Spiel-Client (TrustNet)"]
        XCA["XCA-Fenster<br/>Qt-Desktop-App"]
    end
    Browser -. "kein direktes Einbetten,<br/>zwei kooperierende Programme" .- XCA
```

Beide Programme kooperieren über **ausgetauschte Artefakte** (siehe Frage 2), nicht über eine technische Fenster-Kopplung. Das ist auf jedem Schulrechner reproduzierbar.

---

## 3. Frage 2 – Wie findet der Datenaustausch zwischen Spiel und XCA statt?

Das Spiel muss prüfen, was der Schüler in XCA getan hat. Dafür sind **drei Kanäle** möglich. Der zentrale Fund: XCA legt alle Daten in einer einzigen **SQLite-Datei** (`*.xdb`) ab, und Zertifikate, Requests (CSR) und CRLs sind **ohne** Datenbankpasswort lesbar (nur private Schlüssel sind verschlüsselt). Zusätzlich exportiert XCA in PEM/DER/PKCS#7/PKCS#12 und besitzt einen Kommandozeilenmodus.

### 3.1 Bewertung der drei Kanäle

| Kanal | Funktionsweise | Vorteil | Nachteil |
|---|---|---|---|
| **A) Artefakt-Einreichung** *(Hauptkanal)* | Schüler exportiert Zertifikat/CSR/CRL als PEM, fügt es im Spiel ein oder legt es in einen beobachteten Ordner; Spiel verifiziert kryptografisch | Robust, von XCA entkoppelt, didaktisch wertvoll (Export = Lernziel), ermöglicht Routing zwischen Teams | Schüler muss aktiv exportieren |
| **B) Direktes DB-Lesen** *(optionaler Komfort)* | Spiel öffnet dieselbe `.xdb` schreibgeschützt und prüft Zustand | Nahtlos, kein Export nötig | Gekoppelt an XCA-Interna; XCA schreibt nicht zwingend sofort → Timing-Risiko |
| **C) CLI-Brücke** | Spiel ruft `xca-console`/OpenSSL zur Inspektion auf | Skriptbar | Zusätzliche Prozess-/Pfadabhängigkeit |

**Empfehlung:** **A als Standard.** Es bildet den realen CA-Arbeitsablauf ab (eine CA händigt dem Kunden eine PEM-Datei aus), funktioniert plattformübergreifend und erlaubt das Weiterleiten von Artefakten zwischen Teams. Kanal B wird nur als optionale „Auto-Check"-Erleichterung im Tutorial angeboten.

### 3.2 Saubere Umsetzung: Port/Adapter (kein doppelter Code)

Damit der Verifikations-Kern **nicht** weiß, woher ein Artefakt stammt, definieren wir einen Port und dahinter austauschbare Adapter. So wird jeder Kanal einmal implementiert und die Prüflogik bleibt identisch.

```mermaid
flowchart TD
    Core["Verifikations-Kern<br/>(Domain: X.509, Ketten, CRL)"]
    Port{{"Port: ArtifactSource"}}
    A["PastedPemAdapter<br/>(Textfeld)"]
    B["WatchedFolderAdapter<br/>(Ordner-Überwachung)"]
    C["XcaSqliteAdapter<br/>(.xdb read-only)"]
    Core --> Port
    Port --> A
    Port --> B
    Port --> C
```

Ein neuer Eingabeweg = ein neuer Adapter, **ohne** Änderung am Kern. Das erfüllt direkt die Vorgabe „Code-Duplikation durch saubere Architektur vermeiden".

---

## 4. Frage 3 – Mehrspieler: Wie spielt eine ganze Klasse?

Die Idee kommt aus der Domäne selbst: Eine echte PKI besteht aus **mehreren Rollen mit gegenseitigen Abhängigkeiten**. Genau das erzwingt Kommunikation zwischen den Schülern.

### 4.1 Netz-Topologie

Jeder Schüler/jedes Team hat lokal Browser + XCA. Ein zentraler **Spiel-Server** (Lehrerrechner oder Raspberry Pi im Klassennetz) vermittelt alles.

```mermaid
flowchart TB
    Server["🖥️ Spiel-Server<br/>(Lehrerrechner / Raspberry Pi)<br/>Scoreboard · Auftrags-Marktplatz<br/>Trust-Store · CRL-Verteilpunkt"]
    T1["Team A (Root-CA)<br/>Browser + XCA"]
    T2["Team B (Sub-CA)<br/>Browser + XCA"]
    T3["Team C (Sub-CA)<br/>Browser + XCA"]
    Tn["Team n (Sub-CA)<br/>Browser + XCA"]
    T1 <--> Server
    T2 <--> Server
    T3 <--> Server
    Tn <--> Server
```

Der Server erzeugt zusätzlich **NPC-Kunden** (automatische Aufträge), damit das Spiel unabhängig von der Klassengröße funktioniert — bei wenigen Teams füllen NPCs auf, bei vielen Teams entsteht die Interaktion vor allem zwischen den Teams.

**Pseudonymität (für die Social-Deduction-Mechanik, siehe 02_Spielkonzept.md):** Jedes Team — auch die Root — tritt nur unter einem zufällig zugewiesenen **Firmenpseudonym** auf. Die Zuordnung Firma ↔ Team ↔ Rechner kennt ausschließlich der Server. Da aller Austausch server-vermittelt läuft, geht niemand physisch zu einem Rechner; die **Schattenstelle ist ein verdecktes Schüler-Team** (kein servergesteuerter Bot), das der Server lediglich kennt und dessen eingereichte Zertifikate er objektiv als gültig/ungültig verifiziert.

### 4.2 Beispiel-Interaktion (Routing über den Server)

```mermaid
sequenceDiagram
    participant B as Team B (Sub-CA)
    participant S as Spiel-Server
    participant A as Team A (Root-CA)
    B->>S: CSR für eigenes Sub-CA-Zertifikat einreichen
    S->>A: Auftrag „Sub-CA von B signieren" einstellen
    A->>A: in XCA signieren, Zertifikat als PEM exportieren
    A->>S: signiertes Zertifikat hochladen
    S->>S: Kette gegen Root prüfen, Punkte vergeben
    S->>B: signiertes Sub-CA-Zertifikat zustellen
```

Das technische Mehrspieler-Konzept ist damit tragfähig. Die spielerische Ausgestaltung (Rollen, Regeln, Gegner, Belohnung) steht im Dokument **02_Spielkonzept.md**.

---

## 5. Technologiewahl

| Schicht | Technik | Warum |
|---|---|---|
| Client | **Web-App im Browser** (HTML/CSS/JS, optional ein leichtes Framework) | Plattformunabhängig (löst „gemischte OS"), per URL verteilbar, läuft neben XCA |
| Backend | **Python + FastAPI** | REST + WebSocket aus einer Hand → Live-Scoreboard und Auftrags-Routing |
| Krypto-Verifikation | **`cryptography`-Bibliothek** (alternativ OpenSSL-Aufrufe) | Parsen von X.509/CSR/CRL, Signatur- und Kettenprüfung mit wenig Code |
| Persistenz | **SQLite** (Spielzustand) | Leichtgewichtig, kein DB-Server in der Schule nötig |
| Echtzeit | **WebSocket** | Scoreboard, Auftragseingänge, Incidents live |

Eine reine JS/TypeScript-Lösung (Node + `node-forge`) wäre möglich, aber Pythons `cryptography` ist für X.509 deutlich angenehmer und besser wartbar.

---

## 6. Clean-Architecture-Blueprint

Vier Schichten, **Abhängigkeiten zeigen immer nach innen** (Dependency Rule). Die Domäne kennt weder FastAPI noch XCA noch die Datenbank.

```mermaid
flowchart TB
    subgraph Interface["Interface (außen)"]
        REST["REST-/WebSocket-Endpunkte"]
        UI["Web-Client"]
    end
    subgraph Application["Application"]
        TaskSvc["Aufgaben-Service"]
        ScoreSvc["Scoring-/Belohnungs-Service"]
        FlowSvc["Spielfluss-/Phasen-Service"]
        ScenarioSvc["Szenario-Konfig<br/>(Defekt-Auswahl pro Runde)"]
    end
    subgraph Domain["Domain (innen, rein)"]
        Verify["PKI-Verifikation<br/>X.509 · Kette · KeyUsage · CRL"]
        Rules["Spielregeln · Trust-Score"]
    end
    subgraph Infra["Infrastructure"]
        Adapters["ArtifactSource-Adapter<br/>(PEM/Ordner/.xdb)"]
        Repo["Persistenz (SQLite)"]
        Crypto["Krypto-Adapter (cryptography/OpenSSL)"]
    end
    Interface --> Application --> Domain
    Infra --> Application
    Infra -. implementiert Ports .-> Domain
```

### 6.1 Vorgeschlagene Verzeichnisstruktur

```text
trustnet/
├── domain/              # reine Logik, keine Frameworks
│   ├── pki/             # X.509-Modell, Kettenprüfung, CRL-Prüfung
│   ├── scoring/         # Punkte, Trust-Score, Belohnungsregeln
│   └── ports/           # Schnittstellen (ArtifactSource, Repository, ...)
├── application/         # Services orchestrieren Domain + Ports
│   ├── tasks/
│   ├── game_flow/
│   ├── scenario/        # Defekt-Konfiguration (fest/Zufall, pro Runde)
│   └── scoring/
├── infrastructure/      # konkrete Adapter
│   ├── artifacts/       # PastedPem / WatchedFolder / XcaSqlite
│   ├── crypto/          # cryptography- / OpenSSL-Adapter
│   └── persistence/     # SQLite-Repository
└── interface/
    ├── api/             # FastAPI-Endpunkte, WebSocket
    └── web/             # Browser-Client
```

**Wirkung gegen Duplikation:** Die Prüfung „ist diese Zertifikatskette gültig?" existiert **einmal** in `domain/pki` und wird vom Tutorial-Check, vom Auftrags-Scoring und von der Audit-Funktion gleichermaßen genutzt.

---

## 7. Was der Verifikations-Kern prüft

Pro Aufgabentyp definiert die Domäne eine Prüfung. Beispiele:

| Aufgabe | Prüfung im Kern |
|---|---|
| Root-CA erstellt | selbstsigniert, `CA:TRUE`, `keyCertSign` gesetzt, Signatur valide |
| Sub-CA von Root signiert | Kette Sub→Root verifizierbar, `CA:TRUE`, Pfadlänge plausibel |
| Server-Zertifikat ausgestellt | korrekte `keyUsage`/`extendedKeyUsage`, SAN gesetzt, Name im erlaubten Namensraum (05_Regelwerk.md §7), Gültigkeit im Rahmen |
| Zertifikat gesperrt | Seriennummer steht in gültiger, signierter CRL der ausstellenden CA |
| Kette validieren (Prüfer-Rolle) | Spieler erkennt korrekt gültig/ungültig/gesperrt |
| Gefälschtes Zertifikat erkennen | Spieler vertraut der „Schattenstelle" **nicht** |

---

## 8. Deployment in der Schule

```mermaid
flowchart LR
    subgraph Klassennetz
        S["Spiel-Server<br/>(Pi oder Lehrerrechner)"]
        C1["Client 1"] --- S
        C2["Client 2"] --- S
        C3["Client n"] --- S
    end
```

- **Server:** ein Gerät genügt (Raspberry Pi reicht für eine Klasse). Start per einzelnem Befehl; Spielzustand in SQLite-Datei.
- **Ports:** der Client wird über HTTP/HTTPS auf den **Standardports 80/443** ausgeliefert, damit die Schüler nur eine schlichte URL (z. B. `https://trustnet.local`) eingeben müssen; der WebSocket läuft über dieselben Ports. Im Schulnetz sind keine Portfreigaben nötig.
- **Clients:** nur Browser nötig → keine Installation, OS egal.
- **XCA-Verteilung:** der **Begrüßungsbildschirm des Clients bietet XCA 2.9.0 als ZIP zum Download** an (der Server liefert eine statische Datei aus, z. B. `/downloads/xca-2.9.0.zip`). So nutzen alle exakt dieselbe Version — das macht die Tutorial-Menüpfade verlässlich und umgeht fehlende Installationsrechte (portable Windows-Variante; für Linux das Paket bzw. der Hinweis auf den Paketmanager). XCA ist quelloffen (GPL), die offizielle 2.9.0-Build wird einmalig vom Server bereitgestellt.
- **Lehrer-Kontrollpanel:** eine geschützte Server-Ansicht steuert den Spielablauf (Runden starten, Pseudonyme/Rollen vergeben) und die **Defekt-Konfiguration** (fest oder Zufall, Anzahl aktiver Defekte pro Runde). Diese Einstellungen sind reine **Szenario-Konfiguration in der Application-Schicht**; der Verifikations-Kern bleibt unverändert (siehe §6).
- **Kein Internet erforderlich**, reines LAN/WLAN. Das ist in Schulnetzen meist die einzige praktikable Variante.

---

## 9. Risiken und offene Punkte

| Punkt | Risiko | Maßnahme |
|---|---|---|
| Schulnetz blockt WebSocket/Ports | Mehrspieler fällt aus | vorab mit ein bis zwei Rechnern testen; Fallback per Polling |
| XCA-Versionen unterscheiden sich | abweichende Export-/Menüpfade | feste XCA-Version vorgeben, im Tutorial mit Screenshots |
| Schüler exportiert privaten statt öffentlichen Schlüssel | Sicherheits-Lerngelegenheit, aber Verwirrung | Spiel weist Einreichung mit privatem Schlüssel ausdrücklich ab und erklärt warum |
| Zeitbedarf des Tutorials unterschätzt | Blocktag gerät in Verzug | Tutorial als eigene Phase mit Pufferzeit (siehe Spielkonzept) |

> **Hinweis:** Dies ist ein Konzept; einzelne XCA-Menüpfade und API-Details sind vor der Umsetzung an der eingesetzten XCA-Version zu verifizieren.
