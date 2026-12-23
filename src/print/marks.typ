#let print-marks(cards, paper: "a4", margin: 10mm, bleed: 3mm,
                safe: 4mm, crop: true, bleed_mark: true,
                safe_mark: true, registration: true,
                color_bar: false, fold: false, labels: true) = {
  let (pw, ph) = if orientation == "landscape" {
    (paper-size.at(1), paper-size.at(0))
  } else { paper-size }

  let output = ()
  for (i, card) in cards {
    let cx = margin + card.at("x", default: 0mm)
    let cy = margin + card.at("y", default: 0mm)
    let cw = card.at("width", default: pw - 2*margin)
    let ch = card.at("height", default: ph - 2*margin)

    /* --- crop marks ------------------------------------------------ */
    if marks.crop {
      let crop_len = 5mm
      let offset = 3.175mm
      let thickness = 0.1pt
      /* canto superior-esquerdo */
      output = output + (type: "crop",
        p1: (margin - offset, margin - offset),
        p2: (margin - offset - crop_len, margin - offset),
        p3: (margin - offset, margin - offset - crop_len),
        thickness: thickness)
      /* canto superior-direito */
      output = output + (type: "crop",
        p1: (pw + offset, margin - offset),
        p2: (pw + offset + crop_len, margin - offset),
        p3: (pw + offset, margin - offset - crop_len),
        thickness: thickness)
      /* canto inferior-esquerdo */
      output = output + (type: "crop",
        p1: (margin - offset, ph + offset),
        p2: (margin - offset - crop_len, ph + offset),
        p3: (margin - offset, ph + offset + crop_len),
        thickness: thickness)
      /* canto inferior-direito */
      output = output + (type: "crop",
        p1: (pw + offset, ph + offset),
        p2: (pw + offset + crop_len, ph + offset),
        p3: (pw + offset, ph + offset + crop_len),
        thickness: thickness)
    }

    /* --- bleed mark ------------------------------------------------ */
    if marks.bleed {
      let b = bleed
      output = output + (type: "bleed",
        rect: (margin - b, margin - b, pw + b, ph + b),
        thickness: 0.5pt)
    }

    /* --- safe mark ------------------------------------------------ */
    if marks.safe {
      let s = safe
      output = output + (type: "safe",
        rect: (margin + s, margin + s, pw - s, ph - s),
        dash: "dashed", dash_pe: 1mm, dash_len: 0.5mm)
    }

    /* --- registration marks --------------------------------------- */
    if marks.registration {
      let r = 5mm, thick = 0.25pt
      /* canto topo‑esquerdo */
      output = output + (type: "registration",
        corner: "top-left",
        p: (margin, ph + r), size: r, thickness: thick)
      /* canto topo‑direito */
      output = output + (type: "registration",
        corner: "top-right",
        p: (pw - r, ph + r), size: r, thickness: thick)
      /* canto inferior‑esquerdo */
      output = output + (type: "registration",
        corner: "bottom-left",
        p: (margin, -r), size: r, thickness: thick)
      /* canto inferior‑direito */
      output = output + (type: "registration",
        corner: "bottom-right",
        p: (pw - r, -r), size: r, thickness: thick)
    }

    /* --- color bar ------------------------------------------------ */
    if marks.color_bar {
      let bar_w = 8mm, bar_h = 0.5mm
      output = output + (type: "color_bar",
        rect: (pw - bar_w - margin, margin, pw - margin, margin + bar_h),
        color: (c: 0, m: 100, y: 100, k: 0))
    }

    /* --- fold line ------------------------------------------------ */
    if marks.fold {
      let fold_x = pw / 2
      output = output + (type: "fold",
        line: (fold_x, margin, fold_x, ph - margin),
        thickness: 0.3pt, dash: "dotted")
    }

    /* --- labels ------------------------------------------------- */
    if marks.labels {
      let txt = "Deck: " + meta.at("title", default: "unknown") +
                " | Semente: " + meta.at("seed", default: "—") +
                " | Página: " + str(i+1) + "/" + len(cards)
      output = output + (type: "label",
        text: txt, x: margin, y: ph - margin - 4mm,
        size: 5mm, align: "left")
    }
  }
  output
}