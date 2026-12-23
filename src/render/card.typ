#import "@preview/cetz:0.5.3" as cetz
#import "@preview/cetz:0.5.3": draw
#import "../core/defaults.typ": *
#import "../core/geometry.typ": *
#import "../core/tokens.typ": *
#import "../core/schema.typ": resolve-card, card-spec
#import "../style/paint.typ": resolve-paint
#import "../style/texture.typ": to-path, resolve-fill
#import "../style/border.typ": draw-border
#import "../style/icon.typ": draw-icon
#import "../style/typography.typ": resolve-text-style, fit-by-size
#import "markdown.typ": markdown-render

// Helpers --------------------------------------------------------------------

#let align-fn = align

#let plain-value(v) = {
  if v == none {
    return none
  }
  let t = type(v)
  if t == str or t == content {
    return v
  }
  if t == int or t == float or t == bool {
    return str(v)
  }
  if t == array {
    let parts = ()
    for item in v {
      let x = plain-value(item)
      if x != none {
        parts.push(if type(x) == content { repr(item) } else { str(x) })
      }
    }
    return parts.join(", ")
  }
  if t == dictionary {
    for k in ("text", "label", "name", "value") {
      if k in v and v.at(k) != none and type(v.at(k)) in (str, content) {
        return v.at(k)
      }
    }
    return none
  }
  none
}

#let field-value(resolved, field) = {
  if field == none {
    return none
  }
  let keys = if type(field) == array { field } else { (field,) }
  for k in keys {
    if k in resolved.fields and resolved.fields.at(k) != none {
      return resolved.fields.at(k)
    }
  }
  if "id" in keys {
    return resolved.id
  }
  none
}

#let align-h(v) = {
  if v == "center" {
    center
  } else if v == "right" or v == "east" {
    right
  } else {
    left
  }
}

#let align-v(v) = {
  if v in ("center", "middle", "horizon") {
    horizon
  } else if v == "bottom" or v == "south" {
    bottom
  } else {
    top
  }
}

#let make-box(body, width: none, height: none, align: "left", valign: "top", inset: 0mm, clip: false, radius: 0mm, fill: none, stroke: none) = {
  let alignment = align-h(align) + align-v(valign)
  let kw = (
    width: if width == none { 100% } else { width },
    height: if height == none { 100% } else { height },
    clip: clip,
    inset: inset,
    stroke: stroke,
    fill: fill,
  )
  if radius != 0mm and radius != 0 {
    kw.insert("radius", radius)
  }
  block(..kw, align-fn(alignment, body))
}

#let place-content(resolved, region, body, wrap) = {
  let top = resolved.height - region.y
  let bottom = resolved.height - (region.y + region.h)
  draw.content((region.x, top), (region.x + region.w, bottom), body, wrap: wrap)
}

#let styled-text(value, theme, style) = {
  let args = (:)
  let fill = resolve-color(style.at("fill", default: "@text"), theme)
  args.insert("fill", fill)
  if "font" in style { args.insert("font", style.font) }
  if "size" in style { args.insert("size", style.size) }
  if "weight" in style { args.insert("weight", style.weight) }
  if "style" in style { args.insert("style", style.style) }
  if "tracking" in style { args.insert("tracking", style.tracking) }
  text(..args, value)
}

#let draw-styled-text(resolved, region, value, opts, style, default-align: "left", default-valign: "top") = {
  let val = plain-value(value)
  if val == none {
    return
  }
  let style = resolve-text-style(resolved.theme, style)
  if "text-fill" in opts {
    style = deep-merge(style, (fill: opts.at("text-fill")))
  }
  if "text-style" in opts {
    style = deep-merge(style, opts.at("text-style"))
  }
  let fit = opts.at("fit", default: "shrink")
  let max-size = opts.at("max-size", default: style.at("size", default: 8pt))
  let min-size = opts.at("min-size", default: calc.max(4pt, max-size * 0.55))
  let align = opts.at("align", default: style.at("align", default: default-align))
  let valign = opts.at("valign", default: style.at("valign", default: default-valign))
  let inset = opts.at("inset", default: 0mm)
  let uppercase = opts.at("uppercase", default: false)
  if uppercase {
    if type(val) == str {
      val = upper(val)
    } else if type(val) == content {
      val = upper(val)
    }
  }
  let render-fn = sz => styled-text(val, resolved.theme, deep-merge(style, (size: sz)))
  let body = if fit == "shrink" {
    fit-by-size(render-fn, region.w, region.h, max-size: max-size, min-size: min-size)
  } else {
    render-fn(max-size)
  }
  let clip = fit in ("clip", "truncate")
  let radius = opts.at("radius", default: 0mm)
  let wrap = b => make-box(b, width: region.w * 1mm, height: region.h * 1mm, align: align, valign: valign, inset: inset, clip: clip, radius: radius)
  place-content(resolved, region, body, wrap)
}

