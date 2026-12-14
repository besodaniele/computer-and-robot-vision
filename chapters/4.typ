#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.4.2"
#import "@preview/lovelace:0.3.1": *

Up until now, we just talked about computation on single images or images that were taken simultaneously. In this chapter, we focus on the processing of images *over time*. More precisely, we are interested on the visual information that can be extracted from the spatial and temporal changes occurring in a *sequence of images*.
== Introduction
#definition[Image sequence][
	An image sequence is a series of $N$ images, or *frames*, acquired at discrete time instants $t_k = t_0 + k Delta t$, where $ Delta t$ is a fixed time interval, and $k = 0,1,dots, N - 1$.
]
In order to acquire an image sequence, we need a *frame grabber* capable of storing frames at a fast rate. Typical rates are the *frame rate* and *field rate*, which correspond to a $Delta t$ of $1/24"sec"$ and $1/30"sec"$ respectively.
#remark[
	We need to guarantee that the discrete sequence is a representative sampling of the continuos image evolving over time. Therefore, the $Delta t $ must be small enough. In other words, the displacements over the image plane between frames should be at most a few pixels. 
]
Assuming the illumination conditions do not vary, image changes are caused by a relative motion between camera and scene: the viewing camera could move in front of
a static scene, or parts of the scene could move in front of a stationary camera, or, in
general, both camera and objects could be moving with different motions.
=== Importance of visual motion
Including the temporal dimension in image analysis is important for several reasons:
1. The apparent motion of objects in the image plane is a strong cue for understanding structure and 3-D motion.
2. Biological visual systems use motion to infer properties of the 3-D world, with a little *a priori* knowledge of it.
#example[Random dot sequence][
	Consider an image of random dots where each pixel has a random gray level. Consider a second image obtained by shifting a squared central region of the first image by a few pixels, and filling the gaps with other random pixels.
	If both images are displayed in sequence on a screen, in the same window and with a sufficiently fast rate, you will see a square moving sideway back and forth against a fixed background.
]
#example[Computing time-to-impact][
	Visual motion also lets us compute useful properties of the 3-D world with very little knowledge about it.
	Consider a planar version of the pinhole camera model, and a vertical bar perpendicular to the optical axis, travelling towards the camera with constant velocity. It is possible to compute the time $tau$ taken by the bar to reach the camera *only from image information*, that is without knowing the size of speed of the bar. 
	#figure(
	cetz.canvas({
  import cetz.draw: *

  // Coordinates
  let x-eye = 0
  let x-lens = 2.5
  let x-rod-t = 5.8
  let x-rod-0 = 9.5
  let h-rod = 2.4

  // Main horizontal axis
  line((x-eye, 0), (11.5, 0), stroke: 0.7pt)

  // Eye / focal point dot
  circle((x-eye, 0), radius: 1.8pt, fill: black)

  // Vertical lens/screen plane
  line((x-lens, -1.6), (x-lens, 1.8), stroke: 0.7pt)
  content((x-lens + 0.35, 0.3), $l$)

  // Solid rod at initial position (D_0)
  line((x-rod-0, 0), (x-rod-0, h-rod), stroke: 2pt)
  content((x-rod-0 + 0.35, h-rod / 2), $L$)

  // Dashed rod at position (D_0 - vt)
  line((x-rod-t, 0), (x-rod-t, h-rod), stroke: (paint: black, thickness: 2pt, dash: "dashed"))

  // Sightlines (dotted)
  line((x-eye, 0), (x-rod-0, h-rod), stroke: (dash: "dotted", thickness: 0.8pt))
  line((x-eye, 0), (x-rod-t, h-rod), stroke: (dash: "dotted", thickness: 0.8pt))

  // Velocity vector v above solid rod
  line(
    (x-rod-0, h-rod + 0.45),
    (x-rod-0 - 1.7, h-rod + 0.45),
    stroke: 1.5pt,
    mark: (end: "triangle", fill: black, size: 0.15)
  )
  content((x-rod-0 - 0.85, h-rod + 0.78), $bold("v")$)

  // Dimension: f
  let y-f = -0.6
  line(
    (x-eye, y-f),
    (x-lens, y-f),
    stroke: (dash: "dotted", thickness: 0.8pt),
    mark: (symbol: "triangle", fill: black, size: 0.12)
  )
  content(((x-eye + x-lens) / 2, y-f - 0.38), $f$)

  // Dimension: D_0
  let y-d0 = -0.6
  line(
    (x-lens, y-d0),
    (x-rod-0, y-d0),
    stroke: (dash: "dotted", thickness: 0.8pt),
    mark: (symbol: "triangle", fill: black, size: 0.12)
  )
  content((x-rod-t + 1.6, y-d0 + 0.32), $D_0$)

  // Dimension: D_0 - vt
  let y-dt = -1.25
  line(
    (x-lens, y-dt),
    (x-rod-t, y-dt),
    stroke: (dash: "dotted", thickness: 0.8pt),
    mark: (symbol: "triangle", fill: black, size: 0.12)
  )
  content(((x-lens + x-rod-t) / 2, y-dt - 0.38), $D_0 - v t$)
}))
	Let $L$ be the real size of the bar and $V$ be its constant velocity, let $f$ be the focal length of the camera. The origin of the reference frame is the projection center. If the position of the bar on the optical axis is $D(0)=D_0$ at time $t=0$, then at time $t$ its position is $D(t)=D_0-V t$. Then, we can compute the time to impact $tau$ as $tau = V/D$.
	$l(t)$ is the apparent size of the bar at time $t$ on the image plane, and is given by $l(t)= f L/D$. We can derive $l(t)$ with respect to $t$: $l'(t) = -f (L V)/ D^2 $. Then, $tau = l(t)/(l'(t))$. Both $l(t)$ and $l'(t)$ can be measured from the image sequence, and therefore $tau$ can be computed without knowing anything about the 3-D world.
]
=== Problems of motion analysis
The problems of motion analysis are similar to those of stereo analysis, they typically are divided into two categories:
- *Correspondence*: which elements of a frame correspond to which elements of the next frame?
	- As image sequences are sampled temporally at usually high rates, the spatial differences (disparities) between consecutive frames are, on average, much smaller than those of typical stereo pairs (and therefore *easier to match*).
	- Feature based methods can be made more effective by using *tracking techniques*, which exploit the past history of the motion of a feature to predict disparities in the next frame.
	- Due to generally small spatial and temporal differences between consecutive frames, the correspondence problem can be seen as the problem of *estimating the apparent motion of the image brightness pattern*, which is called *optical flow*.
	#figure(
		image("../figures/4/optical_flow.png")
	)
	We can use two strategies to solve the correspondence problem: 
	- *Differential methods* lead to *dense* measures, which means that they provide a motion vector for each pixel of the image. They use estimates of time derivatives and require closely sampled image sequences.
	- *Matching methods* lead to *sparse* measures, which means that they provide a motion vector only for a subset of pixels of the image. We will emphasize Kalman filtering as a technique to match and track efficiently sparse features over time.
- *Reconstruction*: given the correspondences (and possibly the intrinsics of the camera), what can we say about the motion and 3-D structure of the scene?
	- Unlike stereo, in motion the relative 3-D displacement between the viewing camera and the scene is not necessarily caused by a single 3-D rigid transformation.
	- Unlike correspondence, reconstruction is more difficult in motion than in stereo. Even in the presence of only one 3-D motion between the viewing camera and the scene, frame-by-frame recovery of motion and structure turns out to be *more sensitive to noise*. The reason is that the baseline between consecutive frames, regarded as a stereo pair, is very small. 
