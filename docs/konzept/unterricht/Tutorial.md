# In-Game-Tutorial – Inhalts- & Implementierungsvorlage

| | |
|---|---|
| **Lernsituation** | TrustNet: Eine Zertifizierungsstelle betreiben |
| **Rolle dieses Dokuments** | Inhaltsquelle für das **im Spiel ausgeführte** Tutorial (geführter Ablauf + Auto-Check) und Implementierungs-/Lehrer-Referenz. **Kein** auszuteilendes Papier-Arbeitsblatt. |
| **Werkzeug** | XCA 2.9.0 (Download auf dem Beitrittsbildschirm des Spiels) |
| **Richtzeit** | ca. 90 min für die Schritte, dazu etwa 5 min für Beitritt und XCA-Start. Die Zeiten sind geschätzt und nicht erprobt. Reicht die Zeit nicht, wird Schritt 0.7 vor Runde 4 nachgeholt oder vorgeführt; die Stationen und Schritt 0.8 haben Vorrang. |
| **Zugehörig** | Spiel: [`../spiel/Game_Design.md`](../spiel/Game_Design.md) · Ablauf der Betriebsaufnahme: [`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §2 · Ansicht: [`../spiel/Bildschirme.md`](../spiel/Bildschirme.md) §2.2 |

> **Auslieferung:** Der Client zeigt die Schritte 0.1–0.8 und die beiden Werkbank-Stationen A und B nacheinander im Tutorial-Fenster an. Nach jedem markierten Prüfpunkt reicht das Team ein Artefakt ein; der **Auto-Check ✅** bestätigt den Schritt und schaltet den nächsten frei. Die *In-App-Hilfe* (für schwächere Teams) und die *In-App-Zusatzaufgaben* (für stärkere Teams) sind **Implementierungselemente** des Clients, keine separaten Blätter.

Aufzubauende Vertrauenskette:

```mermaid
flowchart LR
    Root["Root-CA<br/>(selbstsigniert, CA:TRUE)"] --> Sub["Sub-CA<br/>(aus deinem CSR signiert)"]
    Sub --> Host["Server-Zertifikat<br/>(TLS_server)"]
```

---

## Tutorial-Inhalt (vom Client angezeigt)

### Schritt 0.1 – Neue Datenbank anlegen · ⏱ 5 min
1. Menü **Datei → Neue Datenbank**.
2. Dateinamen wählen, z. B. `meine-ca.xdb`, und speichern.
3. Im Dialog **Neues Passwort** ein Passwort vergeben und mit **OK** bestätigen.

*In-App-Hilfe:* Ist *Neues Zertifikat* ausgegraut, ist keine Datenbank geöffnet (über *Datei → Datenbank öffnen* öffnen).

### Schritt 0.2 – Schlüsselpaar erzeugen · ⏱ 5 min
1. Reiter **Private Schlüssel** → **Neuer Schlüssel**.
2. Interner Name z. B. `Root-Schluessel`, Schlüsseltyp **RSA**, Schlüssellänge **2048** → **Erstellen**.

➡️ **✅ P1:** öffentlichen Schlüssel exportieren (Rechtsklick → *Export* → **PEM öffentlich (\*.pem)**) und einreichen.
*Warnung im Client:* Der **private** Schlüssel verlässt die Stelle nie; private Schlüssel werden bei der Einreichung abgewiesen.

### Schritt 0.3 – Root-Zertifikat (selbstsigniert) · ⏱ 12 min
1. Reiter **Zertifikate** → **Neues Zertifikat**.
2. Reiter **Herkunft:** **„Selbstsigniertes Zertifikat erstellen"** gewählt lassen; Vorlage **„[default] CA"** → **Alles übernehmen**.
3. Reiter **Inhaber:** Interner Name `Uebungs-Root`; Eindeutiger Name (CN `Übungs-Root <euer Firmenname>` – **nicht** „TrustNet Root", so heißt die Root des Spiels); unter **Privater Schlüssel** den `Root-Schluessel` wählen.
4. Reiter **Erweiterungen:** Zeitspanne (10 Jahre) ok.
5. **OK**.

➡️ **✅ P2:** Root-Zertifikat exportieren (Rechtsklick → *Export* → **PEM (\*.crt)**) und einreichen.
*In-App-Hilfe:* Fehlt `CA:TRUE`, wurde in 0.3.2 die Vorlage „[default] CA" nicht mit *Alles übernehmen* angewandt.

### Schritt 0.4 – Antrag (CSR) für die Sub-CA · ⏱ 10 min
1. Reiter **Zertifikatsanträge** → **Neuer Zertifikatsantrag**.
2. Reiter **Herkunft:** Vorlage **„[default] CA"** → **Alles übernehmen**.
3. Reiter **Inhaber:** Interner Name `Sub-CA` (so heißt später auch das Zertifikat: XCA übernimmt den Namen des Antrags), CN `Übungs-CA <euer Firmenname>`; **Erstelle einen neuen Schlüssel** (`SubCA-Schluessel`) → **Erstellen**.
4. **OK**.

➡️ **✅ P3:** CSR exportieren (Rechtsklick → *Export* → **PEM (\*.csr)**) und einreichen.

### Schritt 0.5 – CSR mit der Root signieren (Kette) · ⏱ 12 min
1. Reiter **Zertifikatsanträge:** Rechtsklick auf `Sub-CA` → **Unterschreiben**.
2. Reiter **Herkunft:** in **Unterschreiben** „Verwende dieses Zertifikat zum Unterschreiben" → **`Uebungs-Root`** wählen; Vorlage **„[default] CA"** → **Erweiterungen übernehmen**.
3. **OK**.

➡️ **✅ P4:** Sub-CA-Zertifikat exportieren (Reiter *Zertifikate*, **PEM (\*.crt)**) und einreichen. Geprüft wird die **Kette Sub-CA → Root**.
*In-App-Hilfe:* Erscheint die Sub-CA im Reiter *Zertifikate* eingerückt unter dem Root, ist die Kette korrekt.

### Werkbank-Station A – Signieren von Hand · ⏱ 4 min

*Regeln: [`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §13.4 · Ansicht: [`../spiel/Bildschirme.md`](../spiel/Bildschirme.md) §2.16. Auf der Werkbank liegt das Sub-CA-Zertifikat aus P4 mit dem Übungs-Root aus P2. Alle Werte sind die echten Werte dieser Zertifikate.*

**Einleitung im Client:** „In Schritt 0.5 hast du in XCA auf ‚OK' geklickt, und aus einem Antrag wurde ein Zertifikat. Hier siehst du an deinem eigenen Zertifikat, was XCA dabei getan hat."

| Nr. | Art | Auftrag und Anzeige | Antworten (✔ = richtig) mit Erklärung bei falscher Wahl |
|---|---|---|---|
| WA1 | Anzeige | „Die Root stellt den **Inhalt** des Zertifikats zusammen." Die Werkbank zeigt zwei Gruppen: *aus dem Antrag übernommen* (Inhaber, öffentlicher Schlüssel der Sub-CA) und *von der Root hinzugefügt* (Aussteller, Seriennummer, Gültigkeit, „CA: Ja"). Schaltfläche „Weiter". | – |
| WA2 | Entscheidung | „Welcher Schlüssel steht im Inhalt dieses Zertifikats?" | ✔ der öffentliche Schlüssel der Sub-CA · ✗ der private Schlüssel der Sub-CA – „Der private Schlüssel verlässt seinen Besitzer nie. Er stand auch nicht im Antrag." · ✗ der öffentliche Schlüssel der Root – „Die Root steht im Zertifikat nur mit ihrem Namen, als Aussteller. Ein Zertifikat bestätigt den Schlüssel des Inhabers." |
| WA3 | Handgriff | „Bilde die Prüfsumme des Inhalts." Schaltfläche „Prüfsumme berechnen"; der Wert erscheint. Darunter: „Ändert sich im Inhalt ein einziges Zeichen, kommt eine völlig andere Prüfsumme heraus." | – |
| WA4 | Entscheidung | „Aus der Prüfsumme wird jetzt die Signatur. Mit welchem Schlüssel?" Nach der richtigen Wahl erscheint die Signatur des Zertifikats; am Pfeil steht das Schloss-Symbol „privater Schlüssel der Root – liegt nur in deinem XCA". | ✔ mit dem privaten Schlüssel der Root · ✗ mit dem öffentlichen Schlüssel der Root – „Den kennt jeder. Eine Signatur, die jeder erzeugen könnte, beweist nichts." · ✗ mit dem privaten Schlüssel der Sub-CA – „Dann hätte die Sub-CA sich selbst bestätigt. Bestätigen soll die Root – und die besitzt diesen Schlüssel gar nicht." · ✗ mit dem öffentlichen Schlüssel der Sub-CA – „Der steht im Inhalt und ist für jeden lesbar. Damit könnte jeder signieren." |
| WA5 | Entscheidung | „Wer kann diese Signatur prüfen?" | ✔ jeder, der das Zertifikat der Root hat · ✗ nur die Root – „Zum Prüfen genügt der öffentliche Schlüssel, und der steht im Zertifikat der Root." · ✗ nur die Sub-CA – „Die Sub-CA ist der Inhaber. Prüfen kann jeder mit dem öffentlichen Schlüssel des Ausstellers." |

