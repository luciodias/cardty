#import "../core/defaults.typ": *
#import "../core/geometry.typ": *
#import "../core/tokens.typ": *
#import "../style/paint.typ": *
#import "../builtin/textures.typ": *

// Texture and background resolution.

#let lookup-texture(texture, theme) = {
  if type(texture) == str {
    if "textures" in theme and texture in theme.textures {
      return theme.textures.at(texture)
    }
    if texture in textures {
      return textures.at(texture)
    }
    panic("cardty: unknown texture `" + texture + "`")
  }
  texture
}

#let to-size-pair(size, default: 6mm) = {
  if size == none {
    size = default
  }
  let s = size
  if type(s) == length {
    return (s / 1mm, s / 1mm)
  }
  if type(s) == int or type(s) == float {
    return (float(s), float(s))
  }
  if type(s) == array {
    assert(s.len() == 2, message: "cardty: texture size array needs two values")
    return (to-mm(s.at(0)), to-mm(s.at(1)))
  }
  if type(s) == dictionary {
    return (to-mm(s.at("width", default: 6mm)), to-mm(s.at("height", default: 6mm)))
  }
  panic("cardty: unsupported texture size " + repr(size))
}

#let to-path(value) = {
  if type(value) == path {
    return value
  }
  if type(value) == str {
    return path(value)
  }
  panic("cardty: expected a path or path string, got " + repr(value))
}

#let build-procedural(d, theme) = {
  let pattern = d.at("pattern", default: d.at("name", default: "dots"))
  let (tw, th) = to-size-pair(d.at("size", default: 6mm))
  let op = d.at("opacity", default: 100%)
  let col = color-alpha(resolve-color(d.at("color", default: "@ink"), theme), op)
  let thickness = d.at("thickness", default: 0.25pt)
  let stroke = (paint: col, thickness: thickness)
  let twl = tw * 1mm
  let thl = th * 1mm

  let body = {
    if pattern == "dots" {
      let r = d.at("radius", default: 0.35mm)
      let rf = r / 1mm
      place(top + left, dx: (tw / 2 - rf) * 1mm, dy: (th / 2 - rf) * 1mm, circle(radius: r, fill: col))
      if tw > 5 {
        place(top + left, dx: (tw * 0.15) * 1mm, dy: (th * 0.15) * 1mm, circle(radius: r * 0.65, fill: col))
        place(top + left, dx: (tw * 0.85) * 1mm, dy: (th * 0.85) * 1mm, circle(radius: r * 0.65, fill: col))
      }
    } else if pattern == "grid" {
      place(top + left, line(start: (0mm, 0mm), end: (twl, 0mm), stroke: stroke))
      place(top + left, line(start: (0mm, 0mm), end: (0mm, thl), stroke: stroke))
    } else if pattern == "lines" {
      place(top + left, line(start: (0mm, thl), end: (twl, 0mm), stroke: stroke))
    } else if pattern == "halftone" {
      let r = d.at("radius", default: 0.55mm)
      for (ix, iy) in ((0.25, 0.25), (0.75, 0.25), (0.25, 0.75), (0.75, 0.75)) {
        let rr = r * (0.45 + 0.55 * calc.max(ix, iy))
        place(top + left, dx: (tw * ix - rr / 1mm) * 1mm, dy: (th * iy - rr / 1mm) * 1mm, circle(radius: rr, fill: col))
      }
    } else if pattern == "stars" {
      let cx = tw / 2
      let cy = th / 2
      let r = d.at("radius", default: 0.8mm)
      let rf = r / 1mm
      place(top + left, line(start: ((cx - rf) * 1mm, cy * 1mm), end: ((cx + rf) * 1mm, cy * 1mm), stroke: (paint: col, thickness: 0.18pt)))
      place(top + left, line(start: (cx * 1mm, (cy - rf) * 1mm), end: (cx * 1mm, (cy + rf) * 1mm), stroke: (paint: col, thickness: 0.18pt)))
      place(top + left, dx: (cx - 0.18) * 1mm, dy: (cy - 0.18) * 1mm, circle(radius: 0.18mm, fill: col))
      place(top + left, dx: (tw * 0.18) * 1mm, dy: (th * 0.22) * 1mm, circle(radius: 0.14mm, fill: col))
      place(top + left, dx: (tw * 0.82) * 1mm, dy: (th * 0.78) * 1mm, circle(radius: 0.12mm, fill: col))
    } else {
      // grain / noise: deterministic positions inside each tile
      let density = d.at("density", default: 14)
      let base-r = d.at("radius", default: 0.22mm)
      for i in range(density) {
        let px = calc.rem(i * 37 + 11, 100) / 100.0
        let py = calc.rem(i * 61 + 7, 100) / 100.0
        let rr = base-r * (0.45 + calc.rem(i * 13 + 3, 10) / 10.0)
        place(top + left, dx: (tw * px - rr / 1mm) * 1mm, dy: (th * py - rr / 1mm) * 1mm, circle(radius: rr, fill: col))
      }
    }
  }
  tiling(size: (twl, thl), body)
}

