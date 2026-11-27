# OpenCode — Deep Coverage Map

Date: 2026-08-31
Sources: opencode.ai/docs/{config,cli,plugins,agents,commands,skills}, github.com/sst/opencode (config.ts source), deepwiki, jczhu.com memory internals, agenthud schema doc, local install probe at `/root/.config/opencode/` and `/root/.local/share/opencode/` (1.8 GB SQLite DB) and `/root/.local/state/opencode/`.

---

## Project-scope (committed to git)

| File | Description | Currently covered? |
|------|-------------|---------------------|
| `opencode.json` | Project config (highest precedence among standard configs) | partial — body matchers exist |
| `opencode.jsonc` | JSONC variant of project config | partial — `.jsonc` not in path list |
| `.opencode/opencode.json` | Project-scope config inside `.opencode/` | partial |
| `.opencode/opencode.jsonc` | JSONC variant | partial |
| `.opencode/agents/*.md` | Subagent definitions (YAML frontmatter: name, description, model, tools, permission, prompt) | partial |
| `.opencode/agents/<subdir>/*.md` | Nested subagents (e.g. `agents/review/security.md` → `review/security`) | partial |
| `.opencode/commands/*.md` | Slash commands (frontmatter: name, description, agent, model, template) | partial |
| `.opencode/commands/<subdir>/*.md` | Nested commands (e.g. `team/review.md` → `team:review`) | partial |
| `.opencode/skills/<n>/SKILL.md` | Skill definitions | partial |
| `.opencode/skills/<n>/{scripts,references,assets}/` | Skill supporting files | NOT covered (folders) |
| `.opencode/modes/*.md` | Mode definitions (deprecated, migrated to agents) | NOT covered |
| `.opencode/plugins/*.ts` | TypeScript plugins | NOT covered |
| `.opencode/plugins/*.js` | JavaScript plugins | NOT covered |
| `.opencode/tools/*.ts` | Custom tool definitions | NOT covered |
| `.opencode/themes/*.json` | Custom themes | NOT covered |
| `.opencode/package.json` | npm plugin dependencies | NOT covered |
| `.opencode/package-lock.json` | npm lockfile | NOT covered (informational) |
| `AGENTS.md` | Cross-tool agent rules (OpenCode reads this) | partial |
| `AGENTS.local.md` | Local override | partial |
| `CLAUDE.md` | Claude Code's rules (OpenCode reads via `~/.claude/CLAUDE.md` cross-compat) | partial |
| `GEMINI.md` | Gemini CLI's rules (OpenCode reads via cross-compat) | partial |

## User-scope (`~/.config/opencode/`)

| File / dir | Description | Currently covered? |
|------------|-------------|---------------------|
| `~/.config/opencode/opencode.json` | Global config (provider, model, MCP) | partial |
| `~/.config/opencode/opencode.jsonc` | JSONC variant | partial |
| `~/.config/opencode/config.json` | Compiled/derived config (the loader may write this from `config.toml`) | NOT covered |
| `~/.config/opencode/config.toml` | Optional TOML form of config (loader imports it) | NOT covered |
| `~/.config/opencode/AGENTS.md` | Global agent rules | NOT covered |
| `~/.config/opencode/agents/*.md` | Global subagents | NOT covered |
| `~/.config/opencode/commands/*.md` | Global commands | NOT covered |
| `~/.config/opencode/skills/<n>/SKILL.md` | Global skills | NOT covered |
| `~/.config/opencode/modes/*.md` | Global modes | NOT covered |
| `~/.config/opencode/plugins/*.ts,*.js` | Global plugins | NOT covered |
| `~/.config/opencode/tools/*.ts` | Global tools | NOT covered |
| `~/.config/opencode/themes/*.json` | Global themes | NOT covered |
| `~/.config/opencode/package.json` | Global plugin deps | NOT covered |
| `~/.config/opencode/package-lock.json` | Global lockfile | NOT covered (informational) |
| `~/.config/opencode/node_modules/` | Installed npm plugin source | NOT covered (binaries) |

