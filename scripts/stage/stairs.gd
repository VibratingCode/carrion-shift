extends Stage
## A staircase from one floor to the next: up a flight, round a landing, up another, and out through the floor above.
## It stands on 4 x 6 m. The way in is at the front left (x < 0, z = 3), the way out right beside it, one storey up.
const TALL := 5.4
const HALF := TALL / 2
const STEPS := 15
const RUN := 4.0
## What it is made of, by place: tread, nosing, rail, panel, beam, grip, runner
const LOOK := {
	0: ["slate", "hazard", "dozer", "park", "graphite", "ink", ""],
	1: ["ceramic", "bluefold", "satin", "ceramic", "folded", "ink", ""],
	2: ["burl", "brassy", "brassy", "#c9b04e", "burl", "ink", "#6b5a22"],
	3: ["cast", "hazard", "satin", "cast", "graphite", "ink", ""],
	5: ["cast", "hazard", "dozer", "cast", "graphite", "ink", ""],
	6: ["scrap", "soot", "coppery", "soot", "graphite", "ink", ""],
	7: ["ceramic", "teal", "satin", "ceramic", "folded", "ink", ""],
	8: ["burl", "gilt", "brassy", "burl", "burl", "ink", "oxblood"],
	9: ["enamel", "l_pink", "brassy", "enamel", "satin", "ink", "#8a1f3a"],
	10: ["slate", "medred", "satin", "drab", "graphite", "ink", ""]}
static func look(style: int) -> Array:
	var a: Array = LOOK.get(style, LOOK[2] if style == 11 else LOOK[0])
	return a.map(func(q: String) -> Variant: return K(Color(q), .92) if q.begins_with("#") else q)
## How high the steps are here, in the staircase's own measure.
static func height(x: float, z: float) -> float:
	if z < -1:
		return HALF
	if x < 0:
		return clampf((3 - z) / RUN, 0, 1) * HALF
	return HALF + clampf((z + 1) / RUN, 0, 1) * HALF
static func pipe(n: Node3D, f: Variant, pts: Array, rad := .024) -> void:
	for i in pts.size() - 1:
		L(n, f, rad, pts[i], pts[i + 1])
	for p: Vector3 in pts:
		O(n, f, rad * 1.02, p, Vector3.ONE, 12)
## A railing along a line: posts, a top rail, two thinner ones and a kick plate that follows the slope.
static func rail(n: Node3D, l: Array, a: Vector3, b: Vector3, every := 1.0, kick := true) -> void:
	var up := Vector3.UP
	var k := maxi(1, roundi(a.distance_to(b) / every))
	for i in k + 1:
		var p := a.lerp(b, i / float(k))
		L(n, l[2], .021, p, p + up * 1.02)
		C(n, l[4], .045, .018, p)
		bolts(n, "satin", .007, [p + Vector3(.03, .02, .03), p + Vector3(-.03, .02, -.03), p + Vector3(.03, .02, -.03), p + Vector3(-.03, .02, .03)])
	pipe(n, l[2], [a + up * 1.04, b + up * 1.04], .027)
	for y in [.38, .7]:
		L(n, l[2], .013, a + up * y, b + up * y)
	if kick:
		var u := b - a
		var flat_ := Vector3(u.x, 0, u.z)
		B(n, l[4], Vector3(.012, .11, u.length()), (a + b) / 2 + up * .075, Vector3(-atan2(u.y, flat_.length()), atan2(u.x, u.z), 0))