**Merksatz am Ende:** „Ein Zertifikat ist Inhalt plus Signatur. Die Signatur ist die Prüfsumme des Inhalts, verschlossen mit dem privaten Schlüssel des Ausstellers."

➡️ **✅ W-A:** alle Schritte erledigt. Ohne Fehlgriff beim ersten Durchlauf: +5 Punkte.

### Schritt 0.6 – Server-Zertifikat ausstellen & exportieren · ⏱ 15 min
1. Reiter **Zertifikate** → **Neues Zertifikat**.
2. Reiter **Herkunft:** Vorlage **„[default] TLS_server"** → **Alles übernehmen**; in **Unterschreiben** die **`Sub-CA`** als Signierer.
3. Reiter **Inhaber:** Interner Name und CN = FQDN, z. B. `www.kunde-mueller.de`; **Erstelle einen neuen Schlüssel** → **Erstellen**.
4. **Erweiterungen:** Zeitspanne prüfen. **OK**.

➡️ **✅ P5:** Server-Zertifikat als **PEM (\*.crt)** exportieren und einreichen. Geprüft: KeyUsage/EKU korrekt, Kette bis Root gültig.
*In-App-Zusatz (stärkere Teams):* unter „Erweiterungen" im Feld **X509v3 Subject Alternative Name** hinter `DNS:copycn` einen zweiten Namen ergänzen, z. B. `, DNS:kunde-mueller.de`. Den CN trägt die Vorlage von selbst ein; gelobt wird deshalb nur ein weiterer Name.