## User-scope — application data (`~/.local/share/opencode/`)

| File / dir | Description | Currently covered? |
|------------|-------------|---------------------|
| `~/.local/share/opencode/auth.json` | **Plaintext API keys** for every configured provider (minimax, deepseek, openrouter, openai, anthropic) | **YES** (high-value) |
| `~/.local/share/opencode/opencode.db` | Main 1+ GB SQLite DB. 20 tables. Holds session/message/part history + account/credential tables. | partial — only fingerprint via SQLite magic; doesn't probe tables |
| `~/.local/share/opencode/opencode.db-wal` | WAL sidecar (in-flight writes) | NOT covered |
| `~/.local/share/opencode/opencode.db-shm` | SHM sidecar | NOT covered |
| `~/.local/share/opencode/storage/` | Pre-SQLite JSON storage (legacy migration target) | partial |
| `~/.local/share/opencode/storage/session_diff/<sid>.json` | Per-session diffs | partial (directory listing) |
| `~/.local/share/opencode/repos/` | Repo metadata cache | NOT covered |
| `~/.local/share/opencode/snapshot/<git-sha>/` | Per-commit snapshot dirs | NOT covered |
| `~/.local/share/opencode/log/` | Application logs | NOT covered |
| `~/.local/share/opencode/tool-output/` | Captured tool output (sandboxed commands) | NOT covered |
| `~/.local/share/opencode/storage/migration` | Migration version (1 byte) | NOT covered |
| `~/.local/share/opencode/project/` | Per-project data | NOT covered |
| `~/.local/share/opencode/repos/` | Project-to-repo map | NOT covered |

## User-scope — state directory (`~/.local/state/opencode/`) — NEW DISCOVERY

| File | Description | Currently covered? |
|------|-------------|---------------------|
| `~/.local/state/opencode/prompt-history.jsonl` | **Every prompt the user typed**, with `input`, `parts`, `mode` (JSONL) | partial — body matchers exist |
| `~/.local/state/opencode/kv.json` | UI state (theme, scrollbar, dismissed_getting_started, timestamps, thinking_mode) | NOT covered |
| `~/.local/state/opencode/model.json` | Recent + favorite + variant per-model list (which models the user has used) | NOT covered |
| `~/.local/state/opencode/session.json` | Pinned sessions list | NOT covered |
| `~/.local/state/opencode/frecency.jsonl` | **File-path frecency**: every file path the user opened in the editor, with frequency and lastOpen timestamp (JSONL) | NOT covered |
| `~/.local/state/opencode/locks/` | Lock files | NOT covered |

## User-scope — cache directory (`~/.cache/opencode/`) — NEW DISCOVERY

| File | Description | Currently covered? |
|------|-------------|---------------------|
| `~/.cache/opencode/models.json` | **Full models.dev catalog** with every provider's env-var API key names (4.3 MB) | NOT covered |
| `~/.cache/opencode/bin/` | Installed npm plugin binaries | NOT covered |
| `~/.cache/opencode/node_modules/` | npm plugin cache (when OPENCODE_PURE=0) | NOT covered |

## Cross-tool discovery (OpenCode reads these too)

| Path | Description | Currently covered? |
|------|-------------|---------------------|
| `.claude/skills/<n>/SKILL.md` | OpenCode reads Claude Code skills | NOT covered (separate template per Claude-Code) |
| `~/.claude/skills/<n>/SKILL.md` | User-scope Claude skills | NOT covered |
| `~/.claude/CLAUDE.md` | OpenCode reads via `OPENCODE_DISABLE_CLAUDE_CODE_PROMPT=0` | NOT covered |
| `.agents/skills/<n>/SKILL.md` | Agent-compat skills (project) | NOT covered |
| `~/.agents/skills/<n>/SKILL.md` | Agent-compat skills (user) | NOT covered |

## System-scope (managed)

| Platform | Path |
|----------|------|
| macOS | `/Library/Application Support/opencode/opencode.json` |
| macOS | `/Library/Application Support/opencode/opencode.jsonc` |
| Linux | `/etc/opencode/opencode.json` |
| Linux | `/etc/opencode/opencode.jsonc` |
| Windows | `%ProgramData%\opencode\opencode.json` |
| macOS MDM | `ai.opencode.managed` (`.mobileconfig`) |

