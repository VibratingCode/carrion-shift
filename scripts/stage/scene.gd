extends Kit
## Whole moments: something happened here, and this is how it was left.
static func chair(n: Node3D, p: Vector3, yaw := 0.0, f: Variant = null, roll := 0.0) -> Node3D:
	var h := Node3D.new()
	h.position = p
	h.rotation = Vector3(0, yaw, roll)
	n.add_child(h)
	var w: Variant = f if f != null else Kit.wood(.17)
	for x: int in [-1, 1]:
		B(h, w, Vector3(.04, .44, .04), Vector3(x * .18, .22, .18))
		B(h, w, Vector3(.04, .92, .04), Vector3(x * .18, .46, -.19), Vector3(-.03, 0, 0))
	B(h, w, Vector3(.44, .035, .43), Vector3(0, .45, 0))
	for y: float in [.62, .74, .86]:
		B(h, w, Vector3(.34, .05, .018), Vector3(0, y, -.2))
	return h
## Bones on a chair, facing +z.
static func sitter(n: Node3D, p: Vector3, yaw: float, head: Array, arms: Array, f: Variant = "bone") -> Node3D:
	var h := Node3D.new()
	h.position = p
	h.rotation.y = yaw
	n.add_child(h)
	skel(h, Vector3(0, .55, -.05), Vector3(0, 1.02, .0), head, Vector3(1, 0, 0), arms, [[Vector3(.12, .54, .38), Vector3(.12, .08, .36)], [Vector3(-.12, .54, .38), Vector3(-.12, .08, .3)]], f)
	return h