We now state the assumption under all the discussions of this chapter are made (in order to simplify the analysis of motion problems)
#proposition[Assumption of a single 3-D motion][
	There is only one, rigid, relative motion between the camera and the observed scene, and the illumination conditions do not change.
]
This assumption of single, rigid motion implies that the 3-D objects observed cannot move of different motions. 
#note[This assumption is violated, for example, by sequences of football matches, motorway traffic or busy streets, but satisfied by, say, the sequence of a building viewed by a moving observer. The assumption also rules out flexible (nonrigid) objects: deformable objects like clothes or moving human bodies are excluded.]
If the camera is looking at more than one moving object, or you simply cannot assume a moving camera in a static environment, a third subproblem must be added, the *segmentation* problem. This problem involves identifying the different moving objects in the scene and separating them from each other, in a sense of matching the regions of the image plane corresponding to each object.

#note[The main difficulty here is a chicken and egg problem: should we first solve the matching problem and then determine the regions corresponding to the different moving objects, or find the regions first, and then look for correspondences?]
== Motion field of rigid objects
#definition[Motion field][
	The motion field is 2-D vector field of velocities of the image points, induced by the relative motion between the viewing camera and the observed scene.
]
We can also think of it as the *projection of the 3-D velocity field of the image plane*.
In this section we will present the basics of theory and geometrical properties of the motion field.
We will work in the camera reference frame, ignoring the image reference frame and the pixelization.
=== Basics
Here we propose the notation that will be used onward.
Let $P=(X,Y,Z)^T$ be a 3-D point in the camera reference frame. 

The projection center is in the origin, the optical axis is the $Z$-axis, $f$ is the focal length. 

The image of a scene point $P$ is the point $p=f P/Z$.

As usual, the third coordinate of the image point is always $f$, so we just write $p=(x,y)^T$.

The relative motion between $P$ and the camera can be described as
$
V = -T - omega times P
$
where $T$ is the translational component of the motion (velocity vector), and $omega$ the angular velocity, finally $omega times P$ is the cross product of the angular velocity and the position vector $ omega times P = (omega_y Z - omega_z Y, omega_z X - omega_x Z, omega_x Y - omega_y X)^T $

The motion is rigid, $T$ and $omega$ are constant for any $P$
$
	V_x = -T_x - omega_y Z + omega_z Y \ V_y = -T_y - omega_z X + omega_x Z \ V_z = -T_z - omega_x Y + omega_y X
$
To obtain the relation between the velocity of $P$ in space and the corresponding velocity of $p$ on the image plane, we take the time derivative of both sides of the projection equation $p=f P/Z$ #footnote[The time derivative of a time varying vector is the 3D vector whose components are the time derivatives of the corresponding components of the original vector].
The motion field *v* is given by the *basic equation of the motion field*:
$ 
bold("v")= (d p)/(d t) = f d /(d t) (P/Z) = f (Z (d P)/(d t)-P (d Z)/(d t))/Z^2=  f (Z V - V_z P)/Z^2
$
Which can be rewritten as
$
v_x &= (T_z x - T_x f)/Z -omega_y f + omega_z y + (omega_x x y)/f  - (omega_y x^2)/f\ v_y &= (T_z y - T_y f)/Z + omega_x f - omega_z x -(omega_y x y)/f+ (-omega_x y^2)/f
$
#remark[
	The motion field is the sum of two components, one of which depends on the translation only, the other on the rotation only.
]
In particular:
$
v_x^T &= (T_z x - T_x f)/Z  quad quad quad v_x^omega = -omega_y f + omega_z y + (omega_x x y)/f  - (omega_y x^2)/f\ 

v_y^T &= (T_z y - T_y f)/Z  quad quad quad v_y^omega = omega_x f + omega_z x -(omega_y x y)/f+ (-omega_x y^2)/f
$
Since the component of the motion field among the optical axis is alway equal to zero, we can write the motion field as $bold("v") = (v_x,v_y)^T$.
Notice that in the rotation part of the motion field, the terms depending on the angular velocity $omega$ and depth $Z$ are decoupled. This gives us an important property 
#proposition[The part of the motion field that depends on angular velocity does not carry information about the depth of the scene.]
==== Comparison between stereo and motion
As we said before, stereo and motion pose similar computation problems, and one of these is correspondence.
Point displacements are represented by disparity maps in stereo, and by motion fields in motion.
How similar are these two representations?
#note[
	The key difference is that the motion field is a differential concept, stereo disparity is not. The motion field is based on velocity, and therefore on time derivatives.

	Consecutive frames must be as close as possible to guarantee good discrete approximations of the continuous time derivatives. In stereo, there is no such constraint on the two images, and the disparities can take, in principle, any value.
]
#remark[
	The spatial displacements of corresponding points between the images of a stereo pair (forming the stereo disparity map) are finite, and, in principle, unconstrained.
]
#remark[
	The spatial displacements of corresponding points between consecutive frames of a motion sequence (forming the motion field) are discrete approximations of time-varying derivatives, and must therefore be suitably small.
]
#note[
	The motion field coincides with the stereo disparity map only if spatial and temporal differences between frames are sufficiently small.
]
=== Pure translation
We now analyze the case in which the relative motion between the viewing camera and the scene has no rotational component.

Since $omega=0$, the motion field simplifies to:
$
u_x = (T_z x - T_x f)/Z \
u_y = (T_z y - T_y f)/Z
$<eq:simplified_motion_field>
We first consider the general case (i.e. $T_z != 0$). Let $p_0=(x_0, y_0)^T$ such that $x_0 = f T_x/T_z$ and $y_0 = f T_y/T_z$. Then, @eq:simplified_motion_field can be rewritten as
$
u_x = (x-x_0) T_z/Z \
u_y = (y-y_0) T_z/Z
$<eq:motion_field_pure_translation>
@eq:motion_field_pure_translation says that the motion field of a pure translation is radial. It consists of vectors radiating from a common origin ($p_0$), the *vanishing point* of the translation direction. In particular:
- if $T_z < 0$ the vectors point away from $p_0$, and $p_0$ is called the *focus of expansion* (see @fig:motion_field_types (a))
- if $T_z >0$ the motion field vectors point towards $p_0$, and it called the *focus of contraction* (see @fig:motion_field_types (b))
#let flow-panel(label-text, show-dot: true, arrows: ()) = {
  stack(
    dir: ttb,
    spacing: 8pt,
    cetz.canvas(length: 1cm, {
      import cetz.draw: *

      // Outer bounding frame
      rect((-2.2, -2.2), (2.2, 2.2), stroke: 0.7pt + black)

      // Center FOE / FOC square marker
      if show-dot {
        rect((-0.09, -0.09), (0.09, 0.09), fill: black, stroke: none)
      }

      // Motion vectors
      for (start, end) in arrows {
        line(
          start,
          end,
          stroke: 0.75pt + black,
          mark: (end: "stealth", fill: black, scale: 0.65),
        )
      }
    }),
    align(center)[(#label-text)],
  )
}

// Panel (a): Diverging from FOE
#let arrows-a = (
  ((-0.25,  0.25), (-1.9,  1.9)),
  ((-0.12,  0.30), (-0.65, 1.65)),
  (( 0.05,  0.32), ( 0.35, 2.05)),
  (( 0.18,  0.28), ( 0.60, 1.15)),
  (( 0.30,  0.25), ( 1.45, 1.55)),
  (( 0.35,  0.15), ( 1.95, 1.25)),
  (( 0.35,  0.05), ( 2.15, 0.45)),
  (( 0.25,  0.00), ( 1.25, 0.00)),
  (( 0.35, -0.10), ( 2.15, -0.55)),
  (( 0.30, -0.22), ( 1.45, -1.00)),
  (( 0.22, -0.30), ( 1.65, -1.65)),
  (( 0.12, -0.32), ( 0.90, -1.85)),
  (( 0.02, -0.32), ( 0.15, -2.05)),
  ((-0.10, -0.30), (-0.65, -1.45)),
  ((-0.22, -0.25), (-1.75, -1.55)),
  ((-0.30, -0.18), (-1.95, -1.05)),
  ((-0.35, -0.08), (-1.95, -0.45)),
  ((-0.32,  0.08), (-1.15,  0.25)),
  ((-0.35,  0.18), (-2.05,  0.75)),
)