### Werkbank-Station B – Prüfen von Hand · ⏱ 6 min

*Auf der Werkbank liegt die Übungskette: Server-Zertifikat (P5), Sub-CA (P4), Übungs-Root (P2).*

**Einleitung im Client:** „Jemand legt dir dein Server-Zertifikat vor. Woher weißt du, dass es echt ist? Prüfe die Kette Glied für Glied."

| Nr. | Art | Auftrag und Anzeige | Antworten (✔ = richtig) mit Erklärung bei falscher Wahl |
|---|---|---|---|
| WB1 | Entscheidung mit Handgriff | Das Server-Zertifikat liegt auf der Werkbank. „Mit wessen öffentlichem Schlüssel öffnest du die Signatur?" Die Werkbank führt „Signatur öffnen" mit dem gewählten Schlüssel **wirklich aus** und zeigt, was herauskommt. | ✔ Sub-CA – eine Prüfsumme erscheint · ✗ Root – „kein lesbares Ergebnis": „Die Root hat die Sub-CA signiert, nicht dieses Zertifikat. Wer signiert hat, steht im Feld Aussteller." · ✗ das Server-Zertifikat selbst – „kein lesbares Ergebnis": „Das ist der Schlüssel des Inhabers. Die Signatur stammt vom Aussteller." |
| WB2 | Handgriff | „Bilde die Prüfsumme des Inhalts und vergleiche." Ergebnis: „gleich". Ergebnissatz wie im Spiel. | – |
| WB3 | Handgriff, dann Entscheidung | **Manipulationsversuch.** „Ein Angreifer ändert im Zertifikat ‚CA: Nein' in ‚CA: Ja'. Probier es aus." Schaltfläche „Inhalt verändern", dann erneut „Prüfsumme berechnen": Ergebnis „verschieden". Danach: „Was braucht der Angreifer, damit das veränderte Zertifikat wieder als echt durchgeht?" Schaltfläche „Zurücksetzen" stellt den echten Inhalt wieder her. | ✔ den privaten Schlüssel der Sub-CA · ✗ den öffentlichen Schlüssel der Sub-CA – „Den hat er längst, er steht im Zertifikat der Sub-CA. Damit kann man Signaturen nur öffnen, nicht erzeugen." · ✗ den privaten Schlüssel des Servers – „Damit könnte er sich als dieser Server ausgeben. Ein Zertifikat ändern kann er damit nicht." |
| WB4 | Entscheidung mit Handgriff | Das Sub-CA-Zertifikat liegt auf der Werkbank. „Und wer bestätigt die Sub-CA? Öffne ihre Signatur." Danach „Prüfsumme berechnen", Ergebnis „gleich". | ✔ Root · ✗ Sub-CA selbst – „kein lesbares Ergebnis": „Die Sub-CA hat sich nicht selbst signiert." · ✗ Server-Zertifikat – „kein lesbares Ergebnis": „Das Server-Zertifikat steht unter der Sub-CA, nicht über ihr." |
| WB5 | Handgriff, dann Entscheidung | Das Root-Zertifikat liegt auf der Werkbank. Die Werkbank öffnet seine Signatur mit seinem eigenen Schlüssel: „gleich". „Die Root hat sich selbst signiert, und die Signatur passt. Warum vertraust du ihr?" | ✔ weil ich sie als Vertrauensanker festgelegt habe – nicht wegen der Signatur · ✗ weil die Signatur passt – „Sich selbst signieren kann jeder. In Runde 1 legt man dir solche Zertifikate vor." · ✗ weil sie am Anfang der Kette steht – „Am Anfang einer Kette kann jede beliebige selbstsignierte Root stehen." |

