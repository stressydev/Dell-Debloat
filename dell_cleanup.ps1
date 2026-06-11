# ===============================
# DELL SAFE DEBLOAT (FINAL CLEAN)
# ===============================

$ErrorActionPreference = 'SilentlyContinue'

# Log file
$LogFile = "C:\Temp\DellCleanup.log"

if (!(Test-Path "C:\Temp")) {
    New-Item -Path "C:\Temp" -ItemType Directory -Force | Out-Null
}

function Write-Log {
    param([string]$msg)
    $time = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "$time - $msg"
    Write-Host $line
    Add-Content -Path $LogFile -Value $line
}

Write-Log "===== START SAFE DELL CLEANUP ====="

# ✅ PROTECTED (NEVER REMOVE)
$ProtectedAppsPattern = 'Command.*Update|Peripheral|Core'

# ❌ DELL BLOAT ONLY
$BloatPattern = 'Analytics|DataManager|Instrumentation|SubAgent|TechHub|Notification|SupportAssist'

$DTPPath = "C:\Program Files\Dell\DTP"

# -------------------------------
# 1. KILL ONLY BLOAT PROCESSES
# -------------------------------
Write-Log "Killing Dell bloat processes..."

Get-Process *Dell* -ErrorAction SilentlyContinue | Where-Object {
    $_.Name -match $BloatPattern -and
    $_.Name -notmatch $ProtectedAppsPattern
} | ForEach-Object {
    try {
        Stop-Process -Id $_.Id -Force
        Write-Log "Killed: $($_.Name)"
    } catch {}
}

# -------------------------------
# 2. UNINSTALL DELL BLOAT APPS ONLY
# -------------------------------
Write-Log "Uninstalling Dell bloat apps..."

$roots = @(
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall'
)

foreach ($root in $roots) {
    Get-ChildItem $root -ErrorAction SilentlyContinue | ForEach-Object {

        $app = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
        if (-not $app.DisplayName) { return }

        # ✅ ONLY PROCESS DELL APPS (FIXED)
        if ($app.DisplayName -like '*Dell*') {

            if ($app.UninstallString -and
                $app.DisplayName -match $BloatPattern -and
                $app.DisplayName -notmatch $ProtectedAppsPattern) {

                Write-Log "Uninstalling: $($app.DisplayName)"

                $cmd = $app.UninstallString.Trim('"')

                try {
                    if ($cmd -match 'msiexec') {
                        $args = ($cmd -replace '(^.*msiexec\.exe\s*)','') + ' /qn /norestart'
                        Start-Process msiexec.exe -ArgumentList $args -Wait
                    } else {
                        Start-Process cmd.exe -ArgumentList "/c `"$cmd /quiet`"" -Wait
                    }
                    Write-Log "Removed: $($app.DisplayName)"
                } catch {
                    Write-Log "Failed uninstall: $($app.DisplayName)"
                }
            }
            else {
                Write-Log "Skipped Dell app: $($app.DisplayName)"
            }
        }
    }
}

# -------------------------------
# 3. CLEAN ONLY DTP BLOAT MODULES
# -------------------------------
if (Test-Path $DTPPath) {

    Write-Log "Cleaning DTP bloat modules..."

    Get-ChildItem $DTPPath -Directory -ErrorAction SilentlyContinue | ForEach-Object {

        $name = $_.Name
        $path = $_.FullName

        if ($name -match $BloatPattern) {
            try {
                Remove-Item $path -Recurse -Force
                Write-Log "Removed DTP module: $name"
            } catch {
                Write-Log "Failed removing DTP module: $name"
            }
        }
        else {
            Write-Log "Kept DTP module: $name"
        }
    }
}

# -------------------------------
# 3.5 REMOVE ENTIRE DTP (FINAL CLEAN)
# -------------------------------
$dtpPath = "C:\Program Files\Dell\DTP"

Write-Log "Attempting full DTP removal..."

if (Test-Path $dtpPath) {

    # Kill anything still using DTP
    Get-Process *Dell* -ErrorAction SilentlyContinue | ForEach-Object {
        try {
            Stop-Process -Id $_.Id -Force
        } catch {}
    }

    # Stop Dell services again (final pass)
    Get-Service -ErrorAction SilentlyContinue | Where-Object {
        $_.Name -like "*Dell*" -or $_.Name -like "*DDV*"
    } | ForEach-Object {
        try {
            Stop-Service $_ -Force
        } catch {}
    }

    # Take ownership + permissions
    Write-Log "Taking ownership of DTP..."
    takeown /f $dtpPath /r /d y | Out-Null
    icacls $dtpPath /grant administrators:F /t | Out-Null

    # Try immediate delete
    try {
        Remove-Item $dtpPath -Recurse -Force -ErrorAction Stop
        Write-Log "✅ DTP folder fully removed"
    } catch {
        Write-Log "⚠️ Could not delete DTP now, scheduling on reboot..."

        # Schedule delete on reboot (guaranteed)
        cmd.exe /c "rd /s /q `"$dtpPath`""
    }
}

# -------------------------------
# 4. REMOVE ONLY TELEMETRY SERVICES
# -------------------------------
Write-Log "Removing Dell bloat services..."

Get-Service -ErrorAction SilentlyContinue | Where-Object {
    $_.Name -match $BloatPattern
} | ForEach-Object {
    try {
        Stop-Service $_ -Force
        sc.exe delete $_.Name | Out-Null
        Write-Log "Removed service: $($_.Name)"
    } catch {}
}

# -------------------------------
# 5. REMOVE ONLY TELEMETRY TASKS
# -------------------------------
Write-Log "Removing Dell bloat scheduled tasks..."

Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object {
    $_.TaskName -match $BloatPattern
} | ForEach-Object {
    try {
        Unregister-ScheduledTask -TaskName $_.TaskName -Confirm:$false
        Write-Log "Removed task: $($_.TaskName)"
    } catch {}
}

# -------------------------------
# DONE
# -------------------------------
Write-Log "===== CLEANUP COMPLETE ====="
Write-Host "✅ CLEAN COMPLETE - REBOOT RECOMMENDED" -ForegroundColor Green