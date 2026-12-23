#import "defaults.typ": *
#import "geometry.typ": *
#import "tokens.typ": *
#import "../builtin/themes.typ" as builtin-themes
#import "../builtin/layouts.typ" as builtin-layouts
#import "../style/texture.typ": resolve-background, resolve-texture

// Theme resolution -----------------------------------------------------------

#let resolve-theme(value) = {
  if value == none or value == "default" {
    return builtin-themes.default-theme
  }
  if type(value) == str {
    assert(value in builtin-themes.themes, message: "cardty: unknown theme `" + value + "`. Expected one of: " + builtin-themes.themes.keys().join(", "))
    return resolve-theme(builtin-themes.themes.at(value))
  }
  if type(value) != dictionary {
    panic("cardty: expected a theme dictionary or preset name, got " + repr(value))
  }
  let parent = builtin-themes.default-theme
  if "base" in value and value.base != none {
    parent = resolve-theme(value.base)
  }
  let rest = omit(value, "base")
  let merged = deep-merge(parent, rest)
  merged.insert("kind", "theme")
  merged
}

#let theme(base: none, ..fields) = {
  let d = fields.named()
  if base != none {
    d.insert("base", base)
  }
  resolve-theme(d)
}

// Style constructors ---------------------------------------------------------

#let border(kind: "solid", ..fields) = {
  let d = fields.named()
  d.insert("kind", kind)
  d
}

#let texture(name: none, ..fields) = {
  let d = fields.named()
  if name != none {
    d.insert("name", name)
    if not "kind" in d {
      d.insert("kind", "tiling")
    }
  } else if not "kind" in d {
    d.insert("kind", "procedural")
  }
  d
}

#let icon(name, ..fields) = {
  let d = fields.named()
  d.insert("name", name)
  if not "kind" in d {
    d.insert("kind", "icon")
  }
  d
}

#let component(name, ..opts) = {
  let d = opts.named()
  d.insert("kind", "component")
  d.insert("name", name)
  d
}

#let layout(name: none, base: none, slots: (:), ..fields) = {
  let d = fields.named()
  d.insert("kind", "layout")
  if name != none {
    d.insert("name", name)
  }
  if base != none {
    d.insert("base", base)
  }
  d.insert("slots", slots)
  d
}

#let card-type(
  name: none,
  theme: none,
  layout: none,
  defaults: (:),
  slots: none,
  generate: none,
  back: none,
  required: (),
  ..fields,
) = {
  let d = fields.named()
  d.insert("kind", "card-type")
  d.insert("name", name)
  d.insert("theme", theme)
  d.insert("layout", layout)
  d.insert("defaults", defaults)
  d.insert("generate", generate)
  d.insert("back", back)
  d.insert("required", required)
  if slots != none {
    d.insert("slots", slots)
  }
  d
}

#let card-spec(kind, data, overrides: (:), back: none, ..style) = {
  (
    kind: "card-spec",
    type: kind,
    data: data,
    overrides: overrides,
    back: back,
    style: style.named(),
  )
}

#let normalize-spec(spec) = {
  if type(spec) != dictionary {
    panic("cardty: expected a card specification dictionary, got " + repr(spec))
  }
  if spec.at("kind", default: "") == "card-spec" {
    return spec
  }
  if "type" in spec {
    return (
      kind: "card-spec",
      type: spec.type,
      data: spec.at("data", default: (:)),
      overrides: spec.at("overrides", default: (:)),
      back: spec.at("back", default: none),
      style: spec.at("style", default: (:)),
    )
  }
  panic("cardty: expected a card spec (use cardty.card-spec(...)); got keys " + spec.keys().join(", "))
}

// Layout resolution ----------------------------------------------------------

#let resolve-layout(source, theme, seen: ()) = {
  if source == none {
    source = "classic"
  }
  let raw = none
  if type(source) == str {
    assert(source not in seen, message: "cardty: layout inheritance cycle at `" + source + "`")
    if "layouts" in theme and source in theme.layouts {
      raw = theme.layouts.at(source)
      if type(raw) == str {
        return resolve-layout(raw, theme, seen: seen + (source,))
      }
    } else if source in builtin-layouts.layouts {
      raw = builtin-layouts.layouts.at(source)
    } else {
      panic("cardty: unknown layout `" + source + "`. Available layouts: " + builtin-layouts.layouts.keys().join(", ") + " (or define one in theme.layouts)")
    }
    return resolve-layout(raw, theme, seen: seen + (source,))
  }
  if type(source) == dictionary {
    if source.at("kind", default: "") == "layout" or "slots" in source {
      if "base" in source and source.base != none {
        let base = resolve-layout(source.base, theme, seen: seen)
        let rest = omit(source, "base")
        let merged = deep-merge(base, rest)
        merged.insert("kind", "layout")
        return merged
      }
      let out = source
      out.insert("kind", "layout")
      if not "slots" in out {
        out.insert("slots", (:))
      }
      return out
    }
    if "component" in source {
      return resolve-layout((slots: (main: source)), theme, seen: seen)
    }
  }
  panic("cardty: unsupported layout descriptor " + repr(source))
}

