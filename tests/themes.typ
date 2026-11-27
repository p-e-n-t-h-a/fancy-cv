// Every built-in theme and the main `make-theme` options render, and all
// themes provide the same keys.
#import "/lib.typ": *

#let keys = themes.ocean.keys().sorted()
#for (name, t) in themes {
  assert.eq(t.keys().sorted(), keys, message: "theme " + name + " has different keys")
}

#let variants = themes.pairs() + (
  ("custom", make-theme(primary: rgb("#b5179e"))),
  ("custom-dark", make-theme(primary: rgb("#2a9d8f"), dark: true)),
  ("pure-grey", make-theme(primary: rgb("#e63946"), neutral: none, stripe: none)),
  ("own-accents", make-theme(primary: red, accents: (red, blue))),
  ("catppuccin-peach", catppuccin(flavor: "macchiato", primary: "peach", secondary: "green")),
)

#for (i, (name, t)) in variants.enumerate() {
  if i > 0 { pagebreak() }
  // Each variant as its own small document
  show: cv.with(name: name, title: "Theme test", theme: t, contact: (email: "a@example.com"))
  sidebar-page[
    #section("Section", icon: "briefcase", color: 0)
    #timeline((title: [Title], role: [Role], grade: "1.0", date: "2020", body: [- Item]))
  ][
    #side-section("Side", icon: "cpu", color: 1)
    #skills((group: "Group", items: ("A", "B")), color: 7) // index wraps around
  ]
}
