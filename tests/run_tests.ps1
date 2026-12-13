param([string]$Daomai = 'daomai')
Set-Location (Split-Path -Parent $PSScriptRoot)
& $Daomai run --path . tests/test_rv32i.tg
if ($LASTEXITCODE -ne 0) { Write-Host 'FAILED'; exit 1 }
& $Daomai run --path . tests/oob_trap.tg
if ($LASTEXITCODE -eq 0) { Write-Host 'FAILED: out-of-bounds guest memory access did not trap'; exit 1 }
Write-Host 'tigr-daomaidbt: all tests passed'
