class_name Kit extends Stage
## Parts that several shops share: castors, bones, cloth, the backs of things.
static var STEEL: Material:
	get: return K(Color(.5, .52, .545), .34, .85)
static func wheels(n: Node3D, x: float, z: float, r := .05) -> void:
	for a: int in [-1, 1]:
		for b: int in [-1, 1]:
			var p := Vector3(a * x, 0, b * z)
			C(n, "polymer", r, .035, p + Vector3(-.0175, r, 0), Vector3(0, 0, -PI / 2), 20)
			C(n, "satin", r * .4, .045, p + Vector3(-.0225, r, 0), Vector3(0, 0, -PI / 2), 12)
			S(n, "satin", [[-.025, r * .8], [.02, r * .8], [.03, r * 2.3], [-.03, r * 2.3]], .05, p + Vector3(0, .0, 0), Vector3(), .004)
static func post(n: Node3D, f: Variant, p: Vector3, h: float, r := .02) -> void:
	L(n, f, r, p, p + Vector3(0, h, 0))
## The plain side of a cabinet, made worth looking at: seams, a louvre, screws and a lead. z is where the back is.
static func rear(n: Node3D, z: float, y: float, w: float, h: float, f: Variant = "scrub", vents := 6) -> void:
	B(n, f, Vector3(w * .92, h * .9, .012), Vector3(0, y, z - .004))
	for i in vents:
		B(n, "ink", Vector3(w * .5, .014, .01), Vector3(0, y - h * .28 + i * .034, z - .012))
	for a: int in [-1, 1]:
		for b: int in [-1, 1]:
			O(n, "satin", .011, Vector3(a * w * .42, y + b * h * .41, z - .011), Vector3(1, 1, .5), 10)
	B(n, "paper", Vector3(minf(.16, w * .3), .07, .004), Vector3(-w * .2, y + h * .26, z - .012))
	for i in 3:
		B(n, "ink", Vector3(minf(.13, w * .25) * (1 - i * .2), .005, .003), Vector3(-w * .2, y + h * .26 + .016 - i * .016, z - .015))
	if h > .5:
		W(n, "polymer", .011, [Vector3(w * .3, y - h * .2, z - .012), Vector3(w * .3, y - h * .25, z - .07), Vector3(w * .33, y - h * .4, z - .06), Vector3(w * .34, y - h * .5 + .02, z - .05)], 8, 16)
static func sheet_(n: Node3D, f: Variant, w: float, l: float, h: Callable, p := Vector3(), r := Vector3(), seg := 46) -> void:
	var a := Forge.grid(seg, seg, func(u: float, v: float) -> Vector3: var x := (u - .5) * w; var z := (v - .5) * l; return Vector3(x, h.call(x, z), z))
	var b := Forge.grid(seg, seg, func(u: float, v: float) -> Vector3: var x := (v - .5) * w; var z := (u - .5) * l; return Vector3(x, h.call(x, z) - .012, z))
	Smith.on(n, a, fin(f), p, r)
	Smith.on(n, b, fin(f), p, r)
static func bump(d2: float, h: float) -> float: return h * exp(-d2)
## How high a body on its back lifts the cloth over it. Its head is at -z.
static func lying(x: float, z: float) -> float:
	var y := bump(pow(x / .1, 2) + pow((z + .8) / .13, 2), .2)
	y = maxf(y, bump(pow(x / .24, 4) + pow((z + .33) / .3, 4), .2))
	y = maxf(y, bump(pow(x / .21, 4) + pow((z - .05) / .26, 4), .15))
	for s: int in [-1, 1]:
		y = maxf(y, bump(pow((x - s * .1) / .085, 2) + pow((z - .45) / .42, 4), .13))
		y = maxf(y, bump(pow((x - s * .11) / .07, 2) + pow((z - .87) / .08, 2), .22))
		y = maxf(y, bump(pow((x - s * .27) / .06, 2) + pow((z + .1) / .34, 4), .09))
	return y + .006 * sin(x * 31 + z * 9) + .005 * sin(z * 27 - x * 14)
