#import "defaults.typ": *

// Public token constructors. These return small descriptors that are resolved
// against the active theme when a card is rendered.

#let token(name) = "@" + str(name)

#let as-ratio(v) = {
  if type(v) == ratio {
    return v
  }
  if type(v) == int or type(v) == float {
    return v * 100%
  }
  panic("cardty: expected ratio or number for opacity/amount, got " + repr(v))
}

#let tint(color, amount: 20%) = (kind: "tint", color: color, amount: amount)
#let shade(color, amount: 20%) = (kind: "shade", color: color, amount: amount)
#let mix(a, b) = (kind: "mix", a: a, b: b)
#let alpha(color, opacity: 100%) = (kind: "alpha", color: color, opacity: opacity)

#let color-alpha(color, opacity) = {
  let r = as-ratio(opacity)
  if r >= 100% {
    return color
  }
  if r <= 0% {
    return color.transparentize(100%)
  }
  color.transparentize(100% - r)
}

#let resolve-color(value, theme, seen: ()) = {
  let t = type(value)
  if t == color {
    return value
  }
  if t == str {
    if value.starts-with("@") {
      let key = value.slice(1)
      assert(key not in seen, message: "cardty: token cycle detected at `" + key + "` (chain: " + seen.join(" -> ") + " -> " + key + ")")
      let raw = none
      if key in theme.tokens {
        raw = theme.tokens.at(key)
      } else if key in theme.palette {
        raw = theme.palette.at(key)
      }
      assert(raw != none, message: "cardty: unknown color token `@" + key + "`")
      return resolve-color(raw, theme, seen: seen + (key,))
    }
    return rgb(value)
  }
  if t == dictionary {
    let kind = value.at("kind", default: "")
    if kind == "token" {
      return resolve-color("@" + value.name, theme, seen: seen)
    }
    if kind == "tint" {
      let c = resolve-color(value.color, theme, seen: seen)
      return c.lighten(as-ratio(value.at("amount", default: 20%)))
    }
    if kind == "shade" {
      let c = resolve-color(value.color, theme, seen: seen)
      return c.darken(as-ratio(value.at("amount", default: 20%)))
    }
    if kind == "mix" {
      let a = resolve-color(value.a, theme, seen: seen)
      let b = resolve-color(value.b, theme, seen: seen)
      return a.mix(b)
    }
    if kind == "alpha" {
      let c = resolve-color(value.color, theme, seen: seen)
      return color-alpha(c, value.at("opacity", default: 100%))
    }
    if "opacity" in value and "color" in value {
      return color-alpha(resolve-color(value.color, theme, seen: seen), value.opacity)
    }
  }
  panic("cardty: cannot resolve a color from " + repr(value))
}

// Walk token references without producing a color; used by validation.
#let check-tokens(theme) = {
  let errors = ()
  let check(key, raw, chain) = {
    if type(raw) == str and raw.starts-with("@") {
      let next = raw.slice(1)
      if next in chain {
        errors.push("token cycle: " + chain.join(" -> ") + " -> " + next)
        return
      }
      if next in theme.tokens {
        check(next, theme.tokens.at(next), chain + (next,))
      } else if next not in theme.palette {
        errors.push("unknown color token `@" + next + "` referenced from `" + key + "`")
      }
    } else if type(raw) == dictionary {
      for field in ("color", "a", "b") {
        if field in raw {
          check(key, raw.at(field), chain)
        }
      }
    }
  }
  for (key, raw) in theme.tokens {
    check(key, raw, (key,))
  }
  for (key, raw) in theme.palette {
    check(key, raw, (key,))
  }
  errors
}
