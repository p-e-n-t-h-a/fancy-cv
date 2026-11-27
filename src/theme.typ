// Themes and the shared configuration.
//
// A theme is a plain dictionary of colours, so it can be inspected, modified
// with `+` or written by hand. `make-theme` derives a complete theme from one
// or two colours of your choice; `catppuccin` maps the Catppuccin palettes.

// ── Colour helpers ───────────────────────────────────────────────────────────

#let _oklch(c) = c.oklch().components()

// The same colour with a different OKLCH lightness
#let _with-lightness(c, l) = {
  let (_, chroma, hue, ..) = _oklch(c)
  oklch(l, chroma, hue)
}

#let _clamp(x, lo, hi) = calc.min(calc.max(x, lo), hi)

// ── Building themes ──────────────────────────────────────────────────────────

/// Derives a complete theme from one or two accent colours.
///
/// - primary (color): main accent — job title, highlights, portrait ring.
/// - secondary (color, auto): second accent — links and gradients.
///   Defaults to `primary` rotated by -40° in hue.
/// - accents (array, auto): colours that components pick by index
///   (`color: 2`). Defaults to a spread of hues around the two accents.
/// - dark (bool): dark page with light text, meant for screens.
/// - paper (color, auto): page colour. White, or a deep tinted grey when dark.
/// - neutral (angle, none, auto): hue that tints the greys. `auto` uses the
///   primary's hue, `none` gives pure greys.
/// - stripe (color, gradient, array, none, auto): decorative bar at the top
///   of every page. An array is drawn as equal segments.
#let make-theme(
  primary: rgb("#0369a1"),
  secondary: auto,
  accents: auto,
  dark: false,
  paper: auto,
  neutral: auto,
  stripe: auto,
) = {
  let secondary = if secondary == auto {
    primary.rotate(-40deg, space: oklch)
  } else { secondary }

  // Greys, slightly tinted with the primary hue unless `neutral: none`
  let hue = if neutral == auto { _oklch(primary).at(2) } else { neutral }
  let chroma = if neutral == none { 0 } else { 0.014 }
  let grey(l, c: chroma) = oklch(l, c, if hue == none { 0deg } else { hue })

  // Accents keep their hue but get a lightness that reads well on the page
  let fit(c) = {
    let l = _oklch(c).at(0) / 100%
    _with-lightness(c, if dark { _clamp(l, 0.72, 0.84) } else {
      _clamp(l, 0.42, 0.62)
    } * 100%)
  }
  let primary = fit(primary)
  let secondary = fit(secondary)
  let accents = if accents == auto {
    (
      primary,
      secondary,
      primary.rotate(55deg, space: oklch),
      secondary.rotate(-55deg, space: oklch),
      primary.rotate(110deg, space: oklch),
      secondary.rotate(-110deg, space: oklch),
      primary.rotate(180deg, space: oklch),
    ).map(fit)
  } else { accents }

  if dark {
    (
      dark: true,
      paper: if paper == auto { grey(19%) } else { paper },
      header: grey(15%),
      sidebar: grey(17%),
      rule: grey(30%),
      line: grey(45%),
      faint: grey(62%),
      subtle: grey(76%),
      muted: grey(85%),
      text: grey(93%, c: chroma / 2),
      primary: primary,
      secondary: secondary,
      accents: accents,
      stripe: if stripe == auto { gradient.linear(primary, secondary) } else { stripe },
    )
  } else {
    (
      dark: false,
      paper: if paper == auto { white } else { paper },
      header: grey(95%, c: chroma * 0.8),
      sidebar: grey(97.5%, c: chroma * 0.5),
      rule: grey(88%),
      line: grey(76%),
      faint: grey(60%),
      subtle: grey(46%),
      muted: grey(37%),
      text: grey(27%),
      primary: primary,
      secondary: secondary,
      accents: accents,
      stripe: if stripe == auto { gradient.linear(primary, secondary) } else { stripe },
    )
  }
}

