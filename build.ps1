param([switch]$IncludeMyShortcuts)

$ErrorActionPreference = 'Stop'
$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$sourcePath = Join-Path $projectDir 'QuickText.cs'
$outputPath = Join-Path $projectDir 'QuickText.exe'
$iconPath = Join-Path $projectDir 'assets\app.ico'
$compiler = Join-Path ([Runtime.InteropServices.RuntimeEnvironment]::GetRuntimeDirectory()) 'csc.exe'
$resources = @()
if ($IncludeMyShortcuts) {
    $settingsPath = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'QuickText\shortcuts.txt'
    if (-not (Test-Path -LiteralPath $settingsPath -PathType Leaf)) {
        throw 'Save your shortcuts in QuickText before building a personal copy.'
    }
    $outputPath = Join-Path $projectDir 'QuickText-My.exe'
    $resources += "/resource:$settingsPath,QuickText.IncludedShortcuts,private"
}

& $compiler /nologo /target:winexe /platform:anycpu /codepage:65001 "/win32icon:$iconPath" "/out:$outputPath" @resources /reference:System.dll /reference:System.Drawing.dll /reference:System.Windows.Forms.dll $sourcePath
if ($LASTEXITCODE -ne 0) { throw "C# compiler failed with exit code $LASTEXITCODE" }
Write-Host "Built: $outputPath"
