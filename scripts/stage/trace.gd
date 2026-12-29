extends Kit
## Small things that tell what happened. Most lie on the floor and are walked over.
static func photo(n: Node3D, p: Vector3, r: Vector3, s := .1, c := Color(.12, .14, .2)) -> void:
	var h := Node3D.new()
	h.position = p
	h.rotation = r
	n.add_child(h)
	B(h, "paper", Vector3(s, s * 1.2, .003), Vector3())
	B(h, K(c), Vector3(s * .84, s * .84, .001), Vector3(0, s * .1, .002))
	O(h, K(Color(.32, .24, .2)), s * .17, Vector3(0, s * .18, .003), Vector3(1, 1.25, .1), 12)
	S(h, K(c.lightened(.25)), [[-s * .32, -s * .3], [s * .32, -s * .3], [s * .2, -s * .06], [-s * .2, -s * .06]], .002, Vector3(0, 0, .003), Vector3(0, PI / 2, 0), .0004)
static func build(n: Node3D, id: String) -> void:
	match id:
		"caseboard":
			B(n, Kit.wood(.2), Vector3(1.9, 1.2, .04), Vector3(0, 1.5, .02))
			B(n, K(Color(.36, .22, .11), 1), Vector3(1.8, 1.1, .01), Vector3(0, 1.5, .042))
			var pins := []
			for i in 11:
				var p := Vector3(-.75 + fmod(i * .59, 1.5), 1.1 + fmod(i * .37, .84), .052)
				pins.append(p)
				if i % 3 == 2:
					B(n, "paper", Vector3(.2, .15, .002), p, Vector3(0, 0, .1 * sin(i * 3.0)))
					for k in 5:
						B(n, "ink", Vector3(.15 - .02 * (k % 3), .006, .001), p + Vector3(0, .045 - k * .02, .002), Vector3(0, 0, .1 * sin(i * 3.0)))
				else:
					photo(n, p, Vector3(0, 0, .12 * sin(i * 2.0)), .15, [Color(.12, .14, .2), Color(.2, .1, .08), Color(.08, .16, .1)][i % 3])
				O(n, "medred", .012, p + Vector3(0, .07, .012), Vector3.ONE, 10)
			for i in 13:
				var a: Vector3 = pins[i % 11] + Vector3(0, .07, .014)
				var b: Vector3 = pins[(i * 4 + 5) % 11] + Vector3(0, .07, .014)
				if a.distance_to(b) > .05:
					L(n, "medred", .0025, a, b)
			R(n, "medred", .13, .006, pins[4] + Vector3(0, 0, .012), Vector3())
			T(n, "WHO LET IT IN", .07, "medred", Vector3(.1, 1.99, .05), Vector3(0, 0, .02))
		"missing":
			for i in 7: # layer on layer of them
				var h := Node3D.new()
				h.position = Vector3(-.6 + (i % 4) * .39 + .1 * (i / 4), 1.72 - (i / 4) * .47 + .04 * sin(i * 3.0), .012 + .004 * (i % 3))
				h.rotation.z = .1 * sin(i * 2.3)
				n.add_child(h)
				B(h, "paper", Vector3(.33, .43, .003), Vector3())
				T(h, "MISSING", .055, "medred", Vector3(0, .15, .003))
				B(h, K([Color(.18, .2, .24), Color(.22, .17, .14), Color(.14, .2, .18)][i % 3]), Vector3(.2, .18, .002), Vector3(0, .035, .002))
				if i != 5:
					M(h, K(Color(.36, .26, .21)), .044, Vector3(0, .055, .003), Vector3(.9, 1.2, .1), .05, i, 16)
					M(h, K([Color(.06, .04, .03), Color(.3, .2, .08), Color(.25, .25, .25)][i % 3]), .046, Vector3(0, .085, .003), Vector3(1.05, .75 + .3 * (i % 2), .12), .3, i, 16)
				for k in 4:
					B(h, "ink", Vector3(.24 - .04 * (k % 2), .008, .001), Vector3(0, -.085 - k * .025, .002))
				B(h, "strapping" if i % 2 else "canvas", Vector3(.07, .025, .002), Vector3(0, .21, .003), Vector3(0, 0, .3 * sin(i * 5.0)))
			T(n, "it is always the same face", .035, "ink", Vector3(.62, 1.14, .012), Vector3(0, 0, -.05))
		"childart":
			for i in 3:
				var h := Node3D.new()
				h.position = Vector3(-.36 + i * .36, 1.25 + .05 * sin(i * 3.0), .01)
				h.rotation.z = .08 * sin(i * 4.0)
				n.add_child(h)
				B(h, "paper", Vector3(.3, .23, .003), Vector3())
				B(h, "olive", Vector3(.28, .012, .001), Vector3(0, -.09, .002))
				var c := func(f: Variant, pts: Array) -> void: W(h, f, .0035, pts.map(func(q: Vector2) -> Vector3: return Vector3(q.x, q.y, .003)), 5, 36)
				for k in 2 + i % 2: # the family. Each time there is one more, and it is taller
					var x := -.1 + k * .06
					R(h, ["cylblue", "medred", "hazard"][k], .013, .003, Vector3(x, -.02, .003), Vector3(), 18)
					c.call(["cylblue", "medred", "hazard"][k], [Vector2(x, -.034), Vector2(x, -.065), Vector2(x - .012, -.086)])
					c.call(["cylblue", "medred", "hazard"][k], [Vector2(x - .02, -.045), Vector2(x, -.042), Vector2(x + .02, -.05)])
				if i:
					var t := .07 + .05 * i
					c.call("ink", [Vector2(.09, -.09), Vector2(.085, -.09 + t * .6), Vector2(.09, -.09 + t), Vector2(.1, -.09 + t * .6), Vector2(.1, -.09)])
					c.call("ink", [Vector2(.04, -.08 + t * .3), Vector2(.07, -.09 + t * .8), Vector2(.11, -.09 + t * .8), Vector2(.135, -.09 + t * .25)])
					for e: int in [-1, 1]:
						O(h, "medred", .005, Vector3(.091 + e * .009, -.085 + t, .005), Vector3(1, 1, .4), 8)
				for k in 7:
					L(h, "hazard", .003, Vector3(-.11, .08, .003), Vector3(-.11 + cos(k * .9) * .03, .08 + sin(k * .9) * .03, .003))
				B(h, "strapping", Vector3(.05, .02, .002), Vector3(0, .115, .003), Vector3(0, 0, .2))
		"clawwall":
			for s in 2:
				for i in 4:
					var x := -.4 + s * .55 + i * .11
					var f: Variant = K(Color(.012, .01, .01), .9)
					W(n, f, func(t: float) -> float: return .016 * sin(PI * clampf(t * 1.02, 0, 1)) + .002, [Vector3(x + .16, 2.0 - .06 * absi(i - 1) - s * .25, .004), Vector3(x + .05, 1.6 - s * .25, .006), Vector3(x - .08, 1.15 - .05 * (i % 2) - s * .25, .004)], 7, 40)
					for k in 9: # what it turned up along the edges
						var q := .5 + .5 * sin(k * 7.3 + i * 3.1 + s)
						M(n, K(Color(.35, .33, .3)), .006 + .008 * absf(sin(k * 5.0 + i)), Vector3(x + .16 - .22 * q + (.018 if k % 2 else -.018), 1.93 - .72 * q - s * .25, .008), Vector3(.8, 1.4, .6), .8, i * 5 + k, 8)
			for i in 14:
				M(n, K(Color(.35, .33, .3)), .025, Vector3(-.5 + i * .075, .012, .1 + .07 * sin(i * 3.0)), Vector3(1.2, .6, 1), .8, i, 10)
			V(n, "ivory", [[0, .012], [.05, .008], [.09, 0]], Vector3(.13, 1.05, .01), Vector3(1.9, 0, .2), 14)
		"bulletw":
			for i in 17:
				var p := Vector3(-.75 + i * .095, 1.35 + .16 * sin(i * .55) + .05 * sin(i * 4.0), .004)
				M(n, K(Color(.4, .38, .35)), .045, p, Vector3(1, 1, .12), .7, i, 16)
				C(n, K(Color(.01, .01, .01)), .012, .01, p + Vector3(0, 0, .002), Vector3(PI / 2, 0, 0), 12)
				for k in 3 + i % 3:
					var a := k * 1.9 + i
					L(n, K(Color(.02, .02, .02)), .0018, p + Vector3(0, 0, .006), p + Vector3(cos(a) * .08, sin(a) * .08, 0))
				C(n, "brassy", .007, .035, Vector3(-.6 + .07 * i, .012, .3 + .12 * sin(i * 3.0)), Vector3(PI / 2, i * 1.3, 0), 8)
			paint(n, 20, Vector2(.7, .7), Color.WHITE, Vector3(.15, 1.3, .013), true)
		"shoes":
			for i in 26: # nobody came back for them
				var a := i * 2.4
				var r := .09 * sqrt(i) * .95
				var f: Variant = ["hide", "ink", "medred", "canvas", "cylblue", "ceramic"][i % 6]
				var k := .75 if i % 5 == 0 else 1.0
				var h := Node3D.new()
				h.position = Vector3(cos(a) * r, .02 + .22 * maxf(0, 1 - r / .45), sin(a) * r)
				h.rotation = Vector3(.6 * sin(i * 3.0) * float(i % 3 == 0), a * 1.7, 1.5 * float(i % 4 == 1) + .3 * sin(i * 2.0))
				h.scale = Vector3.ONE * k
				n.add_child(h)
				S(h, "polymer", [[-.13, 0], [.14, 0], [.13, .016], [-.13, .016]], .085, Vector3(), Vector3(), .006)
				S(h, f, [[-.125, .014], [.13, .014], [.115, .05], [.02, .075], [-.04, .1], [-.125, .11]], .078, Vector3(), Vector3(), .02)
				C(h, "ink", .03, .004, Vector3(0, .1, -.08), Vector3(.12, 0, 0), 16)
				for q in 3:
					L(h, "paper", .003, Vector3(-.02, .072 + q * .006, .03 - q * .022), Vector3(.02, .072 + q * .006, .03 - q * .022))
		"openbag":
			S(n, "hide", [[-.22, 0], [.22, 0], [.22, .1], [-.22, .1]], .62, Vector3(0, .01, 0), Vector3(), .02)
			B(n, "medcloth", Vector3(.57, .012, .39), Vector3(0, .108, 0))
			S(n, "hide", [[0, 0], [.44, 0], [.44, .07], [0, .07]], .62, Vector3(0, .1, -.22), Vector3(-1.95, 0, 0), .02)
			for x: int in [-1, 1]:
				B(n, "burl", Vector3(.05, .11, .46), Vector3(x * .2, .06, 0))
				B(n, "brassy", Vector3(.05, .04, .01), Vector3(x * .2, .09, .222))
			W(n, "hide", .012, [Vector3(-.07, .06, .23), Vector3(-.06, .06, .27), Vector3(.06, .06, .27), Vector3(.07, .06, .23)], 8, 14)
			for i in 7:
				M(n, ["cylblue", "scrub", "medred", "ranger", "paper"][i % 5], .11, Vector3(-.2 + .13 * i, .12 if i < 4 else .04, .02 + .12 * sin(i * 2.0) + (.32 if i > 3 else 0.0)), Vector3(1.3, .4, .9), .8, i, 24)
			sheet_(n, "teal", .4, .46, func(x: float, z: float) -> float: return .14 - maxf(0, z) * .55 + .02 * sin(x * 20 + z * 7), Vector3(-.12, 0, .12), Vector3(0, .3, 0), 24)
			photo(n, Vector3(.35, .02, .5), Vector3(-PI / 2, .3, 0))
			B(n, K(Color(.2, .04, .05)), Vector3(.09, .006, .125), Vector3(.15, .13, -.08), Vector3(0, .4, 0))
			for i in 2:
				L(n, "ivclear", .006, Vector3(-.33, .025, .4 + i * .02), Vector3(-.2, .025, .47 + i * .02))
		"lostdoll":
			M(n, K(Color(.35, .12, .16), .9), .1, Vector3(0, .06, 0), Vector3(1.15, .55, 1.3), .25, 3, 30)
			O(n, K(Color(.62, .47, .4), .3), .065, Vector3(.02, .065, -.19), Vector3(1, .95, 1.05), 26)
			for i in 14:
				W(n, K(Color(.22, .12, .04)), .007, [Vector3(.02 + cos(i * .45) * .05, .07, -.22 - sin(i * .45) * .03), Vector3(.02 + cos(i * .45) * .1, .04, -.24 - sin(i * .45) * .06), Vector3(.02 + cos(i * .45 + .2) * .15, .008, -.23 - sin(i * .45) * .1)], 6, 12)
			O(n, "ink", .013, Vector3(.043, .122, -.175), Vector3(1, .4, 1), 12)
			C(n, K(Color(.004, .004, .004)), .015, .004, Vector3(-.005, .123, -.175), Vector3(), 14)
			for i in 3:
				L(n, "ink", .0016, Vector3(-.005, .127, -.175), Vector3(-.02 - .012 * i, .118 - .008 * i, -.15 + .012 * i))
			W(n, K(Color(.62, .47, .4), .3), .017, [Vector3(.09, .06, -.08), Vector3(.17, .03, -.05), Vector3(.22, .02, .03)], 9, 14)
			for x: int in [-1, 1]:
				W(n, K(Color(.62, .47, .4), .3), .02, [Vector3(x * .05, .05, .1), Vector3(x * .07, .035, .2), Vector3(x * .1, .025, .29)], 9, 14)
				M(n, "ink", .026, Vector3(x * .105, .025, .31), Vector3(1, .7, 1.3), .1, 1, 14)
			W(n, K(Color(.62, .47, .4), .3), .017, [Vector3(-.36, .02, .1), Vector3(-.3, .025, .06), Vector3(-.24, .02, .09)], 9, 12) # its arm
			for i in 5:
				M(n, "paper", .018, Vector3(-.13 - .02 * i, .015, -.05 + .02 * i), Vector3(1, .6, 1), .8, i, 10)
		"wedding":
			B(n, "gilt", Vector3(.34, .02, .42), Vector3(0, .015, 0), Vector3(0, .3, 0))
			B(n, "paper", Vector3(.27, .004, .35), Vector3(0, .026, 0), Vector3(0, .3, 0))
			var h := Node3D.new()
			h.position = Vector3(0, .029, 0)
			h.rotation = Vector3(-PI / 2, .3, 0)
			n.add_child(h)
			B(h, K(Color(.3, .27, .2)), Vector3(.24, .31, .002), Vector3())
			S(h, "ink", [[-.045, -.14], [.045, -.14], [.05, .02], [-.05, .02]], .003, Vector3(-.045, 0, .002), Vector3(0, PI / 2, 0), .0006)
			S(h, "ceramic", [[-.075, -.14], [.065, -.14], [.03, .015], [-.03, .015]], .003, Vector3(.05, 0, .003), Vector3(0, PI / 2, 0), .0006)
			O(h, K(Color(.35, .25, .2)), .023, Vector3(-.045, .052, .002), Vector3(1, 1.25, .1), 14)
			for i in 7: # hers was scratched out
				L(h, "chrome", .002, Vector3(.022 + i * .007, .075 - .01 * sin(i * 3.0), .005), Vector3(.075 - i * .006, .025 + .01 * sin(i * 2.0), .005))
			for i in 13:
				S(n, glass(Color(.8, .9, 1), .35), [[-.03, 0], [.03, .005], [.005, .06]], .003, Vector3(.24 * sin(i * 2.4) * (.4 + i * .05), .035 if i < 6 else .008, .28 * cos(i * 2.4) * (.4 + i * .05)), Vector3(PI / 2, i * 1.3, 0), .0005)
			R(n, "gilt", .012, .003, Vector3(.3, .008, .24), Vector3(PI / 2, 0, 0), 18)
			for i in 6:
				M(n, K(Color(.2, .04, .05)), .02, Vector3(-.32 + .02 * cos(i * 1.0), .02, .2 + .02 * sin(i * 1.0)), Vector3(1, .6, 1), .6, i, 12)
			L(n, "olive", .004, Vector3(-.32, .012, .2), Vector3(-.2, .008, .36))
		"oldcake":
			C(n, "satin", .22, .012, Vector3(0, 0, 0), Vector3(), 34)
			for y in 2:
				V(n, K(Color(.5, .42, .36), .9), [[0, .17 - y * .06], [.075, .168 - y * .06], [.085, .15 - y * .06], [.086, 0]], Vector3(0, .012 + y * .085, 0), Vector3(), 34)
				for i in 16 - y * 5:
					var a := i * TAU / (16 - y * 5)
					O(n, K(Color(.45, .2, .2), .8), .014, Vector3(cos(a) * (.17 - y * .06), .025 + y * .085, sin(a) * (.17 - y * .06)), Vector3.ONE, 10)
			for i in 9:
				M(n, K(Color(.12, .17, .09), 1), .035, Vector3(.12 * sin(i * 2.4), .1 + .08 * (i % 2), .12 * cos(i * 2.4)), Vector3(1.2, .4, 1), .9, i, 14)
			for i in 6:
				var a := i * TAU / 6
				C(n, ["cylblue", "medred", "hazard"][i % 3], .004, .05, Vector3(cos(a) * .07, .182, sin(a) * .07), Vector3(.1 * sin(i * 3.0), 0, 0), 8)
			var f := hub(n, ["flicker", 3.0, .4], Vector3(.07, .245, 0)) # only one still burns
			O(f, "l_orange", .008, Vector3(), Vector3(1, 1.8, 1), 8)
			lamp(f, Color(1, .6, .2), .7, 1.6, Vector3(0, .04, 0))
			B(n, "paper", Vector3(.22, .002, .1), Vector3(.05, .004, .33), Vector3(0, .2, 0))
			T(n, "7 today", .05, "medred", Vector3(.05, .008, .35), Vector3(-PI / 2, .2, 0))
			for i in 3: # hats
				V(n, ["medred", "cylblue", "hazard"][i], [[0, .06], [.16, .003], [.165, 0]], Vector3(-.35 + .33 * i, .055, -.32 + .06 * (i % 2)), Vector3(PI / 2 - .35, i * 1.4, 0), 20)
		"mugs":
			for i in 5:
				var p := Vector3([-.2, .05, .22, -.08, .33][i], .0, [.05, -.1, .12, .24, -.13][i])
				var tip := i == 3
				var h := Node3D.new()
				h.position = p + Vector3(0, .04 if tip else 0.0, 0)
				h.rotation = Vector3(PI / 2 if tip else 0.0, i * 1.7, 0)
				n.add_child(h)
				V(h, ["ceramic", "cylblue", "medred", "teal", "hazard"][i], [[0, .035], [.004, .04], [.095, .041], [.097, .036], [.012, .034], [.012, 0]], Vector3(), Vector3(), 26)
				R(h, ["ceramic", "cylblue", "medred", "teal", "hazard"][i], .024, .006, Vector3(.052, .05, 0), Vector3(), 18)
				if not tip:
					C(h, K([Color(.05, .025, .01), Color(.1, .13, .07)][i % 2], .3), .036, .002, Vector3(0, .07, 0), Vector3(), 20)
			stain(n, Color(.05, .024, .01), .17, Vector3(-.02, .003, .4), Vector3(1.2, 1, .9), .15)
			B(n, "tin", Vector3(.14, .02, .1), Vector3(.05, .01, .3), Vector3(0, .4, 0))
			for i in 7:
				C(n, "paper", .004, .035, Vector3(.02 + .012 * i, .024, .3 + .015 * sin(i * 2.0)), Vector3(PI / 2, i, 0), 8)
		"pillspill":
			V(n, glass(Color(.8, .35, .04), .65), [[0, .0], [.002, .03], [.09, .03], [.095, .024], [.1, .024]], Vector3(0, .032, 0), Vector3(PI / 2, .5, 0), 26)
			C(n, "paper", .028, .018, Vector3(-.09, .0, .16), Vector3(), 22)
			B(n, "paper", Vector3(.045, .001, .05), Vector3(.02, .064, .035), Vector3(0, .5, 0))
			for i in 44:
				var a := .5 + .55 * sin(i * 2.4)
				var d := .14 + .012 * i * (.5 + .5 * absf(sin(i * 1.3)))
				W(n, "medred" if i % 2 else "paper", .0055, [Vector3(sin(a) * d - .007 * cos(i), .008, cos(a) * d - .007 * sin(i)), Vector3(sin(a) * d + .007 * cos(i), .008, cos(a) * d + .007 * sin(i))], 7, 5)
			for i in 9: # some have been laid out in a row, counted
				O(n, "ceramic", .008, Vector3(-.3 + i * .025, .006, -.12), Vector3(1, .6, 1), 10)
		"needles":
			for i in 7:
				var h := Node3D.new()
				h.position = Vector3(.26 * sin(i * 2.4), .012, .22 * cos(i * 2.0))
				h.rotation.y = i * 1.9
				n.add_child(h)
				C(h, glass(Color(.8, .9, .95), .4), .011, .085, Vector3(0, 0, -.04), Vector3(PI / 2, 0, 0), 14)
				C(h, K([Color(.35, .02, .02), Color(.2, .7, .15), Color(.6, .5, .1)][i % 3], .2), .009, .05, Vector3(0, 0, -.01), Vector3(PI / 2, 0, 0), 12)
				L(h, "ceramic", .004, Vector3(0, 0, -.08), Vector3(0, 0, -.04))
				C(h, "ceramic", .013, .003, Vector3(0, 0, -.083), Vector3(PI / 2, 0, 0), 14)
				L(h, "chrome", .0012, Vector3(0, 0, .045), Vector3(0, 0, .085))
			W(n, "hide", .012, [Vector3(-.3, .02, .05), Vector3(-.24, .04, .16), Vector3(-.12, .02, .25), Vector3(-.02, .03, .3), Vector3(.1, .015, .34)], 7, 30)
			C(n, "satin", .03, .012, Vector3(.0, .0, -.02), Vector3(), 18)
			paint(n, 22, Vector2(.25, .22), Color.WHITE, Vector3(.15, .031, .1))
		"gasmask":
			M(n, "polymer", .12, Vector3(0, .09, 0), Vector3(.95, .75, 1), .06, 3, 40)
			for x: int in [-1, 1]:
				R(n, "satin", .042, .008, Vector3(x * .053, .135, .075), Vector3(-.75, x * .35, 0), 26)
				C(n, glass(Color(.25, .35, .3), .6), .04, .006, Vector3(x * .053, .133, .073), Vector3(PI / 2 - .75, x * .35, 0), 24)
				W(n, "strapping", .009, [Vector3(x * .1, .08, -.02), Vector3(x * .17, .02, -.1), Vector3(x * .1, .012, -.2), Vector3(0, .012, -.23)], 6, 24)
			C(n, "olivedrab", .052, .07, Vector3(.0, .07, .12), Vector3(PI / 2 - .2, 0, 0), 30)
			for i in 8:
				var a := i * TAU / 8
				C(n, "ink", .007, .004, Vector3(cos(a) * .028, .07 + sin(a) * .028, .191), Vector3(PI / 2 - .2, 0, 0), 8)
			for i in 5: # cracked on one side
				L(n, "chrome", .0012, Vector3(.055, .14, .082), Vector3(.055 + cos(i * 1.3) * .035, .14 + sin(i * 1.3) * .025, .08 - sin(i * 1.3) * .024))
		"lonehelm":
			for f in 2:
				V(n, "olivedrab" if f == 0 else "canvas", [[0, .15], [.012, .155], [.05, .142], [.11, .1], [.145, .045], [.15, 0]] if f == 0 else [[.004, .145], [.05, .134], [.105, .093], [.138, .0]], Vector3(0, .015, 0), Vector3(.12, 0, .1), 40)
			C(n, K(Color(.005, .005, .005)), .012, .01, Vector3(.045, .135, .085), Vector3(.8, 0, -.3), 12)
			for i in 6:
				L(n, "satin", .002, Vector3(.045, .142, .09), Vector3(.045 + cos(i) * .03, .142 - .01 * sin(i), .09 + sin(i) * .03))
			W(n, "strapping", .01, [Vector3(-.13, .03, .03), Vector3(-.2, .012, .13), Vector3(-.05, .012, .24), Vector3(.1, .012, .18), Vector3(.13, .03, .03)], 6, 34)
			for i in 3:
				B(n, "paper", Vector3(.05, .001, .07), Vector3(-.03, .135 + .003 * i, -.06), Vector3(-.65, .1 * i, .1))
			T(n, "MOTHER", .03, "ink", Vector3(-.01, .075, .148), Vector3(-.55, 0, .1))
		"brokegun":
			L(n, "gun", .013, Vector3(-.05, .03, .1), Vector3(-.12, .02, .62))
			B(n, "gun", Vector3(.05, .055, .26), Vector3(-.03, .035, 0), Vector3(0, -.13, PI / 2))
			S(n, "burl", [[-.06, -.03], [.14, -.03], [.2, 0], [.13, .03], [-.06, .03]], .04, Vector3(-.07, .035, .2), Vector3(0, -.13, PI / 2), .012)
			S(n, "burl", [[-.32, -.07], [-.06, -.02], [0, .0], [-.02, .02], [-.09, .03], [-.32, .05]], .042, Vector3(.13, .03, -.17), Vector3(0, .6, PI / 2), .014)
			for i in 9:
				L(n, Kit.wood(.4), .004, Vector3(.0 + .015 * i, .03, -.12), Vector3(.02 + .016 * i, .04 + .01 * (i % 3), -.17 - .02 * (i % 2)))
			W(n, "strapping", .012, [Vector3(-.1, .015, .45), Vector3(-.3, .012, .3), Vector3(-.26, .012, .0), Vector3(-.05, .012, -.25), Vector3(.2, .015, -.32)], 6, 44)
			B(n, "gun", Vector3(.03, .025, .11), Vector3(.25, .015, .16), Vector3(0, 1.0, 0))
			for i in 7:
				C(n, "brassy", .008, .05, Vector3(.2 + .05 * sin(i * 2.4), .01, .3 + .07 * cos(i * 2.4)), Vector3(PI / 2, i, 0), 9)
		"rucksack":
			S(n, "ranger", [[-.12, 0], [.13, 0], [.15, .2], [.1, .45], [-.1, .47]], .34, Vector3(0, .01, 0), Vector3(-.08, .1, .04), .05)
			S(n, "ranger", [[0, 0], [.09, .0], [.08, .17], [0, .19]], .24, Vector3(0, .07, .13), Vector3(-.05, .1, .04), .03)
			S(n, "ranger", [[-.12, 0], [.17, -.09], [.17, -.06], [-.1, .06]], .35, Vector3(-.01, .46, 0), Vector3(-.05, .1, .04), .02)
			for x: int in [-1, 1]:
				B(n, "strapping", Vector3(.025, .16, .006), Vector3(x * .08, .3, .16), Vector3(-.1, .1, .04))
				B(n, "satin", Vector3(.035, .025, .012), Vector3(x * .08, .25, .17), Vector3(-.1, .1, .04))
				W(n, "strapping", .02, [Vector3(x * .1, .42, -.11), Vector3(x * .15, .3, -.19), Vector3(x * .15, .12, -.17), Vector3(x * .12, .04, -.12)], 7, 20)
			C(n, "bedroll", .07, .44, Vector3(-.23, .54, -.02), Vector3(0, .1, -PI / 2 + .04), 28)
			for x: int in [-1, 1]:
				R(n, "strapping", .073, .008, Vector3(x * .12, .54, -.02), Vector3(0, PI / 2 + .1, 0), 24)
			V(n, "tin", [[0, .035], [.09, .035], [.1, .02], [.13, .02]], Vector3(.23, .02, .05), Vector3(0, 0, .1), 20)
			M(n, "tin", .045, Vector3(-.12, .2, .22), Vector3(.8, 1.2, .7), .3, 5, 18) # a bear on a string
			L(n, "strapping", .002, Vector3(-.12, .24, .21), Vector3(-.1, .33, .17))
		"lunchbox":
			S(n, "medred", [[-.08, 0], [.08, 0], [.08, .1], [-.08, .1]], .27, Vector3(), Vector3(), .012)
			S(n, "medred", [[0, 0], [.16, 0], [.15, .035], [.08, .055], [.01, .035]], .27, Vector3(0, .1, -.08), Vector3(-1.7, 0, 0), .01)
			B(n, K(Color(.6, .45, .1)), Vector3(.2, .065, .002), Vector3(0, .05, .082))
			T(n, "CAPTAIN VIM", .026, "medred", Vector3(0, .04, .085))
			W(n, "satin", .005, [Vector3(-.05, .15, -.12), Vector3(-.05, .19, -.14), Vector3(.05, .19, -.14), Vector3(.05, .15, -.12)], 6, 14)
			for i in 2:
				S(n, K(Color(.45, .3, .15)), [[-.04, 0], [.04, 0], [.04, .012], [-.04, .012]], .09, Vector3(-.06, .09 + i * .02, 0), Vector3(0, .1 * i, 0), .004)
			M(n, "olive", .04, Vector3(-.06, .108, 0), Vector3(1.1, .3, 1), .9, 2, 16)
			M(n, "crimson", .032, Vector3(.07, .115, .01), Vector3(1, .95, 1), .05, 3, 20)
			C(n, K(Color(.5, .45, .3)), .012, .02, Vector3(.095, .115, .02), Vector3(0, 0, -PI / 2), 12)
			B(n, "paper", Vector3(.1, .002, .07), Vector3(.24, .004, .1), Vector3(0, .5, 0))
			T(n, "Be good. Mum", .013, "ink", Vector3(.24, .007, .105), Vector3(-PI / 2, .5, 0))
		"roadflare":
			var h := hub(n, ["flicker", 9.0, .35], Vector3(0, .02, .14))
			C(n, "medred", .017, .24, Vector3(0, .02, -.12), Vector3(PI / 2, 0, 0), 16)
			C(n, "soot", .018, .03, Vector3(0, .02, .1), Vector3(PI / 2, 0, 0), 16)
			O(h, "l_red", .035, Vector3(), Vector3(.8, .8, 1.4), 14)
			O(h, "l_white", .015, Vector3(0, 0, .01), Vector3(1, 1, 1.5), 12)
			lamp(h, Color(1, .12, .06), 4.5, 8, Vector3(0, .3, .05))
			for i in 16:
				O(n, "l_orange", .004, Vector3(.14 * sin(i * 2.4) * (i / 16.0), .006, .2 + .12 * cos(i * 2.4) * (i / 16.0)), Vector3.ONE, 6)
			stain(n, Color(.012, .009, .008), .2, Vector3(0, .003, .22))
			C(n, "medred", .018, .03, Vector3(.2, .018, -.05), Vector3(PI / 2, .8, 0), 14)
		"laptop":
			S(n, "graphite", [[-.12, 0], [.12, 0], [.12, .016], [-.12, .016]], .34, Vector3(0, .004, 0), Vector3(), .004)
			for i in 48:
				B(n, "ink", Vector3(.02, .004, .016), Vector3(-.132 + (i % 12) * .024, .022, -.075 + (i / 12) * .022))
			B(n, "slate", Vector3(.09, .002, .055), Vector3(0, .021, .07))
			S(n, "graphite", [[0, 0], [.01, 0], [.01, .23], [0, .23]], .34, Vector3(0, .02, -.125), Vector3(-.3, 0, 0), .003)
			screen(n, 1, Vector2(.31, .19), Color(.5, 1, .7), Vector3(0, .135, -.15), Vector3(-.3, 0, 0))
			for i in 4:
				B(n, ["hazard", "paper", "medred", "hazard"][i], Vector3(.05, .05, .001), Vector3(-.14 + i * .09, .24 - .012 * (i % 2), -.176), Vector3(-.3, 0, .1 * sin(i * 3.0)))
			paint(n, 22, Vector2(.13, .1), Color.WHITE, Vector3(.08, .027, .0))
			W(n, "polymer", .005, [Vector3(-.17, .012, -.05), Vector3(-.28, .008, -.1), Vector3(-.35, .008, .1), Vector3(-.25, .008, .28), Vector3(-.4, .008, .4)], 6, 40)
		"openmap":
			sheet_(n, "paper", .95, .66, func(x: float, z: float) -> float: return .012 + .025 * absf(sin(x * PI / .24)) + .008 * sin(z * 9), Vector3(), Vector3(0, .2, 0), 60)
			paint(n, 21, Vector2(.86, .58), Color.WHITE, Vector3(0, .043, 0), false)
			W(n, "medred", .004, [Vector3(-.3, .045, .2), Vector3(-.12, .045, .08), Vector3(.0, .045, .12), Vector3(.2, .045, -.12)], 6, 40)
			R(n, "medred", .05, .004, Vector3(.22, .046, -.13), Vector3(PI / 2, 0, 0), 26)
			C(n, "brassy", .04, .014, Vector3(-.28, .04, -.12), Vector3(), 28)
			C(n, "paper", .034, .002, Vector3(-.28, .054, -.12), Vector3(), 24)
			var h := hub(n, ["swing", 2.0, .5], Vector3(-.28, .058, -.12), Vector3(PI / 2, 0, 0))
			S(h, "medred", [[-.028, 0], [0, .004], [.028, 0], [0, -.004]], .002, Vector3(), Vector3(PI / 2, 0, 0), .0004)
			W(n, "hazard", .006, [Vector3(.1, .05, .22), Vector3(.24, .05, .17)], 6, 4)
			C(n, "tin", .035, .06, Vector3(.4, .03, .2), Vector3(), 20)
		"bookfall":
			for i in 17:
				var a := i * 2.4
				var r := .1 * sqrt(i)
				var c := [Color(.25, .05, .05), Color(.06, .1, .2), Color(.08, .16, .08), Color(.3, .2, .06), Color(.12, .08, .16)][i % 5] as Color
				if i % 4 == 3: # open, face up
					for s: int in [-1, 1]:
						S(n, "paper", [[-.1, 0], [.1, 0], [.1, .012], [-.1, .012]], .13, Vector3(cos(a) * r + s * .064 * cos(a), .012, sin(a) * r - s * .064 * sin(a)), Vector3(0, a, 0), .003)
						for k in 6:
							B(n, "ink", Vector3(.09, .001, .004), Vector3(cos(a) * r + s * .064 * cos(a), .026, sin(a) * r - s * .064 * sin(a)) + Vector3(sin(a), 0, cos(a)) * (-.06 + k * .022), Vector3(0, a, 0))
				else:
					book(n, c, Vector3(cos(a) * r, .02 + .035 * maxi(0, 5 - i), sin(a) * r), Vector3(.25 * float(i % 5 == 1), a, .2 * float(i % 3 == 1)))
			for i in 9:
				B(n, "paper", Vector3(.13, .002, .19), Vector3(.5 * sin(i * 1.7), .005 + .001 * i, .5 * cos(i * 2.1)), Vector3(0, i, 0))
		"calendar":
			B(n, "paper", Vector3(.42, .58, .006), Vector3(0, 1.5, .005))
			paint(n, 18, Vector2(.39, .24), Color.WHITE, Vector3(0, 1.655, .01), true)
			T(n, "OCTOBER", .045, "medred", Vector3(0, 1.485, .01))
			for i in 31:
				var p := Vector3(-.165 + (i % 7) * .055, 1.43 - (i / 7) * .045, .01)
				T(n, str(i + 1), .02, "ink", p)
				if i < 23:
					for s: int in [-1, 1]:
						L(n, "medred", .0016, p + Vector3(-.016 * s, -.004, .002), p + Vector3(.016 * s, .024, .002))
			R(n, "medred", .022, .003, Vector3(-.055, 1.305, .012), Vector3(), 22)
			for i in 11:
				R(n, "satin", .009, .0016, Vector3(-.18 + i * .036, 1.79, .01), Vector3(0, PI / 2, 0), 12)
			C(n, "satin", .008, .02, Vector3(0, 1.82, .0), Vector3(PI / 2, 0, 0), 10)
		"offhook":
			S(n, "ink", [[0, -.13], [.07, -.13], [.05, .11], [0, .13]], .2, Vector3(0, 1.5, .005), Vector3(), .015)
			C(n, "ivory", .058, .012, Vector3(0, 1.45, .068), Vector3(PI / 2 - .08, 0, 0), 30)
			for i in 10:
				C(n, "ink", .008, .004, Vector3(cos(i * .55 + .3) * .043, 1.45 + sin(i * .55 + .3) * .043, .08), Vector3(PI / 2, 0, 0), 10)
			for x: int in [-1, 1]:
				B(n, "satin", Vector3(.02, .03, .05), Vector3(x * .05, 1.61, .045))
			var h := hub(n, ["swing", 1.1, .16], Vector3(-.09, 1.4, .05)) # still swinging
			var pts := []
			for i in 61:
				var t := i / 60.0
				pts.append(Vector3(cos(t * TAU * 11) * .014, -t * .72, sin(t * TAU * 11) * .014))
			W(h, "ink", .004, pts, 5, 240)
			W(h, "ink", .018, [Vector3(.03, -.74, 0), Vector3(0, -.77, 0), Vector3(0, -.9, 0), Vector3(.03, -.93, 0)], 10, 24)
			for y: float in [-.74, -.93]:
				C(h, "ink", .031, .025, Vector3(.025, y, 0), Vector3(0, 0, -PI / 2), 22)
			paint(n, 10, Vector2(.22, .3), Color.WHITE, Vector3(.24, 1.42, .012), true)
			T(n, "do not answer", .03, "medred", Vector3(.02, 1.7, .01), Vector3(0, 0, .04))
		"markers":
			for i in 6:
				var p := Vector3([-.7, -.25, .2, .62, .38, -.45][i], 0, [.2, -.35, .3, -.2, -.65, .62][i])
				S(n, "hazard", [[-.05, 0], [.05, 0], [.004, .16], [-.004, .16]], .11, p, Vector3(0, .5 * sin(i * 3.0), 0), .002)
				T(n, str(i + 1), .085, "ink", p + Vector3(0, .035, .046).rotated(Vector3.UP, .5 * sin(i * 3.0)), Vector3(-.28, .5 * sin(i * 3.0), 0))
			C(n, "brassy", .012, .07, Vector3(-.6, .014, .3), Vector3(PI / 2, .4, 0), 12)
			paint(n, 22, Vector2(.4, .35), Color.WHITE, Vector3(-.1, .031, -.2))
			B(n, "satin", Vector3(.02, .004, .24), Vector3(.72, .008, -.05), Vector3(0, 1, 0))
			W(n, "paper", .009, [Vector3(-.2, .008, .1), Vector3(-.05, .008, .42), Vector3(.12, .008, .55), Vector3(.3, .008, .5), Vector3(.45, .008, .15), Vector3(.35, .008, -.1), Vector3(.1, .008, .0), Vector3(.0, .008, -.1), Vector3(-.15, .008, -.05), Vector3(-.2, .008, .1)], 6, 90) # somebody lay here. The shape has too many arms
			for i in 3:
				W(n, "paper", .009, [Vector3(-.2 + i * .1, .008, .1 + i * .13), Vector3(-.42 + i * .12, .008, .28 + i * .14), Vector3(-.5 + i * .14, .008, .5 + i * .1)], 6, 24)
		"tape":
			for x: int in [-1, 1]:
				V(n, "polymer", [[0, .16], [.04, .16], [.05, .03], [.95, .025], [.98, .03], [1.0, 0]], Vector3(x * .92, 0, 0))
			for k in 2:
				for flip in 2:
					Smith.on(n, Forge.grid(4, 70, func(u: float, v: float) -> Vector3:
						var t := v if flip else 1 - v
						return Vector3(lerpf(-.92, .92, t), .93 - k * .3 - .07 * sin(t * PI) - u * .07 + .01 * sin(t * 20 + k), .03 + .012 * sin(t * 13 + k * 2 + u) + .002 * flip)), fin("hazard"))
				for i in 3:
					T(n, "DO NOT CROSS", .035, "ink", Vector3(-.55 + i * .55, .855 - k * .3 - .06 * sin((.2 + i * .3) * PI) + .017, .055))
			W(n, "hazard", .012, [Vector3(.92, .55, .03), Vector3(1.0, .3, .1), Vector3(.9, .04, .2), Vector3(.7, .01, .35)], 4, 20)
		"flowersfor":
			for i in 5:
				var h := Node3D.new()
				h.position = Vector3(-.36 + i * .18, .03, .08 + .06 * sin(i * 2.0))
				h.rotation = Vector3(0, .5 * sin(i * 3.0), 0)
				n.add_child(h)
				V(h, glass(Color(.85, .9, .9), .3) if i % 2 else "paper", [[0, .012], [.18, .075]], Vector3(0, .03, .13), Vector3(-PI / 2, 0, 0), 18)
				for k in 8:
					var a := k * 2.4
					var e := Vector3(cos(a) * .05, .05 + sin(a) * .035, -.09 - .02 * (k % 3))
					L(h, "olive", .003, Vector3(0, .03, .16), e)
					var c := K([Color(.55, .05, .06), Color(.7, .65, .6), Color(.65, .45, .05), Color(.4, .1, .35), Color(.7, .3, .35)][(i + k / 6) % 5], .7)
					for q in 5:
						O(h, c, .016, e + Vector3(cos(q * TAU / 5) * .014, sin(q * TAU / 5) * .014, -.01), Vector3(1, 1, .6), 8)
			B(n, "brassy", Vector3(.22, .28, .014), Vector3(0, .17, -.12), Vector3(-.25, 0, 0))
			photo(n, Vector3(0, .17, -.108), Vector3(-.25, 0, 0), .18)
			B(n, "ink", Vector3(.16, .012, .002), Vector3(.06, .27, -.1), Vector3(-.25, 0, -.8))
			for i in 6:
				(load("res://scripts/stage/dread.gd") as GDScript).candle(n, Vector3(-.4 + i * .16, 0, .34 + .05 * (i % 2)), .05 + .02 * (i % 3))
			lamp(n, Color(1, .6, .25), 1.2, 3, Vector3(0, .5, .4))
			M(n, "tin", .06, Vector3(.4, .06, -.05), Vector3(1, 1.1, .9), .25, 3, 20)
			M(n, "tin", .045, Vector3(.4, .15, -.04), Vector3(1, .95, .95), .2, 4, 18)
			for x: int in [-1, 1]:
				M(n, "tin", .017, Vector3(.4 + x * .035, .19, -.045), Vector3(1, 1, .6), .2, 4, 10)
		"shedskin":
			var f := glass(Color(.75, .62, .45), .45) # it is much too big, and it is still warm
			for s: int in [0, 1]:
				Smith.on(n, Forge.grid(60, 40, func(u: float, v: float) -> Vector3:
					var a := (v if s else 1 - v) * PI * 1.65 - .5
					var r := (.1 + .13 * sin(u * PI)) * (1 + .12 * sin(u * 46)) * (1 - .55 * smoothstep(.8, 1, u))
					return Vector3(.35 * sin(u * 4.5) + cos(a) * r * 1.25, maxf(.012, .06 + sin(a) * r * .75), lerpf(-.85, .85, u))), f)
			for i in 6:
				for x: int in [-1, 1]:
					var u := .2 + i * .11
					W(n, f, func(t: float) -> float: return .02 * (1 - t) + .004, [Vector3(.35 * sin(u * 4.5) + x * .2, .07, lerpf(-.85, .85, u)), Vector3(.35 * sin(u * 4.5) + x * .38, .13, lerpf(-.85, .85, u) + .06), Vector3(.35 * sin(u * 4.5) + x * .5, .01, lerpf(-.85, .85, u) + .1)], 8, 20)
			for x: int in [-1, 1]:
				O(n, f, .035, Vector3(.35 * sin(4.5) + x * .05, .09, .82), Vector3.ONE, 14)
		"slimeway":
			var g := glass(Color(.12, .26, .03), .6)
			for i in 26:
				var z := -.95 + i * .075
				M(n, g, .13 + .03 * sin(i * 2.0), Vector3(.22 * sin(z * 3.2), .004, z), Vector3(1.3, .14, 1), .5, i, 20)
			for i in 12:
				O(n, g, .012 + .012 * absf(sin(i * 3.0)), Vector3(.22 * sin(i * .5) + .09 * sin(i * 5.0), .024, -.9 + i * .155), Vector3(1, .7, 1), 10)
			for i in 5:
				M(n, "bone", .02, Vector3(.1 * sin(i * 3.0), .025, -.6 + i * .3), Vector3(1.4, .6, .8), .6, i, 12)
			lamp(n, Color(.5, 1, .2), .5, 2, Vector3(0, .3, 0))
		"teethrow":
			for i in 28: # laid out by size
				S(n, "tooth", [[-.007, 0], [.007, 0], [.009, .012], [.004, .03], [0, .014], [-.004, .028], [-.009, .012]], .012, Vector3(-.36 + (i % 14) * .055, .008, -.05 + (i / 14) * .1), Vector3(PI / 2, .1 * sin(i * 3.0), 0), .003)
			B(n, "scrub", Vector3(.86, .004, .3), Vector3(0, .003, 0), Vector3(0, .02, 0))
			for s: int in [-1, 1]: # pliers
				W(n, "steel", .008, [Vector3(.02 * s, .018, .24), Vector3(-.012 * s, .018, .3), Vector3(-.03 * s, .018, .38), Vector3(-.022 * s, .018, .46)], 7, 18)
				S(n, "steel", [[-.05, 0], [0, 0], [0, .012], [-.05, .008]], .012, Vector3(.007 * s, .012, .24), Vector3(), .002)
			C(n, "satin", .012, .012, Vector3(0, .013, .275), Vector3(), 14)
			paint(n, 22, Vector2(.3, .26), Color.WHITE, Vector3(.24, .031, .32))
			T(n, "one short", .035, "ink", Vector3(-.26, .008, .26), Vector3(-PI / 2, 0, 0))
		"tapeplay":
			B(n, "ink", Vector3(.26, .07, .15), Vector3(0, .035, 0), Vector3(0, .2, 0))
			for x: int in [-1, 1]:
				var h := hub(n, ["spin", 2.0], Vector3(x * .045, .071, .01).rotated(Vector3.UP, .2))
				C(h, "ceramic", .018, .004, Vector3(), Vector3(), 16)
				for k in 3:
					B(h, "ink", Vector3(.004, .006, .012), Vector3(cos(k * 2.1) * .011, .003, sin(k * 2.1) * .011), Vector3(0, -k * 2.1, 0))
			pane(n, Color(.6, .7, .8), .25, Vector3(.13, .008, .06), Vector3(0, .078, .01), Vector3(0, .2, 0))
			for i in 5:
				B(n, "satin" if i != 1 else "medred", Vector3(.022, .014, .02), Vector3(-.05 + i * .027, .075, .055).rotated(Vector3.UP, .2), Vector3(0, .2, 0))
			for i in 24:
				C(n, "graphite", .003, .002, Vector3(.095 + (i % 4) * .009, .07, -.03 + (i / 4) * .009).rotated(Vector3.UP, .2), Vector3(), 6)
			O(n, "l_red", .005, Vector3(-.1, .073, -.04), Vector3.ONE, 8)
			for i in 5:
				B(n, "polymer", Vector3(.1, .012, .064), Vector3(.24 + .03 * sin(i * 3.0), .008 + .012 * i, .1), Vector3(0, .3 * sin(i * 2.0), 0))
				B(n, "paper", Vector3(.08, .001, .02), Vector3(.24 + .03 * sin(i * 3.0), .0148 + .012 * i, .088), Vector3(0, .3 * sin(i * 2.0), 0))
			T(n, "DAY 1 TO 23", .013, "ink", Vector3(.24, .066, .1), Vector3(-PI / 2, .2, 0))
