extends Kit
## A hospital, from the ward to the basement.
static func bed(n: Node3D, back := .5) -> void:
	wheels(n, .4, .85, .07)
	for x: int in [-1, 1]:
		B(n, "satin", Vector3(.05, .06, 1.95), Vector3(x * .4, .42, 0))
		L(n, "satin", .02, Vector3(x * .36, .16, -.7), Vector3(x * .36, .42, .1))
		L(n, "satin", .02, Vector3(x * .36, .16, .7), Vector3(x * .36, .42, -.1))
	for z: int in [-1, 1]:
		B(n, "satin", Vector3(.8, .05, .05), Vector3(0, .42, z * .95))
		B(n, "graphite", Vector3(.76, .06, .08), Vector3(0, .16, z * .72))
	S(n, "park", [[-.12, 0], [.95, 0], [.95, .03], [-.12, .03]], .8, Vector3(0, .46, 0))
	S(n, "scrub", [[-.1, 0], [.95, 0], [.95, .13], [-.1, .13]], .84, Vector3(0, .49, 0), Vector3(), .035)
	var h := Node3D.new()
	h.position = Vector3(0, .5, -.12)
	h.rotation.x = back
	n.add_child(h)
	S(h, "park", [[-.85, -.03], [0, -.03], [0, 0], [-.85, 0]], .8)
	S(h, "scrub", [[-.85, 0], [.02, 0], [.02, .13], [-.85, .13]], .84, Vector3(), Vector3(), .035)
	M(h, "paper", .3, Vector3(0, .2, -.62), Vector3(1.05, .28, .62), .12, 4, 40)
	for z: float in [-1.02, 1.02]:
		S(n, "ceramic", [[0, 0], [.035, 0], [.035, .5], [0, .5]], .86, Vector3(0, .38, z - .0175), Vector3(), .015)
		B(n, "teal", Vector3(.7, .2, .012), Vector3(0, .68, z + signf(z) * .024))
		B(n, "teal", Vector3(.7, .2, .012), Vector3(0, .68, z - signf(z) * .024))
static func rails(n: Node3D, x: float, z: float, l: float) -> void:
	for y: float in [.72, .84, .95]:
		L(n, "satin", .012, Vector3(x, y, z - l / 2), Vector3(x, y, z + l / 2))
	for i in 5:
		L(n, "satin", .009, Vector3(x, .5, z - l / 2 + .03 + i * (l - .06) / 4), Vector3(x, .95, z - l / 2 + .03 + i * (l - .06) / 4))
static func monitor(n: Node3D, what: int, w: float, h: float, c: Color, p: Vector3, r := Vector3()) -> void:
	var k := Node3D.new()
	k.position = p
	k.rotation = r
	n.add_child(k)
	S(k, "ceramic", [[-.05, -h * .4], [.02, -h / 2 - .03], [.03, -h / 2 - .03], [.03, h / 2 + .03], [.02, h / 2 + .03], [-.05, h * .4]], w + .06, Vector3(), Vector3(), .01)
	screen(k, what, Vector2(w, h), c, Vector3(0, 0, .033))
	for i in 5:
		B(k, "ink", Vector3(w * .5, .006, .006), Vector3(0, -h * .2 + i * h * .09, -.052))
