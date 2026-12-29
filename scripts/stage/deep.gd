extends Stage
## Far underground: machines, mission pieces, ways between floors, and turrets.
static func post(n: Node3D, f := "slate") -> Node3D:
	V(n, "park", [[0, .42], [.05, .42], [.09, .3], [.16, .24], [.16, 0]])
	for i in 4:
		var a := i * TAU / 4 + PI / 4
		S(n, f, [[0, 0], [.2, 0], [.2, .05], [.02, .2]], .08, Vector3(cos(a) * .22, .02, sin(a) * .22), Vector3(0, PI / 2 - a, 0), .01)
		bolts(n, "satin", .018, [Vector3(cos(a) * .38, .08, sin(a) * .38)])
	C(n, "graphite", .13, .42, Vector3(0, .14, 0))
	R(n, "satin", .15, .016, Vector3(0, .5, 0), Vector3(PI / 2, 0, 0))
	return hub(n, ["aim", 0], Vector3(0, .58, 0))
static func handles(n: Node3D, x: float, y: float, f := "alert") -> void:
	for s in [-1, 1]:
		W(n, f, .018, [Vector3(s * x, y, -.13), Vector3(s * (x + .08), y + .02, -.1), Vector3(s * (x + .08), y + .02, .1), Vector3(s * x, y, .13)])
