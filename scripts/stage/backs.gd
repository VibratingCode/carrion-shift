extends Stage
## What a thing looks like from behind and from the sides. A piece is seen from all round here,
## so nothing may end in a blank wall. Everything below is laid out as if you stood behind it:
## x to your right, y up, and z towards you, with 0 at the back of the piece.
static func panel(k: Node3D, f: Variant, x: float, y: float, w: float, h: float, t := .014, nut: Variant = "satin") -> void:
	B(k, f, Vector3(w, h, t), Vector3(x, y, t / 2))
	var s := minf(w, h) * .5 - .025
	for a in [-1, 1]:
		for b in [-1, 1]:
			O(k, nut, .009, Vector3(x + a * (w / 2 - minf(.03, s)), y + b * (h / 2 - minf(.03, s)), t), Vector3(1, 1, .5), 8)
static func louvre(k: Node3D, f: Variant, x: float, y: float, w: float, h: float, n: int) -> void:
	B(k, "ink", Vector3(w, h, .012), Vector3(x, y, .003))
	for i in n:
		B(k, f, Vector3(w * .96, h / n * .5, .02), Vector3(x, y - h / 2 + (i + .5) * h / n, .016), Vector3(.5, 0, 0))
static func plate(k: Node3D, s: String, x: float, y: float, h := .03, f: Variant = "satin", ink: Variant = "ink") -> void:
	B(k, f, Vector3(h * (s.length() * .62 + 1.2), h * 2, .006), Vector3(x, y, .016))
	T(k, s, h, ink, Vector3(x, y, .0205))
## A lead that comes out, falls to the floor and lies there.
static func lead(k: Node3D, x: float, y: float, r := .012, away := .25) -> void:
	C(k, "graphite", r * 2.2, .02, Vector3(x, y, 0), Vector3(PI / 2, 0, 0), 14)
	W(k, "polymer", r, [Vector3(x, y, .01), Vector3(x + .01, y - .02, .07), Vector3(x + .03, y * .4, .09), Vector3(x + .06, r, .13), Vector3(x + away, r, .16), Vector3(x + away * 1.4, r, .08)], 8, 24)
static func coil(k: Node3D, x: float, y: float, w: float, h: float, n: int, f: Variant = "park") -> void:
	for a in [-1, 1]:
		B(k, f, Vector3(.018, h + .06, .02), Vector3(x + a * w * .4, y, .02))
	var p := []
	for i in n:
		var v := y - h / 2 + h * i / (n - 1.0)
		var s := -1 if i % 2 else 1
		p.append(Vector3(x - s * w / 2, v, .045))
		p.append(Vector3(x + s * w / 2, v, .045))
	for i in p.size() - 1:
		L(k, f, .008, p[i], p[i + 1])
	for i in 15:
		L(k, f, .003, Vector3(x - w * .46 + w * .92 * i / 14.0, y - h / 2, .036), Vector3(x - w * .46 + w * .92 * i / 14.0, y + h / 2, .036))
static func boards(k: Node3D, x: float, y: float, w: float, h: float, n: int, dark := .11) -> void:
	for i in n:
		var g := dark * (1.0 + .22 * sin(i * 5.3))
		B(k, K(Color(g * 1.25, g * .72, g * .42), .7), Vector3(w / n - .006, h, .012), Vector3(x - w / 2 + (i + .5) * w / n, y, .004))
static func ribs(k: Node3D, f: Variant, w: float, y: float, h: float, n: int, t := .03) -> void:
	for i in n:
		B(k, f, Vector3(.05, h, t), Vector3(-w / 2 + w * i / (n - 1.0), y, t / 2))
static func seam(k: Node3D, x: float, y: float, w: float, h: float) -> void:
	for a in [-1, 1]:
		B(k, "ink", Vector3(.005, h, .004), Vector3(x + a * w / 2, y, .001))
		B(k, "ink", Vector3(w, .005, .004), Vector3(x, y + a * h / 2, .001))
static func grip(k: Node3D, x: float, y: float, w := .2, f: Variant = "satin") -> void:
	W(k, f, .011, [Vector3(x - w / 2, y, 0), Vector3(x - w / 2, y, .045), Vector3(x + w / 2, y, .045), Vector3(x + w / 2, y, 0)], 8, 18)
