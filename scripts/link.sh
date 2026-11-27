#!/usr/bin/env bash
# Links the working tree as @local/fancy-cv:0.0.0, the development version.
# Documents that import 0.0.0 always see the current code; documents on a
# released version (a frozen copy, see install.sh) stay untouched.
#
#   scripts/link.sh   # then: #import "@local/fancy-cv:0.0.0": *
set -euo pipefail
source "$(dirname "$0")/common.sh"

if [[ "$version" != "$dev_version" ]]; then
  echo "error: typst.toml says $version, so this checkout is a release, not the" >&2
  echo "       development version. Install releases as copies: scripts/install.sh v$version" >&2
  exit 1
fi

dest="$packages_dir/local/$name/$dev_version"
if [[ -e "$dest" && ! -L "$dest" ]]; then
  echo "error: $dest is a copy, remove it first: scripts/uninstall.sh $dev_version" >&2
  exit 1
fi
mkdir -p "$(dirname "$dest")"
ln -sfn "$PWD" "$dest"
echo "Linked working tree as @local/$name:$dev_version"
