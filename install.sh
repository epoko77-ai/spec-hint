#!/usr/bin/env bash
set -euo pipefail

RAW_BASE="https://raw.githubusercontent.com/epoko77-ai/spec-hint/main"
LANG_CODE="en"
AGENTS_ARG="auto"
TARGET_HOME="${HOME}"
DRY_RUN=0
RULE_ONLY=0
SKILL_ONLY=0
STATUS_ONLY=0
NO_BACKUP=0

usage() {
  cat <<'EOF'
Usage: install.sh [OPTIONS]

Install the ultra-lightweight spec-hint global rule and Agent Skill.

Options:
  --lang ko|en                 Rule language (default: en)
  --agents auto|all|LIST       Target agents: auto, all, or comma-separated
                               from claude,codex,agy (default: auto)
  --home DIR                   Override target home directory (default: $HOME)
  --rule-only                  Install only the global rule marker block
  --skill-only                 Install only the Agent Skill directory
  --status                     Show installation status (read-only)
  --no-backup                  Skip creating timestamped rule backups
  --dry-run                    Preview actions without modifying any files
  -h, --help                   Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --lang)
      LANG_CODE="${2:-}"
      shift 2
      ;;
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
    --status)
      STATUS_ONLY=1
      shift
      ;;
    --no-backup)
      NO_BACKUP=1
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

if [[ "$LANG_CODE" != "en" && "$LANG_CODE" != "ko" ]]; then
  echo "Error: --lang must be 'en' or 'ko' (got '$LANG_CODE')" >&2
  exit 1
fi

if [[ $RULE_ONLY -eq 1 && $SKILL_ONLY -eq 1 ]]; then
  echo "Error: --rule-only and --skill-only cannot be used together" >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 is required for safe marker updates." >&2
  exit 1
fi

TMP_SRC_DIR=""
cleanup() {
  if [[ -n "$TMP_SRC_DIR" && -d "$TMP_SRC_DIR" ]]; then
    rm -rf "$TMP_SRC_DIR"
  fi
}
trap cleanup EXIT

resolve_source_dir() {
  local self_path="${BASH_SOURCE[0]:-}"
  if [[ -n "$self_path" && -f "$self_path" ]]; then
    local script_dir
    script_dir="$(cd "$(dirname "$self_path")" && pwd)"
    if [[ -f "$script_dir/rules/spec-hint.${LANG_CODE}.md" && -f "$script_dir/SKILL.md" && -f "$script_dir/models.json" ]]; then
      echo "$script_dir"
      return 0
    fi
  fi

  if [[ $STATUS_ONLY -eq 1 ]]; then
    echo ""
    return 0
  fi

  if ! command -v curl >/dev/null 2>&1; then
    echo "Error: Local files not found and curl is unavailable to fetch from GitHub." >&2
    exit 1
  fi

  TMP_SRC_DIR="$(mktemp -d)"
  mkdir -p "$TMP_SRC_DIR/rules" "$TMP_SRC_DIR/references"
  curl -fsSL "$RAW_BASE/rules/spec-hint.${LANG_CODE}.md" -o "$TMP_SRC_DIR/rules/spec-hint.${LANG_CODE}.md"
  curl -fsSL "$RAW_BASE/SKILL.md" -o "$TMP_SRC_DIR/SKILL.md"
  curl -fsSL "$RAW_BASE/references/criteria.md" -o "$TMP_SRC_DIR/references/criteria.md"
  curl -fsSL "$RAW_BASE/models.json" -o "$TMP_SRC_DIR/models.json"
  echo "$TMP_SRC_DIR"
}

