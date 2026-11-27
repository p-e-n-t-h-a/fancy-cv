#!/usr/bin/env bash
# Runs the test suite: compiles every test and the template, then checks the
# layout metadata and that the version numbers fit together (see "Versioning"
# in CONTRIBUTING.md).
#
#   scripts/test.sh                 # uses the system fonts
#   FONT_PATH=fonts scripts/test.sh # with extra fonts from ./fonts
set -euo pipefail
source "$(dirname "$0")/common.sh"

out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

typst_args=(--root .)
if [[ -d "${FONT_PATH:-}" ]]; then typst_args+=(--font-path "$FONT_PATH"); fi

failed=0
fail() { echo "  FAIL: $*" >&2; failed=1; }


echo "Tests"
for test in tests/*.typ; do
  echo "  ${test}"
  log=$(typst compile "${typst_args[@]}" "$test" "$out/$(basename "$test" .typ).pdf" 2>&1) || fail "$test does not compile"
  if grep -q "converge" <<<"$log"; then fail "$test: layout did not converge"; fi
  if grep -q "^error" <<<"$log"; then echo "$log" >&2; fi
done

# Template, imported through the package path exactly as users will see it
echo "Template"
mkdir -p "$out/packages/local/$name"
ln -s "$PWD" "$out/packages/local/$name/$version"
template_args=(--package-path "$out/packages")
if [[ -d "${FONT_PATH:-}" ]]; then template_args+=(--font-path "$FONT_PATH"); fi
for file in template/*.typ; do
  grep -q "^#show:" "$file" || continue # skip shared files like me.typ
  echo "  ${file}"
  typst compile "${template_args[@]}" "$file" "$out/template-$(basename "$file" .typ).pdf" \
    || fail "$file does not compile"
done

# Values of the metadata with a label, as JSON
query() { typst eval "${@:3}" "query($2).map(m => m.value)" --in "$1"; }

echo "Layout"
levels=$(query tests/fit.typ "<fancy-cv-density>" "${typst_args[@]}" | tr -d '[:space:]')
pages=$(query tests/fit.typ "<fancy-cv-pages>" "${typst_args[@]}" | tr -d '[:space:][]')
[[ "$levels" =~ ^\[0,[1-9],[0-9]\]$ ]] || fail "fit-to-page chose levels $levels, expected [0,>0,*]"
[[ "$pages" == 3 ]] || fail "fit test has $pages pages, expected 3"
pages=$(query template/cv.typ "<fancy-cv-pages>" "${template_args[@]}" | tr -d '[:space:][]')
[[ "$pages" == 2 ]] || fail "template CV has $pages pages, expected 2"

echo "Versions"
# The template always imports the version in typst.toml (0.0.0 between releases)
while IFS= read -r line; do
  fail "template imports another version than typst.toml ($version): $line"
done < <(grep -rnoE "@local/$name:[0-9]+\.[0-9]+\.[0-9]+" template --include='*.typ' | grep -v ":$version\$" || true)
# The README shows the latest release: the version being released on a release
# commit, otherwise the latest tag (when tags are available)
readme=$(readme_versions)
release=$([[ "$version" != "$dev_version" ]] && echo "$version" || latest_release)
if [[ $(wc -l <<<"$readme") -ne 1 ]]; then
  fail "README.md mentions several versions: $(echo $readme)"
elif [[ -n "$release" && "$readme" != "$release" ]]; then
  fail "README.md shows $readme, but the latest release is $release"
fi

if [[ $failed -ne 0 ]]; then echo "Some checks failed." >&2; exit 1; fi
echo "All checks passed."
