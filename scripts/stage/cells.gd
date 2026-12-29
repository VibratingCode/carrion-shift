extends Stage
## Things kept behind bars and glass, and the cards that let you in. A hub called "beast" says where the animal goes; see Pens.
static func bars(n: Node3D, a: Vector3, b: Vector3, h: float, k: int, f := "scrap", r := .018) -> void:
	for i in k + 1:
		var p := a.lerp(b, i / float(k))
		L(n, f, r, p, p + Vector3(0, h, 0))
static func rail(n: Node3D, a: Vector3, b: Vector3, w := .07, f: Variant = "slate") -> void:
	var u := b - a
	B(n, f, Vector3(absf(u.x) + w, w, absf(u.z) + w), (a + b) / 2)
static func pump(n: Node3D, p: Vector3) -> void:
	C(n, "park", .13, .34, p)
	C(n, "satin", .06, .12, p + Vector3(0, .34, 0))
	O(n, "l_green", .018, p + Vector3(0, .22, .13))
	W(n, "polymer", .028, [p + Vector3(0, .46, 0), p + Vector3(-.05, .62, -.05), p + Vector3(-.2, .6, -.1), p + Vector3(-.28, .3, -.1)])
static func plate(n: Node3D, s: String, p: Vector3, h := .06) -> void:
	B(n, "paper", Vector3(.075 * s.length() * h / .06 * .62 + .08, h * 1.9, .008), p)
	T(n, s, h, "ink", p + Vector3(0, 0, .006))
## A key card on its strap. c: the colour it opens.
static func card(n: Node3D, c: Color) -> void:
	var lit := Arms.steel(c * .35, .1, .35, c * 1.4)
	S(n, K(Color(.75, .75, .72), .3), [[-.17, -.24], [.17, -.24], [.17, .24], [-.17, .24]], .018, Vector3(), Vector3(0, PI / 2, 0), .02)
	for s in [1, -1]:
		B(n, lit, Vector3(.335, .12, .006), Vector3(0, .165, s * .01))
		B(n, K(Color(.14, .12, .1), .5), Vector3(.12, .15, .005), Vector3(-.085 * s, .015, s * .01))
		O(n, K(Color(.5, .34, .25), .6), .036, Vector3(-.085 * s, .035, s * .012), Vector3(1, 1.2, .2))
		for i in 3: B(n, "ink", Vector3(.11 - .02 * i, .012, .004), Vector3(.075 * s, .06 - i * .035, s * .01))
		B(n, "ink", Vector3(.336, .045, .004), Vector3(0, -.15, s * .01))
		B(n, "gilt", Vector3(.055, .045, .006), Vector3(.095 * s, -.075, s * .01))
	R(n, "satin", .025, .006, Vector3(0, .265, 0))
	W(n, lit, .011, [Vector3(0, .27, 0), Vector3(-.09, .42, .02), Vector3(-.07, .62, -.02), Vector3(0, .7, -.03), Vector3(.07, .62, -.02), Vector3(.09, .42, .02), Vector3(0, .27, 0)], 8, 40)