// Panel (b): Converging to FOC
#let arrows-b = (
  ((-1.9,  1.9), (-0.25,  0.25)),
  ((-0.65, 1.65), (-0.12,  0.30)),
  (( 0.35, 2.05), ( 0.05,  0.32)),
  (( 0.60, 1.15), ( 0.18,  0.28)),
  (( 1.45, 1.55), ( 0.30,  0.25)),
  (( 1.95, 1.25), ( 0.35,  0.15)),
  (( 2.15, 0.45), ( 0.35,  0.05)),
  (( 1.25, 0.00), ( 0.25,  0.00)),
  (( 2.15, -0.55), ( 0.35, -0.10)),
  (( 1.45, -1.00), ( 0.30, -0.22)),
  (( 1.65, -1.65), ( 0.22, -0.30)),
  (( 0.90, -1.85), ( 0.12, -0.32)),
  (( 0.15, -2.05), ( 0.02, -0.32)),
  ((-0.65, -1.45), (-0.10, -0.30)),
  ((-1.75, -1.55), (-0.22, -0.25)),
  ((-1.95, -1.05), (-0.30, -0.18)),
  ((-1.95, -0.45), (-0.35, -0.08)),
  ((-1.15,  0.25), (-0.32,  0.08)),
  ((-2.05,  0.75), (-0.35,  0.18)),
)

// Panel (c): Parallel horizontal flow (varying depth / parallax)
#let arrows-c = (
  ((-0.45,  1.75), (-1.95,  1.75)),
  (( 0.65,  1.65), ( 0.15,  1.65)),
  (( 1.65,  1.85), ( 1.15,  1.85)),
  (( 2.05,  1.55), ( 1.20,  1.55)),
  ((-0.30,  1.20), (-1.55,  1.20)),
  ((-1.40,  0.80), (-1.95,  0.80)),
  ((-0.25,  0.60), (-1.15,  0.60)),
  (( 1.85,  0.75), ( 0.95,  0.75)),
  (( 1.60,  0.40), ( 0.45,  0.40)),
  (( 0.20,  0.05), (-0.65,  0.05)),
  (( 0.85, -0.15), ( 0.25, -0.15)),
  ((-0.85, -0.15), (-1.30, -0.15)),
  ((-1.35, -0.50), (-1.80, -0.50)),
  (( 0.15, -0.60), (-0.85, -0.60)),
  (( 1.45, -0.50), ( 0.95, -0.50)),
  (( 1.85, -0.95), ( 0.45, -0.95)),
  (( 1.10, -1.25), ( 0.15, -1.25)),
  (( 0.15, -1.65), (-1.15, -1.65)),
  ((-1.15, -1.85), (-1.65, -1.85)),
  (( 1.95, -1.95), ( 0.70, -1.95)),
)
#figure(
grid(
  columns: 3,
  column-gutter: 10pt,
  flow-panel("a", arrows: arrows-a),
  flow-panel("b", arrows: arrows-b),
  flow-panel("c", show-dot: false, arrows: arrows-c),
),caption:"The three types of motion field generated by translational motion. The filled square marks the instantaneous epipole.")<fig:motion_field_types>
The length of *v*=*v*$(p)$ is proportional to the distance between $p$ and $p_0$, and inversely proportional to the depth $Z$ of the scene point $P$ corresponding to $p$.
#remark[
	Notice that $p_0$ retains its significance and many of its properties even in the presence of a rotational component of 3-D motion.
]
If $T_z = 0$, all the motion field vectors are parallel (@fig:motion_field_types (c)) to each other, and their length is inversely proportional to the depth $Z$ of the scene point $P$ corresponding to $p$.
#remark[
	In homogeneous coordinates, there would be no need to distinguish between the two cases $T_z != 0$ and $T_z = 0$: For all possible values of $T_z$, including $T_z = 0$, $p_0$ is the vanishing point of the direction in 3-D space of the translation vector $T$, and the 3-D line through the center of projection and $p_0$ is parallel to $T$.
]
== Optical flow
We now move to the problem of estimating the motion field from image sequences, that is, from the spatial and temporal variations of the image brightness.
In order to do this, we must model the link between brightness variations and motion field. By doing so, we will be able to define the fundamental equation of motion analysis, the *image brightness constancy equation*.

We also want to analyze the power and validity of this equation. For simplicity, we will assume that the image brightness is continuous and differentiable as many times as needed, and that the motion field is continuous and differentiable as many times as needed.
=== The Image Brightness Constancy Equation
Under most circumstances, the apparent brightness of moving objects remains constant. Image irradiance is proportional to the scene radiance in the direction of the optical axis of the camera. If we assume that the proportionality factor is the same across the entire image plane, the costancy of the apparent brightness of the observed scene can be written as the stationarity of the image brightness $E$ over time: 
$
(d E)/(d t) = 0
$
Where $E$ is a function of both the spatial coordinates of the image plane, $x$ and $y$, and of time $t$, $E=E(x,y,t)$. 
#definition[$(d E)/(d t)$ *Lagrangian / Object-Tracking View*][

	The total derivative $(d E)/(d t)$ measures the rate of change of brightness of a specific physical point on a moving object as you follow it through the image plane.

	Because the physical point moves across the image sensor over time, its image coordinates are functions of time. We assume that the brightness of the physical point remains constant as it moves, which means $E(x,y,t)$ is constant over time, therefore $(d E)/(d t) = 0$.
]


#remark[Since $x$ and $y$ are function of $t$, the #underline[total] derivative of the above equation should not be confused with the partial derivative $(partial E)/(partial t)$.]

#definition[$(partial E)/(partial t)$ *Eulerian / Fixed-Point View*][

	The partial derivative $(partial E)/(partial t)$ measures the rate of change of brightness at a single, stationary pixel $(x_0, y_0)$ over time. 
	
	The spatial coordinates $x$ and $y$ are treated as fixed constants. In this case, we are staring at one specific spot on the camera sensor and watching the intensity value fluctuate as objects pass across it.

	Even if a moving object's surface brightness never changes, a stationary pixel will see a dark background at $t_1$ and a bright object at $t_2$. Thus, $(partial E)/(partial t)$ is generally non-zero whenever edges or textures move across the frame.
]

Via the chain rule of differentiation, the total temporal derivative is:
$ 
(d E(x(t), y(t), t))/(d t)= underbrace((partial E)/(partial x) (d x)/(d t) + (partial E)/(partial y) (d y)/(d t),"Change due to spatial motion") + underbrace((partial E)/(partial t),"Change at fixed pixel")=0
$
#remark[
Please note that:
- The partial spatial derivatives of the image brightness, $(partial E)/(partial x)$ and $(partial E)/(partial y)$, are simply the components of the spatial image gradient, $gradient E$.
- The temporal derivatives, $(d x)/(d t)$ and $(d y)/(d t)$, the components of the motion field *v*.]

