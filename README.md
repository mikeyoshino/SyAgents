# SyAgents

A centralized hub for custom AI agent personas, MCP tools, and deployment automation for .NET projects.

## Structure

```
SyAgents/
  Agents/           # AI persona configurations (PM, SWE, Tester)
  Tools/            # Custom C# MCP servers
    DotNetHelper/   # Build, test, and solution discovery
    DbSchemaReader/ # SQL Server schema introspection
  Docs/             # Templates and guides
  setup.ps1         # Windows deployment script
```

## Quick Start (Windows)

```powershell
# Clone and run setup
git clone <repo-url> SyAgents
cd SyAgents
.\setup.ps1
```

The setup script will:
1. Verify prerequisites (Node.js, .NET SDK, Git, Claude CLI)
2. Copy agent configs to `~/.claude/agents/`
3. Build custom MCP tools
4. Register MCP tools globally with Claude

## Agents

| Agent | File | Role |
|-------|------|------|
| Project Manager | `pm.json` | Read-only analysis, planning, Markdown reports |
| Software Engineer | `swe.json` | Code implementation following Clean Architecture |
| Integration Tester | `tester.json` | Test generation, execution, and failure analysis |

## Deploying to a Project

1. Copy `Docs/CLAUDE_TEMPLATE.md` into your project root as `CLAUDE.md`
2. Customize the rules for your specific project
3. Run `claude` from the project directory
