#import "@preview/cetz:0.5.3": draw
#import "../core/defaults.typ": *
#import "../core/geometry.typ": *
#import "../core/tokens.typ": *
#import "../style/texture.typ": to-path
#import "../builtin/icons.typ" as builtin-icons

#let lookup-icon(icon, theme) = {
  if type(icon) == str {
    if "icons" in theme and icon in theme.icons {
      return theme.icons.at(icon)
    }
    if icon in builtin-icons.icons {
      return builtin-icons.icons.at(icon)
    }
    panic("cardty: unknown icon `" + icon + "`. Register it in theme.icons or use a built-in icon.")
  }
  icon
}

#let scale-icon-commands(cmds, origin-x, origin-y, sx, sy) = {
  let out = ()
  for cmd in cmds {
    let name = cmd.at(0)
    if name in ("z", "Z") {
      out.push((name,))
      continue
    }
    let is-abs = name == upper(name)
    let base = name
    if name in ("H",) {
      let val = cmd.at(1)
      out.push((name, origin-x + val * sx))
      continue
    }
    if name in ("h",) {
      out.push((name, cmd.at(1) * sx))
      continue
    }
    if name in ("V",) {
      out.push((name, origin-y + cmd.at(1) * sy))
      continue
    }
    if name in ("v",) {
      out.push((name, cmd.at(1) * sy))
      continue
    }
    let entry = (base,)
    for i in range(1, cmd.len()) {
      let arg = cmd.at(i)
      if type(arg) == array and arg.len() >= 2 {
        let px = arg.at(0)
        let py = arg.at(1)
        if is-abs {
          entry.push((origin-x + px * sx, origin-y + py * sy))
        } else {
          entry.push((px * sx, py * sy))
        }
        if arg.len() > 2 {
          entry.push(arg.at(2))
        }
      } else {
        entry.push(arg)
      }
    }
    out.push(entry)
  }
  out
}

#let draw-icon(icon, theme, x, y, w, h, fill: none, stroke: none) = {
  let spec = lookup-icon(icon, theme)
  let cx = x + w / 2
  let cy = y + h / 2

  if type(spec) == content {
    draw.content((cx, cy), spec, anchor: "center")
    return
  }
  if type(spec) == path {
    draw.content((cx, cy), image(spec, width: w * 1mm, height: h * 1mm, fit: "contain"), anchor: "center")
    return
  }
  if type(spec) != dictionary {
    return
  }

  let source = spec.at("source", default: spec.at("kind", default: ""))
  if source in ("path", "image") or "path" in spec {
    let p = to-path(spec.at("path", default: spec.at("image", default: spec.source)))
    draw.content((cx, cy), image(p, width: w * 1mm, height: h * 1mm, fit: spec.at("fit", default: "contain")), anchor: "center")
    return
  }
  if "content" in spec {
    draw.content((cx, cy), block(width: w * 1mm, height: h * 1mm, align(center + horizon, spec.content)), anchor: "center")
    return
  }

  let paint-raw = spec.at("fill", default: "@accent")
  if fill != none {
    paint-raw = fill
  }
  let paint = resolve-color(paint-raw, theme)
  let stroke-val = spec.at("stroke", default: stroke)
  let real-stroke = none
  if stroke-val != none {
    if type(stroke-val) == dictionary {
      real-stroke = (paint: resolve-color(stroke-val.at("paint", default: "@accent"), theme), thickness: stroke-val.at("thickness", default: 0.4pt))
    } else if type(stroke-val) == color or type(stroke-val) == str {
      real-stroke = resolve-color(stroke-val, theme)
    } else {
      real-stroke = stroke-val
    }
  }

  if source == "svg-path" {
    let vb = spec.at("viewbox", default: (1, 1))
    let vw = 1
    let vh = 1
    if type(vb) == array {
      vw = vb.at(0)
      vh = vb.at(1)
    } else if type(vb) == dictionary {
      vw = vb.at("width", default: 1)
      vh = vb.at("height", default: 1)
    }
    let sx = w / vw
    let sy = h / vh
    let scaled = scale-icon-commands(spec.at("commands", default: ()), x, y, sx, sy)
    draw.svg-path(..scaled, fill: paint, stroke: real-stroke)
    return
  }

  let shape = spec.at("shape", default: if spec.at("name", default: none) != none { spec.name } else { "circle" })
  let r = calc.min(w, h) / 2 * 0.92
  if shape == "star" {
    draw.n-star((cx, cy), spec.at("sides", default: 5), radius: r, inner-radius: spec.at("inner-radius", default: 45%), fill: paint, stroke: real-stroke)
  } else if shape == "circle" {
    draw.circle((cx, cy), radius: (w / 2 * 0.92, h / 2 * 0.92), fill: paint, stroke: real-stroke)
  } else if shape == "diamond" {
    let pts = ((cx, cy + h * 0.46), (cx + w * 0.46, cy), (cx, cy - h * 0.46), (cx - w * 0.46, cy))
    draw.line(..pts, close: true, fill: paint, stroke: real-stroke)
  } else if shape == "triangle" {
    let pts = ((cx, cy + h * 0.44), (cx + w * 0.46, cy - h * 0.38), (cx - w * 0.46, cy - h * 0.38))
    draw.line(..pts, close: true, fill: paint, stroke: real-stroke)
  } else if shape == "shield" {
    let pts = (
      (cx - w * 0.40, cy + h * 0.44), (cx + w * 0.40, cy + h * 0.44),
      (cx + w * 0.40, cy + h * 0.02), (cx, cy - h * 0.46),
      (cx - w * 0.40, cy + h * 0.02),
    )
    draw.line(..pts, close: true, fill: paint, stroke: real-stroke)
  } else if shape == "hex" {
    let pts = ()
    for i in range(6) {
      let a = i * 60deg
      pts.push((cx + w * 0.46 * calc.cos(a), cy + h * 0.46 * calc.sin(a)))
    }
    draw.line(..pts, close: true, fill: paint, stroke: real-stroke)
  } else {
    draw.circle((cx, cy), radius: (w / 2 * 0.92, h / 2 * 0.92), fill: paint, stroke: real-stroke)
  }
}
