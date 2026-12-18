#!/usr/bin/env bash
set -euo pipefail

: "${RELEASE_TAG:?RELEASE_TAG is required}"

notes="$RUNNER_TEMP/release-notes.md"
bash "$(dirname "$0")"/verify-release-notes.sh

printf '\n\n' >> "$notes"
if [[ -n "${PREVIOUS_TAG:-}" ]]; then
  echo "**Full changelog:** [$PREVIOUS_TAG...$RELEASE_TAG]($GITHUB_SERVER_URL/$GITHUB_REPOSITORY/compare/$PREVIOUS_TAG...$RELEASE_TAG)" >> "$notes"
else
  echo "**Commit history:** [$RELEASE_TAG]($GITHUB_SERVER_URL/$GITHUB_REPOSITORY/commits/$RELEASE_TAG)" >> "$notes"
fi

cat "$notes" >> "$GITHUB_STEP_SUMMARY"
