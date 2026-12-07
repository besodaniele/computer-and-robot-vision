#import "@preview/scholia:0.1.0": *
#import "diagrams.typ": differential-drive-right, differential-drive-left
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

In both motion regimes, the updated pose $(X_t, Y_t, theta_t)$ at time $t$ is recovered by explicitly multiplying the previous pose matrix $T_(R_(t-1))^W$ with the corresponding elementary transform $T_(R_t)^(R_(t-1))$ and equating the resulting entries to $T_(R_t)^W$:
$
mat(cos(theta_t), -sin(theta_t), X_t; sin(theta_t), cos(theta_t), Y_t; 0, 0, 1) = mat(cos(theta_(t-1)), -sin(theta_(t-1)), X_(t-1); sin(theta_(t-1)), cos(theta_(t-1)), Y_(t-1); 0, 0, 1) T_(R_t)^(R_(t-1))
$

=== Angled movement ($s_(s x) != s_(d x)$)
Substituting the elementary transform for angled movement into the composition equation gives:
$
T_(R_t)^W = mat(cos(theta_(t-1)), -sin(theta_(t-1)), X_(t-1); sin(theta_(t-1)), cos(theta_(t-1)), Y_(t-1); 0, 0, 1) mat(cos(theta.alt), sin(theta.alt), (d + b/2) sin(theta.alt); -sin(theta.alt), cos(theta.alt), -(d + b/2)(1 - cos(theta.alt)); 0, 0, 1)
$

Computing the rotational and translational blocks separately and applying the angle-subtraction trigonometric identities:
$
cos(theta_(t-1) - theta.alt) &= cos(theta_(t-1)) cos(theta.alt) + sin(theta_(t-1)) sin(theta.alt) \
sin(theta_(t-1) - theta.alt) &= sin(theta_(t-1)) cos(theta.alt) - cos(theta_(t-1)) sin(theta.alt)
$
we obtain for the rotation submatrix $R_(R_t)^W$:
$
R_(R_t)^W &= mat(cos(theta_(t-1)), -sin(theta_(t-1)); sin(theta_(t-1)), cos(theta_(t-1))) mat(cos(theta.alt), sin(theta.alt); -sin(theta.alt), cos(theta.alt)) \
&= mat(
  cos(theta_(t-1)) cos(theta.alt) + sin(theta_(t-1)) sin(theta.alt), cos(theta_(t-1)) sin(theta.alt) - sin(theta_(t-1)) cos(theta.alt);
  sin(theta_(t-1)) cos(theta.alt) - cos(theta_(t-1)) sin(theta.alt), sin(theta_(t-1)) sin(theta.alt) + cos(theta_(t-1)) cos(theta.alt)
) \
&= mat(cos(theta_(t-1) - theta.alt), -sin(theta_(t-1) - theta.alt); sin(theta_(t-1) - theta.alt), cos(theta_(t-1) - theta.alt))
$
and for the translation vector $t_(R_t)^W$:
$
t_(R_t)^W &= mat(X_(t-1); Y_(t-1)) + mat(cos(theta_(t-1)), -sin(theta_(t-1)); sin(theta_(t-1)), cos(theta_(t-1))) mat((d + b/2) sin(theta.alt); -(d + b/2)(1 - cos(theta.alt))) \
&= mat(
  X_(t-1) + (d + b/2) (cos(theta_(t-1)) sin(theta.alt) + sin(theta_(t-1)) (1 - cos(theta.alt)));
  Y_(t-1) + (d + b/2) (sin(theta_(t-1)) sin(theta.alt) - cos(theta_(t-1)) (1 - cos(theta.alt)))
) \
&= mat(
  X_(t-1) + (d + b/2) (sin(theta_(t-1)) - sin(theta_(t-1) - theta.alt));
  Y_(t-1) + (d + b/2) (cos(theta_(t-1) - theta.alt) - cos(theta_(t-1)))
)
$

Reassembling the homogeneous matrix $T_(R_t)^W$ yields:
$
T_(R_t)^W = mat(
  cos(theta_(t-1) - theta.alt), -sin(theta_(t-1) - theta.alt), X_(t-1) + (d + b/2) (sin(theta_(t-1)) - sin(theta_(t-1) - theta.alt));
  sin(theta_(t-1) - theta.alt),  cos(theta_(t-1) - theta.alt), Y_(t-1) + (d + b/2) (cos(theta_(t-1) - theta.alt) - cos(theta_(t-1)));
  0,                            0,                           1
)
$

Equating the entries of $T_(R_t)^W$ gives the closed-form odometry update equations for angled movement:
$
cases(
  X_t = X_(t-1) + (d + b/2) (sin(theta_(t-1)) - sin(theta_(t-1) - theta.alt)),
  Y_t = Y_(t-1) + (d + b/2) (cos(theta_(t-1) - theta.alt) - cos(theta_(t-1))),
  theta_t = theta_(t-1) - theta.alt
)
$

=== Straight movement ($s_(s x) = s_(d x) = s$)
Substituting the pure translation elementary transform into the composition equation gives:
$
T_(R_t)^W &= mat(cos(theta_(t-1)), -sin(theta_(t-1)), X_(t-1); sin(theta_(t-1)), cos(theta_(t-1)), Y_(t-1); 0, 0, 1) mat(1, 0, s; 0, 1, 0; 0, 0, 1) \
&= mat(
  cos(theta_(t-1)), -sin(theta_(t-1)), X_(t-1) + s cos(theta_(t-1));
  sin(theta_(t-1)),  cos(theta_(t-1)), Y_(t-1) + s sin(theta_(t-1));
  0,                 0,                1
)
$

Equating the entries of $T_(R_t)^W$ yields the closed-form odometry update equations for straight movement:
$
cases(
  X_t = X_(t-1) + s cos(theta_(t-1)),
  Y_t = Y_(t-1) + s sin(theta_(t-1)),
  theta_t = theta_(t-1)
)
$
= Kalman filter state and measurement equations
We now give the state and measurement equations of the Kalman filter for the robot's pose estimation problem.
== State equation
We define 
- the state vector $x_t$ as the robot's pose in the world frame at time $t$: $ x_t = vec(X_t, Y_t, theta_t) $
- the control input vector $u_t$ as the arc lengths traversed by the left and right wheels: $ u_t = vec(s_(s x,t), s_(d x,t)) $
Referring to @eq:measurement, we can calculate the distance $d_t$ of the $"CIR"$ along the baseline and the rotation angle $theta.alt_t$ about the axis orthogonal to the motion plane and passing through the $"CIR"$, then we can compute the elementary transform $T_(R_t)^(R_(t-1))$ and the updated pose $x_t$ as a function of the previous pose $x_(t-1)$ and the control input $u_t$:
$
	x_t = f(x_(t-1), u_t) = cases(
	vec(
		X_(t-1) + (d_t + b/2)(sin(theta_(t-1)) - sin(theta_(t-1) - theta.alt_t)),
		Y_(t-1) + (d_t + b/2)(cos(theta_(t-1) - theta.alt_t) - cos(theta_(t-1))),
		theta_(t-1) - theta.alt_t) &"if" s_(s x,t) != s_(d x,t),
	vec(
		X_(t-1) + s_t cos(theta_(t-1)),
		Y_(t-1) + s_t sin(theta_(t-1)),
		theta_(t-1)) &"if" s_(s x,t) = s_(d x,t)
	)
$
== Measurement equation
The camera detects two 