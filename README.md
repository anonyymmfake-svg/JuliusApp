# Julius APP (iOS / AltStore Classic)

Eigene iOS-App (**Julius APP**) mit automatischen 1-Klick-Updates über **AltStore Classic** (ohne Kabel im WLAN).

## Aktuelle Funktionen (v1.0)
- **Eieruhr** mit 4 Gargraden: **Weichgekocht**, **Wachsweich**, **Fest** und **Hartgekocht**
- Eigenes Bild & klare **Schritt-für-Schritt-Anleitung** pro Gargrad (10 Min Raumtemperatur vs. Kühlschrank, kochendes vs. kaltes Wasser, Abschrecken)
- Anpassbare **Eiergröße (S / M / L)** und **Starttemperatur (Raumtemp. / Kühlschrank)**
- Exakter **Countdown-Timer** mit Hintergrund-Benachrichtigung, Ton & Haptik

---

## Einmalige Einrichtung für kabellose 1-Klick-Updates

1. **Öffentliches GitHub-Repository anlegen** (z. B. `JuliusApp`) und diesen Ordner hochladen.
2. **GitHub Actions abwarten (~2–3 Min):**
   - Der Workflow `.github/workflows/build-and-release.yml` baut automatisch `JuliusApp.ipa`, erstellt ein GitHub Release und trägt die echten Download- und Icon-URLs automatisch in `docs/source.json` ein.
3. **Quelle in AltStore Classic hinzufügen (einmalig):**
   - In **AltStore** auf dem iPhone: **Browse → Sources (oben rechts) → `+`**
   - Diese URL einfügen (`<DEIN-USER>` und `<DEIN-REPO>` ersetzen):
     ```text
     https://raw.githubusercontent.com/<DEIN-USER>/<DEIN-REPO>/main/docs/source.json
     ```
   - Danach **Julius APP** direkt aus deiner Quelle installieren.

## Spätere Updates (ganz ohne Kabel!)
1. Neue Ideen in der App umsetzen und auf GitHub pushen.
2. Kurz warten, bis der GitHub-Actions-Build grün ist.
3. Auf dem iPhone im selben WLAN (AltServer läuft auf dem PC): **AltStore öffnen → My Apps → „Update“ neben Julius APP tippen**. Fertig!
