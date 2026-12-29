extends Stage
## Outside.
static func leg(t: float, y: float) -> Vector3:
	var r := lerpf(.55, .1, y / 5.0)
	return Vector3(cos(t) * r, y, sin(t) * r)
static func build(n: Node3D, id: String) -> void:
	match id:
		"dumpster":
			S(n, "cylgreen", [[-.5, .2], [.5, .2], [.62, 1.15], [-.6, 1.3], [-.62, 1.2]], 1.7, Vector3(), Vector3(), .02)
			S(n, "ink", [[-.52, 1.1], [.54, 1.1], [.54, 1.17], [-.52, 1.27]], 1.6)
			for i in 5:
				B(n, "cylgreen", Vector3(.05, .8, .05), Vector3(-.75 + i * .37, .7, .6), Vector3(.12, 0, 0))
			for x in [-1, 1]:
				B(n, "park", Vector3(.2, .1, .5), Vector3(x * .9, .85, 0))
				for z in [-.38, .38]:
					C(n, "polymer", .09, .07, Vector3(x * .65, .09, z), Vector3(0, 0, -PI / 2))
			S(n, "polymer", [[-.6, 0], [.56, 0], [.56, .03], [-.6, .04]], .82, Vector3(-.42, 1.26, .01), Vector3(.12, 0, 0), .01)
			S(n, "polymer", [[0, 0], [.04, 0], [.04, 1.1], [0, 1.1]], .82, Vector3(.42, 1.25, -.62), Vector3(-.35, 0, 0), .01)
			for i in 6:
				M(n, "ink" if i % 2 else "polymer", .2, Vector3(.1 + (i % 3) * .28, 1.18 + .08 * (i % 2), -.25 + (i / 3) * .4), Vector3(1.1, .8, 1), .9, i)
			W(n, "gut", .03, [Vector3(.4, 1.25, .5), Vector3(.45, 1.22, .62), Vector3(.42, .95, .64), Vector3(.5, .8, .62)])
			T(n, "NO BODIES", .15, "stencil", Vector3(-.1, .72, .592), Vector3(-.12, 0, 0))
		"hydrant":
			V(n, "alert", [[0, .17], [.05, .17], [.06, .12], [.5, .12], [.52, .15], [.56, .15], [.6, .11], [.7, .06], [.76, .035], [.8, .035], [.8, 0]])
			for x in [-1, 1]:
				C(n, "alert", .06, .1, Vector3(x * .1, .4, 0), Vector3(0, 0, -PI / 2 * x))
				C(n, "satin", .07, .04, Vector3(x * .2, .4, 0), Vector3(0, 0, -PI / 2 * x))
				W(n, "satin", .006, [Vector3(x * .22, .4, .03), Vector3(x * .2, .3, .1), Vector3(x * .1, .34, .12)])
			C(n, "alert", .075, .1, Vector3(0, .38, .1), Vector3(PI / 2, 0, 0))
			C(n, "satin", .085, .04, Vector3(0, .38, .2), Vector3(PI / 2, 0, 0))
			for i in 6:
				var a := i * TAU / 6
				bolts(n, "satin", .014, [Vector3(cos(a) * .15, .055, sin(a) * .15)])
		"phonebox":
			for x in [-1, 1]:
				for z in [-1, 1]:
					B(n, "medred", Vector3(.09, 2.3, .09), Vector3(x * .43, 1.15, z * .43))
			B(n, "medred", Vector3(1.0, .22, 1.0), Vector3(0, 2.36, 0))
			V(n, "medred", [[2.46, .66], [2.56, .5], [2.62, .2], [2.63, 0]], Vector3(), Vector3(0, PI / 4, 0), 4)
			B(n, "medred", Vector3(.95, .1, .95), Vector3(0, .05, 0))
			for q in [[0, .5, 0.0], [0, -.5, 0.0], [.5, 0, PI / 2], [-.5, 0, PI / 2]]:
				B(n, "l_white", Vector3(.75, .13, .015), Vector3(q[0], 2.36, q[1]), Vector3(0, q[2], 0))
			for q in [[0, -.43, 0.0], [.43, 0, PI / 2], [-.43, 0, PI / 2], [-.75, .75, 1.1]]:
				var d := Vector3(q[0], 0, q[1])
				B(n, glass(Color(.8, .9, .9), .14), Vector3(.76, 1.9, .012), d + Vector3(0, 1.2, 0), Vector3(0, q[2], 0))
				for i in 6:
					B(n, "medred", Vector3(.78, .03, .03), d + Vector3(0, .32 + i * .35, 0), Vector3(0, q[2], 0))
				B(n, "medred", Vector3(.78, .25, .04), d + Vector3(0, .22, 0), Vector3(0, q[2], 0))
			B(n, "ink", Vector3(.35, .55, .12), Vector3(0, 1.4, -.34))
			C(n, "satin", .07, .02, Vector3(.04, 1.42, -.28), Vector3(PI / 2, 0, 0))
			W(n, "ink", .028, [Vector3(-.1, 1.62, -.24), Vector3(-.13, 1.5, -.2), Vector3(-.1, 1.35, -.24)])
			W(n, "satin", .008, [Vector3(-.1, 1.35, -.24), Vector3(-.12, 1.0, -.15), Vector3(0, .9, -.2), Vector3(.05, 1.15, -.3)])
			T(n, "TELEPHONE", .1, "ink", Vector3(0, 2.36, .51))
			lamp(n, Color(1, .9, .7), 1.6, 4.5, Vector3(0, 2.1, 0))
		"streetlight":
			V(n, "park", [[0, .16], [.1, .16], [.14, .11], [.7, .09], [.74, .06], [3.6, .045], [3.6, 0]])
			W(n, "park", .04, [Vector3(0, 3.55, 0), Vector3(0, 4.0, .1), Vector3(0, 4.15, .5), Vector3(0, 4.12, 1.0)])
			S(n, "park", [[-.1, 0], [.5, 0], [.45, .1], [0, .14]], .24, Vector3(0, 4.05, .95), Vector3(), .03)
			B(n, "l_amber", Vector3(.18, .03, .4), Vector3(0, 4.04, 1.17))
			lamp(n, Color(1, .7, .36), 4.5, 10, Vector3(0, 3.8, 1.15))
			B(n, "graphite", Vector3(.1, .3, .02), Vector3(0, .45, .1))
		"trafficlight":
			V(n, "park", [[0, .13], [.08, .13], [.12, .06], [2.2, .05], [2.2, 0]])
			S(n, "ink", [[-.1, 0], [.1, 0], [.1, .95], [-.1, .95]], .32, Vector3(0, 2.0, .06), Vector3(), .03)
			for i in 3:
				C(n, "graphite", .1, .02, Vector3(0, 2.18 + i * .29, .16), Vector3(PI / 2, 0, 0))
				Smith.on(n, Forge.grid(8, 20, func(u: float, v: float) -> Vector3: var a := v * PI; return Vector3(cos(a) * .115, sin(a) * .115, u * .15)), "ink", Vector3(0, 2.18 + i * .29, .17))
				var h := hub(n, ["third", 1.0, 2 - i])
				C(h, ["l_green", "l_amber", "l_red"][i], .085, .02, Vector3(0, 2.18 + i * .29, .175), Vector3(PI / 2, 0, 0))
				h.set_meta("live", ["third", 1.0, [1, 2, 0][i]])
			B(n, "dozer", Vector3(.12, .2, .1), Vector3(0, 1.15, .06))
			C(n, "satin", .03, .02, Vector3(0, 1.15, .11), Vector3(PI / 2, 0, 0))
		"bench":
			for x in [-1, 1]:
				W(n, "cast", .028, [Vector3(x * .7, 0, .25), Vector3(x * .7, .25, .2), Vector3(x * .7, .42, .24), Vector3(x * .7, .43, -.2), Vector3(x * .7, .9, -.32)])
				W(n, "cast", .028, [Vector3(x * .7, .42, -.2), Vector3(x * .7, .2, -.2), Vector3(x * .7, 0, -.32)])
				W(n, "cast", .02, [Vector3(x * .7, .42, .24), Vector3(x * .7, .66, .22), Vector3(x * .7, .66, -.24)])
			for i in 5:
				B(n, K(Color(.3, .19, .1)), Vector3(1.7, .035, .08), Vector3(0, .465, -.16 + i * .095))
			for i in 4:
				B(n, K(Color(.3, .19, .1)), Vector3(1.7, .08, .03), Vector3(0, .56 + i * .1, -.24 - i * .026), Vector3(-.24, 0, 0))
		"busstop":
			for x in [-1, 1]:
				for z in [-.4, .35]:
					B(n, "graphite", Vector3(.06, 2.2, .06), Vector3(x * .95, 1.1, z))
			S(n, "graphite", [[-.55, 0], [.6, .1], [.6, .16], [-.55, .08]], 2.1, Vector3(0, 2.18, 0), Vector3(), .02)
			B(n, glass(Color(.7, .85, .85), .16), Vector3(1.85, 1.7, .015), Vector3(0, 1.2, -.4))
			for x in [-1, 1]:
				B(n, glass(Color(.7, .85, .85), .16), Vector3(.015, 1.7, .7), Vector3(x * .95, 1.2, -.02))
			B(n, "satin", Vector3(1.3, .04, .3), Vector3(-.15, .48, -.2))
			for x in [-.7, .4]:
				B(n, "graphite", Vector3(.05, .46, .2), Vector3(x, .23, -.2))
			B(n, "graphite", Vector3(.6, 1.0, .06), Vector3(.62, 1.35, -.34))
			B(n, "l_white", Vector3(.52, .92, .01), Vector3(.62, 1.35, -.305))
			T(n, "HAVE YOU\nSEEN IT?", .1, "medred", Vector3(.62, 1.35, -.295))
			T(n, "13   LAST BUS", .11, "stencil", Vector3(-.1, 2.255, .615))
			lamp(n, Color(1, .95, .85), 1.4, 4, Vector3(.5, 1.6, .1))
		"tent":
			var roof := func(s: float) -> void: Smith.on(n, Forge.grid(14, 24, func(u: float, v: float) -> Vector3: var z := (v - .5) * 2.0 * s; var x := (1 - u) * .95; var y := 1.25 * u - .07 * sin(u * PI) - .05 * sin(v * PI) * u; return Vector3(x * s, y, z)), "canvas")
			roof.call(1.0)
			roof.call(-1.0)
			for s: float in [1.0, -1.0]:
				Smith.on(n, Forge.grid(14, 24, func(u: float, v: float) -> Vector3: var z := (.5 - v) * 2.0 * s; var x := (1 - u) * .94; var y := 1.235 * u - .07 * sin(u * PI) - .05 * sin(v * PI) * u; return Vector3(x * s, y, z)), "cloak2")
			Smith.on(n, Forge.grid(8, 10, func(u: float, v: float) -> Vector3: return Vector3((1 - u) * (v - .5) * 1.86, u * 1.22, -.98 + .03 * sin(v * 9))), "canvas")
			Smith.on(n, Forge.grid(8, 10, func(u: float, v: float) -> Vector3: return Vector3((1 - u) * (.5 - v) * 1.86, u * 1.22, -.97 + .03 * sin(v * 9))), "cloak2")
			for s in [-1, 1]:
				Smith.on(n, Forge.grid(8, 8, func(u: float, v: float) -> Vector3: return Vector3(s * lerpf(.93 * (1 - u), .45 * (1 - u) + .1, v), u * 1.22, 1.0 + .16 * v * s * s)), "canvas")
				Smith.on(n, Forge.grid(8, 8, func(u: float, v: float) -> Vector3: v = 1 - v; return Vector3(s * lerpf(.93 * (1 - u), .45 * (1 - u) + .1, v), u * 1.22, .99 + .16 * v)), "cloak2")
			L(n, "satin", .018, Vector3(0, 0, 1.0), Vector3(0, 1.3, 1.0))
			for x in [-1, 1]:
				for z in [-1, 1]:
					L(n, "cord", .008, Vector3(x * .5, .62, z), Vector3(x * 1.05, .02, z * 1.25))
					C(n, "satin", .012, .08, Vector3(x * 1.05, 0, z * 1.25))
			S(n, "bedroll", [[-.8, 0], [.8, 0], [.8, .1], [-.8, .1]], .6, Vector3(-.3, .02, -.05), Vector3(), .04)
			M(n, "ranger", .2, Vector3(.35, .17, -.5), Vector3(1, .9, .8), .5)
			O(n, "l_amber", .05, Vector3(.2, .3, .2))
			C(n, "park", .07, .05, Vector3(.2, .2, .2))
			C(n, "park", .06, .2, Vector3(.2, 0, .2))
			lamp(n, Color(1, .7, .35), 1.3, 3.5, Vector3(.2, .6, .3))
		"campfire":
			for i in 11:
				var a := i * TAU / 11
				M(n, stone(.22 + .05 * (i % 3)), .11, Vector3(cos(a) * .4, .06, sin(a) * .4), Vector3(1, .8, 1), .6, i, 20)
			for i in 6:
				var a := i * TAU / 6
				L(n, "soot", .045, Vector3(cos(a) * .3, .04, sin(a) * .3), Vector3(-cos(a + .3) * .05, .26, -sin(a + .3) * .05))
			M(n, "ember", .2, Vector3(0, .02, 0), Vector3(1.3, .3, 1.3), .7)
			fire(n, Vector3(0, .12, 0), 1.5)
			for i in 3:
				var a := i * TAU / 3 + .4
				L(n, "burl", .022, Vector3(cos(a) * .55, 0, sin(a) * .55), Vector3(-cos(a) * .06, 1.35, -sin(a) * .06))
			W(n, "satin", .006, [Vector3(0, 1.28, 0), Vector3(0, 1.1, 0), Vector3(0, 1.0, 0)])
			V(n, "soot", [[.72, .09], [.76, .14], [.9, .15], [.92, .16], [.92, .13], [.78, .11], [.78, 0]])
			W(n, "satin", .006, [Vector3(-.15, .9, 0), Vector3(-.09, 1.0, 0), Vector3(.09, 1.0, 0), Vector3(.15, .9, 0)])
		"sandbags":
			for y in 4:
				for i in 5 - y % 2:
					var x := (i - (4 - y % 2) / 2.0) * .42
					for z in ([-.16, .16] if y < 2 else [0.0]):
						var turn := Vector3(0, .1 * sin(i * 5 + y * 3 + z * 9), .05 * sin(i * 3 + y * 2))
						var at := Vector3(x, .1 + y * .18, z + .02 * sin(i * 7 + y))
						var bag := Node3D.new()
						bag.position = at
						bag.rotation = turn
						n.add_child(bag)
						S(bag, "canvas" if (i + y) % 3 else "sand", [[-.155, -.095], [.155, -.095], [.165, .06], [.1, .1], [-.1, .1], [-.165, .06]], .42, Vector3(), Vector3(), .07)
						S(bag, "canvas" if (i + y) % 3 else "sand", [[-.05, -.03], [.05, -.03], [.08, .03], [-.08, .03]], .06, Vector3(.225, -.01, 0), Vector3(), .012)
						W(bag, "cord", .007, [Vector3(.207, -.04, 0), Vector3(.207, 0, .06), Vector3(.207, .04, 0), Vector3(.207, 0, -.06), Vector3(.207, -.04, 0)], 6, 14)
						L(bag, "cord", .003, Vector3(-.19, .005, .163), Vector3(.19, .005, .163))
						L(bag, "cord", .003, Vector3(-.19, .005, -.163), Vector3(.19, .005, -.163))
		"grave":
			S(n, stone(.26), [[-.36, 0], [.36, 0], [.36, .75], [.26, .95], [0, 1.04], [-.26, .95], [-.36, .75]], .16, Vector3(0, .02, -.3), Vector3(-.06, PI / 2, .04), .02)
			B(n, stone(.22), Vector3(.95, .1, .32), Vector3(0, .05, -.3))
			T(n, "HERE LIES", .07, "ink", Vector3(0, .8, -.21), Vector3(-.06, 0, .04))
			T(n, "NOBODY YET", .085, "ink", Vector3(0, .64, -.2), Vector3(-.06, 0, .04))
			M(n, K(Color(.09, .06, .04)), .4, Vector3(0, .02, .35), Vector3(1, .3, 1.6), .6)
			for i in 3:
				M(n, K(Color(.07, .12, .03)), .07, Vector3(-.3 + i * .3, .1, -.18), Vector3(1.4, .8, 1), .9, i, 16)
			for i in 4:
				L(n, "cylgreen", .005, Vector3(.1, .15, .05), Vector3(.02 + i * .04, .17, -.16))
				O(n, "scarfred", .03, Vector3(.02 + i * .04, .18, -.17))
		"tomb":
			B(n, stone(.24), Vector3(.7, .16, .55), Vector3(0, .08, 0))
			B(n, stone(.27), Vector3(.5, .16, .4), Vector3(0, .24, 0))
			S(n, stone(.3), [[-.09, 0], [.09, 0], [.08, .8], [.36, .8], [.36, .98], [.08, .98], [.08, 1.4], [-.08, 1.4], [-.08, .98], [-.36, .98], [-.36, .8], [-.08, .8]], .15, Vector3(0, .3, 0), Vector3(0, PI / 2, 0), .02)
			R(n, stone(.28), .24, .035, Vector3(0, 1.19, 0), Vector3())
			for k in 3:
				var o := []
				for i in 9:
					var a := i * .9 + k * 2
					o.append(Vector3(cos(a) * .12, .3 + i * .11, sin(a) * .12))
				W(n, K(Color(.1, .08, .04)), .01, o)
				for i in 9:
					S(n, K(Color(.06, .14, .04)), [[-.04, 0], [.0, -.03], [.04, 0], [0, .06]], .006, o[i] * Vector3(1.15, 1, 1.15), Vector3(i, i * 2, k), .002)
		"deadtree":
			var bark := K(Color(.14, .11, .09))
			W(n, bark, func(t: float) -> float: return .2 * (1 - t * .75) + .12 * exp(-t * 14), [Vector3(0, -.05, 0), Vector3(.05, .8, .03), Vector3(-.08, 1.7, .08), Vector3(.12, 2.8, -.05), Vector3(.05, 3.8, .1)], 16, 60)
			for i in 11:
				var a := i * 2.4
				var y := 1.2 + i * .24
				var l := 1.3 - i * .07
				var s := Vector3(cos(a), 0, sin(a))
				W(n, bark, func(t: float) -> float: return .06 * (1 - t) + .006, [Vector3(0, y, 0), s * l * .4 + Vector3(0, y + .2, 0), s * l * .7 + Vector3(.1, y + .3, -.1), s * l + Vector3(0, y + .75, 0)], 8, 24)
				W(n, bark, func(t: float) -> float: return .025 * (1 - t) + .003, [s * l * .6 + Vector3(.05, y + .28, 0), s * l * .8 + Vector3(-s.z * .2, y + .3, s.x * .2), s * l * .9 + Vector3(-s.z * .5, y + .55, s.x * .5)], 6, 14)
			for i in 5:
				var a := i * TAU / 5
				W(n, bark, func(t: float) -> float: return .09 * (1 - t) + .01, [Vector3(cos(a) * .1, .15, sin(a) * .1), Vector3(cos(a) * .35, .05, sin(a) * .35), Vector3(cos(a + .3) * .6, -.03, sin(a + .3) * .6)], 8, 16)
		"boulder":
			M(n, K(Color(.2, .19, .175), 1.0), .72, Vector3(0, .42, 0), Vector3(1.1, .85, .95), .38, 21, 64)
			M(n, stone(.2), .34, Vector3(.7, .14, .4), Vector3(1, .8, 1), .6, 4)
			M(n, stone(.28), .22, Vector3(-.65, .1, .5), Vector3(1.2, .7, 1), .6, 8)
			for i in 5:
				M(n, K(Color(.08, .12, .04)), .2, Vector3(cos(i * 1.4) * .4, .85 + .08 * sin(i * 3), sin(i * 1.4) * .35), Vector3(1.4, .3, 1.2), .8, i, 24)
		"bicycle":
			for z in [-.52, .52]:
				R(n, "polymer", .33, .018, Vector3(0, .35, z), Vector3(0, PI / 2, 0))
				R(n, "satin", .31, .008, Vector3(0, .35, z), Vector3(0, PI / 2, 0))
				for i in 14:
					var a := i * TAU / 14
					L(n, "satin", .002, Vector3(0, .35, z), Vector3(0, .35 + sin(a) * .31, z + cos(a) * .31))
			for q in [[0, .35, -.52, 0, .38, -.08], [0, .35, -.52, 0, .78, -.2], [0, .38, -.08, 0, .84, -.23], [0, .38, -.08, 0, .78, .36], [0, .76, -.2, 0, .8, .36], [0, .92, .33, 0, .35, .52]]:
				L(n, "storm", .016, Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]))
			S(n, "oxblood", [[-.14, 0], [.12, .01], [.12, .04], [-.12, .06]], .13, Vector3(0, .85, -.24), Vector3(), .02)
			W(n, "satin", .012, [Vector3(-.28, .98, .2), Vector3(-.22, 1.0, .32), Vector3(0, .94, .35), Vector3(.22, 1.0, .32), Vector3(.28, .98, .2)])
			R(n, "satin", .09, .008, Vector3(.03, .38, -.08), Vector3(0, PI / 2, 0))
			for s in [-1, 1]:
				L(n, "satin", .01, Vector3(s * .04, .38, -.08), Vector3(s * .05, .38 + s * .16, -.08))
				B(n, "polymer", Vector3(.09, .02, .06), Vector3(s * .1, .38 + s * .16, -.08))
			W(n, "satin", .008, [Vector3(-.12, .96, .42), Vector3(-.13, .72, .5), Vector3(.13, .72, .5), Vector3(.12, .96, .42)])
			for i in 5:
				L(n, "satin", .004, Vector3(-.13, .75 + i * .045, .5), Vector3(.13, .75 + i * .045, .5))
		"shopcart":
			var q := [Vector3(-.24, .95, -.42), Vector3(.24, .95, -.42), Vector3(.19, .88, .45), Vector3(-.19, .88, .45)]
			var d := [Vector3(-.2, .52, -.34), Vector3(.2, .52, -.34), Vector3(.16, .55, .38), Vector3(-.16, .55, .38)]
			for i in 4:
				L(n, "satin", .009, q[i], q[(i + 1) % 4])
				L(n, "satin", .007, d[i], d[(i + 1) % 4])
				for k in 9:
					L(n, "satin", .003, q[i].lerp(q[(i + 1) % 4], k / 9.0), d[i].lerp(d[(i + 1) % 4], k / 9.0))
				for k in 3:
					L(n, "satin", .003, q[i].lerp(d[i], (k + 1) / 4.0), q[(i + 1) % 4].lerp(d[(i + 1) % 4], (k + 1) / 4.0))
			for k in 8:
				L(n, "satin", .003, d[0].lerp(d[3], k / 8.0), d[1].lerp(d[2], k / 8.0))
			for x in [-1, 1]:
				W(n, "satin", .012, [Vector3(x * .22, 1.02, -.5), Vector3(x * .2, .6, -.36), Vector3(x * .22, .2, -.35), Vector3(x * .2, .15, .4)])
				for z in [-.35, .4]:
					C(n, "polymer", .05, .025, Vector3(x * .21, .05, z), Vector3(0, 0, -PI / 2))
					L(n, "satin", .007, Vector3(x * .21, .05, z), Vector3(x * .21, .17, z))
			C(n, "alert", .02, .46, Vector3(-.23, 1.02, -.5), Vector3(0, 0, -PI / 2))
			C(n, "tin", .06, .14, Vector3(.05, .57, .1))
			B(n, "sand", Vector3(.16, .2, .1), Vector3(-.08, .66, -.1), Vector3(0, .4, 0))
			O(n, "belly", .09, Vector3(.02, .66, .24))
			O(n, "ink", .03, Vector3(.0, .67, .32))
		"roadblock":
			for x in [-1, 1]:
				S(n, "ceramic", [[-.3, 0], [.3, 0], [.05, 1.05], [-.05, 1.05]], .06, Vector3(x * .7, 0, 0), Vector3(), .01)
			for y in [.55, .9]:
				B(n, "ceramic", Vector3(1.8, .2, .035), Vector3(0, y, .1))
				for i in 6:
					S(n, "flare", [[-.07, -.1], [.03, -.1], [.09, .1], [-.01, .1]], .006, Vector3(-.75 + i * .3, y, .121), Vector3(0, PI / 2, 0), .001)
					S(n, "flare", [[-.07, -.1], [.03, -.1], [.09, .1], [-.01, .1]], .006, Vector3(-.75 + i * .3, y, .079), Vector3(0, PI / 2, 0), .001)
			for x in [-1, 1]:
				C(n, "ink", .07, .04, Vector3(x * .7, 1.05, .03))
				var h := hub(n, ["blink", 1.2, .5 if x > 0 else 0.0])
				O(h, "l_amber", .075, Vector3(x * .7, 1.16, .03), Vector3(1, 1, .7))
				lamp(h, Color(1, .6, .15), 1.2, 3, Vector3(x * .7, 1.2, .2))
		"loo":
			S(n, "cylblue", [[-.5, .08], [.45, .08], [.5, 2.0], [-.5, 2.0]], 1.05, Vector3(), Vector3(), .02)
			S(n, "ceramic", [[-.55, 0], [.55, 0], [.4, .16], [-.4, .2]], 1.12, Vector3(0, 2.0, 0), Vector3(), .04)
			B(n, "polymer", Vector3(1.1, .1, 1.05), Vector3(0, .05, 0))
			B(n, "slate", Vector3(.75, 1.75, .04), Vector3(0, 1.02, .5), Vector3(.025, 0, 0))
			for i in 5:
				B(n, "ink", Vector3(.4, .02, .02), Vector3(0, 1.65 + i * .04, .54))
			B(n, "satin", Vector3(.05, .14, .05), Vector3(.3, 1.05, .54))
			B(n, "l_red", Vector3(.1, .035, .01), Vector3(.3, 1.2, .54))
			T(n, "OCCUPIED", .08, "stencil", Vector3(0, 1.4, .535))
			C(n, "ink", .05, .4, Vector3(-.35, 2.05, -.35))
			paint(n, 22, Vector2(0.99, 0.63), Color.WHITE, Vector3(0, .1, .6) + Vector3(0, 0.020, 0))
		"dish":
			V(n, "park", [[0, .4], [.08, .4], [.12, .16], [1.0, .12], [1.0, 0]])
			var h := hub(n, ["sweep", .25, 1.2], Vector3(0, 1.0, 0))
			B(h, "park", Vector3(.3, .3, .3), Vector3(0, .1, 0))
			var d := Node3D.new()
			d.position = Vector3(0, .5, .1)
			d.rotation.x = -.6
			h.add_child(d)
			Smith.on(d, Forge.grid(14, 44, func(u: float, v: float) -> Vector3: var a := v * TAU; return Vector3(cos(a) * u * .85, sin(a) * u * .85, .32 * u * u)), "ceramic")
			Smith.on(d, Forge.grid(14, 44, func(u: float, v: float) -> Vector3: var a := -v * TAU; return Vector3(cos(a) * u * .85, sin(a) * u * .85, .32 * u * u - .02)), "slate")
			R(d, "satin", .85, .014, Vector3(0, 0, .31))
			for i in 3:
				var a := i * TAU / 3
				L(d, "satin", .01, Vector3(cos(a) * .6, sin(a) * .6, .16), Vector3(0, 0, .75))
			C(d, "graphite", .05, .12, Vector3(0, 0, .7), Vector3(PI / 2, 0, 0))
			O(d, "l_red", .02, Vector3(0, 0, .84))
			B(n, "slate", Vector3(.3, .4, .2), Vector3(0, .5, .2))
		"flagpole":
			V(n, "satin", [[0, .2], [.06, .2], [.1, .05], [4.2, .025], [4.2, 0]])
			O(n, "gilt", .06, Vector3(0, 4.25, 0))
			var h := hub(n, ["sweep", 1.3, .18], Vector3(0, 3.6, 0))
			for s in [0, 1]:
				Smith.on(h, Forge.grid(12, 40, func(u: float, v: float) -> Vector3: v = 1 - v if s else v; var rag := maxf(0, .12 * sin(u * 40) + .1 * sin(u * 17)) * v; return Vector3(v * (1.3 - rag), (1 - u) * .8 - .4 - .12 * v, .1 * sin(v * 8) * v + s * .004)), "scarfred")
			L(n, "cord", .006, Vector3(.05, .8, .03), Vector3(.03, 4.1, .03))
		"fountain":
			V(n, stone(.42), [[0, 1.15], [.3, 1.15], [.42, 1.2], [.46, 1.2], [.46, 1.05], [.2, 1.0], [.2, 0]], Vector3(), Vector3(), 60)
			C(n, K(Color(.03, .12, .13), .04), 1.03, .03, Vector3(0, .3, 0), Vector3(), 60)
			V(n, stone(.45), [[.2, .3], [.35, .18], [.8, .12], [.95, .2], [1.05, .55], [1.12, .58], [1.12, .5], [1.02, .3], [1.02, 0]], Vector3(), Vector3(), 50)
			V(n, stone(.45), [[1.0, .1], [1.35, .06], [1.42, .1], [1.5, .27], [1.54, .27], [1.5, .1], [1.62, .04], [1.62, 0]])
			for i in 9:
				var a := i * TAU / 9
				var h := hub(n, ["flicker", 11.0 + i, i])
				W(h, glass(Color(.75, .95, 1), .3), .016, [Vector3(cos(a) * .27, 1.52, sin(a) * .27), Vector3(cos(a) * .42, 1.45, sin(a) * .42), Vector3(cos(a) * .5, 1.1, sin(a) * .5)], 8, 12)
				W(h, glass(Color(.75, .95, 1), .3), .02, [Vector3(cos(a + .3) * .57, 1.1, sin(a + .3) * .57), Vector3(cos(a + .3) * .72, .95, sin(a + .3) * .72), Vector3(cos(a + .3) * .8, .33, sin(a + .3) * .8)], 8, 14)
		"well":
			for y in 4:
				for i in 12:
					var a := (i + .5 * (y % 2)) * TAU / 12
					B(n, stone(.24 + .04 * ((i * 5 + y) % 3)), Vector3(.36, .19, .2), Vector3(cos(a) * .7, .1 + y * .2, sin(a) * .7), Vector3(0, PI / 2 - a, 0))
			C(n, "ink", .6, .02, Vector3(0, .55, 0))
			for x in [-1, 1]:
				B(n, K(Color(.2, .13, .08)), Vector3(.1, 1.5, .1), Vector3(x * .72, 1.4, 0))
			for s in [-1, 1]:
				B(n, K(Color(.24, .15, .09)), Vector3(1.8, .05, .75), Vector3(0, 2.22, s * .29), Vector3(s * .65, 0, 0))
			C(n, "burl", .07, 1.35, Vector3(-.68, 1.6, 0), Vector3(0, 0, -PI / 2))
			for i in 6:
				R(n, "cord", .075, .014, Vector3(-.1 + i * .035, 1.6, 0), Vector3(0, PI / 2, 0))
			W(n, "satin", .015, [Vector3(.68, 1.6, 0), Vector3(.85, 1.6, 0), Vector3(.87, 1.4, 0), Vector3(1.0, 1.4, 0)])
			L(n, "cord", .012, Vector3(0, 1.55, .07), Vector3(0, 1.0, .07))
			V(n, "burl", [[0, .1], [.24, .14], [.24, .12], [.03, .08], [.03, 0]], Vector3(0, .74, .07))
			W(n, "satin", .007, [Vector3(-.13, .97, .07), Vector3(0, 1.1, .07), Vector3(.13, .97, .07)])
		"stump":
			V(n, K(Color(.17, .12, .08)), [[-.02, .42], [.08, .34], [.5, .31], [.52, .3], [.52, 0]], Vector3(), Vector3(), 22)
			C(n, K(Color(.45, .32, .18)), .285, .012, Vector3(0, .515, 0))
			for i in 4:
				R(n, K(Color(.3, .2, .11)), .06 + i * .06, .004, Vector3(0, .527, 0), Vector3(PI / 2, 0, 0))
			S(n, "sawsteel", [[-.02, -.1], [.12, -.13], [.14, 0], [.12, .13], [-.02, .1]], .035, Vector3(.02, .62, 0), Vector3(1.1, 0, 0), .008)
			W(n, "burl", .02, [Vector3(.02, .68, -.02), Vector3(.02, .9, -.35), Vector3(.02, 1.1, -.65)])
			paint(n, 22, Vector2(0.65, 0.54), Color.WHITE, Vector3(.05, .53, .1) + Vector3(0, 0.016, 0))
			W(n, "ivred", .02, [Vector3(.1, .53, .25), Vector3(.12, .45, .32), Vector3(.13, .1, .36)])
		"mast":
			for i in 3:
				var a := i * TAU / 3 + .5
				var b := (i + 1) * TAU / 3 + .5
				L(n, "alert", .028, leg(a, 0), leg(a, 5))
				for k in 8:
					L(n, "ceramic" if k % 2 else "alert", .012, leg(a, k * .62), leg(b, k * .62))
					L(n, "ceramic" if k % 2 else "alert", .01, leg(a, k * .62), leg(b, (k + 1) * .62))
			L(n, "satin", .015, Vector3(0, 4.8, 0), Vector3(0, 6.0, 0))
			for y in [3.2, 4.1]:
				C(n, "ceramic", .22, .1, Vector3(.25, y, 0), Vector3(0, 0, -PI / 2))
			var h := hub(n, ["blink", .6])
			O(h, "l_red", .07, Vector3(0, 5.1, 0))
			lamp(h, Color(1, .1, .05), 3, 7, Vector3(0, 5.0, 0))
			B(n, "slate", Vector3(.5, .7, .3), Vector3(0, .35, 0))
		"guntruck", "copter":
			var r: Node3D = Rides.technical() if id == "guntruck" else Rides.bird()
			r.scale = Vector3.ONE * (.8 if id == "guntruck" else .62)
			n.add_child(r)
		"mailbox":
			V(n, "medred", [[0, .22], [.08, .22], [.1, .19], [1.15, .19], [1.18, .23], [1.24, .23], [1.32, .14], [1.34, 0]])
			B(n, "ink", Vector3(.2, .03, .03), Vector3(0, 1.05, .185))
			B(n, "enamel", Vector3(.16, .2, .01), Vector3(0, .8, .19))
			T(n, "NO MAIL", .035, "ink", Vector3(0, .82, .197))
			B(n, "paper", Vector3(.13, .1, .004), Vector3(.02, 1.04, .22), Vector3(.7, .2, .1))
			R(n, "brassy", .02, .004, Vector3(.05, .6, .19))
		"scarecrow":
			var q := Node3D.new() # it was sewn facing the other way
			q.rotation.y = PI
			n.add_child(q)
			n = q
			L(n, "burl", .035, Vector3(0, 0, 0), Vector3(0, 1.7, 0))
			L(n, "burl", .028, Vector3(-.75, 1.4, 0), Vector3(.75, 1.42, 0))
			M(n, "cloak2", .24, Vector3(0, 1.12, 0), Vector3(1, 1.5, .7), .4, 2)
			for x in [-1, 1]:
				W(n, "cloak2", func(t: float) -> float: return .085 - .02 * t, [Vector3(x * .12, 1.36, 0), Vector3(x * .4, 1.4, .0), Vector3(x * .66, 1.36, .02)])
				for i in 7:
					L(n, "comb", .005, Vector3(x * .64, 1.36, 0), Vector3(x * (.82 + .02 * (i % 3)), 1.3 + i * .025, -.06 + i * .02))
				W(n, "ranger", func(t: float) -> float: return .1 - .03 * t, [Vector3(x * .08, .85, 0), Vector3(x * .14, .6, .02), Vector3(x * .13, .3, .0)])
			M(n, "canvas", .16, Vector3(0, 1.68, -.02), Vector3(.95, 1.1, .95), .2, 5)
			for x in [-1, 1]:
				C(n, "ink", .03, .01, Vector3(x * .06, 1.72, -.165), Vector3(-PI / 2, 0, 0))
			W(n, "ink", .006, [Vector3(-.08, 1.62, -.16), Vector3(0, 1.585, -.172), Vector3(.08, 1.62, -.16)])
			V(n, "hide", [[1.78, .3], [1.8, .3], [1.81, .15], [1.98, .11], [2.0, 0]], Vector3(), Vector3(.08, 0, .05))
			W(n, "cord", .015, [Vector3(-.12, 1.54, -.08), Vector3(0, 1.52, -.14), Vector3(.12, 1.54, -.08), Vector3(0, 1.54, .12), Vector3(-.12, 1.54, -.08)])