static func fan(k: Node3D, x: float, y: float, r: float) -> void:
	C(k, "ink", r, .012, Vector3(x, y, 0), Vector3(PI / 2, 0, 0))
	for i in 5:
		B(k, "park", Vector3(r * .85, r * .3, .006), Vector3(x + cos(i * TAU / 5) * r * .45, y + sin(i * TAU / 5) * r * .45, .016), Vector3(.35, 0, i * TAU / 5))
	for i in 4:
		R(k, "satin", r * (.25 + .25 * i), .004, Vector3(x, y, .032))
	for i in 2:
		L(k, "satin", .005, Vector3(x - r * (1 - i), y - r * i, .034), Vector3(x + r * (1 - i), y + r * i, .034))
## The left and the right side, each seen from its own side.
static func sides(n: Node3D, x: float, f: Callable) -> void:
	for a in [-1, 1]:
		var k := Node3D.new()
		k.position = Vector3(a * x, 0, 0)
		k.rotation.y = a * PI / 2
		n.add_child(k)
		f.call(k, a)
static func finish(n: Node3D, id: String) -> void:
	var z: float = {bloodfridge = .33, drawersm = .55, server = .38, console = .4, vending = .4, fridge = .36, stove = .325, washer = .3, jukebox = .275, arcade = .4, cooler = .17, relay = .275, coldbank = .4, coolunit = .35, locker_ = .25, loo = .5, books = .17, piano = .355, wardrobe = .305, bar = .3, terminal = .3, powerpost = .4, tallclock = .14, altar = .3, safe = .32, pencrate = .825, pencryo = .87, liftcab = .89, wash = .41, workbench = .3, mailbox = .19, transformer = .35, locker = .24, blackboard = .015, hearth = .295, exitsign = 0.0, wtelly = -.05, incubator = .275, dumpster = .62, phonebox = .49, boiler = .6, pentank = 0.0, genset = 0.0, zonesign = -.005, scanner = .85, deadgate = 0.0}.get(id, -1.0)
	if z == -1.0:
		return
	var k := Node3D.new()
	k.position.z = -z
	k.rotation.y = PI
	n.add_child(k)
	match id:
		"bloodfridge":
			coil(k, 0, 1.2, .68, .95, 9, "ink")
			louvre(k, "scrub", 0, .32, .6, .3, 7)
			C(k, "ink", .1, .1, Vector3(.22, .62, .0), Vector3(PI / 2, 0, 0))
			W(k, "coppery", .009, [Vector3(.22, .62, .09), Vector3(.3, .7, .08), Vector3(.34, .73, .045)])
			plate(k, "4 C  KEEP SHUT", -.12, 1.83, .035)
			lead(k, -.3, .4)
			sides(n, .425, func(q: Node3D, a: int) -> void:
				seam(q, .02, .95, .5, 1.75)
				louvre(q, "scrub", .02, .25, .34, .18, 5)
				if a > 0:
					T(q, "+", .4, "medred", Vector3(.02, 1.3, .004)))
		"drawersm":
			for x in [-1, 1]:
				panel(k, "scrub", x * .43, .95, .8, 1.75)
			fan(k, .43, 1.35, .24)
			fan(k, -.43, 1.35, .24)
			for x in [-.6, -.43, -.26]:
				W(k, "coppery", .016, [Vector3(x, .3, .01), Vector3(x, .3, .06), Vector3(x + .04, .7, .07), Vector3(x + .9, .72, .07), Vector3(x + .92, .45, .06), Vector3(x + .92, .45, .01)])
			plate(k, "MORTUARY 2", .43, .92, .045)
			lead(k, .75, .25, .015)
			sides(n, .875, func(q: Node3D, _a: int) -> void:
				panel(q, "scrub", .1, .95, .8, 1.7)
				grip(q, .1, 1.45, .3))
		"server":
			B(k, "park", Vector3(.6, 1.9, .015), Vector3(0, 1.03, .01))
			for i in 5:
				louvre(k, "graphite", 0, .32 + i * .36, .5, .28, 9)
			B(k, "satin", Vector3(.02, .16, .03), Vector3(.27, 1.05, .03))
			for i in 9:
				W(k, ["cylblue", "polymer", "dozer", "cylgreen", "flare"][i % 5], .008, [Vector3(-.27, 1.95 - i * .16, .02), Vector3(-.3, 1.9 - i * .16, .06), Vector3(-.31 + .008 * i, .5, .06), Vector3(-.28 + .02 * i, .02, .05), Vector3(-.2 + .05 * i, .01, .12 + .02 * (i % 3))], 6, 18)
			sides(n, .35, func(q: Node3D, _a: int) -> void:
				panel(q, "park", 0, 1.5, .7, .9)
				panel(q, "park", 0, .52, .7, .9)
				louvre(q, "graphite", 0, 1.75, .4, .2, 6))
		"console":
			for x in [-1, 1]:
				panel(k, "hull", x * .42, .95, .78, .85)
				louvre(k, "hull", x * .42, 1.13, .5, .26, 6)
				grip(k, x * .42, .82)
			B(k, "park", Vector3(1.6, .28, .05), Vector3(0, .28, .02))
			for i in 7:
				C(k, ["satin", "brassy"][i % 2], .035, .05, Vector3(-.6 + i * .2, .28, .04), Vector3(PI / 2, 0, 0), 14)
				if i % 3 != 1:
					W(k, "polymer", .018, [Vector3(-.6 + i * .2, .28, .08), Vector3(-.6 + i * .2, .25, .16), Vector3(-.58 + i * .19, .03, .17), Vector3(-.4 + i * .15, .018, .3)])
			sides(n, .85, func(q: Node3D, _a: int) -> void:
				panel(q, "hull", .12, .5, .4, .6)
				louvre(q, "hull", .12, .5, .28, .2, 5))
		"vending":
			panel(k, "medred", 0, 1.45, .84, .85)
			louvre(k, "graphite", 0, .5, .74, .6, 12)
			fan(k, .2, 1.45, .17)
			plate(k, "NO CREDIT", -.2, 1.7, .04, "dozer")
			lead(k, -.36, .2)
			sides(n, .475, func(q: Node3D, a: int) -> void:
				for i in 3:
					B(q, "stencil", Vector3(.7, .035, .004), Vector3(0, 1.62 + i * .06, .001), Vector3(0, 0, .12 * a))
				T(q, "ICE COLD", .13, "stencil", Vector3(0, 1.3, .004), Vector3(0, 0, .12 * a))
				louvre(q, "medred", 0, .3, .5, .24, 6))
		"fridge":
			coil(k, 0, 1.15, .62, 1.0, 11)
			B(k, "ink", Vector3(.66, .32, .02), Vector3(0, .32, -.002))
			O(k, "graphite", .11, Vector3(.12, .29, .03), Vector3(1.2, .95, .8))
			W(k, "coppery", .008, [Vector3(.2, .36, .08), Vector3(.28, .44, .08), Vector3(.31, .6, .05)])
			lead(k, -.24, .3)
		"stove":
			panel(k, K(Color(.3, .3, .3), .5, .7), 0, .55, .62, .55)
			louvre(k, "satin", 0, .72, .4, .1, 4)
			C(k, "brassy", .025, .05, Vector3(.24, .16, 0), Vector3(PI / 2, 0, 0))
			W(k, "dozer", .016, [Vector3(.24, .16, .05), Vector3(.24, .13, .12), Vector3(.1, .02, .13), Vector3(-.2, .016, .1)])
			sides(n, .375, func(q: Node3D, _a: int) -> void: seam(q, 0, .48, .5, .62))
		"washer":
			panel(k, K(Color(.3, .3, .3), .5, .7), 0, .42, .5, .6)
			C(k, "ink", .15, .02, Vector3(0, .42, .012), Vector3(PI / 2, 0, 0))
			for q in [[-.2, "cylblue"], [.2, "crimson"]]:
				C(k, q[1], .022, .05, Vector3(q[0], .79, 0), Vector3(PI / 2, 0, 0), 12)
				W(k, "polymer", .013, [Vector3(q[0], .79, .05), Vector3(q[0], .74, .1), Vector3(q[0] * 1.2, .3, .09), Vector3(q[0] * 1.3, .02, .12)])
			W(k, K(Color(.4, .4, .4)), .022, [Vector3(.05, .1, 0), Vector3(.05, .12, .08), Vector3(-.05, .5, .1), Vector3(-.08, .85, .08), Vector3(-.08, .9, .02)])
			sides(n, .325, func(q: Node3D, _a: int) -> void: seam(q, 0, .45, .42, .6))
		"jukebox":
			boards(k, 0, .72, .7, 1.0, 7)
			louvre(k, "burl", 0, .85, .46, .34, 7)
			B(k, "brassy", Vector3(.2, .1, .006), Vector3(0, .4, .014))
			T(k, "No. 1015", .03, "ink", Vector3(0, .4, .018))
			lead(k, .25, .2)
			sides(n, .42, func(q: Node3D, _a: int) -> void:
				for y in [.2, .5, .8]:
					B(q, "gilt", Vector3(.46, .02, .012), Vector3(0, y, .004))
				louvre(q, "gilt", 0, .65, .3, .2, 6))
		"arcade":
			panel(k, "ink", 0, .95, .54, 1.2)
			louvre(k, "park", 0, 1.35, .4, .2, 6)
			louvre(k, "park", 0, .5, .4, .14, 4)
			C(k, "brassy", .02, .02, Vector3(.2, .95, .01), Vector3(PI / 2, 0, 0), 12)
			lead(k, -.2, .2)
			sides(n, .34, func(q: Node3D, a: int) -> void:
				var s := -a * .12
				for i in 3:
					B(q, ["l_violet", "l_pink", "l_cyan"][i], Vector3(.032, .6, .006), Vector3(-s * .2 - .07 + i * .07, .42, .003), Vector3(0, 0, .22 * a))
				O(q, "l_pink", .05, Vector3(-s, 1.28, 0), Vector3(1.4, 1, .12))
				for x in [-1, 1]:
					O(q, "ink", .014, Vector3(-s + x * .028, 1.285, .006), Vector3(1, 1, .3), 10)
					B(q, "l_pink", Vector3(.02, .05, .005), Vector3(-s + x * .04, 1.225, .001)))
		"cooler":
			coil(k, 0, .6, .24, .5, 7)
			B(k, "ink", Vector3(.26, .2, .012), Vector3(0, .17, 0))
			O(k, "graphite", .06, Vector3(.03, .15, .02))
			lead(k, -.08, .15, .009, .18)
			sides(n, .17, func(q: Node3D, _a: int) -> void: louvre(q, "ceramic", 0, .22, .2, .2, 6))
		"relay":
			for x in [-1, 1]:
				panel(k, "ceramic", x * .24, .95, .45, 1.6)
			louvre(k, "park", -.24, 1.5, .34, .22, 6)
			louvre(k, "park", .24, 1.5, .34, .22, 6)
			B(k, "hazard", Vector3(.9, .06, .008), Vector3(0, 1.2, .014))
			for i in 4:
				C(k, "park", .035, .04, Vector3(-.3 + i * .2, .3, .012), Vector3(PI / 2, 0, 0), 14)
				W(k, ["polymer", "crimson", "polymer", "cylblue"][i], .022, [Vector3(-.3 + i * .2, .3, .05), Vector3(-.3 + i * .2, .26, .13), Vector3(-.28 + i * .19, .04, .13), Vector3(-.2 + i * .16, .022, .28)])
			sides(n, .5, func(q: Node3D, _a: int) -> void:
				panel(q, "ceramic", 0, 1.0, .46, 1.5)
				louvre(q, "park", 0, 1.45, .32, .2, 6))
		"coldbank":
			for i in 3:
				panel(k, "scrub", -.55 + i * .55, 1.35, .52, 1.2)
				fan(k, -.55 + i * .55, 1.5, .18)
				W(k, "rime", .024, [Vector3(-.55 + i * .55, 2.08, .03), Vector3(-.5 + i * .55, 1.2, .06), Vector3(-.45 + i * .55, .62, .06), Vector3(-.45 + i * .55, .5, .0)])
			louvre(k, "park", 0, .35, 1.5, .38, 8)
			sides(n, .85, func(q: Node3D, _a: int) -> void:
				panel(q, "scrub", .05, 1.1, .6, 1.8)
				T(q, "-80", .2, "teal", Vector3(.05, 1.5, .018))
				grip(q, .05, 1.0, .26))
		"coolunit":
			B(k, "ink", Vector3(1.36, 1.1, .01), Vector3(0, .9, 0))
			for i in 34:
				B(k, "satin", Vector3(.006, 1.08, .02), Vector3(-.66 + i * .04, .9, .01))
			for i in 5:
				L(k, "coppery", .012, Vector3(-.7, .5 + i * .2, .022), Vector3(.7, .5 + i * .2, .022))
			for x in [-1, 1]:
				B(k, "scrub", Vector3(.06, 1.42, .04), Vector3(x * .71, .8, .015))
			plate(k, "R-407", .5, .2, .04)
			sides(n, .75, func(q: Node3D, _a: int) -> void:
				panel(q, "scrub", 0, .85, .6, 1.2)
				grip(q, 0, 1.1, .24))
		"locker_":
			ribs(k, "hull", .68, .9, 1.68, 4, .018)
			for i in 3:
				B(k, "hull", Vector3(.7, .035, .014), Vector3(0, .3 + i * .6, .006))
			T(k, "PROPERTY OF THE PIT", .038, "stencil", Vector3(0, 1.36, .02))
			sides(n, .375, func(q: Node3D, _a: int) -> void:
				B(q, "hull", Vector3(.38, 1.6, .012), Vector3(0, .9, .003))
				louvre(q, "hull", 0, 1.5, .24, .14, 5)
				grip(q, 0, 1.0, .16))
		"loo":
			ribs(k, "cylblue", .92, 1.03, 1.8, 6, .035)
			louvre(k, "polymer", 0, 1.75, .7, .16, 5)
			B(k, "ink", Vector3(.5, .3, .02), Vector3(0, .35, .02))
			C(k, "satin", .07, .06, Vector3(0, .35, .03), Vector3(PI / 2, 0, 0))
			sides(n, .525, func(q: Node3D, _a: int) -> void:
				ribs(q, "cylblue", .8, 1.03, 1.75, 5, .035)
				louvre(q, "polymer", 0, 1.75, .6, .16, 5))
		"books":
			boards(k, 0, 1.03, 1.22, 1.96, 9, .09)
			for y in [.35, 1.03, 1.7]:
				B(k, K(Color(.16, .09, .05), .6), Vector3(1.24, .07, .02), Vector3(0, y, .015))
			B(k, "paper", Vector3(.16, .11, .003), Vector3(.35, 1.4, .013), Vector3(0, 0, .08))
			sides(n, .64, func(q: Node3D, _a: int) -> void:
				for y in [.55, 1.5]:
					B(q, K(Color(.2, .115, .065), .5), Vector3(.24, .8, .012), Vector3(0, y, .004)))
		"piano":
			B(k, K(Color(.23, .17, .1), .95), Vector3(1.3, .95, .008), Vector3(0, .64, .003))
			for x in 5:
				B(k, "burl", Vector3(.08, 1.12, .05), Vector3(-.68 + x * .34, .62, .02))
			for y in [.12, 1.12]:
				B(k, "burl", Vector3(1.45, .09, .055), Vector3(0, y, .02))
			for x in [-1, 1]:
				grip(k, x * .5, .95, .16, "brassy")
			sides(n, .75, func(q: Node3D, a: int) -> void:
				B(q, "ink", Vector3(.22, .8, .01), Vector3(a * .18, .7, .003)))
		"wardrobe":
			boards(k, 0, 1.05, 1.16, 1.9, 8, .1)
			for y in [.3, 1.05, 1.8]:
				B(k, K(Color(.17, .1, .06), .6), Vector3(1.18, .08, .022), Vector3(0, y, .015))
			B(k, K(Color(.17, .1, .06), .6), Vector3(1.6, .08, .02), Vector3(0, 1.05, .012), Vector3(0, 0, .9))
			sides(n, .6, func(q: Node3D, _a: int) -> void:
				for y in [.6, 1.5]:
					B(q, K(Color(.2, .115, .066), .5), Vector3(.36, .8, .014), Vector3(.03, y, .004)))
		"bar":
			for x in [-1, 0, 1]:
				B(k, "burl", Vector3(.06, .98, .2), Vector3(x * .88, .5, .1))
			for y in [.06, .5]:
				B(k, "burl", Vector3(1.82, .035, .2), Vector3(0, y, .1))
			B(k, "ink", Vector3(1.8, .95, .01), Vector3(0, .5, .003))
			B(k, "blackmarble", Vector3(1.92, .05, .26), Vector3(0, 1.02, .12))
			for i in 14:
				var x := -.8 + i * .123
				if absf(x) > .05:
					V(k, ["cylgreen", "burl", "crimson", "ivclear", "brassy"][(i * 3) % 5], [[0, .035], [.17, .035], [.22, .014], [.29, .014], [.29, 0]], Vector3(x, .08 if i % 2 else .52, .11), Vector3(), 12)
			for i in 10:
				var x := -.76 + i * .165
				if absf(x) > .06:
					V(k, "ivclear", [[0, .03], [.09, .036], [.09, 0]], Vector3(x, .52 if i % 2 else .08, .16), Vector3(), 12)
			sides(n, .925, func(q: Node3D, a: int) -> void:
				B(q, "oxblood", Vector3(.36, .74, .012), Vector3(a * .05, .52, .004)))
		"terminal":
			panel(k, "park", 0, 1.1, .54, .75)
			louvre(k, "park", 0, 1.3, .4, .2, 6)
			B(k, "ink", Vector3(.4, .2, .01), Vector3(0, .95, .013))
			for i in 5:
				B(k, ["satin", "brassy"][i % 2], Vector3(.045, .03, .02), Vector3(-.14 + i * .07, .95, .024))
			for i in 2:
				W(k, ["cylblue", "flare"][i], .009, [Vector3(-.07 + i * .14, .95, .04), Vector3(-.07 + i * .14, .85, .09), Vector3(-.02 + i * .05, .3, .07), Vector3(i * .05, .14, .02)])
			sides(n, .34, func(q: Node3D, a: int) -> void:
				panel(q, "park", a * .06, .42, .36, .55)
				louvre(q, "park", a * .16, 1.2, .16, .3, 7))
		"powerpost":
			panel(k, "park", 0, 1.15, .8, .9)
			louvre(k, "graphite", 0, 1.35, .6, .3, 8)
			plate(k, "HIGH VOLTAGE", 0, 1.02, .04, "dozer")
			for x in [-1, 1]:
				C(k, "coppery", .05, .06, Vector3(x * .32, .35, 0), Vector3(PI / 2, 0, 0))
			sides(n, .5, func(q: Node3D, _a: int) -> void:
				panel(q, "park", 0, .36, .6, .5)
				B(q, "hazard", Vector3(.7, .05, .008), Vector3(0, .07, .003)))
		"tallclock":
			boards(k, 0, .95, .36, 1.02, 3, .1)
			B(k, K(Color(.17, .1, .06), .6), Vector3(.2, .5, .012), Vector3(0, 1.05, .012))
			C(k, "brassy", .012, .02, Vector3(.07, 1.05, .015), Vector3(PI / 2, 0, 0), 10)
			sides(n, .2, func(q: Node3D, _a: int) -> void:
				B(q, K(Color(.2, .115, .066), .5), Vector3(.16, .85, .012), Vector3(0, .95, .003)))
		"altar":
			B(k, stone(.2), Vector3(.12, .52, .03), Vector3(0, .42, .01))
			B(k, stone(.2), Vector3(.34, .1, .03), Vector3(0, .32, .01))
			for x in [-1, 1]:
				B(k, stone(.24), Vector3(.1, .62, .05), Vector3(x * .64, .42, .015))
				R(k, "ivred", .13, .008, Vector3(x * .38, .43, .006))
				for i in 3:
					L(k, "ivred", .006, Vector3(x * .38 + cos(i * 2.094 + .52) * .13, .43 + sin(i * 2.094 + .52) * .13, .006), Vector3(x * .38 + cos((i + 1) * 2.094 + .52) * .13, .43 + sin((i + 1) * 2.094 + .52) * .13, .006))
		"safe":
			panel(k, "gunblue", 0, .5, .6, .74, .02)
			for i in 5:
				for y in [.08, .92]:
					O(k, "satin", .014, Vector3(-.32 + i * .16, y, 0), Vector3(1, 1, .6), 10)
			plate(k, "340 KG", 0, .62, .04, "brassy")
			for i in 3:
				L(k, "satin", .004, Vector3(-.2 + i * .06, .25, .022), Vector3(-.05 + i * .09, .42, .022))
			sides(n, .375, func(q: Node3D, _a: int) -> void:
				for y in [.1, .9]:
					for i in 4:
						O(q, "satin", .013, Vector3(-.22 + i * .146, y, 0), Vector3(1, 1, .6), 10))
		"pencrate":
			ribs(k, "park", 1.36, 1, 1.68, 5, .05)
			for y in [.55, 1.45]:
				B(k, "slate", Vector3(1.46, .1, .04), Vector3(0, y, .035))
			var board := Node3D.new()
			k.add_child(board)
			board.position.z = .07
			plate(board, "DO NOT FEED", 0, 1.0, .1, "paper", "medred")
			for i in 4:
				C(k, "ink", .035, .01, Vector3(-.45 + i * .3, 1.7, .0), Vector3(PI / 2, 0, 0), 14)
		"pencryo":
			panel(k, "ceramic", 0, 1.7, .9, 1.5)
			fan(k, 0, 1.95, .3)
			louvre(k, "park", 0, 1.3, .7, .3, 8)
			for x in [-1, 1]:
				V(k, "cylblue", [[0, .1], [.6, .1], [.68, .05], [.72, .03], [.72, 0]], Vector3(x * .3, .12, .13))
				W(k, "rime", .018, [Vector3(x * .3, .84, .13), Vector3(x * .3, .95, .12), Vector3(x * .36, 1.0, .05), Vector3(x * .36, 1.02, 0)])
			plate(k, "LN2", 0, 2.32, .06, "satin", "teal")
		"liftcab":
			ribs(k, "park", 1.7, 1.28, 2.4, 4, .05)
			for y in [.3, 1.28, 2.3]:
				B(k, "park", Vector3(1.75, .07, .05), Vector3(0, y, .025))
			B(k, "titan", Vector3(.14, 2.56, .07), Vector3(0, 1.28, .06))
			C(k, "graphite", .16, .08, Vector3(0, 2.35, .06), Vector3(PI / 2, 0, 0))
			for x in [-1, 1]:
				L(k, "satin", .008, Vector3(x * .1, 2.35, .16), Vector3(x * .1, .05, .1))
			sides(n, .92, func(q: Node3D, _a: int) -> void:
				ribs(q, "park", 1.5, 1.28, 2.4, 4, .04)
				B(q, "titan", Vector3(.16, 2.5, .05), Vector3(0, 1.28, .04))
				for y in [.4, 2.1]:
					C(q, "polymer", .06, .05, Vector3(0, y, .06), Vector3(PI / 2, 0, 0)))
		"wash":
			for x in [-1, 1]:
				L(k, "coppery", .018, Vector3(x * .12, .06, .03), Vector3(x * .12, 1.25, .03))
				R(k, ["cylblue", "crimson"][int(x > 0)], .04, .009, Vector3(x * .12, .9, .075))
				L(k, "brassy", .01, Vector3(x * .12, .9, .03), Vector3(x * .12, .9, .075))
			B(k, "satin", Vector3(.34, .08, .06), Vector3(0, 1.28, .03))
			L(k, "coppery", .02, Vector3(0, 1.3, .03), Vector3(0, 1.95, .03))
			for y in [.5, 1.6]:
				B(k, "park", Vector3(.7, .05, .03), Vector3(0, y, .01))
		"workbench":
			for x in [-1, 1]:
				B(k, "park", Vector3(.06, .85, .03), Vector3(x * .6, 1.35, .05))
			for i in 9:
				for j in 3:
					O(k, "satin", .006, Vector3(-.7 + i * .175, 1.1 + j * .22, .045), Vector3(1, 1, .4), 6)
			L(k, "park", .012, Vector3(-.74, .15, .0), Vector3(.74, .8, .0))
			L(k, "park", .012, Vector3(.74, .15, -.01), Vector3(-.74, .8, -.01))
		"mailbox":
			for q in [[.35, 0], [.62, 0], [.95, 0]]:
				R(n, "medred", .192, .008, Vector3(0, q[0], 0), Vector3(PI / 2, 0, 0))
			B(k, "gilt", Vector3(.1, .02, .012), Vector3(0, .84, .004))
			T(k, "1893", .05, "gilt", Vector3(0, .77, .006))
			R(k, "gilt", .05, .006, Vector3(0, .77, .001))
		"transformer":
			ribs(k, "slate", .8, .7, .95, 9, .06)
			C(k, "satin", .035, .06, Vector3(.4, .28, 0), Vector3(PI / 2, 0, 0))
			R(k, "crimson", .04, .008, Vector3(.4, .28, .07))
			plate(k, "OIL 400 L", -.05, 1.19, .035, "satin")
		"locker":
			for i in 3:
				panel(k, "slate", -.37 + i * .37, .97, .32, 1.7, .01)
				louvre(k, "slate", -.37 + i * .37, 1.6, .2, .12, 4)
			sides(n, .55, func(q: Node3D, _a: int) -> void:
				B(q, "slate", Vector3(.34, 1.6, .012), Vector3(-.0, .97, .003)))
		"blackboard":
			T(k, "I will not go down there", .085, "paper", Vector3(-.1, 1.68, .004), Vector3(0, 0, .01))
			T(k, "I will not go down there", .085, "paper", Vector3(-.08, 1.52, .004), Vector3(0, 0, -.01))
			T(k, "I will not go down th", .085, "paper", Vector3(-.16, 1.36, .004), Vector3(0, 0, .015))
			T(k, "I will go", .11, "paper", Vector3(-.4, 1.15, .004), Vector3(0, 0, -.03))
			B(k, wood_(), Vector3(1.6, .03, .07), Vector3(0, .88, .03))
			B(k, "canvas", Vector3(.14, .035, .05), Vector3(.45, .91, .035))
		"hearth":
			for y in 9:
				for i in 6 + y % 2:
					var w := .24 if y % 2 == 0 or i in range(1, 6) else .115
					var x := -.62 + i * .248 if y % 2 == 0 else clampf(-.744 + i * .248, -.682, .682)
					B(k, K(Color(.2 + .05 * sin(i * 3 + y * 7), .075, .05), .95), Vector3(w, .115, .05), Vector3(x, .1 + y * .125, .002))
			B(k, "soot", Vector3(.26, .2, .02), Vector3(0, .25, .025))
			C(k, "ink", .014, .02, Vector3(.08, .25, .03), Vector3(PI / 2, 0, 0), 10)
		"wtelly":
			B(k, "ink", Vector3(.5, .4, .03), Vector3(0, 2.05, .0))
			louvre(k, "graphite", 0, 2.16, .4, .14, 5)
			B(k, "park", Vector3(.2, .2, .05), Vector3(0, 1.95, .02))
		"incubator":
			panel(k, "scrub", 0, .42, .8, .4)
			louvre(k, "scrub", .15, .44, .36, .18, 5)
			for i in 2:
				W(k, ["teal", "ivclear"][i], .013, [Vector3(-.2 - i * .08, .5, .01), Vector3(-.2 - i * .08, .5, .08), Vector3(-.24 - i * .08, .25, .1), Vector3(-.36, .1 + i * .05, .04)])
			V(k, "cylgreen", [[0, .06], [.3, .06], [.36, .02], [.4, .02], [.4, 0]], Vector3(-.38, .16, .08), Vector3(), 18)
		"dumpster":
			for i in 5:
				B(k, "cylgreen", Vector3(.05, .85, .05), Vector3(-.7 + i * .35, .72, .005), Vector3(-.02, 0, 0))
			T(k, "WE COUNT THEM", .13, "stencil", Vector3(0, .72, .034), Vector3(-.02, 0, 0))
		"phonebox":
			B(k, "graphite", Vector3(.3, .4, .02), Vector3(0, 1.4, -.03))
		"exitsign":
			B(k, "satin", Vector3(.3, .1, .008), Vector3(0, 2.05, .001))
		"zonesign":
			T(k, "RESTRICTED", .2, "stencil", Vector3(0, 1.72, .012))
			for x in [-1, 1]:
				for y in [1.42, 2.02]:
					O(k, "satin", .018, Vector3(x * .88, y, .01), Vector3(1, 1, .5), 10)
static func wood_() -> Material:
	return K(Color(.2, .115, .067), .5)
