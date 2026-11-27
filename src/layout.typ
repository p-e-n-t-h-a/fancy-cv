// Page setup, header band, sidebar layout and the two document types.

#import "theme.typ": config, default-layout, resolve-color, themes
#import "i18n.typ": labels-for
#import "icons.typ": icon as _icon


// ── Header band ──────────────────────────────────────────────────────────────

#let _monogram(name) = {
  let initials = name.split(" ").filter(w => w != "").map(w => w.clusters().first())
  if initials.len() < 2 { initials.join() } else { initials.first() + initials.last() }
}

// Round portrait with a gradient ring, or the monogram if there is no photo
#let _portrait(t, photo, monogram, radius: 1.25cm) = circle(
  radius: radius,
  fill: gradient.linear(t.primary, t.secondary, angle: 45deg),
  inset: 0pt,
  stroke: 3pt + t.paper,
  align(center + horizon, if photo != none {
    box(width: 2 * radius - 6pt, height: 2 * radius - 6pt, radius: 99pt, clip: true, {
      set image(width: 100%, height: 100%, fit: "cover")
      photo
    })
  } else {
    text(size: 26pt, weight: 900, fill: if t.dark { t.header } else { t.paper }, tracking: 1pt, monogram)
  }),
)

// Known contact fields: icon and how the value is linked
#let _contact-field(key, value) = {
  let linked(url, shown) = if type(value) == str { link(url, shown) } else { value }
  if key == "email" { ("mail", linked("mailto:" + value, value)) } else if key == "phone" {
    ("phone", value)
  } else if key in ("address", "location") { ("pin", value) } else if key in ("website", "homepage") {
    let v = str(value)
    let shown = v.replace(regex("^https?://"), "").trim("/", at: end)
    ("globe", linked(if v.starts-with("http") { v } else { "https://" + v }, shown))
  } else if key == "github" {
    ("github", linked("https://github.com/" + value, "github.com/" + value))
  } else if key == "linkedin" {
    // plain link icon: LinkedIn's guidelines don't allow redrawn versions of its logo
    ("link", linked("https://www.linkedin.com/in/" + value, "linkedin.com/in/" + value))
  } else if key == "orcid" {
    // compact format of the ORCID iD display guidelines: icon, bare iD, linked
    ("orcid", linked("https://orcid.org/" + value, value))
  } else {
    panic(
      "fancy-cv: unknown contact field \"" + key + "\". Known fields: email, phone, address, "
        + "website, github, linkedin, orcid. Use (icon: .., body: ..) for anything else.",
    )
  }
}

// `contact` is a dictionary of known fields, or an array mixing such
// dictionaries with custom `(icon: .., body: .., color: ..)` entries.
// Returns (icon, body, color) triples; color `auto` cycles through the accents.
#let _contact-items(contact) = {
  let items = if type(contact) == dictionary { (contact,) } else { contact }
  items
    .map(it => if "icon" in it { ((it.icon, it.body, it.at("color", default: auto)),) } else {
      it.pairs().map(((k, v)) => _contact-field(k, v) + (auto,))
    })
    .flatten()
    .chunks(3)
}

#let _header(t, l, name, title, photo, monogram, contact, contact-columns) = {
  let items = _contact-items(contact)
  let show-portrait = photo != none or monogram != none
  block(
    width: 100%,
    fill: t.header,
    outset: (x: l.margin-x, top: l.margin-top),
    inset: (top: 4pt, bottom: 24pt),
    stroke: (bottom: 1pt + t.rule),
    below: 0pt,
    grid(
      columns: if show-portrait { (auto, 1fr) } else { (1fr,) },
      column-gutter: 18pt,
      align: horizon,
      ..if show-portrait { (_portrait(t, photo, if monogram == auto { _monogram(name) } else { monogram }),) },
      {
        text(size: 34pt, weight: 900, fill: t.text, tracking: 0.5pt, name)
        if title != none {
          v(-16pt)
          text(size: 13.5pt, weight: 700, fill: t.primary, tracking: 2.5pt, upper(title))
        }
        v(2pt)
        set text(size: 9.5pt, weight: 600, fill: t.muted)
        grid(
          columns: contact-columns,
          column-gutter: 16pt,
          row-gutter: 7pt,
          ..items.enumerate().map(((i, (icon, body, color))) => box({
            let c = if color == auto { t.accents.at(calc.rem(i, t.accents.len())) } else {
              resolve-color(t, color)
            }
            _icon(icon, color: c, size: 1.1em, stroke: 2.1)
            h(4pt)
            body
          })),
        )
      },
    ),
  )
}

