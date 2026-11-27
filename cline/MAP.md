## 🔴 CRITICAL — Credentials & Secrets

Cline has **two completely different credential storage models** depending on how it's running. This is the most important distinction for your scanner.

### VS Code Extension Mode (Secure)
| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **OS Keyring / VS Code SecretStorage** | All API keys and OAuth tokens encrypted by OS-native keychain   | **Primary secure storage.** Delegates to macOS Keychain, Windows Credential Manager, or Linux Libsecret. Keys include: `apiKey`, `clineApiKey`, `openRouterApiKey`, `awsAccessKey`/`awsSecretKey`, `openAiApiKey`, `geminiApiKey`, `deepSeekApiKey`, `mcpOAuthSecrets`, `openai-codex-oauth-credentials`, and 30+ more provider keys . Not filesystem-accessible without OS-level compromise. |

### Standalone / CLI Mode (INSECURE)
| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.cline/data/secrets.json`** | **PLAIN TEXT JSON** with ALL API keys and credentials  | **MAJOR SECURITY GAP.** When running outside VS Code (CLI mode), Cline stores everything in an **unencrypted plain JSON file**. This is a **P0 finding** — full account compromise for ALL providers if exfiltrated. |
| **`~/.qwen/oauth_creds.json`** | Qwen Code OAuth credentials  | Qwen account compromise. Written by Cline when using the Qwen provider. |

> **Scanner tip:** ALWAYS check for `~/.cline/data/secrets.json` — this is the single most dangerous file in Cline's entire footprint. Even if the user primarily uses VS Code mode, the CLI may have been used once and left this file behind.

---

## 🟠 HIGH — Conversation History & Checkpoints

### Task History (VS Code Extension Mode)
| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`<globalStorage>/tasks/{taskId}/`** | Per-task conversation folders. Each task gets a timestamped directory with 4-5 JSON files  | **COMPLETE CONVERSATION RECORD.** Files include: `api_conversation_history.json` (raw LLM exchange with tool calls/results), `ui_messages.json` (what was shown in the panel — say/ask events), `task_metadata.json` (files touched, model usage, environment), `context_history.json` (optimized context tracking), `settings.json` (per-task settings snapshot). Contains private code, file paths, shell commands, tool outputs, and reasoning. If the agent ever read a `.env` file, that value is now in these JSONs . |
| **`<globalStorage>/state/taskHistory.json`** | Global task history index  | Metadata about all tasks — may reveal project names, task counts, token usage, and costs. |

> **Scanner tip:** Cline is **local-first** — nothing syncs to the cloud unless manually copied . Task folders can be deleted automatically after 1 day in some versions (bug). Favorited tasks are protected .

### Checkpoints (Shadow Git Repositories)
| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`<globalStorage>/checkpoints/{cwdHash}/.git/`** | Shadow Git repositories for checkpointing   | **COMPLETE WORKSPACE SNAPSHOTS** at each checkpoint. Cline commits the entire workspace state after every tool use. This includes **untracked and `.gitignored` files** . If Cline edited a `.env` file, the original with secrets may be preserved here. The shadow repo is **completely separate** from the user's main Git repo and persists even if the user deletes `.git` . |

> **Scanner tip:** The `{cwdHash}` is derived from the workspace path. One shadow repo per workspace. These repos can grow large and contain the full history of every file touched by Cline.

---

## 🟡 MEDIUM — Config, Rules, Skills, MCP

### VS Code Extension Config
| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`<globalStorage>/settings/cline_mcp_settings.json`** | MCP server configuration  | May contain database connection strings (`DATABASE_URL`), API keys for MCP services in `env` blocks, internal SSE endpoint URLs, and `alwaysAllow` tool lists that weaken security . |
| **`<globalStorage>/settings/global-settings.json`** | General preferences, system prompts, themes | May contain custom system prompts with internal instructions or URLs. |
| **`<globalStorage>/settings/providers.json`** | Active LLM settings and API endpoints | May contain custom base URLs, proxy endpoints, or model configs that reveal infrastructure. |
| **`<globalStorage>/cache/remote_config_{orgId}.json`** | Remote organizational config cache  | May reveal organizational MCP servers, permission policies, or data residency settings. |
| **`<globalStorage>/cache/mcp_marketplace_catalog.json`** | MCP marketplace cache | Low risk. May reveal which MCP servers were browsed. |

### Standalone Config
| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.cline/endpoints.json`** | On-premise/self-hosted endpoint configuration  | May reveal internal infrastructure, self-hosted model endpoints, or proxy configurations. |
| **`~/.cline/data/globalState.json`** | Standalone global state | Same data as VS Code globalState but in plain JSON. |
| **`~/.cline/data/workspaceState.json`** | Standalone workspace state | Project-specific configuration in plain JSON. |

