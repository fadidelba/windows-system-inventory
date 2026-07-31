# Warum PowerShell mein Windows 11 als Windows 10 erkannte

Bei meinem ersten eigenen Endpoint-Lab wollte ich eine einfache Aufgabe
automatisieren: Betriebssystemdaten eines Windows-Geräts erfassen und als CSV
exportieren. Aus der kleinen Übung wurde ein gutes Beispiel dafür, warum man
Administrationsdaten prüfen und Fehlerfälle bewusst testen sollte.

## Das Ziel

Mein Testsystem ist eine private Windows-11-Pro-VM auf ARM64. Das Skript sollte
Computername, Betriebssystem, Version, Build, Architektur und
Erfassungszeitpunkt als PowerShell-Objekt liefern und zusätzlich in eine
CSV-Datei schreiben.

Die verifizierte Umgebung:

![PowerShell- und Windows-Umgebung](screenshots/01-environment.png)

## Zwei Befehle, zwei Antworten

Meine erste Abfrage war `Get-ComputerInfo`. Dabei wurde das System als
`Windows 10 Pro`, Version `2009`, angezeigt. Das passte nicht zum installierten
Windows 11.

Deshalb habe ich eine zweite Datenquelle geprüft:

```powershell
Get-CimInstance -ClassName Win32_OperatingSystem |
    Select-Object Caption, Version, BuildNumber, OSArchitecture
```

CIM meldete korrekt `Microsoft Windows 11 Pro`, Version `10.0.26200` und Build
`26200`.

![Get-ComputerInfo und CIM im direkten Vergleich](screenshots/02-data-source-comparison.png)

Die Versionsnummer `10.0` ist dabei kein neuer Fehler. Windows 11 verwendet
aus Kompatibilitätsgründen weiterhin diese interne Hauptversion. Für mein
Inventarskript habe ich mich deshalb für `Win32_OperatingSystem` als
Datenquelle entschieden.

## Vom Befehl zum wiederverwendbaren Skript

Die ermittelten Werte habe ich in ein `PSCustomObject` übertragen. Das hat
gegenüber bloßem Konsolentext einen wichtigen Vorteil: Das Ergebnis lässt sich
filtern, weiterverarbeiten oder sauber als CSV exportieren.

```powershell
$inventory = [pscustomobject]@{
    ComputerName    = $env:COMPUTERNAME
    OperatingSystem = $os.Caption
    Version         = $os.Version
    BuildNumber     = $os.BuildNumber
    Architecture    = $os.OSArchitecture
    CollectedAt     = Get-Date
}
```

Der Ausgabepfad ist ein Parameter. Dadurch kann dasselbe Skript ohne
Quelltextänderung unterschiedliche Zieldateien erzeugen.

![Inventarobjekt und erzeugte CSV-Datei](screenshots/03-successful-inventory.png)

## Der wichtige Test war der fehlgeschlagene

Danach habe ich absichtlich in einen nicht vorhandenen Ordner exportiert:

```powershell
.\Get-SystemInventory.ps1 `
    -OutputPath .\missing-folder\inventory.csv
```

`Export-Csv` meldete zwar einen Fehler, das Skript gab anschließend aber noch
das Inventarobjekt aus. Das konnte wie ein Teilerfolg wirken, obwohl keine
Datei geschrieben worden war.

Ich habe deshalb den Zielordner vor dem Export geprüft und den Ablauf bei
einem ungültigen Pfad mit `throw` beendet. `-ErrorAction Stop` stellt außerdem
sicher, dass auch andere Schreibfehler den Lauf terminieren.

```powershell
$outputDirectory = Split-Path -Path $OutputPath -Parent

if ([string]::IsNullOrWhiteSpace($outputDirectory)) {
    $outputDirectory = '.'
}

if (-not (Test-Path -LiteralPath $outputDirectory -PathType Container)) {
    throw "Output directory does not exist: $outputDirectory"
}
```

## Nicht nur manuell geprüft

Zum Abschluss habe ich fünf Tests automatisiert:

1. Das Objekt enthält den lokalen Computernamen.
2. CIM erkennt Windows 11.
3. Der CSV-Export erzeugt eine Datei.
4. Nach `Import-Csv` stimmt die Buildnummer weiterhin.
5. Ein fehlender Zielordner erzeugt den erwarteten kontrollierten Fehler.

![Automatisierter Testlauf](screenshots/04-automated-tests.png)

Der Endstand bestand alle fünf Tests. Das Testskript verwendet ein eigenes
temporäres Verzeichnis, räumt es anschließend wieder auf und benötigt keine
zusätzlichen PowerShell-Module.

## Was ich aus dem Lab mitnehme

Das Ergebnis ist kein großes Enterprise-Projekt. Es zeigt aber einen
vollständigen technischen Ablauf: Anforderung verstehen, Datenquellen
vergleichen, strukturiert implementieren, einen Fehler reproduzieren, die
Ursache beheben und den finalen Stand automatisiert prüfen.

Gerade für Endpoint-Administration ist dieser Arbeitsstil wichtiger als ein
einzelner Befehl. Als nächste getrennte Übung möchte ich einen lokalen
Endpoint-Sicherheitsreport für TPM, Secure Boot und BitLocker erstellen.
