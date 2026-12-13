#!/usr/bin/env bash
# preflight.sh — Pre-flight checks before any build/deploy
# Usage: ./scripts/preflight.sh [--fix] [--ci]
# Exit codes: 0 = all pass, 1 = failures, 2 = usage error

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
if git -C "$SKILL_ROOT" rev-parse --show-toplevel >/dev/null 2>&1; then
  PROJECT_ROOT="$(git -C "$SKILL_ROOT" rev-parse --show-toplevel)"
else
  PROJECT_ROOT="$SKILL_ROOT"
fi
FIX_MODE=false
CI_MODE=false
PKG_MGR=""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $*"; }
log_pass() { echo -e "${GREEN}[PASS]${NC} $*"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_fail() { echo -e "${RED}[FAIL]${NC} $*"; }

usage() {
  cat <<EOF
Usage: $0 [--fix] [--ci]

Pre-flight checks for the pro-web-app-builder skill project.

Options:
  --fix    Attempt to auto-fix issues (formatting, dependencies)
  --ci     Run in CI mode (non-interactive, fail fast)
  --help   Show this help

Checks performed:
  1. Node.js version >= 20
  2. pnpm/yarn/npm available
  3. Dependencies installed (when declared in package.json)
  4. TypeScript config valid (if present)
  5. ESLint config valid (if present)
  6. Prettier config valid (if present)
  7. No secrets in tracked files
  8. Git hooks status
  9. Required skill directories exist
  10. SKILL.md manifest valid YAML frontmatter
EOF
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case $1 in
      --fix) FIX_MODE=true ;;
      --ci) CI_MODE=true ;;
      --help) usage; exit 0 ;;
      *) log_fail "Unknown option: $1"; usage; exit 2 ;;
    esac
    shift
  done
}

check_node_version() {
  log_info "Checking Node.js version..."
  if ! command -v node >/dev/null 2>&1; then
    log_fail "Node.js not found"
    return 1
  fi
  local version major
  version=$(node --version | sed 's/^v//')
  major=$(echo "$version" | cut -d. -f1)
  if [[ "$major" -lt 20 ]]; then
    log_fail "Node.js >= 20 required (found v$version)"
    return 1
  fi
  log_pass "Node.js v$version"
  return 0
}

check_package_manager() {
  log_info "Checking package manager..."
  if command -v pnpm >/dev/null 2>&1; then
    log_pass "pnpm $(pnpm --version)"
    PKG_MGR="pnpm"
  elif command -v yarn >/dev/null 2>&1; then
    log_pass "yarn $(yarn --version)"
    PKG_MGR="yarn"
  elif command -v npm >/dev/null 2>&1; then
    log_pass "npm $(npm --version)"
    PKG_MGR="npm"
  else
    log_fail "No package manager found (pnpm, yarn, or npm)"
    return 1
  fi
  return 0
}

