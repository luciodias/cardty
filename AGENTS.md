# AGENTS.md

## What this is

- Typst 0.15 package (`cardty` 0.1.0), entrypoint `lib.typ`. Dependencies are `@preview/cetz:0.5.3` and `@preview/cmarker:0.1.10`; there is no lockfile or vendored code.
- `PLAN.md` (Portuguese) is the authoritative design/API spec and roadmap; `README.md` reflects current public status.
- `docs/`, `examples/`, `gallery/`, `tests/` are empty placeholders. Deck and print modules are not implemented yet.

## Verify

- No test runner, linter, or build system; verification is compiling with the installed Typst CLI (0.15.1):
  `typst compile scratch/test.typ scratch/test.pdf`
- `scratch/`, `*.pdf`, and `*.png` are gitignored. Scratch files there can `#import "../lib.typ": *`. Files under `/tmp` importing the repo by absolute path need `--root /`.
- Docs/examples use `#import "@preview/cardty:0.1.0": *`; use local imports for development tests.

## Architecture

- Public API is re-exported from `lib.typ`; add new public functions there. Internal imports are relative, and `src/builtin/*.typ` are imported namespaced then aliased as `themes`, `layouts`, `icons`, `textures`.
- `src/core`: defaults/merge, mm geometry and sizes, deterministic PRNG, tokens/colors. `src/style`: paint, texture, typography, borders, icons. `src/render`: Markdown and CeTZ card rendering. `src/builtin`: presets.
- Internal geometry is unitless millimetres or ratios; convert Typst lengths with `to-mm` before mixing into geometry. CeTZ canvases use `length: 1mm`. Built-in layout rects are normalized `(x, y, w, h)` fractions of trim size, with y downward.
- Any randomness must go through `make-rng`/`pick-weight` in `src/core/random.typ` (deterministic LCG, no global state).
- Code style from `PLAN.md`: kebab-case, 2-space indentation; do not bundle fonts or commit compilation artifacts.

## Typst gotchas verified here

- Parameters with defaults become named-only when followed by a `..rest`/`..style` sink; extra positional args land in `rest.pos()`. Keep `data` positional (no default) in `card`/`card-spec`; constructors read options with `named()`.
- A parameter named `type` shadows built-in `type()`, and `align` shadows built-in `align`; alias built-ins at module top (as `src/render/card.typ` does with `align-fn`) or use `type-of`-style helpers.
- Typst `path` has no string/extension methods; inspect with `repr(path)` if needed. Accept `content` (e.g. `image(...)`) or `path` for user images; do not resolve arbitrary path strings inside the package.
- `scale()` x/y require ratios (`fx * 100%`), not raw floats.
- `page(width: ..., height: ..., bleed: ..., margin: 0pt)[...]` works inside functions for per-card pages; `page(width: auto, ...)` includes bleed.
