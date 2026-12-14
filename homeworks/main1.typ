#import "@preview/scholia:0.1.0": *
#import "diagrams.typ": differential-drive-right, differential-drive-left
#import "@preview/cetz:0.4.2"
#set math.equation(numbering:"1.1")
#show: scholia.with(theme: "light")
#cover("Computer and robot vision", subtitle: "Homework 1", author: "Daniele Besozzi", date: "A.A. 26/27",kicker: box(image("../assets/Milano-Bicocca_University_logo_on_transparent_background.svg", width: 100pt, height: 100pt)))
= Odometry equation
At a generic time $t$ the robot is in pose $R_t$, represented in homogeneous coordinates in the plane with respect to the world reference frame $W$ by the $3 times 3$ roto-translation matrix $T_(R_t)^W$:
$
T_(R_t)^W = mat(cos(alpha_t), -sin(alpha_t), X_t; sin(alpha_t), cos(alpha_t), Y_t; 0, 0, 1)
$
where $(X_t, Y_t, alpha_t)$ denote the robot's position and orientation in the world frame $W$. At each time step $t$ we know the previous pose estimate $T_(R_(t-1))^W$, as well as the arc lengths $s_(s x)$ and $s_(d x)$ traversed by the contact points of the left and right wheels, respectively, separated by the known wheel baseline $b$.

To obtain the elementary transform $T_(R_t)^(R_(t-1))$ between two consecutive readings, we distinguish two cases:
- If the robot moves straight, i.e. $s_(s x) = s_(d x)$
- If the robot rotates, i.e. $s_(s x) != s_(d x)$

In the first case, we simply translate the robot along its forward direction ($x$-axis), while in the second case we reduce the planar roto-translation to a pure rotation around the Instantaneous Center of Rotation ($"CIR"$).

== Angled movement
We first discuss the case of an angled movement ($s_(s x) != s_(d x)$).

=== Determination of the parameters of the elementary transform
To model the elementary transform $T_(R_t)^(R_(t-1))$, we need to determine the distance $d$ of the $"CIR"$ along the baseline and the rotation angle $theta.alt$ about the axis orthogonal to the motion plane and passing through the $"CIR"$. From the circular arcs described by the two wheels, we observe that:
$
cases(
  s_(d x) = d theta.alt,
  s_(s x) = (d + b) theta.alt
)
$
Solving this system yields:
$
cases(
  d = (s_(d x) b)/(s_(s x) - s_(d x)),
  theta.alt = (s_(s x) - s_(d x))/b
)
$<eq:measurement>

=== Invariance with respect to turn direction
Notice that the formulas above remain valid whether the robot turns to the right or to the left, without needing to alter the signs of $d$ or $b/2$:
- **Right turn ($s_(s x) > s_(d x)$):** Both $theta.alt > 0$ and $d > 0$. The $"CIR"$ lies to the right of the right wheel, so its distance from the robot's origin $R$ along the $-y$ axis is $d + b/2 > 0$.
- **Left turn ($s_(s x) < s_(d x)$):** Because $d$ is permanently anchored to the right wheel rather than switching to the left wheel, $d$ automatically becomes negative. Since the robot's origin is always located at $+b/2$ to the left of the right wheel, adding $+b/2$ still yields the exact signed offset $d + b/2 < 0$, which shifts the frame in the $+y$ direction (to the left) when negated in the translation matrix.


#figure(differential-drive-right(), caption: [Right turn ($s_(s x) > s_(d x)$)])
#figure(differential-drive-left(), caption: [Left turn ($s_(s x) < s_(d x)$)])


=== The primitive transforms
First, we translate the frame of reference of the robot at time $t-1$ to the frame of reference of the center of rotation at time $t-1$, which is located at coordinate $y = -(d + b/2)$ along the baseline:
$
T_("CIR"_(t-1))^(R_(t-1)) = mat(1, 0, 0; 0, 1, -d - b/2; 0, 0, 1)
$

