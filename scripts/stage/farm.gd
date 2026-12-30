extends Lore
## Something got in with the animals.
static func dirt_() -> Material: return K(Color(.1, .07, .045), .98)
static func hay(n: Node3D, p: Vector3, s: Vector3, yaw := 0.0) -> void:
	var h := Node3D.new()
	h.position = p
	h.rotation.y = yaw
	n.add_child(h)
	M(h, K(Color(.42, .31, .1), 1), .5, Vector3(0, s.y / 2, 0), Vector3(s.x, s.y, s.z), .12, 5, 30)
	B(h, K(Color(.38, .28, .09), 1), s * .93, Vector3(0, s.y / 2, 0))
	for i in 40:
		var a := i * 2.4
		L(h, K(Color(.55, .42, .15), 1), .004, Vector3(cos(a) * s.x * .46, .03 + s.y * fposmod(i * .37, .95), sin(a) * s.z * .46), Vector3(cos(a + .15) * s.x * .56, .02 + s.y * fposmod(i * .37, .95), sin(a + .15) * s.z * .56))
	for x: int in [-1, 1]:
		B(h, "cord", Vector3(.014, s.y * 1.01, s.z * 1.01), Vector3(x * s.x * .25, s.y / 2, 0))
static func build(n: Node3D, id: String) -> void:
	match id:
		"farm_tractor":
			for x: int in [-1, 1]:
				tyre(n, Vector3(x * .72, .68, -.6), .68, .32, "medred")
				tyre(n, Vector3(x * .55, .38, .95), .38, .2, "medred")
				for i in 18:
					var a := i * TAU / 18
					B(n, "polymer", Vector3(.3, .05, .07), Vector3(x * .72, .68 + cos(a) * .68, -.6 + sin(a) * .68), Vector3(-a, x * .4, 0))
				S(n, "cylgreen", [[-.72, 0], [.55, 0], [.4, .2], [0, .32], [-.4, .3], [-.65, .16]], .32, Vector3(x * .72, 1.18, -.6), Vector3(), .03)
			S(n, "cylgreen", [[0, 0], [1.25, 0], [1.25, .48], [1.1, .56], [0, .6]], .55, Vector3(0, .62, -.05), Vector3(), .05)
			B(n, "ink", Vector3(.42, .38, .02), Vector3(0, .87, 1.21))
			for i in 7:
				B(n, "satin", Vector3(.4, .012, .02), Vector3(0, .72 + i * .05, 1.222))
			L(n, "cast", .035, Vector3(.16, 1.15, .7), Vector3(.16, 1.85, .7))
			B(n, "cast", Vector3(.3, .3, 1.3), Vector3(0, .55, -.3))
			C(n, "cast", .1, 1.3, Vector3(-.65, .68, -.6), Vector3(0, 0, -PI / 2))
			B(n, "cast", Vector3(.46, .42, .46), Vector3(0, .7, -.6))
			C(n, "cast", .05, 1.0, Vector3(-.5, .38, .95), Vector3(0, 0, -PI / 2))
			B(n, "cast", Vector3(.16, .3, .16), Vector3(0, .5, .95))
			for x: int in [-1, 1]:
				B(n, "cylgreen", Vector3(.3, .04, .62), Vector3(x * .42, .98, -.5))
			S(n, "hide", [[-.2, 0], [.18, 0], [.18, .06], [-.12, .08], [-.2, .3], [-.26, .3]], .42, Vector3(0, 1.12, -.65), Vector3(), .02)
			R(n, "ink", .2, .018, Vector3(0, 1.45, -.18), Vector3(.7, 0, 0))
			L(n, "ink", .02, Vector3(0, 1.45, -.18), Vector3(0, 1.15, .05))
			for x: int in [-1, 1]:
				C(n, "l_white", .06, .05, Vector3(x * .22, 1.17, 1.13), Vector3(PI / 2, 0, 0))
			lamp(n, Color(1, .9, .7), 1.4, 6, Vector3(0, 1.2, 1.5))
		"farm_trough":
			S(n, "tin", [[-.26, .4], [-.18, .08], [.18, .08], [.26, .4], [.23, .4], [.15, .11], [-.15, .11], [-.23, .4]], 1.6, Vector3(), Vector3(), .006)
			for x: int in [-1, 1]:
				S(n, "tin", [[-.26, .4], [-.18, .08], [.18, .08], [.26, .4]], .02, Vector3(x * .8, 0, 0), Vector3(), .004)
				B(n, wood(.13), Vector3(.08, .12, .5), Vector3(x * .6, .06, 0))
			B(n, "ivred", Vector3(1.56, .02, .4), Vector3(0, .32, 0))
			for i in 9:
				M(n, ["sinew", "bone", "sinew"][i % 3], .07, Vector3(-.65 + i * .16, .33, .1 * sin(i * 2.3)), Vector3(1.3, .6, .9), .8, i, 18)
			skull(n, Vector3(.2, .38, 0), .7, -.4, .8)
			B(n, "medred", Vector3(.12, .06, .003), Vector3(-.5, .25, .22), Vector3(-.25, 0, 0))
		"farm_coop":
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					B(n, wood(.14), Vector3(.07, 1.5, .07), Vector3(x * .7, .75, z * .45))
			B(n, wood(.19), Vector3(1.4, .05, .95), Vector3(0, .55, 0))
			for i in 6:
				for z: int in [-1, 1]:
					if z > 0 and i in [2, 3]:
						continue
					B(n, wood(.19 + .02 * (i % 3)), Vector3(.22, .85, .025), Vector3(-.58 + i * .232, 1.0, z * .46))
			for x: int in [-1, 1]:
				B(n, wood(.18), Vector3(.03, .85, .9), Vector3(x * .7, 1.0, 0))
				S(n, "scrap", [[-.62, 0], [0, .42], [0, .46], [-.66, .02]] if x < 0 else [[.62, 0], [.66, .02], [0, .46], [0, .42]], 1.7, Vector3(0, 1.42, 0), Vector3(), .004)
			B(n, "_void", Vector3(.42, .8, .02), Vector3(0, 1.0, .42))
			B(n, wood(.16), Vector3(.35, .03, .95), Vector3(0, .28, .85), Vector3(.6, 0, 0))
			for i in 6:
				B(n, wood(.12), Vector3(.33, .025, .03), Vector3(0, .1 + i * .08, 1.17 - i * .117), Vector3(.6, 0, 0))
			for i in 26:
				S(n, "ivory", [[-.05, 0], [0, .012], [.06, 0], [0, -.012]], .003, Vector3(.7 * sin(i * 3.1), .02 + .002 * i, .9 + .4 * cos(i * 1.9)), Vector3(0, i, PI / 2), .0005)
			for k: int in [-1, 1]:
				O(n, "l_red", .02, Vector3(k * .05, 1.05, .435), Vector3.ONE, 10)
			blood(n, .6, Vector3(.1, .015, 1.0))
		"farm_scale":
			B(n, "cast", Vector3(1.0, .1, .8), Vector3(0, .05, 0))
			B(n, "sawsteel", Vector3(.9, .03, .7), Vector3(0, .12, 0))
			B(n, "cast", Vector3(.1, 1.3, .12), Vector3(-.42, .75, -.3))
			C(n, "ivory", .26, .06, Vector3(-.42, 1.5, -.27), Vector3(PI / 2, 0, 0), 40)
			R(n, "cast", .26, .02, Vector3(-.42, 1.5, -.21))
			for i in 24:
				var a := i * TAU / 24
				B(n, "ink", Vector3(.005, .03 if i % 6 else .05, .003), Vector3(-.42 + sin(a) * .21, 1.5 + cos(a) * .21, -.207), Vector3(0, 0, -a))
			B(n, "medred", Vector3(.008, .2, .004), Vector3(-.36, 1.42, -.2), Vector3(0, 0, .65 + PI))
			M(n, "sinew", .3, Vector3(.1, .3, .02), Vector3(1.1, .6, .8), .5, 4)
			W(n, "cord", .014, [Vector3(-.15, .3, .1), Vector3(-.05, .5, .1), Vector3(.1, .52, 0), Vector3(.25, .45, -.1), Vector3(.35, .2, -.15)])
		"farm_beehives":
			for i in 3:
				var x := -.65 + i * .65
				for a: int in [-1, 1]:
					for b: int in [-1, 1]:
						L(n, wood(.13), .02, Vector3(x + a * .18, 0, b * .18), Vector3(x + a * .18, .25, b * .18))
				for k in 2 + i % 2:
					B(n, ["ivory", "teal", "dozer"][i], Vector3(.46, .25, .46), Vector3(x, .38 + k * .27, 0), Vector3(0, .03 * k, 0))
					for z: int in [-1, 1]:
						B(n, "ink", Vector3(.12, .03, .01), Vector3(x, .42 + k * .27, z * .232))
				B(n, "tin", Vector3(.52, .05, .52), Vector3(x, .54 + (1 + i % 2) * .27, 0))
				B(n, "_void", Vector3(.3, .025, .02), Vector3(x, .275, .23))
				for k in 8:
					var h: Node3D = hub(n, ["shake", 5.0 + k * 1.3 + i, .12], Vector3(x + .2 * sin(k * 2.0), .4 + k * .09, .4 + .1 * cos(k * 3.0)))
					O(h, "hazard", .012, Vector3(), Vector3(1, .8, 1.5), 8)
			M(n, "amberlit", .12, Vector3(.65, .3, .28), Vector3(1, 1.6, .5), .6)
		"farm_plough":
			W(n, "scrap", .045, [Vector3(0, .6, -1.0), Vector3(0, .62, -.2), Vector3(0, .7, .5), Vector3(0, .5, .8)], 10, 26)
			for i in 3:
				S(n, "sawsteel", [[-.25, 0], [.2, .02], [.12, .28], [-.1, .4], [-.2, .3]], .03, Vector3(-.16 + i * .16, .04, -.7 + i * .5), Vector3(0, .55, -.2), .008)
				L(n, "scrap", .025, Vector3(-.08 + i * .08, .3, -.65 + i * .5), Vector3(0, .62, -.6 + i * .45))
			for x: int in [-1, 1]:
				L(n, wood(.15), .025, Vector3(x * .06, .6, -.8), Vector3(x * .32, .95, -1.45))
			R(n, "scrap", .28, .025, Vector3(.35, .3, .6), Vector3(0, PI / 2, 0))
			for i in 8:
				L(n, "scrap", .01, Vector3(.35, .3, .6), Vector3(.35, .3 + cos(i * TAU / 8) * .27, .6 + sin(i * TAU / 8) * .27))
			for i in 10:
				M(n, dirt_(), .13, Vector3(.2 * sin(i * 3.0), .02, -1.1 + i * .22), Vector3(1.3, .6, 1), .9, i, 18)
			W(n, "medcloth", .02, [Vector3(-.2, .12, -.5), Vector3(-.3, .25, -.4), Vector3(-.45, .1, -.35), Vector3(-.55, .03, -.5)])
		"farm_silo":
			C(n, "tin", .95, 3.4, Vector3(0, .1, 0), Vector3(), 44)
			for i in 12:
				hoop(n, "satin", .96, .014, Vector3(0, .25 + i * .28, 0))
			C(n, stone(.3), 1.02, .12, Vector3(), Vector3(), 44)
			V(n, "satin", [[0, .98], [.35, .7], [.6, .3], [.68, .12], [.76, .12], [.78, 0]], Vector3(0, 3.5, 0), Vector3(), 44)
			for x: int in [-1, 1]:
				L(n, "cast", .018, Vector3(x * .16, .1, 1.05), Vector3(x * .16, 3.6, 1.05))
			for i in 13:
				L(n, "cast", .014, Vector3(-.16, .3 + i * .26, 1.05), Vector3(.16, .3 + i * .26, 1.05))
			B(n, "scrap", Vector3(.5, .7, .06), Vector3(-.55, .5, .78), Vector3(0, -.62, 0))
			for i in 9:
				M(n, K(Color(.5, .36, .1), 1), .14, Vector3(-.72 + .2 * sin(i * 2.0), .04, 1.05 + .06 * i), Vector3(1.2, .5, 1), .7, i, 16)
			for i in 4:
				bone(n, Vector3(-.75 + i * .02, .1, 1.1), Vector3(-.72 + i * .035, .22, 1.17 + .01 * i), .008)
		"farm_churns":
			for i in 5:
				var q := Vector3(-.5 + (i % 3) * .42, 0, -.18 + (i / 3) * .42)
				var o := Vector3() if i != 4 else Vector3(PI / 2, .6, 0)
				if i == 4:
					q.y = .17
				V(n, "sawsteel", [[0, 0], [0, .16], [.03, .17], [.42, .17], [.52, .1], [.6, .1], [.62, .13], [.66, .13], [.68, 0]], q, o, 30)
				if i != 4:
					for s: int in [-1, 1]:
						W(n, "sawsteel", .012, [q + Vector3(s * .16, .42, 0), q + Vector3(s * .24, .45, 0), q + Vector3(s * .2, .54, 0), q + Vector3(s * .11, .53, 0)])
			stain(n, Color(.22, .02, .02), .5, Vector3(.35, .01, .75), Vector3(1, 1, .8), .15)
		"farm_haystack":
			hay(n, Vector3(-.5, 0, 0), Vector3(.95, .45, .5))
			hay(n, Vector3(.5, 0, .05), Vector3(.95, .45, .5), .06)
			hay(n, Vector3(0, .45, 0), Vector3(.95, .45, .5), -.1)
			for i in 4:
				L(n, "cast", .007, Vector3(-.09 + i * .06, .92, .1), Vector3(-.09 + i * .06, 1.2, .16))
			L(n, "cast", .012, Vector3(-.1, 1.2, .16), Vector3(.1, 1.2, .16))
			L(n, wood(.2), .018, Vector3(0, 1.2, .16), Vector3(.05, 2.1, .38))
			W(n, "ivred", .01, [Vector3(0, .9, .22), Vector3(.02, .7, .27), Vector3(0, .5, .28), Vector3(.03, .3, .3)])
			S(n, "hide", [[-.1, 0], [.14, 0], [.12, .06], [.0, .09], [-.03, .26], [-.1, .26]], .1, Vector3(.35, .52, .32), Vector3(1.3, .2, 0), .02)
		"farm_scythe":
			for x: float in [-.7, .7]:
				B(n, wood(.13), Vector3(.09, 1.6, .09), Vector3(x, .8, 0))
			B(n, wood(.15), Vector3(1.6, .14, .05), Vector3(0, 1.45, 0))
			B(n, wood(.15), Vector3(1.6, .1, .05), Vector3(0, .35, 0))
			W(n, wood(.2), .017, [Vector3(-.45, .05, .1), Vector3(-.47, .7, .12), Vector3(-.4, 1.5, .08), Vector3(-.42, 1.8, .05)])
			W(n, "sawsteel", func(t: float) -> float: return .035 * (1 - t) + .004, [Vector3(-.42, 1.78, .06), Vector3(-.1, 1.85, .1), Vector3(.2, 1.72, .15), Vector3(.38, 1.45, .2)], 6, 26)
			L(n, wood(.2), .016, Vector3(.0, .05, .1), Vector3(.0, 1.2, .07))
			S(n, "cast", [[-.11, 0], [.11, 0], [.1, .26], [0, .32], [-.1, .26]], .015, Vector3(0, 1.15, .07), Vector3(0, PI / 2, 0), .003)
			L(n, wood(.2), .016, Vector3(.35, .05, .1), Vector3(.35, 1.25, .07))
			L(n, "cast", .012, Vector3(.2, 1.25, .07), Vector3(.5, 1.25, .07))
			for i in 7:
				L(n, "cast", .006, Vector3(.2 + i * .05, 1.25, .07), Vector3(.2 + i * .05, 1.35, .1))
			rope(n, Vector3(.6, 1.42, .05), Vector3(.62, 1.4, .06), .5, .014)
			blood(n, .4, Vector3(-.3, .015, .35))
		"farm_pens":
			for x: float in [-.95, 0, .95]:
				for z: int in [-1, 1]:
					B(n, wood(.12), Vector3(.09, .95, .09), Vector3(x, .47, z * .6))
			for y: float in [.25, .5, .75]:
				for z: int in [-1, 1]:
					if z > 0 and y > .3:
						B(n, wood(.17), Vector3(.95, .1, .03), Vector3(-.47, y, .62))
						B(n, wood(.17), Vector3(.7, .1, .03), Vector3(.5, y * .5, .8), Vector3(.7, .3, .5))
					else:
						B(n, wood(.17), Vector3(1.95, .1, .03), Vector3(0, y, z * .62))
				for x: int in [-1, 1]:
					B(n, wood(.16), Vector3(.03, .1, 1.2), Vector3(x * .97, y, 0))
			M(n, K(Color(.42, .31, .1), 1), .9, Vector3(0, .0, 0), Vector3(1, .1, .6), .8, 3)
			M(n, K(Color(.5, .3, .28), .5), .3, Vector3(-.3, .2, 0), Vector3(1.5, .75, .8), .25, 7)
			M(n, K(Color(.5, .3, .28), .5), .16, Vector3(-.75, .17, .08), Vector3(1, .95, .9), .2, 8)
			C(n, "sinew", .055, .07, Vector3(-.96, .15, .1), Vector3(0, 0, PI / 2), 16)
			for z: int in [-1, 1]:
				S(n, "sinew", [[-.05, 0], [.05, 0], [0, .1]], .015, Vector3(-.72, .28, .08 + z * .08), Vector3(.0, PI / 2, .4), .003)
			M(n, "vein", .13, Vector3(-.2, .3, .16), Vector3(1.4, .7, .6), .9, 2)
		"farm_windvane":
			L(n, "cast", .025, Vector3(0, 0, 0), Vector3(0, 2.1, 0))
			V(n, stone(.28), [[0, 0], [0, .3], [.15, .28], [.2, .08], [.22, 0]])
			for i in 4:
				var a := i * PI / 2
				L(n, "cast", .012, Vector3(0, 1.7, 0), Vector3(sin(a) * .42, 1.7, cos(a) * .42))
				T(n, "SENW"[i], .13, "gilt", Vector3(sin(a) * .5 - .03, 1.65, cos(a) * .5))
			var h := hub(n, ["sweep", .7, 1.2], Vector3(0, 2.1, 0))
			L(h, "cast", .012, Vector3(0, 0, -.5), Vector3(0, 0, .5))
			S(h, "bronze", [[.5, -.05], [.62, 0], [.5, .05]], .012, Vector3(), Vector3(), .002)
			S(h, "bronze", [[-.3, .0], [-.1, .02], [.1, .02], [.2, .12], [.3, .33], [.24, .36], [.2, .28], [.12, .22], [-.08, .2], [-.24, .4], [-.36, .36], [-.28, .22]], .014, Vector3(0, .02, 0), Vector3(), .003)
			O(h, "l_red", .012, Vector3(.01, .33, .26), Vector3.ONE, 8)
