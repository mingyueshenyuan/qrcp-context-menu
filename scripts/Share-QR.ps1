<#
.SYNOPSIS
    Share files or folders over LAN via a QR code (powered by qrcp).
.DESCRIPTION
    Launches qrcp with automatic physical network adapter selection,
    automatic free port detection and browser-based high-resolution QR code.
    Close the console window to stop sharing.
#>
param(
    [Parameter(Mandatory=$true, Position=0, ValueFromRemainingArguments=$true)]
    [string[]]$Paths,

    [string]$Interface = "",
    [int]$StartPort = 18080,
    [string]$QRCPPath = ""
)

function U($b64) { [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($b64)) }

function Find-Qrcp([string]$override) {
    if ($override -and (Test-Path -LiteralPath $override)) { return (Resolve-Path -LiteralPath $override).Path }
    if ($env:QRCP_EXE -and (Test-Path -LiteralPath $env:QRCP_EXE)) { return $env:QRCP_EXE }

    $localCandidates = @(
        (Join-Path $PSScriptRoot "qrcp.exe"),
        (Join-Path (Split-Path $PSScriptRoot -Parent) "bin\qrcp.exe")
    )
    foreach ($c in $localCandidates) { if (Test-Path -LiteralPath $c) { return $c } }

    $cmd = Get-Command qrcp.exe -ErrorAction SilentlyContinue
    if ($cmd -and $cmd.Source -and (Test-Path -LiteralPath $cmd.Source)) { return $cmd.Source }

    $scoop = Join-Path $env:USERPROFILE "scoop\shims\qrcp.exe"
    if (Test-Path -LiteralPath $scoop) { return $scoop }

    $wingetRoot = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages"
    if (Test-Path $wingetRoot) {
        $found = Get-ChildItem $wingetRoot -Directory -Filter "claudiodangelis.qrcp*" -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending |
            ForEach-Object { Get-ChildItem $_.FullName -Filter qrcp.exe -File -ErrorAction SilentlyContinue } |
            Select-Object -First 1
        if ($found) { return $found.FullName }
    }
    return $null
}

$exe = Find-Qrcp $QRCPPath
if (-not $exe) {
    Write-Host (U "5pyq5om+5YiwIHFyY3Ag56iL5bqP77yM6K+35YWI5a6J6KOF77yad2luZ2V0IGluc3RhbGwgLS1pZD1jbGF1ZGlvZGFuZ2VsaXMucXJjcCAtZeOAguWuieijheWQjuaMieWbnui9puWFs+mXreeql+WPo+OAgg==")
    [void](Read-Host)
    exit 1
}

# Pick a physical network adapter (skip proxy/virtual adapters like Mihomo 198.18.x.x)
function Select-Interface([string]$specified) {
    if ($specified) { return $specified }
    $routes = Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue
    $candidates = @()
    foreach ($na in (Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' })) {
        if ($na.InterfaceDescription -match 'Mihomo|Clash|TAP|Wintun|VMware|VirtualBox|Virtual|Loopback|Tailscale') { continue }
        $ips = @(Get-NetIPAddress -AddressFamily IPv4 -InterfaceIndex $na.ifIndex -ErrorAction SilentlyContinue | Where-Object {
            $_.IPAddress -match '^(192\.168\.|10\.|172\.(1[6-9]|2[0-9]|3[0-1]))\.' -and $_.IPAddress -notlike '198.18.*' -and $_.IPAddress -notlike '198.19.*'
        })
        if ($ips.Count -eq 0) { continue }
        $r = $routes | Where-Object { $_.InterfaceIndex -eq $na.ifIndex } | Sort-Object RouteMetric | Select-Object -First 1
        if ($r) { $metric = [int]$r.RouteMetric + [int]$na.InterfaceMetric } else { $metric = 5000 + [int]$na.InterfaceMetric }
        $candidates += [pscustomobject]@{ Name = $na.Name; Metric = $metric }
    }
    $best = ($candidates | Sort-Object Metric | Select-Object -First 1).Name
    if ($best) { return $best }

    $fallback = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object {
        $_.IPAddress -match '^(192\.168\.|10\.)' -and $_.InterfaceAlias -notmatch 'Mihomo|Loopback'
    } | Select-Object -First 1
    if ($fallback) { return $fallback.InterfaceAlias }
    return "WLAN"
}

$iface = Select-Interface $Interface

# Find a free TCP port starting from $StartPort
$port = $StartPort
for ($p = $StartPort; $p -lt ($StartPort + 200); $p++) {
    $busy = Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue
    if (-not $busy) { $port = $p; break }
}

try {
    $Host.UI.RawUI.BackgroundColor = [System.ConsoleColor]::White
    $Host.UI.RawUI.ForegroundColor = [System.ConsoleColor]::Black
    Clear-Host
    $Host.UI.RawUI.WindowTitle = "QR File Share - Close window to stop"
} catch {}

Write-Host (U "5q2j5Zyo5bGA5Z+f572R5YiG5Lqr77yM5bey6Ieq5Yqo5Zyo5rWP6KeI5Zmo5omT5byA6auY5riF5LqM57u056CB6aG16Z2i") -ForegroundColor DarkBlue
Write-Host ("Adapter: $iface   Port: $port")
Write-Host (U "6K+355So5omL5py655u45py65oiW5rWP6KeI5Zmo5omr56CB77yI5omL5py66ZyA5LiO55S16ISR6L+e5o6l5ZCM5LiA5LiqIFdpLUZp77yJ44CC")
Write-Host (U "5o+Q56S677ya5YWz6Zet5pys56qX5Y+j5Y2z5YGc5q2i5YiG5Lqr77yb5LuF5YWz6Zet5rWP6KeI5Zmo5LqM57u056CB6aG16Z2i5LiN5Lya5Lit5pat5LiL6L2944CC") -ForegroundColor DarkRed
Write-Host ""

& $exe -i $iface -k -r -b -p $port -- $Paths

Write-Host ""
Write-Host (U "5YiG5Lqr5bey5YGc5q2i44CC5oyJ5Zue6L2m6ZSu5YWz6Zet5q2k56qX5Y+j44CC")
[void](Read-Host)