Then, we rotate the center of rotation at time $t-1$ around the axis orthogonal to the motion plane by an angle $theta.alt$ to obtain the new frame of reference of the center of rotation at time $t$.
If $s_(s x) > s_(d x)$ we obtain a positive value of $theta.alt$ while the axes of the $"CIR"$ rotate clockwise, whereas if $s_(s x) < s_(d x)$ we obtain a negative value of $theta.alt$ while the axes rotate counter-clockwise. Since planar rotations follow the right-hand rule (positive counter-clockwise), in both cases we negate $theta.alt$:
$
T_("CIR"_(t))^("CIR"_(t-1)) = mat(cos(-theta.alt), -sin(-theta.alt), 0; sin(-theta.alt), cos(-theta.alt), 0; 0, 0, 1) = mat(cos(theta.alt), sin(theta.alt), 0; -sin(theta.alt), cos(theta.alt), 0; 0, 0, 1)
$

Finally, we translate the frame of reference of the center of rotation back to the frame of reference of the robot at time $t$:
$
T_(R_t)^("CIR"_(t)) = mat(1, 0, 0; 0, 1, d + b/2; 0, 0, 1)
$

=== The elementary transform
Following the usual concatenation rules, we compose the three primitive transforms from left to right to obtain the elementary transform $T_(R_t)^(R_(t-1))$:
$
T_(R_t)^(R_(t-1)) &= T_("CIR"_(t-1))^(R_(t-1)) T_("CIR"_(t))^("CIR"_(t-1)) T_(R_t)^("CIR"_(t)) \
&= mat(1, 0, 0; 0, 1, -d - b/2; 0, 0, 1) mat(cos(theta.alt), sin(theta.alt), 0; -sin(theta.alt), cos(theta.alt), 0; 0, 0, 1) mat(1, 0, 0; 0, 1, d + b/2; 0, 0, 1) \
&= mat(cos(theta.alt), sin(theta.alt), (d + b/2) sin(theta.alt); -sin(theta.alt), cos(theta.alt), -(d + b/2)(1 - cos(theta.alt)); 0, 0, 1)
$

== Straight movement
When the two wheels traverse the exact same arc length ($s_(s x) = s_(d x) = s$), the rotation angle is $theta.alt = 0$ and the distance $d -> infinity$, making the $"CIR"$ formulation singular.

In this case, no rotation takes place and the elementary transform reduces to a single pure translation primitive of length $s$ along the robot's forward $x$-axis:
$
T_(R_t)^(R_(t-1)) = mat(1, 0, s; 0, 1, 0; 0, 0, 1)
$

== The odometric estimate of the robot pose
Supposing the world reference frame $W$ coincides with the robot frame at time $t = 0$ ($T_(R_0)^W = I$), at time $t = 1$ we have $T_(R_1)^W = T_(R_1)^(R_0)$. At a generic time $t$, we compose the previous pose estimate $T_(R_(t-1))^W$ with the elementary transform $T_(R_t)^(R_(t-1))$ to obtain the updated odometric estimate with respect to the world frame:
$
T_(R_t)^W = T_(R_(t-1))^W T_(R_t)^(R_(t-1))
$

In both motion regimes, the updated pose $(X_t, Y_t, alpha_t)$ at time $t$ is recovered by explicitly multiplying the previous pose matrix $T_(R_(t-1))^W$ with the corresponding elementary transform $T_(R_t)^(R_(t-1))$ and equating the resulting entries to $T_(R_t)^W$:
$
mat(cos(alpha_t), -sin(alpha_t), X_t; sin(alpha_t), cos(alpha_t), Y_t; 0, 0, 1) = mat(cos(alpha_(t-1)), -sin(alpha_(t-1)), X_(t-1); sin(alpha_(t-1)), cos(alpha_(t-1)), Y_(t-1); 0, 0, 1) T_(R_t)^(R_(t-1))
$

=== Angled movement ($s_(s x) != s_(d x)$)
Substituting the elementary transform for angled movement into the composition equation gives:
$
T_(R_t)^W = mat(cos(alpha_(t-1)), -sin(alpha_(t-1)), X_(t-1); sin(alpha_(t-1)), cos(alpha_(t-1)), Y_(t-1); 0, 0, 1) mat(cos(theta.alt), sin(theta.alt), (d + b/2) sin(theta.alt); -sin(theta.alt), cos(theta.alt), -(d + b/2)(1 - cos(theta.alt)); 0, 0, 1)
$

