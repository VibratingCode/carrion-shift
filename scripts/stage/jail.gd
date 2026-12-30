extends Lore
## Everybody in here had a number.
static func bars(n: Node3D, w: float, h: float, p: Vector3, yaw := 0.0, gap := .13, f: Variant = "cast") -> void:
	var k := Node3D.new()
	k.position = p
	k.rotation.y = yaw
	n.add_child(k)
	var c := int(w / gap)
	for i in c + 1:
		L(k, f, .016, Vector3(-w / 2 + i * w / c, 0, 0), Vector3(-w / 2 + i * w / c, h, 0))
	for y: float in [.02, h * .5, h - .02]:
		B(k, f, Vector3(w + .04, .05, .03), Vector3(0, y, 0))
static func build(n: Node3D, id: String) -> void:
	match id:
		"jail_front":
			bars(n, .8, 2.3, Vector3(-.55, 0, 0))
			bars(n, .8, 2.3, Vector3(.42, 0, .36), -1.0)
			B(n, "cast", Vector3(2.0, .12, .12), Vector3(0, 2.34, 0))
			B(n, "cast", Vector3(.1, 2.3, .1), Vector3(-.98, 1.15, 0))
			B(n, "cast", Vector3(.1, 2.3, .1), Vector3(.98, 1.15, 0))
			B(n, "slate", Vector3(.16, .26, .1), Vector3(-.12, 1.1, .0))
			C(n, "brassy", .03, .02, Vector3(-.12, 1.1, .05), Vector3(PI / 2, 0, 0))
			plate_(n, "CELL 13", .4, .13, Vector3(0, 2.34, .072), Vector3(), "scrub", "ink")
			blood(n, .7, Vector3(.4, .02, .5))
		"jail_bunk":
			for y: float in [.42, 1.35]:
				B(n, "slate", Vector3(.8, .05, 1.9), Vector3(0, y, 0))
				S(n, K(Color(.2, .24, .22), 1), [[-.92, 0], [.92, 0], [.92, .1], [-.92, .1]], .74, Vector3(0, y + .025, 0), Vector3(), .04)
				M(n, "medcloth", .18, Vector3(0, y + .15, -.72), Vector3(1.4, .35, .7), .3)
				for z: int in [-1, 1]:
					W(n, "satin", .012, [Vector3(.4, y, z * .8), Vector3(.28, y + .5, z * .8), Vector3(-.4, y + .75, z * .8)], 7, 14)
			B(n, "slate", Vector3(.05, 2.0, 1.9), Vector3(-.42, 1.0, 0))
			for i in 34:
				B(n, "ivory", Vector3(.004, .09, .008), Vector3(-.392, .85 + (i / 12) * .13, -.6 + (i % 12) * .05 + (i % 12) / 6 * .06), Vector3(.0 if i % 6 != 5 else .9, 0, 0))
			sheet_(n, "bedroll", .8, .8, func(x: float, z: float) -> float: return .02 * sin(x * 17 + z * 9) - maxf(0, x - .36) * 3.0, Vector3(.04, .57, .5), Vector3(), 30)
			C(n, "tin", .045, .1, Vector3(.25, 0, .8))
			S(n, "ink", [[-.02, 0], [.02, 0], [.0, .2]], .02, Vector3(.1, .5, -.4), Vector3(PI / 2, 0, .5), .003)
		"jail_loo":
			B(n, "satin", Vector3(.5, 1.0, .3), Vector3(0, .5, -.2))
			V(n, "satin", [[0, .13], [.12, .14], [.32, .2], [.4, .22], [.4, .17], [.25, .1], [.22, 0]], Vector3(0, 0, .18))
			hoop(n, "satin", .19, .025, Vector3(0, .41, .18))
			B(n, "satin", Vector3(.5, .03, .34), Vector3(0, 1.0, -.18))
			V(n, "sawsteel", [[0, 0], [0, .05], [.05, .14], [.06, .15], [.06, .16]], Vector3(0, .955, -.16))
			W(n, "satin", .012, [Vector3(0, 1.0, -.3), Vector3(0, 1.12, -.3), Vector3(0, 1.13, -.2)])
			for x: int in [-1, 1]:
				C(n, "satin", .02, .03, Vector3(x * .12, 1.01, -.3))
			C(n, K(Color(.02, .05, .02), .1), .15, .01, Vector3(0, .27, .18))
			for i in 3:
				W(n, "sinew", .013, [Vector3(.04 * i - .04, .25, .18), Vector3(.1 * i - .1, .45, .25), Vector3(.17 * i - .17, .4, .42 + .03 * i), Vector3(.2 * i - .2, .1, .46)], 8, 24)
		"jail_visit":
			table(n, "tin", 1.7, .9, .78, "slate")
			B(n, "slate", Vector3(1.7, .1, .06), Vector3(0, .85, 0))
			B(n, "slate", Vector3(1.7, .06, .06), Vector3(0, 1.72, 0))
			for x: int in [-1, 1]:
				B(n, "slate", Vector3(.06, .9, .06), Vector3(x * .82, 1.27, 0))
			pane(n, Color(.8, 1, .95), .16, Vector3(1.6, .84, .02), Vector3(0, 1.28, 0))
			for z: int in [-1, 1]:
				B(n, "ink", Vector3(.09, .26, .04), Vector3(z * .68, 1.2, z * .05))
				S(n, "ink", [[-.02, -.1], [.03, -.11], [.03, -.06], [.0, -.04], [.0, .04], [.03, .06], [.03, .11], [-.02, .1]], .045, Vector3(z * .68, 1.2, z * .09), Vector3(0, 0 if z > 0 else PI, 0), .01)
				W(n, "satin", .008, [Vector3(z * .68, 1.08, z * .1), Vector3(z * .6, .9, z * .2), Vector3(z * .67, .84, z * .16), Vector3(z * .68, .95, z * .06)])
				chair(n, Vector3(0, 0, z * .75), 0.0 if z < 0 else PI)
			for i in 5:
				B(n, "ivred", Vector3(.016, .07 + .01 * i, .003), Vector3(.2 + i * .022, 1.36 + .014 * sin(i * 1.4), -.013), Vector3(0, 0, (i - 2) * -.12))
			O(n, "ivred", .04, Vector3(.245, 1.28, -.013), Vector3(1, 1, .08), 16)
		"jail_tower":
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					L(n, "cast", .05, Vector3(x * .8, 0, z * .8), Vector3(x * .62, 2.6, z * .62))
				L(n, "cast", .02, Vector3(x * .78, .2, -.78), Vector3(x * .64, 2.4, .64))
				L(n, "cast", .02, Vector3(-.78, .2, x * .78), Vector3(.64, 2.4, x * .64))
			B(n, "slate", Vector3(1.6, .08, 1.6), Vector3(0, 2.62, 0))
			for x: int in [-1, 1]:
				B(n, "drab", Vector3(.05, .8, 1.5), Vector3(x * .74, 3.05, 0))
				B(n, "drab", Vector3(1.5, .8, .05), Vector3(0, 3.05, x * .74))
				for z: int in [-1, 1]:
					L(n, "cast", .03, Vector3(x * .72, 3.4, z * .72), Vector3(x * .72, 4.1, z * .72))
			S(n, "scrap", [[-1.0, 0], [1.0, 0], [0, .45]], 2.0, Vector3(0, 4.1, 0), Vector3(), .02)
			for i in 9:
				L(n, "satin", .014, Vector3(-.18, .25 + i * .28, .86 - i * .02), Vector3(.18, .25 + i * .28, .86 - i * .02))
			for x: int in [-1, 1]:
				L(n, "satin", .016, Vector3(x * .18, 0, .88), Vector3(x * .18, 2.7, .68))
			var h := hub(n, ["sweep", .5, 1.0], Vector3(0, 3.55, .72))
			C(h, "slate", .2, .3, Vector3(0, 0, -.1), Vector3(PI / 2 + .5, 0, 0))
			C(h, "l_white", .17, .02, Vector3(0, -.15, .165), Vector3(PI / 2 + .5, 0, 0))
			var s := SpotLight3D.new()
			s.position = Vector3(0, -.2, .25)
			s.rotation = Vector3(-.75, PI, 0)
			s.light_energy = 9
			s.spot_range = 12
			s.spot_angle = 17
			s.light_color = Color(1, .96, .85)
			h.add_child(s)
		"jail_ball":
			O(n, "cast", .17, Vector3(.25, .17, .1), Vector3.ONE, 32)
			R(n, "cast", .04, .012, Vector3(.13, .3, .06), Vector3(0, .8, 0))
			for i in 13:
				var t := i / 12.0
				R(n, "satin", .03, .008, Vector3(.1 - t * .75, .035 + .22 * exp(-t * 9), .06 + .12 * sin(t * 6)), Vector3(PI / 2 * float(i % 2), .3 * sin(i), 0), 14)
			R(n, "cast", .065, .016, Vector3(-.72, .06, .03), Vector3(PI / 2 - .3, 0, 0))
			bone(n, Vector3(-.72, .06, .02), Vector3(-1.02, .05, -.18), .02)
			S(n, "hide", [[-.1, 0], [.13, 0], [.12, .05], [.0, .08], [-.05, .14], [-.1, .14]], .09, Vector3(-.65, 0, .16), Vector3(0, .8, 0), .02)
		"jail_stocks":
			for x: int in [-1, 1]:
				B(n, wood(.13), Vector3(.13, 1.4, .13), Vector3(x * .65, .7, 0))
				B(n, wood(.12), Vector3(.13, .1, .8), Vector3(x * .65, .05, 0))
				L(n, wood(.12), .035, Vector3(x * .65, .08, .35), Vector3(x * .65, .6, .05))
			B(n, wood(.17), Vector3(1.4, .2, .09), Vector3(0, 1.08, 0))
			B(n, wood(.18), Vector3(1.4, .2, .09), Vector3(0, 1.31, .0), Vector3(0, 0, .03))
			for q: Array in [[-.38, .055], [0, .095], [.38, .055]]:
				C(n, "_void", q[1], .1, Vector3(q[0], 1.19, -.05), Vector3(PI / 2, 0, 0))
				R(n, "ivred", q[1], .008, Vector3(q[0], 1.19, .05))
			for x: int in [-1, 1]:
				B(n, "cast", Vector3(.05, .5, .1), Vector3(x * .57, 1.19, .0))
			skel(n, Vector3(-.1, .3, -.55), Vector3(0, .85, -.25), [Vector3(-.03, .22, .5), .4, .5], Vector3(1, 0, 0), [[Vector3(.35, .8, -.3), Vector3(.36, 1.15, .0)], [Vector3(-.35, .6, -.4), Vector3(-.45, .1, -.35)]], [[Vector3(.2, .12, -.2), Vector3(.25, .05, -.7)], [Vector3(-.3, .12, -.3), Vector3(-.3, .05, -.8)]])
		"jail_dig":
			for i in 14:
				M(n, stone(.24 + .03 * (i % 4)), .13 + .04 * (i % 3), Vector3(cos(i * 2.1) * (.55 + .02 * i), .06, sin(i * 2.1) * (.5 + .015 * i)), Vector3(1.2, .8, 1), .9, i, 20)
			C(n, "_void", .48, .03, Vector3(0, .0, 0), Vector3(), 34)
			for i in 12:
				var a := i * TAU / 12
				M(n, stone(.17), .1, Vector3(cos(a) * .47, .02, sin(a) * .45), Vector3(1.2, .5, 1), 1.0, i + 30, 18)
			W(n, "medcloth", .02, [Vector3(.75, .05, .35), Vector3(.5, .08, .25), Vector3(.3, .04, .15), Vector3(.2, -.3, .1)])
			for i in 3:
				O(n, "medcloth", .035, Vector3(.62 - i * .16, .075, .3 - i * .07), Vector3.ONE, 12)
			V(n, "satin", [[0, 0], [.0, .012], [.13, .008], [.15, .025], [.2, .02], [.22, 0]], Vector3(-.5, .15, .35), Vector3(0, .4, PI / 2), 12)
			S(n, "paper", [[-.3, -.42], [.3, -.42], [.3, .42], [-.3, .42]], .006, Vector3(-.75, .1, -.45), Vector3(.2, .3, PI / 2 - .15), .001)
			T(n, "FREEDOM", .09, "medred", Vector3(-.73, .15, -.45), Vector3(-PI / 2 + .1, .3, 0))
		"jail_laundry":
			for x: int in [-1, 1]:
				L(n, "satin", .02, Vector3(x * .75, .1, 0), Vector3(x * .75, 1.75, 0))
				L(n, "satin", .02, Vector3(x * .75, .1, -.3), Vector3(x * .75, .1, .3))
			wheels(n, .75, .28)
			L(n, "satin", .018, Vector3(-.75, 1.72, 0), Vector3(.75, 1.72, 0))
			for i in 6:
				var x := -.6 + i * .24
				W(n, "satin", .004, [Vector3(x, 1.76, 0), Vector3(x, 1.68, 0), Vector3(x, 1.62, 0)])
				S(n, "hivis", [[-.21, 0], [.21, 0], [.2, .55], [.32, .42], [.38, .5], [.2, .75], [.06, .78], [-.06, .78], [-.2, .75], [-.38, .5], [-.32, .42], [-.2, .55]], .05, Vector3(x, .85, 0), Vector3(0, .1 * sin(i * 4.0), 0), .02)
				T(n, str(4410 + i * 7), .05, "ink", Vector3(x + .029, 1.42, 0), Vector3(0, PI / 2, 0))
			B(n, "canvas", Vector3(.7, .35, .5), Vector3(0, .32, 0))
			M(n, "hivis", .3, Vector3(0, .5, 0), Vector3(1, .4, .8), .8)
			blood(n, .4, Vector3(.3, .02, .5))
		"jail_gym":
			B(n, "slate", Vector3(.3, .06, 1.2), Vector3(0, .42, 0))
			S(n, "hide", [[-.58, 0], [.58, 0], [.58, .07], [-.58, .07]], .3, Vector3(0, .45, 0), Vector3(), .025)
			for z: float in [-.45, .45]:
				for x: int in [-1, 1]:
					L(n, "slate", .022, Vector3(x * .22, 0, z), Vector3(x * .08, .42, z))
			for x: int in [-1, 1]:
				L(n, "slate", .026, Vector3(x * .42, 0, -.45), Vector3(x * .42, 1.1, -.45))
				L(n, "slate", .02, Vector3(x * .42, .06, -.8), Vector3(x * .42, .06, -.1))
				W(n, "slate", .015, [Vector3(x * .42, 1.1, -.45), Vector3(x * .42, 1.1, -.36), Vector3(x * .42, 1.16, -.34)])
				for k in 3:
					C(n, "cast", .22 - k * .035, .045, Vector3(x * (.62 + k * .05) - .02, 1.13, -.39), Vector3(0, 0, -PI / 2), 34)
					R(n, "ink", .16 - k * .03, .006, Vector3(x * (.645 + k * .05), 1.13, -.39), Vector3(0, PI / 2, 0))
			L(n, "satin", .014, Vector3(-.85, 1.13, -.39), Vector3(.85, 1.13, -.39))
			skull(n, Vector3(0, .56, -.35), 0, -1.3, .9)
			blood(n, .3, Vector3(0, .528, -.4))
		"jail_chairwheel":
			B(n, "slate", Vector3(.6, .05, .7), Vector3(0, .2, 0))
			wheels(n, .25, .3, .07)
			S(n, "hide", [[-.28, 0], [.28, 0], [.28, .08], [-.2, .08], [-.38, 1.0], [-.5, 1.0], [-.32, .05]], .5, Vector3(0, .45, .05), Vector3(), .025)
			for x: int in [-1, 1]:
				B(n, "slate", Vector3(.05, .28, .5), Vector3(x * .27, .34, 0))
				B(n, "hide", Vector3(.08, .05, .4), Vector3(x * .31, .75, .05))
				B(n, "strapping", Vector3(.1, .02, .05), Vector3(x * .31, .785, .12))
				L(n, "satin", .014, Vector3(x * .22, .9, -.4), Vector3(x * .22, 1.05, -.62))
			for y: float in [.75, 1.05]:
				B(n, "strapping", Vector3(.54, .05, .03), Vector3(0, y, -.17 - (y - .75) * .2), Vector3(-.2, 0, 0))
				B(n, "brassy", Vector3(.06, .065, .02), Vector3(.05, y, -.145 - (y - .75) * .2), Vector3(-.2, 0, 0))
			S(n, "ink", [[-.08, -.05], [.08, -.05], [.09, .06], [-.09, .06]], .1, Vector3(0, 1.32, -.28), Vector3(0, PI / 2, 0), .02)
			for i in 5:
				L(n, "satin", .004, Vector3(-.05 + i * .025, 1.26, -.225), Vector3(-.05 + i * .025, 1.37, -.225))
		"jail_keys":
			B(n, wood(.15), Vector3(1.1, .75, .04), Vector3(0, 1.55, .025))
			B(n, wood(.11), Vector3(1.18, .05, .07), Vector3(0, 1.94, .035))
			T(n, "KEYS", .1, "gilt", Vector3(-.35, 1.83, .05))
			for i in 18:
				var x := -.45 + (i % 6) * .18
				var y := 1.7 - (i / 6) * .22
				L(n, "brassy", .006, Vector3(x, y, .04), Vector3(x, y + .01, .08))
				T(n, str(i + 1), .025, "ivory", Vector3(x + .04, y + .015, .048))
				if i in [4, 12]:
					continue
				R(n, "satin", .022, .004, Vector3(x, y - .025, .065))
				B(n, ["brassy", "satin"][i % 2], Vector3(.009, .09, .005), Vector3(x, y - .09, .065))
				B(n, ["brassy", "satin"][i % 2], Vector3(.025, .02, .005), Vector3(x + .013, y - .125, .065))
			T(n, "13 TOOK IT", .06, "medred", Vector3(.2, 1.23, .05), Vector3(0, 0, .08))