static func build(n: Node3D, id: String) -> void:
	match id:
		"hbed":
			bed(n)
			sheet_(n, "teal", 1.16, 1.2, func(x: float, z: float) -> float: return .645 - maxf(0, absf(x) - .43) * 2.2 + .02 * sin(x * 17 + z * 6) * sin(z * 11) + .05 * exp(-pow((z + .52) / .07, 2)), Vector3(0, 0, .38))
			rails(n, .45, -.45, .8)
			rails(n, -.45, -.45, .8)
			L(n, "satin", .014, Vector3(.36, .7, -1.02), Vector3(.36, 1.75, -1.02))
			W(n, "satin", .008, [Vector3(.36, 1.74, -1.02), Vector3(.28, 1.8, -1.0), Vector3(.24, 1.74, -1.0)])
			S(n, "ivclear", [[-.05, 0], [.05, 0], [.055, .2], [-.055, .2]], .03, Vector3(.24, 1.5, -1.0), Vector3(0, PI / 2, 0))
			W(n, "ivclear", .005, [Vector3(.24, 1.5, -1.0), Vector3(.28, 1.1, -.8), Vector3(.2, .78, -.4), Vector3(.12, .68, -.05)])
			B(n, "scrub", Vector3(.3, .22, .02), Vector3(0, .62, 1.06), Vector3(-.12, 0, 0))
			B(n, "paper", Vector3(.24, .17, .004), Vector3(0, .62, 1.073), Vector3(-.12, 0, 0))
		"hbedx":
			bed(n, .22)
			paint(n, 22, Vector2(.8, 1.0), Color.WHITE, Vector3(.02, .64, .3))
			for z: float in [.0, .72]:
				W(n, "strapping", .024, [Vector3(-.46, .45, z), Vector3(-.44, .66, z), Vector3(-.12, .71, z + .06), Vector3(.05, .66, z + .12)])
				W(n, "strapping", .024, [Vector3(.46, .45, z), Vector3(.45, .64, z), Vector3(.5, .3, z + .1), Vector3(.52, .1, z + .16)])
				B(n, "satin", Vector3(.07, .02, .06), Vector3(.05, .67, z + .12))
			for x: int in [-1, 1]:
				R(n, "hide", .055, .02, Vector3(x * .36, .68, -.18), Vector3(.3, 0, 0))
				W(n, "strapping", .014, [Vector3(x * .36, .66, -.18), Vector3(x * .44, .62, -.18), Vector3(x * .45, .45, -.18)])
			for i in 5: # torn mattress
				M(n, "paper", .05, Vector3(-.25 + i * .06, .63, .52 + .05 * sin(i * 2.0)), Vector3(1, .6, 1.2), .6, i, 16)
			for i in 4:
				L(n, "chrome", .004, Vector3(-.3 + i * .04, .9, 1.045), Vector3(-.22 + i * .04, .66, 1.045))
			rails(n, .45, -.45, .8)
			var h := Node3D.new()
			h.position = Vector3(-.5, .46, .45)
			h.rotation = Vector3(0, .1, 1.9)
			n.add_child(h)
			rails(h, 0, 0, .8)
		"bedhead":
			S(n, "ceramic", [[0, -.13], [.09, -.1], [.1, .1], [0, .13]], 1.7, Vector3(0, 1.35, 0))
			B(n, "teal", Vector3(1.66, .03, .012), Vector3(0, 1.35, .098))
			B(n, "l_white", Vector3(1.5, .02, .05), Vector3(0, 1.485, .045))
			lamp(n, Color(1, .95, .85), 1.0, 4, Vector3(0, 1.65, .25))
			for i in 4: # gas outlets
				var x := -.72 + i * .16
				C(n, ["cylgreen", "paper", "medred", "cylblue"][i], .045, .03, Vector3(x, 1.41, .085), Vector3(PI / 2, 0, 0))
				C(n, "ink", .018, .035, Vector3(x, 1.41, .087), Vector3(PI / 2, 0, 0))
			for i in 4:
				B(n, "paper", Vector3(.1, .1, .02), Vector3(.05 + i * .14, 1.41, .097))
				for q: Array in [[-.02, .015], [.02, .015], [0, -.02]]:
					B(n, "ink", Vector3(.008, .02, .006), Vector3(.05 + i * .14 + q[0], 1.41 + q[1], .108))
			V(n, "ivclear", [[0, .035], [.12, .05], [.13, 0]], Vector3(-.72, 1.2, .12)) # flow meter
			C(n, "l_green", .012, .05, Vector3(-.56, 1.22, .1))
			W(n, "ivclear", .007, [Vector3(-.72, 1.2, .12), Vector3(-.7, .95, .16), Vector3(-.5, .85, .12), Vector3(-.42, 1.02, .1)])
			W(n, "polymer", .008, [Vector3(.72, 1.38, .1), Vector3(.76, 1.0, .14), Vector3(.7, .82, .1)])
			S(n, "medred", [[-.015, 0], [.015, 0], [.012, .12], [-.012, .12]], .04, Vector3(.7, .72, .1), Vector3(), .006)
			O(n, "l_red", .012, Vector3(.7, .82, .115))
		"overbed":
			B(n, "scrub", Vector3(.62, .05, .06), Vector3(0, .11, -.18))
			for x: int in [-1, 1]:
				B(n, "scrub", Vector3(.05, .04, .5), Vector3(x * .3, .1, .02))
			wheels(n, .3, .22, .04)
			B(n, "satin", Vector3(.06, .75, .05), Vector3(-.28, .48, -.18))
			S(n, Kit.wood(.3), [[-.22, 0], [.22, 0], [.22, .03], [-.22, .03]], .85, Vector3(.02, .86, 0), Vector3(), .012)
			S(n, "scrub", [[-.15, 0], [.15, 0], [.17, .025], [-.17, .025]], .46, Vector3(.08, .892, 0), Vector3(), .008)
			V(n, "ceramic", [[0, .06], [.01, .1], [.022, .125], [.024, .11], [.014, 0]], Vector3(.02, .915, .01))
			M(n, "gut", .05, Vector3(.0, .945, .01), Vector3(1.2, .5, .9), .5, 2, 20)
			M(n, "belly", .04, Vector3(.07, .945, -.02), Vector3(1, .6, 1), .6, 5, 18)
			V(n, "ivclear", [[0, .028], [.09, .035], [.092, .03], [.01, .024]], Vector3(.23, .915, -.08))
			B(n, "satin", Vector3(.014, .004, .17), Vector3(.18, .92, .03))
			V(n, "ceramic", [[0, .035], [.07, .04], [.072, .034], [.01, 0]], Vector3(-.26, .89, .06))
			R(n, "ceramic", .025, .006, Vector3(-.305, .925, .06))
			B(n, "paper", Vector3(.12, .003, .17), Vector3(-.24, .893, -.1), Vector3(0, .3, 0))
		"nightst":
			B(n, Kit.wood(.27), Vector3(.48, .72, .42), Vector3(0, .45, 0))
			wheels(n, .19, .16, .035)
			B(n, "ceramic", Vector3(.52, .03, .46), Vector3(0, .82, 0))
			for q: Array in [[.68, .2], [.3, .46]]:
				B(n, Kit.wood(.32), Vector3(.43, q[1], .02), Vector3(0, q[0], .213))
				B(n, "satin", Vector3(.13, .015, .02), Vector3(0, q[0] + q[1] * .3, .235))
			rear(n, -.21, .45, .46, .68, Kit.wood(.22), 0)
			V(n, glass(Color(.6, .8, .9), .3), [[0, .045], [.02, .055], [.11, .035], [.17, .05]], Vector3(-.13, .835, -.06))
			for i in 7:
				var a := i * 2.4
				var e := Vector3(-.13 + cos(a) * .1, 1.14 + .05 * (i % 3), -.06 + sin(a) * .1)
				W(n, "olive", .004, [Vector3(-.13, .85, -.06), Vector3(-.13 + cos(a) * .02, 1.0, -.06 + sin(a) * .02), e], 6, 10)
				M(n, K(Color(.22, .1, .05)), .028, e, Vector3(1, .7, 1), .9, i, 14) # dead a while
			for i in 5:
				S(n, K(Color(.25, .13, .06)), [[0, 0], [.012, .015], [.03, 0], [.012, -.01]], .002, Vector3(-.05 + i * .05, .84, .05 + .06 * sin(i * 3.0)), Vector3(PI / 2, i, 0), .0005)
			V(n, "ivclear", [[0, .03], [.1, .036], [.102, .031], [.01, .026]], Vector3(.14, .835, -.08))
			B(n, "brassy", Vector3(.15, .2, .012), Vector3(.12, .94, -.15), Vector3(-.2, -.2, 0))
			B(n, "paper", Vector3(.12, .165, .004), Vector3(.12, .943, -.142), Vector3(-.2, -.2, 0))
		"cot":
			for s: int in [-1, 1]: # folding legs of an ambulance stretcher
				for z: int in [-1, 1]:
					L(n, "satin", .018, Vector3(s * .24, .14, z * .8), Vector3(s * .24, .78, -z * .25))
				L(n, "satin", .02, Vector3(s * .28, .8, -.95), Vector3(s * .28, .8, .95))
				for i in 3:
					L(n, "satin", .01, Vector3(s * .3, .82, -.2 + i * .2), Vector3(s * .33, 1.0, -.2 + i * .2))
				L(n, "satin", .014, Vector3(s * .33, 1.0, -.25), Vector3(s * .33, 1.0, .25))
			wheels(n, .24, .8, .075)
			for z: float in [-.95, .95]:
				L(n, "alert", .018, Vector3(-.28, .8, z), Vector3(.28, .8, z))
			S(n, "hazard", [[-.4, 0], [.9, 0], [.9, .09], [-.4, .09]], .5, Vector3(0, .82, 0), Vector3(), .03)
			S(n, "hazard", [[-.52, 0], [0, 0], [0, .09], [-.52, .09]], .5, Vector3(0, .82, -.4), Vector3(.55, 0, 0), .03)
			for z: float in [-.1, .35, .72]:
				W(n, "ink", .02, [Vector3(-.29, .82, z), Vector3(-.24, .93, z), Vector3(.24, .93, z), Vector3(.29, .82, z)])
				B(n, "satin", Vector3(.06, .02, .05), Vector3(.04, .95, z))
			C(n, "cylgreen", .06, .42, Vector3(.0, .62, .3), Vector3(PI / 2, 0, 0))
			M(n, "reflect", .2, Vector3(.02, .95, .55), Vector3(1.0, .28, 1.3), .7, 6, 34)
		"crashcart":
			B(n, "medred", Vector3(.62, .8, .46), Vector3(0, .55, 0))
			wheels(n, .26, .18, .06)
			for i in 5:
				B(n, "crimson", Vector3(.57, .125, .02), Vector3(0, .24 + i * .145, .236))
				B(n, "satin", Vector3(.3, .016, .024), Vector3(0, .275 + i * .145, .255))
				B(n, "paper", Vector3(.1, .035, .004), Vector3(-.2, .215 + i * .145, .247))
			rear(n, -.23, .55, .6, .76, "medred")
			S(n, "ceramic", [[-.22, 0], [.22, 0], [.24, .05], [-.24, .05]], .68, Vector3(0, .95, 0), Vector3(), .01)
			S(n, "ceramic", [[-.12, 0], [.13, 0], [.09, .24], [-.12, .24]], .4, Vector3(-.08, 1.0, -.03), Vector3(), .015) # the defibrillator
			screen(n, 0, Vector2(.17, .11), Color(.3, 1, .45), Vector3(-.15, 1.13, .088), Vector3(-.16, 0, 0))
			for i in 3:
				C(n, ["l_green", "l_amber", "l_red"][i], .017, .02, Vector3(.0 + i * .045, 1.15, .078), Vector3(PI / 2 - .16, 0, 0))
			for x: int in [0, 1]:
				var h := Node3D.new()
				h.position = Vector3(.18, 1.02 + x * .1, .02)
				h.rotation.y = .3 * x
				n.add_child(h)
				S(h, "medred", [[-.06, 0], [.06, 0], [.05, .02], [-.05, .02]], .1, Vector3(), Vector3(), .006)
				B(h, "ink", Vector3(.03, .04, .11), Vector3(0, .05, 0))
				W(h, "polymer", .008, [Vector3(0, .05, -.06), Vector3(-.03, .1, -.12), Vector3(-.12, .06, -.1), Vector3(-.16, .02, -.04)])
			post(n, "satin", Vector3(.3, .95, -.2), .8, .012)
			W(n, "satin", .007, [Vector3(.3, 1.74, -.2), Vector3(.22, 1.79, -.2), Vector3(.19, 1.74, -.2)])
			C(n, "cylgreen", .055, .5, Vector3(-.36, .3, 0))
			V(n, "brassy", [[0, .02], [.05, .025], [.06, 0]], Vector3(-.36, .8, 0))
			B(n, "ivclear", Vector3(.5, .7, .012), Vector3(0, .5, -.26)) # the board for under his back
		"vent_":
			B(n, "scrub", Vector3(.46, .05, .46), Vector3(0, .13, 0))
			wheels(n, .2, .2, .055)
			B(n, "scrub", Vector3(.12, .6, .1), Vector3(0, .45, -.06))
			S(n, "ceramic", [[-.17, 0], [.17, 0], [.19, .06], [.17, .34], [-.17, .34]], .44, Vector3(0, .74, 0), Vector3(), .025)
			for i in 2:
				C(n, "satin", .035, .05, Vector3(-.1 + i * .2, .83, .18), Vector3(PI / 2, 0, 0))
				W(n, "ivclear", func(t: float) -> float: return .022 + .003 * sin(t * 190), [Vector3(-.1 + i * .2, .83, .22), Vector3(-.12 + i * .24, .7, .42), Vector3(.1 + i * .16, .55, .5), Vector3(.36, .8 + i * .05, .34), Vector3(.42, 1.12, .3)], 10, 90)
			L(n, "satin", .011, Vector3(.24, .95, -.1), Vector3(.44, 1.2, .2))
			S(n, "ivclear", [[-.04, 0], [.04, 0], [.05, .07], [-.05, .07]], .1, Vector3(.42, 1.08, .32), Vector3(.5, 0, 0))
			monitor(n, 0, .36, .26, Color(.3, .9, 1), Vector3(0, 1.3, .02), Vector3(-.2, 0, 0))
			post(n, "satin", Vector3(0, 1.05, -.05), .2, .02)
			for i in 4:
				C(n, "graphite", .018, .02, Vector3(-.13 + i * .085, 1.0, .18), Vector3(PI / 2, 0, 0))
			var h := hub(n, ["slide", 1.6, .1], Vector3(-.0, .3, .1))
			V(h, "ink", [[0, .07], [.01, .08], [.03, .06], [.05, .08], [.07, .06], [.09, .08], [.11, .06], [.12, 0]])
			V(n, glass(Color(.6, .8, .9), .2), [[0, .1], [.32, .1], [.33, 0]], Vector3(0, .27, .1))
			rear(n, -.175, .91, .42, .28, "ceramic", 5)
		"anaes":
			B(n, "scrub", Vector3(.72, .1, .6), Vector3(0, .15, 0))
			wheels(n, .32, .25, .06)
			B(n, "ceramic", Vector3(.7, .55, .5), Vector3(0, .48, -.03))
			for i in 3:
				B(n, "scrub", Vector3(.62, .14, .02), Vector3(0, .3 + i * .17, .226))
				B(n, "satin", Vector3(.24, .014, .024), Vector3(0, .34 + i * .17, .244))
			B(n, "satin", Vector3(.8, .03, .6), Vector3(0, .78, .02))
			B(n, "ceramic", Vector3(.7, .5, .22), Vector3(0, 1.05, -.18))
			for i in 3: # vaporisers, one colour each
				V(n, ["violet", "yellow", "cylblue"][i], [[0, .05], [.15, .05], [.17, .06], [.22, .06], [.23, 0]], Vector3(-.23 + i * .16, .86, .0))
				C(n, "ink", .02, .03, Vector3(-.23 + i * .16, 1.09, .0))
			for i in 3:
				V(n, glass(Color(.7, .9, 1), .25), [[0, .016], [.3, .02]], Vector3(.22 + i * .05, .9, -.04))
				O(n, "l_amber", .009, Vector3(.22 + i * .05, 1.0 + i * .06, -.04))
			monitor(n, 0, .34, .22, Color(.4, 1, .5), Vector3(-.16, 1.47, -.12), Vector3(-.1, .15, 0))
			monitor(n, 4, .26, .2, Color(1, .75, .3), Vector3(.24, 1.45, -.12), Vector3(-.1, -.2, 0))
			for x: float in [-.16, .24]:
				post(n, "satin", Vector3(x, 1.28, -.18), .16, .018)
			var h := hub(n, ["beat", 1.0, .16], Vector3(-.42, .62, .22))
			M(h, "ink", .1, Vector3(), Vector3(.9, 1.4, .9), .1, 3, 26)
			W(n, "polymer", func(t: float) -> float: return .018 + .003 * sin(t * 160), [Vector3(-.36, .78, .1), Vector3(-.5, .9, .3), Vector3(-.42, 1.05, .5), Vector3(-.25, .85, .5)], 9, 80)
			S(n, "ivclear", [[-.05, 0], [.05, 0], [.03, .06], [-.03, .06]], .1, Vector3(-.24, .8, .42))
			for x: int in [0, 1]:
				C(n, ["cylblue", "cylgreen"][x], .07, .62, Vector3(-.17 + x * .34, .2, -.37))
				V(n, "brassy", [[0, .02], [.06, .03], [.07, 0]], Vector3(-.17 + x * .34, .82, -.37))
			rear(n, -.29, 1.05, .66, .46, "ceramic")
		"dialysis":
			B(n, "scrub", Vector3(.48, .06, .5), Vector3(0, .13, 0))
			wheels(n, .2, .2, .05)
			S(n, "ceramic", [[-.2, 0], [.2, 0], [.22, .5], [.16, 1.05], [-.2, 1.05]], .46, Vector3(0, .16, 0), Vector3(), .03)
			for x: int in [-1, 1]:
				var h := hub(n, ["spinz", 1.4], Vector3(x * .1, .92, .215), Vector3(-.1, 0, 0))
				C(h, "satin", .075, .03, Vector3(), Vector3(PI / 2, 0, 0))
				for i in 3:
					C(h, "ceramic", .02, .02, Vector3(cos(i * TAU / 3) * .045, sin(i * TAU / 3) * .045, .03), Vector3(PI / 2, 0, 0))
				W(n, "ivred", .009, [Vector3(x * .1, .82, .25), Vector3(x * .18, .84, .25), Vector3(x * .2, .93, .25), Vector3(x * .17, 1.02, .24), Vector3(x * .1, 1.03, .24)])
			V(n, "ivred", [[0, .025], [.02, .04], [.3, .04], [.32, .025]], Vector3(.29, .62, .1))
			V(n, glass(Color(.8, .9, 1), .25), [[-.02, .03], [0, .05], [.32, .05], [.34, .03]], Vector3(.29, .61, .1))
			W(n, "ivred", .008, [Vector3(.29, .6, .1), Vector3(.3, .35, .2), Vector3(.1, .3, .4), Vector3(-.2, .55, .36), Vector3(-.12, .82, .26)])
			W(n, "ivred", .008, [Vector3(.29, .96, .1), Vector3(.3, 1.1, .2), Vector3(.16, 1.04, .24)])
			for x: int in [-1, 1]:
				V(n, "ivclear", [[0, .07], [.02, .08], [.2, .08], [.24, .03], [.27, .03]], Vector3(x * .12, .16, .3))
				C(n, ["cylblue", "medred"][int(x > 0)], .034, .03, Vector3(x * .12, .43, .3))
			monitor(n, 4, .3, .22, Color(.5, .8, 1), Vector3(0, 1.38, .04), Vector3(-.25, 0, 0))
			C(n, "l_red", .03, .06, Vector3(.17, 1.52, -.06))
			post(n, "satin", Vector3(-.2, 1.2, -.12), .75, .012)
			W(n, "satin", .007, [Vector3(-.2, 1.94, -.12), Vector3(-.12, 1.99, -.12), Vector3(-.09, 1.93, -.12)])
			S(n, "ivred", [[-.045, 0], [.045, 0], [.05, .18], [-.05, .18]], .03, Vector3(-.09, 1.72, -.12), Vector3(0, PI / 2, 0))
			rear(n, -.2, .7, .44, .96, "ceramic")
		"ultra":
			B(n, "scrub", Vector3(.48, .06, .62), Vector3(0, .13, 0))
			wheels(n, .2, .27, .06)
			S(n, "ceramic", [[-.22, 0], [.1, 0], [.16, .2], [.1, .6], [-.2, .6]], .42, Vector3(0, .16, -.04), Vector3(), .04)
			S(n, "ceramic", [[-.18, 0], [.24, -.05], [.26, 0], [-.18, .07]], .52, Vector3(0, .8, .05), Vector3(), .015)
			for i in 4:
				for j in 8:
					B(n, "ink" if (i + j) % 5 else "l_blue", Vector3(.035, .012, .028), Vector3(-.17 + j * .048, .862 - i * .005, .04 + i * .042), Vector3(.12, 0, 0))
			O(n, "crimson", .035, Vector3(.0, .84, .24))
			L(n, "satin", .022, Vector3(0, .82, -.14), Vector3(0, 1.1, -.16))
			monitor(n, 2, .44, .32, Color(.75, .8, .9), Vector3(0, 1.3, -.12), Vector3(-.12, 0, 0))
			for i in 3: # the probes
				var x := .3
				var z := -.1 + i * .13
				C(n, "ink", .03, .04, Vector3(x, .78, z))
				S(n, "ceramic", [[-.02, 0], [.02, 0], [.026, .09], [.014, .14], [-.014, .14], [-.026, .09]], .02, Vector3(x, .79, z), Vector3(), .006)
				W(n, "polymer", .007, [Vector3(x, .79, z), Vector3(x + .05, .5, z), Vector3(x + .02, .32, z), Vector3(.2, .34, z)])
			rear(n, -.24, .46, .4, .54, "ceramic")
		"carm":
			B(n, "scrub", Vector3(.5, .5, .7), Vector3(0, .42, -.62))
			wheels(n, .24, .28, .07)
			for x: int in [-1, 1]:
				B(n, "scrub", Vector3(.07, .06, .9), Vector3(x * .24, .12, -.1))
				C(n, "polymer", .05, .04, Vector3(x * .24 - .02, .05, .32), Vector3(0, 0, -PI / 2))
			B(n, "satin", Vector3(.12, .9, .12), Vector3(0, 1.0, -.55))
			C(n, "scrub", .1, .5, Vector3(0, 1.25, -.62), Vector3(PI / 2, 0, 0))
			var pts := []
			for i in 13:
				var a := -PI * .5 - PI * .06 - i * PI * .88 / 12
				pts.append(Vector3(0, 1.25 + sin(a) * .68, .25 + cos(a) * .68))
			W(n, "ceramic", .06, pts, 12, 60)
			W(n, "satin", .02, pts.map(func(q: Vector3) -> Vector3: return Vector3(.062, q.y, q.z)), 8, 60)
			W(n, "satin", .02, pts.map(func(q: Vector3) -> Vector3: return Vector3(-.062, q.y, q.z)), 8, 60)
			B(n, "ceramic", Vector3(.26, .3, .3), Vector3(0, .5, .25))
			V(n, "ceramic", [[0, .19], [.06, .2], [.26, .16], [.3, .1], [.32, 0]], Vector3(0, 1.82, .25))
			C(n, "ink", .13, .02, Vector3(0, 1.805, .25))
			C(n, "l_amber", .02, .01, Vector3(0, .655, .25))
			W(n, "polymer", .018, [Vector3(0, .5, .42), Vector3(.18, .4, .3), Vector3(.2, .3, -.2), Vector3(.15, .4, -.35)])
			monitor(n, 8, .42, .3, Color(.6, .85, 1), Vector3(0, .95, -.98), Vector3(0, PI, 0))
			T(n, "X-RAY", .06, "ink", Vector3(.255, .5, -.62), Vector3(0, PI / 2, 0))
		"labbench":
			B(n, "ceramic", Vector3(1.7, .78, .6), Vector3(0, .43, -.02))
			B(n, "ink", Vector3(1.76, .05, .7), Vector3(0, .86, 0))
			B(n, "ink", Vector3(1.6, .06, .5), Vector3(0, .03, -.03))
			for i in 4:
				B(n, "teal", Vector3(.39, .5, .02), Vector3(-.63 + i * .42, .36, .285))
				B(n, "teal", Vector3(.39, .13, .02), Vector3(-.63 + i * .42, .72, .285))
				for y: float in [.55, .74]:
					B(n, "satin", Vector3(.12, .014, .024), Vector3(-.63 + i * .42, y, .302))
			for y: float in [1.2, 1.52]:
				B(n, "ceramic", Vector3(1.7, .025, .24), Vector3(0, y, -.2))
			for x: int in [-1, 0, 1]:
				B(n, "satin", Vector3(.03, .68, .03), Vector3(x * .82, 1.2, -.28))
			for i in 9: # flasks and bottles, no two alike
				var c := [Color(.3, .9, .5), Color(1, .5, .1), Color(.2, .5, 1), Color(.8, .1, .1), Color(.9, .9, .5)][i % 5] as Color
				var x := -.74 + i * .185
				var y := 1.213 if i % 2 else 1.533
				if i % 3 == 0:
					V(n, glass(c, .4), [[0, .05], [.09, .015], [.14, .015], [.145, .02]], Vector3(x, y, -.2))
				elif i % 3 == 1:
					V(n, glass(c, .5), [[0, .035], [.12, .035], [.14, .015], [.17, .015]], Vector3(x, y, -.18))
				else:
					V(n, glass(c, .4), [[0, .01], [.02, .045], [.07, .045], [.1, .012], [.16, .014]], Vector3(x, y, -.2))
			B(n, "satin", Vector3(.4, .02, .3), Vector3(.55, .885, .05)) # the sink
			B(n, "ink", Vector3(.34, .012, .24), Vector3(.55, .893, .05))
			W(n, "satin", .014, [Vector3(.55, .88, -.16), Vector3(.55, 1.12, -.16), Vector3(.55, 1.16, -.04), Vector3(.55, 1.05, .02)])
			for i in 8: # a rack of tubes
				V(n, glass(Color(.8, .05, .05) if i != 5 else Color(.3, 1, .3), .6), [[0, .0], [.008, .011], [.11, .011]], Vector3(-.3 + i * .034, .91, .08))
			B(n, "scrub", Vector3(.3, .012, .06), Vector3(-.18, .95, .08))
			B(n, "scrub", Vector3(.3, .012, .06), Vector3(-.18, .9, .08))
			V(n, "satin", [[0, .06], [.01, .06], [.03, .015], [.1, .012]], Vector3(-.55, .885, .05)) # a burner that is still on
			fire(n, Vector3(-.55, .99, .05), .22, false)
			rear(n, -.32, .43, 1.6, .7, "ceramic", 4)
		"centri":
			S(n, "ceramic", [[-.3, 0], [.3, 0], [.3, .22], [.24, .34], [-.3, .34]], .56, Vector3(0, .6, 0), Vector3(), .04)
			B(n, "scrub", Vector3(.6, .04, .64), Vector3(0, .58, 0))
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					B(n, "scrub", Vector3(.05, .5, .05), Vector3(x * .26, .32, z * .28))
			wheels(n, .26, .28, .035)
			B(n, "scrub", Vector3(.52, .02, .56), Vector3(0, .2, 0))
			for i in 4:
				B(n, "paper", Vector3(.2, .09, .14), Vector3(-.13 + (i % 2) * .26, .26 + (i / 2) * .095, -.02 * i), Vector3(0, .1 * i, 0))
			C(n, "ink", .22, .03, Vector3(0, .935, -.03))
			var h := hub(n, ["spin", 9.0], Vector3(0, .955, -.03))
			C(h, "satin", .05, .06, Vector3())
			for i in 6:
				var a := i * TAU / 6
				V(h, "ivred" if i % 2 else "ivclear", [[0, .0], [.02, .02], [.09, .02], [.1, 0]], Vector3(cos(a) * .1, .03, sin(a) * .1), Vector3(sin(a) * .7, 0, -cos(a) * .7), 14)
			var q := Node3D.new()
			q.position = Vector3(0, .95, -.28)
			q.rotation.x = -1.15
			n.add_child(q)
			C(q, glass(Color(.7, .8, .9), .3), .24, .02, Vector3(0, 0, .25))
			R(q, "satin", .24, .014, Vector3(0, .01, .25), Vector3(PI / 2, 0, 0))
			screen(n, 1, Vector2(.16, .06), Color(1, .4, .2), Vector3(-.12, .84, .285), Vector3(-.45, 0, 0))
			C(n, "satin", .03, .03, Vector3(.15, .83, .285), Vector3(PI / 2 - .45, 0, 0))
			rear(n, -.3, .77, .5, .3, "ceramic", 5)
		"autocl":
			B(n, STEEL, Vector3(.8, 1.7, .72), Vector3(0, .87, 0))
			B(n, "ink", Vector3(.74, .1, .66), Vector3(0, .05, 0))
			C(n, "steel", .31, .07, Vector3(0, .95, .36), Vector3(PI / 2, 0, 0), 40)
			var h := Node3D.new()
			h.position = Vector3(-.33, .95, .45)
			h.rotation.y = -.55
			n.add_child(h)
			V(h, "satin", [[0, .3], [.05, .32], [.09, .28], [.12, .12], [.13, 0]], Vector3(.33, 0, 0), Vector3(PI / 2, 0, 0), 40)
			for i in 8:
				C(h, "brassy", .025, .06, Vector3(.33 + cos(i * TAU / 8) * .27, sin(i * TAU / 8) * .27, .05), Vector3(PI / 2, 0, 0), 12)
			R(h, "medred", .13, .014, Vector3(.33, 0, .2))
			for i in 4:
				L(h, "satin", .01, Vector3(.33, 0, .2), Vector3(.33 + cos(i * PI / 2) * .13, sin(i * PI / 2) * .13, .2))
			C(n, K(Color(.35, .1, .03)), .26, .01, Vector3(0, .95, .425), Vector3(PI / 2, 0, 0))
			for y: float in [.86, 1.0]:
				B(n, "satin", Vector3(.44, .012, .03), Vector3(0, y, .44))
			for i in 2:
				C(n, "ceramic", .06, .03, Vector3(-.2 + i * .15, 1.52, .36), Vector3(PI / 2, 0, 0))
				B(n, "medred", Vector3(.006, .05, .006), Vector3(-.2 + i * .15, 1.535, .395), Vector3(0, 0, .6 - i))
			screen(n, 1, Vector2(.2, .1), Color(1, .55, .2), Vector3(.2, 1.52, .364))
			W(n, "satin", .03, [Vector3(-.3, 1.7, -.2), Vector3(-.3, 1.95, -.2), Vector3(-.1, 2.05, -.2), Vector3(-.05, 2.35, -.2)])
			T(n, "134 C", .06, "ink", Vector3(0, 1.32, .362))
			rear(n, -.36, .87, .76, 1.5, "scrub", 9)
		"linen":
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					post(n, "satin", Vector3(x * .5, .1, z * .24), 1.45, .015)
			wheels(n, .5, .24, .055)
			for y: float in [.2, .62, 1.04, 1.5]:
				B(n, "satin", Vector3(1.02, .025, .5), Vector3(0, y, 0))
			for j in 3:
				for i in 3:
					for k in 4 - (i + j) % 3:
						S(n, ["paper", "teal", "scrub"][(i + j) % 3], [[-.2, 0], [.19, 0], [.2, .03], [.19, .07], [-.2, .07]], .28, Vector3(-.33 + i * .33 + .006 * sin(k * 3.0), .216 + j * .42 + k * .073, .008 * sin(k * 5.0)), Vector3(0, .03 * sin(k * 2.0 + i), 0), .02)
			sheet_(n, "paper", .5, .62, func(x: float, z: float) -> float: return 1.555 - maxf(0, z - .2) * 3.2 + .015 * sin(x * 21) + .02 * sin(z * 9 + x * 5), Vector3(.15, 0, .05))
			B(n, "paper", Vector3(.2, .09, .003), Vector3(-.3, 1.5, .257))
			T(n, "CLEAN", .04, "ink", Vector3(-.3, 1.5, .26))
		"hamper":
			for a: int in 4:
				var u := Vector3([-1, 1, 1, -1][a] * .24, 0, [-1, -1, 1, 1][a] * .24)
				L(n, "satin", .012, u + Vector3(0, .08, 0), u + Vector3(0, .95, 0))
				var w := Vector3([1, 1, -1, -1][a] * .24, 0, [-1, 1, 1, -1][a] * .24)
				for y: float in [.12, .95]:
					L(n, "satin", .012, u + Vector3(0, y, 0), w + Vector3(0, y, 0))
			wheels(n, .24, .24, .035)
			sheet_(n, "medred", .5, .5, func(x: float, z: float) -> float: return .2, Vector3(0, 0, 0), Vector3(), 4)
			Smith.on(n, Forge.grid(30, 40, func(u: float, v: float) -> Vector3: var a := v * TAU; var r := .225 + .012 * sin(a * 9 + u * 4) + .03 * sin(u * PI); return Vector3(cos(a) * r, .98 - u * .8, sin(a) * r)), "canvas", Vector3())
			R(n, "canvas", .235, .02, Vector3(0, .97, 0), Vector3(PI / 2, 0, 0))
			for i in 9:
				M(n, ["paper", "teal", "scrub"][i % 3], .13, Vector3(cos(i * 2.4) * .11, .93 + .03 * (i % 4), sin(i * 2.4) * .11), Vector3(1.1, .6, 1), .9, i, 22)
			sheet_(n, "paper", .28, .5, func(x: float, z: float) -> float: return .99 - maxf(0, z - .05) * 2.1 + .02 * sin(x * 30 + z * 4), Vector3(.05, .02, .14))
			paint(n, 22, Vector2(.24, .24), Color.WHITE, Vector3(-.03, 1.05, 0))
			paint(n, 22, Vector2(.5, .4), Color.WHITE, Vector3(.1, .03, .42))
			T(n, "SOILED", .05, "medred", Vector3(0, .6, .262))
		"sharps":
			S(n, "hazard", [[0, 0], [.12, .01], [.14, .24], [0, .24]], .22, Vector3(-.2, 1.1, .005))
			S(n, "medred", [[0, 0], [.15, 0], [.13, .05], [0, .05]], .235, Vector3(-.2, 1.34, .005))
			paint(n, 6, Vector2(.13, .13), Color(.02, .02, .02), Vector3(-.2, 1.23, .147), true)
			for i in 4:
				L(n, "chrome", .002, Vector3(-.26 + i * .03, 1.38, .08), Vector3(-.28 + i * .04, 1.48 + .02 * i, .1))
				C(n, "ivclear", .006, .05, Vector3(-.28 + i * .04, 1.47 + .02 * i, .1), Vector3(0, 0, .2))
			for i in 3:
				B(n, "scrub", Vector3(.26, .12, .1), Vector3(.16, 1.13 + i * .135, .055))
				B(n, "ink", Vector3(.12, .035, .004), Vector3(.16, 1.13 + i * .135, .107))
				M(n, ["cylblue", "teal", "violet"][i], .035, Vector3(.16, 1.12 + i * .135, .115), Vector3(1.4, .8, .7), .9, i, 16)
				T(n, ["S", "M", "L"][i], .04, "ink", Vector3(.255, 1.15 + i * .135, .107))
		"chartw":
			B(n, STEEL, Vector3(.8, .95, .015), Vector3(0, 1.4, .01))
			for j in 3:
				B(n, STEEL, Vector3(.8, .16, .012), Vector3(0, 1.05 + j * .32, .12), Vector3(-.15, 0, 0))
				B(n, "satin", Vector3(.8, .012, .12), Vector3(0, .975 + j * .32, .06))
				for i in 5:
					if (i + j * 2) % 7 == 3:
						continue
					B(n, ["medred", "cylblue", "ceramic", "teal", "hazard"][(i + j) % 5], Vector3(.135, .24, .018), Vector3(-.31 + i * .155, 1.1 + j * .32, .055 + .01 * (i % 2)), Vector3(-.1, 0, .02 * sin(i * 3.0 + j)))
					B(n, "paper", Vector3(.12, .02, .012), Vector3(-.31 + i * .155, 1.222 + j * .32, .07))
			T(n, "WARD 7", .06, "ink", Vector3(0, 1.93, .02))
		"eyechart":
			B(n, "scrub", Vector3(.56, .95, .05), Vector3(0, 1.55, .025))
			B(n, K(Color(.95, .93, .86), .5), Vector3(.5, .88, .01), Vector3(0, 1.55, .052))
			for i in 7:
				T(n, ["R", "U N", "T H E", "Y A R E", "B E H I N", "D Y O U N O", "W D O N T T U R N"][i], [.17, .12, .09, .068, .05, .035, .024][i], "ink", Vector3(0, [1.86, 1.68, 1.54, 1.43, 1.34, 1.265, 1.205][i], .06))
			B(n, "medred", Vector3(.4, .008, .004), Vector3(0, 1.385, .059))
			B(n, "l_white", Vector3(.48, .03, .03), Vector3(0, 2.05, .05))
			lamp(n, Color(1, .97, .9), .7, 2.6, Vector3(0, 2.0, .3))
		"anatomy":
			C(n, "scrub", .24, .04, Vector3(0, 0, 0))
			L(n, "satin", .014, Vector3(0, .04, -.06), Vector3(0, 1.75, -.06))
			skel(n, Vector3(0, .98, 0), Vector3(0, 1.47, 0), [Vector3(0, 1.6, .02), 0.0, 0.0], Vector3(1, 0, 0), [[Vector3(.24, 1.16, .02), Vector3(.25, .92, .08)], [Vector3(-.24, 1.16, .02), Vector3(-.3, 1.3, .22)]], [[Vector3(.1, .54, .03), Vector3(.1, .1, .02)], [Vector3(-.1, .54, .03), Vector3(-.1, .1, .02)]], "ivory")
			C(n, K(Color(.3, .22, .1), .9), .16, .012, Vector3(0, 1.73, .0))
			C(n, K(Color(.3, .22, .1), .9), .09, .1, Vector3(0, 1.74, .0))
			C(n, "medred", .093, .025, Vector3(0, 1.745, 0))
		"torso":
			B(n, "ink", Vector3(.42, .05, .32), Vector3(0, .75, 0))
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					B(n, "scrub", Vector3(.04, .73, .04), Vector3(x * .22, .365, z * .17))
			B(n, "scrub", Vector3(.5, .03, .4), Vector3(0, .735, 0))
			B(n, "scrub", Vector3(.44, .02, .34), Vector3(0, .25, 0))
			var skin := [[.0, .0, .0], [.01, .17, .115], [.1, .175, .12], [.24, .145, .1], [.38, .175, .115], [.5, .2, .115], [.56, .205, .1], [.61, .15, .08], [.64, .07, .062], [.71, .058, .058], [.73, .0, .0]]
			Smith.on(n, Forge.grid(50, 50, func(u: float, v: float) -> Vector3:
				var t := (1 - u) * 9.999
				var i := int(t)
				var f := smoothstep(0, 1, t - i)
				var a := v * TAU
				return Vector3(cos(a) * lerpf(skin[i][1], skin[i + 1][1], f), .775 + lerpf(skin[i][0], skin[i + 1][0], t - i), -sin(a) * lerpf(skin[i][2], skin[i + 1][2], f) - .005)), fin(K(Color(.62, .43, .33), .45)))
			for x: int in [-1, 1]: # sawn off at the shoulder
				C(n, "flesh", .05, .012, Vector3(x * .193, 1.27, -.005), Vector3(0, 0, -PI / 2), 22)
				C(n, "bone", .018, .018, Vector3(x * .195, 1.27, -.005), Vector3(0, 0, -PI / 2), 14)
			skull(n, Vector3(0, 1.57, .02), 0.0, 0.0, 1.0)
			B(n, "flesh", Vector3(.26, .46, .02), Vector3(0, 1.08, .1))
			for x: int in [-1, 1]:
				M(n, K(Color(.5, .16, .15), .4), .085, Vector3(x * .075, 1.22, .115), Vector3(.7, 1.15, .4), .15, 4 + x, 24)
				M(n, K(Color(.28, .06, .05), .4), .035, Vector3(x * .085, .98, .115), Vector3(.7, 1.2, .5), .1, 4, 16)
			M(n, "crimson", .05, Vector3(.02, 1.17, .15), Vector3(.9, 1.15, .7), .15, 3, 22)
			M(n, K(Color(.22, .04, .03), .35), .075, Vector3(-.035, 1.06, .12), Vector3(1.35, .6, .5), .1, 7, 22)
			for i in 9:
				R(n, "gut", .028, .013, Vector3(-.06 + (i % 3) * .06, .9 + (i / 3) * .035, .12), Vector3(PI / 2, i * .7, 0), 16)
			M(n, "gut", .05, Vector3(.24, .81, .1), Vector3(1.3, .6, .8), .2, 12, 20) # one that was taken out
		"nursest":
			var arc := func(r: float, y0: float, y1: float, f: Variant, th: float) -> void:
				Smith.on(n, Forge.grid(4, 44, func(u: float, v: float) -> Vector3:
					var a := PI * (.06 + v * .88)
					var q := [Vector2(r, y0), Vector2(r, y1), Vector2(r - th, y1), Vector2(r - th, y0), Vector2(r, y0)][int(round(u * 4))] as Vector2
					return Vector3(cos(a) * q.x * 1.12, q.y, sin(a) * q.x * .8 - .35)), fin(f))
			arc.call(1.0, .06, .98, "ceramic", .06)
			arc.call(.96, 0, .1, "ink", .06)
			arc.call(1.04, .98, 1.03, Kit.wood(.26), .26)
			arc.call(.95, .72, .75, Kit.wood(.3), .42)
			arc.call(1.008, .5, .58, "teal", .01)
			arc.call(1.008, .3, .33, "teal", .01)
			for x: float in [-.42, .4]:
				monitor(n, 1 if x < 0 else 0, .36, .24, Color(.4, .9, .6), Vector3(x, .98, .06), Vector3(0, PI - x, 0))
				C(n, "ink", .08, .02, Vector3(x, .755, .06))
				post(n, "ink", Vector3(x, .76, .07), .1, .018)
				B(n, "ink", Vector3(.34, .02, .12), Vector3(x * .92, .765, -.13), Vector3(0, -x, 0))
			B(n, "ink", Vector3(.16, .06, .2), Vector3(0, .78, .24))
			W(n, "ink", .02, [Vector3(-.08, .84, .24), Vector3(-.05, .87, .24), Vector3(.05, .87, .24), Vector3(.08, .84, .24)])
			for i in 4:
				B(n, "paper", Vector3(.2, .004, .28), Vector3(.02 + .05 * sin(i * 2.0), .757 + i * .004, .02), Vector3(0, .3 * sin(i * 3.0), 0))
			V(n, "brassy", [[0, .045], [.01, .045], [.03, .04], [.055, .01], [.06, 0]], Vector3(.35, 1.03, .4))
			T(n, "NURSES", .11, "ink", Vector3(0, .77, .458))
			V(n, "polymer", [[0, .03], [.05, .025], [.35, .025], [.4, .2], [.46, .21], [.47, 0]], Vector3(.0, .0, -.42))
			for i in 5:
				L(n, "satin", .014, Vector3(0, .06, -.42), Vector3(cos(i * TAU / 5) * .24, .04, -.42 + sin(i * TAU / 5) * .24))
		"medcart":
			B(n, "cylblue", Vector3(.5, .85, .44), Vector3(0, .56, 0))
			wheels(n, .2, .17, .05)
			for j in 4:
				for i in 3:
					B(n, "scrub", Vector3(.145, .16, .02), Vector3(-.155 + i * .155, .28 + j * .185, .226), Vector3(0, 0, 0))
					B(n, "paper", Vector3(.08, .03, .004), Vector3(-.155 + i * .155, .31 + j * .185, .238))
					O(n, "satin", .009, Vector3(-.155 + i * .155, .255 + j * .185, .24), Vector3.ONE, 8)
			var d := Node3D.new()
			d.position = Vector3(.155, .465, .32)
			n.add_child(d)
			B(d, "scrub", Vector3(.13, .14, .2), Vector3(0, 0, 0))
			B(d, "ink", Vector3(.11, .01, .18), Vector3(0, .07, 0))
			for i in 9:
				O(d, ["medred", "paper", "hazard", "cylblue"][i % 4], .012, Vector3(-.03 + (i % 3) * .03, .078, -.05 + (i / 3) * .045), Vector3(1, .6, 1.5), 10)
			S(n, "ceramic", [[-.21, 0], [.21, 0], [.23, .04], [-.23, .04]], .56, Vector3(0, .99, 0), Vector3(), .01)
			for i in 12:
				V(n, "ivclear", [[0, .014], [.03, .018], [.031, .015], [.004, .012]], Vector3(-.2 + (i % 4) * .06, 1.03, -.12 + (i / 4) * .06), Vector3(), 14)
				if i % 5 != 2:
					O(n, ["medred", "hazard", "paper"][i % 3], .008, Vector3(-.2 + (i % 4) * .06, 1.042, -.12 + (i / 4) * .06), Vector3(1, .6, 1.4), 8)
			for i in 4:
				V(n, glass(Color(.7, .3, .05), .7), [[0, .024], [.06, .024], [.065, .018]], Vector3(.08 + (i % 2) * .07, 1.03, -.1 + (i / 2) * .08))
				C(n, "paper", .025, .02, Vector3(.08 + (i % 2) * .07, 1.093, -.1 + (i / 2) * .08), Vector3(), 16)
			B(n, "satin", Vector3(.02, .05, .4), Vector3(-.3, .95, 0))
			rear(n, -.22, .56, .48, .8, "cylblue", 4)
		"walker":
			for x: int in [-1, 1]:
				W(n, "satin", .016, [Vector3(x * .26, .02, .24), Vector3(x * .24, .5, .2), Vector3(x * .23, .84, .16), Vector3(x * .23, .88, .0), Vector3(x * .23, .84, -.16), Vector3(x * .24, .5, -.2), Vector3(x * .27, .02, -.24)], 10, 40)
				W(n, "ink", .022, [Vector3(x * .23, .872, .08), Vector3(x * .23, .885, 0), Vector3(x * .23, .872, -.08)])
				L(n, "satin", .012, Vector3(x * .245, .42, .2), Vector3(x * .245, .42, -.2))
				for z: int in [-1, 1]:
					C(n, "ink", .024, .05, Vector3(x * .265, 0, z * .238))
			for y: float in [.42, .72]:
				L(n, "satin", .012, Vector3(-.24, y, .185), Vector3(.24, y, .185))
			S(n, "canvas", [[0, 0], [.07, .0], [.09, .2], [0, .22]], .34, Vector3(0, .48, .2), Vector3(), .02)
			book(n, Color(.4, .05, .05), Vector3(.05, .72, .24), Vector3(PI / 2, 0, .1))
			O(n, "belly", .03, Vector3(-.23, .84, .16), Vector3.ONE, 12)
		"crutches":
			B(n, "scrub", Vector3(.5, .05, .24), Vector3(0, .025, 0))
			L(n, "scrub", .022, Vector3(0, .05, -.06), Vector3(0, 1.1, -.06))
			L(n, "scrub", .018, Vector3(-.24, 1.06, -.06), Vector3(.24, 1.06, -.06))
			for i in 3:
				var h := Node3D.new()
				h.position = Vector3(-.18 + i * .18, .05, .1)
				h.rotation = Vector3(-.13, 0, .06 * (i - 1))
				n.add_child(h)
				for x: int in [-1, 1]:
					W(h, "satin" if i != 1 else Kit.wood(.3), .011, [Vector3(0, .02, 0), Vector3(x * .01, .3, 0), Vector3(x * .055, .55, 0), Vector3(x * .06, 1.22, 0)])
				S(h, "ink", [[-.02, 0], [.02, 0], [.022, .05], [-.022, .05]], .15, Vector3(0, 1.21, 0), Vector3(), .014)
				B(h, "ink", Vector3(.12, .03, .03), Vector3(0, .78, 0))
				C(h, "ink", .02, .04, Vector3())
		"oxycart":
			C(n, "cylgreen", .12, 1.15, Vector3(0, .08, 0))
			V(n, "cylgreen", [[0, .12], [.07, .1], [.12, .04], [.13, .03]], Vector3(0, 1.22, 0))
			V(n, "brassy", [[0, .03], [.06, .035], [.07, .02], [.1, .02], [.11, 0]], Vector3(0, 1.35, 0))
			for x: int in [-1, 1]:
				C(n, "ceramic", .045, .03, Vector3(x * .08, 1.42, .04), Vector3(PI / 2, 0, 0))
				B(n, "medred", Vector3(.004, .035, .004), Vector3(x * .08, 1.43, .074), Vector3(0, 0, .8 * x))
				C(n, "polymer", .1, .035, Vector3(x * .17 - .0175, .1, -.08), Vector3(0, 0, -PI / 2))
				L(n, "satin", .014, Vector3(x * .14, .1, -.1), Vector3(x * .14, 1.15, -.17))
			W(n, "satin", .014, [Vector3(-.14, 1.15, -.17), Vector3(-.1, 1.25, -.2), Vector3(.1, 1.25, -.2), Vector3(.14, 1.15, -.17)])
			B(n, "satin", Vector3(.3, .025, .28), Vector3(0, .07, .02))
			for y: float in [.45, .95]:
				W(n, "satin", .01, [Vector3(-.14, y, -.13), Vector3(-.13, y, .06), Vector3(0, y, .13), Vector3(.13, y, .06), Vector3(.14, y, -.13)])
			W(n, "ivclear", .008, [Vector3(0, 1.42, .06), Vector3(.12, 1.2, .2), Vector3(.05, .85, .18), Vector3(-.12, .7, .16), Vector3(-.1, .95, .16)])
			S(n, "ivclear", [[-.03, 0], [.03, 0], [.04, .08], [-.02, .1]], .08, Vector3(-.1, .92, .17), Vector3(.4, 0, 0))
			T(n, "O2", .12, "paper", Vector3(0, .7, .123))
			T(n, "O2", .12, "paper", Vector3(0, .7, -.123), Vector3(0, PI, 0))
		"dentist":
			B(n, "ceramic", Vector3(.6, .08, 1.0), Vector3(0, .04, .05))
			S(n, "ceramic", [[-.2, 0], [.18, 0], [.1, .38], [-.16, .38]], .3, Vector3(0, .08, 0), Vector3(), .04)
			for q: Array in [[Vector3(0, .5, .08), .56, -.05, .56], [Vector3(0, .56, -.18), .75, .75, .54], [Vector3(0, .5, .32), .62, -.4, .44]]:
				var h := Node3D.new()
				h.position = q[0]
				h.rotation.x = q[2]
				n.add_child(h)
				var l: float = q[1] * (-1.0 if q[2] > 0 else 1.0)
				S(h, "teal", [[minf(0, l) - .02, 0], [maxf(0, l) + .02, 0], [maxf(0, l) + .02, .11], [minf(0, l) - .02, .11]] if q[2] != -.05 else [[-.3, 0], [.26, 0], [.26, .11], [-.3, .11]], q[3], Vector3(), Vector3(), .04)
			S(n, "teal", [[-.09, 0], [.09, 0], [.09, .08], [-.09, .08]], .26, Vector3(0, 1.17, -.74), Vector3(.75, 0, 0), .035)
			for x: int in [-1, 1]:
				B(n, "teal", Vector3(.07, .05, .42), Vector3(x * .32, .74, -.05))
				L(n, "satin", .018, Vector3(x * .32, .5, -.15), Vector3(x * .32, .72, -.15))
				W(n, "strapping", .018, [Vector3(x * .36, .74, .08), Vector3(x * .33, .81, .08), Vector3(x * .28, .79, .08)])
			post(n, "ceramic", Vector3(.48, .05, -.4), 1.75, .04)
			L(n, "ceramic", .025, Vector3(.48, 1.8, -.4), Vector3(.1, 1.95, -.25))
			S(n, "ceramic", [[-.1, 0], [.12, 0], [.08, .07], [-.08, .07]], .3, Vector3(.02, 1.86, -.2), Vector3(.5, 0, 0), .02)
			B(n, "l_white", Vector3(.2, .01, .12), Vector3(.02, 1.857, -.185), Vector3(.5, 0, 0))
			lamp(n, Color(1, .97, .9), 1.6, 3.5, Vector3(0, 1.7, -.15))
			L(n, "ceramic", .02, Vector3(.48, 1.05, -.4), Vector3(.5, 1.05, .12))
			B(n, "satin", Vector3(.36, .03, .26), Vector3(.5, 1.05, .2))
			for i in 5:
				C(n, "satin", .008, .13, Vector3(.38 + i * .06, 1.07, .16), Vector3(PI / 2 - .3, 0, 0), 12)
				W(n, "polymer", .005, [Vector3(.38 + i * .06, 1.06, .16), Vector3(.38 + i * .06, .9, .1), Vector3(.42 + i * .03, .82, -.1), Vector3(.48, .95, -.36)], 6, 16)
			V(n, "ceramic", [[0, .03], [.7, .03], [.74, .1], [.8, .14], [.8, .12], [.76, .02]], Vector3(-.5, .05, -.3))
			paint(n, 22, Vector2(.2, .2), Color.WHITE, Vector3(-.5, .83, -.3))
			C(n, "satin", .012, .16, Vector3(-.4, .84, -.3))
			for i in 6:
				S(n, "tooth", [[-.006, 0], [.006, 0], [.007, .012], [.002, .024], [-.004, .024]], .01, Vector3(.42 + i * .03, 1.068, .28 + .01 * sin(i * 4.0)), Vector3(1.3, i, 0), .002)
		"babywarm":
			B(n, "scrub", Vector3(.6, .07, .62), Vector3(0, .13, 0))
			wheels(n, .27, .27, .055)
			B(n, "scrub", Vector3(.2, .7, .16), Vector3(0, .5, -.2))
			B(n, "ceramic", Vector3(.76, .1, .62), Vector3(0, .9, .06))
			S(n, "cylblue", [[-.24, 0], [.24, 0], [.24, .05], [-.24, .05]], .62, Vector3(0, .95, .06), Vector3(), .02)
			for x: int in [-1, 1]:
				pane(n, Color(.7, .85, 1), .22, Vector3(.012, .17, .6), Vector3(x * .38, 1.03, .06), Vector3(0, 0, -x * .15))
			pane(n, Color(.7, .85, 1), .22, Vector3(.76, .17, .012), Vector3(0, 1.03, .37), Vector3(.15, 0, 0))
			B(n, "scrub", Vector3(.16, 1.15, .08), Vector3(0, 1.45, -.27))
			S(n, "ceramic", [[-.1, 0], [.42, 0], [.38, .1], [-.1, .13]], .5, Vector3(0, 1.93, -.2), Vector3(), .03)
			for i in 3:
				C(n, "l_orange", .014, .4, Vector3(-.2, 1.925, -.02 + i * .1), Vector3(0, 0, -PI / 2))
			lamp(n, Color(1, .45, .18), 1.5, 3.2, Vector3(0, 1.75, .06))
			screen(n, 0, Vector2(.13, .09), Color(1, .6, .3), Vector3(0, 1.45, -.225))
			sheet_(n, "paper", .42, .4, func(x: float, z: float) -> float: return 1.02 + .045 * exp(-(x * x * 60 + pow(z - .03, 2) * 30)) * (1.0 + .4 * sin(x * 40)) + .012 * sin(z * 32 + x * 12), Vector3(.02, 0, .08), Vector3(0, .3, 0), 30)
			M(n, "tin", .05, Vector3(-.2, 1.05, -.05), Vector3(1, 1.1, .8), .3, 3, 20) # a bear, more or less
			rear(n, -.28, .5, .2, .6, "scrub", 4)
		"scales":
			S(n, "ink", [[-.24, 0], [.24, 0], [.22, .08], [-.24, .08]], .38, Vector3(0, .01, .02), Vector3(), .014)
			for i in 9:
				B(n, "polymer", Vector3(.3, .006, .012), Vector3(0, .094, -.12 + i * .035))
			B(n, "scrub", Vector3(.1, 1.2, .08), Vector3(0, .68, -.23))
			B(n, "ceramic", Vector3(.56, .07, .05), Vector3(0, 1.32, -.21))
			for y: float in [1.335, 1.305]:
				B(n, "satin", Vector3(.5, .012, .07), Vector3(.0, y, -.2))
			B(n, "graphite", Vector3(.05, .06, .08), Vector3(.1, 1.34, -.2))
			B(n, "satin", Vector3(.03, .04, .08), Vector3(-.08, 1.3, -.2))
			for i in 21:
				B(n, "ink", Vector3(.003, .018 if i % 5 == 0 else .01, .003), Vector3(-.24 + i * .024, 1.35, -.183))
			B(n, "satin", Vector3(.03, .75, .02), Vector3(0, 1.68, -.25))
			B(n, "satin", Vector3(.02, .02, .3), Vector3(0, 1.98, -.11))
			for i in 26:
				B(n, "ink", Vector3(.02 if i % 5 == 0 else .012, .003, .003), Vector3(0, 1.4 + i * .022, -.237))
			rear(n, -.27, .7, .1, 1.0, "scrub", 0)
		"traction":
			bed(n, .4)
			for x: int in [-1, 1]:
				for z: float in [-1.02, 1.0]:
					post(n, "satin", Vector3(x * .42, .5, z), 1.55, .018)
				L(n, "satin", .018, Vector3(x * .42, 2.05, -1.02), Vector3(x * .42, 2.05, 1.0))
			for z: float in [-1.02, -.2, .45, 1.0]:
				L(n, "satin", .016, Vector3(-.42, 2.05, z), Vector3(.42, 2.05, z))
			# he was in plaster from head to toe. He still is
			M(n, "paper", .13, Vector3(0, .98, -.66), Vector3(.8, .95, 1.05), .06, 3, 30)
			for i in 6:
				R(n, "paper", .098 + .004 * (i % 2), .012, Vector3(0, .93 + i * .025, -.66), Vector3(PI / 2 + .3 * sin(i * 2.0), 0, .2), 24)
			B(n, "ink", Vector3(.05, .014, .02), Vector3(.0, 1.02, -.525))
			S(n, "paper", [[-.62, 0], [-.05, -.12], [0, .1], [-.55, .24]], .34, Vector3(0, .72, -.02), Vector3(), .07)
			W(n, "paper", .075, [Vector3(.1, .74, .0), Vector3(.12, .92, .35), Vector3(.13, 1.12, .72)], 14, 20)
			S(n, "paper", [[-.05, 0], [.05, 0], [.06, .2], [-.05, .16]], .1, Vector3(.13, 1.1, .75), Vector3(-.3, 0, 0), .03)
			W(n, "paper", .075, [Vector3(-.1, .72, .0), Vector3(-.12, .71, .4), Vector3(-.12, .71, .82)], 14, 20)
			for x: int in [-1, 1]:
				W(n, "paper", .052, [Vector3(x * .2, .92, -.42), Vector3(x * .34, .8, -.18), Vector3(x * .3, .86, .06)], 12, 20)
			C(n, "satin", .05, .03, Vector3(.115, 2.0, .45), Vector3(0, 0, -PI / 2))
			C(n, "satin", .05, .03, Vector3(.115, 2.0, 1.0), Vector3(0, 0, -PI / 2))
			W(n, "strapping", .006, [Vector3(.13, 1.12, .66), Vector3(.13, 1.95, .47), Vector3(.13, 2.05, .5), Vector3(.13, 2.05, .95), Vector3(.13, 1.98, 1.06), Vector3(.13, 1.15, 1.07)])
			C(n, "cast", .07, .18, Vector3(.13, .97, 1.08))
			T(n, "GET WELL", .035, "medred", Vector3(0, .86, .03), Vector3(-1.1, 0, 0))
		"ironlung":
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					L(n, "scrub", .025, Vector3(x * .34, .12, z * .7), Vector3(x * .28, .7, z * .55))
			wheels(n, .34, .7, .07)
			V(n, K(Color(.42, .5, .4), .35), [[-.85, .3], [-.83, .42], [-.8, .43], [.6, .43], [.63, .45], [.66, .43], [.68, .1]], Vector3(0, .98, -.05), Vector3(PI / 2, 0, 0), 48)
			for z: float in [-.85, -.42, .05, .5]:
				R(n, "satin", .435, .014, Vector3(0, .98, z - .05), Vector3(), 44)
			for i in 3:
				for x: int in [-1, 1]:
					var h := Node3D.new()
					h.position = Vector3(x * .4, 1.12, -.6 + i * .4)
					h.rotation.z = -x * 1.2
					n.add_child(h)
					R(h, "brassy", .09, .016, Vector3(), Vector3(PI / 2, 0, 0), 26)
					C(h, glass(Color(.7, .85, .8), .35), .085, .012, Vector3())
			var h := hub(n, ["beat", 1.1, .1], Vector3(0, .98, -.98))
			V(h, "hide", [[-.12, .1], [-.1, .28], [-.06, .34], [0, .36], [.05, .3]], Vector3(), Vector3(PI / 2, 0, 0), 36)
			C(n, "hide", .17, .06, Vector3(0, .98, .64), Vector3(PI / 2, 0, 0))
			B(n, "scrub", Vector3(.4, .04, .34), Vector3(0, .82, .82))
			S(n, "paper", [[-.13, 0], [.13, 0], [.11, .08], [-.11, .08]], .34, Vector3(0, .84, .82), Vector3(), .03)
			skull(n, Vector3(0, 1.0, .8), 0.0, -1.2, 1.0) # still breathing for him
			R(n, "satin", .1, .008, Vector3(0, 1.3, .8), Vector3(.9 + PI / 2, 0, 0))
			C(n, "mirror", .1, .008, Vector3(0, 1.3, .8), Vector3(.9, 0, 0))
			L(n, "satin", .01, Vector3(0, 1.38, .66), Vector3(0, 1.32, .74))
			C(n, "ceramic", .06, .03, Vector3(.1, 1.41, .2), Vector3(0, 0, 0))
			W(n, "polymer", .02, [Vector3(-.2, .6, -.8), Vector3(-.3, .3, -.9), Vector3(-.1, .12, -1.0)])
			B(n, "scrub", Vector3(.44, .3, .34), Vector3(0, .42, -.45))
			rear(n, -.62, .42, .42, .28, "scrub", 5)
		"bodygurn":
			for s: int in [-1, 1]:
				L(n, "satin", .02, Vector3(s * .31, .82, -1.0), Vector3(s * .31, .82, 1.0))
				for z: int in [-1, 1]:
					L(n, "satin", .018, Vector3(s * .28, .16, z * .75), Vector3(s * .28, .8, z * .75))
				L(n, "satin", .012, Vector3(s * .28, .3, -.75), Vector3(s * .28, .3, .75))
			wheels(n, .28, .75, .08)
			B(n, "satin", Vector3(.6, .03, 1.95), Vector3(0, .82, 0))
			B(n, "satin", Vector3(.56, .02, 1.5), Vector3(0, .3, 0))
			S(n, "scrub", [[-.96, 0], [.96, 0], [.96, .07], [-.96, .07]], .58, Vector3(0, .84, 0), Vector3(), .025)
			covered(n, "paper", Vector3(0, .925, 0), .29, .26)
			paint(n, 22, Vector2(.3, .4), Color.WHITE, Vector3(.03, 1.13, -.28))
			# an arm that nobody put back
			W(n, "belly", func(t: float) -> float: return .036 - .01 * t, [Vector3(.28, .96, -.2), Vector3(.36, .84, -.12), Vector3(.37, .66, -.06), Vector3(.36, .5, -.02)], 12, 20)
			for i in 5:
				L(n, "belly", .008, Vector3(.36, .5, -.05 + i * .016), Vector3(.355 + .01 * sin(i), .42 - .008 * (2 - absi(i - 2)), -.065 + i * .022))
			B(n, "paper", Vector3(.05, .08, .003), Vector3(.0, .92, 1.06))
			L(n, "strapping", .002, Vector3(0, .96, 1.06), Vector3(.02, 1.03, .98))
		"holdchair":
			for x: int in [-1, 1]:
				B(n, "satin", Vector3(.05, .06, .7), Vector3(x * .27, .05, 0))
				B(n, "satin", Vector3(.05, .5, .05), Vector3(x * .27, .3, -.1))
				S(n, "hide", [[-.24, 0], [.24, 0], [.22, .08], [-.24, .08]], .1, Vector3(x * .31, .68, .02), Vector3(), .025)
				B(n, "satin", Vector3(.04, .24, .04), Vector3(x * .31, .56, -.05))
				for z: float in [.0, .16]:
					W(n, "strapping", .02, [Vector3(x * .37, .7, z), Vector3(x * .35, .79, z), Vector3(x * .27, .79, z), Vector3(x * .25, .7, z)])
				R(n, "strapping", .06, .018, Vector3(x * .13, .2, .4), Vector3(PI / 2, 0, 0))
				B(n, "satin", Vector3(.04, .04, .5), Vector3(x * .13, .15, .2))
			S(n, "hide", [[-.26, 0], [.28, 0], [.27, .12], [-.26, .1]], .5, Vector3(0, .44, 0), Vector3(), .04)
			for i in 3:
				S(n, "hide", [[-.05, 0], [.05, 0], [.05, .26], [-.05, .26]], .5, Vector3(0, .56 + i * .27, -.27 - i * .03), Vector3(-.1, 0, 0), .04)
			for x: int in [-1, 1]:
				S(n, "hide", [[-.05, 0], [.1, .02], [.1, .16], [-.05, .18]], .06, Vector3(x * .15, 1.3, -.28), Vector3(), .02)
			W(n, "strapping", .022, [Vector3(-.26, .85, -.28), Vector3(-.2, .84, -.14), Vector3(.2, .84, -.14), Vector3(.26, .85, -.28)])
			W(n, "strapping", .018, [Vector3(-.16, 1.4, -.3), Vector3(-.1, 1.41, -.16), Vector3(.02, 1.38, -.13)])
			B(n, "scrub", Vector3(.44, .8, .03), Vector3(0, .98, -.37), Vector3(-.1, 0, 0))
			for y: float in [.7, 1.2]:
				B(n, "satin", Vector3(.5, .05, .03), Vector3(0, y, -.38 - (y - .7) * .1), Vector3(-.1, 0, 0))
			for i in 5:
				L(n, "chrome", .004, Vector3(.28 + i * .013, .762, .12), Vector3(.27 + i * .015, .762, .22))
			paint(n, 22, Vector2(1.0, .8), Color.WHITE, Vector3(0, .034, .3))
		"organbox":
			B(n, "satin", Vector3(.6, .03, .46), Vector3(0, .62, 0))
			B(n, "satin", Vector3(.6, .03, .46), Vector3(0, .22, 0))
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					post(n, "satin", Vector3(x * .28, .1, z * .21), .56, .014)
			wheels(n, .28, .21, .05)
			S(n, "medred", [[-.17, 0], [.17, 0], [.19, .3], [-.19, .3]], .48, Vector3(0, .64, 0), Vector3(), .03)
			B(n, "ceramic", Vector3(.5, .05, .4), Vector3(-.03, .97, -.05), Vector3(-.3, .1, .0))
			B(n, K(Color(.75, .85, .9), .3), Vector3(.42, .02, .3), Vector3(0, .925, 0))
			for i in 16:
				B(n, "ivclear", Vector3(.05, .04, .045), Vector3(-.16 + (i % 6) * .064, .94 + .01 * sin(i * 3.0), -.1 + (i / 6) * .09), Vector3(i, i * 2.0, i * .7))
			var h := hub(n, ["beat", 2.2, .12], Vector3(.02, .985, .03))
			M(h, "crimson", .06, Vector3(), Vector3(.95, 1.1, .8), .2, 4, 28)
			W(h, "ivred", .016, [Vector3(0, .05, 0), Vector3(.03, .09, 0), Vector3(.07, .07, .02)], 10, 14)
			W(h, "gut", .013, [Vector3(-.02, .05, 0), Vector3(-.04, .085, -.01), Vector3(-.07, .06, -.02)], 10, 14)
			T(n, "HUMAN ORGAN", .045, "paper", Vector3(0, .82, .196))
			T(n, "HUMAN ORGAN", .045, "paper", Vector3(0, .82, -.196), Vector3(0, PI, 0))
			B(n, "paper", Vector3(.3, .03, .004), Vector3(0, .75, .19))
			for i in 3:
				V(n, "ivclear", [[0, .06], [.18, .06], [.2, .03]], Vector3(-.18 + i * .18, .236, 0))
		"biobins":
			for i in 3:
				var h := Node3D.new()
				h.position = Vector3(-.48 + i * .48, 0, .05 * sin(i * 2.0))
				h.rotation = Vector3(0, .12 * (i - 1), 0)
				n.add_child(h)
				var f: String = ["hazard", "medred", "hazard"][i]
				S(h, f, [[-.19, .08], [.18, .08], [.22, .78], [-.22, .78]], .4, Vector3(), Vector3(), .03)
				C(h, "polymer", .07, .36, Vector3(-.18, .07, -.17), Vector3(0, 0, -PI / 2))
				var q := Node3D.new()
				q.position = Vector3(0, .8, -.22)
				q.rotation.x = [0.0, -.75, 0.0][i]
				h.add_child(q)
				S(q, f, [[0, 0], [.45, 0], [.42, .05], [.02, .06]], .43, Vector3(), Vector3(), .015)
				L(q, "polymer", .016, Vector3(-.2, .02, -.03), Vector3(.2, .02, -.03))
				paint(h, 6, Vector2(.24, .24), Color(.02, .02, .02), Vector3(0, .5, .212), true)
				if i == 1:
					for j in 6:
						M(h, ["ink", "hazard"][j % 2], .11, Vector3(-.09 + (j % 3) * .09, .8 + .05 * (j % 2), -.05 + .08 * (j / 3)), Vector3(1, .8, 1), .7, j, 20)
					W(h, "ivclear", .007, [Vector3(.1, .85, .1), Vector3(.18, .82, .24), Vector3(.2, .5, .26), Vector3(.12, .3, .24)])
			paint(n, 22, Vector2(.7, .6), Color.WHITE, Vector3(.1, .034, .45))
		"wardboard":
			B(n, STEEL, Vector3(1.6, 1.0, .03), Vector3(0, 1.5, .015))
			B(n, K(Color(.92, .93, .92), .15), Vector3(1.53, .93, .01), Vector3(0, 1.5, .032))
			B(n, "satin", Vector3(1.0, .02, .07), Vector3(0, .99, .05))
			for i in 4:
				C(n, ["ink", "medred", "cylblue", "teal"][i], .01, .11, Vector3(-.3 + i * .15, 1.01, .06), Vector3(0, 0, PI / 2), 12)
			for x: float in [-.5, -.05, .35]:
				B(n, "cylblue", Vector3(.004, .8, .003), Vector3(x, 1.46, .038))
			for i in 7:
				B(n, "cylblue", Vector3(1.45, .003, .003), Vector3(0, 1.11 + i * .117, .038))
			for i in 6: # the names have been wiped off one by one
				T(n, str(i + 1), .055, "ink", Vector3(-.63, 1.755 - i * .117, .04))
				if i != 4:
					T(n, ["Hale", "Osk", "Brandt", "Vey", "", "Marsh"][i], .05, "ink", Vector3(-.28, 1.755 - i * .117, .04))
					T(n, ["stable", "worse", "moved", "moved", "", "moved"][i], .04, "medred" if i > 1 else "ink", Vector3(.15, 1.755 - i * .117, .04))
				else:
					B(n, K(Color(.6, .62, .64), .3), Vector3(.36, .05, .002), Vector3(-.27, 1.755 - i * .117, .0385), Vector3(0, 0, .04))
			T(n, "WHERE TO?", .075, "medred", Vector3(.56, 1.42, .04), Vector3(0, 0, .16))
			W(n, "medred", .004, [Vector3(.32, 1.5, .04), Vector3(.45, 1.6, .04), Vector3(.7, 1.58, .04), Vector3(.75, 1.4, .04), Vector3(.6, 1.28, .04), Vector3(.35, 1.32, .04), Vector3(.3, 1.48, .04)], 6, 40)
		"callbell":
			B(n, "ceramic", Vector3(.2, .34, .06), Vector3(0, 2.0, .03))
			var h := hub(n, ["blink", 1.1, .0], Vector3(0, 2.07, .075))
			S(h, "l_red", [[-.03, -.05], [.03, -.04], [.03, .04], [-.03, .05]], .13, Vector3(), Vector3(), .015)
			lamp(h, Color(1, .15, .08), 1.8, 5, Vector3(0, 0, .3))
			S(n, "ceramic", [[-.02, -.04], [.02, -.03], [.02, .03], [-.02, .04]], .13, Vector3(0, 1.93, .07), Vector3(), .012)
			B(n, "ceramic", Vector3(.12, .16, .03), Vector3(0, 1.3, .015))
			C(n, "medred", .032, .02, Vector3(0, 1.32, .03), Vector3(PI / 2, 0, 0))
			W(n, "polymer", .007, [Vector3(0, 1.24, .03), Vector3(.04, 1.0, .05), Vector3(-.02, .75, .06), Vector3(.02, .55, .05)])
			S(n, "ceramic", [[-.014, 0], [.014, 0], [.012, .11], [-.012, .11]], .04, Vector3(.02, .45, .05), Vector3(), .006)
			T(n, "7", .07, "ink", Vector3(0, 2.2, .02))
		"curtrail":
			for x: int in [-1, 1]:
				L(n, "satin", .012, Vector3(x * .95, 2.2, -.9), Vector3(x * .95, 2.5, -.9))
			W(n, "satin", .014, [Vector3(-.95, 2.2, -.9), Vector3(-.95, 2.2, .75), Vector3(-.92, 2.2, .9), Vector3(-.7, 2.2, .95), Vector3(.95, 2.2, .95)], 10, 60)
			L(n, "satin", .012, Vector3(.95, 2.2, .95), Vector3(.95, 2.5, .95))
			var drape := func(a: Vector3, b: Vector3, waves: float, hem: float) -> void:
				var out := (b - a).normalized().cross(Vector3.UP)
				for flip: int in [0, 1]:
					Smith.on(n, Forge.grid(26, 90, func(u: float, v: float) -> Vector3:
						var t := v if flip else 1 - v
						return a.lerp(b, t) + out * (.055 + .02 * u) * sin(t * TAU * waves + .5 * sin(u * 3 + t * 6)) + Vector3(0, -u * (hem + .05 * sin(t * 9)), 0) + out * (.004 if flip else -.004)), fin("teal"))
			drape.call(Vector3(-.95, 2.18, -.88), Vector3(-.95, 2.18, .74), 11.0, 1.85)
			drape.call(Vector3(-.66, 2.18, .95), Vector3(.1, 2.18, .95), 8.0, 1.85)
			for i in 14:
				R(n, "satin", .02, .003, Vector3(-.95, 2.19, -.85 + i * .12), Vector3(), 12)
			paint(n, 20, Vector2(.9, .9), Color.WHITE, Vector3(-.3, 1.2, 1.03), true)
		"sterile":
			B(n, "satin", Vector3(1.0, .04, .5), Vector3(0, .88, 0)) # a table laid out before anybody was told what for
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					post(n, "satin", Vector3(x * .46, .08, z * .21), .8, .016)
			wheels(n, .46, .21, .045)
			sheet_(n, "teal", 1.24, .74, func(x: float, z: float) -> float: return .912 - maxf(0, absf(x) - .5) * 1.9 - maxf(0, absf(z) - .25) * 1.9 + .006 * sin(x * 19 + z * 23))
			for i in 9:
				var x := -.42 + i * .1
				match i % 3:
					0:
						B(n, "satin", Vector3(.012, .006, .13), Vector3(x, .925, .02))
						S(n, "chrome", [[0, 0], [.05, .004], [.04, .012], [0, .012]], .002, Vector3(x, .922, .085), Vector3(0, 0, PI / 2), .0004)
					1:
						for s: int in [-1, 1]:
							L(n, "satin", .004, Vector3(x + s * .018, .925, -.06), Vector3(x - s * .008, .925, .1))
							R(n, "satin", .014, .004, Vector3(x + s * .02, .925, -.075), Vector3(), 16)
					2:
						W(n, "satin", .005, [Vector3(x, .925, -.07), Vector3(x, .925, .05), Vector3(x + .02, .94, .09), Vector3(x + .05, .93, .1)], 8, 14)
			V(n, "satin", [[0, .06], [.04, .1], [.06, .11], [.062, .1], [.01, .05], [.01, 0]], Vector3(.36, .92, -.14))
			V(n, "ivred", [[0, .06], [.02, .085], [.03, 0]], Vector3(.36, .925, -.14))
			S(n, "satin", [[-.05, 0], [.05, 0], [.055, .02], [-.055, .02]], .3, Vector3(-.2, .92, -.16), Vector3(), .006)
			var saw := Node3D.new()
			saw.position = Vector3(.0, .945, -.16)
			saw.rotation = Vector3(0, .15, 0)
			n.add_child(saw)
			B(saw, "chrome", Vector3(.26, .05, .003), Vector3(-.12, .01, 0), Vector3(PI / 2 - .1, 0, 0))
			S(saw, "ink", [[-.03, -.05], [.03, -.05], [.03, .05], [-.03, .05]], .06, Vector3(.05, .0, 0), Vector3(PI / 2, 0, 0), .012)
