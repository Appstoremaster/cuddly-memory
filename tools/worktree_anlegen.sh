#!/usr/bin/env bash
# Legt für jeden Agenten einen eigenen Git-Worktree mit eigenem Branch an.
# Nur für lokale Arbeit außerhalb Freebuffs gedacht (Freebuff: ein Ordner, ein Branch je Chat).
# Nutzung: tools/worktree_anlegen.sh [basis-branch] [zielordner]
set -euo pipefail

BASIS="${1:-main}"
ZIEL="${2:-../hofzauber-worktrees}"
REPO="$(git rev-parse --show-toplevel)"

for n in 1 2 3 4 5 6; do
  BRANCH="agent-${n}/arbeit"
  PFAD="${ZIEL}/agent-${n}"
  if [ ! -d "$PFAD" ]; then
    git -C "$REPO" worktree add -b "$BRANCH" "$PFAD" "$BASIS"
    echo "Worktree agent-${n}: $PFAD (Branch $BRANCH)"
  else
    echo "Worktree agent-${n} existiert schon: $PFAD"
  fi
done
