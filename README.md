# SyAgents

A centralized hub for custom AI agent personas and deployment automation for .NET projects. Includes Jira/Confluence integration via Atlassian MCP.

## Structure

```
SyAgents/
  Agents/           # AI persona configurations (PM, SWE, Tester)
  Tools/            # Custom MCP servers (add your own here)
  Docs/             # Templates and guides
  setup.ps1         # Windows deployment script
```

## Quick Start (Windows)

```powershell
git clone https://github.com/mikeyoshino/SyAgents.git
cd SyAgents
.\setup.ps1
```

The setup script will:
1. Verify prerequisites (Node.js, .NET SDK, Git, Claude CLI)
2. Copy agent configs to `~/.claude/agents/`
3. Build and register any custom MCP tools in `Tools/`
4. Register the Atlassian MCP integration (Jira + Confluence)

On first use, you will be prompted to authenticate with your Atlassian account.

## Agents

| Agent | File | Role |
|-------|------|------|
| Project Manager | `pm.json` | Read-only analysis, planning, Markdown reports |
| Software Engineer | `swe.json` | Code implementation following Clean Architecture |
| Integration Tester | `tester.json` | Test generation, execution, and failure analysis |

## Jira Integration

After setup, paste a Jira issue key (e.g. `PROJ-123`) or link into Claude Code and the agent can read the task details, acceptance criteria, and linked issues.

## Deploying to a Project

1. Copy `Docs/CLAUDE_TEMPLATE.md` into your project root as `CLAUDE.md`
2. Customize the rules for your specific project
3. Run `claude` from the project directory
