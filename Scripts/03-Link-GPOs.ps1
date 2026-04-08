#Requires -Module GroupPolicy
<#
.SYNOPSIS
    03-Link-GPOs.ps1 - Link GPOs to domain root and department OUs
.PARAMETER Domain
    FQDN of the domain
.EXAMPLE
    .\03-Link-GPOs.ps1 -Domain "kdlab.local"
.NOTES
    Author: Kyle Dias | KD Tech Services
    Lab: GPO PowerShell Lab - Module 3
#>
param(
    [Parameter(Mandatory)][string]$Domain
)

function Write-Log {
    param([string]$M, [string]$L = "INFO")
    $c = switch ($L) { "SUCCESS" { "Green" } "WARN" { "Yellow" } "ERROR" { "Red" } default { "Cyan" } }
    Write-Host "[$L] $M" -ForegroundColor $c
}

$dc = "DC=" + ($Domain -split "\." -join ",DC=")

Write-Host "`n======================================" -ForegroundColor Cyan
Write-Host "  KD Tech - Link GPOs" -ForegroundColor Cyan
Write-Host "  Domain: $Domain" -ForegroundColor Cyan
Write-Host "======================================`n" -ForegroundColor Cyan

# Domain-wide GPOs
$domainLinks = @(
    "KDLAB-SEC-USBControl",
    "KDLAB-ALL-Wallpaper",
    "KDLAB-ALL-AuditPolicy"
)

Write-Host "  [1/2] Linking domain-wide GPOs..." -ForegroundColor Yellow
foreach ($gpo in $domainLinks) {
    try {
        New-GPLink -Name $gpo -Target $dc -LinkEnabled Yes -ErrorAction Stop | Out-Null
        Write-Log "Linked to domain root: $gpo" "SUCCESS"
    } catch {
        if ($_ -match "already") { Write-Log "Already linked: $gpo" "WARN" }
        else { Write-Log "Failed to link $gpo: $_" "ERROR" }
    }
}

# Department OU GPOs
$ouLinks = @(
    @{ GPO="KDLAB-IT-DriveMap";  OU="OU=IT,$dc" },
    @{ GPO="KDLAB-FIN-DriveMap"; OU="OU=Finance,$dc" },
    @{ GPO="KDLAB-HR-DriveMap";  OU="OU=HR,$dc" }
)

Write-Host "`n  [2/2] Linking department GPOs to OUs..." -ForegroundColor Yellow
foreach ($link in $ouLinks) {
    try {
        New-GPLink -Name $link.GPO -Target $link.OU -LinkEnabled Yes -ErrorAction Stop | Out-Null
        Write-Log "Linked $($link.GPO) to $($link.OU)" "SUCCESS"
    } catch {
        if ($_ -match "already") { Write-Log "Already linked: $($link.GPO)" "WARN" }
        else { Write-Log "Failed: $($link.GPO): $_" "ERROR" }
    }
}

# Verify
Write-Host "`n  Verifying links..." -ForegroundColor Yellow
Write-Host "`nDomain root links:" -ForegroundColor Cyan
Get-GPInheritance -Target $dc | Select-Object -ExpandProperty GpoLinks | Select-Object DisplayName, Enabled, Order | Format-Table -AutoSize

Write-Host "IT OU links:" -ForegroundColor Cyan
Get-GPInheritance -Target "OU=IT,$dc" | Select-Object -ExpandProperty GpoLinks | Select-Object DisplayName, Enabled, Order | Format-Table -AutoSize

Write-Host "`n======================================" -ForegroundColor Green
Write-Host "  All GPOs linked successfully" -ForegroundColor Green
Write-Host "  Run 04-Manage-GPOs.ps1 next" -ForegroundColor Cyan
Write-Host "======================================`n" -ForegroundColor Green
