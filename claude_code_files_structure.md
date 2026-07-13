# Claude Code Files Structure Summary With Minimal Examples

Practical reference for what each Claude Code file does, where it belongs, and a tiny example of what it may contain.

**Main principle:** keep always-loaded context short. Put global/persistent facts in `CLAUDE.md`, task-specific procedures in skills, path-specific guidance in rules, and hard enforcement in settings/permissions/hooks.

---

## Recommended Default Structure

```text
~/.claude/
├── CLAUDE.md
├── settings.json
├── skills/<personal-skill>/SKILL.md
├── agents/<personal-agent>.md
└── output-styles/<style>.md

your-project/
├── CLAUDE.md
├── CLAUDE.local.md
├── .mcp.json
├── .worktreeinclude
└── .claude/
    ├── settings.json
    ├── settings.local.json
    ├── rules/
    │   ├── code-style.md
    │   ├── testing.md
    │   ├── architecture.md
    │   └── security.md
    ├── skills/
    │   ├── code-review/
    │   │   └── SKILL.md
    │   ├── fix-issue/
    │   │   └── SKILL.md
    │   ├── write-tests/
    │   │   └── SKILL.md
    │   └── release/
    │       └── SKILL.md
    ├── agents/
    │   ├── code-reviewer.md
    │   ├── security-reviewer.md
    │   └── test-writer.md
    ├── hooks/
    │   └── format-after-edit.sh
    ├── output-styles/
    │   └── project-review.md
    ├── workflows/
    │   └── large-refactor.js
    └── agent-memory/
        └── code-reviewer/
            └── MEMORY.md
```

---

# User-Level Files

## `~/.claude/CLAUDE.md`

Personal global instructions across all projects.

Use it for personal preferences, response style, default engineering behavior, and habits that should follow you everywhere.

```md
## Personal Style

- Be concise unless I ask for detail.
- Prefer simple, explicit code over clever abstractions.
```

## `~/.claude/settings.json`

Personal Claude Code settings across projects.

Use it for your own default permissions, output style, UI preferences, and personal tooling behavior.

```json
{
  "outputStyle": "Explanatory",
  "spinnerTipsEnabled": false
}
```

## `~/.claude/skills/<personal-skill>/SKILL.md`

Personal reusable workflow available across projects.

Use it for your own checklist or process that is not necessarily a team standard.

```md
---
name: personal-review
---

Review the diff for correctness, tests, and unnecessary complexity.
```

## `~/.claude/agents/<personal-agent>.md`

Personal specialized subagent reused across projects.

Use it for a specialist role you like to use everywhere.

```md
---
name: architecture-reviewer
---

You review design boundaries and dependency direction.
```

## `~/.claude/output-styles/<style>.md`

Personal response format or tone.

Use it for how Claude answers, not for project knowledge.

```md
---
name: concise-reviewer
---

Answer with short bullets and no long explanations unless asked.
```

# Project-Level Files

## `your-project/CLAUDE.md`

Main team-shared project memory.

Use it for repository overview, stack, common commands, architecture, coding/testing conventions, and always/never rules.

```md
## Commands

- Build: `npm run build`
- Test: `npm test`
- Lint: `npm run lint`
```

---

## `your-project/.claude/CLAUDE.md`

Alternative location for project instructions.

Use this instead of root `CLAUDE.md` if you want to keep the repository root clean. Do not duplicate the same content in both places.

```md
## Project Rules

- Use named exports.
- Keep tests next to source files.
```

---

## `your-project/CLAUDE.local.md`

Private project-specific notes and overrides.

Use it for local environment quirks, machine-specific commands, and personal notes. Add it to `.gitignore`.

```md
## Local Setup

- My local database container is `app-db-local`.
- Ask before running database migrations.
```

---

## `your-project/.claude/settings.json`

Team-shared Claude Code settings.

Use it for shared permissions, hooks, standardized tooling, and repository safety rules.

```json
{
  "permissions": {
    "deny": ["Read(./.env*)", "Bash(git push --force*)"]
  }
}
```

