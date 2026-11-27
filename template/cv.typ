#import "@local/fancy-cv:0.0.0": *
#import "me.typ": me

#show: cv.with(..me)

// Colours: `color: 2` picks the third accent colour of your theme, so a new
// theme recolours everything. Any colour works too: `color: rgb("#e63946")`.

// ── Page 1: main column and sidebar ──────────────────────────────────────────
#sidebar-page[
  #profile[
    Backend engineer with six years of experience in distributed systems.
    I like turning slow, fragile processes into fast and boring ones.
  ]

  #section("Experience", icon: "briefcase", color: 0)
  #timeline(
    color: 0,
    (
      title: [Example Corp, Berlin],
      role: [Senior Software Engineer],
      date: "03/2022 – now",
      body: [
        - Lead a team of four building the payment platform
        - Cut checkout latency by 40 % with an event-driven redesign
        - Introduced contract tests between 12 services
      ],
    ),
    (
      title: [Sample Systems GmbH, Hamburg],
      role: [Software Engineer],
      date: "08/2019 – 02/2022",
      body: [
        - Built data pipelines processing 2 TB per day
        - Maintained the internal deployment tooling
      ],
    ),
    (
      title: [Placeholder Labs],
      role: [Working Student],
      date: "10/2017 – 07/2019",
      body: [- Test automation for an embedded product line],
    ),
  )

  #section("Education", icon: "cap", color: 2)
  #timeline(
    color: 2,
    (
      title: [University of Example],
      role: [Master of Science, Computer Science],
      grade: "1.3",
      date: "10/2017 – 07/2019",
      body: [- Thesis: Scheduling in heterogeneous clusters],
    ),
    (
      title: [University of Example],
      role: [Bachelor of Science, Computer Science],
      grade: "1.7",
      date: "10/2014 – 09/2017",
    ),
  )
][
  #side-section("Details", icon: "user", color: 1)
  #fact("cake", format-date(datetime(year: 1995, month: 4, day: 1)), color: 4)
  #fact("flag", [German], color: 3)

  #side-section("Languages", icon: "globe", color: 1)
  #languages(
    (name: [German], level: "Native"),
    (name: [English], level: "C1"),
    (name: [Spanish], level: "A2"),
    color: 1,
  )

  #side-section("Skills", icon: "cpu", color: 5)
  #skills(
    (group: "Languages", items: "Go, Python, TypeScript, SQL"),
    (group: "Infrastructure", items: "Kubernetes, Terraform, PostgreSQL, Kafka"),
    (group: "Methods", items: "Domain-Driven Design, TDD, Code Review"),
    color: 5,
  )

  #side-section("Awards", icon: "award", color: 3)
  #awards(
    (title: [Hackathon Winner], date: "2021", body: [Example City Open Data Hack]),
    color: 3,
  )

  #side-section("Hobbies", icon: "heart", color: 6)
  #tags(
    (name: [Climbing], icon: "mountain"),
    (name: [Board games], icon: "dice"),
    (name: [Photography], icon: "camera"),
    color: 6,
  )
]

// ── Page 2 ───────────────────────────────────────────────────────────────────
#pagebreak()

// Tightens the spacing a little when the page gets full
#fit-to-page[
  #section("Projects", icon: "code", color: 4)
  #timeline(
    color: 4,
    (
      title: [tiny-queue],
      role: [Open-source maintainer],
      date: "2020 – now",
      body: [- A small persistent job queue in Go, about 900 stars on GitHub],
    ),
    (
      title: [Talk: "Boring Deployments"],
      role: [Example Conf 2023],
      date: "2023",
    ),
  )

  #section("Volunteering", icon: "users", color: 1)
  #timeline(
    color: 1,
    (
      title: [Code Club Example City],
      role: [Mentor],
      date: "2019 – now",
      body: [- Teach programming to children aged 10 – 14],
    ),
  )

  #section("Publications", icon: "book", color: 5)
  #publications(
    read("publications.bib"),
    highlight: "Doe",
    awards: ("doe2019scheduling": [Best Student Paper]),
    color: 5,
  )
]
