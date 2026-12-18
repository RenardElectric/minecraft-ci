#!/usr/bin/env bash
set -euo pipefail

# Reject CLI diagnostics, unexpected prose, empty sections and injected links.
awk '
  BEGIN { split("Highlights|New features|Improvements|Bug fixes|Compatibility", headings, /[|]/) }
  /^[[:space:]]*$/ { next }
  $0 == "This release contains internal maintenance only." && !section && !maintenance { maintenance=1; next }
  maintenance { exit 1 }
  /^## / {
    if (section && !bullets) exit 1
    section++
    while (section <= 5 && $0 != "## " headings[section]) section++
    if (section > 5) exit 1
    bullets=0; next
  }
  /^- [^[:space:]]/ && section && !/https?:|\]\(|<[^>]+>|@[[:alnum:]]|```/ { bullets++; next }
  { exit 1 }
  END { if (!maintenance && !bullets) exit 1 }
' "$RUNNER_TEMP/release-notes.md" || {
  echo '::error::Expected release headings with bullets or the maintenance-only sentence.'
  exit 1
}
