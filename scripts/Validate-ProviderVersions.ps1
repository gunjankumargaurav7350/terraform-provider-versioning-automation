<#
.SYNOPSIS
    Enforces Terraform required_version and pessimistic (~>) provider version constraints.
#>
[CmdletBinding()]
param(
    [string]$VersionsFile = "./terraform/versions.tf",
    [string]$LockFile = "./terraform/.terraform.lock.hcl"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$content = Get-Content -Path $VersionsFile -Raw

if ($content -notmatch 'required_version\s*=\s*"[^"]+"') {
    throw "Missing required_version constraint in $VersionsFile"
}
if ($content -notmatch 'required_providers\s*\{') {
    throw "Missing required_providers block in $VersionsFile"
}

$versionMatches = [regex]::Matches($content, 'version\s*=\s*"([^"]+)"')
if ($versionMatches.Count -eq 0) {
    throw "No provider version constraints found in $VersionsFile"
}

foreach ($m in $versionMatches) {
    $v = $m.Groups[1].Value
    if ($v -eq "*" -or ($v -match '^>=\s*[0-9]' -and $v -notmatch '<')) {
        throw "Unbounded provider version constraint detected: '$v'. Use '~> X.Y' or an explicit upper bound."
    }
    Write-Host "[OK] Verified provider version constraint: $v"
}

if (Test-Path $LockFile) {
    $lock = Get-Content -Path $LockFile -Raw
    foreach ($plat in @("linux_amd64", "windows_amd64")) {
        if ($lock -match $plat) {
            Write-Host "[OK] Lockfile contains checksums for $plat"
        }
    }
}
Write-Host "[PASS] All provider versioning checks passed."
