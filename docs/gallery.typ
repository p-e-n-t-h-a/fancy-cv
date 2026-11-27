// Lays out the top of each theme page rendered by scripts/images.sh in a grid
#set page(width: auto, height: auto, margin: 6pt, fill: white)
#let (n, w) = (9, 5.5cm)
#grid(
  columns: 3,
  gutter: 6pt,
  ..range(1, n + 1).map(i => box(
    width: w,
    height: 0.44 * w,
    clip: true,
    stroke: 0.5pt + luma(85%),
    // A4 aspect ratio; the explicit height keeps the image anchored at the top
    align(top, image(sys.inputs.dir + "/theme-" + str(i) + ".png", width: w, height: w * 297 / 210)),
  )),
)
