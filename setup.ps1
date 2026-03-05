$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ClaudeDir = Join-Path $env:USERPROFILE ".claude"
$AgentsDir = Join-Path $ClaudeDir "agents"

Write-Host "=== SyAgents Setup ===" -ForegroundColor Cyan
Write-Host ""

# 1. Check prerequisites
Write-Host "[1/4] Checking prerequisites..." -ForegroundColor Yellow

$missing = $false
if (-not (Get-Command "node" -ErrorAction SilentlyContinue)) {
    Write-Host "  ERROR: Node.js is required. Install from https://nodejs.org" -ForegroundColor Red
    $missing = $true
}
if (-not (Get-Command "dotnet" -ErrorAction SilentlyContinue)) {
    Write-Host "  ERROR: .NET SDK is required. Install from https://dotnet.microsoft.com" -ForegroundColor Red
    $missing = $true
}
if (-not (Get-Command "claude" -ErrorAction SilentlyContinue)) {
    Write-Host "  WARNING: Claude Code CLI not found. Install with: npm install -g @anthropic-ai/claude-code" -ForegroundColor DarkYellow
}
if (-not (Get-Command "git" -ErrorAction SilentlyContinue)) {
    Write-Host "  ERROR: Git is required." -ForegroundColor Red
    $missing = $true
}
if ($missing) { exit 1 }

Write-Host "  Prerequisites OK."
Write-Host ""

# 2. Create agent directory and copy configs
Write-Host "[2/4] Installing agent configurations..." -ForegroundColor Yellow

if (-not (Test-Path $AgentsDir)) {
    New-Item -ItemType Directory -Path $AgentsDir -Force | Out-Null
}
Copy-Item "$ScriptDir\Agents\*.json" -Destination $AgentsDir -Force
Write-Host "  Copied agent configs to $AgentsDir"
Write-Host ""

# 3. Build custom MCP tools
Write-Host "[3/4] Building custom MCP tools..." -ForegroundColor Yellow

Get-ChildItem "$ScriptDir\Tools" -Directory | ForEach-Object {
    $toolName = $_.Name
    $csproj = Join-Path $_.FullName "$toolName.csproj"
    if (Test-Path $csproj) {
        Write-Host "  Building $toolName..."
        try {
            dotnet build $_.FullName --configuration Release --verbosity quiet
            Write-Host "  Built $toolName successfully."
        } catch {
            Write-Host "  WARNING: Failed to build $toolName. Skipping." -ForegroundColor DarkYellow
        }
    }
}
Write-Host ""

# 4. Register MCP tools with Claude (if CLI available)
Write-Host "[4/4] Registering MCP tools..." -ForegroundColor Yellow

if (Get-Command "claude" -ErrorAction SilentlyContinue) {
    Get-ChildItem "$ScriptDir\Tools" -Directory | ForEach-Object {
        $toolName = $_.Name
        $csproj = Join-Path $_.FullName "$toolName.csproj"
        if (Test-Path $csproj) {
            Write-Host "  Registering $toolName..."
            try {
                claude mcp add --global $toolName dotnet run --project $_.FullName 2>$null
            } catch {
                Write-Host "  WARNING: Failed to register $toolName. Register manually." -ForegroundColor DarkYellow
            }
        }
    }
} else {
    Write-Host "  Skipped - Claude CLI not found."
}

Write-Host ""
Write-Host "=== Setup Complete ===" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Copy Docs\CLAUDE_TEMPLATE.md to your project root as CLAUDE.md"
Write-Host "  2. Customize the CLAUDE.md for your project"
Write-Host "  3. Run 'claude' in your project directory to start using the agents"
