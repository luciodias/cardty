# cardty

Compose print-ready cards and decks procedurally with Typst, CeTZ and cmarker.

`cardty` turns card types, themes and plain data into vector game cards with
bleed, safe areas, backgrounds, procedural textures, borders, icons, Markdown
text and layout slots. It is designed for deterministic procedural decks and
print imposition.

> Status: early `0.1.0` development. Card rendering, themes, layouts, textures,
> borders, icons and Markdown are implemented; deck generation and print
> imposition modules are in progress.

## Installation

Typst 0.15.0 or newer is required.

```typst
#import "@preview/cardty:0.1.0": *
```

Until the package is submitted to Typst Universe, clone the repository and
import `lib.typ` locally, or add it to your local package path.

## Quick start

```typst
#import "@preview/cardty:0.1.0": *

#set page(width: auto, height: auto, margin: 0pt)

#let spell = card-type(
  name: "Spell",
  theme: themes.fantasy,
  layout: "classic",
  defaults: (cost: 1, rarity: "common"),
  required: ("name", "text"),
)

#card(
  spell,
  (
    id: "fireball-001",
    name: "Fireball",
    kind: "Instant",
    cost: 3,
    rarity: "rare",
    text: "**Deal 2d6 fire damage.** _The air crackles._",
    flavor: "Every spell begins with a spark.",
  ),
)
```

## Included

- Card type, theme, layout, component, border, texture and icon constructors.
- Built-in card sizes (poker, bridge, euro, tarot, mini, square, jumbo,
  business, token) and paper sizes.
- Built-in themes: `default`, `fantasy`, `sci-fi`, `minimal`, `tarot`, `noir`
  and `pastel`.
- Built-in layouts: `classic`, `full-art`, `split`, `minimal`, `tarot`,
  `token` and `landscape`.
- Procedural textures, solid/gradient/image backgrounds, rounded, double,
  dashed, ornate, chamfered, hex and circle borders.
- Markdown card text via cmarker with `raw-typst` disabled by default.
- Deterministic PRNG and geometry utilities.
- `validate-theme` and `validate-card` diagnostics.

## Development

See [PLAN.md](PLAN.md) for the full design and roadmap.

## License

MIT
