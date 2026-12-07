#import "@preview/cetz:0.5.3"

// Shared styling constants
#let axis-style = (stroke: 1.3pt + black, mark: (end: "stealth", fill: black, scale: 1.1))
#let dim-style = (stroke: 0.9pt + black, mark: (symbol: "stealth", fill: black, scale: 1.0))
#let thin-line = (stroke: 0.75pt + black)
#let wheel-rx = 0.18
#let wheel-ry = 0.72
#let dot-r = 0.065
#let ax-len = 1.05

// Case 1: s_sx > s_dx (Turning right, CIR on the right)
#let differential-drive-right(b: 4.5, d: 4.5, angle: 19deg, length: 1cm) = {
  cetz.canvas(length: length, {
    import cetz.draw: *

    let x-cir = d + b / 2
    let x-l = -b / 2
    let x-r = b / 2

    let r-l = d + b
    let r-c = d + b / 2
    let r-r = d

    let base-angle = 180deg
    let delta-angle = -angle
    let end-angle = base-angle + delta-angle
    let mid-angle = base-angle + delta-angle / 2

    let polar(r, ang) = (x-cir + r * calc.cos(ang), r * calc.sin(ang))

    let p-cir = (x-cir, 0)
    let p-l0 = (x-l, 0)
    let p-c0 = (0, 0)
    let p-r0 = (x-r, 0)

    let p-lt = polar(r-l, end-angle)
    let p-ct = polar(r-c, end-angle)

    // Wheels
    circle(p-l0, radius: (wheel-rx, wheel-ry), fill: gray.lighten(15%), stroke: 0.9pt + black)
    circle(p-r0, radius: (wheel-rx, wheel-ry), fill: gray.lighten(15%), stroke: 0.9pt + black)

    // Axle lines (t-1 and t)
    line(p-l0, p-cir, ..thin-line)
    line(p-lt, p-cir, ..thin-line)

    // Trajectories
    arc(p-l0, start: base-angle, delta: delta-angle, radius: r-l, ..thin-line)
    arc(p-c0, start: base-angle, delta: delta-angle, radius: r-c, ..thin-line)
    arc(p-r0, start: base-angle, delta: delta-angle, radius: r-r, ..thin-line)

    // Arc labels
    content(polar(r-l, mid-angle), [$s_(s x)$], anchor: "east", padding: 3pt)
    content(polar(r-r, mid-angle), [$s_(d x)$], anchor: "east", padding: 3pt)

    // Angle theta
    let r-theta = 1.25
    arc(polar(r-theta, base-angle), start: base-angle, delta: delta-angle, radius: r-theta, ..thin-line)
    content(polar(r-theta + 0.25, mid-angle), [$#sym.theta$])

    // Dimensions b and d
    let y-dim = -wheel-ry
    line(p-l0, (x-l, y-dim), ..thin-line)
    line(p-r0, (x-r, y-dim), ..thin-line)
    line(p-cir, (x-cir, y-dim), ..thin-line)

    line((x-l, y-dim), (x-r, y-dim), ..dim-style)
    content(((x-l + x-r) / 2, y-dim), [$b$], anchor: "south", padding: 3pt)

    line((x-r, y-dim), (x-cir, y-dim), ..dim-style)
    content(((x-r + x-cir) / 2, y-dim), [$d$], anchor: "south", padding: 3pt)

    // Frame R_{t-1}
    line(p-c0, (0, ax-len), ..axis-style)
    line(p-c0, (-ax-len, 0), ..axis-style)
    content((0, ax-len), [$x_(R_(t-1))$], anchor: "east", padding: 3pt)
    content((-ax-len, 0), [$y_(R_(t-1))$], anchor: "north", padding: 3pt)

    // Frame R_t
    let rot-t = -angle
    let rx-end = (p-ct.at(0) - ax-len * calc.sin(rot-t), p-ct.at(1) + ax-len * calc.cos(rot-t))
    let ry-end = (p-ct.at(0) - ax-len * calc.cos(rot-t), p-ct.at(1) - ax-len * calc.sin(rot-t))
    line(p-ct, rx-end, ..axis-style)
    line(p-ct, ry-end, ..axis-style)
    content(rx-end, [$x_(R_t)$], anchor: "west", padding: 3pt)
    content(ry-end, [$y_(R_t)$], anchor: "north", padding: 3pt)

    // Frame CIR_{t-1}
    line(p-cir, (x-cir, ax-len), ..axis-style)
    line(p-cir, (x-cir - ax-len, 0), ..axis-style)
    content((x-cir, ax-len), [$x_("CIR"_(t-1))$], anchor: "east", padding: 3pt)
    content((x-cir - ax-len, 0), [$y_("CIR"_(t-1))$], anchor: "north", padding: 3pt)

    // Frame CIR_t
    let cx-end = (x-cir - ax-len * calc.sin(rot-t), ax-len * calc.cos(rot-t))
    let cy-end = (x-cir - ax-len * calc.cos(rot-t), -ax-len * calc.sin(rot-t))
    line(p-cir, cx-end, ..axis-style)
    line(p-cir, cy-end, ..axis-style)
    content(cx-end, [$x_("CIR"_t)$], anchor: "west", padding: 3pt)
    content(cy-end, [$y_("CIR"_t)$], anchor: "south", padding: 3pt)

    // Origin Dots
    for pt in (p-l0, p-c0, p-r0, p-ct, p-cir) {
      circle(pt, radius: dot-r, fill: black)
    }
  })
}

// Case 2: s_sx < s_dx (Turning left, CIR on the left)
#let differential-drive-left(b: 4.5, d: 4.5, angle: 19deg, length: 1cm) = {
  cetz.canvas(length: length, {
    import cetz.draw: *

    let x-cir = -(d + b / 2)
    let x-l = -b / 2
    let x-r = b / 2

    let r-l = d
    let r-c = d + b / 2
    let r-r = d + b

    let base-angle = 0deg
    let delta-angle = angle
    let end-angle = base-angle + delta-angle
    let mid-angle = base-angle + delta-angle / 2

    let polar(r, ang) = (x-cir + r * calc.cos(ang), r * calc.sin(ang))

    let p-cir = (x-cir, 0)
    let p-l0 = (x-l, 0)
    let p-c0 = (0, 0)
    let p-r0 = (x-r, 0)

    let p-ct = polar(r-c, end-angle)
    let p-rt = polar(r-r, end-angle)

    // Wheels
    circle(p-l0, radius: (wheel-rx, wheel-ry), fill: gray.lighten(15%), stroke: 0.9pt + black)
    circle(p-r0, radius: (wheel-rx, wheel-ry), fill: gray.lighten(15%), stroke: 0.9pt + black)

    // Axle lines (t-1 and t)
    line(p-r0, p-cir, ..thin-line)
    line(p-rt, p-cir, ..thin-line)

    // Trajectories
    arc(p-l0, start: base-angle, delta: delta-angle, radius: r-l, ..thin-line)
    arc(p-c0, start: base-angle, delta: delta-angle, radius: r-c, ..thin-line)
    arc(p-r0, start: base-angle, delta: delta-angle, radius: r-r, ..thin-line)

    // Arc labels
    content(polar(r-l, mid-angle), [$s_(s x)$], anchor: "east", padding: 3pt)
    content(polar(r-r, mid-angle), [$s_(d x)$], anchor: "east", padding: 3pt)

    // Angle theta
    let r-theta = 1.25
    arc(polar(r-theta, base-angle), start: base-angle, delta: delta-angle, radius: r-theta, ..thin-line)
    content(polar(r-theta + 0.25, mid-angle), [$#sym.theta$])

    // Dimensions b and |d| (measured from right wheel x-r to CIR)
    let y-dim-b = -wheel-ry
    let y-dim-d = -wheel-ry - 0.55
    line(p-l0, (x-l, y-dim-b), ..thin-line)
    line(p-r0, (x-r, y-dim-d), ..thin-line)
    line(p-cir, (x-cir, y-dim-d), ..thin-line)

    line((x-l, y-dim-b), (x-r, y-dim-b), ..dim-style)
    content(((x-l + x-r) / 2, y-dim-b), [$b$], anchor: "south", padding: 3pt)

    line((x-cir, y-dim-d), (x-r, y-dim-d), ..dim-style)
    content(((x-cir + x-r) / 2, y-dim-d), [$abs(d)$], anchor: "south", padding: 3pt)

    // Frame R_{t-1}
    line(p-c0, (0, ax-len), ..axis-style)
    line(p-c0, (-ax-len, 0), ..axis-style)
    content((0, ax-len), [$x_(R_(t-1))$], anchor: "east", padding: 3pt)
    content((-ax-len, 0), [$y_(R_(t-1))$], anchor: "north", padding: 3pt)

    // Frame R_t
    let rot-t = angle
    let rx-end = (p-ct.at(0) - ax-len * calc.sin(rot-t), p-ct.at(1) + ax-len * calc.cos(rot-t))
    let ry-end = (p-ct.at(0) - ax-len * calc.cos(rot-t), p-ct.at(1) - ax-len * calc.sin(rot-t))
    line(p-ct, rx-end, ..axis-style)
    line(p-ct, ry-end, ..axis-style)
    content(rx-end, [$x_(R_t)$], anchor: "west", padding: 3pt)
    content(ry-end, [$y_(R_t)$], anchor: "north", padding: 3pt)

    // Frame CIR_{t-1}
    line(p-cir, (x-cir, ax-len), ..axis-style)
    line(p-cir, (x-cir - ax-len, 0), ..axis-style)
    content((x-cir, ax-len), [$x_("CIR"_(t-1))$], anchor: "west", padding: 3pt)
    content((x-cir - ax-len, 0), [$y_("CIR"_(t-1))$], anchor: "south", padding: 3pt)

    // Frame CIR_t
    let cx-end = (x-cir - ax-len * calc.sin(rot-t), ax-len * calc.cos(rot-t))
    let cy-end = (x-cir - ax-len * calc.cos(rot-t), -ax-len * calc.sin(rot-t))
    line(p-cir, cx-end, ..axis-style)
    line(p-cir, cy-end, ..axis-style)
    content(cx-end, [$x_("CIR"_t)$], anchor: "east", padding: 3pt)
    content(cy-end, [$y_("CIR"_t)$], anchor: "north", padding: 3pt)

    // Origin Dots
    for pt in (p-l0, p-c0, p-r0, p-ct, p-cir) {
      circle(pt, radius: dot-r, fill: black)
    }
  })
}