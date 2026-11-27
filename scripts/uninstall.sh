#!/usr/bin/env bash
# Removes an installed version (copy or link), or lists what is installed.
#
#   scripts/uninstall.sh          # list installed versions
#   scripts/uninstall.sh 0.1.0    # remove that version
set -euo pipefail
source "$(dirname "$0")/common.sh"

dir="$packages_dir/local/$name"
target=${1:-}
if [[ -z "$target" ]]; then
  echo "Installed in $dir:"
  for v in "$dir"/*; do
    [[ -e "$v" || -L "$v" ]] || continue
    if [[ -L "$v" ]]; then echo "  $(basename "$v")  → $(readlink "$v")"; else echo "  $(basename "$v")"; fi
  done
  exit 0
fi
is_version "$target" || { echo "error: '$target' is not a version like 1.2.3" >&2; exit 1; }
[[ -e "$dir/$target" || -L "$dir/$target" ]] || { echo "error: $target is not installed" >&2; exit 1; }
rm -rf "${dir:?}/${target:?}" # removes a link itself, never what it points to
echo "Removed @local/$name:$target"