By knowing this, we can rewrite the above equation as:
#definition[*Image Brightness Constancy Equation*][

	Given the image brightness $E(x,y,t)$ and the motion field *v*, the image brightness constancy equation is:
	$
	(gradient E)^T bold("v") + E_t = 0
	$<eq:brightness_constancy_equation>
	Where $E_t = (partial E)/(partial t)$ is the temporal derivative of the image brightness.
]
=== The aperture problem
We ask ourselves how much of the motion field can be determined using @eq:brightness_constancy_equation. The answer is that *only* the component in the direction of the spatial image gradient #footnote[sometimes also called the *normal component*, because the spatial image gradient is normal to the spatial direction along which image intensity remains constant], $v_n$ can be.
We can also see this analytically by isolating the measurable quantities in @eq:brightness_constancy_equation:
$
- E/ norm(gradient E) = ((gradient E)^T bold("v"))/ norm(gradient E) = v_n
$
#proposition[The aperture problem][
	The component of the motion field in the direction orthogonal to the spatial image gradient is not constrained by the image brightness constancy equation.
]
#figure(
  cetz.canvas({
	import cetz.draw: *
    // Geometry constants
    let r = 0.65         // Aperture radius
    let theta = -68deg   // Line angle (pointing down-right)
    let dx = 0.42        // Normal shift between frames
    let dy_slide = 0.72  // Positive slide along tangent (down-right)

    // Normal unit vector (perpendicular, pointing up-right)
    let nx = calc.cos(theta + 90deg)
    let ny = calc.sin(theta + 90deg)

    // Tangent unit vector (parallel, pointing down-right)
    let tx = calc.cos(theta)
    let ty = calc.sin(theta)

    // Helper: draw chord inside circle of radius r at signed normal offset `d`
    let draw-chord(cx, cy, d, style) = {
      let half-len = calc.sqrt(r * r - d * d)
      let mx = cx + d * nx
      let my = cy + d * ny
      line(
        (mx - half-len * tx, my - half-len * ty),
        (mx + half-len * tx, my + half-len * ty),
        stroke: style,
      )
    }

    // ==========================================
    // Panel (a): Perceived normal velocity v_n
    // ==========================================
    group(name: "panel-a", {
      let cx = 2.0
      let cy = 2.2

      // Grey background box & white aperture
      rect((0, 0), (4, 4), fill: luma(215), stroke: none)
      circle((cx, cy), radius: r, fill: white, stroke: none)

      // Exact chords clipped to the aperture circle
      draw-chord(cx, cy, -0.5 * dx, 2.5pt + black)
      draw-chord(cx, cy, 0.5 * dx, 2.5pt + luma(145))

      // Aperture border cleanly on top
      circle((cx, cy), radius: r, fill: none, stroke: 1.2pt + black)

      // Velocity arrow v_n (normal to the line)
      let a-start = (cx - 0.55, cy - 1.25)
      let a-end = (a-start.at(0) + 1.3 * nx, a-start.at(1) + 1.3 * ny)
      line(a-start, a-end, stroke: 1.3pt + black, mark: (end: "stealth", fill: black, scale: 0.8))
      content(
        ((a-start.at(0) + a-end.at(0)) / 2 + 0.12, (a-start.at(1) + a-end.at(1)) / 2 - 0.25),
        $bold(v)_n$,
      )

      // Subcaption (a)
      content((cx, -0.35), [(a)])
    })

    // ==========================================
    // Panel (b): True velocity v
    // ==========================================
    group(name: "panel-b", {
      let ox = 4.6
      let cx = ox + 2.0
      let cy = 2.2

      // Grey background box & aperture circle
      rect((ox, 0), (ox + 4, 4), fill: luma(215), stroke: none)
      circle((cx, cy), radius: r, fill: white, stroke: 1.2pt + black)

      // Line centers: frame 1 (black) and frame 2 (grey, shifted normal + tangent)
      let p1 = (cx - 0.5 * dx * nx, cy - 0.5 * dx * ny)
      let p2 = (
        cx + 0.5 * dx * nx + dy_slide * tx,
        cy + 0.5 * dx * ny + dy_slide * ty,
      )

      // Frame 1 (black)
      line(
        (p1.at(0) - 1.85 * tx, p1.at(1) - 1.85 * ty),
        (p1.at(0) + 1.15 * tx, p1.at(1) + 1.15 * ty),
        stroke: (paint: black, thickness: 2.5pt, cap: "round"),
      )

      // Frame 2 (grey, shifted down-right)
      line(
        (p2.at(0) - 1.85 * tx, p2.at(1) - 1.85 * ty),
        (p2.at(0) + 1.15 * tx, p2.at(1) + 1.15 * ty),
        stroke: (paint: luma(145), thickness: 2.5pt, cap: "round"),
      )

      // True velocity vector v = v_n + v_t (pointing down-right below the black line)
      let vx = dx * nx + dy_slide * tx
      let vy = dx * ny + dy_slide * ty
      let v-len = calc.sqrt(vx * vx + vy * vy)
      let ux = vx / v-len
      let uy = vy / v-len

      let b-start = (p1.at(0) + 1.25 * tx, p1.at(1) + 1.25 * ty - 0.1)
      let b-end = (b-start.at(0) + 1.15 * ux, b-start.at(1) + 1.15 * uy)
      line(b-start, b-end, stroke: 1.3pt + black, mark: (end: "stealth", fill: black, scale: 0.8))
      content(
        ((b-start.at(0) + b-end.at(0)) / 2 - 0.28, (b-start.at(1) + b-end.at(1)) / 2 - 0.15),
        $bold(v)$,
      )

      // Subcaption (b)
      content((cx, -0.35), [(b)])
    })
  }),
  caption: [
    The aperture problem: the black and grey lines show two positions of the same image line in two consecutive frames. The image velocity perceived in (a) through the small aperture, $bold(v)_n$, is only the component parallel to the image gradient of the true image velocity, $bold(v)$, revealed in (b).
  ],
)<fig:aperture_problem>
The aperture problem can be visualized as follows. Imagine to observe a thin, black rectangle moving against a white background through a small aperture. “Small” means that the corners of the rectangle are not visible through the aperture (@fig:aperture_problem (a)), the small aperture simulates the narrow support of a differential method. Clearly, there are many, actually infinite, motions of the rectangle compatible with what you see through the aperture (@fig:aperture_problem (b)). The visual information available is only sufficient to determine the velocity in the direction orthogonal to the visible side of the rectangle; the velocity in the parallel direction cannot be estimated.
#remark[
	Notice that the parallel between @eq:brightness_constancy_equation and @fig:aperture_problem is not perfect.
	
	@eq:brightness_constancy_equation relates the image gradient and the motion field at the _same_ image point, thereby establishing a constraint on an infinitely small spatial support, instead, @fig:aperture_problem describes a state over a small but finite spatial region. This suggests that a possible strategy to solve the aperture problem is to *look at the spatial and temporal variations of the image brightness over a neighborhood of each image point*.
]
=== Validity of the image brightness constancy equation: optical flow
How well does @eq:brightness_constancy_equation estimate the normal component of the motion field? 
Look at $Delta v$ between the real value and the estimated one.
In order to do this, we need to introduce a model of image formation, accounting for the reflectance of the surfaces and  the illumination of the scene.

In order to do this, we restrict the problem to the case of Lambertian surfaces#footnote[Lambertian surfaces are idealized surfaces that reflect light equally in all directions. The apparent brightness of a Lambertian surface is independent of the viewing direction, and depends only on the angle between the surface normal and the direction of illumination.], which we call $S$.
This surface is illuminated by a pointwise light source infinitely far away from the camera. therefore, ignoring photometric distortion, we can write the image brightness $E$ as:
$ 
E = rho I^T n
$
where $rho$ is the albedo of the surface #footnote[The albedo of a surface is the ratio between the amount of light reflected by the surface and the amount of light incident on it.], $I$ is the direction and intensity of illumination, and $n$ is the unit normal to $S$ at $P$.

