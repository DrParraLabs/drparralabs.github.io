# One-command installer for OrthoCraft (Windows PowerShell).
# Usage:
#   irm https://raw.githubusercontent.com/DrParraLabs/OrthoCraft/main/scripts/install.ps1 | iex

$ErrorActionPreference = "Stop"

$RepoUrl = "https://github.com/DrParraLabs/OrthoCraft.git"
$InstallDir = if ($env:ORTHOCRAFT_DIR) { $env:ORTHOCRAFT_DIR } else { Join-Path $HOME "OrthoCraft" }

Write-Host "==> Installing OrthoCraft (Windows)"

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        Write-Host "==> Installing Git via winget..."
        winget install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
    } else {
        throw "Git is required. Please install Git from https://git-scm.com and re-run."
    }
}

if (-not (Get-Command cargo -ErrorAction SilentlyContinue)) {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        Write-Host "==> Installing Rust via winget..."
        winget install --id Rustlang.Rustup -e --source winget --accept-package-agreements --accept-source-agreements
        $env:Path = "$env:USERPROFILE\.cargo\bin;" + $env:Path
    } else {
        throw "Rust (cargo/rustup) is required. Please install it from https://rustup.rs and re-run."
    }
}

if (Test-Path (Join-Path $InstallDir ".git")) {
    Write-Host "==> Updating existing clone at $InstallDir..."
    git -C $InstallDir pull --ff-only
} else {
    Write-Host "==> Cloning OrthoCraft into $InstallDir..."
    git clone $RepoUrl $InstallDir
}

Write-Host "==> Building OrthoCraft (release)... this takes ~2-3 minutes on first install."
Push-Location $InstallDir
cargo build --release --bin OrthoCraft
& (Join-Path $InstallDir "scripts\install_windows_app.ps1")
Pop-Location

Write-Host ""
Write-Host "OrthoCraft is installed!"
Write-Host "Future updates can be installed in 1 click inside the app via the 'Actualizar' button."
