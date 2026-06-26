<#
.SYNOPSIS
    Check current window corner status
.DESCRIPTION
    Checks the standalonep_dwm service and ExplorerPatcher DWM service status
    to determine whether windows currently have square or rounded corners.
.NOTES
    No administrator privileges required.
#>

# --- Config ---
$ServiceName   = "ep_dwm"
$EPServiceName = "ep_dwm_D17F1E1A-5919-4427-8F89-A1A8503CA3EB"

Write-Host ""
Write-Host "=== Window Corner Status ===" -ForegroundColor Cyan
Write-Host ""

# --- Check standalone service ---
$standaloneService = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
if ($standaloneService) {
    $statusColor = if ($standaloneService.Status -eq "Running") { "Green" } else { "Yellow" }
    Write-Host "Standalone ep_dwm service:" -NoNewline
    Write-Host " $ServiceName" -ForegroundColor White
    Write-Host "  Status: " -NoNewline
    Write-Host "$($standaloneService.Status)" -ForegroundColor $statusColor
    Write-Host "  Start type: $($standaloneService.StartType)"
} else {
    Write-Host "Standalone ep_dwm service: not installed" -ForegroundColor Gray
}

Write-Host ""

# --- Check ExplorerPatcher service ---
$epService = Get-Service -Name $EPServiceName -ErrorAction SilentlyContinue
if ($epService) {
    $statusColor = if ($epService.Status -eq "Running") { "Green" } else { "Yellow" }
    Write-Host "ExplorerPatcher DWM service:" -NoNewline
    Write-Host " $EPServiceName" -ForegroundColor White
    Write-Host "  Status: " -NoNewline
    Write-Host "$($epService.Status)" -ForegroundColor $statusColor
    Write-Host "  Start type: $($epService.StartType)"
} else {
    Write-Host "ExplorerPatcher DWM service: not installed" -ForegroundColor Gray
}

Write-Host ""
Write-Host "----------------------------------------"
Write-Host ""

# --- Determine current state ---
$standaloneRunning = $standaloneService -and $standaloneService.Status -eq "Running"
$epRunning         = $epService -and $epService.Status -eq "Running"

if ($standaloneRunning -or $epRunning) {
    Write-Host "Current window state: " -NoNewline
    Write-Host "SQUARE (rounded corners disabled)" -ForegroundColor Green
    Write-Host ""
    if ($standaloneRunning -and $epRunning) {
        Write-Host "[NOTE] Both services are running. Consider keeping only one to avoid conflicts." -ForegroundColor Yellow
    } elseif ($standaloneRunning) {
        Write-Host "Provided by the standalone ep_dwm service."
    } elseif ($epRunning) {
        Write-Host "Provided by the ExplorerPatcher DWM service."
    }
} else {
    Write-Host "Current window state: " -NoNewline
    Write-Host "ROUNDED (Windows 11 default)" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "To enable square corners, run: enable.ps1"
}

Write-Host ""
Read-Host "Press Enter to exit"
