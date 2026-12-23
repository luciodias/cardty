#let path-string(p) = {
  let r = repr(p)
  let parts = r.split("\"")
  if parts.len() >= 2 { parts.at(1) } else { r }
}
#let path-extension(p) = {
  let s = path-string(p)
  let base = s.split("/").at(-1)
  let pieces = base.split(".")
  if pieces.len() < 2 { return none }
  lower(pieces.at(-1))
}
#let format-from-path(source) = {
  let fmt = path-extension(source)
  if fmt == none { return none }
  fmt
}
#let coerce-value(raw) = {
  let s = raw.trim()
  if s == "" { return none }
  if s == "true" { return true }
  if s == "false" { return false }
  if s == "null" or s == "none" { return none }
  if s.match(regex("^-?(0|[1-9][0-9]*)$")) != none { return int(s) }
  if s.match(regex("^-?([0-9]+\\.[0-9]*|[0-9]*\\.[0-9]+)$")) != none { return float(s) }
  s
}
#let deck-from(source, format: none) = {
  let fmt = if format != none { lower(format) } else { format-from-path(source) }
  if fmt == none { panic("cardty: cannot detect format; pass `format:` explicitly) }
  let raw = if fmt == "json" { json(source) }
    else if fmt == "csv" { csv(source, row-type: dictionary) }
    else { panic("cardty: unsupported format `" + fmt + "`)
  }
  let out-meta = (:)
  let cards = ()
  if fmt == "json" {
    if type(raw) == dictionary {
      if "cards" in raw and type(raw.cards) == array { cards = raw.cards }
      else { cards = (raw,) }
    } else { panic("cardty: expected a dictionary for json format") }
  } else if fmt == "csv" {
    if type(raw) == array { cards = raw }
    else { panic("cardty: expected an array for csv format") }
  }
  (kind: "deck-data", format: fmt, meta: out-meta, cards: cards)
}