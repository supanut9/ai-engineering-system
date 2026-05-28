#!/usr/bin/env bash
# init-project.sh — Bootstrap a new project from the AI Engineering System.
#
# Requirements:
#   bash 4+  (macOS ships bash 3.2 by default — install via `brew install bash`)
#   git      (optional; only needed when --git is active, the default)
#
# Usage:
#   ./scripts/init-project.sh --name <name> --stack <stack> [options]
#
# Run with --help for full usage.

# ============================================================
# Bash version gate — must come before any bash 4+ syntax
# ============================================================
if (( BASH_VERSINFO[0] < 4 )); then
  echo "[fatal] bash 4+ is required. macOS ships bash 3.2 by default." >&2
  echo "        Install a newer bash: brew install bash" >&2
  exit 1
fi

set -euo pipefail
IFS=$'\n\t'

# ============================================================
# Locate SCRIPT_DIR and SYSTEM_ROOT
# Respects symlinks via realpath when available, else pure-bash fallback.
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

# ============================================================
# Source helper libraries
# (SC1091 suppressed: SCRIPT_DIR is resolved at runtime; paths are correct)
# ============================================================
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/log.sh"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/args.sh"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/copy.sh"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/git.sh"

# ============================================================
# Read system version
# ============================================================
# Prefer .release-please-manifest.json — release-please always bumps it on
# every release, so it never lags the actual tag. Fall back to the plain
# VERSION file when the manifest is absent (e.g. when running from a
# tarball install that strips dotfiles).
MANIFEST_FILE="${SYSTEM_ROOT}/.release-please-manifest.json"
VERSION_FILE="${SYSTEM_ROOT}/VERSION"
SYSTEM_VERSION="unknown"

if [[ -f "${MANIFEST_FILE}" ]]; then
  # Grep the "." key value; no jq dependency.
  SYSTEM_VERSION="$(grep -E '^\s*"\.":' "${MANIFEST_FILE}" | sed -E 's/.*"([0-9]+\.[0-9]+\.[0-9]+)".*/\1/' | head -1)"
fi

if [[ "${SYSTEM_VERSION}" == "unknown" || -z "${SYSTEM_VERSION}" ]] && [[ -f "${VERSION_FILE}" ]]; then
  SYSTEM_VERSION="$(tr -d '[:space:]' < "${VERSION_FILE}")"
fi

if [[ -z "${SYSTEM_VERSION}" ]]; then
  SYSTEM_VERSION="unknown"
  warn "Could not resolve system version from manifest or VERSION file"
fi

# ============================================================
# Constants
# ============================================================
VALID_STACKS=(
  "go-gin-layered"
  "go-gin-clean"
  "go-gin-hexagonal"
  "nestjs-layered"
  "nextjs-default"
  "astro-default"
  "fastify-hexagonal"
  "fastapi-layered"
  "react-native-expo"
  "rust-axum-hexagonal"
)

VALID_AGENTS=("claude" "codex" "both")

VALID_PACKAGE_MANAGERS=("npm" "bun")

# Stacks where --package-manager is meaningful (Node-family).
NODE_STACK_PREFIXES=("nextjs-" "nestjs-" "astro-" "fastify-" "react-native-")

# ============================================================
# Usage
# ============================================================
usage() {
  local stacks_inline="" s
  for s in "${VALID_STACKS[@]}"; do
    stacks_inline="${stacks_inline:+${stacks_inline}, }${s}"
  done
  cat <<EOF
Usage: $(basename -- "$0") --name <name> --stack <stack> [options]

Bootstrap a new project from the AI Engineering System v${SYSTEM_VERSION}.

Required:
  --name  <name>    Project directory name (also used as the project name)
  --stack <stack>   One of: ${stacks_inline}

Options:
  --agent  <agent>            Agent adapter: claude | codex | both  (default: claude)
  --package-manager <pm>      For Node-family stacks: npm | bun  (default: npm)
                              Converts the Makefile to use Bun and drops package-lock.json.
  --git                       Initialise a git repository (default: on)
  --no-git                    Skip git initialisation
  --target <path>             Destination path  (default: ./<name>)
  --verify                    After bootstrap, run "make setup && make test"
                              in the target so you see a green project before
                              opening it. Off by default (some stacks need a
                              network pull on first install).
  --help, -h                  Print this help and exit

Examples:
  $(basename -- "$0") --name my-api --stack go-gin-hexagonal
  $(basename -- "$0") --name my-api --stack nestjs-layered --agent both --target ~/projects/my-api
  $(basename -- "$0") --name my-web --stack nextjs-default --package-manager bun
  $(basename -- "$0") --name my-site --stack astro-default --package-manager bun
EOF
}

