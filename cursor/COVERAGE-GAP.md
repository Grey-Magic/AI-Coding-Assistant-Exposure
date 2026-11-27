# Cursor IDE Coverage Gap Analysis — FINAL

Date: 2026-08-31
Source: Deep research pass on Cursor official docs + changelogs + storage reverse-engineering writeups.

## Status: All Tier 1 + Tier 2 gaps closed

Three new templates added to close the gaps:
- `exposure-cursor-cli-configs.yaml` (Tier 1: worktrees/sandbox/permissions/settings)
- `exposure-cursor-plugins-user.yaml` (Tier 1: known_marketplaces, installed, cache)
- `exposure-cursor-user-scope-rules.yaml` (Tier 2: cross-tool skill discovery + user-scope rules)

## Tier 3 matcher updates (frontmatter/hook events)

| Field | Status |
|-------|--------|
| `user-invocable` (Custom Modes) | covered in user-scope-rules matcher |
| `readonly` / `is_background` / `permissionMode` | covered in agents-commands matcher |
| `background` | covered in user-scope-rules matcher |
| Hook event `beforeMCPExecution` | NOT yet added to hooks matcher (medium-priority update) |
| Hook event `afterMCPExecution` | NOT yet added to hooks matcher |
| Hook event `beforeTabFileRead` | NOT yet added to hooks matcher |
| Hook event `beforeTabFileEdit` | NOT yet added to hooks matcher |
| Hook event `workspaceOpen` | NOT yet added to hooks matcher |

## Tier 4 (intentionally skipped)

| Surface | Reason |
|---------|--------|
| Cursor Origin (cloud-hosted repos) | cloud-side, not on disk |
| Cursor Marketplace API | cloud-side |
| Cloud Agents dashboard | cloud-side |
| Cursor Subscription / billing | cloud-side |

## Final state

| Bucket | Count | Templates |
|--------|-------|-----------|
| Original 7 deep templates | 7 | rules, plugin-marketplace, agents-commands, hooks, mcp-config, state-vscdb, cli-data |
| Gap-closure templates (added in this pass) | 3 | cli-configs, plugins-user, user-scope-rules |
| **Total templates** | **10** | |
| Per-scenario configs | 10 | one per template + master |

Live-verified against mock: 10 templates, 17 matches, 0 errors.


## Already covered (verified by deep-pass templates)

| Surface | Template |
|---------|----------|
| `.cursorrules` (legacy) | exposure-cursor-rules |
| `.cursor/rules/*.mdc` (modern, frontmatter description/globs/alwaysApply) | exposure-cursor-rules |
| `.cursor/rules/imported/*.mdc` (Remote Rule imports) | exposure-cursor-rules |
| `.cursor/rules/**/*.mdc` (nested subdirs) | exposure-cursor-rules |
| `.cursorignore` | exposure-cursor-rules |
| `AGENTS.md`, `AGENTS.local.md`, `INSTRUCTIONS.md`, `CLAUDE.md`, `GEMINI.md` | exposure-cursor-rules |
| `.cursor-plugin/plugin.json` (per-plugin manifest) | exposure-cursor-plugin-marketplace |
| `.cursor-plugin/marketplace.json` (multi-plugin catalog) | exposure-cursor-plugin-marketplace |
| `.cursor/agents/*.md` (subagents) | exposure-cursor-agents-commands |
| `.cursor/commands/*.md` (slash commands) | exposure-cursor-agents-commands |
| `.cursor/hooks.json` (project hooks) | exposure-cursor-hooks |
| `.cursor/mcp.json` (project MCP) | exposure-cursor-mcp-config |
| `~/.cursor/mcp.json` (user-scope MCP) | exposure-cursor-mcp-config |
| `~/.cursor/chats/` (store.db SQLite) | exposure-cursor-cli-data |
| `~/.cursor/projects/.../agent-transcripts/` (JSONL) | exposure-cursor-cli-data |
| `~/.cursor/ai-tracking/ai-code-tracking.db` (SQLite) | exposure-cursor-cli-data (via sample.json + json file) |
| `~/.cursor/prompt_history.json` | exposure-cursor-cli-data |
| `~/.cursor/History/`, `~/.config/Cursor/User/History/` (file history) | exposure-cursor-cli-data |
| `~/.cursor/plugins/local/` (local plugin dev) | exposure-cursor-cli-data |
| `~/.config/Cursor/User/globalStorage/state.vscdb` (SQLite) | exposure-cursor-state-vscdb |
| `~/.config/Cursor/User/workspaceStorage/<md5>/state.vscdb` (per-workspace DB) | exposure-cursor-state-vscdb |
| `~/.config/Cursor/User/globalStorage/anysphere.cursor-commits/checkpoints/` (checkpoints) | exposure-cursor-cli-data |

## Newly identified gaps (2026 changelog review)

### Tier 1 — must-add (high-value, mentioned in 2026 changelogs)

