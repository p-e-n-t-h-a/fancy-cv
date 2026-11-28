// Building blocks for the content of a CV. Every component reads the theme
// from `cv(..)`, so changing the theme restyles the whole document.
//
// Colours: every `color` parameter takes `auto` (primary accent), an integer
// (an accent of the theme by index, e.g. `color: 2`) or any colour.

#import "theme.typ": config, deep, get-density, resolve-color, tint
#import "icons.typ": icon as _icon

// A single entry may be given without wrapping it in a list
#let _entries(args) = args.pos().map(x => if type(x) == array { x } else { (x,) }).flatten()

// Width of the icon badge of a section; the timeline rail runs through its
// centre so the dots line up under the icon
#let _badge-size = 20pt

// Rounded icon in a tinted square
#let _badge(t, name, c, size: _badge-size) = box(
  width: size,
  height: size,
  radius: 5pt,
  fill: tint(t, c, amount: 18%),
  align(center + horizon, _icon(name, color: c, size: 0.55 * size, stroke: 2.2)),
)

/// Heading of a section in the main column: icon badge, title and a fading
/// rule.
///
/// - title (str, content): section title.
/// - icon (str, content, none): icon name, see `icon`.
/// - color (auto, int, color): accent colour.
#let section(title, icon: none, color: auto) = context {
  let t = config.get().theme
  let d = get-density()
  let c = resolve-color(t, color)
  block(
    above: d.at("section-above", default: 22pt * d.space),
    below: d.at("section-below", default: 14pt * d.space),
    sticky: true,
    grid(
    columns: if icon == none { (auto, 1fr) } else { (auto, auto, 1fr) },
    column-gutter: 8pt,
    align: horizon,
    ..if icon != none { (_badge(t, icon, c),) },
    text(size: 13.5pt, weight: 900, fill: t.text, tracking: 1.4pt, upper(title)),
    line(length: 100%, stroke: (
      paint: gradient.linear(c, t.paper),
      thickness: 1.2pt,
      cap: "round",
    )),
  ),
  )
}

/// Smaller heading for the sidebar.
///
/// - title (str, content): section title.
/// - icon (str, content, none): icon name, see `icon`.
/// - color (auto, int, color): accent colour.
#let side-section(title, icon: none, color: auto) = context {
  let t = config.get().theme
  let c = resolve-color(t, color)
  block(above: 18pt, below: 8pt, sticky: true, {
    set text(size: 10pt, weight: 900, fill: t.text, tracking: 1.4pt)
    if icon != none {
      _icon(icon, color: c, size: 1.15em, stroke: 2.3)
      h(6pt)
    }
    upper(title)
    v(-3pt)
    line(length: 100%, stroke: (
      paint: gradient.linear(c, t.sidebar),
      thickness: 1pt,
      cap: "round",
    ))
  })
}

/// Small rounded label for dates, grades or levels.
#let chip(body, color: auto) = context {
  let t = config.get().theme
  let c = resolve-color(t, color)
  h(3pt)
  box(highlight(
    extent: 5pt,
    radius: 6pt,
    fill: tint(t, c, amount: 15%),
    text(
      size: 7.5pt,
      weight: 800,
      fill: deep(t, c),
      tracking: 0.3pt,
      number-width: "tabular",
      body,
    ),
  ))
  h(3pt)
}

/// Pill-shaped tag, optionally with an icon.
#let tag(body, icon: none, color: auto) = context {
  let t = config.get().theme
  let c = resolve-color(t, color)
  box(
    fill: t.paper,
    stroke: 0.7pt + tint(t, c, amount: 45%),
    radius: 99pt,
    inset: (x: 6pt, y: 4pt),
    {
      set text(size: 8.5pt, weight: 700, fill: t.muted)
      if icon != none {
        _icon(icon, color: c, size: 1.05em, stroke: 2.2)
        h(4pt)
      }
      body
    },
  )
}

/// A wrapping row of tags.
///
/// Each item is text, or a dictionary `(name: .., icon: ..)`:
/// `tags("Typst", (name: [Hiking], icon: "mountain"), color: 3)`.
#let tags(..items, color: auto) = {
  set par(leading: 4pt)
  items
    .pos()
    .map(it => if type(it) == dictionary {
      tag(it.name, icon: it.at("icon", default: none), color: color)
    } else { tag(it, color: color) })
    .join(h(4pt, weak: true) + " ")
}

