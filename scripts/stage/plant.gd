extends Stage
## Machines and workshops.
static func dial(n: Node3D, p: Vector3, r := .05) -> void:
	C(n, "satin", r, .025, p, Vector3(PI / 2, 0, 0))
	C(n, "ceramic", r * .82, .006, p + Vector3(0, 0, .024), Vector3(PI / 2, 0, 0))
	B(n, "crimson", Vector3(r * .1, r * .7, .004), p + Vector3(r * .15, r * .2, .032), Vector3(0, 0, -.6))
static func bottle(n: Node3D, f: String, p: Vector3, h := 1.35, r := .13) -> void:
	V(n, f, [[0, r * .8], [.02, r], [h * .8, r], [h * .9, r * .7], [h * .93, r * .3], [h * .97, r * .3], [h * .97, 0]], p)
	V(n, "brassy", [[h * .96, .02], [h * 1.0, .03], [h * 1.04, .02], [h * 1.04, 0]], p, Vector3(), 14)
	C(n, "brassy", .045, .015, p + Vector3(0, h * 1.05, 0))
	R(n, "stencil", r * 1.0, .004, p + Vector3(0, h * .62, 0), Vector3(PI / 2, 0, 0))
static func build(n: Node3D, id: String) -> void:
	match id:
		"server":
			for x in [-1, 1]:
				B(n, "graphite", Vector3(.04, 2.05, .8), Vector3(x * .33, 1.03, 0))
			for q in [2.05, .03]:
				B(n, "graphite", Vector3(.7, .05, .82), Vector3(0, q, 0))
			B(n, "ink", Vector3(.62, 1.95, .7), Vector3(0, 1.03, -.03))
			for i in 13:
				var y := .14 + i * .145
				B(n, "park" if i % 4 else "slate", Vector3(.6, .12, .04), Vector3(0, y, .34))
				for k in 9:
					B(n, "ink", Vector3(.018, .07, .01), Vector3(-.2 + k * .035, y, .362))
				for k in 4:
					C(n, ["l_green", "l_amber", "l_cyan", "graphite"][(i * 3 + k * 5) % 4], .007, .01, Vector3(.16 + k * .03, y + .02, .36), Vector3(PI / 2, 0, 0), 10)
			for k in 3:
				var h := hub(n, ["blink", 1.3 + k * .7, k * .3])
				for i in 5:
					B(h, "l_green", Vector3(.02, .01, .01), Vector3(.17 + k * .03, .14 + ((i * 3 + k) % 13) * .145 - .025, .365))
			for i in 5:
				W(n, ["cylblue", "flare", "polymer", "cylgreen", "dozer"][i], .009, [Vector3(-.26, .4 + i * .3, .37), Vector3(-.3, .3 + i * .3, .42), Vector3(-.27 + i * .02, .1 + i * .2, .4), Vector3(-.24, .02 + i * .13, .37)])
		"console":
			S(n, "hull", [[-.4, 0], [.35, 0], [.35, .62], [.45, .72], [.42, .8], [.0, .98], [-.1, 1.5], [-.4, 1.5]], 1.7, Vector3(), Vector3(), .02)
			for x in [-.55, 0, .55]:
				screen(n, {-.55: 6, 0: 1, .55: 4}[x], Vector2(.46, .34), [Color(.3, 1, .6), Color(1, .7, .25), Color(.3, .8, 1)][int(x / .55) + 1], Vector3(x, 1.24, -.035), Vector3(-.19, 0, 0))
			var t := Vector3(-1.2, 0, 0)
			for i in 14:
				B(n, ["ceramic", "alert", "dozer", "ink"][i % 4], Vector3(.045, .045, .02), Vector3(-.7 + (i % 7) * .07, .88 - (i / 7) * .03, .17 + (i / 7) * .08), t)
			for i in 5:
				C(n, "graphite", .03, .05, Vector3(-.12 + i * .09, .87, .2), Vector3(.35, 0, 0))
			for i in 3:
				S(n, "satin", [[-.01, 0], [.01, 0], [.006, .1], [-.006, .1]], .02, Vector3(-.08 + i * .1, .83, .32), Vector3(.2 * i, 0, 0), .003)
			C(n, "hazard", .09, .03, Vector3(.58, .86, .24), Vector3(.4, 0, 0))
			C(n, "l_red", .06, .05, Vector3(.58, .885, .25), Vector3(.4, 0, 0))
			for i in 3:
				dial(n, Vector3(-.5 + i * .5, .35, .36), .07)
			lamp(n, Color(.4, 1, .7), .8, 3, Vector3(0, 1.2, .5))
		"genset":
			var h := hub(n, ["shake", 60, .006])
			S(h, "dozer", [[-.75, .3], [.75, .3], [.75, 1.0], [.6, 1.12], [-.6, 1.12], [-.75, 1.0]], .8, Vector3(), Vector3(), .03)
			for i in 9:
				B(h, "ink", Vector3(.82, .04, .035), Vector3(0, .45 + i * .06, .38))
			B(h, "ink", Vector3(.82, .5, .03), Vector3(0, .7, -.45))
			C(h, "burnt", .05, .5, Vector3(.2, 1.1, -.5))
			C(h, "burnt", .1, .5, Vector3(.2, 1.17, -.3), Vector3(PI / 2, 0, 0))
			T(h, "75 kVA", .13, "ink", Vector3(.402, .92, -.1), Vector3(0, PI / 2, 0))
			for x in [-1, 1]:
				B(n, "park", Vector3(.1, .14, 1.7), Vector3(x * .33, .2, 0))
			for z in [-.75, .75]:
				B(n, "park", Vector3(.8, .1, .1), Vector3(0, .1, z))
			B(n, "graphite", Vector3(.6, .4, .06), Vector3(0, .85, .78))
			dial(n, Vector3(-.16, .92, .81), .06)
			dial(n, Vector3(.0, .92, .81), .06)
			C(n, "l_green", .022, .02, Vector3(.16, .95, .81), Vector3(PI / 2, 0, 0))
			C(n, "l_red", .03, .03, Vector3(.16, .8, .81), Vector3(PI / 2, 0, 0))
			W(n, "polymer", .035, [Vector3(-.2, .66, .8), Vector3(-.25, .4, .95), Vector3(-.45, .05, .9), Vector3(-.7, .035, .6)])
			T(h, "DANGER", .1, "alert", Vector3(-.402, .5, 0), Vector3(0, -PI / 2, 0))
		"boiler":
			V(n, "furnace", [[.12, .4], [.2, .62], [1.5, .62], [1.75, .45], [1.85, .2], [1.85, 0]], Vector3(), Vector3(), 46)
			for y in [.3, .85, 1.42]:
				R(n, "soot", .63, .025, Vector3(0, y, 0), Vector3(PI / 2, 0, 0))
			for i in 24:
				var a := i * TAU / 24
				bolts(n, "satin", .017, [Vector3(cos(a) * .645, .3, sin(a) * .645), Vector3(cos(a) * .645, 1.42, sin(a) * .645)])
			for i in 3:
				var a := i * TAU / 3
				L(n, "soot", .05, Vector3(cos(a) * .4, 0, sin(a) * .4), Vector3(cos(a) * .4, .25, sin(a) * .4))
			C(n, "soot", .27, .1, Vector3(0, .68, .57), Vector3(PI / 2, 0, 0))
			for i in 5:
				B(n, "ember", Vector3(.035, .24 - .05 * absf(i - 2), .02), Vector3(-.12 + i * .06, .68, .675))
			B(n, "satin", Vector3(.1, .03, .05), Vector3(.2, .68, .69))
			C(n, "soot", .13, .8, Vector3(0, 1.8, -.1))
			dial(n, Vector3(0, 1.2, .62), .1)
			W(n, "coppery", .035, [Vector3(.5, 1.5, .3), Vector3(.75, 1.6, .35), Vector3(.8, 1.2, .3), Vector3(.78, .1, .3)])
			R(n, "alert", .1, .015, Vector3(.8, 1.0, .38))
			L(n, "alert", .01, Vector3(.7, 1.0, .38), Vector3(.9, 1.0, .38))
			lamp(n, Color(1, .4, .1), 2.2, 4, Vector3(0, .7, 1.0))
		"press":
			B(n, GREEN, Vector3(1.2, .5, .8), Vector3(0, .25, 0))
			B(n, "satin", Vector3(.8, .06, .6), Vector3(0, .53, 0))
			for x in [-1, 1]:
				C(n, "satin", .06, 1.5, Vector3(x * .48, .5, 0))
				C(n, GREEN, .1, .1, Vector3(x * .48, .5, 0))
			B(n, GREEN, Vector3(1.25, .4, .75), Vector3(0, 2.05, 0))
			C(n, "graphite", .16, .3, Vector3(0, 2.2, 0))
			T(n, "40 T", .18, "stencil", Vector3(0, 1.99, .38))
			var h := hub(n, ["slide", 1.1, .55], Vector3(0, .75, 0))
			B(h, "park", Vector3(1.15, .2, .66), Vector3(0, .12, 0))
			B(h, "satin", Vector3(.7, .06, .5), Vector3(0, 0, 0))
			C(h, "mirror", .08, 1.0, Vector3(0, .2, 0))
			B(h, "hazard", Vector3(1.16, .06, .67), Vector3(0, .05, 0))
			paint(n, 22, Vector2(0.90, 0.72), Color.WHITE, Vector3(0, .57, .05) + Vector3(0, 0.022, 0))
			M(n, "flesh", .13, Vector3(.1, .59, .05), Vector3(1.4, .3, 1), .9, 9)
			B(n, "ink", Vector3(.2, .3, .1), Vector3(.7, 1.1, .2))
			C(n, "l_red", .035, .03, Vector3(.7, 1.17, .25), Vector3(PI / 2, 0, 0))
			C(n, "l_green", .03, .03, Vector3(.7, 1.05, .25), Vector3(PI / 2, 0, 0))
		"conveyor":
			for x in [-1, 1]:
				S(n, "dozer", [[-1.0, .66], [1.0, .66], [1.0, .84], [-1.0, .84]], .06, Vector3(x * .4, 0, 0), Vector3(), .01)
				for z in [-.75, .75]:
					B(n, "park", Vector3(.07, .68, .07), Vector3(x * .38, .34, z))
					B(n, "park", Vector3(.14, .02, .14), Vector3(x * .38, .01, z))
			for i in 13:
				C(n, "satin", .045, .74, Vector3(-.37, .77, -.96 + i * .16), Vector3(0, 0, -PI / 2), 16)
			S(n, "polymer", [[-1.0, 0], [1.0, 0], [1.0, .02], [-1.0, .02]], .68, Vector3(0, .815, 0), Vector3(), .004)
			for i in 8:
				B(n, "grip", Vector3(.68, .012, .02), Vector3(0, .84, -.9 + i * .25))
			C(n, "slate", .12, .3, Vector3(.45, .6, .4), Vector3(0, 0, -PI / 2))
			B(n, "l_red", Vector3(.05, .05, .05), Vector3(.43, .9, .9))
			B(n, "sand", Vector3(.4, .3, .35), Vector3(.02, .99, -.35), Vector3(0, .3, 0))
			B(n, "paper", Vector3(.12, .08, .003), Vector3(.02, 1.02, -.17), Vector3(0, .3, 0))
		"robotarm":
			V(n, "graphite", [[0, .5], [.06, .5], [.1, .36], [.35, .3], [.35, 0]])
			var a := hub(n, ["sweep", .7, .9], Vector3(0, .35, 0))
			V(a, "flare", [[0, .3], [.2, .28], [.26, .2], [.26, 0]])
			for x in [-1, 1]:
				S(a, "flare", [[-.16, .15], [.16, .15], [.12, .62], [-.12, .62]], .1, Vector3(x * .16, 0, 0), Vector3(), .02)
			var b := hub(a, ["rock", 1.1, .35], Vector3(0, .5, 0))
			C(b, "graphite", .13, .44, Vector3(-.22, 0, 0), Vector3(0, 0, -PI / 2))
			S(b, "flare", [[-.12, -.05], [.12, -.05], [.08, .95], [-.08, .95]], .2, Vector3(), Vector3(.35, 0, 0), .03)
			W(b, "polymer", .03, [Vector3(.12, .0, -.1), Vector3(.17, .5, .05), Vector3(.13, .9, .28)])
			var c := hub(b, ["rock", 1.7, .5], Vector3(0, .88, .32))
			C(c, "graphite", .11, .34, Vector3(-.17, 0, 0), Vector3(0, 0, -PI / 2))
			S(c, "flare", [[-.1, -.08], [.75, -.05], [.75, .05], [-.1, .1]], .16, Vector3(), Vector3(.7, 0, 0), .02)
			var w := hub(c, ["spinz", 1.4], Vector3(0, -.5, .58), Vector3(.7, 0, 0))
			C(w, "satin", .07, .14, Vector3(0, 0, -.02), Vector3(PI / 2, 0, 0))
			for i in 3:
				var q := i * TAU / 3
				S(w, "graphite", [[0, -.015], [.2, -.015], [.26, .02], [0, .03]], .03, Vector3(cos(q) * .06, sin(q) * .06, .1), Vector3(-.3 * sin(q), .3 * cos(q), q), .004)
			T(n, "KUR 4", .1, "stencil", Vector3(0, .2, .36))
		"workbench":
			B(n, "burl", Vector3(1.7, .08, .7), Vector3(0, .9, 0))
			for x in [-1, 1]:
				for z in [-1, 1]:
					B(n, "park", Vector3(.08, .88, .08), Vector3(x * .76, .44, z * .28))
			B(n, "park", Vector3(1.6, .04, .6), Vector3(0, .25, 0))
			B(n, "slate", Vector3(1.7, .8, .03), Vector3(0, 1.35, -.33))
			for i in 7:
				var x := -.7 + i * .2
				L(n, "satin", .011, Vector3(x, 1.2, -.3), Vector3(x, 1.45 + .04 * (i % 3), -.3))
				R(n, "satin", .03, .009, Vector3(x, 1.5 + .04 * (i % 3), -.3))
				C(n, ["alert", "dozer", "cylblue"][i % 3], .018, .1, Vector3(x, 1.13, -.3)) if i % 2 else R(n, "satin", .022, .008, Vector3(x, 1.18, -.3))
			S(n, "sawsteel", [[-.05, 0], [.05, 0], [.02, .5], [-.03, .5]], .006, Vector3(.72, 1.2, -.3), Vector3(0, PI / 2, .1), .001)
			S(n, "cylblue", [[-.1, 0], [.12, 0], [.12, .06], [.05, .1], [.05, .2], [-.03, .2], [-.03, .1], [-.1, .06]], .16, Vector3(-.55, .94, .18), Vector3(0, .0, 0), .01)
			C(n, "satin", .018, .3, Vector3(-.55, 1.06, .3), Vector3(PI / 2, 0, 0))
			L(n, "satin", .009, Vector3(-.65, 1.06, .5), Vector3(-.45, 1.06, .5))
			B(n, "medred", Vector3(.42, .2, .22), Vector3(.35, 1.04, .05))
			W(n, "satin", .012, [Vector3(.22, 1.14, .05), Vector3(.24, 1.2, .05), Vector3(.46, 1.2, .05), Vector3(.48, 1.14, .05)])
			for i in 4:
				C(n, "coppery", .05, .02, Vector3(-.1 + i * .06, .95, .2 - i * .03))
			for i in 3:
				C(n, ["tin", "scrap", "tin"][i], .09, .2, Vector3(-.5 + i * .4, .27, 0))
		"lathe":
			B(n, GREEN, Vector3(.45, .7, .5), Vector3(-.65, .35, 0))
			B(n, GREEN, Vector3(.35, .7, .5), Vector3(.7, .35, 0))
			B(n, "cast", Vector3(1.8, .14, .42), Vector3(0, .77, 0))
			for z in [-.12, .12]:
				B(n, "satin", Vector3(1.15, .04, .05), Vector3(.25, .86, z))
			S(n, GREEN, [[-.25, 0], [.22, 0], [.2, .42], [-.2, .42]], .5, Vector3(-.62, .84, 0), Vector3(), .03)
			var h := hub(n, ["spinx", 9.0], Vector3(-.36, 1.08, 0))
			C(h, "satin", .15, .1, Vector3(0, 0, 0), Vector3(0, 0, -PI / 2))
			for i in 3:
				var a := i * TAU / 3
				B(h, "graphite", Vector3(.08, .08, .05), Vector3(.12, cos(a) * .08, sin(a) * .08), Vector3(a, 0, 0))
			C(h, "brassy", .04, .8, Vector3(.1, 0, 0), Vector3(0, 0, -PI / 2))
			S(n, GREEN, [[-.14, 0], [.14, 0], [.1, .3], [-.1, .3]], .24, Vector3(.72, .86, 0), Vector3(), .02)
			C(n, "satin", .03, .24, Vector3(.68, 1.08, 0), Vector3(0, 0, PI / 2))
			B(n, "cast", Vector3(.25, .08, .5), Vector3(.2, .92, .02))
			B(n, "graphite", Vector3(.09, .12, .12), Vector3(.2, 1.02, .1))
			for q in [[.2, .32], [.85, .0]]:
				R(n, "satin", .08, .01, Vector3(q[0], .95, .29))
				C(n, "ink", .012, .06, Vector3(q[0] + .08, .95, .29), Vector3(PI / 2, 0, 0))
			for i in 8:
				Smith.on(n, Forge.coil(.02, .003, .06, 3), "brassy", Vector3(-.1 + i * .09, .72, .28 + .05 * sin(i * 4)), Vector3(i, i * 2, 0))
		"bigfan":
			R(n, "dozer", .72, .06, Vector3(0, .95, 0), Vector3(), 50)
			for i in 9:
				R(n, "satin", .1 + i * .07, .004, Vector3(0, .95, .12), Vector3())
			for i in 8:
				var a := i * TAU / 8
				L(n, "satin", .007, Vector3(0, .95, .13), Vector3(cos(a) * .7, .95 + sin(a) * .7, .1))
			for x in [-1, 1]:
				S(n, "park", [[-.3, 0], [.3, 0], [.05, .8], [-.05, .8]], .06, Vector3(x * .72, .05, 0), Vector3(), .01)
			B(n, "park", Vector3(1.55, .07, .1), Vector3(0, .06, 0))
			C(n, "slate", .16, .3, Vector3(0, .95, -.35), Vector3(PI / 2, 0, 0))
			var h := hub(n, ["spinz", 7.0], Vector3(0, .95, 0))
			C(h, "graphite", .11, .12, Vector3(0, 0, -.05), Vector3(PI / 2, 0, 0))
			for i in 5:
				var a := i * TAU / 5
				S(h, "cast", [[-.09, .08], [.09, .06], [.14, .62], [-.1, .64]], .016, Vector3(), Vector3(0, PI / 2 - .5, 0) + Vector3(0, 0, 0), .004)
				h.get_child(-1).transform = Transform3D(Basis(Vector3.BACK, a) * Basis(Vector3.UP, PI / 2 - .5), Vector3())
		"transformer":
			B(n, "slate", Vector3(1.0, 1.1, .7), Vector3(0, .7, 0))
			B(n, "park", Vector3(1.2, .14, .8), Vector3(0, .07, 0))
			for x in [-1, 1]:
				for i in 8:
					B(n, "slate", Vector3(.2, .9, .025), Vector3(x * .62, .7, -.3 + i * .086))
				L(n, "slate", .035, Vector3(x * .66, 1.12, -.32), Vector3(x * .66, 1.12, .32))
			for i in 3:
				V(n, "burl", [[0, .07], [.05, .07], [.06, .04], [.1, .08], [.12, .04], [.16, .075], [.18, .035], [.22, .065], [.24, .03], [.34, .02], [.34, 0]], Vector3(-.3 + i * .3, 1.25, 0))
				W(n, "coppery", .014, [Vector3(-.3 + i * .3, 1.58, 0), Vector3(-.3 + i * .3, 1.75, -.1), Vector3(-.2 + i * .2, 1.8, -.35), Vector3(-.2 + i * .2, 1.3, -.42)])
			C(n, "slate", .13, .9, Vector3(-.45, 1.55, -.25), Vector3(0, 0, -PI / 2))
			S(n, "hazard", [[-.16, 0], [.16, 0], [0, .28]], .01, Vector3(0, .75, .36), Vector3(0, PI / 2, 0), .003)
			T(n, "10 000 V", .1, "stencil", Vector3(0, .58, .352))
			dial(n, Vector3(.3, 1.0, .35), .06)
		"bottles":
			B(n, "park", Vector3(.95, .05, .5), Vector3(0, .1, 0))
			for i in 3:
				bottle(n, ["alert", "cylgreen", "cylblue"][i], Vector3(-.3 + i * .3, .12, .02), 1.4 - .1 * (i % 2))
			for x in [-1, 1]:
				L(n, "park", .02, Vector3(x * .46, .1, -.2), Vector3(x * .46, 1.35, -.2))
			for y in [.5, 1.0]:
				L(n, "park", .016, Vector3(-.46, y, -.2), Vector3(.46, y, -.2))
				W(n, "satin", .012, [Vector3(-.46, y, -.2), Vector3(-.4, y - .03, .17), Vector3(0, y - .06, .19), Vector3(.4, y - .03, .17), Vector3(.46, y, -.2)])
		"spool":
			for z in [-.32, .32]:
				C(n, K(Color(.36, .24, .13)), .62, .06, Vector3(0, .62, z - .03), Vector3(PI / 2, 0, 0), 44)
				R(n, "park", .6, .012, Vector3(0, .62, z))
				C(n, "park", .09, .08, Vector3(0, .62, z - .04), Vector3(PI / 2, 0, 0))
				for i in 6:
					var a := i * TAU / 6
					bolts(n, "satin", .02, [Vector3(cos(a) * .32, .62 + sin(a) * .32, z + signf(z) * .03)])
			for i in 11:
				R(n, "polymer", .42 + .02 * (i % 2), .03, Vector3(0, .62, -.27 + i * .054))
			W(n, "polymer", .028, [Vector3(.42, .5, .1), Vector3(.52, .2, .15), Vector3(.75, .03, .3), Vector3(.9, .03, .0)])
		"pump":
			B(n, "park", Vector3(1.3, .1, .6), Vector3(0, .05, 0))
			C(n, "cylblue", .24, .6, Vector3(-.55, .42, 0), Vector3(0, 0, -PI / 2))
			for i in 9:
				R(n, "cylblue", .245, .012, Vector3(-.5 + i * .06, .42, 0), Vector3(0, PI / 2, 0))
			L(n, "satin", .035, Vector3(0, .42, 0), Vector3(.3, .42, 0))
			Smith.on(n, Smith.turn([[-.14, 0], [-.14, .2], [-.1, .32], [.1, .32], [.14, .2], [.14, 0]], 40, .02), "alert", Vector3(.42, .45, 0), Vector3(0, PI / 2, 0))
			C(n, "alert", .11, .45, Vector3(.42, .6, .15))
			C(n, "satin", .18, .04, Vector3(.42, 1.05, .15))
			C(n, "alert", .1, .35, Vector3(.5, .45, 0), Vector3(0, 0, -PI / 2))
			C(n, "satin", .17, .04, Vector3(.85, .45, 0), Vector3(0, 0, -PI / 2))
			var h := hub(n, ["spinx", 5.0], Vector3(.12, .42, 0))
			R(h, "cast", .22, .03, Vector3(), Vector3(0, PI / 2, 0))
			for i in 4:
				var a := i * TAU / 4
				L(h, "cast", .018, Vector3(), Vector3(0, cos(a) * .22, sin(a) * .22))
			dial(n, Vector3(.42, .85, .27), .06)
		"drillp":
			B(n, "cast", Vector3(.5, .07, .6), Vector3(0, .035, 0))
			C(n, "satin", .05, 1.7, Vector3(0, .05, -.18))
			B(n, "cast", Vector3(.4, .05, .4), Vector3(0, .85, .06))
			C(n, "cast", .08, .12, Vector3(0, .78, -.18))
			S(n, "cylgreen", [[-.35, 0], [.28, .05], [.28, .3], [-.35, .38]], .3, Vector3(0, 1.45, 0), Vector3(), .04)
			C(n, "graphite", .1, .3, Vector3(0, 1.5, -.42))
			C(n, "satin", .045, .25, Vector3(0, 1.22, .13))
			var h := hub(n, ["spin", 14.0], Vector3(0, 1.22, .13))
			V(h, "graphite", [[-.1, 0], [-.1, .02], [-.02, .045], [0, .045]])
			Smith.on(h, Forge.coil(.012, .006, .22, 5), "sawsteel", Vector3(0, -.32, 0), Vector3(-PI / 2, 0, 0))
			L(h, "sawsteel", .008, Vector3(0, -.33, 0), Vector3(0, -.1, 0))
			for i in 3:
				var a := i * TAU / 3
				L(n, "satin", .01, Vector3(.17, 1.55, .1), Vector3(.17, 1.55 + cos(a) * .2, .1 + sin(a) * .2))
				O(n, "alert", .025, Vector3(.17, 1.55 + cos(a) * .2, .1 + sin(a) * .2))
			B(n, "burl", Vector3(.3, .05, .12), Vector3(0, .9, .13))
			C(n, "l_red", .025, .02, Vector3(.1, 1.7, .28), Vector3(PI / 2, 0, 0))
		"forklift":
			S(n, "dozer", [[-.95, .25], [.5, .25], [.5, .55], [.1, .62], [-.1, .95], [-.8, 1.0], [-1.0, .7]], .95, Vector3(), Vector3(), .04)
			S(n, "polymer", [[-.35, .9], [.0, .9], [.0, 1.0], [-.28, 1.02], [-.34, 1.4], [-.44, 1.4]], .5, Vector3(), Vector3(), .03)
			for x in [-1, 1]:
				W(n, "graphite", .028, [Vector3(x * .42, .6, .42), Vector3(x * .42, 1.9, .22), Vector3(x * .42, 1.98, .1), Vector3(x * .42, 1.98, -.6), Vector3(x * .42, 1.8, -.72), Vector3(x * .42, .95, -.8)])
				for z in [.32, -.6]:
					Smith.on(n, Smith.turn([[-.1, .1], [-.1, .2], [-.07, .24], [.07, .24], [.1, .2], [.1, .1]], 30, .01), "polymer", Vector3(x * .44, .24, z), Vector3(0, PI / 2, 0))
					C(n, "satin", .1, .2, Vector3(x * .44 - .1, .24, z), Vector3(0, 0, -PI / 2))
			for i in 5:
				L(n, "graphite", .015, Vector3(-.42, 1.99, .08 - i * .16), Vector3(.42, 1.99, .08 - i * .16))
			for x in [-1, 1]:
				B(n, "park", Vector3(.09, 2.0, .1), Vector3(x * .3, 1.05, .62))
				S(n, "satin", [[0, 0], [1.05, 0], [1.05, .02], [.05, .05], [.05, .5], [0, .5]], .12, Vector3(x * .24, .08, .7), Vector3(), .006)
			B(n, "park", Vector3(.75, .07, .05), Vector3(0, .5, .69))
			B(n, "park", Vector3(.75, .07, .05), Vector3(0, .25, .69))
			C(n, "satin", .04, 1.5, Vector3(0, .3, .62))
			R(n, "ink", .13, .014, Vector3(0, 1.12, .22), Vector3(.9, 0, 0))
			L(n, "ink", .02, Vector3(0, .8, .32), Vector3(0, 1.12, .22))
			C(n, "l_amber", .05, .1, Vector3(0, 2.0, -.3))
			T(n, "2.5 t", .16, "ink", Vector3(.478, .72, -.5), Vector3(0, PI / 2, 0))
		"welder":
			B(n, "alert", Vector3(.45, .45, .6), Vector3(0, .4, 0))
			for x in [-1, 1]:
				C(n, "polymer", .13, .05, Vector3(x * .26 - .025, .13, -.2), Vector3(0, 0, -PI / 2))
			dial(n, Vector3(-.1, .5, .3), .06)
			C(n, "ink", .04, .04, Vector3(.1, .5, .3), Vector3(PI / 2, 0, 0))
			bottle(n, "cylgreen", Vector3(0, .12, -.42), 1.3, .11)
			W(n, "polymer", .016, [Vector3(.12, .3, .32), Vector3(.35, .15, .5), Vector3(.45, .3, .2), Vector3(.3, .68, .1), Vector3(.1, .68, .15)])
			S(n, "graphite", [[-.1, 0], [.12, 0], [.14, .03], [-.1, .05]], .04, Vector3(.06, .63, .15), Vector3(0, .8, 0), .006)
			S(n, "ink", [[-.02, 0], [.05, .02], [.08, .15], [.05, .3], [-.02, .32]], .26, Vector3(-.08, .63, -.02), Vector3(0, .3, 0), .02)
			B(n, "l_green", Vector3(.14, .06, .01), Vector3(-.055, .82, .075), Vector3(0, .3, 0))
			L(n, "satin", .015, Vector3(-.2, .6, -.28), Vector3(-.2, 1.0, -.35))
			L(n, "satin", .015, Vector3(.2, .6, -.28), Vector3(.2, 1.0, -.35))
			L(n, "grip", .02, Vector3(-.2, 1.0, -.35), Vector3(.2, 1.0, -.35))
		"tanker":
			V(n, "tin", [[.1, .6], [.12, .72], [1.0, .74], [1.02, .78], [1.06, .78], [1.06, .68], [.9, .66], [.9, 0]], Vector3(), Vector3(), 48)
			var q := MeshInstance3D.new()
			q.mesh = PlaneMesh.new()
			q.mesh.size = Vector2(1.34, 1.34)
			screen(n, 7, Vector2(.88, .88), Color(.55, 1, .12), Vector3(0, .93, 0), Vector3(-PI / 2, 0, 0))
			q.free()
			C(n, K(Color(.2, .5, .03), .1), .67, .02, Vector3(0, .905, 0))
			for i in 9:
				var a := i * 2.4
				var h := hub(n, ["slide", 1.5 + i * .3, .05], Vector3(cos(a) * .12 * sqrt(i) * 1.4, .92, sin(a) * .12 * sqrt(i) * 1.4))
				O(h, "l_lime", .04 + .012 * (i % 3), Vector3(), Vector3(1, .7, 1), 14)
			for i in 4:
				var a := i * TAU / 4 + .4
				B(n, "park", Vector3(.1, .2, .1), Vector3(cos(a) * .55, .1, sin(a) * .55))
			for y in [.35, .75]:
				R(n, "park", .745, .018, Vector3(0, y, 0), Vector3(PI / 2, 0, 0))
			S(n, "hazard", [[-.18, 0], [.18, 0], [0, .3]], .01, Vector3(0, .42, .75), Vector3(0, PI / 2, 0), .003)
			W(n, "park", .05, [Vector3(-.7, .3, 0), Vector3(-.95, .3, 0), Vector3(-1.0, .6, 0), Vector3(-1.0, 1.5, 0), Vector3(-.8, 1.6, 0), Vector3(-.4, 1.55, 0), Vector3(-.38, 1.3, 0)])
			lamp(n, Color(.6, 1, .15), 2, 4, Vector3(0, 1.3, 0))
		"fusebox":
			B(n, "slate", Vector3(.7, .95, .03), Vector3(0, 1.45, .015))
			for q in [[Vector3(.7, .03, .16), Vector3(0, .98, .08)], [Vector3(.7, .03, .16), Vector3(0, 1.92, .08)], [Vector3(.03, .95, .16), Vector3(-.34, 1.45, .08)], [Vector3(.03, .95, .16), Vector3(.34, 1.45, .08)]]:
				B(n, "slate", q[0], q[1])
			for y in 3:
				for x in 5:
					B(n, "ink", Vector3(.09, .18, .05), Vector3(-.24 + x * .12, 1.2 + y * .26, .06))
					if (x * 3 + y * 5) % 4 != 0:
						C(n, "ceramic", .025, .1, Vector3(-.24 + x * .12, 1.15 + y * .26, .1))
						for s in [0, .09]:
							C(n, "coppery", .028, .02, Vector3(-.24 + x * .12, 1.145 + y * .26 + s, .1))
			B(n, "slate", Vector3(.68, .93, .025), Vector3(.55, 1.45, .4), Vector3(0, -1.2, 0))
			W(n, "polymer", .012, [Vector3(-.2, 1.1, .08), Vector3(-.25, .9, .2), Vector3(-.1, .75, .16), Vector3(-.12, .6, .2)])
			W(n, "alert", .01, [Vector3(.1, 1.1, .08), Vector3(.12, .9, .14), Vector3(.2, .8, .2)])
			C(n, "park", .03, .8, Vector3(0, 1.93, .06))
			var h := hub(n, ["blink", 2.7, .1])
			O(h, "l_cyan", .02, Vector3(.2, .8, .2))
