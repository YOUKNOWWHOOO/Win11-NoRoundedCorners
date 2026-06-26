<#
.SYNOPSIS
    Restore rounded corners in Windows 11 (roll back square corners)
.DESCRIPTION
    Stops the ep_dwm service. The service automatically restores original
    bytes in all DWM processes, restoring rounded corners immediately.
    Then deletes the service.
.NOTES
    Administrator privileges required.
    Based on the ep_dwm component of ExplorerPatcher (GPL-2.0)
    Original author: Valentin Radu (valinet)
#>

# --- Config ---
$ServiceName = "ep_dwm"

# --- Admin check ---
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal(
    [Security.Principal.WindowsIdentity]::GetCurrent()
)
$isAdmin = $currentPrincipal.IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)
if (-not $isAdmin) {
    Write-Host ""
    Write-Host "[ERROR] Administrator privileges required." -ForegroundColor Red
    Write-Host "Run this script as Administrator."
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}

# --- Check if service exists ---
$service = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
if (-not $service) {
    Write-Host ""
    Write-Host "Service $ServiceName not found. Rounded corners may already be active." -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 0
}

# --- Stop service ---
if ($service.Status -eq "Running") {
    Write-Host ""
    Write-Host "Stopping service (original bytes will be restored automatically) ..."
    Stop-Service -Name $ServiceName -Force -ErrorAction Stop

    # Wait for service to fully stop (max 15 seconds)
    $timeout  = 15
    $elapsed  = 0
    while ($elapsed -lt $timeout) {
        Start-Sleep -Seconds 1
        $elapsed++
        $service = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
        if ($service -and $service.Status -eq "Stopped") {
            break
        }
    }

    if ($service -and $service.Status -ne "Stopped") {
        Write-Host ""
        Write-Host "[WARNING] Stop timed out, forcing..." -ForegroundColor Yellow
        sc.exe stop $ServiceName | Out-Null
        Start-Sleep -Seconds 3
    }
}

# --- Delete service ---
Write-Host "Deleting service..."
sc.exe delete $ServiceName | Out-Null

# --- Verify ---
Start-Sleep -Seconds 1
$service = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
if (-not $service) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  [OK] Rounded corners restored!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Service stopped and deleted."
    Write-Host "DWM patch has been reverted to original bytes."
    Write-Host "Rounded corners should now be restored."
    Write-Host "If not immediate, wait a few seconds or log out and back in."
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "[ERROR] Failed to delete service." -ForegroundColor Red
    Write-Host "Manual command: sc.exe delete $ServiceName"
    Write-Host ""
    exit 1
}

Read-Host "Press Enter to exit"
