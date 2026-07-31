# Laborbericht: Windows System Inventory Report

**Lab-ID:** LOCAL-PS-001  
**Datum:** 31.07.2026  
**Status:** abgeschlossen, in privater Lab-Umgebung geprüft  
**Version:** 0.2

## Ziel und Anforderung

Ein Support- oder Endpoint-Administrator soll grundlegende
Betriebssystemdaten eines lokalen Windows-Geräts mit einem wiederholbaren
PowerShell-Aufruf erfassen und als CSV weitergeben können.

Akzeptanzkriterien:

- Ausgabe als strukturiertes PowerShell-Objekt
- Export als maschinenlesbare CSV-Datei
- korrekte Erkennung von Windows 11
- frei wählbarer Ausgabepfad
- verständlicher, terminierender Fehler bei ungültigem Zielordner
- reproduzierbarer automatisierter Testlauf

## Laborumgebung

| Komponente | Stand |
|---|---|
| Gerät | private VM `LAB-WIN-001` |
| Betriebssystem | Microsoft Windows 11 Pro, Build 26200 |
| Architektur | ARM64 |
| PowerShell | 7.6.4 Core |
| Virtualisierung | VMware Fusion auf Apple Silicon |
| Daten | ausschließlich lokale Testdaten |

![Verifizierte Laufzeitumgebung](screenshots/01-environment.png)

Die VM ist ein privates Lernsystem. Es wurden weder Firmengeräte noch
Produktionskonten oder produktive Kundendaten verwendet.

## Ausgangszustand

PowerShell 7 war installiert, aber es existierte kein wiederverwendbares
Inventarskript. Eine erste Abfrage mit `Get-ComputerInfo` meldete das Gerät
unerwartet als `Windows 10 Pro` mit `WindowsVersion 2009`.

Eine Gegenprüfung mit CIM lieferte:

- Caption: `Microsoft Windows 11 Pro`
- Version: `10.0.26200`
- BuildNumber: `26200`
- OSArchitecture: `64-Bit-ARM-Prozessor`

![Vergleich der beiden Datenquellen](screenshots/02-data-source-comparison.png)

## Technische Entscheidung

Für den Produktnamen und die übrigen Betriebssystemattribute verwendet das
Skript `Win32_OperatingSystem` über `Get-CimInstance`.

Begründung:

- CIM lieferte auf dem Testgerät die korrekte Windows-11-Bezeichnung.
- Die Werte werden als klar definierte Eigenschaften zurückgegeben.
- Die Abfrage ist für lokale und später auch verwaltete Windows-Szenarien
  anschlussfähig.

Die interne Versionsnummer `10.0` ist bei Windows 11 erwartbar und kein
Widerspruch zur Produktbezeichnung.

## Umsetzung

Das Skript:

1. akzeptiert einen optionalen Parameter `OutputPath`,
2. liest `Win32_OperatingSystem` mit terminierender Fehlerbehandlung,
3. erstellt ein `PSCustomObject` mit sechs Eigenschaften,
4. ermittelt und prüft den Elternordner des Zielpfads,
5. exportiert per `Export-Csv` mit `-LiteralPath` und
   `-ErrorAction Stop`,
6. gibt das Inventarobjekt bei erfolgreichem Export zurück.

```powershell
.\Get-SystemInventory.ps1 -OutputPath .\system-inventory.csv
```

![Erfolgreicher Inventarlauf und erzeugte CSV-Datei](screenshots/03-successful-inventory.png)

## Fehleranalyse

### Beobachtung

Beim ersten Negativtest zeigte `Export-Csv` für
`.\missing-folder\inventory.csv` einen Fehler. PowerShell führte das Skript
danach jedoch weiter aus und gab das Inventarobjekt aus.

### Ursache

Der Schreibfehler war im ursprünglichen Ablauf nicht terminierend. Dadurch
entstand eine missverständliche Erfolgsausgabe, obwohl keine CSV geschrieben
worden war.

### Korrektur

Der Elternordner wird vor dem Export mit `Test-Path` geprüft. Ein ungültiger
Ordner löst über `throw` einen kontrollierten Abbruch aus. Zusätzlich sorgt
`-ErrorAction Stop` dafür, dass auch andere Exportfehler, etwa fehlende
Schreibrechte, den Lauf beenden.

### Rollback

Die Änderung betrifft nur das Skript. Ein Rollback besteht darin, die vorige
Skriptversion wiederherzustellen. Am Betriebssystem wurden keine
Konfigurationsänderungen vorgenommen; erzeugte CSV-Dateien können gefahrlos
gelöscht werden.

## Testmatrix

| ID | Testfall | Erwartetes Ergebnis | Ergebnis |
|---|---|---|---|
| T01 | Inventarobjekt erzeugen | lokaler Computername enthalten | bestanden |
| T02 | Betriebssystem prüfen | Produktname enthält Windows 11 | bestanden |
| T03 | CSV exportieren | Zieldatei existiert | bestanden |
| T04 | CSV erneut importieren | Buildnummer bleibt unverändert | bestanden |
| T05 | fehlender Zielordner | kontrollierter Fehler, kein Scheinerfolg | bestanden |

Der Testlauf erzeugt ein eindeutiges temporäres Verzeichnis und räumt es in
einem `finally`-Block wieder auf. Es werden keine Zusatzmodule benötigt.

```powershell
.\tests\Test-SystemInventory.ps1
```

![Automatisierter Endlauf mit 5 von 5 bestandenen Tests](screenshots/04-automated-tests.png)

## Ergebnis

Alle Akzeptanzkriterien wurden erfüllt. Der finale Testlauf in der
dokumentierten Windows-VM endete mit `RESULT: 5/5 tests passed.` Das Skript
liefert eine belastbare Grundlage für spätere Endpoint-Reports, ohne bereits
Produktionsreife oder Erfahrung mit einer Unternehmensumgebung zu behaupten.

## Grenzen und nächste Ausbaustufe

- bisher nur auf einer Windows-11-ARM64-VM geprüft
- nur lokale Betriebssystemdaten
- keine Remote-Abfrage und keine Microsoft-Graph-Anbindung
- keine Hardware-, Netzwerk-, TPM- oder Secure-Boot-Daten
- sprachabhängige Anzeigenamen und Zeitformate

Die nächste Ausbaustufe sollte als eigener klarer Auftrag erfolgen, zum
Beispiel ein Endpoint-Sicherheitsreport für TPM, Secure Boot und BitLocker.

## Nachweis- und Redaction-Regeln

- nur das relevante Terminalfenster zeigen
- keine Kennwörter, Recovery Codes, Produktkeys oder Tenant-IDs aufnehmen
- keine persönlichen oder produktiven Daten verwenden
- jede Aufnahme mit Gerät, Stage und sichtbarem Ergebnis versehen
- Screenshots nur zuschneiden, nicht inhaltlich verändern
- vor Veröffentlichung Quelltext, Beispielausgabe und Bilder erneut prüfen
