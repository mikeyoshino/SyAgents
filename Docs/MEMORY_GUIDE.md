# Memory & Token Management Guide

## What is CLAUDE.md?
The `CLAUDE.md` file in your project root is automatically loaded into every Claude Code session. It acts as persistent instructions that shape how the AI agents behave in your project.

## Token Budget Tips
- Keep CLAUDE.md under 200 lines — anything beyond gets truncated in auto-memory.
- Use bullet points, not paragraphs. Dense formatting saves tokens.
- Link to external docs instead of pasting full content inline.
- Split large rule sets into separate files and reference them.

## Memory File Organization
```
~/.claude/projects/<project-hash>/memory/
  MEMORY.md          # Auto-loaded summary (keep < 200 lines)
  patterns.md        # Recurring code patterns
  debugging.md       # Known issues and fixes
  architecture.md    # Key architectural decisions
```

## Best Practices
1. **Be specific** — "Use xUnit" is better than "Use a testing framework"
2. **Be actionable** — "Run `dotnet test` before committing" vs "Tests are important"
3. **Update regularly** — Remove outdated rules, add new conventions as they emerge
4. **Scope rules** — Project-level in CLAUDE.md, personal prefs in ~/.claude/CLAUDE.md