## One flight. x: its middle, z0 the foot, going towards z1.
static func flight(n: Node3D, l: Array, x: float, z0: float, z1: float, y0: float) -> void:
	var way := signf(z1 - z0)
	var rise := HALF / STEPS
	var deep := RUN / STEPS
	var wide := 1.78
	for i in STEPS:
		var y := y0 + (i + 1) * rise
		var z := z0 + way * (i + .5) * deep
		B(n, l[0], Vector3(wide, .045, deep + .035), Vector3(x, y - .022, z - way * .012))
		B(n, l[1], Vector3(wide - .02, .05, .034), Vector3(x, y - .021, z - way * (deep / 2 + .018)))
		if l[6] is Material or l[6] != "":
			B(n, l[6], Vector3(1.05, .012, deep + .02), Vector3(x, y + .004, z))
			B(n, l[6], Vector3(1.05, rise - .03, .012), Vector3(x, y - rise / 2 - .02, z - way * (deep / 2 - .012)))
			L(n, "brassy", .008, Vector3(x - .56, y - .004 - rise + .03, z - way * (deep / 2 - .03)), Vector3(x + .56, y - .004 - rise + .03, z - way * (deep / 2 - .03)))
		else:
			for q in 4: # grip, worn thin where everybody walks
				var w := .34 if q % 2 else .4
				for s in [-1, 1]:
					B(n, l[5], Vector3(w, .006, .014), Vector3(x + s * (.36 + .06 * (q % 2)), y + .002, z - deep * .3 + q * deep * .2))
		B(n, l[4], Vector3(wide - .06, rise * .56, .014), Vector3(x, y - rise * .64, z + way * (deep / 2 - .03)))
		for s in [-1, 1]:
			B(n, l[4], Vector3(.03, .05, deep * .8), Vector3(x + s * (wide / 2 - .03), y - .07, z))
	# the beams that carry it, flanged, with the bolts that hold the treads
	var a := Vector2(z0 - way * .02, y0)
	var b := Vector2(z1, y0 + HALF)
	for s in [-1, 1]:
		var sx: float = x + s * (wide / 2 + .035)
		S(n, l[4], [[a.x, a.y], [a.x, a.y + .2], [b.x - way * .1, b.y + .1], [b.x, b.y + .1], [b.x, b.y - .27], [a.x + way * .36, a.y]], .03, Vector3(sx, 0, 0), Vector3(), .006)
		var u := Vector3(0, HALF, way * RUN)
		var mid := Vector3(sx + s * .02, y0 + HALF / 2, (z0 + z1) / 2)
		for e: float in [.17, -.2]:
			B(n, l[4], Vector3(.075, .02, u.length() - .35), mid + Vector3(0, e, 0), Vector3(-atan2(u.y, RUN) * way, 0, 0))
		for i in range(1, STEPS, 2):
			bolts(n, "satin", .011, [Vector3(sx + s * .018, y0 + (i + 1) * rise - .07, z0 + way * (i + .5) * deep)])
static func panel_(n: Node3D, l: Array, x: float, z0: float, z1: float, y1: float, s: int) -> void:
	B(n, l[3], Vector3(.05, y1, absf(z1 - z0)), Vector3(x, y1 / 2, (z0 + z1) / 2))
	var k := maxi(1, roundi(absf(z1 - z0) / .8))
	for i in k + 1:
		B(n, l[4], Vector3(.035, y1, .05), Vector3(x + s * .035, y1 / 2, lerpf(z0, z1, i / float(k))))
	for y in [.06, y1 - .05]:
		B(n, l[4], Vector3(.045, .1, absf(z1 - z0)), Vector3(x + s * .035, y, (z0 + z1) / 2))
