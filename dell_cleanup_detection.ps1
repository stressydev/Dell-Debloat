# ===============================
# DELL FULL CLEAN DETECTION SCRIPT
# ===============================

$dtpPath = "C:\Program Files\Dell\DTP"

# ✅ Allowed (DO NOT FLAG)
$AllowedAppsPattern = 'Command.*Update|Peripheral|Core'
$BloatPattern = 'Analytics|DataManager|Instrumentation|SubAgent|TechHub|Notification|SupportAssist'

$issuesFound = $false

# -------------------------------
# 1. CHECK DTP FOLDER
# -------------------------------
if (Test-Path $dtpPath) {

    $dtpContent = Get-ChildItem $dtpPath -Recurse -ErrorAction SilentlyContinue

    if ($dtpContent.Count -gt 0) {
        Write-Output "DTP folder still exists with content ❌"
        $issuesFound = $true
    }
}

# -------------------------------
# 2. CHECK DTP BLOAT SUBFOLDERS
# -------------------------------
if (Test-Path $dtpPath) {

    $bloatFolders = Get-ChildItem $dtpPath -Directory -ErrorAction SilentlyContinue | Where-Object {
        $_.Name -match $BloatPattern
    }

    if ($bloatFolders.Count -gt 0) {
        Write-Output "DTP bloat modules still exist ❌"
        $bloatFolders | ForEach-Object { Write-Output $_.Name }
        $issuesFound = $true
    }
}

# -------------------------------
# 3. CHECK SERVICES
# -------------------------------
$badServices = Get-Service -ErrorAction SilentlyContinue | Where-Object {
    $_.Name -match $BloatPattern
}

if ($badServices.Count -gt 0) {
    Write-Output "Dell bloat services detected ❌"
    $badServices | ForEach-Object { Write-Output $_.Name }
    $issuesFound = $true
}

# -------------------------------
# 4. CHECK INSTALLED APPS
# -------------------------------
$roots = @(
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall'
)

$badApps = @()

foreach ($root in $roots) {
    Get-ChildItem $root -ErrorAction SilentlyContinue | ForEach-Object {

        $app = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue

        if ($app.DisplayName -like '*Dell*' -and
            $app.UninstallString -and
            $app.DisplayName -match $BloatPattern -and
            $app.DisplayName -notmatch $AllowedAppsPattern) {

            $badApps += $app.DisplayName
        }
    }
}

if ($badApps.Count -gt 0) {
    Write-Output "Dell bloat apps still installed ❌"
    $badApps | ForEach-Object { Write-Output $_ }
    $issuesFound = $true
}

# -------------------------------
# FINAL RESULT
# -------------------------------
if ($issuesFound) {
    Write-Output "DELL BLOAT DETECTED ❌"
    exit 1
}
else {
    Write-Output "SYSTEM CLEAN ✅"
    exit 0
}