Computing the rotational and translational blocks separately and applying the angle-subtraction trigonometric identities:
$
cos(alpha_(t-1) - theta.alt) &= cos(alpha_(t-1)) cos(theta.alt) + sin(alpha_(t-1)) sin(theta.alt) \
sin(alpha_(t-1) - theta.alt) &= sin(alpha_(t-1)) cos(theta.alt) - cos(alpha_(t-1)) sin(theta.alt)
$
we obtain for the rotation submatrix $R_(R_t)^W$:
$
R_(R_t)^W &= mat(cos(alpha_(t-1)), -sin(alpha_(t-1)); sin(alpha_(t-1)), cos(alpha_(t-1))) mat(cos(theta.alt), sin(theta.alt); -sin(theta.alt), cos(theta.alt)) \
&= mat(
  cos(alpha_(t-1)) cos(theta.alt) + sin(alpha_(t-1)) sin(theta.alt), cos(alpha_(t-1)) sin(theta.alt) - sin(alpha_(t-1)) cos(theta.alt);
  sin(alpha_(t-1)) cos(theta.alt) - cos(alpha_(t-1)) sin(theta.alt), sin(alpha_(t-1)) sin(theta.alt) + cos(alpha_(t-1)) cos(theta.alt)
) \
&= mat(cos(alpha_(t-1) - theta.alt), -sin(alpha_(t-1) - theta.alt); sin(alpha_(t-1) - theta.alt), cos(alpha_(t-1) - theta.alt))
$
and for the translation vector $t_(R_t)^W$:
$
t_(R_t)^W &= mat(X_(t-1); Y_(t-1)) + mat(cos(alpha_(t-1)), -sin(alpha_(t-1)); sin(alpha_(t-1)), cos(alpha_(t-1))) mat((d + b/2) sin(theta.alt); -(d + b/2)(1 - cos(theta.alt))) \
&= mat(
  X_(t-1) + (d + b/2) (cos(alpha_(t-1)) sin(theta.alt) + sin(alpha_(t-1)) (1 - cos(theta.alt)));
  Y_(t-1) + (d + b/2) (sin(alpha_(t-1)) sin(theta.alt) - cos(alpha_(t-1)) (1 - cos(theta.alt)))
) \
&= mat(
  X_(t-1) + (d + b/2) (sin(alpha_(t-1)) - sin(alpha_(t-1) - theta.alt));
  Y_(t-1) + (d + b/2) (cos(alpha_(t-1) - theta.alt) - cos(alpha_(t-1)))
)
$

Reassembling the homogeneous matrix $T_(R_t)^W$ yields:
$
T_(R_t)^W = mat(
  cos(alpha_(t-1) - theta.alt), -sin(alpha_(t-1) - theta.alt), X_(t-1) + (d + b/2) (sin(alpha_(t-1)) - sin(alpha_(t-1) - theta.alt));
  sin(alpha_(t-1) - theta.alt),  cos(alpha_(t-1) - theta.alt), Y_(t-1) + (d + b/2) (cos(alpha_(t-1) - theta.alt) - cos(alpha_(t-1)));
  0,                            0,                           1
)
$

Equating the entries of $T_(R_t)^W$ gives the closed-form odometry update equations for angled movement:
$
cases(
  X_t = X_(t-1) + (d + b/2) (sin(alpha_(t-1)) - sin(alpha_(t-1) - theta.alt)),
  Y_t = Y_(t-1) + (d + b/2) (cos(alpha_(t-1) - theta.alt) - cos(alpha_(t-1))),
  alpha_t = alpha_(t-1) - theta.alt
)
$

=== Straight movement ($s_(s x) = s_(d x) = s$)
Substituting the pure translation elementary transform into the composition equation gives:
$
T_(R_t)^W &= mat(cos(alpha_(t-1)), -sin(alpha_(t-1)), X_(t-1); sin(alpha_(t-1)), cos(alpha_(t-1)), Y_(t-1); 0, 0, 1) mat(1, 0, s; 0, 1, 0; 0, 0, 1) \
&= mat(
  cos(alpha_(t-1)), -sin(alpha_(t-1)), X_(t-1) + s cos(alpha_(t-1));
  sin(alpha_(t-1)),  cos(alpha_(t-1)), Y_(t-1) + s sin(alpha_(t-1));
  0, 0, 1
)
$

