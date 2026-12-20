#!/bin/bash
# Writes a release tag's version into package.json and package-lock.json, so
# the published package carries it.
#
# Usage: scripts/set_version.sh <tag>
#
# The repository keeps the version at a placeholder, and release.yml runs
# this before publishing. The tag must be vX.Y.Z.

set -euo pipefail

readonly TAG_PATTERN='^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <tag>" >&2
  exit 2
fi
readonly tag="$1"
if ! [[ "$tag" =~ $TAG_PATTERN ]]; then
  echo "error: invalid release tag '$tag'" >&2
  exit 1
fi
readonly version="${tag#v}"

cd "$(dirname "$0")/.."

npm version --no-git-tag-version --allow-same-version "$version" >/dev/null

written="$(node -p 'require("./package.json").version')"
if [[ "$written" != "$version" ]]; then
  echo "error: package.json has version '$written', want '$version'" >&2
  exit 1
fi
echo "Set package.json and package-lock.json to $version"