| WB6 | Entscheidung | „Zertifikate sind öffentlich. Ein Angreifer kopiert dein Server-Zertifikat und legt es vor. Kann er sich damit als dein Server ausgeben?" | ✔ nein – beim Verbindungsaufbau muss die Gegenseite beweisen, dass sie den privaten Schlüssel zum Zertifikat besitzt, und den hat er nicht · ✗ ja, das Zertifikat ist ja echt – „Echt ist es. Aber es bestätigt nur, welcher öffentliche Schlüssel zu dem Namen gehört. Ausweisen kann sich nur, wer den privaten Schlüssel dazu hat." · ✗ ja, solange es nicht gesperrt ist – „Sperren muss man erst, wenn der **private Schlüssel** gestohlen wurde. Das Zertifikat allein nützt einem Dieb nichts. Darum geht es in Runde 4." |

**Merksatz am Ende:** „Eine Kette prüfen heißt: jede Signatur mit dem Schlüssel des Ausstellers öffnen – bis zu einem Zertifikat, dem du nicht wegen einer Signatur vertraust, sondern weil es dein Vertrauensanker ist. Im Spiel ist das die TrustNet Root aus dem Verzeichnis."

➡️ **✅ W-B:** alle Schritte erledigt. Ohne Fehlgriff beim ersten Durchlauf: +5 Punkte.

### Schritt 0.7 – Sperren & CRL veröffentlichen · ⏱ 12 min
1. Reiter **Zertifikate:** Rechtsklick auf das Server-Zertifikat → **Sperren**.
2. Rechtsklick auf die signierende **`Sub-CA`** → **CA → CRL erstellen** → **OK**.
3. Reiter **Sperrlisten:** Rechtsklick auf die CRL → **Export** → Format **DER** (oder PEM) → **OK**.

➡️ **✅ P6:** CRL einreichen. Geprüft: Seriennummer des gesperrten Zertifikats in gültiger, von der ausstellenden CA signierter CRL.
*In-App-Zusatz (stärkere Teams):* ein zweites Server-Zertifikat ausstellen, nicht sperren und beide exportieren. „Woran erkennt jemand, der nur die Dateien bekommt, welches gesperrt ist?“ (Lösung: an den Zertifikaten gar nicht, nur an der Sperrliste.)

### Schritt 0.8 – Betriebsaufnahme: eure Firma tritt dem TrustNet bei · ⏱ 10 min

Bisher habt ihr mit einem eigenen Übungs-Root gearbeitet. Dem vertraut außer euch niemand. Im Spiel gibt es **eine** Root für alle: die TrustNet Root. Sie wird vom Spiel betrieben. Eure Firma braucht eine eigene Zertifizierungsstelle, die von der TrustNet Root signiert ist.

