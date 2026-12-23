// Small deterministic linear-congruential PRNG. No global state is used.

#let make-rng(seed) = {
  let state = (calc.rem(calc.abs(int(seed)), 2147483648),)
  let next-u = () => {
    let s = calc.rem(1103515245 * state.at(0) + 12345, 2147483648)
    state.at(0) = s
    s
  }
  let rng = (
    state: state,
    next: () => next-u() / 2147483648.0,
    int: n => {
      assert(n > 0, message: "cardty: rng.int expects n > 0")
      calc.floor(next-u() / 2147483648.0 * n)
    },
    range: (lo, hi) => lo + calc.floor(next-u() / 2147483648.0 * (hi - lo + 1)),
    pick: arr => {
      assert(arr.len() > 0, message: "cardty: cannot pick from an empty array")
      let idx = calc.floor(next-u() / 2147483648.0 * arr.len())
      arr.at(calc.min(idx, arr.len() - 1))
    },
    shuffle: arr => {
      let out = arr.map(x => x)
      if out.len() <= 1 {
        return out
      }
      let i = out.len() - 1
      while i > 0 {
        let j = calc.floor(next-u() / 2147483648.0 * (i + 1))
        let tmp = out.at(i)
        let swap = out.at(j)
        out.at(i) = out.at(j)
        out.at(j) = tmp
        i -= 1
      }
      out
    },
    float: () => next-u() / 2147483648.0,
  )
  rng
}

#let pick-weight(rng, items) = {
  // Weighted pick. Items may be values or dictionaries with `value` and `weight`.
  let total = 0.0
  for item in items {
    if type(item) == dictionary and "value" in item {
      total += float(item.at("weight", default: 1))
    } else {
      total += 1.0
    }
  }
  assert(total > 0, message: "cardty: weighted pool has non-positive total weight")
  let pick = rng.float() * total
  let acc = 0.0
  let last = items.at(0)
  for item in items {
    let w = 1.0
    let val = item
    if type(item) == dictionary and "value" in item {
      w = float(item.at("weight", default: 1))
      val = item.value
    }
    acc += w
    last = val
    if pick <= acc {
      return last
    }
  }
  last
}