Let us compute the total temporal derivative of both sides of the above equation.
The only quantity that depends on time on the right hand side is the normal to the surface.
If the surface is moving relative to the camera with translational velocity $T$ and angular velocity $omega$, the orientation of the normal vector $n$ will change according to
$
(d n)/(d t) = -omega times n
$
where $times$ is the vector cross product. Therefore, we have
$
Delta E^T bold("v") + E_t = rho I^T (omega times n)
$
then
$
|Delta v| = rho (|I^T (omega times n)|)/norm(gradient E)
$
We conclude that, even under the simplifying assumption of Lambertian reflectance, the image brightness constancy equation yields the true normal component of the motion field (that is, $|Delta v|$ is identically $0$ for every possible surface) only for
- purely translational motion 
- any rigid motion such that the illumination direction is parallel to the angular velocity
When other factors are equal, the difference $Delta v$ decreases as the magnitude of the spatial gradient increases
#remark[
	Points with high spatial image gradient are the locations at which the motion field can be best estimated by the image brightness constancy equation.
]
In general, $|Delta v|$ is unlikely to be identically zero.
#remark[
	The apparent motion of the image brightness is almost always different from the motion field.
	#figure(
		cetz.canvas(length: 1cm, {
  import cetz.draw: *

  let mf-color = rgb("#0055cc") // Blue: Motion Field
  let of-color = rgb("#d9381e") // Red: Optical Flow

  // =========================================================================
  // CASE A: BARBER'S POLE (Rotating Cylinder)
  // =========================================================================
  group(name: "barber", {
    let x0 = 0.8
    let x1 = 2.8
    let y0 = 1.0
    let y1 = 4.4
    let mid-x = (x0 + x1) / 2

    // Cylinder body
    rect((x0, y0), (x1, y1), fill: white, stroke: 1.2pt + black)

    // Helical stripes
    for sy in (1.1, 2.1, 3.1) {
      line(
        (x0, sy), (x1, sy + 0.8), (x1, sy + 1.2), (x0, sy + 0.4),
        close: true, fill: luma(220), stroke: 0.6pt + luma(140)
      )
    }
    rect((x0, y0), (x1, y1), stroke: 1.2pt + black)

    // Rotation axis & angular velocity arrow
    line((mid-x, y0 - 0.35), (mid-x, y1 + 0.6), stroke: (dash: "dashed", paint: luma(100), thickness: 0.8pt))
    arc((mid-x - 0.45, y1 + 0.35), start: 190deg, stop: 350deg, radius: (0.45, 0.14), mark: (end: ">", size: 0.15), stroke: 1pt + black)
    content((mid-x + 0.65, y1 + 0.38), $omega$)

    // Motion Field vectors (horizontal)
    for y in (1.7, 2.7, 3.7) {
      line((mid-x, y), (mid-x + 0.85, y), stroke: 1.5pt + mf-color, mark: (end: ">", fill: mf-color, size: 0.16))
    }

    // Optical Flow vectors (vertical / apparent upward motion)
    for y in (1.7, 2.7, 3.7) {
      line((mid-x, y), (mid-x, y + 0.75), stroke: 1.5pt + of-color, mark: (end: ">", fill: of-color, size: 0.16))
    }

    // Side callouts
    content((3.1, 3.55), anchor: "west", box(width: 4.5cm, align(left)[
      #text(fill: mf-color, weight: "bold")[Motion Field: $bold(v)_m != bold(0)$] \
      #text(fill: luma(60))[(horizontal physical motion)]
    ]))

    content((3.1, 2.0), anchor: "west", box(width: 4.5cm, align(left)[
      #text(fill: of-color, weight: "bold")[Optical Flow: $bold(v)_"of" != bold(0)$] \
      #text(fill: luma(60))[(apparent upward motion)]
    ]))

    // Bottom explanation box (anchored top-left so text never overflows top edge)
    rect((0.3, -2.0), (7.6, 0.25), radius: 4pt, fill: luma(248), stroke: 0.7pt + luma(180))
    content((0.5, 0.05), anchor: "north-west", box(width: 6.9cm, align(left)[
      #set par(leading: 0.65em)
      - Points rotate horizontally ($bold(v)_m$ horizontal)
      - Aperture effect yields upward flow ($bold(v)_"of"$ vertical)
      - *Result:* $bold(v)_m != bold(v)_"of"$
    ]))
  })

  // Vertical divider
  line((7.9, -2.1), (7.9, 5.1), stroke: (paint: luma(200), thickness: 0.8pt))

  // =========================================================================
  // CASE B: UNIFORM ROTATING SPHERE
  // =========================================================================
  group(name: "sphere", {
    let cx = 11.2
    let cy = 2.7
    let r = 1.45

    // Fixed light source (shifted slightly left so it doesn't touch sphere edge)
    let lx = 8.85
    let ly = 4.25
    circle((lx, ly), radius: 0.18, fill: rgb("#ffcc00"), stroke: 0.8pt + orange)
    for ang in (0deg, 45deg, -45deg, -90deg, 90deg, 135deg, -135deg, 180deg) {
      line(
        (lx + 0.24 * calc.cos(ang), ly + 0.24 * calc.sin(ang)),
        (lx + 0.36 * calc.cos(ang), ly + 0.36 * calc.sin(ang)),
        stroke: 0.8pt + orange
      )
    }
    content((lx, ly - 0.75), align(center, text(fill: luma(60))[Fixed light\ source]))

    // Sphere with stationary shading
    circle(
      (cx, cy), radius: r,
      fill: gradient.radial(white, luma(220), luma(110), focal-center: (32%, 30%), center: (45%, 45%)),
      stroke: 1.2pt + black
    )

    // Rotation axis & angular velocity arrow
    line((cx, cy - r - 0.35), (cx, cy + r + 0.6), stroke: (dash: "dashed", paint: luma(100), thickness: 0.8pt))
    arc((cx - 0.45, cy + r + 0.35), start: 190deg, stop: 350deg, radius: (0.45, 0.14), mark: (end: ">", size: 0.15), stroke: 1pt + black)
    content((cx + 0.65, cy + r + 0.38), $omega$)

    // Motion Field vectors
    for (dy, len) in ((-0.75, 0.65), (0.0, 0.9), (0.75, 0.65)) {
      line((cx, cy + dy), (cx + len, cy + dy), stroke: 1.5pt + mf-color, mark: (end: ">", fill: mf-color, size: 0.16))
    }

    // Zero Optical Flow point
    circle((cx - 0.55, cy + 0.35), radius: 0.07, fill: of-color, stroke: none)
    content((cx - 0.55, cy + 0.72), text(fill: of-color, weight: "bold")[$bold(v)_"of" = bold(0)$])

    // Side callouts
    content((12.9, 3.55), anchor: "west", box(width: 4.3cm, align(left)[
      #text(fill: mf-color, weight: "bold")[Motion Field: $bold(v)_m != bold(0)$] \
      #text(fill: luma(60))[(actual physical rotation)]
    ]))

    content((12.9, 2.0), anchor: "west", box(width: 4.3cm, align(left)[
      #text(fill: of-color, weight: "bold")[Optical Flow: $bold(v)_"of" = bold(0)$] \
      #text(fill: luma(60))[(static brightness, $partial I \/ partial t = 0$)]
    ]))

    // Bottom explanation box
    rect((8.2, -2.0), (17.2, 0.25), radius: 4pt, fill: luma(248), stroke: 0.7pt + luma(180))
    content((8.4, 0.05), anchor: "north-west", box(width: 8.6cm, align(left)[
      #set par(leading: 0.65em)
      - Every surface point rotates ($bold(v)_m != bold(0)$)
      - Image irradiance stays static under fixed light ($partial I \/ partial t = 0$)
      - *Result:* $bold(v)_"of" = bold(0)$, yet $bold(v)_m != bold(0)$
    ]))
  })

  // =========================================================================
  // MULTI-LINE BOTTOM LEGEND
  // =========================================================================
  rect((0.3, -3.75), (17.2, -2.35), radius: 4pt, fill: luma(245), stroke: 0.7pt + luma(180))

  // Line 1: Motion Field
  line((0.7, -2.75), (1.45, -2.75), stroke: 1.5pt + mf-color, mark: (end: ">", fill: mf-color, size: 0.16))
  content((1.7, -2.75), anchor: "west")[*Motion Field* ($bold(v)_m$): 2D projection of 3D physical velocity]

  // Line 2: Optical Flow
  line((0.7, -3.28), (1.45, -3.28), stroke: 1.5pt + of-color, mark: (end: ">", fill: of-color, size: 0.16))
  content((1.7, -3.28), anchor: "west")[*Optical Flow* ($bold(v)_"of"$): apparent motion of image brightness $I(x,y,t)$]

})
	)
]
For this reason, we call the apparent motion an *optical flow*, and refer to to the techniques that estimate the motion field from the image brightness constancy equation as *optical flow techniques*.
=== Conclusions
We are now ready to give a more precise definition of optical flow.
#definition[Optical flow][
	The optical flow is a vector field subject to the constraint expressed in @eq:brightness_constancy_equation, and loosely defined as the *apparent motion* of the image brightness pattern.
]
The optical flow is the approximation of the motion field which can be computed from time-varying image sequences. Under the simplifying assumptions of
- Lambertian surfaces
- pointwise light source infinitely far away from the camera
- no photometric distortion
the *error of the approximation* of this approximation is
- *small* at points with high spatial gradient
- *exactly zero* only for transitional motion or for any rigid motion such that the illumination direction is parallel to the angular velocity.
== Motion field estimation
The estimation of the motion field is a useful starting point for the solution of many motion problems.
The many techniques devised by the computer vision community can be
roughly divided into two major classes:
- *differential techniques*:
	- based on the spatial and temporal variations of the image brightness at all pixels
	- can be regarded as methods for computing optical flow
