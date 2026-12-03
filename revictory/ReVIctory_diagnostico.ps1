# Collects what Windows recorded around the last crash, so Claude can read it.
$ErrorActionPreference = 'Continue'
$out = Join-Path $PSScriptRoot 'ReVIctory-datos\diagnostico.txt'
$since = (Get-Date).AddDays(-2)
$lines = @()
$lines += "=== Generated: $(Get-Date -Format s)"
$lines += "=== Last boot: $((Get-CimInstance Win32_OperatingSystem).LastBootUpTime)"

$lines += "`n=== System: restarts, power loss, hardware errors, GPU and memory"
$sys = Get-WinEvent -FilterHashtable @{ LogName = 'System'; StartTime = $since } -ErrorAction SilentlyContinue |
    Where-Object {
        $_.Id -in 41, 6008, 6005, 6006, 1001, 4101, 2004, 1074, 26, 19, 18, 17 -or
        $_.ProviderName -match 'WHEA|Kernel-Power|amdkmdag|Display|Resource-Exhaustion|BugCheck'
    }
$lines += $sys | ForEach-Object { "$($_.TimeCreated.ToString('s')) [$($_.Id)] $($_.ProviderName): $(($_.Message -split "`n")[0])" }

$lines += "`n=== Application: crashes and hangs"
$app = Get-WinEvent -FilterHashtable @{ LogName = 'Application'; StartTime = $since } -ErrorAction SilentlyContinue |
    Where-Object { $_.Id -in 1000, 1001, 1002, 1026 }
$lines += $app | ForEach-Object { "$($_.TimeCreated.ToString('s')) [$($_.Id)] $($_.ProviderName): $(($_.Message -split "`n")[0..6] -join ' | ')" }

$lines += "`n=== Low memory (Resource-Exhaustion-Detector)"
$low = Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Resource-Exhaustion-Detector/Operational'; StartTime = $since } -ErrorAction SilentlyContinue
$lines += $low | ForEach-Object { "$($_.TimeCreated.ToString('s')) [$($_.Id)]: $(($_.Message -split "`n")[0..3] -join ' | ')" }

$lines += "`n=== Crash dumps"
$lines += Get-ChildItem "$env:LOCALAPPDATA\CrashDumps", "C:\Windows\Minidump" -ErrorAction SilentlyContinue |
    Where-Object { $_.LastWriteTime -gt $since } | ForEach-Object { "$($_.LastWriteTime.ToString('s')) $($_.FullName) $([int]($_.Length / 1MB)) MB" }

$lines += "`n=== Memory now"
$os = Get-CimInstance Win32_OperatingSystem
$lines += "RAM total $([int]($os.TotalVisibleMemorySize / 1KB)) MB, free $([int]($os.FreePhysicalMemory / 1KB)) MB"
$lines += Get-CimInstance Win32_PageFileUsage | ForEach-Object { "Pagefile $($_.Name): $($_.AllocatedBaseSize) MB allocated, peak $($_.PeakUsage) MB" }


$lines += "`n=== Details of each unexpected restart (Kernel-Power 41)"
$k41 = Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 41; StartTime = (Get-Date).AddDays(-7) } -ErrorAction SilentlyContinue
foreach ($e in $k41) {
    $x = [xml]$e.ToXml()
    $d = ($x.Event.EventData.Data | ForEach-Object { "$($_.Name)=$($_.'#text')" }) -join ', '
    $lines += "$($e.TimeCreated.ToString('s')): $d"
}

$lines += "`n=== RAM modules and speed"
$lines += Get-CimInstance Win32_PhysicalMemory | ForEach-Object { "$($_.BankLabel) $($_.DeviceLocator): $([int]($_.Capacity / 1GB)) GB, speed $($_.Speed), configured $($_.ConfiguredClockSpeed), $($_.PartNumber)" }

$lines += "`n=== BIOS, graphics driver, power plan"
$b = Get-CimInstance Win32_BIOS
$lines += "BIOS $($b.SMBIOSBIOSVersion) $($b.ReleaseDate)"
$lines += Get-CimInstance Win32_VideoController | ForEach-Object { "GPU $($_.Name) driver $($_.DriverVersion) $($_.DriverDate)" }
$lines += (powercfg /getactivescheme) 2>&1

$lines += "`n=== Disk errors (7 days)"
$dk = Get-WinEvent -FilterHashtable @{ LogName = 'System'; StartTime = (Get-Date).AddDays(-7) } -ErrorAction SilentlyContinue |
    Where-Object { $_.ProviderName -match '^(disk|stornvme|storahci|Ntfs|volmgr|partmgr)$' -and $_.Level -le 3 }
$lines += $dk | Select-Object -First 40 | ForEach-Object { "$($_.TimeCreated.ToString('s')) [$($_.Id)] $($_.ProviderName): $(($_.Message -split "`n")[0])" }
$lines += "count: $(@($dk).Count)"

$lines += "`n=== Disks and health"
$lines += Get-PhysicalDisk | ForEach-Object {
    $r = $_ | Get-StorageReliabilityCounter -ErrorAction SilentlyContinue
    "$($_.FriendlyName) $($_.MediaType) $([int]($_.Size / 1GB)) GB health=$($_.HealthStatus) temp=$($r.Temperature) wear=$($r.Wear) readErrors=$($r.ReadErrorsTotal) writeErrors=$($r.WriteErrorsTotal) hours=$($r.PowerOnHours)"
}
$lines += Get-Volume | Where-Object DriveLetter | ForEach-Object { "Drive $($_.DriveLetter): $([int]($_.SizeRemaining / 1GB)) GB free of $([int]($_.Size / 1GB)) GB, $($_.HealthStatus)" }

$lines += "`n=== Memory compression and crash dump settings"
$lines += "MemoryCompression=$((Get-MMAgent).MemoryCompression)"
$cc = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl'
$lines += "CrashDumpEnabled=$($cc.CrashDumpEnabled) MinidumpDir=$($cc.MinidumpDir) DumpFile=$($cc.DumpFile)"
$lines += "Memory.dmp exists: $(Test-Path C:\Windows\MEMORY.DMP)"

$lines += "`n=== Memory diagnostic results"
$md = Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-MemoryDiagnostics-Results' } -MaxEvents 5 -ErrorAction SilentlyContinue
$lines += $md | ForEach-Object { "$($_.TimeCreated.ToString('s')) [$($_.Id)]: $(($_.Message -split "`n")[0])" }

[IO.File]::WriteAllLines($out, $lines)
Write-Host "Done. Tell Claude: 'diagnóstico listo'"
