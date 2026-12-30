extends Lore
## Things people pray to, and what answered.
static func pillar(n: Node3D, x: float, z: float, h: float, r := .07) -> void:
	V(n, stone(.36), [[0, 0], [0, r * 1.6], [.06, r * 1.6], [.1, r * 1.1], [.14, r], [h - .16, r * .88], [h - .1, r * 1.25], [h - .06, r * 1.6], [h, r * 1.6], [h, 0]], Vector3(x, 0, z))
static func arch_(n: Node3D, f: Variant, w: float, y: float, r: float, z: float) -> void:
	W(n, f, r, [Vector3(-w, y, z), Vector3(-w * .96, y + w * .6, z), Vector3(-w * .5, y + w * 1.2, z), Vector3(0, y + w * 1.55, z), Vector3(w * .5, y + w * 1.2, z), Vector3(w * .96, y + w * .6, z), Vector3(w, y, z)], 9, 40)
static func robe(n: Node3D, f: Variant, p: Vector3, yaw := 0.0, h := 1.6, face: Variant = "_void") -> Node3D:
	var k := Node3D.new()
	k.position = p
	k.rotation.y = yaw
	n.add_child(k)
	V(k, f, [[0, .0], [0, .3], [.1, .27], [h * .5, .19], [h * .72, .21], [h * .82, .17], [h * .86, .08], [h * .86, 0]], Vector3(), Vector3(), 34)
	for i in 9:
		var a := i * TAU / 9
		W(k, f, .035, [Vector3(cos(a) * .27, .02, sin(a) * .27), Vector3(cos(a + .1) * .2, h * .3, sin(a + .1) * .2), Vector3(cos(a) * .17, h * .62, sin(a) * .16)], 7, 14)
	V(k, f, [[-.1, .1], [.0, .135], [.1, .13], [.19, .07], [.25, 0]], Vector3(0, h * .87, 0))
	O(k, face, .092, Vector3(0, h * .9, .062), Vector3(.9, 1.2, .8))
	return k
