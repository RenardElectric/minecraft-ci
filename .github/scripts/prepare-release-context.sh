#!/usr/bin/env bash
set -euo pipefail

# Include older v-prefixed releases but not unrelated upstream tags.
previous=$(git describe --tags --abbrev=0 --match '[0-9]*.[0-9]*.[0-9]*' \
  --match 'v[0-9]*.[0-9]*.[0-9]*' HEAD 2>/dev/null || true)
if [[ -n "$previous" ]]; then
  base="refs/tags/$previous"
else
  base=$(git hash-object -t tree /dev/null)
fi
# Keep CI, tests, developer notes and other unrelated files out of the prompt.
git diff --no-ext-diff --no-textconv --find-renames "$base" HEAD -- \
  src/main src/client gradle.properties build.gradle > "$RUNNER_TEMP/changes.diff"
{
  echo "previous_tag=$previous"
  if [[ -s "$RUNNER_TEMP/changes.diff" ]]; then echo 'changed=true'; fi
} >> "$GITHUB_OUTPUT"