static func stairs() -> GDScript: return load("res://scripts/stage/stairs.gd")
static func build(n: Node3D, id: String) -> void:
	match id:
		"deadgate":
			for x in [-1, 1]:
				S(n, "park", [[-.3, 0], [.3, 0], [.24, 2.5], [-.24, 2.5]], .3, Vector3(x * .88, 0, 0), Vector3(), .03)
				B(n, "hazard", Vector3(.31, .3, .5), Vector3(x * .88, .5, 0))
			B(n, "park", Vector3(2.05, .35, .6), Vector3(0, 2.45, 0))
			for x in [-1, 1]:
				B(n, "slate", Vector3(.74, 2.2, .16), Vector3(x * .37, 1.12, .02 * x), Vector3(0, 0, .02 if x > 0 else 0.0))
				for y in 4:
					B(n, "titan", Vector3(.6, .08, .2), Vector3(x * .37, .35 + y * .52, .02 * x))
			for q in [[-.3, .05], [.25, -.04], [0, .06]]:
				B(n, "scrap", Vector3(1.6, .14, .05), Vector3(0, 1.2 + q[0] * 2, .15), Vector3(0, 0, q[1] * 3))
			C(n, "l_red", .07, .05, Vector3(0, 2.45, .3), Vector3(PI / 2, 0, 0))
			T(n, "SEALED", .16, "stencil", Vector3(-.37, 1.42, .125), Vector3(0, 0, .04))
			lamp(n, Color(1, .1, .05), 1.3, 3.5, Vector3(0, 2.3, .7))
		"coldbank":
			B(n, "scrub", Vector3(1.7, 2.1, .7), Vector3(0, 1.05, -.05))
			for x in 3:
				for y in 3:
					var p := Vector3(-.54 + x * .54, .42 + y * .62, .3)
					C(n, "titan", .24, .1, p, Vector3(PI / 2, 0, 0), 40)
					C(n, "ink", .19, .015, p + Vector3(0, 0, .095), Vector3(PI / 2, 0, 0), 40)
					if (x + y) % 3 != 1:
						O(n, "belly", .1, p + Vector3(0, -.01, .07), Vector3(.85, 1.05, .5))
						for s in [-1, 1]:
							O(n, "ink", .017, p + Vector3(s * .035, .01, .115), Vector3(1.2, .7, .4), 10)
						O(n, glass(Color(.55, .9, 1), .25), .195, p + Vector3(0, 0, .1), Vector3(1, 1, .25))
					C(n, "l_cyan" if (x + y) % 3 != 1 else "l_red", .014, .012, p + Vector3(.2, .22, .06), Vector3(PI / 2, 0, 0), 10)
					T(n, "%d%d" % [y + 1, x + 4], .055, "ink", p + Vector3(-.2, .24, .055))
			for i in 3:
				W(n, "polymer", .03, [Vector3(-.5 + i * .5, 2.05, -.1), Vector3(-.5 + i * .5, 2.3, -.1), Vector3(-.4 + i * .5, 2.4, -.3)])
			lamp(n, Color(.5, .85, 1), 1.5, 3.5, Vector3(0, 1.2, .8))
		"reactor":
			V(n, "park", [[0, 1.25], [.15, 1.3], [.4, 1.1], [.5, .8], [.5, 0]], Vector3(), Vector3(), 12)
			V(n, "park", [[2.7, 0], [2.7, .8], [2.85, 1.1], [3.1, 1.2], [3.25, .7], [3.25, 0]], Vector3(), Vector3(), 12)
			C(n, "l_cyan", .27, 2.2, Vector3(0, .5, 0))
			V(n, glass(Color(.4, .9, 1), .2), [[.5, .52], [2.7, .52]], Vector3(), Vector3(), 40)
			for i in 3:
				var h := hub(n, ["spin", .7 * (1 if i % 2 else -1)], Vector3(0, .95 + i * .62, 0))
				R(h, "titan", .72, .055, Vector3(), Vector3(PI / 2, 0, 0), 48)
				for k in 6:
					var a := k * TAU / 6
					B(h, "graphite", Vector3(.16, .17, .22), Vector3(cos(a) * .74, 0, sin(a) * .74), Vector3(0, -a, 0))
					B(h, "l_cyan", Vector3(.02, .1, .1), Vector3(cos(a) * .83, 0, sin(a) * .83), Vector3(0, -a, 0))
			for i in 4:
				var a := i * TAU / 4 + PI / 4
				W(n, "slate", .08, [Vector3(cos(a) * 1.0, .3, sin(a) * 1.0), Vector3(cos(a) * 1.15, 1.6, sin(a) * 1.15), Vector3(cos(a) * .95, 2.9, sin(a) * .95)])
				W(n, "coppery", .035, [Vector3(cos(a + .3) * 1.1, .3, sin(a + .3) * 1.1), Vector3(cos(a + .3) * 1.35, .5, sin(a + .3) * 1.35), Vector3(cos(a + .3) * 1.4, .05, sin(a + .3) * 1.4)])
			lamp(n, Color(.4, .85, 1), 4.5, 8, Vector3(0, 1.6, 1.0))
			lamp(n, Color(.4, .85, 1), 3, 7, Vector3(0, 1.6, -1.0))
		"turbine":
			B(n, "park", Vector3(1.4, .3, 2.2), Vector3(0, .15, 0))
			V(n, "cylblue", [[-.9, .4], [-.6, .72], [.3, .78], [.9, .5], [1.0, .5], [1.0, .4]], Vector3(0, 1.0, 0), Vector3(PI / 2, 0, 0), 46)
			for z in [-.6, -.1, .4]:
				R(n, "titan", .79 - .04 * absf(z), .03, Vector3(0, 1.0, z))
			for i in 12:
				var a := i * TAU / 12
				bolts(n, "satin", .022, [Vector3(cos(a) * .82, 1.0 + sin(a) * .82, -.1)])
			var h := hub(n, ["spinz", 6.0], Vector3(0, 1.0, 1.0))
			V(h, "titan", [[-.05, .14], [.05, .13], [.2, 0]], Vector3(), Vector3(PI / 2, 0, 0))
			for i in 14:
				var a := i * TAU / 14
				B(h, "titan", Vector3(.26, .07, .012), Vector3(cos(a) * .25, sin(a) * .25, 0), Vector3(.6, 0, a))
			C(n, "slate", .2, .8, Vector3(0, 1.0, -.9), Vector3(-PI / 2, 0, 0))
			for x in [-1, 1]:
				L(n, "coppery", .05, Vector3(x * .5, .3, -.6), Vector3(x * .7, 1.2, -.6))
			T(n, "2", .4, "stencil", Vector3(.79, 1.05, .15), Vector3(0, PI / 2, 0))
		"coolunit":
			B(n, "scrub", Vector3(1.5, 1.5, .7), Vector3(0, .8, 0))
			B(n, "park", Vector3(1.55, .08, .75), Vector3(0, .04, 0))
			for x in [-1, 1]:
				C(n, "ink", .32, .02, Vector3(x * .36, 1.0, .345), Vector3(PI / 2, 0, 0))
				for i in 5:
					R(n, "satin", .06 + i * .062, .005, Vector3(x * .36, 1.0, .41))
				var h := hub(n, ["spinz", 8.0 * x], Vector3(x * .36, 1.0, .385))
				C(h, "slate", .06, .02, Vector3(), Vector3(PI / 2, 0, 0))
				for i in 4:
					var a := i * TAU / 4
					B(h, "titan", Vector3(.24, .1, .008), Vector3(cos(a) * .17, sin(a) * .17, 0), Vector3(.4, 0, a))
			for i in 10:
				B(n, "ink", Vector3(1.3, .015, .02), Vector3(0, .2 + i * .035, .35))
			W(n, "coppery", .035, [Vector3(.6, 1.5, 0), Vector3(.6, 1.75, 0), Vector3(.75, 1.8, -.2), Vector3(.8, .1, -.3)])
			screen(n, 0, Vector2(.16, .08), Color(.4, .8, 1), Vector3(0, 1.45, .352))
		"column":
			B(n, stone(.24), Vector3(1.0, .35, 1.0), Vector3(0, .17, 0))
			B(n, stone(.28), Vector3(.7, 3.2, .7), Vector3(0, 1.7, 0))
			for x in [-1, 1]:
				for z in [-1, 1]:
					B(n, "park", Vector3(.12, 3.2, .12), Vector3(x * .34, 1.7, z * .34))
			for y in [.6, 1.6, 2.6]:
				B(n, "park", Vector3(.84, .12, .84), Vector3(0, y, 0))
			B(n, "hazard", Vector3(.72, .3, .72), Vector3(0, 1.1, 0))
			T(n, "C4", .25, "stencil", Vector3(0, 2.1, .357))
		"piperun":
			for i in 3:
				var f: String = ["alert", "coppery", "slate"][i]
				L(n, f, .11 - .02 * i, Vector3(-1.0, .35 + i * .32, -.05 * i), Vector3(1.0, .35 + i * .32, -.05 * i))
				for x in [-.98, 0, .98]:
					C(n, f, .16 - .02 * i, .05, Vector3(x - .025, .35 + i * .32, -.05 * i), Vector3(0, 0, -PI / 2))
			for x in [-.55, .55]:
				B(n, "park", Vector3(.08, 1.2, .1), Vector3(x, .6, -.25))
				for i in 3:
					L(n, "park", .02, Vector3(x, .35 + i * .32, -.2), Vector3(x, .35 + i * .32, 0))
			L(n, "satin", .02, Vector3(.28, .35, .05), Vector3(.28, .35, .3))
			R(n, "dozer", .14, .018, Vector3(.28, .35, .3))
			for i in 3:
				var a := i * TAU / 3
				L(n, "dozer", .012, Vector3(.28, .35, .3), Vector3(.28 + cos(a) * .14, .35 + sin(a) * .14, .3))
		"railing":
			for x in [-.95, 0, .95]:
				B(n, "dozer", Vector3(.05, 1.05, .05), Vector3(x, .53, 0))
				B(n, "park", Vector3(.14, .02, .14), Vector3(x, .01, 0))
			for y in [.55, 1.05]:
				L(n, "dozer", .025, Vector3(-1.0, y, 0), Vector3(1.0, y, 0))
			B(n, "dozer", Vector3(2.0, .12, .015), Vector3(0, .08, 0))
		"arch":
			for x in [-1, 1]:
				S(n, "titan", [[-.25, 0], [.25, 0], [.18, 2.2], [-.18, 2.2]], .2, Vector3(x * .85, 0, 0), Vector3(), .03)
				B(n, "l_cyan", Vector3(.02, 1.7, .05), Vector3(x * .74, 1.1, 0))
			B(n, "titan", Vector3(1.95, .3, .42), Vector3(0, 2.3, 0))
			B(n, "l_cyan", Vector3(1.3, .02, .05), Vector3(0, 2.145, 0))
			screen(n, 4, Vector2(.7, .16), Color(.4, .9, 1), Vector3(0, 2.32, .213))
			lamp(n, Color(.4, .9, 1), 1.8, 4, Vector3(0, 1.4, 0))
		"dropcage":
			for x in [-1, 1]:
				for z in [-1, 1]:
					B(n, "dozer", Vector3(.1, 2.5, .1), Vector3(x * .95, 1.25, z * .95))
				for y in [.08, 1.1, 2.5]:
					B(n, "dozer", Vector3(.08, .1, 1.9), Vector3(x * .95, y, 0))
					if y != 1.1 or x < 0:
						B(n, "dozer", Vector3(1.9, .1, .08), Vector3(0, y, x * .95))
				for i in 12:
					B(n, "park", Vector3(1.85, .04, .09), Vector3(0, .05, -.85 + i * .155))
					L(n, "dozer", .02, Vector3(x * .95, .1, -.8 + i * .145), Vector3(x * .95, 1.1, -.8 + i * .145)) if i % 2 == 0 else null
			for i in 4:
				var a := i * TAU / 4 + PI / 4
				L(n, "satin", .02, Vector3(cos(a) * 1.3, 2.55, sin(a) * 1.3), Vector3(0, 3.6, 0))
			L(n, "satin", .035, Vector3(0, 3.6, 0), Vector3(0, 6, 0))
			C(n, "l_amber", .08, .06, Vector3(0, 2.42, 0))
			lamp(n, Color(1, .75, .35), 2.5, 5, Vector3(0, 2.2, 0))
			B(n, "slate", Vector3(.2, .3, .1), Vector3(-.85, 1.35, .85))
			C(n, "l_red", .035, .03, Vector3(-.85, 1.4, .9), Vector3(PI / 2, 0, 0))
		"drillrig":
			for i in 3:
				var a := i * TAU / 3 + PI / 6
				L(n, "dozer", .055, Vector3(cos(a) * .85, 0, sin(a) * .85), Vector3(cos(a) * .12, 2.5, sin(a) * .12))
				C(n, "park", .13, .04, Vector3(cos(a) * .85, 0, sin(a) * .85))
				L(n, "dozer", .025, Vector3(cos(a) * .55, .95, sin(a) * .55), Vector3(cos(a + TAU / 3) * .55, .95, sin(a + TAU / 3) * .55))
			C(n, "slate", .24, .5, Vector3(0, 2.2, 0))
			C(n, "dozer", .16, .2, Vector3(0, 2.7, 0))
			var h := hub(n, ["spin", 5.0])
			C(h, "satin", .05, 2.0, Vector3(0, .25, 0))
			for i in 26:
				var a := i * .75
				S(h, "sawsteel", [[.04, 0], [.17, 0], [.17, .015], [.04, .015]], .13, Vector3(0, .15 + i * .05, 0), Vector3(0, a, 0), .003)
			V(h, "titan", [[-.1, 0], [.05, .1], [.2, .12], [.2, 0]])
			M(n, stone(.14), .4, Vector3(0, .02, 0), Vector3(1.2, .3, 1.2), .8, 4)
			W(n, "polymer", .035, [Vector3(.2, 2.5, 0), Vector3(.7, 2.2, .2), Vector3(.9, .5, .4), Vector3(1.0, .03, .6)])
		"minecart":
			S(n, "scrap", [[-.5, .35], [.5, .35], [.66, 1.0], [.62, 1.0], [.46, .4], [-.46, .4], [-.62, 1.0], [-.66, 1.0]], .85, Vector3(), Vector3(), .01)
			for x in [-1, 1]:
				S(n, "scrap", [[-.5, .35], [.5, .35], [.66, 1.0], [-.66, 1.0]], .04, Vector3(x * .42, 0, 0), Vector3(), .01)
				for z in [-.32, .32]:
					C(n, "cast", .16, .06, Vector3(x * .38 - .03, .16, z), Vector3(0, 0, -PI / 2))
				L(n, "scrap", .03, Vector3(x * .38, .06, -.95), Vector3(x * .38, .06, .95))
			for i in 6:
				B(n, "burl", Vector3(1.1, .05, .12), Vector3(0, .025, -.85 + i * .34))
			for i in 14:
				M(n, stone(.12) if i % 3 else "l_violet", .17 if i % 3 else .1, Vector3(.28 * sin(i * 2.4), .92 + .08 * cos(i * 3), .42 * cos(i * 1.7)), Vector3(1.1, .9, 1), .8, i, 12)
		"worklight":
			for i in 3:
				var a := i * TAU / 3
				L(n, "dozer", .018, Vector3(cos(a) * .42, 0, sin(a) * .42), Vector3(0, .75, 0))
			L(n, "satin", .018, Vector3(0, .7, 0), Vector3(0, 1.6, 0))
			B(n, "dozer", Vector3(.75, .05, .04), Vector3(0, 1.6, 0))
			for x in [-1, 1]:
				B(n, "dozer", Vector3(.3, .22, .1), Vector3(x * .22, 1.75, .03), Vector3(.2, 0, 0))
				B(n, "l_white", Vector3(.25, .17, .01), Vector3(x * .22, 1.74, .085), Vector3(.2, 0, 0))
				for i in 4:
					L(n, "satin", .004, Vector3(x * .22 - .12 + i * .08, 1.65, .11), Vector3(x * .22 - .12 + i * .08, 1.84, .075))
			W(n, "ink", .012, [Vector3(0, 1.5, -.03), Vector3(.05, .6, -.1), Vector3(.2, .02, -.3), Vector3(.5, .02, -.4)])
			var s := SpotLight3D.new()
			s.position = Vector3(0, 1.75, .15)
			s.rotation = Vector3(-.25, PI, 0)
			s.light_color = Color(1, .95, .85)
			s.light_energy = 7
			s.spot_range = 11
			s.spot_angle = 48
			n.add_child(s)
			lamp(n, Color(1, .95, .85), 1.2, 3, Vector3(0, 1.8, .4))
		"sensor":
			for i in 3:
				var a := i * TAU / 3
				W(n, "graphite", .014, [Vector3(cos(a) * .25, 0, sin(a) * .25), Vector3(cos(a) * .12, .3, sin(a) * .12), Vector3(0, .5, 0)])
			C(n, "graphite", .07, .3, Vector3(0, .45, 0))
			R(n, "l_red", .07, .008, Vector3(0, .68, 0), Vector3(PI / 2, 0, 0))
			var h := hub(n, ["spin", 2.5], Vector3(0, .8, 0))
			S(h, "titan", [[-.03, -.05], [.03, -.05], [.05, .05], [-.03, .07]], .3, Vector3(), Vector3(), .01)
			var b := hub(n, ["blink", .8])
			O(b, "l_red", .025, Vector3(0, .9, 0), Vector3.ONE, 12)
			lamp(b, Color(1, .15, .08), 1.2, 2.5, Vector3(0, .9, 0))
		"sentry":
			for i in 3:
				var a := i * TAU / 3 + PI / 2
				W(n, "olivedrab", .025, [Vector3(cos(a) * .5, 0, sin(a) * .5), Vector3(cos(a) * .3, .35, sin(a) * .3), Vector3(0, .55, 0)])
			S(n, "olivedrab", [[-.3, 0], [.25, 0], [.25, .16], [.1, .24], [-.3, .2]], .26, Vector3(0, .55, 0), Vector3(.28, .3, .1), .02)
			for x in [-1, 1]:
				L(n, "gunblue", .022, Vector3(x * .06 + .05, .58, .2), Vector3(x * .06 + .2, .4, .75))
			B(n, "olivedrab", Vector3(.2, .22, .26), Vector3(-.24, .6, -.05), Vector3(.28, .3, .1))
			for i in 18:
				C(n, "cartridge", .01, .05, Vector3(.4 * sin(i * 2.4), .012, .3 * cos(i * 1.7)), Vector3(PI / 2, i, 0), 8)
			W(n, "polymer", .01, [Vector3(.1, .7, -.2), Vector3(.2, .85, -.25), Vector3(.35, .6, -.3)])
			var h := hub(n, ["blink", 3.1])
			O(h, "l_cyan", .014, Vector3(.35, .6, -.3), Vector3.ONE, 8)
		"fogger":
			B(n, "slate", Vector3(.9, .6, .7), Vector3(0, .35, 0))
			C(n, "slate", .28, .5, Vector3(0, .65, 0))
			V(n, "ink", [[0, .2], [.12, .26], [.13, .26], [.13, 0]], Vector3(0, 1.12, 0))
			for i in 5:
				B(n, "titan", Vector3(.5, .015, .02), Vector3(0, 1.26, -.18 + i * .09))
			for x in [-1, 1]:
				W(n, "polymer", .07, [Vector3(x * .4, .4, .2), Vector3(x * .7, .5, .25), Vector3(x * .75, .1, .5), Vector3(x * .8, .07, .9)])
			B(n, "hazard", Vector3(.92, .08, .72), Vector3(0, .12, 0))
			B(n, "l_green", Vector3(.2, .04, .01), Vector3(.2, .5, .355))
			T(n, "KEEP BACK", .08, "stencil", Vector3(-.05, .36, .357))
			for i in 4:
				var h := hub(n, ["slide", .7 + .2 * i, .5], Vector3(.1 * sin(i * 2), 1.2, .1 * cos(i * 2)))
				O(h, glass(Color(.7, .95, .8), .05), .2 + .05 * i, Vector3(), Vector3(1, .7, 1), 16)
		"beaconp":
			V(n, "park", [[0, .2], [.05, .2], [.09, .05], [1.3, .045], [1.3, .1], [1.36, .1], [1.36, 0]])
			B(n, "hazard", Vector3(.105, .4, .105), Vector3(0, .8, 0))
			var h := hub(n, ["spin", 4.0], Vector3(0, 1.45, 0))
			B(h, "l_amber", Vector3(.05, .1, .05), Vector3())
			B(h, "satin", Vector3(.02, .12, .12), Vector3(-.04, 0, 0))
			V(n, glass(Color(1, .6, .1), .35), [[1.36, .09], [1.53, .085], [1.57, .04], [1.57, 0]])
			var b := hub(n, ["blink", 1.3])
			lamp(b, Color(1, .6, .12), 2.6, 5, Vector3(0, 1.7, 0))
		"tanks":
			for i in 3:
				var x := -.5 + i * .5
				V(n, ["ceramic", "alert", "ceramic"][i], [[.1, 0], [.12, .12], [.25, .22], [1.45, .22], [1.6, .12], [1.65, .04], [1.72, .04], [1.72, 0]], Vector3(x, 0, .05 * (i % 2)), Vector3(), 34)
				R(n, "satin", .225, .012, Vector3(x, .5, .05 * (i % 2)), Vector3(PI / 2, 0, 0))
				R(n, "satin", .225, .012, Vector3(x, 1.25, .05 * (i % 2)), Vector3(PI / 2, 0, 0))
				T(n, ["O2", "H2", "O2"][i], .15, "ink", Vector3(x, .9, .225 + .05 * (i % 2)))
			L(n, "coppery", .025, Vector3(-.5, 1.78, 0), Vector3(.8, 1.78, 0))
			L(n, "coppery", .025, Vector3(.8, 1.78, 0), Vector3(.8, .05, -.1))
			B(n, "park", Vector3(1.6, .1, .55), Vector3(0, .05, 0))
		"stackb":
			for q in [[-.3, 0, "olivedrab", .06], [.32, 0, "slate", -.05], [0, 1, "burnt", .12], [.05, 2, "olivedrab", -.2]]:
				var p := Vector3(q[0], .24 + q[1] * .47, 0)
				B(n, q[2], Vector3(.6, .44, .7), p, Vector3(0, q[3], 0))
				for x in [-1, 1]:
					B(n, "graphite", Vector3(.06, .46, .72), p + Vector3(x * .2, 0, 0).rotated(Vector3.UP, q[3]), Vector3(0, q[3], 0))
				B(n, "satin", Vector3(.1, .06, .02), p + Vector3(0, .08, .36).rotated(Vector3.UP, q[3]), Vector3(0, q[3], 0))
			T(n, "LOT 6", .07, "stencil", Vector3(-.3, .16, .365), Vector3(0, .06, 0))
			W(n, "strapping", .018, [Vector3(-.65, .02, .1), Vector3(-.5, .8, .1), Vector3(0, 1.45, .1), Vector3(.5, .8, .1), Vector3(.68, .02, .1)])
		"relay":
			B(n, "ceramic", Vector3(1.0, 1.8, .55), Vector3(0, .95, 0))
			B(n, "park", Vector3(1.04, .1, .6), Vector3(0, .05, 0))
			for x in [-1, 1]:
				B(n, "scrub", Vector3(.46, 1.6, .03), Vector3(x * .24, .98, .285))
				for i in 5:
					B(n, "ink", Vector3(.3, .012, .01), Vector3(x * .24, .35 + i * .03, .302))
				B(n, "satin", Vector3(.02, .15, .03), Vector3(x * .06, 1.0, .31))
			for i in 6:
				C(n, ["l_green", "l_green", "l_amber", "l_red", "l_green", "graphite"][i], .018, .02, Vector3(.1 + (i % 3) * .1, 1.6 - (i / 3) * .08, .298), Vector3(PI / 2, 0, 0))
			screen(n, 4, Vector2(.3, .16), Color(1, .7, .2), Vector3(-.24, 1.55, .302))
			S(n, "hazard", [[-.09, 0], [.09, 0], [0, .15]], .006, Vector3(-.24, 1.15, .303), Vector3(0, PI / 2, 0), .001)
		"hivep":
			M(n, "sinew", .7, Vector3(0, .1, 0), Vector3(1.1, .4, 1.1), .7, 9, 56)
			for i in 4:
				var a := i * TAU / 4 + .5
				var h := hub(n, ["beat", .8 + .1 * i, .06], Vector3(cos(a) * .3, .2, sin(a) * .3), Vector3(.25 * sin(a), 0, -.25 * cos(a)))
				V(h, "hideous", [[0, .2], [.3, .26], [.7, .2], [.95, .1], [.98, .13], [.9, .05], [.9, 0]], Vector3(), Vector3(), 22)
				O(h, "l_orange", .07, Vector3(0, .9, 0), Vector3(1, .3, 1), 14)
				for k in 5:
					var b := k * TAU / 5
					W(h, "vein", .012, [Vector3(cos(b) * .2, .02, sin(b) * .2), Vector3(cos(b + .2) * .265, .35, sin(b + .2) * .265), Vector3(cos(b) * .15, .85, sin(b) * .15)])
			lamp(n, Color(1, .5, .2), 1.3, 3, Vector3(0, 1.5, 0))
		"podw":
			M(n, "sinew", .55, Vector3(0, 1.1, 0), Vector3(1, 1.7, .25), .6, 5, 56)
			O(n, "ink", .3, Vector3(0, 1.1, .1), Vector3(.8, 1.9, .3))
			for x in [-1, 1]:
				for i in 5:
					W(n, "gut", .03, [Vector3(x * .32, .65 + i * .22, .1), Vector3(x * .2, .67 + i * .22, .22), Vector3(x * .08, .62 + i * .22, .16)])
			for i in 5:
				W(n, "medcloth", .005, [Vector3(-.2 + i * .1, 1.5, .18), Vector3(-.1 + i * .05, 1.0, .24), Vector3(-.2 + i * .11, .5, .17)])
			M(n, "gut", .2, Vector3(0, .1, .1), Vector3(1.5, .4, 1), .8)
		"ducts":
			for y in [2.05, 2.35]:
				B(n, "titan", Vector3(2.0, .02, .24), Vector3(0, y, .13))
				for x in [-.8, 0, .8]:
					B(n, "titan", Vector3(.05, .5, .03), Vector3(x, 2.2, .015))
				B(n, "titan", Vector3(2.0, .06, .015), Vector3(0, y + .02, .25))
				for i in 5:
					W(n, ["ink", "crimson", "cylblue", "dozer", "ink"][i], .018, [Vector3(-1.0, y + .035, .05 + i * .04), Vector3(-.3, y + .05, .06 + i * .035), Vector3(.4, y + .035, .05 + i * .04), Vector3(1.0, y + .035, .05 + i * .04)])
			W(n, "ink", .02, [Vector3(.5, 2.06, .2), Vector3(.55, 1.6, .25), Vector3(.75, 1.75, .22), Vector3(.8, 2.05, .2)])
		"zonesign":
			B(n, "slate", Vector3(1.9, .75, .05), Vector3(0, 1.72, .03))
			B(n, "dozer", Vector3(1.9, .05, .055), Vector3(0, 1.32, .032))
			B(n, "dozer", Vector3(1.9, .05, .055), Vector3(0, 2.12, .032))
			B(n, "graphite", Vector3(1.2, .05, .1), Vector3(0, 2.3, .2))
			B(n, "l_white", Vector3(1.1, .015, .06), Vector3(0, 2.27, .2))
			for x in [-1, 1]:
				L(n, "graphite", .014, Vector3(x * .4, 2.2, .02), Vector3(x * .4, 2.3, .2))
			lamp(n, Color(1, .95, .85), 1.5, 3, Vector3(0, 2.1, .5))
		"glowstick":
			for i in 3:
				var f: String = ["l_lime", "l_cyan", "l_lime"][i]
				C(n, f, .018, .24, Vector3(-.2 + i * .2, .022, .1 * sin(i * 4)), Vector3(PI / 2, i * 1.9, 0))
			lamp(n, Color(.6, 1, .35), 1.9, 4.5, Vector3(0, .35, 0))
		"floorline":
			B(n, "l_green", Vector3(.07, .01, 1.98), Vector3(0, .012, 0))
			for i in 3:
				S(n, "l_green", [[-.12, -.12], [0, 0], [-.12, .12], [-.17, .12], [-.05, 0], [-.17, -.12]], .008, Vector3(0, .02, -.6 + i * .6), Vector3(0, 0, PI / 2), .001)
		"gratef":
			B(n, "ink", Vector3(1.96, .012, 1.96), Vector3(0, .006, 0))
			for i in 16:
				B(n, "titan", Vector3(.025, .035, 1.96), Vector3(-.94 + i * .125, .025, 0))
			for i in 6:
				B(n, "titan", Vector3(1.96, .025, .02), Vector3(0, .025, -.9 + i * .36))
			for x in [-1, 1]:
				B(n, "titan", Vector3(.05, .045, 1.98), Vector3(x * .97, .025, 0))
				B(n, "titan", Vector3(1.98, .045, .05), Vector3(0, .025, x * .97))
		# ---- jobs ----
		"powerpost":
			S(n, "park", [[-.4, 0], [.4, 0], [.4, .7], [.25, .8], [.05, .85], [-.05, 1.7], [-.4, 1.7]], 1.0, Vector3(), Vector3(), .025)
			C(n, "ink", .2, .03, Vector3(0, .8, .2))
			R(n, "hazard", .22, .02, Vector3(0, .83, .2), Vector3(PI / 2, 0, 0))
			for x in [-1, 1]:
				B(n, "dozer", Vector3(.08, .35, .3), Vector3(x * .36, .9, .15))
				L(n, "satin", .03, Vector3(x * .36, 1.1, .1), Vector3(x * .36, 1.6, -.05))
			screen(n, 4, Vector2(.5, .22), Color(1, .4, .15), Vector3(0, 1.42, .0), Vector3(-.11, 0, 0))
			T(n, "POWER", .13, "stencil", Vector3(0, .35, .405))
			W(n, "polymer", .05, [Vector3(-.3, .3, -.4), Vector3(-.35, .1, -.6), Vector3(-.6, .05, -.8)])
		"locker_":
			B(n, GREEN, Vector3(.75, 1.75, .5), Vector3(0, .9, 0))
			for x in [-1, 1]:
				var h := hub(n, ["door%d" % x, 0], Vector3(x * .37, .92, .26))
				B(h, "slate", Vector3(.365, 1.65, .035), Vector3(-x * .185, 0, 0))
				for i in 3:
					B(h, "ink", Vector3(.2, .015, .01), Vector3(-x * .185, .6 + i * .04, .02))
				B(h, "satin", Vector3(.025, .16, .04), Vector3(-x * .33, 0, .03))
				B(h, "l_amber", Vector3(.12, .03, .01), Vector3(-x * .185, .42, .02))
			B(n, "ink", Vector3(.7, 1.6, .02), Vector3(0, .92, .24))
			for y in 3:
				B(n, "titan", Vector3(.7, .02, .1), Vector3(0, .5 + y * .4, .24))
		"sbox":
			S(n, GREEN, [[-.26, 0], [.26, 0], [.28, .32], [-.28, .32]], .75, Vector3(), Vector3(), .02)
			for x in [-1, 1]:
				B(n, "graphite", Vector3(.06, .34, .58), Vector3(x * .26, .17, 0))
			handles(n, .37, .2, "graphite")
			var h := hub(n, ["lid", 0], Vector3(0, .33, -.27))
			S(h, "slate", [[0, 0], [.55, 0], [.52, .1], [.03, .1]], .77, Vector3(), Vector3(), .02)
			B(h, "satin", Vector3(.12, .08, .03), Vector3(0, .0, .555))
			B(h, "l_amber", Vector3(.4, .012, .03), Vector3(0, .102, .28))
			B(n, "ink", Vector3(.7, .01, .5), Vector3(0, .325, 0))
		"wash":
			B(n, "ceramic", Vector3(.8, .1, .8), Vector3(0, .05, 0))
			for i in 5:
				B(n, "ink", Vector3(.6, .01, .04), Vector3(0, .103, -.2 + i * .12))
			B(n, "ceramic", Vector3(.8, 2.1, .1), Vector3(0, 1.1, -.36))
			B(n, "l_cyan", Vector3(.05, 1.6, .02), Vector3(-.33, 1.1, -.3))
			B(n, "l_cyan", Vector3(.05, 1.6, .02), Vector3(.33, 1.1, -.3))
			W(n, "satin", .025, [Vector3(0, 1.3, -.3), Vector3(0, 2.1, -.28), Vector3(0, 2.2, -.1), Vector3(0, 2.12, .02)])
			V(n, "satin", [[0, .13], [.02, .13], [.06, .03], [.06, 0]], Vector3(0, 2.04, .03))
			for q in [[.2, .06], [.06, .2]]:
				B(n, "teal", Vector3(q[0], q[1], .01), Vector3(0, 1.62, -.303))
			C(n, "l_green", .05, .03, Vector3(0, 1.2, -.31), Vector3(PI / 2, 0, 0))
			lamp(n, Color(.5, .95, 1), 1.6, 3.5, Vector3(0, 1.6, .3))
		"cell":
			V(n, "graphite", [[0, .15], [.03, .18], [.1, .18], [.12, .14], [.12, 0]])
			C(n, "l_cyan", .11, .34, Vector3(0, .12, 0))
			V(n, "graphite", [[.44, 0], [.44, .14], [.46, .18], [.54, .18], [.57, .13], [.57, 0]])
			for i in 4:
				var a := i * TAU / 4 + PI / 4
				L(n, "dozer", .02, Vector3(cos(a) * .15, .08, sin(a) * .15), Vector3(cos(a) * .15, .48, sin(a) * .15))
			W(n, "dozer", .02, [Vector3(-.13, .54, 0), Vector3(-.12, .68, 0), Vector3(.12, .68, 0), Vector3(.13, .54, 0)])
			lamp(n, Color(.4, .9, 1), 1.6, 3.5, Vector3(0, .4, .2))
		"cargo":
			S(n, "slate", [[-.24, 0], [.24, 0], [.28, .06], [.28, .4], [.24, .46], [-.24, .46], [-.28, .4], [-.28, .06]], .85, Vector3(), Vector3(), .02)
			for x in [-.3, 0, .3]:
				B(n, "titan", Vector3(.06, .48, .58), Vector3(x, .23, 0))
			handles(n, .43, .3)
			B(n, "ink", Vector3(.2, .12, .02), Vector3(-.15, .3, .285))
			B(n, "l_amber", Vector3(.16, .02, .01), Vector3(-.15, .32, .297))
			T(n, "7-C", .13, "stencil", Vector3(.15, .22, .287))
			B(n, "hazard", Vector3(.86, .04, .57), Vector3(0, .12, 0))
			lamp(n, Color(1, .7, .3), .8, 2.5, Vector3(0, .6, .3))
		"cryo":
			S(n, "scrub", [[-.24, 0], [.24, 0], [.28, .22], [-.28, .22]], 1.0, Vector3(), Vector3(), .03)
			O(n, "belly", .09, Vector3(-.28, .28, 0), Vector3(1.1, .9, .85))
			M(n, "medcloth", .17, Vector3(.08, .24, 0), Vector3(1.8, .5, .9), .3)
			S(n, glass(Color(.55, .9, 1), .25), [[-.26, .22], [.26, .22], [.17, .42], [-.17, .42]], .92, Vector3(), Vector3(), .03)
			handles(n, .5, .16, "satin")
			for x in [-1, 1]:
				B(n, "titan", Vector3(.07, .46, .54), Vector3(x * .47, .22, 0))
			B(n, "l_cyan", Vector3(.6, .02, .01), Vector3(0, .12, .272))
			lamp(n, Color(.5, .9, 1), 1.3, 3, Vector3(0, .6, 0))
		"repel":
			V(n, "titan", [[0, .22], [.06, .24], [.16, .2], [.2, .12], [.5, .1], [.55, .16], [.6, .16], [.62, 0]])
			var h := hub(n, ["spin", 3.0], Vector3(0, .36, 0))
			for i in 3:
				var a := i * TAU / 3
				S(h, "graphite", [[.1, -.1], [.24, -.06], [.24, .06], [.1, .1]], .025, Vector3(), Vector3(0, a, 0), .005)
				B(h, "l_white", Vector3(.02, .08, .02), Vector3(sin(a) * .25, 0, cos(a) * .25))
			R(n, "l_white", .16, .012, Vector3(0, .63, 0), Vector3(PI / 2, 0, 0))
			W(n, "dozer", .018, [Vector3(-.14, .58, 0), Vector3(-.12, .75, 0), Vector3(.12, .75, 0), Vector3(.14, .58, 0)])
			lamp(n, Color(.9, 1, .95), 2.2, 5, Vector3(0, .9, 0))
		# ---- ways between floors ----
		"stairup":
			n.add_child(stairs().whole())
		"stairdown":
			var k: Node3D = stairs().whole()
			k.position.y = -5.4
			n.add_child(k)
		"liftcab":
			B(n, "titan", Vector3(1.8, .08, 1.7), Vector3(0, .04, 0))
			B(n, "slate", Vector3(1.8, 2.5, .08), Vector3(0, 1.28, -.85))
			for x in [-1, 1]:
				B(n, "slate", Vector3(.08, 2.5, 1.7), Vector3(x * .88, 1.28, 0))
				L(n, "satin", .022, Vector3(x * .78, 1.0, -.7), Vector3(x * .78, 1.0, .6))
				B(n, "titan", Vector3(.3, 2.5, .1), Vector3(x * .75, 1.28, .85))
				B(n, "l_white", Vector3(.05, .02, 1.4), Vector3(x * .5, 2.5, 0))
			B(n, "titan", Vector3(1.8, .28, .1), Vector3(0, 2.44, .85))
			screen(n, 4, Vector2(.4, .13), Color(1, .6, .15), Vector3(0, 2.44, .905))
			B(n, "satin", Vector3(.2, .6, .02), Vector3(.55, 1.25, -.8))
			for i in 6:
				C(n, "l_amber" if i == 2 else "ceramic", .028, .02, Vector3(.51 + (i % 2) * .08, 1.05 + (i / 2) * .14, -.79), Vector3(PI / 2, 0, 0))
			lamp(n, Color(1, .95, .85), 2.4, 4.5, Vector3(0, 2.2, .2))
		"ladderup":
			for x in [-1, 1]:
				B(n, "dozer", Vector3(.05, 3.4, .06), Vector3(x * .26, 1.7, 0))
				for y in [.3, 2.6]:
					B(n, "park", Vector3(.05, .05, .25), Vector3(x * .26, y, -.13))
			for i in 12:
				L(n, "satin", .016, Vector3(-.26, .2 + i * .27, 0), Vector3(.26, .2 + i * .27, 0))
			for i in 4:
				R(n, "dozer", .4, .014, Vector3(0, 2.0 + i * .42, .25), Vector3(PI / 2, 0, 0))
			lamp(n, Color(1, .85, .6), 1.4, 3.5, Vector3(0, 2.6, .5))
		"ladderdown":
			R(n, "hazard", .55, .045, Vector3(0, .03, 0), Vector3(PI / 2, 0, 0))
			C(hub(n, ["lid", 0]), "ink", .54, .015, Vector3())
			for x in [-1, 1]:
				W(n, "dozer", .025, [Vector3(x * .22, .0, -.38), Vector3(x * .22, .85, -.42), Vector3(x * .22, .95, -.52), Vector3(x * .22, .8, -.62), Vector3(x * .22, 0, -.64)])
			for i in 3:
				L(n, "satin", .014, Vector3(-.22, .12 + i * .27, -.4), Vector3(.22, .12 + i * .27, -.4))
			C(n, "park", .54, .05, Vector3(0, .052, .8), Vector3(.095, 0, 0))
			R(n, "park", .4, .012, Vector3(0, .1, .8), Vector3(PI / 2 + .095, 0, 0))
			W(n, "satin", .014, [Vector3(-.12, .1, .8), Vector3(-.12, .16, .8), Vector3(.12, .16, .8), Vector3(.12, .1, .8)])
			T(n, "17", .12, "stencil", Vector3(0, .09, 1.02), Vector3(-PI / 2 + .095, 0, 0))
			lamp(n, Color(1, .7, .4), 1.0, 2.5, Vector3(0, .5, 0))
		"shaft":
			C(hub(n, ["lid", 0]), "ink", .85, .012, Vector3(), Vector3(), 40)
			for i in 16:
				var a := i * TAU / 16
				M(n, stone(.2 + .04 * (i % 3)), .13, Vector3(cos(a) * .9, .03, sin(a) * .9), Vector3(1.2, .5, 1), .8, i, 14)
				if i % 3 == 0:
					L(n, "scrap", .014, Vector3(cos(a) * .9, .03, sin(a) * .9), Vector3(cos(a + .2) * .55, .02, sin(a + .2) * .55))
		# ---- turrets: the part called aim turns ----
		"tgun":
			var h := post(n, "olivedrab")
			S(h, "olivedrab", [[-.32, 0], [.2, 0], [.26, .1], [.14, .3], [-.28, .32], [-.36, .16]], .34, Vector3(), Vector3(), .03)
			for x in [-1, 1]:
				L(h, "gunblue", .032, Vector3(x * .08, .14, .2), Vector3(x * .08, .14, .75))
				C(h, "graphite", .042, .1, Vector3(x * .08, .14, .7), Vector3(PI / 2, 0, 0))
				B(h, "slate", Vector3(.14, .26, .3), Vector3(x * .25, .14, -.06))
			for i in 4:
				B(h, "ink", Vector3(.36, .015, .03), Vector3(0, .325, -.2 + i * .06))
			O(h, "l_red", .035, Vector3(0, .25, .2), Vector3(1, 1, .5))
			T(h, "03", .1, "stencil", Vector3(.325, .16, -.06), Vector3(0, PI / 2, 0))
		"tflame":
			var h := post(n, "burnt")
			S(h, "burnt", [[-.25, 0], [.25, .04], [.25, .24], [-.25, .3]], .3, Vector3(), Vector3(), .03)
			V(h, "graphite", [[0, .06], [.3, .05], [.36, .09], [.5, .1], [.5, .07], [.36, 0]], Vector3(0, .14, .2), Vector3(PI / 2, 0, 0))
			for x in [-1, 1]:
				V(h, "alert", [[0, 0], [.02, .06], [.08, .1], [.42, .1], [.48, .06], [.5, 0]], Vector3(x * .24, .1, -.42), Vector3(PI / 2, 0, 0))
				W(h, "brassy", .018, [Vector3(x * .24, .16, .06), Vector3(x * .22, .24, .14), Vector3(x * .06, .2, .3)])
			var f := hub(h, ["flicker", 12.0, 0.0], Vector3(0, .06, .68))
			O(f, "l_blue", .025, Vector3(), Vector3(1, 1.6, 1), 12)
			O(h, "l_orange", .035, Vector3(0, .3, .18), Vector3(1, 1, .6))
			lamp(h, Color(1, .5, .15), .8, 2, Vector3(0, .3, .8))
		"tlaser":
			var h := post(n, "ceramic")
			S(h, "ceramic", [[-.35, .05], [.3, 0], [.42, .12], [.3, .24], [-.3, .3]], .22, Vector3(), Vector3(), .04)
			C(h, "l_red", .05, .03, Vector3(0, .12, .4), Vector3(PI / 2, 0, 0))
			for i in 3:
				R(h, "titan", .1 - .015 * i, .012, Vector3(0, .12, .3 + i * .08))
			for x in [-1, 1]:
				S(h, "titan", [[-.3, 0], [.15, .05], [.1, .2], [-.3, .28]], .03, Vector3(x * .18, .02, 0), Vector3(), .008)
				B(h, "l_red", Vector3(.01, .02, .3), Vector3(x * .2, .18, -.08))
			lamp(h, Color(1, .12, .08), .9, 2.2, Vector3(0, .2, .6))
		"trocket":
			var h := post(n, "park")
			B(h, "park", Vector3(.2, .25, .25), Vector3(0, .1, 0))
			for x in [-1, 1]:
				S(h, "sand", [[-.4, -.02], [.4, -.02], [.4, .3], [-.4, .3]], .28, Vector3(x * .27, .02, .04), Vector3(), .02)
				for i in 4:
					var p := Vector3(x * .27 + (-.06 + (i % 2) * .12), .09 + (i / 2) * .13, .44)
					C(h, "ink", .05, .012, p, Vector3(PI / 2, 0, 0))
					V(h, "alert", [[0, .035], [.03, .03], [.07, 0]], p, Vector3(PI / 2, 0, 0), 14)
				T(h, "HE", .1, "ink", Vector3(x * .415, .18, 0), Vector3(0, x * PI / 2, 0))
			O(h, "l_amber", .035, Vector3(0, .26, .13), Vector3(1, 1, .6))
			C(h, "slate", .06, .12, Vector3(0, .22, -.02))
		"tshock":
			V(n, "park", [[0, .42], [.05, .42], [.09, .3], [.18, .26], [.18, 0]])
			var h := hub(n, ["aim", 0], Vector3(0, .18, 0))
			C(h, "ceramic", .1, 1.1, Vector3())
			for i in 6:
				V(h, "burl", [[0, .1], [.03, .2], [.06, .2], [.09, .1]], Vector3(0, .1 + i * .13, 0))
			var s := hub(h, ["spin", 1.6], Vector3(0, 1.05, 0))
			for i in 3:
				R(s, "coppery", .24, .025, Vector3(0, .06 * i, 0), Vector3(PI / 2, 0, 0))
			O(h, "l_cyan", .14, Vector3(0, 1.32, 0))
			for i in 4:
				var a := i * TAU / 4
				W(n, "coppery", .02, [Vector3(cos(a) * .36, .08, sin(a) * .36), Vector3(cos(a) * .3, .5, sin(a) * .3), Vector3(cos(a) * .14, .9, sin(a) * .14)])
			lamp(h, Color(.4, .85, 1), 1.6, 3.5, Vector3(0, 1.6, 0))
