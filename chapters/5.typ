#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.4.2"
#import "@preview/lovelace:0.3.1": *

Some of the contents that will be presented here is valid both for computer vision and, more generally, for 3D graphics.
In particular, we will discuss registration and matching of 3D data, which is a fundamental problem in computer vision and graphics and structure from motion, which is a fundamental problem in computer vision.
== Registration and matching of 3D data
Suppose we have two shapes in 3D, which are the same shape but in different positions and orientations. The problem of registration is to find the transformation that aligns the two shapes. The problem of matching is to find the correspondences between points on the two shapes.
For us humans, it is easy to recognize that the two shapes are the same, but for a computer, it is a challenging problem. There are many algorithms for registration and matching of 3D data, and we will discuss some of them in this chapter.

#note[One important requirement in order to do matching is to have *semantically coherent* shapes, they have to share the same structure.]
We can also match partial shapes, where in different shapes only part of the object is visible. We can recover the full shape based on the shared points on the shapes.

We can represent a shape as a set of points in 3D, called a point cloud. We can also represent a shape as a mesh, which is a collection of vertices, edges, and faces that define the shape. We can also represent a shape as a 3D image, which is a 3D array of voxels that define the shape.

We have two main approaches to solve the problem of correspondences between two shapes: the *feature-based* approach and the *global* approach.
=== ICP algorithm
The Iterative Closest Point (ICP) algorithm is a widely used algorithm for matching 3D data.
#figure(
cetz.canvas({
  import cetz.draw: *

  // Colors matching the original diagram
  let c-orange = rgb("#e87b29")
  let c-blue = rgb("#3b73c5")
  let c-gray = rgb("#36454f")
  let c-red = rgb("#8c1d28")

  // Control points for the top (orange) curve
  let top-pts = (
    (0.0, 1.35),
    (0.45, 2.35),
    (0.95, 2.40),
    (1.65, 1.75),
    (2.35, 1.15),
    (3.05, 1.15),
    (3.75, 1.55),
    (4.15, 1.60),
  )

  // Control points for the bottom (blue) curve
  let bot-pts = (
    (-0.05, 0.85),
    (0.45, 1.65),
    (0.95, 1.70),
    (1.65, 0.85),
    (2.30, 0.15),
    (3.00, 0.15),
    (3.70, 0.32),
    (4.05, 0.25),
  )

  // Draw the two input curves
  hobby(..top-pts, stroke: 2.8pt + c-orange, omega: 0.5)
  hobby(..bot-pts, stroke: 2.8pt + c-blue, omega: 0.5)

  // Correspondence segments (x_i to y_i)
  let x1 = (0.80, 2.42)
  let y1 = (0.96, 1.70)

  let x2 = (2.42, 1.13)
  let y2 = (2.28, 0.16)

  let x3 = (3.73, 1.54)
  let y3 = (3.68, 0.32)

  for (p1, p2) in ((x1, y1), (x2, y2), (x3, y3)) {
    line(p1, p2, stroke: 1.5pt + c-gray)
  }

  // Math labels
  content((x1.at(0), x1.at(1) + 0.30), $x_1$)
  content((y1.at(0) - 0.05, y1.at(1) - 0.32), $y_1$)

  content((x2.at(0) + 0.05, x2.at(1) + 0.30), $x_2$)
  content((y2.at(0) - 0.02, y2.at(1) - 0.32), $y_2$)

  content((x3.at(0) + 0.05, x3.at(1) + 0.30), $x_3$)
  content((y3.at(0) - 0.02, y3.at(1) - 0.32), $y_3$)

  // Transformation block arrow
  let ax = 4.65
  let ay = 1.12
  let aw = 0.65
  let ah = 0.07
  let hw = 0.22
  let hh = 0.17

  line(
    (ax, ay - ah),
    (ax + aw, ay - ah),
    (ax + aw, ay - hh),
    (ax + aw + hw, ay),
    (ax + aw, ay + hh),
    (ax + aw, ay + ah),
    (ax, ay + ah),
    close: true,
    fill: c-red,
    stroke: none,
  )

  // Aligned output curve (alternating orange and blue dashes)
  let dx = 5.95
  let dy = -0.30
  let aligned-pts = bot-pts.map(p => (p.at(0) + dx, p.at(1) + dy))

  // Base blue stroke + dashed orange overlay creates clean alternating segments
  hobby(..aligned-pts, stroke: 2.8pt + c-blue, omega: 0.5)
  hobby(
    ..aligned-pts,
    stroke: (
      paint: c-orange,
      thickness: 2.8pt,
      dash: (8pt, 6pt),
    ),
    omega: 0.5,
  )
})
,caption:"Correspondences between two curves (1D), with a transformation that aligns them.")<fig:correspondence1D>
The solution to the matching problem presented in @fig:correspondence1D is a *rigid transformation* $RR^2 arrow RR^2$.
The ICP approach consists in iteratively refining the transformation that aligns the two shapes by minimizing the distance between corresponding points on the two shapes. 
#figure(
pseudocode-list()[
*ICP*($X$,$Y$)
+ *do*
	+ $forall x_i in X$ find the nearest neighbor $y_i in Y$.
	+ find the optimal $R$ rotation and $t$ translation that minimizes $sum_(i=1)^N ||R x_i + t -y_i||^2_2$
+ *until* stopping criterion is met 
],caption :"Iterative Closest Point (ICP) algorithm",kind:"algorithm")
<alg:ICP>
#remark[Notice that the ICP algorithm is a least square problem.]
#figure(
cetz.canvas({
  import cetz.draw: *

  // Exact palette from the first figure
  let c-orange = rgb("#e87b29")
  let c-blue = rgb("#3b73c5")
  let c-gray = rgb("#36454f")
  let c-red = rgb("#8c1d28")

  // Target curve control points (blue)
  let bot-pts = (
    (-0.05, 0.85),
    (0.45, 1.65),
    (0.95, 1.70),
    (1.65, 0.85),
    (2.30, 0.15),
    (3.00, 0.15),
    (3.70, 0.32),
    (4.05, 0.25),
  )

  // Rigid transformation around centroid (2.0, 0.85)
  let transform-pts(pts, deg, dx, dy) = {
    let rad = deg * calc.pi / 180.0
    let c = calc.cos(rad)
    let s = calc.sin(rad)
    let cx = 2.0
    let cy = 0.85
    pts.map(p => {
      let x = p.at(0) - cx
      let y = p.at(1) - cy
      (
        cx + x * c - y * s + dx,
        cy + x * s + y * c + dy,
      )
    })
  }

  // Nearest-neighbor helper
  let closest-pt(p, targets) = {
    let best = targets.at(0)
    let best-d = 1e9
    for t in targets {
      let d = calc.pow(p.at(0) - t.at(0), 2) + calc.pow(p.at(1) - t.at(1), 2)
      if d < best-d {
        best-d = d
        best = t
      }
    }
    best
  }

  // Intermediate ICP poses (k = 0, 1, 2, N)
  let src-0 = transform-pts(bot-pts, 13, 0.12, 0.78)
  let src-1 = transform-pts(bot-pts, 6, 0.06, 0.38)
  let src-2 = transform-pts(bot-pts, 2, 0.02, 0.12)

  // Red block arrow matching the first diagram
  let block-arrow(ax, ay) = {
    let aw = 0.55
    let ah = 0.065
    let hw = 0.20
    let hh = 0.16
    line(
      (ax, ay - ah),
      (ax + aw, ay - ah),
      (ax + aw, ay - hh),
      (ax + aw + hw, ay),
      (ax + aw, ay + hh),
      (ax + aw, ay + ah),
      (ax, ay + ah),
      close: true,
      fill: c-red,
      stroke: none,
    )
  }

  // Draws one frameless ICP step at (ox, oy)
  let icp-step(ox, oy, label, src, show-corr: true, converged: false) = {
    group({
      translate((ox, oy))

      if converged {
        // Alternating orange & blue dashes
        hobby(..bot-pts, stroke: 2.8pt + c-blue, omega: 0.5)
        hobby(
          ..bot-pts,
          stroke: (
            paint: c-orange,
            thickness: 2.8pt,
            dash: (8pt, 6pt),
          ),
          omega: 0.5,
        )
      } else {
        // Smooth target & source curves
        hobby(..bot-pts, stroke: 2.8pt + c-blue, omega: 0.5)
        hobby(..src, stroke: 2.8pt + c-orange, omega: 0.5)

        // Closest-point correspondence segments
        if show-corr {
          for p in src {
            let q = closest-pt(p, bot-pts)
            line(p, q, stroke: 1.4pt + c-gray)
          }
        }
      }

      content((2.0, -0.45), label)
    })
  }

  // 2x2 Layout:
  // Top row:    k = 0  -->  k = 1
  // Bottom row: k = 2  -->  k = N
  let col-dx = 5.45
  let row-dy = 3.55
  let arrow-x = 4.35
  let arrow-y = 1.15

  // Row 1 (top)
  icp-step(0.0, row-dy, $k = 0$, src-0)
  block-arrow(arrow-x, row-dy + arrow-y)
  icp-step(col-dx, row-dy, $k = 1$, src-1)

  // Row 2 (bottom)
  icp-step(0.0, 0.0, $k = 2$, src-2)
  block-arrow(arrow-x, arrow-y)
  icp-step(col-dx, 0.0, $k = N$, bot-pts, show-corr: false, converged: true)
}),caption:"ICP algorithm: iterative refinement of the transformation that aligns two curves (1D).")
==== Subproblems of the ICP algorithm
We have to solve three problems when applying ICP:
- How can we *find the nearest neighbor of a point*, in a sense that it minimizes a certain distance metric? In general, it is a problem of complexity $O(M N)$ where $M$ and $N$ are the number of points in the two shapes. There are many alternatives to reduce this complexity, for example we can use a Voronoi split of the space in cells, where each cell contains the points that are closest to a certain point in the shape.
	$ 
	V(y in Y) = {z in RR^2: ||z - y||_2 < ||z - y'||_2 forall y' in Y, y' eq.not  y}
	$
- We then need to find the *optimal transformation* given two sets of points ${x_i}in X, {y_i} in Y, forall i in {1, 2, ..., N}$. 
  Please note that for different types of transformations we have different efficient ways to compute the optimal one.
	To find $R$ and $t$ such that we minimize $sum_(i=1)^N ||R x_i + t -y_i||^2_2$ we can use the following approach:
	#figure(
	pseudocode-list(line-gap: 1em)[
	*Algorithm Rigid_transformation*(${x_i}, {y_i}$):
		+ $mu_x = 1/N sum_(i=1)^N x_i$ 
		+ $mu_y = 1/N sum_(i=1)^N y_i$.
		+  $C = sum_(i=1)^N (x_i - mu_x)(y_i - mu_y)^T$.
		+ Compute the SVD $C = U Sigma V^T$.
		+ *If* $det(U V^T) = 1$:
			+ $R = U V^T$
		+ *Else*:
			+ $R = U "diag"(1, 1, dots, -1) V^T$
		+ $t = mu_y - R mu_x$.
		+ *Return* $R$, $t$
	],caption:"Rigid transformation computed by SVD.",kind:"algorithm")
	#remark[The SVD approach is fast for $C in RR^(2 times 2)$ or $C in RR^(3 times 3)$, but it may not be for higher dimensions.]
