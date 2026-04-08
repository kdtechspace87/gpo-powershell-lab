#Requires -Module GroupPolicy
<#
.SYNOPSIS
    05-Advanced-GPOs.ps1 - Security filtering, WMI filtering, GPO restore
.PARAMETER BackupPath
    Path where GPO backups are stored
.EXAMPLE
    .\05-Advanced-GPOs.ps1 -BackupPath "C:\PSLab\GPO\Backups"
.NOTES
    Author: Kyle Dias | KD Tech Services
    Lab: GPO PowerShell Lab - Module 5
#>
param(
    [string]$BackupPath = "C:\PSLab\GPO\Backups"
)

function Write-Log {
    param([string]$M, [string]$L = "INFO")
    $c = switch ($L) { "SUCCESS" { "Green" } "WARN" { "Yellow" } "ERROR" { "Red" } default { "Cyan" } }
    Write-Host "[$L] $M" -ForegroundColor $c
}

Write-Host "`n======================================" -ForegroundColor Cyan
Write-Host "  KD Tech - Advanced GPO Management" -ForegroundColor Cyan
Write-Host "======================================`n" -ForegroundColor Cyan

# --- SECURITY FILTERING ---
Write-Host "  [1/3] Configuring security filtering on USB GPO..." -ForegroundColor Yellow
Write-Host "  Goal: USB policy applies to Domain Users but NOT IT-Staff" -ForegroundColor Gray

try {
    # Remove Authenticated Users (default)
    Set-GPPermission -Name "KDLAB-SEC-USBControl" -TargetName "Authenticated Users" -TargetType Group -PermissionLevel None -ErrorAction Stop
    Write-Log "Removed Authenticated Users from USB GPO" "SUCCESS"

    # Add Domain Users with Apply permission
    Set-GPPermission -Name "KDLAB-SEC-USBControl" -TargetName "Domain Users" -TargetType Group -PermissionLevel GpoApply -ErrorAction Stop
    Write-Log "Added Domain Users with GpoApply" "SUCCESS"

    # IT-Staff gets Read only (GPO does NOT apply to them)
    Set-GPPermission -Name "KDLAB-SEC-USBControl" -TargetName "IT-Staff" -TargetType Group -PermissionLevel GpoRead -ErrorAction Stop
    Write-Log "Added IT-Staff with GpoRead only (exempt from USB policy)" "SUCCESS"

    Write-Host "`n  Security filter result:" -ForegroundColor Cyan
    Get-GPPermission -Name "KDLAB-SEC-USBControl" -All | Select-Object Trustee, Permission | Format-Table -AutoSize

} catch { Write-Log "Security filtering failed: $_" "ERROR" }

# --- WMI FILTER ---
Write-Host "  [2/3] Creating WMI filter for Windows 10/11..." -ForegroundColor Yellow

try {
    $wmiQuery = "SELECT * FROM Win32_OperatingSystem WHERE Caption LIKE '%Windows 10%' OR Caption LIKE '%Windows 11%'"
    $gpm = New-Object -ComObject GPMgmt.GPM
    $constants = $gpm.GetConstants()
    $gpmDomain = $gpm.GetDomain("kdlab.local", "", $constants.UseAnyDC)

    $filter = $gpmDomain.CreateWMIFilter()
    $filter.Name = "Windows 10 and 11 Only"
    $filter.Description = "Targets Windows 10 and 11 computers only"
    $filter.Add("root\CIMv2", $wmiQuery)
    $filter.Save()
    Write-Log "WMI Filter created: Windows 10 and 11 Only" "SUCCESS"
} catch { Write-Log "WMI filter failed: $_" "ERROR" }

# --- GPO RESTORE ---
Write-Host "`n  [3/3] Restoring KDLAB-SEC-USBControl from latest backup..." -ForegroundColor Yellow

try {
    $latestBackup = Get-ChildItem $BackupPath | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($latestBackup) {
        Write-Log "Restoring from: $($latestBackup.FullName)" "INFO"
        Restore-GPO -Name "KDLAB-SEC-USBControl" -Path $latestBackup.FullName -ErrorAction Stop
        Write-Log "GPO restored successfully" "SUCCESS"

        Get-GPO -Name "KDLAB-SEC-USBControl" | Select-Object DisplayName, GpoStatus, ModificationTime | Format-Table -AutoSize
    } else {
        Write-Log "No backup found in $BackupPath - run 04-Manage-GPOs.ps1 first" "WARN"
    }
} catch { Write-Log "Restore failed: $_" "ERROR" }

Write-Host "`n======================================" -ForegroundColor Green
Write-Host "  Advanced GPO tasks complete" -ForegroundColor Green
Write-Host "  Run 06-Audit-Report.ps1 next" -ForegroundColor Cyan
Write-Host "======================================`n" -ForegroundColor Green
