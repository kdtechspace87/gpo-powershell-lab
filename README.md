# GPO PowerShell Lab

**KD Tech Services | Kyle Dias | April 2026**

Group Policy Object management via PowerShell — creating, configuring, linking, backing up, securing, and restoring GPOs against a live Windows Server 2022 Active Directory domain.

[![Domain](https://img.shields.io/badge/Domain-kdlab.local-blue)]()
[![Server](https://img.shields.io/badge/Windows%20Server-2022-blue)]()
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1-blue)]()
[![GPMC](https://img.shields.io/badge/GPMC-Installed-brightgreen)]()
[![Status](https://img.shields.io/badge/Status-Live-brightgreen)]()

---

## What This Lab Covers

| Module | What Was Built |
|---|---|
| 1 — Create GPOs | 8 GPOs created with naming convention — security, department, and all-user policies |
| 2 — Configure Settings | Password policy, account lockout, USB storage control, wallpaper, drive mapping |
| 3 — Link GPOs | Domain root and OU-level linking with inheritance verification |
| 4 — Manage GPOs | Timestamped backups, disable/enable links, force GP update, HTML reports |
| 5 — Advanced | Security filtering, WMI filtering, GPO restore from backup |
| 6 — Audit | Full domain GPO audit report |

---

## Lab Environment

- **Domain:** kdlab.local
- **DC:** Windows Server 2022 (Proxmox VM)
- **OUs:** IT, Finance, HR, Disabled, Groups
- **Users & Groups:** Built in [Part 1 — PowerShell Sysadmin Lab](https://github.com/kdtechspace87/powershell-sysadmin-lab)
- **Lab Folder:** C:\PSLab\GPO\

---

## GPO Structure Built

| GPO Name | Linked To | Purpose |
|---|---|---|
| KDLAB-SEC-PasswordPolicy | Domain root | Min 12 chars, complexity, 90-day expiry |
| KDLAB-SEC-AccountLockout | Domain root | 5 attempts, 30min lockout |
| KDLAB-SEC-USBControl | Domain root | Block removable storage (exempt IT-Staff) |
| KDLAB-ALL-Wallpaper | Domain root | Corporate desktop wallpaper |
| KDLAB-ALL-AuditPolicy | Domain root | Logon and object access auditing |
| KDLAB-IT-DriveMap | OU=IT | Map H: to IT share |
| KDLAB-FIN-DriveMap | OU=Finance | Map H: to Finance share |
| KDLAB-HR-DriveMap | OU=HR | Map H: to HR share |

---

## Prerequisites

- Windows Server 2022 with Active Directory and GPMC installed
- PowerShell 5.1 or later
- GPMC feature: `Install-WindowsFeature -Name GPMC -IncludeManagementTools`
- Run all scripts as **Domain Administrator**
- Recommended: Complete [Part 1](https://github.com/kdtechspace87/powershell-sysadmin-lab) first for users and OUs

---

## Quick Start

```powershell
# 1. Create GPO lab folders
New-Item -ItemType Directory -Path "C:\PSLab\GPO\Backups","C:\PSLab\GPO\Reports" -Force

# 2. Install GPMC module
Install-WindowsFeature -Name GPMC -IncludeManagementTools
Import-Module GroupPolicy

# 3. Run scripts in order
.\Scripts\01-Create-GPOs.ps1
.\Scripts\02-Configure-GPOs.ps1
.\Scripts\03-Link-GPOs.ps1
.\Scripts\04-Manage-GPOs.ps1
.\Scripts\05-Advanced-GPOs.ps1
.\Scripts\06-Audit-Report.ps1
```

---

## Script Usage

### 01-Create-GPOs.ps1
Creates all 8 KDLAB GPOs with naming convention and descriptions.
```powershell
.\Scripts\01-Create-GPOs.ps1 -Domain "kdlab.local"
```

### 02-Configure-GPOs.ps1
Applies settings to each GPO — password policy, lockout, USB control, wallpaper, drive mapping.
```powershell
.\Scripts\02-Configure-GPOs.ps1
```

### 03-Link-GPOs.ps1
Links GPOs to the correct OUs and domain root.
```powershell
.\Scripts\03-Link-GPOs.ps1 -Domain "kdlab.local"
```

### 04-Manage-GPOs.ps1
Backs up all GPOs, demonstrates disable/enable, forces GP update, generates HTML reports.
```powershell
.\Scripts\04-Manage-GPOs.ps1 -BackupPath "C:\PSLab\GPO\Backups" -ReportPath "C:\PSLab\GPO\Reports"
```

### 05-Advanced-GPOs.ps1
Security filtering (IT-Staff USB exemption), WMI filter creation, GPO restore from backup.
```powershell
.\Scripts\05-Advanced-GPOs.ps1 -BackupPath "C:\PSLab\GPO\Backups"
```

### 06-Audit-Report.ps1
Generates a full text audit report of all KDLAB GPOs with status and links.
```powershell
.\Scripts\06-Audit-Report.ps1 -ReportPath "C:\PSLab\GPO\Reports"
```

---

## Key Concepts Demonstrated

**Security Filtering**
The USB storage GPO applies to Domain Users but is exempted for IT-Staff — who receive GpoRead permission only (policy does not apply to them).

**WMI Filtering**
A WMI filter targets Windows 10 and 11 machines only using a Win32_OperatingSystem query — allowing OS-specific policy targeting.

**GPO Backup & Restore**
All GPOs are backed up with timestamps before any changes. Restore-GPO rolls back a GPO to its previous state — validated as part of disaster recovery testing.

---

## Skills Demonstrated

- Group Policy Object design and naming conventions
- PowerShell GPMC module (`New-GPO`, `Set-GPLink`, `Set-GPRegistryValue`, `Get-GPInheritance`)
- GPO registry value configuration for security and user settings
- OU-level and domain-level GPO linking
- Security filtering with GpoApply and GpoRead permissions
- WMI filter creation via GPMC COM object
- GPO backup, restore, and audit reporting
- Group Policy DR validation

---

## Part of KD Tech Services Lab Series

- **Part 1:** [PowerShell Sysadmin Automation Lab](https://github.com/kdtechspace87/powershell-sysadmin-lab)
- **This repo:** GPO PowerShell Lab

---

*Kyle Dias | [kdtech.space](https://kdtech.space) | kyledias@kdtech.space*
