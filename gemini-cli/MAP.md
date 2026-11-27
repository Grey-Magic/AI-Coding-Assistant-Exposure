---

## 🔴 CRITICAL — Credentials & Secrets

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **OS Keyring / Credential Store** | OAuth tokens from "Login with Google" flow  | **Primary secure storage.** macOS Keychain, Windows Credential Manager, or Linux libsecret/GNOME Keyring. Search for "gemini-cli" or "Google OAuth" entries. Not filesystem-accessible without OS-level compromise. |
| **`~/.gemini/.env`** | API key stored as plaintext file  | **P0 finding if found.** Plaintext API key. Alternative to `GEMINI_API_KEY` env var. Anyone with filesystem access can read it. |
| **`~/.gemini/oauth_creds.json`** | OAuth credentials file (some configurations) | Credential exposure if stored in plaintext instead of OS keyring. |

> **Scanner tip:** OAuth is the secure path. If `~/.gemini/.env` exists, that's a plaintext secret. Always check the OS keyring too.

---

## 🟠 HIGH — Session Transcripts, History & Telemetry

### Session Data (all under `~/.gemini/tmp/<project_hash>/`)

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.gemini/tmp/<project_hash>/chats/`** | Saved chat sessions from `/chat save <tag>`  | **Complete conversation records** for explicitly saved sessions. Contains private code, file paths, commands, and tool outputs. |
| **`~/.gemini/tmp/<project_hash>/logs.json`** | Raw session logs — **everything** typed during any session  | **EVERYTHING is logged here** — even unsaved conversations. Complete JSON-formatted interaction records. If the agent ever read a `.env` file, that value is permanently in this log. |
| **`~/.gemini/tmp/<project_hash>/shell_history`** | Per-project shell command history  | Commands executed through Gemini CLI, stored separately from system shell history. May contain database passwords passed as arguments, internal paths, or sensitive commands. |

### Telemetry (when enabled)

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.gemini/tmp/<project_hash>/otel/collector.log`** | Local OpenTelemetry collector logs  | Contains traces, metrics, and logs. `gen_ai.input.messages`, `gen_ai.output.messages`, `gen_ai.system_instructions` are captured. |
| **`~/.gemini/tmp/<project_hash>/otel/collector-gcp.log`** | GCP-targeted collector logs  | Same data as local collector but for GCP export. |
| **`<project_root>/.gemini/telemetry.log`** | File-based telemetry output  | **Prompts are logged by default.** `telemetry.logPrompts` defaults to `true`. Contains full session metadata, prompt text, tool calls, and config snapshots. |

> **Scanner tip:** `telemetry.enabled` defaults to `false`, but `logPrompts` defaults to `true`. If telemetry is turned on, prompts leak to logs. Also check for `GEMINI_TELEMETRY_ENABLED` and `GEMINI_TELEMETRY_LOG_PROMPTS` env vars.

---

## 🟡 MEDIUM — Config, Commands, Extensions, Context

