# Anleitung: Google-Projekt für Erry einrichten

Für Phase 0, Schritt 5. Dauer etwa 15 Minuten. Alles läuft in **deinem privaten Google-Konto** und ist kostenlos.

Die Klicks und Bestätigungen machst du selbst. Die Namen der Menüpunkte können je nach Stand der Google-Seite leicht abweichen. Wenn etwas anders aussieht, schick mir ein Bildschirmfoto.

---

## 1. Projekt anlegen

1. Öffne [console.cloud.google.com](https://console.cloud.google.com) und melde dich mit deinem privaten Google-Konto an.
2. Oben links auf die Projektauswahl klicken, dann **Neues Projekt**.
3. Name: **Erry**. Organisation: keine. Dann **Erstellen**.
4. Warten, bis das Projekt fertig ist, und es oben auswählen.

## 2. Drive-Schnittstelle einschalten

1. Menü (☰) → **APIs & Dienste** → **Bibliothek**.
2. Nach **Google Drive API** suchen, öffnen und auf **Aktivieren** klicken.

## 3. Zustimmungsseite einrichten

Das ist die Seite, die beim Anmelden in Erry erscheint.

1. Menü (☰) → **APIs & Dienste** → **OAuth-Zustimmungsbildschirm** (heißt teils auch **Google Auth Platform**). Dort **Los gehts** bzw. **Konfigurieren**.
2. **App-Informationen:** Name **Erry**, Support-E-Mail: deine Adresse.
3. **Zielgruppe:** **Extern**.
4. **Kontaktdaten:** deine Adresse.
5. Den Bedingungen zustimmen und **Erstellen**.

## 4. Berechtigungen (Scopes) eintragen

1. Im Bereich **Datenzugriff** auf **Bereiche hinzufügen oder entfernen**.
2. Diese zwei Einträge auswählen (über die Suche „drive“):
   - `.../auth/drive.file`: Erry darf seine eigenen Dateien anlegen und lesen.
   - `.../auth/drive.readonly`: Erry darf deine bestehenden Dateien lesen (für den Drive-Browser).
3. **Aktualisieren** und **Speichern**.

## 5. Veröffentlichungsstatus

1. Im Bereich **Zielgruppe** steht der Status zuerst auf **Test**.
2. Füge unter **Testnutzer** deine eigene Google-Adresse hinzu.
3. Lass den Status vorerst auf **Test**. Im Test prüfen wir, ob der Login nach 7 Tagen abläuft. Das ist einer der Punkte aus Schritt 5.

## 6. Anmeldedaten anlegen

Im Bereich **Clients** (oder **Anmeldedaten** → **Anmeldedaten erstellen** → **OAuth-Client-ID**):

**a) Für Mac und Windows**
- Anwendungstyp: **Desktop-App**
- Name: **Erry Desktop**
- **Erstellen**. Danach erscheinen eine **Client-ID** und ein **Clientschlüssel**.

**b) Für das iPhone**
- Anwendungstyp: **iOS**
- Name: **Erry iPhone**
- Bundle-ID: `app.erry.spike.drive`
- **Erstellen**. Danach erscheint eine **Client-ID**.

## 7. Daten an Claude geben

Schick mir nicht die Werte in den Chat. Leg stattdessen im Projektordner diese Datei an:

`spikes/drive/google_oauth.json`

```json
{
  "desktopClientId": "HIER die Client-ID von Erry Desktop",
  "desktopClientSecret": "HIER der Clientschlüssel von Erry Desktop",
  "iosClientId": "HIER die Client-ID von Erry iPhone"
}
```

Die Datei ist so eingestellt, dass Git sie nie hochlädt. Sag mir danach einfach Bescheid, dass sie da ist.

---

**Zur Sicherheit:** Der Clientschlüssel einer Desktop-App gilt bei Google nicht als echtes Geheimnis, weil er in jeder installierten App steckt. Trotzdem gehört er nicht in den Chat oder ins Repository.
