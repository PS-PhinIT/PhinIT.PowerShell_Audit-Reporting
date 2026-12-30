# Changelog – ActiveDirectory_Audit

Alle nennenswerten Änderungen an `ActiveDirectory_Audit.ps1` werden in dieser Datei dokumentiert.
Format angelehnt an [Keep a Changelog](https://keepachangelog.com/de/1.1.0/), Versionierung nach [SemVer](https://semver.org/lang/de/).

## [0.7.6] – 30.12.2026

Pull Request: [#11](https://github.com/PS-PhinIT/PhinIT.PowerShell_Audit-Reporting/pull/11) – sechste Audit-Runde.

### Behoben
- **Audit Policy Compliance:** Die wirksamen Einstellungen wurden auf deutschsprachigen Domänencontrollern nicht gelesen. Die Auswertung ist jetzt sprachunabhängig.
- **Nested Groups:** Nur Gruppen, die selbst im Kreis liegen, gelten als zirkulär; bisher auch alle Gruppen darunter.
- **Empty Groups:** Gruppen, die Konten als primäre Gruppe dienen (z. B. Domänen-Benutzer), gelten nicht mehr als leer. Für integrierte Gruppen gibt es keine Löschempfehlung mehr.
- **SYSVOL Health Check:** War die GPO-Liste nicht lesbar, wurden alle Ordner als verwaist gemeldet.
- **Privilege Escalation Paths / Schema Admin Paths:** Rechte auf einzelne unkritische Attribute zählen nicht mehr als Eskalationspfad, das Recht „sich selbst hinzufügen“ dagegen schon. Eine Zeile je Konto und Gruppe.
- **Kennwortrichtlinien:** Ein Höchstalter von 0 wird als „läuft nie ab“ angezeigt und bewertet.
- **krbtgt:** keine Empfehlung mehr, das Konto zu löschen; die Bewertung steht nur noch im Golden-Ticket-Bericht.
- **GPO Overview:** Nicht lesbare GPOs erscheinen als „Review“ statt als „nicht verknüpft“.
- **DSGVO:** Nie angemeldete Konten werden nach Kontoalter bewertet, statt pauschal mit 999 Tagen.
- **Risky Group Memberships:** Deutsche Gruppennamen mit Bindestrich werden richtig zugeordnet.

### Geändert
- **Bewertungen:** Deaktivierte Konten werden in den Konten- und Gruppenberichten höchstens als „Medium“ eingestuft. Dashboard, Abteilungsberichte und Heatmap rechnen nur mit aktiven Konten.
- **Department Statistics:** Der Score richtet sich nach dem Anteil betroffener Konten; ein Konto mit mehreren Befunden zählt einmal.
- **Compromise Indicators:** Zeilen ohne Befund stehen auf „Info“; Anmeldungen außerhalb der Arbeitszeit und alte Kennwörter sind niedriger eingestuft.
- **Darstellung:** Datumswerte einheitlich als `yyyy-MM-dd`; weitere Bewertungen (PASS, FAIL, Review, Fehlt usw.) sind im HTML-Bericht farbig markiert.

### Entfernt
- **Quotas and Limits:** Zeile zu GPOs mit langer Beschreibung (kein Grenzwert).

### Performance
- **GPO-Berichte:** Jede GPO wird im Gesamtbericht nur noch einmal geladen; sechs Berichte nutzen dieselben Daten.
- **DC-Erreichbarkeit:** einmal je Domänencontroller geprüft und 5 Minuten gemerkt. Antwortet ein DC nicht auf Ping, zählt der LDAP-Port.

## [0.7.5] – 30.12.2026

Pull Request: [#10](https://github.com/PS-PhinIT/PhinIT.PowerShell_Audit-Reporting/pull/10) – Stabiler Gesamtbericht.

### Hinzugefügt
- **Gesamtbericht:** Zeitlimit je Bericht (10, 30 oder 60 Minuten oder ohne; Vorgabe 30). Danach wird der Bericht beendet, in der Übersicht als „Zeitüberschreitung“ vermerkt und der nächste gestartet.
- **Gesamtbericht:** Das PowerShell-Fenster nennt jeden Bericht mit Nummer, Status und Dauer.

### Geändert
- **HTML-Berichte:** neues Layout, linksbündig über die volle Fensterbreite statt zentriert auf A4-Breite. Kopfbereich mit Domäne, Anzahl der Einträge und Erstellungszeit; Spaltenköpfe bleiben beim Scrollen sichtbar, Risiko- und Statuswerte sind farbig markiert, Zeilenumbrüche (z. B. Gruppenbäume) bleiben erhalten.
- **AD Health / Replikation:** Portprüfungen brechen nach 15 Sekunden ab (Obergrenze 120); der Bericht nennt den Grund.
- **Gesamtbericht:** Die Berichte laufen in einem eigenen, unsichtbaren PowerShell-Prozess. Das Fenster bleibt bedienbar und zeigt den laufenden Bericht samt Dauer; Abbrechen wirkt sofort und fragt vorher nach.

### Behoben
- **Gesamtbericht:** Stürzt ein Bericht ab, bleibt das Tool offen. Der Bericht steht als Fehler in der Übersicht, der Lauf geht mit dem nächsten weiter.
- **PowerShell-Fenster:** Ein Klick in das Fenster hielt das Tool an, bis Enter gedrückt wurde. Die Markierung per Maus (QuickEdit) ist jetzt abgeschaltet, solange das Tool läuft.
- **Bedienoberfläche:** Ein unerwarteter Fehler in einer Schaltfläche beendet nicht mehr das ganze Tool.
- **Nested Groups:** sehr lange Laufzeit bei stark verschachtelten oder zirkulären Gruppen; die Baumdarstellung ist auf 200 Einträge je Gruppe begrenzt.
- **Privilege Escalation Paths:** keine Warnungen zu „SamAccountName“ mehr bei verwaisten SIDs.

## [0.7.4] – 30.12.2026

Pull Request: [#9](https://github.com/PS-PhinIT/PhinIT.PowerShell_Audit-Reporting/pull/9) – Bereiche im Gesamtbericht auswählen.

### Hinzugefügt
- **Gesamtbericht:** Die Berichte lassen sich vor dem Start nach Kategorie oder einzeln an- und abwählen; „Alle“ und „Keine“ schalten die gesamte Liste um. Beim ersten Öffnen ist alles ausgewählt, danach bleibt die Auswahl bis zum Beenden des Tools erhalten.
- **Übersicht:** Bei einer Teilauswahl nennen die HTML-Übersicht und die Abschlussmeldung den Umfang, z. B. „12 von 145 Bereichen“.

## [0.7.3] – 30.12.2026

Pull Request: [#7](https://github.com/PS-PhinIT/PhinIT.PowerShell_Audit-Reporting/pull/7) – Gesamtbericht und fünfte Audit-Runde.

### Hinzugefügt
- **Gesamtbericht:** Der Button fragt Zielordner und Format (CSV, HTML oder beides) ab, führt dann alle Bereiche der Seitenleiste nacheinander aus und legt je Bereich eine eigene Datei ab. Die Dateien liegen in einem Unterordner mit Zeitstempel, zusammen mit einer Übersicht (Status, Anzahl, Dauer, Fehlertext; in der HTML-Fassung mit Links). Der Lauf ist zwischen zwei Bereichen abbrechbar; ein Fehler in einem Bereich beendet ihn nicht.
- **GPO Permissions:** Prüfung, ob Computerkonten die GPO lesen können (MS16-072).
- **DNS Health:** Alterung je Zone und Zonentransfer an beliebige Server.
- **Password Policy Summary:** bewertet Sperrschwelle, Komplexität, Kennwortverlauf und umkehrbare Verschlüsselung.

### Geändert
- **Password Expiring Soon** berücksichtigt fein abgestufte Kennwortrichtlinien und zeigt nur die nächsten 7 Tage.
- **Unused Service Accounts** meldet nur Konten, die länger als 90 Tage nicht angemeldet waren.
- **Dienstkonten-Reports** erkennen Dienstkonten einheitlich; Namensteile wie „svc“ zählen nur als eigenes Wort.
- **Risky Group Memberships:** Account, Server und Backup Operators gelten als „High“, Print Operators als „Medium“; verschachtelte Mitglieder sind enthalten.
- **Expired Passwords / Inheritance Breaks:** deaktivierte Konten bzw. durch AdminSDHolder geschützte Objekte und Systemobjekte gelten als „Low“.
- **Login Time Analysis:** Die Anzahl der Anmeldungen gilt nur für den abgefragten Domänencontroller; die Spalte heißt jetzt `LogonCountThisDC` und wird nicht mehr bewertet.
- **Security Dashboard:** kein Punktabzug mehr für Smartcard und `adminCount`; „weak“ heißt jetzt „older than 365 days“.
- **Mehrfachwerte** (z. B. Gruppen) stehen im Export als Text statt als Typname.

### Behoben
- **DNS Health** meldete „Healthy“, auch wenn die Prüfung nicht möglich war.
- **Replication Status:** Einträge ohne Fehler wurden als Fehler gezeigt, mehrere Spalten waren falsch, nur eine Partition wurde geprüft.
- **Kerberos-Ticketlaufzeiten** waren fest eingetragen; sie werden jetzt aus der Default Domain Policy gelesen.
- **Schema Extensions / Quotas:** Microsoft- und Fremderweiterungen wurden verwechselt; Schemaversionen teils falsch benannt.
- **High Privilege Service Accounts:** Gruppen wurden auf deutschen Systemen und bei Verschachtelung nicht erkannt.
- **Large Groups** brach bei mehr als 5000 Mitgliedern ab und zählte die primäre Gruppe nicht mit.
- **Deleted Objects Recovery:** Name enthielt den internen Zusatz `DEL:GUID`; ein Abfragefehler erschien als „keine Objekte“.
- **Locked Users / Administrators** brachen bei einem nicht lesbaren Konto ab.
- **Empty/Unlinked GPOs, GPO Permissions:** Eine nicht lesbare GPO beendete den ganzen Report.
- **Nested Groups:** Gruppen mit gleichem Namen wurden zusammengeworfen.
- **Viele Reports** zeigten und exportierten nicht alle Spalten oder rohe AD-Eigenschaften.
- **AdminSDHolder Objects** und **Schema Permissions** griffen aus der Abfrage auf die Oberfläche zu.

### Sicherheit
- **Password Spray Detection, NTLM Audit, Privileged Operation Tracking, Computer Trust Errors** werten die Ereignisse aller Domänencontroller aus statt nur eines einzelnen. Nicht erreichbare Domänencontroller werden gemeldet.
- **Advanced Delegation** erkennt sensible Einzelrechte (Kennwort zurücksetzen, Mitglieder ändern, SPN, RBCD, Key Credential, UAC).
- **SID History Abuse** prüft alle Objektklassen; privilegierte SIDs und SIDs der eigenen Domäne gelten als „Critical“.
- **Schema Permissions** wertete erweiterte Rechte nicht aus.
- **GPO Permissions:** Schreibrechte für breite Gruppen (z. B. „Jeder“, „Authentifizierte Benutzer“) gelten als „Critical“.
- **DSGVO/GDPR Compliance** erkennt deutsche Gruppennamen und meldet „hr“ nicht mehr innerhalb anderer Wörter.

### Entfernt
- Nicht wählbare und nicht umgesetzte Optionen der Topologie und der HeatMap.

### Performance
- **Honey Tokens, Security Dashboard, Service Accounts with SPN, Privilege Escalation Paths, Risky Memberships** fragen Daten einmal gesammelt statt je Objekt ab.

## [0.7.2] – 30.12.2026

Pull Request: [#6](https://github.com/PS-PhinIT/PhinIT.PowerShell_Audit-Reporting/pull/6) – vierte Audit-Runde.

### Hinzugefügt
- „Managed Service Accounts“ zeigt auch delegierte Konten (dMSA, Windows Server 2025) und erkennt deaktivierte Konten.

### Geändert
- Exchange-Report: Exchange 2016 gilt als „End of Life“; bei Exchange 2019 steht der Hinweis, dass der Support am 14.10.2025 endete.
- Security Dashboard: Die Punktzahl für privilegierte Konten ist 0, wenn keine Konten gelesen werden konnten. Die Angabe „MFA“ heißt jetzt „erzwungene Smartcard“, weil nur diese im AD erkennbar ist.

### Behoben
- **Privilege Escalation Paths:** Gruppen und Computer wurden immer als „Unknown Identity“ gemeldet.
- **Security Dashboard:** Eine verschachtelte Gruppe in einer Admin-Gruppe beendete die Zählung dieser Gruppe; Konten in mehreren Gruppen zählten mehrfach.
- **Admin Users:** Mitglieder verschachtelter Gruppen fehlten.
- **Compromise Indicators:** Mitglieder verschachtelter Admin-Gruppen wurden nicht geprüft.
- **Alle Reports:** Spalten, die in der ersten Zeile fehlten, erschienen weder in der Tabelle noch im Export (u. a. DCSync Rights, Users by Manager, Fehlertexte).
- **Empty Groups / Groups Without Owners:** Die Beschreibung war immer leer; Empty Groups empfahl dadurch zu oft das Löschen.
- **SYSVOL Health:** empfahl das Aufräumen verwaister GPO-Ordner, obwohl die Prüfung nicht möglich war.
- **Proxy Address Changes:** Änderungsdatum fehlte bei Benutzern ohne Proxy-Adresse.
- **Dynamic Distribution Groups:** kann ohne Exchange-Schema nicht mehr an einem unbekannten Attribut scheitern.
- Suche nach Gruppenmitgliedschaften, DCSync Rights und Privilege Escalation Paths funktionieren mit Namen, die ein Hochkomma enthalten (O'Brien).

### Performance
- „Admin Users“ fragt nicht mehr für jeden Benutzer der Domäne die Gruppen ab.
- „Service Accounts Overview“ prüft Duplikate in großen Domänen schneller.

## [0.7.1] – 30.12.2026

Pull Request: [#4](https://github.com/PS-PhinIT/PhinIT.PowerShell_Audit-Reporting/pull/4) – Report Builder und Security-HeatMap.

### Behoben
- **Report Builder:** Beim Hinzufügen eines Feldes erschien „Der Typ [System.Windows.ColumnDefinition] kann nicht gefunden werden“ (falscher Typname, richtig ist `System.Windows.Controls.ColumnDefinition`).
- **Security-HeatMap:** derselbe Fehler bei Zeilen und Spalten; die Kacheln lagen dadurch übereinander. Sie sind außerdem wieder nach Punktzahl sortiert.
- **Report Builder:** Spalten heißen jetzt `User DisplayName` statt `User.DisplayName`, weil die Tabelle Spaltennamen mit Punkt nicht anzeigen kann. Ebenso `Benutzer SAM` und `Gruppe SAM` bei Gruppenmitgliedschaften.

## [0.7.0] – 30.12.2026

Pull Request: [#3](https://github.com/PS-PhinIT/PhinIT.PowerShell_Audit-Reporting/pull/3) – Audit auf Sicherheit, Fehler, Performance und Report-Abdeckung.

### Hinzugefügt
- **DC Hardening:** LDAP-Signierung, Channel Binding, SMB-Signierung, SMBv1, NTLM-Ebene, LSA-Schutz, WDigest, Druckwarteschlange, Zertifikatszuordnung und Netlogon-Ausnahmen je Domain Controller (Remote-Registry).
- **Domain Security Settings:** Computerkonto-Kontingent, AD-Papierkorb, Tombstone Lifetime, `dSHeuristics`, Funktionsebenen, integrierter Administrator, krbtgt-Kennwortalter, Schema-Admins.
- **Shadow Credentials:** Konten mit hinterlegten Schlüsseln (`msDS-KeyCredentialLink`).
- **dMSA / BadSuccessor:** delegierte verwaltete Dienstkonten und Konten, die solche Objekte anlegen dürfen (Windows Server 2025).
- **Primary Group Anomalies:** Mitgliedschaften über `primaryGroupID`, die im Attribut `member` fehlen.
- **LAPS Permissions:** Wer darf LAPS-Kennwörter lesen?
- **Exposed Credentials** prüft zusätzlich GPP-Kennwörter in SYSVOL (`cpassword`), `userPassword`/`unixUserPassword`, `PASSWD_NOTREQD` und Kennworthinweise in Beschreibung/Notizen. Gefundene Werte werden nicht angezeigt.
- **Backup Readiness** zeigt das Datum der letzten AD-Sicherung je Partition; bisher galt eine GPO mit „Backup“ im Namen als Nachweis.
- „Certificate Services Security“ erkennt ESC1–ESC4, ESC8, ESC9 und ESC15.

### Geändert
- „Conditional Access Policies“ heißt jetzt „Account Restrictions“ und zeigt nur Konten mit Einschränkungen (Arbeitsstationen, Anmeldezeiten, Ablaufdatum, Delegierung). Conditional Access gibt es nur in Entra ID.
- „Never Changing Passwords“ heißt jetzt „Old / Never Changed Passwords“ und listet Kennwörter ab 180 Tagen (bisher 365).
- „Foreign Security Principals“ unterscheidet integrierte, aktive und verwaiste Konten.
- „Advanced Delegations“ prüft zusätzlich das Domänenobjekt; einzelne Standardrechte werden nicht mehr gemeldet.
- „Privileged Accounts“ zeigt die berechnete Risikostufe.
- Der Titel des HTML-Reports nennt den Bereich.

### Entfernt
Doppelte bzw. fachlich falsche Reports; in Klammern der Report, der den Inhalt abdeckt:
- Delegation (Kerberos Delegation), Certificate Services (Certificate Services Security, Certificate-Report unter „User Security“), ACL Analysis (Advanced Delegations), Stale Passwords (Old / Never Changed Passwords), Users with SPN (Kerberoastable Accounts, Service Accounts SPN), Kerberos DES (Kerberos Encryption), Account Lockout Policies, Fine-Grained Password Policies und GPO Security Baseline (Password Policy Summary, Password Complexity), Group Membership Changes (Group Membership Timeline), Recently Deleted Users (Deleted Objects Recovery), Orphaned SIDs Users (Foreign Security Principals).
- Suspicious Logons: wertete erlaubte Anmeldezeiten als Verdacht und war fachlich falsch.

### Behoben
- **Reports mit genau einem Treffer zeigten „keine Ergebnisse“** (Windows PowerShell 5.1: ein einzelnes Objekt hat kein `.Count`). Betroffen waren über 100 Buttons und Zählungen, z. B. DCSync Rights bei einem Fund.
- **DCSync Rights:** Vollzugriff und „Alle erweiterten Rechte“ auf dem Domänenobjekt werden erkannt.
- **Authentication Protocol Analysis** zeigte simulierte Daten; jetzt echte Kontoeinstellungen (Verschlüsselungstypen, Vorauthentifizierung, Protected Users).
- **GPO Conflict Analysis** vergleicht echte Einstellungswerte von GPOs am selben Container und nennt die wirksame GPO.
- **Trust Relationships:** SID-Filterung, selektive Authentifizierung und TGT-Delegierung werden aus `trustAttributes` gelesen; Gesamtstruktur-Vertrauensstellungen werden nicht mehr falsch gemeldet.
- **Kennwortablauf:** fein abgestimmte Richtlinien werden berücksichtigt; ein maximales Kennwortalter von 0 (nie) markiert nicht mehr alle Konten als abgelaufen.
- **Quotas and Limits:** RID-Pool korrekt berechnet.
- **Privilegierte Gruppen und Standardkonten** werden über die SID erkannt und damit auch in deutschen Domänen gefunden.
- **Compromise Indicators:** falsche `userAccountControl`-Prüfung; Konten mit mehreren Indikatoren erscheinen bei jedem.
- **Nested Groups:** keine Endlosrekursion bei zirkulären Mitgliedschaften.
- **Freie Abfrage:** Gruppenmitgliedschaften eines einzelnen Benutzers wurden ermittelt, aber nicht angezeigt.
- **Deleted Objects Recovery:** endgültig gelöschte Objekte werden ausgeschlossen; Fallback der Aufbewahrungsdauer 60 Tage.
- Password Policy Summary, Proxy Address Changes, Recently Modified Groups, GPO Overview: falsche Werte, Filter und Zählungen korrigiert. Risikostufen sind nach Schwere statt alphabetisch sortiert.

### Performance
- Gruppengrößen aus geladenen Eigenschaften statt einer Abfrage je Gruppe; Filter auf dem Domain Controller statt Laden aller Objekte; DNS-Abfragen bei doppelten Computernamen nur für Duplikate; Ergebnisse von SID-Auflösung und Gruppenprüfung werden zwischengespeichert.

## [0.6.10] – 30.12.2026

Pull Request: [#1](https://github.com/PS-PhinIT/PhinIT.PowerShell_Audit-Reporting/pull/1) – Export-Dateinamen einheitlich nach Bereich.

### Geändert
- CSV-/HTML-Export: Der Speichern-Dialog schlägt den Bereich als Dateinamen vor, z. B. `Locked_Users_20261230_101500.csv` (bisher leer). Bei freien Abfragen ist es der Objekttyp (`User`, `Group`, `Computer`, `Memberships`).

## [0.6.9] – 15.10.2026

### Behoben
- Security-HeatMap: Gefilterte AD-Benutzer werden für Passwortsicherheit und Kontoaktivität immer als Array gezählt. Einzelne Treffer liefern dadurch keine `ADPropertyValueCollection` mehr an die Division (`op_Division`); leere und mehrfache Treffer werden ebenfalls korrekt gezählt.

## [0.6.8] – 14.10.2026

Pull Request: [#3](https://github.com/PS-PhinIT/PhinIT.PowerShell_Auditing-Reporting/pull/3) – Korrekturen nach Auswertung eines vollständigen Konsolen-Laufs.

### Behoben
- Risikoeinstufungen: In 16 `switch`-Blöcken mit überlappenden Bedingungen (z. B. `{$_ -ge 10}`, `{$_ -ge 7}`, …) fehlte `break` – ein Konto erhielt dadurch mehrere Stufen gleichzeitig (z. B. „Critical High Medium Low“) und wurde in jeder Statistik mitgezählt (z. B. „Critical: 59, High: 1067, Medium: 1204“ bei 1204 Benutzern), die Abteilungsrisiken zeigten dagegen immer 0/0/0. Betroffen: `Get-WeakPasswordPolicyUsers`, `Get-RiskyGroupMemberships`, `Get-PrivilegedAccounts`, `Get-DepartmentStatistics`, `Get-DepartmentSecurityRisks`, `Get-CompromiseIndicators`, `Get-KerberoastableAccounts`, `Get-ASREPRoastableAccounts`, `Get-HoneyTokens`, `Get-HighPrivServiceAccounts`, `Get-FineGrainedPasswordPolicies`, `Get-ACLAnalysis`. Jetzt gilt jeweils nur die höchste zutreffende Stufe.
- Einzelne AD-Objekte: Liefert ein AD-Cmdlet genau ein Objekt, hat dieses in Windows PowerShell 5.1 kein verwendbares `.Count` – Ergebnisse werden jetzt mit `@()` in ein Array gefasst. Dadurch u. a.:
  - Sites & Subnets: „No AD Replication Sites found.“ bei Domänen mit genau einem Standort (z. B. `Default-First-Site-Name`); Site-Links je Standort über den gültigen Filter `SitesIncluded` statt `Sites`.
  - Schema Admin Paths: Gruppe mit genau einem Mitglied wurde als „Empty (Compliant)“ gemeldet.
  - Ebenso in Security Dashboard, Replikationsstatus, Vertrauensstellungen, Quotas & Limits, Authentifizierungsprotokollen, Kennwortrichtlinien-Übersicht und Netzwerktopologie (Division durch 0 bei genau einem DC).
- `Get-DelegationAnalysis` fand nie delegierte Objekte („0 delegated objects found“): `TrustedForDelegation`/`TrustedToAuthForDelegation` sind keine LDAP-Attribute und funktionieren nicht mit `Get-ADObject -Filter`. Jetzt LDAP-Filter auf die `userAccountControl`-Bits bzw. `msDS-AllowedToDelegateTo`; Domänencontroller (unconstrained delegation) und schreibgeschützte Domänencontroller (RODC, constrained delegation) – jeweils Standardkonfiguration – werden als „Info“ ausgewiesen.
- `Get-FailedAuthPatterns`: ohne Treffer fehlte die Abschlussmeldung in der Konsole; Zählung bei genau einem Konto je Bereich korrigiert.
- `Get-UsersByManager`: Die Abschlussmeldung zählte Überschriftzeilen als Benutzer (1205 statt 1204) – jetzt Anzahl Benutzer, Manager und Benutzer ohne Manager; Manageranzahl bei genau einem Manager korrigiert.
- `Get-HoneyTokens`: `PasswordNeverExpires` wurde nicht geladen (Indikator griff nie); Sortierung nach Verdachtsstufe High → Medium → Low statt alphabetisch.

### Geändert
- Konsolenmeldungen von `Get-PrivilegedAccounts` auf Englisch (wie alle übrigen Konsolenmeldungen).
- `Get-HoneyTokens`: Die Abschlussmeldung nennt zusätzlich die Anzahl wahrscheinlicher Honey Tokens (die Gesamtzahl umfasst alle Namens-/Beschreibungstreffer wie `*test*`).
- Debug-Ausgabe „ReportData Typ“ der benutzerdefinierten Abfrage erscheint nur noch mit `$DebugPreference` (`Write-DebugLog`) statt bei jeder Abfrage in der Konsole.

## [0.6.7] – 14.10.2026

Pull Request: [#2](https://github.com/PS-PhinIT/PhinIT.PowerShell_Auditing-Reporting/pull/2) – zweite Audit-Runde; ActiveDirectory_Audit ist die Design-Vorlage für die einheitliche Oberfläche aller Module.

### GUI
- Fußzeile responsiv: drei Spalten (Version/Stand · Statusanzeige · Copyright) statt fester Ränder (620/780 px) – Status und Copyright überlappen bei kleineren Fenstern nicht mehr, lange Statusmeldungen werden gekürzt (`TextTrimming`).
- Einheitliches Branding „© PhinIT | www.phinit.de“ (vorher „© 2025 easyIT - PSScripts.de“); der Link in der Fußzeile öffnet https://www.phinit.de.
- Name, Version und Stand zentral in `$script:AppName`, `$script:AppVersion`, `$script:AppDate` – Fenstertitel, Kopf-/Fußzeile und About-Dialog lesen nur noch diese Werte.

### Behoben
- Quick-Button „Circular References“ rief `Get-CircularNestedGroups` (Verschachtelungsanalyse) statt der Zykluserkennung auf – jetzt `Get-CircularGroups`; ohne Zyklen erscheint „No circular group references found.“ statt einer Platzhalterzeile.
- `Get-CircularGroups`: `NumberOfGroups`/`GroupsInvolved` zählten die Startgruppe doppelt. Jetzt ein Ergebnis je zirkulärer Verschachtelung (stark zusammenhängende Gruppenmenge, auch Gruppe als Mitglied von sich selbst): `GroupsInvolved` listet **alle** beteiligten Gruppen – auch bei mehreren sich überschneidenden Zyklen –, `CircularPath` zeigt den kürzesten Beispielzyklus, `CycleId` ist eindeutig.

### Performance
- `Get-CircularGroups`: Tarjan-Algorithmus (iterativ, lineare Laufzeit, keine Rekursionstiefe) statt Aufzählung aller Pfade (vorher exponentielle Laufzeit bei stark verschachtelten Gruppen); lädt nur `MemberOf` statt `Members`.

### Entfernt
- Nie aufgerufener Code: `Get-ADGroupReportData`, `Get-ADComputerReportData`, `Get-CircularNestedGroups`, `Get-DynamicDistGroups` (Duplikat von `Get-DynamicDistributionGroups`), `Save-ReportTemplate` samt Klasse `ReportTemplate`, `Add-SafeEventHandler`, `Update-ResultVisualization`, `Initialize-ResultVisualization`.

## [0.6.6] – 14.10.2026

Pull Request: [#1](https://github.com/PS-PhinIT/PhinIT.PowerShell_Auditing-Reporting/pull/1)

### Sicherheit
- `Get-BitLockerStatus`: BitLocker-Recovery-Passwörter werden standardmäßig maskiert (z. B. `******-…-123456 (KeyID 1A2B3C4D, 2025-05-01)`) – nur der letzte 6-stellige Block, die Kurz-KeyID aus dem Objektnamen und das Sicherungsdatum sind sichtbar. Damit landen keine vollständigen Schlüssel mehr in der Ergebnistabelle und in CSV/HTML-Exporten. Die Vollanzeige ist nur noch bei explizitem Aufruf mit `Get-BitLockerStatus -ShowFullRecoveryKey` möglich.

### Hinzugefügt
- Alle 47 bisherigen Platzhalter-Quick-Reports durch echte Report-Funktionen ersetzt (`Show-PlaceholderNotice` entfernt). Jede Funktion liefert ein einheitliches Spaltenschema, mindestens eine Hinweiszeile (z. B. „keine Auffälligkeiten“, „kein Zugriff“) und protokolliert über `Write-ADReportLog`:
  - Benutzersicherheit: `Get-KerberosDelegationReport` (unconstrained/constrained/RBCD), `Get-CertificateServicesReport` (CAs + Vorlagen aus dem Configuration-NC, ESC1–ESC4-Indikatoren), `Get-LAPSCoverageReport` (Legacy-LAPS + Windows LAPS, Schemaprüfung, Abdeckung je Computer – Kennwörter werden nicht gelesen), `Get-ProtectedUsersReport`, `Get-AuthenticationPolicyReport`, `Get-NTLMAuditReport` (NTLM-Einstellungen der DCs per WinRM/Remote-Registry + Event 8004), `Get-PreWin2000AccessReport`, `Get-PAWReport` (Heuristik wird im Report ausgewiesen), `Get-PasswordSprayReport` (4625/4771 am PDC-Emulator, Zeitfenster-Gruppierung), `Get-PasswordComplexityReport` (Domänenrichtlinie + PSOs), `Get-SmartCardRequiredReport`, `Get-KerberosEncryptionTypesReport` (DES/RC4-only/nicht gesetzt).
  - Angriffsindikatoren: `Get-GoldenTicketIndicators` (krbtgt- und RODC-krbtgt-Kennwortalter), `Get-SilverTicketIndicators`, `Get-PassTheHashIndicators` (NTLM-/Logon-Typ-9-Anmeldungen privilegierter Konten auf DCs), `Get-SkeletonKeyIndicators` (RunAsPPL auf DCs, Event 7045).
  - Gruppen/Benutzer: `Get-NestedGroupDepthReport` (zyklensicher, mit Cache), `Get-GroupMembershipTimelineReport` (`Get-ADReplicationAttributeMetadata -ShowAllLinkedValues`), `Get-UPNConflictReport`, `Get-ManagerChainReport`, `Get-MultipleEmailAddressReport`, `Get-AdminCountAnomalyReport`, `Get-NamingConventionReport` (Regex anpassbar über `$Global:EasyADNamingConvention`).
  - Computer: `Get-ComputerTrustErrorReport` (inkl. Netlogon-Events 5722/5723/5805), `Get-IPv6ReadinessReport`, `Get-ComputerLifecycleReport`.
  - GPO: `Get-GPOBackupStatusReport` (optionaler Backup-Ordner per Ordnerauswahl), `Get-GPOVersionDiscrepancyReport` (AD- vs. SYSVOL-Version), `Get-WMIFilterReport`, `Get-GPOLoopbackReport`.
  - Compliance/Audit: `Get-AuditPolicyComplianceReport` (GPO-XML + `auditpol` am PDC, sprachunabhängig über Subkategorie-GUIDs), `Get-ObjectAccessAuditingReport` (SACLs kritischer Container), `Get-PrivilegedOperationReport` (4672/4728/4732/4756), `Get-AccountLockoutTrackingReport` (gesperrte Konten + 4740 mit Aufrufer), `Get-LoginTrendReport`, `Get-AccountCreationTrendReport`, `Get-GroupMembershipChangeReport` (30 Tage), `Get-PasswordChangeFrequencyReport`, `Get-PCIDSSComplianceReport` (PASS/FAIL nach PCI-DSS v4.0, Abschnitt 8).
  - DNS/Netzwerk: `Get-StaleDNSRecordReport` (DnsServer-Modul oder LDAP-Fallback über `dnsRecord`), `Get-DynamicDNSRegistrationReport`, `Get-SubnetAssignmentReport`, `Get-ReplicationLatencyReport`, `Get-SiteLinkCostReport`.
  - Integration: `Get-ExchangeAttributeReport` (Schemaversion, Empfängertypen, Anomalien), `Get-AzureADConnectReport` (MSOL_/Sync_/AAD_-Konten, ADSync-gMSA, AZUREADSSOACC, `mS-DS-ConsistencyGuid`), `Get-CustomAttributeUsageReport` (extensionAttribute1–15).
- Gemeinsame Hilfsfunktionen für die neuen Reports (Kontext-Cache, privilegierte Gruppen per SID, Eventlog-Abfrage mit `MaxEvents` und Fehlerzeile, Remote-Registry per WinRM/RemoteRegistry, Subnetzprüfung IPv4/IPv6, Windows-Supportdaten).
- GUI: Buttons „Help“ und „About“, Ergebniszähler für Users/Computers/Groups im Kopfbereich, Quick-Button „Stale Computer Passwords“ (Computer Management).
- GUI: Tabs „Network Topology“, „Security HeatMap“ und „Report Builder“ neben der Ergebnistabelle.

### Geändert
- `Get-OSSummary`: Support-/EOL-Status pro Computer anhand von Edition und Build (Windows 10 Supportende 14.10.2025, LTSC/LTSB-Versionen, Windows 11 je Featureupdate, Server 2003–2025, Server 2012/2012 R2 EOL 10.10.2023, Server 2016 → 12.01.2027); neue Spalten `EOLCount` und `Note`, Risiko „High“ bei Supportende < 12 Monate.
- Report Builder: Felder auch per Doppelklick hinzufügbar, keine doppelten Felder, Computer- und Gruppenfelder werden ausgewertet.
- Fenstertitel und Kopfzeile zeigen die tatsächliche Version („ActiveDirectory_Audit v0.6.6“ statt „v0.6.X Series“).

### Performance
- Array-Aufbau per `+=` (jedes Mal vollständige Kopie des Arrays) AST-basiert auf `System.Collections.Generic.List[object]` mit `.Add()`/`.AddRange()` umgestellt: 413 von 525 `$variable += …`-Zuweisungen. Verbleibend sind nur numerische Zähler/Scores (73), String-Verkettungen (21), kleine feste Listen mit Literal-Initialisierung (14 bzw. 3 bei einer Einzeltreffer-Rückgabe) und ein rekursiver Pfad-Parameter, der bewusst Kopiersemantik benötigt (1).
- `Get-BitLockerStatus`: BitLocker-Recovery-Objekte werden einmalig domänenweit abgefragt und über den Parent-DN den Computern zugeordnet (statt einer LDAP-Abfrage pro Computer); neue Spalten `RecoveryKeyCount` und `LatestBackup`.

### Behoben
- `Get-CircularGroups`: Zirkuläre Gruppenmitgliedschaften wurden nie gemeldet, weil das `+=` in der verschachtelten Funktion `Find-CircularReference` nur eine lokale Kopie der Ergebnisliste erzeugte – jetzt gemeinsame Liste mit `.Add()`.
- Initialisierung von Topologie, HeatMap und Report Builder lief auf Skriptebene vor dem Laden des Fensters und war damit wirkungslos – jetzt im `Loaded`-Event des Fensters.
- Report Builder: Entfernen-Button nutzte eine nicht vorhandene Variable; beim Hinzufügen wurde immer das erste Element entfernt; Vorschau übernahm bei leerer Auswahl das MessageBox-Ergebnis als Zeile.
- `Write-ADReportLog -Terminal` gab nichts aus – Konsolenausgabe mit Zeitstempel und Farbe je Typ (in PS2EXE-Builds unterdrückt).
- `Get-SYSVOLHealthCheck`: DFSR-/FRS-Erkennung nutzt `Get-CimInstance` mit Fallback auf `Get-WmiObject`, wenn CIM/WinRM fehlschlägt.
- Verweise auf nicht existierende GUI-Elemente bereinigt: `ButtonHelp`, `ButtonAbout`, `ButtonQuickStaleComputerPasswords`, `UserCountText`, `ComputerCountText`, `GroupCountText` sowie die Visualisierungs-Controls wurden in der XAML ergänzt.

### Entfernt
- Tote GUI-Verweise ohne Funktion: `ButtonQuickMobileDeviceUsers`, `ListBoxSelectAttributes`, `TextBlockSelectedRows`, `TextBlockLastUpdate`, `ResultCountGrid`.
- `Show-PlaceholderNotice` (keine Platzhalter mehr vorhanden).

## [0.6.5] – 14.10.2026

Pull Request: [#1](https://github.com/PS-PhinIT/PhinIT.PowerShell_Auditing-Reporting/pull/1)

Audit (Sicherheit, Performance, Funktionen, Verweise, GUI, Befehle) – Details siehe [AUDIT.md](../AUDIT.md).

### Sicherheit
- CSV-Export: Schutz vor CSV-/Formel-Injection – Werte, die mit `=`, `@`, Tab, CR oder mit `+`/`-` gefolgt von Text beginnen, erhalten ein vorangestelltes `'` (Telefonnummern und negative Zahlen bleiben unverändert).
- AD-Filter (`Build-FilterString`): Hochkommas im Suchwert werden maskiert (`'` → `''`); Werte wie „O'Brien“ brachen zuvor die Abfrage.
- Ungültig gewordene Authenticode-Signatur entfernt – das Skript muss vom Herausgeber neu signiert werden.

### Performance
- `Get-SecurityHeatMapData`: `-Properties *` durch die 6 benötigten Attribute ersetzt.
- `Get-SYSVOLHealthCheck`: `Get-GPO -All` einmal pro Domäne statt pro Domänencontroller.
- `Get-OrganizationChart`: Managerkette aus einem Cache statt per `Get-ADUser` je Ebene.
- `$array +=` in Benutzerschleifen durch `List[object]` ersetzt (5 Stellen).

### Behoben
- Doppelt kodierte Umlaute (Mojibake, 126 Vorkommen in 101 Zeilen) repariert. Funktional relevant: deutsche Gruppennamen „Domänen-Admins“, „Domänencontroller“, „Organisations-Domänencontroller“ sowie „Invité“ wurden in lokalisierten Domänen nicht gefunden.
- Fehlende Funktion `Show-QuickReport` ergänzt – alle 47 Schnellreport-Buttons lösten zuvor „Befehl nicht gefunden“ aus.
- Doppelt definierte Funktion `Get-LoginTimeAnalysis`: Die zweite Definition (eigentlich „Stale Computer Passwords“) überschrieb die erste. Umbenannt in `Get-StaleComputerPasswords`; leeres `PasswordLastSet` bricht den Report nicht mehr ab.
- Doppelt definierte Funktion `Get-OSSummary`: verdeckte erste Fassung entfernt.
- `Update-ResultCounters`: Reports mit genau einem Treffer warfen wegen `[IList]` einen Fehler.
- `Get-OrganizationChart`: Manager-Cache war nach Manager-DN statt Benutzer-DN aufgebaut – Untergebene wurden als Manager angezeigt.
- Configuration-DN wurde mit dem DNS-Namen gebaut („CN=Configuration,contoso.com“) bzw. stimmte nur in der Stammdomäne – jetzt `(Get-ADRootDSE).configurationNamingContext`.
- AD-Filter `{ Site -eq $Site.Name }` löste die Variable nicht auf – jetzt `"Site -eq '$($Site.Name)'"`.
- `Get-ACLAnalysis`: Configuration- und Schema-Container wurden mit doppeltem Präfix („CN=Configuration,CN=Configuration,…“, „CN=Schema,CN=Schema,…“) abgefragt und daher nie ausgewertet.

### GUI
- Platzhalter-Reports zeigen statt einer reinen Konsolenausgabe (`Write-Host`) einen Hinweis per MessageBox und Statuszeile (`Show-PlaceholderNotice`).
- Reset-Button: Tippfehler `RadioButtonGroupMembership` → `RadioButtonGroupMemberships`.

### Geändert
- Versionsangaben vereinheitlicht (Header, XAML „v0.6.X Series“, Statusleiste, About-Dialog inkl. Herausgeber PhinIT).
- Dateiname ohne Versionsnummer: `ActiveDirectory_Audit_v0.6.4.ps1` → `ActiveDirectory_Audit.ps1`.

### Entfernt
- Kompilierte EXE-Dateien, alte Skriptversionen (`# Versions`, `# Beta`) und Screenshots aus dem Repository.

## [0.6.4] – 19.01.2026

Beta-Stand (GUI-Angabe noch „v0.6.2 | Last Update: 30.12.2025“); im Repository seit dem Import, als 0.6.5 veröffentlicht.

### Hinzugefügt
- Neue Reports: `Get-AccountCreationTimeline`, `Get-DeletedObjectsRecovery`, `Get-DSGVOComplianceReport`, `Get-GPOConflictAnalysis`, `Get-GPOSecurityBaseline`, `Get-LoginTimeAnalysis`, `Get-OrganizationChart`, `Get-ProxyAddressChanges`.
- Zahlreiche Schnellreport-Buttons (teilweise als Platzhalter).

## [0.6.2] – 30.12.2025
### Geändert
- Beginn der Versionsreihe 0.6.X; Überarbeitung bestehender Reports und der GUI.

## [0.5.5] – 07.07.2025
### Geändert
- Stabilisierung der 0.5.X-Reihe (letzte als EXE veröffentlichte Version).

## [0.5.4] – 07.07.2025
### Behoben
- Fehlerkorrekturen und Stabilität (Abschluss der Reihe 0.5.X, „FINAL“).

## [0.5.3] – 02.07.2025
### Geändert
- Performance-Optimierungen und Stabilitätsverbesserungen.

## [0.5.1] / [0.5.2] – 01.07.2025 / 02.07.2025
### Hinzugefügt
- Security Dashboard mit Risikometriken (`Get-SecurityDashboard`).
- Kompromittierungs-Indikatoren (`Get-CompromiseIndicators`), Authentifizierungsprotokoll-Analyse (`Get-AuthProtocolAnalysis`), Muster fehlgeschlagener Anmeldungen (`Get-FailedAuthPatterns`).
- `Get-ConditionalAccessPolicies`, `Get-ExpiredPasswordUsers`, `Get-KerberoastableAccounts`.
### Geändert
- Verbesserte Risikobewertung.

## [0.4.2] – 01.07.2025

Abschlussversion der Reihe 0.4.X („FINAL“).

### Hinzugefügt
- Report-Builder (`Initialize-ReportBuilder`, `Build-CustomReport`, Report-Vorlagen).
- Netzwerk-Topologie (`Get-ADNetworkTopology`, `Draw-TopologyOnCanvas`) und Security-Heatmap (`Get-SecurityHeatMapData`, `Draw-SecurityHeatMap`).
- Report „Computer nach Betriebssystem“, erweiterte Filter und Exportfunktionen.

## [0.3.4] – vor 01.07.2025

Abschlussversion der Reihe 0.3.X („FINAL“); kein Datum im Skript hinterlegt.

### Hinzugefügt
- ACL-Analyse, AdminSDHolder-Objekte, erweiterte Delegierungen, Fine-Grained Password Policies, Foreign Security Principals, GPO-Berechtigungen, leere GPOs, Vererbungsunterbrechungen, Kontosperrungsrichtlinien, hochprivilegierte Dienstkonten.

## [0.3.3] – vor 01.07.2025
### Hinzugefügt
- Zirkuläre Gruppen, große/leere Gruppen, Gruppen ohne Besitzer, mail-aktivierte und dynamische Verteilergruppen, Computer nach Standort/OS-Version, nie angemeldete Computer, doppelte Computernamen, Gastkonto-Status.

## [0.3.2] – vor 01.07.2025
### Hinzugefügt
- GPO-Übersicht, BitLocker-Status, Honey-Tokens, Managed Service Accounts, verschachtelte Gruppen, ablaufende Konten, DES-/Reversible-Encryption-Benutzer, OS-Zusammenfassung.

## [0.3.1] – vor 01.07.2025
### Hinzugefügt
- Sicherheitsanalysen: AS-REP-Roasting, DCSync-Rechte, Delegierungen, Zertifikatssicherheit, Schema-Admin-Pfade, DNS-Health, SYSVOL-Health, Backup-Readiness, Quotas.
- Erweiterter Filter (`Build-FilterString`).

## [0.2.1] / [0.2.2] – vor 01.07.2025

Abschlussversion der Reihe 0.2.X („FINAL“); kein Datum im Skript hinterlegt.

### Hinzugefügt
- Infrastruktur-Reports (OU-Hierarchie, Standorte und Subnetze, DNS, GPOs).
- Export nach CSV/HTML.

## [0.1.1] – [0.1.4] – vor 01.07.2025

Abschlussversion der Reihe 0.1.X („FINAL“); kein Datum im Skript hinterlegt.

### Hinzugefügt
- Sicherheitsanalyse (privilegierte Konten, riskante Gruppenmitgliedschaften, schwache Kennwortrichtlinien), DC-Status, FSMO-Rollen, Replikationsstatus.
- Computer-Reports, Gruppenmitgliedschaften von Benutzern.

## [0.0.13] – [0.0.19] – vor 01.07.2025

Abschlussversion der Reihe 0.0.X („FINAL“); kein Datum im Skript hinterlegt.

### Hinzugefügt
- Erste Version mit WPF-GUI, Benutzer- und Gruppen-Reports, Protokollierung (`Write-ADReportLog`), Ergebnis-Visualisierung und erweiterte Filterung.