#let draw-markdown-slot(resolved, region, value, opts, style, default-align: "left", default-valign: "top") = {
  if value == none {
    return
  }
  let style = resolve-text-style(resolved.theme, style)
  let fit = opts.at("fit", default: "shrink")
  let max-size = opts.at("max-size", default: style.at("size", default: 8pt))
  let min-size = opts.at("min-size", default: calc.max(4pt, max-size * 0.55))
  let align = opts.at("align", default: style.at("align", default: default-align))
  let valign = opts.at("valign", default: style.at("valign", default: default-valign))
  let inset = opts.at("inset", default: 0mm)
  let raw-typst = opts.at("raw-typst", default: false)
  let render-fn = sz => markdown-render(value, resolved.theme, style: style, base-size: sz, raw-typst: raw-typst)
  let body = if fit == "shrink" {
    fit-by-size(render-fn, region.w, region.h, max-size: max-size, min-size: min-size)
  } else {
    render-fn(max-size)
  }
  let clip = fit in ("clip", "truncate")
  let wrap = b => make-box(b, width: region.w * 1mm, height: region.h * 1mm, align: align, valign: valign, inset: inset, clip: clip)
  place-content(resolved, region, body, wrap)
}

#let image-value(v) = {
  if type(v) == dictionary {
    let src = v.at("path", default: v.at("image", default: v.at("source", default: v.at("content", default: none))))
    return (src: src, fit: v.at("fit", default: none))
  }
  (src: v, fit: none)
}

#let fitted-content(src, fit) = layout(size => {
  let m = measure(src)
  if m.width <= 0pt or m.height <= 0pt {
    return src
  }
  let sx = size.width / m.width
  let sy = size.height / m.height
  let fx = if fit == "contain" { calc.min(sx, sy) } else { calc.max(sx, sy) }
  let fy = fx
  if fit == "stretch" {
    fx = sx
    fy = sy
  }
  place(center + horizon, scale(x: fx * 100%, y: fy * 100%, src))
})

#let draw-image-slot(resolved, region, value, opts, radius-override: none) = {
  let iv = image-value(value)
  let src = iv.src
  if src == none {
    return
  }
  let fit = iv.fit
  if fit == none {
    fit = opts.at("fit", default: "cover")
  }
  let kind = type(src)
  let img = none
  if kind == path or kind == str {
    img = image(to-path(src), width: 100%, height: 100%, fit: fit)
  } else if kind == content {
    img = fitted-content(src, fit)
  } else {
    return
  }
  let radius = if radius-override != none { radius-override } else { to-mm(opts.at("radius", default: 1.4mm)) }
  let frame = opts.at("frame", default: false)
  let stroke = none
  if frame {
    stroke = (paint: resolve-color(opts.at("frame-color", default: "@border-color"), resolved.theme), thickness: opts.at("frame-thickness", default: 0.5pt))
  }
  let frame-fill = if "frame-fill" in opts { resolve-fill(opts.frame-fill, resolved.theme) } else { none }
  let inset = opts.at("inset", default: 0mm)
  let wrap = b => make-box(b, width: region.w * 1mm, height: region.h * 1mm, align: "center", valign: "horizon", inset: inset, clip: true, radius: radius * 1mm, fill: frame-fill, stroke: stroke)
  place-content(resolved, region, img, wrap)
}