## OpenCode SQLite tables (the gold mine)

| Table | Sensitive columns | Notes |
|-------|------------------|-------|
| `account` | `email`, `access_token`, `refresh_token`, `token_expiry` | **plaintext OAuth tokens** |
| `credential` | (encrypted by OpenCode but still flag-worthy) | API credentials |
| `control_account` | (admin-managed) | Enterprise |
| `session` | `id`, `directory` (cwd), `title`, `model` (JSON), `cost`, `tokens_*` | 29 cols; top-level conversation index |
| `session_v2` | adds `fork_session_id`, `fork_boundary`, `time_suspended` | V2 schema (Cursor 2.0+) |
| `session_input` | (durable inputs) | V2 |
| `session_message` | `id`, `type`, `data` (JSON), `seq` | V2 messages |
| `session_context_epoch` | (compaction boundaries) | V2 |
| `session_share` | (sharing metadata) | |
| `message` | `id`, `session_id`, `data` (JSON role+content+tokens) | V1 messages |
| `part` | `id`, `message_id`, `data` (JSON per-type: text/tool/reasoning/step) | **V1 — the activity timeline** |
| `event` | `id`, `aggregate_id`, `seq`, `type`, `data` | V2 event-sourced |
| `event_sequence` | `aggregate_id`, `seq`, `owner_id` | V2 ordering |
| `project` | `id`, `worktree`, `vcs`, `name`, `icon_url` | project grouping |
| `project_directory` | (per-directory sub-state) | |
| `todo` | `content`, `status`, `priority`, `position` | per-session todos |
| `permission` | `action`, `resource` | pending permission prompts |
| `migration` | `id` (version), `time_completed` | |
| `data_migration` | | |
| `workspace` | | |

## Environment variables (configurable behavior, not files but a scan target)

| Variable | Effect |
|----------|--------|
| `OPENCODE_CONFIG` | Path to config file |
| `OPENCODE_CONFIG_DIR` | Path to config directory |
| `OPENCODE_CONFIG_CONTENT` | Inline JSON content |
| `OPENCODE_TUI_CONFIG` | Path to TUI config |
| `OPENCODE_PERMISSION` | Inline JSON permissions |
| `OPENCODE_AUTO_SHARE` | Auto-share sessions |
| `OPENCODE_GIT_BASH_PATH` | Windows path |
| `OPENCODE_DISABLE_*` | Many feature toggles |
| `OPENCODE_DISABLE_CLAUDE_CODE[_PROMPT\|_SKILLS]` | Cross-tool control |
| `OPENCODE_DISABLE_DEFAULT_PLUGINS` | |
| `OPENCODE_DB` | Override SQLite location |
| `XDG_DATA_HOME` | Override `~/.local/share` |
| `XDG_STATE_HOME` | Override `~/.local/state` |
| `XDG_CONFIG_HOME` | Override `~/.config` |
| `XDG_CACHE_HOME` | Override `~/.cache` |

## Gaps vs current templates (1 existing template: exposure-opencode-config)

Current `exposure-opencode-config.yaml` covers (deep but narrow):
- `opencode.json`, `opencode.jsonc`
- `.opencode/agents/`, `.opencode/commands/`, `.opencode/skills/`
- `~/.config/opencode/opencode.json`, `~/.config/opencode/{agents,commands,skills}/`
- `~/.local/share/opencode/{auth.json, storage/, repos/, snapshot/, tool-output/, log/}`
- `~/.local/share/opencode/storage/session_diff/`
- `~/.claude/AGENTS.md`, `~/.agents/AGENTS.md`, `~/.codex/AGENTS.md`
- `~/.config/opencode/skills/bountyforge/SKILL.md`
- `~/.config/opencode/package.json`

What's **missing** from the current template:

