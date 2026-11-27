#!/usr/bin/env bash
# Renders thumbnail.png (the template preview) and the README images in docs/
# Extra fonts, if your documents use any: FONT_PATH=path/to/fonts scripts/images.sh
set -euo pipefail
cd "$(dirname "$0")/.."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

name=$(sed -n 's/^name *= *"\(.*\)"/\1/p' typst.toml)
version=$(sed -n 's/^version *= *"\(.*\)"/\1/p' typst.toml)
mkdir -p "$tmp/packages/local/$name"
ln -s "$PWD" "$tmp/packages/local/$name/$version"

args=(--package-path "$tmp/packages")
if [[ -d "${FONT_PATH:-}" ]]; then args+=(--font-path "$FONT_PATH"); fi

# Thumbnail: first page of the template, 1754 px high
typst compile "${args[@]}" --pages 1 --ppi 150 template/cv.typ thumbnail.png

# README: both CV pages, the letter and a gallery of all themes
mkdir -p docs
typst compile "${args[@]}" --ppi 110 template/cv.typ "docs/cv-{p}.png"
typst compile "${args[@]}" --ppi 110 template/letter.typ docs/letter.png
typst compile "${args[@]}" --root . --ppi 50 docs/themes.typ "$tmp/theme-{0p}.png"
typst compile --root / --input dir="$tmp" --ppi 100 docs/gallery.typ docs/themes.png

ls -l thumbnail.png docs/*.png
