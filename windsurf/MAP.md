## 🔴 CRITICAL — Credentials & Secrets

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **OS Keyring / Credential Store** | Codeium/Windsurf account tokens and session cookies  | **Primary secure storage.** Windsurf is a VS Code fork and uses Electron's `safeStorage` API (AES-128-CBC), delegating to macOS Keychain, Windows Credential Manager, or Linux libsecret. Search for "Codeium", "Windsurf", "Cascade", or "Code Safe Storage" entries. |
| **`~/.codeium/windsurf/config.json`** | Codeium config — may cache API keys or auth tokens  | May contain cached authentication data. Codeium's centralized backend handles most auth, but local config can hold tokens. |
| **`~/.codeium/windsurf/auth.json`** | Authentication data file | OAuth/access tokens if cached locally. |
| **`~/.codeium/windsurf/credentials.json`** | Credentials file | Plaintext credential exposure risk. |

> **Scanner tip:** Unlike Cline (which has a plaintext `secrets.json` in standalone mode), Windsurf primarily uses the OS keyring. However, always check `~/.codeium/windsurf/` for any JSON files containing cached credentials.

---

## 🟠 HIGH — Conversation History & Transcripts

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`<os_data_dir>/Windsurf/User/globalStorage/<extension_id>/`** | VS Code-style globalStorage with SQLite databases and JSON blobs  | **COMPLETE CONVERSATION RECORD.** Each conversation is stored as a sequence of turns: user messages, model responses, tool calls (file reads, edits, terminal runs), and resulting diffs. If the agent ever read a `.env` file, that value is now in the DB. Files are locked while Windsurf is running. |
| **`~/.codeium/windsurf/cascade/`** | Cascade cache folder — conversation history and session data  | Complete conversation records. Deleting this folder removes all history. Can grow large and cause IDE startup failures ("windsurf failed to start"). |
| **`<os_state_dir>/Windsurf/User/globalStorage/state.vscdb`** | VS Code globalState SQLite database  | Encrypted with Electron's `safeStorage` (AES-128-CBC). **However, research shows this is vulnerable to malicious extensions** — any extension can access other extensions' secrets due to lack of sandboxing. The encryption key is in the OS keychain ("Code Safe Storage" on macOS). |

> **Scanner tip:** Windsurf is a VS Code fork, so storage follows VS Code conventions. The `globalStorage` directory is the main target for conversation data. Always check `~/.codeium/windsurf/cascade/` as well — this is where the bulk of conversation cache lives.

---

## 🟡 MEDIUM — Config, MCP, Rules, Memories

### Config Files

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.codeium/windsurf/mcp_config.json`** | MCP server configuration  | **PLAINTEXT JSON.** May contain `DATABASE_URL`, API keys for MCP services, internal SSE endpoint URLs, and `alwaysAllow` tool lists. If committed to Git, secrets leak . |
| **`~/.codeium/windsurf/settings.json`** | Windsurf user settings | May contain custom model endpoints or proxy configurations. |
| **`<os_config_dir>/Windsurf/User/settings.json`** | VS Code-style user settings for the IDE | May contain paths to sensitive tools or custom configurations. |

### Memories & Rules

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.codeium/windsurf/memories/`** | Auto-generated Cascade memories  | Workspace-local, not version-controlled, not shareable. Contains learned project context, conventions, and preferences. May contain ephemeral facts about staging environments or internal URLs. |
| **`~/.codeium/windsurf/memories/global_rules.md`** | Global rules applied across all workspaces (6000 char limit)  | May contain organization-specific conventions, internal URLs, or security policies. |
| **`~/.codeium/windsurf/workflows/`** | Global workflow definitions (manual slash-command runbooks)  | May contain internal procedures, CI/CD references, or deployment commands. |
| **`~/.codeium/windsurf/skills/`** | Global skills directory (multi-step procedures with supporting files)  | May contain internal tech stack, proprietary patterns, or framework versions. |

### Enterprise System Rules (read-only)

| Path | Platform | What It Contains |
|------|----------|-----------------|
| `/Library/Application Support/Devin/rules/*.md` | macOS | Enterprise system-level rules  |
| `/Library/Application Support/Windsurf/rules/*.md` | macOS | Legacy system rules |
| `/etc/devin/rules/*.md` | Linux | Enterprise system rules  |
| `/etc/windsurf/rules/*.md` | Linux | Legacy system rules |
| `C:\ProgramData\Devin\rules\*.md` | Windows | Enterprise system rules |
| `C:\ProgramData\Windsurf\rules\*.md` | Windows | Legacy system rules |

---

## 🟢 LOW — Cache, Temp, Logs

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.codeium/windsurf/cache/`** | Cached data, downloaded assets, index data | May contain transient copies of sensitive data. |
| **`<os_tmpdir>/.windsurf/`** | Project-level temp/cache directory | May contain transient sensitive data during active sessions. |
| **`<os_logs_dir>/Windsurf/`** | Application logs, error logs, crash reports | May contain error messages with paths or operational metadata. |

---

## 📁 Project-Level Locations (scan these too)

| Path | Severity | What It Contains |
|------|----------|-----------------|
| `./.windsurfrules` | 🟡 MEDIUM | Legacy single-file project rules. Still read by Cascade  |
| `./.windsurf/rules/` | 🟡 MEDIUM | Legacy workspace rules directory. Markdown files with frontmatter (always_on, glob, model_decision, manual). 12000 char limit per file  |
| `./.devin/rules/` | 🟡 MEDIUM | **PREFERRED** modern workspace rules directory. Same format. Discovery: `.devin/rules/` first, `.windsurf/rules/` as fallback  |
| `./AGENTS.md` | 🟡 MEDIUM | Cross-IDE standard project instructions. Plain markdown, always-on by location  |
| `./.codeiumignore` | 🟡 MEDIUM | Codeium ignore file. Tells Windsurf which files NOT to index. May reveal sensitive files by exclusion  |
| `./.windsurf/` | 🟡 MEDIUM | Project-level Windsurf directory |
| `./.devin/` | 🟡 MEDIUM | Project-level Devin directory (modern) |
| `./.env` | 🟡 MEDIUM | Project environment file. If agent reads it, contents may appear in conversation history |

---

## 🔍 Scanner Patterns for Your Tool

**File glob patterns to flag:**
```
# Credentials
**/.codeium/windsurf/config.json
**/.codeium/windsurf/auth.json
**/.codeium/windsurf/credentials.json

