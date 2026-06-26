<#
.SYNOPSIS
    Enable square corners in Windows 11 (disable rounded corners)
.DESCRIPTION
    Registers and starts the ep_dwm service, which patches uDWM.dll in DWM
    processes to make CTopLevelWindow::GetEffectiveCornerStyle() always
    return DWMWCP_DONOTROUND (1). The service monitors DWM and auto-patches
    new instances.
.NOTES
    Administrator privileges required.
    Based on the ep_dwm component of ExplorerPatcher (GPL-2.0)
    Original author: Valentin Radu (valinet)
    Repository: https://github.com/valinet/ep_dwm
#>

# --- Config ---
$ServiceName = "ep_dwm"
$EventName   = "Global\ep_dwm"
$BinaryName  = "ep_dwm_svc.exe"

# ExplorerPatcher DWM service name (for conflict detection)
$EPServiceName = "ep_dwm_D17F1E1A-5919-4427-8F89-A1A8503CA3EB"

# --- Paths ---
$ScriptDir   = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = Split-Path -Parent $ScriptDir
$BinaryPath  = Join-Path $ProjectRoot $BinaryName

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

# --- Check binary ---
if (-not (Test-Path -LiteralPath $BinaryPath)) {
    Write-Host ""
    Write-Host "[ERROR] $BinaryName not found." -ForegroundColor Red
    Write-Host "Expected path: $BinaryPath"
    Write-Host "Make sure $BinaryName is in the project root directory."
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}

# --- Check ExplorerPatcher DWM service ---
$epService = Get-Service -Name $EPServiceName -ErrorAction SilentlyContinue
if ($epService -and $epService.Status -eq "Running") {
    Write-Host ""
    Write-Host "[WARNING] ExplorerPatcher DWM service is running." -ForegroundColor Yellow
    Write-Host "Two services patching the same DWM process may conflict."
    Write-Host "Disable the rounded corners option in ExplorerPatcher first."
    Write-Host ""
    Write-Host "Continue anyway? (Y/N)" -ForegroundColor Yellow
    $response = Read-Host
    if ($response -ne "Y" -and $response -ne "y") {
        Write-Host "Cancelled." -ForegroundColor Yellow
        exit 0
    }
}

# --- Check if service already exists ---
$existingService = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
if ($existingService) {
    if ($existingService.Status -eq "Running") {
        Write-Host ""
        Write-Host "Service already running, square corners are active." -ForegroundColor Green
        Read-Host "Press Enter to exit"
        exit 0
    }
    Write-Host "Service exists but not running, starting..."
    Start-Service -Name $ServiceName -ErrorAction Stop
    Write-Host ""
    Write-Host "[OK] Square corners enabled!" -ForegroundColor Green
    Read-Host "Press Enter to exit"
    exit 0
}

# --- Register service ---
Write-Host ""
Write-Host "Registering service $ServiceName ..."
$binPathArg = "`"$BinaryPath`" $ServiceName $EventName"
Write-Host "Service command: $binPathArg"
New-Service -Name $ServiceName `
    -BinaryPathName $binPathArg `
    -DisplayName "Window Square Corners Service" `
    -StartupType Automatic `
    -ErrorAction Stop | Out-Null

sc.exe description $ServiceName "Disables rounded window corners in Windows 11 by patching uDWM.dll (from ExplorerPatcher ep_dwm, GPL-2.0)" | Out-Null

# --- Start service ---
Write-Host "Starting service..."
Start-Service -Name $ServiceName -ErrorAction Stop

# --- Verify ---
Start-Sleep -Seconds 2
$service = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
if ($service -and $service.Status -eq "Running") {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  [OK] Square corners enabled!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Service name: $ServiceName"
    Write-Host "Startup type: Automatic"
    Write-Host ""
    Write-Host "The service monitors DWM processes and auto-patches new instances."
    Write-Host "To restore rounded corners, run: disable.ps1"
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "[ERROR] Service failed to start." -ForegroundColor Red
    Write-Host "Check Event Viewer -> Windows Logs -> System for details."
    Write-Host "Possible causes:"
    Write-Host "  1. Windows version incompatible (patch pattern did not match uDWM.dll)"
    Write-Host "  2. Antivirus blocked the service"
    Write-Host "  3. Binary file corrupted"
    Write-Host ""
    exit 1
}

Read-Host "Press Enter to exit"
