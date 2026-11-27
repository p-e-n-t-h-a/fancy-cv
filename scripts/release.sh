#!/usr/bin/env bash
# Creates a release locally; pushing is up to you.
#
#   scripts/release.sh 0.2.0
#
# 1. checks: clean working tree, development version 0.0.0, new version is
#    higher than the last tag, CHANGELOG.md has a section "## [0.2.0]"
# 2. sets 0.2.0 in typst.toml, the template and the README, dates the
#    changelog section if it says "unreleased", runs the tests
# 3. commits "Release 0.2.0" and tags it v0.2.0
# 4. sets typst.toml and the template back to 0.0.0 and commits that
#    (the README keeps showing the latest release)
set -euo pipefail
source "$(dirname "$0")/common.sh"

new=${1:?usage: scripts/release.sh <major.minor.patch>}
die() { echo "error: $*" >&2; exit 1; }

is_version "$new" || die "'$new' is not a version like 1.2.3 (Typst allows no suffixes)"
[[ "$new" != "$dev_version" ]] || die "$dev_version is the development version"
[[ "$version" == "$dev_version" ]] || die "typst.toml says $version, expected the development version $dev_version"
[[ -z "$(git status --porcelain)" ]] || die "the working tree has uncommitted changes"
git rev-parse --verify --quiet "refs/tags/v$new" >/dev/null && die "tag v$new already exists"
last=$(latest_release)
if [[ -n "$last" && "$(printf '%s\n%s\n' "$last" "$new" | sort -V | tail -n1)" != "$new" ]]; then
  die "$new is not higher than the last release $last"
fi
grep -qE "^## \[$new\]" CHANGELOG.md || die "CHANGELOG.md has no section '## [$new]'"

readme=$(readme_versions)
[[ $(wc -l <<<"$readme") -eq 1 ]] || die "README.md mentions several versions: $(echo $readme)"

# Undo the version changes if anything below fails before the first commit
trap 'git checkout -- typst.toml README.md template CHANGELOG.md' ERR

echo "== Releasing $name $new"
set_version "$dev_version" "$new" typst.toml template/*.typ
set_version "$readme" "$new" README.md
perl -pi -e "s/^## \[\Q$new\E\] - unreleased\$/## [$new] - $(date +%F)/" CHANGELOG.md

scripts/test.sh

git add typst.toml README.md template CHANGELOG.md
git commit -q -m "Release $new"
git tag -a "v$new" -m "$name $new"
trap - ERR

set_version "$new" "$dev_version" typst.toml template/*.typ
git add typst.toml template
git commit -q -m "Back to development version $dev_version"

echo
echo "Done: v$new is tagged, main is back on $dev_version. Next:"
echo "  git push origin HEAD v$new     # the release workflow builds the GitHub release"
echo "  scripts/install.sh v$new       # install it for your own documents"
