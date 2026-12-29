extends Stage
## Places where people used to live, drink, learn and pray.
static func wood(k := .16) -> Material:
	return K(Color(k * 1.25, k * .72, k * .42), .5)
static func legs(n: Node3D, f: Variant, x: float, z: float, h: float, s := .05) -> void:
	for a in [-1, 1]:
		for b in [-1, 1]:
			B(n, f, Vector3(s, h, s), Vector3(a * x, h / 2, b * z))
static func build(n: Node3D, id: String) -> void:
	match id:
		"bunk":
			for x in [-1, 1]:
				for z in [-1, 1]:
					L(n, "slate", .025, Vector3(x * .43, 0, z * .95), Vector3(x * .43, 1.75, z * .95))
			for y in [.4, 1.3]:
				B(n, "slate", Vector3(.86, .05, 1.9), Vector3(0, y, 0))
				S(n, "medcloth", [[-.92, 0], [.92, 0], [.92, .13], [-.92, .13]], .8, Vector3(0, y + .03, 0), Vector3(), .05)
				M(n, "ranger" if y < 1 else "bedroll", .4, Vector3(.05, y + .16, .25), Vector3(1.0, .22, 1.5), .5, int(y * 9))
				M(n, "medcloth", .2, Vector3(0, y + .19, -.7), Vector3(1.4, .4, .8), .3)
			for i in 5:
				L(n, "slate", .014, Vector3(.43, .3 + i * .28, .65), Vector3(.43, .3 + i * .28, .95))
			L(n, "slate", .018, Vector3(.43, .1, .65), Vector3(.43, 1.7, .65))
			W(n, "medcloth", .04, [Vector3(-.4, 1.4, .3), Vector3(-.48, 1.1, .3), Vector3(-.45, .7, .35)])
			paint(n, 22, Vector2(0.72, 0.90), Color.WHITE, Vector3(-.1, .57, -.2) + Vector3(0, 0.031, 0))
		"locker":
			for i in 3:
				var x := -.37 + i * .37
				B(n, "ink", Vector3(.33, 1.8, .02), Vector3(x, .97, .2))
				B(n, "slate", Vector3(.36, 1.86, .44), Vector3(x, .97, -.02))
				if i != 2:
					B(n, "cylblue", Vector3(.34, 1.8, .025), Vector3(x, .97, .235))
				if i != 2:
					for k in 4:
						B(n, "ink", Vector3(.2, .015, .01), Vector3(x, 1.6 + k * .05, .25))
				if i != 2:
					B(n, "satin", Vector3(.025, .1, .04), Vector3(x + .13, 1.0, .255))
					T(n, str(12 + i), .06, "stencil", Vector3(x, 1.45, .25))
			B(n, "ink", Vector3(.31, 1.75, .01), Vector3(.37, .97, .215))
			B(n, "cylblue", Vector3(.34, 1.8, .025), Vector3(.68, .97, .37), Vector3(0, -1.15, 0))
			B(n, "slate", Vector3(.3, .015, .1), Vector3(.37, 1.6, .24))
			M(n, "hivis", .15, Vector3(.37, 1.15, .24), Vector3(.8, 2.4, .5), .5)
			B(n, "enamel", Vector3(.1, .14, .004), Vector3(.7, 1.4, .36), Vector3(0, -1.15, .1))
			B(n, "slate", Vector3(1.15, .05, .46), Vector3(0, .03, 0))
			paint(n, 22, Vector2(0.47, 0.39), Color.WHITE, Vector3(.37, .1, .32) + Vector3(0, 0.018, 0))
		"desk":
			B(n, wood(.2), Vector3(1.5, .05, .75), Vector3(0, .74, 0))
			B(n, "slate", Vector3(.42, .68, .68), Vector3(.5, .36, 0))
			for i in 3:
				B(n, "tin", Vector3(.38, .19, .02), Vector3(.5, .16 + i * .21, .345))
				B(n, "satin", Vector3(.12, .02, .03), Vector3(.5, .2 + i * .21, .36))
			B(n, "slate", Vector3(.04, .7, .68), Vector3(-.7, .36, 0))
			B(n, "slate", Vector3(1.0, .4, .03), Vector3(-.2, .5, -.3))
			S(n, "scrub", [[-.2, 0], [.17, 0], [.17, .34], [-.05, .34], [-.2, .24]], .4, Vector3(-.2, .84, -.1), Vector3(0, .1, 0), .03)
			B(n, "scrub", Vector3(.28, .06, .26), Vector3(-.2, .79, -.1))
			screen(n, 1, Vector2(.32, .25), Color(1, .65, .2), Vector3(-.183, 1.01, .074), Vector3(0, .1, 0))
			B(n, "scrub", Vector3(.42, .03, .15), Vector3(-.2, .78, .22))
			for i in 30:
				B(n, "ceramic", Vector3(.028, .015, .028), Vector3(-.37 + (i % 10) * .037, .8, .18 + (i / 10) * .037))
			V(n, "ceramic", [[0, .04], [.1, .042], [.1, .036], [.01, .034], [.01, 0]], Vector3(.25, .765, .2))
			for i in 4:
				B(n, "paper", Vector3(.21, .004, .29), Vector3(.45, .768 + i * .005, .05), Vector3(0, .15 * i, 0))
			lamp(n, Color(1, .65, .25), .7, 2, Vector3(-.2, 1.05, .4))
		"books":
			var w := wood(.13)
			for x in [-1, 1]:
				B(n, w, Vector3(.04, 2.05, .34), Vector3(x * .62, 1.03, 0))
			B(n, w, Vector3(1.24, 2.0, .02), Vector3(0, 1.03, -.16))
			for i in 6:
				B(n, w, Vector3(1.24, .035, .33), Vector3(0, .06 + i * .395, 0))
			for y in 5:
				var x := -.57
				var i := y * 7
				while x < .54:
					i += 1
					var t := .025 + .02 * fposmod(sin(i * 12.9) * 43.7, 1.0)
					var h := .22 + .1 * fposmod(sin(i * 4.1) * 91.7, 1.0)
					if i % 9 != 0:
						B(n, ["oxblood", "storm", "burl", "cylgreen", "canvas", "ink", "abyss"][i % 7], Vector3(t * .94, h, .2), Vector3(x + t / 2, .08 + y * .395 + h / 2, .03), Vector3(0, 0, .1 * float(i % 11 == 0)))
					if i % 9 != 0:
						B(n, "gilt", Vector3(t * .6, .012, .003), Vector3(x + t / 2, .08 + y * .395 + h * .8, .132))
					x += t + .002
			O(n, "bone", .075, Vector3(.42, 1.75, .08), Vector3(.8, .95, 1)) if false else null
			B(n, "paper", Vector3(.2, .05, .26), Vector3(.1, 2.09, .0), Vector3(0, .4, 0))
		"piano":
			var k := "blackmarble"
			B(n, k, Vector3(1.5, 1.2, .35), Vector3(0, .62, -.18))
			B(n, k, Vector3(1.56, .04, .42), Vector3(0, 1.24, -.17))
			S(n, k, [[0, 0], [.32, 0], [.32, .06], [0, .1]], 1.5, Vector3(0, .62, 0), Vector3(), .01)
			for x in [-1, 1]:
				V(n, k, [[0, .05], [.05, .03], [.3, .045], [.55, .03], [.64, .05], [.64, 0]], Vector3(x * .7, 0, .25))
				B(n, k, Vector3(.05, .14, .34), Vector3(x * .73, .72, .16))
			for i in 35:
				if i not in [11, 24]:
					B(n, "tooth", Vector3(.037, .02, .17), Vector3(-.68 + i * .04, .72, .2))
			for i in 34:
				if i % 7 not in [2, 6]:
					B(n, "ink", Vector3(.02, .025, .1), Vector3(-.66 + i * .04, .735, .165))
			B(n, "burl", Vector3(.6, .3, .02), Vector3(0, 1.0, .02), Vector3(-.2, 0, 0))
			for x in [-.09, .13]:
				B(n, "paper", Vector3(.2, .28, .004), Vector3(x, 1.0, .04), Vector3(-.2, 0, 0))
			for i in 3:
				B(n, "brassy", Vector3(.04, .015, .1), Vector3(-.08 + i * .08, .07, .05))
				B(n, k, Vector3(.7, .05, .32), Vector3(0, .47, .68)) if i == 0 else null
			for x in [-1, 1]:
				for z in [-1, 1]:
					L(n, k, .018, Vector3(x * .3, 0, .68 + z * .12), Vector3(x * .3, .45, .68 + z * .12))
		"fridge":
			B(n, "enamel", Vector3(.78, 1.75, .66), Vector3(0, .92, -.03))
			B(n, "enamel", Vector3(.77, 1.18, .07), Vector3(.01, .66, .33), Vector3(0, .06, 0))
			B(n, "enamel", Vector3(.77, .5, .07), Vector3(0, 1.53, .33))
			for y in [1.0, 1.42]:
				B(n, "satin", Vector3(.03, .22, .05), Vector3(-.32, y, .39))
			C(n, "gilt", .05, .01, Vector3(.24, 1.66, .365), Vector3(PI / 2, 0, 0))
			B(n, "ink", Vector3(.7, .06, .5), Vector3(0, .03, 0))
			for i in 4:
				B(n, "paper", Vector3(.12, .15, .003), Vector3(-.12 + (i % 2) * .2, 1.0 - (i / 2) * .22, .368), Vector3(0, .06, .15 * sin(i * 4)))
				C(n, ["crimson", "cylblue", "dozer", "cylgreen"][i], .014, .008, Vector3(-.12 + (i % 2) * .2, 1.06 - (i / 2) * .22, .37), Vector3(PI / 2, 0, 0))
			for i in 4:
				W(n, "ivred", .014, [Vector3(-.2 + i * .13, .1, .37), Vector3(-.2 + i * .14, .05, .4), Vector3(-.22 + i * .15, .01, .5)])
			paint(n, 22, Vector2(0.77, 0.48), Color.WHITE, Vector3(.0, .01, .5) + Vector3(0, 0.016, 0))
		"stove":
			B(n, "enamel", Vector3(.75, .85, .65), Vector3(0, .45, 0))
			B(n, "enamel", Vector3(.75, .25, .05), Vector3(0, 1.0, -.3))
			B(n, "ink", Vector3(.72, .02, .6), Vector3(0, .885, 0))
			B(n, "ink", Vector3(.6, .35, .02), Vector3(0, .45, .33))
			B(n, "satin", Vector3(.6, .03, .05), Vector3(0, .7, .36))
			for i in 4:
				C(n, "ink", .035, .03, Vector3(-.27 + i * .18, .8, .325), Vector3(PI / 2, 0, 0))
				B(n, "ceramic", Vector3(.006, .03, .004), Vector3(-.27 + i * .18, .815, .357))
			for q in [[-.18, -.14, 0], [.18, -.14, 1], [-.18, .15, 0], [.18, .15, 0]]:
				for i in 3:
					R(n, "ember" if q[2] else "graphite", .04 + i * .035, .012, Vector3(q[0], .9, q[1]), Vector3(PI / 2, 0, 0))
			V(n, "tin", [[0, .13], [.02, .14], [.18, .14], [.18, .13], [.03, .12], [.03, 0]], Vector3(-.18, .91, .15))
			L(n, "burl", .014, Vector3(-.05, 1.05, .17), Vector3(.2, 1.07, .28))
			M(n, "gut", .1, Vector3(-.18, 1.02, .15), Vector3(1, .6, 1), .7)
			lamp(n, Color(1, .3, .1), .7, 1.6, Vector3(.18, 1.1, -.1))
			C(n, "ceramic", .09, .02, Vector3(0, 1.0, -.27), Vector3(PI / 2, 0, 0))
		"toilet":
			V(n, "ceramic", [[0, .16], [.05, .15], [.2, .11], [.3, .16], [.4, .2], [.42, .2], [.42, .15], [.3, .1], [.24, 0]], Vector3(0, 0, .08))
			Smith.on(n, Forge.ring(.18, .025), "ceramic", Vector3(0, .43, .1), Vector3(PI / 2, 0, 0), Vector3(1, 1.15, 1))
			B(n, "ceramic", Vector3(.42, .38, .18), Vector3(0, .6, -.2))
			B(n, "ceramic", Vector3(.45, .04, .21), Vector3(0, .81, -.2))
			S(n, "ceramic", [[-.02, 0], [.02, 0], [.02, .4], [-.02, .4]], .36, Vector3(0, .44, -.1), Vector3(-.12, 0, 0), .012)
			B(n, "satin", Vector3(.06, .015, .03), Vector3(-.14, .73, -.1))
			C(n, "ivred", .11, .01, Vector3(0, .31, .08))
			C(n, "paper", .05, .1, Vector3(.3, .5, 0), Vector3(0, 0, -PI / 2))
			W(n, "ivred", .012, [Vector3(.05, .44, .29), Vector3(.06, .3, .27), Vector3(.08, .02, .25)])
		"bath":
			V(n, "enamel", [[.16, 0], [.16, .2], [.22, .28], [.42, .345], [.6, .37], [.62, .41], [.65, .42], [.675, .41], [.675, .385], [.64, .355], [.45, .325], [.26, .25], [.22, .15], [.22, 0]], Vector3(), Vector3(), 48).scale = Vector3(1, 2.12, 1)
			for x in [-1, 1]:
				for z in [-1, 1]:
					O(n, "brassy", .07, Vector3(x * .2, .08, z * .42), Vector3(1, 1.3, 1.2))
			C(n, "ivred", .335, .012, Vector3(0, .53, 0)).scale = Vector3(1, 2.12, 1)
			W(n, "brassy", .02, [Vector3(0, .1, .95), Vector3(0, .8, .95), Vector3(0, .85, .85), Vector3(0, .78, .76)])
			for x in [-1, 1]:
				C(n, "brassy", .03, .05, Vector3(x * .08, .8, .95))
			W(n, "belly", .035, [Vector3(-.2, .5, -.2), Vector3(-.34, .62, -.18), Vector3(-.42, .56, -.15), Vector3(-.44, .3, -.12)])
			O(n, "belly", .05, Vector3(-.44, .27, -.12), Vector3(.6, 1.2, 1))
			for i in 4:
				W(n, "belly", .01, [Vector3(-.44, .24, -.15 + i * .02), Vector3(-.445, .14 + .01 * (i % 3), -.155 + i * .025)])
			M(n, "belly", .11, Vector3(0, .56, -.55), Vector3(.9, .7, 1), .15)
			paint(n, 22, Vector2(0.90, 0.99), Color.WHITE, Vector3(-.5, .01, -.1) + Vector3(0, 0.018, 0))
		"hearth":
			var q := stone(.32)
			for x in [-1, 1]:
				B(n, q, Vector3(.28, 1.05, .5), Vector3(x * .62, .53, -.05))
				B(n, stone(.38), Vector3(.34, .12, .56), Vector3(x * .62, .06, -.03))
			B(n, q, Vector3(1.55, .28, .5), Vector3(0, 1.15, -.05))
			B(n, wood(.12), Vector3(1.75, .09, .62), Vector3(0, 1.33, 0))
			B(n, K(Color(.03, .025, .02)), Vector3(1.0, 1.0, .05), Vector3(0, .52, -.27))
			B(n, stone(.2), Vector3(1.6, .05, .8), Vector3(0, .025, .1))
			for i in 3:
				L(n, "soot", .06, Vector3(-.28, .12 + i * .07, -.12 + i * .08), Vector3(.28, .12 + i * .07 + .04, -.02 - i * .05))
			M(n, "ember", .22, Vector3(0, .07, -.05), Vector3(1.4, .3, .8), .7)
			fire(n, Vector3(0, .2, -.03), 1.6)
			C(n, "gilt", .09, .03, Vector3(0, 1.5, .02), Vector3(PI / 2, 0, 0))
			B(n, wood(.1), Vector3(.24, .26, .08), Vector3(0, 1.5, -.02))
			for x in [-.6, .6]:
				V(n, "brassy", [[0, .05], [.02, .02], [.16, .015], [.18, .03], [.18, 0]], Vector3(x, 1.375, 0))
				C(n, "tooth", .015, .1, Vector3(x, 1.55, 0))
			O(n, "bone", .07, Vector3(.34, 1.45, .03), Vector3(.8, .95, 1))
			for x in [-1, 1]:
				O(n, "ink", .016, Vector3(.34 + x * .025, 1.455, .092))
		"tallclock":
			var w := "burl"
			B(n, w, Vector3(.55, .4, .36), Vector3(0, .2, 0))
			B(n, w, Vector3(.4, 1.1, .28), Vector3(0, .95, 0))
			B(n, w, Vector3(.55, .5, .36), Vector3(0, 1.72, 0))
			S(n, w, [[-.28, 0], [.28, 0], [.3, .04], [.1, .17], [0, .2], [-.1, .17], [-.3, .04]], .38, Vector3(0, 1.97, 0), Vector3(0, PI / 2, 0), .02)
			B(n, "ink", Vector3(.26, .9, .02), Vector3(0, .95, .135))
			C(n, "enamel", .19, .02, Vector3(0, 1.73, .18), Vector3(PI / 2, 0, 0))
			R(n, "gilt", .195, .012, Vector3(0, 1.73, .2))
			for i in 12:
				var a := i * TAU / 12
				B(n, "ink", Vector3(.01, .035, .004), Vector3(sin(a) * .155, 1.73 + cos(a) * .155, .203), Vector3(0, 0, -a))
			var p := hub(n, ["swing", 3.1, .12], Vector3(0, 1.38, .16))
			L(p, "brassy", .006, Vector3(), Vector3(0, -.62, 0))
			C(p, "gilt", .075, .02, Vector3(0, -.66, -.01), Vector3(PI / 2, 0, 0))
			for q in [[.9, .09, .02], [.075, .13, .012]]:
				var h := hub(n, ["spinz", -.02 * q[0] * 50 * .1], Vector3(0, 1.73, .206))
				B(h, "ink", Vector3(q[2], q[1], .004), Vector3(0, q[1] / 2, 0))
			B(n, glass(Color(.8, .9, .9), .12), Vector3(.28, .92, .01), Vector3(0, .95, .19))
		"pooltable":
			B(n, wood(.13), Vector3(1.35, .28, 2.3), Vector3(0, .7, 0))
			B(n, K(Color(.02, .2, .09), 1), Vector3(1.15, .02, 2.1), Vector3(0, .845, 0))
			for x in [-1, 1]:
				B(n, wood(.17), Vector3(.13, .1, 2.35), Vector3(x * .63, .87, 0))
			for z in [-1, 1]:
				B(n, wood(.17), Vector3(1.35, .1, .13), Vector3(0, .87, z * 1.11))
			for x in [-1, 1]:
				for z in [-1, 0, 1]:
					C(n, "ink", .06, .02, Vector3(x * .56, .91, z * 1.03))
					R(n, "brassy", .062, .009, Vector3(x * .56, .928, z * 1.03), Vector3(PI / 2, 0, 0))
			for x in [-1, 1]:
				for z in [-1, 1]:
					V(n, wood(.13), [[0, .06], [.08, .05], [.3, .1], [.55, .08], [.55, 0]], Vector3(x * .5, 0, z * .9))
			for i in 11:
				O(n, ["dozer", "cylblue", "crimson", "abyss", "flare", "cylgreen", "oxblood", "ink", "dozer", "eyewhite", "crimson"][i], .029, Vector3(-.4 + fposmod(i * .37, .85), .885, -.8 + fposmod(i * .61, 1.6)), Vector3.ONE, 18)
			L(n, "burl", .012, Vector3(-.3, .9, .9), Vector3(.35, .91, -.35))
			L(n, "burl", .012, Vector3(.75, .0, .4), Vector3(.7, 1.2, .5))
			paint(n, 22, Vector2(0.72, 0.90), Color.WHITE, Vector3(.2, .853, .4) + Vector3(0, 0.016, 0))
		"jukebox":
			S(n, "burl", [[-.42, 0], [.42, 0], [.42, 1.0], [.3, 1.35], [0, 1.52], [-.3, 1.35], [-.42, 1.0]], .55, Vector3(), Vector3(0, PI / 2, 0), .03)
			for q in [[.38, "l_pink"], [.33, "l_amber"], [.28, "l_cyan"]]:
				W(n, q[1], .022, [Vector3(-q[0], .3, .29), Vector3(-q[0], 1.0, .29), Vector3(-q[0] * .7, 1.0 + q[0] * .85, .29), Vector3(0, 1.0 + q[0] * 1.2, .29), Vector3(q[0] * .7, 1.0 + q[0] * .85, .29), Vector3(q[0], 1.0, .29), Vector3(q[0], .3, .29)])
			for i in 9:
				B(n, "gilt", Vector3(.42, .012, .02), Vector3(0, .15 + i * .05, .29))
			screen(n, 7, Vector2(.4, .26), Color(1, .5, .15), Vector3(0, 1.0, .285))
			B(n, "satin", Vector3(.44, .16, .06), Vector3(0, .74, .3), Vector3(-.5, 0, 0))
			for i in 10:
				C(n, "ceramic" if i % 3 else "l_red", .012, .02, Vector3(-.17 + i * .038, .75, .33), Vector3(1.0, 0, 0))
			lamp(n, Color(1, .45, .4), 1.6, 3.5, Vector3(0, 1.0, .7))
		"arcade":
			S(n, "abyss", [[-.4, 0], [.35, 0], [.35, .8], [.5, .92], [.46, 1.0], [.15, 1.12], [.05, 1.55], [.3, 1.62], [.3, 1.85], [-.4, 1.85]], .68, Vector3(), Vector3(), .01)
			for x in [-1, 1]:
				S(n, "l_violet", [[-.4, 0], [.35, 0], [.35, .015], [-.4, .015]], .012, Vector3(x * .345, 1.0, 0), Vector3(), .002)
			screen(n, 5, Vector2(.52, .42), Color(.3, 1, 1), Vector3(0, 1.32, .11), Vector3(-.23, 0, 0), 1.3)
			B(n, "l_pink", Vector3(.6, .18, .01), Vector3(0, 1.73, .302))
			T(n, "MEAT INVADERS", .075, "ink", Vector3(0, 1.73, .312))
			L(n, "satin", .008, Vector3(-.17, .98, .33), Vector3(-.17, 1.08, .34))
			O(n, "crimson", .028, Vector3(-.17, 1.1, .34))
			for i in 5:
				C(n, ["l_red", "l_blue", "l_green", "l_amber", "l_pink"][i], .018, .02, Vector3(.04 + (i % 3) * .06, .97 - (i / 3) * .012, .33 + (i / 3) * .06), Vector3(.3, 0, 0))
			for x in [-1, 1]:
				B(n, "graphite", Vector3(.14, .2, .02), Vector3(x * .1, .5, .355))
				B(n, "l_red", Vector3(.02, .03, .01), Vector3(x * .1, .54, .37))
			lamp(n, Color(.6, .3, 1), 1.1, 2.6, Vector3(0, 1.35, .6))
		"blackboard":
			for x in [-1, 1]:
				B(n, wood(), Vector3(.05, 1.9, .05), Vector3(x * .85, .97, 0))
				B(n, wood(), Vector3(.05, .05, .6), Vector3(x * .85, .06, 0))
				O(n, "polymer", .035, Vector3(x * .85, .035, .28))
				O(n, "polymer", .035, Vector3(x * .85, .035, -.28))
			B(n, K(Color(.03, .07, .055), .9), Vector3(1.6, 1.0, .03), Vector3(0, 1.35, 0))
			for y in [.83, 1.87]:
				B(n, wood(), Vector3(1.7, .06, .06), Vector3(0, y, 0))
			T(n, "10  9  8  7  6", .14, "paper", Vector3(-.1, 1.65, .02))
			T(n, "5  4  3", .14, "paper", Vector3(-.4, 1.42, .02), Vector3(0, 0, .02))
			T(n, "2", .3, "paper", Vector3(.1, 1.2, .02), Vector3(0, 0, -.08))
			paint(n, 11, Vector2(1.4, .5), Color(.7, .66, .5), Vector3(0, 1.08, .022), true)
			for i in 3:
				C(n, "paper", .01, .07, Vector3(-.3 + i * .16, .87, .04), Vector3(0, 0, PI / 2))
		"schooldesk":
			S(n, wood(.24), [[-.25, 0], [.22, 0], [.22, .03], [-.25, .03]], .62, Vector3(0, .7, 0), Vector3(-.09, 0, 0), .01)
			for x in [-1, 1]:
				W(n, "satin", .016, [Vector3(x * .27, .0, .22), Vector3(x * .27, .68, .15), Vector3(x * .27, .68, -.18), Vector3(x * .27, .02, -.25)])
				W(n, "satin", .016, [Vector3(x * .17, .02, -.42), Vector3(x * .17, .42, -.45), Vector3(x * .17, .43, -.78), Vector3(x * .17, .02, -.85)])
				W(n, "satin", .014, [Vector3(x * .17, .43, -.76), Vector3(x * .17, .8, -.86)])
			B(n, wood(.24), Vector3(.4, .025, .38), Vector3(0, .45, -.61))
			B(n, wood(.24), Vector3(.4, .2, .02), Vector3(0, .78, -.85), Vector3(-.15, 0, 0))
			B(n, "paper", Vector3(.2, .005, .26), Vector3(-.05, .737, .02), Vector3(-.09, .2, 0))
			L(n, "dozer", .006, Vector3(.12, .75, .0), Vector3(.2, .757, .1))
			T(n, "HELP", .07, "ink", Vector3(.1, .735, .13), Vector3(-PI / 2 - .09, 0, .2))
		"pew":
			var w := wood(.11)
			B(n, w, Vector3(1.8, .05, .4), Vector3(0, .45, 0))
			B(n, w, Vector3(1.8, .55, .04), Vector3(0, .75, -.2), Vector3(-.12, 0, 0))
			B(n, w, Vector3(1.8, .06, .08), Vector3(0, 1.03, -.24))
			for x in [-1, 1]:
				S(n, w, [[-.28, 0], [.24, 0], [.24, .6], [.12, .68], [-.12, .72], [-.18, 1.05], [-.3, 1.1]], .05, Vector3(x * .9, 0, 0), Vector3(), .012)
			B(n, w, Vector3(1.7, .04, .1), Vector3(0, .82, -.3))
			for i in 3:
				B(n, "oxblood", Vector3(.12, .035, .17), Vector3(-.5 + i * .5, .5, .02), Vector3(0, i, 0))
		"safe":
			B(n, "gunblue", Vector3(.75, .9, .04), Vector3(0, .5, -.3))
			for q in [[Vector3(.75, .07, .6), Vector3(0, .08, 0)], [Vector3(.75, .07, .6), Vector3(0, .92, 0)], [Vector3(.07, .9, .6), Vector3(-.34, .5, 0)], [Vector3(.07, .9, .6), Vector3(.34, .5, 0)], [Vector3(.62, .02, .5), Vector3(0, .5, -.02)]]:
				B(n, "gunblue", q[0], q[1])
			var d := Node3D.new()
			d.position = Vector3(.37, .5, .32)
			d.rotation.y = 1.9
			n.add_child(d)
			B(d, "gunblue", Vector3(.74, .88, .09), Vector3(-.37, 0, 0))
			C(d, "satin", .09, .04, Vector3(-.42, .1, .04), Vector3(PI / 2, 0, 0))
			for i in 5:
				var a := i * TAU / 5
				L(d, "satin", .012, Vector3(-.42, -.15, .08), Vector3(-.42 + cos(a) * .12, -.15 + sin(a) * .12, .08))
			for i in 3:
				C(d, "satin", .025, .07, Vector3(-.72, -.25 + i * .25, 0), Vector3(0, 0, PI / 2))
			T(d, "PROPERTY", .06, "gilt", Vector3(-.4, .3, .047))
			B(n, "gilt", Vector3(.12, .04, .06), Vector3(-.15, .13, .05), Vector3(0, .5, 0))
			B(n, "paper", Vector3(.14, .01, .07), Vector3(.1, .52, .05), Vector3(0, .3, 0))
		"cradle":
			var h := hub(n, ["swing", 1.6, .16])
			for z in [-1, 1]:
				S(h, wood(.2), [[-.34, .02], [0, -.02], [.34, .02], [.34, .07], [0, .03], [-.34, .07]], .04, Vector3(0, 0, z * .36), Vector3(0, PI / 2, 0), .006)
				S(h, wood(.2), [[-.2, .1], [.2, .1], [.28, .55], [0, .68], [-.28, .55]], .035, Vector3(0, 0, z * .42), Vector3(0, PI / 2, 0), .01)
			for x in [-1, 1]:
				for i in 7:
					L(h, wood(.2), .011, Vector3(x * .2, .15, -.36 + i * .12), Vector3(x * .27, .52, -.36 + i * .12))
			for x in [-1, 1]:
				L(h, wood(.2), .018, Vector3(x * .275, .53, -.42), Vector3(x * .275, .53, .42))
			B(h, wood(.2), Vector3(.4, .03, .82), Vector3(0, .13, 0))
			M(h, "medcloth", .2, Vector3(0, .24, .05), Vector3(.9, .5, 1.6), .5)
			paint(h, 22, Vector2(0.36, 0.42), Color.WHITE, Vector3(.02, .33, -.05) + Vector3(0, 0.022, 0))
		"rocker":
			var h := hub(n, ["rock", 1.4, .1])
			var w := wood(.12)
			for x in [-1, 1]:
				W(h, w, .02, [Vector3(x * .25, .1, .5), Vector3(x * .25, .03, .25), Vector3(x * .25, .02, -.1), Vector3(x * .25, .12, -.5)])
				L(h, w, .018, Vector3(x * .25, .04, .2), Vector3(x * .25, .66, .2))
				L(h, w, .018, Vector3(x * .25, .04, -.18), Vector3(x * .22, 1.2, -.4))
				W(h, w, .018, [Vector3(x * .26, .66, .24), Vector3(x * .26, .68, 0), Vector3(x * .24, .68, -.27)])
			B(h, w, Vector3(.52, .035, .48), Vector3(0, .42, 0))
			for i in 6:
				L(h, w, .01, Vector3(-.17 + i * .068, .44, -.21), Vector3(-.17 + i * .068, 1.12, -.38))
			B(h, w, Vector3(.5, .12, .03), Vector3(0, 1.17, -.4), Vector3(-.25, 0, 0))
			M(h, "scarfred", .2, Vector3(0, .46, .0), Vector3(1.1, .25, 1.0), .4)
			W(h, "scarfred", .05, [Vector3(.05, .5, .15), Vector3(.1, .45, .28), Vector3(.1, .2, .31)])
		"vending":
			S(n, "medred", [[-.4, .05], [.36, .05], [.38, 1.95], [-.4, 1.95]], .95, Vector3(), Vector3(), .02)
			B(n, "ink", Vector3(.62, 1.35, .02), Vector3(-.13, 1.1, .38))
			B(n, "l_white", Vector3(.6, .03, .02), Vector3(-.13, 1.74, .4))
			for y in 5:
				B(n, "satin", Vector3(.6, .01, .08), Vector3(-.13, .52 + y * .25, .42))
				for x in 6:
					C(n, ["crimson", "cylblue", "dozer", "cylgreen", "flare", "abyss"][(x + y * 2) % 6], .036, .14, Vector3(-.36 + x * .095, .53 + y * .25, .42), Vector3(), 14)
			B(n, glass(Color(.8, .95, 1), .13), Vector3(.64, 1.37, .015), Vector3(-.13, 1.1, .48))
			B(n, "graphite", Vector3(.2, .7, .02), Vector3(.34, 1.25, .39))
			for i in 12:
				B(n, "ceramic", Vector3(.03, .025, .01), Vector3(.29 + (i % 3) * .045, 1.45 - (i / 3) * .04, .405))
			B(n, "l_green", Vector3(.12, .04, .01), Vector3(.335, 1.54, .405))
			B(n, "ink", Vector3(.6, .18, .02), Vector3(-.13, .24, .385))
			T(n, "COLD", .13, "stencil", Vector3(-.1, 1.86, .39))
			lamp(n, Color(1, .85, .8), 1.7, 4, Vector3(0, 1.3, .8))
		"cooler":
			B(n, "ceramic", Vector3(.34, .95, .34), Vector3(0, .48, 0))
			V(n, glass(Color(.4, .7, 1), .35), [[.95, .06], [1.02, .07], [1.07, .14], [1.35, .145], [1.4, .1], [1.4, 0]])
			C(n, K(Color(.25, .02, .02), .1), .13, .2, Vector3(0, 1.08, 0))
			B(n, "ink", Vector3(.22, .2, .02), Vector3(0, .75, .168))
			for x in [-1, 1]:
				B(n, "l_blue" if x < 0 else "l_red", Vector3(.035, .035, .04), Vector3(x * .05, .81, .19))
			B(n, "satin", Vector3(.2, .015, .09), Vector3(0, .65, .2))
			C(n, "ceramic", .035, .25, Vector3(.2, .6, .05))
			paint(n, 22, Vector2(0.50, 0.36), Color.WHITE, Vector3(.05, .01, .3) + Vector3(0, 0.016, 0))
		"bar":
			S(n, "burl", [[-.3, 0], [.2, 0], [.2, 1.0], [-.3, 1.0]], 1.85, Vector3(), Vector3(), .015)
			B(n, "blackmarble", Vector3(1.95, .06, .7), Vector3(0, 1.05, .02))
			for i in 4:
				B(n, "oxblood", Vector3(.38, .7, .02), Vector3(-.67 + i * .45, .55, .21))
			L(n, "brassy", .022, Vector3(-.9, .18, .33), Vector3(.9, .18, .33))
			for x in [-.8, 0, .8]:
				L(n, "brassy", .014, Vector3(x, .18, .33), Vector3(x, .18, .18))
			B(n, "brassy", Vector3(.5, .06, .1), Vector3(-.45, 1.35, -.1))
			for x in [-1, 1]:
				C(n, "brassy", .03, .27, Vector3(-.45 + x * .18, 1.08, -.1))
			for i in 3:
				L(n, "brassy", .012, Vector3(-.62 + i * .17, 1.35, -.02), Vector3(-.62 + i * .17, 1.28, .02))
				C(n, ["crimson", "ink", "ceramic"][i], .02, .13, Vector3(-.62 + i * .17, 1.38, -.05), Vector3(.3, 0, 0))
			for i in 6:
				V(n, ["amberlit", "cylgreen", "burl", "ivclear", "amberlit", "ivred"][i], [[0, .035], [.17, .037], [.22, .015], [.3, .013], [.31, .017], [.31, 0]], Vector3(.15 + i * .11, 1.08, -.18 + .06 * (i % 2)), Vector3(), 16)
			for i in 3:
				V(n, glass(Color(.9, .95, 1), .3), [[0, .03], [.1, .035], [.1, .032], [.01, .028], [.01, 0]], Vector3(.1 + i * .2, 1.08, .16), Vector3(), 14)
		"stool":
			V(n, "satin", [[0, .22], [.02, .23], [.05, .05], [.08, .025], [.68, .025], [.68, 0]])
			V(n, "oxblood", [[.68, .17], [.72, .19], [.77, .18], [.79, .12], [.79, 0]])
			R(n, "satin", .16, .012, Vector3(0, .3, 0), Vector3(PI / 2, 0, 0))
			for i in 3:
				var a := i * TAU / 3
				L(n, "satin", .009, Vector3(0, .3, 0), Vector3(cos(a) * .16, .3, sin(a) * .16))
		"gramophone":
			B(n, "burl", Vector3(.45, .55, .45), Vector3(0, .28, 0))
			B(n, "burl", Vector3(.5, .04, .5), Vector3(0, .57, 0))
			var h := hub(n, ["spin", 3.4], Vector3(0, .6, 0))
			C(h, "ink", .17, .012, Vector3())
			C(h, "crimson", .055, .003, Vector3(0, .012, 0))
			B(h, "gilt", Vector3(.04, .001, .012), Vector3(.025, .016, 0))
			W(n, "brassy", .014, [Vector3(.18, .62, -.17), Vector3(.15, .7, -.1), Vector3(.08, .66, .02), Vector3(.05, .63, .05)])
			var horn := K(Color(.62, .4, .14), .32, 1.0).duplicate() as StandardMaterial3D # seen from the inside too
			horn.cull_mode = BaseMaterial3D.CULL_DISABLED
			W(n, horn, func(t: float) -> float: return .02 + .24 * pow(t, 3.2), [Vector3(.18, .68, -.17), Vector3(.2, .9, -.25), Vector3(.05, 1.12, -.2), Vector3(-.12, 1.22, .15)], 40, 40)
			W(n, "satin", .008, [Vector3(.23, .45, 0), Vector3(.3, .45, 0), Vector3(.3, .38, 0), Vector3(.35, .38, 0)])
		"wardrobe":
			var w := wood(.12)
			B(n, w, Vector3(1.2, 2.0, .55), Vector3(0, 1.05, -.03))
			B(n, wood(.15), Vector3(1.32, .1, .66), Vector3(0, 2.1, -.02))
			B(n, wood(.15), Vector3(1.28, .12, .62), Vector3(0, .06, -.02))
			B(n, "ink", Vector3(1.1, 1.7, .02), Vector3(0, 1.1, .245))
			B(n, wood(.15), Vector3(.56, 1.75, .035), Vector3(-.29, 1.1, .265))
			B(n, wood(.15), Vector3(.56, 1.75, .035), Vector3(.33, 1.1, .33), Vector3(0, -.24, 0))
			for y in [.72, 1.5]:
				B(n, wood(.1), Vector3(.4, .65, .01), Vector3(-.29, y, .287))
				B(n, wood(.1), Vector3(.4, .65, .01), Vector3(.325, y, .352), Vector3(0, -.24, 0))
			for x in [-.06, .08]:
				C(n, "brassy", .02, .035, Vector3(x, 1.08, .285), Vector3(PI / 2, 0, 0))
			for s in [-1, 1]:
				O(n, "l_red", .011, Vector3(.03 + s * .012, 1.42, .262), Vector3.ONE, 10)
			W(n, "belly", .011, [Vector3(.05, 1.0, .25), Vector3(.05, 1.02, .3), Vector3(.05, .98, .32)])
		"vanity":
			var w := wood(.2)
			B(n, w, Vector3(.95, .04, .42), Vector3(0, .74, 0))
			for x in [-1, 1]:
				B(n, w, Vector3(.25, .3, .38), Vector3(x * .33, .57, 0))
				C(n, "brassy", .015, .03, Vector3(x * .33, .57, .19), Vector3(PI / 2, 0, 0))
				for z in [-1, 1]:
					L(n, w, .016, Vector3(x * .43, 0, z * .17), Vector3(x * .43, .45, z * .17))
			Smith.on(n, Forge.ring(.3, .03), "gilt", Vector3(0, 1.2, -.12), Vector3(), Vector3(1, 1.25, 1))
			C(n, "mirror", .3, .015, Vector3(0, 1.2, -.13), Vector3(PI / 2, 0, 0)).scale = Vector3(1, 1, 1.25)
			for i in 6:
				var a := i * 1.05 + .3
				L(n, "ink", .0025, Vector3(.08, 1.28, -.112), Vector3(.08 + cos(a) * .2, 1.28 + sin(a) * .22, -.112))
			for i in 4:
				V(n, ["ivclear", "amberlit", "crimson", "ceramic"][i], [[0, .025], [.06, .028], [.07, .01], [.1, .012], [.1, 0]], Vector3(-.3 + i * .09, .76, .05), Vector3(), 14)
			B(n, "bone", Vector3(.14, .012, .04), Vector3(.25, .77, .08), Vector3(0, .5, 0))
			T(n, "NOT YOU", .07, "medred", Vector3(-.02, 1.08, -.11), Vector3(0, 0, .1))
		"pulpit":
			B(n, "burl", Vector3(.5, .08, .45), Vector3(0, .04, 0))
			V(n, "burl", [[.08, .12], [.15, .06], [.5, .08], [.85, .05], [1.0, .12], [1.0, 0]])
			S(n, "burl", [[-.22, 0], [.22, 0], [.22, .04], [-.22, .04]], .6, Vector3(0, 1.06, 0), Vector3(-.45, PI, 0) + Vector3(.9, 0, 0), .012)
			for x in [-1, 1]:
				S(n, "tooth", [[-.16, 0], [.16, 0], [.16, .035], [-.16, .025]], .21, Vector3(x * .11, 1.1, 0), Vector3(.45, 0, x * .06), .008)
			S(n, "oxblood", [[-.18, 0], [.18, 0], [.18, .012], [-.18, .012]], .46, Vector3(0, 1.085, 0), Vector3(.45, 0, 0), .003)
			for i in 7:
				for x in [-1, 1]:
					B(n, "ink", Vector3(.15 - .03 * (i % 3), .002, .006), Vector3(x * .11, 1.185 - i * .0162, -.115 + i * .0345), Vector3(.45, 0, 0))
			W(n, "ivred", .008, [Vector3(.05, 1.12, .05), Vector3(.06, 1.07, .16), Vector3(.06, .95, .21)])
		"washer":
			B(n, "enamel", Vector3(.65, .87, .6), Vector3(0, .44, 0))
			R(n, "satin", .2, .03, Vector3(0, .43, .3))
			C(n, "ink", .19, .02, Vector3(0, .43, .29), Vector3(PI / 2, 0, 0))
			var h := hub(n, ["spinz", 4.0], Vector3(0, .43, .3))
			M(h, "medcloth", .09, Vector3(.05, -.05, 0), Vector3(1.2, .8, .3), .7)
			M(h, "ivred", .08, Vector3(-.07, .03, 0), Vector3(1.2, .9, .3), .7, 7)
			O(h, "belly", .04, Vector3(.02, .1, 0), Vector3(1, 1, .5))
			O(n, glass(Color(.7, .9, 1), .2), .18, Vector3(0, .43, .3), Vector3(1, 1, .35))
			B(n, "ink", Vector3(.2, .05, .01), Vector3(.15, .79, .302))
			B(n, "l_green", Vector3(.1, .02, .01), Vector3(.13, .79, .307))
			C(n, "satin", .035, .03, Vector3(-.2, .79, .3), Vector3(PI / 2, 0, 0))
			paint(n, 22, Vector2(0.98, 0.60), Color.WHITE, Vector3(.05, .01, .45) + Vector3(0, 0.016, 0))
		"christmas":
			C(n, "burl", .05, .35, Vector3())
			for i in 5:
				V(n, K(Color(.02, .12, .05)), [[0, .55 - i * .1], [.05, .52 - i * .1], [.4, .06], [.42, 0]], Vector3(0, .28 + i * .27, 0), Vector3(.03 * sin(i * 4), i, 0), 13)
			for i in 26:
				var a := i * 2.4
				var y := .32 + i * .05
				var r := .56 - i * .0195
				O(n, ["l_red", "l_amber", "l_blue", "l_green"][i % 4] if i % 2 else ["crimson", "gilt", "cylblue"][i % 3], .02 if i % 2 else .04, Vector3(cos(a) * r, y, sin(a) * r), Vector3.ONE, 14)
			S(n, "l_gold", [[0, .12], [.03, .04], [.11, .04], [.05, -.02], [.07, -.1], [0, -.05], [-.07, -.1], [-.05, -.02], [-.11, .04], [-.03, .04]], .02, Vector3(0, 1.83, 0), Vector3(0, PI / 2, 0), .003)
			for i in 3:
				B(n, ["crimson", "cylblue", "cylgreen"][i], Vector3(.25, .2 - i * .04, .22), Vector3(cos(i * 2.1) * .5, .1, sin(i * 2.1) * .5), Vector3(0, i, 0))
				B(n, "gilt", Vector3(.255, .205 - i * .04, .03), Vector3(cos(i * 2.1) * .5, .1, sin(i * 2.1) * .5), Vector3(0, i, 0))
			lamp(n, Color(1, .6, .3), 1.2, 3, Vector3(0, 1, 0))
			var round_ := []
			for i in 41:
				var t := i / 40.0
				var out := lerpf(.53, .13, t)
				round_.append(Vector3(cos(t * 24) * out, .42 + t * 1.2, sin(t * 24) * out))
			W(n, "gut", .015, round_, 8, 160)
			for i in 40:
				var t := (i + .5) / 40.0
				var out := lerpf(.55, .15, t)
				O(n, ["l_amber", "gilt", "l_red", "crimson"][i % 4], .017 if i % 2 == 0 else .03, Vector3(cos(t * 24 + 1.5) * out, .4 + t * 1.2, sin(t * 24 + 1.5) * out), Vector3.ONE, 10)