// ── Catppuccin (https://catppuccin.com/palette, MIT) ─────────────────────────

#let _catppuccin-palettes = (
  latte: (
    rosewater: "#dc8a78", flamingo: "#dd7878", pink: "#ea76cb", mauve: "#8839ef",
    red: "#d20f39", maroon: "#e64553", peach: "#fe640b", yellow: "#df8e1d",
    green: "#40a02b", teal: "#179299", sky: "#04a5e5", sapphire: "#209fb5",
    blue: "#1e66f5", lavender: "#7287fd", text: "#4c4f69", subtext1: "#5c5f77",
    subtext0: "#6c6f85", overlay2: "#7c7f93", overlay1: "#8c8fa1", overlay0: "#9ca0b0",
    surface2: "#acb0be", surface1: "#bcc0cc", surface0: "#ccd0da", base: "#eff1f5",
    mantle: "#e6e9ef", crust: "#dce0e8",
  ),
  frappe: (
    rosewater: "#f2d5cf", flamingo: "#eebebe", pink: "#f4b8e4", mauve: "#ca9ee6",
    red: "#e78284", maroon: "#ea999c", peach: "#ef9f76", yellow: "#e5c890",
    green: "#a6d189", teal: "#81c8be", sky: "#99d1db", sapphire: "#85c1dc",
    blue: "#8caaee", lavender: "#babbf1", text: "#c6d0f5", subtext1: "#b5bfe2",
    subtext0: "#a5adce", overlay2: "#949cbb", overlay1: "#838ba7", overlay0: "#737994",
    surface2: "#626880", surface1: "#51576d", surface0: "#414559", base: "#303446",
    mantle: "#292c3c", crust: "#232634",
  ),
  macchiato: (
    rosewater: "#f4dbd6", flamingo: "#f0c6c6", pink: "#f5bde6", mauve: "#c6a0f6",
    red: "#ed8796", maroon: "#ee99a0", peach: "#f5a97f", yellow: "#eed49f",
    green: "#a6da95", teal: "#8bd5ca", sky: "#91d7e3", sapphire: "#7dc4e4",
    blue: "#8aadf4", lavender: "#b7bdf8", text: "#cad3f5", subtext1: "#b8c0e0",
    subtext0: "#a5adcb", overlay2: "#939ab7", overlay1: "#8087a2", overlay0: "#6e738d",
    surface2: "#5b6078", surface1: "#494d64", surface0: "#363a4f", base: "#24273a",
    mantle: "#1e2030", crust: "#181926",
  ),
  mocha: (
    rosewater: "#f5e0dc", flamingo: "#f2cdcd", pink: "#f5c2e7", mauve: "#cba6f7",
    red: "#f38ba8", maroon: "#eba0ac", peach: "#fab387", yellow: "#f9e2af",
    green: "#a6e3a1", teal: "#94e2d5", sky: "#89dceb", sapphire: "#74c7ec",
    blue: "#89b4fa", lavender: "#b4befe", text: "#cdd6f4", subtext1: "#bac2de",
    subtext0: "#a6adc8", overlay2: "#9399b2", overlay1: "#7f849c", overlay0: "#6c7086",
    surface2: "#585b70", surface1: "#45475a", surface0: "#313244", base: "#1e1e2e",
    mantle: "#181825", crust: "#11111b",
  ),
)

