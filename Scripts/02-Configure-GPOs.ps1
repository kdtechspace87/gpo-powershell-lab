#Requires -Module GroupPolicy
<#
.SYNOPSIS
    02-Configure-GPOs.ps1 - Configure settings in all KDLAB GPOs
.NOTES
    Author: Kyle Dias | KD Tech Services
    Lab: GPO PowerShell Lab - Module 2
    Run after 01-Create-GPOs.ps1
#>

function Write-Log {
    param([string]$M, [string]$L = "INFO")
    $c = switch ($L) { "SUCCESS" { "Green" } "WARN" { "Yellow" } "ERROR" { "Red" } default { "Cyan" } }
    Write-Host "[$L] $M" -ForegroundColor $c
}

Write-Host "`n======================================" -ForegroundColor Cyan
Write-Host "  KD Tech - Configure GPO Settings" -ForegroundColor Cyan
Write-Host "======================================`n" -ForegroundColor Cyan

# --- PASSWORD POLICY ---
Write-Host "  [1/5] Configuring password policy..." -ForegroundColor Yellow
try {
    Set-ADDefaultDomainPasswordPolicy -Identity "kdlab.local" `
        -MinPasswordLength 12 `
        -PasswordHistoryCount 10 `
        -MaxPasswordAge (New-TimeSpan -Days 90) `
        -MinPasswordAge (New-TimeSpan -Days 1) `
        -ComplexityEnabled $true `
        -ReversibleEncryptionEnabled $false
    Write-Log "Password policy configured" "SUCCESS"
} catch { Write-Log "Password policy failed: $_" "ERROR" }

# --- ACCOUNT LOCKOUT ---
Write-Host "`n  [2/5] Configuring account lockout..." -ForegroundColor Yellow
try {
    Set-ADDefaultDomainPasswordPolicy -Identity "kdlab.local" `
        -LockoutThreshold 5 `
        -LockoutDuration (New-TimeSpan -Minutes 30) `
        -LockoutObservationWindow (New-TimeSpan -Minutes 30)
    Write-Log "Account lockout policy configured" "SUCCESS"
} catch { Write-Log "Lockout policy failed: $_" "ERROR" }

# --- USB CONTROL ---
Write-Host "`n  [3/5] Configuring USB storage control..." -ForegroundColor Yellow
$usbGuid = "{53f5630d-b6bf-11d0-94f2-00a0c91efb8b}"
$usbKey = "HKLM\SOFTWARE\Policies\Microsoft\Windows\RemovableStorageDevices\$usbGuid"
try {
    Set-GPRegistryValue -Name "KDLAB-SEC-USBControl" -Key $usbKey -ValueName "Deny_Read"  -Type DWord -Value 1
    Set-GPRegistryValue -Name "KDLAB-SEC-USBControl" -Key $usbKey -ValueName "Deny_Write" -Type DWord -Value 1
    Write-Log "USB storage policy configured" "SUCCESS"
} catch { Write-Log "USB policy failed: $_" "ERROR" }

# --- WALLPAPER ---
Write-Host "`n  [4/5] Configuring desktop wallpaper..." -ForegroundColor Yellow
try {
    Set-GPRegistryValue -Name "KDLAB-ALL-Wallpaper" -Key "HKCU\Control Panel\Desktop" -ValueName "Wallpaper"      -Type String -Value "C:\Windows\Web\Wallpaper\Windows\img0.jpg"
    Set-GPRegistryValue -Name "KDLAB-ALL-Wallpaper" -Key "HKCU\Control Panel\Desktop" -ValueName "WallpaperStyle" -Type String -Value "10"
    Write-Log "Wallpaper policy configured" "SUCCESS"
} catch { Write-Log "Wallpaper policy failed: $_" "ERROR" }

# --- DRIVE MAPS ---
Write-Host "`n  [5/5] Configuring drive mapping policies..." -ForegroundColor Yellow
$depts = @("IT","Finance","HR")
$gpoNames = @{"IT"="KDLAB-IT-DriveMap";"Finance"="KDLAB-FIN-DriveMap";"HR"="KDLAB-HR-DriveMap"}

foreach ($dept in $depts) {
    try {
        $gpoName = $gpoNames[$dept]
        $sharePath = "\\$env:COMPUTERNAME\$dept"
        Set-GPRegistryValue -Name $gpoName -Key "HKCU\Network\H" -ValueName "RemotePath"   -Type String -Value $sharePath
        Set-GPRegistryValue -Name $gpoName -Key "HKCU\Network\H" -ValueName "UserName"     -Type String -Value ""
        Set-GPRegistryValue -Name $gpoName -Key "HKCU\Network\H" -ValueName "ProviderName" -Type String -Value "Microsoft Windows Network"
        Write-Log "Drive map configured for $dept" "SUCCESS"
    } catch { Write-Log "Drive map failed for $dept: $_" "ERROR" }
}

Write-Host "`n======================================" -ForegroundColor Green
Write-Host "  All GPO settings configured" -ForegroundColor Green
Write-Host "  Run 03-Link-GPOs.ps1 next" -ForegroundColor Cyan
Write-Host "======================================`n" -ForegroundColor Green
