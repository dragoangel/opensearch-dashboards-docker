#!/usr/bin/env bash
# Refreshes patches/<pr>.patch from its upstream pull request and removes the
# patches that the pinned version already contains.
set -euo pipefail

cd "$(dirname "$0")/.."
repo=opensearch-project/OpenSearch-Dashboards
version="$(cat build.opensearch-dashboards.lock)"

for patch in patches/*.patch; do
  [ -e "$patch" ] || continue
  pr="$(basename "$patch" .patch)"
  merge_sha="$(gh api "repos/$repo/pulls/$pr" --jq 'select(.merged) | .merge_commit_sha')"
  if [ -n "$merge_sha" ]; then
    status="$(gh api "repos/$repo/compare/$version...$merge_sha" --jq .status)"
    if [ "$status" = behind ] || [ "$status" = identical ]; then
      rm "$patch"
      echo "#$pr: in $version, removed"
      continue
    fi
  fi
  gh pr diff "$pr" --repo "$repo" --patch > "$patch"
  echo "#$pr: refreshed"
done