## A body under a sheet that hangs over the edge of whatever it lies on.
static func covered(n: Node3D, f: Variant, p: Vector3, half := .3, hang := .3, r := Vector3()) -> void:
	sheet_(n, f, (half + hang) * 2, 2.1, func(x: float, z: float) -> float:
		var o := maxf(0, absf(x) - half)
		var e := maxf(0, absf(z) - .98)
		return lying(clampf(x, -half, half), z) - o * 1.6 - e * 1.4 + .012 * sin(z * 13) * float(o > 0), p, r)
static func bone(n: Node3D, a: Vector3, b: Vector3, r := .016, f: Variant = "bone") -> void:
	L(n, f, r * .72, a, b)
	O(n, f, r * 1.5, a, Vector3.ONE, 12)
	O(n, f, r * 1.4, b, Vector3.ONE, 12)
static func skull(n: Node3D, p: Vector3, yaw := 0.0, tilt := 0.0, s := 1.0) -> void:
	(load("res://scripts/stage/dread.gd") as GDScript).skull(n, p, s, yaw, tilt)
## Somebody who has been here for a long time, all bones in place.
## side: his left. arms and legs: [[elbow, hand], ...], [[knee, foot], ...]
static func skel(n: Node3D, hip: Vector3, neck: Vector3, head: Array, side: Vector3, arms: Array, legs: Array, f: Variant = "bone") -> void:
	var up := (neck - hip).normalized()
	side = (side - up * side.dot(up)).normalized()
	var front := side.cross(up)
	var spine := func(t: float) -> Vector3: return hip.lerp(neck, t) - front * .035 * sin(t * PI)
	for i in 13:
		O(n, f, .019, spine.call(i / 12.0), Vector3(1.25, .8, 1), 10)
	for s: int in [-1, 1]:
		# hip bones
		W(n, f, func(t: float) -> float: return .026 - .012 * t, [hip, hip + side * s * .08 + up * .07 - front * .01, hip + side * s * .135 + up * .05 + front * .03, hip + side * s * .09 - up * .03 + front * .06, hip - up * .04 + front * .05], 8, 20)
		for i in 7:
			var t := .42 + i * .075
			var c: Vector3 = spine.call(t)
			var w := .125 - absf(i - 2.5) * .011
			W(n, f, .0068, [c, c + side * s * w * .85 - front * .03 + up * .012, c + side * s * w * 1.08 + front * .055 - up * .02, c + side * s * w * .6 + front * .125 - up * .045, c + side * s * .014 + front * .13 - up * (.03 if i > 1 else -.02)], 7, 18)
		var sh := neck + side * s * .165 - up * .03
		bone(n, neck + front * .05 - up * .02, sh, .008, f)
		S(n, f, [[-.05, -.07], [.04, -.02], [.05, .05], [-.04, .05]], .012, neck + side * s * .11 - front * .055 - up * .08, Vector3(0, atan2(side.x, side.z), 0), .003)
		var a: Array = arms[0 if s > 0 else 1]
		bone(n, sh, a[0], .015, f)
		var d := ((a[1] as Vector3) - (a[0] as Vector3)).normalized()
		var q := d.cross(Vector3.UP if absf(d.y) < .9 else Vector3.RIGHT).normalized()
		for e: int in [-1, 1]:
			bone(n, a[0] + q * e * .011, a[1] + q * e * .013, .0085, f)
		for i in 5:
			var u := (d + q * (i - 2) * .2).normalized()
			var h: Vector3 = a[1] + d * .02 + q * (i - 2) * .013
			L(n, f, .0045, h, h + u * .055)
			L(n, f, .004, h + u * .058, h + u * (.105 if i > 0 else .08) - Vector3(0, .014, 0))
		var hp := hip + side * s * .1 - up * .01 + front * .02
		var g: Array = legs[0 if s > 0 else 1]
		bone(n, hp, g[0], .02, f)
		O(n, f, .024, (g[0] as Vector3) + front * .02, Vector3(1, 1, .7), 10)
		bone(n, g[0], g[1], .0165, f)
		var ft: Vector3 = (g[2] as Vector3).normalized() if g.size() > 2 else front
		var fs := ft.cross(Vector3.UP if absf(ft.y) < .9 else side).normalized()
		O(n, f, .024, (g[1] as Vector3) - ft * .03, Vector3(1, .8, 1.3), 10)
		for i in 5:
			L(n, f, .0055, (g[1] as Vector3) + ft * .02 + fs * (i - 2) * .008, (g[1] as Vector3) + ft * (.16 - .008 * i) + fs * (i - 2) * .02 - Vector3(0, .012, 0))
	skull(n, head[0], head[1], head[2], .92)
