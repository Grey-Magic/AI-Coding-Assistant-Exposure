# Claude Code exposure detection

> Claude Code deep dive. See the repository [README](README.md) for all
> supported tools and the general quick start.

Quick start (run from the repository root; use `-config` + `-t`
together because nuclei does not auto-load the template dir from
`-config` alone):

    nuclei -config claude/claude-md-exposure.yaml \
           -t claude/ \
           -u https://target.example.com

All Claude-Code detection lives in `claude/`
(11 templates + 13 configs in one folder). Per-scenario:

    claude/claude-md-exposure.yaml
        → claude/exposure-claude-md-instructions.yaml
        tags:   claude-md
        severity: critical

    claude/claude-hooks-rce-exposure.yaml
        → claude/exposure-claude-hooks-rce-footgun.yaml
        tags:   claude-hooks, rce-footgun
        severity: critical
        CVE-2025-59536 / CVE-2026-21852 fingerprint

    claude/claude-skills-commands-rules-exposure.yaml
        → claude/exposure-claude-skills-commands-rules.yaml
        tags:   claude-skills, claude-commands, claude-rules
        severity: medium (extractors can upgrade to high on
                  allowed-tools / endpoint matches)

    claude/claude-json-config-exposure.yaml
        → claude/exposure-claude-json-config.yaml
        tags:   claude-json
        severity: critical (plaintext OAuth + MCP + state)

    claude/claude-transcripts-memory-exposure.yaml
        → claude/exposure-claude-transcripts-memory.yaml
        tags:   claude-transcripts, claude-memory
        severity: critical (plaintext .jsonl transcripts,
                  auto-memory)

    claude/claude-userscope-tree-exposure.yaml
        → claude/exposure-claude-userscope-tree.yaml
        tags:   claude-userscope
        severity: critical (now includes ~/.claude/plugins/
                  installed cache + known_marketplaces.json,
                  backups/, remote-settings.json,
                  shell-snapshots/, keybindings.json,
                  usage-data/)
        covers ~/.claude/{CLAUDE.md, settings.json, skills/,
                agents/, rules/, commands/, plugins/,
                backups/, ...}

    claude/claude-workflows-plugins-agent-memory-exposure.yaml
        → claude/exposure-claude-workflows-plugins-agent-memory.yaml
        tags:   claude-workflows, claude-plugins,
                claude-output-styles, claude-agent-memory
        severity: high
        covers .claude/workflows/*.js (executable JS),
                .claude/plugins/**, .claude/output-styles/*.md,
                .claude/agent-memory/<n>/,
                .claude/.skill-manifests/, .worktreeinclude

    claude/claude-cli-data-exposure.yaml
        → claude/exposure-claude-cli-data.yaml
        tags:   claude-history, claude-file-history,
                claude-plans, claude-debug, claude-tool-results
        severity: high
        covers ~/.claude/history.jsonl, file-history/ (pre-edit
                snapshots — secrets removed from live tree!),
                plans/, debug/, stats-cache.json,
                paste-cache/, uploads/, sessions/,
                tool-results/, usage-data/, tasks/

    claude/claude-plugin-marketplaces-exposure.yaml (NEW)
        → claude/exposure-claude-plugin-marketplaces.yaml
        tags:   claude-plugins, claude-marketplace
        severity: high
        covers .claude-plugin/plugin.json, .claude-plugins/
                marketplace.json (plugin catalog at repo root),
                ~/.claude/plugins/ (installed plugin cache +
                known_marketplaces.json)

    claude/claude-agent-ipc-exposure.yaml (NEW)
        → claude/exposure-claude-agent-ipc.yaml
        tags:   claude-agents, claude-swarm, claude-ipc,
                claude-todos, claude-coordinator
        severity: high (mailbox reveals in-flight agent tasks)
        covers ~/.claude/work/ipc/ (subagent mailbox),
                ~/.claude/work/agent-teams/,
                ~/.claude/work/coordinator/,
                ~/.claude/todos/, ~/.claude/usage-data/

    claude/claude-auxiliary-config-exposure.yaml (NEW)
        → claude/exposure-claude-auxiliary-config.yaml
        tags:   claude-lsp, claude-monitors, claude-themes,
                claude-plugin, claude-managed
        severity: medium
        covers .claude/.lsp.json, .claude/monitors/,
                .claude/themes/, .claude-plugin/plugin.json
                (when at plugin root), managed-settings.json
                (enterprise policy)

    claude/claude-exposure-all.yaml
        → claude/exposure-claude-*.yaml
        tags:   every Claude-Code tag
        loads:  11 Claude-Code templates
        matches against the mock repo: 18 hits

    claude/all-claude-exposure.yaml
        → claude/exposure-claude-*.yaml
        equivalent master config with broader tag set for
        batch/scheduled scans

Tag taxonomy (Claude-Code tags only):

    claude, claude-code          → Claude Code in general
    claude-md                    → CLAUDE.md / CLAUDE.local.md
    claude-hooks                 → .claude/settings.json hooks block
    claude-skills                → .claude/skills/<n>/SKILL.md
    claude-commands              → .claude/commands/*.md
    claude-rules                 → .claude/rules/*.md
    claude-json                  → .claude.json / claude.json
    claude-transcripts           → ~/.claude/projects/*.jsonl
    claude-memory                → ~/.claude/projects/*/memory/
    claude-userscope             → ~/.claude/ tree
    claude-workflows             → .claude/workflows/*.js
    claude-plugins               → .claude/plugins/** + ~/.claude/plugins/
    claude-marketplace           → .claude-plugins/, .claude-plugin/
    claude-output-styles         → .claude/output-styles/*.md
    claude-agent-memory          → .claude/agent-memory/
    claude-history               → ~/.claude/history.jsonl
    claude-file-history          → ~/.claude/file-history/
    claude-plans                 → ~/.claude/plans/
    claude-debug                 → ~/.claude/debug/
    claude-tool-results          → ~/.claude/tool-results/
    claude-agents                → subagent definitions / IPC
    claude-swarm                 → multi-agent swarm state
    claude-ipc                   → ~/.claude/work/ipc/ mailbox
    claude-todos                 → ~/.claude/todos/
    claude-coordinator           → ~/.claude/work/coordinator/
    claude-lsp                   → .claude/.lsp.json
    claude-monitors              → .claude/monitors/
    claude-themes                → .claude/themes/
    claude-managed               → managed-settings.json
    rce-footgun                  → RCE-on-open fingerprint
    info-leak                    → unauthenticated disclosure
    exposure                     → generic exposure category

Layout:

    ./
    ├── claude/                                       ← everything Claude-Code
    │   ├── claude-md-exposure.yaml                   (config)
    │   ├── claude-hooks-rce-exposure.yaml            (config)
    │   ├── claude-skills-commands-rules-exposure.yaml (config)
    │   ├── claude-json-config-exposure.yaml          (config)
    │   ├── claude-transcripts-memory-exposure.yaml   (config)
    │   ├── claude-userscope-tree-exposure.yaml       (config)
    │   ├── claude-workflows-plugins-agent-memory-exposure.yaml  (config)
    │   ├── claude-cli-data-exposure.yaml             (config)
    │   ├── claude-plugin-marketplaces-exposure.yaml  (config) ⭐ NEW
    │   ├── claude-agent-ipc-exposure.yaml            (config) ⭐ NEW
    │   ├── claude-auxiliary-config-exposure.yaml     (config) ⭐ NEW
    │   ├── claude-exposure-all.yaml                  (config, master)
    │   ├── all-claude-exposure.yaml                  (config, master)
    │   ├── exposure-claude-md-instructions.yaml      (template)
    │   ├── exposure-claude-hooks-rce-footgun.yaml    (template)
    │   ├── exposure-claude-skills-commands-rules.yaml (template)
    │   ├── exposure-claude-json-config.yaml          (template)
    │   ├── exposure-claude-transcripts-memory.yaml   (template)
    │   ├── exposure-claude-userscope-tree.yaml       (template)
    │   ├── exposure-claude-workflows-plugins-agent-memory.yaml  (template)
    │   ├── exposure-claude-cli-data.yaml             (template)
    │   ├── exposure-claude-plugin-marketplaces.yaml  (template) ⭐ NEW
    │   ├── exposure-claude-agent-ipc.yaml            (template) ⭐ NEW
    │   └── exposure-claude-auxiliary-config.yaml     (template) ⭐ NEW
    └── CONFIGS.md                                    (this file)

Regression mock (offline only):

    bash scripts/run-mock-leak.sh
    pkill -9 -f run-mock-leak-server.py

Verified end-to-end against the mock:
- claude-md: critical on /CLAUDE.md
- claude-hooks: 3 critical on /claude/settings.json
  (hook_events, hook_commands, dangerous_commands)
- claude-skills: medium on /claude/skills/
- claude-json: 4 critical on /claude.json (user_id,
  oauth_account, mcp_servers, project_paths)
- claude-transcripts-memory: critical on /claude/projects/
- claude-userscope: critical on /claude/ (was high before
  backups/plugins/ expansion)
- claude-workflows-plugins: high on /claude/workflows/
  (artifact_files: release.js)
- claude-cli-data: 2 high on /claude/history.jsonl
  (prompts: "cat .env","fix login bug"; project_paths)
- claude-plugin-marketplaces: high on /claude-plugin/plugin.json
  (marketplace_name: internal-platform-tools)
- claude-agent-ipc: high on /claude/work/ (IPC mailbox)
- claude-auxiliary-config: 2 medium on /claude-plugin/plugin.json
  (plugin_name: internal-platform-tools, version: 2.3.1)
- claude-exposure-all: 11 templates loaded, 18 matches
- all-claude-exposure: 11 templates loaded, 18 matches

Total coverage of Claude Code's documented file structure:
- Project scope (committed): CLAUDE.md / .claude/CLAUDE.md,
  CLAUDE.local.md, .mcp.json, .worktreeinclude, .claude/settings.json
  + .local, .claude/skills/<n>/SKILL.md, .claude/commands/*.md,
  .claude/rules/*.md, .claude/agents/*.md, .claude/workflows/*.js,
  .claude/output-styles/*.md, .claude/agent-memory/<n>/,
  .claude/plugins/**, .claude/.skill-manifests/, .claude/.lsp.json,
  .claude/monitors/, .claude/themes/, .claude-plugin/plugin.json,
  .claude-plugins/marketplace.json, hooks (via settings.json)
- User scope (~/.claude/): CLAUDE.md, settings.json,
  skills/, commands/, agents/, rules/, projects/<enc>/*.jsonl +
  memory/MEMORY.md + memory/*.md, history.jsonl,
  file-history/, plans/, stats-cache.json, paste-cache/,
  uploads/, sessions/, tasks/, tool-results/, debug/,
  usage-data/, todos/, work/ipc/, work/agent-teams/,
  work/coordinator/, plugins/, plugins/known_marketplaces.json,
  backups/, remote-settings.json, shell-snapshots/,
  keybindings.json
- Cross-cutting: ~/.claude.json (OAuth + MCP + state + project paths)