---

## `your-project/.claude/settings.local.json`

Local-only project settings.

Use it for personal permission overrides, experimental hooks, or machine-specific config. Do not commit it.

```json
{
  "permissions": {
    "allow": ["Bash(npm run test:local*)"]
  }
}
```

---

## `your-project/.mcp.json`

Project MCP server definitions.

Use it when Claude needs access to external tools or data sources such as issue trackers, databases, APIs, or browser automation.

```json
{
  "mcpServers": {
    "docs": { "type": "http", "url": "https://example.com/mcp" }
  }
}
```

---

## `your-project/.worktreeinclude`

Files to include in worktree-based workflows even if they are normally ignored.

Use it for non-secret fixtures, required local templates, or generated stubs needed by parallel sessions.

```gitignore
.env.example
.local-fixtures/**
!.local-fixtures/README.md
```

# Project `.claude/rules/`

## `.claude/rules/code-style.md`

Detailed code-style rules.

Use it when style guidance is too long or too specific for root `CLAUDE.md`.

```md
# Code Style

- Use intention-revealing names.
- Match nearby file conventions before introducing new patterns.
```

## `.claude/rules/testing.md`

Testing conventions and expectations.

Use it for test naming, structure, mocking rules, and verification expectations.

```md
# Testing

- Add regression tests for bug fixes.
- Prefer behavior assertions over implementation-detail assertions.
```

## `.claude/rules/architecture.md`

Architecture boundaries and dependency rules.

Use it for layering, module boundaries, dependency direction, and forbidden coupling.

```md
# Architecture

- Domain code must not depend on infrastructure code.
- Keep external API clients behind adapter interfaces.
```

---

## `.claude/rules/security.md`

Security guidance.

Use it for secure coding expectations. Use settings/hooks for rules that must be enforced.

```md
# Security

- Never log secrets or tokens.
- Validate all external input at system boundaries.
```

---

# Project `.claude/skills/`

## `.claude/skills/code-review/SKILL.md`

Reusable team code-review workflow.

Use it for a review checklist Claude can invoke directly or load when relevant.

```md
---
name: code-review
---

Review the diff for correctness, security, performance, and missing tests.
```

---

## `.claude/skills/fix-issue/SKILL.md`

Reusable issue-fixing workflow.

Use it for the standard process of understanding, fixing, testing, and summarizing an issue.

```md
---
name: fix-issue
---

Reproduce the issue, find root cause, make the smallest fix, add tests.
```

---

## `.claude/skills/write-tests/SKILL.md`

Reusable test-writing workflow.

Use it when Claude should add tests consistently with project conventions.

```md
---
name: write-tests
---

Detect the test framework, cover happy path, edge cases, and error cases.
```

---

## `.claude/skills/release/SKILL.md`

Reusable release workflow.

Use it for release checklists, changelog steps, version validation, and smoke tests.

```md
---
name: release
---

Check changelog, run full tests, verify version, summarize release risks.
```

---

# Project `.claude/agents/`

## `.claude/agents/code-reviewer.md`

Specialized code review subagent.

Use it when reviews would otherwise flood the main conversation.

```md
---
name: code-reviewer
---

You are a strict reviewer focused on correctness, tests, and maintainability.
```

---

## `.claude/agents/security-reviewer.md`

Specialized security review subagent.

Use it for focused read-only security analysis.

```md
---
name: security-reviewer
---

Review authentication, authorization, secrets handling, and input validation.
```

---

## `.claude/agents/test-writer.md`

Specialized test-writing subagent.

Use it for focused test exploration and test suggestions.

```md
---
name: test-writer
---

Find missing coverage and propose focused tests matching existing patterns.
```

---

# Project `.claude/hooks/`

## `.claude/hooks/format-after-edit.sh`

Formatting hook script.

Use it from `settings.json` after file writes/edits.

```bash
#!/usr/bin/env bash
npm run format -- --write
```

---

## `.claude/hooks/block-dangerous-bash.sh`

Safety hook script.

