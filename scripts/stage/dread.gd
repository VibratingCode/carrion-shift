extends Stage
## Things nobody should have made.
static func skull(n: Node3D, p: Vector3, s := 1.0, yaw := 0.0, tilt := 0.0) -> void:
	var h := Node3D.new()
	h.position = p
	h.rotation = Vector3(tilt, yaw, 0)
	h.scale = Vector3.ONE * s
	n.add_child(h)
	O(h, "tooth", .085, Vector3(0, .05, -.01), Vector3(.82, .9, 1.05))
	O(h, "tooth", .05, Vector3(0, -.02, .05), Vector3(.9, .9, .9))
	for x in [-1, 1]:
		O(h, "ink", .024, Vector3(x * .034, .035, .072), Vector3(1, 1, .6), 14)
		O(h, "tooth", .022, Vector3(x * .055, .0, .055), Vector3(1, .6, 1), 12)
	O(h, "ink", .012, Vector3(0, .003, .09), Vector3(.8, 1.3, .6), 10)
	for i in 6:
		B(h, "tooth", Vector3(.011, .018, .01), Vector3(-.03 + i * .012, -.045, .085 - .004 * absf(i - 2.5)))
static func bone(n: Node3D, a: Vector3, b: Vector3, r := .018) -> void:
	L(n, "tooth", r, a, b)
	for q: Vector3 in [a, b]:
		O(n, "tooth", r * 1.7, q, Vector3(1.1, .9, 1), 12)
static func candle(n: Node3D, p: Vector3, h := .14) -> void:
	V(n, "tooth", [[0, .03], [h * .9, .022], [h, .014], [h, 0]], p, Vector3(), 14)
	W(n, "tooth", .006, [p + Vector3(.022, h * .9, 0), p + Vector3(.027, h * .5, .004)])
	var f := hub(n, ["flicker", 9 + p.x * 20, p.z * 9], p + Vector3(0, h, 0))
	V(f, "l_amber", [[0, 0], [.012, .009], [.05, 0]], Vector3(), Vector3(), 10)