1. Reiter **Zertifikatsanträge** → **Neuer Zertifikatsantrag**.
2. Reiter **Herkunft:** Vorlage **„[default] CA"** → **Alles übernehmen**.
3. Reiter **Inhaber:** Interner Name `Firmen-CA`, CN = `<euer Firmenname> CA`; **Erstelle einen neuen Schlüssel** (`Firmen-CA-Schluessel`) → **Erstellen**.
4. **OK**. Den Antrag exportieren (**PEM (\*.csr)**) und im Spiel einreichen.
5. Das Spiel signiert den Antrag sofort mit der TrustNet Root und bietet zwei Dateien an: **Root-Zertifikat** und **euer Firmen-CA-Zertifikat**. Beide herunterladen.
6. In XCA im Reiter **Zertifikate** → **Import**: zuerst das Root-Zertifikat, dann das Firmen-CA-Zertifikat importieren.

➡️ **✅ P7:** Der Antrag ist eingereicht und signiert. Im Reiter *Zertifikate* steht eure Firmen-CA eingerückt unter der TrustNet Root und trägt das Schlüsselsymbol (XCA hat den privaten Schlüssel dem importierten Zertifikat zugeordnet).

*In-App-Hilfe:* Steht die Firmen-CA nicht unter der TrustNet Root, wurde das Root-Zertifikat nicht importiert. Fehlt das Schlüsselsymbol, wurde der Antrag in einer anderen XCA-Datenbank erzeugt.

*Merksatz im Client:* „Ab jetzt signiert ihr jedes Kundenzertifikat mit der **Firmen-CA** – nicht mit dem Übungs-Root. Zertifikaten vom Übungs-Root vertraut im TrustNet niemand."

*Die frühere Mini-Reflexion am Ende des Tutorials entfällt. Ihre ersten beiden Fragen (privater Schlüssel, Bedeutung der Signatur) beantworten die Werkbank-Stationen; die dritte (Sperrliste) gehört in die Abrechnung von Runde 4.*

---

## Implementierungs- & Lehrerhinweise

### Auto-Check-Kriterien

Die Prüfungen benutzen denselben Verifikationskern wie das Spiel ([`../technik/Architektur.md`](../technik/Architektur.md) §7). In den Schritten 0.1–0.7 ist der Vertrauensanker der **Übungs-Root der Firma** (aus P2), nicht die TrustNet Root.