static func build(n: Node3D, id: String) -> void:
	match id:
		"holy_organ":
			B(n, wood(.13), Vector3(1.8, 1.0, .6), Vector3(0, .5, 0))
			B(n, wood(.17), Vector3(1.0, .08, .35), Vector3(0, .78, .42))
			for m_: int in 2:
				for i in 28:
					B(n, "ivory", Vector3(.028, .02, .12), Vector3(-.42 + i * .031, .84 + m_ * .06, .48 - m_ * .13))
					if i % 7 not in [2, 6]:
						B(n, "ink", Vector3(.016, .02, .07), Vector3(-.405 + i * .031, .855 + m_ * .06, .455 - m_ * .13))
			for z: int in [-1, 1]:
				for i in 15:
					var x := -.84 + i * .12
					var h := 1.9 - absf(i - 7) * .13
					V(n, "satin" if i % 4 else "gilt", [[0, .018], [.12, .045], [.2, .045], [h - .02, .045], [h, .047], [h, .035]], Vector3(x, 1.0, z * .17), Vector3(), 18)
					B(n, "_void", Vector3(.045, .03, .012), Vector3(x, 1.24, z * .212))
			B(n, wood(.13), Vector3(1.9, .07, .66), Vector3(0, 1.02, 0))
			S(n, wood(.16), [[-.15, 0], [.15, 0], [.15, .05], [-.15, .05]], .8, Vector3(0, .5, .85), Vector3(), .01)
			for x: int in [-1, 1]:
				B(n, wood(.14), Vector3(.05, .5, .28), Vector3(x * .34, .25, .85))
			for i in 4:
				bone(n, Vector3(-.2 + i * .03, .9, .45), Vector3(-.21 + i * .03, .88, .53), .006)
		"holy_bell":
			for x: int in [-1, 1]:
				L(n, wood(.12), .07, Vector3(x * .75, 0, -.45), Vector3(x * .6, 2.3, 0))
				L(n, wood(.12), .07, Vector3(x * .75, 0, .45), Vector3(x * .6, 2.3, 0))
				B(n, wood(.11), Vector3(.12, .12, 1.0), Vector3(x * .74, .06, 0))
			B(n, wood(.13), Vector3(1.6, .15, .15), Vector3(0, 2.3, 0))
			var h := hub(n, ["rock", .9, .22], Vector3(0, 2.2, 0))
			V(h, "bronze", [[-.95, .5], [-.9, .46], [-.75, .36], [-.4, .27], [-.2, .24], [-.12, .16], [-.08, 0], [-.12, .1], [-.4, .23], [-.75, .31], [-.95, .47]], Vector3(), Vector3(), 46)
			for y: float in [-.78, -.32]:
				hoop(h, "bronze", .39 if y < -.5 else .265, .012, Vector3(0, y, 0))
			L(h, "cast", .02, Vector3(0, -.1, 0), Vector3(0, -.92, .1))
			O(h, "cast", .08, Vector3(0, -.95, .1))
			T(h, "WAKE NOBODY", .07, "bronze", Vector3(0, -.55, .315), Vector3(-.12, 0, 0))
			rope(n, Vector3(.35, 2.2, .1), Vector3(.4, .1, .5), .0, .016)
		"holy_font":
			V(n, "marble", [[0, 0], [0, .33], [.07, .33], [.12, .2], [.2, .13], [.6, .11], [.7, .2], [.8, .38], [.98, .44], [1.0, .44], [1.0, .37], [.88, .3], [.84, 0]], Vector3(), Vector3(), 8 * 5)
			for i in 8:
				var a := i * TAU / 8
				V(n, "marble", [[0, .03], [.04, .022], [.4, .02], [.44, .03]], Vector3(cos(a) * .17, .16, sin(a) * .17), Vector3(), 14)
				S(n, "gilt", [[-.01, -.05], [.01, -.05], [.01, .0], [.035, .0], [.035, .018], [.01, .018], [.01, .05], [-.01, .05], [-.01, .018], [-.035, .018], [-.035, 0], [-.01, 0]], .01, Vector3(cos(a) * .425, .88, sin(a) * .425), Vector3(0, -a, 0), .002)
			C(n, "ivred", .36, .01, Vector3(0, .925, 0), Vector3(), 34)
			for i in 4:
				bone(n, Vector3(.1 + .02 * i, .93, .02 * i), Vector3(.13 + .035 * i, 1.09 - .012 * abs(i - 1), .03 * i), .007)
			bone(n, Vector3(.08, .8, 0), Vector3(.12, .97, .03), .014)
			W(n, "ivred", .014, [Vector3(-.4, .99, .1), Vector3(-.46, .95, .12), Vector3(-.41, .82, .1), Vector3(-.3, .75, .08), Vector3(-.14, .6, .04), Vector3(-.13, .3, .04)])
		"holy_confess":
			for x: float in [-.95, -.3, .3, .95]:
				B(n, wood(.13), Vector3(.05, 2.1, .85), Vector3(x, 1.05, 0))
			B(n, wood(.13), Vector3(1.95, 2.1, .04), Vector3(0, 1.05, -.4))
			B(n, wood(.15), Vector3(2.05, .1, .95), Vector3(0, 2.13, 0))
			S(n, wood(.16), [[-1.0, 0], [1.0, 0], [.55, .16], [0, .42], [-.55, .16]], .08, Vector3(0, 2.18, .42), Vector3(0, PI / 2, 0), .01)
			B(n, wood(.14), Vector3(.56, 1.95, .04), Vector3(0, 1.0, .4))
			for i in 5:
				for k in 4:
					B(n, "_void", Vector3(.05, .05, .01), Vector3(-.14 + i * .07, 1.35 + k * .07, .421), Vector3(0, 0, PI / 4))
			for s: int in [-1, 1]:
				sheet_(n, "scarfred", .56, 1.7, func(u: float, _v: float) -> float: return .035 * sin(u * 42), Vector3(s * .63, 1.05, .38), Vector3(PI / 2, 0, 0), 34)
				L(n, "brassy", .014, Vector3(s * .33, 1.93, .4), Vector3(s * .93, 1.93, .4))
				B(n, wood(.17), Vector3(.5, .05, .3), Vector3(s * .63, .5, -.2))
			for i in 4:
				bone(n, Vector3(.52, .95 + i * .022, .42), Vector3(.62, .95 + i * .022, .44), .007)
			S(n, "gilt", [[-.02, -.13], [.02, -.13], [.02, .02], [.08, .02], [.08, .06], [.02, .06], [.02, .13], [-.02, .13], [-.02, .06], [-.08, .06], [-.08, .02], [-.02, .02]], .02, Vector3(0, 2.36, .475), Vector3(0, PI / 2, 0), .003)
			B(n, "l_red", Vector3(.06, .03, .02), Vector3(0, 1.86, .43))
		"holy_window":
			for z: int in [-1, 1]:
				arch_(n, stone(.32), .62, 1.4, .07, z * .06)
			for x: int in [-1, 1]:
				B(n, stone(.32), Vector3(.13, 1.4, .22), Vector3(x * .62, .7, 0))
			B(n, stone(.34), Vector3(1.6, .16, .4), Vector3(0, .08, 0))
			for y in 9:
				for x in 6:
					var px := -.5 + x * .2
					var py := .28 + y * .235
					if absf(px) > .58 - maxf(0, py - 1.45) * .62:
						continue
					var c := Color.from_hsv(fposmod(.02 + .13 * ((x * 5 + y * 3) % 7), 1), .85, .9)
					if (x == 2 or x == 3) and y > 2 and y < 7:
						c = Color(.02, .02, .025)
					B(n, K(c * .4, .15) if c.v < .1 else Arms.steel(c * .3, 0, .15, c * 1.1), Vector3(.185, .22, .02), Vector3(px, py, 0), Vector3(0, 0, .0))
			for i in 5:
				L(n, "lead", .009, Vector3(-.4 + i * .2, .16, .015), Vector3(-.4 + i * .2, 2.0 if i in [0, 4] else 2.25, .015))
				L(n, "lead", .009, Vector3(-.4 + i * .2, .16, -.015), Vector3(-.4 + i * .2, 2.0 if i in [0, 4] else 2.25, -.015))
			for x: int in [-1, 1]:
				O(n, "l_red", .025, Vector3(x * .06, 1.62, .02))
			lamp(n, Color(.8, .4, 1), 1.6, 5, Vector3(0, 1.3, .6))
		"holy_monks":
			for i in 5:
				var a := i * TAU / 5
				robe(n, ["scarfred", "cloak"][i % 2] if i else "ink", Vector3(cos(a) * .72, 0, sin(a) * .72), PI * 1.5 - a, 1.55 + .06 * (i % 3))
			for i in 5:
				candle_(n, Vector3(cos(i * TAU / 5 + .6) * .35, 0, sin(i * TAU / 5 + .6) * .35), .1 + .02 * i)
			paint(n, 12, Vector2(1.1, 1.1), Color(.8, .05, .02), Vector3(0, .025, 0), false, 1.5)
			lamp(n, Color(1, .4, .2), 1.4, 4, Vector3(0, .5, 0))
		"holy_lectern":
			for i in 3:
				var a := i * TAU / 3
				W(n, "gilt", .025, [Vector3(cos(a) * .3, .02, sin(a) * .3), Vector3(cos(a) * .15, .1, sin(a) * .15), Vector3(0, .16, 0)])
			V(n, "gilt", [[.1, .03], [.2, .07], [.3, .03], [.8, .025], [.85, .07], [.9, .03]])
			O(n, "gilt", .09, Vector3(0, .98, 0))
			for s: int in [-1, 1]:
				for k in 6:
					W(n, "gilt", .016, [Vector3(s * .05, 1.05, -.02), Vector3(s * (.18 + k * .035), 1.24 - k * .04, .0), Vector3(s * (.3 + k * .012), 1.3 - k * .085, .05)], 7, 14)
			W(n, "gilt", .03, [Vector3(0, 1.0, .0), Vector3(0, 1.15, .06), Vector3(0, 1.22, .13)])
			O(n, "gilt", .045, Vector3(0, 1.24, .14))
			S(n, "gilt", [[0, -.015], [.09, -.03], [0, .02]], .02, Vector3(0, 1.24, .17), Vector3(), .003)
			B(n, wood(.13), Vector3(.62, .03, .42), Vector3(0, 1.32, -.06), Vector3(-.45, 0, 0) * -1)
			for s: int in [-1, 1]:
				S(n, "paper", [[-.19, 0], [.19, 0], [.19, .03], [-.19, .03]], .24, Vector3(s * .125, 1.335, -.07), Vector3(.45, 0, s * .08), .004)
				for i in 8:
					B(n, "ink" if i != 5 else "medred", Vector3(.17, .001, .006), Vector3(s * .125, 1.41 - i * .0135, -.17 + i * .03), Vector3(.45, 0, s * .08))
		"holy_offer":
			V(n, stone(.25), [[0, 0], [0, .5], [.1, .5], [.12, .42], [.55, .36], [.62, .48], [.72, .5], [.72, 0]], Vector3(), Vector3(), 30)
			for i in 11:
				match i % 4:
					0: bottle(n, Color(.1, .3, .12), Vector3(cos(i * 1.3) * .3, .72, sin(i * 1.3) * .3), .22)
					1: O(n, "medred", .05, Vector3(cos(i * 1.3) * .28, .77, sin(i * 1.3) * .28))
					2: V(n, "ceramic", [[0, .03], [.05, .08], [.05, .07], [.01, 0]], Vector3(cos(i * 1.3) * .3, .72, sin(i * 1.3) * .3))
					3: candle_(n, Vector3(cos(i * 1.3) * .36, .72, sin(i * 1.3) * .36), .09)
			M(n, "sinew", .09, Vector3(0, .79, 0), Vector3(1, 1.1, .9), .5)
			for i in 3:
				W(n, "vein", .012, [Vector3(.02 * i, .86, 0), Vector3(.04 * i - .03, .93, .02), Vector3(.09 * i - .08, .95, .05)])
			for i in 7:
				T(n, "ᚱᚢᚾᛖᛏᚺᚲ"[i], .1, "medred", Vector3(sin(i * TAU / 7) * .405, .35, cos(i * TAU / 7) * .405), Vector3(-.12, i * TAU / 7, 0))
			lamp(n, Color(1, .55, .25), 1.1, 3, Vector3(0, 1.2, 0))
		"holy_statue":
			B(n, stone(.3), Vector3(.8, .4, .8), Vector3(0, .2, 0))
			B(n, stone(.33), Vector3(.9, .07, .9), Vector3(0, .43, 0))
			var k := robe(n, stone(.42), Vector3(0, .46, 0), 0, 1.75, stone(.44))
			for s: int in [-1, 1]:
				W(k, stone(.42), .06, [Vector3(s * .17, 1.35, 0), Vector3(s * .33, 1.12, .1), Vector3(s * .38, 1.15, .32)], 9, 16)
				O(k, stone(.44), .05, Vector3(s * .38, 1.17, .36))
				W(k, "ivred", .009, [Vector3(s * .035, 1.6, .135), Vector3(s * .04, 1.5, .145), Vector3(s * .05, 1.35, .19), Vector3(s * .05, 1.15, .2)])
				O(k, "_void", .017, Vector3(s * .035, 1.61, .13))
			R(k, "gilt", .2, .01, Vector3(0, 1.68, -.08))
			candle_(k, Vector3(-.38, 1.2, .36), .1)
			plate_(n, "SHE HEARS", .4, .11, Vector3(0, .22, .41), Vector3(), "bronze", "ink")
		"holy_censer":
			for i in 3:
				var a := i * TAU / 3
				L(n, "cast", .018, Vector3(cos(a) * .4, 0, sin(a) * .4), Vector3(0, 1.8, 0))
			var h := hub(n, ["swing", 1.3, .3], Vector3(0, 1.75, 0))
			for i in 3:
				var a := i * TAU / 3 + .5
				L(h, "gilt", .004, Vector3(), Vector3(cos(a) * .09, -.85, sin(a) * .09))
			V(h, "gilt", [[-1.08, .02], [-1.05, .05], [-1.0, .03], [-.95, .1], [-.85, .115], [-.76, .09], [-.68, .05], [-.62, .015], [-.6, 0]])
			for i in 6:
				var a := i * TAU / 6
				B(h, "l_orange", Vector3(.025, .05, .01), Vector3(cos(a) * .106, -.8, sin(a) * .106), Vector3(0, PI / 2 - a, 0))
			lamp(h, Color(1, .5, .2), 1.3, 3.5, Vector3(0, -.8, .2))
		"holy_tablets":
			for s: int in [-1, 1]:
				var k := Node3D.new()
				k.position = Vector3(s * .36, .0, 0)
				k.rotation = Vector3(-.1, -s * .25, s * -.03)
				n.add_child(k)
				S(k, stone(.35), [[-.32, 0], [.32, 0], [.32, .85], [.26, 1.02], [.12, 1.13], [-.12, 1.13], [-.26, 1.02], [-.32, .85]], .14, Vector3(), Vector3(0, PI / 2, 0), .02)
				for i in 5:
					T(k, ["DO NOT DIG", "DO NOT LISTEN", "DO NOT ANSWER", "FEED IT", "DO NOT STOP"][i] if s < 0 else ["IT IS KIND", "IT IS PATIENT", "IT IS HUNGRY", "IT IS HERE", "IT IS YOU"][i], .058, "ink", Vector3(0, .9 - i * .16, .075))
			for i in 7:
				M(n, stone(.28), .07 + .02 * (i % 3), Vector3(-.6 + i * .2, .04, .3 + .08 * sin(i * 2.0)), Vector3(1.2, .8, 1), .9, i, 18)
			candle_(n, Vector3(0, 0, .45), .14)
		"holy_reliquary":
			for i in 2:
				B(n, "marble", Vector3(1.2 - i * .15, .14, .7 - i * .1), Vector3(0, .07 + i * .14, 0))
			B(n, "gilt", Vector3(.9, .05, .5), Vector3(0, .31, 0))
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					V(n, "gilt", [[0, .03], [.04, .018], [.45, .016], [.5, .03]], Vector3(x * .4, .33, z * .2))
					V(n, "gilt", [[0, .025], [.06, .012], [.12, 0]], Vector3(x * .4, .855, z * .235))
				pane(n, Color(1, .95, .8), .15, Vector3(.01, .48, .36), Vector3(x * .4, .58, 0))
				pane(n, Color(1, .95, .8), .15, Vector3(.76, .48, .01), Vector3(0, .58, x * .2))
			S(n, "gilt", [[-.27, 0], [.27, 0], [0, .24]], .92, Vector3(0, .83, 0), Vector3(), .012)
			S(n, "scarfred", [[-.16, 0], [.16, 0], [.14, .06], [-.14, .06]], .6, Vector3(0, .335, 0), Vector3(), .025)
			for i in 5:
				bone(n, Vector3(-.08 + i * .02, .42, .03 * (i - 2)), Vector3(.04 + .02 * i - .01 * i * i * .5, .43, .045 * (i - 2)), .008)
				bone(n, Vector3(.04 + .02 * i - .005 * i * i, .43, .045 * (i - 2)), Vector3(.13 - .012 * absi(i - 2), .42, .055 * (i - 2)), .007)
			bone(n, Vector3(-.28, .42, 0), Vector3(-.09, .42, 0), .017)
			hoop(n, "gilt", .012, .004, Vector3(.05, .44, .0))
			lamp(n, Color(1, .85, .5), 1.0, 2.5, Vector3(0, .75, 0))
