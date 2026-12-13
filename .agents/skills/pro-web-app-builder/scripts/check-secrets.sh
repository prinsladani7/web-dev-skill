#!/usr/bin/env bash
# check-secrets.sh — Scan for secrets in codebase
# Usage: ./scripts/check-secrets.sh [--fix] [--ci] [--path PATH]
# Exit codes: 0 = clean, 1 = secrets found, 2 = usage error

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
if git -C "$SKILL_ROOT" rev-parse --show-toplevel >/dev/null 2>&1; then
  DEFAULT_SCAN_PATH="$(git -C "$SKILL_ROOT" rev-parse --show-toplevel)"
else
  DEFAULT_SCAN_PATH="$SKILL_ROOT"
fi

FIX_MODE=false
CI_MODE=false
SCAN_PATH="$DEFAULT_SCAN_PATH"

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
Usage: $0 [--fix] [--ci] [--path PATH]

Scan for secrets in the codebase.

Options:
  --fix       Show remediation guidance when secrets are found
  --ci        CI mode: exit 1 on any finding
  --path PATH Scan specific path (default: repository or skill root)
  --help      Show this help
EOF
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case $1 in
      --fix) FIX_MODE=true ;;
      --ci) CI_MODE=true ;;
      --path)
        if [[ $# -lt 2 ]]; then
          log_fail "--path requires an argument"
          exit 2
        fi
        SCAN_PATH="$2"
        shift
        ;;
      --help) usage; exit 0 ;;
      *) log_fail "Unknown option: $1"; usage; exit 2 ;;
    esac
    shift
  done
}

# Portable pattern arrays (Bash 3.2+ compatible, no declare -A)
PATTERN_NAMES=(
  "AWS Access Key"
  "AWS Temp Key"
  "Stripe Live Secret"
  "Stripe Test Secret"
  "Stripe Live Publishable"
  "Supabase Secret Key"
  "GitHub PAT (classic)"
  "GitHub Fine-grained PAT"
  "GitHub OAuth Token"
  "GitHub User Token"
  "GitHub Server Token"
  "GitHub Refresh Token"
  "Slack Bot Token"
  "Slack User Token"
  "Slack App Token"
  "Google API Key"
  "Google OAuth Token"
  "RSA Private Key"
  "EC Private Key"
  "DSA Private Key"
  "OpenSSH Private Key"
  "PGP Private Key"
  "JWT Token"
  "SendGrid Key"
  "Mailgun Key"
  "Twilio SID"
  "Vercel Token"
  "Netlify Token"
  "New Relic Key"
  "Sentry DSN"
  "Credentialed Database URL"
  "Generic Hardcoded Secret"
)

PATTERN_REGEXES=(
  "AKIA[0-9A-Z]{16}"
  "ASIA[0-9A-Z]{16}"
  "sk_live_[a-zA-Z0-9]{24,}"
  "sk_test_[a-zA-Z0-9]{24,}"
  "pk_live_[a-zA-Z0-9]{24,}"
  "sb_secret_[a-zA-Z0-9_-]{20,}"
  "ghp_[a-zA-Z0-9]{36}"
  "github_pat_[a-zA-Z0-9_]{22,}"
  "gho_[a-zA-Z0-9]{36}"
  "ghu_[a-zA-Z0-9]{36}"
  "ghs_[a-zA-Z0-9]{36}"
  "ghr_[a-zA-Z0-9]{36}"
  "xoxb-[0-9]{10,13}-[0-9]{10,13}-[a-zA-Z0-9]{24}"
  "xoxp-[0-9]{10,13}-[0-9]{10,13}-[0-9]{10,13}-[a-zA-Z0-9]{24,}"
  "xoxa-[0-9]{10,13}-[0-9]{10,13}-[a-zA-Z0-9]{24}"
  "AIza[0-9A-Za-z_-]{35}"
  "ya29\\.[0-9A-Za-z_-]{20,}"
  "-----BEGIN RSA PRIVATE KEY-----"
  "-----BEGIN EC PRIVATE KEY-----"
  "-----BEGIN DSA PRIVATE KEY-----"
  "-----BEGIN OPENSSH PRIVATE KEY-----"
  "-----BEGIN PGP PRIVATE KEY BLOCK-----"
  "eyJ[a-zA-Z0-9_-]{10,}\\.eyJ[a-zA-Z0-9_-]{10,}\\.[a-zA-Z0-9_-]{10,}"
  "SG\\.[a-zA-Z0-9_-]{22}\\.[a-zA-Z0-9_-]{43}"
  "key-[0-9a-zA-Z]{32}"
  "AC[0-9a-f]{32}"
  "vercel_[a-zA-Z0-9]{20,}"
  "nfp_[a-zA-Z0-9]{32}"
  "NRAK-[A-Z0-9]{27}"
  "https://[a-f0-9]{32}@[a-zA-Z0-9.-]+/[0-9]+"
  "(postgres|postgresql|mysql|mongodb|mongodb\\+srv|redis)://[^[:space:]:\"']+:[^[:space:]@\"']{6,}@"
  "(password|secret|api_key|apikey)[[:space:]]*[:=][[:space:]]*[\"'][^\"'$<\\[]{12,}[\"']"
)

