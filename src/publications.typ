// Publication list read straight from a BibTeX file.

#import "@preview/citegeist:0.3.1": load-bibliography
#import "theme.typ": config, deep, get-density, resolve-color
#import "icons.typ": icon as _icon
#import "components.typ": _timeline, chip

// Strip leftover BibTeX markup from a field value
#let _clean(s) = s
  .replace(regex("[{}]"), "")
  .replace("\\&", "&")
  .replace("---", "—")
  .replace("--", "–")
  .replace("~", " ")
  .trim()

#let _initials(given) = given
  .split(regex("\s+"))
  .filter(w => w != "")
  .map(w => w.split("-").map(p => p.clusters().first() + ".").join("-"))
  .join(" ")

/// Your publications as a timeline, read from a BibTeX file.
///
/// - bib (str, bytes): contents of the .bib file, e.g. `read("refs.bib")`.
/// - keys (array, auto): citation keys to list, in this order. `auto` lists
///   every entry, newest first.
/// - highlight (str, array, none): family name(s) to highlight among the
///   authors, usually your own.
/// - awards (dictionary): citation key → text of a badge on that entry.
/// - color (auto, int, color): accent colour of the timeline.
/// - kind-colors (dictionary): colour of the label per kind of publication
///   (`journal`, `conference`, `thesis`, `book`). Journals default to the
///   secondary colour, everything else to `color`.
/// - award-color (auto, int, color): colour of the award badges.
#let publications(
  bib,
  keys: auto,
  highlight: none,
  awards: (:),
  color: auto,
  kind-colors: (:),
  award-color: auto,
) = context {
  let cfg = config.get()
  let t = cfg.theme
  let l = cfg.labels
  let d = get-density()
  let c = resolve-color(t, color)
  let size = d.at("pub-text", default: 9pt * d.size)
  let award-color = resolve-color(t, award-color)
  let kind-color(kind) = {
    let k = kind-colors.at(kind, default: auto)
    if k != auto { resolve-color(t, k) } else if kind == "journal" { t.secondary } else { c }
  }
  let highlight = if highlight == none { () } else if type(highlight) == str { (highlight,) } else { highlight }

  let db = load-bibliography(
    if type(bib) == bytes { str(bib) } else { bib },
    sentence-case-titles: false,
    on-duplicate: "keep-first",
  )
  let keys = if keys == auto {
    db.keys().sorted(key: k => -int(db.at(k).fields.at("year", default: "0")))
  } else { keys }

  let entries = keys.map(key => {
    assert(key in db, message: "fancy-cv: citation key \"" + key + "\" is not in the bibliography.")
    let e = db.at(key)
    let get(name) = if name in e.fields { _clean(e.fields.at(name)) } else { none }

    let authors = e
      .parsed_names
      .at("author", default: ())
      .map(a => {
        let name = _initials(a.given) + " " + a.family
        if a.family in highlight { text(weight: 800, fill: t.primary, name) } else { name }
      })
    let comma = if l.serial-comma and authors.len() > 2 { "," } else { "" }
    let authors = authors.join(", ", last: comma + " " + l.author-and + " ")

    let (kind, venue) = if e.entry_type == "article" {
      ("journal", get("journal"))
    } else if e.entry_type in ("inproceedings", "conference", "proceedings") {
      ("conference", get("booktitle"))
    } else if e.entry_type in ("phdthesis", "mastersthesis", "thesis") {
      ("thesis", get("school"))
    } else if e.entry_type in ("book", "incollection", "inbook") {
      ("book", if get("booktitle") != none { get("booktitle") } else { get("publisher") })
    } else { (none, get("howpublished")) }
    let details = (
      if get("volume") != none { "vol. " + get("volume") },
      if get("number") != none { "no. " + get("number") },
      if get("pages") != none { "pp. " + get("pages") },
    ).filter(x => x != none)
    let doi = get("doi")

    (
      title: [#get("title")],
      date: get("year"),
      body: {
        set par(leading: 0.5em)
        set text(size: size)
        block(above: 3pt, below: 4pt, authors)
        if kind != none {
          chip(l.at(kind), color: kind-color(kind))
          h(5pt)
        }
        if venue != none { emph(venue) }
        if details.len() > 0 { [, #details.map(box).join(", ")] }
        if doi != none {
          h(6pt)
          box(link("https://doi.org/" + doi, {
            _icon("link", color: t.secondary, size: 0.95em, stroke: 2.4)
            h(2pt)
            doi
          }))
        }
        if key in awards {
          h(5pt)
          box(chip(
            {
              _icon("award", color: deep(t, award-color), size: 1.1em, stroke: 2.6)
              h(3pt)
              awards.at(key)
            },
            color: award-color,
          ))
        }
      },
    )
  })
  _timeline(
    t,
    c,
    entries,
    title-size: d.at("pub-title", default: 10pt * d.size),
    size: size,
    gap: d.at("pub-gap", default: 6pt * d.space),
  )
}
