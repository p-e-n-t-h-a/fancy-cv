// The examples from README.md (keep in sync)
#import "/lib.typ": *

#show: cv.with(
  name: "Alex Doe",
  title: "Software Engineer",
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
#publications(read("/template/publications.bib"), keys: ("doe2023pipelines", "doe2019scheduling"), highlight: "Doe", awards: ("doe2019scheduling": [Best Paper]))

#let t = (make-theme(primary: rgb("#b5179e")), make-theme(primary: rgb("#264653"), secondary: rgb("#e76f51")), make-theme(primary: rgb("#2a9d8f"), dark: true), make-theme(primary: red, accents: (red, blue, green)), make-theme(primary: rgb("#0077b6"), neutral: none, stripe: none), themes.forest + (paper: rgb("#fbfaf7")), catppuccin(flavor: "mocha", primary: "peach", secondary: "green"))
