extends Lore
## Open all night. Nobody left.
static func build(n: Node3D, id: String) -> void:
	match id:
		"din_booth":
			for s: int in [-1, 1]:
				S(n, "crimson", [[-.2, .12], [.28, .12], [.28, .42], [.2, .48], [-.08, .47], [-.16, 1.05], [-.26, 1.05], [-.28, .12]], 1.1, Vector3(0, 0, s * -.72), Vector3(0, 0.0 if s > 0 else PI, 0), .04)
				B(n, "satin", Vector3(1.14, .12, .5), Vector3(0, .06, s * -.72))
				for i in 6:
					L(n, "ivory", .008, Vector3(-.45 + i * .18, .5, s * (-.62 - .13)), Vector3(-.45 + i * .18, 1.0, s * (-.62 - .22)))
			C(n, "satin", .22, .03, Vector3())
			L(n, "satin", .04, Vector3(0, 0, 0), Vector3(0, .74, 0))
			B(n, "ivory", Vector3(1.05, .04, .62), Vector3(0, .75, 0))
			B(n, "satin", Vector3(1.07, .03, .64), Vector3(0, .742, 0))
			for s: int in [-1, 1]:
				V(n, "ceramic", [[0, .06], [.012, .11], [.018, .1], [.008, 0]], Vector3(s * .22, .77, s * .12))
				M(n, "sinew" if s > 0 else "bronze", .055, Vector3(s * .22, .8, s * .12), Vector3(1, .5, 1), .5, s + 3)
			bottle(n, Color(.7, .05, .02), Vector3(-.42, .77, -.02), .18, .028)
			bottle(n, Color(.8, .6, .05), Vector3(-.42, .77, .08), .18, .028)
			W(n, "ivred", .012, [Vector3(.1, .775, .05), Vector3(.25, .775, .18), Vector3(.3, .76, .32), Vector3(.3, .5, .325)])
		"din_counter":
			B(n, "satin", Vector3(1.9, .92, .55), Vector3(0, .46, -.2))
			for i in 19:
				B(n, "medred" if i % 2 else "ivory", Vector3(.1, .62, .02), Vector3(-.9 + i * .1, .5, .08))
			B(n, "ivory", Vector3(2.0, .06, .7), Vector3(0, .95, -.16))
			B(n, "satin", Vector3(2.02, .04, .72), Vector3(0, .945, -.16))
			for i in 3:
				var x := -.62 + i * .62
				C(n, "satin", .16, .03, Vector3(x, 0, .5))
				L(n, "satin", .035, Vector3(x, 0, .5), Vector3(x, .6, .5))
				V(n, "crimson", [[0, .17], [.03, .19], [.08, .18], [.1, 0]], Vector3(x, .6, .5))
				hoop(n, "satin", .185, .012, Vector3(x, .61, .5))
			V(n, glass(Color(.9, 1, 1), .2), [[0, .16], [.1, .16], [.2, .1], [.23, 0]], Vector3(-.6, .99, -.18))
			V(n, "ceramic", [[0, .1], [.01, .18], [.02, .17], [.01, 0]], Vector3(-.6, .98, -.18))
			M(n, "bronze", .11, Vector3(-.6, 1.04, -.18), Vector3(1, .55, 1), .3)
			W(n, "sinew", .012, [Vector3(-.62, 1.08, -.14), Vector3(-.58, 1.13, -.1), Vector3(-.52, 1.06, -.07)])
			B(n, "tin", Vector3(.16, .15, .12), Vector3(.1, 1.055, -.2))
			B(n, "ivory", Vector3(.14, .12, .13), Vector3(.1, 1.06, -.2))
			C(n, "brassy", .05, .03, Vector3(.5, .98, 0))
			V(n, "brassy", [[0, .05], [.03, .045], [.05, .01], [.06, .01]], Vector3(.5, 1.0, 0))
		"din_grill":
			B(n, "satin", Vector3(1.5, .85, .7), Vector3(0, .425, 0))
			B(n, "soot", Vector3(.85, .04, .6), Vector3(-.28, .87, 0))
			B(n, "satin", Vector3(1.5, .5, .04), Vector3(0, 1.1, -.34))
			for i in 6:
				M(n, "sinew" if i % 2 else "bronze", .07, Vector3(-.55 + (i % 3) * .25, .9, -.12 + (i / 3) * .24), Vector3(1, .3, 1), .3, i, 18)
			for i in 5:
				bone(n, Vector3(-.2 + i * .022, .905, .18), Vector3(-.22 + i * .034, .905, .3 - .008 * absi(i - 2)), .008)
			for s: int in [0, 1]:
				B(n, "_void", Vector3(.2, .01, .45), Vector3(.35 + s * .24, .856, 0))
				B(n, K(Color(.3, .17, .02), .05), Vector3(.19, .004, .44), Vector3(.35 + s * .24, .858, 0))
				S(n, "tin", [[-.17, -.03], [.17, -.03], [.18, .09], [.17, .09], [.16, -.02], [-.16, -.02], [-.17, .09], [-.18, .09]], .15, Vector3(.35 + s * .24, .88 + .1 * s, 0), Vector3(), .003)
				L(n, "tin", .009, Vector3(.35 + s * .24, .95 + .1 * s, .17), Vector3(.35 + s * .24, 1.0 + .1 * s, .42))
			for i in 5:
				C(n, "medred" if i == 2 else "ink", .03, .03, Vector3(-.55 + i * .27, .72, .35), Vector3(PI / 2, 0, 0), 16)
			for x: int in [-1, 1]:
				B(n, "satin", Vector3(.68, .5, .02), Vector3(x * .36, .36, .352))
				B(n, "ink", Vector3(.4, .02, .03), Vector3(x * .36, .57, .375))
			B(n, "satin", Vector3(1.5, .45, .03), Vector3(0, 1.56, -.345))
			for x: int in [-1, 1]:
				B(n, "slate", Vector3(.05, .95, .05), Vector3(x * .7, 1.32, -.3))
			S(n, "satin", [[-.36, 0], [.4, 0], [.1, .4], [-.36, .4]], 1.5, Vector3(0, 1.75, 0), Vector3(), .02)
			lamp(n, Color(1, .7, .4), 1.2, 3, Vector3(-.2, 1.5, .1))
		"din_sign":
			for x: int in [-1, 1]:
				L(n, "slate", .05, Vector3(x * .55, 0, 0), Vector3(x * .55, 2.0, 0))
			S(n, "teal", [[-1.0, 0], [.7, -.05], [1.05, .35], [.75, .75], [-.95, .65]], .22, Vector3(0, 2.0, 0), Vector3(0, PI / 2, 0), .03)
			for z: int in [-1, 1]:
				T(n, "DINER", .42, "l_red", Vector3(-.06, 2.34, z * .13), Vector3(0, 0 if z > 0 else PI, 0))
				T(n, "OPEN 24 H", .14, "ivory", Vector3(-.05, 2.08, z * .125), Vector3(0, 0 if z > 0 else PI, 0))
			for i in 9:
				O(n, "l_gold", .03, Vector3(-.95 + i * .2, 2.72 + .008 * i, .0), Vector3.ONE, 10)
			var l := hub(n, ["flicker", 3.0, .0], Vector3(0, 2.35, .5))
			lamp(l, Color(1, .15, .08), 2.4, 6, Vector3())
		"din_shake":
			table(n, "ivory", 1.0, .5, .85, "satin")
			for i in 3:
				var x := -.3 + i * .3
				B(n, "teal", Vector3(.09, .4, .1), Vector3(x, 1.05, -.12))
				S(n, "teal", [[-.1, 0], [.12, 0], [.12, .07], [-.02, .12], [-.1, .1]], .11, Vector3(x, 1.24, -.05), Vector3(), .02)
				V(n, "satin", [[0, .04], [.18, .055], [.18, .05], [.01, 0]], Vector3(x, .86, .0))
				var h: Node3D = hub(n, ["spin", 9.0], Vector3(x, .92, .0))
				L(h, "satin", .006, Vector3(), Vector3(0, .33, 0))
				B(h, "satin", Vector3(.05, .01, .015), Vector3())
			for i in 2:
				V(n, glass(Color(1, .5, .6), .55), [[0, .035], [.02, .012], [.05, .02], [.2, .05]], Vector3(-.12 + i * .28, .85, .19))
				M(n, "ivory", .045, Vector3(-.12 + i * .28, 1.06, .19), Vector3(1, .8, 1), .5)
				O(n, "eyewhite" if i else "medred", .018, Vector3(-.12 + i * .28, 1.105, .19))
				L(n, "medred", .004, Vector3(-.12 + i * .28, .95, .19), Vector3(-.08 + i * .28, 1.18, .19))
		"din_meatrail":
			for x: int in [-1, 1]:
				L(n, "satin", .035, Vector3(x * .9, 0, 0), Vector3(x * .9, 2.2, 0))
				B(n, "satin", Vector3(.08, .06, .8), Vector3(x * .9, .03, 0))
			L(n, "satin", .03, Vector3(-.95, 2.2, 0), Vector3(.95, 2.2, 0))
			for i in 4:
				var h: Node3D = hub(n, ["swing", .8 + i * .23, .05], Vector3(-.65 + i * .43, 2.17, 0))
				W(h, "satin", .01, [Vector3(0, .05, 0), Vector3(.03, 0, 0), Vector3(0, -.15, 0), Vector3(-.03, -.25, 0), Vector3(.02, -.28, 0)])
				if i == 2:
					M(h, "medcloth", .22, Vector3(0, -.95, 0), Vector3(.85, 3.2, .8), .25, 5)
					for k in 4:
						hoop(h, "cord", .17, .012, Vector3(0, -.55 - k * .28, 0))
				else:
					M(h, "sinew", .2, Vector3(0, -.8, 0), Vector3(.9, 2.6, .55), .4, i + 2)
					for k in 7:
						W(h, "bone", .011, [Vector3(-.13, -.6 - k * .08, .07), Vector3(0, -.62 - k * .08, .125), Vector3(.13, -.6 - k * .08, .07)], 6, 12)
			stain(n, Color(.2, .01, .01), .6, Vector3(0, .01, .1), Vector3(1.6, 1, .7), .15)
		"din_freezer":
			B(n, "ivory", Vector3(1.5, .8, .65), Vector3(0, .42, 0))
			B(n, "slate", Vector3(1.45, .06, .6), Vector3(0, .03, 0))
			B(n, "_void", Vector3(1.36, .02, .52), Vector3(0, .825, 0))
			B(n, "ivory", Vector3(1.5, .06, .65), Vector3(0, 1.1, -.42), Vector3(-1.0, 0, 0))
			for i in 5:
				C(n, "satin", .125, .05, Vector3(-.54 + i * .27, .8, -.11), Vector3(), 28)
				O(n, K([Color(.75, .3, .38), Color(.3, .17, .09), Color(.86, .74, .5), Color(.35, .55, .4), Color(.6, .04, .05)][i], .6), .115, Vector3(-.54 + i * .27, .835, -.11), Vector3(1, .45, 1), 24)
			for i in 6:
				B(n, ["ivred", "cylblue", "ivory"][i % 3], Vector3(.17, .05, .09), Vector3(-.56 + i * .13, .84 + .012 * (i % 2), .13), Vector3(0, .5 * sin(i * 2.1), .06))
			W(n, "rime", .035, [Vector3(.25, .8, .1), Vector3(.33, .97, .22), Vector3(.35, .88, .38)], 9, 16)
			for i in 4:
				bone(n, Vector3(.33 + i * .02, .88, .37), Vector3(.32 + i * .028, .78, .4), .009)
			B(n, "l_cyan", Vector3(.08, .02, .01), Vector3(-.6, .7, .33))
			T(n, "ICE CREAM", .15, "cylblue", Vector3(.1, .45, .33))
			lamp(n, Color(.5, .85, 1), 1.4, 3, Vector3(0, 1.1, .1))
		"din_menu":
			B(n, "ink", Vector3(1.6, .95, .05), Vector3(0, 1.7, .025))
			B(n, "satin", Vector3(1.68, .05, .08), Vector3(0, 2.19, .04))
			B(n, "satin", Vector3(1.68, .05, .08), Vector3(0, 1.21, .04))
			T(n, "TODAY", .14, "medred", Vector3(0, 2.04, .052))
			for i in 5:
				T(n, ["COFFEE", "PIE", "BURGER", "RIBS", "THE COOK"][i], .085, "ivory" if i < 4 else "medred", Vector3(-.35, 1.87 - i * .13, .052))
				T(n, [".50", "1.20", "2.75", "FREE", "SOLD OUT"][i], .085, "ivory" if i < 3 else "medred", Vector3(.45, 1.87 - i * .13, .052))
		"din_dumpster":
			S(n, "cylgreen", [[-.45, .15], [.42, .15], [.5, .95], [-.45, 1.15]], 1.6, Vector3(), Vector3(), .03)
			for x: int in [-1, 1]:
				B(n, "cylgreen", Vector3(.06, .1, .7), Vector3(x * .83, .75, 0))
				for z: int in [-1, 1]:
					C(n, "polymer", .08, .05, Vector3(x * .65, .08, z * .32), Vector3(0, 0, PI / 2), 18)
				for i in 2:
					B(n, "cylgreen", Vector3(.05, .75, .04), Vector3(x * (.25 + i * .35), .55, .47), Vector3(.1, 0, 0))
			B(n, "polymer", Vector3(.78, .04, .98), Vector3(-.4, 1.1, .02), Vector3(.2, 0, 0))
			B(n, "polymer", Vector3(.78, .04, .98), Vector3(.4, 1.55, -.5), Vector3(-1.2, 0, 0))
			for i in 5:
				M(n, "ink", .2, Vector3(.15 + .15 * i, 1.02 + .04 * (i % 2), .1 * sin(i * 3.0)), Vector3(1, .8, 1), .4, i, 22)
			W(n, "ranger", .05, [Vector3(.5, 1.05, .2), Vector3(.55, 1.15, .42), Vector3(.52, .85, .58)], 9, 16)
			for i in 4:
				bone(n, Vector3(.5 + i * .02, .84, .58), Vector3(.49 + i * .027, .73, .6), .008)
			M(n, "ink", .25, Vector3(1.0, .17, .3), Vector3(1, .75, 1), .4, 9)