## The whole thing, floor to floor. over: how high the ceiling hangs downstairs, 0 when there is none.
static func whole(style := 0, over := 5.0, says := "2", below := "1") -> Node3D:
	var n := Node3D.new()
	var l := look(style)
	var low := Node3D.new()
	low.name = "Low"
	n.add_child(low)
	flight(low, l, -1.0, 3.0, -1.0, 0)
	flight(low, l, 1.0, -1.0, 3.0, HALF)
	# the landing
	B(low, l[0], Vector3(3.96, .05, 1.98), Vector3(0, HALF - .025, -2))
	for i in 9:
		B(low, l[5], Vector3(3.5, .005, .012), Vector3(0, HALF + .001, -2.8 + i * .2))
	for x in [-1, 1]:
		B(low, l[1], Vector3(1.78, .052, .05), Vector3(x, HALF - .024, -1.03))
	for z in [-2.94, -2, -1.08]:
		B(low, l[4], Vector3(3.96, .2, .08), Vector3(0, HALF - .15, z))
	for x in [-1.9, 1.9]:
		B(low, l[4], Vector3(.1, .2, 1.9), Vector3(x, HALF - .15, -2))
		for z in [-2.9, -1.1]:
			B(low, l[4], Vector3(.13, HALF - .25, .13), Vector3(x, (HALF - .25) / 2, z))
			B(low, l[4], Vector3(.26, .025, .26), Vector3(x, .013, z))
			for q in [-1, 1]:
				bolts(low, "satin", .014, [Vector3(x + q * .1, .03, z - .1), Vector3(x + q * .1, .03, z + .1)])
	# shut in underneath, with a cupboard that has a door
	S(low, l[3], [[2.9, 0], [2.9, .02], [-1, HALF - .3], [-2.95, HALF - .3], [-2.95, 0]], .04, Vector3(-1.95, 0, 0), Vector3(), .004)
	for i in 6:
		var z := 2.2 - i * .85
		B(low, l[4], Vector3(.035, minf(HALF - .3, (3 - z) / RUN * HALF - .1), .05), Vector3(-1.985, minf(HALF - .3, (3 - z) / RUN * HALF - .1) / 2, z))
	panel_(low, l, 1.94, -2.95, 2.95, HALF - .3, 1)
	panel_(low, l, .03, -.95, 2.95, 2.3, -1)
	var back := Node3D.new()
	back.position = Vector3(0, 0, -2.95)
	back.rotation.y = PI / 2
	low.add_child(back)
	panel_(back, l, 0, -1.94, 1.94, HALF - .3, 1)
	B(low, l[4], Vector3(1.95, .05, 3.9), Vector3(1.0, 2.33, 1.0))
	B(low, l[3], Vector3(1.9, 2.3, .05), Vector3(.99, 1.15, 2.93))
	var door := Node3D.new()
	door.position = Vector3(1.0, 0, 2.96)
	low.add_child(door)
	B(door, l[4], Vector3(1.0, 2.06, .04), Vector3(0, 1.03, .01))
	B(door, l[3], Vector3(.9, 1.98, .05), Vector3(0, 1.0, .03))
	for i in 7:
		B(door, l[4], Vector3(.5, .022, .03), Vector3(0, .32 + i * .055, .058), Vector3(.5, 0, 0))
	L(door, "satin", .012, Vector3(.33, .98, .09), Vector3(.33, 1.14, .09))
	C(door, "satin", .026, .03, Vector3(.33, .98, .055), Vector3(PI / 2, 0, 0), 14)
	for y in [.3, 1.0, 1.7]:
		C(door, "satin", .016, .1, Vector3(-.455, y, .06), Vector3(), 10)
	B(door, "hazard", Vector3(.9, .1, .01), Vector3(0, .09, .058))
	B(door, "paper", Vector3(.5, .3, .006), Vector3(0, 1.52, .058))
	T(door, "STAIR", .05, "ink", Vector3(0, 1.6, .063))
	T(door, "UP TO " + says, minf(.06, .66 / (says.length() + 6)), "medred", Vector3(0, 1.49, .063))
	# things that got stored on top of the cupboard, and the pipe that was always there
	pipe(low, "coppery", [Vector3(1.8, 2.42, -.9), Vector3(1.8, 2.42, 1.4), Vector3(1.8, 2.42, 2.8)], .035)
	C(low, l[4], .11, .3, Vector3(.6, 2.36, 2.45), Vector3(), 18)
	C(low, l[4], .11, .3, Vector3(.88, 2.36, 2.55), Vector3(), 18)
	# rails
	rail(low, l, Vector3(-1.93, .12, 2.85), Vector3(-1.93, HALF, -1.0), .95)
	rail(low, l, Vector3(-.06, .12, 2.85), Vector3(-.06, HALF, -1.0), .95, false)
	rail(low, l, Vector3(.06, HALF, -1.0), Vector3(.06, TALL, 2.95), .95, false)
	rail(low, l, Vector3(1.93, HALF, -1.0), Vector3(1.93, TALL, 2.95), .95)
	rail(low, l, Vector3(-1.93, HALF, -1.0), Vector3(-1.93, HALF, -2.93))
	rail(low, l, Vector3(-1.93, HALF, -2.93), Vector3(1.93, HALF, -2.93))
	rail(low, l, Vector3(1.93, HALF, -2.93), Vector3(1.93, HALF, -1.0))
	for x in [-1.93, -.06]: # the ends curl over, so nothing catches on them
		W(low, l[2], .027, [Vector3(x, 1.16, 2.85), Vector3(x, 1.1, 2.98), Vector3(x, .95, 3.04), Vector3(x, .8, 2.98), Vector3(x, .74, 2.86)])
	# light along the way
	for q: Array in [[Vector3(-1.86, HALF + .2, -2.0), Vector3(.03, .05, 1.5)], [Vector3(1.86, HALF + .2, -2.0), Vector3(.03, .05, 1.5)]]:
		B(low, "l_white" if style != 6 else "l_orange", q[1], q[0])
	for i in range(1, STEPS, 3):
		for s in [-1, 1]:
			B(low, "l_amber", Vector3(.012, .03, .1), Vector3(-1.0 + s * .865, (i + 1) * HALF / STEPS + .07, 3 - (i + .5) * RUN / STEPS))
			B(low, "l_amber", Vector3(.012, .03, .1), Vector3(1.0 + s * .865, HALF + (i + 1) * HALF / STEPS + .07, -1 + (i + .5) * RUN / STEPS))
	var warm := Color(1, .9, .74) if style != 6 else Color(1, .6, .3)
	lamp(low, warm, 1.5, 5.0, Vector3(0, HALF + 1.0, -2.0))
	lamp(low, warm, .9, 3.6, Vector3(-1.0, 1.7, 2.0))
	paint(low, 0, Vector2(.8, 1.1), Color(.95, .75, .1), Vector3(-1.0, .012, 3.75))
	# what belongs to the floor above: the hole's edge, the fence round it, the sign
	var top := Node3D.new()
	top.name = "Top"
	top.position.y = TALL
	n.add_child(top)
	for q: Array in [[Vector3(-2, 0, 0), Vector3(.1, .12, 6.1)], [Vector3(2, 0, 0), Vector3(.1, .12, 6.1)], [Vector3(0, 0, -3), Vector3(4.1, .12, .1)], [Vector3(-1, 0, 3), Vector3(2.0, .12, .1)]]:
		B(top, l[4], q[1], q[0] + Vector3(0, -.045, 0))
	B(top, l[1], Vector3(2.0, .02, .16), Vector3(1, .006, 3.02))
	for q: Array in [[Vector3(-2.12, .006, 0), Vector3(.12, .01, 6.36)], [Vector3(2.12, .006, 0), Vector3(.12, .01, 6.36)], [Vector3(0, .006, -3.12), Vector3(4.1, .01, .12)], [Vector3(-1, .006, 3.12), Vector3(2.1, .01, .12)]]:
		B(top, "hazard" if style not in [1, 2, 8, 9, 11] else l[1], q[1], q[0])
	rail(top, l, Vector3(-2, .02, 3), Vector3(-2, .02, -3))
	rail(top, l, Vector3(-2, .02, -3), Vector3(2, .02, -3))
	rail(top, l, Vector3(2, .02, -3), Vector3(2, .02, 3))
	rail(top, l, Vector3(-2, .02, 3), Vector3(-.02, .02, 3))
	for x in [-.02, 2.0]:
		B(top, l[4], Vector3(.09, 1.16, .09), Vector3(x, .58, 3))
		B(top, "l_green", Vector3(.05, .05, .05), Vector3(x, 1.2, 3))
	B(top, "satin", Vector3(1.0, .34, .02), Vector3(-1.0, .72, 3.05))
	T(top, "STAIR DOWN", .06, "ink", Vector3(-1.0, .79, 3.062))
	T(top, "TO " + below, minf(.06, .8 / (below.length() + 3)), "medred", Vector3(-1.0, .67, 3.062))
	paint(top, 0, Vector2(.8, 1.1), Color(.95, .75, .1), Vector3(1.0, .012, 3.8)).rotation.y += PI
	# the shaft between the ceiling and the floor on top of it
	var h := TALL - .1 - over
	if over > 0 and h > .02:
		for q: Array in [[Vector3(-2.03, 0, 0), Vector3(.05, h, 6.1)], [Vector3(2.03, 0, 0), Vector3(.05, h, 6.1)], [Vector3(0, 0, -3.03), Vector3(4.1, h, .05)], [Vector3(0, 0, 3.03), Vector3(4.1, h, .05)]]:
			B(top, l[3], q[1], q[0] + Vector3(0, -.1 - h / 2, 0))
	weld_(low)
	weld_(top)
	return n
