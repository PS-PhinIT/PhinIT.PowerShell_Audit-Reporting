# 🔍 Client Audit Tool

[![Version](https://img.shields.io/badge/version-0.1.2-blue.svg)](CHANGELOG.md)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blue.svg)](https://github.com/PowerShell/PowerShell)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](../LICENSE)

> **Umfassendes PowerShell Tool zur Analyse installierter Programme, laufender Prozesse und Programmnutzung auf Windows-Clients**

> Skript: [`Application_Audit.ps1`](Application_Audit.ps1) · Änderungen: [CHANGELOG.md](CHANGELOG.md)
>
> Die Version steht nicht im Dateinamen, sondern im Skript-Header, im Fenstertitel und in der [CHANGELOG.md](CHANGELOG.md).
>
> **Aktuelle Version:** 0.1.2 – 30.12.2026

---

## 🎯 Übersicht

Das **Client Audit Tool** ist ein leistungsstarkes PowerShell-basiertes Analysetool mit moderner WPF GUI, das entwickelt wurde, um umfassende Informationen über installierte Programme, laufende Prozesse und Programmnutzung auf Windows-Clients zu erfassen.

### Hauptmerkmale

- 🖥️ **Moderne WPF GUI** - Einheitliches PhinIT-Design (Vorlage: ActiveDirectory_Audit) mit Sidebar, Ergebnis-Karte und Statusanzeige
- 📦 **Umfassende Analyse** - Erfassung von installierten Programmen, Store Apps, Prozessen und mehr
- 💾 **Flexible Exports** - CSV und HTML Export-Optionen
- 🔍 **Intelligente Filter** - Ausschluss von Windows-Systemprogrammen
- 📊 **Detaillierte Berichte** - Übersichtliche Darstellung aller erfassten Daten
- ⚡ **Schnelle Ausführung** - Effiziente Datenerfassung im Hintergrund – die GUI bleibt während des Audits bedienbar (mit Fortschrittsanzeige)

---

## ✨ Features

### Audit-Kategorien

- ✅ **Installierte Programme** - Erfassung aller installierten Anwendungen (Registry-basiert)
- ✅ **Windows Store Apps** - Analyse aller UWP/AppX-Pakete
- ✅ **Laufende Prozesse** - Aktuelle Prozesse mit Speichernutzung
- ✅ **Prefetch-Analyse** - Zuletzt ausgeführte Programme anhand der Prefetch-Dateien
- ✅ **Autostart-Programme** - Run-/RunOnce-Schlüssel und Autostart-Ordner
- ✅ **Event-Logs** - Anwendungs-Event-Log-Analyse
- ✅ **Desktop-Verknüpfungen** - Erfassung aller Desktop-Shortcuts

### Export-Funktionen

- 📚 **Gesamtbericht** - Alle Kategorien erfassen und je Kategorie eine Datei (CSV, HTML oder beides) plus Übersicht im gewählten Ordner speichern
- 📊 **CSV Export** - Strukturierte Datenexports für Excel/Analyse
- 📄 **HTML Report** - Professioneller, druckfähiger Report mit Styling
- 🎨 **Formatierte Ausgabe** - Übersichtliche Tabellen und Zusammenfassungen

### Filter & Optionen

- ❌ **Windows-Programme ausschließen** - Filtert Microsoft/Windows System-Software
- 🔧 **Selektive Audits** - Wählen Sie nur die benötigten Kategorien
- 📁 **Automatische Organisation** - Strukturierte Ablage der Exports

---

## 📦 Voraussetzungen

### System-Anforderungen

- **Betriebssystem**: Windows 10/11 oder Windows Server 2016+
- **PowerShell**: Version 5.1 oder höher
- **Framework**: .NET Framework 4.5+
- **Berechtigungen**: 
  - Normale Benutzerrechte für grundlegende Audits
  - Administrator-Rechte empfohlen für:
    - Prefetch-Analyse
    - Vollständige Event-Log-Auswertung
    - System-weite Store Apps

### PowerShell-Module

Das Tool verwendet nur eingebaute Windows-Cmdlets - keine zusätzlichen Module erforderlich:
- `Get-ItemProperty` (Registry-Zugriff)
- `Get-AppxPackage` (Store Apps)
- `Get-Process` (Prozesse)
- `Get-WinEvent` (Event-Logs)

---

## 🚀 Installation

### Download & Ausführung

1. **Herunterladen**
   ```powershell
   # Klonen des Repositories
   git clone https://github.com/PS-PhinIT/PhinIT.PowerShell_Auditing-Reporting.git
   
   # Oder direkt die PS1-Datei herunterladen
   ```

2. **Ausführungsrichtlinie anpassen** (falls erforderlich)
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

3. **Script starten**
   ```powershell
   cd PhinIT.PowerShell_Auditing-Reporting\Application_Audit
   .\Application_Audit.ps1
   ```

### Alternative: Direkte Ausführung

Rechtsklick auf `Application_Audit.ps1` → **"Mit PowerShell ausführen"**

---

## 💻 Verwendung

### Grundlegende Bedienung

1. **Tool starten** - Führen Sie die PS1-Datei aus
2. **Optionen wählen** - Aktivieren/Deaktivieren Sie die gewünschten Audit-Kategorien
3. **Filter setzen** (optional) - Schließen Sie Windows-Programme aus
4. **Audit starten** - Klicken Sie auf "▶ Audit starten"
5. **Ergebnisse prüfen** - Wechseln Sie zwischen den Kategorien
6. **Export** - Exportieren Sie die Daten als CSV oder HTML

### GUI-Elemente

Einheitliches PhinIT-Design (Vorlage: ActiveDirectory_Audit):

```
┌──────────────────────────────────────────────────────────────────────────┐
│ Application_Audit v0.1.2                [Categories][Total Results] [Help][About]│
├───────────────────────┬──────────────────────────────────────────────────┤
│ 📊 Client Audit       │ Audit Results   Ansicht: [Kategorie ▼]           │
│ ▼ 🖥️ System           │          [Export] [Gesamtbericht] [Clear Results]│
│   Computer / Benutzer │ ┌──────────────────────────────────────────────┐ │
│   OS                  │ │                                              │ │
│ ▼ 📦 Audit-Kategorien │ │          DataGrid mit Ergebnissen            │ │
│   ☑ Programme …       │ │                                              │ │
│ ▼ 🔍 Filter           │ └──────────────────────────────────────────────┘ │
│   ☐ Windows-Programme │ Zusammenfassung: X Einträge                      │
│ [ ▶ Audit starten ]   │                                                  │
├───────────────────────┴──────────────────────────────────────────────────┤
│ Application_Audit | Version | Stand    ● Status  ▬▬ Fortschritt   © PhinIT | Link │
└──────────────────────────────────────────────────────────────────────────┘
```

- **Kopfzeile:** Zähler für erfasste Kategorien und Einträge, „Help“ (Kurzanleitung) und „About“ (Version/Stand).
- **Sidebar:** Systeminformationen, Audit-Kategorien und Filter als aufklappbare Bereiche.
- **Ergebnis-Karte:** Kategorie-Auswahl, Export (CSV/HTML), Ergebnisse löschen, Tabelle und Zusammenfassung.
- **Fußzeile:** Version/Stand, Statusanzeige (grün = bereit, gelb = Audit läuft, rot = Fehler/Hinweis), Fortschrittsbalken, Link zu www.phinit.de. Mehrzeilige Meldungen werden zusammengefasst, der vollständige Text steht im Tooltip.

---

## 🗂️ Audit-Kategorien

### 📦 Installierte Programme

Erfasst alle über die Windows Registry registrierten Programme.

**Datenquellen:**
- `HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*`
- `HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*`
- `HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*`

**Erfasste Informationen:**
- Programmname
- Version
- Publisher/Hersteller
- Installationsdatum
- Geltungsbereich (Computer, Computer 32 Bit, Benutzer)
- Installationspfad

---

### 🏪 Windows Store Apps

Listet alle installierten UWP/AppX-Pakete auf.

**Erfasste Informationen:**
- App-Name
- Version
- Publisher
- Installationspfad

---

### ⚡ Laufende Prozesse

Zeigt aktuell laufende Prozesse mit GUI-Fenstern.

**Erfasste Informationen:**
- Prozessname
- Prozess-ID
- Fenstertitel
- Speichernutzung (MB)

---

### 📊 Prefetch-Analyse

Analysiert Prefetch-Dateien zur Ermittlung der Programmnutzung.

**Hinweis:** Erfordert Administrator-Rechte

**Erfasste Informationen:**
- Programmname (aus Prefetch-Datei)
- Letzte Ausführung (Änderungszeit der Prefetch-Datei)
- Erste Ausführung (Erstellungszeit; nach einem Neuaufbau des Caches später)
- Dateigröße (KB)

---

### 🚦 Autostart-Programme

Erfasst Programme, die bei der Anmeldung starten: `Run`/`RunOnce` (Computer, 32 Bit, aktueller Benutzer) und die Autostart-Ordner. Aufgabenplanung und Dienste sind nicht enthalten.

**Erfasste Informationen:**
- Name
- Befehl
- Quelle (Registry-Schlüssel oder Ordner)

---

### 📝 Event-Logs

Analysiert Application Event-Logs (letzte 500 Events, IDs: 1000, 1001, 1002).

**Erfasste Informationen:**
- Zeitstempel
- Event-ID
- Level (Information/Warnung/Fehler)
- Quelle
- Nachricht (vollständig, einzeilig)

---

### 🔗 Desktop-Verknüpfungen

Erfasst alle Desktop-Shortcuts (Public + User Desktop, inkl. umgeleiteter/OneDrive-Desktop-Ordner).

**Erfasste Informationen:**
- Verknüpfungsname
- Ziel
- Vollständiger Pfad
- Speicherort (Public/User Desktop)
- Letzte Änderung

---

## 💾 Export-Optionen

### CSV Export

Als Ziel wird der tatsächliche Desktop-Ordner des Benutzers verwendet (inkl. Ordnerumleitung/OneDrive).

```
Desktop\Application_Audit_20260119_143052\
├── Installierte_Programme.csv
├── Windows_Store_Apps.csv
├── Laufende_Prozesse.csv
├── Prefetch_Analyse.csv
├── Autostart_Programme.csv
├── Event_Logs.csv
└── Programmverknüpfungen.csv
```

**Vorteile:**
- Excel/Power BI kompatibel
- Einfache Weiterverarbeitung
- Große Datenmengen unterstützt

---

### HTML Report

```
Desktop\Application_Audit_20260119_143052.html
```

Wird nur eine Kategorie ausgewertet, heißen Datei bzw. CSV-Ordner wie diese, z. B. `Installierte_Programme_20260119_143052.html`.

**Vorteile:**
- Professionelles Layout
- Sofort druckbar
- In jedem Browser öffenbar
- Vollständiger Report in einer Datei

**Report-Struktur:**
- Header mit System-Informationen (Computer, Benutzer, Datum)
- Je Kategorie eine Überschrift mit formatierter Tabelle
- Alle Werte werden HTML-kodiert ausgegeben (Schutz vor HTML-Injection)

---

## 🔧 Filter-Optionen

### Windows-Programme ausschließen

Filtert Microsoft/Windows-bezogene Software heraus:

**Gefiltert werden:**
- Publisher beginnt mit "Microsoft"
- Programmname beginnt mit "Microsoft" oder "Windows"
- Hotfixes mit KB-Nummer
- Software unter `Windows\System32`, `SysWOW64` oder `SystemApps`

Programme anderer Hersteller wie „Dell Command | Update“ bleiben erhalten.

In der GUI wirkt der Filter auf *Installierte Programme* und *Windows Store Apps*.

Derselbe Filter steht zusätzlich im Export-Dialog ("System-Programme ausschließen") zur Verfügung und wirkt dort auf *Installierte Programme* und *Windows Store Apps*.

**Anwendungsfälle:**
- Fokus auf Drittanbieter-Software
- Reduzierte Datenmenge
- Übersichtlichere Reports
- Lizenzaudits

---

## 📚 Beispiele

### Beispiel 1: Schnelles Software-Audit

```powershell
# 1. Script starten
.\Application_Audit.ps1

# 2. Nur "Installierte Programme" aktivieren
# 3. "Windows-Programme ausschließen" aktivieren
# 4. Audit starten
# 5. Als CSV exportieren
```

**Ergebnis:** Liste aller Drittanbieter-Software

---

### Beispiel 2: Vollständiges System-Audit

```powershell
# 1. Als Administrator starten (für Prefetch)
# 2. Alle Kategorien aktivieren
# 3. Keine Filter
# 4. Audit starten
# 5. Als HTML exportieren
```

**Ergebnis:** Vollständiger System-Report mit allen Informationen

---

### Beispiel 3: Prozess-Überwachung

```powershell
# 1. Nur "Laufende Prozesse" aktivieren
# 2. Audit starten
# 3. Nach Speichernutzung sortieren
```

**Ergebnis:** Übersicht der aktiven Anwendungen mit Ressourcennutzung

---

## 📝 Hinweise

### Performance

- **Schnelle Kategorien** (< 5 Sek.): Programme, Store Apps, Prozesse, Verknüpfungen
- **Mittlere Dauer** (5-15 Sek.): Prefetch, Inventar
- **Längere Dauer** (15-30 Sek.): Event-Logs bei großen Log-Dateien

### Berechtigungen

| Kategorie | Benutzer | Admin |
|-----------|----------|-------|
| Programme | ✅ | ✅ |
| Store Apps | ✅ | ✅ |
| Prozesse | ✅ | ✅ |
| Prefetch | ❌ | ✅ |
| Inventar | ✅ | ✅ |
| Event-Logs | ⚠️ (eingeschränkt) | ✅ |
| Verknüpfungen | ✅ | ✅ |

### Best Practices

1. **Regelmäßige Audits** - Monatlich für Software-Compliance
2. **Admin-Rechte** - Für vollständige Daten
3. **Filter verwenden** - Reduziert Datenmenge bei großen Umgebungen
4. **CSV für Analyse** - HTML für Reports/Dokumentation
5. **Vergleiche** - Speichern Sie Reports für Verlaufsanalysen

---

## 🔄 Changelog

Alle Änderungen sind in der [CHANGELOG.md](CHANGELOG.md) dokumentiert.

---

## 📜 Lizenz

Dieses Projekt ist unter der MIT-Lizenz lizenziert - siehe [LICENSE](../LICENSE) für Details.

---

## 👤 Autor

**Andreas Hepp**  
📧 Email: [Kontakt über Website](https://www.phinit.de)  
🌐 Website: [www.phinit.de](https://www.phinit.de)  
💼 GitHub: [PS-PhinIT](https://github.com/PS-PhinIT)

---

## 🤝 Beitragen

Contributions, Issues und Feature Requests sind willkommen!  
Fühlen Sie sich frei, das [Issues Page](https://github.com/PS-PhinIT/PhinIT.PowerShell_Auditing-Reporting/issues) zu besuchen.

---

## ⭐ Support

Wenn Ihnen dieses Projekt gefällt, geben Sie ihm bitte einen ⭐ auf GitHub!

---

## 🔗 Verwandte Projekte

- [PhinIT.PowerShell_ADGroups](https://github.com/PS-PhinIT/PhinIT.PowerShell_ADGroups) - Active Directory Gruppenverwaltung
- [PhinIT.PowerShell_ADPassword](https://github.com/PS-PhinIT/PhinIT.PowerShell_ADPassword) - AD-Kennwörter zurücksetzen (GUI)
- [PhinIT.PowerShell_easyONBOARDING](https://github.com/PS-PhinIT/PhinIT.PowerShell_easyONBOARDING) - Mitarbeiter-Onboarding Automation

---

**Entwickelt mit ❤️ in PowerShell**

*Letzte Aktualisierung: 14.10.2026*