| Prüfpunkt | Artefakt | Prüfung |
|---|---|---|
| P1 | öffentlicher Schlüssel (PEM öffentlich) | wohlgeformt, RSA; **privater** Schlüssel wird abgewiesen |
| P2 | Root-Zertifikat | selbstsigniert, `CA:TRUE`, `keyCertSign`, Signatur gültig |
| P3 | CSR | wohlgeformter PKCS#10-Request, Request-Signatur gültig |
| P4 | Sub-CA-Zertifikat | derselbe Schlüssel wie im Antrag aus P3, Kette Sub-CA → Root verifizierbar, `CA:TRUE`, Pfadlänge plausibel |
| P5 | Server-Zertifikat | KeyUsage/EKU für TLS-Server, Kette bis Root gültig, (Zusatz: zweiter Name im SAN) |
| P6 | CRL | Seriennummer enthalten, durch ausstellende CA signiert und gültig |
| W-A | – (Werkbank-Station A) | alle Schritte WA1–WA5 erledigt; die richtigen Antworten stehen in der Tabelle der Station und bleiben auf dem Server |
| W-B | – (Werkbank-Station B) | alle Schritte WB1–WB6 erledigt |
| P7 | CSR der Firmen-CA | wohlgeformt, Signatur des Antrags gültig, RSA mit mindestens 2048 Bit; danach signiert die TrustNet Root automatisch ([`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §2). Den Import in XCA kann das Spiel nicht prüfen; die Firma bestätigt ihn mit einem Haken. |

### Werkbank-Stationen: Hinweise zur Umsetzung

- **Fehlende eigene Zertifikate:** Hat die Firma P2 und P4 (Station A) oder P2, P4 und P5 (Station B) nicht bestanden, benutzt die Station die Beispielkette des Koordinators ([`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §13.4). Die Einleitung lautet dann: „Dir fehlt noch ein eigenes Zertifikat aus den Schritten davor. Die Station benutzt deshalb eine Beispielkette." In den Texten steht dann „Beispiel-Root", „Beispiel-CA" und „`www.beispiel.test`" statt der eigenen Namen, und beim Schloss-Symbol in WA4 „liegt nur beim Aussteller".
- **Reihenfolge der Antworten:** je Durchlauf zufällig, damit niemand die Position abliest.
- **Fehlgriff:** jede falsche Antwort in einer Entscheidung, auch in WB1 und WB4. Handgriffe können nicht falsch sein.
- **Ein Schlüssel für zwei Zertifikate:** Haben zwei der eigenen Zertifikate denselben Schlüssel, würde eine falsche Antwort die Signatur öffnen. Auch dann benutzt die Station die Beispielkette und sagt das.
- **Kein Signaturverfahren für Einzelschritte** ([`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §13.2, letzter Absatz): Dann benutzt die Station ebenfalls die Beispielkette.
- **Vorführen:** Die Lehrkraft kann eine Station am Beamer mit der Beispielkette vormachen, indem sie in einem Browserfenster eine eigene Firma gründet.

### Was die Stationen sichern sollen
1. Der private Schlüssel erzeugt Signaturen; wer ihn hat, kann im Namen des Besitzers signieren. Nur der öffentliche Teil wird verteilt.
2. Der Aussteller bestätigt mit seiner Signatur, dass der **öffentliche Schlüssel** im Zertifikat zum angegebenen **Inhaber** gehört.
3. Jede Änderung am Inhalt macht die Signatur ungültig.
4. Eine passende Signatur allein begründet kein Vertrauen; am Ende der Kette steht ein festgelegter Vertrauensanker.
5. Ein Zertifikat ist öffentlich. Benutzen kann es nur, wer den privaten Schlüssel dazu besitzt.

### Typische Fehler
- *Alles übernehmen* mit „[default] CA" vergessen → P2 ohne `CA:TRUE`.
- privaten statt öffentlichen Schlüssel exportiert → P1 abgewiesen.
- falscher Signierer in 0.5 → P4-Kette nicht verifizierbar.
- CN ist kein FQDN (0.6) → P5-Warnung.
- CRL von falscher CA erzeugt (0.7) → P6 scheitert.

### Differenzierung (als In-App-Elemente umsetzen)
- **Schwächer:** Hilfe-Hinweise je Schritt einblendbar; 0.4/0.5 optional als geführte Demo vorab.
- **Stärker:** zweiter Name im SAN (0.6), zweites nicht gesperrtes Zertifikat zum Vergleich (0.7).

### Anbindung ans Spiel
Die Schritte 0.1–0.7 bauen eine **Übungskette** (Übungs-Root → Übungs-Sub-CA → Server-Zertifikat). Sie dient nur dem Verständnis und wird im Spiel nicht benutzt. Im Spiel arbeitet die Firma mit der **Firmen-CA aus Schritt 0.8**, die von der TrustNet Root des Spiels signiert ist.

Schritt 0.8 ist immer offen, auch wenn frühere Schritte noch fehlen ([`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §1). Die Schritte 0.1–0.7 schalten einander der Reihe nach frei. Schritt 0.1 hat keinen Prüfpunkt; die Firma bestätigt ihn mit „Erledigt“. Ein bestandener Schritt lässt sich neu einreichen, zum Beispiel nach Verlust der XCA-Datenbank; nimmt das Spiel eine andere Datei an, sind die Schritte danach (außer 0.8) wieder offen. Die Werkbank-Stationen A und B sind immer offen und schalten nichts frei; im Ablauf stehen sie nach 0.5 und nach 0.6, weil sie dort an die eben erzeugten Zertifikate anknüpfen.

Die Stationen bereiten Runde 1 unmittelbar vor: Dort prüfen die Lernenden an der Pforte jede Signatur mit denselben Handgriffen ([`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §13.3), und die Angriffe K1 (selbstsigniert) und K3 (gefälschter Aussteller) sind genau die Fälle aus WB5 und WB1.

Der häufigste Fehler in Runde 1 wird sein, ein Kundenzertifikat mit dem Übungs-Root oder der Übungs-Sub-CA zu signieren. Das Spiel fängt ihn nicht ab; er führt zu einer Reklamation ([`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §6.3). Der Merksatz in Schritt 0.8 bereitet darauf vor.

**Nicht im Tutorial, sondern im Spiel eingeführt:** das Importieren eines fremden CSR und das Signieren mit der Firmen-CA (Einweisungsfall Runde 1), die Vorlage für TLS-Client (Runde 2).

*(Menübezeichnungen: XCA 2.9.0. Vor dem Einsatz gegenzuprüfen: das Signieren eines CSR in 0.5 und der Import von Zertifikaten in 0.8 – siehe [`../technik/Architektur.md`](../technik/Architektur.md) §11.)*
