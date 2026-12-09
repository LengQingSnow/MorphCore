$ErrorActionPreference = 'Stop'
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../..')).Path
$out = Join-Path $project 'output\postlayout-312'
$in = (Join-Path $out 'windows-inputs') -replace '\\','/'
$run = Join-Path $out 'modelsim-sram-probe'
$bin = if ($env:MODELSIM_BIN) { $env:MODELSIM_BIN } else { 'D:\modelsim\modelsim\win64' }
New-Item -ItemType Directory -Path $run -Force | Out-Null
Push-Location -LiteralPath $run
try {
    if (!(Test-Path -LiteralPath 'work')) { & "$bin\vlib.exe" work; if ($LASTEXITCODE) { exit $LASTEXITCODE } }
    & "$bin\vlog.exe" -sv -work work "$in/sram22-specify.v" (Join-Path $PSScriptRoot 'tb_sram_probe.sv') *> compile.log
    if ($LASTEXITCODE) { Get-Content compile.log -Tail 20; exit $LASTEXITCODE }
    $macro = 'vcd file macro-probe.vcd; vcd add -r /tb_sram_probe/*; run -all; quit -code 0'
    & "$bin\vsim.exe" -c -t 1ps -onfinish stop -sdftyp "/tb_sram_probe/dut=$in/sram-bank0-probe.sdf" -do $macro work.tb_sram_probe *> sim.log
    $status = $LASTEXITCODE
    Get-Content -LiteralPath sim.log -Tail 23
    if ($status) { exit $status }
    if (!(Select-String -LiteralPath sim.log -SimpleMatch SRAM_SDF_PROBE_PASS -Quiet)) {
        throw 'SRAM path-delay probe did not pass.'
    }
} finally {
    Pop-Location
}
