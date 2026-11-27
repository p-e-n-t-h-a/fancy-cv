// `fit-to-page` keeps page 2 on one page by tightening the spacing.
// scripts/test.sh checks the chosen levels and the page count.
#import "/lib.typ": *

#show: cv.with(name: "Fit Test", font: "Libertinus Serif") // built in, so the result is the same everywhere

#let entries(n) = range(n).map(i => (title: [Entry #i], role: [Role], date: "2020", body: [- One]))

// Page 1: plenty of room → level 0
#fit-to-page[
  #section("Short", icon: "book")
  #timeline(..entries(2))
]

#pagebreak()

// Page 2: too long for normal spacing, fits when tightened → level > 0
#fit-to-page[
  #for s in range(3) {
    section("Section " + str(s), icon: "book", color: s)
    timeline(..entries(6), color: s)
  }
]

#pagebreak()

// Page 3: levels with exact values and a negative `top`; the start position
// must not depend on the chosen level, or the layout never settles
#fit-to-page(
  levels: (
    (top: -8pt, entry-gap: 12pt, section-above: 22pt),
    (top: -12pt, entry-gap: 6pt, section-above: 14pt, entry-title: 10pt),
  ),
)[
  #for s in range(3) {
    section("Section " + str(s), icon: "book", color: s)
    timeline(..entries(6), color: s)
  }
]
