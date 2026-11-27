# AI Coding Assistant Exposure — Nuclei Templates

[![test](https://github.com/Grey-Magic/AI-Coding-Assistant-Exposure/actions/workflows/test.yml/badge.svg)](https://github.com/Grey-Magic/AI-Coding-Assistant-Exposure/actions/workflows/test.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Templates](https://img.shields.io/badge/templates-61-blue.svg)](#supported-tools)

Detect exposed **AI coding assistant configuration, memory, credentials, and session data** before an attacker does.

Nuclei templates for finding publicly reachable **CLAUDE.md**, **.claude/**, **.cursor/**, **.codex/**, **.gemini/**, **.cline/**, **.windsurf/**, **opencode.json**, **AGENTS.md**, **GEMINI.md**, **.github/copilot-instructions.md**, **MCP configs**, **SQLite state DBs**, **auth.json**, and **chat transcripts** on web servers, misconfigured reverse proxies, static-site leaks, and build artifacts.

**61 templates · 10 AI coding tools · 4 severity tiers · MIT licensed**

| Coverage | Count |
|----------|-------|
| Nuclei templates | 61 |
| Per-scenario configs | 58 (62 incl. 4 masters) |
| Tools covered | 10 |
| Critical / High / Medium / Low | 19 / 26 / 15 / 1 |

---

## What it finds

AI coding assistants write a surprising amount of sensitive material to disk:

- **Instruction files** — `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, `.cursorrules`, `.windsurfrules`, `copilot-instructions.md` — curated recon briefs with internal endpoints, schemas, auth flows, and build commands.
- **MCP server configs** — `.cursor/mcp.json`, `.vscode/mcp.json`, `mcp-auth.json` — frequently carry live tokens in `env` blocks.
- **Credentials** — `auth.json`, `secrets.json`, `oauth_creds.json`, `state.vscdb` — plaintext provider API keys and OAuth tokens.
- **Session transcripts & memory** — `opencode.db`, `.claude/projects/*.jsonl`, task histories, shell history — full conversation records including secrets the agent read.
- **Hooks, skills, commands, plugins** — executable code and internal URLs the assistant loads automatically.
- **Snapshots & file history** — pre-edit copies of files (including `.env`) preserved by rewind/checkpoint features.

## Quick start

```bash
# 1. Clone
git clone https://github.com/Grey-Magic/AI-Coding-Assistant-Exposure.git
cd AI-Coding-Assistant-Exposure

# 2. One tool (Claude Code example)
nuclei -config claude/claude-exposure-all.yaml -t claude/ -u https://target.example.com

# 3. Everything at once
for d in claude cline codex copilot cursor gemini opencode windsurf; do
  nuclei -config "$d"/*-exposure-all.yaml -t "$d"/ -u https://target.example.com 2>/dev/null
done
```

> **Why `-config` + `-t`?** A config's `template-directory:` is documentation only — Nuclei does not load it. `-t` selects the templates; the config's `tags:` then filter them. Without `-t`, Nuclei falls back to its global template set (~1,500 templates).

## Supported tools

| Folder | Tool | Templates | Master config | What it detects |
|--------|------|:---------:|---------------|-----------------|
| `claude/` | [Claude Code](https://code.claude.com) | 11 | `claude/claude-exposure-all.yaml` | CLAUDE.md, hooks (CVE-2025-59536 / CVE-2026-21852 fingerprints), skills, commands, rules, `.claude.json`, transcripts, memory, user-scope tree, plugins, agent IPC, CLI data |
| `cursor/` | [Cursor](https://cursor.com) | 10 | `cursor/cursor-exposure-all.yaml` | rules, plugin marketplace, agents/commands, hooks, MCP config, `state.vscdb`, CLI data, worktrees, user-scope skills |
| `copilot/` | [GitHub Copilot](https://github.com/features/copilot) | 7 | — (run with `-t copilot/`) | copilot-instructions.md, agents, prompts, hooks, MCP, credentials, state, system config |
| `cline/` | [Cline](https://cline.bot) | 7 | — (run with `-t cline/`) | rules, workflows, hooks, MCP, `secrets.json`, task history, checkpoints, temp |
| `codex/` | [OpenAI Codex](https://openai.com/codex) | 6 | `codex/codex-exposure-all.yaml` | AGENTS.md chain, config.toml, skills, agents, hooks/rules, auth.json, sessions |
| `gemini/` | [Gemini CLI](https://github.com/google-gemini/gemini-cli) | 6 | — (run with `-t gemini/`) | GEMINI.md, settings, commands, extensions, OAuth creds, data, system config |
| `opencode/` | [OpenCode](https://opencode.ai) | 6 | `opencode/opencode-exposure-all.yaml` | opencode.json, plugins/tools, `opencode.db`, state/cache, app data, cross-tool rules |
| `windsurf/` | [Windsurf](https://windsurf.com) | 6 | — (run with `-t windsurf/`) | rules, memories, MCP config, auth key, cascade history, system rules |
| `gemini-cli/` | Gemini CLI (narrow) | 1 | — | single-scenario config subset |
| `github-copilot/` | Copilot (narrow) | 1 | — | single-scenario instructions subset |

Run any scenario on its own:

```bash
nuclei -config cursor/cursor-mcp-config-exposure.yaml -t cursor/ -u https://target.example.com
nuclei -config cline/cline-credentials-exposure.yaml -u https://target.example.com   # self-contained style
```

## Tags for filtering

Every template carries searchable tags. Filter across the whole repo:

```bash
# All MCP credential exposures
nuclei -tags mcp,credentials -u https://target.example.com

# All credential/secret leaks
nuclei -tags credentials,secrets,api-key,auth -u https://target.example.com

# All instruction-file leaks
nuclei -tags claude-md,AGENTS-md,cursor-rules,windsurf-rules -u https://target.example.com

# All SQLite state DBs
nuclei -tags sqlite,state-vscdb -u https://target.example.com
```

Common tags: `claude`, `cursor`, `codex`, `gemini`, `opencode`, `windsurf`, `cline`, `copilot`, `mcp`, `credentials`, `secrets`, `oauth`, `api-key`, `sqlite`, `state-vscdb`, `chat-history`, `transcripts`, `memory`, `skills`, `agents`, `hooks`, `rce-footgun`, `exposure`, `info-leak`.

## Severity guide

| Severity | Meaning | Examples |
|----------|---------|----------|
| `critical` | Plaintext credentials or full conversation/account takeover | `auth.json`, `secrets.json`, `opencode.db` with `account`/`credential` tables, OAuth tokens |
| `high` | Internal source, executable code, or rich recon material | plugin source, workflows, CLI data, transcripts, project paths |
| `medium` | Instruction files and config with internal references | `CLAUDE.md`, `AGENTS.md`, MCP inventory, rules |
| `low` / `info` | Cosmetic or low-signal config | themes, UI state |

CVSS 3.1 metrics are embedded in every template's `classification` block.

## Regression test

The repo ships a self-contained mock that builds a fake AI-tool-laden web root and scans it — no external target needed:

```bash
bash scripts/test.sh
```

Expected: `PASS` for Claude Code, Codex, Cursor, OpenCode, Cline, Gemini CLI, Copilot, and Windsurf. Requires `python3`, `curl`, and `nuclei` on `PATH`. CI runs this on every push ([.github/workflows/test.yml](.github/workflows/test.yml)).

## Repository layout

```
claude/       cursor/      codex/       copilot/     cline/
gemini/       opencode/    windsurf/    gemini-cli/  github-copilot/
scripts/      run-mock-leak.sh · test.sh · run-mock-leak-server.py
CONFIGS.md    Claude Code deep dive
AGENTS.md     Contributor/agent guide
```

Per-tool deep dives live in `MAP.md` and `COVERAGE-GAP.md` files (Cline, Cursor, Gemini CLI, OpenCode, Windsurf).

## Legal / responsible use

These templates detect **publicly exposed files** — the same files a search engine or an attacker's first request would find. Use them only against:

- infrastructure you own or are authorized to test,
- bug bounty programs where the scope permits it,
- your own deployments, to verify nothing leaks.

Do not use them to access, copy, or exfiltrate data from systems you do not control. If you find exposed credentials, rotate them and report through the owner's security contact.

## Contributing

Issues and PRs welcome — new tools, new surfaces, better matchers. See [AGENTS.md](AGENTS.md) for the template/config conventions and the test workflow. All contributions are under the [MIT License](LICENSE).

## License

MIT — see [LICENSE](LICENSE). Templates may be used, modified, and redistributed freely; attribution appreciated.

## Related

- [Nuclei](https://github.com/projectdiscovery/nuclei) — the scanner these templates run on
- [nuclei-templates](https://github.com/projectdiscovery/nuclei-templates) — upstream template library
- [claudleak](https://github.com/hazcod/claudleak) — GitHub-repo scanner for AI config secrets (complementary, different approach)