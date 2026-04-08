#Requires -Module GroupPolicy
<#
.SYNOPSIS
    06-Audit-Report.ps1 - Generate full GPO audit report
.PARAMETER ReportPath
    Path to save the audit report
.EXAMPLE
    .\06-Audit-Report.ps1 -ReportPath "C:\PSLab\GPO\Reports"
.NOTES
    Author: Kyle Dias | KD Tech Services
    Lab: GPO PowerShell Lab - Module 6
#>
param(
    [string]$ReportPath = "C:\PSLab\GPO\Reports"
)

New-Item -ItemType Directory -Path $ReportPath -Force | Out-Null
$reportFile = "$ReportPath\GPOAudit_$(Get-Date -Format 'yyyyMMdd_HHmmss').txt"

$output = @()
$output += "GPO AUDIT REPORT - KDLAB.LOCAL"
$output += "================================"
$output += "Generated : $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
$output += "Engineer  : $env:USERNAME"
$output += "Domain    : kdlab.local"
$output += ""
$output += "GPO INVENTORY"
$output += "--------------------------------"

Get-GPO -All | Where-Object { $_.DisplayName -like "KDLAB*" } | Sort-Object DisplayName | ForEach-Object {
    $output += ""
    $output += "GPO      : $($_.DisplayName)"
    $output += "Status   : $($_.GpoStatus)"
    $output += "Created  : $($_.CreationTime.ToString('yyyy-MM-dd'))"
    $output += "Modified : $($_.ModificationTime.ToString('yyyy-MM-dd HH:mm'))"
    $output += "ID       : $($_.Id)"
}

$output += ""
$output += "================================"
$output += "END OF REPORT - KD Tech Services"
$output += "kdtech.space | kyledias@kdtech.space"

$output | Out-File $reportFile -Encoding UTF8
$output | ForEach-Object { Write-Host $_ -ForegroundColor Cyan }

Write-Host "`nAudit report saved: $reportFile" -ForegroundColor Green
