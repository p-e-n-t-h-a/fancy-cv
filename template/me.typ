// Everything about you that the CV and the cover letter share.
// Both documents use it with `..me`.

#import "@local/fancy-cv:0.1.0": themes, make-theme, catppuccin

#let me = (
  name: "Alex Doe",
  title: "Software Engineer, M. Sc.",
  // photo: image("photo.jpg"),  // without a photo, your initials are shown
  contact: (
    email: "alex.doe@example.com",
    phone: "+49 30 1234567",
    address: [Example Street 1, 10115 Berlin],
    github: "alexdoe",
  ),
  lang: "en", // "en" or "de"
  // font: "Inter", // any font installed on your system; default: Typst's font

  // Pick a ready-made theme …
  theme: themes.ocean,
  // … or make it yours with your own colours:
  // theme: make-theme(primary: rgb("#b5179e"), secondary: rgb("#3a0ca3")),
  // theme: make-theme(primary: rgb("#2a9d8f"), dark: true),
  // theme: catppuccin(flavor: "mocha"),
)