- We need to define a *stopping criterion* for the ICP algorithm. The most common stopping criteria are:
	- The number of iterations exceeds a certain threshold.
	- A fixed point has been reached.
	- The cumulative distance between the two shapes is below a certain threshold.
==== Properties, extensions and problems of the ICP algorithm
#proposition[The ICP algorithm converges to a local minimum.]
#remark[The ICP algorithm depends on the initialization, if the initial transformation is too far from the optimal one, the algorithm may converge to a local minimum that is really far from the global minimum.]

We can make some *variations* to the ICP algorithm to make it better, for example:
- Selecting bi-directional correspondences
- Weighting the correspondences based on the distance between the points
- Rejecting outliers based on the distance between the points
- Assigning an error metric to the current transformation, then minimize that metric.
One *problem* of the base ICP algorithm is that it could find multiple correspondences for a single point, therefore it does not define a bijection between the two shapes. We can solve this by not minimizing the euclidean distance between the points, but by minimizing the distance between the points and the *tangent planes* of the shapes. This way we can find a bijection between the two shapes.
$ sum_(i=1)^N d(R x_i + t, P(y_i)) = sum_(i=1)^N ((R x_i + t,P(y_i)^T)n_(y_i))^2 $
=== Non-rigid matching
We can also match non-rigid shapes, for example we can match two human bodies in different poses. In this case we need to find a non-rigid transformation that aligns the two shapes. This means we have to find a semantic correspondence between the two shapes, for example we need to find the correspondence between the left arm of one shape and the left arm of the other shape. We can use a feature-based approach to find the correspondences between the two shapes.
For each point the shape, we describe a feature vector that describes the point. Then, we can use a nearest neighbor search to find the correspondences between the two shapes.
#note[Often features are also called *descriptors* or *signatures*.]
A descriptor should be:
- Effective
- Concise
- Repeatable
These properties should be evaluated with respect to the application (i.e. the kind of deformations that would be matched).