static func build(n: Node3D, id: String) -> void:
	match id:
		"pencage":
			B(n, "slate", Vector3(2.0, .12, 2.0), Vector3(0, .06, 0))
			B(n, "hazard", Vector3(2.02, .05, 2.02), Vector3(0, .03, 0))
			B(n, "slate", Vector3(2.0, .1, 2.0), Vector3(0, 2.62, 0))
			for x in [-1, 1]:
				for z in [-1, 1]:
					B(n, "slate", Vector3(.12, 2.55, .12), Vector3(x * .94, 1.32, z * .94))
			for s in [-1, 1]:
				bars(n, Vector3(-.82, .1, s * .94), Vector3(.82, .1, s * .94), 2.5, 11)
				bars(n, Vector3(s * .94, .1, -.82), Vector3(s * .94, .1, .82), 2.5, 11)
				for y in [.9, 1.75]:
					rail(n, Vector3(-.9, y, s * .94), Vector3(.9, y, s * .94), .05)
					rail(n, Vector3(s * .94, y, -.9), Vector3(s * .94, y, .9), .05)
			B(n, "park", Vector3(.22, .34, .12), Vector3(.62, 1.3, 1.0))
			O(n, "l_red", .025, Vector3(.62, 1.38, 1.07))
			W(n, "satin", .014, [Vector3(.5, 1.0, .98), Vector3(.3, .9, 1.04), Vector3(.1, 1.02, .98)])
			plate(n, "DO NOT FEED", Vector3(-.4, 1.76, .985), .08)
			paint(n, 22, Vector2(1.2, .9), Color.WHITE, Vector3(-.2, .128, .1))
			hub(n, ["beast", 0], Vector3(0, .13, 0))
		"pentank":
			V(n, "graphite", [[0, .98], [.12, 1.02], [.34, .96], [.42, .82], [.42, 0]], Vector3(), Vector3(), 48)
			V(n, "graphite", [[2.7, 0], [2.7, .82], [2.78, .95], [2.98, .95], [3.08, .6], [3.08, 0]], Vector3(), Vector3(), 48)
			for i in 6:
				var a := i * TAU / 6 + PI / 6
				L(n, "satin", .028, Vector3(cos(a) * .88, .3, sin(a) * .88), Vector3(cos(a) * .88, 2.75, sin(a) * .88))
			R(n, "l_green", .84, .014, Vector3(0, .44, 0), Vector3(PI / 2, 0, 0), 48)
			R(n, "l_green", .8, .012, Vector3(0, 2.69, 0), Vector3(PI / 2, 0, 0), 48)
			V(n, glass(Color(.3, 1, .6), .16), [[.41, .8], [2.71, .8]], Vector3(), Vector3(), 56)
			for i in 9:
				var a := i * 2.4
				O(hub(n, ["slide", .6 + i * .13, 1.9], Vector3(cos(a) * .08 * sqrt(i) * 2.4, .5, sin(a) * .08 * sqrt(i) * 2.4)), glass(Color(.8, 1, .9), .4), .02 + .012 * (i % 3), Vector3(), Vector3.ONE, 10)
			lamp(n, Color(.3, 1, .55), 2.6, 5.5, Vector3(0, 2.4, 0))
			lamp(n, Color(.3, 1, .55), 1.2, 3, Vector3(0, .7, .5))
			for i in 3: W(n, "polymer", .05, [Vector3(-.3 + i * .3, 3.05, -.2), Vector3(-.4 + i * .4, 3.2, -.5), Vector3(-.5 + i * .5, 2.6, -1.02), Vector3(-.5 + i * .5, .1, -1.0)])
			S(n, "park", [[-.05, .5], [.16, .5], [.05, .86], [-.05, .86]], .5, Vector3(0, 0, .92), Vector3(), .02)
			screen(n, 0, Vector2(.34, .2), Color(.3, 1, .5), Vector3(0, .7, 1.035), Vector3(-.3, 0, 0))
			W(hub(n, ["sweep", .7, .1], Vector3(0, 2.7, 0)), "sinew", .02, [Vector3(.1, 0, 0), Vector3(.16, -.35, .05), Vector3(.02, -.7, .02)])
			hub(n, ["beast", 1], Vector3(0, .5, 0))
		"penwide":
			B(n, "slate", Vector3(3.2, .42, 1.9), Vector3(0, .21, 0))
			B(n, "hazard", Vector3(3.22, .09, 1.92), Vector3(0, .34, 0))
			B(n, "slate", Vector3(3.2, .2, 1.9), Vector3(0, 2.62, 0))
			for x in [-1, 1]:
				for z in [-1, 1]: B(n, "graphite", Vector3(.11, 2.2, .11), Vector3(x * 1.53, 1.5, z * .88))
				B(n, glass(Color(.3, .75, 1), .15), Vector3(.03, 2.1, 1.66), Vector3(x * 1.53, 1.47, 0))
				B(n, glass(Color(.3, .75, 1), .15), Vector3(2.96, 2.1, .03), Vector3(0, 1.47, x * .88))
			for i in 12:
				O(hub(n, ["slide", .5 + i * .11, 1.9], Vector3(-1.3 + .24 * i, .5, .45 * sin(i * 2.6))), glass(Color(.75, .9, 1), .4), .018 + .012 * (i % 3), Vector3(), Vector3.ONE, 10)
			for i in 5: W(n, K(Color(.05, .16, .07), .6), .03, [Vector3(-1.2 + i * .55, .42, -.5), Vector3(-1.15 + i * .55, .8, -.45), Vector3(-1.25 + i * .55, 1.1 + .1 * (i % 2), -.5)])
			M(n, stone(.2), .3, Vector3(.9, .45, -.35), Vector3(1.4, .7, 1), .5, 5)
			lamp(n, Color(.3, .7, 1), 2.8, 6, Vector3(0, 2.3, 0))
			for x in [-.9, .9]: B(n, "l_cyan", Vector3(1.2, .03, .07), Vector3(x, 2.5, 0))
			pump(n, Vector3(1.38, 2.72, -.6))
			pump(n, Vector3(-1.38, 2.72, -.6))
			plate(n, "KEEP HANDS OUT", Vector3(0, .2, .955), .09)
			hub(n, ["beast", 2], Vector3(0, .55, 0))
		"pencell":
			B(n, "ceramic", Vector3(2.5, .1, 2.5), Vector3(0, .05, 0))
			B(n, "ceramic", Vector3(2.5, .16, 2.5), Vector3(0, 2.72, 0))
			B(n, "l_white", Vector3(1.6, .02, 1.6), Vector3(0, 2.63, 0))
			for x in [-1, 1]:
				for z in [-1, 1]: B(n, "titan", Vector3(.09, 2.6, .09), Vector3(x * 1.2, 1.38, z * 1.2))
				B(n, glass(Color(.85, .95, 1), .1), Vector3(.035, 2.55, 2.3), Vector3(x * 1.2, 1.37, 0))
				B(n, glass(Color(.85, .95, 1), .1), Vector3(2.3, 2.55, .035), Vector3(0, 1.37, x * 1.2))
			B(n, "titan", Vector3(.05, 2.5, .06), Vector3(.35, 1.35, 1.2))
			B(n, "park", Vector3(.16, .26, .07), Vector3(.62, 1.25, 1.25))
			screen(n, 1, Vector2(.11, .1), Color(1, .3, .2), Vector3(.62, 1.3, 1.29))
			for q in [[-.55, 1.5, .1], [-.38, 1.3, .7], [-.75, 1.05, -.4]]:
				for i in 4: L(n, K(Color(.75, .8, .82), .3), .004, Vector3(q[0] + i * .035, q[1] - .16, 1.222), Vector3(q[0] + i * .035 + .05 * q[2], q[1] + .16, 1.222))
			paint(n, 8, Vector2(1.1, 1.3), Color.WHITE, Vector3(-.4, 1.2, 1.225), true)
			paint(n, 22, Vector2(1.5, 1.2), Color.WHITE, Vector3(.1, .108, -.1))
			lamp(n, Color(.85, .95, 1), 2.6, 5, Vector3(0, 2.3, 0))
			plate(n, "SUBJECT 11", Vector3(0, 2.72, 1.26), .11)
			hub(n, ["beast", 0], Vector3(0, .11, 0))
		"pencrate":
			for y in [.08, 1.92]: B(n, "slate", Vector3(1.7, .12, 1.7), Vector3(0, y, 0))
			for x in [-1, 1]:
				for z in [-1, 1]: B(n, "hazard", Vector3(.13, 1.8, .13), Vector3(x * .79, 1, z * .79))
				B(n, "park", Vector3(.05, 1.75, 1.5), Vector3(x * .8, 1, 0))
				for i in 4: B(n, "park", Vector3(.05, 1.6, .06), Vector3(x * .83, 1, -.55 + i * .37))
				W(n, "satin", .022, [Vector3(x * .84, 1.6, -.25), Vector3(x * .92, 1.66, -.2), Vector3(x * .92, 1.66, .2), Vector3(x * .84, 1.6, .25)])
			B(n, "park", Vector3(1.5, 1.75, .05), Vector3(0, 1, -.8))
			bars(n, Vector3(-.66, .14, .8), Vector3(.66, .14, .8), 1.72, 9, "satin", .022)
			for y in [.65, 1.3]: rail(n, Vector3(-.7, y, .8), Vector3(.7, y, .8), .05)
			plate(n, "LIVE CARGO", Vector3(0, 1.92, .86), .085)
			for i in 6: B(n, "burl", Vector3(.6, .006, .012), Vector3(-.3 + i * .12, .15, .2 - .1 * (i % 4)), Vector3(0, i * 1.3, 0))
			lamp(n, Color(1, .3, .15), .8, 2.2, Vector3(0, 1.7, .2))
			hub(n, ["beast", 3], Vector3(0, .15, -.05))
		"penhang":
			C(n, "park", .5, .07, Vector3())
			B(n, "scrap", Vector3(.12, 3.1, .12), Vector3(-.62, 1.55, 0))
			B(n, "scrap", Vector3(.9, .1, .1), Vector3(-.22, 3.05, 0))
			L(n, "scrap", .035, Vector3(-.6, 2.45, 0), Vector3(-.1, 3.0, 0))
			var h := hub(n, ["swing", .9, .07], Vector3(.1, 3.0, 0))
			for i in 4: R(h, "satin", .035, .009, Vector3(0, -.05 - i * .06, 0), Vector3(0, PI / 2 * (i % 2), 0), 14)
			V(h, "scrap", [[-.32, .05], [-.42, .42], [-.45, .42], [-.45, 0]])
			C(h, "scrap", .45, .05, Vector3(0, -2.02, 0))
			for i in 12:
				var a := i * TAU / 12
				W(h, "scrap", .014, [Vector3(cos(a) * .4, -.42, sin(a) * .4), Vector3(cos(a) * .52, -1.1, sin(a) * .52), Vector3(cos(a) * .43, -1.98, sin(a) * .43)], 8, 14)
			for y in [-.85, -1.5]: R(h, "scrap", .505 if y > -1 else .485, .014, Vector3(0, y, 0), Vector3(PI / 2, 0, 0))
			hub(h, ["beast", 4], Vector3(0, -1.96, 0))
		"penpost":
			V(n, "park", [[0, .3], [.08, .3], [.12, .2], [.12, 0]], Vector3(0, 0, -.65))
			C(n, "scrap", .07, .9, Vector3(0, .1, -.65))
			R(n, "satin", .1, .022, Vector3(0, .82, -.56), Vector3(.3, 0, 0))
			for s in [-1, 1]:
				var way := func(t: float) -> Vector3: return Vector3(s * .06 + s * .34 * sin(t * PI), .8 + .3 * t - .42 * sin(t * PI), -.55 + .5 * t)
				for i in 20:
					var t := i / 19.0
					var u: Vector3 = (way.call(t + .01) - way.call(t - .01)).normalized()
					var v := u.cross(Vector3(.3, 1, .2)).normalized().rotated(u, PI / 2 * (i % 2))
					R(n, "satin", .034, .009, way.call(t), Basis(u, v.cross(u), v).get_euler(), 12)
			paint(n, 13, Vector2(1.9, 1.9), Color(.3, .27, .24), Vector3(0, .033, 0))
			paint(n, 22, Vector2(1.5, 1.2), Color.WHITE, Vector3(.1, .036, .3))
			hub(n, ["beast", 5], Vector3(0, .02, .05))
		"pentable":
			for x in [-1, 1]:
				B(n, "satin", Vector3(.09, .72, .5), Vector3(x * .7, .36, 0))
				B(n, "park", Vector3(.3, .06, .8), Vector3(x * .7, .03, 0))
			S(n, "titan", [[-.5, 0], [.5, 0], [.5, .1], [.44, .06], [-.44, .06], [-.5, .1]], 2.5, Vector3(0, .74, 0), Vector3(), .012)
			paint(n, 22, Vector2(1.9, .7), Color.WHITE, Vector3(.1, .806, 0))
			for x in [-.75, -.2, .5]:
				W(n, "strapping", .024, [Vector3(x, .82, -.49), Vector3(x, 1.18, -.3), Vector3(x, 1.27, 0), Vector3(x, 1.18, .3), Vector3(x, .82, .49)])
				B(n, "satin", Vector3(.07, .02, .08), Vector3(x, 1.28, .02))
			L(n, "satin", .025, Vector3(-1.1, .8, -.62), Vector3(-1.1, 2.3, -.62))
			L(n, "satin", .02, Vector3(-1.1, 2.3, -.62), Vector3(-.3, 2.35, 0))
			V(n, "ceramic", [[2.2, 0], [2.2, .3], [2.27, .28], [2.38, .1], [2.38, 0]], Vector3(-.3, 0, 0))
			C(n, "l_white", .24, .01, Vector3(-.3, 2.195, 0))
			lamp(n, Color(1, .97, .9), 2.2, 4, Vector3(-.3, 2.05, 0))
			C(n, "satin", .17, .02, Vector3(1.05, .74, .72))
			L(n, "satin", .02, Vector3(1.05, 0, .72), Vector3(1.05, .74, .72))
			for i in 4: L(n, "satin", .006, Vector3(.95 + i * .06, .77, .62), Vector3(.93 + i * .06, .77, .8))
			W(n, "ivred", .012, [Vector3(.3, 1.1, .3), Vector3(.6, .75, .6), Vector3(.9, .15, .55), Vector3(1.0, .08, .4)])
			hub(n, ["beast", 6], Vector3(0, .82, 0))
		"penjar":
			B(n, "slate", Vector3(.62, .85, .62), Vector3(0, .42, 0))
			B(n, "park", Vector3(.7, .06, .7), Vector3(0, .87, 0))
			V(n, "satin", [[.9, .33], [.98, .33], [1.0, .29], [1.0, 0]])
			V(n, glass(Color(.9, .8, .3), .2), [[.99, .28], [1.72, .28], [1.8, .24]], Vector3(), Vector3(), 40)
			V(n, "satin", [[1.78, 0], [1.78, .26], [1.86, .27], [1.9, .2], [1.9, 0]])
			lamp(n, Color(1, .85, .35), 1.2, 2.5, Vector3(0, 1.6, 0))
			C(n, "l_amber", .24, .008, Vector3(0, 1.0, 0))
			plate(n, "No. 4", Vector3(0, .6, .315), .07)
			hub(n, ["beast", 7], Vector3(0, 1.03, 0))
		"pencryo":
			V(n, "ceramic", [[0, .82], [.2, .84], [.26, .76], [.26, 0]], Vector3(), Vector3(), 44)
			V(n, "ceramic", [[2.5, 0], [2.5, .76], [2.6, .84], [2.86, .8], [2.94, .5], [2.94, 0]], Vector3(), Vector3(), 44)
			B(n, "ceramic", Vector3(1.1, 2.5, .3), Vector3(0, 1.4, -.72))
			V(n, glass(Color(.65, .9, 1), .24), [[.25, .72], [2.52, .72]], Vector3(), Vector3(), 52)
			for i in 14:
				var a := i * 1.7
				M(n, glass(Color(.85, .96, 1), .55), .12 + .05 * (i % 3), Vector3(cos(a) * .62, .3 + .06 * (i % 2), sin(a) * .62), Vector3(1.2, .5 + .3 * (i % 3), 1.2), .9, i, 16)
				if i < 8: S(n, glass(Color(.85, .96, 1), .5), [[-.03, 0], [.03, 0], [0, -.18 - .06 * (i % 3)]], .03, Vector3(cos(a) * .78, 2.52, sin(a) * .78), Vector3(0, a, 0), .008)
			R(n, "l_cyan", .75, .013, Vector3(0, .28, 0), Vector3(PI / 2, 0, 0), 44)
			screen(n, 4, Vector2(.3, .16), Color(.4, .85, 1), Vector3(0, .12, .845), Vector3(-.05, 0, 0))
			lamp(n, Color(.55, .85, 1), 2.2, 4.5, Vector3(0, 2.3, 0))
			W(n, "polymer", .05, [Vector3(.5, 2.8, -.3), Vector3(.85, 2.9, -.5), Vector3(1.0, 1.6, -.6), Vector3(.9, .05, -.6)])
			hub(n, ["beast", 8], Vector3(0, .28, 0))
		"penbroke":
			V(n, "graphite", [[0, .98], [.12, 1.02], [.34, .96], [.42, .82], [.42, 0]], Vector3(), Vector3(), 48)
			V(n, "graphite", [[2.7, 0], [2.7, .82], [2.78, .95], [2.98, .95], [3.08, .6], [3.08, 0]], Vector3(), Vector3(), 48)
			for i in 6:
				var a := i * TAU / 6 + PI / 6
				if i == 1: W(n, "satin", .028, [Vector3(cos(a) * .88, .3, sin(a) * .88), Vector3(cos(a) * 1.2, 1.0, sin(a) * 1.25), Vector3(cos(a) * 1.35, 1.35, sin(a) * 1.4)])
				else: L(n, "satin", .028, Vector3(cos(a) * .88, .3, sin(a) * .88), Vector3(cos(a) * .88, 2.75, sin(a) * .88))
			for i in 22:
				var a := i * TAU / 22; var t := .25 + .75 * absf(sin(i * 2.3)) + (.8 if sin(a) < -.3 else 0.0)
				S(n, glass(Color(.4, 1, .7), .28), [[-.13, 0], [.13, 0], [.02 + .08 * sin(i * 3), t]], .014, Vector3(cos(a) * .8, .41, sin(a) * .8), Vector3(0, -a, 0), .004)
			for i in 16:
				var a := .5 + 2.2 * fposmod(sin(i * 12.9) * 43.7, 1.0); var r := 1.05 + .8 * fposmod(sin(i * 4.1) * 91.7, 1.0)
				S(n, glass(Color(.4, 1, .7), .4), [[-.07, 0], [.06, .02], [.0, .13]], .012, Vector3(cos(a) * r, .02, sin(a) * r), Vector3(PI / 2, a * 3, 0), .003)
			paint(n, 15, Vector2(3.4, 3.4), Color.WHITE, Vector3(.1, .034, .7))
			lamp(hub(n, ["blink", 2.3, .2]), Color(1, .15, .08), 2.0, 4.5, Vector3(0, 2.5, .3))
			C(n, "l_red", .07, .03, Vector3(0, 2.9, .95), Vector3(PI / 2, 0, 0))
			screen(n, 2, Vector2(.34, .2), Color(1, .4, .3), Vector3(0, .7, 1.0), Vector3(-.3, 0, 0))
			paint(n, 9, Vector2(.9, 2.2), Color.WHITE, Vector3(.3, .037, 1.9))
		"pencart":
			for x in [-1, 1]:
				for z in [-1, 1]:
					C(n, "polymer", .09, .05, Vector3(x * .32, .09, z * .55 - .02), Vector3(0, 0, PI / 2))
			B(n, "park", Vector3(.8, .06, 1.3), Vector3(0, .24, 0))
			for x in [-1, 1]:
				bars(n, Vector3(x * .36, .27, -.58), Vector3(x * .36, .27, .58), .86, 10, "satin", .009)
			for z in [-1, 1]: bars(n, Vector3(-.36, .27, z * .6), Vector3(.36, .27, z * .6), .86, 7, "satin", .009)
			B(n, "park", Vector3(.8, .04, 1.3), Vector3(0, 1.15, 0))
			W(n, "satin", .02, [Vector3(-.33, 1.15, -.62), Vector3(-.33, 1.3, -.85), Vector3(.33, 1.3, -.85), Vector3(.33, 1.15, -.62)])
			B(n, "canvas", Vector3(.5, .02, .7), Vector3(.12, 1.18, .25), Vector3(0, .2, 0))
			hub(n, ["beast", 9], Vector3(0, .28, 0))
		"reader":
			S(n, "graphite", [[0, -.2], [.09, -.18], [.07, .2], [0, .22]], .24, Vector3(0, 1.3, 0), Vector3(), .015)
			B(n, "ink", Vector3(.018, .3, .03), Vector3(.075, 1.3, .085))
			screen(n, 1, Vector2(.11, .1), Color(1, .72, .2), Vector3(-.03, 1.38, .083), Vector3(-.05, 0, 0))
			B(hub(n, ["led", 0], Vector3(-.03, 1.24, .095)), "l_red", Vector3(.1, .025, .012), Vector3())
			W(n, "polymer", .012, [Vector3(0, 1.1, .04), Vector3(.01, .7, .03), Vector3(0, .02, .02)])
		"kiosk":
			B(n, "park", Vector3(.42, .06, .36), Vector3(0, .03, 0))
			S(n, "slate", [[-.12, 0], [.12, 0], [.09, 1.0], [-.09, 1.0]], .24, Vector3(), Vector3(), .02)
			S(n, "graphite", [[-.14, .98], [.2, .98], [.02, 1.26], [-.14, 1.26]], .34, Vector3(), Vector3(), .02)
			screen(n, 1, Vector2(.2, .13), Color(1, .72, .2), Vector3(-.04, 1.15, .118), Vector3(-.99, 0, 0))
			B(n, "ink", Vector3(.02, .02, .22), Vector3(.12, 1.13, .13), Vector3(.57, 0, 0))
			B(hub(n, ["led", 0], Vector3(-.04, .9, .115)), "l_red", Vector3(.13, .03, .012), Vector3())
		"cardrack":
			B(n, "burl", Vector3(.62, .72, .03), Vector3(0, 1.45, .015))
			T(n, "SIGN OUT", .05, "gilt", Vector3(0, 1.76, .034))
			for i in 8:
				var p := Vector3(-.21 + (i % 4) * .14, 1.62 - (i / 4) * .3, .04)
				O(n, "gilt", .011, p, Vector3.ONE, 10)
				if i in [1, 3, 6]: continue
				B(n, "paper", Vector3(.085, .13, .006), p - Vector3(0, .09, -.006), Vector3(0, 0, .06 * sin(i * 3)))
				B(n, ["crimson", "teal", "cylgreen", "alert", "slate"][i % 5], Vector3(.086, .03, .008), p - Vector3(0, .05, -.006), Vector3(0, 0, .06 * sin(i * 3)))
