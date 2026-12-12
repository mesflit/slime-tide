#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
gh auth status
if ! git rev-parse --git-dir >/dev/null 2>&1; then
  git init -b main
  git add .github .gitignore README.md *.gd *.cfg *.tscn *.godot icon.svg github-build.sh
  git commit -m "Slime Tide Android"
fi
if ! git remote get-url origin >/dev/null 2>&1; then
  gh repo create mesflit/slime-tide --private --source=. --remote=origin
fi
git push -u origin main
gh repo view --json url --jq '.url + "/actions"'
