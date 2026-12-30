extends Lore
## A town with one road and one rule.
static func build(n: Node3D, id: String) -> void:
	match id:
		"west_wagon":
			for x: int in [-1, 1]:
				for z: float in [-.7, .75]:
					var r := .5 if z < 0 else .4
					R(n, wood(.15), r, .035, Vector3(x * .68, r, z), Vector3(0, PI / 2, 0), 40)
					C(n, "cast", .07, .14, Vector3(x * .68 - .07, r, z), Vector3(0, 0, -PI / 2), 16)
					for i in 10:
						L(n, wood(.17), .016, Vector3(x * .68, r, z), Vector3(x * .68, r + cos(i * TAU / 10) * r, z + sin(i * TAU / 10) * r))
			B(n, wood(.14), Vector3(1.1, .08, 2.2), Vector3(0, .65, 0))
			for x: int in [-1, 1]:
				for y in 2:
					B(n, wood(.17), Vector3(.04, .2, 2.2), Vector3(x * .55, .8 + y * .21, 0))
			for i in 5:
				W(n, wood(.2), .018, [Vector3(-.55, 1.0, -.95 + i * .47), Vector3(-.55, 1.7, -.95 + i * .47), Vector3(0, 2.1, -.95 + i * .47), Vector3(.55, 1.7, -.95 + i * .47), Vector3(.55, 1.0, -.95 + i * .47)], 7, 30)
			for i in 3:
				var g := func(u: float, v: float) -> Vector3:
					var a := PI * u
					return Vector3(cos(a) * .6, 1.05 + sin(a) * 1.0 - .04 * sin(v * PI * 2) , -.95 + i * .47 + v * .47)
				var m := MeshInstance3D.new()
				m.mesh = Forge.grid(28, 8, g)
				m.material_override = K(Color(.5, .44, .33), 1)
				(m.material_override as Material).set("cull_mode", 2)
				m.set_meta("part", true)
				n.add_child(m)
			L(n, wood(.14), .035, Vector3(0, .55, 1.1), Vector3(0, .1, 2.1))
			for i in 3:
				L(n, wood(.2), .009, Vector3(.6, 1.1 + i * .2, -.3 + i * .35), Vector3(1.0, 1.25 + i * .2, -.25 + i * .35))
				S(n, "medred", [[0, 0], [.1, .03], [.1, -.03]], .004, Vector3(1.0, 1.25 + i * .2, -.25 + i * .35), Vector3(0, PI / 2, -.36), .001)
		"west_bar":
			B(n, wood(.13), Vector3(2.0, 1.0, .5), Vector3(0, .5, 0))
			B(n, wood(.18), Vector3(2.1, .07, .65), Vector3(0, 1.03, 0))
			for z: int in [-1, 1]:
				for i in 4:
					B(n, wood(.16), Vector3(.4, .62, .02), Vector3(-.74 + i * .49, .52, z * .255))
			L(n, "brassy", .025, Vector3(-1.0, .18, .4), Vector3(1.0, .18, .4))
			for x: int in [-1, 0, 1]:
				L(n, "brassy", .018, Vector3(x * .9, .18, .4), Vector3(x * .9, .22, .25))
			for i in 5:
				bottle(n, [Color(.5, .2, .03), Color(.1, .3, .1), Color(.7, .7, .6)][i % 3], Vector3(-.85 + i * .13, 1.065, -.12 + .05 * (i % 2)), .24 + .03 * (i % 3))
			for i in 3:
				V(n, glass(Color(.9, .9, .8), .35), [[0, .03], [.09, .038], [.09, .034], [.012, 0]], Vector3(.0 + i * .2, 1.065, .1 * sin(i * 2.0)), Vector3(), 14)
				C(n, K(Color(.35, .13, .02), .1), .03, .035, Vector3(.0 + i * .2, 1.08, .1 * sin(i * 2.0)), Vector3(), 14)
			V(n, "brassy", [[0, .12], [.06, .13], [.12, .08], [.18, .13], [.18, .11], [.13, .06]], Vector3(.75, 0, .65))
			for i in 5:
				C(n, "_void", .012, .01, Vector3(.3 + .12 * i, .6 + .1 * sin(i * 3.0), .262), Vector3(PI / 2, 0, 0), 10)
			S(n, "sawsteel", [[-.02, 0], [.02, 0], [0, .2]], .006, Vector3(.65, 1.06, 0), Vector3(PI, .5, .15), .002)
			L(n, "strapping", .014, Vector3(.65, 1.06, 0), Vector3(.67, 1.17, .01))
		"west_poker":
			V(n, wood(.14), [[0, .3], [.04, .28], [.08, .06], [.7, .06], [.74, .12], [.74, 0]])
			C(n, wood(.18), .6, .05, Vector3(0, .74, 0), Vector3(), 44)
			C(n, K(Color(.03, .12, .05), 1), .55, .004, Vector3(0, .79, 0), Vector3(), 44)
			for i in 4:
				var a := i * PI / 2 + .3
				chair(n, Vector3(cos(a) * .95, 0, sin(a) * .95), PI * 1.5 - a, wood(.16), 0.0 if i != 2 else 1.5)
				for k in 5:
					var q := Vector3(cos(a) * .4, .797 + k * .0008, sin(a) * .4) + Vector3(cos(a + PI / 2), 0, sin(a + PI / 2)) * (k - 2) * .035
					B(n, "ivory", Vector3(.05, .001, .075), q, Vector3(0, PI / 2 - a + (k - 2) * -.15, 0))
					B(n, "medred" if (i + k) % 2 else "ink", Vector3(.015, .001, .015), q + Vector3(0, .001, 0), Vector3(0, PI / 4, 0))
				for k in 3 + i:
					C(n, ["medred", "cylblue", "ink"][k % 3], .02, .006, Vector3(cos(a + .5) * .36, .796 + k * .0065, sin(a + .5) * .36), Vector3(), 14)
			for i in 14:
				C(n, "gilt", .018, .005, Vector3(.11 * sin(i * 2.0), .796 + .002 * i, .11 * cos(i * 2.6)), Vector3(), 12)
			blood(n, .4, Vector3(.2, .8, -.1))
			L(n, "satin", .01, Vector3(.28, .815, .2), Vector3(.44, .815, .28))
			C(n, "satin", .02, .05, Vector3(.24, .815, .18), Vector3(PI / 2, 1.1, 0), 12)
			S(n, "burl", [[-.02, 0], [.02, 0], [.035, -.09], [-.005, -.09]], .02, Vector3(.21, .815, .165), Vector3(0, 1.1, PI / 2), .004)
		"west_gallows":
			B(n, wood(.14), Vector3(1.7, .08, 1.5), Vector3(0, .9, 0))
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					B(n, wood(.12), Vector3(.12, .88, .12), Vector3(x * .75, .44, z * .65))
				L(n, wood(.12), .035, Vector3(x * .75, .1, -.6), Vector3(x * .75, .85, .6))
			B(n, "_void", Vector3(.5, .02, .5), Vector3(.1, .935, .1))
			B(n, wood(.16), Vector3(.48, .04, .48), Vector3(.1, .68, -.13), Vector3(1.4, 0, 0))
			B(n, wood(.13), Vector3(.13, 2.2, .13), Vector3(-.65, 2.0, .1))
			B(n, wood(.13), Vector3(1.1, .13, .13), Vector3(-.2, 3.05, .1))
			L(n, wood(.13), .05, Vector3(-.62, 2.55, .1), Vector3(-.2, 3.0, .1))
			var h := hub(n, ["swing", .75, .07], Vector3(.1, 3.0, .1))
			L(h, "cord", .014, Vector3(), Vector3(0, -.75, 0))
			for i in 6:
				hoop(h, "cord", .024, .011, Vector3(0, -.62 - i * .022, 0))
			R(h, "cord", .12, .014, Vector3(0, -.88, 0))
			for i in 4:
				B(n, wood(.15), Vector3(.5, .05, .22), Vector3(.55, .18 + i * .22, 1.35 - i * .2))
			for x: int in [-1, 1]:
				L(n, wood(.13), .03, Vector3(.55 + x * .24, 0, 1.5), Vector3(.55 + x * .24, .9, .72))
			B(n, "cast", Vector3(.03, .5, .03), Vector3(-.45, 1.15, .1), Vector3(0, 0, -.4))
		"west_cactus":
			for q: Array in [[[Vector3(0, 0, 0), Vector3(.03, 1.0, 0), Vector3(0, 2.1, 0)], .2], [[Vector3(.1, .8, 0), Vector3(.5, .85, .05), Vector3(.55, 1.1, .05), Vector3(.52, 1.7, .05)], .13], [[Vector3(-.1, 1.05, 0), Vector3(-.42, 1.1, -.03), Vector3(-.47, 1.3, -.03), Vector3(-.45, 1.6, -.03)], .11]]:
				W(n, K(Color(.08, .2, .07), .7), func(t: float) -> float: return q[1] * (1 if t < .93 else sqrt(maxf(0, 1 - pow((t - .93) / .07, 2)))) + .001, q[0], 22, 40)
				for i in 10:
					var a := i * TAU / 10
					var p := []
					for v: Vector3 in q[0]:
						p.append(v + Vector3(cos(a), 0, sin(a)) * q[1] * .98)
					W(n, K(Color(.13, .28, .09), .7), .012, p, 5, 24)
					for k in 9:
						var o: Vector3 = (p[0] as Vector3).lerp(p[-1], .15 + k * .09) if p.size() == 3 else (p[1] as Vector3).lerp(p[-1], k * .1)
						for s in 2:
							L(n, "ivory", .0015, o, o + Vector3(cos(a + s - .5), .3, sin(a + s - .5)) * .045)
			for i in 3:
				M(n, "flare", .05, Vector3(cos(i * 2.1) * .09, 2.1, sin(i * 2.1) * .09), Vector3(1, .8, 1), .9, i, 14)
			skull(n, Vector3(.35, .09, .4), .5, 0, 1.1)
			for x: int in [-1, 1]:
				W(n, "bone", func(t: float) -> float: return .025 * (1 - t) + .003, [Vector3(.35 + x * .09, .16, .38), Vector3(.35 + x * .24, .2, .33), Vector3(.35 + x * .3, .36, .33)], 7, 12)
		"west_trough":
			S(n, wood(.15), [[-.24, .5], [-.2, .12], [.2, .12], [.24, .5], [.2, .5], [.16, .17], [-.16, .17], [-.2, .5]], 1.4, Vector3(), Vector3(), .006)
			for x: int in [-1, 1]:
				B(n, wood(.13), Vector3(.05, .5, .52), Vector3(x * .68, .27, 0))
			B(n, "ivred", Vector3(1.32, .01, .37), Vector3(0, .42, 0))
			for x: int in [-1, 1]:
				L(n, wood(.13), .045, Vector3(x * .85, 0, -.5), Vector3(x * .85, 1.05, -.5))
			L(n, wood(.15), .04, Vector3(-1.0, .98, -.5), Vector3(1.0, .98, -.5))
			W(n, "strapping", .013, [Vector3(.3, 1.02, -.5), Vector3(.32, .7, -.42), Vector3(.45, .3, -.4), Vector3(.75, .02, -.2), Vector3(.95, .015, .15)])
			V(n, "cast", [[0, .09], [.05, .06], [.75, .05], [.85, .07], [.9, 0]], Vector3(-.95, 0, .05), Vector3(), 18)
			W(n, "cast", .025, [Vector3(-.95, .72, .05), Vector3(-.78, .74, .05), Vector3(-.72, .64, .04)])
			W(n, "cast", .014, [Vector3(-.95, .88, .05), Vector3(-1.15, .95, .05), Vector3(-1.25, .7, .05)])
			S(n, "hide", [[-.16, 0], [.16, 0], [.1, .02], [.08, .12], [-.08, .12], [-.1, .02]], .22, Vector3(.1, .43, .02), Vector3(0, .4, .05), .02)
		"west_wanted":
			for i in 5:
				B(n, wood(.17), Vector3(1.5, .23, .03), Vector3(0, 1.0 + i * .235, .015))
			for i in 3:
				var x := -.47 + i * .47
				S(n, "paper", [[-.19, -.28], [.19, -.27], [.18, .28], [-.18, .27]], .005, Vector3(x, 1.48 + .03 * sin(i * 3.0), .036), Vector3(0, PI / 2, .05 * (i - 1)), .001)
				T(n, "WANTED", .065, "ink", Vector3(x, 1.67, .042), Vector3(0, 0, .05 * (i - 1)))
				O(n, "ink", .06, Vector3(x, 1.51, .04), Vector3(1, 1.15, .04), 18)
				B(n, "ink", Vector3(.2, .015, .003), Vector3(x, 1.57, .042))
				B(n, "ink", Vector3(.11, .06, .003), Vector3(x, 1.6, .042))
				if i == 1:
					for s: int in [-1, 1]:
						O(n, "l_red", .009, Vector3(x + s * .022, 1.52, .046), Vector3.ONE, 8)
				T(n, ["$500", "ANY PRICE", "$2000"][i], .05, "medred", Vector3(x, 1.32, .042), Vector3(0, 0, .05 * (i - 1)))
			L(n, "satin", .006, Vector3(.47, 1.52, .04), Vector3(.52, 1.56, .16))
			L(n, "strapping", .012, Vector3(.52, 1.56, .16), Vector3(.555, 1.59, .24))
		"west_safe":
			B(n, "cast", Vector3(.8, .95, .7), Vector3(0, .53, 0))
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					O(n, "cast", .05, Vector3(x * .34, .05, z * .28))
			B(n, "_void", Vector3(.64, .78, .02), Vector3(0, .53, .345))
			B(n, "tin", Vector3(.62, .02, .3), Vector3(0, .55, .2))
			var k := Node3D.new()
			k.position = Vector3(-.36, .53, .37)
			k.rotation.y = -1.9
			n.add_child(k)
			B(k, "cast", Vector3(.72, .86, .1), Vector3(.36, 0, 0))
			C(k, "brassy", .07, .05, Vector3(.42, .1, .05), Vector3(PI / 2, 0, 0))
			W(k, "brassy", .012, [Vector3(.42, -.1, .1), Vector3(.52, -.14, .1), Vector3(.58, -.12, .1)])
			for i in 3:
				C(k, "satin", .022, .06, Vector3(.7, -.25 + i * .25, 0), Vector3(0, 0, -PI / 2), 14)
			for i in 6:
				B(n, "gilt", Vector3(.15, .045, .07), Vector3(-.15 + (i % 3) * .16, .59 + (i / 3) * .047, .22))
			for i in 8:
				B(n, "paper", Vector3(.14, .003, .065), Vector3(.35 * sin(i * 2.0), .02 + .002 * i, .75 + .15 * cos(i * 3.0)), Vector3(0, i, 0))
			M(n, "canvas", .15, Vector3(.35, .11, .72), Vector3(1, .85, .9), .4)
			T(n, "$", .13, "ink", Vector3(.35, .12, .865))
			for i in 5:
				O(n, "l_green", .012, Vector3(-.12 + i * .06, .32 + .02 * (i % 2), .33), Vector3.ONE, 8)
		"west_coffins":
			for i in 3:
				var o := [[-.17, 0], [.17, 0], [.28, 1.35], [.17, 1.85], [-.17, 1.85], [-.28, 1.35]]
				var k := Node3D.new()
				k.position = Vector3(-.62 + i * .62, .02, 0)
				k.rotation = Vector3(-.12, 0, 0)
				n.add_child(k)
				S(k, wood(.17 + .02 * i), o, .3, Vector3(), Vector3(0, PI / 2, 0), .01)
				S(k, "_void", [[-.14, .04], [.14, .04], [.245, 1.34], [.15, 1.81], [-.15, 1.81], [-.245, 1.34]], .01, Vector3(0, 0, .15), Vector3(0, PI / 2, 0), .001)
				if i == 2:
					S(k, wood(.2), o, .03, Vector3(.2, .0, .22), Vector3(0, PI / 2 - .25, .05), .005)
					continue
				skel(k, Vector3(0, .88, .19), Vector3(0, 1.4, .19), [Vector3(0, 1.56, .22), .15 * (i * 2 - 1), .1], Vector3(1, 0, 0), [[Vector3(.17, 1.15, .22), Vector3(-.05, 1.1, .28)], [Vector3(-.17, 1.15, .22), Vector3(.05, 1.14, .29)]], [[Vector3(.08, .5, .2), Vector3(.07, .1, .2)], [Vector3(-.08, .5, .2), Vector3(-.07, .1, .2)]])
				V(k, "strapping", [[0, .17], [.012, .17], [.02, .09], [.12, .075], [.13, 0]], Vector3(0, 1.66, .22), Vector3(.12, 0, 0), 22)
		"west_piano":
			B(n, wood(.12), Vector3(1.45, 1.2, .35), Vector3(0, .62, -.15))
			B(n, wood(.14), Vector3(1.5, .05, .42), Vector3(0, 1.24, -.14))
			B(n, wood(.14), Vector3(1.45, .1, .32), Vector3(0, .68, .16))
			for i in 36:
				if i in [7, 20, 21]:
					continue
				B(n, "ivory", Vector3(.035, .018, .15), Vector3(-.66 + i * .0377, .74, .22))
				if i % 7 not in [2, 6]:
					B(n, "ink", Vector3(.02, .02, .09), Vector3(-.642 + i * .0377, .757, .185))
			for x: int in [-1, 1]:
				V(n, wood(.15), [[0, .04], [.1, .055], [.3, .03], [.55, .05], [.62, .05]], Vector3(x * .66, 0, .25), Vector3(), 18)
				W(n, "brassy", .01, [Vector3(x * .5, 1.0, .03), Vector3(x * .5, 1.0, .13), Vector3(x * .5, 1.06, .14)])
				candle_(n, Vector3(x * .5, 1.06, .14), .08)
			B(n, "_void", Vector3(.6, .3, .01), Vector3(0, .98, .03))
			for i in 16:
				L(n, "satin", .002, Vector3(-.28 + i * .037, .84, .038), Vector3(-.28 + i * .037, 1.12, .038))
			B(n, "paper", Vector3(.26, .2, .004), Vector3(0, .9, .1), Vector3(-.25, 0, 0))
			C(n, "hide", .19, .05, Vector3(.1, .48, .7), Vector3(), 28)
			for i in 3:
				L(n, wood(.14), .02, Vector3(.1 + cos(i * 2.1) * .2, 0, .7 + sin(i * 2.1) * .2), Vector3(.1, .48, .7))
			for i in 4:
				bone(n, Vector3(.1 + i * .03, .775, .25), Vector3(.1 + i * .035, .765, .33), .008)