We now see some examples of descriptors that are used in computer vision and graphics.
==== SHOT descriptor
For all points $p$ we define the covariance matrix of the points in a neighborhood of $p$:
$ M = (sum_(i:d_i <=R) (R-d_i)(p_i-p)(p_i-p)^T)/(sum_(i:d_i <=R) (R-d_i))  $ 
From the eigenvectors of $M$, we obtain a Local Reference Frame (LRF) (x, y, z) that is then used to define the *S*(signature) of *H*(istograms) of *O*(rientations)  descriptor. 
#figure(
cetz.canvas({
  import cetz.draw: *

  // Colors matching the SHOT descriptor neighborhood diagram
  let c-mesh-edge = rgb("#6488b4")
  let c-mesh-fill = rgb("#e8edf2")
  let c-green-dark = rgb("#0b5e0b")
  let c-green-light = rgb("#82c941")
  let c-green-ring = rgb("#2e7d32")
  let c-orange = rgb("#d35400")
  let c-purple = rgb("#a569bd")
  let c-red = rgb("#e51c23")
  let c-blue-vec = rgb("#2b579a")
  let c-blue-axis = rgb("#3f72af")

  // Helper for shaded 3D-like sphere nodes
  let sphere-node(pos, radius, base-color) = {
    let grad = gradient.radial(
      base-color.lighten(55%),
      base-color,
      base-color.darken(35%),
      focal-center: (32%, 30%),
      focal-radius: 5%,
    )
    circle(pos, radius: radius, fill: grad, stroke: 0.4pt + base-color.darken(45%))
  }

  // Central keypoint p
  let p = (0.0, 0.45)

  // Inner ring vertices (green, inside support sphere of radius R)
  let g0 = (0.20, 1.50)    // top
  let g1 = (1.78, 1.05)    // top-right
  let g2 = (1.18, -0.35)   // bottom-right
  let g3 = (-0.08, -1.08)  // bottom
  let g4 = (-1.15, -0.52)  // bottom-left (p_i)
  let g5 = (-1.38, 1.05)   // top-left

  // Outer boundary vertices (orange)
  let o0 = (0.45, 2.22)
  let o1 = (1.60, 1.92)
  let o2 = (2.68, 1.25)
  let o3 = (3.42, 0.25)
  let o4 = (2.60, -0.58)
  let o5 = (1.78, -1.25)
  let o6 = (0.35, -2.55)
  let o7 = (-1.12, -2.05)
  let o8 = (-2.42, -1.55)
  let o9 = (-2.95, -0.25)
  let o10 = (-2.35, 1.38)
  let o11 = (-0.95, 1.98)

  let outer-ring = (o0, o1, o2, o3, o4, o5, o6, o7, o8, o9, o10, o11)

  // Projected ground shadow: flatten Y (foreshortening onto ground plane) and shift down
  let shadow-pts = outer-ring.map(pt => (
    pt.at(0) * 0.96 + 0.08,
    pt.at(1) * 0.58 - 1.22,
  ))

  // Soft penumbra via layered, progressively expanded translucent shadow polygons
  for (scale, alpha) in ((1.04, 93%), (1.02, 88%), (1.00, 82%), (0.97, 78%)) {
    let layer = shadow-pts.map(pt => (
      pt.at(0) * scale,
      -1.22 + (pt.at(1) + 1.22) * scale,
    ))
    line(
      ..layer,
      close: true,
      fill: rgb("#9aa2ab").transparentize(alpha),
      stroke: (
        paint: rgb("#9aa2ab").transparentize(alpha),
        thickness: 5pt,
        join: "round",
      ),
    )
  }

  // Mesh triangles (faces + edges)
  let triangles = (
    // 1-ring around p
    (p, g0, g1), (p, g1, g2), (p, g2, g3),
    (p, g3, g4), (p, g4, g5), (p, g5, g0),
    // Outer ring triangles
    (g0, o11, o0), (g0, o0, o1), (g0, o1, g1),
    (g1, o1, o2), (g1, o2, o3), (g1, o3, g2),
    (g2, o3, o4), (g2, o4, o5), (g2, o5, g3),
    (g3, o5, o6), (g3, o6, o7), (g3, o7, g4),
    (g4, o7, o8), (g4, o8, o9), (g4, o9, g5),
    (g5, o9, o10), (g5, o10, o11), (g5, o11, g0),
  )

  for (a, b, c) in triangles {
    line(a, b, c, close: true, fill: c-mesh-fill, stroke: 0.65pt + c-mesh-edge)
  }

  // Green geodesic support boundary (radius R)
  hobby(
    (0.15, 2.02),
    (1.65, 1.55),
    (2.38, 0.45),
    (1.95, -0.78),
    (0.45, -1.48),
    (-1.25, -1.25),
    (-2.12, -0.15),
    (-1.72, 1.32),
    (-0.75, 1.88),
    close: true,
    stroke: 1.35pt + c-green-ring,
  )

  // Geodesic / curved radius R indicator on the surface
  hobby(
    p,
    (1.15, 0.22),
    (1.98, -0.05),
    (2.26, -0.26),
    stroke: (paint: c-green-ring, thickness: 1.25pt, dash: (4pt, 3pt)),
  )
  content((1.35, 0.42), text(size: 13pt, $R$))

  // Highlighted purple edge d_i from p to p_i
  line(p, g4, stroke: 2.3pt + c-purple)

  // Local Reference Frame (LRF) axes at p
  line(
    p,
    (-0.98, 0.45),
    stroke: 1.35pt + c-blue-vec,
    mark: (end: ">", size: 0.11, fill: c-blue-vec),
  )
  line(
    p,
    (0.55, 1.25),
    stroke: 1.35pt + c-blue-axis,
    mark: (end: ">", size: 0.11, fill: c-blue-axis),
  )
  line(
    p,
    (0.88, -0.02),
    stroke: 1.35pt + c-red,
    mark: (end: ">", size: 0.11, fill: c-red),
  )

  // Outer orange vertices
  for pt in outer-ring {
    sphere-node(pt, 0.135, c-orange)
  }

  // Inner green vertices
  for pt in (g0, g1, g2, g3, g4, g5) {
    sphere-node(pt, 0.185, c-green-light)
  }

  // Central dark-green keypoint p
  sphere-node(p, 0.195, c-green-dark)

  // Labels
  content((-0.18, 0.80), text(size: 13.5pt, $bold(p)$))
  content((-0.78, 0.12), text(size: 13.5pt, $bold(d)_i$))
  content((-0.90, -0.95), text(size: 13.5pt, $bold(p)_i$))
}),caption:[3D object on which the SHOT descriptor is computed, with a keypoint $p$ and its neighborhood of points $p_i$ within a distance $d_i <= R$. The Local Reference Frame (LRF) is computed from the covariance matrix of the points in the neighborhood of $p$.])

