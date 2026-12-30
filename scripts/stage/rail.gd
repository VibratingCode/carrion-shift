extends Lore
## The last train is still down there.
static func build(n: Node3D, id: String) -> void:
	match id:
		"rail_track":
			for i in 5:
				B(n, wood(.09), Vector3(1.5, .09, .2), Vector3(0, .05, -.8 + i * .4))
			for x: int in [-1, 1]:
				B(n, "scrap", Vector3(.13, .025, 2.0), Vector3(x * .5, .105, 0))
				B(n, "scrap", Vector3(.03, .08, 2.0), Vector3(x * .5, .15, 0))
				B(n, "sawsteel", Vector3(.065, .035, 2.0), Vector3(x * .5, .205, 0))
				for i in 5:
					for k: int in [-1, 1]:
						O(n, "scrap", .018, Vector3(x * .5 + k * .075, .11, -.8 + i * .4), Vector3.ONE, 10)
			for i in 34:
				M(n, stone(.13 + .03 * (i % 4)), .055, Vector3(.72 * sin(i * 2.3), .025, .95 * cos(i * 1.7)), Vector3(1.2, .8, 1), .9, i, 12)
		"rail_train":
			B(n, "scrub", Vector3(1.5, 1.7, 2.8), Vector3(0, 1.2, -.2))
			S(n, "satin", [[-1.4, 0], [1.4, 0], [1.4, .14], [-1.4, .14]], 1.3, Vector3(0, 2.05, -.2), Vector3(), .06)
			B(n, "medred", Vector3(1.53, .16, 2.82), Vector3(0, .72, -.2))
			pane(n, Color(.3, .5, .5), .5, Vector3(1.2, .6, .02), Vector3(0, 1.6, 1.21))
			B(n, "ink", Vector3(1.3, .7, .02), Vector3(0, 1.6, 1.2))
			for i in 9:
				var a := i * TAU / 9
				L(n, "ivory", .003, Vector3(.25, 1.55, 1.225), Vector3(.25 + cos(a) * .22, 1.55 + sin(a) * .2, 1.225))
			for s: int in [-1, 1]:
				C(n, "l_white" if s > 0 else "_void", .08, .03, Vector3(s * .52, .95, 1.2), Vector3(PI / 2, 0, 0))
				for z: float in [-1.15, -.2, .75]:
					B(n, "ink", Vector3(.02, .55, .6), Vector3(s * .752, 1.55, z))
				B(n, "satin", Vector3(.02, 1.45, .04), Vector3(s * .76, 1.15, .28))
				for z: float in [-1.1, .6]:
					C(n, "scrap", .24, .12, Vector3(s * .5 - .06, .24, z), Vector3(0, 0, -PI / 2), 28)
			T(n, "NOT IN SERVICE", .1, "l_amber", Vector3(0, 2.01, 1.21))
			B(n, "cast", Vector3(1.2, .25, .15), Vector3(0, .38, 1.25))
			for i in 4:
				if i == 0: paint(n, 22, Vector2(.4, .4), Color.WHITE, Vector3(-.3, 1.4, 1.24), true)
			lamp(n, Color(1, .95, .8), 2.0, 6, Vector3(.5, 1.0, 1.7))
		"rail_bench":
			for x: float in [-.7, 0, .7]:
				B(n, "cast", Vector3(.05, .42, .42), Vector3(x, .21, 0))
			for i in 4:
				B(n, wood(.2), Vector3(1.7, .035, .09), Vector3(0, .44, -.16 + i * .105))
			for i in 3:
				B(n, wood(.2), Vector3(1.7, .09, .03), Vector3(0, .58 + i * .11, -.23 - i * .02), Vector3(-.15, 0, 0))
			B(n, "strapping", Vector3(.36, .25, .13), Vector3(-.5, .585, .0))
			W(n, "strapping", .012, [Vector3(-.57, .71, 0), Vector3(-.55, .77, 0), Vector3(-.45, .77, 0), Vector3(-.43, .71, 0)])
			S(n, "hide", [[-.13, 0], [.13, 0], [.1, .09], [0, .11], [-.1, .09]], .19, Vector3(.35, .46, .02), Vector3(), .03)
			B(n, "paper", Vector3(.3, .008, .22), Vector3(.62, .465, .05), Vector3(0, .3, 0))
			T(n, "DO NOT TRAVEL", .03, "ink", Vector3(.62, .471, .02), Vector3(-PI / 2, .3, 0))
		"rail_map":
			B(n, "cast", Vector3(1.4, 1.1, .06), Vector3(0, 1.45, .03))
			B(n, "ivory", Vector3(1.28, .98, .01), Vector3(0, 1.45, .062))
			var cs := ["medred", "cylblue", "cylgreen", "dozer"]
			for i in 4:
				var p := []
				for k in 6:
					p.append(Vector3(-.58 + k * .232, 1.15 + i * .17 + .13 * sin(k * 1.4 + i * 2.1), .072))
				W(n, cs[i], .011, p, 6, 40)
				for k in 6:
					O(n, "ivory", .02, p[k], Vector3(1, 1, .5), 12)
					O(n, "ink", .023, p[k] - Vector3(0, 0, .003), Vector3(1, 1, .4), 12)
			T(n, "YOU ARE HERE", .06, "medred", Vector3(.1, 1.08, .072))
			R(n, "medred", .05, .008, Vector3(.35, 1.2, .078))
			T(n, "SO IS IT", .045, "medred", Vector3(-.35, 1.78, .072), Vector3(0, 0, .09))
			pane(n, Color(.8, 1, 1), .08, Vector3(1.28, .98, .006), Vector3(0, 1.45, .095))
		"rail_signal":
			L(n, "cast", .05, Vector3(0, 0, 0), Vector3(0, 2.6, 0))
			C(n, stone(.25), .2, .12, Vector3())
			B(n, "ink", Vector3(.3, .85, .15), Vector3(0, 2.25, .1))
			for i in 3:
				C(n, "_void", .09, .01, Vector3(0, 2.5 - i * .25, .172), Vector3(PI / 2, 0, 0), 24)
				S(n, "ink", [[0, 0], [.16, -.02], [.16, .0], [0, .02]], .2, Vector3(0, 2.6 - i * .25, .17), Vector3(), .004)
			var l := hub(n, ["blink", 1.4, .0], Vector3(0, 2.5, .19))
			O(l, "l_red", .075, Vector3(), Vector3(1, 1, .4))
			lamp(l, Color(1, .1, .05), 1.8, 5, Vector3(0, 0, .3))
			B(n, "slate", Vector3(.35, .5, .25), Vector3(0, .6, .12))
			for i in 10:
				L(n, "satin", .009, Vector3(-.12, .3 + i * .19, -.09), Vector3(.12, .3 + i * .19, -.09))
			for x: int in [-1, 1]:
				L(n, "satin", .01, Vector3(x * .12, .1, -.09), Vector3(x * .12, 2.3, -.09))
		"rail_handcar":
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					C(n, "scrap", .2, .08, Vector3(x * .5 - .04, .2, z * .5), Vector3(0, 0, -PI / 2), 28)
				B(n, "slate", Vector3(.08, .1, 1.5), Vector3(x * .4, .32, 0))
			for i in 8:
				B(n, wood(.17 + .015 * (i % 3)), Vector3(1.1, .05, .19), Vector3(0, .4, -.7 + i * .2))
			for x: int in [-1, 1]:
				L(n, "cast", .035, Vector3(x * .16, .42, -.18), Vector3(x * .05, 1.05, 0))
				L(n, "cast", .035, Vector3(x * .16, .42, .18), Vector3(x * .05, 1.05, 0))
			var h := hub(n, ["rock", .0, .0], Vector3(0, 1.08, 0), Vector3(.22, 0, 0))
			L(h, "cast", .03, Vector3(0, 0, -.75), Vector3(0, 0, .75))
			for z: int in [-1, 1]:
				L(h, wood(.2), .025, Vector3(-.35, 0, z * .75), Vector3(.35, 0, z * .75))
			V(n, "cast", [[0, .06], [.03, .07], [.1, .05], [.2, .05], [.22, .02]], Vector3(.4, .43, .55), Vector3(), 18)
			O(n, "l_gold", .035, Vector3(.4, .53, .55))
			lamp(n, Color(1, .7, .3), 1.2, 3, Vector3(.4, .7, .6))
		"rail_buffer":
			for x: int in [-1, 1]:
				L(n, "medred", .07, Vector3(x * .5, 0, -.75), Vector3(x * .5, .95, .1))
				B(n, "medred", Vector3(.14, 1.0, .14), Vector3(x * .5, .5, .1))
				C(n, "cast", .08, .25, Vector3(x * .5, .75, .2), Vector3(PI / 2, 0, 0))
				C(n, "cast", .19, .05, Vector3(x * .5, .75, .45), Vector3(PI / 2, 0, 0), 32)
			B(n, "medred", Vector3(1.5, .3, .16), Vector3(0, .75, .12))
			for i in 6:
				B(n, "ivory", Vector3(.12, .3, .005), Vector3(-.62 + i * .25, .75, .203), Vector3())
			C(n, "l_red", .08, .03, Vector3(0, 1.05, .1), Vector3(PI / 2, 0, 0))
			lamp(n, Color(1, .1, .05), 1.2, 3, Vector3(0, 1.05, .4))
			blood(n, .7, Vector3(0, .02, .8))
			S(n, "hivis", [[-.15, 0], [.16, 0], [.13, .25], [-.12, .22]], .04, Vector3(.0, .62, .24), Vector3(0, PI / 2, .1), .015)
		"rail_gates":
			for x: float in [-.8, 0, .8]:
				S(n, "satin", [[-.6, 0], [.6, 0], [.6, .92], [.5, 1.0], [-.5, 1.0], [-.6, .92]], .22, Vector3(x, 0, 0), Vector3(), .03)
				B(n, "ink", Vector3(.14, .012, .2), Vector3(x, 1.005, .35))
				B(n, "l_red" if x == 0 else "l_green", Vector3(.1, .06, .01), Vector3(x, .85, .603))
				B(n, "_void", Vector3(.12, .012, .01), Vector3(x, .7, .605))
			for x: int in [-1, 1]:
				for s: int in [-1, 1]:
					if x > 0 and s > 0:
						continue
					S(n, "medred", [[-.02, .25], [.02, .25], [.02, .95], [-.02, .95]], .24, Vector3(x * .4 + s * .15, 0, 0), Vector3(), .015)
			S(n, "medred", [[-.02, 0], [.02, 0], [.02, .7], [-.02, .7]], .24, Vector3(.42, .03, .75), Vector3(0, .6, PI / 2), .015)
			for i in 6:
				B(n, "paper", Vector3(.05, .002, .08), Vector3(-.4 + .3 * sin(i * 2.0), .012 + .002 * i, .8 + .15 * cos(i * 3.0)), Vector3(0, i, 0))
		"rail_minecart":
			S(n, "scrap", [[-.42, .3], [.42, .3], [.6, .95], [.55, .95], [.39, .35], [-.39, .35], [-.55, .95], [-.6, .95]], .75, Vector3(), Vector3(), .012)
			for x: int in [-1, 1]:
				S(n, "scrap", [[-.42, .3], [.42, .3], [.6, .95], [-.6, .95]], .03, Vector3(x * .37, 0, 0), Vector3(), .006)
				for z: int in [-1, 1]:
					C(n, "cast", .15, .07, Vector3(x * .36 - .035, .15, z * .3), Vector3(0, 0, -PI / 2), 24)
			for z: int in [-1, 1]:
				B(n, "scrap", Vector3(.82, .05, .05), Vector3(0, .95, z * .57))
			for i in 16:
				M(n, stone(.2), .14, Vector3(.24 * sin(i * 2.1), .86 + .05 * cos(i), .38 * cos(i * 1.7)), Vector3(1.2, .8, 1), .9, i, 16)
			for i in 5:
				S(n, Arms.steel(Color(.03, .2, .25), .0, .1, Color(.1, 1.0, 1.4)), [[-.03, 0], [.03, 0], [.02, .16], [0, .24], [-.02, .15]], .05, Vector3(.18 * sin(i * 2.5), .93, .26 * cos(i * 1.9)), Vector3(.4 * sin(i * 3.0), i, .4 * cos(i)), .01)
			lamp(n, Color(.2, .9, 1), 1.4, 3, Vector3(0, 1.25, 0))
			L(n, wood(.2), .018, Vector3(.45, .02, .75), Vector3(.35, .95, .5))
			W(n, "cast", .02, [Vector3(.05, .85, .55), Vector3(.35, .97, .5), Vector3(.62, .86, .47)], 7, 14)
		"rail_props":
			for x: int in [-1, 1]:
				L(n, wood(.13), .1, Vector3(x * .9, 0, 0), Vector3(x * .82, 2.15, 0))
				L(n, wood(.12), .06, Vector3(x * .85, 1.5, 0), Vector3(x * .4, 2.15, 0))
			L(n, wood(.14), .11, Vector3(-1.05, 2.25, 0), Vector3(1.05, 2.25, 0))
			for i in 5:
				B(n, wood(.11), Vector3(.35, .04, .9), Vector3(-.8 + i * .4, 2.38, 0))
			L(n, "cast", .005, Vector3(.1, 2.2, 0), Vector3(.1, 1.85, 0))
			V(n, "brassy", [[0, .06], [.03, .06], [.04, .03]], Vector3(.1, 1.62, 0), Vector3(), 18)
			V(n, glass(Color(1, .8, .4), .4), [[.04, .04], [.1, .055], [.17, .035]], Vector3(.1, 1.62, 0), Vector3(), 18)
			C(n, "brassy", .045, .03, Vector3(.1, 1.79, 0))
			O(n, "l_gold", .02, Vector3(.1, 1.71, 0))
			lamp(n, Color(1, .7, .3), 1.6, 4, Vector3(.1, 1.6, .15))
			for i in 8:
				M(n, stone(.17), .1 + .03 * (i % 3), Vector3(-.75 + .1 * i, .05, .2 + .1 * sin(i * 2.0)), Vector3(1.2, .8, 1), .9, i, 16)
