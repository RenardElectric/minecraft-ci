#!/usr/bin/env bash
set -euo pipefail

: "${DEFAULT_BRANCH:?}"
: "${RELEASE_VERSION:?}"

if [[ "$GITHUB_REF" != "refs/heads/$DEFAULT_BRANCH" ]]; then
  echo "::error::Run releases from the default branch ($DEFAULT_BRANCH)."
  exit 1
fi

# Apply exactly the same version edit in the read-only build and the publish job.
number='(0|[1-9][0-9]*)'
pre="($number|[0-9]*[A-Za-z-][0-9A-Za-z-]*)"
meta='[0-9A-Za-z-]+'
semver="^$number\.$number\.$number(-$pre(\.$pre)*)?(\+$meta(\.$meta)*)?$"
if [[ ! "$RELEASE_VERSION" =~ $semver ]] || ! git check-ref-format "refs/tags/$RELEASE_VERSION"; then
  echo '::error::Expected a semantic version such as 1.2.3 or 1.2.3-beta.1.'
  exit 1
fi

if [[ $(grep -c '^mod_version=' gradle.properties) != 1 ]]; then
  echo '::error::Expected exactly one mod_version in gradle.properties.'
  exit 1
fi
sed -i -E "s/^mod_version=[^\r]*(\r?)$/mod_version=$RELEASE_VERSION\1/" gradle.properties
