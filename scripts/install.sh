#!/usr/bin/env bash
# Installs a frozen copy of the package as @local/fancy-cv:<version>.
#
#   scripts/install.sh v0.1.0   # from a git tag (or any commit)
#   scripts/install.sh          # a copy of the working tree (0.0.0 between releases;
#                               # for development, scripts/link.sh is handier)
#
# Each version gets its own folder, so several can be installed side by side.
set -euo pipefail
source "$(dirname "$0")/common.sh"

ref=${1:-}
if [[ -z "$ref" ]]; then
  scripts/package.sh "$packages_dir/local" >/dev/null
  echo "Installed working tree as @local/$name:$version"
  exit 0
fi

git rev-parse --verify --quiet "$ref^{commit}" >/dev/null \
  || { echo "error: '$ref' is no tag or commit here (see: git tag)" >&2; exit 1; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git archive "$ref" | tar -x -C "$tmp"
ref_version=$(sed -n 's/^version *= *"\(.*\)"/\1/p' "$tmp/typst.toml")
if [[ "$ref" == v* && "${ref#v}" != "$ref_version" ]]; then
  echo "error: $ref has version $ref_version in its typst.toml" >&2
  exit 1
fi
"$tmp/scripts/package.sh" "$packages_dir/local" >/dev/null
echo "Installed $ref as @local/$name:$ref_version"