# ============================================================
# Argument parsing
# ============================================================
ARG_NAME=""
ARG_STACK=""
ARG_AGENT="claude"
ARG_GIT=true
ARG_TARGET=""
ARG_PACKAGE_MANAGER="npm"
ARG_VERIFY=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --package-manager)
      [[ $# -lt 2 ]] && die "--package-manager requires a value"
      ARG_PACKAGE_MANAGER="$2"; shift 2 ;;
    --name)
      [[ $# -lt 2 ]] && die "--name requires a value"
      ARG_NAME="$2"; shift 2 ;;
    --stack)
      [[ $# -lt 2 ]] && die "--stack requires a value"
      ARG_STACK="$2"; shift 2 ;;
    --agent)
      [[ $# -lt 2 ]] && die "--agent requires a value"
      ARG_AGENT="$2"; shift 2 ;;
    --git)
      ARG_GIT=true; shift ;;
    --no-git)
      ARG_GIT=false; shift ;;
    --target)
      [[ $# -lt 2 ]] && die "--target requires a value"
      ARG_TARGET="$2"; shift 2 ;;
    --verify)
      ARG_VERIFY=true; shift ;;
    --help|-h)
      usage; exit 0 ;;
    -*)
      error "Unknown flag: $1"
      usage >&2
      exit 1 ;;
    *)
      # Accept a positional first argument as --name for convenience.
      if [[ -z "${ARG_NAME}" ]]; then
        ARG_NAME="$1"; shift
      else
        error "Unexpected argument: $1"
        usage >&2
        exit 1
      fi ;;
  esac
done

# ============================================================
# Validation
# ============================================================
require_arg "--name" "${ARG_NAME}"
require_arg "--stack" "${ARG_STACK}"

if ! contains_element "${ARG_STACK}" "${VALID_STACKS[@]}"; then
  _sv=""; for _s in "${VALID_STACKS[@]}"; do _sv="${_sv:+${_sv}, }${_s}"; done
  die "Invalid --stack '${ARG_STACK}'. Valid values: ${_sv}"
fi

if ! contains_element "${ARG_AGENT}" "${VALID_AGENTS[@]}"; then
  die "Invalid --agent '${ARG_AGENT}'. Valid values: ${VALID_AGENTS[*]}"
fi

if ! contains_element "${ARG_PACKAGE_MANAGER}" "${VALID_PACKAGE_MANAGERS[@]}"; then
  die "Invalid --package-manager '${ARG_PACKAGE_MANAGER}'. Valid values: ${VALID_PACKAGE_MANAGERS[*]}"
fi

# Detect whether the stack is Node-family so we know if --package-manager applies.
_is_node_stack=false
for _pfx in "${NODE_STACK_PREFIXES[@]}"; do
  if [[ "${ARG_STACK}" == "${_pfx}"* ]]; then
    _is_node_stack=true
    break
  fi
done

if [[ "${ARG_PACKAGE_MANAGER}" == "bun" ]] && [[ "${_is_node_stack}" == "false" ]]; then
  warn "--package-manager bun is only meaningful for Node-family stacks (nextjs-*, nestjs-*, astro-*, fastify-*, react-native-*) — ignoring for stack '${ARG_STACK}'."
  ARG_PACKAGE_MANAGER="npm"
fi

# Resolve target directory.
if [[ -z "${ARG_TARGET}" ]]; then
  ARG_TARGET="./${ARG_NAME}"
fi
# Convert to absolute path (target may not exist yet).
TARGET_DIR="$(resolve_path "${ARG_TARGET}")"
PROJECT_NAME="${ARG_NAME}"
DATE_ISO="$(date +%Y-%m-%d)"

info "AI Engineering System v${SYSTEM_VERSION} — init-project"
info "  project : ${PROJECT_NAME}"
info "  stack   : ${ARG_STACK}"
info "  agent   : ${ARG_AGENT}"
info "  pkg-mgr : ${ARG_PACKAGE_MANAGER}"
info "  git     : ${ARG_GIT}"
info "  target  : ${TARGET_DIR}"

# ============================================================
# Step 1: Create target directory — fail if non-empty
# ============================================================
if [[ -d "${TARGET_DIR}" ]]; then
  if [[ -n "$(ls -A "${TARGET_DIR}" 2>/dev/null)" ]]; then
    die "Target directory '${TARGET_DIR}' already exists and is non-empty. Aborting."
  fi
