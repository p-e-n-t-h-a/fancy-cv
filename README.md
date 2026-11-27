# fancy-cv

[![CI](https://github.com/p-e-n-t-h-a/fancy-cv/actions/workflows/ci.yml/badge.svg)](https://github.com/p-e-n-t-h-a/fancy-cv/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

A colourful two-column CV and a matching cover letter for [Typst](https://typst.app).
Build your own colour theme from a single colour, or pick a ready-made one.

<p align="center">
  <img src="docs/cv-1.png" width="32%" alt="First page of the example CV">
  <img src="docs/cv-2.png" width="32%" alt="Second page of the example CV">
  <img src="docs/letter.png" width="32%" alt="Example cover letter">
</p>

- **Your colours**: `make-theme` turns one or two colours into a complete theme, light or dark
- **Building blocks** instead of a fixed form: timelines, skill tags, languages, awards, …
- **Publication list** straight from your BibTeX file
- **Fits the page**: page 2 tightens its spacing by itself before it spills over
- **English and German** out of the box

## Installation

fancy-cv is installed as a local package, `@local/fancy-cv`. You need the
[Typst CLI](https://github.com/typst/typst) 0.15 or newer (or an editor that
uses it); local packages don't work in the [typst.app](https://typst.app) web
app. On the first compile, Typst downloads the one dependency,
[citegeist](https://typst.app/universe/package/citegeist) (for the publication
list), from Typst Universe and caches it.

Put the package into Typst's local package folder,
`<data-dir>/typst/packages/local/fancy-cv/0.2.0`, where `<data-dir>` is

| System  | `<data-dir>`                       |
| ------- | ---------------------------------- |
| Linux   | `~/.local/share` (or `$XDG_DATA_HOME`) |
| macOS   | `~/Library/Application Support`    |
| Windows | `%APPDATA%`                        |

Pick one of these ways:

- **Clone a release** (Linux shown):
  ```sh
  git clone --depth 1 --branch v0.2.0 https://github.com/p-e-n-t-h-a/fancy-cv \
    ~/.local/share/typst/packages/local/fancy-cv/0.2.0
  ```
- **Download** `fancy-cv-0.2.0.tar.gz` from the
  [releases](https://github.com/p-e-n-t-h-a/fancy-cv/releases) and unpack it into that folder.
- **From a clone** of this repository: `scripts/install.sh v0.2.0` (or
  `just install v0.2.0` with [just](https://just.systems)).

## Versions and upgrading

Every release is installed into its own folder, so several versions can live
side by side:

```
<data-dir>/typst/packages/local/fancy-cv/
├── 0.1.0/       ← a CV that imports version 0.1.0 uses this one
└── 0.2.0/       ← and a CV that imports 0.2.0 this one
```

A document always uses exactly the version in its import. Installing a new
release therefore never changes a CV you already have; you upgrade when you
want to:

1. Read the [changelog](CHANGELOG.md). Anything you have to adapt is listed
   under *Changed*.
2. Install the new version next to the old one (see [Installation](#installation)).
3. Change the version in the imports. In a project made from the template,
   these are at the top of `me.typ`, `cv.typ` and `letter.typ`.
4. Compile and check the result. To go back, change the imports back.
5. Once nothing uses the old version anymore, delete its folder, or run
   `scripts/uninstall.sh <version>` in a clone (without a version, it lists
   what is installed).

Version numbers follow [Semantic Versioning](https://semver.org/). While the
package is below 1.0, a new minor version (0.1 → 0.2) may need changes to your
document; patch versions (0.1.0 → 0.1.1) only fix things.

**The development version.** The `main` branch always carries the version
`0.0.0`; real version numbers only exist in releases. To try unreleased
changes, clone the repository and run `scripts/link.sh` (or `just link`). It
links the clone as version `0.0.0`, so a document importing that version sees
every change immediately. It isn't meant for the CV you send out. How
releases are made is described under [Versioning](CONTRIBUTING.md#versioning).

## Getting started

```sh
typst init @local/fancy-cv:0.2.0 my-cv
cd my-cv
typst watch cv.typ
```

You get four files:

| File               | What it is                                                      |
| ------------------ | --------------------------------------------------------------- |
| `me.typ`           | name, contact details, language and theme, shared by both documents |
| `cv.typ`           | the CV                                                          |
| `letter.typ`       | the cover letter                                                |
| `publications.bib` | example publications; delete the section if you have none      |

### Font

fancy-cv doesn't depend on any font: it uses the font of your document, which
is Typst's default unless you set one. For a modern look, pass a font you have
installed, e.g. `font: "Inter"` (or a list of fallbacks), to `cv` and `letter`.

## Usage

```typ
#import "@local/fancy-cv:0.2.0": *

#show: cv.with(
  name: "Alex Doe",
  title: "Software Engineer",
  photo: image("photo.jpg"), // or leave it out to show your initials
  contact: (email: "alex@example.com", phone: "+49 30 1234567", github: "alexdoe"),
  theme: make-theme(primary: rgb("#2a9d8f")),
)

#sidebar-page[
  // main column
  #section("Experience", icon: "briefcase")
  #timeline(
    (title: [Example Corp], role: [Engineer], date: "2022 – now", body: [- Built things]),
  )
][
  // sidebar
  #side-section("Languages", icon: "globe")
  #languages((name: [English], level: "C1"))
]

#pagebreak()
#section("Projects", icon: "code")
// …
```

### Document options

`cv` and `letter` share these parameters:

| Parameter         | Default          | Description                                                        |
| ----------------- | ---------------- | ------------------------------------------------------------------ |
| `name`            | required         | your name, also written into the PDF metadata                      |
| `title`           | `none`           | job title or degree under the name                                 |
| `photo`           | `none`           | e.g. `image("photo.jpg")`, shown round                             |
| `monogram`        | `auto`           | shown without a photo; `auto` uses your initials, `none` hides it  |
| `contact`         | `(:)`            | see [Contact details](#contact-details)                            |
| `contact-columns` | `2`              | columns of the contact block                                       |
| `theme`           | `themes.ocean`   | see [Themes](#themes)                                              |
| `lang`            | `"en"`           | `"en"` or `"de"`: hyphenation, dates and the few words the package writes |
| `labels`          | `(:)`            | override single words, e.g. `(cv: "Resume")`; see `i18n` for the keys |
| `font`            | `auto`           | font family or list of fallbacks; `auto` keeps the document's font |
| `paper`           | `"a4"`           | any Typst paper size, e.g. `"us-letter"`                           |
| `layout`          | `(:)`            | override `margin-x`, `margin-top`, `margin-bottom`, `sidebar-width`, `sidebar-gap` |

`letter` also takes `recipient`, `subject`, `place` and `date` (defaults to today).
To share your details between both documents, keep them in a dictionary and
spread it, as the template does: `#show: letter.with(..me, subject: [..])`.

### Contact details

`contact` is a dictionary with any of these fields, shown in the order you write them:

| Field      | Example                   | Shown as                     |
| ---------- | ------------------------- | ---------------------------- |
| `email`    | `"alex@example.com"`      | link to write an email       |
| `phone`    | `"+49 30 1234567"`        | text                         |
| `address`  | `[Street 1, Berlin]`      | text                         |
| `website`  | `"example.com"`           | link                         |
| `github`   | `"alexdoe"`               | `github.com/alexdoe`         |
| `linkedin` | `"alexdoe"`               | `linkedin.com/in/alexdoe`    |
| `orcid`    | `"0000-0002-1825-0097"`   | iD with the ORCID iD icon    |

`linkedin` uses the plain `link` icon, because LinkedIn doesn't allow redrawn
versions of its logo. Want the logo anyway? Download the official one from
LinkedIn and pass it as a custom entry: `(icon: image("linkedin.png"), body: ..)`.

For anything else, use an array and add entries with your own icon (and,
optionally, colour; by default the icons cycle through the theme's accents):

```typ
contact: (
  (email: "alex@example.com"),
  (icon: "calendar", body: [Available from June], color: 3),
)
```

### Building blocks

| Function                              | What it does                                                       |
| ------------------------------------- | ------------------------------------------------------------------ |
| `sidebar-page[main][side]`            | main column and sidebar side by side, with the sidebar background  |
| `section(title, icon:, color:)`       | heading in the main column                                         |
| `side-section(title, icon:, color:)`  | heading in the sidebar                                             |
| `timeline(..entries, color:, gap:)`   | entries `(title:, role:, grade:, date:, body:)`; only `title` is required |
| `profile(body)`                       | short introduction with an accent bar                              |
| `fact(icon, body, color:)`            | a line with an icon, e.g. birthday or nationality                  |
| `languages(..items, color:)`          | items `(name:, level:)`                                            |
| `skills(..groups, color:)`            | groups `(group:, items:)`; `items` is an array or `"A, B, C"`      |
| `tags(..items, color:)`               | items are text or `(name:, icon:)`                                 |
| `awards(..items, color:)`             | items `(title:, date:, body:)` for the sidebar                     |
| `publications(bib, keys:, highlight:, awards:, color:, kind-colors:, award-color:)` | see [Publications](#publications) |
| `fit-to-page(body, levels:)`          | see [Keeping the length](#keeping-the-length)                      |
| `chip(body, color:)`, `tag(body, icon:, color:)` | small labels                                            |
| `signature(place-date, name)`         | place, date and a line to sign on                                  |
| `icon(name, color:, size:)`           | an inline icon                                                     |
| `format-date(date, lang:)`            | `"June 1, 2026"` / `"1. Juni 2026"`                                 |

Lists with a single entry don't need a trailing comma: `timeline((title: [..]))` works.

### Themes

<img src="docs/themes.png" alt="The built-in themes">

Every `color` parameter takes:

- `auto`: the theme's primary colour,
- an **integer**: the theme's accent colours by index, e.g. `color: 2`,
- or **any colour**, e.g. `color: rgb("#e63946")`.

Use indices and a new theme recolours the whole document.

**Your own colours** are the main idea. `make-theme` derives the greys, the
backgrounds and a set of matching accents from your colours:

```typ
theme: make-theme(primary: rgb("#b5179e")),
theme: make-theme(primary: rgb("#264653"), secondary: rgb("#e76f51")),
theme: make-theme(primary: rgb("#2a9d8f"), dark: true),          // for screens
theme: make-theme(primary: red, accents: (red, blue, green)),    // exact accents
theme: make-theme(primary: rgb("#0077b6"), neutral: none, stripe: none),
```

| `make-theme` option | Description                                                             |
| ------------------- | ----------------------------------------------------------------------- |
| `primary`           | main accent: job title, highlighted author, portrait ring               |
| `secondary`         | links and gradients; default: `primary` shifted in hue                  |
| `accents`           | colours picked by index; default: hues spread around the two above      |
| `dark`              | dark page with light text                                               |
| `paper`             | page colour                                                             |
| `neutral`           | hue that tints the greys (an angle); `auto` uses `primary`, `none` gives pure greys |
| `stripe`            | the bar at the top: a colour, gradient, array of colours or `none`      |

**Ready-made themes** are in `themes`: `ocean` (default), `plum`, `forest`,
`ember`, `graphite`, `midnight` (dark), and the four
[Catppuccin](https://catppuccin.com) flavours `catppuccin-latte`,
`catppuccin-frappe`, `catppuccin-macchiato` and `catppuccin-mocha`.
For other Catppuccin accents, use `catppuccin(flavor: "mocha", primary: "peach", secondary: "green")`;
`catppuccin(tinted: true)` gives Latte its own base colour instead of white paper.

A theme is a plain dictionary, so you can change single colours:
`themes.forest + (paper: rgb("#fbfaf7"))`.

### Publications

```typ
#publications(
  read("publications.bib"),
  keys: ("doe2023", "doe2019"),          // optional: which entries, in this order
  highlight: "Doe",                       // your family name, shown in bold
  awards: ("doe2019": [Best Paper]),      // badges on single entries
)
```

Without `keys`, every entry is listed, newest first. Journal articles,
conference papers, theses and books get a matching label; DOIs become links.
`kind-colors: (journal: 0, conference: 6)` sets the colours of these labels,
`award-color` the colour of the badges.

### Keeping the length

Wrap the content of a page in `fit-to-page[..]`. If it doesn't fit on the rest
of the page, the spacing (and at the tightest levels the text size) of the
package's components shrinks step by step. If even the tightest level is not
enough, the content flows onto the next page.

The steps are set by `levels`, roomiest first. Each level scales all spacing
(`space`) and text sizes (`size`), and can set exact values instead:

```typ
#fit-to-page(levels: (
  (space: 1.0),
  (entry-gap: 7pt, section-above: 16pt, pub-text: 8.5pt, top: -8pt),
))[ .. ]
```

Exact keys: `section-above`, `section-below`, `entry-gap`, `entry-title`,
`entry-text`, `pub-gap`, `pub-title`, `pub-text`, and `top` (extra space before
the content, may be negative).

To make sure you never send a three-page CV by accident, check the page count
in a script:

```sh
typst eval 'query(<fancy-cv-pages>).first().value' --in cv.typ     # number of pages
typst eval 'query(<fancy-cv-density>).map(m => m.value)' --in cv.typ  # 0 = normal spacing
```

### Icons

Built-in icons: `mail`, `phone`, `pin`, `globe`, `link`, `github`, `user`, `users`, `cake`, `calendar`, `flag`, `briefcase`, `cap`, `cpu`, `code`,
`sparkles`, `star`, `award`, `heart`, `book`, `pen`, `mountain`, `dice`,
`music`, `camera`, `bike`, `plane`, `coffee`, `utensils` and `orcid`.

Anywhere an icon is expected, you can also pass the inner markup of a 24×24
stroke SVG (for example copied from [lucide.dev](https://lucide.dev)) or any
content such as `image("logo.svg")`.

## Contributing

Bug reports, ideas and pull requests are welcome, see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

The package is licensed under the [MIT License](LICENSE). The files in
`template/`, which become your own CV, are licensed under
[MIT-0](LICENSE), so you can use and share your CV without any attribution.

Third-party material, with full licence texts in
[THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md):

- Icons from [Lucide](https://lucide.dev), ISC License (some derived from
  [Feather](https://feathericons.com), MIT License)
- Colour palettes from [Catppuccin](https://catppuccin.com), MIT License
- The official ORCID iD icon, used unchanged according to the
  [ORCID brand guidelines](https://info.orcid.org/brand-guidelines/).
  ORCID™, the ORCID logo, and iD logo are trademarks of ORCID, Inc.

GitHub is a trademark of GitHub, Inc. fancy-cv is not affiliated with or
endorsed by ORCID, GitHub or any other trademark owner.
