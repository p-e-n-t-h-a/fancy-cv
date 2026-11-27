// German labels in the running header, the publication list and the letter.
#import "/lib.typ": *

#show: letter.with(
  name: "Erika Mustermann",
  lang: "de",
  labels: (letter: "Bewerbung"),
  theme: themes.forest,
  place: "Hamburg",
  date: datetime(year: 2026, month: 3, day: 1),
  recipient: [Firma],
  subject: [Betreff],
)

#lorem(30)

#publications(
  read("/template/publications.bib"),
  keys: ("doe2019scheduling", "doe2023pipelines"),
  highlight: ("Doe", "Mustermann"),
)
