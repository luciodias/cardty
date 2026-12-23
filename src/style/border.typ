#import "@preview/cetz:0.5.3": draw
#import "../core/defaults.typ": *
#import "../core/geometry.typ": *
#import "../core/tokens.typ": *

#let make-stroke(paint, thickness, dash: none) = {
  let s = (paint: paint, thickness: thickness)
  if dash != none {
    s.insert("dash", dash)
  }
  s
}

#let clamp-radius(r, w, h) = {
  calc.max(0, calc.min(r, calc.min(w, h) / 2))
}

#let draw-border(border, theme, width, height, card-radius: 0) = {
  if border == none {
    return
  }
  let b = border
  if type(b) == str {
    b = (kind: "solid", paint: b)
  }
  if type(b) != dictionary {
    return
  }
  let kind = b.at("kind", default: "solid")
  if kind == "none" {
    return
  }
  let paint = resolve-color(b.at("paint", default: "@border-color"), theme)
  let thickness = b.at("thickness", default: 0.6pt)
  let inset = to-mm(b.at("inset", default: 0mm))
  let radius-src = if "radius" in b { b.radius } else { card-radius }
  let radius = if type(radius-src) == ratio {
    (radius-src / 100%) * calc.min(width, height) / 2
  } else {
    to-mm(radius-src)
  }
  let dash = if "dash" in b { b.dash } else if kind == "dashed" { "dashed" } else { none }
  let stroke = make-stroke(paint, thickness, dash: dash)

  let x1 = inset
  let y1 = inset
  let x2 = width - inset
  let y2 = height - inset
  let bw = x2 - x1
  let bh = y2 - y1
  if bw <= 0 or bh <= 0 {
    return
  }
  let rr = clamp-radius(radius - inset * 0.35, bw, bh)

  let draw-rounded(ins, st, rad) = {
    draw.rect((ins, ins), (width - ins, height - ins), radius: clamp-radius(rad, width - 2 * ins, height - 2 * ins), fill: none, stroke: st)
  }

  if kind in ("solid", "rounded", "dashed") {
    draw-rounded(inset, stroke, rr)
  } else if kind == "double" {
    draw-rounded(inset, stroke, rr)
    let gap = to-mm(b.at("gap", default: 1.2mm))
    let inner-paint = resolve-color(b.at("inner-paint", default: b.at("paint", default: "@border-color")), theme)
    let inner-thick = b.at("inner-thickness", default: thickness * 0.55)
    let inner-stroke = make-stroke(inner-paint, inner-thick, dash: b.at("inner-dash", default: none))
    draw-rounded(inset + gap, inner-stroke, calc.max(0, rr - gap * 0.5))
  } else if kind == "ornate" {
    draw-rounded(inset, stroke, rr)
    let gap = to-mm(b.at("gap", default: 1.2mm))
    let inner-paint = resolve-color(b.at("inner-paint", default: b.at("paint", default: "@border-color")), theme)
    let inner-thick = b.at("inner-thickness", default: thickness * 0.55)
    let inner-stroke = make-stroke(inner-paint, inner-thick)
    draw-rounded(inset + gap, inner-stroke, calc.max(0, rr - gap * 0.5))
    let motif = resolve-color(b.at("motif", default: "@accent"), theme)
    let orn-radius = to-mm(b.at("motif-radius", default: 0.65mm))
    let off = inset + gap + to-mm(b.at("motif-offset", default: 0.45mm))
    for (px, py) in ((off, off), (width - off, off), (width - off, height - off), (off, height - off)) {
      draw.circle((px, py), radius: orn-radius, fill: motif, stroke: none)
    }
  } else if kind == "chamfered" {
    let ch = calc.min(to-mm(b.at("chamfer", default: 3mm)), calc.min(bw, bh) / 2)
    let pts = (
      (x1 + ch, y1), (x2 - ch, y1), (x2, y1 + ch), (x2, y2 - ch),
      (x2 - ch, y2), (x1 + ch, y2), (x1, y2 - ch), (x1, y1 + ch),
    )
    draw.line(..pts, close: true, fill: none, stroke: stroke)
  } else if kind == "hex" {
    let cx = width / 2
    let cy = height / 2
    let rx = bw / 2
    let ry = bh / 2
    let pts = ()
    for i in range(6) {
      let a = i * 60deg
      pts.push((cx + rx * calc.cos(a), cy + ry * calc.sin(a)))
    }
    draw.line(..pts, close: true, fill: none, stroke: stroke)
  } else if kind in ("circle", "oval") {
    draw.circle((width / 2, height / 2), radius: (bw / 2, bh / 2), fill: none, stroke: stroke)
  } else if kind == "polygon" {
    let pts = b.at("points", default: ())
    if pts.len() >= 3 {
      draw.line(..pts, close: true, fill: none, stroke: stroke)
    }
  } else {
    draw-rounded(inset, stroke, rr)
  }
}