// The timeline itself; also used by `publications`
#let _timeline(t, c, entries, title-size: 11pt, size: 10pt, gap: 12pt) = {
  let n = entries.len()
  if n == 0 { return }
  let r = 5.5pt // dot radius
  let dot = box(width: 2 * r, height: 2 * r, radius: 99pt, fill: t.paper, stroke: 2.4pt + c)
  grid(
    // rail under the centre of the section badge, 10pt from the dot to the text
    columns: (_badge-size / 2, r + 10pt, 1fr),
    // rail through the dot centres, from the first to the last entry
    grid.vline(x: 1, start: 0, end: n, stroke: (paint: tint(t, c, amount: 40%), thickness: 1.5pt)),
    ..entries
      .enumerate()
      .map(((i, e)) => (
        place(dx: _badge-size / 2 - r, dy: 1.5pt, dot),
        [],
        // keep each entry on one page
        grid.cell(breakable: false, inset: (bottom: if i < n - 1 { gap } else { 0pt }), {
          let date = e.at("date", default: none)
          grid(
            columns: (1fr, auto),
            column-gutter: 8pt,
            text(size: title-size, weight: 800, fill: t.text, e.title),
            if date != none { chip(date, color: c) },
          )
          let role = e.at("role", default: none)
          let grade = e.at("grade", default: none)
          if grade != none { role = [#role #h(3pt) #chip(grade, color: c)] }
          if role != none {
            block(above: 4pt, text(size: size, weight: 700, fill: deep(t, c), role))
          }
          let body = e.at("body", default: none)
          if body != none and body != [] {
            block(above: 5pt, {
              set text(size: size, fill: t.subtle)
              set list(
                marker: box(baseline: -0.17em, circle(radius: 1.6pt, fill: tint(t, c, amount: 70%))),
                body-indent: 6pt,
                spacing: 4.5pt,
              )
              body
            })
          }
        }),
      ))
      .flatten(),
  )
}

/// A vertical timeline with dots and a connecting rail.
///
/// Each entry is a dictionary; only `title` is required:
/// ```
/// (
///   title: [Example Corp, Berlin],
///   role: [Software Engineer],   // shown under the title
///   grade: "1.3",                // chip next to the role
///   date: "2021 – now",          // chip on the right
///   body: [- Built things],      // any content, lists look best
/// )
/// ```
/// Pass several entries, or an array of them (`timeline(..jobs)` also works).
///
/// - color (auto, int, color): accent colour.
/// - gap (length): space between entries.
#let timeline(..entries, color: auto, gap: 12pt) = context {
  let t = config.get().theme
  let d = get-density()
  _timeline(
    t,
    resolve-color(t, color),
    _entries(entries),
    title-size: d.at("entry-title", default: 11pt * d.size),
    size: d.at("entry-text", default: 10pt * d.size),
    gap: d.at("entry-gap", default: gap * d.space),
  )
}

/// Introductory statement with an accent bar on the left.
#let profile(body) = context {
  let t = config.get().theme
  block(
    inset: (left: 11pt, y: 2pt),
    stroke: (left: (
      paint: gradient.linear(t.primary, t.secondary, angle: 90deg),
      thickness: 2.5pt,
      cap: "round",
    )),
    text(size: 10pt, fill: t.muted, style: "italic", body),
  )
}

/// A line with an icon, e.g. `fact("cake", [1 June 1990])`.
#let fact(icon, body, color: auto) = context {
  let t = config.get().theme
  grid(
    columns: (14pt, 1fr),
    column-gutter: 4pt,
    align: horizon,
    _icon(icon, color: resolve-color(t, color), size: 1.05em, stroke: 2.1),
    body,
  )
}

/// Languages with their level, e.g.
/// `languages((name: [English], level: "C1"), (name: [German], level: "Native"))`.
#let languages(..items, color: auto) = context {
  let t = config.get().theme
  let c = resolve-color(t, color)
  stack(
    spacing: 5pt,
    .._entries(items).map(it => {
      grid(
        columns: (1fr, auto),
        align: horizon,
        text(weight: 700, fill: t.muted, it.name),
        chip(it.level, color: c),
      )
    }),
  )
}

/// Labelled groups of skill tags. `items` is an array or a comma-separated
/// string: `skills((group: "Languages", items: "Python, Rust, Typst"))`.
#let skills(..groups, color: auto) = context {
  let t = config.get().theme
  for g in _entries(groups) {
    let items = if type(g.items) == str { g.items.split(",").map(s => s.trim()) } else { g.items }
    block(below: 9pt, {
      block(below: 4pt, text(
        size: 8pt,
        weight: 800,
        fill: t.faint,
        tracking: 0.8pt,
        upper(g.group),
      ))
      tags(..items, color: color)
    })
  }
}

/// Compact list of awards for the sidebar: title, then date and details.
/// `awards((title: [Best Paper], date: "2024", body: [Conference X]))`
#let awards(..items, color: auto) = context {
  let t = config.get().theme
  for a in _entries(items) {
    block(below: 8pt, {
      text(weight: 700, fill: t.muted, a.title)
      block(above: 4pt, {
        if "date" in a { chip(a.date, color: color) }
        set text(size: 8pt, fill: t.subtle)
        if "body" in a { [ #a.body] }
      })
    })
  }
}

/// Place and date next to a line to sign on.
/// `signature("Berlin, 1 June 2026", "Alex Doe")`
#let signature(place-date, name) = context {
  let t = config.get().theme
  block(above: 24pt, breakable: false, grid(
    columns: (auto, 6cm),
    column-gutter: 1fr,
    align: bottom,
    text(fill: t.muted, place-date),
    {
      v(14pt)
      line(length: 100%, stroke: 0.8pt + t.line)
      v(-6pt)
      text(size: 8.5pt, fill: t.faint, name)
    },
  ))
}
