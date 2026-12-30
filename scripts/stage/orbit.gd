extends Lore
## Eleven months without a call from home.
static func lit(c: Color, k := 2.5) -> Material: return Arms.steel(c * .1, 0, .2, c * k)
static func build(n: Node3D, id: String) -> void:
	match id:
		"orb_cryo":
			for i in 3:
				var x := -.72 + i * .72
				S(n, "ceramic", [[-.35, 0], [.35, 0], [.2, 1.95], [-.35, 2.1]], .62, Vector3(x, 0, 0), Vector3(), .05)
				B(n, "ink", Vector3(.46, 1.5, .02), Vector3(x, 1.1, .29), Vector3(-.077, 0, 0))
				pane(n, Color(.5, .9, 1), .35 if i != 1 else .08, Vector3(.46, 1.5, .02), Vector3(x, 1.1, .33 if i != 1 else .42), Vector3(-.077, 0 if i != 1 else .35, 0))
				for y in 3:
					B(n, lit([Color(.1, 1, .5), Color(1, .1, .05), Color(.1, 1, .5)][i]), Vector3(.05, .012, .01), Vector3(x - .12 + y * .12, .22, .35))
				W(n, "polymer", .03, [Vector3(x, 1.9, -.33), Vector3(x + .1, 2.1, -.42), Vector3(x + .1, .1, -.45)], 8, 20)
				if i != 1:
					O(n, "bone", .085, Vector3(x, 1.6, .22), Vector3(.9, 1.15, .7))
					M(n, "medcloth", .16, Vector3(x, 1.12, .24), Vector3(1.0, 2.0, .4), .1)
			for i in 6:
				B(n, "medred", Vector3(.02, .22, .004), Vector3(-.09 + i * .03, .75 + .02 * sin(i), .315), Vector3(-.077, 0, .1))
			lamp(n, Color(.4, .85, 1), 1.8, 4, Vector3(0, 1.4, .8))
		"orb_airlock":
			B(n, "slate", Vector3(1.9, 2.4, .25), Vector3(0, 1.2, 0))
			for z: int in [-1, 1]:
				C(n, "graphite", .85, .06, Vector3(0, 1.15, z * .13 - (.0 if z > 0 else .0)), Vector3(z * PI / 2, 0, 0), 8)
				C(n, "ceramic", .7, .1, Vector3(0, 1.15, z * .13), Vector3(z * PI / 2, 0, 0), 40)
				R(n, "satin", .3, .025, Vector3(0, 1.15, z * .3))
				for i in 4:
					L(n, "satin", .02, Vector3(0, 1.15, z * .27), Vector3(cos(i * PI / 2) * .3, 1.15 + sin(i * PI / 2) * .3, z * .3))
				for i in 12:
					C(n, "satin", .028, .05, Vector3(cos(i * TAU / 12) * .62, 1.15 + sin(i * TAU / 12) * .62, z * .2), Vector3(z * PI / 2, 0, 0), 12)
				C(n, glass(Color(.2, .5, .8), .7), .12, .02, Vector3(0, 1.55, z * .23), Vector3(z * PI / 2, 0, 0))
				for x: int in [-1, 1]:
					B(n, "hazard", Vector3(.12, 2.3, .02), Vector3(x * .86, 1.17, z * .13))
			T(n, "AIR LOCK", .11, "ivory", Vector3(0, 2.2, .13))
			var l := hub(n, ["blink", 1.6, .0], Vector3(.68, 2.2, .17))
			O(l, "l_red", .05, Vector3())
			lamp(l, Color(1, .1, .05), 1.4, 4, Vector3(0, 0, .2))
		"orb_rover":
			S(n, "ceramic", [[-.75, .45], [.8, .45], [.95, .7], [.7, .9], [-.75, .9]], .85, Vector3(), Vector3(), .05)
			for x: int in [-1, 1]:
				for z: float in [-.68, 0, .68]:
					tyre(n, Vector3(x * .62, .27, z), .27, .2, "satin")
					L(n, "satin", .025, Vector3(x * .42, .55, z * .8), Vector3(x * .55, .27, z))
			B(n, K(Color(.02, .04, .15), .15, .5), Vector3(.8, .02, .95), Vector3(0, .92, -.15))
			for i in 7:
				B(n, "satin", Vector3(.8, .004, .008), Vector3(0, .933, -.58 + i * .145))
			var h := hub(n, ["look", .7, .9], Vector3(.2, .9, .5))
			L(h, "satin", .022, Vector3(), Vector3(0, .65, 0))
			B(h, "ceramic", Vector3(.3, .13, .13), Vector3(0, .7, 0))
			for x: int in [-1, 1]:
				C(h, "l_cyan" if x > 0 else "_void", .04, .03, Vector3(x * .08, .7, .06), Vector3(PI / 2, 0, 0), 18)
			W(n, "satin", .025, [Vector3(-.3, .75, .8), Vector3(-.35, 1.05, 1.05), Vector3(-.3, .65, 1.35), Vector3(-.3, .3, 1.4)])
			M(n, "bone", .06, Vector3(-.3, .25, 1.4), Vector3(1.5, .7, .9), .5)
			V(n, "satin", [[0, .02], [.02, .16], [.06, .22], [.055, .2], [.01, 0]], Vector3(-.22, 1.1, -.55), Vector3(-.5, 0, 0))
			L(n, "satin", .015, Vector3(-.22, .9, -.55), Vector3(-.22, 1.1, -.55))
		"orb_console":
			for s: float in [-.72, 0, .72]:
				var k := Node3D.new()
				k.position = Vector3(s, 0, absf(s) * .25)
				k.rotation.y = -s * .75
				n.add_child(k)
				S(k, "ceramic", [[-.3, 0], [.2, 0], [.32, .75], [.3, .8], [-.02, .95], [-.12, 1.45], [-.3, 1.45]], .72, Vector3(), Vector3(), .025)
				screen(k, int(s * 3) + 4, Vector2(.6, .36), [Color(.2, .8, 1), Color(1, .3, .1), Color(.2, 1, .5)][int(s * 1.4 + 1)], Vector3(0, 1.21, -.045), Vector3(-.2, 0, 0))
				for i in 18:
					B(k, [lit(Color(.1, .8, 1), 1.5), "ink", "ivory", lit(Color(1, .5, .1), 1.5)][(i * 7 + int(s * 9)) % 4], Vector3(.04, .015, .03), Vector3(-.25 + (i % 6) * .1, .915 - (i / 6) * .045, .07 + (i / 6) * .09), Vector3(.44, 0, 0))
			V(n, "satin", [[0, .28], [.03, .05], [.42, .045], [.43, 0]], Vector3(0, 0, .95))
			S(n, "hide", [[-.22, 0], [.2, 0], [.22, .08], [-.2, .08], [-.3, .75], [-.38, .75], [-.28, .02]], .46, Vector3(0, .42, .98), Vector3(0, PI, 0), .03)
			lamp(n, Color(.3, .8, 1), 1.5, 3.5, Vector3(0, 1.3, .5))
		"orb_hydro":
			for y: float in [.15, .85, 1.55]:
				B(n, "ceramic", Vector3(1.6, .14, .5), Vector3(0, y, 0))
				B(n, K(Color(.06, .035, .02), 1), Vector3(1.5, .02, .4), Vector3(0, y + .075, 0))
				B(n, lit(Color(.9, .2, 1), 2.0), Vector3(1.5, .02, .06), Vector3(0, y + .62, 0))
				for i in 22:
					var q := Vector3(-.68 + i * .065, y + .08, .13 * sin(i * 2.7))
					for k in 4:
						W(n, K(Color(.05, .2 + .02 * k, .04), .6), func(t: float) -> float: return .014 * sin(PI * minf(1, t + .08)) + .001, [q, q + Vector3(cos(k * 1.6 + i) * .04, .13, sin(k * 1.6 + i) * .04), q + Vector3(cos(k * 1.6 + i) * .1, .17 + .02 * k, sin(k * 1.6 + i) * .1)], 5, 8)
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					L(n, "satin", .018, Vector3(x * .8, 0, z * .22), Vector3(x * .8, 2.2, z * .22))
			B(n, "ceramic", Vector3(1.66, .06, .5), Vector3(0, 2.2, 0))
			for i in 3:
				O(n, "sinew", .055, Vector3(-.3 + i * .3, 1.75, .12), Vector3(1, 1.2, 1), 20)
				O(n, "eyewhite", .035, Vector3(-.3 + i * .3, 1.76, .155), Vector3.ONE, 16)
				O(n, "pupil", .016, Vector3(-.3 + i * .3, 1.765, .183), Vector3.ONE, 12)
			lamp(n, Color(.9, .35, 1), 1.6, 3.5, Vector3(0, 1.3, .5))
		"orb_reactor":
			C(n, "slate", .8, .25, Vector3(), Vector3(), 8)
			for s: float in [.25, 1.95]:
				V(n, "ceramic", [[0, .55], [.1, .6], [.2, .5], [.25, .3]] if s < 1 else [[0, .3], [.05, .5], [.15, .6], [.25, .55], [.27, 0]], Vector3(0, s, 0), Vector3(), 40)
			C(n, glass(Color(.3, .7, 1), .22), .32, 1.5, Vector3(0, .48, 0), Vector3(), 34)
			var h := hub(n, ["spin", 1.6], Vector3(0, 1.2, 0))
			for i in 3:
				var p := []
				for k in 14:
					var a := i * TAU / 3 + k * .7
					p.append(Vector3(cos(a) * .15, -.68 + k * .105, sin(a) * .15))
				W(h, lit(Color(.25, .7, 1), 4), .022, p, 7, 60)
			for i in 6:
				var a := i * TAU / 6
				L(n, "satin", .03, Vector3(cos(a) * .5, .35, sin(a) * .5), Vector3(cos(a) * .5, 2.05, sin(a) * .5))
				B(n, "hazard", Vector3(.2, .12, .02), Vector3(cos(a) * .765, .12, sin(a) * .765), Vector3(0, PI / 2 - a, 0))
			lamp(n, Color(.3, .7, 1), 3.0, 6, Vector3(0, 1.2, 0))
		"orb_dish":
			V(n, "slate", [[0, .5], [.12, .5], [.16, .2], [.9, .12], [.95, 0]])
			var h := hub(n, ["sweep", .25, .9], Vector3(0, .95, 0))
			for x: int in [-1, 1]:
				B(h, "slate", Vector3(.06, .5, .2), Vector3(x * .22, .2, 0))
			V(h, "ceramic", [[0, 0], [.02, .3], [.13, .7], [.33, 1.1], [.35, 1.1], [.17, .7], [.06, .3], [.04, 0]], Vector3(0, .4, .05), Vector3(PI / 2 - .7, 0, 0), 48)
			for i in 3:
				var a := i * TAU / 3
				var d := Vector3(cos(a) * .85, .2, sin(a) * .85)
				L(h, "satin", .014, Vector3(0, .4, .05) + Basis(Vector3.RIGHT, PI / 2 - .7) * d, Vector3(0, .4, .05) + Basis(Vector3.RIGHT, PI / 2 - .7) * Vector3(0, .85, 0))
			O(h, "l_red", .05, Vector3(0, .4, .05) + Basis(Vector3.RIGHT, PI / 2 - .7) * Vector3(0, .87, 0))
		"orb_suitrack":
			B(n, "slate", Vector3(1.7, .1, .6), Vector3(0, .05, 0))
			B(n, "slate", Vector3(1.7, 2.1, .06), Vector3(0, 1.1, -.27))
			for i in 3:
				var x := -.55 + i * .55
				if i == 2:
					T(n, "MINE", .08, "hazard", Vector3(x, 1.6, -.235))
					W(n, "polymer", .02, [Vector3(x, 1.4, -.2), Vector3(x + .05, 1.0, 0), Vector3(x, .5, .1), Vector3(x + .1, .12, .2)])
					continue
				O(n, "ceramic", .17, Vector3(x, 1.72, 0), Vector3.ONE, 30)
				O(n, "goldwork" if i else "visor", .15, Vector3(x, 1.72, .045), Vector3(.95, .85, 1), 28)
				V(n, "ceramic", [[0, .16], [.3, .2], [.6, .22], [.68, .12]], Vector3(x, .92, 0), Vector3(), 26)
				B(n, "satin", Vector3(.2, .16, .06), Vector3(x, 1.32, .2))
				for s: int in [-1, 1]:
					W(n, "ceramic", .07, [Vector3(x + s * .18, 1.48, 0), Vector3(x + s * .25, 1.2, .02), Vector3(x + s * .22, .92, .08)], 11, 16)
					O(n, "polymer", .06, Vector3(x + s * .22, .87, .09))
					W(n, "ceramic", .085, [Vector3(x + s * .09, .98, 0), Vector3(x + s * .11, .6, .02), Vector3(x + s * .1, .25, 0)], 11, 14)
					S(n, "polymer", [[-.11, 0], [.15, 0], [.13, .1], [-.02, .16], [-.11, .16]], .14, Vector3(x + s * .1, .1, 0), Vector3(), .02)
					R(n, "flare", .075, .012, Vector3(x + s * .23, 1.08, .045), Vector3(PI / 2, 0, 0))
		"orb_pod":
			V(n, "ceramic", [[0, .75], [.1, .85], [.6, .8], [1.3, .52], [1.6, .25], [1.65, 0]], Vector3(0, .15, 0), Vector3(), 44)
			V(n, "soot", [[-.1, 0], [-.08, .5], [0, .85], [.1, .87], [.1, .8]], Vector3(0, .15, 0), Vector3(), 44)
			B(n, "_void", Vector3(.5, .75, .1), Vector3(0, .75, .72), Vector3(-.33, 0, 0))
			B(n, "ceramic", Vector3(.55, .8, .06), Vector3(.62, .42, .95), Vector3(-1.1, .5, 0))
			for i in 3:
				var a := i * TAU / 3 + .5
				C(n, glass(Color(.2, .5, .8), .8), .1, .04, Vector3(cos(a) * .6, 1.25, sin(a) * .6), Vector3(PI / 2 - .4, PI / 2 - a, 0) , 22)
			for i in 6:
				var a := i * TAU / 6
				L(n, "medcloth", .006, Vector3(cos(a) * .2, 1.77, sin(a) * .2), Vector3(cos(a) * .5 - 1.0, .3 + .1 * i, sin(a) * .5 - .6))
			sheet_(n, "flare", 1.5, 1.2, func(x: float, z: float) -> float: return .1 + .06 * sin(x * 6 + z * 4) + .04 * cos(z * 11), Vector3(-1.05, 0, -.6), Vector3(0, .5, 0), 40)
			for i in 4:
				W(n, "sinew", .02, [Vector3(-.1 + i * .07, .55, .75), Vector3(-.15 + i * .1, .2, 1.0), Vector3(-.2 + i * .13, .02, 1.25 + .05 * i)], 6, 16)
			lamp(n, Color(1, .15, .08), 1.2, 3, Vector3(0, .9, .6))
		"orb_holo":
			V(n, "graphite", [[0, .7], [.1, .72], [.18, .5], [.6, .4], [.75, .75], [.82, .75], [.82, .6], [.78, 0]], Vector3(), Vector3(), 44)
			hoop(n, lit(Color(.2, .8, 1), 3), .67, .012, Vector3(0, .83, 0))
			var h := hub(n, ["spin", .4], Vector3(0, 1.3, 0))
			var g := StandardMaterial3D.new()
			g.albedo_color = Color(.15, .7, 1, .22)
			g.emission_enabled = true
			g.emission = Color(.1, .6, 1)
			g.emission_energy_multiplier = 1.3
			g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			O(h, g, .32, Vector3(), Vector3.ONE, 36)
			for i in 5:
				R(h, lit(Color(.2, .8, 1), 2), .322 * cos(-.9 + i * .45), .003, Vector3(0, .322 * sin(-.9 + i * .45), 0), Vector3(PI / 2, 0, 0), 40)
			for i in 9:
				O(h, "l_red", .014, Vector3(cos(i * .5) * .27, .12 + .05 * sin(i * 3.0), sin(i * .5) * .27), Vector3.ONE, 8)
			R(h, lit(Color(1, .4, .1), 3), .46, .004, Vector3(), Vector3(PI / 2 - .4, 0, 0))
			O(h, lit(Color(1, .4, .1), 4), .022, Vector3(.46, 0, 0))
			lamp(n, Color(.25, .75, 1), 1.8, 4, Vector3(0, 1.3, 0))
