#!/usr/bin/env bash
set -euo pipefail

AGENTS_ARG="auto"
TARGET_HOME="${HOME}"
DRY_RUN=0
RULE_ONLY=0
SKILL_ONLY=0

usage() {
  cat <<'EOF'
Usage: uninstall.sh [OPTIONS]

Remove spec-hint marker blocks and/or installed Agent Skill directories.

Options:
  --agents auto|all|LIST       Target agents: auto, all, or comma-separated
                               from claude,codex,agy (default: auto)
  --home DIR                   Override target home directory (default: $HOME)
  --rule-only                  Remove only the global rule marker block
  --skill-only                 Remove only the Agent Skill directory
  --dry-run                    Preview actions without modifying any files
  -h, --help                   Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --agents)
      AGENTS_ARG="${2:-}"
      shift 2
      ;;
    --home)
      TARGET_HOME="${2:-}"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --rule-only)
      RULE_ONLY=1
      shift
      ;;
    --skill-only)
      SKILL_ONLY=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: Unknown option '$1'" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ $RULE_ONLY -eq 1 && $SKILL_ONLY -eq 1 ]]; then
  echo "Error: --rule-only and --skill-only cannot be used together" >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 is required for safe marker removal." >&2
  exit 1
fi

resolve_agents() {
  local arg="$1"
  local -a out=()

  if [[ "$arg" == "all" ]]; then
    out=(claude codex agy)
  elif [[ "$arg" == "auto" ]]; then
    [[ -d "$TARGET_HOME/.claude" ]] && out+=(claude)
    [[ -d "$TARGET_HOME/.codex" ]] && out+=(codex)
    [[ -d "$TARGET_HOME/.gemini" ]] && out+=(agy)
    if [[ ${#out[@]} -eq 0 ]]; then
      echo "No supported agent directories found under $TARGET_HOME (.claude, .codex, .gemini)."
      exit 0
    fi
  else
    IFS=',' read -r -a raw_list <<< "$arg"
    for item in "${raw_list[@]}"; do
      item="${item// /}"
      case "$item" in
        claude|codex|agy)
          out+=("$item")
          ;;
        "")
          ;;
        *)
          echo "Error: Unsupported agent '$item'. Choose from: claude, codex, agy" >&2
          exit 1
          ;;
      esac
    done
    if [[ ${#out[@]} -eq 0 ]]; then
      echo "Error: No valid agents specified." >&2
      exit 1
    fi
  fi

  printf '%s\n' "${out[@]}"
}

rule_paths_for_agent() {
  local agent="$1"
  case "$agent" in
    claude)
      echo "$TARGET_HOME/.claude/CLAUDE.md"
      echo "$TARGET_HOME/CLAUDE.md"
      ;;
    codex)
      echo "$TARGET_HOME/.codex/AGENTS.md"
      ;;
    agy)
      echo "$TARGET_HOME/.gemini/config/GEMINI.md"
      echo "$TARGET_HOME/.gemini/GEMINI.md"
      ;;
  esac
}

skill_dir_for_agent() {
  local agent="$1"
  case "$agent" in
    claude) echo "$TARGET_HOME/.claude/skills/spec-hint" ;;
    codex)  echo "$TARGET_HOME/.codex/skills/spec-hint" ;;
    agy)    echo "$TARGET_HOME/.gemini/skills/spec-hint" ;;
  esac
}

remove_rule_block() {
  local target="$1"
  local mode="apply"
  [[ $DRY_RUN -eq 1 ]] && mode="dry-run"

  python3 - "$target" "$mode" <<'PY'
import re
import sys
from pathlib import Path

target = Path(sys.argv[1])
dry_run = sys.argv[2] == "dry-run"

if not target.exists():
    sys.exit(0)

START = "<!-- spec-hint:start -->"
END = "<!-- spec-hint:end -->"
orig = target.read_text(encoding="utf-8", errors="replace")
pattern = re.compile(re.escape(START) + r".*?" + re.escape(END) + r"\n?", re.DOTALL)
match = pattern.search(orig)
if not match:
    print(f"  rule not present: {target}")
    sys.exit(0)

before = orig[: match.start()]
after = orig[match.end() :]

if before and not after:
    # Remove only the single blank-line separator inserted before the block.
    if before.endswith("\n\n"):
        updated = before[:-1]
    else:
        updated = before
elif not before and after:
    updated = after.lstrip("\n")
else:
    # Block was in the middle: collapse excess separator newlines cleanly.
    if before.endswith("\n\n") and after.startswith("\n"):
        updated = before[:-1] + after
    elif before.endswith("\n") and not after.startswith("\n"):
        updated = before + after
    else:
        updated = before + after

if dry_run:
    if updated == "":
        print(f"  [dry-run] would remove empty rule file: {target}")
    else:
        print(f"  [dry-run] would remove spec-hint block from: {target}")
    sys.exit(0)

if updated == "":
    target.unlink()
    print(f"  removed empty rule file: {target}")
else:
    target.write_text(updated, encoding="utf-8")
    print(f"  removed spec-hint block: {target}")
PY
}

remove_skill_dir() {
  local sdir="$1"
  if [[ -L "$sdir" ]]; then
    if [[ $DRY_RUN -eq 1 ]]; then
      echo "  [dry-run] would unlink skill symlink: $sdir"
    else
      rm -f "$sdir"
      echo "  unlinked skill symlink (target preserved): $sdir"
    fi
  elif [[ -d "$sdir" ]]; then
    if [[ $DRY_RUN -eq 1 ]]; then
      echo "  [dry-run] would remove skill dir: $sdir"
    else
      rm -rf "$sdir"
      echo "  removed skill dir: $sdir"
    fi
  else
    echo "  skill not present: $sdir"
  fi
}

AGENTS_LIST=()
while IFS= read -r a; do
  [[ -n "$a" ]] && AGENTS_LIST+=("$a")
done < <(resolve_agents "$AGENTS_ARG")

echo "Uninstalling spec-hint (home=$TARGET_HOME)..."
for agent in "${AGENTS_LIST[@]}"; do
  echo "[$agent]"
  if [[ $SKILL_ONLY -eq 0 ]]; then
    while IFS= read -r rpath; do
      [[ -n "$rpath" ]] && remove_rule_block "$rpath"
    done < <(rule_paths_for_agent "$agent")
  fi
  if [[ $RULE_ONLY -eq 0 ]]; then
    remove_skill_dir "$(skill_dir_for_agent "$agent")"
  fi
done

echo "Done."
