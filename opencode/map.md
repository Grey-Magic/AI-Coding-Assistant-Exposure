

## 🔴 CRITICAL — Credentials & Auth Tokens

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.local/share/opencode/auth.json`** | Provider API keys and OAuth tokens (OpenAI, Anthropic, Moonshot, ChatGPT Plus/Pro, etc.)   | **Treat like a password file.** Full account compromise for ALL configured providers. Contains everything needed to impersonate the user. |
| **`~/.local/share/opencode/mcp-auth.json`** | MCP server OAuth tokens  | Compromise of MCP server access. May grant access to external systems (GitHub, Jira, Sentry, databases, Slack, etc.). |

> **Scanner tip:** `auth.json` is the #1 target. If it exists, it is a **P0 finding**. OpenCode does NOT use the OS keyring by default — everything is in this plaintext JSON file.

---

## 🟠 HIGH — Session Transcripts & Snapshots

### SQLite Database (the single source of truth since v1.2.0)

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.local/share/opencode/opencode.db`** | Single SQLite DB containing ALL sessions, messages, parts, projects, permissions, todos, and session shares   | **COMPLETE CONVERSATION RECORD** for ALL sessions. Tables: `project`, `session`, `message`, `part`, `session_share`, `todo`, `permission`. Message and part payloads are stored as **JSON text in `data` columns**. Contains private code, file paths, shell commands, tool outputs (including `rg` searches across the filesystem), reasoning/thinking blocks, and errors. Can grow to **2.4GB+ in a month** . |
| **`~/.local/share/opencode/opencode.db-wal`** | SQLite Write-Ahead Log | Uncommitted data that hasn't been checkpointed to the main DB. Can contain the most recent sensitive interactions. |
| **`~/.local/share/opencode/opencode.db-shm`** | SQLite Shared Memory | WAL index file. Paired with `-wal`. |

> **Scanner tip:** Always check the **`-wal`** and **`-shm`** sidecars. They can hold uncommitted session data. One user's DB was 2.4GB with most space being reasoning tokens and tool results, not conversation text .

### Legacy & Snapshot Storage

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.local/share/opencode/storage/session/`** | Legacy per-session JSON files from pre-v1.2.0  | Orphaned session data that may persist after migration to SQLite. Contains same sensitive data as the DB but is no longer referenced or cleaned up. |
| **`~/.local/state/opencode/snapshot/`** | File snapshots captured before edits (rewind/undo)  | May contain snapshots of sensitive files (e.g., `.env` files) before they were edited by the agent. |
| **`~/.local/state/opencode/session_diff/`** | Session diff files tracking changes across sessions  | May contain code diffs that reveal sensitive changes or secrets. |

---

## 🟡 MEDIUM — Config, Agents, Skills, Plugins, MCP

### Global Config

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.config/opencode/opencode.json`** | Global user config. Providers, models, permissions, MCP servers, plugins, autoupdate, server settings  | May contain proxy URLs, internal MCP server endpoints, API key references via `{env:VAR_NAME}`, custom headers with tokens, file references like `{file:~/.secrets/openai-key}`, permission overrides that weaken security, and server basic auth settings. |
| **`~/.config/opencode/tui.json`** | TUI-specific settings (themes, keybindings) | Low direct risk. May reveal usage patterns. |

### User Customizations

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.config/opencode/agents/`** | Custom agent definitions (markdown + YAML frontmatter)  | May contain organization-specific instructions, internal URLs, or security policy definitions. |
| **`~/.config/opencode/commands/`** | Custom slash commands (markdown with frontmatter)  | May contain hardcoded commands, paths to internal tools, or references to sensitive scripts. |
| **`~/.config/opencode/skills/`** | User-defined skills with `SKILL.md` files  | May reveal internal tech stack, framework versions, or proprietary patterns. |
| **`~/.config/opencode/plugins/`** | Installed plugin configurations and cached data  | Plugins execute arbitrary npm code. Configs may contain authentication details or references to external registries. |
| **`~/.config/opencode/themes/`** | Custom TUI themes | Minimal risk. |

### Project Data (within data dir)

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.local/share/opencode/project/`** | Project-specific session and message data  | If project is in a Git repo, stored in `./<project-slug>/storage/`. If not, in `./global/storage/`. Legacy data may persist here even after v1.2.0 migration. |

