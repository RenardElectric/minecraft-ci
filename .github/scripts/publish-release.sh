#!/usr/bin/env bash
set -euo pipefail

: "${MOD_NAME:?}"
bash "$(dirname "$0")"/prepare-release.sh

if [[ $(git rev-parse HEAD) != "$GITHUB_SHA" ]] ||
   [[ $(git ls-remote --refs origin "$GITHUB_REF") != "$GITHUB_SHA"$'\t'"$GITHUB_REF" ]]; then
  echo '::error::The branch changed during the build. Start a new release.'
  exit 1
fi
tags=$(git ls-remote --refs origin "refs/tags/$RELEASE_VERSION")
if [[ -n "$tags" ]] || gh release view "$RELEASE_VERSION" --repo "$GITHUB_REPOSITORY" >/dev/null 2>&1; then
  echo '::error::Tag or release already exists.'
  exit 1
fi

mod_id=$(sed -n 's/^mod_id=//p' gradle.properties | tr -d '\r')
base="release-assets/$mod_id-$RELEASE_VERSION"
jars=("$base.jar")
if [[ -s "$base-sources.jar" ]]; then jars+=("$base-sources.jar"); fi
notes=release-inputs/release-notes.md
if [[ ! -s "$notes" ]] || ! unzip -p "$base.jar" fabric.mod.json |
    jq -e --arg id "$mod_id" --arg version "$RELEASE_VERSION" '.id == $id and .version == $version' >/dev/null; then
  echo '::error::Missing release notes or incorrect Fabric mod JAR.'
  exit 1
fi

# Only publish the version bump after the build and release notes have succeeded.
if ! git diff --quiet -- gradle.properties; then
  git -c user.name='github-actions[bot]' -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
    commit -m "chore: release $RELEASE_VERSION" -- gradle.properties
  git push origin "HEAD:$GITHUB_REF"
fi

args=()
if [[ "${RELEASE_VERSION%%+*}" == *-* ]]; then
  args+=(--prerelease)
fi
url=$(gh release create "$RELEASE_VERSION" "${jars[@]}" --repo "$GITHUB_REPOSITORY" \
  --target "$(git rev-parse HEAD)" --title "$MOD_NAME $RELEASE_VERSION" --notes-file "$notes" "${args[@]}")
echo "Published [$MOD_NAME $RELEASE_VERSION]($url)" >> "$GITHUB_STEP_SUMMARY"