- *matching techniques*:
	- estimate the disparity of special image points (features) between frames.
=== Differential techniques
Some techniques require solving a system of partial differential equations, others the computation of second and higher-order derivatives of the image brightness, other least-squares estimates of the parameters characterizing the optical flow.
Methods in the latter class have at least two advantages over the first two:
- They are *not iterative*, and therefore genuinely local, and less biased than iterative methods by possible discontinuities of the motion field.
- The do not involve derivatives of order higher than one, therefore they are less sensitive to noise than methods requiring higher-order derivatives.
Here we describe a differential technique  that gives good results in practice.
The basic assumption is that the motion field is well approximated by a *constant* vector field, *v*, within any small region of the image plane.

We first need to make two assumptions:
#proposition[Assumptions for differential techniques][
1. The image brightness constancy equation yields a good approximation of the normal component of the motion field.
2. The motion field is well approximated by a constant vector field within any small patch of the image plane.]
Given assumption 1, for each point $p_i$ within a small #footnote[A tipical size of "small patch" is $5 times 5$.] $N times N$ patch $Q$ we can write
$ (gradient E)^T bold("v") + E_t = 0 $
where the spatial and temporal derivatives of the image brightness are computed at $p_1,dots,p_(N^2)$. 
Therefore, the optical flow can be estimated within $Q$ as the constant vector $overline(bold("v"))$ that minimizes the sum of squared errors:
$
Psi[bold("v")] = sum_(p_i in Q) [(gradient E)^T bold("v") + E_t]^2
$
The solution to this least squares problem can be found by solving the linear system
$
A^T A bold("v") = A^T b
$<eq:least_squares_system>
The $i$-th row of $A in mat_(N^2 times 2)$ is the spatial image gradient at $p_i$:
$
A = vec( gradient E(p_1),dots.v, gradient E(p_(N^2)) )
$<eq:matrix_A>
and $b$ is the $N^2$-dimensional vector of partial temporal derivatives of the image brightness at $p_i$ after a sign change:
$
b = -vec( E_t(p_1),dots,E_t (p_(N^2)))
$<eq:matrix_b>
The least squares solution of the system of @eq:least_squares_system is given by
$
overline(bold("v")) = (A^T A)^(-1) A^T b
$<eq:least_squares_solution>
where $overline(bold("v"))$ is the estimated motion field (optical flow) at the center of patch $Q$; by repeating this process for each image point we obtain a dense optical flow.
#figure(
pseudocode-list()[
*ALGORITHM_CONSTANT_FLOW*
+ *Input*: time-varying image sequence of $n$ images $E_1, E_2, dots, E_n$.
+ Let $Q$ be a square region of $N times N$ pixels.
+ $forall E_i in {E_1, E_2, dots, E_n}$
	+ filter $E_i$ with a Gaussian filter with standard deviation $sigma_s$ (tipically $sigma_s = 1.5$ pixels) along each spatial dimension
+ $forall E_i in {E_1, E_2, dots, E_n}$
	+ filter $E_i$ with a Gaussian filter with standard deviation $sigma_t$ (tipically $sigma_t = 1.5$ frames) along the temporal dimension
	+ leave out the first and last $k$ frames of the sequence if the size of the temporal filter is $2k+1$ frames
+ $forall$ pixels in each image
	+ consider the $N times N$ patch $Q$ centered at the pixel 
	+ compute matrix $A$ and vector $b$ using @eq:matrix_A and @eq:matrix_b
	+ compute the optical flow using @eq:least_squares_solution
+ *Output*: dense optical flow field $overline(bold("v"))$
],kind:"algorithm"
)<alg:constant_flow>
#remark[
The purpose of spatial filtering is to attenuate noise in the estimation of the spatial image gradient; temporal filtering prevents aliasing in the time domain. For the implementation of the temporal filtering, imagine to stack the images one on top of the other, and filter sequences of pixels having the same coordinates. Note that the size of the temporal filter is linked to the maximum speed that can be “measured” by the algorithm.
]
We can improve the algorithm proposed in @alg:constant_flow by making an observation. 
#remark[The error made by approximating the emotion field at $p$ with its estimate at the center of a patch increases with the distance of $p$ from the center itself.]
This suggests that we can weight the contribution of each pixel in the patch to the least squares problem according to its distance from the center of the patch. This leads to a weighted least squares formulation, where pixels closer to the center have a higher influence on the estimated motion field.
If $W$ is the weight matrix, the solution $overline(bold("v"))_w$ is given by $
overline(bold("v"))_w = (A^T W^2 A)^(-1) A^T W^2 b
$
==== Final remarks
1. Please note that
	$ A^T  A = mat(sum E^2_x, sum E_x E_y; sum E_x E_y, sum E^2_y)
	 $<eq:matrix_A_transpose_A>
	computed over an image region $Q$, is singular if and only if all the spatial gradients in $Q$ are null or parallel.

	In this case the aperture problem cannot be solved, and the only
	possibility is to pick the solution of minimum norm, that is, the normal flow.

