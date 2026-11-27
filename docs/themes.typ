// One page per built-in theme, combined into docs/themes.png by scripts/images.sh
#import "/lib.typ": *

#let names = (
  "ocean", "plum", "forest", "ember", "graphite",
  "midnight", "catppuccin-latte", "catppuccin-macchiato", "catppuccin-mocha",
)
#for (i, name) in names.enumerate() {
  if i > 0 { pagebreak() }
  show: cv.with(
    name: name,
    title: "themes." + name,
    theme: themes.at(name),
    contact: (email: "alex@example.com", github: "alexdoe"),
  )
  sidebar-page[
    #section("Experience", icon: "briefcase", color: 0)
    #timeline(
      color: 0,
      (title: [Example Corp], role: [Engineer], date: "2022 – now", body: [- Built things\ - Fixed things]),
      (title: [Sample GmbH], role: [Intern], date: "2021"),
    )
    #section("Education", icon: "cap", color: 2)
    #timeline(color: 2, (title: [University of Example], role: [M. Sc.], grade: "1.3", date: "2021"))
  ][
    #side-section("Languages", icon: "globe", color: 1)
    #languages((name: [English], level: "C1"), (name: [German], level: "B2"), color: 1)
    #side-section("Skills", icon: "cpu", color: 5)
    #skills((group: "Tools", items: "Typst, Git, Python"), color: 5)
    #side-section("Hobbies", icon: "heart", color: 6)
    #tags((name: [Climbing], icon: "mountain"), (name: [Music], icon: "music"), color: 6)
  ]
}
