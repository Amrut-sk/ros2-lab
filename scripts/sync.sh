#!/usr/bin/env bash
# Commit everything and push to GitHub (CI builds the workspace on push).
#   scripts/sync.sh "message"      (defaults to a timestamped message)
set -euo pipefail
cd "$(dirname "$0")/.."

msg="${1:-Update workspace $(date +%F\ %H:%M)}"

git add -A
if git diff --cached --quiet; then
  echo "Nothing to commit."
else
  git commit -m "$msg"
fi
git pull --rebase --autostash origin main
git push origin main
