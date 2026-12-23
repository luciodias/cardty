// Built-in layout descriptors. Rects are normalized fractions of trim size:
// x from left, y from top, w/h relative to card width/height.
// Content rects keep clear of the default safe area and ornamental borders.

#let slot(component, rect, field: none, style: none, ..opts) = {
  let d = (component: component, rect: rect)
  if field != none {
    d.insert("field", field)
  }
  if style != none {
    d.insert("style", style)
  }
  for (k, v) in opts.named() {
    d.insert(k, v)
  }
  d
}

#let classic = (
  kind: "layout",
  name: "classic",
  slots: (
    cost: slot("badge", (0.085, 0.060, 0.140, 0.100), field: "cost", style: "badge", shape: "circle"),
    title: slot("title", (0.240, 0.065, 0.600, 0.085), field: "name", style: "title"),
    art: slot("image", (0.085, 0.160, 0.830, 0.325), field: "art", radius: 1.5mm, frame: true),
    "type-line": slot("type-line", (0.110, 0.505, 0.780, 0.032), style: "small"),
    divider: slot("divider", (0.220, 0.543, 0.560, 0.016), paint: "@border-color"),
    body: slot("markdown", (0.100, 0.565, 0.800, 0.235), field: "text", style: "body", fit: "shrink", align: "left"),
    flavor: slot("markdown", (0.100, 0.810, 0.800, 0.060), field: "flavor", style: "flavor", fit: "shrink", align: "center"),
    footer: slot("footer", (0.100, 0.880, 0.800, 0.040), style: "footer"),
    "rarity-strip": slot("rarity-strip", (0.150, 0.928, 0.700, 0.010), field: "rarity"),
  ),
)

#let full-art = (
  kind: "layout",
  name: "full-art",
  "art-bleed": true,
  slots: (
    art: slot("image", (0.0, 0.0, 1.0, 1.0), field: "art", fit: "cover", frame: false, radius: 0mm),
    panel: slot("panel", (0.095, 0.700, 0.810, 0.205), fill: rgb("#00000099"), radius: 1.5mm),
    cost: slot("badge", (0.100, 0.070, 0.130, 0.090), field: "cost", style: "badge", shape: "circle"),
    title: slot("title", (0.240, 0.712, 0.620, 0.075), field: "name", style: (base: "title", fill: "#ffffff")),
    "type-line": slot("type-line", (0.120, 0.792, 0.760, 0.028), style: (base: "small", fill: "#e8f2ff")),
    body: slot("markdown", (0.115, 0.825, 0.770, 0.070), field: "text", style: (base: "body", fill: "#f7f7f7"), fit: "shrink", align: "left"),
    footer: slot("footer", (0.100, 0.912, 0.800, 0.032), style: (base: "footer", fill: "#e6e6e6")),
  ),
)

#let split = (
  kind: "layout",
  name: "split",
  slots: (
    cost: slot("badge", (0.085, 0.060, 0.140, 0.100), field: "cost", style: "badge", shape: "circle"),
    title: slot("title", (0.240, 0.065, 0.600, 0.085), field: "name", style: "title"),
    art: slot("image", (0.085, 0.160, 0.830, 0.330), field: "art", radius: 1.8mm, frame: true),
    "type-line": slot("type-line", (0.110, 0.510, 0.780, 0.032), style: "small"),
    body: slot("markdown", (0.100, 0.550, 0.800, 0.260), field: "text", style: "body", fit: "shrink"),
    flavor: slot("markdown", (0.100, 0.820, 0.800, 0.055), field: "flavor", style: "flavor", fit: "shrink", align: "center"),
    footer: slot("footer", (0.100, 0.888, 0.800, 0.038), style: "footer"),
    "rarity-strip": slot("rarity-strip", (0.180, 0.930, 0.640, 0.010), field: "rarity"),
  ),
)