static func build(n: Node3D, id: String) -> void:
	match id:
		"altar":
			var q := stone(.2)
			B(n, q, Vector3(1.9, .12, .95), Vector3(0, .06, 0))
			B(n, q, Vector3(1.4, .65, .6), Vector3(0, .42, 0))
			B(n, stone(.24), Vector3(1.75, .13, .85), Vector3(0, .8, 0))
			paint(n, 12, Vector2(.7, .7), Color.WHITE, Vector3(0, .868, 0), false, 1.0)
			for x in [-1, 1]:
				for i in 3:
					candle(n, Vector3(x * (.62 + .09 * (i % 2)), .865, -.25 + i * .2), .1 + .05 * i)
			for x in [-.5, .5]:
				skull(n, Vector3(x, .4, .32), 1.1, .2 * x)
			paint(n, 22, Vector2(1.44, 0.90), Color.WHITE, Vector3(.1, .866, .05) + Vector3(0, 0.020, 0))
			for i in 5:
				W(n, "ivred", .012 + .006 * (i % 2), [Vector3(-.4 + i * .2, .866, .4), Vector3(-.4 + i * .2, .84, .435), Vector3(-.4 + i * .21, .6 - .05 * i, .43)])
			S(n, "sawsteel", [[-.02, 0], [.2, 0], [.24, .015], [-.02, .04]], .008, Vector3(.3, .88, .1), Vector3(0, .7, PI / 2), .002)
			lamp(n, Color(1, .4, .15), 1.7, 4, Vector3(0, 1.3, .2))
		"ribs":
			for i in 5:
				for x in [-1, 1]:
					W(n, "tooth", func(t: float) -> float: return .075 * (1 - .7 * t) + .01, [Vector3(x * .75, -.1, -.8 + i * .4), Vector3(x * (1.0 - .04 * absf(i - 2)), .8, -.8 + i * .4), Vector3(x * .75, 1.7, -.75 + i * .4), Vector3(x * .2, 2.25 - .06 * absf(i - 2), -.7 + i * .38)], 14, 40)
					M(n, "sinew", .14, Vector3(x * .76, .02, -.8 + i * .4), Vector3(1.4, .6, 1.2), .6, i)
			for i in 11:
				M(n, "tooth", .1, Vector3(0, 2.3 - .02 * absf(i - 5), -1.0 + i * .2), Vector3(1.2, .8, .8), .4, i, 24)
				for x in [-1, 1]:
					W(n, "tooth", func(t: float) -> float: return .03 * (1 - t) + .004, [Vector3(0, 2.32, -1.0 + i * .2), Vector3(x * .1, 2.42, -1.0 + i * .2), Vector3(x * .22, 2.44, -.97 + i * .2)], 8, 12)
			for i in 6:
				W(n, "sinew", .014, [Vector3(-.8 + .1 * i, 1.9 - .06 * i, -.6 + i * .2), Vector3(-.2, 1.6, -.5 + i * .2), Vector3(.7, 1.8, -.7 + i * .22)])
		"cocoon":
			for i in 5:
				var a := i * 1.3
				W(n, "medcloth", .012, [Vector3(cos(a) * .25, 1.7, sin(a) * .25), Vector3(cos(a) * .2, 2.1, sin(a) * .2), Vector3(cos(a) * .5, 2.6, sin(a) * .5)])
				W(n, "medcloth", .012, [Vector3(cos(a) * .3, .4, sin(a) * .3), Vector3(cos(a) * .4, .15, sin(a) * .4), Vector3(cos(a) * .65, 0, sin(a) * .65)])
			var h := hub(n, ["beat", 1.4, .05], Vector3(0, 1.05, 0))
			M(h, "gut", .42, Vector3(), Vector3(.95, 1.75, .95), .35, 12, 64)
			for i in 14:
				var a := i * 2.4
				var y := -.6 + i * .09
				var r := .43 * sqrt(1 - pow(y / .78, 2))
				W(h, "medcloth", .009, [Vector3(cos(a) * r, y, sin(a) * r), Vector3(cos(a + .5) * r * 1.02, y + .1, sin(a + .5) * r * 1.02), Vector3(cos(a + 1.1) * r, y + .06, sin(a + 1.1) * r)])
			O(h, "belly", .09, Vector3(.03, .33, .33), Vector3(.8, 1.1, .5))
			W(h, "belly", .03, [Vector3(-.1, -.1, .39), Vector3(.02, 0, .43), Vector3(.12, .06, .38)])
			paint(n, 22, Vector2(1.7, 1.7), Color.WHITE, Vector3(0, .034, 0))
		"eggs":
			paint(n, 22, Vector2(2.0, 2.0), Color.WHITE, Vector3(0, .034, 0))
			for i in 9:
				var a := i * 2.4
				var r := .16 * sqrt(i)
				var s := .8 + .35 * sin(i * 5)
				var h := hub(n, ["beat", 1.0 + .13 * i, .04], Vector3(cos(a) * r, .1, sin(a) * r), Vector3(.25 * sin(a), 0, -.25 * cos(a)))
				M(h, "gut", .16 * s, Vector3(0, .17 * s, 0), Vector3(1, 1.45, 1), .15, i, 36)
				for k in 4:
					var b := k * TAU / 4 + i
					W(h, "flesh", .012, [Vector3(cos(b) * .02, .4 * s, sin(b) * .02), Vector3(cos(b) * .1 * s, .33 * s, sin(b) * .1 * s), Vector3(cos(b) * .16 * s, .17 * s, sin(b) * .16 * s)])
			lamp(n, Color(1, .35, .2), 1.0, 2.5, Vector3(0, .6, 0))
		"skulls":
			for i in 22:
				var ring := 0 if i < 10 else 1 if i < 16 else 2 if i < 20 else 3
				var a := i * 2.4
				var r: float = [.4, .27, .14, 0][ring]
				skull(n, Vector3(cos(a) * r, .06 + ring * .13, sin(a) * r), 1.15, PI / 2 - a + .4 * sin(i), .3 * cos(i * 3))
		"stakes":
			for i in 7:
				var x := -.75 + i * .25
				var z := .12 * sin(i * 2.7)
				V(n, "burl", [[0, .05], [1.15 + .15 * sin(i * 3), .045], [1.45 + .15 * sin(i * 3), .004], [1.46 + .15 * sin(i * 3), 0]], Vector3(x, 0, z), Vector3(.45, 0, .1 * sin(i * 5)), 9)
				W(n, "ivred", .02, [Vector3(x, 1.2, z + .55), Vector3(x + .02, .9, z + .46), Vector3(x + .01, .6, z + .34)])
			L(n, "burl", .05, Vector3(-.95, .55, .24), Vector3(.95, .55, .24))
			O(n, "belly", .055, Vector3(.02, 1.2, .62), Vector3(.9, 1.3, .5))
			for i in 4:
				W(n, "belly", .011, [Vector3(-.03 + i * .022, 1.25, .63), Vector3(-.035 + i * .025, 1.32, .66), Vector3(-.03 + i * .023, 1.33, .72)])
			W(n, "belly", .03, [Vector3(.02, 1.14, .6), Vector3(.03, 1.0, .62), Vector3(.05, .9, .6)])
			O(n, "ivred", .034, Vector3(.05, .89, .6))
		"cage":
			for x in [-1, 1]:
				for z in [-1, 1]:
					B(n, "scrap", Vector3(.06, 1.9, .06), Vector3(x * .55, .95, z * .55))
			for y in [.04, .95, 1.88]:
				for s in [-1, 1]:
					B(n, "scrap", Vector3(1.1, .05, .05), Vector3(0, y, s * .55)) if s < 0 or y != .95 else null
					B(n, "scrap", Vector3(.05, .05, 1.1), Vector3(s * .55, y, 0))
			for i in 8:
				var x := -.45 + i * .13
				L(n, "scrap", .014, Vector3(x, 0, -.55), Vector3(x, 1.9, -.55))
				for s in [-1, 1]:
					L(n, "scrap", .014, Vector3(s * .55, 0, x), Vector3(s * .55, 1.9, x))
			for i in 7:
				var x := -.42 + i * .14
				W(n, "scrap", .015, [Vector3(x, .02, .55), Vector3(x * (1.0 + .3 * absf(x)), .7, .62), Vector3(x * 1.55, 1.05, .85 - absf(x) * .3), Vector3(x * 1.15, 1.45, .62), Vector3(x, 1.88, .55)])
			B(n, "scrap", Vector3(1.1, .03, 1.1), Vector3(0, .02, 0))
			B(n, "scrap", Vector3(1.1, .03, 1.1), Vector3(0, 1.9, 0))
			paint(n, 22, Vector2(1.26, 1.36), Color.WHITE, Vector3(.05, .04, .1) + Vector3(0, 0.020, 0))
			bone(n, Vector3(-.3, .06, -.2), Vector3(-.05, .07, -.35))
			W(n, "satin", .012, [Vector3(.4, .05, -.4), Vector3(.2, .05, -.3), Vector3(.1, .05, -.1), Vector3(.25, .05, .05)])
		"candles":
			for i in 9:
				var a := i * 2.4
				candle(n, Vector3(cos(a), 0, sin(a)) * .1 * sqrt(i), .32 - .025 * i)
			V(n, K(Color(.75, .68, .52), .3), [[0, .3], [.012, .29], [.03, .2], [.03, 0]])
			lamp(n, Color(1, .6, .22), 1.7, 4, Vector3(0, .6, 0))
		"bodybag":
			M(n, K(Color(.03, .032, .036), .34), .3, Vector3(0, .15, .05), Vector3(1.05, .6, 2.9), .2, 6, 64)
			O(n, "polymer", .15, Vector3(0, .24, -.72), Vector3(1, .9, 1.1))
			M(n, "polymer", .16, Vector3(0, .24, .75), Vector3(1.1, .9, .8), .2)
			W(n, "satin", .009, [Vector3(.02, .37, -.82), Vector3(0, .345, -.3), Vector3(.02, .345, .3), Vector3(0, .33, .7)])
			for z in [-.45, .45]:
				for x in [-1, 1]:
					W(n, "strapping", .015, [Vector3(x * .29, .17, z - .1), Vector3(x * .37, .15, z), Vector3(x * .29, .17, z + .1)])
			W(n, "belly", .025, [Vector3(.05, .34, -.15), Vector3(.15, .38, -.12), Vector3(.28, .3, -.1), Vector3(.35, .08, -.05)])
			O(n, "belly", .035, Vector3(.37, .05, -.04), Vector3(1.4, .6, 1))
			B(n, "paper", Vector3(.08, .004, .12), Vector3(-.05, .365, .72), Vector3(0, .3, 0))
			paint(n, 22, Vector2(0.90, 1.08), Color.WHITE, Vector3(.35, .005, 0) + Vector3(0, 0.018, 0))
		"coffin":
			var o := [[-.95, -.2], [-.55, -.34], [.95, -.2], [.95, .2], [-.55, .34], [-.95, .2]]
			var w := K(Color(.17, .09, .05), .5)
			for i in 6:
				var a := Vector3(o[i][1], 0, o[i][0])
				var b := Vector3(o[(i + 1) % 6][1], 0, o[(i + 1) % 6][0])
				B(n, w, Vector3(a.distance_to(b) + .03, .4, .035), (a + b) / 2 + Vector3(0, .22, 0), Vector3(0, atan2(-(b - a).z, (b - a).x), 0))
			S(n, w, o, .035, Vector3(0, .03, 0), Vector3(0, 0, PI / 2), .006)
			S(n, "scarfred", o.map(func(q: Array) -> Array: return [q[0] * .93, q[1] * .9]), .05, Vector3(0, .07, 0), Vector3(0, 0, PI / 2), .02)
			S(n, w, o, .04, Vector3(.52, .3, .15), Vector3(0, .12, PI / 2 - .95), .008)
			paint(n, 11, Vector2(.5, .5), Color(.6, .45, .3), Vector3(0, .1, -.3))
			O(n, "medcloth", .13, Vector3(0, .13, -.68), Vector3(1.3, .5, .9))
			for x in [-1, 1]:
				C(n, "brassy", .02, .25, Vector3(x * .3, .22, -.1), Vector3(PI / 2, 0, 0))
		"echair":
			var w := K(Color(.2, .12, .07), .6)
			for x in [-1, 1]:
				for z in [-1, 1]:
					B(n, w, Vector3(.08, .5 if z > 0 else 1.45, .08), Vector3(x * .3, .25 if z > 0 else .72, z * .26))
				B(n, w, Vector3(.09, .06, .62), Vector3(x * .32, .74, .02))
				B(n, w, Vector3(.07, .25, .07), Vector3(x * .32, .6, .27))
				W(n, "strapping", .02, [Vector3(x * .37, .75, .12), Vector3(x * .32, .84, .12), Vector3(x * .27, .75, .12)])
				B(n, w, Vector3(.13, .04, .2), Vector3(x * .15, .14, .36), Vector3(.25, 0, 0))
			B(n, w, Vector3(.6, .07, .06), Vector3(0, .11, .27))
			B(n, w, Vector3(.66, .06, .6), Vector3(0, .5, 0))
			for i in 3:
				B(n, w, Vector3(.62, .16, .035), Vector3(0, .75 + i * .25, -.24))
			V(n, "satin", [[1.42, .13], [1.5, .12], [1.55, .06], [1.56, 0]], Vector3(0, 0, -.08))
			W(n, "polymer", .018, [Vector3(0, 1.55, -.08), Vector3(0, 1.75, -.15), Vector3(.2, 1.5, -.4), Vector3(.45, .3, -.45), Vector3(.7, .03, -.3)])
			B(n, "slate", Vector3(.3, .45, .2), Vector3(.72, .24, -.3))
			L(n, "alert", .015, Vector3(.72, .4, -.2), Vector3(.72, .56, -.12))
			var h := hub(n, ["blink", 3.7])
			for i in 3:
				W(h, "l_cyan", .005, [Vector3(-.1 + i * .1, 1.5, .02), Vector3(-.13 + i * .12, 1.38, .06), Vector3(-.08 + i * .09, 1.28, .0), Vector3(-.15 + i * .14, 1.15, .04)], 6, 10)
		"hooks":
			for x in [-1, 1]:
				for z in [-1, 1]:
					L(n, "park", .035, Vector3(x * .95, 0, z * .3), Vector3(x * .95, 2.2, 0))
			L(n, "satin", .035, Vector3(-1.05, 2.2, 0), Vector3(1.05, 2.2, 0))
			for i in 3:
				var h := hub(n, ["swing", 1.1 + i * .2, .07], Vector3(-.6 + i * .6, 2.16, 0))
				W(h, "satin", .012, [Vector3(0, 0, 0), Vector3(0, -.15, 0), Vector3(.02, -.28, .05), Vector3(0, -.36, .02), Vector3(-.01, -.3, -.05)])
				M(h, ["flesh", "gut", "sinew"][i], .24, Vector3(0, -.95, 0), Vector3(.85, 2.3 - .3 * i, .6), .4, i + 3, 56)
				for k in 5:
					W(h, "tooth", .013, [Vector3(-.14, -.7 - k * .1, .06), Vector3(0, -.68 - k * .1, .17), Vector3(.14, -.7 - k * .1, .06)])
				W(h, "ivred", .008, [Vector3(0, -1.45 + .2 * i, 0), Vector3(.01, -1.6 + .2 * i, 0)])
			paint(n, 22, Vector2(2.40, 1.20), Color.WHITE, Vector3(0, .005, 0) + Vector3(0, 0.018, 0))
		"tentacles":
			M(n, "hideous", .5, Vector3(0, .0, 0), Vector3(1.2, .35, 1.2), .6, 4)
			for i in 8:
				var a := i * TAU / 8 + .2
				var h := hub(n, ["swing" if i % 2 else "rock", .8 + .13 * i, .16], Vector3(cos(a) * .32, .05, sin(a) * .32))
				var u := Vector3(cos(a), 0, sin(a))
				var l := 1.0 + .45 * sin(i * 3)
				W(h, "hideous", func(t: float) -> float: return .1 * pow(1 - t, .8) + .008, [Vector3(), u * .18 + Vector3(0, .45 * l, 0), u * .05 + Vector3(0, .9 * l, 0), u * .25 + Vector3(-u.z * .15, 1.25 * l, u.x * .15), u * .42 + Vector3(-u.z * .2, 1.2 * l, u.x * .2)], 12, 44)
				for k in 7:
					O(h, "gut", .022 - k * .002, u * (.2 + .03 * sin(k)) + Vector3(0, .2 + k * .1 * l, 0), Vector3(1, 1, 1), 10)
		"watcher":
			for i in 7:
				var a := i * TAU / 7
				W(n, "sinew", func(t: float) -> float: return .075 * (1 - t) + .02, [Vector3(0, 1.0, 0), Vector3(cos(a) * .2, .6, sin(a) * .2), Vector3(cos(a) * .3, .2, sin(a) * .3), Vector3(cos(a) * .6, 0, sin(a) * .6)], 10, 26)
			var h := hub(n, ["look", 1.0, 2.6], Vector3(0, 1.35, 0))
			O(h, "eyewhite", .4, Vector3(), Vector3.ONE, 48)
			O(h, K(Color(.42, .2, .015), .2), .205, Vector3(0, 0, .335), Vector3(1, 1, .42), 32)
			R(h, "l_amber", .15, .012, Vector3(0, 0, .4))
			O(h, "pupil", .085, Vector3(0, 0, .417), Vector3(.5, 1.1, .3))
			for i in 13:
				var a := i * TAU / 13
				W(h, "ivred", .006, [Vector3(cos(a) * .22, sin(a) * .22, .345), Vector3(cos(a + .2) * .31, sin(a + .2) * .31, .265), Vector3(cos(a) * .39, sin(a) * .39, .11)], 6, 14)
			W(h, "sinew", .09, [Vector3(0, -.05, -.32), Vector3(0, -.25, -.42), Vector3(0, -.45, -.2)])
		"heart":
			for i in 6:
				var a := i * TAU / 6
				W(n, "sinew", func(t: float) -> float: return .07 * (1 - t) + .015, [Vector3(cos(a) * .25, .6, sin(a) * .25), Vector3(cos(a) * .5, .3, sin(a) * .5), Vector3(cos(a) * .75, 0, sin(a) * .75)])
			var h := hub(n, ["beat", 3.4, .1], Vector3(0, .85, 0))
			M(h, "flesh", .42, Vector3(), Vector3(1, 1.15, .9), .5, 11, 64)
			M(h, "sinew", .22, Vector3(-.16, .36, 0), Vector3(1, .8, 1), .4, 3)
			for q in [[.1, .1, "flesh"], [-.12, .12, "cylblue"], [.0, .08, "gut"]]:
				W(h, q[2], .075, [Vector3(q[0], .3, 0), Vector3(q[0] * 1.6, .55, q[1] - .1), Vector3(q[0] * 3.0, .66, q[1] - .2), Vector3(q[0] * 4.0, .55, q[1] - .2)])
			for i in 9:
				var a := i * .8
				W(h, "vein", .012, [Vector3(cos(a) * .3, .2, sin(a) * .28), Vector3(cos(a + .2) * .41, 0, sin(a + .2) * .37), Vector3(cos(a - .1) * .28, -.32, sin(a - .1) * .25)])
			lamp(h, Color(1, .08, .04), 1.8, 4, Vector3(0, .1, .6))
		"totem":
			L(n, "burl", .06, Vector3(), Vector3(0, 2.1, 0))
			for i in 3:
				skull(n, Vector3(0, .6 + i * .55, .08), 1.5 - .15 * i, .1 * sin(i * 4))
			for i in 5:
				var y := .4 + i * .4
				bone(n, Vector3(-.38 + .04 * i, y, -.02), Vector3(.38 - .04 * i, y + .06, -.02), .022)
				W(n, "cord", .013, [Vector3(-.07, y - .03, .05), Vector3(.07, y + .05, .05), Vector3(.05, y - .02, -.08), Vector3(-.07, y + .05, -.05), Vector3(-.06, y - .03, .05)])
			for x in [-1, 1]:
				Smith.on(n, Forge.horn(Vector3(x * .08, 2.05, 0), Vector3(x * .42, 2.2, 0), Vector3(x * .45, 2.7, .1), .06), "tooth")
				W(n, "cord", .006, [Vector3(x * .3, 1.25, 0), Vector3(x * .31, 1.0, .02)])
				B(n, "cloak", Vector3(.1, .4, .01), Vector3(x * .31, .85, .02), Vector3(0, .3, .05))
			M(n, stone(.2), .3, Vector3(0, .02, 0), Vector3(1.2, .35, 1.2), .6)
		"gallows":
			var w := K(Color(.2, .13, .08), .7)
			B(n, w, Vector3(1.4, .1, 1.1), Vector3(0, .3, 0))
			for x in [-1, 1]:
				for z in [-1, 1]:
					B(n, w, Vector3(.1, .3, .1), Vector3(x * .6, .15, z * .45))
			B(n, w, Vector3(.14, 2.6, .14), Vector3(-.55, 1.6, 0))
			B(n, w, Vector3(1.2, .13, .13), Vector3(-.05, 2.85, 0))
			L(n, w, .045, Vector3(-.55, 2.3, 0), Vector3(-.05, 2.82, 0))
			B(n, "ink", Vector3(.5, .015, .5), Vector3(.25, .355, 0))
			var h := hub(n, ["swing", .9, .09], Vector3(.25, 2.8, 0))
			L(h, "cord", .017, Vector3(), Vector3(0, -.75, 0))
			for i in 6:
				R(h, "cord", .026, .011, Vector3(0, -.72 - i * .022, 0), Vector3(PI / 2, 0, 0))
			Smith.on(h, Forge.ring(.13, .016), "cord", Vector3(0, -1.02, 0), Vector3(), Vector3(1, 1.3, 1))
			for i in 3:
				B(n, w, Vector3(.5, .05, .16), Vector3(.25, .08 + i * .1, .85 - i * .14))
		"mouth":
			M(n, "sinew", .75, Vector3(0, -.02, 0), Vector3(1.25, .22, 1.25), .6, 7)
			C(n, "ink", .5, .02, Vector3(0, .13, 0))
			C(n, "ivred", .4, .02, Vector3(0, .14, 0))
			for r in 2:
				for i in 14:
					var a := (i + r * .5) * TAU / 14
					var h := hub(n, ["rock", 1.3, .35], Vector3(cos(a) * (.58 - r * .12), .1, sin(a) * (.58 - r * .12)), Vector3(0, -a - PI / 2, 0))
					Smith.on(h, Forge.horn(Vector3(), Vector3(0, .15, .02), Vector3(0, .32 - r * .08, .16), .055), "tooth")
					O(h, "gut", .075, Vector3(0, .02, -.02), Vector3(1, .8, 1), 14)
			var t := hub(n, ["swing", 1.7, .2], Vector3(0, .1, 0))
			W(t, "flesh", func(q: float) -> float: return .11 * (1 - q * .8), [Vector3(), Vector3(.1, .3, 0), Vector3(-.05, .5, .1), Vector3(.12, .62, .25)], 14, 30)
		"chains":
			for x in [-1, 1]:
				B(n, "park", Vector3(.07, 2.3, .07), Vector3(x * .7, 1.15, 0))
				B(n, "park", Vector3(.07, .06, .7), Vector3(x * .7, .03, 0))
			B(n, "park", Vector3(1.5, .08, .08), Vector3(0, 2.3, 0))
			for i in 5:
				var h := hub(n, ["swing", .9 + .17 * i, .08], Vector3(-.5 + i * .25, 2.27, 0))
				var m := 9 + (i * 5) % 7
				for k in m:
					Smith.on(h, Forge.ring(.026, .008, 16), "scrap", Vector3(0, -.05 - k * .062, 0), Vector3(0, PI / 2 * (k % 2), 0), Vector3(.8, 1.5, 1))
				if i % 2:
					W(h, "satin", .013, [Vector3(0, -.08 - m * .062, 0), Vector3(.05, -.2 - m * .062, 0), Vector3(0, -.27 - m * .062, 0), Vector3(-.06, -.2 - m * .062, 0)])
		"guillotine":
			var w := K(Color(.18, .11, .07), .6)
			for x in [-1, 1]:
				B(n, w, Vector3(.1, 2.6, .12), Vector3(x * .32, 1.3, 0))
				L(n, w, .04, Vector3(x * .32, .9, 0), Vector3(x * .32, 0, -.7))
			B(n, w, Vector3(.85, .12, .16), Vector3(0, 2.62, 0))
			B(n, w, Vector3(.42, .06, 1.1), Vector3(0, .55, -.55))
			for z in [-.25, -1.0]:
				B(n, w, Vector3(.36, .52, .07), Vector3(0, .27, z))
			B(n, w, Vector3(.55, .3, .08), Vector3(0, .62, .02))
			C(n, "ink", .09, .1, Vector3(0, .72, -.03), Vector3(PI / 2, 0, 0))
			S(n, "sawsteel", [[-.27, .0], [.27, .28], [.27, .55], [-.27, .55]], .012, Vector3(0, 1.85, 0), Vector3(0, PI / 2, 0), .004)
			B(n, "park", Vector3(.54, .16, .1), Vector3(0, 2.4, 0))
			L(n, "cord", .01, Vector3(0, 2.6, .0), Vector3(.4, .9, .05))
			V(n, "burl", [[0, .15], [.28, .19], [.28, .17], [.04, .13], [.04, 0]], Vector3(0, 0, .35))
			skull(n, Vector3(.02, .17, .35), 1.05, .4, -.4)
			paint(n, 22, Vector2(0.98, 0.83), Color.WHITE, Vector3(0, .01, .35) + Vector3(0, 0.016, 0))
		"roots":
			for i in 11:
				var a := i * TAU / 11
				var h := hub(n, ["beat", 1.9, .025]) if i == 0 else n.get_child(0)
				W(h, "sinew" if i % 3 else "flesh", func(t: float) -> float: return .085 * (1 - t) + .008, [Vector3(cos(a) * .08, .28, sin(a) * .08), Vector3(cos(a) * .35, .24 + .1 * sin(i * 3), sin(a) * .35), Vector3(cos(a + .3) * .65, .06, sin(a + .3) * .65), Vector3(cos(a + .1) * 1.05, .02, sin(a + .1) * 1.05)], 10, 34)
				W(h, "vein", .012, [Vector3(cos(a + .12) * .12, .36, sin(a + .12) * .12), Vector3(cos(a + .1) * .4, .32 + .1 * sin(i * 3), sin(a + .1) * .4), Vector3(cos(a + .4) * .66, .1, sin(a + .4) * .66)], 6, 20)
				M(h, "flesh", .26, Vector3(0, .26, 0), Vector3(1, .9, 1), .6, 9)
			lamp(n, Color(1, .1, .05), .9, 2.5, Vector3(0, .8, 0))
		"idol":
			var q := K(Color(.07, .08, .075), .35)
			B(n, stone(.18), Vector3(.8, .22, .8), Vector3(0, .11, 0))
			M(n, q, .34, Vector3(0, .58, 0), Vector3(1.05, 1.1, .9), .15, 3)
			O(n, q, .24, Vector3(0, 1.12, .05), Vector3(1, 1.15, 1))
			for x in [-1, 1]:
				O(n, "l_red", .035, Vector3(x * .09, 1.16, .255))
				W(n, q, .09, [Vector3(x * .33, .75, 0), Vector3(x * .46, .55, .15), Vector3(x * .3, .5, .33)])
				W(n, q, .11, [Vector3(x * .22, .35, .1), Vector3(x * .48, .32, .3), Vector3(x * .12, .3, .42)])
				Smith.on(n, Forge.horn(Vector3(x * .16, 1.28, 0), Vector3(x * .42, 1.45, -.05), Vector3(x * .36, 1.75, .05), .07), q)
			for i in 6:
				W(n, q, func(t: float) -> float: return .035 * (1 - t) + .006, [Vector3(-.1 + i * .04, 1.02, .24), Vector3(-.12 + i * .048, .88, .32), Vector3(-.1 + i * .04, .72 + .03 * (i % 2), .36)])
			V(n, "gilt", [[0, .1], [.05, .13], [.05, .11], [.01, 0]], Vector3(0, .5, .42))
			C(n, "ivred", .1, .005, Vector3(0, .535, .42))
			lamp(n, Color(1, .1, .05), 1.2, 3, Vector3(0, 1.2, .6))
		"pyre":
			for y in 4:
				for i in 4:
					var z := -.42 + i * .28
					L(n, "soot" if (i + y) % 2 else "burl", .06, Vector3(-.65, .07 + y * .13, z) if y % 2 else Vector3(z, .07 + y * .13, -.65), Vector3(.65, .07 + y * .13, z) if y % 2 else Vector3(z, .07 + y * .13, .65))
			L(n, "burl", .05, Vector3(0, .3, 0), Vector3(0, 2.0, 0))
			for i in 3:
				W(n, "cord", .012, [Vector3(-.05, 1.0 + i * .2, .03), Vector3(.05, 1.03 + i * .2, .05), Vector3(.04, 1.0 + i * .2, -.05), Vector3(-.05, 1.02 + i * .2, -.04)])
			M(n, "ember", .45, Vector3(0, .4, 0), Vector3(1.2, .35, 1.2), .8)
			for i in 4:
				var a := i * TAU / 4 + .5
				fire(n, Vector3(cos(a) * .38, .5, sin(a) * .38), 1.5 + .4 * (i % 2), i == 0)
			fire(n, Vector3(0, .6, 0), 2.6, false)
			M(n, "soot", .14, Vector3(0, 1.35, .08), Vector3(1, 2.2, .7), .5)
			skull(n, Vector3(0, 1.75, .06), 1.1, .2, .3)
		"web":
			var c := Vector3(0, 1.25, 0)
			for x in [-1, 1]:
				L(n, "burl", .04, Vector3(x * .95, 0, 0), Vector3(x * .85, 2.5, 0))
			var e := []
			for i in 12:
				var a := i * TAU / 12
				var r := .85 / maxf(absf(cos(a)), .72)
				e.append(c + Vector3(cos(a) * r, sin(a) * r * 1.05, .05 * sin(i * 2)))
				L(n, "ivclear", .004, c, e[i])
			for k in 8:
				for i in 12:
					var t := (k + 1) / 9.0
					var a: Vector3 = c.lerp(e[i], t)
					var b: Vector3 = c.lerp(e[(i + 1) % 12], t)
					W(n, "ivclear", .003, [a, (a + b) / 2 + (c - (a + b) / 2) * .09, b], 5, 5)
			M(n, "medcloth", .16, Vector3(.3, 1.6, .05), Vector3(.8, 1.7, .7), .3)
			M(n, "medcloth", .1, Vector3(-.4, .9, .05), Vector3(.8, 1.4, .7), .3)
		"dollc":
			var w := K(Color(.22, .13, .08), .6)
			for x in [-1, 1]:
				for z in [-1, 1]:
					L(n, w, .017, Vector3(x * .18, 0, z * .17), Vector3(x * .17, .95 if z < 0 else .45, z * .16))
			B(n, w, Vector3(.4, .03, .38), Vector3(0, .45, 0))
			for i in 3:
				B(n, w, Vector3(.34, .05, .015), Vector3(0, .62 + i * .13, -.165))
			V(n, "medcloth", [[.47, .17], [.52, .16], [.72, .07], [.76, .05], [.76, 0]], Vector3(0, 0, .02))
			for x in [-1, 1]:
				W(n, "enamel", .025, [Vector3(x * .06, .5, .1), Vector3(x * .07, .5, .27), Vector3(x * .07, .33, .3)])
				O(n, "ink", .035, Vector3(x * .07, .31, .32), Vector3(.8, .7, 1.3))
				W(n, "enamel", .02, [Vector3(x * .07, .71, .02), Vector3(x * .14, .6, .06), Vector3(x * .1, .52, .13)])
			var h := hub(n, ["look", .5, 1.5], Vector3(0, .87, .02))
			O(h, "enamel", .11, Vector3(), Vector3(.95, 1.05, 1))
			for x in [-1, 1]:
				O(h, "pupil", .022, Vector3(x * .04, .01, .097))
				O(h, "crimson", .012, Vector3(x * .055, -.035, .09), Vector3(1.3, .8, .4))
			O(h, "crimson", .014, Vector3(0, -.055, .098), Vector3(1.3, .5, .5))
			M(h, "hide", .122, Vector3(0, .035, -.02), Vector3(1, 1.02, 1), .3)
			for x in [-1, 1]:
				W(h, "hide", .025, [Vector3(x * .1, .05, 0), Vector3(x * .14, -.05, .01), Vector3(x * .12, -.16, .03)])
			W(h, "ink", .002, [Vector3(.03, .06, .1), Vector3(.045, .0, .102), Vector3(.03, -.03, .1)])
