#!/usr/bin/env bash
set -euo pipefail

notes="$RUNNER_TEMP/release-notes.md"
diff_file="$RUNNER_TEMP/changes.diff"
[[ -f "$diff_file" ]] || { echo '::error::Release diff missing.'; exit 1; }
if [[ ! -s "$diff_file" ]]; then
  echo 'This release contains internal maintenance only.' > "$notes"
  exit 0
fi

# Run outside the checkout. Supply the diff on stdin, never as shell arguments.
# Copilot only returns text; the shell writes the file.
workspace=$(mktemp -d)
mkdir -p "$workspace/.github/agents"
cp "$(dirname "$0")"/../agents/release-notes.agent.md "$workspace/.github/agents/"
cd "$workspace"
copilot --agent=release-notes --model="${RELEASE_NOTES_MODEL:-auto}" \
  --silent \
  --available-tools= --disable-builtin-mcps --no-custom-instructions \
  --sync-session=off --no-auto-update --no-ask-user \
  < "$diff_file" > "$notes"