2. Notice that *CONSTANT_FLOW* gives good results because the spatial structure of the motion field of a rigid motion is well described by a low-degree polynomial in the image coordinates. 
  
	For this reason, the assumption of local constancy of the motion field over small image patches is quite effective.
=== Feature based techniques
The second class of methods for estimating the motion field is formed by so-called matching techniques, which estimate the motion field at feature points only. The result is a sparse motion field. We start with a two-frame analysis (finding feature disparities between consecutive frames), then illustrate how tracking the motion of a feature across a long image sequence can improve the robustness of frame-to-frame matching.
==== Two-frame methods: Feature matching
If motion analysis is restricted to two consecutive frames, the same matching methods can be used for stereo and motion.
The point-matching method we describe is reminiscent of the CONSTANT_FLOW algorithm described in @alg:constant_flow, there, we looked at the matrix $A^T A$ of @eq:matrix_A_transpose_A, computed over small, square image regions and the features were
the centers of those regions for which the smallest eigenvalue of $A^T A$ was larger than a threshold.
The idea of our matching method is simple: compute the displacement of such feature points by iterating algorithm CONSTANT_FLOW.
1. the uniform displacement of the square region $Q$ is estimated through CONSTANT_FLOW, and added to the current displacement estimate (initially set to 0)
2. the patch $Q$ is warped according to the estimated flow. This means that $Q$ is displaced according to the estimated flow, and the resulting patch, $Q'$, is resampled in the pixel grid of frame $I_2$. If the estimated flow equals $(v_x, v_y)$, the gray value at pixel $(i, j)$ of $Q'$ can be obtained from the gray values of the pixels of $Q$ close to $(i - v_y, j - v_x)$.
3. the first and second steps are iterated until a stopping criterion is met.

#figure(
pseudocode-list()[*ALGORITHM_FEATURE_POINT_MATCHING* 
+ *Input*: two frames $I_1$ and $I_2$, corresponding feature points in both frames, and a fixed positive threshold $tau$.
+ Let $Q_1$, $Q_2$, and $Q'$ be $N times N$ image regions, and let $bold(d)$ be the unknown displacement of a feature point $bold(p)$, around which $Q_1$ is centered.
+ *For each feature point* $bold(p)$:
	+ Set $bold(d) = 0$ and center $Q_1$ on $bold(p)$.
	+ Estimate the displacement $bold(d)_0$ of $bold(p)$, the center of $Q_1$, using @eq:least_squares_solution.
	+ Update $bold(d) = bold(d) + bold(d)_0$.
	+ *Warp* $Q_1$ according to $bold(d)_0$ to obtain $Q'$. 
	+ *Compute* $S$, the sum of squared differences (SSD) between $Q'$ and the corresponding patch $Q_2$ in $I_2$.
	+ If $S > tau$, set $Q_1 = Q'$ and repeat from step 2; otherwise, exit.
+ *Output*: an estimate of $bold(d)$ for each feature point.
],kind:"algorithm"
)<alg:feature_point_matching>
#remark[
	In the smoothing stage and the warping stage you should consider a region larger than $Q_1$, this lets you iterate the procedure without introducing boundary effects.
]
==== Multiple-Frame Methods: Feature Tracking
As we assume to analyze long image sequences, not just pairs of frames, we can improve on two-frame feature matching.
We start with an intuitive fact: if the motion of the observed scene is continuous, as it nearly always is, we should be able to make predictions on the motion of the image points, at any instant, on the basis of their previous trajectories. In other words, we expect the motion of image points to be continuous, and therefore predictable, in most cases: we should be able to use the disparities computed between frames $I_1$ and $I_2$, $I_2$ and $I_3$, and so on, to make predictions on the disparities between $I_1$ and $I_2$, before observing frame $I_2$.
#definition[Feature Tracking][
	Feature tracking is the problem of matching features from frame to frame in long sequences of images.
]
We approach tracking in the general framework of optimal estimation theory; our solution is the *Kalman filter* (refer to @sec:kalman_filter).
With the kalman filter, we can estimate the position and uncertainty of a moving feature point in the next frame,
that is, where to look for the feature, and how large a region should be searched in the next frame, around the predicted position, to be sure to find the feature within a certain
confidence.


A new frame of the image sequence is
acquired and processed at each instant, $t_k = t_0 + k$, where $k$ is a natural number.
The sampling interval is assumed $1$ for simplicity, and, more importantly, small enough to consider the motion of feature points from frame to frame linear.
We consider only one feature point, $p_k = (x_k, y_k)$,
in the frame acquired at instant $t_k$, moving with velocity $bold("v")_k = vec(v_(x,k), v_(y,k))$.
We describe he motion on the image plane with the state vector $x_k = vec(x_k, y_k, v_(x,k), v_(y,k))$.
Assuming a sufficiently small sampling
interval (and therefore constant feature velocity between frames), we write the system model of the linear Kalman filter as
$
p_k &= p_(k-1) + bold("v")_(k-1) + xi_(k-1)\ bold("v")_k &= bold("v")_(k-1) + eta_(k-1)
$
where $xi_(k-1)$ and $eta_(k-1)$ are zero-mean, white, Gaussian random processes modelling the system noise. In terms of the state vector $x_k$:
$
	x_k = Phi_(k-1) x_(k-1) + w_(k-1)\
	Phi_(k-1) = mat(1, 0, 1, 0; 0, 1, 0, 1; 0, 0, 1, 0; 0, 0, 0, 1) quad w_(k-1) = vec(xi_(k-1), eta_(k-1))
$
As to measurements, we assume that a fast feature extractor estimates $z_k$, the position of the feature point $p_k$, at every frame of a sequence. Therefore, the measurement model of the Kalman filter becomes
$
z_k= mat(1, 0, 0, 0; 0, 1, 0, 0) vec(p_k, bold("v")_k) + mu_k
$
with $mu_k$ a zero-mean, white, Gaussian random processes modelling the measurement
noise.


The uncertainty of the state estimation allows the feature detector to dimension automatically the image region to be searched to find the feature point in the next frame. The search region is centered on the best position estimate, and is larger the larger the uncertainty. The elements of the state covariance matrix are usually initialized to very large values; in a well-designed filter, they decrease and reach a steady state rapidly, thereby restricting the search region of an image feature within a few frames.

Kalman filtering is based on the knowledge of the following:
- the system model and the corresponding noise covariance matrix, $Q_k$
- the measurement model and the corresponding noise covariance matrix, $R_k$
- the initial state estimate, $hat(x)_0$, and the corresponding covariance matrix, $P_0$
Usually many of these are unknown
=== Missing information and Data association
#note[In the presence of several image features and multiple measurements, which observed measurements should be associated with which feature?]
- *Missing information*
  Fortunately, this problem is not as bad as you could expect. The system model is usually unknown, but is assumed linear if the time sampling is fast enough. The measurement model is available, as we assume that feature positions are computed at each frame. A really critical parameter, instead, is the relative weight of model prediction and measurements expressed by the filter’s gain, $K_k$.

  From the equation of $K_k$, we see that the gain depends on the covariance matrices of system and measurement noise. In particular, 
  - if the entries of $R_k$ are much smaller than those of $Q_k$ (that is, the system model is much noisier, and therefore more uncertain, than the measurements), the Kalman filter ignores the prediction of the system model and relies almost entirely on measurements.
  - Conversely, if the entries of $Q_k$ are much smaller than the entries of $R_k$ (that is, the measurements are much more uncertain than the prediction), the filter ignores the measurements and relies almost entirely on the prediction of the system model.
	Clearly, one aims at a balanced situation to achieve the greatest benefit from the integration of measurements and prediction. To achieve a balance, one can estimate $R_k$ on the basis of the information available on the measuring 	process, then scale the entries of $Q_k$, making them comparable with those of $R_k$