else
  mkdir -p "${TARGET_DIR}"
fi

# ============================================================
# Step 2: Copy skeleton (if it exists)
# ============================================================
SKELETON_DIR="${SYSTEM_ROOT}/templates/skeletons/${ARG_STACK}"
if [[ -d "${SKELETON_DIR}" ]]; then
  info "Copying skeleton: ${ARG_STACK}"
  cp -R "${SKELETON_DIR}/." "${TARGET_DIR}/"
else
  warn "Skeleton for '${ARG_STACK}' not yet available in this system version (v${SYSTEM_VERSION})."
  warn "The script will continue — agent files, workflow docs, and git init will still be set up."
  warn "L2 (stack-skeleton extraction) will populate templates/skeletons/ in a later wave."
fi

# ============================================================
# Step 3: Render workflow files from templates
# ============================================================
TEMPLATES_DIR="${SYSTEM_ROOT}/templates/project-files"
WORKFLOW_DIR="${TARGET_DIR}/.ai/workflow"
mkdir -p "${WORKFLOW_DIR}"

_workflow_templates=(
  "project-context.md"
  "workflow-state.md"
  "active-task.md"
  "service-map.md"
)

SUBSTITUTIONS=(
  "SYSTEM_VERSION=${SYSTEM_VERSION}"
  "PROJECT_NAME=${PROJECT_NAME}"
  "STACK=${ARG_STACK}"
  "DATE=${DATE_ISO}"
)

for tpl in "${_workflow_templates[@]}"; do
  src="${TEMPLATES_DIR}/${tpl}"
  dst="${WORKFLOW_DIR}/${tpl}"
  if [[ -f "${src}" ]]; then
    render_template "${src}" "${dst}" "${SUBSTITUTIONS[@]}"
    info "  rendered: .ai/workflow/${tpl}"
  else
    warn "  Template not found: ${src} — skipping"
  fi
done

# Inject system_version header into project-context.md if the template
# does not already contain the {{SYSTEM_VERSION}} placeholder.
PCTX="${WORKFLOW_DIR}/project-context.md"
if [[ -f "${PCTX}" ]]; then
  if ! grep -q "system_version" "${PCTX}" 2>/dev/null; then
    printf '\n---\n_Bootstrapped by ai-engineering-system v%s on %s_\n' \
      "${SYSTEM_VERSION}" "${DATE_ISO}" >> "${PCTX}"
  fi
fi

# ============================================================
# Step 4: Generate stack-appropriate static files via heredoc
# ============================================================

# ----------------------------------------------------------
# README.md
# ----------------------------------------------------------
cat > "${TARGET_DIR}/README.md" <<EOREADME
# ${PROJECT_NAME}