should_skip_file() {
  local file="$1"
  local base
  base="$(basename "$file")"

  case "$file" in
    */.git/*|*/node_modules/*|*/__pycache__/*|*/dist/*|*/build/*) return 0 ;;
  esac

  case "$base" in
    *.log|*.lock|*.sum|*.min.js|*.min.css|*.pyc|*.png|*.jpg|*.jpeg|*.gif|*.ico|*.woff|*.woff2|*.pdf|*.zip) return 0 ;;
    *.example|*.template|*.sample) return 0 ;;
    check-secrets.sh|preflight.sh|verify-links.mjs|release-report.py) return 0 ;;
  esac

  return 1
}

main() {
  parse_args "$@"

  if [[ ! -e "$SCAN_PATH" ]]; then
    log_fail "Scan path does not exist: $SCAN_PATH"
    exit 2
  fi

  log_info "Scanning for secrets in: $SCAN_PATH"
  echo

  local files=()
  while IFS= read -r -d '' file; do
    if ! should_skip_file "$file"; then
      files+=("$file")
    fi
  done < <(find "$SCAN_PATH" -type f -print0)

  local files_scanned="${#files[@]}"
  local total_findings=0

  if [[ "$files_scanned" -gt 0 ]]; then
    local idx=0
    local count="${#PATTERN_NAMES[@]}"

    while [[ "$idx" -lt "$count" ]]; do
      local name="${PATTERN_NAMES[$idx]}"
      local pattern="${PATTERN_REGEXES[$idx]}"
      local matches
      matches=$(grep -InHE "$pattern" "${files[@]}" 2>/dev/null || true)
      if [[ -n "$matches" ]]; then
        while IFS= read -r match_line; do
          [[ -z "$match_line" ]] && continue
          if [[ "$match_line" == *"example"* || "$match_line" == *"your-"* || "$match_line" == *"[REDACTED]"* || "$match_line" == *"xxxx"* ]]; then
            continue
          fi
          local file_and_line="${match_line%:*}"
          log_fail "[$name] $file_and_line (matched secret pattern)"
          total_findings=$((total_findings + 1))
        done <<< "$matches"
      fi
      idx=$((idx + 1))
    done
  fi

  echo
  log_info "Scanned $files_scanned files"

  if [[ "$total_findings" -eq 0 ]]; then
    log_pass "No secrets detected"
    exit 0
  else
    log_fail "Found $total_findings potential secret(s)"
    if [[ "$FIX_MODE" == true ]]; then
      log_warn "Remove detected secrets and rotate exposed credentials immediately."
      log_warn "Use git-filter-repo if secrets were committed to git history."
    fi
    exit 1
  fi
}

main "$@"
