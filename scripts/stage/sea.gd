extends Lore
## The boat came back without a crew.
static func build(n: Node3D, id: String) -> void:
	match id:
		"sea_anchor":
			L(n, "scrap", .06, Vector3(0, .25, 0), Vector3(0, 1.75, -.25))
			W(n, "scrap", .07, [Vector3(-.75, .75, .02), Vector3(-.55, .32, .02), Vector3(0, .12, .02), Vector3(.55, .32, .02), Vector3(.75, .75, .02)], 12, 34)
			for x: int in [-1, 1]:
				S(n, "scrap", [[-.13, 0], [.13, 0], [0, .3]], .04, Vector3(x * .74, .62, .02), Vector3(0, PI / 2, x * -.35), .01)
			L(n, "scrap", .045, Vector3(-.5, 1.5, -.21), Vector3(.5, 1.5, -.21))
			for x: int in [-1, 1]:
				O(n, "scrap", .075, Vector3(x * .5, 1.5, -.21))
			R(n, "scrap", .13, .03, Vector3(0, 1.88, -.27))
			var way := Curve3D.new()
			for q: Array in [[0, 1.76, -.27, .12, -.1, -.1], [.3, .7, -.42, .08, -.35, 0], [.55, .05, -.38, .2, 0, .1], [.85, .04, 0, -.05, 0, .25], [.5, .04, .4, -.2, 0, 0], [.25, .05, .3, 0, 0, -.1]]:
				way.add_point(Vector3(q[0], q[1], q[2]), -Vector3(q[3], q[4], q[5]), Vector3(q[3], q[4], q[5]))
			var links := int(way.get_baked_length() / .092)
			for i in links:
				var a := way.sample_baked(i * .092)
				var u := (way.sample_baked(i * .092 + .05) - a).normalized()
				var w := u.cross(Vector3.UP if absf(u.y) < .8 else Vector3.RIGHT).normalized()
				if i % 2: w = u.cross(w)
				R(n, "scrap", .058, .016, a, Basis(u, w.cross(u), w).get_euler(), 16)
			M(n, "barnacle", .13, Vector3(-.3, .22, .05), Vector3(1.4, .7, .8), 1.0, 2)
		"sea_wheel":
			B(n, wood(.13), Vector3(.35, .9, .3), Vector3(0, .45, -.1))
			B(n, wood(.17), Vector3(.45, .06, .4), Vector3(0, .92, -.1))
			V(n, "brassy", [[0, .11], [.12, .11], [.16, .1], [.2, 0]], Vector3(0, .95, -.12))
			C(n, "l_lime", .07, .004, Vector3(0, 1.152, -.12))
			var h := hub(n, ["rock", .5, .5], Vector3(0, .85, .16))
			R(h, wood(.2), .5, .035, Vector3(), Vector3(), 50)
			R(h, "brassy", .5, .012, Vector3(0, 0, .034), Vector3(), 50)
			C(h, "brassy", .1, .08, Vector3(0, 0, -.04), Vector3(PI / 2, 0, 0))
			for i in 8:
				var a := i * TAU / 8
				var d := Vector3(cos(a), sin(a), 0)
				L(h, wood(.21), .018, d * .08, d * .5)
				V(h, wood(.23), [[0, .014], [.05, .026], [.12, .02], [.16, .012], [.17, 0]], d * .52, Vector3(0, 0, a - PI / 2), 12)
			for i in 4:
				bone(h, Vector3(.46, .1 + i * .024, .04), Vector3(.54, .1 + i * .024, .03), .008)
		"sea_crabpots":
			for i in 3:
				var q: Vector3 = [Vector3(-.4, 0, 0), Vector3(.42, 0, .05), Vector3(0, .46, 0)][i]
				for x: int in [-1, 0, 1]:
					W(n, wood(.16), .014, [q + Vector3(x * .33, .02, -.24), q + Vector3(x * .33, .3, -.22), q + Vector3(x * .33, .44, 0), q + Vector3(x * .33, .3, .22), q + Vector3(x * .33, .02, .24)], 7, 18)
				for k in 9:
					var a := PI * k / 8
					L(n, "cord", .005, q + Vector3(-.34, .03 + sin(a) * .39, cos(a) * .24), q + Vector3(.34, .03 + sin(a) * .39, cos(a) * .24))
				for k in 7:
					W(n, "cord", .004, [q + Vector3(-.3 + k * .1, .03, -.24), q + Vector3(-.3 + k * .1, .3, -.21), q + Vector3(-.3 + k * .1, .42, 0), q + Vector3(-.3 + k * .1, .3, .21), q + Vector3(-.3 + k * .1, .03, .24)], 4, 14)
				B(n, wood(.14), Vector3(.72, .03, .5), q + Vector3(0, .015, 0))
			M(n, "medred", .1, Vector3(-.4, .1, 0), Vector3(1.4, .5, 1), .5)
			for s: int in [-1, 1]:
				for k in 3:
					W(n, "medred", .01, [Vector3(-.4 + s * .1, .1, -.05 + k * .05), Vector3(-.4 + s * .2, .16, -.07 + k * .07), Vector3(-.4 + s * .25, .04, -.08 + k * .08)], 5, 8)
			skull(n, Vector3(.42, .12, .05), .4, 0, .9)
		"sea_lighthouse":
			V(n, "ivory", [[0, 0], [0, .85], [.12, .85], [.14, .75], [2.6, .52], [2.66, .7], [2.76, .7], [2.78, 0]], Vector3(), Vector3(), 44)
			for i in 3:
				V(n, "medred", [[.45 + i * .8, .728 - i * .078], [.45 + i * .8, .735 - i * .078], [.85 + i * .8, .697 - i * .078], [.85 + i * .8, .69 - i * .078]], Vector3(), Vector3(), 44)
			V(n, glass(Color(.8, .95, 1), .2), [[2.78, .38], [3.35, .38]], Vector3(), Vector3(), 24)
			V(n, "medred", [[3.35, 0], [3.35, .48], [3.42, .46], [3.7, .1], [3.8, .03], [3.95, 0]], Vector3(), Vector3(), 30)
			for i in 12:
				var a := i * TAU / 12
				L(n, "cast", .012, Vector3(cos(a) * .66, 2.76, sin(a) * .66), Vector3(cos(a) * .66, 3.05, sin(a) * .66))
			hoop(n, "cast", .66, .014, Vector3(0, 3.05, 0))
			B(n, wood(.13), Vector3(.45, .95, .08), Vector3(0, .6, .76), Vector3(-.09, 0, 0))
			for i in 2:
				B(n, "l_gold" if i else "_void", Vector3(.16, .25, .04), Vector3(0, 1.45 + i * .65, .635 - i * .06), Vector3(-.09, 0, 0))
			var h := hub(n, ["spin", .9], Vector3(0, 3.06, 0))
			O(h, "l_white", .14, Vector3())
			for s: int in [-1, 1]:
				var l := SpotLight3D.new()
				l.rotation.y = PI / 2 * s
				l.light_energy = 8
				l.spot_range = 14
				l.spot_angle = 14
				l.light_color = Color(1, .95, .8)
				h.add_child(l)
		"sea_barrelfish":
			for i in 3:
				var q := Vector3(-.5 + i * .5, 0, .12 * (i % 2))
				V(n, wood(.15 + .02 * i), [[0, 0], [0, .2], [.3, .25], [.6, .2], [.6, .17], [.5, .17], [.5, 0]], q, Vector3(), 30)
				for y: float in [.08, .3, .53]:
					hoop(n, "scrap", .216 if y != .3 else .25, .009, q + Vector3(0, y, 0))
				for k in 7:
					var a := k * 2.4 + i
					S(n, "sawsteel", [[-.13, 0], [-.05, .035], [.07, .025], [.1, .0], [.15, .04], [.15, -.04], [.1, 0], [.07, -.025], [-.05, -.035]], .022, q + Vector3(cos(a) * .09, .54 + .02 * k, sin(a) * .09), Vector3(.5 * sin(a), a, .7), .006)
			S(n, "sawsteel", [[-.14, 0], [-.05, .04], [.08, .025], [.17, .045], [.17, -.045], [.08, -.025], [-.05, -.04]], .024, Vector3(.1, .02, .5), Vector3(0, .8, PI / 2), .006)
			for i in 3:
				O(n, "l_red", .014, Vector3(-.03 + i * .03, .66 + .01 * (i % 2), .26), Vector3.ONE, 8)
			W(n, "sinew", .025, [Vector3(0, .55, .2), Vector3(.05, .72, .3), Vector3(.16, .6, .42), Vector3(.22, .3, .42), Vector3(.35, .05, .5)], 9, 24)
		"sea_net":
			for x: int in [-1, 1]:
				L(n, wood(.13), .045, Vector3(x * .95, 0, 0), Vector3(x * .92, 1.9, 0))
				L(n, wood(.12), .03, Vector3(x * .95, .02, -.4), Vector3(x * .93, 1.2, 0))
			L(n, wood(.13), .035, Vector3(-1.0, 1.85, 0), Vector3(1.0, 1.85, 0))
			for i in 19:
				var x := -.9 + i * .1
				W(n, "cord", .004, [Vector3(x, 1.85, 0), Vector3(x + .03 * sin(i), 1.2, .08), Vector3(x + .05, .55 + .1 * sin(i * .7), .13)], 4, 12)
			for k in 12:
				var y := 1.75 - k * .1
				W(n, "cord", .004, [Vector3(-.9, y, .01 * k), Vector3(-.3, y - .04, .012 * k), Vector3(.3, y - .05, .012 * k), Vector3(.92, y, .01 * k)], 4, 18)
			for i in 6:
				O(n, ["flare", "teal"][i % 2], .06, Vector3(-.8 + i * .32, 1.85 - .02 * (i % 2), .05), Vector3(1, 1.2, 1), 18)
			bone(n, Vector3(.2, 1.2, .12), Vector3(.35, .85, .14), .02)
			S(n, "ranger", [[-.07, 0], [.08, 0], [.07, .3], [-.06, .28]], .03, Vector3(-.35, .7, .15), Vector3(0, PI / 2, .2), .01)
		"sea_figure":
			S(n, wood(.13), [[-.6, 0], [.35, .0], [.7, 1.2], [.5, 1.3], [-.6, 1.05]], .22, Vector3(0, 0, -.2), Vector3(), .05)
			for x: int in [-1, 1]:
				W(n, "gilt", .02, [Vector3(x * .13, .9, -.6), Vector3(x * .14, 1.0, 0), Vector3(x * .1, 1.2, .35)])
			V(n, "teal", [[0, .05], [.2, .15], [.5, .17], [.7, .11], [.9, .15], [1.05, .12], [1.12, .05], [1.12, 0]], Vector3(0, .75, .4), Vector3(.35, 0, 0), 28)
			O(n, "ivory", .1, Vector3(0, 1.98, .85), Vector3(.9, 1.15, .95))
			for x: int in [-1, 1]:
				O(n, "_void", .02, Vector3(x * .036, 2.0, .933))
				W(n, "ivory", .035, [Vector3(x * .14, 1.75, .72), Vector3(x * .25, 1.5, .7), Vector3(x * .1, 1.45, .88)], 8, 14)
			C(n, "_void", .03, .02, Vector3(0, 1.93, .93), Vector3(PI / 2, 0, 0), 14)
			for i in 9:
				W(n, wood(.2), .022, [Vector3(-.08 + i * .02, 2.08, .8), Vector3(-.14 + i * .035, 1.95, .68), Vector3(-.2 + i * .05, 1.6 + .05 * sin(i * 2.0), .5), Vector3(-.16 + i * .04, 1.4, .42)], 6, 16)
			M(n, "barnacle", .12, Vector3(.1, .25, .1), Vector3(.8, 1.3, 1), 1.0)
		"sea_diver":
			V(n, "coppery", [[0, 0], [0, .24], [.05, .27], [.1, .2], [.16, .16], [.24, .2], [.36, .2], [.46, .13], [.5, 0]], Vector3(0, 1.32, 0), Vector3(), 36)
			for a: float in [0.0, 1.45, -1.45]:
				var q := Vector3(sin(a) * .185, 1.62, cos(a) * .185)
				C(n, "brassy", .085, .04, q, Vector3(PI / 2, a, 0), 28)
				C(n, "l_lime" if a == 0 else "_void", .066, .045, q, Vector3(PI / 2, a, 0), 24)
				for k: int in [-1, 1]:
					L(n, "brassy", .005, q + Vector3(cos(a) * k * .025, -.07, -sin(a) * k * .025) + Vector3(sin(a), 0, cos(a)) * .05, q + Vector3(cos(a) * k * .025, .07, -sin(a) * k * .025) + Vector3(sin(a), 0, cos(a)) * .05)
			V(n, "canvas", [[0, .19], [.3, .22], [.6, .2], [.62, 0]], Vector3(0, .75, 0), Vector3(), 28)
			for x: int in [-1, 1]:
				W(n, "canvas", .085, [Vector3(x * .1, .8, 0), Vector3(x * .14, .45, .04), Vector3(x * .14, .12, 0)], 12, 16)
				S(n, "lead", [[-.12, 0], [.2, 0], [.18, .1], [.02, .15], [-.12, .14]], .15, Vector3(x * .14, 0, .02), Vector3(), .02)
				W(n, "canvas", .065, [Vector3(x * .2, 1.25, 0), Vector3(x * .38, 1.0, .02), Vector3(x * .34, .78, .16)], 10, 16)
				O(n, "sinew" if x > 0 else "canvas", .07, Vector3(x * .33, .74, .19))
				B(n, "lead", Vector3(.13, .15, .05), Vector3(x * .1, 1.15, .22))
			for i in 3:
				W(n, "sinew", .014, [Vector3(.33, .72, .2), Vector3(.4, .55 - .03 * i, .25), Vector3(.45 + .05 * i, .4, .2)], 6, 14)
			W(n, "polymer", .024, [Vector3(0, 1.72, -.18), Vector3(.1, 1.9, -.35), Vector3(.45, 1.1, -.55), Vector3(.7, .03, -.4), Vector3(.9, .03, .2)], 9, 34)
		"sea_buoy":
			V(n, "medred", [[0, 0], [0, .35], [.08, .45], [.35, .45], [.45, .38], [.5, 0]], Vector3(), Vector3(), 36)
			for i in 4:
				var a := i * PI / 2 + PI / 4
				L(n, "medred", .025, Vector3(cos(a) * .32, .45, sin(a) * .32), Vector3(cos(a) * .12, 1.65, sin(a) * .12))
			for y: float in [.8, 1.2, 1.6]:
				hoop(n, "medred", .33 - (y - .45) * .17, .014, Vector3(0, y, 0))
			var h := hub(n, ["rock", 1.6, .3], Vector3(0, 1.3, 0))
			V(h, "bronze", [[-.28, .14], [-.24, .12], [-.1, .08], [0, .03], [0, 0]])
			O(h, "cast", .03, Vector3(0, -.3, 0))
			var l := hub(n, ["blink", 1.1, .0], Vector3(0, 1.75, 0))
			O(l, "l_red", .07, Vector3())
			lamp(l, Color(1, .1, .05), 1.6, 5, Vector3(0, .1, 0))
			M(n, "barnacle", .2, Vector3(.3, .08, .2), Vector3(1.2, .5, .8), 1.0)
			T(n, "13", .2, "ivory", Vector3(0, .14, .453))
		"sea_crane":
			B(n, "dozer", Vector3(.9, .3, .9), Vector3(0, .15, 0))
			C(n, "cast", .3, .15, Vector3(0, .3, 0))
			B(n, "dozer", Vector3(.6, .7, .8), Vector3(0, .8, -.15))
			pane(n, Color(.5, .7, .7), .4, Vector3(.45, .35, .01), Vector3(0, .95, .26))
			for x: int in [-1, 1]:
				L(n, "dozer", .035, Vector3(x * .22, 1.1, .1), Vector3(x * .06, 3.0, 1.35))
			for i in 7:
				var t := i / 7.0
				L(n, "dozer", .016, Vector3(-.22 + .16 * t, 1.1 + 1.9 * t, .1 + 1.25 * t), Vector3(.22 - .16 * (t + .14), 1.1 + 1.9 * (t + .14), .1 + 1.25 * (t + .14)))
			R(n, "cast", .1, .025, Vector3(0, 3.0, 1.37), Vector3(0, PI / 2, 0))
			var h := hub(n, ["swing", .9, .07], Vector3(0, 2.92, 1.45))
			L(h, "cast", .008, Vector3(), Vector3(0, -1.45, 0))
			B(h, "dozer", Vector3(.12, .18, .1), Vector3(0, -1.5, 0))
			W(h, "cast", .02, [Vector3(0, -1.58, 0), Vector3(0, -1.68, 0), Vector3(.07, -1.76, 0), Vector3(0, -1.83, 0), Vector3(-.07, -1.77, 0)])
			M(h, "sinew", .17, Vector3(0, -2.0, 0), Vector3(.8, 1.5, .8), .6)
			L(n, "cast", .007, Vector3(0, 1.15, -.4), Vector3(0, 3.05, 1.35))
		"sea_container":
			B(n, "cylblue", Vector3(1.4, 1.5, 2.6), Vector3(0, .83, 0))
			for s: int in [-1, 1]:
				for i in 13:
					B(n, "cylblue", Vector3(.04, 1.36, .1), Vector3(s * .71, .83, -1.2 + i * .2))
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					B(n, "slate", Vector3(.12, 1.62, .12), Vector3(x * .68, .81, z * 1.28))
			for y: float in [.06, 1.58]:
				for x: int in [-1, 1]:
					B(n, "slate", Vector3(.1, .1, 2.6), Vector3(x * .68, y, 0))
				B(n, "slate", Vector3(1.4, .1, .1), Vector3(0, y, 1.29))
			for x: float in [-.5, -.16, .16, .5]:
				L(n, "satin", .016, Vector3(x, .12, 1.35), Vector3(x, 1.5, 1.35))
				B(n, "satin", Vector3(.12, .03, .03), Vector3(x + .05, .75, 1.36))
			for i in 5:
				B(n, "_void", Vector3(.022, .4, .012), Vector3(-.06 + i * .032, 1.05 + .02 * i, 1.305), Vector3(0, 0, .15))
			T(n, "KEEP FROZEN", .14, "ivory", Vector3(.735, 1.1, 0), Vector3(0, PI / 2, 0))
			W(n, "ivred", .02, [Vector3(-.03, .1, 1.33), Vector3(-.03, .02, 1.4), Vector3(.05, .015, 1.6)])
			blood(n, .5, Vector3(.05, .015, 1.65))