### Global Rules, Skills, Workflows, Hooks
| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/Documents/Cline/Rules/`** | Global rules applied to all projects  | May contain organization-specific conventions, internal URLs, or security policies. |
| **`~/Documents/Cline/Workflows/`** | Global workflow definitions  | May contain internal workflows, CI/CD references, or deployment procedures. |
| **`~/Documents/Cline/MCP/`** | Custom MCP server files  | May contain custom MCP server code with hardcoded credentials or internal endpoints. |
| **`~/Documents/Cline/Hooks/`** | Global hook scripts  | Hooks execute arbitrary code. 30-second timeout and 1MB output limit apply. |
| **`~/.cline/skills/`** | Global skills directory  | May reveal internal tech stack, proprietary patterns, or framework versions. |

---

## 🟢 LOW — Diagnostics, Caches, Temp, Browser

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`<vscode_user_data>/globalStorage/state.vscdb`** | VS Code's SQLite DB for globalState  | Cline stores non-sensitive metadata here (provider selection, custom prompts, temperature, auto-approval settings, task history metadata). Query for keys starting with `cline.`. |
| **`<os.tmpdir()>/cline/`** | Temp files: system prompts, temp images, remote file viewing  | May contain transient sensitive data. System prompts may reveal custom instructions. |
| **`<os.tmpdir()>/chrome-debug-profile/`** | Chrome debug user data for browser automation  | May contain browser cookies, session data, cached pages from automated browsing. |
| **`<os.tmpdir()>/cline_recording_*.webm`** | Audio recordings from voice input  | May contain voice recordings of sensitive prompts. |
| **`<globalStorage>/puppeteer/`** | Downloaded Chromium binary (~150MB)  | External executable. Verify integrity. |
| **`~/.oca/config.json`** | Oracle Cloud AI provider config (read-only)  | External config. May contain Oracle Cloud credentials. |

---

## 📁 Project-Level Locations (scan these too)

| Path | Severity | What It Contains |
|------|----------|-----------------|
| `./.clinerules` | 🟡 MEDIUM | Project rules file or directory. Cline reads this every session. May contain architecture, commands, safety rules  |
| `./.clinerules/` | 🟡 MEDIUM | Rules directory with subdirs for skills, workflows, hooks |
| `./.cline/skills/` | 🟡 MEDIUM | Project-specific skills |
| `./.claude/skills/` | 🟡 MEDIUM | Claude Code compatibility skills (legacy) |
| `./.cursorrules` | 🟡 MEDIUM | Cursor rules (auto-imported for cross-tool compatibility) |
| `./.cursor/rules/` | 🟡 MEDIUM | Cursor rules directory (auto-imported) |
| `./.windsurfrules` | 🟡 MEDIUM | Windsurf rules (auto-imported) |
| `./AGENTS.md` | 🟡 MEDIUM | Cross-IDE standard instructions (auto-imported) |
| `./.clineignore` | 🟡 MEDIUM | Gitignore-style file access restrictions. May reveal what's considered sensitive by what's excluded |

---

## 🔍 Scanner Patterns for Your Tool

**File glob patterns to flag:**
```python
# VS Code Extension mode
"**/globalStorage/saoudrizwan.claude-dev/tasks/**/api_conversation_history.json"
"**/globalStorage/saoudrizwan.claude-dev/tasks/**/ui_messages.json"
"**/globalStorage/saoudrizwan.claude-dev/tasks/**/task_metadata.json"
"**/globalStorage/saoudrizwan.claude-dev/tasks/**/context_history.json"
"**/globalStorage/saoudrizwan.claude-dev/state/taskHistory.json"
"**/globalStorage/saoudrizwan.claude-dev/settings/cline_mcp_settings.json"
"**/globalStorage/saoudrizwan.claude-dev/settings/global-settings.json"
"**/globalStorage/saoudrizwan.claude-dev/settings/providers.json"
"**/globalStorage/saoudrizwan.claude-dev/cache/remote_config_*.json"
"**/globalStorage/saoudrizwan.claude-dev/checkpoints/**/.git/**"
"**/globalStorage/saoudrizwan.claude-dev/puppeteer/**"
"**/globalStorage/state.vscdb"

