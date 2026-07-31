[CmdletBinding()]
param(
    [string]$OutputPath = (Join-Path $PSScriptRoot 'system-inventory.csv')
)

$os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop

$inventory = [pscustomobject]@{
    ComputerName    = $env:COMPUTERNAME
    OperatingSystem = $os.Caption
    Version         = $os.Version
    BuildNumber     = $os.BuildNumber
    Architecture    = $os.OSArchitecture
    CollectedAt     = Get-Date
}

$outputDirectory = Split-Path -Path $OutputPath -Parent

if ([string]::IsNullOrWhiteSpace($outputDirectory)) {
    $outputDirectory = '.'
}

if (-not (Test-Path -LiteralPath $outputDirectory -PathType Container)) {
    throw "Output directory does not exist: $outputDirectory"
}

$inventory |
    Export-Csv `
        -LiteralPath $OutputPath `
        -NoTypeInformation `
        -Encoding UTF8 `
        -ErrorAction Stop

$inventory
