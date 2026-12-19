<#
.SYNOPSIS
  Build flow-mcp and register it in Antigravity's mcp_config.json on Windows.
.DESCRIPTION
  Checks Node.js >= 22, runs npm install & npm run build, and merges the `flow`
  MCP server entry into %USERPROFILE%\.gemini\config\mcp_config.json without
  overwriting other configured MCP servers.
#>
[CmdletBinding()]
param(
  [switch]$SkipInstall,
  [switch]$SkipBuild,
  [string]$ConfigPath = (Join-Path $env:USERPROFILE ".gemini\config\mcp_config.json"),
  [string]$ServerName = "flow"
)

$ErrorActionPreference = "Stop"

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
Write-Host "=== Google Flow MCP - Antigravity Setup ===" -ForegroundColor Cyan
Write-Host "Repository: $repoRoot"

# 1. Check Node.js >= 22
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
  throw "Node.js not found on PATH. Please install Node.js 22 or newer first."
}
$nodeVersionRaw = (node --version).Trim()
if ($nodeVersionRaw -match '^v(\d+)\.') {
  $major = [int]$Matches[1]
  if ($major -lt 22) {
    throw "Node.js 22+ is required, but found $nodeVersionRaw."
  }
  Write-Host "[OK] Node.js $nodeVersionRaw" -ForegroundColor Green
} else {
  Write-Warning "Could not parse Node.js version ($nodeVersionRaw); continuing..."
}

# 2. Warn if inside OneDrive synced path
if ($repoRoot -match '(?i)OneDrive') {
  Write-Warning "Detected a OneDrive path ($repoRoot). OneDrive online-only files can break MCP startup; consider moving this folder to a non-synced directory."
}

# 3. Install & build
$npmCmd = if (Get-Command npm.cmd -ErrorAction SilentlyContinue) { "npm.cmd" } else { "npm" }
Push-Location $repoRoot
try {
  if (-not $SkipInstall) {
    Write-Host "`n[1/3] Installing dependencies (npm install)..." -ForegroundColor Cyan
    & $npmCmd install
    if ($LASTEXITCODE -ne 0) { throw "npm install failed with exit code $LASTEXITCODE" }
  }
  if (-not $SkipBuild) {
    Write-Host "`n[2/3] Building TypeScript (npm run build)..." -ForegroundColor Cyan
    & $npmCmd run build
    if ($LASTEXITCODE -ne 0) { throw "npm run build failed with exit code $LASTEXITCODE" }
  }
} finally {
  Pop-Location
}

$entryPoint = Join-Path $repoRoot "dist\index.js"
if (-not (Test-Path $entryPoint)) {
  throw "Build output not found: $entryPoint"
}

# 4. Merge into Antigravity mcp_config.json
Write-Host "`n[3/3] Updating Antigravity MCP config: $ConfigPath" -ForegroundColor Cyan
$configDir = Split-Path -Parent $ConfigPath
if (-not (Test-Path $configDir)) {
  New-Item -ItemType Directory -Path $configDir -Force | Out-Null
}

$configObj = $null
if (Test-Path $ConfigPath) {
  $raw = Get-Content -Path $ConfigPath -Raw -Encoding UTF8
  if ($raw -and $raw.Trim().Length -gt 0) {
    $configObj = $raw | ConvertFrom-Json
  }
}
if ($null -eq $configObj) {
  $configObj = New-Object PSObject
}

if (-not ($configObj.PSObject.Properties.Name -contains "mcpServers") -or $null -eq $configObj.mcpServers) {
  $configObj | Add-Member -NotePropertyName "mcpServers" -NotePropertyValue (New-Object PSObject) -Force
}

$serverEntry = [PSCustomObject]@{
  command = "node"
  args    = @($entryPoint)
}
$configObj.mcpServers | Add-Member -NotePropertyName $ServerName -NotePropertyValue $serverEntry -Force

$jsonOutput = ($configObj | ConvertTo-Json -Depth 10) + "`n"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($ConfigPath, $jsonOutput, $utf8NoBom)

Write-Host "[OK] Registered MCP server '$ServerName' -> $entryPoint" -ForegroundColor Green
Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "  1. Run 'npm run login' in this folder, sign in to Google, open a Flow project, and leave Chrome open."
Write-Host "  2. Restart Antigravity and ask: '检查一下我的 Flow 状态'"
