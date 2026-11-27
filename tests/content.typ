// Component inputs: single entries without a list, optional fields, every
// contact field, custom icons, no portrait.
#import "/lib.typ": *

// No brand logo without permission (see THIRD-PARTY-NOTICES.md)
#assert("linkedin" not in icon-paths, message: "the LinkedIn logo must not be a built-in icon")

#show: cv.with(
  name: "Test Person",
  monogram: none,
  contact: (
    (email: "t@example.com", phone: "+49 (0) 30 123", address: [Street 1]),
    (website: "https://example.com/", github: "test", linkedin: "test", orcid: "0000-0002-1825-0097"),
    (icon: "<circle cx='12' cy='12' r='10'/>", body: [custom SVG icon]),
  ),
  contact-columns: 3,
  layout: (sidebar-width: 6cm),
)

#sidebar-page[
  #profile[Profile text.]
  #section("No icon")
  #timeline((title: [Only a title]))
  #timeline((title: [Title], date: "2020"), (title: [Second], body: [Text, no list]))
  #timeline(..((title: [Spread 1]), (title: [Spread 2])))
  #timeline(()) // empty: renders nothing
][
  #fact("cake", format-date(datetime(year: 2000, month: 2, day: 29)))
  #fact(text(fill: red)[★], [content as icon])
  #languages((name: [German], level: "C2"))
  #languages(((name: [English], level: "C1"), (name: [French], level: "B1")))
  #skills((group: "Single group", items: "One, Two ,Three"))
  #awards((title: [Award without date]))
  #tags("Plain", (name: [With icon], icon: "music"))
]

#signature("Berlin, 1 June 2026", "Test Person")

// All built-in icons
#for name in icon-paths.keys() { icon(name) + " " }

#assert.eq(format-date(datetime(year: 2026, month: 6, day: 1), lang: "en"), "June 1, 2026")
#assert.eq(format-date(datetime(year: 2026, month: 6, day: 1), lang: "de"), "1. Juni 2026")
