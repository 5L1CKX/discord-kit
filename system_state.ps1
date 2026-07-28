param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('save','restore')]
    [string]$Action,

    [Parameter(Mandatory=$true)]
    [string]$StatePath
)

$ifaceRoot = 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces'

function Save-State {
    if (Test-Path $StatePath) { return }

    $adapters = @()
    foreach ($a in Get-NetAdapter -ErrorAction SilentlyContinue) {
        $key = Join-Path $ifaceRoot $a.InterfaceGuid
        $ns = ''
        if (Test-Path $key) {
            $v = (Get-ItemProperty $key -Name NameServer -ErrorAction SilentlyContinue).NameServer
            if ($v) { $ns = $v }
        }
        $adapters += [PSCustomObject]@{
            guid       = $a.InterfaceGuid
            alias      = $a.Name
            nameServer = $ns
        }
    }

    $tcp = @()
    foreach ($s in Get-NetTCPSetting -ErrorAction SilentlyContinue) {
        if ($s.SettingName -eq 'Automatic') { continue }
        $tcp += [PSCustomObject]@{
            name       = $s.SettingName
            timestamps = [string]$s.Timestamps
        }
    }

    [PSCustomObject]@{
        savedAt  = (Get-Date).ToString('s')
        adapters = $adapters
        tcp      = $tcp
    } | ConvertTo-Json -Depth 4 | Set-Content -Path $StatePath -Encoding utf8
}

function Restore-State {
    if (-not (Test-Path $StatePath)) {
        Write-Host "  no saved state, nothing to restore" -ForegroundColor DarkGray
        return
    }

    $state = Get-Content $StatePath -Raw | ConvertFrom-Json
    $done = 0
    $failed = 0

    foreach ($rec in $state.adapters) {
        $a = Get-NetAdapter -ErrorAction SilentlyContinue |
             Where-Object { $_.InterfaceGuid -eq $rec.guid }
        if (-not $a) { continue }

        try {
            if ([string]::IsNullOrWhiteSpace($rec.nameServer)) {
                Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ResetServerAddresses -ErrorAction Stop
            } else {
                $addrs = $rec.nameServer -split '[,\s]+' | Where-Object { $_ }
                Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ServerAddresses $addrs -ErrorAction Stop
            }
            $done++
        } catch {
            $failed++
            Write-Host ("  DNS on {0}: {1}" -f $rec.alias, $_.Exception.Message) -ForegroundColor Yellow
        }
    }

    foreach ($rec in $state.tcp) {
        if ([string]::IsNullOrWhiteSpace($rec.timestamps)) { continue }
        try {
            Set-NetTCPSetting -SettingName $rec.name -Timestamps $rec.timestamps -ErrorAction Stop
        } catch {
            $failed++
            Write-Host ("  TCP {0}: {1}" -f $rec.name, $_.Exception.Message) -ForegroundColor Yellow
        }
    }

    ipconfig /flushdns | Out-Null

    if ($failed -gt 0) {
        Write-Host ""
        Write-Host ("[WARN] {0} setting(s) could not be rolled back - run as administrator." -f $failed) -ForegroundColor Red
        Write-Host ("       Snapshot kept at {0}, retry with [G]." -f $StatePath) -ForegroundColor Red
        return
    }

    Remove-Item $StatePath -Force -ErrorAction SilentlyContinue
    Write-Host ("[OK] rolled back: DNS on {0} adapter(s) + TCP timestamps" -f $done) -ForegroundColor Green
}

if ($Action -eq 'save') { Save-State } else { Restore-State }