#let _stripe(t) = if t.stripe == none { none } else if type(t.stripe) == array {
  place(top, stack(dir: ltr, ..t.stripe.map(c => rect(width: 100% / t.stripe.len(), height: 4pt, fill: c))))
} else {
  place(top, rect(width: 100%, height: 4pt, fill: t.stripe))
}

// ── Shared page setup ────────────────────────────────────────────────────────

#let _document(
  kind,
  name: none,
  title: none,
  photo: none,
  monogram: auto,
  contact: (:),
  contact-columns: 2,
  theme: themes.ocean,
  lang: "en",
  labels: (:),
  font: auto,
  paper: "a4",
  layout: (:),
  header: true,
  body,
) = {
  assert(type(name) == str, message: "fancy-cv: `name` is required and must be a string.")
  let t = theme
  let l = default-layout + layout
  let labels = labels-for(lang, overrides: labels)
  let doc-title = labels.at(kind)

  set document(title: doc-title + " – " + name, author: name)
  set text(size: 10pt, fill: t.text, lang: lang)
  set text(font: font) if font != auto
  set par(justify: false, leading: 0.55em)
  show link: set text(fill: t.secondary)

  set page(
    paper: paper,
    fill: t.paper,
    margin: (x: l.margin-x, top: l.margin-top, bottom: l.margin-bottom),
    foreground: _stripe(t),
    // Sidebar background on every page that uses `sidebar-page`
    background: context if query(<fancy-cv-sidebar>).any(m => m.location().page() == here().page()) {
      place(top + right, rect(width: l.sidebar-width, height: 100%, fill: t.sidebar))
    },
    // Slim running header from page 2 on
    header-ascent: 35%,
    header: context if here().page() > 1 {
      set text(size: 9pt, fill: t.faint, weight: 600)
      grid(
        columns: (1fr, auto),
        align: bottom,
        {
          text(size: 11pt, weight: 900, fill: t.text, name)
          if title != none {
            h(8pt)
            text(fill: t.primary, weight: 700, tracking: 1.5pt, upper(title))
          }
        },
        text(tracking: 1pt, upper(doc-title)),
      )
      v(-5pt)
      line(length: 100%, stroke: (paint: gradient.linear(t.primary, t.secondary, t.paper), thickness: 1pt))
    },
    footer: context {
      set text(size: 8pt, fill: t.faint, weight: 600)
      grid(
        columns: (1fr, auto),
        [#name #h(4pt) #text(fill: t.line)[·] #h(4pt) #doc-title],
        {
          text(fill: t.primary, weight: 800, str(here().page()))
          text(fill: t.line, " / ")
          str(counter(page).final().first())
        },
      )
    },
  )

  config.update((theme: t, lang: lang, labels: labels, layout: l))
  // For scripts that check the length:
  //   typst eval 'query(<fancy-cv-pages>).first().value' --in cv.typ
  context [#metadata(counter(page).final().first()) <fancy-cv-pages>]

  if header { _header(t, l, name, title, photo, monogram, contact, contact-columns) }
  body
}

// ── Public API ───────────────────────────────────────────────────────────────

/// Sets up a CV. Use it as a show rule: `#show: cv.with(name: "Alex Doe", ..)`.
///
/// - name (str): your name, also used for the PDF metadata.
/// - title (str, content, none): job title or degree under the name.
/// - photo (content, none): e.g. `image("photo.jpg")`. Shown round.
/// - monogram (str, auto, none): shown instead of a photo. `auto` uses your
///   initials, `none` hides the portrait completely.
/// - contact (dictionary, array): `(email: .., phone: .., address: ..,
///   website: .., github: .., linkedin: .., orcid: ..)` in any order and
///   subset. In an array you can add custom entries `(icon: .., body: ..)`.
/// - contact-columns (int): columns of the contact block.
/// - theme (dictionary): a theme from `themes`, `make-theme(..)` or `catppuccin(..)`.
/// - lang (str): "en" or "de"; sets hyphenation and the package's own words.
/// - labels (dictionary): override single words, e.g. `(cv: "Resume")`.
/// - font (str, array, auto): font family or fallback list; `auto` keeps the
///   current font (Typst's default unless you set one).
/// - paper (str): paper size, e.g. "a4" or "us-letter".
/// - layout (dictionary): override `margin-x`, `margin-top`, `margin-bottom`,
///   `sidebar-width` or `sidebar-gap`.
#let cv(
  name: none,
  title: none,
  photo: none,
  monogram: auto,
  contact: (:),
  contact-columns: 2,
  theme: themes.ocean,
  lang: "en",
  labels: (:),
  font: auto,
  paper: "a4",
  layout: (:),
  body,
) = _document(
  "cv",
  name: name,
  title: title,
  photo: photo,
  monogram: monogram,
  contact: contact,
  contact-columns: contact-columns,
  theme: theme,
  lang: lang,
  labels: labels,
  font: font,
  paper: paper,
  layout: layout,
  body,
)

/// Main column and sidebar side by side, e.g. on the first page:
/// `#sidebar-page[ main content ][ sidebar content ]`.
/// The sidebar gets its own background colour on that page.
#let sidebar-page(main, side) = context {
  let l = config.get().layout
  [#metadata(none) <fancy-cv-sidebar>]
  grid(
    columns: (1fr, l.sidebar-gap, l.sidebar-width - l.margin-x - l.sidebar-gap / 2),
    {
      v(16pt)
      main
    },
    [],
    {
      set text(size: 9.5pt)
      v(22pt)
      side
    },
  )
}

/// A cover letter in the same design. Takes the same personal parameters as
/// `cv`, so you can share them: `#show: letter.with(..me, subject: [..])`.
///
/// - recipient (content, none): address block on the left.
/// - subject (content, none): bold subject line.
/// - place (str, none): written before the date, e.g. "Berlin".
/// - date (datetime, content, none): defaults to today.
#let letter(
  name: none,
  title: none,
  photo: none,
  monogram: auto,
  contact: (:),
  contact-columns: 2,
  theme: themes.ocean,
  lang: "en",
  labels: (:),
  font: auto,
  paper: "a4",
  layout: (:),
  recipient: none,
  subject: none,
  place: none,
  date: datetime.today(),
  body,
) = _document(
  "letter",
  name: name,
  title: title,
  photo: photo,
  monogram: monogram,
  contact: contact,
  contact-columns: contact-columns,
  theme: theme,
  lang: lang,
  labels: labels,
  font: font,
  paper: paper,
  layout: layout,
  {
    let t = theme
    let date = if type(date) == datetime { (labels-for(lang, overrides: labels).date)(date) } else { date }
    let place-date = (place, date).filter(x => x != none)

    v(28pt)
    grid(
      columns: (1fr, auto),
      align: (left + bottom, right + bottom),
      text(fill: t.muted, recipient),
      text(fill: t.muted, place-date.join(", ")),
    )
    v(26pt)
    if subject != none {
      block(text(size: 12pt, weight: 800, fill: t.text, subject))
      line(length: 2.5cm, stroke: (paint: gradient.linear(t.primary, t.secondary), thickness: 2pt, cap: "round"))
      v(14pt)
    }

    set par(justify: true, leading: 0.7em, spacing: 1.5em)
    set text(size: 10.5pt, fill: t.muted)
    body
  },
)
