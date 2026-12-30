extends Lore
## Older than the facility. The facility was built on top of it on purpose.
static func build(n: Node3D, id: String) -> void:
	match id:
		"cas_throne":
			for i in 2:
				B(n, stone(.24 + .03 * i), Vector3(1.8 - i * .35, .14, 1.6 - i * .3), Vector3(0, .07 + i * .14, 0))
			B(n, stone(.22), Vector3(.9, .4, .75), Vector3(0, .48, -.05))
			B(n, "scarfred", Vector3(.7, .08, .6), Vector3(0, .71, 0))
			S(n, stone(.24), [[-.45, 0], [.45, 0], [.45, 1.1], [.3, 1.45], [0, 1.85], [-.3, 1.45], [-.45, 1.1]], .16, Vector3(0, .68, -.4), Vector3(0, PI / 2, 0), .02)
			B(n, "scarfred", Vector3(.6, .95, .03), Vector3(0, 1.25, -.31))
			for x: int in [-1, 1]:
				B(n, stone(.23), Vector3(.14, .35, .7), Vector3(x * .44, .86, -.02))
				skull(n, Vector3(x * .44, 1.1, .28), 0, 0, .75)
				V(n, "gilt", [[0, .05], [.08, .03], [.16, .05], [.3, 0]], Vector3(x * .42, 1.75, -.4), Vector3(), 18)
				for k in 5:
					W(n, stone(.2), func(t: float) -> float: return .028 * (1 - t) + .003, [Vector3(x * .4, 1.0 + k * .22, -.42), Vector3(x * (.6 + .04 * k), 1.15 + k * .24, -.45), Vector3(x * (.68 + .04 * k), 1.45 + k * .22, -.38)], 7, 12)
			O(n, "l_red", .045, Vector3(0, 2.2, -.31), Vector3(1, 1.4, .5))
			lamp(n, Color(1, .2, .08), 1.2, 3.5, Vector3(0, 2.1, .2))
		"cas_armour":
			B(n, wood(.13), Vector3(.6, .12, .6), Vector3(0, .06, 0))
			for x: int in [-1, 1]:
				V(n, K(Color(.62, .65, .7), .28, .95), [[0, .06], [.3, .075], [.36, .085], [.4, .07], [.75, .1], [.78, 0]], Vector3(x * .12, .18, 0), Vector3(), 22)
				S(n, K(Color(.62, .65, .7), .28, .95), [[-.1, 0], [.2, 0], [.08, .1], [-.09, .12]], .11, Vector3(x * .12, .12, .02), Vector3(), .015)
				O(n, K(Color(.62, .65, .7), .28, .95), .08, Vector3(x * .12, .57, .04), Vector3(1, 1, .9), 20)
				O(n, K(Color(.62, .65, .7), .28, .95), .14, Vector3(x * .27, 1.5, 0), Vector3(1, .8, 1.05), 24)
				W(n, K(Color(.62, .65, .7), .28, .95), .055, [Vector3(x * .3, 1.45, 0), Vector3(x * .37, 1.2, .02), Vector3(x * .22, 1.03, .22)], 10, 16)
				O(n, K(Color(.62, .65, .7), .28, .95), .065, Vector3(x * .37, 1.2, .02), Vector3.ONE, 16)
				O(n, K(Color(.62, .65, .7), .28, .95), .06, Vector3(x * .1, 1.03, .27), Vector3.ONE, 16)
			V(n, K(Color(.62, .65, .7), .28, .95), [[0, .22], [.12, .16], [.2, .17], [.42, .22], [.58, .18], [.64, .08], [.64, 0]], Vector3(0, .95, 0), Vector3(), 34)
			V(n, K(Color(.62, .65, .7), .28, .95), [[0, .09], [.06, .13], [.2, .13], [.3, .08], [.34, 0]], Vector3(0, 1.58, 0), Vector3(), 28)
			B(n, "_void", Vector3(.2, .02, .05), Vector3(0, 1.76, .115))
			for x: int in [-1, 1]:
				O(n, "l_red", .01, Vector3(x * .045, 1.76, .135), Vector3.ONE, 8)
			for i in 6:
				B(n, "_void", Vector3(.008, .05, .01), Vector3(-.05 + i * .02, 1.67, .128))
			W(n, "scarfred", .035, [Vector3(0, 1.9, -.02), Vector3(0, 2.05, -.12), Vector3(0, 1.95, -.28), Vector3(0, 1.75, -.32)], 8, 18)
			S(n, "sawsteel", [[-.035, 0], [.035, 0], [.028, .85], [0, .92], [-.028, .85]], .01, Vector3(0, 1.0, .33), Vector3(PI, PI / 2, 0), .003)
			L(n, "gilt", .016, Vector3(-.13, 1.02, .33), Vector3(.13, 1.02, .33))
			L(n, "strapping", .016, Vector3(0, 1.02, .33), Vector3(0, 1.2, .33))
		"cas_maiden":
			V(n, "scrap", [[0, .4], [.2, .42], [.9, .34], [1.35, .4], [1.55, .24], [1.62, .15]], Vector3(0, 0, -.1), Vector3(), 30)
			O(n, "scrap", .19, Vector3(0, 1.78, -.1), Vector3(.95, 1.15, 1))
			B(n, "_void", Vector3(.5, 1.3, .02), Vector3(0, .8, .28))
			for s: int in [-1, 1]:
				var k := Node3D.new()
				k.position = Vector3(s * .38, 0, .25)
				k.rotation.y = s * 1.25
				n.add_child(k)
				B(k, "scrap", Vector3(.36, 1.45, .06), Vector3(-s * .18, .78, 0))
				for i in 12:
					V(k, "sawsteel", [[0, .016], [.17, 0]], Vector3(-s * (.08 + .1 * (i % 3)), .25 + (i / 3) * .33, -.03), Vector3(-PI / 2, 0, 0), 10)
				for y: float in [.3, .8, 1.3]:
					B(k, "cast", Vector3(.37, .05, .08), Vector3(-s * .18, y, .01))
			for x: int in [-1, 1]:
				O(n, "_void", .025, Vector3(x * .06, 1.82, .07))
				W(n, "ivred", .007, [Vector3(x * .06, 1.8, .085), Vector3(x * .065, 1.7, .09), Vector3(x * .06, 1.62, .07)])
			W(n, "_void", .008, [Vector3(-.06, 1.7, .075), Vector3(0, 1.685, .09), Vector3(.06, 1.7, .075)])
			blood(n, .9, Vector3(0, .02, .65))
		"cas_banquet":
			table(n, wood(.13), 2.0, .8, .8, wood(.1))
			B(n, "scarfred", Vector3(1.9, .006, .35), Vector3(0, .803, 0))
			M(n, "bronze", .17, Vector3(0, .92, 0), Vector3(1.5, .8, 1), .3)
			O(n, "bronze", .09, Vector3(.27, .95, 0), Vector3(1.2, .9, .9))
			O(n, "medred", .03, Vector3(.38, .93, 0))
			B(n, "tin", Vector3(.7, .015, .42), Vector3(.05, .81, 0))
			for x: float in [-.75, .75]:
				V(n, "gilt", [[0, .09], [.03, .04], [.25, .015], [.28, .05]], Vector3(x, .8, 0))
				candle_(n, Vector3(x, 1.08, 0), .1)
			for i in 6:
				var q := Vector3(-.65 + (i % 3) * .6, .8, -.27 if i < 3 else .27)
				C(n, "tin", .11, .01, q)
				V(n, "gilt", [[0, .035], [.01, .012], [.07, .012], [.1, .04], [.17, .045], [.16, .035]], q + Vector3(.17, 0, 0), Vector3(), 18)
				if i % 2:
					O(n, "eyewhite", .025, q + Vector3(0, .035, 0), Vector3.ONE, 14)
					O(n, "pupil", .012, q + Vector3(.005, .054, .01), Vector3.ONE, 10)
				else:
					bone(n, q + Vector3(-.06, .025, 0), q + Vector3(.06, .025, .03), .012)
		"cas_catapult":
			for x: int in [-1, 1]:
				B(n, wood(.14), Vector3(.12, .14, 2.2), Vector3(x * .45, .35, 0))
				for z: float in [-.85, .85]:
					C(n, wood(.16), .33, .09, Vector3(x * .57 - .045, .33, z), Vector3(0, 0, -PI / 2), 28)
					R(n, "cast", .33, .018, Vector3(x * .57, .33, z), Vector3(0, PI / 2, 0))
				L(n, wood(.14), .06, Vector3(x * .45, .4, .3), Vector3(x * .45, 1.4, .3))
				L(n, wood(.13), .045, Vector3(x * .45, .42, .95), Vector3(x * .45, 1.3, .32))
			L(n, wood(.13), .06, Vector3(-.55, 1.4, .3), Vector3(.55, 1.4, .3))
			B(n, "strapping", Vector3(.3, .16, .16), Vector3(0, 1.4, .3))
			L(n, "cord", .09, Vector3(-.45, .45, .2), Vector3(.45, .45, .2))
			W(n, wood(.17), .05, [Vector3(0, .45, .2), Vector3(0, .62, -.5), Vector3(0, .75, -1.15)])
			V(n, wood(.15), [[0, .08], [.03, .2], [.14, .24], [.14, .21], [.05, .15], [.04, 0]], Vector3(0, .72, -1.3))
			for i in 4:
				skull(n, Vector3(cos(i * 1.6) * .09, .87 + .04 * (i % 2), -1.3 + sin(i * 1.6) * .09), i, .2, .72)
			rope(n, Vector3(0, .72, -.95), Vector3(0, .42, -.95), 0, .014)
		"cas_well":
			for j in 4:
				for i in 14:
					var a := (i + .5 * (j % 2)) * TAU / 14
					B(n, stone(.27 + .03 * ((i * 3 + j) % 4)), Vector3(.27, .17, .18), Vector3(cos(a) * .62, .09 + j * .175, sin(a) * .62), Vector3(0, PI / 2 - a, 0))
			C(n, "_void", .54, .02, Vector3(0, .45, 0), Vector3(), 34)
			for x: int in [-1, 1]:
				L(n, wood(.13), .05, Vector3(x * .66, 0, 0), Vector3(x * .66, 1.85, 0))
			for s: int in [-1, 1]:
				B(n, wood(.16), Vector3(1.6, .04, .62), Vector3(0, 1.92, s * .25), Vector3(s * .6, 0, 0))
			L(n, wood(.18), .06, Vector3(-.66, 1.35, 0), Vector3(.66, 1.35, 0))
			W(n, "cast", .016, [Vector3(.66, 1.35, 0), Vector3(.82, 1.35, 0), Vector3(.82, 1.12, 0), Vector3(.95, 1.12, 0)])
			L(n, "cord", .013, Vector3(0, 1.35, .06), Vector3(0, .95, .06))
			V(n, wood(.17), [[0, 0], [0, .1], [.22, .13], [.22, .11], [.03, 0]], Vector3(0, .7, .06))
			W(n, "cast", .007, [Vector3(-.12, .9, .06), Vector3(0, .99, .06), Vector3(.12, .9, .06)])
			for i in 4:
				bone(n, Vector3(.25 + i * .03, .72, .55), Vector3(.24 + i * .035, .74, .68), .01)
			lamp(n, Color(.3, 1, .4), 1.0, 2.5, Vector3(0, .6, 0))
		"cas_forge":
			for i in 12:
				M(n, stone(.23), .2, Vector3(-.75 + (i % 6) * .3, .15 + (i / 6) * .3, -.1), Vector3(1, .85, 1.6), .5, i, 20)
			B(n, stone(.2), Vector3(1.8, .08, .8), Vector3(0, .64, -.05))
			for i in 14:
				M(n, "ember" if i % 2 else "soot", .08, Vector3(-.4 + .3 * sin(i * 2.0), .71, -.05 + .2 * cos(i * 3.0)), Vector3.ONE, .9, i, 12)
			fire(n, Vector3(-.4, .75, -.05), .4)
			S(n, stone(.22), [[-.4, 0], [.35, 0], [.1, .6], [.1, 1.3], [-.3, 1.3], [-.35, .6]], 1.0, Vector3(-.35, 1.35, -.1), Vector3(), .03)
			for x: int in [-1, 1]:
				L(n, "cast", .03, Vector3(-.35 + x * .45, .66, .22), Vector3(-.35 + x * .45, 1.4, .22))
			L(n, "l_orange", .012, Vector3(-.3, .76, .1), Vector3(-.1, .74, .4))
			B(n, wood(.13), Vector3(.35, .5, .35), Vector3(.75, .25, .65))
			S(n, "cast", [[-.12, 0], [.12, 0], [.07, .1], [.09, .16], [.3, .2], [.16, .27], [-.2, .27], [-.2, .18], [-.07, .1]], .15, Vector3(.75, .5, .65), Vector3(0, PI / 2, 0), .012)
			L(n, wood(.2), .014, Vector3(.65, .8, .6), Vector3(.95, .8, .72))
			B(n, "cast", Vector3(.07, .08, .14), Vector3(.68, .81, .61), Vector3(0, .4, 0))
			S(n, "sawsteel", [[-.03, 0], [.03, 0], [.02, .6], [0, .66], [-.02, .6]], .01, Vector3(.35, .69, .2), Vector3(PI / 2, 0, .5), .003)
		"cas_gibbet":
			L(n, wood(.12), .07, Vector3(-.5, 0, 0), Vector3(-.5, 2.9, 0))
			L(n, wood(.12), .055, Vector3(-.6, 2.8, 0), Vector3(.4, 2.8, 0))
			L(n, wood(.12), .04, Vector3(-.5, 2.3, 0), Vector3(-.05, 2.8, 0))
			var h := hub(n, ["swing", .8, .08], Vector3(.25, 2.76, 0))
			L(h, "cast", .012, Vector3(), Vector3(0, -.35, 0))
			for i in 8:
				var a := i * TAU / 8
				W(h, "scrap", .012, [Vector3(0, -.35, 0), Vector3(cos(a) * .2, -.45, sin(a) * .2), Vector3(cos(a) * .27, -.9, sin(a) * .27), Vector3(cos(a) * .24, -1.6, sin(a) * .24), Vector3(0, -1.75, 0)], 6, 22)
			for y: float in [-.6, -1.05, -1.5]:
				hoop(h, "scrap", .265 if y != -.6 else .24, .013, Vector3(0, y, 0))
			skel(h, Vector3(0, -1.5, 0), Vector3(.02, -.95, .05), [Vector3(.03, -.8, .1), .3, .6], Vector3(1, 0, 0), [[Vector3(.25, -1.15, .1), Vector3(.3, -.85, .15)], [Vector3(-.2, -1.25, .1), Vector3(-.1, -1.45, .2)]], [[Vector3(.12, -1.3, .22), Vector3(.12, -1.7, .2)], [Vector3(-.12, -1.35, .22), Vector3(-.15, -1.72, .15)]])
			S(n, "ink", [[-.13, 0], [.02, .03], [.12, .0], [.18, .05], [.1, .1], [0, .1], [-.1, .06]], .06, Vector3(-.35, 2.86, 0), Vector3(0, PI / 2, 0), .02)
		"cas_banner":
			L(n, wood(.13), .03, Vector3(-.65, 2.35, .1), Vector3(.65, 2.35, .1))
			for x: int in [-1, 1]:
				O(n, "gilt", .045, Vector3(x * .66, 2.35, .1))
				L(n, "cast", .014, Vector3(x * .45, 2.35, .0), Vector3(x * .45, 2.35, .1))
			sheet_(n, "scarfred", 1.1, 1.8, func(x: float, _z: float) -> float: return .03 * sin(x * 14), Vector3(0, 1.44, .1), Vector3(PI / 2, 0, 0), 40)
			for x: int in [-1, 1]:
				S(n, "scarfred", [[-.275, 0], [.275, 0], [0, -.35]], .012, Vector3(x * .275, .55, .1), Vector3(0, PI / 2, 0), .003)
				B(n, "gilt", Vector3(.03, 1.8, .012), Vector3(x * .52, 1.44, .125))
			R(n, "gilt", .28, .018, Vector3(0, 1.55, .15))
			for i in 8:
				var a := i * TAU / 8
				W(n, "gilt", .014, [Vector3(cos(a) * .08, 1.55 + sin(a) * .08, .15), Vector3(cos(a + .3) * .2, 1.55 + sin(a + .3) * .2, .15), Vector3(cos(a + .15) * .38, 1.55 + sin(a + .15) * .38, .15)], 6, 14)
			O(n, "gilt", .08, Vector3(0, 1.55, .14), Vector3(1, 1, .4))
			O(n, "ivred", .035, Vector3(0, 1.55, .17), Vector3(.5, 1, .4))
		"cas_library":
			for x: int in [-1, 1]:
				B(n, wood(.12), Vector3(.07, 2.3, .45), Vector3(x * .85, 1.15, 0))
			B(n, wood(.13), Vector3(1.85, .09, .52), Vector3(0, 2.33, 0))
			B(n, wood(.1), Vector3(1.7, 2.3, .04), Vector3(0, 1.15, -.0))
			for r_ in 6:
				B(n, wood(.13), Vector3(1.7, .04, .42), Vector3(0, .08 + r_ * .37, 0))
				for z: int in [-1, 1]:
					var x := -.8
					var i := 0
					while x < .74:
						var w := .035 + .03 * fposmod(sin(i * 12.9 + r_ * 4.1 + z) * 43.7, 1)
						var h := .2 + .09 * fposmod(sin(i * 7.3 + r_) * 91.3, 1)
						if (i + r_ * 5) % 13 != 4:
							B(n, K([Color(.18, .03, .02), Color(.03, .07, .04), Color(.05, .05, .1), Color(.14, .08, .03)][(i * 3 + r_) % 4], .7), Vector3(w - .004, h, .15), Vector3(x + w / 2, .1 + r_ * .37 + h / 2, z * .12), Vector3(0, 0, 0))
							if i % 3 == 0:
								B(n, "gilt", Vector3(w - .002, .008, .004), Vector3(x + w / 2, .1 + r_ * .37 + h * .75, z * .197))
						x += w
						i += 1
			L(n, wood(.2), .022, Vector3(.3, 0, .75), Vector3(.3, 2.2, .3))
			L(n, wood(.2), .022, Vector3(.65, 0, .75), Vector3(.65, 2.2, .3))
			for i in 7:
				L(n, wood(.2), .015, Vector3(.3, .25 + i * .28, .7 - i * .057), Vector3(.65, .25 + i * .28, .7 - i * .057))
			candle_(n, Vector3(-.6, 2.37, .1), .1)