#let minimal = (
  kind: "layout",
  name: "minimal",
  slots: (
    title: slot("title", (0.100, 0.075, 0.660, 0.115), field: "name", style: "title", align: "left"),
    cost: slot("badge", (0.780, 0.075, 0.120, 0.090), field: "cost", style: "badge", shape: "circle"),
    "type-line": slot("type-line", (0.100, 0.200, 0.800, 0.035), style: "small", align: "left"),
    art: slot("image", (0.100, 0.250, 0.800, 0.315), field: "art", radius: 1.2mm, frame: true),
    body: slot("markdown", (0.100, 0.585, 0.800, 0.270), field: "text", style: "body", fit: "shrink", align: "left"),
    flavor: slot("markdown", (0.100, 0.830, 0.800, 0.050), field: "flavor", style: "flavor", fit: "shrink", align: "left"),
    footer: slot("footer", (0.100, 0.888, 0.800, 0.040), style: "footer"),
    "rarity-strip": slot("rarity-strip", (0.180, 0.932, 0.640, 0.009), field: "rarity"),
  ),
)

#let tarot = (
  kind: "layout",
  name: "tarot",
  slots: (
    cost: slot("badge", (0.100, 0.070, 0.130, 0.076), field: "cost", style: "badge", shape: "circle"),
    title: slot("title", (0.240, 0.075, 0.600, 0.065), field: "name", style: "title"),
    art: slot("image", (0.095, 0.155, 0.810, 0.430), field: "art", radius: 2mm, frame: true),
    "type-line": slot("type-line", (0.120, 0.610, 0.760, 0.028), style: "small"),
    divider: slot("divider", (0.240, 0.648, 0.520, 0.014), paint: "@border-color"),
    body: slot("markdown", (0.105, 0.670, 0.790, 0.190), field: "text", style: "body", fit: "shrink"),
    flavor: slot("markdown", (0.110, 0.845, 0.780, 0.045), field: "flavor", style: "flavor", fit: "shrink", align: "center"),
    footer: slot("footer", (0.105, 0.905, 0.790, 0.035), style: "footer"),
    "rarity-strip": slot("rarity-strip", (0.200, 0.946, 0.600, 0.008), field: "rarity"),
  ),
)

#let token = (
  kind: "layout",
  name: "token",
  slots: (
    cost: slot("badge", (0.100, 0.100, 0.150, 0.150), field: "cost", style: "badge", shape: "circle"),
    title: slot("title", (0.270, 0.100, 0.630, 0.150), field: "name", style: "title"),
    art: slot("image", (0.200, 0.270, 0.600, 0.390), field: "art", fit: "contain", radius: 0mm, frame: false),
    body: slot("markdown", (0.120, 0.660, 0.760, 0.200), field: "text", style: "body", fit: "shrink", align: "center"),
    "rarity-strip": slot("rarity-strip", (0.200, 0.895, 0.600, 0.014), field: "rarity"),
  ),
)

#let landscape = (
  kind: "layout",
  name: "landscape",
  slots: (
    art: slot("image", (0.080, 0.140, 0.340, 0.720), field: "art", radius: 1.6mm, frame: true),
    cost: slot("badge", (0.080, 0.100, 0.130, 0.200), field: "cost", style: "badge", shape: "circle"),
    title: slot("title", (0.460, 0.120, 0.460, 0.130), field: "name", style: "title", align: "left"),
    "type-line": slot("type-line", (0.460, 0.270, 0.460, 0.050), style: "small", align: "left"),
    body: slot("markdown", (0.460, 0.350, 0.460, 0.330), field: "text", style: "body", fit: "shrink", align: "left"),
    flavor: slot("markdown", (0.460, 0.700, 0.460, 0.080), field: "flavor", style: "flavor", fit: "shrink", align: "left"),
    footer: slot("footer", (0.460, 0.820, 0.460, 0.060), style: "footer"),
    "rarity-strip": slot("rarity-strip", (0.460, 0.910, 0.460, 0.015), field: "rarity"),
  ),
)

#let layouts = (
  classic: classic,
  full-art: full-art,
  split: split,
  minimal: minimal,
  tarot: tarot,
  token: token,
  landscape: landscape,
)
