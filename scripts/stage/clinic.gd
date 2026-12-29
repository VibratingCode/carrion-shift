extends Stage
## Medical rooms.
static func wheels(n: Node3D, x: float, z: float, y := .05) -> void:
	for a in [-1, 1]:
		for b in [-1, 1]:
			C(n, "polymer", y, .03, Vector3(a * x - .015, y, b * z), Vector3(0, 0, -PI / 2), 18)
			B(n, "satin", Vector3(.05, .05, .05), Vector3(a * x, y * 2, b * z))
static func bag(n: Node3D, p: Vector3, f: String) -> void:
	S(n, f, [[-.05, 0], [.05, 0], [.06, .05], [.055, .2], [-.055, .2], [-.06, .05]], .03, p, Vector3(0, PI / 2, 0))
	L(n, "ivclear", .004, p, p - Vector3(0, .1, 0))
	B(n, "paper", Vector3(.06, .06, .003), p + Vector3(0, .1, .017))
static func build(n: Node3D, id: String) -> void:
	match id:
		"optable":
			V(n, "satin", [[0, .34], [.05, .34], [.08, .2], [.14, .13], [.6, .11], [.7, .16], [.72, 0]])
			B(n, "graphite", Vector3(.56, .07, 1.9), Vector3(0, .77, 0))
			for q in [[-.72, .42], [-.02, .86], [.72, .5]]:
				S(n, "teal", [[-q[1] / 2, 0], [q[1] / 2, 0], [q[1] / 2, .08], [-q[1] / 2, .08]], .58, Vector3(0, .81, q[0]), Vector3(-.1 if q[0] > .5 else .06 if q[0] < -.5 else 0.0, 0, 0), .03)
			for x in [-1, 1]:
				L(n, "satin", .014, Vector3(x * .33, .8, -.85), Vector3(x * .33, .8, .85))
				S(n, "teal", [[-.3, 0], [.3, 0], [.3, .05], [-.3, .05]], .16, Vector3(x * .52, .84, -.25), Vector3(0, x * .5, 0), .02)
				L(n, "satin", .016, Vector3(x * .33, .8, .8), Vector3(x * .42, 1.2, .95))
				W(n, "strapping", .03, [Vector3(x * .42, 1.2, .95), Vector3(x * .42, 1.28, 1.05), Vector3(x * .42, 1.2, 1.15)])
			for z in [-.2, .3]:
				W(n, "strapping", .018, [Vector3(-.32, .84, z), Vector3(-.2, .92, z + .02), Vector3(.2, .92, z), Vector3(.32, .84, z)])
			B(n, "polymer", Vector3(.18, .03, .16), Vector3(0, .17, .32), Vector3(.35, 0, 0))
			L(n, "satin", .016, Vector3(0, .14, .1), Vector3(0, .17, .3))
			paint(n, 22, Vector2(0.62, 0.77), Color.WHITE, Vector3(.08, .9, .02) + Vector3(0, 0.018, 0))
		"oplight":
			V(n, "scrub", [[0, .3], [.06, .3], [.1, .1], [.14, .05], [1.9, .035], [1.92, 0]])
			wheels(n, .2, .2)
			W(n, "scrub", .03, [Vector3(0, 1.9, 0), Vector3(0, 2.15, .1), Vector3(0, 2.1, .45), Vector3(0, 1.95, .6)])
			var h := hub(n, ["sweep", .3, .12], Vector3(0, 1.85, .62), Vector3(.35, 0, 0))
			V(h, "scrub", [[-.06, .1], [-.07, .34], [.02, .36], [.09, .24], [.12, 0]])
			for i in 7:
				var a := i * TAU / 6
				C(h, "l_white", .075, .02, Vector3(cos(a) * .2, -.085, sin(a) * .2) if i < 6 else Vector3(0, -.085, 0))
			C(h, "satin", .02, .14, Vector3(.36, -.06, 0), Vector3(0, 0, -PI / 2))
			lamp(h, Color(1, .97, .9), 3, 5, Vector3(0, -.3, 0))
		"drip":
			for i in 5:
				var a := i * TAU / 5
				L(n, "satin", .014, Vector3(0, .1, 0), Vector3(cos(a) * .26, .07, sin(a) * .26))
				O(n, "polymer", .035, Vector3(cos(a) * .26, .035, sin(a) * .26))
			L(n, "satin", .014, Vector3(0, .08, 0), Vector3(0, 1.95, 0))
			for x in [-1, 1]:
				W(n, "satin", .008, [Vector3(0, 1.93, 0), Vector3(x * .1, 1.98, 0), Vector3(x * .15, 1.92, 0), Vector3(x * .16, 1.96, 0)])
				bag(n, Vector3(x * .15, 1.7, 0), "ivred" if x > 0 else "ivclear")
				W(n, "ivred" if x > 0 else "ivclear", .005, [Vector3(x * .15, 1.6, 0), Vector3(x * .18, 1.2, .08), Vector3(x * .1, .9, .12), Vector3(x * .05, 1.1, .06)])
			B(n, "scrub", Vector3(.13, .2, .1), Vector3(0, 1.15, .05))
			screen(n, 0, Vector2(.09, .06), Color(.3, 1, .5), Vector3(0, 1.19, .102))
		"pulse":
			B(n, "scrub", Vector3(.42, .05, .4), Vector3(0, .12, 0))
			wheels(n, .18, .17)
			L(n, "satin", .025, Vector3(0, .1, 0), Vector3(0, 1.1, 0))
			B(n, "scrub", Vector3(.4, .04, .3), Vector3(0, .55, 0))
			S(n, "ceramic", [[-.12, 0], [.12, 0], [.14, .12], [.1, .36], [-.1, .36]], .46, Vector3(0, 1.08, 0), Vector3(), .03)
			screen(n, 0, Vector2(.32, .24), Color(.25, 1, .45), Vector3(-.04, 1.27, .136), Vector3(-.15, 0, 0))
			for i in 4:
				C(n, "l_amber" if i == 1 else "graphite", .014, .02, Vector3(.185, 1.18 + i * .055, .13), Vector3(PI / 2, 0, 0))
			for i in 3:
				W(n, ["ink", "crimson", "ceramic"][i], .006, [Vector3(-.2, 1.15, .06), Vector3(-.32 - i * .03, .9, .1), Vector3(-.22, .7 - i * .05, .16), Vector3(-.05 + i * .06, .59, .1)])
		"scanner":
			var r := Smith.turn([[-.42, .42], [-.42, .84], [-.3, .98], [.3, .98], [.42, .84], [.42, .42], [.3, .38], [-.3, .38]], 56, .02)
			Smith.on(n, r, "ceramic", Vector3(0, 1.1, -.45))
			R(n, "l_cyan", .46, .014, Vector3(0, 1.1, -.02), Vector3(), 50)
			B(n, "ceramic", Vector3(1.7, .5, .8), Vector3(0, .25, -.45))
			B(n, "teal", Vector3(1.72, .05, .82), Vector3(0, .5, -.45))
			var t := hub(n, ["rock", .4, 0.0])
			B(n, "ceramic", Vector3(.42, .6, 1.1), Vector3(0, .3, .85))
			S(n, "satin", [[-1.0, 0], [1.4, 0], [1.4, .07], [-1.0, .07]], .5, Vector3(0, .68, .15), Vector3(), .03)
			S(n, "teal", [[-.95, 0], [1.35, 0], [1.35, .06], [-.95, .06]], .44, Vector3(0, .75, .15), Vector3(), .03)
			S(n, "scrub", [[-.16, 0], [.16, 0], [.12, .08], [-.12, .08]], .34, Vector3(0, .81, 1.3), Vector3(), .02)
			t.queue_free()
			screen(n, 8, Vector2(.3, .2), Color(.4, .8, 1), Vector3(.72, 1.35, -.02))
			for i in 5:
				C(n, "l_green" if i == 0 else "graphite", .02, .02, Vector3(.6 + i * .06, 1.18, -.03), Vector3(PI / 2, 0, 0))
			T(n, "KEEP STILL", .07, "teal", Vector3(0, 1.86, -.022))
			lamp(n, Color(.4, .9, 1), 1.2, 3, Vector3(0, 1.1, .1))
		"specimen":
			V(n, "graphite", [[0, .52], [.1, .55], [.3, .5], [.36, .42], [.36, 0]])
			V(n, "graphite", [[1.95, 0], [1.95, .42], [2.02, .5], [2.16, .5], [2.24, .3], [2.24, 0]])
			for i in 6:
				var a := i * TAU / 6 + .3
				L(n, "satin", .02, Vector3(cos(a) * .45, .3, sin(a) * .45), Vector3(cos(a) * .45, 2.0, sin(a) * .45))
			var h := hub(n, ["slide", .5, .12], Vector3(0, .75, 0))
			var w := hub(h, ["spin", .22])
			M(w, "gut", .2, Vector3(0, .45, 0), Vector3(1, 1.3, .9), .7, 5)
			O(w, "flesh", .14, Vector3(.02, .76, .06), Vector3(1, 1.1, 1.1))
			for x in [-1, 1]:
				O(w, "eyewhite", .035, Vector3(x * .05, .79, .18))
				O(w, "pupil", .018, Vector3(x * .05, .79, .207))
			for i in 7:
				var a := i * .9
				W(w, "sinew", func(t: float) -> float: return .035 * (1 - t) + .005, [Vector3(cos(a) * .1, .35, sin(a) * .1), Vector3(cos(a) * .2, .15, sin(a) * .2), Vector3(cos(a + .8) * .16, -.05, sin(a + .8) * .16), Vector3(cos(a + 1.4) * .2, -.2, sin(a + 1.4) * .2)])
			V(n, glass(Color(.3, 1, .6), .2), [[.36, .41], [1.95, .41]], Vector3(), Vector3(), 44)
			lamp(n, Color(.3, 1, .55), 1.8, 4, Vector3(0, 1.6, 0))
			R(n, "l_green", .4, .012, Vector3(0, .38, 0), Vector3(PI / 2, 0, 0))
			T(n, "SPECIMEN 09", .07, "stencil", Vector3(0, .17, .54))
			W(n, "polymer", .04, [Vector3(.3, 2.2, 0), Vector3(.5, 2.3, 0), Vector3(.62, 1.6, -.1), Vector3(.55, .2, -.1)])
		"pod":
			S(n, "ceramic", [[-1.1, 0], [1.0, 0], [1.12, .2], [1.1, .5], [.95, .62], [-1.0, .75], [-1.12, .5]], .9, Vector3(), Vector3(), .06)
			S(n, "teal", [[-1.0, .55], [.95, .5], [.95, .6], [-1.0, .7]], .8, Vector3(), Vector3(), .02)
			O(n, "scrub", .15, Vector3(0, .8, -.62), Vector3(.9, 1, 1))
			S(n, "medcloth", [[-.45, 0], [.8, 0], [.8, .1], [.2, .2], [-.4, .22]], .5, Vector3(0, .62, 0), Vector3(), .06)
			S(n, glass(Color(.6, .9, 1), .24), [[-1.0, 0], [.9, -.08], [.85, .1], [.3, .34], [-.6, .42], [-.95, .25]], .78, Vector3(0, .7, 0), Vector3(), .1)
			for z in [-.95, .88]:
				B(n, "graphite", Vector3(.86, .1, .08), Vector3(0, .76, z))
			for x in [-1, 1]:
				B(n, "l_cyan", Vector3(.02, .03, 1.5), Vector3(x * .455, .42, 0))
				W(n, "polymer", .035, [Vector3(x * .3, .3, -1.1), Vector3(x * .35, .25, -1.3), Vector3(x * .4, .03, -1.25)])
			screen(n, 0, Vector2(.26, .14), Color(.4, .9, 1), Vector3(0, .36, 1.13), Vector3(-.05, 0, 0))
			lamp(n, Color(.5, .9, 1), 1.4, 3, Vector3(0, 1.0, -.3))
		"bloodfridge":
			B(n, "scrub", Vector3(.85, 1.95, .62), Vector3(0, .98, -.02))
			B(n, "ink", Vector3(.74, 1.5, .02), Vector3(0, 1.08, .29))
			for y in 4:
				B(n, "satin", Vector3(.72, .015, .3), Vector3(0, .46 + y * .36, .3))
				for x in 5:
					S(n, "ivred", [[-.045, 0], [.045, 0], [.05, .2], [-.05, .2]], .05, Vector3(-.28 + x * .14, .47 + y * .36, .36), Vector3(0, PI / 2, .06 * sin(x * 3 + y)), .012)
					B(n, "paper", Vector3(.06, .05, .003), Vector3(-.28 + x * .14, .57 + y * .36, .388))
			B(n, glass(Color(.8, .95, 1), .13), Vector3(.76, 1.52, .02), Vector3(0, 1.08, .44))
			for x in [-1, 1]:
				B(n, "scrub", Vector3(.05, 1.6, .16), Vector3(x * .4, 1.08, .37))
			B(n, "satin", Vector3(.03, .5, .04), Vector3(.35, 1.1, .47))
			B(n, "l_white", Vector3(.7, .02, .02), Vector3(0, 1.83, .4))
			T(n, "O-  O+  A  B", .06, "medred", Vector3(0, .2, .295))
			lamp(n, Color(1, .85, .85), .9, 2.5, Vector3(0, 1.4, .6))
		"scrubsink":
			S(n, "satin", [[-.3, .75], [.3, .75], [.34, 1.0], [.3, 1.0], [.26, .8], [-.26, .82], [-.3, 1.3], [-.34, 1.3]], 1.35, Vector3(), Vector3(), .01)
			for x in [-1, 1]:
				B(n, "satin", Vector3(.02, .26, .62), Vector3(x * .67, .88, 0))
				W(n, "mirror", .018, [Vector3(x * .33, 1.12, -.28), Vector3(x * .33, 1.32, -.24), Vector3(x * .33, 1.34, 0), Vector3(x * .33, 1.24, .05)])
				C(n, "ink", .04, .02, Vector3(x * .33, .815, 0))
				W(n, "satin", .03, [Vector3(x * .33, .78, 0), Vector3(x * .33, .5, 0), Vector3(x * .33, .4, -.15), Vector3(x * .33, .42, -.3)])
				B(n, "polymer", Vector3(.12, .03, .2), Vector3(x * .33, .05, .25), Vector3(.3, 0, 0))
				W(n, "satin", .012, [Vector3(x * .33, .04, .22), Vector3(x * .33, .03, .05), Vector3(x * .33, .06, -.24), Vector3(x * .33, .42, -.29)])
				L(n, "satin", .02, Vector3(x * .6, 0, -.2), Vector3(x * .6, .8, -.2))
				C(n, "ceramic", .035, .15, Vector3(x * .58, 1.02, -.15))
			paint(n, 22, Vector2(0.50, 0.36), Color.WHITE, Vector3(-.3, .82, .02) + Vector3(0, 0.016, 0))
		"scope":
			B(n, "scrub", Vector3(1.3, .06, .62), Vector3(0, .9, 0))
			for x in [-1, 1]:
				for z in [-1, 1]:
					B(n, "satin", Vector3(.05, .88, .05), Vector3(x * .58, .44, z * .26))
			B(n, "scrub", Vector3(.4, .6, .5), Vector3(.4, .55, 0))
			for i in 3:
				B(n, "satin", Vector3(.12, .02, .02), Vector3(.4, .4 + i * .18, .26))
			S(n, "graphite", [[-.14, 0], [.14, 0], [.14, .04], [-.05, .06], [-.06, .3], [.04, .4], [.0, .44], [-.14, .36]], .1, Vector3(-.25, .93, 0), Vector3(), .012)
			C(n, "satin", .03, .2, Vector3(-.25, 1.33, .0), Vector3(-.6, 0, 0))
			C(n, "satin", .025, .12, Vector3(-.25, 1.18, .06))
			B(n, "satin", Vector3(.14, .015, .13), Vector3(-.25, 1.1, .06))
			for x in [-1, 1]:
				C(n, "ink", .022, .07, Vector3(-.25 + x * .033, 1.44, -.12), Vector3(-.6, 0, 0))
				C(n, "satin", .035, .03, Vector3(-.25 + x * .065, 1.08, -.06), Vector3(0, 0, PI / 2))
			for i in 6:
				C(n, ["ivred", "ivclear", "l_green", "ivclear", "amberlit", "ivred"][i], .012, .1, Vector3(.1 + i * .045, .97, .12))
			B(n, "burl", Vector3(.3, .05, .06), Vector3(.21, .95, .12))
			for i in 3:
				C(n, "ivclear", .05, .015, Vector3(.42 + i * .02, .94 + i * .017, -.12))
			B(n, "paper", Vector3(.2, .006, .28), Vector3(.05, .935, -.12), Vector3(0, .3, 0))
		"morgue":
			V(n, "satin", [[0, .2], [.04, .2], [.08, .1], [.72, .1], [.74, 0]], Vector3(0, 0, -.4))
			V(n, "satin", [[0, .2], [.04, .2], [.08, .1], [.72, .1], [.74, 0]], Vector3(0, 0, .5))
			S(n, "satin", [[-1.05, .72], [1.05, .72], [1.1, .86], [1.06, .86], [1.02, .77], [-1.02, .77], [-1.06, .86], [-1.1, .86]], .74, Vector3(), Vector3(), .01)
			for x in [-1, 1]:
				B(n, "satin", Vector3(.03, .12, 2.1), Vector3(x * .37, .82, 0))
			M(n, "medcloth", .3, Vector3(0, .88, -.05), Vector3(.95, .55, 2.3), .3, 8)
			O(n, "medcloth", .14, Vector3(0, .98, -.78), Vector3(.9, 1.1, 1))
			for x in [-1, 1]:
				O(n, "belly", .055, Vector3(x * .09, .9, .87), Vector3(.8, 1.7, 1))
				for i in 5:
					O(n, "belly", .016, Vector3(x * (.055 + i * .018), 1.0 - i * .008, .88))
			B(n, "paper", Vector3(.07, .11, .004), Vector3(.09, .86, .945))
			W(n, "medcloth", .035, [Vector3(.3, .88, -.2), Vector3(.4, .8, -.1), Vector3(.41, .5, -.05), Vector3(.39, .38, 0)])
			paint(n, 22, Vector2(0.43, 0.56), Color.WHITE, Vector3(0, 1.03, -.2) + Vector3(0, 0.029, 0))
		"wheelchair":
			for x in [-1, 1]:
				R(n, "polymer", .3, .018, Vector3(x * .3, .32, -.05), Vector3(0, PI / 2, 0))
				R(n, "satin", .26, .009, Vector3(x * .34, .32, -.05), Vector3(0, PI / 2, 0))
				for i in 12:
					var a := i * TAU / 12
					L(n, "satin", .003, Vector3(x * .3, .32, -.05), Vector3(x * .3, .32 + sin(a) * .29, -.05 + cos(a) * .29))
			for x in [-1, 1]:
				C(n, "satin", .03, .06, Vector3(x * .27, .32, -.05), Vector3(0, 0, -PI / 2 * x))
				R(n, "polymer", .08, .014, Vector3(x * .24, .095, .38), Vector3(0, PI / 2, 0))
				W(n, "satin", .013, [Vector3(x * .24, 1.0, -.38), Vector3(x * .24, .95, -.27), Vector3(x * .24, .5, -.22), Vector3(x * .24, .46, .25), Vector3(x * .24, .2, .42)])
				W(n, "satin", .012, [Vector3(x * .24, .7, -.24), Vector3(x * .25, .72, .1), Vector3(x * .25, .5, .18)])
				S(n, "polymer", [[-.13, 0], [.13, 0], [.13, .035], [-.13, .035]], .05, Vector3(x * .25, .72, -.05))
				B(n, "polymer", Vector3(.16, .02, .16), Vector3(x * .12, .13, .5), Vector3(-.3, 0, 0))
				W(n, "satin", .011, [Vector3(x * .24, .21, .415), Vector3(x * .235, .14, .47), Vector3(x * .1, .115, .5)])
				L(n, "satin", .011, Vector3(x * .24, .46, .25), Vector3(x * .24, .095, .38))
				C(n, "grip", .018, .1, Vector3(x * .24, 1.0, -.37), Vector3(-PI / 2, 0, 0))
			S(n, "oxblood", [[-.24, 0], [.24, 0], [.24, .06], [-.24, .06]], .46, Vector3(0, .47, .0), Vector3(), .025)
			S(n, "oxblood", [[-.02, 0], [.02, 0], [.02, .42], [-.02, .42]], .46, Vector3(0, .54, -.25), Vector3(-.08, 0, 0), .015)
			paint(n, 22, Vector2(0.39, 0.47), Color.WHITE, Vector3(.05, .535, 0) + Vector3(0, 0.016, 0))
		"curtain":
			for i in 4:
				var x := -.9 + i * .6
				var z := .12 * (1 if i % 2 else -1)
				L(n, "satin", .014, Vector3(x, .06, z), Vector3(x, 1.8, z))
				L(n, "satin", .012, Vector3(x, .08, z - .16), Vector3(x, .08, z + .16))
				for s in [-1, 1]:
					O(n, "polymer", .03, Vector3(x, .03, z + s * .16))
			for i in 3:
				var a := Vector3(-.9 + i * .6, 0, .12 * (1 if i % 2 else -1))
				var b := Vector3(-.3 + i * .6, 0, -a.z)
				for y in [.3, 1.76]:
					L(n, "satin", .01, a + Vector3(0, y, 0), b + Vector3(0, y, 0))
			Smith.on(n, Forge.grid(20, 90, func(u: float, v: float) -> Vector3: var i := minf(2.999, v * 3); var f := i - int(i); var s := 1.0 if int(i) % 2 == 0 else -1.0; return Vector3(-.88 + v * 1.76, .32 + (1 - u) * 1.42, lerpf(-.12, .12, f) * s + .022 * sin(v * 90))), "medcloth")
			Smith.on(n, Forge.grid(20, 90, func(u: float, v: float) -> Vector3: v = 1 - v; var i := minf(2.999, v * 3); var f := i - int(i); var s := 1.0 if int(i) % 2 == 0 else -1.0; return Vector3(-.88 + v * 1.76, .32 + (1 - u) * 1.42, lerpf(-.12, .12, f) * s + .022 * sin(v * 90) - .006)), "medcloth")
			paint(n, 8, Vector2(.5, .7), Color.WHITE, Vector3(.1, 1.05, .15), true)
		"instruments":
			for x in [-1, 1]:
				for z in [-1, 1]:
					L(n, "satin", .014, Vector3(x * .32, .08, z * .2), Vector3(x * .32, .92, z * .2))
					O(n, "polymer", .04, Vector3(x * .32, .04, z * .2))
			for y in [.35, .88]:
				B(n, "satin", Vector3(.68, .02, .44), Vector3(0, y, 0))
				for x in [-1, 1]:
					B(n, "satin", Vector3(.012, .05, .44), Vector3(x * .34, y + .02, 0))
			B(n, "teal", Vector3(.6, .008, .36), Vector3(0, .895, 0))
			for i in 8:
				var x := -.24 + i * .065
				L(n, "mirror", .005, Vector3(x, .908, -.1), Vector3(x + .01 * sin(i * 5), .908, .1))
				S(n, "sawsteel", [[0, -.012], [.06, -.004], [.05, .012], [0, .012]], .004, Vector3(x, .908, .1), Vector3(0, 0, PI / 2), .001)
			R(n, "mirror", .02, .004, Vector3(.24, .908, -.12), Vector3(PI / 2, 0, 0))
			S(n, "sawsteel", [[-.16, 0], [.14, 0], [.16, .07], [-.16, .05]], .004, Vector3(.1, .4, .0), Vector3(0, 1.2, PI / 2), .001)
			C(n, "burl", .02, .14, Vector3(-.12, .39, .05), Vector3(PI / 2, 1.2, 0))
			V(n, "satin", [[0, .08], [.03, .13], [.09, .15], [.09, .14], [.03, .1], [.02, 0]], Vector3(-.18, .36, -.08))
			paint(n, 22, Vector2(0.38, 0.24), Color.WHITE, Vector3(0, .9, .02) + Vector3(0, 0.016, 0))
		"incubator":
			B(n, "scrub", Vector3(.95, .5, .55), Vector3(0, .42, 0))
			wheels(n, .4, .22, .07)
			B(n, "satin", Vector3(1.0, .05, .6), Vector3(0, .7, 0))
			S(n, "medcloth", [[-.2, 0], [.2, 0], [.2, .05], [-.2, .05]], .8, Vector3(0, .73, 0), Vector3(), .02)
			M(n, "medcloth", .12, Vector3(.1, .8, 0), Vector3(1.6, .4, 1), .7)
			S(n, glass(Color(.8, .95, 1), .16), [[-.27, 0], [.27, 0], [.22, .42], [-.22, .42]], .92, Vector3(0, .73, 0), Vector3(), .02)
			for x in [-.22, .22]:
				R(n, "ceramic", .085, .014, Vector3(x, .93, .262), Vector3(-.12, 0, 0))
				C(n, "teal", .075, .01, Vector3(x, .93, .258), Vector3(PI / 2, 0, 0))
			L(n, "satin", .02, Vector3(-.45, .7, -.24), Vector3(-.45, 1.6, -.24))
			B(n, "ceramic", Vector3(.6, .06, .14), Vector3(-.18, 1.58, -.12))
			B(n, "l_amber", Vector3(.5, .02, .08), Vector3(-.18, 1.545, -.12))
			lamp(n, Color(1, .75, .4), 1.6, 3, Vector3(0, 1.35, 0))
			screen(n, 0, Vector2(.18, .12), Color(1, .7, .3), Vector3(.28, .5, .278))
		"drawersm":
			B(n, "scrub", Vector3(1.75, 1.9, .9), Vector3(0, .95, -.1))
			B(n, "satin", Vector3(1.8, .06, .95), Vector3(0, 1.92, -.1))
			for y in 3:
				for x in [-1, 1]:
					if y == 1 and x == 1:
						B(n, "ink", Vector3(.74, .5, .02), Vector3(.43, .95, .352))
						continue
					B(n, "satin", Vector3(.78, .54, .05), Vector3(x * .43, .34 + y * .61, .37))
					B(n, "graphite", Vector3(.2, .05, .06), Vector3(x * .43, .34 + y * .61, .42))
					C(n, "satin", .035, .05, Vector3(x * .43 + .3, .5 + y * .61, .39), Vector3(PI / 2, 0, 0))
					B(n, "paper", Vector3(.14, .08, .004), Vector3(x * .43 - .22, .48 + y * .61, .398))
					T(n, str(41 + y * 2 + int(x > 0)), .07, "ink", Vector3(x * .43 - .22, .48 + y * .61, .402))
			B(n, "satin", Vector3(.66, .03, .5), Vector3(.43, .78, .58))
			B(n, "satin", Vector3(.78, .54, .05), Vector3(.86, .95, .74), Vector3(0, PI / 2, 0))
			for x in [-1, 1]:
				O(n, "belly", .055, Vector3(.43 + x * .08, .88, .7), Vector3(.8, 1.7, 1))
			M(n, "medcloth", .2, Vector3(.43, .88, .5), Vector3(1.2, .5, .9), .4)
		"xray":
			B(n, "scrub", Vector3(1.0, .75, .08), Vector3(0, 1.55, .04))
			screen(n, 8, Vector2(.42, .6), Color(.75, .9, 1), Vector3(-.23, 1.55, .082))
			screen(n, 8, Vector2(.42, .6), Color(.7, .85, 1), Vector3(.23, 1.55, .082))
			for x in [-.23, .23]:
				for s in [-1, 1]:
					B(n, "satin", Vector3(.05, .03, .02), Vector3(x + s * .12, 1.87, .09))
			lamp(n, Color(.7, .9, 1), 1.0, 3, Vector3(0, 1.5, .4))
		"pills":
			B(n, "scrub", Vector3(.7, .8, .03), Vector3(0, 1.5, .015))
			for q in [[Vector3(.7, .03, .2), Vector3(0, 1.1, .1)], [Vector3(.7, .03, .2), Vector3(0, 1.9, .1)], [Vector3(.03, .8, .2), Vector3(-.34, 1.5, .1)], [Vector3(.03, .8, .2), Vector3(.34, 1.5, .1)], [Vector3(.66, .015, .17), Vector3(0, 1.37, .1)], [Vector3(.66, .015, .17), Vector3(0, 1.64, .1)]]:
				B(n, "scrub", q[0], q[1])
			for y in 3:
				for i in 6:
					if (i * 7 + y * 3) % 5 != 0:
						V(n, ["amberlit", "ceramic", "ivred", "teal", "burl"][(i + y * 2) % 5], [[0, .028], [.09, .028], [.1, .018], [.115, .018], [.115, .024], [.135, .024], [.135, 0]], Vector3(-.26 + i * .1, 1.12 + y * .27, .1), Vector3(), 16)
			B(n, "scrub", Vector3(.36, .8, .025), Vector3(-.47, 1.5, .32), Vector3(0, 1.0, 0))
			for q in [[.2, .06], [.06, .2]]:
				B(n, "medred", Vector3(q[0], q[1], .01), Vector3(-.465, 1.5, .338), Vector3(0, 1.0, 0))
