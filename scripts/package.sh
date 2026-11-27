#!/usr/bin/env bash
# Copies the files that make up the package to <packages-dir>/fancy-cv/<version>.
#
#   scripts/package.sh ~/.local/share/typst/packages/local   # install as @local (Linux)
#   scripts/package.sh "$tmp"                                 # build a release archive
#
# Tests, scripts and CI config stay behind; docs/ is copied because README.md
# links to it (typst.toml excludes it from a Typst Universe bundle).
set -euo pipefail
cd "$(dirname "$0")/.."

target=${1:?usage: scripts/package.sh <packages-dir>}
name=$(sed -n 's/^name *= *"\(.*\)"/\1/p' typst.toml)
version=$(sed -n 's/^version *= *"\(.*\)"/\1/p' typst.toml)
dest="$target/$name/$version"

rm -rf "$dest"
mkdir -p "$dest"
cp -r typst.toml lib.typ src assets template docs README.md LICENSE THIRD-PARTY-NOTICES.md CHANGELOG.md thumbnail.png "$dest/"
# PDFs compiled while trying out the template are not part of it
find "$dest/template" -name '*.pdf' -delete
echo "$dest"