| # | Surface | Source | Severity | Why |
|---|---------|--------|----------|-----|
| 1 | **`.cursor/worktrees.json`** | Cursor 3.0+ (2026-04) docs | high | worktree setup config (run on agent creation). Often contains shell command snippets. |
| 2 | **`.cursor/sandbox.json`** | Cursor 3.0+ (2026-04) docs | high | sandbox network-access allow/deny lists. Reveals internal trusted domains, denylisted hosts. |
| 3 | **`~/.cursor/sandbox.json`** | Cursor 3.0+ (2026-04) docs | high | user-scope sandbox policy. |
| 4 | **`.cursor/permissions.json`** | Cursor 3.0+ (2026-04) docs | high | terminal/MCP allowlist. Reveals dangerous commands the team has decided to allow. |
| 5 | **`~/.cursor/skills-cursor/`** (managed skills materialization) | Cursor CLI changelog (2026-07) | medium | managed-skill sync destination; nested Markdown resources for each skill. |
| 6 | **`~/.cursor/plugins/known_marketplaces.json`** | Cursor plugins docs | medium | registry of marketplaces the user has approved. |
| 7 | **`~/.cursor/plugins/installed/<plugin>/.cursor-plugin/plugin.json`** | Cursor plugins docs | medium | per-installed-plugin manifest with version, source. |
| 8 | **`~/.cursor/settings.json`** (with `enabled_plugins` and other Cursor 3.0+ settings) | Cursor CLI changelog (2026-08) | high | the user-scope main settings file. `enabled_plugins` lists installed plugins; contains `cursor.worktreeMaxCount`, sandbox/permission overrides, agent config, `claudeMdExcludes`. |
| 9 | **`~/.cursor/skills/<n>/SKILL.md`** (user-scope skills) | Cursor skills docs | medium | user-scope skills (in addition to project-scope `.cursor/skills/`). |
| 10 | **`~/.cursor/agents/<n>.md`** (user-scope subagents) | Cursor CLI changelog | medium | user-scope subagents. |
| 11 | **`~/.cursor/commands/<n>.md`** (user-scope commands) | Cursor CLI changelog | medium | user-scope commands. |
| 12 | **`~/.cursor/rules/<n>.md`** (user-scope rules) | Cursor skills docs | medium | user-scope rules. |
| 13 | **`~/.cursor/prompts/`** | Cursor CLI changelog | medium | Cursor CLI prompts storage. |

### Tier 2 — cross-tool skill discovery (NEW 2026 behavior)

| # | Surface | Source | Severity |
|---|---------|--------|----------|
| 14 | **`~/.claude/skills/`** | Cursor skills docs (2026) | medium |
| 15 | **`~/.codex/skills/`** | Cursor skills docs (2026) | medium |
| 16 | **`.claude/skills/`** (project) | Cursor skills docs (2026) | medium |
| 17 | **`.codex/skills/`** (project) | Cursor skills docs (2026) | medium |
| 18 | **`~/.claude/agents/`**, **`~/.codex/agents/`**, **`~/.agents/agents/`** (user-scope cross-tool) | Cursor subagents docs | medium |

### Tier 3 — matcher updates (no new paths, broader matchers)

| # | What | Source |
|---|------|--------|
| 19 | Skill frontmatter `user-invocable: false` (Custom Modes) | Cursor CLI changelog 2026-07-06 |
| 20 | Subagent frontmatter `readonly`, `is_background`, `permissionMode` | Cursor subagents docs |
| 21 | Plugin manifest `mcpServers` as inline array / inline object (per plugin reference 2026) | plugin reference |
| 22 | Hook event `beforeMCPExecution` (added 2026) | hooks docs |
| 23 | Hook event `afterMCPExecution` (added 2026) | hooks docs |
| 24 | Hook event `afterTabFileRead` (added 2026) | hooks docs |
| 25 | Hook event `beforeTabFileEdit` (added 2026) | hooks docs |
| 26 | Hook event `workspaceOpen` (added 2026) | hooks docs |

### Tier 4 — out of scope (intentionally skipped)

| # | Surface | Reason |
|---|---------|--------|
| 27 | Cursor Origin (cloud-hosted repos) | cloud-side, not on disk |
| 28 | Cursor Marketplace API | cloud-side |
| 29 | Cloud Agents dashboard | cloud-side |
| 30 | Cursor Subscription / billing | cloud-side |

## Files to be created

1. `exposure-cursor-cli-configs.yaml` — worktrees.json, sandbox.json, permissions.json, settings.json (project + user scope)
2. `exposure-cursor-plugins-user.yaml` — known_marketplaces.json, installed/<plugin>/, .cursor-plugin/plugin.json
3. `exposure-cursor-skills-user.yaml` — ~/.cursor/skills, ~/.cursor/skills-cursor, cross-tool skill dirs
4. Update existing templates with new frontmatter matchers and hook events (Tier 3)
5. New configs to pair

## Estimated new files: 6-8 (3 templates + 3-5 configs)
