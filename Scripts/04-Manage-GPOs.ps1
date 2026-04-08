#Requires -Module GroupPolicy
<#
.SYNOPSIS
    04-Manage-GPOs.ps1 - Backup, disable/enable, force update, generate HTML reports
.PARAMETER BackupPath
    Path to store GPO backups
.PARAMETER ReportPath
    Path to store HTML reports
.EXAMPLE
    .\04-Manage-GPOs.ps1 -BackupPath "C:\PSLab\GPO\Backups" -ReportPath "C:\PSLab\GPO\Reports"
.NOTES
    Author: Kyle Dias | KD Tech Services
    Lab: GPO PowerShell Lab - Module 4
#>
param(
    [string]$BackupPath = "C:\PSLab\GPO\Backups",
    [string]$ReportPath = "C:\PSLab\GPO\Reports"
)

function Write-Log {
    param([string]$M, [string]$L = "INFO")
    $c = switch ($L) { "SUCCESS" { "Green" } "WARN" { "Yellow" } "ERROR" { "Red" } default { "Cyan" } }
    Write-Host "[$L] $M" -ForegroundColor $c
}

Write-Host "`n======================================" -ForegroundColor Cyan
Write-Host "  KD Tech - GPO Management" -ForegroundColor Cyan
Write-Host "======================================`n" -ForegroundColor Cyan

# --- BACKUP ---
Write-Host "  [1/4] Backing up all GPOs..." -ForegroundColor Yellow
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$backupFolder = "$BackupPath\GPOBackup_$timestamp"
New-Item -ItemType Directory -Path $backupFolder -Force | Out-Null

try {
    Backup-GPO -All -Path $backupFolder | Out-Null
    $count = (Get-ChildItem $backupFolder -Directory).Count
    Write-Log "Backed up $count GPOs to: $backupFolder" "SUCCESS"
} catch { Write-Log "Backup failed: $_" "ERROR" }

# --- DISABLE / RE-ENABLE ---
Write-Host "`n  [2/4] Testing disable/enable of Wallpaper GPO link..." -ForegroundColor Yellow
try {
    Set-GPLink -Name "KDLAB-ALL-Wallpaper" -Target "DC=kdlab,DC=local" -LinkEnabled No
    Write-Log "Wallpaper GPO link disabled" "WARN"

    $status = Get-GPInheritance -Target "DC=kdlab,DC=local" |
              Select-Object -ExpandProperty GpoLinks |
              Where-Object { $_.DisplayName -eq "KDLAB-ALL-Wallpaper" } |
              Select-Object -ExpandProperty Enabled
    Write-Log "Link enabled status: $status" "INFO"

    Set-GPLink -Name "KDLAB-ALL-Wallpaper" -Target "DC=kdlab,DC=local" -LinkEnabled Yes
    Write-Log "Wallpaper GPO link re-enabled" "SUCCESS"
} catch { Write-Log "Disable/enable test failed: $_" "ERROR" }

# --- FORCE GP UPDATE ---
Write-Host "`n  [3/4] Forcing Group Policy update..." -ForegroundColor Yellow
try {
    Invoke-GPUpdate -Force
    Write-Log "Group Policy update forced" "SUCCESS"
} catch { Write-Log "GP update failed: $_" "ERROR" }

# --- HTML REPORTS ---
Write-Host "`n  [4/4] Generating HTML reports..." -ForegroundColor Yellow
New-Item -ItemType Directory -Path $ReportPath -Force | Out-Null

Get-GPO -All | Where-Object { $_.DisplayName -like "KDLAB*" } | ForEach-Object {
    try {
        $safeName = $_.DisplayName -replace '[^a-zA-Z0-9-]', '_'
        $outFile = "$ReportPath\$safeName.html"
        Get-GPOReport -Name $_.DisplayName -ReportType HTML -Path $outFile
        Write-Log "Report: $outFile" "SUCCESS"
    } catch { Write-Log "Report failed for $($_.DisplayName): $_" "ERROR" }
}

try {
    Get-GPOReport -All -ReportType HTML -Path "$ReportPath\FullDomainGPOReport.html"
    Write-Log "Full domain report saved: $ReportPath\FullDomainGPOReport.html" "SUCCESS"
} catch { Write-Log "Full domain report failed: $_" "ERROR" }

Write-Host "`n======================================" -ForegroundColor Green
Write-Host "  GPO management tasks complete" -ForegroundColor Green
Write-Host "  Backups: $backupFolder" -ForegroundColor Cyan
Write-Host "  Reports: $ReportPath" -ForegroundColor Cyan
Write-Host "  Run 05-Advanced-GPOs.ps1 next" -ForegroundColor Cyan
Write-Host "======================================`n" -ForegroundColor Green
