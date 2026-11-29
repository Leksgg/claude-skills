#!/usr/bin/env bash
# Links every skill in this repo into ~/.claude/skills using symbolic links (Linux and macOS).
# Same behaviour as install.ps1, which stays as the Windows version.
# Each folder in skills/ that contains a SKILL.md is linked as ~/.claude/skills/<name>.
# Because it is a link, edits in the repo are live in Claude Code without reinstalling.
# Nothing is downloaded and no other files are touched.
# --uninstall removes only the links that point into this repo; skill contents are never deleted.
#
# Usage:
#   scripts/install.sh [--uninstall] [--dest DIR]
set -euo pipefail

uninstall=false
user_skills="$HOME/.claude/skills"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --uninstall) uninstall=true; shift ;;
    --dest) user_skills="${2:?Missing value for --dest.}"; shift 2 ;;
    -h|--help) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

repo_skills="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/skills"

if $uninstall; then
  [[ -d "$user_skills" ]] || exit 0
  for entry in "$user_skills"/*; do
    [[ -L "$entry" ]] || continue
    if [[ "$(readlink "$entry")" == "$repo_skills/"* ]]; then
      rm -- "$entry"   # removes the link itself, never the target contents
      echo "removed  $(basename "$entry")"
    fi
  done
  exit 0
fi

mkdir -p -- "$user_skills"
for skill in "$repo_skills"/*/; do
  skill="${skill%/}"
  [[ -f "$skill/SKILL.md" ]] || continue
  name="$(basename "$skill")"
  link="$user_skills/$name"
  if [[ -e "$link" || -L "$link" ]]; then
    if [[ -L "$link" && "$(readlink "$link")" == "$skill" ]]; then
      echo "ok       $name"
    else
      echo "WARNING: $link already exists and is not a link to this repo; skipped." >&2
    fi
    continue
  fi
  ln -s -- "$skill" "$link"
  echo "linked   $name -> $link"
done
