#!/usr/bin/env bash
# upgrade-system.sh — One-command upgrade for projects bootstrapped from the
# AI Engineering System.
#
# Wraps:
#   1. sync-agent-files.sh --check  (detect drift first)
#   2. confirm with user (skipped under --yes)
#   3. sync-agent-files.sh          (write the updates)
#   4. doctor.sh --strict           (verify everything is consistent)
#
# Requirements:
#   bash 4+

if (( BASH_VERSINFO[0] < 4 )); then
  echo "[fatal] bash 4+ is required." >&2
  exit 1
fi

set -euo pipefail
IFS=$'\n\t'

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

# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/log.sh"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/args.sh"

# ============================================================
# Read system version (manifest first, then VERSION fallback)
# ============================================================
SYSTEM_VERSION="unknown"
if [[ -f "${SYSTEM_ROOT}/.release-please-manifest.json" ]]; then
  SYSTEM_VERSION="$(grep -E '^\s*"\.":' "${SYSTEM_ROOT}/.release-please-manifest.json" \
    | sed -E 's/.*"([0-9]+\.[0-9]+\.[0-9]+)".*/\1/' | head -1)"
fi
if [[ "${SYSTEM_VERSION}" == "unknown" || -z "${SYSTEM_VERSION}" ]] \
   && [[ -f "${SYSTEM_ROOT}/VERSION" ]]; then
  SYSTEM_VERSION="$(tr -d '[:space:]' < "${SYSTEM_ROOT}/VERSION")"
fi

# ============================================================
# Usage
# ============================================================
usage() {
  cat <<EOF
Usage: $(basename -- "$0") [options]

Upgrade an existing bootstrapped project to AI Engineering System v${SYSTEM_VERSION}.

Runs four steps in order:
  1. sync-agent-files.sh --check         (detect drift)
  2. confirm with user                   (skipped under --yes)
  3. sync-agent-files.sh                 (apply updates)
  4. doctor.sh --strict                  (verify consistency)

Options:
  --target <path>   Path to the bootstrapped project  (default: current directory)
  --agent  <agent>  claude | codex | both              (auto-detected if omitted)
  --yes, -y         Skip confirmation prompts
  --check           Diff-only mode: exit non-zero if drift exists, no writes
  --help, -h        Print this help and exit

Exit codes:
  0  Successfully upgraded (no drift, or upgrade completed cleanly)
  1  Failure (drift in --check mode, doctor reported FAIL, etc.)
EOF
}

# ============================================================
# Argument parsing
# ============================================================
ARG_TARGET=""
ARG_AGENT=""
ARG_YES=false
ARG_CHECK=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      [[ $# -lt 2 ]] && die "--target requires a value"
      ARG_TARGET="$2"; shift 2 ;;
    --agent)
      [[ $# -lt 2 ]] && die "--agent requires a value"
      ARG_AGENT="$2"; shift 2 ;;
    --yes|-y)
      ARG_YES=true; shift ;;
    --check)
      ARG_CHECK=true; shift ;;
    --help|-h)
      usage; exit 0 ;;
    -*)
      error "Unknown flag: $1"; usage >&2; exit 1 ;;
    *)
      error "Unexpected argument: $1"; usage >&2; exit 1 ;;
  esac
done

# ============================================================
# Resolve target
# ============================================================
if [[ -z "${ARG_TARGET}" ]]; then
  TARGET="$(pwd)"
else
  TARGET="$(resolve_path "${ARG_TARGET}")"
fi

if [[ ! -d "${TARGET}" ]]; then
  die "Target directory does not exist: ${TARGET}"
fi

info "upgrade-system v${SYSTEM_VERSION}"
info "  target: ${TARGET}"

# ============================================================
# Step 1: drift check
# ============================================================
info ""
info "Step 1/4: detect drift"
SYNC_ARGS=(--target "${TARGET}")
[[ -n "${ARG_AGENT}" ]] && SYNC_ARGS+=(--agent "${ARG_AGENT}")

if "${SCRIPT_DIR}/sync-agent-files.sh" "${SYNC_ARGS[@]}" --check >/dev/null 2>&1; then
  info "  No drift detected — project is already at v${SYSTEM_VERSION}"
  DRIFT=false
else
  info "  Drift detected"
  DRIFT=true
fi

# ============================================================
# --check mode: report and exit
# ============================================================
if [[ "${ARG_CHECK}" == "true" ]]; then
  if [[ "${DRIFT}" == "true" ]]; then
    warn "Project has drift from v${SYSTEM_VERSION}. Run without --check to apply."
    "${SCRIPT_DIR}/sync-agent-files.sh" "${SYNC_ARGS[@]}" --check || true
    exit 1
  fi
  info "Project is up to date."
  exit 0
fi

# ============================================================
# Step 2: confirm
# ============================================================
if [[ "${DRIFT}" == "true" ]]; then
  info ""
  info "Step 2/4: confirm"
  if [[ "${ARG_YES}" == "true" ]]; then
    info "  --yes: skipping confirmation"
  else
    printf 'Apply system v%s updates to %s? [y/N] ' "${SYSTEM_VERSION}" "${TARGET}"
    read -r _answer
    if [[ ! "${_answer}" =~ ^[Yy]$ ]]; then
      info "Aborted."
      exit 0
    fi
  fi

  # ============================================================
  # Step 3: apply
  # ============================================================
  info ""
  info "Step 3/4: apply updates"
  "${SCRIPT_DIR}/sync-agent-files.sh" "${SYNC_ARGS[@]}" --yes
else
  info ""
  info "Step 2/4: skipped (no drift)"
  info "Step 3/4: skipped (no drift)"
fi

# ============================================================
# Step 4: verify
# ============================================================
info ""
info "Step 4/4: verify with doctor --strict"
if ! "${SCRIPT_DIR}/doctor.sh" --target "${TARGET}" --strict; then
  error "doctor reported FAIL/WARN under --strict. Review the output above."
  exit 1
fi

info ""
info "✅ Upgrade complete. Project is at v${SYSTEM_VERSION}."
