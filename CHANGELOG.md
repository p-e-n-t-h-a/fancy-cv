# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.1.0] - unreleased

### Added

- `cv` and `letter` documents with a header band, portrait or monogram and contact details
- Building blocks: `sidebar-page`, `section`, `side-section`, `timeline`, `profile`, `fact`,
  `languages`, `skills`, `tags`, `awards`, `chip`, `tag`, `signature`, `icon`
- Themes: `make-theme` derives a complete theme from your own colours; ready-made themes
  `ocean`, `plum`, `forest`, `ember`, `graphite`, `midnight` and the four Catppuccin flavours
- `publications` reads a BibTeX file and highlights your name; label and badge colours
  are configurable (`kind-colors`, `award-color`)
- `fit-to-page` tightens the spacing so a page doesn't spill over; spacing levels can
  set exact values
- English and German labels and dates
- No font dependency: uses the document's font, or any font passed with `font`
- Installation as a local package (`@local/fancy-cv`), with release archives on GitHub;
  scripts to install several releases side by side and to link the development version `0.0.0`

[Unreleased]: https://github.com/p-e-n-t-h-a/fancy-cv/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/p-e-n-t-h-a/fancy-cv/releases/tag/v0.1.0
