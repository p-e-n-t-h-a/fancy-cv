// Words the package writes by itself. Section titles are written by you, so
// they are not in here. Override single entries with `cv(labels: (..))`.

#import "theme.typ": config

#let _months = (
  en: (
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December",
  ),
  de: (
    "Januar", "Februar", "März", "April", "Mai", "Juni",
    "Juli", "August", "September", "Oktober", "November", "Dezember",
  ),
)

#let i18n = (
  en: (
    cv: "Curriculum Vitae",
    letter: "Cover Letter",
    journal: "Journal",
    conference: "Conference",
    thesis: "Thesis",
    book: "Book",
    author-and: "and",
    serial-comma: true, // "A, B, and C"
    date: d => _months.en.at(d.month() - 1) + " " + str(d.day()) + ", " + str(d.year()),
  ),
  de: (
    cv: "Lebenslauf",
    letter: "Anschreiben",
    journal: "Journal",
    conference: "Konferenz",
    thesis: "Abschlussarbeit",
    book: "Buch",
    author-and: "und",
    serial-comma: false, // "A, B und C"
    date: d => str(d.day()) + ". " + _months.de.at(d.month() - 1) + " " + str(d.year()),
  ),
)

// Labels for `lang`, with `overrides` on top. Unknown languages use English.
#let labels-for(lang, overrides: (:)) = i18n.at(lang, default: i18n.en) + overrides

/// Writes out a date in the document language, e.g. "June 1, 2026" or
/// "1. Juni 2026".
///
/// - d (datetime): the date.
/// - lang (str, auto): "en", "de", …; `auto` uses the language of the
///   document (`cv(lang: ..)`), including any `labels` overrides.
#let format-date(d, lang: auto) = if lang == auto {
  context {
    let labels = config.get().labels
    if labels == none { labels = labels-for(text.lang) }
    (labels.date)(d)
  }
} else {
  (labels-for(lang).date)(d)
}