static func light_(n: Node3D, c: Color, e: float, far: float, p: Vector3) -> void: lamp(n, c, e, far, p)
static func book(n: Node3D, c: Color, p: Vector3, r := Vector3(), s := Vector3(.14, .03, .2)) -> void:
	var h := Node3D.new()
	h.position = p
	h.rotation = r
	n.add_child(h)
	B(h, "paper", Vector3(s.x * .94, s.y * .74, s.z * .94), Vector3(.002, 0, 0))
	for y: int in [-1, 1]:
		B(h, K(c, .7), Vector3(s.x, s.y * .12, s.z), Vector3(0, y * s.y * .44, 0))
	B(h, K(c, .7), Vector3(s.y * .14, s.y, s.z), Vector3(-s.x / 2, 0, 0))
static func leafy(n: Node3D, count: int, size: float, sd: int, where: Callable, a: Color, b: Color, wind := 1.0, wide := .3) -> void:
	var q := MeshInstance3D.new()
	q.mesh = Wilds.leaves(count, size, sd, where, wide)
	q.material_override = Wilds.green(a, b, wind)
	n.add_child(q)
## Something that soaked in or burnt: a thin, ragged patch.
static func stain(n: Node3D, c: Color, r: float, p: Vector3, s := Vector3(1, 1, 1), rough := 1.0) -> void:
	for i in 3:
		M(n, K(c.lightened(.02 * i), rough), r * [1.0, .62, .5][i], p + Vector3(cos(i * 2.2) * r * .55 * float(i > 0), .001 * i, sin(i * 2.2) * r * .5 * float(i > 0)) * Vector3(s.x, 1, s.z), Vector3(s.x, .012 / r * .35, s.z), .35, i + 5, 34)
static func pane(n: Node3D, c: Color, a: float, s: Vector3, p: Vector3, r := Vector3()) -> void:
	B(n, glass(c, a), s, p, r)
static func wood(k := .16) -> Material: return K(Color(k * 1.25, k * .72, k * .42), .5)
static func tyre(n: Node3D, p: Vector3, r := .33, w := .2, rim: Variant = "satin") -> void:
	V(n, "polymer", [[-w / 2, r * .55], [-w / 2, r * .86], [-w * .32, r], [w * .32, r], [w / 2, r * .86], [w / 2, r * .55]], p, Vector3(0, 0, PI / 2), 34)
	V(n, rim, [[-w * .4, 0], [-w * .4, r * .2], [-w * .25, r * .3], [-w * .3, r * .55], [w * .3, r * .55], [w * .25, r * .3], [w * .4, r * .2], [w * .4, 0]], p, Vector3(0, 0, PI / 2), 28)
	for i in 5:
		var a := i * TAU / 5
		O(n, "ink", .02, p + Vector3(w * .27, cos(a) * r * .22, sin(a) * r * .22), Vector3.ONE, 8)
		O(n, "ink", .02, p + Vector3(-w * .27, cos(a) * r * .22, sin(a) * r * .22), Vector3.ONE, 8)
