[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

function Assert-Equal {
    param(
        [Parameter(Mandatory)]
        [object]$Expected,

        [Parameter(Mandatory)]
        [object]$Actual,

        [Parameter(Mandatory)]
        [string]$Name
    )

    if ($Expected -ne $Actual) {
        throw "FAIL: $Name. Expected '$Expected', got '$Actual'."
    }

    Write-Host "PASS: $Name" -ForegroundColor Green
}

function Assert-True {
    param(
        [Parameter(Mandatory)]
        [bool]$Condition,

        [Parameter(Mandatory)]
        [string]$Name
    )

    if (-not $Condition) {
        throw "FAIL: $Name."
    }

    Write-Host "PASS: $Name" -ForegroundColor Green
}

$scriptPath = Join-Path $PSScriptRoot '..\Get-SystemInventory.ps1'
$testRoot = Join-Path ([System.IO.Path]::GetTempPath()) (
    'SystemInventoryTests-' + [guid]::NewGuid().ToString('N')
)

New-Item -ItemType Directory -Path $testRoot | Out-Null

try {
    $csvPath = Join-Path $testRoot 'inventory.csv'
    $inventory = & $scriptPath -OutputPath $csvPath

    Assert-Equal `
        -Expected $env:COMPUTERNAME `
        -Actual $inventory.ComputerName `
        -Name 'Object contains the local computer name'

    Assert-True `
        -Condition ($inventory.OperatingSystem -like '*Windows 11*') `
        -Name 'CIM identifies Windows 11'

    Assert-True `
        -Condition (Test-Path -LiteralPath $csvPath -PathType Leaf) `
        -Name 'CSV export creates a file'

    $imported = Import-Csv -LiteralPath $csvPath

    Assert-Equal `
        -Expected $inventory.BuildNumber.ToString() `
        -Actual $imported.BuildNumber `
        -Name 'CSV roundtrip preserves the build number'

    $missingPath = Join-Path $testRoot 'missing\inventory.csv'
    $expectedErrorObserved = $false

    try {
        & $scriptPath -OutputPath $missingPath | Out-Null
    }
    catch {
        $expectedErrorObserved =
            $_.Exception.Message -like '*Output directory does not exist*'
    }

    Assert-True `
        -Condition $expectedErrorObserved `
        -Name 'Missing output directory causes a controlled error'

    Write-Host ''
    Write-Host 'RESULT: 5/5 tests passed.' -ForegroundColor Cyan
}
finally {
    if (Test-Path -LiteralPath $testRoot) {
        Remove-Item -LiteralPath $testRoot -Recurse -Force
    }
}