## The way between two floors that goes straight up: what joins the two ends of a ladder, a lift or a hole.
## It stands on the middle of the opening. Seen from there a ladder is at the back, z < 0.
static func bore(kind: String, style := 0, over := 5.0) -> Node3D:
	var n := Node3D.new()
	var l := look(style)
	var low := Node3D.new()
	low.name = "Low"
	n.add_child(low)
	var top := Node3D.new()
	top.name = "Top"
	n.add_child(top)
	var from := over if over > 0 else TALL - .5
	match kind:
		"ladder":
			for x in [-1, 1]:
				B(low, "dozer", Vector3(.05, TALL - 3.3, .06), Vector3(x * .26, (TALL + 3.3) / 2, -.45))
				for y in [3.6, 4.6]:
					B(low, "park", Vector3(.05, .05, .14), Vector3(x * .26, y, -.53))
			for i in range(12, 20):
				L(low, "satin", .016, Vector3(-.26, .2 + i * .27, -.45), Vector3(.26, .2 + i * .27, -.45))
			for i in range(0, 3):
				R(low, "dozer", .4, .014, Vector3(0, 3.7 + i * .42, -.2), Vector3(PI / 2, 0, 0))
			for i in 20:
				var a := i * TAU / 20
				B(top, l[3], Vector3(.2, TALL - .04 - from, .03), Vector3(sin(a) * .6, (TALL - .04 + from) / 2, cos(a) * .6), Vector3(0, a, 0))
			R(top, l[1], .62, .04, Vector3(0, from, 0), Vector3(PI / 2, 0, 0))
			R(top, "satin", .585, .02, Vector3(0, (TALL + from) / 2, 0), Vector3(PI / 2, 0, 0))
			B(top, "l_amber", Vector3(.12, .05, .03), Vector3(0, TALL - .25, .57))
			lamp(top, Color(1, .75, .45), .8, 2.6, Vector3(0, TALL - .4, .2))
		"lift":
			for x in [-1, 1]: # the rails it runs on, and what it hangs from
				B(low, "graphite", Vector3(.07, TALL - 2.5, .1), Vector3(x * .84, (TALL + 2.5) / 2, -.9))
				B(low, "satin", Vector3(.02, TALL - 2.5, .05), Vector3(x * .84, (TALL + 2.5) / 2, -.83))
				L(low, "satin", .012, Vector3(x * .1, 2.5, 0), Vector3(x * .1, TALL, 0))
			for q: Array in [[Vector3(-.96, 0, 0), Vector3(.05, 1, 1.9)], [Vector3(.96, 0, 0), Vector3(.05, 1, 1.9)], [Vector3(0, 0, -.97), Vector3(1.95, 1, .05)], [Vector3(0, 0, .93), Vector3(1.95, 1, .05)]]:
				B(top, l[3], q[1] * Vector3(1, TALL - .04 - 2.6, 1), q[0] + Vector3(0, (TALL - .04 + 2.6) / 2, 0))
				for y in [2.64, 3.9]:
					B(top, l[4], q[1] * Vector3(1, .1, 1) + Vector3(.03, 0, .03), q[0] + Vector3(0, y, 0))
		"fall":
			for i in 22: # broken edges, and bars sticking out of them
				var a := i * TAU / 22
				B(top, "soot", Vector3(.29, TALL - .05 - from + .1 * (i % 3), .12), Vector3(sin(a) * .92, (TALL - .05 + from - .1 * (i % 3)) / 2, cos(a) * .92), Vector3(0, a, 0))
				if i % 3 == 0:
					W(top, "rust" if i % 2 else "satin", .012, [Vector3(sin(a) * .9, TALL - .15, cos(a) * .9), Vector3(sin(a) * .66, TALL - .2, cos(a) * .66), Vector3(sin(a + .1) * .55, TALL - .42, cos(a + .1) * .55)])
			for i in 9: # and what came down lies underneath
				var a := i * 2.4
				M(low, stone(.2 + .04 * (i % 3)), .1 + .03 * (i % 4), Vector3(cos(a) * (.5 + .11 * i), .04, sin(a) * (.5 + .11 * i)), Vector3(1.2, .6, 1), .8, i, 14)
	weld_(low)
	weld_(top)
	return n
static func weld_(n: Node3D) -> void:
	Smith.weld(n, true)