This project was bootstrapped with the [AI Engineering System](https://github.com/your-org/ai-engineering-system) v${SYSTEM_VERSION} using the \`${ARG_STACK}\` stack profile.

## Quickstart

Follow the Phase 0 intake in \`.ai/workflow/project-context.md\` to complete the project context, then proceed through the AI workflow phases documented in \`CLAUDE.md\` (or \`.codex/\`) and the workflow docs.
EOREADME
info "  generated: README.md"

# ----------------------------------------------------------
# CHANGELOG.md  (Keep-a-Changelog Unreleased stub)
# ----------------------------------------------------------
cat > "${TARGET_DIR}/CHANGELOG.md" <<EOCHANGELOG
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]
EOCHANGELOG
info "  generated: CHANGELOG.md"

# ----------------------------------------------------------
# .gitignore  (stack-appropriate)
# ----------------------------------------------------------
_go_ignores() {
  cat <<EOGI
# Go
vendor/
bin/
*.test
*.out
coverage.html
coverage.txt
dist/
tmp/
EOGI
}

_node_ignores() {
  cat <<EONODEI
# Node / Next.js / NestJS / Fastify
node_modules/
.next/
dist/
.env
.env.local
.env.*.local
coverage/
.turbo/
.vercel/
out/
EONODEI
}

_python_ignores() {
  cat <<EOPYI
# Python
__pycache__/
*.py[cod]
*\$py.class
.venv/
venv/
.pytest_cache/
.mypy_cache/
.ruff_cache/
*.egg-info/
build/
dist/
.coverage
.coverage.*
htmlcov/
.env
.env.local
EOPYI
}

_mobile_ignores() {
  cat <<EOMI
# React Native / Expo
node_modules/
.expo/
.expo-shared/
dist/
ios/Pods/
ios/build/
android/build/
android/.gradle/
android/app/build/
*.jks
*.p8
*.p12
*.key
*.mobileprovision
.env
.env.local
EOMI
}

_rust_ignores() {
  cat <<EORUSTI
# Rust
target/
Cargo.lock.bak
*.rs.bk
EORUSTI
}

_common_ignores() {
  cat <<EOCOMMON
# Common
.DS_Store
*.log
*.log.*
*.swp
*.swo
.idea/
.vscode/
*.tmp
EOCOMMON
}

{
  case "${ARG_STACK}" in
    go-*)
      _go_ignores ;;
    nestjs-*|nextjs-*|astro-*|fastify-*)
      _node_ignores ;;
    fastapi-*)
      _python_ignores ;;
    react-native-*)
      _mobile_ignores ;;
    rust-*)
      _rust_ignores ;;
  esac
  echo ""
  _common_ignores
} > "${TARGET_DIR}/.gitignore"
info "  generated: .gitignore"

# ----------------------------------------------------------
# .env.example
# ----------------------------------------------------------
cat > "${TARGET_DIR}/.env.example" <<EOENV
# Add required env vars here.
# Copy this file to .env and fill in your values.
# Do NOT commit .env to version control.
EOENV
info "  generated: .env.example"

# ============================================================
# Step 5: Copy agent adapter files
# ============================================================
CLAUDE_SRC="${SYSTEM_ROOT}/claude"
CODEX_SRC="${SYSTEM_ROOT}/codex"

_copy_claude() {
  info "  Copying Claude adapter files"
  if [[ -f "${CLAUDE_SRC}/CLAUDE.md" ]]; then
    cp "${CLAUDE_SRC}/CLAUDE.md" "${TARGET_DIR}/CLAUDE.md"
  else
    warn "  claude/CLAUDE.md not found — skipping"
  fi

  if [[ -d "${CLAUDE_SRC}/.claude" ]]; then
    mkdir -p "${TARGET_DIR}/.claude"
    cp -R "${CLAUDE_SRC}/.claude/." "${TARGET_DIR}/.claude/"
  else
    warn "  claude/.claude/ not found — skipping"
  fi
}

_copy_codex() {
  info "  Copying Codex adapter files"
  if [[ -f "${CODEX_SRC}/AGENTS.md" ]]; then
    cp "${CODEX_SRC}/AGENTS.md" "${TARGET_DIR}/AGENTS.md"
  else
    warn "  codex/AGENTS.md not found — skipping"
  fi

  if [[ -d "${CODEX_SRC}/.codex" ]]; then
    mkdir -p "${TARGET_DIR}/.codex"
    cp -R "${CODEX_SRC}/.codex/." "${TARGET_DIR}/.codex/"
  else
    warn "  codex/.codex/ not found — skipping"
  fi
}

case "${ARG_AGENT}" in
  claude) _copy_claude ;;
  codex)  _copy_codex ;;
  both)   _copy_claude; _copy_codex ;;
esac

# Astro's official "Build with AI" guide recommends giving coding agents access
# to current Astro docs through the Astro Docs MCP server. Keep this scoped to
# Astro projects so non-Astro stacks do not inherit framework-specific config.
if [[ "${ARG_STACK}" == "astro-"* ]] && [[ "${ARG_AGENT}" == "codex" || "${ARG_AGENT}" == "both" ]]; then
  CODEX_CONFIG="${TARGET_DIR}/.codex/config.toml"
  mkdir -p "${TARGET_DIR}/.codex"
  if [[ ! -f "${CODEX_CONFIG}" ]]; then
    touch "${CODEX_CONFIG}"
  fi
  if ! grep -q '^\[mcp_servers\.astro-docs\]' "${CODEX_CONFIG}" 2>/dev/null; then
    cat >> "${CODEX_CONFIG}" <<'EOCODEXMCP'

# Astro Docs MCP server.
# Source: https://docs.astro.build/en/guides/build-with-ai/
[mcp_servers.astro-docs]
command = "npx"
args = ["-y", "mcp-remote", "https://mcp.docs.astro.build/mcp"]
EOCODEXMCP
    info "  configured Codex Astro Docs MCP server"
  fi
fi

# ============================================================
# Step 5b: Copy tooling configs based on stack
# ============================================================
TOOLING_SRC="${SYSTEM_ROOT}/tooling"

_copy_dir_contents() {
  # _copy_dir_contents <src-dir> <dst-dir>
  # Copies all files (including dotfiles) from src into dst, creating dst if needed.
  # No-op if src doesn't exist.
  local src="$1" dst="$2"
  [[ -d "$src" ]] || return 0
  mkdir -p "$dst"
  # shellcheck disable=SC2086
  cp -R "${src}/." "${dst}/"
}

_copy_shared_tooling() {
  # Common-to-every-project pieces from tooling/shared/.
  # Skip the .editorconfig and .gitignore.* files because stack-specific configs
  # supply better versions; skip the per-language .gitignore variants entirely (users
  # can pick the right one from the system if they want).
  local src="${TOOLING_SRC}/shared"
  [[ -d "$src" ]] || return 0
  for f in .markdownlint.jsonc commitlint.config.mjs .commitizen.yaml .gitattributes .pre-commit-config.shared.yaml; do
    [[ -f "${src}/${f}" ]] && cp "${src}/${f}" "${TARGET_DIR}/${f}"
  done
}

_copy_tooling_for_stack() {
  info "  Copying tooling configs"
  case "${ARG_STACK}" in
    go-gin-*)
      _copy_dir_contents "${TOOLING_SRC}/go" "${TARGET_DIR}"
      ;;
    nestjs-*)
      _copy_dir_contents "${TOOLING_SRC}/nodejs" "${TARGET_DIR}"
      _copy_dir_contents "${TOOLING_SRC}/nestjs" "${TARGET_DIR}"
      ;;
    nextjs-*)
      _copy_dir_contents "${TOOLING_SRC}/nodejs" "${TARGET_DIR}"
      _copy_dir_contents "${TOOLING_SRC}/nextjs" "${TARGET_DIR}"
      ;;
    astro-*)
      _copy_dir_contents "${TOOLING_SRC}/nodejs" "${TARGET_DIR}"
      _copy_dir_contents "${TOOLING_SRC}/astro" "${TARGET_DIR}"
      ;;
    fastify-*)
      # Fastify uses the generic Node tooling; no framework-specific overlay.
      _copy_dir_contents "${TOOLING_SRC}/nodejs" "${TARGET_DIR}"
      ;;
    fastapi-*)
      _copy_dir_contents "${TOOLING_SRC}/python" "${TARGET_DIR}"
      ;;
    react-native-*)
      # Mobile uses the Node tooling base for commitlint / lint-staged, then
      # overlays Expo-specific ESLint rules. The overlay overwrites the shared
      # eslint.config.mjs with eslint-config-expo's flat config.
      _copy_dir_contents "${TOOLING_SRC}/nodejs" "${TARGET_DIR}"
      _copy_dir_contents "${TOOLING_SRC}/react-native" "${TARGET_DIR}"
      ;;
    rust-*)
      _copy_dir_contents "${TOOLING_SRC}/rust" "${TARGET_DIR}"
      ;;
    *)
      warn "  No tooling profile for stack '${ARG_STACK}' — skipping"
      return 0
      ;;
  esac
  _copy_shared_tooling
}

if [[ -d "${TOOLING_SRC}" ]]; then
  _copy_tooling_for_stack
else
  warn "tooling/ not present in this system version — skipping tooling copy"
fi

# ============================================================
# Step 5c: Convert Node Makefile + lockfile to Bun, if requested
# ============================================================
if [[ "${ARG_PACKAGE_MANAGER}" == "bun" ]] && [[ "${_is_node_stack}" == "true" ]]; then
  info "Converting Node project to Bun (package-manager=bun)"

  # Rewrite Makefile npm/npx calls to bun/bunx. -i.bak then unlink for portability
  # across BSD (macOS) and GNU sed.
  local_mk="${TARGET_DIR}/Makefile"
  if [[ -f "${local_mk}" ]]; then
    sed -i.bak \
      -e 's|npm install|bun install|g' \
      -e 's|npm test|bun test|g' \
      -e 's|npm run |bun run |g' \
      -e 's|npx |bunx |g' \
      "${local_mk}"
    rm -f "${local_mk}.bak"
    info "  Rewrote Makefile to use bun/bunx"
  fi

  # Drop npm lockfile — Bun generates its own bun.lockb on first install.
  if [[ -f "${TARGET_DIR}/package-lock.json" ]]; then
    rm -f "${TARGET_DIR}/package-lock.json"
    info "  Removed package-lock.json"
  fi

  # Append bun-specific .gitignore entries (bun.lockb IS committed; .bun cache isn't).
  if [[ -f "${TARGET_DIR}/.gitignore" ]] && ! grep -q '^\.bun$' "${TARGET_DIR}/.gitignore" 2>/dev/null; then
    {
      echo ""
      echo "# Bun"
      echo ".bun/"
    } >> "${TARGET_DIR}/.gitignore"
  fi
fi

# ============================================================
# Step 5d: Copy stack conventions + core workflow docs into the project
# so the agent can read them on every session without needing the system repo.
# ============================================================
CONVENTIONS_DIR="${TARGET_DIR}/.ai/conventions"
mkdir -p "${CONVENTIONS_DIR}"

# Map stack -> project-template blueprint path.
case "${ARG_STACK}" in
  go-gin-layered)        _bp="go/go-gin-layered.md" ;;
  go-gin-clean)          _bp="go/go-gin-clean.md" ;;
  go-gin-hexagonal)      _bp="go/go-gin-hexagonal.md" ;;
  nestjs-layered)        _bp="nestjs/nestjs-layered.md" ;;
  nextjs-default)        _bp="nextjs/nextjs-default.md" ;;
  astro-default)         _bp="astro/astro-default.md" ;;
  fastify-hexagonal)     _bp="typescript/fastify-hexagonal.md" ;;
  fastapi-layered)       _bp="python/fastapi-layered.md" ;;
  react-native-expo)     _bp="mobile/react-native-expo.md" ;;
  rust-axum-hexagonal)   _bp="rust/axum-hexagonal.md" ;;
  *)                     _bp="" ;;
esac

if [[ -n "${_bp}" ]] && [[ -f "${SYSTEM_ROOT}/project-templates/${_bp}" ]]; then
  cp "${SYSTEM_ROOT}/project-templates/${_bp}" "${CONVENTIONS_DIR}/stack.md"
  info "  copied stack conventions: .ai/conventions/stack.md (from ${_bp})"
fi

# Cross-language naming conventions reference; stack.md links into specific sections.
if [[ -f "${SYSTEM_ROOT}/standards/naming-conventions.md" ]]; then
  cp "${SYSTEM_ROOT}/standards/naming-conventions.md" "${CONVENTIONS_DIR}/naming-conventions.md"
  info "  copied naming conventions: .ai/conventions/naming-conventions.md"
fi

# Core workflow docs the agent needs at every session.
_workflow_docs=(
  "workflow/ai-workflow.md"
  "workflow/phase-gates.md"
  "workflow/subagent-contract.md"
  "workflow/task-lifecycle.md"
  "workflow/ai-discovery.md"
)

mkdir -p "${CONVENTIONS_DIR}/workflow"
for _doc in "${_workflow_docs[@]}"; do
  _src="${SYSTEM_ROOT}/${_doc}"
  if [[ -f "${_src}" ]]; then
    cp "${_src}" "${CONVENTIONS_DIR}/${_doc}"
  fi
done
info "  copied core workflow docs into .ai/conventions/workflow/"

# ============================================================
# Step 6: Git init + initial commit
# ============================================================
if [[ "${ARG_GIT}" == "true" ]]; then
  git_init_repo "${TARGET_DIR}" "main"
  git_initial_commit "${TARGET_DIR}" \
    "chore: bootstrap from ai-engineering-system v${SYSTEM_VERSION}"
fi

# ============================================================
# Step 7: Optional post-bootstrap verify
# ============================================================
if [[ "${ARG_VERIFY}" == "true" ]]; then
  info ""
  info "Verifying generated project (--verify)"
  if [[ ! -f "${TARGET_DIR}/Makefile" ]]; then
    warn "  no Makefile in target — skipping verify"
  else
    if (cd "${TARGET_DIR}" && make setup); then
      info "  make setup OK"
    else
      error "  make setup failed — review the output above"
      exit 1
    fi
    if (cd "${TARGET_DIR}" && make test); then
      info "  make test OK"
    else
      error "  make test failed — review the output above"
      exit 1
    fi
  fi
fi

# ============================================================
# Done — print next-steps banner
# ============================================================
cat <<EOBANNER

✅ Bootstrapped: ${TARGET_DIR}
   stack   : ${ARG_STACK}
   agent   : ${ARG_AGENT}
   system  : v${SYSTEM_VERSION}

Next steps:
  1. cd ${TARGET_DIR}
  2. Open .ai/workflow/project-context.md and complete Phase 0 intake.
  3. Read CLAUDE.md (or .codex/) and the workflow phase docs.

EOBANNER