Once we have the LRF for every point $p$, we can define a coherent 3D grid
#columns(2)[
#figure(
	cetz.canvas({
  import cetz.draw: *

  let c-blue = rgb("#2b44e0")
  let c-blue-back = rgb("#7e8ce0").transparentize(40%)
  let c-green-dark = rgb("#0b5e0b")
  let c-red = rgb("#e51c23")
  let c-axis-blue = rgb("#2b579a")

  let R = 2.45
  let r-in = 1.12

  // Consistent orthonormal camera frame (azimuth = 38 deg from +X toward -Y, elevation = 24 deg)
  let az = 38deg
  let el = 24deg

  // Unit vectors in 3D world space:
  // view  : points from origin toward the viewer (front hemisphere has dot(P, view) >= 0)
  // right : horizontal screen axis
  // up    : vertical screen axis
  let view = (
    calc.cos(az) * calc.cos(el),
    -calc.sin(az) * calc.cos(el),
    calc.sin(el),
  )
  let right = (
    calc.sin(az),
    calc.cos(az),
    0.0,
  )
  let up = (
    -calc.cos(az) * calc.sin(el),
    calc.sin(az) * calc.sin(el),
    calc.cos(el),
  )

  let dot(a, b) = a.at(0) * b.at(0) + a.at(1) * b.at(1) + a.at(2) * b.at(2)

  let proj(P) = (dot(P, right), dot(P, up))

  // Draws a smooth continuous 3D great circle split cleanly at the horizon (depth = 0)
  let draw-great-circle(radius, u, v, steps: 120, front-stroke: none, back-stroke: none) = {
    let samples = range(steps + 1).map(i => {
      let t = 2 * calc.pi * i / steps
      let ct = calc.cos(t)
      let st = calc.sin(t)
      let P = (
        radius * (ct * u.at(0) + st * v.at(0)),
        radius * (ct * u.at(1) + st * v.at(1)),
        radius * (ct * u.at(2) + st * v.at(2)),
      )
      (pt: proj(P), front: dot(P, view) >= 0)
    })

    // Group contiguous front/back runs into single polylines (no per-segment dashes/gaps)
    let cur-pts = (samples.at(0).pt,)
    let cur-front = samples.at(0).front

    for i in range(1, samples.len()) {
      let s = samples.at(i)
      if s.front == cur-front {
        cur-pts.push(s.pt)
      } else {
        cur-pts.push(s.pt)
        let st = if cur-front { front-stroke } else { back-stroke }
        if st != none and cur-pts.len() >= 2 {
          line(..cur-pts, stroke: st)
        }
        cur-pts = (s.pt,)
        cur-front = s.front
      }
    }
    let st = if cur-front { front-stroke } else { back-stroke }
    if st != none and cur-pts.len() >= 2 {
      line(..cur-pts, stroke: st)
    }
  }

  let s2 = calc.sqrt(0.5)
  let front-st = 1.35pt + c-blue
  let back-st = 0.85pt + c-blue-back

  // Great-circle planes:
  // 1) Equator (XY)
  // 2) XZ meridian (contains +X arrow)
  // 3) YZ meridian (contains -Y arrow)
  // 4) Two 45-degree diagonal meridians
  let planes = (
    ((1, 0, 0), (0, 1, 0)),
    ((1, 0, 0), (0, 0, 1)),
    ((0, 1, 0), (0, 0, 1)),
    ((s2, s2, 0), (0, 0, 1)),
    ((-s2, s2, 0), (0, 0, 1)),
  )

  // 1. Outer translucent shaded sphere
  let outer-grad = gradient.radial(
    white.transparentize(15%),
    rgb("#e2e6ec").transparentize(20%),
    rgb("#aeb6c2").transparentize(10%),
    focal-center: (38%, 35%),
    focal-radius: 8%,
  )
  circle((0, 0), radius: R, fill: outer-grad, stroke: none)

  // 2. Back hemisphere grid arcs (behind inner sphere)
  for (u, v) in planes {
    draw-great-circle(R, u, v, back-stroke: back-st)
  }

  // 3. Inner translucent blue sphere (radial bin shell)
  let inner-grad = gradient.radial(
    rgb("#d4e4fc").transparentize(12%),
    rgb("#94b7f5").transparentize(18%),
    rgb("#6993e8").transparentize(12%),
    focal-center: (38%, 35%),
    focal-radius: 6%,
  )
  circle((0, 0), radius: r-in, fill: inner-grad, stroke: 0.6pt + c-blue-back)

  // Subtle equator & principal meridians on the inner sphere
  for (u, v) in planes.slice(0, 3) {
    draw-great-circle(r-in, u, v, front-stroke: 0.65pt + c-blue-back)
  }

  // 4. Front hemisphere grid arcs (in front of inner sphere)
  for (u, v) in planes {
    draw-great-circle(R, u, v, front-stroke: front-st)
  }

  // 5. Outer blue axis arrows protruding at the poles/equator intersections
  let axis-len = R * 1.12
  // +Z (top pole)
  line(
    proj((0, 0, R * 0.96)),
    proj((0, 0, axis-len)),
    stroke: 1.5pt + c-blue,
    mark: (end: ">", size: 0.14, fill: c-blue),
  )
  // -Y (bottom-left equator intersection)
  line(
    proj((0, -R * 0.96, 0)),
    proj((0, -axis-len, 0)),
    stroke: 1.5pt + c-blue,
    mark: (end: ">", size: 0.14, fill: c-blue),
  )
  // +X (bottom-right equator intersection)
  line(
    proj((R * 0.96, 0, 0)),
    proj((axis-len, 0, 0)),
    stroke: 1.5pt + c-blue,
    mark: (end: ">", size: 0.14, fill: c-blue),
  )

  // 6. Local Reference Frame (LRF) axes at center p
  let lrf-len = 0.88
  // +Z (up, blue)
  line(
    (0, 0),
    proj((0, 0, lrf-len)),
    stroke: 1.4pt + c-axis-blue,
    mark: (end: ">", size: 0.11, fill: c-axis-blue),
  )
  // -Y (down-left, blue)
  line(
    (0, 0),
    proj((0, -lrf-len, 0)),
    stroke: 1.4pt + c-axis-blue,
    mark: (end: ">", size: 0.11, fill: c-axis-blue),
  )
  // +X (down-right, red)
  line(
    (0, 0),
    proj((lrf-len, 0, 0)),
    stroke: 1.4pt + c-red,
    mark: (end: ">", size: 0.11, fill: c-red),
  )

  // 7. Central dark-green keypoint p & black label
  let p-grad = gradient.radial(
    c-green-dark.lighten(45%),
    c-green-dark,
    c-green-dark.darken(35%),
    focal-center: (32%, 30%),
    focal-radius: 5%,
  )
  circle((0, 0), radius: 0.18, fill: p-grad, stroke: 0.4pt + c-green-dark.darken(45%))
  content((-0.30, 0.24), text(fill: black, size: 14pt, $bold(p)$))
})
)
#colbreak()
The 3D space around $p$ is subdivided in 32 regions each of which is a different bin of the histogram that describes the point.
The value of each bin is the weighted sum of $cos theta_i$, where $theta_i$ is the angle between the normal of the point $p$ and the point within each region of the 3D grid.
]
We now make some remarks about the SHOT descriptor:
#remark[SHOT is an extrinsic descriptor, meaning that it depends on the 3D embedding of the shape.]
#remark[SHOT is a local descriptor, meaning that it describes the neighborhood of a point.]
#remark[To obtain a coherent description of similar points and to be invariant to rigid deformations the LRF is necessary.]
#proposition[The SHOT descriptor is not invariant to non-rigid transformations.]
== Structure from motion
We have seen in @chapter:stereoscopy that we can reconstruct a 3D scene from two images taken from different viewpoints (i.e. different cameras) simultaneously. We can also reconstruct a 3D scene from multiple images taken from the same camera, this is called *structure from motion* (SfM). 
The main processes are:
- Take two or more images
	- different moments
	- different camera positions