resolve_agents() {
  local arg="$1"
  local allow_empty_fallback="${2:-0}"
  local -a out=()

  if [[ "$arg" == "all" ]]; then
    out=(claude codex agy)
  elif [[ "$arg" == "auto" ]]; then
    [[ -d "$TARGET_HOME/.claude" ]] && out+=(claude)
    [[ -d "$TARGET_HOME/.codex" ]] && out+=(codex)
    [[ -d "$TARGET_HOME/.gemini" ]] && out+=(agy)
    if [[ ${#out[@]} -eq 0 ]]; then
      if [[ "$allow_empty_fallback" -eq 1 ]]; then
        out=(claude codex agy)
      else
        echo "No supported agent directories found under $TARGET_HOME (.claude, .codex, .gemini)." >&2
        echo "Pass --agents claude,codex,agy (or --agents all) to install explicitly." >&2
        exit 1
      fi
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

rule_path_for_agent() {
  local agent="$1"
  case "$agent" in
    claude)
      if [[ -f "$TARGET_HOME/.claude/CLAUDE.md" ]]; then
        echo "$TARGET_HOME/.claude/CLAUDE.md"
      elif [[ -f "$TARGET_HOME/CLAUDE.md" ]]; then
        echo "$TARGET_HOME/CLAUDE.md"
      else
        echo "$TARGET_HOME/.claude/CLAUDE.md"
      fi
      ;;
    codex)
      echo "$TARGET_HOME/.codex/AGENTS.md"
      ;;
    agy)
      if [[ -f "$TARGET_HOME/.gemini/config/GEMINI.md" ]]; then
        echo "$TARGET_HOME/.gemini/config/GEMINI.md"
      elif [[ -f "$TARGET_HOME/.gemini/GEMINI.md" ]]; then
        echo "$TARGET_HOME/.gemini/GEMINI.md"
      elif [[ -d "$TARGET_HOME/.gemini/config" ]]; then
        echo "$TARGET_HOME/.gemini/config/GEMINI.md"
      else
        echo "$TARGET_HOME/.gemini/GEMINI.md"
      fi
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

show_status() {
  local -a agents=()
  while IFS= read -r a; do
    [[ -n "$a" ]] && agents+=("$a")
  done < <(resolve_agents "$AGENTS_ARG" 1)

  echo "spec-hint status (home: $TARGET_HOME)"
  for agent in "${agents[@]}"; do
    local rpath sdir rule_state skill_state
    rpath="$(rule_path_for_agent "$agent")"
    sdir="$(skill_dir_for_agent "$agent")"

    if [[ -f "$rpath" ]] && python3 - "$rpath" <<'PY'
import sys
from pathlib import Path
text = Path(sys.argv[1]).read_text(encoding="utf-8", errors="replace")
sys.exit(0 if ("<!-- spec-hint:start -->" in text and "<!-- spec-hint:end -->" in text) else 1)
PY
    then
      rule_state="installed ($rpath)"
    elif [[ -f "$rpath" ]]; then
      rule_state="not installed (file exists: $rpath)"
    else
      rule_state="not installed ($rpath)"
    fi

    if [[ -L "$sdir" ]]; then
      skill_state="symlinked ($sdir -> $(readlink "$sdir"))"
    elif [[ -f "$sdir/SKILL.md" ]]; then
      skill_state="installed ($sdir)"
    else
      skill_state="not installed ($sdir)"
    fi

    echo "  [$agent]"
    echo "    rule : $rule_state"
    echo "    skill: $skill_state"
  done
}

if [[ $STATUS_ONLY -eq 1 ]]; then
  show_status
  exit 0
fi

SRC_DIR="$(resolve_source_dir)"
RULE_SRC="$SRC_DIR/rules/spec-hint.${LANG_CODE}.md"
SKILL_SRC="$SRC_DIR/SKILL.md"
REF_SRC="$SRC_DIR/references/criteria.md"
MODELS_SRC="$SRC_DIR/models.json"

AGENTS_LIST=()
while IFS= read -r a; do
  [[ -n "$a" ]] && AGENTS_LIST+=("$a")
done < <(resolve_agents "$AGENTS_ARG" 0)

upsert_rule() {
  local target="$1"
  local agent="$2"
  local mode="apply"
  [[ $DRY_RUN -eq 1 ]] && mode="dry-run"

  python3 - "$target" "$RULE_SRC" "$NO_BACKUP" "$mode" "$agent" "$MODELS_SRC" <<'PY'
import datetime
import json
import re
import shutil
import sys
from pathlib import Path

target = Path(sys.argv[1])
rule_src = Path(sys.argv[2])
no_backup = sys.argv[3] == "1"
dry_run = sys.argv[4] == "dry-run"
agent = sys.argv[5]
models_src = Path(sys.argv[6])

START = "<!-- spec-hint:start -->"
END = "<!-- spec-hint:end -->"

body = rule_src.read_text(encoding="utf-8").strip()
platforms = json.loads(models_src.read_text(encoding="utf-8")).get("platforms", {})
if agent in platforms:
    cfg = platforms[agent]
    triple = f"{cfg['light']} / {cfg['workhorse']} / {cfg['heavy']}"
    body = body.replace("L/W/H: 1 native model", f"L/W/H: {triple}")
    body = body.replace("소/주/헤: 현재 툴 모델", f"소/주/헤: {triple}")
block = f"{START}\n{body}\n{END}\n"

if target.exists():
    orig = target.read_text(encoding="utf-8", errors="replace")
    pattern = re.compile(re.escape(START) + r".*?" + re.escape(END) + r"\n?", re.DOTALL)
    if pattern.search(orig):
        updated = pattern.sub(block, orig, count=1)
        action = "updated"
    else:
        sep = "" if (not orig or orig.endswith("\n\n")) else ("\n" if orig.endswith("\n") else "\n\n")
        updated = orig + sep + block
        action = "appended"
else:
    updated = block
    action = "created"

if dry_run:
    print(f"  [dry-run] rule {action}: {target}")
    sys.exit(0)

if target.exists() and not no_backup:
    ts = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    bak = Path(f"{target}.spec-hint.bak.{ts}")
    if bak.exists():
        ts_us = datetime.datetime.now().strftime("%Y%m%d-%H%M%S-%f")
        bak = Path(f"{target}.spec-hint.bak.{ts_us}")
    shutil.copy2(target, bak)
    print(f"  backup: {bak}")

target.parent.mkdir(parents=True, exist_ok=True)
target.write_text(updated, encoding="utf-8")
print(f"  rule {action}: {target}")
PY
}

install_skill() {
  local sdir="$1"
  if [[ -L "$sdir" ]]; then
    echo "  warning: $sdir is a symlink; skipping skill install to protect external target"
    return 0
  fi

  if [[ $DRY_RUN -eq 1 ]]; then
    echo "  [dry-run] skill installed: $sdir"
    return 0
  fi

  mkdir -p "$sdir/references"
  cp "$SKILL_SRC" "$sdir/SKILL.md"
  if [[ -f "$REF_SRC" ]]; then
    cp "$REF_SRC" "$sdir/references/criteria.md"
  fi
  echo "  skill installed: $sdir"
}

echo "Installing spec-hint (lang=$LANG_CODE, home=$TARGET_HOME)..."
for agent in "${AGENTS_LIST[@]}"; do
  echo "[$agent]"
  if [[ $SKILL_ONLY -eq 0 ]]; then
    upsert_rule "$(rule_path_for_agent "$agent")" "$agent"
  fi
  if [[ $RULE_ONLY -eq 0 ]]; then
    install_skill "$(skill_dir_for_agent "$agent")"
  fi
done

echo "Done."