Equating the entries of $T_(R_t)^W$ yields the closed-form odometry update equations for straight movement:
$
cases(
  X_t = X_(t-1) + s cos(alpha_(t-1)),
  Y_t = Y_(t-1) + s sin(alpha_(t-1)),
  alpha_t = alpha_(t-1)
)
$
= Kalman filter state and measurement equations
We now give the state and measurement equations of the Kalman filter for the robot's pose estimation problem.
#figure(
  cetz.canvas(length: 0.82cm, {
    import cetz.draw: *

    // Styling
    let world-color = rgb("#1e293b")
    let robot-color = rgb("#1d4ed8")
    let point-color = rgb("#dc2626")
    let dim-color = rgb("#475569")

    // Outer boundary frame (camera field of view / ground plane)
    rect((-0.9, -0.9), (7.6, 6.1), stroke: 0.8pt + luma(140), radius: 2pt)

    // ---------------------------------------------------------
    // 1. World Reference Frame W = (X^W, Y^W, Z^W)
    // ---------------------------------------------------------
    let wx = 0.0
    let wy = 0.0
    line((wx, wy), (wx + 1.5, wy), stroke: 1.3pt + world-color, mark: (end: ">", fill: world-color, scale: 0.8))
    line((wx, wy), (wx, wy + 1.5), stroke: 1.3pt + world-color, mark: (end: ">", fill: world-color, scale: 0.8))
    circle((wx, wy), radius: 0.07, fill: point-color, stroke: none)

    content((wx + 1.8, wy), text(fill: world-color, size: 8.5pt)[$X^W$])
    content((wx, wy + 1.8), text(fill: world-color, size: 8.5pt)[$Y^W$])
    content((wx - 0.35, wy - 0.15), text(fill: world-color, size: 8.5pt)[$Z^W$])
    content((wx + 2.1, wy + 0.65), text(size: 8.5pt, fill: world-color)[*World frame* $W$])

    // ---------------------------------------------------------
    // 2. Robot Pose R_t = (X_t, Y_t, alpha_t)
    // ---------------------------------------------------------
    let rx = 3.6
    let ry = 2.7
    let rot-angle = 30deg

    // Dashed projection lines showing (X_t, Y_t) in World Frame
    line((rx, wy), (rx, ry), stroke: (dash: "dashed", paint: dim-color, thickness: 0.7pt))
    line((wx, ry), (rx, ry), stroke: (dash: "dashed", paint: dim-color, thickness: 0.7pt))
    content((rx, wy - 0.32), text(size: 8.5pt, fill: dim-color)[$X_t$])
    content((wx - 0.35, ry), text(size: 8.5pt, fill: dim-color)[$Y_t$])

    // Dashed horizontal reference line at R_t for angle alpha_t
    line((rx, ry), (rx + 2.35, ry), stroke: (dash: "dotted", paint: dim-color, thickness: 0.8pt))
    arc((rx + 1.95, ry), start: 0deg, stop: rot-angle, radius: 1.95, stroke: 0.8pt + dim-color, mark: (end: ">", scale: 0.5))
    content((rx + 2.28, ry + 0.48), text(size: 8.5pt, fill: dim-color)[$alpha_t$])

    // Draw robot body & local frame rotated by rot-angle
    group({
      translate((rx, ry))
      rotate(rot-angle)

      let body-l = 1.9
      let body-w = 1.35 // represents baseline b
      let L-dist = 1.15 // distance to P_2

      // Robot chassis
      rect((-0.55, -body-w / 2), (body-l - 0.55, body-w / 2), stroke: 1.1pt + robot-color, fill: robot-color.transparentize(92%), radius: 2pt)

      // Left (sx) and Right (dx) wheels
      rect((-0.32, body-w / 2 - 0.04), (0.32, body-w / 2 + 0.14), fill: luma(80), stroke: 0.7pt + black, radius: 1pt)
      rect((-0.32, -body-w / 2 - 0.14), (0.32, -body-w / 2 + 0.04), fill: luma(80), stroke: 0.7pt + black, radius: 1pt)

      // Wheel baseline dimension b
      line((-0.82, -body-w / 2), (-0.82, body-w / 2), stroke: 0.8pt + dim-color, mark: (start: "|", end: "|", scale: 0.6))
      content((-1.12, 0), text(size: 8.5pt, fill: dim-color)[$b$])

      // Robot local axes (x_r forward, y_r leftward)
      line((0, 0), (1.85, 0), stroke: 1.2pt + robot-color, mark: (end: ">", fill: robot-color, scale: 0.75))
      line((0, 0), (0, 1.45), stroke: 1.2pt + robot-color, mark: (end: ">", fill: robot-color, scale: 0.75))
      content((2.12, 0.08), text(size: 8.5pt, fill: robot-color)[$x_r$])
      content((-0.18, 1.7), text(size: 8.5pt, fill: robot-color)[$y_r$])

      // Point P_1 (origin of R_t) and Point P_2 (at distance L along x_r)
      circle((0, 0), radius: 0.07, fill: point-color, stroke: none)
      content((-0.28, -0.18), text(size: 8.5pt, fill: point-color)[$P_1$])

      circle((L-dist, 0), radius: 0.07, fill: point-color, stroke: none)
      content((L-dist, -0.32), text(size: 8.5pt, fill: point-color)[$P_2$])

      // Dimension L between P_1 and P_2
      line((0, 0.28), (L-dist, 0.28), stroke: 0.75pt + point-color, mark: (start: ">", end: ">", scale: 0.5))
      content((L-dist / 2, 0.5), text(size: 8.5pt, fill: point-color)[$L$])
    })

    content((rx - 1.95, ry + 1.85), text(size: 8.5pt, fill: robot-color)[*Robot frame* $R_t$])

    // ---------------------------------------------------------
    // 3. Legend Box (Placed cleanly to the right with ample width)
    // ---------------------------------------------------------
    let lx = 8.1
    let ly = -0.9
    let lw = 7.4
    let lh = 7
    rect((lx, ly), (lx + lw, ly + lh), stroke: 0.75pt + luma(160), fill: luma(248), radius: 3pt)

    content((lx + lw / 2, ly + lh - 0.45), text(size: 8.8pt, weight: "bold")[Notation & Parameters])
    line((lx + 0.35, ly + lh - 0.82), (lx + lw - 0.35, ly + lh - 0.82), stroke: 0.5pt + luma(190))

    content((lx + 0.4, ly + lh - 1.15), anchor: "north-west", {
      set par(leading: 0.65em)
      set text(size: 7.8pt)
      [
        *Reference Frames*\
        $W = (X^W, Y^W, Z^W)$: World frame ($Z^W = 0$)\
        $R_t = (x_r, y_r, z_r)$: Robot frame at time $t$\
        \
        *State & Observed Points*\
        $(X_t, Y_t, alpha_t)$: Robot pose in $W$\
        $P_1^W = (X_t, Y_t, 1)^top$: Robot origin marker\
        $P_2^W$: Forward marker at $(L, 0, 1)^top$ in $R_t$\
        \
        *Geometric & Camera Parameters*\
        $b$: Wheel baseline\
        $L$: Distance between $P_1$ and $P_2$\
        $h, f$: Camera height ($Z^W$) & focal length
      ]
    })
  }),
  caption: [Top-down view of the world reference frame $W$, robot body frame $R_t$, observed markers $P_1, P_2$, and geometric parameters adopted in this report.]
)
== State equation
We define: 
- the state vector $x_t$ as the robot's pose in the world frame at time $t$: $ x_t = vec(X_t, Y_t, alpha_t) $
- the control input vector $u_t$ as the arc lengths traversed by the left and right wheels: $ u_t = vec(s_(s x,t), s_(d x,t)) $
- the process noise vector $epsilon_t tilde cal(N)(0, M_t)$ that models the uncertainty introduced by the state transition, which is a zero-mean Gaussian random variable with covariance matrix $M_t$:
$ M_t = mat(sigma^2_X, 0, 0; 0, sigma^2_Y, 0; 0, 0, sigma^2_alpha) $

