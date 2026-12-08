#!/usr/bin/env bash
set -euo pipefail

if [ -z "${HEAD_REF:-}" ]; then
  echo "::error::github.head_ref is empty; this action must run on a pull_request event" >&2
  exit 1
fi

git config --global user.name "$BOT_NAME"
git config --global user.email "$BOT_EMAIL"
git add -A

if ! git diff --cached --quiet; then
  CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
  git commit -m "$COMMIT_MESSAGE"
  if [ "$CURRENT_BRANCH" != "$HEAD_REF" ]; then
    FIX_COMMIT_SHA=$(git rev-parse HEAD)
    git fetch origin "$HEAD_REF"
    git checkout "$HEAD_REF"
    git cherry-pick "$FIX_COMMIT_SHA"
  fi
  git push origin "$HEAD_REF"
fi
