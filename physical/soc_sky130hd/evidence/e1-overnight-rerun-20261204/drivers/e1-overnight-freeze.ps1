param(
    [Parameter(Mandatory=$true)][string] $Root,
    [Parameter(Mandatory=$true)][string] $ContainerId
)
$ErrorActionPreference = 'Stop'
$docker = 'E:\OpenROAD\runtime\docker\app\resources\bin\docker.exe'
$holdPath = Join-Path $Root 'hold-ready.json'
$lastOdb = Join-Path $Root 'last.odb'
$watchStamp = Join-Path $Root 'pause-monitor-live.txt'
$receipt = Join-Path $Root 'pause-receipt.txt'
$started = Get-Date
$lastBeat = [DateTime]::MinValue

while ((Get-Date) - $started -lt [TimeSpan]::FromDays(2)) {
    if ((Get-Date) - $lastBeat -ge [TimeSpan]::FromMinutes(1)) {
        $lastBeat = Get-Date
        Set-Content -LiteralPath $watchStamp -Value ($lastBeat.ToString('o'))
    }
    if ((Test-Path -LiteralPath $holdPath) -and (Test-Path -LiteralPath $lastOdb)) {
        $state = Get-Content -LiteralPath $holdPath -Raw | ConvertFrom-Json
        $sha = (Get-FileHash -LiteralPath $lastOdb).Hash.ToLowerInvariant()
        if ($state.odb -ne 'last.odb' -or $state.sha256 -ne $sha) {
            throw 'Final checkpoint verification failed'
        }
        $paused = & $docker inspect -f '{{.State.Paused}}' $ContainerId
        if ($LASTEXITCODE -ne 0) { Start-Sleep -Seconds 15; continue }
        if ($paused -ne 'true') {
            & $docker pause $ContainerId
            if ($LASTEXITCODE -ne 0) { Start-Sleep -Seconds 15; continue }
        }
        $result = & $docker inspect -f 'container={{.Name}} running={{.State.Running}} paused={{.State.Paused}}' $ContainerId
        if ($LASTEXITCODE -eq 0 -and $result -match 'running=true paused=true') {
            $temp = "$receipt.tmp"
            @((Get-Date).ToString('o'), $result, (Get-Content -LiteralPath $holdPath -Raw)) |
                Set-Content -LiteralPath $temp -Encoding utf8
            Move-Item -LiteralPath $temp -Destination $receipt -Force
            exit 0
        }
    }
    Start-Sleep -Seconds 10
}
throw 'Pause watcher timed out before seeing a verified final checkpoint.'
