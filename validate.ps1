# Local validation for the Palo Alto policy — no firewall required.
# Native-Windows equivalent of the Makefile. Run from this folder:
#   ./validate.ps1            # run all offline checks
#   ./validate.ps1 -Install   # first-time: install collection + SDK + linter
[CmdletBinding()]
param(
    [switch]$Install
)

$ErrorActionPreference = "Stop"
$playbook = "security_policy.yml"

function Invoke-Step($name, $cmd) {
    Write-Host "==> $name" -ForegroundColor Cyan
    & $cmd
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAILED: $name" -ForegroundColor Red
        exit $LASTEXITCODE
    }
}

if ($Install) {
    Invoke-Step "Install collection" { ansible-galaxy collection install -r requirements.yml }
    Invoke-Step "Install SDK + linter" { pip install pan-os-python ansible-lint }
}

Invoke-Step "Syntax check"  { ansible-playbook $playbook --syntax-check }
Invoke-Step "Lint"          { ansible-lint }
Invoke-Step "List tasks"    { ansible-playbook $playbook --list-tasks }

Write-Host "All offline checks passed." -ForegroundColor Green
