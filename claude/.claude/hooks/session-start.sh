#!/usr/bin/env bash
# SessionStart hook — prints the project's current workflow phase + next step
# to stdout so it lands in the agent's session context on every new session.
#
# Wired via .claude/settings.json hooks.SessionStart. Works from the project
# root (the cwd Claude Code uses when launching).

set -uo pipefail

STATE=".ai/workflow/workflow-state.md"
CTX=".ai/workflow/project-context.md"

if [[ ! -f "${STATE}" ]]; then
  # Not a bootstrapped project; nothing to announce.
  exit 0
fi

# Extract the first non-empty line under "## Current Phase".
phase="$(awk '
  /^## Current Phase/ { found=1; next }
  found && NF > 0 { print; exit }
' "${STATE}" 2>/dev/null || true)"

# Extract the first non-empty line under "## Next Step".
next="$(awk '
  /^## Next Step/ { found=1; next }
  found && NF > 0 { print; exit }
' "${STATE}" 2>/dev/null || true)"

# Project name from project-context.md if available.
project="$(awk -F': ' '
  /^project_name:/ { print $2; exit }
' "${CTX}" 2>/dev/null || true)"

# System version from project-context.md.
sys_ver="$(awk -F': ' '
  /^system_version:/ { print $2; exit }
' "${CTX}" 2>/dev/null || true)"

echo "=== AI Engineering System workflow ==="
[[ -n "${project}" ]] && echo "Project: ${project}"
[[ -n "${sys_ver}" ]] && echo "System:  v${sys_ver}"
[[ -n "${phase}" ]] && echo "Phase:   ${phase}"
[[ -n "${next}" ]] && echo "Next:    ${next}"
echo "======================================="