#let draw-badge(resolved, region, value, opts, default-shape: "circle", default-style: "badge") = {
  let val = plain-value(value)
  if val == none {
    return
  }
  let shape = opts.at("shape", default: default-shape)
  let x = region.x
  let y = resolved.height - (region.y + region.h)
  let w = region.w
  let h = region.h
  let cx = x + w / 2
  let cy = y + h / 2
  let fill-raw = opts.at("fill", default: "@badge-fill")
  let fill = resolve-fill(fill-raw, resolved.theme)
  let stroke = none
  if "stroke" in opts and opts.stroke != none {
    let sc = resolve-color(opts.stroke, resolved.theme)
    stroke = (paint: sc, thickness: opts.at("stroke-thickness", default: 0.4pt))
  }
  if shape == "circle" {
    draw.circle((cx, cy), radius: (w / 2 * 0.97, h / 2 * 0.97), fill: fill, stroke: stroke)
  } else if shape == "rounded" {
    let rad = to-mm(opts.at("radius", default: calc.min(w, h) * 0.22 * 1mm))
    draw.rect((x, y), (x + w, y + h), radius: calc.min(rad, calc.min(w, h) / 2), fill: fill, stroke: stroke)
  } else if shape == "hex" or shape == "diamond" {
    let pts = ()
    let sides = if shape == "hex" { 6 } else { 4 }
    for i in range(sides) {
      let a = if shape == "diamond" { i * 90deg + 90deg } else { i * 60deg }
      pts.push((cx + w / 2 * 0.97 * calc.cos(a), cy + h / 2 * 0.97 * calc.sin(a)))
    }
    draw.line(..pts, close: true, fill: fill, stroke: stroke)
  } else {
    draw.circle((cx, cy), radius: (w / 2 * 0.97, h / 2 * 0.97), fill: fill, stroke: stroke)
  }

  let style = resolve-text-style(resolved.theme, opts.at("style", default: default-style))
  if "text-fill" in opts {
    style = deep-merge(style, (fill: opts.at("text-fill")))
  }
  let fit = opts.at("fit", default: "shrink")
  let max-size = opts.at("max-size", default: style.at("size", default: 11pt))
  let min-size = opts.at("min-size", default: calc.max(4pt, max-size * 0.5))
  let render-fn = sz => styled-text(val, resolved.theme, deep-merge(style, (size: sz)))
  let body = if fit == "shrink" {
    fit-by-size(render-fn, region.w * 0.86, region.h * 0.86, max-size: max-size, min-size: min-size)
  } else {
    render-fn(max-size)
  }
  let wrap = b => make-box(b, width: region.w * 1mm, height: region.h * 1mm, align: "center", valign: "horizon", clip: false)
  place-content(resolved, region, body, wrap)
}

#let draw-footer(resolved, region, opts, style-src: "footer") = {
  let flds = opts.at("fields", default: ("rarity", "id"))
  if type(flds) != array {
    flds = (flds,)
  }
  let style = resolve-text-style(resolved.theme, style-src)
  let valign = opts.at("valign", default: "horizon")
  if flds.len() == 1 {
    let v = plain-value(field-value(resolved, flds.at(0)))
    if v != none {
      draw-styled-text(resolved, region, v, (fit: opts.at("fit", default: "shrink"), inset: opts.at("inset", default: 0mm)), style, default-align: "left", default-valign: valign)
    }
  } else {
    let left-region = (x: region.x, y: region.y, w: region.w / 2, h: region.h)
    let right-region = (x: region.x + region.w / 2, y: region.y, w: region.w / 2, h: region.h)
    let lv = plain-value(field-value(resolved, flds.at(0)))
    let rv = plain-value(field-value(resolved, flds.at(1)))
    let fit = opts.at("fit", default: "shrink")
    let inset = opts.at("inset", default: 0mm)
    if lv != none {
      draw-styled-text(resolved, left-region, lv, (fit: fit, inset: inset, align: "left"), style, default-align: "left", default-valign: valign)
    }
    if rv != none {
      draw-styled-text(resolved, right-region, rv, (fit: fit, inset: inset, align: "right"), style, default-align: "right", default-valign: valign)
    }
  }
}

// Main slot dispatcher -------------------------------------------------------