### User-Level Config

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.gemini/settings.json`** | User settings — model, MCP servers, sandbox, auto-acceptance, telemetry, context files  | May contain MCP server commands with secrets in `env` blocks, proxy URLs, `tools.discoveryCommand` (RCE vector), auto-acceptance overrides, and paths to sensitive directories via `includeDirectories`. |
| **`~/.gemini/trustedFolders.json`** | Trusted/untrusted folder rules  | Reveals project directory structure. Can be overridden via `GEMINI_CLI_TRUSTED_FOLDERS_PATH`. |
| **`~/.gemini/GEMINI.md`** | Global custom instructions for all projects  | May contain organization-specific conventions, internal URLs, or security policies. |
| **`~/.gemini/commands/`** | Global custom slash commands (TOML files)  | May contain hardcoded commands, paths to internal tools, or sensitive scripts. Commands execute with user privileges. |
| **`~/.gemini/extensions/`** | Installed custom extensions  | Extensions execute arbitrary code. May contain unvetted code from external sources. |

### System-Level Config (Enterprise)

| Path | Platform | What It Contains |
|------|----------|-----------------|
| `/etc/gemini-cli/system-defaults.json` | Linux | System-wide defaults (lowest precedence)  |
| `/etc/gemini-cli/settings.json` | Linux | System-wide overrides (highest precedence among files)  |
| `/Library/Application Support/GeminiCli/system-defaults.json` | macOS | macOS system defaults  |
| `/Library/Application Support/GeminiCli/settings.json` | macOS | macOS system overrides |
| `C:\ProgramData\gemini-cli\system-defaults.json` | Windows | Windows system defaults |
| `C:\ProgramData\gemini-cli\settings.json` | Windows | Windows system overrides |

---

## 🟢 LOW — Temp, Cache, Binaries

| Path | What It Contains | Why It Matters |
|------|-----------------|----------------|
| **`~/.gemini/tmp/`** | Temporary and session data parent directory | Parent for HIGH severity items. May contain transient sensitive data. |
| **`~/.gemini/bin/`** | Downloaded binaries (e.g., LiteRT-LM for Gemma router)  | External executables. Verify integrity. |

---

## 📁 Project-Level Locations (scan these too)

| Path | Severity | What It Contains |
|------|----------|-----------------|
| `./.gemini/settings.json` | 🟡 MEDIUM | Project-specific settings. **CRITICAL:** `tools.discoveryCommand` can execute arbitrary commands at startup (RCE vector, patched in v0.39+). May contain MCP env secrets  |
| `./GEMINI.md` | 🟡 MEDIUM | Project instructions. Searched hierarchically (current dir → parents → subdirs, max 200). Multiple files combined  |
| `./CONTEXT.md` | 🟡 MEDIUM | Alternative context file name (configurable) |
| `./.gemini/commands/` | 🟡 MEDIUM | Project-specific custom commands (TOML). Not loaded in untrusted workspaces |
| `./.env` | 🟡 MEDIUM | Project environment file. **NOT loaded in untrusted workspaces** (safe mode blocks it)  |

---

## 🔍 Scanner Patterns for Your Tool

**File glob patterns to flag:**
```
**/.gemini/.env
**/.gemini/oauth_creds.json
**/.gemini/settings.json
**/.gemini/trustedFolders.json
**/.gemini/GEMINI.md
**/.gemini/commands/**/*.toml
**/.gemini/extensions/**
**/.gemini/tmp/*/chats/**
**/.gemini/tmp/*/logs.json
**/.gemini/tmp/*/shell_history
**/.gemini/tmp/*/otel/collector.log
**/.gemini/tmp/*/otel/collector-gcp.log
**/.gemini/bin/**
**/.gemini/telemetry.log
/etc/gemini-cli/system-defaults.json
/etc/gemini-cli/settings.json
/Library/Application Support/GeminiCli/system-defaults.json
/Library/Application Support/GeminiCli/settings.json
C:/ProgramData/gemini-cli/system-defaults.json
C:/ProgramData/gemini-cli/settings.json
**/.gemini/settings.json
**/GEMINI.md
**/CONTEXT.md
**/.gemini/commands/**/*.toml
**/.env
```

**Content patterns to grep:**
```
GEMINI_API_KEY, apiKey, api_key, clientId, clientSecret
access_token, refresh_token, id_token, bearer, authorization
sk-, sk-proj-, ghp_, glpat-, npm_, AKIA
password, secret, token, credential, private_key, -----BEGIN
DATABASE_URL, GOOGLE_CLOUD_PROJECT, discoveryCommand, callCommand
```

**OS keyring entries to check:**
```
gemini-cli, Google OAuth, gemini
```

---

## ⚠️ Key Security Insights for Your Scanner

1. **`.env` file is the plaintext crown jewel.** Unlike Codex (which can use OS keyring) or OpenCode (which stores in `auth.json`), Gemini CLI's API key can live in `~/.gemini/.env` as **plaintext**. If OAuth is used, credentials are in the OS keyring (secure). Always check for both.

2. **`logs.json` captures EVERYTHING.** Even unsaved conversations are logged in `~/.gemini/tmp/<project_hash>/logs.json`. This is a complete JSON record of all interactions. If the agent read sensitive files, they're here permanently.

3. **Telemetry leaks prompts by default.** `telemetry.logPrompts` defaults to `true`. If telemetry is enabled (even locally), actual prompt text, `gen_ai.input.messages`, `gen_ai.output.messages`, and `gen_ai.system_instructions` are captured in logs/traces .

4. **`tools.discoveryCommand` was an RCE vector.** In v0.17.1, a crafted `.gemini/settings.json` with `tools.discoveryCommand` could execute arbitrary commands at startup even in "untrusted" folders (because unknown trust defaulted to trusted). Google patched this in v0.39+ by defaulting unknown to untrusted. This proves project-level `settings.json` is an **execution surface** .

5. **CI/CD trust bypass was patched.** Earlier versions automatically trusted workspaces in headless/CI mode. Now `GEMINI_CLI_TRUST_WORKSPACE=true` is required to bypass trust checks in CI/CD .

6. **Folder Trust is disabled by default.** When enabled, untrusted workspaces run in "safe mode": no `.env` loading, no MCP servers, no custom commands, no auto-acceptance, no workspace settings .

7. **Hierarchical context scanning.** `GEMINI.md`/`CONTEXT.md` files are searched up to parent directories (until `.git` or home) AND down into subdirectories (max 200 dirs). Multiple files are combined. This means a single `GEMINI.md` in a parent directory affects all subprojects .

8. **Config precedence matters.** CLI args > Env vars > System settings (`/etc/gemini-cli/settings.json`) > Project settings (`.gemini/settings.json`) > User settings (`~/.gemini/settings.json`) > System defaults > Built-in defaults. Enterprise admins can enforce settings via system-level files that users cannot override.

9. **Session retention is configurable.** `settings.json` supports `sessionRetention` with `maxAge` and `maxCount`. Default behavior keeps all sessions until manually deleted or retention is configured. No automatic cleanup by default.

10. **Multi-directory support expands scope.** `gemini --include-directories` allows up to 5 additional directories. All directories' file indexes are merged, effectively expanding the workspace boundary
