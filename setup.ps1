# CONVOX — one-command setup for Windows PowerShell.
# Run from the repository root:
#   .\setup.ps1
#
# Installs backend dependencies, runs the backend test suite, installs frontend
# dependencies from package-lock.json, and verifies the production build.
# Provider credentials are intentionally left for you to configure in backend/.env.

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = $PSScriptRoot
$BackendDir = Join-Path $RepoRoot "backend"
$FrontendDir = Join-Path $RepoRoot "frontend"
$VenvDir = Join-Path $BackendDir ".venv"
$BackendPython = Join-Path $VenvDir "Scripts\python.exe"

function Invoke-NativeCommand {
    param(
        [Parameter(Mandatory = $true)][string]$CommandPath,
        [Parameter(Mandatory = $true)][string[]]$Arguments
    )

    & $CommandPath @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw ("Command failed with exit code " + $LASTEXITCODE + ": " + $CommandPath + " " + ($Arguments -join " "))
    }
}

Write-Host "==> CONVOX setup start" -ForegroundColor Cyan

# Check the required runtimes before changing the environment.
$PythonLauncher = Get-Command "py" -ErrorAction SilentlyContinue
$PythonCommand = Get-Command "python" -ErrorAction SilentlyContinue
if (-not $PythonLauncher -and -not $PythonCommand) {
    throw "Python 3 was not found. Install Python 3 and make sure 'py' or 'python' is on PATH."
}

$NpmCommand = Get-Command "npm" -ErrorAction SilentlyContinue
if (-not $NpmCommand) {
    throw "npm was not found. Install Node.js (which includes npm) and reopen PowerShell."
}

# Backend virtual environment and dependencies.
Write-Host "==> Backend: creating virtual environment and installing dependencies" -ForegroundColor Cyan
if (-not (Test-Path $VenvDir)) {
    if ($PythonLauncher) {
        Invoke-NativeCommand -CommandPath $PythonLauncher.Source -Arguments @("-3", "-m", "venv", $VenvDir)
    }
    else {
        Invoke-NativeCommand -CommandPath $PythonCommand.Source -Arguments @("-m", "venv", $VenvDir)
    }
}

if (-not (Test-Path $BackendPython)) {
    throw "The backend virtual environment was not created correctly: $BackendPython"
}

Push-Location $BackendDir
try {
    Invoke-NativeCommand -CommandPath $BackendPython -Arguments @("-m", "pip", "install", "--upgrade", "pip")
    Invoke-NativeCommand -CommandPath $BackendPython -Arguments @("-m", "pip", "install", "-r", "requirements.txt")

    Write-Host "==> Backend: running tests" -ForegroundColor Cyan
    Invoke-NativeCommand -CommandPath $BackendPython -Arguments @("-m", "pytest", "-q")
}
finally {
    Pop-Location
}

# Frontend dependencies and production build.
Write-Host "==> Frontend: installing locked dependencies" -ForegroundColor Cyan
Push-Location $FrontendDir
try {
    Invoke-NativeCommand -CommandPath $NpmCommand.Source -Arguments @("ci")
    Write-Host "==> Frontend: building production bundle" -ForegroundColor Cyan
    Invoke-NativeCommand -CommandPath $NpmCommand.Source -Arguments @("run", "build")
}
finally {
    Pop-Location
}

if (-not (Test-Path (Join-Path $BackendDir ".env"))) {
    Write-Host ""
    Write-Host "Next: copy backend/.env.example to backend/.env and add the provider credentials you use." -ForegroundColor Yellow
}

Write-Host "==> Setup complete." -ForegroundColor Green
Write-Host "Start the API: cd backend; .\.venv\Scripts\python.exe -m uvicorn app.main:app --reload --port 8000"
Write-Host "Start the frontend: cd frontend; npm run dev"
