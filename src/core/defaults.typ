// Deep-merge dictionaries: nested dictionaries merge, all other values override.

#let copy-dict(d) = {
  let out = (:)
  for (k, v) in d {
    out.insert(k, v)
  }
  out
}

#let deep-merge(base, over) = {
  if type(base) != dictionary or type(over) != dictionary {
    return over
  }
  let out = copy-dict(base)
  for (k, v) in over {
    if k in out and type(out.at(k)) == dictionary and type(v) == dictionary {
      out.insert(k, deep-merge(out.at(k), v))
    } else {
      out.insert(k, v)
    }
  }
  out
}

#let omit(d, ..keys) = {
  let out = (:)
  for (k, v) in d {
    if k not in keys.pos() {
      out.insert(k, v)
    }
  }
  out
}

#let is-auto(v) = v == auto or v == none or v == "auto" or v == "inherit"
