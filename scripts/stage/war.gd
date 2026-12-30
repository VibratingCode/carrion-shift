extends Lore
## A front line that moved through here twice.
static func shell_(n: Node3D, p: Vector3, h := .7, r := .075, rot := Vector3()) -> void:
	V(n, "olivedrab", [[0, 0], [0, r * .9], [.02, r], [h * .55, r], [h * .8, r * .66], [h * .93, r * .25], [h, 0]], p, rot, 24)
	V(n, "brasslink", [[h * .1, r * 1.01], [h * .1, r * 1.06], [h * .16, r * 1.06], [h * .16, r * 1.01]], p, rot, 24)
static func wall_(n: Node3D, w: float, rows: int, z := 0.0, y0 := 0.0) -> void:
	for j in rows:
		for i in int(w / .42):
			M(n, "canvas", .24, Vector3(-w / 2 + .22 + i * .42 + .1 * (j % 2), y0 + .1 + j * .17, z), Vector3(1.0, .42, .62), .25, i + j * 9, 22)
static func build(n: Node3D, id: String) -> void:
	match id:
		"war_howitzer":
			for x: int in [-1, 1]:
				tyre(n, Vector3(x * .75, .45, 0), .45, .18, "olivedrab")
				L(n, "olivedrab", .06, Vector3(x * .15, .5, -.2), Vector3(x * .7, .08, -1.7))
				B(n, "olivedrab", Vector3(.3, .3, .05), Vector3(x * .7, .12, -1.72))
				B(n, "olivedrab", Vector3(.62, .85, .03), Vector3(x * .42, .95, .3), Vector3(-.18, 0, 0))
			L(n, "cast", .06, Vector3(-.75, .45, 0), Vector3(.75, .45, 0))
			var h := Node3D.new()
			h.position = Vector3(0, .85, 0)
			h.rotation.x = -.35
			n.add_child(h)
			C(h, "olivedrab", .1, 2.4, Vector3(0, 0, -.5), Vector3(PI / 2, 0, 0))
			C(h, "olivedrab", .07, 1.3, Vector3(0, .17, -.4), Vector3(PI / 2, 0, 0))
			C(h, "cast", .14, .3, Vector3(0, 0, 1.8), Vector3(PI / 2, 0, 0))
			C(h, "_void", .06, .01, Vector3(0, 0, 2.1), Vector3(PI / 2, 0, 0))
			B(h, "cast", Vector3(.3, .3, .35), Vector3(0, 0, -.6))
			hoop(n, "satin", .12, .012, Vector3(-.32, .9, -.25))
			for i in 3:
				shell_(n, Vector3(1.15, .08, -.6 - i * .17), .6, .07, Vector3(0, 0, 0))
		"war_trench":
			for i in 7:
				B(n, wood(.13), Vector3(1.9, .2, .05), Vector3(0, .12 + i * .21, -.32 + .012 * sin(i * 3.0)))
			for x: float in [-.85, 0, .85]:
				L(n, wood(.1), .055, Vector3(x, 0, -.24), Vector3(x, 1.65, -.27))
			wall_(n, 1.9, 2, -.4, 1.48)
			B(n, wood(.12), Vector3(1.8, .06, .35), Vector3(0, .32, .0))
			for x: int in [-1, 1]:
				B(n, wood(.1), Vector3(.06, .3, .3), Vector3(x * .7, .15, 0))
			for i in 6:
				B(n, wood(.12), Vector3(.24, .03, .5), Vector3(-.75 + i * .3, .03, .45))
			L(n, wood(.12), .012, Vector3(.5, .35, .05), Vector3(.62, 1.35, -.15))
			S(n, "cast", [[-.09, 0], [.09, 0], [.08, .2], [0, .27], [-.08, .2]], .015, Vector3(.62, 1.33, -.15), Vector3(0, PI / 2, 0), .003)
			V(n, "olivedrab", [[0, .15], [.03, .14], [.09, .11], [.13, .05], [.14, 0]], Vector3(-.5, .35, 0))
			C(n, "tin", .045, .1, Vector3(-.1, .35, .02))
			B(n, "ivory", Vector3(.12, .003, .17), Vector3(.15, .352, .05), Vector3(0, .4, 0))
		"war_wire":
			for x: int in [-1, 0, 1]:
				L(n, wood(.1), .04, Vector3(x * .85 - .25, 0, -.3), Vector3(x * .85 + .1, 1.05, .3))
				L(n, wood(.1), .04, Vector3(x * .85 - .25, 0, .3), Vector3(x * .85 + .1, 1.05, -.3))
			L(n, wood(.1), .035, Vector3(-1.05, .52, 0), Vector3(1.0, .52, 0))
			var p := []
			for i in 90:
				var a := i * .55
				p.append(Vector3(-1.0 + i * .0225, .55 + cos(a) * .42, sin(a) * .42))
			W(n, "scrap", .006, p, 5, 360)
			for i in 44:
				var q: Vector3 = p[i * 2]
				L(n, "satin", .003, q - Vector3(.03, .02, .0), q + Vector3(.03, .02, .0))
			S(n, "ranger", [[-.12, -.2], [.1, -.16], [.14, .1], [.02, .2], [-.1, .12]], .008, Vector3(.3, .85, .28), Vector3(.2, .6, .3), .002)
		"war_mines":
			B(n, wood(.17), Vector3(.05, .95, .05), Vector3(0, .47, -.35))
			S(n, "scrub", [[-.28, -.2], [.28, -.2], [.28, .2], [-.28, .2]], .02, Vector3(0, 1.0, -.32), Vector3(0, PI / 2, .1), .004)
			T(n, "MINES", .15, "medred", Vector3(0, .96, -.305), Vector3(0, 0, .1))
			for i in 5:
				var q := Vector3(cos(i * 1.9) * .55, .0, .15 + sin(i * 1.9) * .4)
				V(n, "olivedrab", [[0, .15], [.05, .16], [.07, .14], [.08, .06], [.1, .06], [.1, 0]], q, Vector3(), 28)
				C(n, "medred", .022, .02, q + Vector3(0, .1, 0), Vector3(), 12)
				for k in 6:
					M(n, bark_(), .05, q + Vector3(cos(k) * .17, .01, sin(k) * .17), Vector3(1.2, .6, 1), .9, k + i, 14)
			W(n, "polymer", .004, [Vector3(.55, .08, .15), Vector3(.2, .05, .2), Vector3(-.2, .1, .5), Vector3(-.5, .05, .4)], 4, 20)
		"war_ammo":
			var c := box_(n, Vector3(-.2, 0, 0), Vector3(1.1, .4, .5), .15)
			box_(n, Vector3(-.15, .42, -.02), Vector3(1.0, .36, .45), .17, .08)
			box_(n, Vector3(.72, 0, .15), Vector3(.42, .38, .7), .14, .2)
			T(c, "105 MM  HE", .11, "ink", Vector3(0, .2, .265))
			for i in 4:
				shell_(n, Vector3(.55 + (i % 2) * .16, .42, -.05 + (i / 2) * .17), .5, .06)
			for x: int in [-1, 1]:
				W(n, "cord", .014, [Vector3(-.2 + x * .58, .3, -.12), Vector3(-.2 + x * .66, .18, 0), Vector3(-.2 + x * .58, .3, .12)])
			L(n, "cast", .014, Vector3(.1, .03, .55), Vector3(.75, .05, .62))
		"war_radio":
			table(n, wood(.13), 1.2, .6, .75, "drab")
			S(n, "olivedrab", [[-.22, 0], [.22, 0], [.22, .42], [-.22, .42]], .7, Vector3(-.12, .75, -.03), Vector3(), .02)
			for i in 3:
				C(n, "ink", .055, .03, Vector3(-.35 + i * .17, .87, .19), Vector3(PI / 2, 0, 0))
				B(n, "ivory", Vector3(.006, .04, .004), Vector3(-.35 + i * .17, .89, .223), Vector3(0, 0, i * .8))
			screen(n, 4, Vector2(.26, .12), Color(1, .7, .2), Vector3(-.27, 1.05, .196))
			for i in 6:
				O(n, ["l_red", "l_green"][i % 2], .009, Vector3(.05 + i * .025, 1.05, .195), Vector3.ONE, 8)
			for i in 7:
				B(n, "ink", Vector3(.2, .01, .006), Vector3(.1, .84 + i * .02, .194))
			L(n, "satin", .006, Vector3(.18, 1.17, -.1), Vector3(.25, 2.4, -.15))
			W(n, "ink", .012, [Vector3(.32, .79, .1), Vector3(.35, .85, .1), Vector3(.48, .85, .12), Vector3(.51, .79, .12)])
			W(n, "polymer", .005, [Vector3(.32, .78, .1), Vector3(.42, .78, .22), Vector3(.2, .77, .24), Vector3(.1, .82, .2)])
			chair(n, Vector3(0, 0, .75), PI, "drab")
		"war_tankwreck":
			for x: int in [-1, 1]:
				S(n, "scrap", [[-1.5, .3], [-1.2, .08], [1.2, .08], [1.55, .35], [1.35, .62], [-1.35, .62]], .34, Vector3(x * .78, 0, 0), Vector3(), .04)
				for i in 6:
					C(n, "soot", .23, .37, Vector3(x * .78 - .185, .3, -1.1 + i * .44), Vector3(0, 0, -PI / 2), 24)
				for i in 16:
					B(n, "soot", Vector3(.38, .03, .1), Vector3(x * .78, .64, -1.3 + i * .175))
			S(n, "soot", [[-1.4, .45], [1.45, .5], [1.2, .95], [-1.3, .95]], 1.3, Vector3(), Vector3(), .04)
			S(n, "scrap", [[-.7, 0], [.55, 0], [.4, .42], [-.55, .42]], 1.15, Vector3(.05, .98, -.1), Vector3(.0, .4, .12), .05)
			C(n, "soot", .075, 1.7, Vector3(.35, 1.15, .45), Vector3(PI / 2 + .2, .4, 0))
			hoop(n, "scrap", .22, .025, Vector3(-.1, 1.46, -.25))
			C(n, "_void", .21, .01, Vector3(-.1, 1.44, -.25))
			for i in 5:
				S(n, "scrap", [[-.1, -.06], [.12, -.03], [.03, .11]], .02, Vector3(cos(i * 1.7) * 1.3, .04, sin(i * 1.7) * 1.6), Vector3(.2 * i, i, 0), .003)
			fire(n, Vector3(-.1, 1.35, -.25), .7)
		"war_cots":
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					L(n, wood(.16), .018, Vector3(x * .5 - .28, 0, z * .7), Vector3(x * .5 + .26, .42, z * .7 + .12))
					L(n, wood(.16), .018, Vector3(x * .5 + .28, 0, z * .7), Vector3(x * .5 - .26, .42, z * .7 + .12))
				for e: int in [-1, 1]:
					L(n, wood(.18), .022, Vector3(x * .5 + e * .3, .42, -.95), Vector3(x * .5 + e * .3, .42, .95))
				sheet_(n, "ranger", .6, 1.9, func(u: float, _v: float) -> float: return .41 - .04 * cos(u * 5.0) + .001, Vector3(x * .5, 0, 0), Vector3(), 20)
			covered(n, "medcloth", Vector3(-.5, .4, 0), .28, .1)
			stain(n, Color(.2, .01, .01), .12, Vector3(-.45, .6, -.3), Vector3(1, 1, 1.2))
			M(n, "bedroll", .2, Vector3(.5, .47, -.65), Vector3(1.2, .5, .7), .4)
			B(n, "olivedrab", Vector3(.32, .28, .2), Vector3(.5, .14, 1.12))
			W(n, "ivclear", .004, [Vector3(-.88, 1.3, .1), Vector3(-.8, .9, .1), Vector3(-.7, .52, .05)])
			L(n, "satin", .012, Vector3(-.92, 0, .1), Vector3(-.92, 1.45, .1))
			M(n, "ivred", .07, Vector3(-.88, 1.35, .1), Vector3(.8, 1.3, .4), .1)
		"war_flag":
			L(n, wood(.13), .035, Vector3(.0, 0, 0), Vector3(.25, 2.5, 0))
			sheet_(n, "scarfred", 1.2, .8, func(x: float, z: float) -> float: return .07 * sin(x * 7 + z * 3) * (x + .6), Vector3(.82, 2.0, 0), Vector3(PI / 2, 0, -.1), 40)
			for i in 3:
				C(n, "soot", .05 + .02 * i, .006, Vector3(.6 + i * .24, 1.9 + .12 * sin(i * 3.0), .05), Vector3(PI / 2, 0, 0), 14)
			for i in 12:
				M(n, stone(.22), .12 + .03 * (i % 3), Vector3(cos(i * 2.0) * (.12 + .035 * i), .07, sin(i * 2.0) * (.12 + .03 * i)), Vector3(1.2, .8, 1), .9, i, 18)
			V(n, "olivedrab", [[0, .15], [.03, .14], [.09, .11], [.13, .05], [.14, 0]], Vector3(-.42, .15, .3), Vector3(.5, 0, .3))
			L(n, "gun", .014, Vector3(-.35, .1, -.35), Vector3(-.1, 1.05, -.05))
			B(n, "burl", Vector3(.045, .35, .07), Vector3(-.16, .85, -.12), Vector3(.3, 0, -.25))
		"war_crosses":
			for i in 6:
				var q := Vector3(-.7 + (i % 3) * .7, 0, -.35 + (i / 3) * .75)
				B(n, "ivory", Vector3(.08, .8, .05), q + Vector3(0, .4, 0), Vector3(0, 0, .06 * sin(i * 5.0)))
				B(n, "ivory", Vector3(.42, .08, .05), q + Vector3(0, .58, 0), Vector3(0, 0, .06 * sin(i * 5.0)))
				M(n, bark_(), .28, q + Vector3(0, -.03, .25), Vector3(.8, .35, 1.4), .7, i, 24)
				T(n, ["UNKNOWN", "UNKNOWN", "KNOWN", "UNKNOWN", "UNKNOWN", "SOON"][i], .045, "ink", q + Vector3(0, .58, .03), Vector3(0, 0, .06 * sin(i * 5.0)))
				if i % 2 == 0:
					V(n, "olivedrab", [[0, .13], [.03, .125], [.08, .1], [.115, .045], [.12, 0]], q + Vector3(0, .76, 0), Vector3(.1, 0, .2))
		"war_bunker":
			S(n, stone(.3), [[-.75, 0], [.75, 0], [.55, .62], [-.6, .62]], 2.0, Vector3(), Vector3(), .06)
			S(n, stone(.33), [[-.72, 0], [.62, 0], [.45, .35], [-.6, .4]], 2.1, Vector3(0, .84, 0), Vector3(), .08)
			B(n, "_void", Vector3(1.8, .22, 1.0), Vector3(0, .72, 0))
			for x: float in [-.95, 0, .95]:
				B(n, stone(.29), Vector3(.14, .24, .9), Vector3(x, .73, -.02))
			C(n, "gun", .025, .9, Vector3(-.45, .72, .3), Vector3(PI / 2, 0, 0))
			C(n, "gun", .042, .45, Vector3(-.45, .72, .3), Vector3(PI / 2, 0, 0))
			wall_(n, 2.0, 1, -.1, 1.22)
			for i in 7:
				C(n, "_void", .025 + .008 * (i % 3), .012, Vector3(-.8 + i * .26, .3 + .12 * sin(i * 2.7), .655 - .03 * sin(i * 2.7)), Vector3(PI / 2 - .3, 0, 0), 12)
			B(n, "cast", Vector3(.7, .85, .05), Vector3(0, .45, -.78), Vector3(.18, 0, 0))
			C(n, "satin", .06, .04, Vector3(.2, .5, -.81), Vector3(-PI / 2, 0, 0))
		"war_sandpost":
			for i in 9:
				var a := PI * .1 + i * PI * .8 / 8
				for j in 5:
					M(n, "canvas", .22, Vector3(cos(a + (j % 2) * .17) * .82, .09 + j * .165, sin(a + (j % 2) * .17) * .82), Vector3(1, .42, .62), .25, i * 5 + j, 20)
			for i in 3:
				var a := i * TAU / 3 + .5
				L(n, "cast", .02, Vector3(cos(a) * .4, 0, sin(a) * .4), Vector3(0, .75, .1))
			B(n, "gun", Vector3(.1, .14, .5), Vector3(0, .88, .15))
			C(n, "gun", .055, .5, Vector3(0, .88, .4), Vector3(PI / 2, 0, 0))
			C(n, "gun", .02, .7, Vector3(0, .88, .4), Vector3(PI / 2, 0, 0))
			B(n, "olivedrab", Vector3(.16, .2, .28), Vector3(-.18, .84, .12))
			for i in 9:
				L(n, "brasslink", .008, Vector3(-.1 + i * .012, .97 - .003 * i * i, .08), Vector3(-.1 + i * .012, .97 - .003 * i * i, .16))
			for i in 22:
				C(n, "brassy", .008, .045, Vector3(.25 + .28 * sin(i * 4.1), .008, .1 + .28 * cos(i * 2.7)), Vector3(PI / 2, i, 0), 8)
static func bark_() -> Material: return K(Color(.1, .075, .05), .98)