Following the standard Extended Kalman Filter (EKF) formulation, the noise is added directly to the state. Using a diagonal matrix $M_t$ assumes that errors in $X_t$, $Y_t$, and $alpha_t$ are independent of each other over a single step, which is a standard approximation for small time intervals where the camera continuously corrects odometry drift.

Referring to @eq:measurement, for angled movement ($s_(s x,t) != s_(d x,t)$) we calculate the distance $d_t$ of the $"CIR"$ along the baseline and the incremental rotation angle $theta.alt_t$ about the axis orthogonal to the motion plane and passing through the $"CIR"$, whereas for straight movement ($s_(s x,t) = s_(d x,t)$) we define $s_t = s_(s x,t) = s_(d x,t)$.

We then compute the elementary transform $T_(R_t)^(R_(t-1))$ and the state transition equation for $x_t$ as a function of the previous pose $x_(t-1)= vec(X_(t-1), Y_(t-1), alpha_(t-1))$, the control input $u_t$, and the process noise $epsilon_t$:
$
  tilde(x)_t &= f(x_(t-1), u_t) + epsilon_t \
  &= cases(
    vec(
      X_(t-1) + (d_t + b/2)(sin(alpha_(t-1)) - sin(alpha_(t-1) - theta.alt_t)),
      Y_(t-1) + (d_t + b/2)(cos(alpha_(t-1) - theta.alt_t) - cos(alpha_(t-1))),
      alpha_(t-1) - theta.alt_t
    ) + epsilon_t &"if" s_(s x, t) != s_(d x, t),
    vec(
      X_(t-1) + s_t cos(alpha_(t-1)),
      Y_(t-1) + s_t sin(alpha_(t-1)),
      alpha_(t-1)
    ) + epsilon_t &"if" s_(s x, t) = s_(d x, t)
  ) \
  &= cases(
    vec(
      X_(t-1) + b/2 (s_(s x, t) + s_(d x, t))/(s_(s x, t) - s_(d x, t)) (sin(alpha_(t-1)) - sin(alpha_(t-1) - (s_(s x, t) - s_(d x, t))/b)),
      Y_(t-1) + b/2 (s_(s x, t) + s_(d x, t))/(s_(s x, t) - s_(d x, t)) (cos(alpha_(t-1) - (s_(s x, t) - s_(d x, t))/b) - cos(alpha_(t-1))),
      alpha_(t-1) - (s_(s x, t) - s_(d x, t))/b
    ) + epsilon_t &"if" s_(s x, t) != s_(d x, t),
    vec(
      X_(t-1) + s_(s x, t) cos(alpha_(t-1)),
      Y_(t-1) + s_(s x, t) sin(alpha_(t-1)),
      alpha_(t-1)
    ) + epsilon_t &"if" s_(s x, t) = s_(d x, t)
  )