check_dependencies() {
  log_info "Checking dependencies..."
  if [[ ! -f "$PROJECT_ROOT/package.json" ]]; then
    log_warn "No package.json found (zero-dependency skill package)"
    return 0
  fi

  local has_deps
  has_deps=$(node -e "
    const pkg = require(process.argv[1]);
    const deps = Object.keys(pkg.dependencies || {}).length;
    const devDeps = Object.keys(pkg.devDependencies || {}).length;
    console.log(deps + devDeps > 0 ? 'yes' : 'no');
  " "$PROJECT_ROOT/package.json" 2>/dev/null || echo "no")

  if [[ "$has_deps" == "no" ]]; then
    log_pass "Zero-dependency package.json (no node_modules required)"
    return 0
  fi

  if [[ ! -d "$PROJECT_ROOT/node_modules" ]]; then
    if [[ "$FIX_MODE" == true ]]; then
      log_info "Installing dependencies..."
      (cd "$PROJECT_ROOT" && "$PKG_MGR" install)
    else
      log_fail "Dependencies not installed. Run with --fix to install."
      return 1
    fi
  else
    log_pass "Dependencies installed"
  fi
  return 0
}

check_typescript() {
  log_info "Checking TypeScript config..."
  if [[ ! -f "$PROJECT_ROOT/tsconfig.json" ]]; then
    log_warn "No tsconfig.json found (skipping)"
    return 0
  fi
  if command -v tsc >/dev/null 2>&1 || npx --no-install tsc --version >/dev/null 2>&1; then
    if npx --no-install tsc --noEmit --project "$PROJECT_ROOT/tsconfig.json" 2>/dev/null; then
      log_pass "TypeScript config valid"
    else
      log_fail "TypeScript config has errors"
      return 1
    fi
  else
    log_warn "TypeScript not installed locally, skipping check"
  fi
  return 0
}

check_eslint() {
  log_info "Checking ESLint config..."
  if [[ ! -f "$PROJECT_ROOT/.eslintrc.js" && ! -f "$PROJECT_ROOT/.eslintrc.json" && ! -f "$PROJECT_ROOT/eslint.config.js" && ! -f "$PROJECT_ROOT/eslint.config.mjs" ]]; then
    log_warn "No ESLint config found (skipping)"
    return 0
  fi
  if npx --no-install eslint --version >/dev/null 2>&1; then
    if npx --no-install eslint --print-config "$PROJECT_ROOT" >/dev/null 2>&1; then
      log_pass "ESLint config valid"
    else
      log_fail "ESLint config has errors"
      return 1
    fi
  else
    log_warn "ESLint not installed locally, skipping check"
  fi
  return 0
}

check_prettier() {
  log_info "Checking Prettier config..."
  if [[ ! -f "$PROJECT_ROOT/.prettierrc" && ! -f "$PROJECT_ROOT/.prettierrc.json" && ! -f "$PROJECT_ROOT/prettier.config.js" ]]; then
    log_warn "No Prettier config found (skipping)"
    return 0
  fi
  if npx --no-install prettier --version >/dev/null 2>&1; then
    if npx --no-install prettier --check "$PROJECT_ROOT" >/dev/null 2>&1; then
      log_pass "Prettier config valid"
    else
      if [[ "$FIX_MODE" == true ]]; then
        log_info "Fixing formatting..."
        npx --no-install prettier --write "$PROJECT_ROOT"
        log_pass "Formatting fixed"
      else
        log_fail "Formatting issues found. Run with --fix to auto-format."
        return 1
      fi
    fi
  else
    log_warn "Prettier not installed locally, skipping check"
  fi
  return 0
}

check_secrets() {
  log_info "Checking for secrets in tracked/workspace files..."
  if [[ -x "$SCRIPT_DIR/check-secrets.sh" || -f "$SCRIPT_DIR/check-secrets.sh" ]]; then
    local args=("--path" "$PROJECT_ROOT")
    if [[ "$CI_MODE" == true ]]; then
      args+=("--ci")
    fi
    if bash "$SCRIPT_DIR/check-secrets.sh" "${args[@]}"; then
      log_pass "Secret scan passed"
      return 0
    else
      log_fail "Potential secret(s) detected"
      return 1
    fi
  fi
  log_warn "check-secrets.sh not found, skipping secret scan"
  return 0
}

check_git_hooks() {
  log_info "Checking git hooks..."
  if [[ ! -d "$PROJECT_ROOT/.git" ]]; then
    log_warn "Not a git repository (skipping)"
    return 0
  fi

  if [[ -f "$PROJECT_ROOT/.husky/pre-commit" ]]; then
    log_pass "Husky pre-commit hook installed"
  elif [[ -f "$PROJECT_ROOT/.git/hooks/pre-commit" ]]; then
    log_pass "Git pre-commit hook installed"
  else
    log_warn "No pre-commit hook installed (optional)"
  fi
  return 0
}

check_directories() {
  log_info "Checking required skill directories in $SKILL_ROOT..."
  local required_dirs=("references" "scripts" "examples" "resources")
  local missing=0

  for dir in "${required_dirs[@]}"; do
    if [[ -d "$SKILL_ROOT/$dir" ]]; then
      log_pass "Directory exists: $dir"
    else
      log_fail "Missing directory: $dir"
      missing=1
    fi
  done

  return $missing
}

check_skill_manifest() {
  log_info "Checking SKILL.md manifest..."
  if [[ ! -f "$SKILL_ROOT/SKILL.md" ]]; then
    log_fail "SKILL.md not found in $SKILL_ROOT"
    return 1
  fi

  if head -n 1 "$SKILL_ROOT/SKILL.md" | tr -d '\r' | grep -q "^---$"; then
    log_pass "SKILL.md has YAML frontmatter"
  else
    log_fail "SKILL.md missing YAML frontmatter"
    return 1
  fi

  local required_fields=("name" "description")
  local missing_fields=0

  for field in "${required_fields[@]}"; do
    if grep -q "^${field}:" "$SKILL_ROOT/SKILL.md"; then
      log_pass "SKILL.md has $field"
    else
      log_fail "SKILL.md missing required field: $field"
      missing_fields=1
    fi
  done

  if [[ -f "$SKILL_ROOT/LICENSE" ]]; then
    log_pass "LICENSE present"
  else
    log_warn "LICENSE not found in $SKILL_ROOT"
  fi

  return $missing_fields
}

main() {
  parse_args "$@"

  log_info "Starting pre-flight checks..."
  echo

  local failed=0

  check_node_version || failed=1
  check_package_manager || failed=1
  check_dependencies || failed=1
  check_typescript || failed=1
  check_eslint || failed=1
  check_prettier || failed=1
  check_secrets || failed=1
  check_git_hooks || failed=1
  check_directories || failed=1
  check_skill_manifest || failed=1

  echo
  if [[ "$failed" -eq 0 ]]; then
    log_pass "All pre-flight checks passed!"
    exit 0
  else
    log_fail "Some checks failed. Review output above."
    exit 1
  fi
}

main "$@"
