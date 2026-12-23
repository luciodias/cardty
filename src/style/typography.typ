#import "../core/defaults.typ": *
#import "../core/tokens.typ": *
#import "../core/geometry.typ": *

// Typography style resolution and text fitting.

#let resolve-text-style(theme, style) = {
  let typo = theme.at("typography", default: (:))
  let fallback = typo.at("body", default: (:))
  if style == none {
    return fallback
  }
  if type(style) == str {
    return typo.at(style, default: fallback)
  }
  if type(style) == dictionary {
    let base-name = style.at("base", default: "body")
    let base = typo.at(base-name, default: fallback)
    return deep-merge(base, omit(style, "base"))
  }
  fallback
}

#let resolve-font-style(theme, style) = {
  let s = resolve-text-style(theme, style)
  let out = s
  out
}

#let apply-text(body, theme, style) = {
  let s = resolve-text-style(theme, style)
  let fill = resolve-color(s.at("fill", default: "@text"), theme)
  let args = (fill: fill)
  for key in ("font", "size", "weight", "tracking") {
    if key in s {
      args.insert(key, s.at(key))
    }
  }
  if "style" in s {
    let st = s.style
    args.insert("style", st)
  }
  if "number-type" in s {
    args.insert("number-type", s.number-type)
  }
  text(..args, body)
}

#let resolve-par-style(theme, style) = {
  let s = resolve-text-style(theme, style)
  let out = (:)
  for key in ("leading", "spacing", "justify") {
    if key in s {
      out.insert(key, s.at(key))
    }
  }
  out
}

#let parse-box(dim) = {
  if type(dim) == array {
    assert(dim.len() == 2, message: "cardty: box array needs [width, height]")
    return (width: to-mm(dim.at(0)), height: to-mm(dim.at(1)))
  }
  if type(dim) == dictionary {
    let w = dim.at("width", default: dim.at("w", default: none))
    let h = dim.at("height", default: dim.at("h", default: none))
    assert(w != none and h != none, message: "cardty: box needs width and height")
    return (width: to-mm(w), height: to-mm(h))
  }
  panic("cardty: expected a box dictionary or [width, height] array, got " + repr(dim))
}

// Binary-search the largest font size in [min-size, max-size] that fits a box.
#let fit-by-size(render-fn, width-mm, height-mm, max-size: 12pt, min-size: 5pt) = {
  layout(size => {
    let lo = min-size / 1pt
    let hi = max-size / 1pt
    if hi <= lo {
      return render-fn(lo * 1pt)
    }
    let best = lo
    for _ in range(12) {
      let mid = (lo + hi) / 2
      let probe = measure(block(width: (width-mm * 1mm), render-fn(mid * 1pt)))
      if probe.height <= (height-mm * 1mm) + 0.01pt and probe.width <= (width-mm * 1mm) + 0.05mm {
        best = mid
        lo = mid
      } else {
        hi = mid
      }
    }
    render-fn(best * 1pt)
  })
}

// Public fitting helper. `content` may be any Typst content.
#let fit-text(content, box, max-size: 20pt, min-size: 6pt, policy: "shrink", style: (:)) = {
  let b = parse-box(box)
  if policy != "shrink" {
    return apply-text(content, (typography: (body: style), palette: (:)), style)
  }
  fit-by-size(size => apply-text(content, (typography: (body: (..style, size: size))), style), b.width, b.height, max-size: max-size, min-size: min-size)
}