$

== Measurement equation
Given the robot pose $tilde(x)_t = vec(X_t, Y_t, alpha_t)$, we can compute the position of point $P_1$ in the world reference frame as $P_1^W = vec(X_t, Y_t, 1)$. Then, we calculate the position of point $P_2^W$, which is located at a known distance $L$ along the robot's forward direction ($x$-axis) from $P_1^W$, as:
$
P_2^W = vec(X_t + L cos(alpha_t), Y_t + L sin(alpha_t), 1)
$
following the same reasoning we did for the odometry update equations in case of straight movement.

Given a point in the world reference frame $P^W = vec(X^W, Y^W, 1)$, we can compute its projection into the image plane of the camera as:
$
	p = vec(u, v) = vec(f X^W / h, -f Y^W / h)
$
Please note that the $Z$ coordinate is not used because we are under a model of planar motion ($Z^W = 0$).

We further define the measurement noise vector $delta_t tilde cal(N)(0, Q_t)$ that models pixel detection error in the image plane, which is a zero-mean Gaussian random variable with covariance matrix $Q_t$:
$
	Q_t = mat(sigma_u^2, 0, 0, 0; 0, sigma_v^2, 0, 0; 0, 0, sigma_u^2, 0; 0, 0, 0, sigma_v^2)
$
Adding noise directly in pixel coordinates models the uncertainty of detecting the points in the camera image. The diagonal structure of $Q_t$ assumes that horizontal ($u$) and vertical ($v$) pixel errors are independent, that the two points $P_1$ and $P_2$ are detected independently, and that both have the same measurement variance ($sigma_u^2, sigma_v^2$).

Once we have calculated the world coordinates of $P_1^W$ and $P_2^W$, we obtain the measurement vector $tilde(z)_t$ as the noisy pixel coordinates of the two points in the image plane:
$
	tilde(z)_t = h(tilde(x)_t) + delta_t = vec(u_1, v_1, u_2, v_2) + delta_t = vec(f X_t / h, -f Y_t / h, f (X_t + L cos(alpha_t)) / h, -f (Y_t + L sin(alpha_t)) / h) + delta_t
$