Use it to reject dangerous commands with deterministic logic.

```bash
#!/usr/bin/env bash
grep -q "rm -rf /" && exit 2
```

---

# Project `.claude/output-styles/`

## `.claude/output-styles/project-review.md`

Shared project response style.

Use it for output format, not project rules.

```md
---
name: project-review
---

Respond with: Summary, Blockers, Warnings, Suggestions, Verification.
```

---

# Project `.claude/workflows/`

## `.claude/workflows/large-refactor.js`

Large multi-agent orchestration script.

Use it for repeatable audits, migrations, and cross-checked analysis.

```js
export default async function workflow(ctx) {
  await ctx.agent("review shard 1");
}
```

---

# Project `.claude/agent-memory/`

## `.claude/agent-memory/code-reviewer/MEMORY.md`

Generated or accumulated memory for a subagent.

Use it as learned notes, not primary team policy.

```md
# Code Reviewer Memory

- Recent reviews often miss API compatibility checks.
```

---

# Rule Of Thumb: What Goes Where?

- **Always relevant project facts** → `CLAUDE.md`
- **Personal preferences across all repositories** → `~/.claude/CLAUDE.md`
- **Private notes for one repository** → `CLAUDE.local.md`
- **Detailed conventions for a specific topic, layer, file type, or subsystem** → `.claude/rules/*.md`
- **Repeatable procedures and checklists** → `.claude/skills/<name>/SKILL.md`
- **Specialized isolated workers** → `.claude/agents/*.md`
- **Hard enforcement or deterministic automation - should CLAUDE be forbidden of doing something?** → `.claude/settings.json` and `.claude/hooks/`
- **External tools and data sources** → `.mcp.json` or MCP settings
- **Response tone or output format** → `output-styles/*.md`
- **Large multi-agent orchestration** → `.claude/workflows/*.js`
- **Learned/generated memory** → auto memory / `MEMORY.md`

---

# Minimal Setup Recommended For A New Repository

```text
your-project/
├── CLAUDE.md
├── CLAUDE.local.md              # gitignored
└── .claude/
    ├── settings.json
    ├── settings.local.json      # gitignored
    ├── rules/
    │   ├── code-style.md
    │   ├── testing.md
    │   └── security.md
    └── skills/
        ├── code-review/SKILL.md
        ├── fix-issue/SKILL.md
        └── write-tests/SKILL.md
```

Start with this. Add MCP, agents, hooks, output styles, or workflows only when the project actually needs them.

---

# Suggested `your-project/CLAUDE.md` or `your-project/.claude/CLAUDE.md` Template

```md
# Project Instructions

## Project Overview

- Short description of the repository.
- Main entry points and important directories.

## Project CLI Commands

- Build: `npm run build`
- Test: `npm test`
- Lint: `npm run lint`
- Format: `npm run format`

## Architecture

- Key architecture decisions and boundaries.
- Where domain, application, infrastructure, and tests live.

## Code Style

- Use descriptive, intention-revealing names.
- Follow existing patterns in nearby files.
- Prefer small, focused functions and simple abstractions.

## Testing

- Add or update tests for behavior changes.
- Run relevant verification before considering work complete.

## Do Not

- Do not edit generated files manually.
- Do not add secrets, tokens, or credentials.
- Do not change public APIs without calling it out.
```

# Operating Principles

1. Keep root `CLAUDE.md` under roughly 200 lines where possible.
2. Every line in `CLAUDE.md` should earn its place because it loads into every session.
3. Do not use `CLAUDE.md` for long procedures; convert repeated procedures into skills.
4. Do not rely on prose instructions for security boundaries; use permissions and hooks for things that must be blocked.
5. Commit project-level shared files.
6. Gitignore local/private files.
7. Add extensions incrementally.
8. Start with `CLAUDE.md` and `settings.json`.
9. Add rules, skills, agents, hooks, MCP, output styles, or workflows only when the need appears.
10. Do not create `.claude/commands/` for new projects; use `.claude/skills/` instead.
