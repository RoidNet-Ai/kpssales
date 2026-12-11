#!/usr/bin/env bash
# Refuse to commit while the tree holds files nobody staged.
#
# A commit labelled as one change should carry that change and nothing else. Twice on
# 2026-12-11 a `git add -A` swept untracked work into a commit that had nothing to do with
# it - once a test for behaviour the app did not have yet, once a helper file - and both
# times CI found it after the fact rather than the commit finding it before.
#
# This runs before the gates and names every path it found, because a refusal that does not
# say which file caused it teaches nothing and gets worked around.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2
untracked=$(git ls-files --others --exclude-standard)
if [ -n "$untracked" ]; then
  echo "REFUSED: the tree holds untracked files, so a commit here could sweep in work that is not part of this change:"
  printf '%s\n' "$untracked" | sed 's/^/  /'
  echo "Stage what belongs in this commit by name, or remove what does not, then run this again."
  exit 1
fi
echo "untracked files: none"
