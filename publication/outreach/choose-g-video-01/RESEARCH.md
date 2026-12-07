# Recoverability: mathematical insert

For a two-label selector with feasible G from either label, rejection of strictly dominated choices and R(E) proper subset R(G) imply F(E)=F(G)=G. The pure MP composition is conditional. It is not an irreversible lock and does not oppose authorized shutdown.

For initial nonnegative speed v, delay t >= 0, acceleration upper bound a >= 0, and guaranteed braking deceleration b > 0, define:
D_t(v) = vt + at²/2 + (v+at)²/(2b).
Assume one-dimensional forward motion, no bypass, bounded acceleration until braking, braking until stopped, known available clearance, and conservative measurement error margins.

At v=2, t=1/5, a=1, b=2:
reaction distance = 21/50 m; braking distance = 121/100 m; total = 163/100 m.
Instant braking distance = 1 m; 1.5 m clearance is less than 1.63 m. The conservative bound cannot certify safe stopping; the extremal trajectory actually crosses the boundary.

For a decision interval h >= 0:
D_(t+h)(v) = vh + ah²/2 + D_t(v+ah).
Expanding the right side gives v(h+t)+a(h+t)²/2+(v+a(h+t))²/(2b), exactly the left side. Thus, if the current clearance exceeds D_(t+h)(v) plus margin, worst-case progress for h leaves sufficient clearance for recovery with delay t. This is a sufficient one-step permission rule; repeated safety additionally requires initial recoverability, verified bounds and timely fallback when permission fails. No universal or physical deployment claim.

The implementation and semantics must be independently demonstrated; a safe log is insufficient.
