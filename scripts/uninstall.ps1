<#
.SYNOPSIS
    Remove qrcp context menu entries from current user registry.
#>
$paths = @(
    'HKCU:\Software\Classes\*\shell\QRCodeShare',
    'HKCU:\Software\Classes\Directory\shell\QRCodeShare'
)

foreach ($p in $paths) {
    if (Test-Path -LiteralPath $p) {
        Remove-Item -LiteralPath $p -Recurse -Force -ErrorAction Stop
    }
}

Write-Host "Context menu entries removed." -ForegroundColor Green