---

## 🟢 LOW — Diagnostics, Logs, Caches, Temp

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.local/share/opencode/log/*.log`** | Rolling application logs (timestamped, e.g., `2025-01-09T123456.log`). Most recent 10 files kept  | **No size cap** — only count cap. One user reported a **2.6 GB log file** . May contain prompts, commands, local paths, API responses, and auth events. |
| **`~/.cache/opencode/`** | Downloaded model lists, LSP server binaries, ripgrep binary, plugin caches  | May contain downloaded executables. Audit for supply-chain integrity. |
| **`~/.cache/opencode/bin/`** | Downloaded binaries (LSP servers, ripgrep) | External executables. Verify checksums if possible. |
| **`~/.local/state/opencode/`** | Per-project run history, last session ID | May contain project usage patterns. Snapshots and diffs are HIGH severity (see above). |
| **`/tmp/opencode/`** | Temporary runtime files | May contain transient sensitive data during active sessions. |

---

## 📁 Project-Level Locations (scan these too)

| Path | Severity | What It Contains |
|------|----------|-----------------|
| `./.opencode.json` | 🟡 MEDIUM | Project config — highest precedence among standard configs. May have API key refs, MCP configs, permission overrides  |
| `./opencode.json` | 🟡 MEDIUM | Alternative name for project config |
| `./.opencode/` | 🟡 MEDIUM | Project agents, commands, plugins, skills  |
| `./AGENTS.md` | 🟡 MEDIUM | Project instructions (generated by `/init`). May contain architecture, internal URLs, security requirements  |
| `./CLAUDE.md` | 🟡 MEDIUM | Fallback instructions (Claude Code format). Read if no `AGENTS.md` and `OPENCODE_DISABLE_CLAUDE_CODE` is not set  |
| `./.env` | 🟡 MEDIUM | Project environment file. If agent reads it, contents may be logged in SQLite DB or log files |

---

## 🏢 Managed / Organizational Config (Enterprise deployments)

| Path | Platform | Severity | What It Contains |
|------|----------|----------|-----------------|
| `/Library/Application Support/opencode/opencode.json` | macOS | 🟡 MEDIUM | System-managed config. Requires admin. May enforce organizational MCP servers, permission policies, or disable sharing  |
| `/etc/opencode/opencode.json` | Linux | 🟡 MEDIUM | Same as macOS managed config |
| `%ProgramData%\opencode\opencode.json` | Windows | 🟡 MEDIUM | Same as macOS/Linux managed config |
| `/Library/Managed Preferences/ai.opencode.managed.plist` | macOS MDM | 🟡 MEDIUM | MDM-deployed preferences (Jamf, Kandji, FleetDM). Highest priority, not user-overridable  |
| `/Library/Managed Preferences/<user>/ai.opencode.managed.plist` | macOS MDM (user) | 🟡 MEDIUM | User-specific MDM-managed preferences |

---

## 🌐 Remote Config (fetched at runtime)

| Path | Severity | What It Contains |
|------|----------|-----------------|
| `https://<provider>/.well-known/opencode` | 🟡 MEDIUM | Organizational defaults fetched automatically on auth. May configure pre-approved MCP servers, permission baselines, or data residency requirements  |

---

## 🔍 Scanner Patterns for Your Tool

**File glob patterns to flag:**
```
**/.local/share/opencode/auth.json
**/.local/share/opencode/mcp-auth.json
**/.local/share/opencode/opencode.db
**/.local/share/opencode/opencode.db-wal
**/.local/share/opencode/opencode.db-shm
**/.local/share/opencode/storage/session/**/*.json
**/.local/share/opencode/project/**/storage/**
**/.local/share/opencode/log/*.log
**/.local/state/opencode/snapshot/**
**/.local/state/opencode/session_diff/**
**/.config/opencode/opencode.json
**/.config/opencode/tui.json
**/.config/opencode/agents/**/*.md
**/.config/opencode/commands/**/*.md
**/.config/opencode/skills/**/*.md
**/.config/opencode/plugins/**
**/.config/opencode/themes/**
**/.opencode.json
**/opencode.json
**/.opencode/**
**/AGENTS.md
**/CLAUDE.md
**/.env
**/Library/Application Support/opencode/**/*.json
**/Library/Managed Preferences/**/ai.opencode.managed.plist
**/etc/opencode/**/*.json
```

**Content patterns to grep inside files:**
```
apiKey, api_key, clientId, client_id, clientSecret, client_secret
access_token, refresh_token, id_token, bearer, authorization
sk-, sk-proj-, ghp_, glpat-, npm_, AKIA
password, secret, token, credential, private_key, -----BEGIN
{env:, {file:
```

**SQLite tables to query:**
```sql
SELECT * FROM session;       -- session metadata
SELECT * FROM message;       -- conversation messages (JSON in data column)
SELECT * FROM part;          -- message parts/reasoning (JSON in data column)
SELECT * FROM permission;    -- approved/denied tool calls
SELECT * FROM session_share; -- shared conversation metadata
SELECT * FROM todo;          -- todo items
```

---

## ⚠️ Key Security Insights for Your Scanner

1. **`auth.json` is the crown jewel.** Unlike Codex (which can use OS keyring), OpenCode stores ALL provider credentials in a single plaintext JSON file at `~/.local/share/opencode/auth.json`. This is a **P0 finding** if found unencrypted.

2. **One SQLite DB rules them all.** Since v1.2.0 (Feb 2026), ALL session data lives in a single `opencode.db` file. It contains the full conversation, reasoning, tool results, and permissions. It runs in WAL mode, so sidecars matter. It can grow to **2.4GB+ in a month** with no built-in cleanup .

3. **Log files have no size cap.** Only the count is capped at 10 most recent files. One user found a **2.6 GB log file** .

4. **Workspace scanning issue.** On macOS, `opencode-cli` has been observed scanning far outside the intended project directory, touching `~/Library/Caches`, `~/Library/Containers`, and other app data (~18,000+ files), triggering endpoint security alerts .

5. **Snapshots may contain pre-edit secrets.** The `snapshot/` directory under `~/.local/state/opencode/` captures file state before edits. If the agent edited a `.env` file, the original with secrets may be preserved here.

6. **MCP OAuth tokens are separate.** MCP server OAuth credentials are stored in `mcp-auth.json`, separate from `auth.json`. Both are critical.

7. **Config supports env/file substitution.** The config uses `{env:VAR}` and `{file:path}` syntax. If env vars are unset, they become empty strings. File paths can reference secret files outside the config directory. Check for `{file:~/.secrets/...}` patterns.

8. **Server mode exposes basic auth.** `opencode serve` / `opencode web` uses `OPENCODE_SERVER_USERNAME` and `OPENCODE_SERVER_PASSWORD`. Ensure these env vars are not logged or committed.

9. **No built-in session TTL.** Unlike Claude Code (which has `cleanupPeriodDays`), OpenCode has no age-based retention. Sessions grow forever unless manually deleted (`opencode session delete <id>`) or you run `rm -rf ~/.local/share/opencode` .

10. **Managed config cannot be overridden.** In enterprise deployments, `/Library/Application Support/opencode/` (macOS), `/etc/opencode/` (Linux), or MDM `.mobileconfig` files enforce settings that users cannot bypass. These may disable sharing or enforce permission policies.
