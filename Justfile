# Development tasks, run with https://just.systems — or call the scripts directly.

# Optional folder with extra fonts for tests and images
export FONT_PATH := env("FONT_PATH", "fonts")

# List all recipes
default:
    @just --list

# Compile the tests and the template and run all checks
test:
    scripts/test.sh

# Render thumbnail.png and the README images in docs/
images:
    scripts/images.sh

# Install a frozen copy of a release: `just install v0.1.0`
install ref="":
    scripts/install.sh {{ref}}

# Link the working tree as the development version @local/fancy-cv:0.0.0
link:
    scripts/link.sh

# Remove an installed version, or list them all without an argument
uninstall version="":
    scripts/uninstall.sh {{version}}

# Release a version locally: commit, tag vX.Y.Z, back to 0.0.0 (push yourself)
release version:
    scripts/release.sh {{version}}

# Create a project from the working tree's template and compile it (leaves your installs alone)
try dir="/tmp/fancy-cv-try":
    #!/usr/bin/env bash
    set -euo pipefail
    pkgs=$(mktemp -d)
    TYPST_PACKAGE_PATH="$pkgs" scripts/install.sh
    rm -rf "{{dir}}"
    typst init --package-path "$pkgs" "@local/fancy-cv:$(sed -n 's/^version *= *"\(.*\)"/\1/p' typst.toml)" "{{dir}}"
    typst compile --package-path "$pkgs" "{{dir}}/cv.typ"
    echo "→ {{dir}}/cv.pdf"
