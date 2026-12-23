#import "../core/tokens.typ": *

// Resolve a solid color or gradient descriptor into a Typst paint.

#let gradient-kind(d) = {
  let k = d.at("kind", default: "")
  if k == "radial-gradient" {
    return "radial"
  }
  if k == "conic-gradient" {
    return "conic"
  }
  if k == "linear-gradient" {
    return "linear"
  }
  d.at("type", default: k)
}

#let resolve-gradient(d, theme) = {
  let kind = gradient-kind(d)
  let stops = d.at("stops", default: none)
  let g = none
  if stops != none {
    let resolved = ()
    for s in stops {
      if type(s) == array {
        assert(s.len() >= 1, message: "cardty: gradient stop array must contain a color")
        let c = resolve-color(s.at(0), theme)
        if s.len() >= 2 {
          resolved.push((c, s.at(1)))
        } else {
          resolved.push(c)
        }
      } else {
        resolved.push(resolve-color(s, theme))
      }
    }
    if kind == "radial" {
      g = gradient.radial(..resolved)
    } else if kind == "conic" {
      g = gradient.conic(..resolved)
    } else {
      g = gradient.linear(..resolved, angle: d.at("angle", default: 90deg))
    }
  } else {
    let from-col = resolve-color(d.at("from", default: d.at("start", default: "@paper")), theme)
    let to-col = resolve-color(d.at("to", default: d.at("end", default: "@ink")), theme)
    if kind == "radial" {
      g = gradient.radial(from-col, to-col)
    } else if kind == "conic" {
      g = gradient.conic(from-col, to-col)
    } else {
      g = gradient.linear(from-col, to-col, angle: d.at("angle", default: 90deg))
    }
  }
  if "opacity" in d {
    // Opacity on gradients is not directly supported by Typst; bake it into stops.
    let op = as-ratio(d.opacity)
    if op < 100% and stops != none {
      let resolved = ()
      for s in stops {
        if type(s) == array {
          resolved.push((color-alpha(resolve-color(s.at(0), theme), op), s.at(1)))
        } else {
          resolved.push(color-alpha(resolve-color(s, theme), op))
        }
      }
      if kind == "radial" {
        return gradient.radial(..resolved)
      }
      if kind == "conic" {
        return gradient.conic(..resolved)
      }
      return gradient.linear(..resolved, angle: d.at("angle", default: 90deg))
    }
  }
  g
}

#let resolve-paint(value, theme) = {
  let t = type(value)
  if t == color or t == gradient or t == tiling {
    return value
  }
  if t == str {
    return resolve-color(value, theme)
  }
  if t == dictionary {
    let kind = value.at("kind", default: "")
    if kind in ("gradient", "linear-gradient", "radial-gradient", "conic-gradient") or ("stops" in value and "from" in value) {
      return resolve-gradient(value, theme)
    }
    if kind == "gradient" or kind == "linear" or kind == "radial" or kind == "conic" {
      return resolve-gradient(value, theme)
    }
    if kind == "none" {
      return none
    }
    if kind == "fill" or kind == "paint" or kind == "solid" or kind == "color" {
      if "fill" in value {
        return resolve-paint(value.fill, theme)
      }
      if "paint" in value {
        return resolve-paint(value.paint, theme)
      }
      if "color" in value {
        let c = resolve-color(value.color, theme)
        if "opacity" in value {
          return color-alpha(c, value.opacity)
        }
        return c
      }
    }
    if "stops" in value {
      return resolve-gradient(value, theme)
    }
    if "fill" in value {
      return resolve-paint(value.fill, theme)
    }
    if "color" in value {
      let c = resolve-color(value.color, theme)
      if "opacity" in value {
        return color-alpha(c, value.opacity)
      }
      return c
    }
    if kind in ("tint", "shade", "mix", "alpha", "token") {
      return resolve-color(value, theme)
    }
    return value
  }
  panic("cardty: unsupported paint " + repr(value))
}
