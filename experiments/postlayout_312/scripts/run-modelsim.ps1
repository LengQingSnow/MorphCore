param(
    [ValidateSet('zero','audit','timed')]
    [string]$Mode = 'audit'
)
$ErrorActionPreference = 'Stop'
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../..')).Path
$out = Join-Path $project 'output\postlayout-312'
$in = (Join-Path $out 'windows-inputs') -replace '\\', '/'
$bin = if ($env:MODELSIM_BIN) { $env:MODELSIM_BIN } else { 'D:\modelsim\modelsim\win64' }
$run = Join-Path $out ('modelsim-' + $Mode)
New-Item -ItemType Directory -Path $run -Force | Out-Null
Push-Location -LiteralPath $run
try {
    if (!(Test-Path -LiteralPath 'work')) {
        & "$bin\vlib.exe" work
        if ($LASTEXITCODE) { exit $LASTEXITCODE }
    }
    $models = @("$in/primitives.v","$in/sky130-modelsim.v")
    if ($Mode -eq 'timed') {
        $models += "$in/sram22-specify.v"
        $netlist = "$in/6_final.v"
        $sdf = "$in/6_final.tt.sdf"
    } else {
        $models += "$in/sram22_256x32m4w8.v"
        $netlist = "$in/6_final.v"
        $sdf = "$in/6_final.tt.sdf"
    }
    [string[]]$defines = if ($Mode -eq 'zero') { '+define+FUNCTIONAL' } else { '+define+WATCH_TIMING' }
    & "$bin\vlog.exe" -sv -work work @defines @models $netlist "$in/tb_boot.sv" *> compile.log
    if ($LASTEXITCODE) { Get-Content -LiteralPath compile.log -Tail 32; exit $LASTEXITCODE }
    [string[]]$timing = if ($Mode -eq 'zero') { @() } else { @('-sdftyp',"/tb_boot/dut=$sdf") }
    $command = if ($Mode -eq 'audit') { 'onerror {quit -code 1}; run 10 ns; quit -code 0' } else {
        'onerror {quit -code 1}; run -all; quit -code 0'
    }
    & "$bin\vsim.exe" -c -t 1ps -onfinish stop @timing -do $command work.tb_boot '+uart=uart.log' *> sim.log
    $status = $LASTEXITCODE
    Get-Content -LiteralPath sim.log -Tail 28
    if ($status) { exit $status }
    if ($Mode -ne 'audit' -and !(Select-String -LiteralPath sim.log -SimpleMatch POSTLAYOUT_BOOT_PASS -Quiet)) {
        throw 'The boot test omitted its self-check pass record.'
    }
} finally {
    Pop-Location
}