- processing 
The model is not too dissimilar from stereoscopy, here the physical baseline is replaced by the translation between the two consecutive frames.

#remark[Typically, SFM is solved as a *global optimization* problem, solved *offline*.]
The output of the SFM process is a dense 3D point cloud of the scene, which can be used to reconstruct a detailed geometric model of the scene.
#remark[A single moving camera provides bearing information, bot absolute distance. The resulting 3D reconstruction is accurate only up to an unknown scale factor. Determining absolute metric scale requires external sensors or objects of known size in the scene.]
=== The SFM pipeline
In this section we show the main steps of the SFM pipeline:
1. *Feature extraction*:
 
	In the first step of the SFM pipeline we need to identify distinctive, *scale invariant* interest points within each image.
	This is commonly done using feature extraction algorithms such as SIFT, SURF, ORB.
	#note[Extracted features must remain mathematically robust to:
	- rotation
	- scaling
	- illumination changes
	- other affine transformations that are known to occur in our scenario.]
2. *Feature matching*:
   
	 We establish correspondences between detected features across multiple overlapping images.
	 #remark[Incorrect matches (outliers) lead to *severe* reconstruction errors.]
3. *Epipolar geometry*:
   
	 We use the epipolar constraint to reduce the search space for matching features between images.
	 
4. *Triangulation and PnP*:

	Compute the actual 3D world coordinates of matched features using triangulation and the PnP (Perspective-n-Point) algorithm.
	This is typically solved via linear least squares using the respective camera projection matrices.
