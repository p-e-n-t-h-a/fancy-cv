#import "@local/fancy-cv:0.2.0": *
#import "me.typ": me

#show: letter.with(
  ..me,
  recipient: [
    Example Company \
    Ms. Jane Smith \
    Sample Road 2 \
    20095 Hamburg
  ],
  place: "Berlin",
  subject: [Application as Backend Engineer],
)

Dear Ms. Smith,

#lorem(60)

#lorem(80)

#lorem(40)

Kind regards,

#v(28pt)
Alex Doe
