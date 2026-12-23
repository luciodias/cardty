// Units, card size presets and paper sizes. Geometry helpers return millimetres
// as plain numbers so they can be passed directly to CeTZ coordinates.

#let sizes = (
  poker: (63.5mm, 88.9mm),
  bridge: (57.15mm, 88.9mm),
  euro: (59mm, 91mm),
  tarot: (70mm, 120mm),
  mini: (44mm, 64mm),
  square: (70mm, 70mm),
  jumbo: (88mm, 125mm),
  business: (85mm, 55mm),
  token: (50mm, 50mm),
)

#let papers = (
  a3: (297mm, 420mm),
  a4: (210mm, 297mm),
  a5: (148mm, 210mm),
  letter: (215.9mm, 279.4mm),
  legal: (215.9mm, 355.6mm),
  tabloid: (279.4mm, 431.8mm),
)

#let to-mm(v, base: none) = {
  let t = type(v)
  if t == length {
    return v / 1mm
  }
  if t == ratio {
    if base == none {
      return v / 100%
    }
    return (v / 100%) * base
  }
  if t == int or t == float {
    return float(v)
  }
  panic("cardty: expected a length, ratio or number, got " + repr(v))
}

#let to-fraction(v, base) = {
  let t = type(v)
  if t == ratio {
    return v / 100%
  }
  if t == length {
    return (v / 1mm) / base
  }
  if t == int or t == float {
    return float(v)
  }
  panic("cardty: expected a number or ratio, got " + repr(v))
}

// Slot dimensions: bare numbers are fractions of the base, lengths are absolute.
#let slot-dim(v, base) = {
  let t = type(v)
  if t == length {
    return v / 1mm
  }
  if t == ratio {
    return (v / 100%) * base
  }
  if t == int or t == float {
    return float(v) * base
  }
  panic("cardty: unsupported slot dimension " + repr(v))
}

// Normalise a card size. Returns width and height in millimetres.
#let resolve-size(size, orientation: "portrait") = {
  let w = none
  let h = none
  if type(size) == str {
    let p = sizes.at(size, default: none)
    assert(p != none, message: "cardty: unknown card size `" + size + "`. Expected one of: " + sizes.keys().join(", "))
    (w, h) = p
  } else if type(size) == array {
    assert(size.len() == 2, message: "cardty: card size array must contain [width, height]")
    (w, h) = size
  } else if type(size) == dictionary {
    w = size.at("width", default: size.at("w", default: none))
    h = size.at("height", default: size.at("h", default: none))
    assert(w != none and h != none, message: "cardty: card size dictionary needs `width` and `height`")
  } else {
    panic("cardty: unsupported card size " + repr(size))
  }
  assert(type(w) == length and type(h) == length, message: "cardty: card size width and height must be lengths")
  if orientation == "landscape" {
    (w, h) = (h, w)
  }
  assert(w > 0mm and h > 0mm, message: "cardty: card size must be positive")
  (width: w / 1mm, height: h / 1mm)
}

#let resolve-paper(paper, orientation: "portrait") = {
  let name = none
  let w = none
  let h = none
  if type(paper) == str {
    name = paper
    let p = papers.at(paper, default: none)
    assert(p != none, message: "cardty: unknown paper size `" + paper + "`. Expected one of: " + papers.keys().join(", "))
    (w, h) = p
  } else if type(paper) == array {
    assert(paper.len() == 2, message: "cardty: paper size array must contain [width, height]")
    (w, h) = paper
  } else if type(paper) == dictionary {
    w = paper.at("width", default: paper.at("w", default: none))
    h = paper.at("height", default: paper.at("h", default: none))
    name = paper.at("name", default: "custom")
    assert(w != none and h != none, message: "cardty: paper size dictionary needs `width` and `height`")
  } else {
    panic("cardty: unsupported paper size " + repr(paper))
  }
  assert(type(w) == length and type(h) == length, message: "cardty: paper dimensions must be lengths")
  if orientation == "landscape" {
    (w, h) = (h, w)
  }
  (width: w / 1mm, height: h / 1mm, name: name)
}

// Resolve a slot rectangle. Slots may use normalized `rect: (x:, y:, w:, h:)`
// (fraction of card width/height) or lengths. Returns CeTZ corner points and
// top-left millimetres.
#let resolve-slot-rect(slot, width, height) = {
  let x = 0
  let y = 0
  let w = width
  let h = height
  if "rect" in slot {
    let r = slot.rect
    if type(r) == array {
      assert(r.len() == 4, message: "cardty: slot rect array must be (x, y, w, h)")
      x = r.at(0)
      y = r.at(1)
      w = r.at(2)
      h = r.at(3)
    } else if type(r) == dictionary {
      x = r.at("x", default: 0)
      y = r.at("y", default: 0)
      w = r.at("w", default: r.at("width", default: 1))
      h = r.at("h", default: r.at("height", default: 1))
    } else {
      panic("cardty: slot rect must be an array or dictionary")
    }
    x = slot-dim(x, width)
    y = slot-dim(y, height)
    w = slot-dim(w, width)
    h = slot-dim(h, height)
  } else {
    // Lightweight anchor mode: anchor + inset + height (fraction or length).
    let anchor = slot.at("anchor", default: "north-west")
    let min-dim = calc.min(width, height)
    let inset = if type(slot.at("inset", default: 0mm)) == ratio {
      (slot.inset / 100%) * min-dim
    } else {
      to-mm(slot.at("inset", default: 0mm), base: min-dim)
    }
    let hh = slot.at("height", default: 0.2)
    h = slot-dim(hh, height)
    let ww = slot.at("width", default: none)
    if ww == none {
      w = width - 2 * inset
    } else {
      w = slot-dim(ww, width)
    }
    let parts = anchor.split("-")
    let vert = parts.at(0)
    let horiz = parts.at(-1)
    if anchor == "center" {
      vert = "center"
      horiz = "center"
    }
    if horiz == "west" or horiz == "left" {
      x = inset
    } else if horiz == "east" or horiz == "right" {
      x = width - inset - w
    } else {
      x = (width - w) / 2
    }
    if vert == "north" or vert == "top" {
      y = inset
    } else if vert == "south" or vert == "bottom" {
      y = height - inset - h
    } else if vert == "west" or vert == "east" {
      y = (height - h) / 2
    } else {
      y = (height - h) / 2
    }
  }
  (x: x, y: y, w: w, h: h, x0: x, y0: y, x1: x + w, y1: y + h)
}
