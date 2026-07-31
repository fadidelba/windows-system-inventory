# Windows System Inventory Report

Status: veröffentlichtes Portfolio-Projekt, Version 0.2

## Zweck

Das Skript erfasst grundlegende Betriebssystemdaten des lokalen
Windows-Testgeräts als strukturiertes PowerShell-Objekt und exportiert sie als
CSV. Das Projekt demonstriert eine kleine, wiederholbare
Endpoint-Administrationsaufgabe einschließlich Datenquellenprüfung,
Fehlerbehandlung und automatisierten Tests.

## Ergebnis

![Erfolgreicher Inventarlauf](docs/screenshots/03-successful-inventory.png)

Der geprüfte Lauf auf `LAB-WIN-001` erkannte Windows 11 Pro ARM64, erzeugte
eine CSV-Datei und gab dasselbe Inventarobjekt zur weiteren Verarbeitung
zurück.

## Voraussetzungen

- Windows 11
- PowerShell 7
- lokaler Zugriff auf die CIM-Klasse `Win32_OperatingSystem`
- vorhandener Zielordner für die CSV-Datei

## Verwendung

Standardausgabe im Skriptordner:

```powershell
.\Get-SystemInventory.ps1
```

Eigener Ausgabepfad:

```powershell
.\Get-SystemInventory.ps1 -OutputPath .\system-inventory-custom.csv
```

Automatisierte Prüfung:

```powershell
.\tests\Test-SystemInventory.ps1
```

## Erfasste Eigenschaften

- Computername
- Betriebssystembezeichnung
- interne Windows-Version
- Buildnummer
- Prozessorarchitektur
- Erfassungszeitpunkt

## Datenquellenentscheidung

`Get-ComputerInfo` meldete auf dem Testgerät den veralteten Produktnamen
`Windows 10 Pro`. `Get-CimInstance Win32_OperatingSystem` meldete korrekt
`Microsoft Windows 11 Pro`. Das Skript verwendet deshalb die CIM-Datenquelle.
Die interne Windows-Version bleibt aus Kompatibilitätsgründen `10.0`.

## Durchgeführte Tests

| Test | Erwartung | Ergebnis |
|---|---|---|
| Inventarobjekt | enthält den lokalen Computernamen | bestanden |
| Betriebssystem | CIM erkennt Windows 11 | bestanden |
| CSV-Export | Datei wird erzeugt | bestanden |
| CSV-Roundtrip | Buildnummer bleibt erhalten | bestanden |
| Negativtest | fehlender Zielordner erzeugt kontrollierten Fehler | bestanden |

![Automatisierter Testlauf mit 5 von 5 bestandenen Tests](docs/screenshots/04-automated-tests.png)

## Technische Nachweise

| Nachweis | Aussage |
|---|---|
| [Laufzeitumgebung](docs/screenshots/01-environment.png) | PowerShell 7.6.4 unter Windows Build 26200 auf ARM64 |
| [Datenquellenvergleich](docs/screenshots/02-data-source-comparison.png) | `Get-ComputerInfo` und CIM liefern unterschiedliche Produktnamen |
| [Inventarlauf](docs/screenshots/03-successful-inventory.png) | strukturiertes Objekt und CSV wurden erzeugt |
| [Automatisierte Tests](docs/screenshots/04-automated-tests.png) | alle fünf Testfälle bestanden |

## Bekannte Grenzen

- nur lokales Windows-Gerät
- Zielordner wird nicht automatisch erstellt
- noch keine Hardware-, Netzwerk-, TPM- oder Secure-Boot-Daten
- Datums- und Architekturwerte können sprachabhängig formatiert sein
- Tests wurden bisher nur auf der dokumentierten Windows-11-ARM64-VM ausgeführt

## Dateien

- `Get-SystemInventory.ps1`: ausführbares Skript
- `example-output.csv`: bereinigte Beispielausgabe aus `LAB-WIN-001`
- `tests/Test-SystemInventory.ps1`: unabhängiger Testlauf ohne Zusatzmodule
- `docs/lab-report.md`: vollständiger Laborbericht
- `docs/blog-draft.md`: veröffentlichungsfähiger Blogentwurf
- `docs/screenshots/`: redigierte technische Nachweise

Der Projektordner enthält keine Kennwörter, Recovery Codes, Produktkeys oder
personenbezogenen Produktionsdaten.

## Lizenz

Der Quelltext steht unter der [MIT-Lizenz](LICENSE).