/// A theme from one of the Catppuccin flavours.
///
/// - flavor (str): "latte" (light), "frappe", "macchiato" or "mocha" (dark).
/// - primary, secondary (str): accent names, e.g. "mauve", "blue", "peach".
/// - paper (color, auto): page colour. `auto` is white for Latte (best for
///   printing) and the flavour's base colour otherwise.
/// - tinted (bool): use Latte's own base colour instead of white.
#let catppuccin(flavor: "latte", primary: "mauve", secondary: "blue", paper: auto, tinted: false) = {
  let p = _catppuccin-palettes.at(flavor).pairs().map(((k, v)) => (k, rgb(v))).to-dict()
  let accent-names = (
    "blue", "pink", "mauve", "peach", "green", "teal", "sapphire",
    "lavender", "maroon", "yellow", "red", "sky", "flamingo", "rosewater",
  )
  let dark = flavor != "latte"
  (
    dark: dark,
    paper: if paper != auto { paper } else if dark or tinted { p.base } else { white },
    header: p.crust,
    sidebar: p.mantle,
    rule: p.surface0,
    line: p.surface2,
    faint: p.overlay1,
    subtle: p.subtext0,
    muted: p.subtext1,
    text: p.text,
    primary: p.at(primary),
    secondary: p.at(secondary),
    accents: accent-names.map(n => p.at(n)),
    stripe: (
      "rosewater", "flamingo", "pink", "mauve", "red", "maroon", "peach",
      "yellow", "green", "teal", "sky", "sapphire", "blue", "lavender",
    ).map(n => p.at(n)),
  )
}

/// Ready-made themes. Use one as is, or as a starting point:
/// `themes.forest + (paper: rgb("#fbfaf7"))`.
#let themes = (
  ocean: make-theme(primary: rgb("#0369a1"), secondary: rgb("#0d9488")),
  plum: make-theme(primary: rgb("#7e22ce"), secondary: rgb("#db2777")),
  forest: make-theme(primary: rgb("#15803d"), secondary: rgb("#a16207")),
  ember: make-theme(primary: rgb("#c2410c"), secondary: rgb("#be123c")),
  graphite: make-theme(
    primary: rgb("#334155"),
    secondary: rgb("#0f766e"),
    accents: (rgb("#475569"), rgb("#0f766e"), rgb("#64748b"), rgb("#57534e")),
  ),
  midnight: make-theme(primary: rgb("#60a5fa"), secondary: rgb("#2dd4bf"), dark: true),
  catppuccin-latte: catppuccin(flavor: "latte"),
  catppuccin-frappe: catppuccin(flavor: "frappe"),
  catppuccin-macchiato: catppuccin(flavor: "macchiato"),
  catppuccin-mocha: catppuccin(flavor: "mocha"),
)

// ── Shared configuration ─────────────────────────────────────────────────────

#let default-layout = (
  margin-x: 1.3cm,
  margin-top: 1.9cm,
  margin-bottom: 1.6cm,
  sidebar-width: 6.8cm,
  sidebar-gap: 1.25cm,
)

// Set by `cv` / `letter`; read by every component. Components used outside of
// `cv` fall back to these defaults.
#let config = state("fancy-cv-config", (
  theme: themes.ocean,
  lang: "en",
  labels: none,
  layout: default-layout,
))

// ── Spacing scale used by `fit-to-page` ──────────────────────────────────────
// It travels as a style instead of a state: `measure` sees the styles it is
// called with, but a measured component would read the state of the place
// where the same content ends up. Typst has no custom style fields yet, so
// the value rides on `outline.title`, which never matters inside a CV section.

#let default-density = (space: 1.0, size: 1.0)

#let with-density(d, body) = {
  set outline(title: metadata((fancy-cv-density: d)))
  body
}

// The current spacing scale; needs context
#let get-density() = {
  let carrier = outline.title
  if type(carrier) == content and carrier.func() == metadata {
    carrier.value.at("fancy-cv-density", default: default-density)
  } else { default-density }
}

// `auto` → primary accent, integer → accent by index, colour → itself
#let resolve-color(theme, c) = if c == auto { theme.primary } else if type(c) == int {
  theme.accents.at(calc.rem(c, theme.accents.len()))
} else { c }

// Soft tint of an accent, mixed into the page colour as a solid colour
// (no transparency, which some printers and PDF tools handle poorly)
#let tint(theme, c, amount: 16%) = color.mix((c, amount), (theme.paper, 100% - amount))

// Accent variant with enough contrast for small text on a tint
#let deep(theme, c) = if theme.dark { c.lighten(10%) } else { c.darken(15%) }