# MCP Config (PLAINTEXT - HIGH RISK)
**/.codeium/windsurf/mcp_config.json
**/.codeium/windsurf/settings.json

# Conversation History
**/.codeium/windsurf/cascade/**
**/Windsurf/User/globalStorage/**
**/Application Support/Windsurf/User/globalStorage/**
**/.config/Windsurf/User/globalStorage/**
**/Windsurf/User/globalStorage/state.vscdb

# Memories & Rules
**/.codeium/windsurf/memories/**/*.md
**/.codeium/windsurf/workflows/**/*.md
**/.codeium/windsurf/skills/**/*.md

# System Rules (Enterprise)
/Library/Application Support/Devin/rules/**/*.md
/Library/Application Support/Windsurf/rules/**/*.md
/etc/devin/rules/**/*.md
/etc/windsurf/rules/**/*.md
C:/ProgramData/Devin/rules/**/*.md
C:/ProgramData/Windsurf/rules/**/*.md

# Cache & Temp
**/.codeium/windsurf/cache/**
**/tmp/.windsurf/**
**/temp/.windsurf/**

# Project Level
**/.windsurfrules
**/.windsurf/rules/**/*.md
**/.devin/rules/**/*.md
**/AGENTS.md
**/.codeiumignore
**/.windsurf/**
**/.devin/**
**/.env
```

**Content patterns to grep:**
```
apiKey, api_key, clientId, client_secret, access_token, refresh_token
bearer, authorization, sk-, sk-proj-, ghp_, glpat-, npm_, AKIA
password, secret, token, credential, private_key, -----BEGIN
DATABASE_URL, OPENAI_API_KEY, ANTHROPIC_API_KEY, JENTIC_AGENT_API_KEY
aws_access_key_id, aws_secret_access_key
```

**OS keyring entries to check:**
```
Codeium, Windsurf, Cascade, "Code Safe Storage"
```

**SQLite query for state.vscdb:**
```sql
SELECT key, value FROM ItemTable 
WHERE key LIKE '%codeium%' OR key LIKE '%windsurf%' OR key LIKE '%cascade%';
```

---

## ⚠️ Key Security Insights for Your Scanner

1. **VS Code fork = VS Code storage model.** Windsurf inherits VS Code's `globalStorage` and `state.vscdb` SQLite database. The `state.vscdb` is encrypted with Electron's `safeStorage` (AES-128-CBC), but research shows this is **vulnerable to malicious extensions** — any extension can read other extensions' secrets due to lack of sandboxing .

2. **`mcp_config.json` is PLAINTEXT.** Unlike the OS-keyring-backed credentials, MCP server configs live in `~/.codeium/windsurf/mcp_config.json` as **unencrypted JSON**. This often contains `DATABASE_URL`, API keys, and tokens in `env` blocks. A P0 finding if it contains hardcoded secrets .

3. **Cascade cache can grow until it breaks.** The `~/.codeium/windsurf/cascade/` folder stores all conversation history. It can grow so large that Windsurf fails to start with "windsurf failed to start". Users delete this folder to fix the issue, but this **destroys all conversation history** with no recovery .

4. **No automatic cleanup.** Unlike Claude Code (which has `cleanupPeriodDays`), Windsurf has no documented automatic conversation cleanup. History persists until manually deleted or the cache is cleared.

5. **Memories are local-only and not version-controlled.** Memories under `~/.codeium/windsurf/memories/` are personal to each developer, workspace-scoped, and never committed to git. They are good for ephemeral facts but should not hold team standards .

6. **Rules CAN be version-controlled.** Workspace rules in `.devin/rules/` or `.windsurf/rules/` live in the project repo and can be shared across teams. This is the recommended approach for durable team standards .

7. **Enterprise system rules are read-only.** Organizations can enforce system-level rules via `/Library/Application Support/Devin/rules/` (macOS), `/etc/devin/rules/` (Linux), or `C:\ProgramData\Devin\rules\` (Windows). These appear with a "System" label in the UI and cannot be overridden by users .

8. **Hierarchical discovery expands scope.** Rules and `AGENTS.md` are discovered not just in the current directory but also in parent directories up to the git root, and in subdirectories (max 200). Multiple workspace folders are deduplicated. A single rule in a parent directory can affect all subprojects .

9. **Character limits silently truncate.** Global rules are capped at 6000 characters. Workspace rule files at 12000 characters per file. Exceeding these limits silently loses the bottom of the file's content .

10. **Prompt injection via filenames.** Malicious filenames can manipulate Cascade's behavior. Security rules with explicit `NEVER` flags should be used for dangerous operations .

11. **Zero data retention is default for enterprise.** Zero data retention is the default for team and enterprise tiers. Features that store code artifacts require explicit opt-in .

12. **Self-hosted option exists.** Windsurf markets a self-hosted deployment for air-gapped environments with customer-owned LLM endpoints (e.g., AWS Bedrock GovCloud). This is separate from the cloud offering .

---
