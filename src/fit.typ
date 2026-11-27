// Keeping a page at a fixed length by tightening the spacing.

#import "theme.typ": config, with-density

#let default-levels = (
  (space: 1.0, size: 1.0),
  (space: 0.8, size: 1.0),
  (space: 0.65, size: 1.0),
  (space: 0.55, size: 0.95),
  (space: 0.45, size: 0.9),
)

#let _fit(body, levels) = {
  let l = config.get().layout
  let width = page.width - 2 * l.margin-x
  let start = query(selector(<fancy-cv-fit-start>).before(here())).last().location().position()
  let room = page.height - l.margin-bottom - start.y
  let levels = levels.map(d => (space: 1.0, size: 1.0) + d)
  let laid-out(d) = with-density(d, {
    if "top" in d { v(d.top) }
    body
  })
  let i = levels.position(d => measure(laid-out(d), width: width).height <= room)
  if i == none { i = levels.len() - 1 }
  [#metadata(i) <fancy-cv-density>]
  laid-out(levels.at(i))
}

/// Lays out `body` with the roomiest spacing that still fits on the rest of
/// the current page, at full text width. Only the spacing and text size of
/// this package's components change; when even the tightest level doesn't
/// fit, the content flows onto the next page.
///
/// The chosen level (0 = normal) is stored as `<fancy-cv-density>` metadata:
/// `typst eval 'query(<fancy-cv-density>).map(m => m.value)' --in cv.typ`.
///
/// - levels (array): spacing presets, roomiest first. `space` and `size`
///   scale all spacing and text sizes. A level can also set exact values,
///   which win over the scaling: `section-above`, `section-below`,
///   `entry-gap`, `entry-title`, `entry-text`, `pub-gap`, `pub-title`,
///   `pub-text`, and `top` (extra space before the content, may be negative).
#let fit-to-page(body, levels: default-levels) = {
  // The room is measured from a marker in front of the content: the content
  // itself may start with `top` spacing, which would move its own position
  // with the chosen level and keep the layout from settling.
  // (Wrapped in `place`: a bare marker would take the position of whatever
  // follows it, and a block would change the spacing at the top of a page.)
  place([#metadata(none) <fancy-cv-fit-start>])
  context _fit(body, levels)
}
