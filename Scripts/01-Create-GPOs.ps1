#Requires -Module GroupPolicy
<#
.SYNOPSIS
    01-Create-GPOs.ps1 - Create all KDLAB GPOs
.PARAMETER Domain
    FQDN of the domain (e.g. kdlab.local)
.EXAMPLE
    .\01-Create-GPOs.ps1 -Domain "kdlab.local"
.NOTES
    Author: Kyle Dias | KD Tech Services
    Lab: GPO PowerShell Lab - Module 1
#>
param(
    [Parameter(Mandatory)][string]$Domain
)

function Write-Log {
    param([string]$M, [string]$L = "INFO")
    $c = switch ($L) { "SUCCESS" { "Green" } "WARN" { "Yellow" } "ERROR" { "Red" } default { "Cyan" } }
    Write-Host "[$L] $M" -ForegroundColor $c
}

Write-Host "`n======================================" -ForegroundColor Cyan
Write-Host "  KD Tech - Create GPOs" -ForegroundColor Cyan
Write-Host "  Domain: $Domain" -ForegroundColor Cyan
Write-Host "======================================`n" -ForegroundColor Cyan

$gpos = @(
    @{ Name="KDLAB-SEC-PasswordPolicy";  Comment="Domain password and lockout policy" },
    @{ Name="KDLAB-SEC-AccountLockout";  Comment="Account lockout threshold and duration" },
    @{ Name="KDLAB-SEC-USBControl";      Comment="Disable USB storage for all users" },
    @{ Name="KDLAB-IT-DriveMap";         Comment="Map H: drive for IT department users" },
    @{ Name="KDLAB-FIN-DriveMap";        Comment="Map H: drive for Finance department users" },
    @{ Name="KDLAB-HR-DriveMap";         Comment="Map H: drive for HR department users" },
    @{ Name="KDLAB-ALL-Wallpaper";       Comment="Set corporate desktop wallpaper" },
    @{ Name="KDLAB-ALL-AuditPolicy";     Comment="Enable logon and object access auditing" }
)

$created = 0
$skipped = 0

foreach ($g in $gpos) {
    try {
        $existing = Get-GPO -Name $g.Name -Domain $Domain -ErrorAction SilentlyContinue
        if ($existing) {
            Write-Log "Already exists: $($g.Name)" "WARN"
            $skipped++
        } else {
            New-GPO -Name $g.Name -Domain $Domain -Comment $g.Comment -ErrorAction Stop | Out-Null
            Write-Log "Created: $($g.Name)" "SUCCESS"
            $created++
        }
    } catch {
        Write-Log "Failed $($g.Name): $_" "ERROR"
    }
}

Write-Host "`n======================================" -ForegroundColor Cyan
Write-Host "  Created : $created" -ForegroundColor Green
Write-Host "  Skipped : $skipped" -ForegroundColor Yellow
Write-Host "======================================`n" -ForegroundColor Cyan

Write-Host "All GPOs in domain:" -ForegroundColor Cyan
Get-GPO -All -Domain $Domain | Select-Object DisplayName, GpoStatus | Sort-Object DisplayName | Format-Table -AutoSize
