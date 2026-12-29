extends Stage
## On the floor and on the walls.
static func bone(n: Node3D, a: Vector3, b: Vector3, r := .018) -> void:
	L(n, "tooth", r, a, b)
	O(n, "tooth", r * 1.7, a, Vector3(1.1, .9, 1), 12)
	O(n, "tooth", r * 1.7, b, Vector3(1.1, .9, 1), 12)
static func frame(n: Node3D, w: float, h: float, y: float, f: Variant, t := .06) -> void:
	B(n, "canvas", Vector3(w + t, h + t, .012), Vector3(0, y, .018)) # what holds the picture in from behind
	for x in [-1, 1]:
		B(n, "burl", Vector3(.05, h + t, .012), Vector3(x * w * .3, y, .008))
	L(n, "cord", .004, Vector3(-w * .3, y + h * .3, .002), Vector3(w * .3, y + h * .3, .002))
	for x in [-1, 1]:
		B(n, f, Vector3(t, h + t * 2, .05), Vector3(x * (w + t) / 2, y, .03))
		B(n, f, Vector3(w + t * 2, t, .05), Vector3(0, y + x * (h + t) / 2, .03))
static func build(n: Node3D, id: String) -> void:
	match id:
		"arrow":
			paint(n, 0, Vector2(1.1, 1.8), Color(.95, .75, .1))
		"hazardf":
			paint(n, 1, Vector2(1.9, .5), Color(.95, .7, .05))
		"zebra":
			paint(n, 2, Vector2(1.95, 1.95), Color(.85, .85, .8))
		"bay":
			paint(n, 3, Vector2(1.95, 1.95), Color(.95, .75, .1))
		"helipad":
			paint(n, 4, Vector2(3.8, 3.8), Color(.9, .9, .85))
			for i in 8:
				var a := i * TAU / 8
				C(n, "l_green", .05, .03, Vector3(cos(a) * 1.85, .02, sin(a) * 1.85))
		"radio":
			paint(n, 5, Vector2(1.5, 1.5), Color(.95, .75, .05))
		"biohaz":
			paint(n, 6, Vector2(1.5, 1.5), Color(.95, .35, .05))
		"chalk":
			paint(n, 7, Vector2(1.1, 1.95), Color(.9, .9, .88))
			for i in 3:
				S(n, "dozer", [[-.06, 0], [.06, 0], [.045, .16], [-.045, .16]], .09, Vector3(-.6 + i * .55, 0, -.75 + .6 * i), Vector3(0, i, 0), .008)
				T(n, str(i + 1), .1, "ink", Vector3(-.6 + i * .55, .08, -.75 + .6 * i) + Vector3(sin(i), 0, cos(i)) * .065, Vector3(0, i, 0))
		"hands":
			paint(n, 8, Vector2(1.2, 1.2), Color.WHITE)
		"drag":
			paint(n, 9, Vector2(.9, 1.98), Color.WHITE)
		"prints":
			paint(n, 10, Vector2(.7, 1.95), Color.WHITE)
		"tally":
			paint(n, 11, Vector2(1.3, .8), Color(.8, .78, .7))
		"circle":
			paint(n, 12, Vector2(2.6, 2.6), Color.WHITE, Vector3(0, .032, 0), false, .6)
			for i in 5:
				var a := i * TAU / 5 - PI / 2
				V(n, "tooth", [[0, .04], [.08, .03], [.1, .012], [.1, 0]], Vector3(cos(a) * 1.18, 0, sin(a) * 1.18), Vector3(), 14)
				var f := hub(n, ["flicker", 9 + i, i], Vector3(cos(a) * 1.18, .1, sin(a) * 1.18))
				V(f, "l_amber", [[0, 0], [.014, .011], [.06, 0]], Vector3(), Vector3(), 10)
		"spiral":
			paint(n, 13, Vector2(1.9, 1.9), Color.WHITE)
		"crack":
			paint(n, 14, Vector2(1.95, 1.95), Color(.02, .02, .02))
			for i in 7:
				M(n, stone(.25), .05 + .02 * (i % 3), Vector3(.7 * sin(i * 3.1), .02, .7 * cos(i * 2.3)), Vector3(1.3, .6, 1), .7, i, 14)
		"puddle":
			paint(n, 15, Vector2(1.8, 1.8), Color(.05, .07, .08))
		"oil":
			paint(n, 16, Vector2(1.7, 1.7), Color(.02, .02, .03))
		"rug":
			paint(n, 17, Vector2(1.9, 1.35), Color(.45, .06, .05))
			for x in [-1, 1]:
				for i in 22:
					L(n, "canvas", .005, Vector3(x * .95, .03, -.64 + i * .061), Vector3(x * 1.02, .015, -.64 + i * .061 + .01 * sin(i * 4)))
		"drainf":
			B(n, "ink", Vector3(.8, .02, .8), Vector3(0, .01, 0))
			for i in 9:
				B(n, "park", Vector3(.05, .03, .8), Vector3(-.36 + i * .09, .025, 0))
			for x in [-1, 1]:
				B(n, "park", Vector3(.06, .04, .9), Vector3(x * .43, .025, 0))
				B(n, "park", Vector3(.9, .04, .06), Vector3(0, .025, x * .43))
			paint(n, 22, Vector2(0.96, 0.60), Color.WHITE, Vector3(.1, .03, .1) + Vector3(0, 0.018, 0))
		"papers":
			for i in 13:
				B(n, "paper" if i % 4 else "sand", Vector3(.21, .003, .3), Vector3(.75 * sin(i * 2.7), .008 + i * .002, .75 * cos(i * 1.9)), Vector3(.05 * sin(i * 5), i * 1.7, .06 * cos(i * 3)))
				if i % 3 == 0:
					for k in 5:
						B(n, "ink", Vector3(.13, .001, .008), Vector3(.75 * sin(i * 2.7), .0115 + i * .002, .75 * cos(i * 1.9)) + Vector3(0, 0, -.08 + k * .035).rotated(Vector3.UP, i * 1.7), Vector3(0, i * 1.7, 0))
		"glassf":
			for i in 34:
				var s := .03 + .07 * fposmod(sin(i * 12.9) * 43.7, 1)
				S(n, glass(Color(.75, .95, .95), .42), [[-s, -s * .5], [s * .8, -s * .3], [s * .1, s]], .006, Vector3(.8 * sin(i * 2.7) * fposmod(sin(i * 12.9) * 43.7, 1), .012, .8 * cos(i * 2.7) * fposmod(sin(i * 12.9) * 43.7, 1)), Vector3(.2 * sin(i), i, PI / 2 + .25 * sin(i * 3)), .001)
		"rubble":
			for i in 15:
				var r := .7 * sqrt(fposmod(sin(i * 12.9) * 43.7, 1))
				M(n, stone(.2 + .05 * (i % 4)), .06 + .1 * fposmod(sin(i * 7) * 13, 1), Vector3(cos(i * 2.4) * r, .04, sin(i * 2.4) * r), Vector3(1.3, .8, 1), .7, i, 18)
			for i in 3:
				L(n, "scrap", .012, Vector3(-.4 + i * .3, .06, -.2 + i * .2), Vector3(-.1 + i * .3, .28, .1 + .1 * i))
			B(n, K(Color(.35, .13, .08)), Vector3(.24, .08, .12), Vector3(.35, .06, -.4), Vector3(.1, .7, .2))
		"casings":
			for i in 46:
				var r := .8 * sqrt(fposmod(sin(i * 12.9) * 43.7, 1))
				C(n, "cartridge" if i % 6 else "shellred", .0085 if i % 6 else .014, .045 if i % 6 else .065, Vector3(cos(i * 2.4) * r, .012, sin(i * 2.4) * r), Vector3(PI / 2, i * 1.7, 0), 8)
		"bones":
			for i in 9:
				var a := i * 1.9
				var c := Vector3(.5 * sin(i * 2.1), .03, .5 * cos(i * 1.7))
				bone(n, c - Vector3(cos(a), 0, sin(a)) * .15, c + Vector3(cos(a), .02, sin(a)) * .15, .016)
			O(n, "tooth", .1, Vector3(.1, .09, .05), Vector3(.8, .9, 1.05))
			for x in [-1, 1]:
				O(n, "ink", .026, Vector3(.1 + x * .036, .1, .145), Vector3(1, 1, .5), 12)
			for i in 4:
				W(n, "tooth", .009, [Vector3(-.45 + i * .07, .01, -.35), Vector3(-.4 + i * .07, .14, -.28), Vector3(-.3 + i * .07, .16, -.12), Vector3(-.28 + i * .07, .05, 0)])
		"hatchf":
			B(n, "park", Vector3(1.1, .05, 1.1), Vector3(0, .02, 0))
			B(n, "slate", Vector3(.95, .05, .95), Vector3(0, .05, 0))
			R(n, "alert", .17, .016, Vector3(0, .13, 0), Vector3(PI / 2, 0, 0))
			L(n, "alert", .012, Vector3(-.17, .13, 0), Vector3(.17, .13, 0))
			L(n, "alert", .012, Vector3(0, .13, -.17), Vector3(0, .13, .17))
			C(n, "satin", .03, .08, Vector3(0, .06, 0))
			for x in [-1, 1]:
				C(n, "satin", .03, .2, Vector3(x * .25 - .1, .07, -.5), Vector3(0, 0, -PI / 2))
			for x in [-1, 1]:
				for z in [-1, 1]:
					bolts(n, "satin", .022, [Vector3(x * .42, .08, z * .42)])
			B(n, "hazard", Vector3(.9, .006, .09), Vector3(0, .077, .38))
		"cables":
			for i in 5:
				W(n, ["ink", "polymer", "crimson", "cylblue", "ink"][i], .016 + .006 * (i % 2), [Vector3(-1.0, .02, -.4 + i * .2), Vector3(-.4, .02, .3 * sin(i * 3)), Vector3(.1, .03 + .015 * i, .35 * cos(i * 2)), Vector3(.5, .02, -.2 + .1 * i), Vector3(1.0, .02, .3 - i * .15)], 8, 44)
		"leaves":
			for i in 40:
				var r := .9 * sqrt(fposmod(sin(i * 12.9) * 43.7, 1))
				S(n, [K(Color(.3, .13, .03)), K(Color(.24, .16, .04)), K(Color(.2, .06, .03))][i % 3], [[-.045, 0], [-.01, -.028], [.05, 0], [-.01, .028]], .003, Vector3(cos(i * 2.4) * r, .012 + .01 * (i % 3), sin(i * 2.4) * r), Vector3(.2 * sin(i * 5), i * 1.3, PI / 2 + .25 * cos(i * 7)), .001)
		# ---- walls: the back is at z 0 ----
		"exitsign":
			B(n, "slate", Vector3(.62, .26, .07), Vector3(0, 2.05, .04))
			B(n, "l_green", Vector3(.56, .2, .01), Vector3(0, 2.05, .078))
			T(n, "EXIT", .15, "ink", Vector3(-.06, 2.05, .086))
			S(n, "ink", [[-.05, -.015], [.02, -.015], [.02, -.045], [.07, 0], [.02, .045], [.02, .015], [-.05, .015]], .004, Vector3(.2, 2.05, .086), Vector3(PI / 2, PI / 2, 0), .001)
			lamp(n, Color(.25, 1, .4), 1.4, 3.5, Vector3(0, 1.95, .35))
		"beacon":
			C(n, "slate", .14, .06, Vector3(0, 2.1, 0), Vector3(PI / 2, 0, 0))
			var h := hub(n, ["spinz", 5.0], Vector3(0, 2.1, .1))
			B(h, "satin", Vector3(.14, .02, .05), Vector3(0, .03, 0))
			B(h, "l_red", Vector3(.1, .05, .06), Vector3())
			O(n, glass(Color(1, .12, .05), .4), .11, Vector3(0, 2.1, .1), Vector3(1, 1, .85))
			for i in 4:
				var a := i * TAU / 4
				W(n, "satin", .006, [Vector3(cos(a) * .13, 2.1 + sin(a) * .13, .05), Vector3(cos(a) * .11, 2.1 + sin(a) * .11, .17), Vector3(0, 2.1, .21)])
			var b := hub(n, ["blink", 1.6])
			lamp(b, Color(1, .1, .04), 3.2, 5, Vector3(0, 2.1, .4))
		"cctv":
			B(n, "slate", Vector3(.12, .16, .03), Vector3(0, 2.3, .015))
			W(n, "slate", .018, [Vector3(0, 2.3, .02), Vector3(0, 2.3, .15), Vector3(0, 2.22, .2)])
			var h := hub(n, ["look", .5, 1.1], Vector3(0, 2.17, .2))
			S(h, "ceramic", [[-.12, -.05], [.16, -.05], [.16, .05], [-.12, .05]], .1, Vector3(), Vector3(), .012)
			S(h, "slate", [[-.13, 0], [.21, 0], [.21, .015], [-.13, .015]], .12, Vector3(0, .055, 0), Vector3(), .004)
			C(h, "ink", .035, .04, Vector3(0, 0, .15), Vector3(PI / 2, 0, 0))
			O(h, "l_red", .008, Vector3(.035, .035, .165), Vector3.ONE, 8)
		"wclock":
			C(n, "graphite", .23, .06, Vector3(0, 1.95, 0), Vector3(PI / 2, 0, 0), 44)
			C(n, "enamel", .205, .006, Vector3(0, 1.95, .058), Vector3(PI / 2, 0, 0), 44)
			for i in 12:
				var a := i * TAU / 12
				B(n, "ink", Vector3(.012 if i % 3 else .02, .035, .003), Vector3(sin(a) * .175, 1.95 + cos(a) * .175, .066), Vector3(0, 0, -a))
			for q in [[-.01, .1, .016, "ink"], [-.12, .15, .01, "ink"], [-1.05, .17, .004, "crimson"]]:
				var h := hub(n, ["spinz", q[0]], Vector3(0, 1.95, .07))
				B(h, q[3], Vector3(q[2], q[1], .003), Vector3(0, q[1] / 2 - .015, 0))
		"painting":
			paint(n, 18, Vector2(.95, .65), Color.WHITE, Vector3(0, 1.65, .035), true)
			frame(n, .95, .65, 1.65, "gilt", .07)
			for x in [-1, 1]:
				for y in [-1, 1]:
					O(n, "gilt", .05, Vector3(x * .51, 1.65 + y * .36, .05), Vector3(1, 1, .5), 14)
		"portrait":
			paint(n, 19, Vector2(.6, .8), Color.WHITE, Vector3(0, 1.65, .035), true)
			frame(n, .6, .8, 1.65, "burl", .08)
			B(n, "brassy", Vector3(.2, .05, .01), Vector3(0, 1.205, .058))
		"sconce":
			S(n, "brassy", [[-.06, 1.6], [.06, 1.6], [.09, 1.75], [0, 1.95], [-.09, 1.75]], .02, Vector3(0, 0, .012), Vector3(0, PI / 2, 0), .005)
			W(n, "brassy", .012, [Vector3(0, 1.7, .02), Vector3(0, 1.64, .12), Vector3(0, 1.72, .17)])
			C(n, "brassy", .04, .015, Vector3(0, 1.72, .17))
			V(n, "l_amber", [[0, .035], [.03, .055], [.1, .05], [.16, .025], [.17, 0]], Vector3(0, 1.74, .17))
			lamp(n, Color(1, .7, .35), 1.9, 4.5, Vector3(0, 1.9, .4))
		"torchw":
			R(n, "scrap", .055, .01, Vector3(0, 1.6, .16), Vector3(PI / 2, 0, 0))
			L(n, "scrap", .014, Vector3(0, 1.6, 0), Vector3(0, 1.6, .11))
			B(n, "scrap", Vector3(.09, .2, .02), Vector3(0, 1.6, .01))
			V(n, "burl", [[0, .02], [.4, .04], [.4, 0]], Vector3(0, 1.38, .12), Vector3(.2, 0, 0))
			M(n, "soot", .065, Vector3(0, 1.8, .2), Vector3(1, 1.2, 1), .5)
			fire(n, Vector3(0, 1.83, .2), 1.0)
		"speaker":
			V(n, "slate", [[0, .05], [.08, .06], [.1, .04], [.18, .08], [.26, .17], [.27, .17], [.27, .15], [.12, 0]], Vector3(0, 2.2, .02), Vector3(PI / 2 + .25, 0, 0))
			C(n, "ink", .05, .1, Vector3(0, 2.18, .12), Vector3(PI / 2 + .25, 0, 0))
			B(n, "slate", Vector3(.1, .14, .03), Vector3(0, 2.2, .015))
			W(n, "ink", .007, [Vector3(.03, 2.2, .04), Vector3(.12, 2.35, .03), Vector3(.1, 2.6, .01)])
		"ventw":
			B(n, "ink", Vector3(.8, .5, .02), Vector3(0, .5, .01))
			frame(n, .74, .44, .5, "slate", .05)
			for i in 8:
				B(n, "slate", Vector3(.74, .035, .02), Vector3(0, .31 + i * .054, .035), Vector3(.6, 0, 0))
			for s in [-1, 1]:
				O(n, "l_red", .012, Vector3(.12 + s * .035, .535, .02), Vector3(1.4, .8, 1), 10)
			W(n, "ivred", .013, [Vector3(-.2, .3, .05), Vector3(-.2, .2, .03), Vector3(-.19, .02, .03)])
		"extinguisher":
			V(n, "alert", [[0, .06], [.02, .075], [.4, .075], [.46, .05], [.48, .025], [.5, 0]], Vector3(0, .85, .1))
			C(n, "satin", .025, .06, Vector3(0, 1.33, .1))
			S(n, "satin", [[-.02, 0], [.12, .02], [.12, .035], [-.02, .02]], .03, Vector3(0, 1.38, .08), Vector3(), .004)
			W(n, "ink", .014, [Vector3(.02, 1.36, .1), Vector3(.13, 1.34, .1), Vector3(.13, 1.05, .11), Vector3(.1, .95, .12)])
			B(n, "slate", Vector3(.05, .3, .03), Vector3(0, 1.1, .015))
			R(n, "satin", .078, .006, Vector3(0, 1.1, .1), Vector3(PI / 2, 0, 0))
			B(n, "paper", Vector3(.09, .12, .003), Vector3(0, 1.1, .177))
			B(n, "alert", Vector3(.2, .2, .01), Vector3(0, 1.62, .006))
			T(n, "FIRE", .06, "stencil", Vector3(0, 1.62, .013))
		"notices":
			B(n, K(Color(.35, .21, .1), 1), Vector3(1.2, .8, .02), Vector3(0, 1.55, .015))
			frame(n, 1.2, .8, 1.55, "burl", .04)
			for i in 11:
				var p := Vector3(-.46 + (i % 4) * .29 + .03 * sin(i * 5), 1.79 - (i / 4) * .24 + .02 * cos(i * 3), .03)
				B(n, ["paper", "sand", "enamel"][i % 3], Vector3(.18, .2 - .05 * (i % 2), .003), p, Vector3(0, 0, .12 * sin(i * 4)))
				C(n, ["crimson", "cylblue", "dozer"][i % 3], .011, .012, p + Vector3(0, .07, .002), Vector3(PI / 2, 0, 0), 10)
				for k in 3:
					B(n, "ink", Vector3(.12, .008, .001), p + Vector3(0, .03 - k * .03, .003), Vector3(0, 0, .12 * sin(i * 4)))
			W(n, "scarfred", .003, [Vector3(-.46, 1.86, .05), Vector3(-.15, 1.62, .045), Vector3(.13, 1.86, .05), Vector3(.4, 1.38, .045)], 6, 20)
		"windowb":
			B(n, K(Color(.01, .015, .03), .1), Vector3(1.1, 1.1, .02), Vector3(0, 1.55, .01))
			frame(n, 1.1, 1.1, 1.55, "burl", .08)
			B(n, "burl", Vector3(.04, 1.1, .03), Vector3(0, 1.55, .03))
			B(n, "burl", Vector3(1.1, .04, .03), Vector3(0, 1.55, .03))
			for i in 4:
				B(n, K(Color(.26, .16, .09)), Vector3(1.45, .15, .03), Vector3(.03 * sin(i * 5), 1.16 + i * .26, .085), Vector3(0, 0, .16 * sin(i * 2.6)))
				for x in [-1, 1]:
					bolts(n, "satin", .012, [Vector3(x * .6, 1.16 + i * .26 + x * .1 * sin(i * 2.6), .102)])
			for s in [-1, 1]:
				O(n, "l_red", .014, Vector3(.2 + s * .04, 1.69, .03), Vector3(1.3, .8, .5), 10)
		"trophy":
			S(n, "burl", [[-.22, 1.35], [.22, 1.35], [.28, 1.7], [0, 2.0], [-.28, 1.7]], .04, Vector3(0, 0, .02), Vector3(0, PI / 2, 0), .01)
			M(n, "hide", .17, Vector3(0, 1.62, .19), Vector3(.9, 1.2, 1), .15)
			O(n, "hide", .11, Vector3(0, 1.72, .29), Vector3(.9, .95, 1.3))
			O(n, "ink", .035, Vector3(0, 1.7, .43), Vector3(1.2, .8, .7))
			for x in [-1, 1]:
				O(n, "l_amber", .017, Vector3(x * .075, 1.77, .35), Vector3.ONE, 10)
				W(n, "hide", .025, [Vector3(x * .08, 1.8, .22), Vector3(x * .2, 1.85, .2)])
				Smith.on(n, Forge.horn(Vector3(x * .05, 1.82, .22), Vector3(x * .3, 2.0, .15), Vector3(x * .34, 2.35, .25), .025), "tooth")
				Smith.on(n, Forge.horn(Vector3(x * .22, 1.98, .19), Vector3(x * .25, 2.1, .3), Vector3(x * .2, 2.22, .34), .016), "tooth")
				Smith.on(n, Forge.horn(Vector3(x * .31, 2.1, .18), Vector3(x * .42, 2.18, .25), Vector3(x * .44, 2.32, .28), .014), "tooth")
		"wmirror":
			Smith.on(n, Forge.ring(.4, .035), "gilt", Vector3(0, 1.6, .035), Vector3(), Vector3(1, 1.3, 1))
			C(n, "mirror", .4, .012, Vector3(0, 1.6, .015), Vector3(PI / 2, 0, 0)).scale = Vector3(1, 1.3, 1)
			for i in 9:
				var a := i * TAU / 9
				L(n, "ink", .003, Vector3(.1, 1.7, .03), Vector3(.1 + cos(a) * .25, 1.7 + sin(a) * .28, .03))
		"pipesw":
			for i in 3:
				L(n, ["alert", "coppery", "cylblue"][i], .05 - .01 * i, Vector3(-1.0, 1.9 + i * .16, .08), Vector3(1.0, 1.9 + i * .16, .08))
				for x in [-.7, .7]:
					B(n, "park", Vector3(.05, .55, .03), Vector3(x, 2.05, .02))
					R(n, "park", .055 - .01 * i, .009, Vector3(x, 1.9 + i * .16, .08), Vector3(0, PI / 2, 0))
			W(n, "alert", .05, [Vector3(.2, 1.9, .08), Vector3(.2, 1.6, .08), Vector3(.2, .05, .08)])
			R(n, "graphite", .1, .014, Vector3(.2, 1.2, .2))
			L(n, "graphite", .012, Vector3(.1, 1.2, .2), Vector3(.3, 1.2, .2))
			L(n, "satin", .014, Vector3(.2, 1.2, .08), Vector3(.2, 1.2, .2))
		"wmap":
			paint(n, 21, Vector2(1.3, .85), Color.WHITE, Vector3(0, 1.6, .03), true)
			frame(n, 1.3, .85, 1.6, "graphite", .035)
		"wtelly":
			S(n, "graphite", [[.05, 1.75], [.45, 1.8], [.5, 1.85], [.5, 2.3], [.45, 2.35], [.05, 2.3]], .62, Vector3(), Vector3(), .02)
			screen(n, 2, Vector2(.5, .4), Color(.7, .8, .9), Vector3(0, 2.08, .507))
			B(n, "slate", Vector3(.5, .03, .4), Vector3(0, 1.72, .22))
			for x in [-1, 1]:
				L(n, "slate", .012, Vector3(x * .2, 1.4, .01), Vector3(x * .2, 1.71, .35))
				L(n, "satin", .005, Vector3(0, 2.36, .25), Vector3(x * .22, 2.65, .2))
			lamp(n, Color(.6, .75, 1), 1.0, 3, Vector3(0, 2.05, .9))
		"growth":
			M(n, "sinew", .5, Vector3(0, 1.4, 0), Vector3(1.2, 1.5, .2), .7, 6, 56)
			for i in 8:
				var a := i * TAU / 8
				W(n, "gut" if i % 2 else "sinew", func(t: float) -> float: return .06 * (1 - t) + .008, [Vector3(cos(a) * .3, 1.4 + sin(a) * .4, .05), Vector3(cos(a + .2) * .6, 1.4 + sin(a + .2) * .7, .06), Vector3(cos(a - .1) * .95, 1.4 + sin(a - .1) * 1.0, .01)])
			for i in 4:
				var h := hub(n, ["beat", 1.2 + i * .2, .1], Vector3(.25 * sin(i * 2), 1.4 + .3 * cos(i * 2.4), .1))
				O(h, "belly", .08 + .02 * (i % 2), Vector3(), Vector3(1, 1, .7))
				O(h, "l_red", .025, Vector3(0, 0, .06), Vector3(1, 1, .5), 12)
		"bloodw":
			paint(n, 20, Vector2(1.7, 1.5), Color.WHITE, Vector3(0, 1.2, .015), true)
		"shelfw":
			for y in [1.2, 1.75]:
				B(n, "burl", Vector3(1.2, .035, .26), Vector3(0, y, .13))
				for x in [-1, 1]:
					S(n, "scrap", [[0, 0], [.2, 0], [0, -.16]], .015, Vector3(x * .45, y - .02, .01), Vector3(), .003)
			for i in 7:
				V(n, glass([Color(.5, 1, .4), Color(1, .8, .3), Color(1, .3, .2)][i % 3], .35), [[0, .055], [.14, .055], [.16, .035], [.18, .035], [.18, 0]], Vector3(-.48 + i * .16, 1.22, .13), Vector3(), 18)
				C(n, "tin", .042, .02, Vector3(-.48 + i * .16, 1.4, .13))
				M(n, ["gut", "eyewhite", "flesh"][i % 3], .035, Vector3(-.48 + i * .16, 1.29, .13), Vector3.ONE, .5, i, 16)
			for i in 5:
				B(n, ["oxblood", "storm", "burl", "ink", "canvas"][i], Vector3(.045, .24, .18), Vector3(-.4 + i * .05, 1.89, .13))
			O(n, "tooth", .085, Vector3(.2, 1.84, .13), Vector3(.82, .9, 1.05))
			for x in [-1, 1]:
				O(n, "ink", .022, Vector3(.2 + x * .032, 1.85, .21), Vector3(1, 1, .5), 12)
		"cross":
			var h := hub(n, ["swing", .35, .05], Vector3(0, 1.2, .03), Vector3(0, 0, PI))
			B(h, "burl", Vector3(.09, 1.0, .05), Vector3(0, -.45, 0))
			B(h, "burl", Vector3(.55, .09, .05), Vector3(0, -.62, 0))
			for q in [[0, .03], [0, -.94], [.26, -.62], [-.26, -.62]]:
				B(h, "gilt", Vector3(.11, .06, .06) if q[0] == 0 else Vector3(.06, .11, .06), Vector3(q[0], q[1], 0))
			W(n, "ivred", .009, [Vector3(.02, 1.15, .06), Vector3(.02, .8, .02), Vector3(.03, .4, .015)])
		"neon":
			B(n, "graphite", Vector3(2.0, .06, .04), Vector3(0, 2.02, .03))
			B(n, "graphite", Vector3(2.0, .06, .04), Vector3(0, 1.48, .03))
			W(n, "l_cyan", .014, [Vector3(-.95, 1.5, .075), Vector3(-1.02, 1.75, .075), Vector3(-.95, 2.0, .075), Vector3(0, 2.03, .075), Vector3(.95, 2.0, .075), Vector3(1.02, 1.75, .075), Vector3(.95, 1.5, .075), Vector3(0, 1.47, .075), Vector3(-.95, 1.5, .075)], 8, 60)
			lamp(n, Color(1, .3, .7), 2.0, 4.5, Vector3(0, 1.75, .6))
		"plaque":
			B(n, "burl", Vector3(1.3, .55, .025), Vector3(0, 1.5, .013))
			B(n, "blackmarble", Vector3(1.2, .45, .02), Vector3(0, 1.5, .028))
			for x in [-1, 1]:
				for y in [-1, 1]:
					C(n, "gilt", .02, .015, Vector3(x * .55, 1.5 + y * .18, .035), Vector3(PI / 2, 0, 0))
		"poster":
			B(n, "paper", Vector3(.85, 1.2, .006), Vector3(0, 1.5, .006))
			S(n, "crimson", [[-.2, 1.55], [0, 1.45], [.2, 1.55], [.14, 1.95], [-.14, 1.95]], .004, Vector3(0, 0, .01), Vector3(0, PI / 2, 0), .001)
			for x in [-1, 1]:
				C(n, "paper", .045, .004, Vector3(x * .07, 1.75, .011), Vector3(PI / 2, 0, 0))
			S(n, "paper", [[-.13, 0], [.02, .03], [.0, .1]], .008, Vector3(.42, .9, .012), Vector3(0, PI / 2, 0), .001)
			for x in [-1, 1]:
				B(n, "canvas", Vector3(.12, .05, .002), Vector3(x * .38, 2.08, .011), Vector3(0, 0, x * .7))
