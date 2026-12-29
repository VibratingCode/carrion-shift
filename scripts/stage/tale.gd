extends Stage
## Things that tell the story, and things to keep.
static func build(n: Node3D, id: String) -> void:
	match id:
		"note":
			B(n, "burl", Vector3(.4, .035, .4), Vector3(0, .62, 0))
			V(n, "burl", [[0, .16], [.03, .16], [.06, .03], [.6, .025], [.6, 0]])
			B(n, "paper", Vector3(.2, .004, .28), Vector3(.02, .642, 0), Vector3(0, .2, 0))
			for i in 7:
				B(n, "ink", Vector3(.14 - .03 * (i % 3), .001, .007), Vector3(.02, .6455, 0) + Vector3(0, 0, -.1 + i * .03).rotated(Vector3.UP, .2), Vector3(0, .2, 0))
			C(n, "tooth", .025, .09, Vector3(-.13, .638, -.12))
			var h := hub(n, ["flicker", 10.0, 1.0], Vector3(-.13, .73, -.12))
			V(h, "l_amber", [[0, 0], [.012, .01], [.05, 0]], Vector3(), Vector3(), 10)
			paint(n, 22, Vector2(0.16, 0.12), Color.WHITE, Vector3(.08, .645, .1) + Vector3(0, 0.016, 0))
			lamp(n, Color(1, .65, .3), .9, 2.5, Vector3(0, .95, 0))
		"terminal":
			S(n, "park", [[-.3, 0], [.25, 0], [.25, .7], [.36, .8], [.33, .88], [.05, .98], [-.02, 1.55], [-.3, 1.55]], .68, Vector3(), Vector3(), .02)
			B(n, "ink", Vector3(.56, .44, .02), Vector3(0, 1.28, .02), Vector3(-.12, 0, 0))
			screen(n, 1, Vector2(.5, .38), Color(.35, 1, .5), Vector3(0, 1.28, .034), Vector3(-.12, 0, 0), 1.2)
			for i in 33:
				B(n, "ceramic", Vector3(.036, .02, .036), Vector3(-.23 + (i % 11) * .046, .95 - (i / 11) * .018, .13 + (i / 11) * .05), Vector3(.35, 0, 0))
			C(n, "l_green", .014, .02, Vector3(.28, 1.05, .05), Vector3(PI / 2, 0, 0))
			W(n, "polymer", .03, [Vector3(-.2, .3, -.28), Vector3(-.25, .1, -.4), Vector3(-.4, .03, -.55)])
			B(n, "hazard", Vector3(.69, .05, .02), Vector3(0, .1, .25))
			T(n, "TERMINAL", .055, "stencil", Vector3(0, .55, .255))
			lamp(n, Color(.35, 1, .5), 1.3, 3, Vector3(0, 1.3, .6))
		"radioset":
			B(n, "burl", Vector3(.55, .6, .35), Vector3(0, .3, 0))
			B(n, GREEN, Vector3(.5, .3, .28), Vector3(0, .76, 0))
			C(n, "ink", .09, .01, Vector3(-.13, .77, .14), Vector3(PI / 2, 0, 0))
			for i in 5:
				B(n, "satin", Vector3(.16, .006, .006), Vector3(-.13, .71 + i * .03, .152))
			B(n, "l_amber", Vector3(.18, .05, .01), Vector3(.12, .84, .142))
			for i in 3:
				C(n, "ink", .022, .03, Vector3(.05 + i * .07, .73, .14), Vector3(PI / 2, 0, 0))
			L(n, "satin", .005, Vector3(.2, .9, -.1), Vector3(.35, 1.6, -.15))
			W(n, "ink", .007, [Vector3(-.2, .65, .15), Vector3(-.3, .5, .25), Vector3(-.2, .45, .3), Vector3(-.1, .62, .22)])
			B(n, "ink", Vector3(.06, .1, .035), Vector3(-.08, .65, .2), Vector3(-.5, 0, 0))
			lamp(n, Color(1, .7, .3), .7, 2.2, Vector3(.1, .9, .4))
		"phone":
			B(n, "burl", Vector3(.42, .72, .36), Vector3(0, .36, 0))
			S(n, "medred", [[-.11, 0], [.12, 0], [.12, .03], [-.03, .1], [-.11, .1]], .22, Vector3(0, .73, 0), Vector3(), .015)
			var h := hub(n, ["shake", 70, .003])
			W(h, "medred", .02, [Vector3(-.12, .85, -.04), Vector3(-.07, .88, -.04), Vector3(.07, .88, -.04), Vector3(.12, .85, -.04)])
			for x in [-1, 1]:
				C(h, "medred", .034, .03, Vector3(x * .12, .825, -.04))
			C(n, "ceramic", .055, .01, Vector3(0, .785, .05), Vector3(.45, 0, 0))
			for i in 10:
				var a := i * TAU / 11
				C(n, "ink", .008, .012, Vector3(cos(a) * .04, .787 - sin(a) * .017, .05 + sin(a) * .037), Vector3(.45, 0, 0), 8)
			W(n, "medred", .006, [Vector3(-.12, .82, -.02), Vector3(-.2, .75, .05), Vector3(-.17, .74, .12), Vector3(-.11, .75, .05)])
		"recorder":
			B(n, "burl", Vector3(.5, .6, .36), Vector3(0, .3, 0))
			B(n, "graphite", Vector3(.44, .12, .3), Vector3(0, .67, 0))
			for x in [-1, 1]:
				var h := hub(n, ["spin", 2.2], Vector3(x * .1, .735, -.04))
				C(h, "burnt", .06, .012, Vector3(0, .005, 0))
				C(h, "satin", .085, .003, Vector3())
				C(h, "satin", .085, .003, Vector3(0, .018, 0))
				for i in 3:
					var a := i * TAU / 3
					C(h, "ink", .018, .003, Vector3(cos(a) * .05, .0205, sin(a) * .05), Vector3(), 12)
			W(n, "burnt", .003, [Vector3(-.1, .75, .035), Vector3(0, .75, .06), Vector3(.1, .75, .035)])
			for i in 5:
				B(n, "l_red" if i == 0 else "ceramic", Vector3(.04, .012, .035), Vector3(-.12 + i * .06, .737, .11))
			B(n, "enamel", Vector3(.09, .05, .004), Vector3(.13, .68, .152))
			B(n, "crimson", Vector3(.003, .04, .003), Vector3(.14, .68, .155), Vector3(0, 0, -.5))
		"lever":
			B(n, "park", Vector3(.32, .9, .24), Vector3(0, .45, 0))
			B(n, "hazard", Vector3(.33, .08, .25), Vector3(0, .8, 0))
			B(n, "ink", Vector3(.06, .03, .2), Vector3(0, .905, 0))
			var h := hub(n, ["pull", 0], Vector3(0, .88, 0), Vector3(-.6, 0, 0))
			L(h, "satin", .018, Vector3(), Vector3(0, .38, 0))
			O(h, "crimson", .055, Vector3(0, .42, 0))
			C(n, "l_red", .025, .02, Vector3(.1, .65, .12), Vector3(PI / 2, 0, 0))
			T(n, "PULL", .08, "stencil", Vector3(-.03, .5, .125))
			W(n, "polymer", .025, [Vector3(.0, .1, -.12), Vector3(0, .03, -.3), Vector3(.2, .02, -.5)])
		"keypad":
			B(n, "park", Vector3(.12, 1.0, .1), Vector3(0, .5, 0))
			B(n, "park", Vector3(.35, .05, .3), Vector3(0, .025, 0))
			S(n, "graphite", [[-.05, 1.0], [.09, 1.0], [.02, 1.36], [-.05, 1.36]], .27, Vector3(), Vector3(), .012)
			var t := Vector3(-.19, 0, 0)
			screen(n, 1, Vector2(.18, .06), Color(1, .3, .15), Vector3(0, 1.3, .044), t)
			for i in 12:
				B(n, "ceramic" if i not in [9, 11] else "crimson" if i == 9 else "cylgreen", Vector3(.05, .042, .015), Vector3(-.065 + (i % 3) * .065, 1.225 - (i / 3) * .053, .053 + (i / 3) * .0104), t)
			lamp(n, Color(1, .3, .15), .6, 2, Vector3(0, 1.3, .4))
		"save":
			V(n, "slate", [[0, .5], [.06, .5], [.1, .4], [.1, 0]])
			R(n, "l_cyan", .44, .014, Vector3(0, .1, 0), Vector3(PI / 2, 0, 0))
			var h := hub(n, ["spin", .8], Vector3(0, .95, 0))
			S(h, "l_cyan", [[0, -.3], [.14, 0], [0, .3], [-.14, 0]], .16, Vector3(), Vector3(), .05)
			for i in 3:
				var a := i * TAU / 3
				S(h, "satin", [[-.03, -.2], [.03, -.25], [.05, .15], [0, .3], [-.03, .15]], .03, Vector3(cos(a) * .3, 0, sin(a) * .3), Vector3(0, -a, 0), .008)
			for i in 3:
				var a := i * TAU / 3 + .5
				W(n, "slate", .03, [Vector3(cos(a) * .42, .06, sin(a) * .42), Vector3(cos(a) * .48, .4, sin(a) * .48), Vector3(cos(a) * .36, .55, sin(a) * .36)])
			lamp(n, Color(.3, .85, 1), 2, 4, Vector3(0, 1, 0))
		"photo":
			B(n, "enamel", Vector3(.3, .008, .36), Vector3(0, .1, 0), Vector3(.5, .2, 0))
			paint(n, 19, Vector2(.25, .25), Color.WHITE, Vector3(0, .12, -.012)).rotation = Vector3(.5, .2, 0)
			paint(n, 22, Vector2(0.17, 0.12), Color.WHITE, Vector3(.09, .07, .12) + Vector3(0, 0.016, 0))
		"vial":
			V(n, glass(Color(.6, 1, .7), .3), [[0, .05], [.02, .06], [.3, .06], [.33, .035], [.36, .035], [.36, 0]])
			V(n, "l_lime", [[.015, .05], [.2, .05], [.2, 0]])
			C(n, "burl", .035, .05, Vector3(0, .35, 0))
			B(n, "paper", Vector3(.08, .07, .004), Vector3(0, .12, .06))
			lamp(n, Color(.6, 1, .2), .8, 1.8, Vector3(0, .3, .1))
		"charm":
			var h := hub(n, ["swing", 1.4, .2], Vector3(0, .5, 0))
			W(h, "gilt", .006, [Vector3(-.1, 0, 0), Vector3(-.07, -.15, 0), Vector3(0, -.22, 0), Vector3(.07, -.15, 0), Vector3(.1, 0, 0)])
			C(h, "gilt", .08, .015, Vector3(0, -.3, -.007), Vector3(PI / 2, 0, 0))
			O(h, "eyewhite", .05, Vector3(0, -.3, .01), Vector3(1.2, .8, .4))
			C(h, "iris_green", .022, .004, Vector3(0, -.3, .028), Vector3(PI / 2, 0, 0))
			O(h, "pupil", .011, Vector3(0, -.3, .032), Vector3(1, 1, .4), 10)
			L(n, "burl", .015, Vector3(0, 0, -.05), Vector3(0, .52, -.05))
			L(n, "burl", .012, Vector3(-.12, .5, -.02), Vector3(.12, .5, -.02))
			C(n, "burl", .1, .03, Vector3(0, 0, -.05))
		"tags":
			for i in 2:
				S(n, "satin", [[-.06, -.1], [.06, -.1], [.075, 0], [.06, .1], [-.06, .1], [-.075, 0]], .01, Vector3(-.04 + i * .1, .03 + i * .015, i * .06), Vector3(.15, .4 + i * .7, PI / 2 - .1), .003)
			for i in 12:
				var a := i * TAU / 12
				O(n, "satin", .011, Vector3(-.02 + cos(a) * .19, .02, -.12 + sin(a) * .13), Vector3.ONE, 8)
		"drive":
			B(n, "graphite", Vector3(.28, .07, .36), Vector3(0, .05, 0))
			B(n, "satin", Vector3(.2, .008, .2), Vector3(0, .088, -.04))
			B(n, "l_cyan", Vector3(.2, .012, .015), Vector3(0, .088, .12))
			B(n, "gilt", Vector3(.16, .03, .03), Vector3(0, .05, .185))
			T(n, "DO NOT READ", .025, "ink", Vector3(0, .094, -.04), Vector3(-PI / 2, 0, 0))
		"teddy":
			M(n, "hide", .12, Vector3(0, .13, 0), Vector3(1, 1.15, .9), .1)
			O(n, "hide", .1, Vector3(0, .32, .02))
			O(n, "canvas", .042, Vector3(0, .295, .105), Vector3(1.1, .8, .8))
			O(n, "ink", .014, Vector3(0, .31, .14), Vector3.ONE, 10)
			C(n, "ink", .016, .008, Vector3(-.036, .345, .105), Vector3(PI / 2, 0, 0))
			O(n, "l_red", .012, Vector3(.036, .345, .107), Vector3.ONE, 10)
			for x in [-1, 1]:
				O(n, "hide", .036, Vector3(x * .075, .4, .01), Vector3(1, 1, .6))
				W(n, "hide", .038, [Vector3(x * .09, .2, .02), Vector3(x * .16, .14, .06), Vector3(x * .15, .07, .1)])
				O(n, "hide", .05, Vector3(x * .08, .05, .13), Vector3(.9, .9, 1.4))
				O(n, "canvas", .03, Vector3(x * .08, .05, .19), Vector3(1, 1, .4))
			W(n, "ivred", .005, [Vector3(-.03, .2, .105), Vector3(0, .14, .115), Vector3(.03, .07, .1)])
			for i in 4:
				L(n, "ink", .003, Vector3(-.045 + i * .02, .19 - i * .032, .112), Vector3(-.01 + i * .02, .185 - i * .032, .115))
		"ring":
			B(n, "oxblood", Vector3(.2, .09, .2), Vector3(0, .045, 0))
			B(n, "oxblood", Vector3(.2, .05, .2), Vector3(0, .16, -.12), Vector3(-1.1, 0, 0))
			B(n, "scarfred", Vector3(.17, .02, .17), Vector3(0, .092, 0))
			R(n, "gilt", .045, .008, Vector3(0, .125, 0))
			S(n, "l_cyan", [[0, -.018], [.016, .004], [.009, .014], [-.009, .014], [-.016, .004]], .02, Vector3(0, .182, 0), Vector3(), .004)
		"hand":
			W(n, "belly", .035, [Vector3(0, .05, -.22), Vector3(0, .055, -.1), Vector3(0, .05, 0)])
			O(n, "belly", .055, Vector3(0, .05, .04), Vector3(.95, .5, 1.2))
			O(n, "ivred", .036, Vector3(0, .05, -.22), Vector3(1, 1, .4))
			C(n, "tooth", .012, .03, Vector3(0, .05, -.21), Vector3(-PI / 2, 0, 0))
			for i in 4:
				W(n, "belly", .013, [Vector3(-.038 + i * .025, .06, .09), Vector3(-.045 + i * .03, .095, .14), Vector3(-.045 + i * .03, .05, .19)])
			W(n, "belly", .015, [Vector3(.045, .055, .02), Vector3(.085, .07, .06), Vector3(.09, .05, .1)])
			R(n, "gilt", .015, .004, Vector3(-.02, .08, .11))
			paint(n, 22, Vector2(0.42, 0.33), Color.WHITE, Vector3(0, .005, -.2) + Vector3(0, 0.016, 0))
		"diary":
			B(n, "oxblood", Vector3(.26, .05, .36), Vector3(0, .035, 0), Vector3(0, .3, 0))
			B(n, "tooth", Vector3(.24, .04, .34), Vector3(.012, .035, .004), Vector3(0, .3, 0))
			B(n, "oxblood", Vector3(.26, .008, .36), Vector3(0, .064, 0), Vector3(0, .3, 0))
			B(n, "cord", Vector3(.27, .055, .025), Vector3(0, .038, 0), Vector3(0, .3, 0))
			B(n, "brassy", Vector3(.035, .03, .04), Vector3(.13, .045, -.04), Vector3(0, .3, 0))
			T(n, "MINE", .06, "gilt", Vector3(0, .07, -.05), Vector3(-PI / 2, 0, .3))
		"radiokey":
			B(n, "ink", Vector3(.14, .05, .26), Vector3(0, .04, .05))
			C(n, "l_red", .03, .02, Vector3(0, .06, .08))
			L(n, "satin", .01, Vector3(0, .04, -.08), Vector3(0, .04, -.25))
			for i in 3:
				B(n, "satin", Vector3(.035, .01, .015), Vector3(.02, .04, -.14 - i * .035))
			R(n, "satin", .06, .006, Vector3(0, .025, .24), Vector3(PI / 2, 0, 0))
			T(n, "9", .06, "stencil", Vector3(0, .067, .14), Vector3(-PI / 2, 0, 0))