5. *Bundle adjustment*:
   
	 If one point is observed in multiple images, we can refine the 3D point position and camera parameters by *minimizing the reprojection error* across all images and all points.
	 This is called bundle adjustment because we are calculating the lines passing trough the points to the point in 3D space corresponding to the 2D points in the images.

	 We typically use a *non-linear optimization* process that simultaneously refines both 3D points and camera parameters (typically the extrinsics).

== SLAM
SLAM (Simultaneous Localization and Mapping) is a technique used in robotics and computer vision to *build a map of an unknown environment* while simultaneously* keeping track of the robot's location* within that environment. It is particularly useful for autonomous navigation in dynamic or previously unexplored areas.
In mathematical terms, SLAM is an inverse problem.
Given a set of measurements, the goal is to determine a model of the world (the map) and a set of robot poses (trajectory) that are consistent with those measurements.

The main parts of SLAM are:
- *Localization*:
	Given a map of the environment and sensor measurement, estimate the robots position (trajectory).
- *Mapping*:
	Given the robot's position and sensor measurements, build the map of the environment.

#figure(
	image("../figures/5/slam.png"),caption:[Accumulated registered point cloud from lidar SLAM]
)

When performing localization and mapping simultaneously we want:
1. To build or update the map of an unknown ambient space
2. To track the position of an agent that is moving in the space
#remark[In order to accurately localize, we need good maps, but to have good maps, we need to accurately localize. This is the *chicken-and-egg problem* of SLAM.]
=== Localization
As we already discussed in earlier section localization is the problem of estimating a robot's pose within a known reference frame. This is a fundamental prerequisite for *autonomous navigation* and *spatial reasoning*.
Performing localization requires to continuously tracking a state vector over discrete time steps.
=== Mapping
Mapping is the process of inferring spatial environment structure from noisy sensor observations.
We assume that the posterior probabilities of mappings given previous poses are known: $p(m | x_(1:t),z_(1:t))$.
The main problems to be faced are the noise of the sensor, high dimensionality of the state space, and data association.
We can view the problem in two different ways:
- *Feature based*: we represent the map as a set of 2D/3D sparse landmarks, which are distinctive features in the environment that can be reliably detected and tracked over time (refer to @fig:slam-landmarks).
- *Grid based*: we represent the map as a grid of cells, where each cell contains information about the occupancy or probability of being occupied by an obstacle. This representation is more suitable for dense mapping and path planning (refer to @fig:slam-grid).
#figure(
cetz.canvas(length: 1cm, {
  import cetz.draw: *

  // Helper function for 5-pointed star
  let star(pos, r-outer: 0.32, r-inner: 0.13, fill-color: rgb("#cc7014")) = {
    let pts = ()
    for i in range(10) {
      let angle = 90deg + i * 36deg
      let r = if calc.even(i) { r-outer } else { r-inner }
      pts.push((pos.at(0) + r * calc.cos(angle), pos.at(1) + r * calc.sin(angle)))
    }
    line(..pts, close: true, fill: fill-color, stroke: none)
  }

  // Title
  content((5.5, 6.6), text(size: 14pt, weight: "bold", fill: rgb("#1b2a4a"))[
    Sparse Landmarks to Spatial Map
  ])

  // Coordinates
  let pose = (2.3, 2.3)
  let m1 = (4.6, 5.2)
  let m2 = (8.1, 4.1)
  let m3 = (8.4, 2.5)
  let m4 = (6.7, 1.0)
  let u1 = (5.7, 4.3)
  let u2 = (8.0, 5.6)

  // Sensor measurement rays
  line(pose, m1, stroke: (paint: rgb("#1b2a4a"), thickness: 1.3pt, dash: "dashed"))
  line(pose, u1, stroke: (paint: rgb("#94a3b8"), thickness: 1.1pt, dash: "dashed"))
  line(pose, m2, stroke: (paint: rgb("#1b2a4a"), thickness: 1.3pt, dash: "dashed"))
  line(pose, m3, stroke: (paint: rgb("#1b2a4a"), thickness: 1.3pt, dash: "dashed"))
  line(pose, m4, stroke: (paint: rgb("#1b2a4a"), thickness: 1.3pt, dash: "dashed"))

  // Robot pose circle & heading arrow
  circle(pose, radius: 0.34, fill: rgb("#edf1f7"), stroke: (paint: black, thickness: 1.8pt))
  line(
    pose,
    (pose.at(0) + 0.48 * calc.cos(40deg), pose.at(1) + 0.48 * calc.sin(40deg)),
    stroke: (paint: black, thickness: 1.4pt),
    mark: (end: ">", size: 0.14, fill: black)
  )
  content((pose.at(0) - 0.3, pose.at(1) - 0.72), [Pose $bold(x)_t$])

  // Landmarks
  star(m1)
  content((m1.at(0) + 0.55, m1.at(1) + 0.55), [Landmark $m_1$])

  star(m2)
  content((m2.at(0) + 1.45, m2.at(1) + 0.48), [Landmark $m_2$])

  star(m3)
  content((m3.at(0) + 1.0, m3.at(1) - 0.58), [Landmark $m_3$])

  star(m4)
  content((m4.at(0) + 0.75, m4.at(1) - 0.55), [Landmark $m_4$])

  // Unlabeled landmarks
  star(u1)
  star(u2)

  // Legend
  let leg-y = -0.8
  star((-0.6, leg-y), r-outer: 0.25, r-inner: 0.10)
  content((1.45, leg-y), [Landmark (Feature)])

  circle((4.1, leg-y), radius: 0.22, fill: rgb("#edf1f7"), stroke: (paint: black, thickness: 1.6pt))
  content((5.55, leg-y), [Robot Pose])

  line((7.3, leg-y), (8.2, leg-y), stroke: (paint: rgb("#1b2a4a"), thickness: 1.3pt, dash: "dashed"))
  content((10.25, leg-y), [Sensor Measurement])
}),caption:[Sparse landmarks and robot pose with sensor measurements.])<fig:slam-landmarks>
#figure(
	cetz.canvas(length: 1cm, {
  import cetz.draw: *

  // Helper function for 5-pointed star
  let star(pos, r-outer: 0.32, r-inner: 0.13, fill-color: rgb("#d97706")) = {
    let pts = ()
    for i in range(10) {
      let angle = 90deg + i * 36deg
      let r = if calc.even(i) { r-outer } else { r-inner }
      pts.push((pos.at(0) + r * calc.cos(angle), pos.at(1) + r * calc.sin(angle)))
    }
    line(..pts, close: true, fill: fill-color, stroke: none)
  }

  // Title
  content((3.6, 5.8), text(size: 14pt, weight: "bold", fill: rgb("#16324f"))[
    Sensor Rays to Spatial Map
  ])

  // Grid parameters (6 columns x 4 rows, bottom-left at (0, 0))
  let cols = 6
  let rows = 4
  let cell-size = 1.2

  // Cell states: "unknown" (light blue-gray), "free" (white), "occupied" (dark navy)
  let free-cells = ((1, 1), (2, 1), (3, 1), (2, 2))
  let occ-cells = ((2, 3), (4, 2), (4, 1))

  // Draw base unknown cells
  for c in range(cols) {
    for r in range(rows) {
      let x = c * cell-size
      let y = r * cell-size
      rect(
        (x, y),
        (x + cell-size, y + cell-size),
        fill: rgb("#eaf0f6"),
        stroke: (paint: rgb("#cbd5e1"), thickness: 0.8pt),
      )
    }
  }

  // Draw free space cells
  for (c, r) in free-cells {
    let x = c * cell-size
    let y = r * cell-size
    rect(
      (x, y),
      (x + cell-size, y + cell-size),
      fill: white,
      stroke: (paint: rgb("#cbd5e1"), thickness: 0.8pt),
    )
  }

  // Draw occupied cells
  for (c, r) in occ-cells {
    let x = c * cell-size
    let y = r * cell-size
    rect(
      (x, y),
      (x + cell-size, y + cell-size),
      fill: rgb("#16324f"),
      stroke: (paint: rgb("#0f2338"), thickness: 1pt),
    )
  }

  // Coordinates (cell centers)
  let pose = (1.5 * cell-size, 1.45 * cell-size)
  let target1 = (2.5 * cell-size, 3.5 * cell-size) // top occupied cell with star
  let target2 = (4.5 * cell-size, 2.5 * cell-size) // middle-right occupied cell with star
  let target3 = (4.5 * cell-size, 1.5 * cell-size) // bottom-right occupied cell (no star)

  // Sensor rays
  line(pose, target1, stroke: (paint: rgb("#475569"), thickness: 1.3pt, dash: "dashed"))
  line(pose, target2, stroke: (paint: rgb("#475569"), thickness: 1.3pt, dash: "dashed"))
  line(pose, target3, stroke: (paint: rgb("#475569"), thickness: 1.3pt, dash: "dashed"))

  // Robot pose circle & heading line
  circle(pose, radius: 0.32, fill: white, stroke: (paint: black, thickness: 1.8pt))
  line(
    pose,
    (pose.at(0) + 0.42 * calc.cos(40deg), pose.at(1) + 0.42 * calc.sin(40deg)),
    stroke: (paint: black, thickness: 1.8pt),
  )

  // Landmarks inside occupied cells
  star(target1)
  star(target2)

  // Legend at bottom
  let leg-y = -1.1
  
  // Occupied Cell
  rect((-0.5, leg-y - 0.14), (-0.22, leg-y + 0.14), fill: rgb("#333333"), stroke: none)
  content((0.95, leg-y), [Occupied Cell])

  // Free Space
  rect((3.1, leg-y - 0.14), (3.38, leg-y + 0.14), fill: white, stroke: (paint: rgb("#64748b"), thickness: 0.8pt))
  content((4.4, leg-y), [Free Space])

  // Landmark
  star((6.45, leg-y), r-outer: 0.18, r-inner: 0.075, fill-color: rgb("#b45309"))
  content((7.55, leg-y), text(fill: rgb("#b45309"))[Landmark])
}),caption:[Grid-based map representation with occupied and free cells, robot pose, and sensor rays to landmarks.]
)<fig:slam-grid>
=== How to solve SLAM
#remark[SLAM does not refer to a single algorithm, but rather to a class of algorithms that solve the SLAM problem.]
Some of the paradigms used to solve SLAM are:
- Particle filters
- Kalman filters
- Fast SLAM
- Graph-based SLAM, based on least squares minimization algorithm (which will be seen later)
We can separate SLAM methods using axes of classification:
1. *Temporal horizon*: *Online* SLAM methods process data in real-time, while *full* methods process data after it has been collected.
2. *Mathematical engine*: SLAM methods can be based on different mathematical engines, *recursive filters* or *graph-based* optimization.
3. *Map representation*: SLAM methods can use different map representations, *sparse landmarks* of *occupancy grid*.
4. *Sensor modality*: SLAM methods can use different sensors, *Visual SLAM* (camera) or *non visual SLAM* (Lidar, Radar, Sonar, IMU).

