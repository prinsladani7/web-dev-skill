#!/usr/bin/env bash
# install.sh — Install pro-web-app-builder skill for Antigravity and/or Claude Code
# Usage: ./install.sh [--project DIR | --global] [--target antigravity|claude|all] [--dry-run]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_NAME="pro-web-app-builder"
SOURCE_DIR="${SCRIPT_DIR}/.agents/skills/${SKILL_NAME}"

MODE=""
PROJECT_DIR=""
TARGET="antigravity"
DRY_RUN=false

usage() {
  cat <<EOF
Usage: $0 [OPTIONS]

Install the '${SKILL_NAME}' skill into a project workspace or global config.

Options:
  --project DIR                 Install into a project directory (default: current directory if neither --project nor --global is passed)
  --global                      Install into user home global config
  --target antigravity|claude|all
                                Target tool layout (default: antigravity)
                                  antigravity -> .agents/skills/${SKILL_NAME} (or ~/.gemini/config/skills/${SKILL_NAME})
                                  claude      -> .claude/skills/${SKILL_NAME} (or ~/.claude/skills/${SKILL_NAME})
                                  all         -> installs both targets
  --dry-run                     Print actions without copying files
  --help                        Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project)
      if [[ $# -lt 2 ]]; then
        echo "Error: --project requires a directory path" >&2
        exit 2
      fi
      MODE="project"
      PROJECT_DIR="$2"
      shift
      ;;
    --global)
      MODE="global"
      ;;
    --target)
      if [[ $# -lt 2 ]]; then
        echo "Error: --target requires a value (antigravity|claude|all)" >&2
        exit 2
      fi
      TARGET="$2"
      shift
      ;;
    --dry-run)
      DRY_RUN=true
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 2
      ;;
  esac
  shift
done

if [[ ! -f "${SOURCE_DIR}/SKILL.md" ]]; then
  echo "Error: Skill source not found at ${SOURCE_DIR}" >&2
  exit 1
fi

if [[ -z "$MODE" ]]; then
  MODE="project"
  PROJECT_DIR="$(pwd)"
fi

case "$TARGET" in
  antigravity|claude|all) ;;
  *)
    echo "Error: Invalid --target '${TARGET}'. Expected antigravity, claude, or all." >&2
    exit 2
    ;;
esac

install_to() {
  local dest="$1"
  if [[ "$DRY_RUN" == true ]]; then
    echo "[DRY-RUN] Would install '${SKILL_NAME}' -> ${dest}"
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  rm -rf "$dest"
  cp -R "$SOURCE_DIR" "$dest"
  # Ensure shell scripts remain executable on POSIX systems
  if [[ -d "${dest}/scripts" ]]; then
    chmod +x "${dest}/scripts/"*.sh 2>/dev/null || true
  fi
  echo "[OK] Installed '${SKILL_NAME}' -> ${dest}"
}

if [[ "$MODE" == "project" ]]; then
  if [[ ! -d "$PROJECT_DIR" ]]; then
    if [[ "$DRY_RUN" == true ]]; then
      echo "[DRY-RUN] Would create directory ${PROJECT_DIR}"
    else
      mkdir -p "$PROJECT_DIR"
    fi
  fi
  if [[ "$TARGET" == "antigravity" || "$TARGET" == "all" ]]; then
    install_to "${PROJECT_DIR}/.agents/skills/${SKILL_NAME}"
  fi
  if [[ "$TARGET" == "claude" || "$TARGET" == "all" ]]; then
    install_to "${PROJECT_DIR}/.claude/skills/${SKILL_NAME}"
  fi
else
  if [[ "$TARGET" == "antigravity" || "$TARGET" == "all" ]]; then
    install_to "${HOME}/.gemini/config/skills/${SKILL_NAME}"
  fi
  if [[ "$TARGET" == "claude" || "$TARGET" == "all" ]]; then
    install_to "${HOME}/.claude/skills/${SKILL_NAME}"
  fi
fi