#let resolve-texture(texture, theme, seen: ()) = {
  if texture == none {
    return none
  }
  if type(texture) == tiling {
    return texture
  }
  if type(texture) == str {
    assert(texture not in seen, message: "cardty: texture cycle detected at `" + texture + "`")
    return resolve-texture(lookup-texture(texture, theme), theme, seen: seen + (texture,))
  }
  if type(texture) != dictionary {
    return texture
  }
  let kind = texture.at("kind", default: "")
  if kind == "tiling" {
    let name = texture.at("name", default: none)
    if name == none {
      if "pattern" in texture {
        return build-procedural(texture, theme)
      }
      panic("cardty: tiling texture needs a `name` or `pattern`")
    }
    assert(name not in seen, message: "cardty: texture cycle detected at `" + name + "`")
    let base = lookup-texture(name, theme)
    let merged = if type(base) == dictionary {
      deep-merge(base, omit(texture, "kind", "name"))
    } else {
      texture
    }
    return resolve-texture(merged, theme, seen: seen + (name,))
  }
  if kind == "procedural" or kind == "texture" {
    if "pattern" in texture or kind == "procedural" {
      return build-procedural(texture, theme)
    }
    if "name" in texture {
      return resolve-texture((kind: "tiling", ..texture), theme, seen: seen)
    }
    return build-procedural(texture, theme)
  }
  if kind == "image" {
    let src = texture.at("path", default: texture.at("image", default: texture.at("source", default: none)))
    assert(src != none, message: "cardty: image texture needs `path`")
    let p = if type(src) == content { src } else { image(to-path(src), width: 100%, height: 100%, fit: texture.at("fit", default: "cover")) }
    let (tw, th) = to-size-pair(texture.at("size", default: 12mm), default: 12mm)
    let body = {
      if type(src) == content {
        place(top + left, src)
      } else {
        place(top + left, image(to-path(src), width: tw * 1mm, height: th * 1mm, fit: texture.at("fit", default: "cover")))
      }
    }
    tiling(size: (tw * 1mm, th * 1mm), body)
  } else {
    if "pattern" in texture {
      return build-procedural(texture, theme)
    }
    texture
  }
}

#let resolve-fill(value, theme) = {
  if value == none {
    return none
  }
  if type(value) == tiling or type(value) == color or type(value) == gradient {
    return value
  }
  if type(value) == dictionary {
    let kind = value.at("kind", default: "")
    if kind in ("tiling", "procedural", "texture") {
      return resolve-texture(value, theme)
    }
    if kind == "image" {
      return none
    }
    return resolve-paint(value, theme)
  }
  if type(value) == str {
    return resolve-paint(value, theme)
  }
  value
}

#let resolve-background(bg, theme) = {
  if bg == none {
    return (kind: "none")
  }
  if type(bg) == dictionary and bg.at("kind", default: "") == "image" {
    let raw = bg.at("path", default: bg.at("image", default: bg.at("source", default: bg.at("content", default: none))))
    assert(raw != none, message: "cardty: image background needs `path`, `image` or `content`")
    return (
      kind: "image",
      path: if type(raw) == path or type(raw) == str { to-path(raw) } else { none },
      content: if type(raw) == content { raw } else { none },
      fit: bg.at("fit", default: "cover"),
      opacity: bg.at("opacity", default: 100%),
    )
  }
  if type(bg) == dictionary and bg.at("kind", default: "") in ("tiling", "procedural", "texture") {
    return (kind: "paint", paint: resolve-texture(bg, theme))
  }
  (kind: "paint", paint: resolve-fill(bg, theme))
}