| Surface | Tier |
|---------|------|
| `.opencode/plugins/*.ts` + `.opencode/plugins/*.js` (plugin source) | 1 — must add |
| `.opencode/tools/*.ts` (custom tool source) | 1 — must add |
| `.opencode/themes/*.json` | 2 — nice-to-have |
| `.opencode/modes/*.md` (deprecated) | 2 — nice-to-have |
| `.opencode/package.json` + `package-lock.json` | 1 — must add |
| `~/.config/opencode/{modes,tools,themes,plugins}/` | 1 — must add |
| `~/.config/opencode/node_modules/` (binaries — not probeable) | 4 — skip |
| `~/.local/share/opencode/opencode.db` (SQLite probe with **table-name fingerprint**) | 1 — must add |
| `~/.local/share/opencode/opencode.db-wal`, `.db-shm` | 2 — pair with .db |
| `~/.local/share/opencode/repos/` (was in current but I want to re-check the matcher) | (covered) |
| `~/.local/share/opencode/snapshot/` | 1 — must add |
| `~/.local/share/opencode/log/` | 1 — must add |
| `~/.local/share/opencode/tool-output/` | 2 — nice-to-have |
| `~/.local/share/opencode/storage/migration` | 3 — low-value |
| `~/.local/share/opencode/project/` | 2 — nice-to-have |
| **`~/.local/state/opencode/` — ENTIRELY MISSING** | 1 — must add (kv.json, model.json, session.json, prompt-history.jsonl, frecency.jsonl, locks/) |
| **`~/.cache/opencode/models.json`** — 4.3 MB models catalog with every env-var API key name | 1 — must add |
| `~/.cache/opencode/bin/`, `node_modules/` | 4 — skip |
| `~/.config/opencode/config.json` (compiled/derived) | 1 — must add |
| `~/.config/opencode/config.toml` (loader import form) | 1 — must add |
| `AGENTS.local.md` (variant) | 2 — nice-to-have |
| Cross-tool: `.claude/skills/<n>/SKILL.md`, `.agents/skills/<n>/SKILL.md` (project) | 2 — nice-to-have |
| `~/.claude/skills/`, `~/.agents/skills/` (user) | 2 — nice-to-have |
| System: `/etc/opencode/opencode.json` | 1 — must add |
| macOS system: `/Library/Application Support/opencode/` | 1 — must add |

## Tier breakdown for next templates

| Template | Tier | Severity | New coverage |
|----------|------|----------|--------------|
| `exposure-opencode-plugins-tools.yaml` | 1 | high | `.opencode/plugins/*.ts`, `.opencode/tools/*.ts`, `.opencode/themes/*.json`, `.opencode/modes/*.md`, `.opencode/package*.json`, user-scope equivalents |
| `exposure-opencode-state-cache.yaml` | 1 | high | `~/.local/state/opencode/{prompt-history.jsonl, kv.json, model.json, session.json, frecency.jsonl, locks/}` + `~/.cache/opencode/models.json` |
| `exposure-opencode-state-vscdb.yaml` (renamed) | 1 | critical | `opencode.db` with table-name fingerprint (`session`, `message`, `part`, `account`, `credential`, `session_v2`, `session_message`, `event`, `todo`, `permission`, `project`, `migration`) + `opencode.db-wal` + `opencode.db-shm` |
| `exposure-opencode-app-data.yaml` | 1 | high | `~/.local/share/opencode/{auth.json, storage/, snapshot/, log/, tool-output/, project/}` + system paths |
| `exposure-opencode-cross-tool.yaml` | 2 | medium | `.claude/skills/`, `~/.claude/skills/`, `.agents/skills/`, `~/.agents/skills/`, `.codex/skills/`, `~/.codex/skills/` |
| `exposure-opencode-system.yaml` | 1 | medium | `/etc/opencode/`, `/Library/Application Support/opencode/`, `%ProgramData%\opencode\` |

**Estimated: 4 new templates + matching configs, all in `opencode/`**.

The original `exposure-opencode-config.yaml` (1 template) stays as the entry-point for the basic opencode.json + .opencode/agents/commands/skills surface. The new templates add the deeper surface coverage.
