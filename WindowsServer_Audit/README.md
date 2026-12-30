# WindowsServer_Audit – WindowsServer_Audit (Windows Server Audit)

![Version](https://img.shields.io/badge/Version-0.6.1-blue)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-green)
![OS](https://img.shields.io/badge/OS-Windows%20Server-blue)

> Skript: [`WindowsServer_Audit.ps1`](WindowsServer_Audit.ps1) · Änderungen: [CHANGELOG.md](CHANGELOG.md) · Lizenz: [LICENSE](../LICENSE)
>
> Die Version steht nicht im Dateinamen, sondern im Skript-Header, im Fenstertitel und in der [CHANGELOG.md](CHANGELOG.md).
>
> **Aktuelle Version:** 0.6.1 – 30.12.2026

## 🚀 WindowsServer_Audit - Windows Server Audit

Bis zu 139 Audits, nach Themen gegliedert. Angezeigt werden nur die Reports der installierten Rollen und Anwendungen. Jeder Report lässt sich als CSV oder HTML exportieren.

### Audit-Bereiche

| Bereich | Reports |
|---------|---------|
| **System & Hardware** | System Overview, OS Details, Hardware, CPU, Memory, Storage, Time Synchronization, Pending Reboot |
| **Netzwerk & Firewall** | IP Configuration (IPv4/IPv6, DNS, DHCP), Network Adapters, Active Connections (TCP/UDP mit Prozess), Firewall Rules (Ports, Programme, Profile, GPO), Firewall Profiles |
| **Dienste, Aufgaben, Software** | Automatic/Running Services, Scheduled Tasks (Konto, Rechte, Aktion), Features, Programme, Recent/Missing Updates, Windows Update Settings |
| **Security Baseline** | Local Administrators, Credential Protection, SMB & Legacy Protocols, TLS / SChannel, RDP & WinRM Security, Service Accounts & Paths, Autostart Entries, Audit Policy, PowerShell Security, Event Log Settings, BitLocker, LAPS Status |
| **Sicherheit & Ereignisse** | Microsoft Defender, UAC, lokale Benutzer und Gruppen, System-/Anwendungs-/Sicherheitsereignisse, Failed Logon Attempts, Account Lockouts, Privilege Use Audit |
| **Active Directory** | Domain Controllers, Domain/Forest Info, OUs, Domain Admins (rekursiv), Computer/Benutzer, FSMO, Replikation, Standorte, Trusts, Kennwortrichtlinie, DC-Dienste, dcdiag |
| **DNS & DHCP** | Konfiguration, Zonen, Forwarder, Cache, Scavenging, DNSSEC; Scopes, Reservierungen, Leases, Failover, autorisierte Server |
| **Dateidienste & Speicher** | File Shares, Share Permissions, FSRM-Quotas, Shadow Copies, DFS, Windows Server Backup |
| **Weitere Rollen** | IIS, Zertifikate/AD CS, RDS, Hyper-V, WSUS, NPS, KMS, WDS, Druckserver, Failover Cluster |
| **Server Applications** | SQL Server (Dienste, Konfiguration), Exchange, SharePoint, Apache, nginx, Tomcat, Caddy, MySQL/MariaDB, PostgreSQL, MongoDB, Redis/Memurai, Oracle, Firebird, Elasticsearch, FileZilla Server, OpenSSH, hMailServer, Docker, RabbitMQ, Jenkins, Grafana, Veeam, PRTG; dazu Detected Applications und Third-Party Services |

### Bewertung
Die Reports der Security Baseline und mehrere Bestandsreports enthalten eine Spalte **Bewertung** (`OK`, `Prüfen`, `Risiko`, `Info`). Sie vergleicht den gefundenen Wert mit der üblichen Härtungsempfehlung und ersetzt keine Prüfung im Einzelfall. Kennwörter und Wiederherstellungsschlüssel werden nie ausgegeben, nur ihr Vorhandensein.

### Kernfunktionen
*   **Rollen-Erkennung:** Beim Start werden Rollen und Server-Anwendungen erkannt. Seitenleiste und Gesamtbericht enthalten nur deren Reports. „Detected Roles & Applications“ zeigt das Ergebnis und erkennt nach Änderungen neu; schlägt die Erkennung fehl, erscheinen alle Reports.
*   **Konfiguration von Server-Anwendungen:** Die Reports lesen die aktiven Einstellungen aus der Konfigurationsdatei (z. B. `httpd.conf`, `nginx.conf`, `my.ini`). Kennwörter, Schlüssel und Tokens werden maskiert. Exporte vor der Weitergabe trotzdem prüfen.
*   **Hintergrundausführung** mit Fortschritt und Laufzeit; die GUI bleibt bedienbar.
*   **HTML-/CSV-Export** mit Dateinamen nach Bereich.
*   **Gesamtbericht:** alle angezeigten Audits nacheinander ausführen und je Bereich eine Datei (CSV, HTML oder beides) plus Übersicht im gewählten Ordner ablegen.

### 🖥️ Oberfläche
Einheitliches PhinIT-Design (Vorlage: ActiveDirectory_Audit):
*   **Kopfzeile:** Titel mit Version, Ergebniszähler „Results“, Buttons „Help“ (Kurzanleitung) und „About“ (Version/Stand).
*   **Sidebar (links):** Audit-Kategorien als aufklappbare Bereiche.
*   **Ergebnis-Karte (rechts):** Tabelle der Ergebnisse mit den Buttons „Export CSV“, „Export HTML“, „Gesamtbericht“ und „Clear Results“. Exportdateien heißen wie der Bereich, z. B. `Firewall_Rules_20261230_101500.csv`.
*   **Fußzeile:** Version/Stand, Statusanzeige (grün = bereit, gelb = Audit läuft, rot = Fehler), Fortschrittsbalken und Link zu www.phinit.de.


## 📋 Systemanforderungen
- **Windows Server 2016/2019/2022/2025**
- **PowerShell 5.1** oder höher
- **Administrator-Rechte** für vollständige Audit-Funktionalität
- **.NET Framework 4.7.2** oder höher (für WPF-GUI)

## 🚀 Installation & Verwendung

### Schnellstart
```powershell
# 1. Script herunterladen
# 2. PowerShell als Administrator starten
# 3. Ausführungsrichtlinie temporär ändern (falls erforderlich)
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process

# 4. Script ausführen
.\WindowsServer_Audit.ps1
```


### Tipps für beste Ergebnisse
- **Führen Sie das Tool als Domain Administrator aus** für vollständige AD-Audits
- **Prüfen Sie bei Problemen die Ausgabe im Output-Bereich** der GUI – Fehler einzelner Audit-Befehle werden dort protokolliert
- **Audits laufen im Hintergrund** – die GUI bleibt bedienbar; während eines Audits sind die Audit-Buttons gesperrt, die Fußzeile zeigt Status, Fortschritt und Laufzeit
- **Exportieren Sie Berichte als HTML** für bessere Lesbarkeit und Archivierung

## 📄 Changelog
Alle Änderungen sind in der [CHANGELOG.md](CHANGELOG.md) dokumentiert.
