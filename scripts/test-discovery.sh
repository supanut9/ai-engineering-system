#!/usr/bin/env bash
# test-discovery.sh — Verify that paths referenced in a bootstrapped project's
# CLAUDE.md and AGENTS.md actually exist in the target tree.
#
# Catches drift between the boot-ritual instructions and the actual file
# layout — e.g. CLAUDE.md telling the agent to read `.ai/conventions/stack.md`
# when init-project.sh forgot to copy it.
#
# Requirements:
#   bash 4+

if (( BASH_VERSINFO[0] < 4 )); then
  echo "[fatal] bash 4+ is required." >&2
  exit 1
fi

set -euo pipefail
IFS=$'\n\t'

# ============================================================
# Locate SCRIPT_DIR and SYSTEM_ROOT
# ============================================================
_resolve_dir() {
  local dir="$1"
  if command -v realpath >/dev/null 2>&1; then
    realpath -- "${dir}"
  else
    cd -- "${dir}" && pwd
  fi
}

SCRIPT_DIR="$(_resolve_dir "$(dirname -- "$0")")"
SYSTEM_ROOT="$(_resolve_dir "${SCRIPT_DIR}/..")"
export SYSTEM_ROOT

# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/log.sh"

# ============================================================
# Usage
# ============================================================
usage() {
  cat <<EOF
Usage: $(basename -- "$0") [--keep] [--agent <claude|codex|both>] [--stack <stack>]

Bootstrap a temporary project and verify every backtick-quoted path
referenced in CLAUDE.md / AGENTS.md actually exists in the target tree.

Options:
  --agent <agent>   Adapter to test (default: both)
  --stack <stack>   Stack to bootstrap (default: go-gin-hexagonal — fastest)
  --keep            Keep the temp directory on exit
  --help, -h        Print this help and exit
EOF
}

# ============================================================
# Argument parsing
# ============================================================
ARG_AGENT="both"
ARG_STACK="go-gin-hexagonal"
ARG_KEEP=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --agent)
      [[ $# -lt 2 ]] && { error "--agent requires a value"; exit 1; }
      ARG_AGENT="$2"; shift 2 ;;
    --stack)
      [[ $# -lt 2 ]] && { error "--stack requires a value"; exit 1; }
      ARG_STACK="$2"; shift 2 ;;
    --keep)
      ARG_KEEP=true; shift ;;
    --help|-h)
      usage; exit 0 ;;
    -*)
      error "Unknown flag: $1"
      usage >&2
      exit 1 ;;
    *)
      error "Unexpected argument: $1"
      usage >&2
      exit 1 ;;
  esac
done

# ============================================================
# Bootstrap into a temp dir
# ============================================================
TMP_DIR="$(mktemp -d -t aes-discovery.XXXXXX)"
trap 'if [[ "${ARG_KEEP}" != "true" ]]; then rm -rf "${TMP_DIR}"; fi' EXIT

info "Bootstrapping ${ARG_STACK} / --agent ${ARG_AGENT} into ${TMP_DIR}"

if ! "${SCRIPT_DIR}/init-project.sh" \
    --name "discovery-test" \
    --stack "${ARG_STACK}" \
    --agent "${ARG_AGENT}" \
    --target "${TMP_DIR}/proj" \
    --no-git >/dev/null 2>&1; then
  error "init-project.sh failed"
  exit 1
fi

PROJ="${TMP_DIR}/proj"

# ============================================================
# Discovery: parse backtick-quoted paths from boot-ritual files,
# then verify each one exists in the bootstrapped project.
#
# We only check paths that:
#   - Look like file paths (contain "/" or end in a known suffix)
#   - Are referenced in a *boot-ritual* section (path uses .ai/, docs/, etc.)
#   - Are NOT placeholder example paths inside skill bodies (skill files
#     are checked separately if at all — their internal refs are guidance,
#     not requirements).
# ============================================================
FAIL=0
PASS=0

# Files that define the boot ritual; we check each one if present.
CHECK_FILES=()
[[ -f "${PROJ}/CLAUDE.md" ]] && CHECK_FILES+=("${PROJ}/CLAUDE.md")
[[ -f "${PROJ}/AGENTS.md" ]] && CHECK_FILES+=("${PROJ}/AGENTS.md")

if [[ ${#CHECK_FILES[@]} -eq 0 ]]; then
  error "Neither CLAUDE.md nor AGENTS.md was found in ${PROJ}"
  exit 1
fi

# Extract every backtick-quoted token that looks like a project-relative
# path. Heuristic: starts with a known top-level dir we care about.
_path_prefixes_re='^(\.ai/|\.claude/|\.codex/|docs/|workflow/|scripts/|src/)'

# Phase artifacts produced later in the workflow — referenced in boot ritual
# docs as "where to find X during Phase N" but not expected on a fresh
# bootstrap. We skip them from existence checks.
_phase_artifact_re='^docs/(plan|requirements|specs|architecture|tests|release|maintenance)/'

# shellcheck disable=SC2207
get_paths() {
  local file="$1"
  # Extract substrings between backticks that look like paths under one of
  # our known prefixes. Skip:
  #   - wildcard globs (`*.md`)
  #   - placeholder paths (`<name>`, `<thing>`)
  #   - phase artifacts produced later in the workflow (docs/plan/, etc.)
  grep -oE '`[^` ]+`' "${file}" \
    | tr -d '`' \
    | grep -E "${_path_prefixes_re}" \
    | grep -v '\*' \
    | grep -v '<' \
    | grep -Ev "${_phase_artifact_re}" \
    | sort -u
}

for f in "${CHECK_FILES[@]}"; do
  rel_f="${f#"${PROJ}/"}"
  info "Auditing ${rel_f}"

  while IFS= read -r ref_path; do
    [[ -z "${ref_path}" ]] && continue

    # Strip a trailing slash if any (directory references).
    ref_path="${ref_path%/}"

    abs="${PROJ}/${ref_path}"

    # A reference matches if the path exists as a file OR a directory.
    # Glob entries (with **) we skip because they aren't single paths.
    if [[ "${ref_path}" == *"**"* ]]; then
      continue
    fi

    if [[ -e "${abs}" ]]; then
      (( PASS++ )) || true
    else
      # shellcheck disable=SC2016
      printf '[FAIL] %s references `%s` but %s does not exist in the project\n' \
        "${rel_f}" "${ref_path}" "${abs}" >&2
      (( FAIL++ )) || true
    fi
  done < <(get_paths "${f}")
done

# ============================================================
# Summary
# ============================================================
echo ""
echo "============================================================"
echo "AI-discovery self-test: ${ARG_STACK} / --agent ${ARG_AGENT}"
echo "  PASS: ${PASS} path references resolved"
echo "  FAIL: ${FAIL} broken references"
if [[ "${ARG_KEEP}" == "true" ]]; then
  echo "  kept: ${TMP_DIR}"
fi
echo "============================================================"

if (( FAIL > 0 )); then
  error "Self-test failed — see [FAIL] lines above"
  exit 1
fi

info "Self-test passed"
exit 0
