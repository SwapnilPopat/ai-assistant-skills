#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

SOURCE_ROOT="$SCRIPT_DIR/../skills"
CLEAN=0
EXISTING_ONLY=0
target_roots=()

# Usage:
#   sync-skills.sh [source_root] [target_root ...] [--existing-only] [--clean]
# Empty string placeholders are ignored for backward compatibility.
if [[ $# -gt 0 ]]; then
  if [[ "$1" != "--clean" && -n "$1" ]]; then
    SOURCE_ROOT="$1"
    shift
  elif [[ -z "$1" ]]; then
    shift
  fi
fi

for arg in "$@"; do
  if [[ "$arg" == "--clean" ]]; then
    CLEAN=1
  elif [[ "$arg" == "--existing-only" ]]; then
    EXISTING_ONLY=1
  elif [[ -n "$arg" ]]; then
    target_roots+=("$arg")
  fi
done

if [[ ${#target_roots[@]} -eq 0 ]]; then
  target_roots=(
    "$HOME/.copilot/skills"
    "$HOME/.antigravity/skills"
    "$HOME/.claude/skills"
    "$HOME/.codex/skills"
  )
fi

if [[ ! -d "$SOURCE_ROOT" ]]; then
  echo "Source skills folder not found: $SOURCE_ROOT" >&2
  exit 1
fi

SOURCE_ROOT="$(cd "$SOURCE_ROOT" && pwd)"

shopt -s nullglob
mapfile -t source_skill_files < <(find "$SOURCE_ROOT" -type f -name "SKILL.md" | sort)

if [[ ${#source_skill_files[@]} -eq 0 ]]; then
  echo "No SKILL.md files found under $SOURCE_ROOT"
  exit 0
fi

declare -A all_skill_dirs=()
for skill_file in "${source_skill_files[@]}"; do
  source_dir="$(dirname "$skill_file")"
  all_skill_dirs["$source_dir"]=1
done

declare -A source_skill_dirs=()
while IFS= read -r source_dir; do
  [[ -z "$source_dir" ]] && continue

  ancestor="$(dirname "$source_dir")"
  nested_skill=0
  while [[ "$ancestor" != "$SOURCE_ROOT" && "$ancestor" != "/" ]]; do
    if [[ -n "${all_skill_dirs[$ancestor]+x}" ]]; then
      nested_skill=1
      break
    fi
    ancestor="$(dirname "$ancestor")"
  done

  if [[ "$nested_skill" -eq 1 ]]; then
    continue
  fi

  skill_name="$(basename "$source_dir")"

  if [[ -n "${source_skill_dirs[$skill_name]+x}" && "${source_skill_dirs[$skill_name]}" != "$source_dir" ]]; then
    echo "Duplicate skill folder names detected under $SOURCE_ROOT: $skill_name" >&2
    echo "Skill folder names must be unique because target folders are flat." >&2
    exit 1
  fi

  source_skill_dirs["$skill_name"]="$source_dir"
done < <(printf '%s\n' "${!all_skill_dirs[@]}" | sort)

mapfile -t skill_names < <(printf '%s\n' "${!source_skill_dirs[@]}" | sort)

synced_target_count=0

for target_root in "${target_roots[@]}"; do
  if [[ "$EXISTING_ONLY" -eq 1 && ! -d "$target_root" ]]; then
    echo "Skipping missing target $target_root (--existing-only)"
    continue
  fi

  mkdir -p "$target_root"
  declare -A keep=()

  for skill_name in "${skill_names[@]}"; do
    source_dir="${source_skill_dirs[$skill_name]}"
    destination="$target_root/$skill_name"
    keep["$skill_name"]=1

    mkdir -p "$destination"

    if command -v rsync >/dev/null 2>&1; then
      if [[ "$CLEAN" -eq 1 ]]; then
        rsync -a --delete "$source_dir/" "$destination/"
      else
        rsync -a "$source_dir/" "$destination/"
      fi
    else
      if [[ "$CLEAN" -eq 1 ]]; then
        rm -rf "$destination"
        mkdir -p "$destination"
      fi
      cp -R "$source_dir/." "$destination/"
    fi

    echo "Synced $skill_name -> $target_root"
  done

  if [[ "$CLEAN" -eq 1 ]]; then
    for target_dir in "$target_root"/*/; do
      target_dir="${target_dir%/}"
      name="$(basename "$target_dir")"
      if [[ -z "${keep[$name]+x}" ]]; then
        rm -rf "$target_dir"
        echo "Removed stale skill $name from $target_root"
      fi
    done
  fi

  echo "Done. Skills synced to $target_root"
  synced_target_count=$((synced_target_count + 1))
done

if [[ "$EXISTING_ONLY" -eq 1 && "$synced_target_count" -eq 0 ]]; then
  echo "No existing target folders found. Nothing to sync."
fi
