<#
.SYNOPSIS
    Register qrcp context menu entries for current user (no admin required).
#>
param(
    [int]$StartPort = 18080,
    [string]$Interface = ""
)

function U($b64) { [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($b64)) }

$scriptPath = Join-Path $PSScriptRoot "Share-QR.ps1"
$cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`" -StartPort $StartPort"
if ($Interface) { $cmd += " -Interface `"$Interface`"" }
$cmd += " -Paths `"%1`""

$iconExe = ""
$cmdCheck = Get-Command qrcp.exe -ErrorAction SilentlyContinue
if ($cmdCheck) { $iconExe = $cmdCheck.Source }

$items = @(
    @{ Path = 'HKCU:\Software\Classes\*\shell\QRCodeShare'; Label = (U '5omr56CB5YiG5Lqr5q2k5paH5Lu2') },
    @{ Path = 'HKCU:\Software\Classes\Directory\shell\QRCodeShare'; Label = (U '5omr56CB5YiG5Lqr5q2k5paH5Lu25aS5') }
)

foreach ($it in $items) {
    New-Item -Path "$($it.Path)\command" -Force -ErrorAction Stop | Out-Null
    Set-ItemProperty -LiteralPath $it.Path -Name '(Default)' -Value $it.Label -ErrorAction Stop
    Set-ItemProperty -LiteralPath "$($it.Path)\command" -Name '(Default)' -Value $cmd -ErrorAction Stop
    if ($iconExe) {
        New-ItemProperty -LiteralPath $it.Path -Name 'Icon' -Value $iconExe -PropertyType String -Force | Out-Null
    }
    New-ItemProperty -LiteralPath $it.Path -Name 'MultiSelectModel' -Value 'Single' -PropertyType String -Force | Out-Null
}

Write-Host "Context menu installed for current user (HKCU)." -ForegroundColor Green
Write-Host "  - Right-click a file   -> Scan QR code to share file"
Write-Host "  - Right-click a folder -> Scan QR code to share folder"
Write-Host "On Windows 11, click 'Show more options' in the right-click menu."
Write-Host "Run uninstall.ps1 (or uninstall.bat) to remove these entries."