# Standalone CLI mode (CRITICAL)
"**/.cline/data/secrets.json"
"**/.cline/data/globalState.json"
"**/.cline/data/workspaceState.json"
"**/.cline/endpoints.json"

# Documents & Global
"**/Documents/Cline/Rules/**/*.md"
"**/Documents/Cline/Workflows/**/*.md"
"**/Documents/Cline/MCP/**/*"
"**/Documents/Cline/Hooks/**/*"
"**/.cline/skills/**/*.md"

# External credentials
"**/.qwen/oauth_creds.json"
"**/.oca/config.json"

# Temp files
"**/tmp/cline/**"
"**/temp/cline/**"
"**/tmp/chrome-debug-profile/**"
"**/cline_recording_*.webm"

# Project level
"**/.clinerules"
"**/.clinerules/**"
"**/.cline/skills/**"
"**/.claude/skills/**"
"**/.cursorrules"
"**/.cursor/rules/**"
"**/.windsurfrules"
"**/AGENTS.md"
"**/.clineignore"
```

**Content patterns to grep:**
```
apiKey, api_key, clientId, client_secret, access_token, refresh_token
bearer, authorization, sk-, sk-proj-, ghp_, glpat-, npm_, AKIA
password, secret, token, credential, private_key, -----BEGIN
DATABASE_URL, OPENAI_API_KEY, ANTROPIC_API_KEY
aws_access_key_id, aws_secret_access_key
```

**OS keyring entries to check:**
```
cline, saoudrizwan.claude-dev, claude-dev
```

**SQLite query for VS Code globalState:**
```sql
SELECT key, value FROM ItemTable WHERE key LIKE 'cline.%';
```

---

## ⚠️ Key Security Insights for Your Scanner

1. **Dual-mode storage is the #1 gotcha.** Cline in VS Code stores credentials securely in the OS keyring. Cline in CLI mode stores them in **plaintext JSON** at `~/.cline/data/secrets.json`. A user may have both. Always check for the standalone file even if they primarily use VS Code .

2. **Shadow git repos are a secret time capsule.** Checkpoints capture the **entire workspace** including `.gitignored` files. If a `.env` file existed when a checkpoint was made, it's preserved in `<globalStorage>/checkpoints/{cwdHash}/.git/` forever — even if the user later deleted the file or their `.git` directory .

3. **No sandboxing whatsoever.** Cline runs with full privileges of the VS Code process. All shell commands, file operations, and browser automation are unrestricted .

4. **gRPC server is insecure in standalone mode.** The ProtoBus server uses `grpc.ServerCredentials.createInsecure()` on port 26040 .

5. **Task history can be silently deleted.** Some versions auto-delete conversations older than 1 day. Corrupted JSON files can trigger mass deletion of history folders on restart  .

6. **MCP configs may contain secrets in plaintext.** The `cline_mcp_settings.json` file stores MCP server environment variables, which often include `DATABASE_URL`, API keys, and tokens. This file is NOT encrypted .

7. **Clipboard is accessed.** Cline reads/writes the clipboard as a fallback for terminal output capture. Sensitive clipboard contents may be exposed .

8. **Cross-tool compatibility means more files to scan.** Cline auto-reads `.cursorrules`, `.windsurfrules`, and `AGENTS.md` even if the user doesn't use those tools. These files may exist and contain sensitive project instructions.

9. **Machine fingerprinting.** Cline uses `node-machine-id` to read hardware serial numbers for tracking .

10. **Browser automation downloads Chromium.** Cline downloads and manages its own Chromium binary (~150MB) with remote debugging on port 9222, using a separate `chrome-debug-profile` .
