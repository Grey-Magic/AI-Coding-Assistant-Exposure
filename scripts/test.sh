#!/usr/bin/env bash
# Smoke-test the exposure templates against the local mock leak server.
set -euo pipefail
cd "$(dirname "$0")/.."

command -v nuclei >/dev/null || { echo "nuclei is required" >&2; exit 1; }
command -v python3 >/dev/null || { echo "python3 is required" >&2; exit 1; }

bash scripts/run-mock-leak.sh

cleanup() {
  pkill -9 -f run-mock-leak-server.py 2>/dev/null || true
}
trap cleanup EXIT

for _ in $(seq 1 20); do
  if curl -fsS http://127.0.0.1:18099/ >/dev/null 2>&1; then
    break
  fi
  sleep 0.25
done
curl -fsS http://127.0.0.1:18099/ >/dev/null

fail=0
check() {
  local name="$1"
  local expect="$2"
  shift 2
  local out
  if ! out=$(nuclei "$@" -silent -no-color 2>&1); then
    echo "FAIL $name (nuclei exited non-zero)"
    echo "$out" | tail -20
    fail=1
    return
  fi
  if ! grep -q "$expect" <<<"$out"; then
    echo "FAIL $name (missing $expect)"
    echo "$out" | tail -20
    fail=1
    return
  fi
  echo "PASS $name"
}

check "Claude Code (master)" exposure-claude-md-instructions \
  -config claude/claude-exposure-all.yaml -t claude/ -u http://127.0.0.1:18099
check "OpenAI Codex (master)" exposure-codex-agents-md \
  -config codex/codex-exposure-all.yaml -t codex/ -u http://127.0.0.1:18099
check "Cursor (master)" exposure-cursor-mcp-config \
  -config cursor/cursor-exposure-all.yaml -t cursor/ -u http://127.0.0.1:18099
check "OpenCode (master)" exposure-opencode-state-vscdb \
  -config opencode/opencode-exposure-all.yaml -t opencode/ -u http://127.0.0.1:18099
check "Cline (self-contained)" exposure-cline-credentials \
  -config cline/cline-credentials-exposure.yaml -u http://127.0.0.1:18099
check "Gemini CLI (self-contained)" exposure-gemini-config \
  -config gemini/gemini-config-exposure.yaml -u http://127.0.0.1:18099
check "GitHub Copilot (self-contained)" exposure-copilot-instructions \
  -config copilot/copilot-instructions-exposure.yaml -u http://127.0.0.1:18099
check "Windsurf (self-contained)" exposure-windsurf-mcp \
  -config windsurf/windsurf-mcp-exposure.yaml -u http://127.0.0.1:18099

exit "$fail"
