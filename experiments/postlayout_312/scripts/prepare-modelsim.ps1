$ErrorActionPreference = 'Stop'
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../..')).Path
$run = Join-Path $project 'output\postlayout-312'
$inputDir = Join-Path $run 'windows-inputs'
$wsl = if ($env:SOC_WSL_INPUTS) { $env:SOC_WSL_INPUTS } else {
    '\\wsl.localhost\OpenROAD-Ubuntu-22.04\home\openroad\projects\morphcore-postlayout-312'
}
$simLib = Join-Path $wsl 'sky130A\libs.ref\sky130_fd_sc_hd\verilog'

New-Item -ItemType Directory -Path $inputDir -Force | Out-Null
foreach ($name in @('6_final.v','6_final.tt.sdf','inputs.sha256','export-sdf.log')) {
    Copy-Item -LiteralPath (Join-Path $wsl $name) -Destination $inputDir
}
foreach ($name in @('primitives.v','sky130_fd_sc_hd.v')) {
    Copy-Item -LiteralPath (Join-Path $simLib $name) -Destination $inputDir
}
Copy-Item -LiteralPath (Join-Path $project 'experiments\sram22_1k_finish\macro\sram22_256x32m4w8.v') -Destination $inputDir
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'tb_boot.sv') -Destination $inputDir
$netlist = Join-Path $inputDir '6_final.v'
if (Select-String -LiteralPath $netlist -Pattern '^\s*sky130_fd_sc_hd__lpflow_bleeder_1\s' -Quiet) {
    throw 'This compatibility adaptation requires the bleeder model to be unused.'
}
$lib = [System.IO.File]::ReadAllText((Join-Path $inputDir 'sky130_fd_sc_hd.v'))
$lib = $lib.Replace('`default_nettype none', '`default_nettype wire')
$lib = $lib.Replace('(SHORT => VPWR) = (0:0:0,0:0:0,0:0:0,0:0:0,0:0:0,0:0:0);',
    '// Compatibility adaptation for an unused bleeder module.')
[System.IO.File]::WriteAllText((Join-Path $inputDir 'sky130-modelsim.v'), $lib, [System.Text.UTF8Encoding]::new($false))
& python (Join-Path $PSScriptRoot 'prepare-sram-timing.py') $inputDir
if ($LASTEXITCODE) { exit $LASTEXITCODE }
Get-FileHash -LiteralPath (Join-Path $inputDir '6_final.v'), (Join-Path $inputDir '6_final.tt.sdf') | Format-List