// Resolve one card to plain geometry, theme and field data -------------------

#let reserved-style-keys = ("size", "orientation", "bleed", "safe", "radius", "background", "texture", "border", "layout")

#let resolve-card(spec, style: (:)) = {
  let sp = normalize-spec(spec)
  let tp = sp.type
  assert(type(tp) == dictionary, message: "cardty: card spec `type` must be a card-type dictionary")
  let data = sp.data
  assert(type(data) == dictionary, message: "cardty: card data must be a dictionary")
  let overrides = sp.overrides
  assert(type(overrides) == dictionary, message: "cardty: card overrides must be a dictionary")

  let fields = deep-merge(tp.at("defaults", default: (:)), data)
  let gen = tp.at("generate", default: none)
  if gen != none {
    assert(type(gen) == function, message: "cardty: card-type.generate must be a function")
    let extra = gen(fields)
    if extra != none {
      assert(type(extra) == dictionary, message: "cardty: card-type.generate must return a dictionary or none")
      fields = deep-merge(fields, extra)
    }
  }
  let required = tp.at("required", default: ())
  if type(required) == str {
    required = (required,)
  }
  for key in required {
    assert(key in fields and fields.at(key) != none, message: "cardty: missing required field `" + key + "` for card type `" + str(tp.at("name", default: "unnamed")) + "`")
  }

  // Theme with per-card overrides layered in precedence order.
  let current-theme = if tp.at("theme", default: none) == none { resolve-theme(none) } else { resolve-theme(tp.theme) }
  for src in (fields, overrides, style) {
    if type(src) == dictionary and "theme" in src and src.theme != none {
      current-theme = deep-merge(current-theme, resolve-theme(src.theme))
    }
  }

  let sm = copy-dict(current-theme.at("card", default: (:)))
  if tp.at("layout", default: none) != none {
    sm.insert("layout", tp.layout)
  }
  for key in reserved-style-keys {
    if key in fields {
      sm.insert(key, fields.at(key))
    }
  }
  for (k, v) in overrides {
    if k != "theme" {
      sm.insert(k, v)
    }
  }
  for (k, v) in style {
    if k != "theme" {
      sm.insert(k, v)
    }
  }

  let layout-res = resolve-layout(sm.at("layout", default: "classic"), current-theme)
  let sz = resolve-size(sm.at("size", default: "poker"), orientation: sm.at("orientation", default: "portrait"))
  let bleed = to-mm(sm.at("bleed", default: 3mm))
  let safe = to-mm(sm.at("safe", default: 4mm))
  let radius = to-mm(sm.at("radius", default: 0mm))
  assert(bleed >= 0, message: "cardty: bleed must be >= 0mm, got " + str(bleed) + "mm")
  assert(safe >= 0, message: "cardty: safe area must be >= 0mm, got " + str(safe) + "mm")
  assert(safe * 2 < sz.width - 0.01 and safe * 2 < sz.height - 0.01, message: "cardty: safe area (" + str(safe) + "mm) does not fit inside card " + str(sz.width) + "x" + str(sz.height) + "mm")

  let bg = resolve-background(sm.at("background", default: none), current-theme)
  let tx-raw = sm.at("texture", default: none)
  let tx = if tx-raw == none { none } else { resolve-texture(tx-raw, current-theme) }

  let id-val = fields.at("id", default: fields.at("name", default: fields.at("title", default: "card")))
  let id = if type(id-val) == str { id-val } else { repr(id-val) }

  (
    kind: "card-resolved",
    spec: sp,
    type: tp,
    fields: fields,
    theme: current-theme,
    style: sm,
    layout: layout-res,
    width: sz.width,
    height: sz.height,
    bleed: bleed,
    safe: safe,
    radius: radius,
    background: bg,
    texture: tx,
    border: sm.at("border", default: none),
    id: id,
    type-name: tp.at("name", default: ""),
    back: if "back" in sp and sp.back != none { sp.back } else { tp.at("back", default: none) },
  )
}

// Validation -----------------------------------------------------------------

