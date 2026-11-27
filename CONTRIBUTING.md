# Contributing to fancy-cv

Thanks for your interest! Bug reports, ideas and pull requests are all welcome.
For larger changes, please open an issue first so we can agree on the approach.

## Setup

You need [Typst](https://github.com/typst/typst) 0.15 or newer. Extra fonts
are optional: put them into `fonts/` (ignored by Git), or point `FONT_PATH`
at a folder that has them.

[just](https://just.systems) is optional; every recipe is a script in `scripts/`.

```sh
just test           # or: scripts/test.sh
just images         # or: scripts/images.sh
just try            # create and compile a project from the template
just link           # use the working tree as @local/fancy-cv:0.0.0
```

## Project layout

```
lib.typ               public API: everything users can import
src/theme.typ         themes, make-theme, catppuccin, shared configuration
src/layout.typ        cv, letter, sidebar-page, header band, page setup
src/components.typ    section, timeline, skills, tags, …
src/publications.typ  publication list from BibTeX (via citegeist)
src/fit.typ           fit-to-page
src/i18n.typ          words and date formats per language
src/icons.typ         inline SVG icons
assets/               files used by the package as is, e.g. the official ORCID iD icon
template/             what `typst init` copies; no personal data, MIT-0
tests/                test documents, run by scripts/test.sh
docs/                 README images, rendered by scripts/images.sh
THIRD-PARTY-NOTICES.md  licences and trademark notes for third-party material
```

## Guidelines

- **Components read the theme from `config`** (a state set by `cv`/`letter`)
  and take `color: auto | int | color`. Keep it that way, so a new theme
  recolours everything.
- **No hard-coded colours** in components; use the theme's roles (`text`,
  `muted`, `primary`, …). If a new role is needed, add it to `make-theme` *and*
  `catppuccin`, the test in `tests/themes.typ` checks they match.
- **Public functions get a doc comment** (`///`) with their parameters, and new
  features a line in the README and in `CHANGELOG.md` under *Unreleased*.
- **Add or extend a test** in `tests/` for every change; it should at least
  compile the new feature. Assertions with `assert` are welcome.
- **Third-party material** (icons, palettes, fonts, …) needs a licence that
  allows redistribution. Add its source and full licence text to
  `THIRD-PARTY-NOTICES.md`. New icons should come from Lucide; if a Lucide icon
  is derived from Feather (see the list in Lucide's licence), it is also
  covered by Feather's MIT notice, so add its name there.
- **No brand logos**, except unchanged official files used as their owner's
  guidelines allow (like the ORCID iD icon).
- If you change the look, run `scripts/images.sh` and commit the new images.
- Format Typst code like the existing code (2 spaces, trailing commas).

## Adding a language

Add an entry to `i18n` in `src/i18n.typ` with all keys of `en`, then mention
the language in the README.

## Versioning

Typst has no version ranges: every import names one exact version, and Typst
reads it from `<package-dir>/local/fancy-cv/<version>/`. Typst also checks that
the version in that folder's `typst.toml` matches the folder name. The project
uses this layout:

```
<package-dir>/local/fancy-cv/
├── 0.0.0  → ~/…/fancy-cv     development version: a link to the working tree
├── 0.1.0/                    released versions: frozen copies of their tags
└── 0.2.0/
```

- **Between releases, the repository is on `0.0.0`**: `typst.toml` and the
  template imports say `0.0.0`. Real version numbers only exist in release
  commits and their tags. (Typst allows no suffixes like `-dev`, so `0.0.0` is
  the marker for "not a release".)
- **`just link`** links the working tree as `@local/fancy-cv:0.0.0`. Import
  `0.0.0` in a document to work against the current code.
- **`just install vX.Y.Z`** installs a release as a frozen copy. Documents
  pinned to it never change, and several releases can be installed side by side.
- **`just uninstall`** lists what is installed (copies and links),
  `just uninstall X.Y.Z` removes one.
- **The README always shows the latest release**, never `0.0.0`, because users
  read it on GitHub. `scripts/test.sh` checks that the template matches
  `typst.toml` and that the README matches the latest tag.

Version numbers follow [SemVer](https://semver.org/). Before 1.0: breaking
changes bump the minor version (0.1.x → 0.2.0), everything else the patch.
Write breaking changes under *Changed* in `CHANGELOG.md`, with what users have
to change.

## Releasing

1. In `CHANGELOG.md`, move the *Unreleased* entries to a new section
   `## [X.Y.Z] - unreleased` and commit. Run `scripts/images.sh` first if the
   look changed.
2. `just release X.Y.Z` (or `scripts/release.sh X.Y.Z`) does the rest locally:
   - checks: clean working tree, on `0.0.0`, `X.Y.Z` higher than the last
     tag, changelog section present
   - sets `X.Y.Z` in `typst.toml`, the template and the README, replaces
     "unreleased" in the changelog with today's date, runs the tests (and
     undoes everything if they fail)
   - commits *Release X.Y.Z*, tags `vX.Y.Z`, then sets `typst.toml` and the
     template back to `0.0.0` and commits that
3. `git push origin HEAD vX.Y.Z`. The release workflow checks that the tag
   matches `typst.toml`, runs the tests and creates a GitHub release with
   `fancy-cv-X.Y.Z.tar.gz`, which users unpack into their local package folder.
4. `just install vX.Y.Z` to use the release in your own documents, and move
   them over by changing the version in their import.

The package already follows the [Typst Universe](https://typst.app/universe)
rules (manifest, thumbnail, licences, no relative imports in the template).
Submitting it there later only needs the imports switched from `@local` to
`@preview` (in a release commit, as Universe has no `0.0.0`) and a pull request to [typst/packages](https://github.com/typst/packages)
with the output of `scripts/package.sh`.