#let draw-slot(resolved, slot-id, slot) = {
  if slot == none {
    return
  }
  if type(slot) == function {
    let out = slot(resolved, (x: 0, y: 0, w: resolved.width, h: resolved.height))
    if out != none {
      place-content(resolved, (x: 0, y: 0, w: resolved.width, h: resolved.height), out, b => make-box(b, width: resolved.width * 1mm, height: resolved.height * 1mm))
    }
    return
  }
  if type(slot) != dictionary {
    return
  }
  let theme = resolved.theme
  let comp = slot.at("component", default: "text")
  let comp-defaults = (:)
  if type(comp) == function {
    let out = comp(resolved, slot, (x: 0, y: 0, w: resolved.width, h: resolved.height))
    if out != none {
      place-content(resolved, (x: 0, y: 0, w: resolved.width, h: resolved.height), out, b => make-box(b, width: resolved.width * 1mm, height: resolved.height * 1mm))
    }
    return
  }
  if type(comp) == str {
    let cdefs = theme.at("components", default: (:))
    if comp in cdefs and type(cdefs.at(comp)) == dictionary {
      comp-defaults = deep-merge(comp-defaults, cdefs.at(comp))
    }
    if slot-id in cdefs and type(cdefs.at(slot-id)) == dictionary {
      comp-defaults = deep-merge(comp-defaults, cdefs.at(slot-id))
    }
  }
  let opts = deep-merge(comp-defaults, slot)
  let region = resolve-slot-rect(opts, resolved.width, resolved.height)

  if comp in ("title", "text", "type-line") {
    let field = opts.at("field", default: if comp == "type-line" { ("kind", "type") } else { "name" })
    let value = field-value(resolved, field)
    if value == none and comp == "type-line" and resolved.type-name != "" {
      value = resolved.type-name
    }
    if value == none and comp == "text" {
      value = field-value(resolved, "text")
    }
    let default-style = if comp == "title" { "title" } else if comp == "type-line" { "small" } else { "body" }
    let style = opts.at("style", default: default-style)
    let val-align = opts.at("valign", default: if comp == "title" or comp == "type-line" { "horizon" } else { "top" })
    draw-styled-text(resolved, region, value, opts, style, default-valign: val-align)
  } else if comp == "markdown" {
    let field = opts.at("field", default: "text")
    let value = field-value(resolved, field)
    if value == none {
      value = field-value(resolved, "text")
    }
    let style = opts.at("style", default: "body")
    draw-markdown-slot(resolved, region, value, opts, style)
  } else if comp in ("image", "art") {
    let field = opts.at("field", default: "art")
    let value = field-value(resolved, field)
    draw-image-slot(resolved, region, value, opts)
  } else if comp in ("badge", "cost", "stat", "ribbon") {
    let field = opts.at("field", default: if comp == "cost" { "cost" } else if comp == "ribbon" { "rarity" } else { "value" })
    let value = field-value(resolved, field)
    if value == none {
      value = opts.at("value", default: none)
    }
    let shape = if comp == "ribbon" { opts.at("shape", default: "rounded") } else if comp == "stat" { opts.at("shape", default: "rounded") } else { opts.at("shape", default: "circle") }
    draw-badge(resolved, region, value, opts, default-shape: shape, default-style: opts.at("style", default: "badge"))
  } else if comp in ("footer", "collector-info") {
    let style = opts.at("style", default: if comp == "collector-info" { "footer" } else { "footer" })
    draw-footer(resolved, region, opts, style-src: style)
  } else if comp == "divider" {
    let paint = resolve-color(opts.at("paint", default: "@border-color"), theme)
    let thick = opts.at("thickness", default: 0.35pt)
    let x1 = region.x
    let x2 = region.x + region.w
    let cy = resolved.height - (region.y + region.h / 2)
    draw.line((x1, cy), (x2, cy), stroke: (paint: paint, thickness: thick))
    let dr = calc.min(region.h * 0.38, 0.85)
    if dr > 0.1 {
      draw.circle((region.x + region.w / 2, cy), radius: dr, fill: paint, stroke: none)
    }
  } else if comp == "rarity-strip" {
    let value = field-value(resolved, opts.at("field", default: "rarity"))
    if value != none and type(value) == str {
      let key = lower(value)
      let color-key = if key in theme.palette or key in theme.tokens { "@" + key } else { "@muted" }
      let paint = resolve-color(color-key, theme)
      let x = region.x
      let y = resolved.height - (region.y + region.h)
      draw.rect((x, y), (x + region.w, y + region.h), radius: region.h / 2, fill: paint, stroke: none)
    }
  } else if comp == "panel" {
    let paint = resolve-fill(opts.at("fill", default: rgb("#00000066")), theme)
    if paint != none {
      let x = region.x
      let y = resolved.height - (region.y + region.h)
      let rad = to-mm(opts.at("radius", default: 0mm))
      let stroke = none
      if "stroke" in opts and opts.stroke != none {
        stroke = (paint: resolve-color(opts.stroke, theme), thickness: opts.at("thickness", default: 0.4pt))
      }
      if rad > 0 {
        draw.rect((x, y), (x + region.w, y + region.h), radius: rad, fill: paint, stroke: stroke)
      } else {
        draw.rect((x, y), (x + region.w, y + region.h), fill: paint, stroke: stroke)
      }
    }
  } else if comp in ("pips", "pip-row") {
    let value = field-value(resolved, opts.at("field", default: "pips"))
    if value == none {
      value = opts.at("value", default: none)
    }
    let count = 0
    if type(value) == int or type(value) == float {
      count = int(calc.max(0, value))
    } else if type(value) == array {
      count = value.len()
    }
    let total = opts.at("max", default: none)
    if total == none {
      total = count
    } else {
      total = int(total)
    }
    if total <= 0 {
      return
    }
    let paint = resolve-color(opts.at("paint", default: "@accent"), theme)
    let r = calc.min(region.h * 0.36, region.w / (total * 2.0) * 0.72)
    let cy = resolved.height - (region.y + region.h / 2)
    for i in range(total) {
      let cx = region.x + region.w * (i + 0.5) / total
      if i < count {
        draw.circle((cx, cy), radius: r, fill: paint, stroke: none)
      } else {
        draw.circle((cx, cy), radius: r, fill: none, stroke: (paint: paint, thickness: 0.35pt))
      }
    }
  } else if comp == "icon" {
    let value = opts.at("icon", default: field-value(resolved, opts.at("field", default: "icon")))
    if value == none {
      value = field-value(resolved, "icon")
    }
    if value != none {
      let x = region.x
      let y = resolved.height - (region.y + region.h)
      draw-icon(value, theme, x, y, region.w, region.h, fill: opts.at("fill", default: none), stroke: opts.at("stroke", default: none))
    }
  } else if type(comp) == str {
    let cdefs = theme.at("components", default: (:))
    if comp in cdefs and type(cdefs.at(comp)) == function {
      let out = (cdefs.at(comp))(resolved, slot, region)
      if out != none {
        place-content(resolved, region, out, b => make-box(b, width: region.w * 1mm, height: region.h * 1mm))
      }
    }
  }
}