An alternative to SLAM approaches is using data-driven solutions or integration. 

We can formulate SLAM in a *probabilistic framework*.
We model SLAM strictly as a joint posterior probability distribution. Then, we estimate the true robot trajectory and map given all historical sensor observations and control input.This method explicitly account for the inherent mathematical uncertainty in both sensor data and actuation. 
#figure(
	cetz.canvas(length: 1cm, {
  import cetz.draw: *

  let r = 0.58
  let dx = 2.4
  let dy = 2.1

  // Helper to draw a node with math label
  let node(name, pos, label, shaded: false) = {
    circle(
      pos,
      radius: r,
      name: name,
      fill: if shaded { rgb("#cccccc") } else { white },
      stroke: (paint: black, thickness: 1.4pt),
    )
    content(pos, label)
  }

  // Control nodes (top row)
  node("u_prev", (-dx,  dy), $u_(t-1)$)
  node("u_curr", (  0,  dy), $u_t$)
  node("u_next", ( dx,  dy), $u_(t+1)$)

  // State nodes (middle row)
  node("x_prev", (-dx, 0), $x_(t-1)$)
  node("x_curr", (  0, 0), $x_t$)
  node("x_next", ( dx, 0), $x_(t+1)$)

  // Measurement nodes (bottom-middle row, shaded)
  node("z_prev", (-dx, -dy), $z_(t-1)$, shaded: true)
  node("z_curr", (  0, -dy), $z_t$, shaded: true)
  node("z_next", ( dx, -dy), $z_(t+1)$, shaded: true)

  // Map node (bottom)
  node("m", (0, -2 * dy + 0.1), $m$)

  // Arrow style
  let arrow-style = (
    stroke: (paint: black, thickness: 1.3pt),
    mark: (end: "stealth", fill: black, scale: 0.9),
  )

  // Control -> State
  line("u_prev", "x_prev", ..arrow-style)
  line("u_curr", "x_curr", ..arrow-style)
  line("u_next", "x_next", ..arrow-style)

  // State -> State (Markov chain)
  line("x_prev", "x_curr", ..arrow-style)
  line("x_curr", "x_next", ..arrow-style)

  // State -> Measurement
  line("x_prev", "z_prev", ..arrow-style)
  line("x_curr", "z_curr", ..arrow-style)
  line("x_next", "z_next", ..arrow-style)

  // Map -> Measurement
  line("m", "z_prev", ..arrow-style)
  line("m", "z_curr", ..arrow-style)
  line("m", "z_next", ..arrow-style)
}),caption:[Probabilistic graphical model for SLAM]
)
==== Filter-based SLAM
Traditionally solved using recursive Bayesian filter, most notably the Extended Kalman Filter (EKF).
#note[standard Kalman filter cannot be used because this is a non linear problem.] This method models the entire map and robot pose as a single, large, Gaussian random variable. The EKF-SLAM algorithm maintains a joint Gaussian distribution over the robot pose and the map, updating it as new measurements are received. This approach is typically used *online*.
#figure(
	cetz.canvas(length: 1cm, {
  import cetz.draw: *

  let box-w = 6.2
  let box-h = 2.7
  let gap = 2.4

  let x1 = -gap / 2 - box-w / 2
  let x2 = gap / 2 + box-w / 2

  // Prediction Step Box
  rect(
    (x1 - box-w / 2, -box-h / 2),
    (x1 + box-w / 2, box-h / 2),
    stroke: (paint: rgb("#333333"), thickness: 1.2pt),
    fill: white,
  )
  content((x1, 0), align(center)[
    *Prediction Step* \
    #v(0.2em)
    (using motion models \
    Odometry-IMU)
  ])

  // Correction Step Box
  rect(
    (x2 - box-w / 2, -box-h / 2),
    (x2 + box-w / 2, box-h / 2),
    stroke: (paint: rgb("#333333"), thickness: 1.2pt),
    fill: white,
  )
  content((x2, 0), align(center)[
    *Correction Step* \
    #v(0.2em)
    (using observation models \
    Cameras - LiDAR)
  ])

  // Top curved arrow (Prediction -> Correction)
  let top-y = box-h / 2 + 0.15
  let ctrl-top = box-h / 2 + 1.35
  bezier(
    (x1, top-y),
    (x2, top-y),
    (-2.2, ctrl-top),
    (2.2, ctrl-top),
    stroke: (paint: rgb("#333333"), thickness: 2.2pt),
    mark: (end: "stealth", fill: rgb("#333333"), scale: 1.1),
  )

  // Bottom curved arrow (Correction -> Prediction)
  let bot-y = -box-h / 2 - 0.15
  let ctrl-bot = -box-h / 2 - 1.35
  bezier(
    (x2, bot-y),
    (x1, bot-y),
    (2.2, ctrl-bot),
    (-2.2, ctrl-bot),
    stroke: (paint: rgb("#333333"), thickness: 2.2pt),
    mark: (end: "stealth", fill: rgb("#333333"), scale: 1.1),
  )

  // Time step label
  content((0, bot-y - 0.55), text(size: 14pt)[$t arrow t + 1$])
})
)
==== Graph-based SLAM
With this method we formulate SLAM entirely as a global optimization problem.
We represent the robot's complete history and the environment as a unified spatial graph.
This method overcomes the spatial scaling and linearization limits inherent to filter-based method.
==== Grid-based SLAM
We replace the sparse landmark representation with a dense occupancy grid map, which is a 2D or 3D array of cells that represent the environment. Each cell contains information about the probability of being occupied by an obstacle. #note[This representation is ideal for unstructured environments and highly compatible with dense range-finding sensors LIDAR.]
==== Visual SLAM
Visual SLAM (VSLAM) is a subset of SLAM that uses visual information from cameras to perform localization and mapping. It can be performed using monocular, stereo, or RGB-D cameras. VSLAM is particularly useful because it can leverage the semantic richness of visual data, e.g. textures and appearance, to enable reliable place recognition.
The main challenges of VSLAM are:
- monocular scale ambiguity
- low light conditions
- textureless walls
To solve the visual SLAM problem we can use two methods:
- feature-based methods, which aim to minimize keypoint reprojection error (e.g. ORB-SLAM)
- direct (dense) methods, which aim to minimize pixel intensity photometric error (e.g. LSD-SLAM)
In some sense structure from motion and VSLAM are similar, but they differ in how they are applied and what their priorities are:
#columns(2)[
	*Structure from motion* 
	- Offline, batch processing
	- Prioritizes accuracy for dense 3D reconstruction
  #colbreak() *VSLAM*
	- Real-time, incremental processing
	- Prioritizes continuous navigation and sparse mapping
]
But both share identical mathematical foundations, such as the bundle adjustment.
==== Non-visual SLAM (LiDAR, Radar, Sonar, RGBD)
These methods provide accurate 3D ranges without scale ambiguity, giving a *direct metric depth*.
Furthermore they are *independent of light* and are robust in dark and textureless environments.
This comes at a cost of *higher sensor cost* and *aliasing* in symmetric scenarios.