# AGENTS.md

Nuclei templates plus per-scenario configs for detecting exposed AI-coding-assistant config/state files. One folder per tool; `README.md` is the public entry point.

## Two kinds of YAML

- `exposure-<tool>-<surface>.yaml` — a real Nuclei **template** (`id:`, `info:`, requests, matchers).
- `<tool>-<surface>-exposure.yaml` — a **config** wrapper, in one of two styles:
  - `templates:` list (Cline, Copilot, Gemini, Windsurf) — self-contained; `-config` alone runs it.
  - `template-directory:` + `tags:` (Claude, Codex, Cursor, OpenCode, gemini-cli, github-copilot) — `-config` alone does **not** load the directory. Add `-t <tool-dir>/`.
- `*-exposure-all.yaml` — master config (Claude, Codex, Cursor, OpenCode only).

Config and template names do not always match. Pairing is by tags or explicit `templates:` paths, not filename; e.g. `claude/claude-md-exposure.yaml` drives `exposure-claude-md-instructions.yaml`, and `claude-hooks-rce-exposure.yaml` drives `exposure-claude-hooks-rce-footgun.yaml`.

## Run

Run from the repository root; all paths are relative.

```bash
# directory-style config: -t is required
nuclei -config claude/claude-md-exposure.yaml -t claude/ -u https://target

# self-contained config
nuclei -config cline/cline-credentials-exposure.yaml -u https://target

# master config
nuclei -config opencode/opencode-exposure-all.yaml -t opencode/ -u https://target
```

`-config` alone applies the config's tags to the global Nuclei template set (observed: 1,525 templates), so always scope with `-t`. Use `-t <file>` for one template; `-t <dir>/` loads a folder (config tags still filter).

## Regression harness

```bash
bash scripts/run-mock-leak.sh   # builds /tmp/opencode/web, serves 127.0.0.1:18099
nuclei -config ... -t ... -u http://127.0.0.1:18099
pkill -9 -f run-mock-leak-server.py
```

`scripts/test.sh` automates the same flow and asserts one finding per tool; it is what CI runs. Baselines for the master configs: Claude 11 templates/18 matches, Codex 6/7, Cursor 10/17, OpenCode 6/9. Requires `python3`. User-scope files are mirrored under the web root (`/.claude/...`, `/.config/...`), which is why templates request them via `{{BaseURL}}`.

## Adding coverage

1. Add `exposure-<tool>-<surface>.yaml`, copying the structure of a sibling template.
2. Add the matching `<tool>-<surface>-exposure.yaml`; list it under `templates:` or give it a `tags:` value that intersects the template's `info.tags`.
3. Add any new tag to the tool's master config; masters filter by tags.
4. Add a fixture for the new path to `scripts/run-mock-leak.sh`, then add an assertion to `scripts/test.sh`.
5. Update `README.md` and the tool's `MAP.md` / `COVERAGE-GAP.md`.

## Gotchas

- `template-directory:` / `custom-templates-directory:` are documentation, not honored by Nuclei v3.11.1; `-t` does the loading. The trailing `http:` block does not select templates.
- `CONFIGS.md` is a Claude-only deep dive despite its generic name. `MAP.md` exists for Cline, Gemini CLI, OpenCode, Windsurf; `COVERAGE-GAP.md` for Cursor and OpenCode. Codex, Copilot, Gemini, github-copilot have no map.
- `copilot/` and `gemini/` are the full-coverage folders; `github-copilot/` and `gemini-cli/` are narrow single-scenario duplicates. Claude has two equivalent masters (`claude-exposure-all.yaml`, `all-claude-exposure.yaml`).
- All mock credentials are deliberately fake (`FAKE...`, `sk-ant-...FAKE`). Keep it that way; never commit real tokens or transcripts.
- License is MIT; contributions are accepted under the same license.