// Card canvas ----------------------------------------------------------------

#let render-card-resolved(resolved) = {
  let W = resolved.width
  let H = resolved.height
  let b = resolved.bleed
  let r = resolved.radius
  let theme = resolved.theme
  let outer-rad = if r > 0 {
    calc.min(r + b, calc.min((W + 2 * b) / 2, (H + 2 * b) / 2))
  } else { 0 }
  let slots = resolved.layout.at("slots", default: (:))
  let art-bleed = resolved.layout.at("art-bleed", default: false)
  let bg = resolved.background

  cetz.canvas(length: 1mm, padding: 0pt, {
    // Bounds and background
    let initial-fill = if bg.kind == "paint" and bg.at("paint", default: none) != none {
      bg.paint
    } else {
      rgb("#00000000")
    }
    if outer-rad > 0 {
      draw.rect((-b, -b), (W + b, H + b), radius: outer-rad, fill: initial-fill, stroke: none)
    } else {
      draw.rect((-b, -b), (W + b, H + b), fill: initial-fill, stroke: none)
    }

    if bg.kind == "image" {
      let fit = bg.at("fit", default: "cover")
      let img = none
      if bg.at("path", default: none) != none {
        img = image(bg.path, width: 100%, height: 100%, fit: fit)
      } else if bg.at("content", default: none) != none {
        img = fitted-content(bg.content, fit)
      }
      if img != none {
        let wrap = body => make-box(body, width: (W + 2 * b) * 1mm, height: (H + 2 * b) * 1mm, align: "center", valign: "horizon", clip: true, radius: outer-rad * 1mm)
        draw.content((-b, H + b), (W + b, -b), img, wrap: wrap)
      }
    }

    if resolved.texture != none {
      if outer-rad > 0 {
        draw.rect((-b, -b), (W + b, H + b), radius: outer-rad, fill: resolved.texture, stroke: none)
      } else {
        draw.rect((-b, -b), (W + b, H + b), fill: resolved.texture, stroke: none)
      }
    }

    // Full-bleed artwork is placed below the border.
    if art-bleed and "art" in slots {
      let slot = slots.at("art")
      if slot != none and type(slot) == dictionary {
        let art-defaults = if "components" in theme { theme.components.at("art", default: (:)) } else { (:) }
        let opts = deep-merge(art-defaults, slot)
        opts = deep-merge(opts, (fit: "cover", frame: false))
        let value = field-value(resolved, opts.at("field", default: "art"))
        let bleed-region = (x: -b, y: -b, w: W + 2 * b, h: H + 2 * b)
        draw-image-slot(resolved, bleed-region, value, opts, radius-override: outer-rad)
      }
    }

    draw-border(resolved.border, theme, W, H, card-radius: r)

    for (slot-id, slot) in slots {
      if slot == none {
        continue
      }
      if art-bleed and slot-id == "art" {
        continue
      }
      draw-slot(resolved, slot-id, slot)
    }
  })
}

#let render-card(spec, style: (:)) = {
  let resolved = if type(spec) == dictionary and spec.at("kind", default: "") == "card-resolved" {
    spec
  } else {
    resolve-card(spec, style: style)
  }
  render-card-resolved(resolved)
}

#let card(kind, data, overrides: (:), back: none, ..style) = {
  let sp = if type(kind) == dictionary and kind.at("kind", default: "") == "card-spec" {
    kind
  } else {
    card-spec(kind, data, overrides: overrides, back: back, ..style)
  }
  render-card(sp)
}
