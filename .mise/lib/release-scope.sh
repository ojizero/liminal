#!/usr/bin/env bash
# Release and version helpers for the CI and publish tasks.
#
# The v* tags on the Forge are the source of truth for released versions, so
# these helpers need a clone with all tags.

set -euo pipefail

current_version() {
  tr -d '[:space:]' < VERSION
}

version_lt() {
  local left=$1
  local right=$2

  [[ "$left" != "$right" && "$(printf '%s\n' "$left" "$right" | sort -V | head -1)" == "$left" ]]
}

released_version() {
  local -a tags
  mapfile -t tags < <(git tag -l 'v*' --sort=-v:refname)

  if [[ "${#tags[@]}" -gt 0 ]]; then
    echo "${tags[0]#v}"
  fi
}

version_tagged_at_head() {
  local version=$1

  [[ -n "$(git tag --points-at HEAD -l "v$version")" ]]
}

assert_version_not_behind_release() {
  local current=$1
  local released=$2

  if [[ -n "$released" ]] && version_lt "$current" "$released"; then
    echo "::error::VERSION ($current) is behind the latest release (v$released). Update VERSION to match or exceed the release tag."
    exit 1
  fi
}
