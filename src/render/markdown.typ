#import "@preview/cmarker:0.1.10"
#import "../core/defaults.typ": *
#import "../core/tokens.typ": *
#import "../core/geometry.typ": *
#import "../style/typography.typ": *
#import "../core/schema.typ": resolve-theme

// Render Markdown with cardty typography. `raw-typst` is off by default.
#let markdown-render(value, theme, style: (:), base-size: none, raw-typst: false) = {
  if value == none {
    return none
  }
  if type(value) == content {
    return value
  }
  let source = if type(value) == str { value } else { str(value) }
  let s = resolve-text-style(theme, style)
  let size = if base-size == none { s.at("size", default: 8pt) } else { base-size }
  let fill = resolve-color(s.at("fill", default: "@text"), theme)
  let accent = resolve-color("@accent", theme)
  let muted = resolve-color("@muted", theme)
  let font = s.at("font", default: "Libertinus Serif")

  let hooks = (
    strong: body => text(weight: "bold", fill: accent, body),
    emph: body => text(style: "italic", fill: muted, body),
    heading: (level: 1, body) => text(
      size: if level == 1 { size * 1.18 } else if level == 2 { size * 1.08 } else { size },
      weight: "bold",
      fill: fill,
      body,
    ),
    link: (dest, body) => link(dest, text(fill: accent, body)),
  )

  {
    set text(font: font, size: size, fill: fill)
    if "weight" in s {
      set text(weight: s.weight)
    }
    if "style" in s {
      set text(style: s.style)
    }
    if "leading" in s {
      set par(leading: s.leading)
    }
    if "spacing" in s {
      set par(spacing: s.spacing)
    }
    if "justify" in s {
      set par(justify: s.justify)
    }
    cmarker.render(source, scope: hooks, raw-typst: raw-typst)
  }
}

#let markdown(value, style: (:), theme: none, raw-typst: false) = {
  let t = if theme == none { resolve-theme(none) } else { resolve-theme(theme) }
  markdown-render(value, t, style: style, raw-typst: raw-typst)
}
