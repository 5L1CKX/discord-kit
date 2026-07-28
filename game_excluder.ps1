param(
    [Parameter(Mandatory=$true)]
    [string]$ListPath
)

function Get-GameProcesses {
    $conns = @()
    $conns += Get-NetTCPConnection -State Established -ErrorAction SilentlyContinue |
        Select-Object OwningProcess, RemoteAddress
    $conns += Get-NetUDPEndpoint -ErrorAction SilentlyContinue |
        Where-Object { $_.RemoteAddress -and $_.RemoteAddress -ne '0.0.0.0' -and $_.RemoteAddress -ne '::' } |
        Select-Object OwningProcess, RemoteAddress

    $conns = $conns | Where-Object { Test-Routable $_.RemoteAddress }

    $groups = $conns | Group-Object OwningProcess
    $out = @()
    foreach ($g in $groups) {
        $p = Get-Process -Id ([int]$g.Name) -ErrorAction SilentlyContinue
        if (-not $p) { continue }
        $ips = $g.Group | ForEach-Object { $_.RemoteAddress } | Sort-Object -Unique
        $out += [PSCustomObject]@{ name = $p.ProcessName; pid = $p.Id; ips = $ips }
    }
    return $out | Sort-Object { $_.ips.Count } -Descending
}

function Test-Routable {
    param([string]$ip)
    if ([string]::IsNullOrWhiteSpace($ip)) { return $false }
    if ($ip -notmatch '^\d+\.\d+\.\d+\.\d+$') { return $false }
    $o = $ip.Split('.') | ForEach-Object { [int]$_ }
    if ($o[0] -eq 0 -or $o[0] -eq 127 -or $o[0] -ge 224) { return $false }
    if ($o[0] -eq 10) { return $false }
    if ($o[0] -eq 172 -and $o[1] -ge 16 -and $o[1] -le 31) { return $false }
    if ($o[0] -eq 192 -and $o[1] -eq 168) { return $false }
    if ($o[0] -eq 169 -and $o[1] -eq 254) { return $false }
    if ($o[0] -eq 100 -and $o[1] -ge 64 -and $o[1] -le 127) { return $false }
    return $true
}

function To-Subnet {
    param([string]$ip)
    $o = $ip.Split('.')
    return "$($o[0]).$($o[1]).$($o[2]).0/24"
}

Write-Host ""
Write-Host "  Game server excluder" -ForegroundColor Cyan
Write-Host "  Start the game (bypass off via [G] if it won't launch), get to the lobby," -ForegroundColor DarkGray
Write-Host "  leave it running, then pick its process here." -ForegroundColor DarkGray
Write-Host ""

while ($true) {
    $procs = Get-GameProcesses
    if (-not $procs -or $procs.Count -eq 0) {
        Write-Host "  No outbound connections found." -ForegroundColor Red
        Read-Host "  ENTER to go back" | Out-Null
        return
    }

    $shown = $procs | Select-Object -First 20
    for ($i = 0; $i -lt $shown.Count; $i++) {
        Write-Host ("  [{0,2}] {1,-28} pid {2,-7} {3} remote ip(s)" -f ($i+1), $shown[$i].name, $shown[$i].pid, $shown[$i].ips.Count)
    }

    Write-Host ""
    Write-Host "  [R] Rescan  |  [1-$($shown.Count)] Pick process  |  ENTER = back" -ForegroundColor Cyan
    $choice = Read-Host "  Choose"

    if ([string]::IsNullOrWhiteSpace($choice)) { return }
    if ($choice -eq 'r' -or $choice -eq 'R') { Write-Host ""; continue }

    $idx = 0
    if (-not [int]::TryParse($choice, [ref]$idx) -or $idx -lt 1 -or $idx -gt $shown.Count) {
        Write-Host "  Invalid choice." -ForegroundColor Red
        continue
    }

    $target = $shown[$idx - 1]
    $subnets = $target.ips | ForEach-Object { To-Subnet $_ } | Sort-Object -Unique

    $existing = @()
    if (Test-Path $ListPath) {
        $existing = Get-Content $ListPath | ForEach-Object { $_.Trim() } | Where-Object { $_ }
    }
    $new = $subnets | Where-Object { $existing -notcontains $_ }

    Write-Host ""
    Write-Host ("  {0}: {1} subnet(s), {2} new" -f $target.name, $subnets.Count, $new.Count) -ForegroundColor Yellow
    foreach ($s in $subnets) {
        if ($new -contains $s) { Write-Host "    $s" -ForegroundColor Green }
        else { Write-Host "    $s  (already excluded)" -ForegroundColor DarkGray }
    }

    if ($new.Count -eq 0) {
        Write-Host ""
        Read-Host "  Nothing to add. ENTER to go back" | Out-Null
        return
    }

    Write-Host ""
    $ok = Read-Host "  Add these to the exclude list? [y/N]"
    if ($ok -eq 'y' -or $ok -eq 'Y') {
        Add-Content -Path $ListPath -Value $new -Encoding ascii
        Write-Host ""
        Write-Host ("[OK] {0} subnet(s) added. Restart the bypass to apply." -f $new.Count) -ForegroundColor Green
        Write-Host ""
        Read-Host "  ENTER to go back" | Out-Null
    }
    return
}
