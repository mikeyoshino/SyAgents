$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ClaudeDir = Join-Path $env:USERPROFILE ".claude"
$AgentsDir = Join-Path $ClaudeDir "agents"

Write-Host "=== SyAgents Setup ===" -ForegroundColor Cyan
Write-Host ""

# 1. Check prerequisites
Write-Host "[1/5] Checking prerequisites..." -ForegroundColor Yellow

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
Write-Host "[2/5] Installing agent configurations..." -ForegroundColor Yellow

if (-not (Test-Path $AgentsDir)) {
    New-Item -ItemType Directory -Path $AgentsDir -Force | Out-Null
}
Copy-Item "$ScriptDir\Agents\*.json" -Destination $AgentsDir -Force
Write-Host "  Copied agent configs to $AgentsDir"
Write-Host ""

# 3. Build custom MCP tools
Write-Host "[3/5] Building custom MCP tools..." -ForegroundColor Yellow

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
Write-Host "[4/5] Registering custom MCP tools..." -ForegroundColor Yellow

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

# 5. Register Atlassian (Jira/Confluence) MCP integration
Write-Host ""
Write-Host "[5/5] Registering Atlassian MCP integration..." -ForegroundColor Yellow

if (Get-Command "claude" -ErrorAction SilentlyContinue) {
    Write-Host "  Adding Atlassian MCP server (Jira + Confluence)..."
    try {
        claude mcp add --global "Atlassian" -- npx -y @anthropic-ai/claude-code-mcp-atlassian 2>$null
        Write-Host "  Atlassian MCP registered successfully."
        Write-Host "  NOTE: On first use, you will be prompted to authenticate with your Atlassian account." -ForegroundColor DarkYellow
    } catch {
        Write-Host "  WARNING: Failed to register Atlassian MCP. Register manually with:" -ForegroundColor DarkYellow
        Write-Host "    claude mcp add --global Atlassian -- npx -y @anthropic-ai/claude-code-mcp-atlassian" -ForegroundColor DarkYellow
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
Write-Host "  3. Run 'claude' in your project directory and authenticate with Jira when prompted"
Write-Host "  4. Paste a Jira link (e.g. PROJ-123) and the agent will read the task details"