- *Data association*
  
  This is a nontrivial problem in general, as there may be many features to be tracked. Here, we just consider briefly the case of _low clutter_ and _multiple but noninterfering targets_. 
	- _Low clutter_: Low clutter means that the likelihood of noisy features at each frame (e.g., false features, features appearing for one frame only) is low. 
	- _Noninterfering targets_: Noninterfering targets means that feature paths do not intersect. In this case, the technique known as nearest neighbor data association (NNDA) is the most effective. NNDA just selects the measurement associated with the updated state nearest to the predicted state. It is good practice to measure the distance between states by means of the inverse of the state covariance matrix.
		#let cross(pos, size: 0.08, stroke: 0.6pt + black) = {
		cetz.draw.line((pos.at(0) - size, pos.at(1)), (pos.at(0) + size, pos.at(1)), stroke: stroke)
		cetz.draw.line((pos.at(0), pos.at(1) - size), (pos.at(0), pos.at(1) + size), stroke: stroke)
	}

	#let dot(pos, radius: 0.045, fill: black) = {
		cetz.draw.circle(pos, radius: radius, fill: fill, stroke: none)
	}

	#let panel-a = cetz.canvas(length: 1cm, {
		import cetz.draw: *

		// Bounding box
		rect((0, 0), (5.0, 3.8), stroke: 0.7pt + black)

		// Ellipse 1 (horizontal)
		let p1 = (1.8, 3.05)
		let m1 = (0.85, 3.12)
		circle(p1, radius: (1.4, 0.42), stroke: 0.6pt + black)
		dot(p1)
		content((p1.at(0) + 0.12, p1.at(1)), [$bold(p)_1$], anchor: "west")
		cross(m1)
		content((m1.at(0) + 0.06, m1.at(1) - 0.04), [$bold(m)_1$], anchor: "north-west")

		// Ellipse 2 (vertical)
		let p2 = (3.65, 1.5)
		let m2 = (3.55, 2.15)
		circle(p2, radius: (1.0, 1.25), stroke: 0.6pt + black)
		dot(p2)
		content((p2.at(0) + 0.12, p2.at(1) - 0.06), [$bold(p)_2$], anchor: "north-west")
		cross(m2)
		content((m2.at(0) + 0.12, m2.at(1)), [$bold(m)_2$], anchor: "west")
	})

	#let panel-b = cetz.canvas(length: 1cm, {
		import cetz.draw: *

		// Bounding box
		rect((0, 0), (5.0, 3.8), stroke: 0.7pt + black)

		// Ellipse 1 (horizontal)
		let p1 = (2.25, 2.48)
		let m1 = (1.1, 2.55)
		circle(p1, radius: (1.4, 0.42), stroke: 0.6pt + black)
		dot(p1)
		content((p1.at(0) + 0.04, p1.at(1) + 0.06), [$bold(p)_1$], anchor: "south-west")
		cross(m1)
		content((m1.at(0) + 0.08, m1.at(1) - 0.04), [$bold(m)_1$], anchor: "north-west")

		// Ellipse 2 (vertical, intersecting)
		let p2 = (2.7, 1.78)
		let m2 = (2.48, 2.35)
		circle(p2, radius: (1.0, 1.25), stroke: 0.6pt + black)
		dot(p2)
		content((p2.at(0) + 0.12, p2.at(1) - 0.06), [$bold(p)_2$], anchor: "north-west")
		cross(m2)
		content((m2.at(0) + 0.14, m2.at(1)), [$bold(m)_2$], anchor: "west")
	})

	#figure(
		grid(
			columns: 2,
			column-gutter: 1.5em,
			row-gutter: 0.6em,
			align: center,
			panel-a, panel-b,
			[(a)], [(b)],
		),
		caption: [
			(a) Disjoint search regions of two features, centered around the best position estimates $bold(p)_1, bold(p)_2$; the measurements $bold(m)_1, bold(m)_2$ are associated to the closest estimates. (b) If the search regions intersect, the minimum-distance criterion fails.
		],
	)

=== Using the motion field: 3-D motion and structure estimation
#definition[Structure and and motion estimation problem][
	
	Given the motion field estimated from an image sequence, compute the shape, or structure, of the visible objects, and their motion with respect to the viewing camera.]
In this section we estimate 3-D motion and structure from a sparse set of matched image features. 
- If the average disparity between consecutive frames is small, the reconstruction can gain in stability and robustness from the time integration of long sequences of frames.
- If, on the contrary, the average disparity between frames is large, this problem can be dealt with in a stereo-like fashion, for example by means of the eight-point algorithm applied to pairs of frames.

Of the many methods proposed in the literature for the former case, we have chosen the *factorization method*, which is *simple to implement* and gives very good (and *numerically stable*) results for objects viewed from rather large distances.
In order to apply this method we need to make the following assumptions:
#proposition[Assumptions for the factorization method][
1. The camera model is orthographic #footnote[An orthographic camera model is one in which all rays are parallel to each other, and the image is formed by projecting the 3D points onto a 2D plane. This simplifies the mathematics involved in the factorization method.].
2. The position of $n$ image points, corresponding to the scene points $P_1, P_2 ... P_n$, not all coplanar, have been tracked in $N$ frames, with $N >=3$.
]
#remark[
Assumption 2 is equivalent to acquiring the entire sequence before starting any processing. This may or may not be acceptable depending on the application. Notice also that, since the camera model is orthographic, camera calibration can be altogether ignored if we accept to reconstruct the 3-D points only up to a scale factor.
]
Let $p_(i j)= vec(x_(i j), y_(i j))$ be the $j$-th image point ($j=1,2,...,n$) in the $i$-th frame ($i=1,2,...,N$), think of $x_(i j)$ and $y_(i j)$ as two entries of a $N times n$ matrices, $X$ and $Y$ respectively. We then form the $2n times n$ *measurement matrix* $W = vec(X,Y)$.

For reasons that will be clear shortly, we subtract the mean of the entries on the same row from each $x_(i j)$ and $y_(i j)$
$
	tilde(x)_(i j) = x_(i j) - overline(x)_i \
	tilde(y)_(i j) = y_(i j) - overline(y)_i \
$
where $overline(x)_i, overline(y)_i$ are the coordinates of the centroid of the $i$-th frame. 
Again, we think of the $tilde(x)_(i j)$ and $tilde(y)_(i j)$ as entries of a $N times n$ matrix, $tilde(X)$ and $tilde(Y)$ respectively, from which we form the $2N times n$ matrix $tilde(W) = vec(tilde(X), tilde(Y))$ called the *registered measurement matrix*.

The factorization method is based on the following theorem
#theorem[Rank theorem][
	The rank of the registered measurement matrix $tilde(W)$ (without noise) is at most $3$.
]<theorem:rank_theorem>
The proof is based on the decomposition (factorization) of $tilde(W)$ into the
product of a $2N times 3$ matrix, $R$, and $3 times n$ matrix, $S$.
- $R$ describes the frame-to-frame rotation of the camera with respect to the points $P_j$.
- $S$ describes the points’ structure (coordinates).
@theorem:rank_theorem tells us that
- there is a great deal of redundancy in the image data:
	- no matter how many points and views you are considering, the rank of the registered measurement matrix does not exceed three.
- the factorization of the registered measurement matrix, $tilde(W)$, as the product of $R$ and $S$ suggests a method for reconstructing structure and motion from a sequence of tracked image points.