static func candle_(n: Node3D, p: Vector3, h := .12) -> void: (load("res://scripts/stage/dread.gd") as GDScript).candle(n, p, h)
static func build(n: Node3D, id: String) -> void:
	match id:
		"supper":
			B(n, Kit.wood(.15), Vector3(1.9, .05, .85), Vector3(0, .74, 0))
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					V(n, Kit.wood(.13), [[0, .025], [.1, .035], [.5, .03], [.6, .05], [.72, .045]], Vector3(x * .84, 0, z * .34))
			sheet_(n, "paper", .7, 1.15, func(x: float, z: float) -> float: return .772 - maxf(0, absf(z) - .42) * 1.9 + .004 * sin(x * 21 + z * 13))
			for i in 4:
				var s := -1 if i < 2 else 1
				var x := -.5 if i % 2 == 0 else .5
				chair(n, Vector3(x, 0, s * .66), PI if s > 0 else 0.0)
				var up := i == 3
				sitter(n, Vector3(x, 0, s * .64), PI if s > 0 else 0.0, [Vector3(.02, 1.13, .06) if not up else Vector3(0, .9, .36), 0.0, .15 if not up else 1.2], [[Vector3(.26, .84, .12), Vector3(.18, .8, .36)], [Vector3(-.26, .84, .12), Vector3(-.16, .8, .38)]] if not up else [[Vector3(.27, .84, .2), Vector3(.1, .8, .46)], [Vector3(-.27, .84, .2), Vector3(-.2, .8, .5)]])
				V(n, "ceramic", [[0, .06], [.01, .1], [.02, .12], [.022, .11], [.012, 0]], Vector3(x, .772, s * .24))
				for e: int in [-1, 1]:
					B(n, "silverwork", Vector3(.012, .004, .16), Vector3(x + e * .15, .778, s * .24))
				V(n, "ivclear", [[0, .03], [.005, .03], [.01, .005], [.07, .005], [.09, .03], [.14, .035]], Vector3(x + .2, .77, s * .12))
			V(n, "silverwork", [[0, .12], [.02, .2], [.03, .21], [.035, .18], [.02, 0]], Vector3(0, .772, 0))
			M(n, K(Color(.09, .06, .04)), .11, Vector3(0, .83, 0), Vector3(1.3, .7, .9), .7, 4, 30)
			for x: int in [-1, 1]:
				V(n, "brassy", [[0, .05], [.02, .05], [.03, .015], [.2, .012], [.22, .03], [.23, 0]], Vector3(x * .22, .772, 0))
				candle_(n, Vector3(x * .22, 1.0, 0), .1)
			lamp(n, Color(1, .6, .25), 1.6, 4.5, Vector3(0, 1.4, 0))
		"barrier":
			var w := Kit.wood(.16)
			B(n, w, Vector3(1.5, .05, .8), Vector3(0, .5, .1), Vector3(PI / 2 - .1, 0, .0)) # a table on its side
			for x: int in [-1, 1]:
				for y: int in [-1, 1]:
					B(n, w, Vector3(.06, .06, .6), Vector3(x * .65, .5 + y * .32, -.2))
			B(n, "scrub", Vector3(.9, .5, .45), Vector3(-.3, 1.15, -.05), Vector3(0, .1, .12))
			for i in 3:
				B(n, "scrub", Vector3(.84, .13, .02), Vector3(-.3, 1.0 + i * .15, .19), Vector3(0, .1, .12))
			chair(n, Vector3(.55, .95, .0), .7, null, 1.9)
			chair(n, Vector3(.95, .0, .45), -.5, "satin", .0)
			B(n, "canvas", Vector3(.7, .16, 1.4), Vector3(.75, .7, -.1), Vector3(1.25, .1, .1))
			for i in 5: # planks nailed across
				B(n, Kit.wood(.22 - .02 * (i % 3)), Vector3(2.0, .13, .025), Vector3(.03 * sin(i * 2.0), .3 + i * .34, .31), Vector3(0, 0, .13 * sin(i * 2.6)))
				for x: int in [-1, 1]:
					O(n, "satin", .012, Vector3(x * .88, .3 + i * .34 + x * .1 * sin(i * 2.6), .327), Vector3(1, 1, .5), 8)
			W(n, "steel", .018, [Vector3(-.9, .75, .36), Vector3(-.3, .7, .37), Vector3(.3, .74, .37), Vector3(.9, .7, .36)], 8, 20)
			T(n, "KEEP OUT", .17, "medred", Vector3(-.1, 1.27, .33), Vector3(0, 0, .06))
			paint(n, 22, Vector2(1.0, .7), Color.WHITE, Vector3(.2, .034, .6))
		"lastpost":
			for i in 11: # sandbags, and the gunner still behind them
				var a := -1.15 + (i % 6) * .46 + (.23 if i > 5 else 0.0)
				M(n, "canvas", .2, Vector3(sin(a) * .9, .11 + (i / 6) * .19, .1 + cos(a) * .55), Vector3(1.25, .55, .8), .25, i, 30)
			L(n, "gun", .02, Vector3(0, .5, .5), Vector3(-.3, .02, .85))
			L(n, "gun", .02, Vector3(0, .5, .5), Vector3(.3, .02, .85))
			L(n, "gun", .02, Vector3(0, .5, .5), Vector3(0, .1, .25))
			B(n, "gun", Vector3(.1, .14, .42), Vector3(0, .62, .42))
			C(n, "gun", .028, .62, Vector3(0, .63, .62), Vector3(PI / 2, 0, 0))
			for i in 9:
				C(n, "gun", .036, .012, Vector3(0, .63, .7 + i * .035), Vector3(PI / 2, 0, 0), 16)
			B(n, "olivedrab", Vector3(.2, .16, .26), Vector3(-.2, .58, .42))
			for i in 12:
				C(n, "brassy", .008, .06, Vector3(-.1 - i * .012, .69 - .002 * i * i, .4), Vector3(PI / 2, 0, 0), 8)
			skel(n, Vector3(.05, .14, -.35), Vector3(.02, .6, -.12), [Vector3(.02, .72, .02), 0.0, .35], Vector3(1, 0, 0), [[Vector3(.24, .5, .1), Vector3(.05, .6, .28)], [Vector3(-.22, .48, .08), Vector3(-.05, .56, .25)]], [[Vector3(.35, .3, .0), Vector3(.42, .05, -.35)], [Vector3(-.3, .3, .05), Vector3(-.4, .05, -.28)]])
			V(n, "olivedrab", [[0, .13], [.02, .14], [.08, .125], [.14, .07], [.155, 0]], Vector3(.02, .76, .02), Vector3(.3, 0, .1))
			for i in 60:
				C(n, "brassy", .009, .045, Vector3(.35 + .35 * sin(i * 2.4) * (i / 60.0), .012, .25 + .4 * cos(i * 2.4) * (i / 60.0)), Vector3(PI / 2, i * 1.7, 0), 8)
		"wallsit":
			skel(n, Vector3(0, .1, .16), Vector3(.03, .56, .06), [Vector3(.08, .68, .1), .4, .5], Vector3(1, 0, 0), [[Vector3(.27, .33, .16), Vector3(.18, .16, .42)], [Vector3(-.24, .32, .14), Vector3(-.4, .04, .32)]], [[Vector3(.13, .42, .5), Vector3(.13, .05, .72)], [Vector3(-.15, .1, .62), Vector3(-.22, .06, 1.02), Vector3(-.2, .9, .3)]])
			Smith.on(n, Forge.grid(34, 40, func(u: float, v: float) -> Vector3:
				var a := lerpf(-.35, PI + .35, v)
				var y := .56 - u * .5
				var w := lerpf(.17, .2, smoothstep(0, .25, u)) + .012 * sin(v * 24 + u * 7)
				return Vector3(.02 * (1 - u) + cos(a) * w, y - .05 * absf(cos(a)) * (1 - u), .07 - sin(a) * (.09 + .02 * sin(u * 9 + v * 5)))), fin("ranger"))
			Smith.on(n, Forge.grid(34, 40, func(u: float, v: float) -> Vector3:
				var a := lerpf(PI + .35, -.35, v)
				var y := .56 - u * .5
				var w := lerpf(.165, .195, smoothstep(0, .25, u)) + .012 * sin((1 - v) * 24 + u * 7)
				return Vector3(.02 * (1 - u) + cos(a) * w, y - .05 * absf(cos(a)) * (1 - u), .072 - sin(a) * (.085 + .02 * sin(u * 9 + (1 - v) * 5)))), fin("ranger")) # what is left of the jacket
			B(n, "gun", Vector3(.03, .05, .2), Vector3(-.42, .04, .42), Vector3(0, .5, PI / 2))
			B(n, "gun", Vector3(.03, .11, .05), Vector3(-.45, .03, .35), Vector3(PI / 2, .5, 0))
			B(n, "paper", Vector3(.11, .003, .15), Vector3(.17, .19, .44), Vector3(.5, .3, 0))
			paint(n, 20, Vector2(.8, .8), Color.WHITE, Vector3(-.1, 1.15, .012), true)
			W(n, "medred", .007, [Vector3(.3, 1.2, .012), Vector3(.33, 1.38, .012), Vector3(.45, 1.22, .012), Vector3(.48, 1.4, .012)], 6, 20)
			T(n, "SORRY", .15, "medred", Vector3(.0, 1.52, .012), Vector3(0, 0, -.08))
			paint(n, 22, Vector2(1.1, .9), Color.WHITE, Vector3(-.05, .033, .5))
		"crawler":
			skel(n, Vector3(0, .1, -.35), Vector3(0, .12, .13), [Vector3(.02, .16, .3), 0.0, -.9], Vector3(-1, 0, 0), [[Vector3(-.3, .06, .12), Vector3(-.26, .04, .42)], [Vector3(.2, .07, .36), Vector3(.12, .04, .66)]], [[Vector3(-.13, .06, -.78), Vector3(-.12, .04, -1.15), Vector3(0, -.1, -1)], [Vector3(.25, .06, -.62), Vector3(.18, .04, -1.0), Vector3(0, -.1, -1)]])
			sheet_(n, "scrub", .44, .62, func(x: float, z: float) -> float: return .02 + .17 * exp(-pow(x / .15, 4)) * smoothstep(-.32, -.15, z) + .012 * sin(z * 30 + x * 14), Vector3(0, 0, -.12), Vector3(), 34)
			paint(n, 9, Vector2(.9, 1.9), Color.WHITE, Vector3(0, .032, -.7))
			for i in 4:
				L(n, "chrome", .003, Vector3(.08 + i * .02, .034, .72), Vector3(.09 + i * .024, .034, .98))
			C(n, "brassy", .012, .06, Vector3(.1, .035, 1.1), Vector3(PI / 2, .3, 0)) # just out of reach
			R(n, "brassy", .025, .006, Vector3(.13, .035, 1.05), Vector3(PI / 2, 0, 0), 18)
			B(n, "brassy", Vector3(.03, .008, .02), Vector3(.09, .036, 1.14), Vector3(0, .3, 0))
		"holding":
			for s: int in [-1, 1]: # two who did not let go
				skel(n, Vector3(s * .17, .1, .05), Vector3(s * .1, .55, .02), [Vector3(s * .06, .69, .03), -s * .5, .35], Vector3(1, 0, 0), [[Vector3(s * .17 + .2, .36, .16) if s < 0 else Vector3(.33, .32, .1), Vector3(.03, .28, .3)], [Vector3(-.33, .32, .1) if s < 0 else Vector3(-.03, .36, .16), Vector3(-.03, .3, .3)]], [[Vector3(s * .17 + .14, .42, .34), Vector3(s * .17 + .12, .06, .52)], [Vector3(s * .17 - .1, .42, .34), Vector3(s * .17 - .1, .06, .52)]])
			sheet_(n, "medcloth", 1.15, .9, func(x: float, z: float) -> float: return .03 + .38 * exp(-pow((z - .02) / .3, 4)) * smoothstep(.62, .38, absf(x)) + .015 * sin(x * 19 + z * 8) * sin(z * 17), Vector3(0, 0, .3))
			R(n, "gilt", .012, .003, Vector3(.0, .3, .345), Vector3(0, .5, 0), 16)
			for i in 3:
				candle_(n, Vector3(-.5 + i * .5, .0, .85 + .06 * (i % 2)), .06 + .03 * i)
		"deskend":
			var w := Kit.wood(.13)
			B(n, w, Vector3(1.5, .05, .75), Vector3(0, .74, .15))
			for x: int in [-1, 1]:
				B(n, w, Vector3(.42, .68, .68), Vector3(x * .52, .37, .15))
				for i in 3:
					B(n, Kit.wood(.17), Vector3(.36, .19, .02), Vector3(x * .52, .15 + i * .22, -.2))
					O(n, "brassy", .014, Vector3(x * .52, .15 + i * .22, -.22), Vector3.ONE, 10)
			B(n, w, Vector3(.66, .5, .03), Vector3(0, .46, .46))
			chair(n, Vector3(0, 0, -.42), 0.0, "hide")
			sitter(n, Vector3(0, 0, -.4), 0.0, [Vector3(.05, .87, .36), .5, 1.1], [[Vector3(.3, .86, .22), Vector3(.12, .79, .48)], [Vector3(-.26, .84, .18), Vector3(-.3, .79, .5)]])
			for i in 26:
				B(n, "paper", Vector3(.21, .003, .29), Vector3(-.35 + .5 * sin(i * 2.4), .768 + i * .0025, .2 + .16 * cos(i * 1.9)), Vector3(0, i * .7, 0))
			B(n, "ink", Vector3(.3, .13, .28), Vector3(.45, .84, .2), Vector3(0, -.2, 0)) # a typewriter
			for i in 24:
				C(n, "ceramic", .009, .012, Vector3(.35 + (i % 8) * .027, .86 - (i / 8) * .012, .03 + (i / 8) * -.028), Vector3(), 8)
			C(n, "ink", .03, .36, Vector3(.27, .93, .25), Vector3(0, 0, -PI / 2))
			B(n, "paper", Vector3(.21, .24, .002), Vector3(.45, 1.02, .28), Vector3(-.2, 0, 0))
			for i in 9:
				B(n, "ink", Vector3(.17, .004, .001), Vector3(.45, 1.1 - i * .017, .264 + i * .0035), Vector3(-.2, 0, 0))
			V(n, "brassy", [[0, .08], [.02, .08], [.03, .012], [.3, .012]], Vector3(-.55, .765, .35))
			S(n, "cylgreen", [[-.06, 0], [.06, 0], [.04, .06], [-.04, .06]], .26, Vector3(-.5, 1.05, .33), Vector3(), .02)
			lamp(n, Color(.8, 1, .6), 1.4, 3.5, Vector3(-.45, 1.0, .3))
			V(n, glass(Color(.8, .4, .05), .6), [[0, .035], [.12, .035], [.15, .012], [.2, .012]], Vector3(-.15, .8, .38))
		"chess":
			C(n, Kit.wood(.18), .36, .03, Vector3(0, .72, 0), Vector3(), 40)
			V(n, Kit.wood(.15), [[0, .24], [.03, .24], [.07, .05], [.6, .04], [.72, .14]])
			for i in 64:
				B(n, "ivory" if (i / 8 + i) % 2 else "ink", Vector3(.052, .012, .052), Vector3(-.182 + (i % 8) * .052, .758, -.182 + (i / 8) * .052))
			for i in 19:
				var q := Vector3(-.182 + (i * 5 % 8) * .052, .765, -.182 + ((i * 3 + i / 8) % 8) * .052)
				var f := "ivory" if i % 2 else "ink"
				V(n, f, [[0, .017], [.006, .018], [.012, .009], [.03 + .012 * (i % 3), .007], [.034 + .012 * (i % 3), .012], [.045 + .012 * (i % 3), .008], [.05 + .012 * (i % 3), 0]], q, Vector3(), 12)
			chair(n, Vector3(0, 0, -.66))
			sitter(n, Vector3(0, 0, -.62), 0.0, [Vector3(0, 1.14, .07), 0.0, .3], [[Vector3(.25, .84, .18), Vector3(.05, 1.0, .2)], [Vector3(-.26, .84, .14), Vector3(-.1, .8, .42)]])
			chair(n, Vector3(.1, 0, .72), PI + .35) # his move, whoever he is
			C(n, "brassy", .05, .02, Vector3(.29, .77, .0), Vector3(PI / 2, .5, 0))
		"commandt":
			B(n, "olivedrab", Vector3(1.8, .05, 1.1), Vector3(0, .82, 0))
			for x: int in [-1, 1]:
				L(n, "olivedrab", .025, Vector3(x * .75, 0, -.45), Vector3(x * .75, .8, .45))
				L(n, "olivedrab", .025, Vector3(x * .75, 0, .45), Vector3(x * .75, .8, -.45))
			paint(n, 21, Vector2(1.5, .95), Color.WHITE, Vector3(0, .848, 0))
			for i in 9:
				var p := Vector3(-.6 + i * .15, .848, .3 * sin(i * 2.6))
				L(n, "steel", .002, p, p + Vector3(0, .07, 0))
				S(n, "medred" if i % 3 else "cylblue", [[0, .04], [.045, .055], [0, .07]], .002, p, Vector3(0, .5, 0), .0004)
			W(n, "medred", .004, [Vector3(-.5, .851, .25), Vector3(-.2, .851, .1), Vector3(.05, .851, .2), Vector3(.3, .851, -.05), Vector3(.62, .851, -.2)], 5, 40)
			for i in 2:
				L(n, "medred", .005, Vector3(.55 + i * .14, .852, -.27), Vector3(.69 - i * .14, .852, -.13))
			for i in 5: # small wooden soldiers. Most lie down
				var up := i == 0
				V(n, Kit.wood(.3), [[0, .02], [.006, .02], [.01, .01], [.04, .014], [.055, .008], [.06, .013], [.078, .01], [.082, 0]], Vector3(-.4 + i * .17, .851 if up else .866, -.25), Vector3(0 if up else PI / 2, i * 1.3, 0), 14)
			C(n, "ceramic", .035, .08, Vector3(-.78, .848, -.4))
			W(n, "brassy", .006, [Vector3(-.8, .85, .45), Vector3(-.72, .98, .42), Vector3(-.64, .85, .4)], 7, 14)
			B(n, "olivedrab", Vector3(.3, .22, .2), Vector3(.7, .96, .38), Vector3(0, -.3, 0))
			W(n, "ink", .003, [Vector3(.8, 1.05, .35), Vector3(.82, 1.4, .33), Vector3(.8, 1.7, .32)], 5, 12)
			V(n, "olivedrab", [[-.07, .2], [0, .15], [.05, .05], [.07, .02]], Vector3(0, 1.75, 0))
			O(n, "l_white", .05, Vector3(0, 1.7, 0))
			for x: int in [-1, 1]:
				L(n, "olivedrab", .016, Vector3(x * .88, .8, -.5), Vector3(x * .88, 1.95, -.5))
			L(n, "olivedrab", .016, Vector3(-.88, 1.95, -.5), Vector3(.88, 1.95, -.5))
			W(n, "ink", .006, [Vector3(0, 1.95, -.5), Vector3(0, 1.98, -.25), Vector3(0, 1.82, 0)], 6, 16)
			lamp(n, Color(1, .85, .6), 2.0, 4.5, Vector3(0, 1.6, 0))
		"interro":
			B(n, STEEL, Vector3(1.1, .04, .65), Vector3(0, .74, 0))
			for x: int in [-1, 1]:
				B(n, STEEL, Vector3(.05, .72, .5), Vector3(x * .48, .36, 0))
			var c := chair(n, Vector3(0, 0, -.68), 0.0, "graphite")
			for x: int in [-1, 1]:
				R(c, "satin", .035, .008, Vector3(x * .1, .72, -.24), Vector3(0, .3 * x, 0), 20)
			W(c, "satin", .005, [Vector3(-.07, .72, -.25), Vector3(0, .69, -.27), Vector3(.07, .72, -.25)], 6, 10)
			W(c, "strapping", .015, [Vector3(-.24, .5, .1), Vector3(-.2, .2, .22), Vector3(-.1, .03, .3), Vector3(.1, .03, .34)], 8, 20)
			chair(n, Vector3(.25, 0, .75), PI - .4, "graphite")
			B(n, "ink", Vector3(.26, .07, .2), Vector3(-.3, .8, .08), Vector3(0, .2, 0)) # tape running
			for x: int in [-1, 1]:
				var h := hub(n, ["spin", 1.8], Vector3(-.3 + x * .06, .84, .08))
				C(h, "satin", .045, .012, Vector3())
				for i in 3:
					B(h, "ink", Vector3(.012, .004, .03), Vector3(cos(i * 2.1) * .025, .013, sin(i * 2.1) * .025), Vector3(0, -i * 2.1, 0))
			post(n, "satin", Vector3(-.12, .76, .1), .1, .006)
			O(n, "ink", .02, Vector3(-.12, .87, .08))
			S(n, "canvas", [[-.15, 0], [.15, 0], [.15, .006], [-.15, .006]], .22, Vector3(.25, .765, .1), Vector3(0, .1, 0), .001)
			for i in 3:
				B(n, "paper", Vector3(.09, .003, .12), Vector3(.12 + i * .11, .775, .1), Vector3(0, .2 * sin(i * 3.0), 0))
			W(n, "ink", .008, [Vector3(0, 2.6, 0), Vector3(.02, 2.2, 0), Vector3(0, 1.92, 0)], 7, 14)
			var l := hub(n, ["swing", 1.0, .12], Vector3(0, 1.95, 0))
			V(l, "graphite", [[-.12, .22], [-.02, .1], [.03, .04], [.05, 0]])
			O(l, "l_white", .05, Vector3(0, -.08, 0))
			lamp(l, Color(1, .95, .8), 3, 5, Vector3(0, -.2, 0))
			paint(n, 22, Vector2(.4, .3), Color.WHITE, Vector3(.05, .765, -.2))
			for i in 2:
				O(n, "tooth", .008, Vector3(.1 + i * .04, .772, -.17), Vector3(1, .8, 1.3), 8)
		"shrine":
			for i in 3:
				B(n, Kit.wood(.15), Vector3(1.4 - i * .4, .22, .75 - i * .2), Vector3(0, .11 + i * .22, -.1 - i * .1))
				sheet_(n, "crimson", .4 - i * .06, .9 - i * .22, func(x: float, z: float) -> float: return .228 + i * .22 - maxf(0, z - (.375 - i * .1)) * 1.8, Vector3(0, 0, -.1 - i * .1), Vector3(), 20)
			for i in 9: # everybody they lost
				var j := i % 3
				var y := i / 3
				var h := Node3D.new()
				h.position = Vector3((-.48 + j * .48) * (1 - y * .27), .32 + y * .22, .12 - y * .2)
				h.rotation = Vector3(-.2, .1 * sin(i * 3.0), 0)
				n.add_child(h)
				B(h, "brassy" if i % 2 else "ink", Vector3(.15, .19, .014), Vector3())
				B(h, "paper", Vector3(.115, .15, .004), Vector3(0, 0, .008))
				if i != 5:
					O(h, K(Color(.32, .24, .2)), .027, Vector3(0, .02, .011), Vector3(1, 1.25, .12), 14)
					S(h, K([Color(.1, .12, .2), Color(.25, .08, .06), Color(.1, .15, .08)][i % 3]), [[-.05, -.07], [.05, -.07], [.03, -.02], [-.03, -.02]], .004, Vector3(0, 0, .011), Vector3(0, PI / 2, 0), .001)
				else:
					L(h, "ink", .006, Vector3(-.05, -.07, .012), Vector3(.05, .07, .012))
			for i in 14:
				candle_(n, Vector3(-.62 + i * .095, .0 if i % 3 == 0 else .22, .5 if i % 3 == 0 else .2), .05 + .035 * (i % 4))
			skull(n, Vector3(0, .78, -.3), 0.0, 0.0, 1.0)
			for i in 9:
				O(n, K(Color(.5, .3, .05)), .025, Vector3(.13 * cos(i * .7), .86 + .015 * sin(i * 2.0), -.3 + .11 * sin(i * .7)), Vector3(1, .6, 1), 10)
			lamp(n, Color(1, .55, .2), 2.2, 5, Vector3(0, .9, .4))
			W(n, "brassy", .008, [Vector3(-.3, .68, -.15), Vector3(-.2, .6, .02), Vector3(-.05, .47, .1), Vector3(.12, .46, .12)], 6, 30)
		"bagpile":
			for i in 6:
				var y := .0 if i < 3 else .24 if i < 5 else .46
				var x := (-.62 + (i % 3) * .62) if i < 3 else (-.3 + (i - 3) * .6) if i < 5 else .05
				var h := Node3D.new()
				h.position = Vector3(x, y, .06 * sin(i * 2.4))
				h.rotation = Vector3(.04 * sin(i), .13 * sin(i * 1.7) + (PI if i % 2 else 0.0), 0)
				n.add_child(h)
				Smith.on(h, Forge.grid(44, 34, func(u: float, v: float) -> Vector3:
					var z := cos(u * PI) * -.98
					var e := pow(maxf(0, sin(u * PI)), .35)
					var a := v * TAU
					var top := .06 + lying(cos(a) * .28, z)
					return Vector3(cos(a) * .3 * e, .06 + (sin(a) * (top if sin(a) > 0 else .055)) * e + .004 * sin(z * 40 + a * 5), -z * 1.0)), fin(K([Color(.025, .026, .03), Color(.06, .065, .05), Color(.03, .03, .033)][i % 3], .28)))
				W(h, "satin", .006, [Vector3(.0, .2, -.7), Vector3(.03, .29, -.33), Vector3(.0, .22, .1), Vector3(-.02, .2, .6)], 6, 34)
				B(h, "paper", Vector3(.06, .003, .09), Vector3(.17, .2, .0), Vector3(0, .4, -.5))
			paint(n, 22, Vector2(1.7, 1.5), Color.WHITE, Vector3(.1, .033, .4))
			for i in 2:
				W(n, "strapping", .014, [Vector3(-.9, .1, -.3 + i * .6), Vector3(-.4, .5, -.3 + i * .6), Vector3(.05, .73, -.3 + i * .6), Vector3(.5, .5, -.3 + i * .6), Vector3(.93, .1, -.3 + i * .6)], 7, 34)
		"decontent":
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					L(n, "satin", .02, Vector3(x * .95, 0, z * .95), Vector3(x * .95, 1.95, z * .95))
				W(n, "satin", .018, [Vector3(x * .95, 1.95, -.95), Vector3(x * .95, 1.95, .95)], 8, 6)
			for z: int in [-1, 1]:
				W(n, "satin", .018, [Vector3(-.95, 1.95, z * .95), Vector3(0, 2.35, z * .95), Vector3(.95, 1.95, z * .95)], 8, 12)
			var film := glass(Color(.75, .85, .8), .3)
			for x: int in [-1, 1]:
				B(n, film, Vector3(.012, 1.9, 1.9), Vector3(x * .95, 1.0, 0))
				B(n, film, Vector3(1.04, .012, 1.92), Vector3(x * .475, 2.15, 0), Vector3(0, 0, -x * .4))
			B(n, film, Vector3(1.9, 1.9, .012), Vector3(0, 1.0, -.95))
			for i in 7: # the way in: strips, some torn off
				if i in [2, 5]:
					continue
				B(n, film, Vector3(.25, 1.85 if i != 3 else 1.1, .008), Vector3(-.8 + i * .27, 1.02 if i != 3 else 1.4, .95 + .01 * (i % 2)), Vector3(.03 * sin(i * 2.0), .1 * sin(i * 3.0), 0))
			B(n, "hazard", Vector3(1.94, .16, .02), Vector3(0, 2.0, .97))
			T(n, "QUARANTINE", .11, "ink", Vector3(0, 1.955, .985))
			paint(n, 6, Vector2(.7, .7), Color(.85, .4, .02), Vector3(0, 1.2, -.94), true)
			S(n, "scrub", [[-.85, 0], [.5, 0], [.5, .1], [-.85, .1]], .62, Vector3(-.25, .42, -.05), Vector3(), .03)
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					L(n, "satin", .014, Vector3(-.25 + x * .27, 0, -.2 + z * .55), Vector3(-.25 + x * .27, .42, -.2 + z * .55))
			sheet_(n, "teal", .8, .7, func(x: float, z: float) -> float: return .535 + .03 * sin(x * 13 + z * 5) * sin(z * 9) - maxf(0, absf(x) - .3) * 2, Vector3(-.25, 0, .1), Vector3(), 30)
			paint(n, 22, Vector2(.5, .8), Color.WHITE, Vector3(-.25, .575, -.45))
			B(n, "ceramic", Vector3(.34, .5, .3), Vector3(.6, .25, -.62))
			W(n, "ivclear", func(t: float) -> float: return .05 + .005 * sin(t * 160), [Vector3(.6, .5, -.62), Vector3(.62, .9, -.7), Vector3(.8, 1.2, -.8), Vector3(.95, 1.25, -.8)], 12, 90)
			lamp(n, Color(.7, 1, .8), 1.6, 4, Vector3(0, 1.9, 0))
		"checkpt":
			B(n, "scrub", Vector3(1.3, .9, 1.3), Vector3(0, .5, 0))
			B(n, "hazard", Vector3(1.34, .16, 1.34), Vector3(0, .3, 0))
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					B(n, "scrub", Vector3(.08, 1.3, .08), Vector3(x * .61, 1.55, z * .61))
				pane(n, Color(.5, .75, .7), .25, Vector3(.012, 1.1, 1.14), Vector3(x * .62, 1.52, 0))
			pane(n, Color(.5, .75, .7), .25, Vector3(1.14, 1.1, .012), Vector3(0, 1.52, -.62))
			pane(n, Color(.5, .75, .7), .25, Vector3(1.14, .7, .012), Vector3(0, 1.75, .62))
			B(n, "satin", Vector3(.9, .03, .3), Vector3(0, 1.02, .66))
			S(n, "ink", [[-.8, 0], [.85, 0], [.8, .1], [-.75, .1]], 1.6, Vector3(0, 2.18, 0), Vector3(), .02)
			T(n, "PASSES", .13, "paper", Vector3(0, 2.2, .81))
			for i in 3:
				L(n, "chrome", .003, Vector3(.1, 1.5, .628), Vector3(.1 + .3 * cos(i * 2.0), 1.5 + .28 * sin(i * 2.0), .628)) # a hole in the glass, and lines out of it
				L(n, "chrome", .003, Vector3(.1, 1.5, .628), Vector3(.1 - .22 * cos(i * 2.0 + .7), 1.5 - .24 * sin(i * 2.0 + .7), .628))
			C(n, "ink", .022, .004, Vector3(.1, 1.5, .626), Vector3(PI / 2, 0, 0))
			paint(n, 20, Vector2(.7, .7), Color.WHITE, Vector3(-.1, 1.5, -.61), true)
			B(n, "ink", Vector3(.3, .05, .2), Vector3(-.3, 1.0, .3))
			W(n, "ink", .014, [Vector3(-.3, 1.05, .4), Vector3(-.3, 1.25, .45), Vector3(-.28, 1.32, .48)], 8, 12)
			B(n, "scrub", Vector3(.6, .85, .03), Vector3(0, .5, -.665))
			O(n, "satin", .025, Vector3(.22, .55, -.69))
			var h := hub(n, ["spin", 3.0], Vector3(0, 2.32, 0))
			B(h, "l_orange", Vector3(.02, .09, .1), Vector3(.03, .05, 0))
			C(n, glass(Color(1, .4, .05), .4), .07, .12, Vector3(0, 2.3, 0))
			lamp(h, Color(1, .45, .1), 1.6, 5, Vector3(.3, .1, 0))
		"monitors":
			for j in 3:
				for i in 3:
					var p := Vector3(-.62 + i * .62, .98 + j * .48, -.1 + .05 * absi(i - 1))
					var h := Node3D.new()
					h.position = p
					h.rotation.y = -.25 * (i - 1)
					n.add_child(h)
					S(h, "ink", [[-.34, -.14], [-.02, -.21], [.03, -.21], [.03, .21], [-.02, .21], [-.34, .14]], .56, Vector3(), Vector3(), .02)
					screen(h, [2, 6, 1, 0, 8, 2, 3, 2, 4][j * 3 + i], Vector2(.46, .33), [Color(.7, .75, .8), Color(.4, 1, .6), Color(.4, .8, 1)][(i + j) % 3], Vector3(0, 0, .036))
					for k in 4:
						B(h, "graphite", Vector3(.3, .008, .008), Vector3(0, -.06 + k * .04, -.345))
			for x: float in [-.95, .95]:
				B(n, "slate", Vector3(.05, 2.2, .3), Vector3(x, 1.1, -.2))
			for j in 4:
				B(n, "slate", Vector3(1.9, .025, .4), Vector3(0, .755 + j * .48, -.2))
			B(n, "slate", Vector3(1.9, .05, .8), Vector3(0, .72, .2))
			B(n, "graphite", Vector3(.6, .03, .2), Vector3(-.1, .76, .4), Vector3(.06, 0, 0))
			for i in 30:
				B(n, "ink" if i != 17 else "l_red", Vector3(.035, .012, .03), Vector3(-.35 + (i % 10) * .052, .782, .35 + (i / 10) * .042))
			for x: float in [-.7, .7]:
				B(n, "slate", Vector3(.05, .7, .7), Vector3(x, .35, .2))
			for i in 4:
				V(n, "paper", [[0, .03], [.1, .042], [.102, .038], [.01, .028]], Vector3(.5 + .09 * (i % 2), .745, .3 + .09 * (i / 2)) if i < 3 else Vector3(.62, .79, .5), Vector3() if i < 3 else Vector3(PI / 2, .5, 0))
			for i in 5:
				W(n, "ink", .012, [Vector3(-.7 + i * .3, 2.1, -.4), Vector3(-.6 + i * .25, 1.4, -.48), Vector3(-.5 + i * .2, .6, -.45), Vector3(-.3 + i * .12, .05, -.4)], 7, 26)
			lamp(n, Color(.5, .8, 1), 1.5, 4, Vector3(0, 1.4, .8))
		"burnbar":
			V(n, "rust", [[0, .28], [.02, .29], [.28, .29], [.3, .305], [.32, .29], [.58, .29], [.6, .305], [.62, .29], [.87, .29], [.89, .3], [.9, .28], [.8, .27]], Vector3(), Vector3(), 40)
			for i in 14:
				C(n, "ink", .022, .02, Vector3(cos(i * TAU / 14) * .275, .15 + .12 * (i % 2), sin(i * TAU / 14) * .275), Vector3(PI / 2, PI / 2 - i * TAU / 14, 0), 12)
			C(n, "l_orange", .25, .02, Vector3(0, .74, 0))
			for i in 6:
				L(n, "soot", .025, Vector3(cos(i * 2.4) * .1, .7, sin(i * 2.4) * .1), Vector3(cos(i * 2.4 + 1) * .27, 1.02 + .04 * i, sin(i * 2.4 + 1) * .27))
			for i in 9:
				B(n, "paper" if i % 3 else "canvas", Vector3(.15, .003, .2), Vector3(cos(i * 2.4) * (.45 + .02 * i), .006 + i * .001, sin(i * 2.4) * (.42 + .02 * i)), Vector3(0, i, 0))
			book(n, Color(.05, .1, .2), Vector3(.12, .88, .1), Vector3(.5, .4, .3))
			fire(n, Vector3(0, .8, 0), 1.0)
		"kidsden":
			for a: int in 4: # blankets over chairs, with lights
				chair(n, Vector3([-.75, .75, .75, -.75][a], 0, [-.6, -.6, .6, .6][a]), [0.0, 0.0, PI, PI][a])
			sheet_(n, K(Color(.28, .12, .2), .95), 1.9, 1.75, func(x: float, z: float) -> float: return .93 - .18 * exp(-(pow(x / .5, 2) + pow(z / .45, 2))) * cos(x * 2) - maxf(0, absf(x) - .78) * 2.4 - maxf(0, -z - .7) * 3.0 + .012 * sin(x * 14 + z * 11), Vector3(), Vector3(), 60)
			for i in 15:
				var x := -.8 + i * .114
				var p := Vector3(x, .87 + .04 * sin(i * 1.3), .78 + .02 * cos(i * 2.0))
				O(n, ["l_amber", "l_pink", "l_cyan", "l_green"][i % 4], .02, p, Vector3(1, 1.3, 1), 10)
			W(n, "ink", .005, range(15).map(func(i: int) -> Vector3: return Vector3(-.8 + i * .114, .9 + .04 * sin(i * 1.3), .78 + .02 * cos(i * 2.0))), 5, 60)
			lamp(n, Color(1, .6, .4), 1.6, 3.2, Vector3(0, .6, .5))
			for i in 3:
				M(n, ["cylblue", "hazard", "teal"][i], .22, Vector3(-.4 + i * .4, .12, -.2 + .1 * (i % 2)), Vector3(1.1, .5, .8), .2, i, 28)
			M(n, "tin", .1, Vector3(.2, .2, .25), Vector3(1, 1.1, .8), .25, 4, 24)
			M(n, "tin", .07, Vector3(.2, .35, .26), Vector3(1, .95, .9), .2, 5, 22)
			for x: int in [-1, 1]:
				M(n, "tin", .026, Vector3(.2 + x * .055, .41, .25), Vector3(1, 1, .6), .2, 5, 12)
				O(n, "ink", .009, Vector3(.2 + x * .025, .365, .322), Vector3.ONE, 8)
			S(n, "paper", [[-.13, 0], [.13, 0], [.13, .004], [-.13, .004]], .35, Vector3(-.3, .83, .84), Vector3(1.4, 0, .05), .001)
			T(n, "NO MONSTERS", .042, "medred", Vector3(-.3, .82, .855), Vector3(-.15, 0, .05))
			B(n, "ink", Vector3(.05, .05, .18), Vector3(-.15, .03, .6), Vector3(0, .6, 0))
			C(n, "l_white", .032, .01, Vector3(-.1, .03, .68), Vector3(PI / 2, .6, 0))
		"teaparty":
			C(n, "ceramic", .38, .025, Vector3(0, .4, 0), Vector3(), 34)
			V(n, "ceramic", [[0, .2], [.03, .2], [.06, .035], [.4, .035]])
			for i in 4:
				var a := i * PI / 2 + PI / 4
				var u := Vector3(sin(a), 0, cos(a))
				V(n, "ceramic", [[0, .035], [.005, .05], [.008, 0]], u * .24 + Vector3(0, .425, 0), Vector3(), 18)
				V(n, "ceramic", [[0, .018], [.035, .03], [.037, .026], [.008, .015]], u * .24 + Vector3(0, .432, 0), Vector3(), 18)
				var h := Node3D.new()
				h.position = u * .62
				h.rotation.y = a + PI
				n.add_child(h)
				B(h, Kit.wood(.25), Vector3(.24, .02, .24), Vector3(0, .24, 0))
				B(h, Kit.wood(.25), Vector3(.24, .26, .02), Vector3(0, .37, -.12))
				for x: int in [-1, 1]:
					for z: int in [-1, 1]:
						B(h, Kit.wood(.25), Vector3(.02, .24, .02), Vector3(x * .1, .12, z * .1))
				if i == 0: # a rabbit
					M(h, "ceramic", .09, Vector3(0, .34, 0), Vector3(.9, 1.1, .8), .1, 2, 24)
					M(h, "ceramic", .07, Vector3(0, .49, .02), Vector3(.95, 1, 1), .1, 3, 22)
					for x: int in [-1, 1]:
						W(h, "ceramic", .016, [Vector3(x * .03, .54, .01), Vector3(x * .05, .64, 0), Vector3(x * .1, .69 if x < 0 else .6, .03)], 8, 14)
						O(h, "ink", .009, Vector3(x * .027, .5, .085), Vector3.ONE, 8)
				elif i == 1: # a doll with one eye
					M(h, "crimson", .1, Vector3(0, .32, 0), Vector3(1, 1, .9), .15, 2, 26)
					O(h, "belly", .065, Vector3(0, .48, .01))
					for k in 9:
						W(h, "hazard", .01, [Vector3(cos(k * .7) * .05, .53, -.02 + .03 * sin(k * .7)), Vector3(cos(k * .7) * .075, .47, -.03 + .04 * sin(k * .7)), Vector3(cos(k * .7) * .07, .38, -.04 + .03 * sin(k * .7))], 6, 10)
					O(h, "ink", .013, Vector3(.024, .49, .067), Vector3.ONE, 10)
					O(h, K(Color(.005, .003, .003)), .017, Vector3(-.024, .49, .06), Vector3(1, 1, .5), 10)
				elif i == 2: # and a guest who was asked to stay
					skull(h, Vector3(0, .37, .02), 0.0, 0.0, .9)
					V(h, "paper", [[0, .05], [.15, .003], [.155, 0]], Vector3(0, .49, 0), Vector3(-.1, 0, .1))
				else: # nobody yet
					B(h, "paper", Vector3(.1, .06, .003), Vector3(0, .28, .05), Vector3(-.3, 0, 0))
					T(h, "YOU", .04, "medred", Vector3(0, .265, .058), Vector3(-.3, 0, 0))
			V(n, "ceramic", [[0, .04], [.02, .06], [.07, .06], [.1, .03], [.105, .035], [.12, .012], [.13, 0]], Vector3(0, .425, 0))
			W(n, "ceramic", .01, [Vector3(.055, .46, 0), Vector3(.09, .48, 0), Vector3(.115, .53, 0)], 8, 10)
			R(n, "ceramic", .03, .006, Vector3(-.075, .48, 0))
		"suits":
			for x: int in [-1, 1]:
				L(n, "satin", .02, Vector3(x * .85, 0, -.3), Vector3(x * .85, 1.95, 0))
				L(n, "satin", .02, Vector3(x * .85, 0, .3), Vector3(x * .85, 1.95, 0))
			L(n, "satin", .02, Vector3(-.9, 1.95, 0), Vector3(.9, 1.95, 0))
			for i in 4:
				if i == 2:
					W(n, "satin", .008, [Vector3(.2, 1.97, 0), Vector3(.2, 1.88, 0), Vector3(.05, 1.8, 0), Vector3(.35, 1.8, 0), Vector3(.2, 1.88, 0)], 7, 24)
					continue
				var h := hub(n, ["swing", .5 + .1 * i, .03], Vector3(-.6 + i * .4, 1.95, 0), Vector3(0, .5 + .2 * i, 0))
				var f: Variant = K([Color(.75, .55, .05), Color(.7, .72, .7), Color(), Color(.75, .55, .05)][i], .45)
				Smith.on(h, Forge.grid(46, 44, func(u: float, v: float) -> Vector3:
					var a := v * TAU
					var y := -.12 - u * .72
					var w := lerpf(.1, .22, smoothstep(0, .14, u)) - .03 * smoothstep(.3, .6, u) + .03 * smoothstep(.75, 1, u)
					return Vector3(cos(a) * (w + .008 * sin(a * 7 + u * 9)), y, -sin(a) * (.11 + .01 * sin(a * 5 - u * 14)))), fin(f))
				for x: int in [-1, 1]:
					W(h, f, func(t: float) -> float: return .068 - .012 * t + .006 * sin(t * 22), [Vector3(x * .18, -.26, 0), Vector3(x * .27, -.5, .03), Vector3(x * .26, -.78, .05)], 14, 34)
					M(h, "ink", .05, Vector3(x * .26, -.86, .05), Vector3(.8, 1.4, .6), .3, i, 18)
					W(h, f, func(t: float) -> float: return .1 - .025 * t + .006 * sin(t * 26), [Vector3(x * .1, -.8, 0), Vector3(x * .12, -1.2, .02), Vector3(x * .11, -1.62, 0)], 14, 40)
					S(h, "ink", [[-.08, 0], [.17, 0], [.15, .07], [.0, .15], [-.08, .16]], .11, Vector3(x * .11, -1.83, 0), Vector3(), .02)
				M(h, f, .15, Vector3(0, -.05, 0), Vector3(.95, 1.1, .95), .08, i, 34)
				S(h, glass(Color(.1, .2, .2), .7), [[.0, -.06], [.05, -.05], [.05, .06], [0, .07]], .19, Vector3(0, -.04, .1), Vector3(), .02)
				C(h, "ink", .035, .05, Vector3(0, -.15, .13), Vector3(PI / 2, 0, 0))
				if i == 3:
					for k in 4:
						L(h, K(Color(.01, .01, .01)), .009, Vector3(-.12 + k * .05, -.32, .12), Vector3(-.05 + k * .05, -.62, .115))
			paint(n, 22, Vector2(.7, .5), Color.WHITE, Vector3(.6, .033, .15))
		"openpod":
			C(n, "slate", .62, .2, Vector3(), Vector3(), 44)
			C(n, "hazard", .63, .04, Vector3(0, .1, 0), Vector3(), 44)
			C(n, "slate", .6, .3, Vector3(0, 2.05, 0), Vector3(), 44)
			for i in 26: # what is left of the glass
				var a := i * TAU / 26
				var h := .2 + .25 * absf(sin(i * 2.7)) + .5 * float(i % 9 == 0)
				if i in [5, 6, 7, 8]:
					h *= .3
				S(n, glass(Color(.4, .9, .7), .3), [[-.065, 0], [.065, 0], [.03, h], [-.04, h * .7]], .012, Vector3(sin(a) * .54, .2, cos(a) * .54), Vector3(0, a + PI / 2, 0), .002)
				if i % 3 == 0:
					S(n, glass(Color(.4, .9, .7), .3), [[-.06, 0], [.06, 0], [.0, -.2 - .12 * absf(sin(i * 1.3))]], .012, Vector3(sin(a) * .54, 2.05, cos(a) * .54), Vector3(0, a + PI / 2, 0), .002)
				S(n, glass(Color(.4, .9, .7), .3), [[-.05, 0], [.05, .01], [.01, .08]], .008, Vector3(.4 * sin(i * 2.4), .012, .8 + .35 * cos(i * 1.9)), Vector3(PI / 2, i, 0), .001)
			for i in 6:
				W(n, "ivclear" if i % 2 else "gut", .016, [Vector3(cos(i) * .3, 2.05, sin(i) * .3), Vector3(cos(i) * .28, 1.6, sin(i) * .28), Vector3(cos(i + .4) * .35, 1.2 - .08 * i, sin(i + .4) * .3), Vector3(cos(i + .8) * .3, 1.1 - .1 * i, sin(i + .8) * .36)], 8, 26)
			for x: int in [-1, 1]:
				B(n, "slate", Vector3(.08, 1.9, .1), Vector3(x * .6, 1.1, -.1))
			paint(n, 22, Vector2(1.6, 1.7), Color(.1, .3, .1), Vector3(0, .033, .9))
			paint(n, 9, Vector2(.8, 1.6), Color.WHITE, Vector3(.1, .035, 1.4))
			C(n, K(Color(.05, .2, .1), .1), .52, .01, Vector3(0, .2, 0), Vector3(), 34)
			var l := hub(n, ["blink", 2.4, .0], Vector3(0, 2.38, 0))
			O(l, "l_red", .06, Vector3())
			lamp(l, Color(1, .1, .05), 2.0, 5, Vector3(0, .1, .2))
			T(n, "SUBJECT 9", .09, "stencil", Vector3(0, 2.15, .605))
			B(n, "slate", Vector3(.9, 1.9, .06), Vector3(0, 1.1, -.55))
			rear(n, -.58, 1.1, .8, 1.6, "slate", 8)
		"projector":
			for i in 3:
				L(n, Kit.wood(.2), .02, Vector3(0, .95, 0), Vector3(cos(i * 2.1 + .5) * .38, 0, sin(i * 2.1 + .5) * .38))
			B(n, "ink", Vector3(.34, .03, .4), Vector3(0, .96, 0))
			B(n, "graphite", Vector3(.2, .3, .36), Vector3(0, 1.13, 0))
			V(n, "satin", [[0, .05], [.1, .045], [.12, .055], [.14, .05]], Vector3(0, 1.17, .18), Vector3(PI / 2, 0, 0))
			C(n, "l_white", .04, .01, Vector3(0, 1.17, .315), Vector3(PI / 2, 0, 0))
			for s: int in [-1, 1]:
				L(n, "graphite", .014, Vector3(.1, 1.25, s * .12), Vector3(.12, 1.48, s * .2))
				var h := hub(n, ["spinx", 2.2], Vector3(.13, 1.5, s * .2))
				for y: int in [-1, 1]:
					C(h, "satin", .17, .004, Vector3(.013 * y, 0, 0), Vector3(0, 0, -PI / 2), 36)
				C(h, "ink", .15 if s > 0 else .08, .02, Vector3(-.01, 0, 0), Vector3(0, 0, -PI / 2), 34)
				for k in 3:
					C(h, "ink", .035, .03, Vector3(-.015, cos(k * 2.1) * .1, sin(k * 2.1) * .1), Vector3(0, 0, -PI / 2), 14)
			for i in 5:
				B(n, "ink", Vector3(.21, .008, .2), Vector3(0, 1.05 + i * .035, -.06))
			W(n, "ink", .006, [Vector3(.13, 1.34, -.2), Vector3(.12, 1.15, -.1), Vector3(.12, 1.12, .1), Vector3(.13, 1.36, .2)], 5, 20)
			var beam := glass(Color(1, .95, .8), .06) # the picture falls on whatever is in front
			V(n, beam, [[0, .04], [1.5, .42]], Vector3(0, 1.17, .33), Vector3(PI / 2, 0, 0), 30)
			var fl := hub(n, ["blink", 9.0, .3], Vector3(0, 1.17, .5))
			lamp(fl, Color(.9, .95, 1), 1.0, 5, Vector3(0, 0, .8))
			lamp(n, Color(.9, .95, 1), 1.6, 5, Vector3(0, 1.17, 1.2))
			for i in 3:
				C(n, "tin", .15, .03, Vector3(-.35 + .03 * i, .0 + i * .032, -.3), Vector3(0, i, 0), 30)
		"beartrap":
			B(n, "rust", Vector3(.5, .02, .05), Vector3(0, .02, 0))
			C(n, "rust", .1, .015, Vector3(0, .035, 0), Vector3(), 24)
			for s: int in [-1, 1]:
				W(n, "rust", .016, [Vector3(-.26, .04, 0), Vector3(-.24, .06, s * .16), Vector3(0, .07, s * .27), Vector3(.24, .06, s * .16), Vector3(.26, .04, 0)], 9, 34)
				for i in 9:
					var a := .35 + i * (PI - .7) / 8
					V(n, "rust", [[0, .016], [.085, .002], [.087, 0]], Vector3(cos(a) * .25, .065, s * sin(a) * .25), Vector3(0, 0, 0), 9)
				W(n, "steel", .014, [Vector3(s * .25, .03, 0), Vector3(s * .36, .05, .05), Vector3(s * .4, .02, 0), Vector3(s * .36, .05, -.05), Vector3(s * .25, .03, 0)], 8, 24)
			for i in 11:
				R(n, "rust", .022, .006, Vector3(.4 + i * .035, .02, .06 * sin(i * .7)), Vector3(PI / 2 if i % 2 else 0.3, 0, .3), 14)
			paint(n, 22, Vector2(.5, .45), Color.WHITE, Vector3(-.05, .031, 0))
			bone(n, Vector3(.02, .05, -.03), Vector3(-.1, .3, -.12), .016) # it has caught something before
			for i in 4:
				L(n, "bone", .006, Vector3(.03, .05, -.02), Vector3(.05 + i * .02, .045, .08))
		"tickbomb":
			B(n, "olivedrab", Vector3(.5, .22, .36), Vector3(0, .11, 0))
			for i in 7:
				C(n, "medred", .035, .36, Vector3(-.19 + i * .063, .255, -.18), Vector3(PI / 2, 0, 0), 18)
				C(n, "paper", .036, .03, Vector3(-.19 + i * .063, .255, -.02), Vector3(PI / 2, 0, 0), 18)
			for z: float in [-.1, .1]:
				B(n, "ink", Vector3(.48, .075, .03), Vector3(0, .26, z))
			B(n, "ink", Vector3(.2, .1, .12), Vector3(0, .34, 0))
			var h := hub(n, ["blink", 1.0, .0])
			T(h, "0:41", .055, "l_red", Vector3(0, .32, .063))
			T(n, "0:42", .001, "l_red", Vector3(0, .32, .03))
			lamp(h, Color(1, .08, .04), 1.0, 2.5, Vector3(0, .45, .2))
			for i in 5:
				W(n, ["medred", "cylblue", "hazard", "cylgreen", "paper"][i], .006, [Vector3(-.08 + i * .04, .38, -.04), Vector3(-.12 + i * .07, .47, -.1), Vector3(-.19 + i * .1, .4, -.18), Vector3(-.19 + i * .095, .26, -.19)], 7, 22)
			for x: int in [-1, 1]:
				C(n, "gun", .05, .02, Vector3(x * .2, .0, .32), Vector3(), 20)
			L(n, "steel", .0025, Vector3(-.95, .12, .3), Vector3(.95, .12, .3)) # and a wire
			for x: int in [-1, 1]:
				L(n, "steel", .01, Vector3(x * .95, 0, .3), Vector3(x * .95, .17, .3))
			B(n, "satin", Vector3(.02, .1, .02), Vector3(.3, .03, .2), Vector3(PI / 2, .5, 0))
		"supply":
			B(n, "olivedrab", Vector3(1.0, .7, .8), Vector3(0, .42, 0), Vector3(.05, .2, .09))
			for x: int in [-1, 1]:
				B(n, Kit.wood(.25), Vector3(1.05, .1, .1), Vector3(0, .05, x * .3), Vector3(0, .2, 0))
				B(n, "strapping", Vector3(.05, .74, .84), Vector3(x * .3, .42, -x * .06), Vector3(.05, .2, .09))
			T(n, "NOT FOR US", .08, "stencil", Vector3(.09, .5, .42), Vector3(-.05, .2, .09))
			# the parachute, come down over it and off to one side
			var chute := func(x: float, z: float) -> float: return .02 + .62 * exp(-(pow((x + .55) / .42, 4) + pow((z - .1) / .5, 4))) + .09 * absf(sin(atan2(z, x) * 5 + 1)) * smoothstep(.1, .8, Vector2(x, z).length()) * smoothstep(1.3, .9, Vector2(x, z).length()) + .02 * sin(x * 17 + z * 9)
			for flip in 2: # round, with a scalloped hem
				Smith.on(n, Forge.grid(50, 110, func(u: float, v: float) -> Vector3:
					var a := (v if flip else 1 - v) * TAU
					var r := u * (1.12 + .05 * absf(sin(a * 6)))
					var q := Vector2(cos(a) * r * 1.1, sin(a) * r * .9)
					return Vector3(q.x, chute.call(q.x, q.y) - .01 * flip, q.y)), fin(K(Color(.62, .56, .45), .9)), Vector3(.55, .02, -.45), Vector3(0, .2, 0))
			for i in 9:
				W(n, "paper", .005, [Vector3(-.35 + i * .06, .82, .3), Vector3(-.5 + i * .13, .5, .62), Vector3(-.7 + i * .2, .02, .8 + .08 * sin(i * 2.0)), Vector3(-.2 + i * .15, .05, -.1)], 5, 26)
			C(n, "flare", .02, .26, Vector3(-.75, .02, .45), Vector3(PI / 2, .7, 0), 14)
			O(n, "l_red", .03, Vector3(-.57, .035, .665))
			lamp(n, Color(1, .15, .08), 2.0, 5, Vector3(-.55, .3, .7))
		"crashdrone":
			for i in 4:
				var a := i * PI / 2 + PI / 4
				var h := Node3D.new()
				h.position = Vector3(0, .3, 0)
				h.rotation = Vector3(.3, .4, .22)
				n.add_child(h)
				var u := Vector3(cos(a), 0, sin(a))
				L(h, "polymer", .025, u * .12, u * (.55 if i != 2 else .3))
				if i != 2:
					C(h, "satin", .045, .07, u * .55)
					var r: Node3D = hub(h, ["shake", 21.0, .004], u * .55 + Vector3(0, .08, 0)) if i else hub(h, ["spin", 14.0], u * .55 + Vector3(0, .08, 0))
					for s: int in [-1, 1]:
						if i == 3 and s > 0:
							continue
						S(r, "ink", [[-.02, 0], [.02, 0], [.014, .004], [-.016, .004]], .26, Vector3(s * .13, 0, 0), Vector3(.2 * s, 0, 0), .001)
				if i == 0:
					S(h, "slate", [[-.2, -.05], [.22, -.04], [.18, .06], [.02, .09], [-.2, .06]], .24, Vector3(), Vector3(), .02)
					O(h, "ink", .06, Vector3(0, -.08, .14))
					C(h, "l_red", .025, .01, Vector3(0, -.09, .195), Vector3(PI / 2, 0, 0))
					for k in 3:
						W(h, ["medred", "hazard", "cylblue"][k], .006, [Vector3(.05 - k * .04, .08, -.1), Vector3(.1 - k * .05, .2, -.16), Vector3(.02 + k * .06, .16, -.26)], 6, 14)
			for i in 9:
				M(n, K(Color(.1, .09, .08)), .07, Vector3(cos(i * .7) * .5, .02, sin(i * .7) * .45), Vector3(1.4, .5, 1), .6, i, 16)
			S(n, "ink", [[-.02, 0], [.02, 0], [.014, .004], [-.016, .004]], .26, Vector3(.7, .015, .35), Vector3(0, .8, 0), .001)
			var f := hub(n, ["blink", 7.0, .4], Vector3(.1, .42, -.1))
			lamp(f, Color(.5, .7, 1), 1.6, 3, Vector3())
			O(f, "l_blue", .015, Vector3(), Vector3.ONE, 8)
		"vaultd":
			B(n, "cast", Vector3(2.0, 2.4, .3), Vector3(0, 1.2, -.25))
			C(n, K(Color(.004, .004, .005)), .82, .02, Vector3(0, 1.2, -.11), Vector3(PI / 2, 0, 0), 56)
			R(n, "satin", .86, .06, Vector3(0, 1.2, -.1), Vector3(), 60)
			for i in 12:
				C(n, "brassy", .035, .05, Vector3(cos(i * TAU / 12) * .94, 1.2 + sin(i * TAU / 12) * .94, -.11), Vector3(PI / 2, 0, 0), 14)
			var h := Node3D.new()
			h.position = Vector3(-.95, 1.2, -.05)
			h.rotation.y = -1.15
			n.add_child(h)
			V(h, "satin", [[0, .8], [.06, .82], [.1, .82], [.14, .74], [.2, .7], [.24, .35], [.26, 0]], Vector3(.86, 0, 0), Vector3(PI / 2, 0, 0), 60)
			C(h, "graphite", .7, .02, Vector3(.86, 0, -.01), Vector3(PI / 2, 0, 0), 50)
			for i in 10:
				C(h, "chrome", .035, .14, Vector3(.86 + cos(i * TAU / 10) * .76, sin(i * TAU / 10) * .76, .05), Vector3(0, 0, i * TAU / 10 - PI / 2), 16)
			var w := Node3D.new()
			w.position = Vector3(.86, 0, .3)
			h.add_child(w)
			R(w, "brassy", .26, .022, Vector3(), Vector3(), 40)
			for i in 5:
				L(w, "brassy", .015, Vector3(), Vector3(cos(i * TAU / 5) * .3, sin(i * TAU / 5) * .3, 0))
				O(w, "brassy", .03, Vector3(cos(i * TAU / 5) * .33, sin(i * TAU / 5) * .33, 0), Vector3.ONE, 12)
			C(w, "satin", .06, .12, Vector3(0, 0, -.08), Vector3(PI / 2, 0, 0))
			for y: float in [-.5, .5]:
				C(n, "satin", .07, .3, Vector3(-.95, 1.05 + y, -.03))
			for i in 9: # it was opened from inside
				M(n, "cast", .06, Vector3(cos(i * 2.0) * .8, 1.2 + sin(i * 2.0) * .8, -.06), Vector3(1.4, .8, .8), .8, i, 14)
			for i in 17:
				B(n, "gilt", Vector3(.17, .04, .07), Vector3(.25 + .45 * sin(i * 2.4) * (i / 17.0), .022 + .04 * (i % 3), .35 + .3 * cos(i * 2.4) * (i / 17.0)), Vector3(0, i * .8, 0))
			rear(n, -.4, 1.2, 1.8, 2.1, "cast", 0)
		"stones":
			for i in 7:
				var a := i * TAU / 7
				var h := Node3D.new()
				h.position = Vector3(cos(a) * .85, 0, sin(a) * .85)
				h.rotation = Vector3(.07 * sin(i * 3.0), -a + PI / 2, .06 * cos(i * 2.0))
				n.add_child(h)
				M(h, K(Color(.2, .2, .19)), .22, Vector3(0, .4 + .08 * (i % 3), 0), Vector3(.85, 2.3 + .5 * (i % 3), .55), .3, i + 4, 40)
				for k in 3:
					var y := .3 + k * .22
					W(h, "l_red" if (i + k) % 3 else "l_orange", .008, [Vector3(-.06, y, .135), Vector3(0, y + .07, .14), Vector3(.06, y, .135), Vector3(0, y - .05, .14)], 6, 20)
			C(n, K(Color(.05, .02, .02)), .5, .012, Vector3(), Vector3(), 40)
			paint(n, 12, Vector2(1.3, 1.3), Color.WHITE, Vector3(0, .02, 0), false, .8)
			var h := hub(n, ["slide", .8, .14], Vector3(0, .95, 0))
			var q := hub(h, ["spin", .5])
			M(q, "obsidian", .17, Vector3(), Vector3(.7, 1.6, .7), .5, 9, 10)
			for i in 5:
				M(q, "obsidian", .035, Vector3(cos(i * 1.3) * .32, .1 * sin(i * 2.0), sin(i * 1.3) * .32), Vector3(.7, 1.4, .7), .5, i, 8)
			lamp(n, Color(1, .12, .05), 2.4, 5, Vector3(0, .8, 0))
		"spacesuit":
			var f := K(Color(.72, .7, .66), .6) # an old pressure suit, sitting up against its own pack. Empty
			S(n, "scrub", [[-.14, 0], [.12, 0], [.12, .6], [-.14, .56]], .46, Vector3(0, .1, -.24), Vector3(-.15, 0, 0), .05)
			M(n, f, .27, Vector3(0, .38, .02), Vector3(.88, 1.05, .72), .12, 3, 44)
			for x: int in [-1, 1]:
				W(n, f, func(t: float) -> float: return .1 + .012 * sin(t * 44), [Vector3(x * .2, .55, .02), Vector3(x * .38, .32, .12), Vector3(x * .33, .12, .34)], 16, 60)
				M(n, "polymer", .07, Vector3(x * .33, .09, .42), Vector3(.9, .7, 1.2), .3, 4, 22)
				W(n, f, func(t: float) -> float: return .13 - .02 * t + .012 * sin(t * 50), [Vector3(x * .12, .18, .1), Vector3(x * .2, .26 if x < 0 else .16, .5), Vector3(x * .22, .12, .86)], 16, 70)
				S(n, "polymer", [[-.13, 0], [.16, 0], [.15, .09], [-.08, .15], [-.13, .12]], .16, Vector3(x * .22, .02, .98), Vector3(-1.2, x * .2, 0), .03)
			R(n, "satin", .16, .02, Vector3(0, .66, .02), Vector3(PI / 2 + .1, 0, 0))
			M(n, "ceramic", .2, Vector3(0, .84, .03), Vector3(1, 1.02, 1), .02, 2, 40)
			O(n, "gilt", .165, Vector3(0, .85, .075), Vector3(.95, .8, .95), 40)
			for i in 6:
				L(n, "ink", .003, Vector3(.03, .87, .234), Vector3(.03 + .08 * cos(i * 1.1), .87 + .07 * sin(i * 1.1), .215))
			S(n, "scrub", [[-.03, 0], [.05, 0], [.05, .15], [-.03, .15]], .24, Vector3(0, .36, .2), Vector3(-.15, 0, 0), .015)
			for i in 4:
				C(n, ["l_green", "medred", "cylblue", "satin"][i], .016, .02, Vector3(-.08 + i * .05, .45, .25), Vector3(PI / 2, 0, 0), 14)
				W(n, "ivclear" if i % 2 else "hazard", .016, [Vector3(-.09 + i * .06, .37, .25), Vector3(-.2 + i * .13, .2, .34), Vector3(-.26 + i * .17, .3, .1), Vector3(-.18 + i * .12, .42, -.15)], 9, 30)
			B(n, "medred", Vector3(.1, .06, .004), Vector3(.12, .6, .17), Vector3(-.4, .3, 0))
			T(n, "ORLOV", .035, "ink", Vector3(-.1, .57, .195), Vector3(-.3, -.2, 0))
		"wiretrial":
			C(n, "slate", .7, .12, Vector3(), Vector3(), 44) # a chair in a ring of coils: whoever sat in it is somewhere else
			for i in 3:
				var h := hub(n, ["spin", [.5, -.7, .9][i]], Vector3(0, 1.0, 0), Vector3(0, 0, [0.3, 1.1, -.7][i]))
				R(h, ["coppery", "satin", "coppery"][i], .72 + i * .1, .025, Vector3(), Vector3(PI / 2, 0, 0), 60)
				for k in 8:
					B(h, "ink", Vector3(.08, .08, .08), Vector3(cos(k * TAU / 8) * (.72 + i * .1), 0, sin(k * TAU / 8) * (.72 + i * .1)), Vector3(0, -k * TAU / 8, 0))
			S(n, "hide", [[-.24, 0], [.26, 0], [.24, .1], [-.24, .1]], .46, Vector3(0, .5, 0), Vector3(), .03)
			S(n, "hide", [[-.05, 0], [.05, 0], [.04, .75], [-.05, .75]], .46, Vector3(0, .6, -.24), Vector3(-.15, 0, 0), .03)
			C(n, "satin", .07, .4, Vector3(0, .12, 0))
			for x: int in [-1, 1]:
				B(n, "hide", Vector3(.08, .05, .42), Vector3(x * .28, .78, .0))
				L(n, "satin", .014, Vector3(x * .28, .55, -.1), Vector3(x * .28, .76, -.1))
				S(n, "ranger", [[-.12, 0], [.14, 0], [.12, .07], [-.02, .12], [-.12, .13]], .1, Vector3(x * .12, .13, .35), Vector3(), .02) # his boots
				C(n, K(Color(.03, .02, .02)), .04, .01, Vector3(x * .12, .255, .28))
			sheet_(n, "scrub", .42, .4, func(x: float, z: float) -> float: return .62 + .05 * absf(sin(x * 15 + z * 6)) + .02 * sin(z * 20), Vector3(0, 0, .02), Vector3(), 26)
			O(n, glass(Color(.4, .8, 1), .15), .3, Vector3(0, 1.05, 0))
			lamp(n, Color(.4, .75, 1), 2.4, 5, Vector3(0, 1.1, 0))
			for i in 4:
				W(n, "polymer", .02, [Vector3(cos(i * PI / 2 + .7) * .65, .1, sin(i * PI / 2 + .7) * .65), Vector3(cos(i * PI / 2 + .8) * .85, .03, sin(i * PI / 2 + .8) * .85), Vector3(cos(i * PI / 2 + .6) * 1.0, .02, sin(i * PI / 2 + .6) * 1.0)], 8, 16)
		"loottable":
			B(n, "slate", Vector3(1.5, .04, .7), Vector3(0, .8, 0)) # weapons laid out on felt, with one gone
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					B(n, "slate", Vector3(.05, .8, .05), Vector3(x * .7, .4, z * .3))
			B(n, K(Color(.03, .09, .05), 1), Vector3(1.46, .008, .66), Vector3(0, .824, 0))
			for i in 4:
				var x := -.54 + i * .36
				if i == 2:
					S(n, K(Color(.01, .035, .02), 1), [[-.25, -.02], [.24, -.02], [.24, .02], [.0, .03], [-.05, .09], [-.1, .03], [-.25, .04]], .002, Vector3(x, .83, 0), Vector3(0, 0, PI / 2), .0004)
					continue
				L(n, "gun", .012, Vector3(x, .85, .02), Vector3(x, .85, .3))
				B(n, "gun", Vector3(.04, .06, .26), Vector3(x, .86, -.05))
				S(n, "burl" if i == 1 else "polymer", [[-.3, -.045], [-.14, -.02], [-.14, .03], [-.3, .035]], .035, Vector3(x, .86, 0), Vector3(0, 0, .0), .008)
				B(n, "gun", Vector3(.12, .03, .05), Vector3(x + .06, .848, -.02))
				for k in 5:
					C(n, "brassy", .008, .035, Vector3(x + .12, .832, -.2 + k * .025), Vector3(), 10)
			for i in 4:
				B(n, "paper", Vector3(.12, .003, .04), Vector3(-.54 + i * .36, .83, -.29))
			V(n, "tin", [[0, .03], [.09, .03], [.1, .012], [.13, .008]], Vector3(.68, .83, .2))
			lamp(n, Color(1, .85, .6), 1.4, 3, Vector3(0, 1.6, 0))
		"phonetree":
			C(n, "slate", .3, .05, Vector3())
			L(n, "slate", .05, Vector3(0, .05, 0), Vector3(0, 2.05, 0)) # nine telephones on one post, all wires going down
			for i in 9:
				var a := i * 2.1
				var y := .5 + i * .17
				var h: Node3D = hub(n, ["shake", 47.0, .006] if i == 6 else ["shake", 0.0, 0.0], Vector3(sin(a) * .16, y, cos(a) * .16), Vector3(0, a, 0))
				var c := ["ink", "medred", "ceramic", "teal", "hazard"][i % 5] as String
				S(h, c, [[-.05, -.07], [.09, -.07], [.05, .05], [-.05, .06]], .2, Vector3(), Vector3(), .015)
				C(h, "ivory", .045, .012, Vector3(0, -.01, .072), Vector3(PI / 2 - .35, 0, 0), 24)
				if i != 2:
					W(h, c, .018, [Vector3(-.11, .05, .02), Vector3(-.09, .085, 0), Vector3(.09, .085, 0), Vector3(.11, .05, .02)], 9, 22)
				else:
					W(h, c, .018, [Vector3(.12, -.42, .05), Vector3(.1, -.38, .03), Vector3(.1, -.24, .03), Vector3(.12, -.2, .05)], 9, 22)
					W(h, "ink", .006, [Vector3(.08, -.05, .03), Vector3(.12, -.15, .08), Vector3(.1, -.24, .03)], 6, 12)
				W(n, "polymer", .009, [Vector3(sin(a) * .1, y - .05, cos(a) * .1), Vector3(sin(a + .4) * .12, y - .3, cos(a + .4) * .12), Vector3(sin(a + .8) * .09, .3, cos(a + .8) * .09), Vector3(sin(a) * .3, .02, cos(a) * .3), Vector3(sin(a) * .6, .015, cos(a) * .6)], 6, 34)
			var l := hub(n, ["blink", 2.0, .0], Vector3(0, 2.1, 0))
			O(l, "l_green", .035, Vector3())
			lamp(l, Color(.3, 1, .4), 1.0, 3, Vector3(0, .1, 0))
		"wreckbed":
			for i in 13: # a nest somebody made for himself: mattresses, clothes, tins
				M(n, ["canvas", "ranger", "cylblue", "medcloth", "scrub", "cloak"][i % 6], .24, Vector3(cos(i * 2.4) * (.3 + .035 * i), .1, sin(i * 2.4) * (.28 + .03 * i)), Vector3(1.3, .4, 1), .7, i, 26)
			sheet_(n, "bedroll", 1.0, 1.3, func(x: float, z: float) -> float: return .2 - .09 * exp(-(pow(x / .28, 2) + pow(z / .45, 2))) + .025 * sin(x * 12 + z * 7) - maxf(0, absf(x) - .4) * .9, Vector3(), Vector3(0, .4, 0), 40)
			for i in 8:
				C(n, "tin", .038, .1, Vector3(.75 + .1 * sin(i * 3.0), .0 if i % 3 else .04, -.4 + i * .1), Vector3(0, 0, 0) if i % 3 else Vector3(PI / 2, i, 0), 18)
			book(n, Color(.25, .08, .05), Vector3(-.3, .22, .1), Vector3(0, .5, .1))
			candle_(n, Vector3(-.72, .0, .3), .07)
			S(n, "canvas", [[-.09, 0], [.09, 0], [.07, .32], [-.06, .34]], .3, Vector3(-.65, .02, -.45), Vector3(-.2, .6, 0), .05)
			lamp(n, Color(1, .6, .25), .9, 2.5, Vector3(-.6, .3, .3))
