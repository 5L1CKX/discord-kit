$servers = @(
    @{ip='1.1.1.1';         alt='1.0.0.1';         name='Cloudflare'},
    @{ip='8.8.8.8';         alt='8.8.4.4';          name='Google'},
    @{ip='9.9.9.9';         alt='149.112.112.112';   name='Quad9'},
    @{ip='77.88.8.1';       alt='77.88.8.8';         name='Yandex'},
    @{ip='94.140.14.14';    alt='94.140.15.15';      name='AdGuard'},
    @{ip='95.85.95.85';     alt='2.56.220.2';        name='Gcore (CIS)'},
    @{ip='208.67.222.222';  alt='208.67.220.220';    name='OpenDNS'},
    @{ip='195.46.39.39';    alt='195.46.39.40';      name='SafeDNS (RU)'},
    @{ip='4.2.2.1';         alt='4.2.2.2';           name='Level3'},
    @{ip='156.154.70.1';    alt='156.154.71.1';      name='Neustar'},
    @{ip='45.90.28.230';    alt='45.90.30.230';      name='NextDNS'},
    @{ip='76.76.2.0';       alt='76.76.10.0';        name='ControlD'},
    @{ip='83.220.169.155';  alt='83.220.169.156';    name='Comss (CIS)'},
    @{ip='185.222.222.222'; alt='45.11.45.11';       name='DNS.SB'}
)

$testHost = 'discord.com'

function Run-Test {
    Write-Host ""
    Write-Host "  Testing $($servers.Count) DNS servers on [$testHost]..." -ForegroundColor Cyan

    $results = @()
    foreach ($s in $servers) {
        try {
            $times = @()
            for ($r = 0; $r -lt 3; $r++) {
                $t = [Diagnostics.Stopwatch]::StartNew()
                Resolve-DnsName $testHost -Server $s.ip -Type A -ErrorAction Stop | Out-Null
                $t.Stop()
                $times += $t.ElapsedMilliseconds
            }
            $avg = [math]::Round(($times | Measure-Object -Average).Average)
            $results += [PSCustomObject]@{server=$s; ms=$avg}
        } catch {
            $results += [PSCustomObject]@{server=$s; ms=9999}
        }
    }

    $results = $results | Sort-Object ms

    Write-Host ""
    Write-Host "  Results (avg of 3 pings, sorted by speed):" -ForegroundColor Yellow
    Write-Host ""
    for ($i = 0; $i -lt $results.Count; $i++) {
        $r = $results[$i]
        $num = "[$($i+1)]"
        if ($r.ms -ge 9999) {
            Write-Host ("  {0,-4} {1,-16} {2,-18} TIMEOUT" -f $num, $r.server.name, "($($r.server.ip))") -ForegroundColor Red
        } elseif ($i -eq 0) {
            Write-Host ("  {0,-4} {1,-16} {2,-18} {3}ms  <-- fastest" -f $num, $r.server.name, "($($r.server.ip))", $r.ms) -ForegroundColor Green
        } else {
            Write-Host ("  {0,-4} {1,-16} {2,-18} {3}ms" -f $num, $r.server.name, "($($r.server.ip))", $r.ms)
        }
    }

    return $results
}

$results = Run-Test

while ($true) {
    Write-Host ""
    Write-Host "  [R] Retest  |  [D] Change test host ($testHost)  |  [1-$($results.Count)] Pick server  |  ENTER = fastest ($($results[0].server.name))" -ForegroundColor Cyan
    $choice = Read-Host "  Choose"

    if ($choice -eq 'r' -or $choice -eq 'R') {
        $results = Run-Test
        continue
    }

    if ($choice -eq 'd' -or $choice -eq 'D') {
        $h = Read-Host "  Test host (blank = discord.com)"
        if ([string]::IsNullOrWhiteSpace($h)) { $testHost = 'discord.com' } else { $testHost = $h.Trim() }
        $results = Run-Test
        continue
    }

    if ([string]::IsNullOrWhiteSpace($choice)) {
        $chosen = $results[0].server
    } else {
        $idx = [int]$choice - 1
        if ($idx -ge 0 -and $idx -lt $results.Count) {
            $chosen = $results[$idx].server
        } else {
            Write-Host "  Invalid choice." -ForegroundColor Red
            continue
        }
    }

    break
}

$adapters = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' }
foreach ($a in $adapters) {
    Set-DnsClientServerAddress -InterfaceAlias $a.Name -ServerAddresses $chosen.ip, $chosen.alt -ErrorAction SilentlyContinue
}
ipconfig /flushdns | Out-Null
Write-Host ""
Write-Host ("[OK] DNS set: {0} ({1})" -f $chosen.name, $chosen.ip) -ForegroundColor Green
Write-Host ""
