extends Lore
## Lessons were still going on.
static func build(n: Node3D, id: String) -> void:
	match id:
		"sch_globe":
			V(n, wood(.14), [[0, .0], [0, .2], [.04, .2], [.07, .09], [.5, .04], [.72, .05], [.74, 0]])
			R(n, "brassy", .27, .012, Vector3(0, 1.04, 0), Vector3(0, .3, .4))
			var h := hub(n, ["spin", .35], Vector3(0, 1.04, 0), Vector3(0, 0, .4))
			O(h, K(Color(.05, .16, .3), .3), .235, Vector3(), Vector3.ONE, 40)
			for i in 9:
				var a := i * 2.4
				var y := sin(i * 1.9) * .15
				M(h, K([Color(.2, .3, .1), Color(.4, .3, .12), Color(.35, .12, .08)][i % 3], .5), .075 + .02 * (i % 3), Vector3(cos(a) * sqrt(.045 - y * y), y, sin(a) * sqrt(.045 - y * y)), Vector3(1, .8, 1), .8, i, 20)
			O(h, "medred", .012, Vector3(.2, .11, .08))
			L(n, "brassy", .012, Vector3(-.105, .79, 0), Vector3(.105, 1.29, 0))
		"sch_lab":
			table(n, "blackmarble", 1.7, .75, .9, "ivory")
			B(n, "scrub", Vector3(1.5, .6, .5), Vector3(0, .5, -.04))
			for x: float in [-.5, 0, .5]:
				B(n, "ceramic", Vector3(.44, .5, .02), Vector3(x, .5, .22))
				B(n, "satin", Vector3(.1, .015, .03), Vector3(x, .68, .24))
				B(n, "ceramic", Vector3(.44, .5, .02), Vector3(x, .5, -.3))
			C(n, "tin", .05, .02, Vector3(-.4, .9, .05))
			C(n, "tin", .013, .14, Vector3(-.4, .91, .05))
			fire(n, Vector3(-.4, 1.04, .05), .22)
			for i in 3:
				var a := i * TAU / 3
				L(n, "slate", .006, Vector3(-.4 + cos(a) * .11, .9, .05 + sin(a) * .11), Vector3(-.4 + cos(a) * .06, 1.13, .05 + sin(a) * .06))
			V(n, glass(Color(.4, 1, .5), .4), [[0, 0], [0, .08], [.02, .085], [.12, .03], [.19, .028], [.19, .02]], Vector3(-.4, 1.13, .05))
			B(n, wood(.2), Vector3(.36, .02, .08), Vector3(.25, .97, .1))
			for i in 6:
				C(n, glass([Color(1, .2, .1), Color(.2, .5, 1), Color(1, .8, .1)][i % 3], .6), .013, .13, Vector3(.1 + i * .06, .91, .1), Vector3(), 12)
			W(n, "polymer", .009, [Vector3(-.45, .93, .05), Vector3(-.6, .93, -.1), Vector3(-.72, .93, -.2), Vector3(-.72, .98, -.25)])
			L(n, "satin", .012, Vector3(-.72, .9, -.28), Vector3(-.72, 1.02, -.28))
			book(n, Color(.1, .25, .12), Vector3(.62, .92, .05), Vector3(0, .3, 0))
		"sch_frogs":
			table(n, "scrub", 1.4, .6, .85, "slate")
			for i in 3:
				var x := -.44 + i * .44
				B(n, "tin", Vector3(.34, .03, .42), Vector3(x, .865, 0))
				B(n, K(Color(.02, .02, .03)), Vector3(.3, .01, .38), Vector3(x, .884, 0))
				if i == 1:
					T(n, "WHERE", .045, "ivory", Vector3(x, .892, 0), Vector3(-PI / 2, 0, 0))
					continue
				var c := K(Color(.17, .3, .06), .3)
				M(n, c, .06, Vector3(x, .905, -.02), Vector3(1, .4, 1.4), .3, i)
				M(n, c, .045, Vector3(x, .91, -.12), Vector3(1.1, .5, .9), .2, i)
				for s: int in [-1, 1]:
					O(n, "l_amber", .009, Vector3(x + s * .025, .935, -.13), Vector3.ONE, 10)
					W(n, c, .011, [Vector3(x + s * .04, .9, .05), Vector3(x + s * .12, .9, .02), Vector3(x + s * .07, .895, .12), Vector3(x + s * .13, .892, .17)], 8, 16)
					W(n, c, .008, [Vector3(x + s * .045, .9, -.06), Vector3(x + s * .1, .9, -.09), Vector3(x + s * .12, .892, -.15)], 8, 12)
					O(n, "satin", .006, Vector3(x + s * .13, .9, .17), Vector3.ONE, 8)
				M(n, "sinew", .025, Vector3(x, .925, .0), Vector3(1, .5, 1.7), .7, i + 4, 18)
			L(n, "satin", .004, Vector3(.0, .9, .14), Vector3(.12, .9, .2))
			W(n, K(Color(.17, .3, .06), .3), .005, [Vector3(.05, .88, .28), Vector3(.1, .7, .33), Vector3(.12, .4, .36), Vector3(.2, .02, .42)])
		"sch_lockers":
			for i in 5:
				var x := -.74 + i * .37
				var c: Variant = ["cylblue", "teal"][i % 2]
				B(n, "slate", Vector3(.36, 1.8, .45), Vector3(x, .95, 0))
				for z: int in [-1, 1]:
					if i == 3 and z == 1:
						continue
					B(n, c, Vector3(.335, .86, .02), Vector3(x, 1.4, z * .232))
					B(n, c, Vector3(.335, .86, .02), Vector3(x, .5, z * .232))
					for y: float in [1.4, .5]:
						for k in 3:
							B(n, "ink", Vector3(.16, .012, .01), Vector3(x, y + .28 + k * .03, z * .243))
						C(n, "satin", .022, .02, Vector3(x + .11, y, z * .24), Vector3(z * PI / 2, 0, 0), 16)
			B(n, "ink", Vector3(.31, 1.7, .01), Vector3(.37, .95, .228))
			B(n, "teal", Vector3(.335, 1.72, .02), Vector3(.545, .95, .39), Vector3(0, -1.4, 0))
			for y: float in [.55, 1.25]:
				B(n, "slate", Vector3(.3, .015, .08), Vector3(.37, y, .25))
			for i in 4:
				book(n, [Color(.3, .06, .05), Color(.06, .15, .3), Color(.3, .22, .05)][i % 3], Vector3(.37, .58 + i * .033, .27), Vector3(0, i * .3, 0), Vector3(.13, .03, .17))
			T(n, "FREAK", .16, "medred", Vector3(-.37, 1.05, .246), Vector3(0, 0, .15))
			B(n, "slate", Vector3(1.9, .08, .47), Vector3(0, .04, 0))
		"sch_podium":
			for i in 3:
				B(n, ["gilt", "satin", "bronze"][i], Vector3(.56, [.72, .5, .32][i], .5), Vector3([0, -.58, .58][i], [.36, .25, .16][i], 0))
				B(n, wood(.18), Vector3(.6, .04, .54), Vector3([0, -.58, .58][i], [.74, .52, .34][i], 0))
				for z: int in [-1, 1]:
					T(n, str(i + 1), .22, "ink", Vector3([0, -.58, .58][i], [.4, .27, .16][i], z * .256), Vector3(0, 0 if z > 0 else PI, 0))
			V(n, "gilt", [[0, .0], [0, .07], [.02, .07], [.05, .02], [.12, .018], [.16, .07], [.3, .09], [.3, .08], [.17, .05]], Vector3(0, .76, 0))
			for s: int in [-1, 1]:
				W(n, "gilt", .008, [Vector3(s * .08, 1.03, 0), Vector3(s * .15, 1.0, 0), Vector3(s * .13, .93, 0), Vector3(s * .06, .92, 0)])
			M(n, "ivred", .06, Vector3(0, 1.03, 0), Vector3(1, .4, 1), .2)
			W(n, "ivred", .012, [Vector3(.07, 1.06, .04), Vector3(.075, .9, .06), Vector3(.06, .76, .12), Vector3(.05, .74, .27), Vector3(.05, .5, .275)])
		"sch_hoop":
			L(n, "slate", .07, Vector3(0, 0, -.9), Vector3(0, 2.6, -.9))
			L(n, "slate", .045, Vector3(0, 2.5, -.9), Vector3(0, 2.75, -.15))
			B(n, "slate", Vector3(.7, .3, .9), Vector3(0, .15, -1.0))
			B(n, "scrub", Vector3(1.6, 1.0, .05), Vector3(0, 2.9, -.12))
			for q: Array in [[Vector3(.5, .03, .01), Vector3(0, 3.0, -.09)], [Vector3(.5, .03, .01), Vector3(0, 2.64, -.09)], [Vector3(.03, .38, .01), Vector3(-.24, 2.82, -.09)], [Vector3(.03, .38, .01), Vector3(.24, 2.82, -.09)]]:
				B(n, "medred", q[0], q[1])
			hoop(n, "flare", .23, .014, Vector3(0, 2.6, .16))
			for i in 12:
				var a := i * TAU / 12
				W(n, "medcloth", .005, [Vector3(cos(a) * .23, 2.59, .16 + sin(a) * .23), Vector3(cos(a + .3) * .16, 2.42, .16 + sin(a + .3) * .16), Vector3(cos(a) * .13, 2.24, .16 + sin(a) * .13)], 5, 10)
			O(n, "flare", .12, Vector3(.45, .12, .3))
			for k in 3:
				R(n, "ink", .121, .003, Vector3(.45, .12, .3), Vector3(k * 1.05, k * .8, 0))
		"sch_vault":
			for i in 4:
				B(n, wood(.2 + .02 * (i % 2)), Vector3(1.15 - i * .1, .24, .62 - i * .06), Vector3(0, .12 + i * .25, 0))
				for x: int in [-1, 1]:
					B(n, "ink", Vector3(.16, .05, .01), Vector3(x * .25, .14 + i * .25, .312 - i * .03))
			S(n, "hide", [[-.21, 0], [.21, 0], [.19, .1], [.08, .15], [-.08, .15], [-.19, .1]], .86, Vector3(0, 1.0, 0), Vector3(), .03)
			for x: int in [-1, 1]:
				B(n, "strapping", Vector3(.04, .01, .3), Vector3(x * .3, 1.152, 0))
			B(n, "cylblue", Vector3(1.0, .07, 1.0), Vector3(0, .035, .95))
			B(n, "scrub", Vector3(1.01, .012, .03), Vector3(0, .066, .5))
			blood(n, .55, Vector3(.1, .076, 1.0))
		"sch_board":
			for x: int in [-1, 1]:
				L(n, wood(.2), .03, Vector3(x * .75, .1, 0), Vector3(x * .75, 1.9, 0))
				L(n, wood(.2), .03, Vector3(x * .75, .1, -.3), Vector3(x * .75, .1, .3))
				wheels(n, .75, .28)
			B(n, wood(.22), Vector3(1.5, 1.05, .05), Vector3(0, 1.32, 0))
			for z: int in [-1, 1]:
				B(n, K(Color(.03, .07, .05), .9), Vector3(1.38, .93, .012), Vector3(0, 1.32, z * .03))
				B(n, wood(.2), Vector3(1.3, .03, .08), Vector3(0, .78, z * .05))
			T(n, "I WILL NOT LOOK AT IT", .075, "ivory", Vector3(0, 1.68, .04))
			for i in 5:
				T(n, "I WILL NOT LOOK AT IT", .07 - i * .002, "ivory", Vector3(sin(i * 3.0) * .02, 1.56 - i * .13, .04), Vector3(0, 0, -.012 * i))
			T(n, "IT LOOKED AT ME", .15, "medred", Vector3(0, 1.32, -.04), Vector3(0, PI, .06))
			for i in 4:
				C(n, ["ivory", "ivory", "flare", "ceramic"][i], .007, .06, Vector3(-.3 + i * .11, .803, .05), Vector3(0, 0, PI / 2), 8)
		"sch_cubby":
			B(n, wood(.23), Vector3(1.5, .05, .4), Vector3(0, 1.12, 0))
			B(n, wood(.23), Vector3(1.5, .06, .4), Vector3(0, .03, 0))
			B(n, wood(.2), Vector3(1.5, 1.1, .03), Vector3(0, .57, -.19))
			for i in 5:
				B(n, wood(.23), Vector3(.03, 1.08, .4), Vector3(-.735 + i * .3675, .57, 0))
			B(n, wood(.23), Vector3(1.48, .03, .38), Vector3(0, .57, 0))
			for i in 8:
				var x := -.55 + (i % 4) * .367
				var y := .06 + (i / 4) * .525
				T(n, ["AMY", "BEN", "CLO", "DAN", "EVE", "FIN", "GUS", "???"][i], .05, ["flare", "cylblue", "teal", "medred"][i % 4], Vector3(x, y + .49, .205) if i > 3 else Vector3(x, y + .47, .2))
				match i % 4:
					0: M(n, ["flare", "cylgreen"][i / 4], .12, Vector3(x, y + .12, .02), Vector3(1, 1.1, .8), .3, i, 26)
					1:
						for s: int in [-1, 1]:
							S(n, "medred", [[-.08, 0], [.09, 0], [.07, .05], [-.02, .06], [-.03, .16], [-.08, .16]], .07, Vector3(x + s * .05, y, 0), Vector3(), .015)
					2: B(n, "teal", Vector3(.2, .16, .12), Vector3(x, y + .08, 0)); W(n, "teal", .008, [Vector3(x - .05, y + .16, 0), Vector3(x, y + .22, 0), Vector3(x + .05, y + .16, 0)])
					3:
						if i == 7:
							for k in 5:
								O(n, "l_red", .012, Vector3(x - .06 + k * .03, y + .2 + .04 * sin(k * 3.0), -.12), Vector3.ONE, 10)
							lamp(n, Color(1, .1, .05), .5, 1.2, Vector3(x, y + .2, .05))
						else:
							M(n, "scrub", .13, Vector3(x, y + .08, 0), Vector3(1.1, .5, 1), .8, i, 26)
		"sch_bus":
			L(n, "hazard", .04, Vector3(0, 0, 0), Vector3(0, 2.3, 0))
			C(n, "slate", .22, .05, Vector3())
			S(n, "dozer", [[-.32, -.14], [-.14, -.32], [.14, -.32], [.32, -.14], [.32, .14], [.14, .32], [-.14, .32], [-.32, .14]], .02, Vector3(0, 2.3, .0), Vector3(0, PI / 2, 0), .004)
			for z: int in [-1, 1]:
				T(n, "SCHOOL", .11, "ink", Vector3(0, 2.36, z * .045), Vector3(0, 0 if z > 0 else PI, 0))
				T(n, "BUS", .11, "ink", Vector3(0, 2.2, z * .045), Vector3(0, 0 if z > 0 else PI, 0))
			for i in 3:
				var x := -.35 + i * .3
				M(n, ["medred", "cylblue", "hivis"][i], .13, Vector3(x, .16, .35 + .06 * i), Vector3(.9, 1.2, .7), .25, i, 28)
				W(n, "ink", .009, [Vector3(x - .05, .28, .28), Vector3(x - .06, .2, .24), Vector3(x - .05, .08, .27)])
				W(n, "ink", .009, [Vector3(x + .05, .28, .28), Vector3(x + .06, .2, .24), Vector3(x + .05, .08, .27)])
			S(n, "medcloth", [[-.06, 0], [.07, 0], [.05, .04], [-.02, .05], [-.05, .05]], .05, Vector3(.6, .0, .5), Vector3(0, 1, 0), .01)
		"sch_trophies":
			B(n, wood(.13), Vector3(1.5, .5, .42), Vector3(0, .25, 0))
			for z: int in [-1, 1]:
				for x: int in [-1, 1]:
					B(n, wood(.16), Vector3(.64, .36, .02), Vector3(x * .36, .25, z * .212))
					O(n, "brassy", .018, Vector3(x * .08, .28, z * .23), Vector3.ONE, 12)
			B(n, wood(.13), Vector3(1.5, .06, .42), Vector3(0, 1.75, 0))
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					L(n, wood(.13), .022, Vector3(x * .72, .5, z * .18), Vector3(x * .72, 1.75, z * .18))
			for y: float in [.52, .95, 1.36]:
				pane(n, Color(.7, .9, .9), .25, Vector3(1.42, .012, .36), Vector3(0, y, 0))
				for i in 4:
					var x := -.51 + i * .34
					var h := .16 + .05 * ((i * 3 + int(y * 10)) % 4)
					V(n, ["gilt", "silverwork", "bronze"][(i + int(y * 7)) % 3], [[0, 0], [0, .05], [.03, .05], [.05, .014], [h * .5, .014], [h * .62, .05], [h, .065], [h, .055], [h * .65, .03]], Vector3(x, y + .008, 0), Vector3(), 22)
			for z: int in [-1, 1]:
				pane(n, Color(.7, .9, .9), .12, Vector3(1.4, 1.2, .01), Vector3(0, 1.13, z * .19))
			skull(n, Vector3(.17, 1.44, .02), .2, 0, .7)
			B(n, "l_white", Vector3(1.3, .015, .03), Vector3(0, 1.71, 0))
			lamp(n, Color(1, .9, .7), 1.2, 2.5, Vector3(0, 1.55, .1))
		"sch_puppets":
			for x: int in [-1, 1]:
				B(n, "medred", Vector3(.06, 1.9, .5), Vector3(x * .62, .95, 0))
			B(n, "medred", Vector3(1.3, .9, .05), Vector3(0, .45, .22))
			B(n, "medred", Vector3(1.3, .9, .05), Vector3(0, .45, -.22))
			S(n, "gilt", [[-.65, 0], [.65, 0], [.65, .14], [.35, .2], [.2, .36], [-.2, .36], [-.35, .2], [-.65, .14]], .05, Vector3(0, 1.8, .22), Vector3(0, PI / 2, 0), .01)
			for x: int in [-1, 1]:
				sheet_(n, "scarfred", .36, .86, func(u: float, _v: float) -> float: return .035 * sin(u * 50), Vector3(x * .42, 1.36, .2), Vector3(PI / 2, 0, 0), 30)
			for i in 9:
				O(n, "l_gold", .02, Vector3(-.56 + i * .14, 1.82, .26), Vector3.ONE, 10)
			for i in 2:
				var h: Node3D = hub(n, ["swing", 1.4 + i * .5, .16], Vector3(-.18 + i * .36, 1.72, 0))
				for k: int in [-1, 1]:
					L(h, "medcloth", .003, Vector3(k * .05, 0, 0), Vector3(k * .09, -.5, 0))
				O(h, "ivory", .075, Vector3(0, -.42, 0), Vector3(1, 1.15, 1))
				S(h, ["teal", "hivis"][i], [[-.05, 0], [.05, 0], [.035, .2], [-.035, .2]], .17, Vector3(0, -.68, 0), Vector3(), .02)
				for k: int in [-1, 1]:
					O(h, "ink", .013, Vector3(k * .028, -.4, .066), Vector3.ONE, 10)
					L(h, ["teal", "hivis"][i], .018, Vector3(k * .08, -.5, 0), Vector3(k * .13, -.66, .04))
				W(h, "medred", .006, [Vector3(-.035, -.45, .066), Vector3(0, -.47, .076), Vector3(.035, -.45, .066)])
			lamp(n, Color(1, .75, .4), 1.6, 3, Vector3(0, 1.6, .5))