#let validate-theme(t) = {
  let errors = ()
  let warnings = ()
  if type(t) != dictionary {
    return (ok: false, errors: ("theme must be a dictionary or preset name",), warnings: ())
  }
  let resolved = resolve-theme(t)
  errors = errors + check-tokens(resolved)
  let card = resolved.at("card", default: (:))
  let size-name = card.at("size", default: "poker")
  let errors-size = ()
  if type(size-name) == str and size-name not in sizes {
    errors.push("unknown card size `" + size-name + "`")
  } else if type(size-name) == length {
    // handled below
  }
  let sz = none
  if errors.len() == 0 {
    sz = resolve-size(size-name, orientation: card.at("orientation", default: "portrait"))
    let bleed = to-mm(card.at("bleed", default: 3mm))
    let safe = to-mm(card.at("safe", default: 4mm))
    if bleed < 0 { errors.push("bleed must be >= 0mm") }
    if safe < 0 { errors.push("safe must be >= 0mm") }
    if safe * 2 >= sz.width or safe * 2 >= sz.height { errors.push("safe area does not fit inside card") }
    if bleed > 0 and bleed > calc.min(sz.width, sz.height) / 2 { warnings.push("bleed is larger than half the card's short edge") }
    let lay = card.at("layout", default: "classic")
    if type(lay) == str and lay not in builtin-layouts.layouts and (not "layouts" in resolved or lay not in resolved.layouts) {
      errors.push("unknown default layout `" + lay + "`")
    }
  }
  (ok: errors.len() == 0, errors: errors, warnings: warnings)
}

#let validate-card(spec) = {
  let errors = ()
  let warnings = ()
  let sp = none
  if type(spec) == dictionary and spec.at("kind", default: "") == "card-spec" {
    sp = spec
  } else if type(spec) == dictionary and "type" in spec {
    sp = (kind: "card-spec", type: spec.type, data: spec.at("data", default: (:)), overrides: spec.at("overrides", default: (:)), style: spec.at("style", default: (:)), back: spec.at("back", default: none))
  } else {
    return (ok: false, errors: ("expected a card spec",), warnings: ())
  }
  let tp = sp.type
  if type(tp) != dictionary {
    return (ok: false, errors: ("card spec type must be a card-type dictionary",), warnings: ())
  }
  let fields = deep-merge(tp.at("defaults", default: (:)), sp.data)
  let gen = tp.at("generate", default: none)
  if gen != none and type(gen) == function {
    let extra = gen(fields)
    if extra != none and type(extra) == dictionary {
      fields = deep-merge(fields, extra)
    }
  }
  let required = tp.at("required", default: ())
  if type(required) == str { required = (required,) }
  for key in required {
    if key not in fields or fields.at(key) == none {
      errors.push("missing required field `" + key + "`")
    }
  }
  let th = tp.theme
  if th != none {
    let v = validate-theme(th)
    errors = errors + v.errors
  }
  let style-map = copy-dict((if tp.theme == none { theme() } else { resolve-theme(tp.theme) }).card)
  if tp.at("layout", default: none) != none { style-map.insert("layout", tp.layout) }
  for key in reserved-style-keys {
    if key in fields { style-map.insert(key, fields.at(key)) }
  }
  for (k, v) in sp.overrides {
    if k != "theme" { style-map.insert(k, v) }
  }
  for (k, v) in sp.style {
    if k != "theme" { style-map.insert(k, v) }
  }
  let size-name = style-map.at("size", default: "poker")
  if type(size-name) == str and size-name not in sizes {
    errors.push("unknown card size `" + size-name + "`")
  } else {
    let sz = resolve-size(size-name, orientation: style-map.at("orientation", default: "portrait"))
    let bleed = to-mm(style-map.at("bleed", default: 3mm))
    let safe = to-mm(style-map.at("safe", default: 4mm))
    if bleed < 0 { errors.push("bleed must be >= 0mm") }
    if safe < 0 { errors.push("safe must be >= 0mm") }
    if safe * 2 >= sz.width or safe * 2 >= sz.height { errors.push("safe area does not fit inside card") }
  }
  let layout-name = style-map.at("layout", default: "classic")
  if type(layout-name) == str {
    let th = if tp.theme == none { theme() } else { resolve-theme(tp.theme) }
    if layout-name not in builtin-layouts.layouts and (not "layouts" in th or layout-name not in th.layouts) {
      errors.push("unknown layout `" + layout-name + "`")
    }
  }
  if "id" not in fields {
    warnings.push("card has no `id` field; generated ids/labels will fall back to the title or name")
  }
  (ok: errors.len() == 0, errors: errors, warnings: warnings)
}
