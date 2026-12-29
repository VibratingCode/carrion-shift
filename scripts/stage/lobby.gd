extends Kit
## Where the public comes in: reception, waiting, and what is supposed to keep them calm.
static func seat(n: Node3D, x: float, f: Variant, torn := false) -> void:
	S(n, f, [[-.24, 0], [.23, .02], [.24, .06], [-.22, .05]], .5, Vector3(x, .42, 0), Vector3(), .02)
	S(n, f, [[-.03, 0], [.03, 0], [.02, .46], [-.03, .46]], .5, Vector3(x, .46, -.24), Vector3(-.2, 0, 0), .02)
	if torn:
		for i in 6:
			M(n, "hazard", .035, Vector3(x - .1 + (i % 3) * .06, .485, -.04 + (i / 3) * .06), Vector3(1.2, .5, 1), .8, i, 14)
static func build(n: Node3D, id: String) -> void:
	match id:
		"reception":
			B(n, Kit.wood(.2), Vector3(2.5, .98, .1), Vector3(0, .53, .36))
			for i in 25: # slats
				B(n, Kit.wood(.27 if i % 2 else .23), Vector3(.05, .86, .035), Vector3(-1.2 + i * .1, .54, .425))
			B(n, "ink", Vector3(2.46, .08, .5), Vector3(0, .04, .1))
			B(n, "marble", Vector3(2.62, .06, .42), Vector3(0, 1.06, .32))
			for x: int in [-1, 1]:
				B(n, "marble", Vector3(.08, 1.03, .92), Vector3(x * 1.27, .52, .02))
			B(n, Kit.wood(.27), Vector3(2.4, .04, .62), Vector3(0, .74, 0))
			B(n, "l_white", Vector3(2.4, .02, .03), Vector3(0, .105, .44))
			lamp(n, Color(1, .9, .75), .8, 3, Vector3(0, .2, .75))
			T(n, "RECEPTION", .13, "brassy", Vector3(0, .82, .447))
			for x: float in [-.7, .55]:
				var h := Node3D.new()
				h.position = Vector3(x, .76, .04)
				h.rotation.y = PI + .2 * signf(x)
				n.add_child(h)
				C(h, "ink", .1, .015, Vector3())
				post(h, "ink", Vector3(0, .01, .03), .2, .016)
				S(h, "ink", [[-.02, 0], [.015, 0], [.015, .32], [-.01, .32]], .5, Vector3(0, .15, 0), Vector3(-.1, 0, 0), .008)
				screen(h, 1 if x < 0 else 2, Vector2(.46, .27), Color(.6, .85, 1), Vector3(0, .312, .003), Vector3(-.1, 0, 0))
				B(n, "ink", Vector3(.38, .02, .13), Vector3(x, .772, -.18))
			for i in 7:
				B(n, "paper", Vector3(.21, .003, .29), Vector3(.02 + .03 * sin(i * 2.4), .762 + i * .0035, -.06), Vector3(0, .25 * sin(i * 1.7), 0))
			V(n, "brassy", [[0, .05], [.012, .05], [.035, .042], [.055, .015], [.065, .01], [.07, 0]], Vector3(.3, 1.09, .34))
			B(n, "ink", Vector3(.02, .16, .12), Vector3(-.55, 1.16, .34), Vector3(0, 0, .15))
			for i in 4:
				B(n, ["teal", "paper", "crimson", "paper"][i], Vector3(.004, .14, .09), Vector3(-.53 + i * .006, 1.165, .345), Vector3(0, 0, .15))
			for i in 3:
				B(n, Kit.wood(.23), Vector3(.42, .19, .02), Vector3(.9, .2 + i * .2, -.2))
				B(n, "satin", Vector3(.14, .014, .025), Vector3(.9, .23 + i * .2, -.215))
			B(n, Kit.wood(.2), Vector3(.44, .64, .5), Vector3(.9, .4, .05))
			paint(n, 22, Vector2(.5, .32), Color.WHITE, Vector3(-.15, 1.093, .3))
		"waitrow":
			for x: int in [-1, 1]:
				B(n, "satin", Vector3(.05, .04, .56), Vector3(x * .75, .02, 0))
				B(n, "satin", Vector3(.05, .36, .05), Vector3(x * .75, .2, -.02))
			B(n, "satin", Vector3(2.1, .05, .07), Vector3(0, .39, -.02))
			for i in 4:
				seat(n, -.81 + i * .54, "teal", i == 2)
			for i in 5:
				W(n, "satin", .012, [Vector3(-1.08 + i * .54, .42, -.18), Vector3(-1.08 + i * .54, .66, -.16), Vector3(-1.08 + i * .54, .68, .12), Vector3(-1.08 + i * .54, .44, .14)], 8, 20)
			S(n, "hide", [[-.09, 0], [.09, 0], [.07, .2], [-.07, .2]], .32, Vector3(.82, .47, .02), Vector3(0, .2, 0), .03) # somebody's handbag
			W(n, "hide", .009, [Vector3(.7, .66, .04), Vector3(.74, .82, .03), Vector3(.88, .82, .0), Vector3(.93, .66, -.01)], 8, 18)
			B(n, "paper", Vector3(.2, .006, .27), Vector3(-.82, .478, .02), Vector3(0, .5, 0))
			B(n, "crimson", Vector3(.16, .003, .08), Vector3(-.82, .483, -.04), Vector3(0, .5, 0))
		"couch":
			var f := K(Color(.12, .2, .23), .85)
			for i in 11: # a curved lounge seat, in one sweep
				var a := -.75 + i * .15
				var h := Node3D.new()
				h.position = Vector3(sin(a) * 1.5, 0, 1.3 - cos(a) * 1.5)
				h.rotation.y = -a
				n.add_child(h)
				S(h, f, [[-.3, 0], [.32, .0], [.32, .15], [-.3, .13]], .24, Vector3(0, .29, 0), Vector3(), .035)
				S(h, f, [[-.06, 0], [.06, 0], [.04, .42], [-.05, .42]], .24, Vector3(0, .4, -.27), Vector3(-.12, 0, 0), .04)
				if i % 2 == 0:
					L(h, "satin", .013, Vector3(0, 0, -.22), Vector3(0, .3, -.2))
					L(h, "satin", .013, Vector3(0, 0, .22), Vector3(0, .3, .2))
			M(n, "hazard", .19, Vector3(-.6, .6, .12), Vector3(1.1, .95, .4), .15, 5, 30)
			M(n, "crimson", .18, Vector3(.75, .59, .22), Vector3(1.1, .9, .42), .15, 7, 30)
			sheet_(n, "canvas", .5, .7, func(x: float, z: float) -> float: return .465 + .02 * sin(x * 15 + z * 4) * cos(z * 9) + .015 - maxf(0, z - .18) * 1.6, Vector3(.12, 0, .02), Vector3(0, .1, 0)) # slept on
		"magtable":
			C(n, "satin", .2, .02, Vector3(0, 0, 0))
			post(n, "satin", Vector3(0, .02, 0), .4, .025)
			V(n, glass(Color(.5, .8, .75), .4), [[0, 0], [0, .48], [.02, .48], [.02, 0]], Vector3(0, .42, 0), Vector3(), 48)
			for i in 9:
				var a := i * 2.4
				B(n, ["paper", "crimson", "teal", "hazard", "cylblue"][i % 5], Vector3(.19, .006, .25), Vector3(cos(a) * .17, .445 + i * .006, sin(a) * .15), Vector3(0, i * 1.1, 0))
				B(n, "ink", Vector3(.12, .001, .03), Vector3(cos(a) * .17, .449 + i * .006, sin(a) * .15), Vector3(0, i * 1.1, 0))
			V(n, "ceramic", [[0, .03], [.08, .04], [.082, .035], [.02, .02], [.02, 0]], Vector3(.3, .44, -.2))
			C(n, K(Color(.06, .03, .015), .2), .033, .002, Vector3(.3, .5, -.2))
		"planter":
			V(n, K(Color(.75, .74, .7), .5), [[0, .3], [.04, .34], [.5, .42], [.55, .44], [.56, .39], [.48, .37]], Vector3(), Vector3(), 40)
			C(n, K(Color(.05, .035, .025), 1), .38, .02, Vector3(0, .48, 0))
			for i in 9:
				M(n, K(Color(.3, .29, .27)), .035, Vector3(cos(i * 2.4) * .27, .51, sin(i * 2.4) * .27), Vector3(1.2, .7, 1), .4, i, 12)
			for i in 3:
				W(n, K(Color(.16, .11, .07)), func(t: float) -> float: return .035 - .02 * t, [Vector3(cos(i * 2.1) * .07, .48, sin(i * 2.1) * .07), Vector3(cos(i * 2.1 + 1) * .1, .95, sin(i * 2.1 + 1) * .1), Vector3(cos(i * 2.1 + 1.6) * .08, 1.45, sin(i * 2.1 + 1.6) * .08), Vector3(cos(i * 2.1) * .28, 1.85, sin(i * 2.1) * .28)], 9, 24)
			leafy(n, 520, .12, 21, Wilds.round_(Vector3(0, 1.95, 0), Vector3(.62, .5, .62)), Color(.02, .07, .02), Color(.07, .15, .035), .3)
			leafy(n, 26, .1, 22, func(r: RandomNumberGenerator, _k: float) -> Array: var a := r.randf() * TAU; return [Vector3(cos(a) * r.randf_range(.45, .9), .03, sin(a) * r.randf_range(.45, .9)), Vector3(cos(a), .05, sin(a)), .8], Color(.12, .08, .02), Color(.16, .12, .03), 0.0)
		"queue":
			C(n, "ink", .22, .03, Vector3())
			B(n, "ceramic", Vector3(.1, 1.1, .08), Vector3(0, .56, 0))
			S(n, "ceramic", [[-.12, 0], [.13, 0], [.06, .26], [-.12, .26]], .36, Vector3(0, 1.05, 0), Vector3(), .025)
			screen(n, 1, Vector2(.24, .12), Color(.4, 1, .7), Vector3(0, 1.21, .102), Vector3(-.26, 0, 0))
			B(n, "ink", Vector3(.12, .012, .03), Vector3(0, 1.09, .128))
			S(n, "paper", [[0, 0], [.09, -.03], [.1, -.028], [0, .002]], .08, Vector3(0, 1.09, .135), Vector3(), .0005)
			T(n, "TAKE A NUMBER", .024, "medred", Vector3(0, 1.3, .066), Vector3(-.26, 0, 0))
			for i in 7:
				B(n, "paper", Vector3(.08, .002, .1), Vector3(.35 * cos(i * 2.3) * .8, .006 + i * .001, .3 + .2 * sin(i * 2.3)), Vector3(0, i, 0))
			rear(n, -.115, 1.18, .32, .22, "ceramic", 3)
		"nowserv":
			for x: int in [-1, 1]:
				L(n, "satin", .012, Vector3(x * .5, 2.3, .15), Vector3(x * .5, 2.62, .15))
			B(n, "ink", Vector3(1.3, .52, .14), Vector3(0, 2.06, .1))
			B(n, "satin", Vector3(1.34, .03, .17), Vector3(0, 2.33, .1))
			B(n, "satin", Vector3(1.34, .03, .17), Vector3(0, 1.79, .1))
			T(n, "NOW SERVING", .07, "paper", Vector3(-.28, 2.2, .175))
			var a := hub(n, ["blink", .5, .0], Vector3(0, 0, 0))
			T(a, "0", .3, "l_red", Vector3(.42, 1.93, .176))
			T(n, "ROOM", .07, "paper", Vector3(-.42, 1.95, .175))
			T(n, "13", .2, "l_red", Vector3(-.12, 1.95, .176))
			lamp(n, Color(1, .12, .06), 1.0, 4, Vector3(0, 1.95, .5))
		"directory":
			B(n, STEEL, Vector3(1.3, 1.7, .05), Vector3(0, 1.35, .025))
			B(n, K(Color(.03, .09, .1), .3), Vector3(1.22, 1.62, .012), Vector3(0, 1.35, .053))
			T(n, "DIRECTORY", .11, "paper", Vector3(0, 2.0, .062))
			for i in 7:
				B(n, ["medred", "cylblue", "teal", "hazard", "violet", "cylgreen", "ink"][i], Vector3(.13, .13, .008), Vector3(-.5, 1.81 - i * .18, .064))
				T(n, ["4", "3", "2", "1", "G", "-1", "-2"][i], .08, "paper", Vector3(-.5, 1.782 - i * .18, .07))
				T(n, ["Maternity", "Surgery", "Wards 5 to 9", "X-ray", "You are here", "Mortuary", ""][i], .068, "paper" if i != 4 else "l_amber", Vector3(-.02, 1.785 - i * .18, .064))
			for i in 9: # the last line has been scratched out, hard
				L(n, "chrome", .004, Vector3(-.36 + .02 * sin(i * 3.0), .68 + i * .014, .064), Vector3(.42 + .03 * sin(i * 2.0), .7 + i * .01 + .02 * sin(i * 5.0), .064))
		"logo":
			for r: Array in [[.62, "satin", .035], [.5, "ceramic", .02]]:
				C(n, r[1], r[0], r[2], Vector3(0, 1.62, 0), Vector3(PI / 2, 0, 0), 60)
			R(n, "l_cyan", .56, .016, Vector3(0, 1.62, .035), Vector3(), 60)
			for a in 2:
				B(n, "teal", Vector3(.16 if a else .56, .56 if a else .16, .05), Vector3(0, 1.62, .045))
			W(n, "brassy", .014, [Vector3(0, 1.26, .1), Vector3(.1, 1.38, .1), Vector3(-.09, 1.52, .1), Vector3(.08, 1.66, .1), Vector3(-.06, 1.78, .1), Vector3(.03, 1.88, .1), Vector3(.08, 1.94, .11)], 9, 60)
			L(n, "brassy", .012, Vector3(0, 1.24, .09), Vector3(0, 1.98, .09))
			O(n, "brassy", .03, Vector3(0, 1.99, .09))
			T(n, "SAINT ORLA", .16, "l_cyan", Vector3(0, .72, .03))
			T(n, "GENERAL HOSPITAL", .075, "ceramic", Vector3(0, .58, .03))
			lamp(n, Color(.4, .9, 1), 1.2, 4, Vector3(0, 1.62, .5))
		"handgel":
			V(n, "scrub", [[0, .19], [.02, .2], [.04, .05], [.95, .03], [1.0, .03]])
			S(n, "ceramic", [[-.07, 0], [.05, 0], [.08, .06], [.07, .3], [-.07, .3]], .15, Vector3(0, .98, 0), Vector3(), .02)
			B(n, "teal", Vector3(.1, .13, .006), Vector3(0, 1.18, .08))
			S(n, "ink", [[0, 0], [.07, -.01], [.07, .01], [0, .025]], .1, Vector3(0, .99, .05), Vector3(), .005)
			B(n, "satin", Vector3(.13, .01, .13), Vector3(0, .8, .08))
			C(n, "ivclear", .03, .004, Vector3(0, .806, .09))
			B(n, "ceramic", Vector3(.24, .32, .012), Vector3(0, 1.48, -.02))
			B(n, "teal", Vector3(.22, .07, .004), Vector3(0, 1.59, -.012))
			T(n, "WASH", .05, "paper", Vector3(0, 1.575, -.008))
			paint(n, 8, Vector2(.18, .18), Color.WHITE, Vector3(0, 1.45, -.011), true)
			post(n, "scrub", Vector3(0, 1.26, -.04), .3, .012)
		"turnstile":
			for x: int in [-1, 1]:
				B(n, STEEL, Vector3(.22, .92, .9), Vector3(x * .62, .47, 0))
				B(n, "ink", Vector3(.24, .04, .94), Vector3(x * .62, .95, 0))
				B(n, "ink", Vector3(.2, .05, .86), Vector3(x * .62, .025, 0))
				screen(n, 1, Vector2(.1, .06), Color(.4, 1, .5) if x > 0 else Color(1, .2, .1), Vector3(x * .62, .982, .3), Vector3(-PI / 2, 0, 0))
				B(n, "l_red" if x < 0 else "l_green", Vector3(.12, .02, .01), Vector3(x * .62, .85, .452))
			for x: int in [-1, 1]:
				var h := hub(n, ["rock", .7, .1] if x < 0 else ["spinx", .0], Vector3(x * .49, .82, 0), Vector3(0, 0, -x * .5))
				C(h, "satin", .07, .06, Vector3(0, 0, 0), Vector3(0, 0, x * PI / 2))
				for i in 3:
					var a := i * TAU / 3 + PI
					L(h, "satin", .018, Vector3(-x * .04, 0, 0), Vector3(-x * .22, cos(a) * .4, sin(a) * .4))
					O(h, "ink", .022, Vector3(-x * .22, cos(a) * .4, sin(a) * .4), Vector3.ONE, 12)
		"revolve":
			C(n, "satin", 1.32, .015, Vector3(), Vector3(), 64)
			C(n, STEEL, 1.34, .2, Vector3(0, 2.3, 0), Vector3(), 64)
			C(n, "ink", 1.3, .01, Vector3(0, 2.29, 0), Vector3(), 64)
			for s: int in [-1, 1]:
				for i in 9:
					var a := s * PI / 2 - .7 + i * .175
					var p := Vector3(sin(a) * 1.28, 1.15, cos(a) * 1.28)
					if i < 8:
						var b := a + .0875
						pane(n, Color(.55, .8, .85), .2, Vector3(.225, 2.25, .012), Vector3(sin(b) * 1.275, 1.15, cos(b) * 1.275), Vector3(0, b, 0))
					if i % 4 == 0:
						B(n, "satin", Vector3(.05, 2.3, .06), p, Vector3(0, a, 0))
			var h := hub(n, ["spin", .22])
			C(h, "satin", .05, 2.28, Vector3(0, .01, 0))
			for i in 4:
				var q := Node3D.new()
				q.rotation.y = i * PI / 2
				h.add_child(q)
				pane(q, Color(.55, .8, .85), .24, Vector3(1.12, 2.1, .012), Vector3(.62, 1.15, 0))
				for y: float in [.07, 2.22]:
					B(q, "satin", Vector3(1.2, .07, .04), Vector3(.62, y, 0))
				B(q, "satin", Vector3(.04, 2.2, .04), Vector3(1.21, 1.14, 0))
				B(q, "ink", Vector3(.02, 2.1, .02), Vector3(1.235, 1.14, 0))
				for z: int in [-1, 1]:
					W(q, "brassy", .014, [Vector3(.3, 1.05, z * .01), Vector3(.32, 1.05, z * .07), Vector3(.95, 1.05, z * .07), Vector3(.97, 1.05, z * .01)], 8, 24)
				if i == 1:
					paint(q, 20, Vector2(.9, .9), Color.WHITE, Vector3(.62, 1.15, .012), true)
		"cashm":
			S(n, "cylblue", [[-.3, 0], [.28, 0], [.28, .75], [.16, .98], [.2, 1.65], [-.3, 1.65]], .66, Vector3(), Vector3(), .02)
			B(n, "ink", Vector3(.6, .06, .5), Vector3(0, .03, 0))
			screen(n, 1, Vector2(.38, .28), Color(.5, .9, 1), Vector3(-.06, 1.3, .187), Vector3(.06, 0, 0))
			B(n, "ink", Vector3(.46, .34, .02), Vector3(-.06, 1.3, .17), Vector3(.06, 0, 0))
			for i in 12:
				B(n, "satin", Vector3(.045, .02, .036), Vector3(-.12 + (i % 3) * .055, .955 - (i / 3) * .035, .19 + (i / 3) * .02), Vector3(1.09, 0, 0))
			B(n, "ink", Vector3(.12, .014, .02), Vector3(.22, 1.3, .18))
			B(n, "l_green", Vector3(.14, .008, .01), Vector3(.22, 1.33, .185))
			B(n, "ink", Vector3(.36, .06, .02), Vector3(-.03, .66, .282))
			for i in 6: # it is still paying out
				B(n, K(Color(.23, .34, .2)), Vector3(.15, .002, .07), Vector3(-.05 + .03 * i, .66 - i * .004, .3 + i * .008), Vector3(.2 + i * .15, .3 * sin(i * 2.0), 0))
			for i in 13:
				B(n, K(Color(.23, .34, .2)), Vector3(.15, .002, .07), Vector3(.4 * sin(i * 2.4), .006 + i * .001, .5 + .22 * cos(i * 2.4)), Vector3(0, i * 1.3, 0))
			B(n, "l_white", Vector3(.6, .16, .04), Vector3(0, 1.55, .19))
			T(n, "CASH", .1, "cylblue", Vector3(0, 1.515, .213))
			rear(n, -.3, .85, .6, 1.4, "cylblue", 8)
		"giftst":
			for y: int in 3:
				B(n, Kit.wood(.3), Vector3(1.2, .03, .36 + .12 * (2 - y)), Vector3(0, .3 + y * .36, -.12 + .06 * (2 - y)))
			for x: int in [-1, 1]:
				B(n, Kit.wood(.22), Vector3(.04, 1.4, .3), Vector3(x * .6, .7, -.16))
			B(n, Kit.wood(.2), Vector3(1.2, 1.35, .025), Vector3(0, .72, -.3))
			B(n, "crimson", Vector3(1.28, .22, .05), Vector3(0, 1.5, -.1))
			T(n, "GET WELL SOON", .1, "paper", Vector3(0, 1.465, -.07))
			T(n, "GET WELL SOON", .1, "paper", Vector3(0, 1.465, -.13), Vector3(0, PI, 0))
			for i in 6: # buckets of flowers
				var x := -.48 + (i % 3) * .48
				var p := Vector3(x, .315 + (i / 3) * .36, .06 - .06 * (i / 3))
				V(n, "satin", [[0, .07], [.16, .09], [.165, .08], [.02, .06]], p)
				for j in 7:
					var a := j * 2.4 + i
					var e := p + Vector3(cos(a) * .09, .27 + .03 * (j % 3), sin(a) * .08)
					L(n, "olive", .004, p + Vector3(0, .05, 0), e)
					for k in 5:
						O(n, K([Color(.6, .04, .05), Color(.75, .5, .05), Color(.6, .55, .5), Color(.35, .05, .3), Color(.7, .25, .3), Color(.2, .1, .05)][i], .7), .02, e + Vector3(cos(k * TAU / 5) * .02, .005, sin(k * TAU / 5) * .02), Vector3(1, .5, 1), 8)
					O(n, "hazard", .01, e + Vector3(0, .012, 0), Vector3.ONE, 8)
			for i in 4: # balloons that have come down, all but one
				var up := i == 1
				var q := Vector3(.35 - i * .22, 2.25 if up else 1.12 + .02 * i, -.1)
				var h := hub(n, ["swing", .8 + i * .13, .06], Vector3(q.x, 1.1, -.12))
				M(h, ["medred", "cylblue", "hazard", "violet"][i], .13 if up else .09, Vector3(0, q.y - 1.1, 0), Vector3(1, 1.2 if up else .7, 1), .02 if up else .5, i, 30)
				if up:
					W(h, "paper", .002, [Vector3(), Vector3(.02, .4, 0), Vector3(-.01, .8, 0), Vector3(0, 1.0, 0)], 5, 14)
		"leaflets":
			var h := hub(n, ["spin", .12])
			C(n, "ink", .24, .03, Vector3())
			post(h, "satin", Vector3(0, .03, 0), 1.62, .02)
			for a in 4:
				var q := Node3D.new()
				q.rotation.y = a * PI / 2
				h.add_child(q)
				for j in 4:
					L(q, "satin", .005, Vector3(-.15, .5 + j * .3, .22), Vector3(.15, .5 + j * .3, .22))
					L(q, "satin", .005, Vector3(-.15, .42 + j * .3, .17), Vector3(.15, .42 + j * .3, .17))
					for x: int in [-1, 1]:
						L(q, "satin", .005, Vector3(x * .15, .42 + j * .3, .02), Vector3(x * .15, .5 + j * .3, .22))
						if (a * 3 + j * 5 + x) % 7 != 0:
							for k in 3:
								B(q, ["teal", "crimson", "hazard", "cylblue", "violet"][(a + j * 2 + x + 5) % 5], Vector3(.12, .22, .003), Vector3(x * .072, .56 + j * .3, .175 + k * .006), Vector3(-.22, 0, 0))
							B(q, "paper", Vector3(.09, .05, .002), Vector3(x * .072, .6 + j * .3, .187), Vector3(-.22, 0, 0))
			O(h, "satin", .035, Vector3(0, 1.68, 0))
		"ropes":
			for x: int in [-1, 1]:
				V(n, "brassy", [[0, .16], [.02, .17], [.05, .1], [.07, .03], [.9, .025], [.93, .05], [.97, .045], [1.02, .05], [1.06, .03], [1.08, 0]], Vector3(x * .85, 0, 0))
				R(n, "brassy", .03, .007, Vector3(x * .8, .92, 0), Vector3())
			W(n, "crimson", .028, [Vector3(-.78, .9, 0), Vector3(-.5, .72, 0), Vector3(0, .62, 0), Vector3(.5, .72, 0), Vector3(.78, .9, 0)], 14, 44)
			for x: int in [-1, 1]:
				C(n, "brassy", .034, .05, Vector3(x * .77, .87, 0), Vector3(0, 0, -x * 1.0))
		"wetsign":
			for s: int in [-1, 1]:
				var h := Node3D.new()
				h.position = Vector3(0, .66, 0)
				h.rotation = Vector3(-.28, 0 if s > 0 else PI, 0)
				n.add_child(h)
				S(h, K(Color(.85, .6, .02), .4), [[-.012, -.66], [.012, -.66], [.012, 0], [-.012, 0]], .3, Vector3(), Vector3(), .008)
				S(h, "ink", [[0, 0], [.004, 0], [.004, .004], [0, .004]], .2, Vector3(0, -.2, .013))
				O(h, "ink", .024, Vector3(.0, -.16, .012), Vector3(1, 1, .3), 14) # the man who slips
				W(h, "ink", .013, [Vector3(.0, -.19, .013), Vector3(-.03, -.27, .013), Vector3(-.01, -.33, .013)], 8, 12)
				W(h, "ink", .01, [Vector3(-.01, -.33, .013), Vector3(.06, -.3, .013), Vector3(.1, -.36, .013)], 8, 12)
				W(h, "ink", .01, [Vector3(-.01, -.33, .013), Vector3(.04, -.38, .013), Vector3(.09, -.42, .013)], 8, 12)
				W(h, "ink", .009, [Vector3(-.01, -.22, .013), Vector3(-.08, -.2, .013), Vector3(-.1, -.14, .013)], 8, 12)
				T(h, "WET FLOOR", .038, "ink", Vector3(0, -.09, .014))
				T(h, "It is not water", .022, "medred", Vector3(0, -.5, .014))
			B(n, "ink", Vector3(.12, .03, .05), Vector3(0, .67, 0))
			paint(n, 22, Vector2(1.3, 1.1), Color.WHITE, Vector3(.1, .033, .2))
		"litterb":
			V(n, "satin", [[0, .2], [.02, .21], [.62, .21], [.64, .2]], Vector3(), Vector3(), 40)
			V(n, "ink", [[.62, .22], [.65, .22], [.72, .16], [.74, .1], [.7, .09]], Vector3(), Vector3(), 40)
			C(n, "ink", .1, .01, Vector3(0, .69, 0))
			for i in 5:
				B(n, "ink", Vector3(.006, .5, .01), Vector3(cos(i * TAU / 5) * .21, .33, sin(i * TAU / 5) * .21), Vector3(0, -i * TAU / 5, 0))
			for i in 4:
				V(n, "paper", [[0, .03], [.1, .042], [.102, .038], [.01, .028]], Vector3(cos(i * 1.9) * .05, .7 + .03 * i, sin(i * 1.9) * .05), Vector3(.8 * sin(i * 2.0), 0, .9 * cos(i * 2.0)))
			M(n, "paper", .05, Vector3(.3, .045, .1), Vector3(1, .9, 1), .9, 3, 16)
			V(n, "paper", [[0, .03], [.1, .042], [.102, .038], [.01, .028]], Vector3(.2, .04, .28), Vector3(PI / 2, .6, 0))
		"aquarium":
			B(n, Kit.wood(.14), Vector3(1.3, .72, .5), Vector3(0, .36, 0))
			for x: int in [-1, 0, 1]:
				B(n, Kit.wood(.18), Vector3(.4, .6, .02), Vector3(x * .42, .37, .255))
				O(n, "brassy", .014, Vector3(x * .42 + .15, .4, .272))
			B(n, "ink", Vector3(1.34, .04, .54), Vector3(0, .74, 0))
			B(n, "ink", Vector3(1.34, .08, .54), Vector3(0, 1.5, 0))
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					B(n, "ink", Vector3(.025, .74, .025), Vector3(x * .65, 1.12, z * .25))
			B(n, "l_cyan", Vector3(1.2, .01, .1), Vector3(0, 1.458, 0))
			lamp(n, Color(.25, .8, .9), 1.5, 4, Vector3(0, 1.2, .5))
			pane(n, Color(.05, .4, .42), .3, Vector3(1.28, .66, .48), Vector3(0, 1.09, 0))
			for i in 40:
				O(n, K(Color(.4, .36, .28).lerp(Color(.2, .3, .3), .5 + .5 * sin(i * 3.0))), .03, Vector3(-.6 + fmod(i * .247, 1.2), .775 + .01 * sin(i * 5.0), -.2 + fmod(i * .113, .4)), Vector3(1.3, .7, 1), 8)
			for i in 8:
				W(n, "olive", func(t: float) -> float: return .012 * (1 - t) + .002, [Vector3(-.5 + i * .13, .78, -.1 + .1 * sin(i * 2.0)), Vector3(-.47 + i * .13, .95, -.1 + .1 * sin(i * 2.0)), Vector3(-.52 + i * .13, 1.15 + .06 * sin(i * 4.0), -.08 + .1 * sin(i * 2.0))], 6, 14)
			skull(n, Vector3(.38, .84, .05), -.5, .1, .8) # it came as an ornament. Perhaps
			for i in 5: # they all float on their backs, but for one that goes round and round
				var h: Node3D = hub(n, ["spin", 1.1], Vector3(-.1, 1.12, 0)) if i == 0 else hub(n, ["slide", .7 + i * .1, .012], Vector3(-.45 + i * .2, 1.4, .1 * sin(i * 3.0)), Vector3(PI, i, 0))
				var c := ["alert", "cylblue", "hazard", "paper", "crimson"][i] as String
				var o := Vector3(.3, 0, .1) if i == 0 else Vector3()
				M(h, c, .045, o, Vector3(.45, .8, 1.5), .05, i, 18)
				S(h, c, [[-.06, 0], [-.115, .04], [-.1, 0], [-.115, -.04]], .006, o, Vector3(), .001)
				S(h, c, [[.02, .03], [-.03, .065], [-.04, .025]], .005, o, Vector3(), .001)
			rear(n, -.25, .37, 1.2, .6, Kit.wood(.12), 5)
		"healer":
			B(n, "blackmarble", Vector3(.9, .5, .9), Vector3(0, .25, 0))
			B(n, "marble", Vector3(.98, .06, .98), Vector3(0, .03, 0))
			B(n, "marble", Vector3(.96, .05, .96), Vector3(0, .52, 0))
			# a robed figure with a staff. The face has been taken off
			var robe := [[0, .33], [.04, .34], [.3, .27], [.7, .2], [.95, .185], [1.12, .22], [1.24, .2], [1.31, .1], [1.38, .07], [1.42, .07]]
			Smith.on(n, Forge.grid(60, 90, func(u: float, v: float) -> Vector3:
				var t := (1 - u) * (robe.size() - 1.001)
				var i := int(t)
				var r := lerpf(robe[i][1], robe[i + 1][1], t - i)
				var h := lerpf(robe[i][0], robe[i + 1][0], t - i)
				var a := v * TAU
				var fold := .035 * sin(a * 9 + h * 1.5) * clampf(1.1 - h, 0, 1) + .012 * sin(a * 17 - h * 5) * clampf(1.2 - h, 0, 1)
				return Vector3(cos(a) * (r + fold), .545 + h, -sin(a) * (r + fold) * .78)), "marble")
			M(n, "marble", .115, Vector3(0, 2.05, .01), Vector3(.85, 1.15, .98), .04, 5, 36)
			M(n, "marble", .135, Vector3(0, 2.08, -.035), Vector3(1.0, 1.2, .95), .1, 8, 40) # the hood
			M(n, K(Color(.42, .4, .37), 1), .075, Vector3(0, 2.03, .09), Vector3(.9, 1.25, .35), .9, 6, 30)
			for x: int in [-1, 1]:
				W(n, "marble", func(t: float) -> float: return .085 - .03 * t + .03 * exp(-pow((t - .75) / .15, 2)), [Vector3(x * .17, 1.78, 0), Vector3(x * .29, 1.55, .05), Vector3(x * .27 if x > 0 else -.16, 1.42 if x > 0 else 1.5, .24)], 16, 34)
				for i in 4:
					L(n, "marble", .013, Vector3(x * .27 if x > 0 else -.16, (1.43 if x > 0 else 1.51) + i * .02, .25), Vector3((.33 if x > 0 else -.1), (1.45 if x > 0 else 1.55) + i * .02, .3))
			L(n, "brassy", .017, Vector3(.33, .54, .3), Vector3(.33, 2.1, .3))
			W(n, "brassy", .02, [Vector3(.33, .9, .33), Vector3(.39, 1.05, .3), Vector3(.33, 1.2, .26), Vector3(.27, 1.35, .3), Vector3(.33, 1.5, .34), Vector3(.39, 1.65, .3), Vector3(.33, 1.8, .26), Vector3(.28, 1.92, .3), Vector3(.33, 2.0, .38)], 10, 70)
			O(n, "brassy", .045, Vector3(.33, 2.13, .3))
			T(n, "WE NEVER CLOSE", .07, "brassy", Vector3(0, .24, .455))
			for i in 7:
				M(n, "marble", .045, Vector3(-.2 + i * .07, .57, .4 + .03 * sin(i * 2.0)), Vector3(1.2, .6, 1), .8, i, 14)
		"coffee":
			B(n, "ink", Vector3(.6, .85, .5), Vector3(0, .43, 0))
			for x: int in [-1, 1]:
				B(n, "graphite", Vector3(.27, .7, .02), Vector3(x * .145, .43, .256))
			B(n, "satin", Vector3(.66, .03, .56), Vector3(0, .87, 0))
			S(n, "medred", [[-.22, 0], [.02, 0], [.02, .3], [.2, .34], [.2, .62], [-.22, .62]], .48, Vector3(0, .89, 0), Vector3(), .02)
			B(n, "satin", Vector3(.4, .02, .2), Vector3(0, .9, .12))
			for x: int in [-1, 1]:
				C(n, "satin", .02, .06, Vector3(x * .09, 1.17, .12))
			screen(n, 1, Vector2(.18, .1), Color(1, .7, .3), Vector3(-.09, 1.4, .203))
			for i in 4:
				C(n, "satin" if i else "l_green", .016, .012, Vector3(.08 + (i % 2) * .06, 1.43 - (i / 2) * .06, .2), Vector3(PI / 2, 0, 0))
			V(n, glass(Color(.3, .15, .05), .5), [[0, .1], [.2, .13], [.21, 0]], Vector3(.08, 1.51, -.05))
			V(n, "paper", [[0, .03], [.1, .042], [.102, .038], [.01, .028]], Vector3(-.09, .912, .12))
			C(n, K(Color(.08, .035, .015), .2), .038, .003, Vector3(-.09, 1.0, .12))
			W(n, K(Color(.08, .035, .015), .2), .004, [Vector3(-.09, 1.17, .12), Vector3(-.09, 1.0, .12)], 6, 6)
			for i in 3:
				for k in 7:
					V(n, "paper", [[0, .03], [.1, .042], [.102, .038]], Vector3(.29, .885 + k * .013, -.17 + i * .1), Vector3(), 18)
			C(n, K(Color(.08, .035, .015), .2), .3, .004, Vector3(.05, .002, .45))
			rear(n, -.25, .45, .56, .75, "ink", 6)
		"liftdoor":
			B(n, STEEL, Vector3(1.9, 2.5, .05), Vector3(0, 1.25, .025))
			B(n, "ink", Vector3(1.32, 2.12, .02), Vector3(0, 1.08, .045))
			for x: int in [-1, 1]:
				B(n, STEEL, Vector3(.6 if x < 0 else .63, 2.1, .03), Vector3(x * .33 - (.04 if x < 0 else 0.0), 1.07, .065))
				for i in 3:
					B(n, "ink", Vector3(.004, 2.0, .004), Vector3(x * (.18 + i * .16) - .02, 1.07, .081))
				B(n, "satin", Vector3(.1, 2.2, .07), Vector3(x * .72, 1.12, .06))
			B(n, "satin", Vector3(1.54, .1, .07), Vector3(0, 2.2, .06))
			for i in 4: # something held it open from inside
				W(n, "belly", .013 - .001 * i, [Vector3(-.03, 1.1 + i * .035, .055), Vector3(-.05, 1.105 + i * .035, .095), Vector3(-.09, 1.095 + i * .035, .088)], 8, 14)
			paint(n, 10, Vector2(.5, .9), Color.WHITE, Vector3(-.3, .9, .083), true)
			B(n, "ink", Vector3(.42, .13, .03), Vector3(0, 2.36, .055))
			var h := hub(n, ["blink", .6, .1])
			T(h, "-2", .085, "l_red", Vector3(.05, 2.325, .073))
			S(h, "l_red", [[-.03, .03], [.03, .03], [0, -.025]], .006, Vector3(-.11, 2.36, .073), Vector3(0, PI / 2, 0), .001)
			B(n, "satin", Vector3(.12, .28, .02), Vector3(.85, 1.15, .06))
			for y: float in [1.21, 1.1]:
				C(n, "l_amber" if y < 1.15 else "ceramic", .026, .014, Vector3(.85, y, .068), Vector3(PI / 2, 0, 0))
		"donate":
			B(n, Kit.wood(.17), Vector3(.4, .9, .4), Vector3(0, .45, 0))
			B(n, "brassy", Vector3(.44, .03, .44), Vector3(0, .91, 0))
			for z: int in [-1, 1]:
				pane(n, Color(.7, .85, .9), .2, Vector3(.36, .4, .01), Vector3(0, 1.12, z * .18))
				pane(n, Color(.7, .85, .9), .2, Vector3(.01, .4, .36), Vector3(z * .18, 1.12, 0))
			B(n, "brassy", Vector3(.4, .03, .4), Vector3(0, 1.33, 0))
			B(n, "ink", Vector3(.12, .004, .015), Vector3(0, 1.347, 0))
			for i in 20:
				C(n, "brassy" if i % 3 else "satin", .017, .004, Vector3(.13 * sin(i * 2.4), .93 + .006 * (i % 5), .13 * cos(i * 1.7)), Vector3(.2 * sin(i * 3.0), 0, .2 * cos(i * 5.0)), 12)
			for i in 7:
				B(n, "tooth", Vector3(.014, .02, .012), Vector3(.1 * cos(i * 2.2), .965, .1 * sin(i * 2.2)), Vector3(i, i * 2.0, i * .6))
			R(n, "gilt", .02, .004, Vector3(.05, .97, .08), Vector3(1.2, 0, 0), 18)
			T(n, "GIVE WHAT YOU CAN", .032, "brassy", Vector3(0, .72, .205))
			M(n, "medred", .07, Vector3(-.036, .56, .2), Vector3(1, 1, .3), .02, 3, 20)
			M(n, "medred", .07, Vector3(.036, .56, .2), Vector3(1, 1, .3), .02, 3, 20)
			S(n, "medred", [[-.1, .0], [.1, 0], [0, -.13]], .03, Vector3(0, .56, .205), Vector3(0, PI / 2, 0), .008)
			rear(n, -.2, .45, .36, .8, Kit.wood(.15), 0)
		"wallphones":
			for i in 3:
				var x := -.6 + i * .6
				B(n, STEEL, Vector3(.44, .72, .1), Vector3(x, 1.35, .05))
				for s: int in [-1, 1]:
					pane(n, Color(.3, .6, .7), .3, Vector3(.02, .85, .4), Vector3(x + s * .29, 1.38, .2))
				B(n, "satin", Vector3(.56, .03, .3), Vector3(x, .96, .15))
				for k in 12:
					B(n, "ceramic", Vector3(.035, .03, .012), Vector3(x + .02 + (k % 3) * .05, 1.42 - (k / 3) * .045, .103))
				B(n, "ink", Vector3(.1, .02, .01), Vector3(x + .07, 1.6, .102))
				var off := i == 1
				var h: Node3D = hub(n, ["swing", 1.3, .12], Vector3(x - .13, 1.2, .16)) if off else hub(n, ["swing", 0.0, 0.0], Vector3(x - .13, 1.42, .13))
				var y := -.55 if off else 0.0
				W(h, "ink", .018, [Vector3(0, y - .1, .03), Vector3(0, y - .07, 0), Vector3(0, y + .07, 0), Vector3(0, y + .1, .03)], 10, 24)
				for e: int in [-1, 1]:
					C(h, "ink", .03, .03, Vector3(0, y + e * .1, .015), Vector3(PI / 2, 0, 0))
				if off:
					W(h, "satin", .006, [Vector3(0, 0, -.04), Vector3(.01, -.2, 0), Vector3(0, -.44, 0)], 8, 24)
				else:
					W(n, "satin", .006, [Vector3(x - .13, 1.31, .15), Vector3(x - .15, 1.02, .2), Vector3(x + .02, 1.0, .18), Vector3(x, 1.1, .1)], 8, 24)
			T(n, "CALLS", .1, "ink", Vector3(0, 1.9, .02))
		"playcorner":
			for i in 9: # foam tiles
				B(n, [K(Color(.6, .1, .08)), K(Color(.75, .5, .05)), K(Color(.1, .3, .5)), K(Color(.15, .4, .15))][(i * 3) % 4], Vector3(.6, .02, .6), Vector3(-.61 + (i % 3) * .61, .012, -.61 + (i / 3) * .61))
			C(n, K(Color(.75, .5, .05)), .34, .03, Vector3(.25, .42, .2), Vector3(), 34)
			for i in 3:
				L(n, "ceramic", .02, Vector3(.25 + cos(i * 2.1) * .28, 0, .2 + sin(i * 2.1) * .28), Vector3(.25 + cos(i * 2.1) * .2, .42, .2 + sin(i * 2.1) * .2))
			for i in 2:
				var p := Vector3([.72, -.1][i], 0, [.1, .72][i])
				C(n, K(Color(.6, .1, .08)), .15, .03, p + Vector3(0, .25, 0))
				for j in 3:
					L(n, "ceramic", .014, p + Vector3(cos(j * 2.1) * .13, 0, sin(j * 2.1) * .13), p + Vector3(cos(j * 2.1) * .09, .25, sin(j * 2.1) * .09))
			B(n, "paper", Vector3(.26, .003, .2), Vector3(.22, .454, .22), Vector3(0, .3, 0))
			W(n, "ink", .003, [Vector3(.14, .458, .26), Vector3(.17, .458, .18), Vector3(.22, .458, .25), Vector3(.26, .458, .17), Vector3(.31, .458, .23)], 5, 40)
			for i in 6:
				C(n, ["medred", "cylblue", "hazard", "teal", "violet", "ink"][i], .006, .08, Vector3(.3 + .06 * sin(i * 3.0), .458, .3 - i * .03), Vector3(PI / 2, i, 0), 10)
			for i in 9: # blocks. Read them
				B(n, [K(Color(.6, .1, .08)), K(Color(.75, .5, .05)), K(Color(.1, .3, .5))][i % 3], Vector3(.1, .1, .1), Vector3(-.75 + (i % 4) * .125 if i < 8 else -.62, .075 + (i / 4) * .1, -.35 + .01 * sin(i * 3.0)), Vector3(0, .1 * sin(i * 2.0), 0))
				T(n, "HELPUSOUT"[i], .07, "paper", Vector3(-.75 + (i % 4) * .125 if i < 8 else -.62, .05 + (i / 4) * .1, -.297 + .01 * sin(i * 3.0)))
			var h := hub(n, ["rock", 1.2, .14], Vector3(-.1, .32, -.55), Vector3(0, .9, 0)) # a rocking horse, rocking
			for s: int in [-1, 1]:
				W(h, "medred", .018, [Vector3(s * .11, -.22, -.42), Vector3(s * .11, -.3, -.15), Vector3(s * .11, -.3, .15), Vector3(s * .11, -.2, .42)], 9, 24)
				for z: int in [-1, 1]:
					L(h, "ceramic", .024, Vector3(s * .11, -.28, z * .2), Vector3(s * .07, .06, z * .14))
			M(h, "ceramic", .14, Vector3(0, .1, 0), Vector3(.75, .8, 1.6), .03, 4, 34)
			W(h, "ceramic", func(t: float) -> float: return .075 - .025 * t, [Vector3(0, .14, .16), Vector3(0, .34, .28), Vector3(0, .42, .33)], 14, 18)
			M(h, "ceramic", .07, Vector3(0, .42, .39), Vector3(.75, .85, 1.6), .03, 5, 26)
			for i in 6:
				M(h, "ink", .035, Vector3(0, .2 + i * .05, .14 + i * .025), Vector3(.5, 1.1, 1), .5, i, 12)
			for s: int in [-1, 1]:
				O(h, "ink", .012, Vector3(s * .045, .45, .42), Vector3.ONE, 10)
			S(h, "crimson", [[-.11, 0], [.1, 0], [.12, .05], [-.12, .06]], .17, Vector3(0, .2, -.02), Vector3(), .02)
		"umbrella":
			V(n, "satin", [[0, .13], [.02, .14], [.5, .14], [.52, .15], [.53, .13], [.03, .12]])
			for i in 5:
				var a := i * TAU / 5
				var h := Node3D.new()
				h.position = Vector3(cos(a) * .06, .06, sin(a) * .06)
				h.rotation = Vector3(sin(a) * .16, i, -cos(a) * .16)
				n.add_child(h)
				V(h, ["ink", "crimson", "cylblue", "hazard", "ink"][i], [[0, .006], [.05, .02], [.4, .045], [.58, .03], [.6, .008]], Vector3(), Vector3(), 16)
				L(h, "satin", .006, Vector3(0, .58, 0), Vector3(0, .72, 0))
				W(h, "burl", .013, [Vector3(0, .7, 0), Vector3(0, .8, 0), Vector3(.03, .84, 0), Vector3(.07, .82, 0), Vector3(.075, .77, 0)], 9, 20)
			paint(n, 15, Vector2(.75, .75), Color.WHITE, Vector3(.05, .032, .05))
