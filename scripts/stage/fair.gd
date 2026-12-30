extends Lore
## The fair left town. Not all of it did.
static func bulbs(n: Node3D, a: Vector3, b: Vector3, c: int, r := .022) -> void:
	for i in c:
		O(n, ["l_gold", "l_red", "l_cyan", "l_lime"][i % 4], r, a.lerp(b, i / float(maxi(1, c - 1))), Vector3.ONE, 10)
static func tent_(n: Node3D, w: float, d: float, y: float, h: float) -> void:
	for i in 8:
		for s: int in [-1, 1]:
			var x := -w / 2 + (i + .5) * w / 8
			S(n, "medred" if i % 2 else "ivory", [[0, 0], [s * d / 2, -h], [s * d / 2, -h - .16], [s * (d / 2 - .02), -h - .16], [s * (d / 2 - .02), -h + .01], [0, -.02]], w / 8 - .002, Vector3(x, y, 0), Vector3(), .002)
static func build(n: Node3D, id: String) -> void:
	match id:
		"fair_carousel":
			C(n, "medred", 1.4, .16, Vector3(), Vector3(), 50)
			hoop(n, "gilt", 1.4, .02, Vector3(0, .15, 0))
			C(n, "ivory", .22, 2.4, Vector3(0, .16, 0), Vector3(), 30)
			var h := hub(n, ["spin", .22], Vector3(0, .16, 0))
			for i in 6:
				var a := i * TAU / 6
				var k := Node3D.new()
				k.position = Vector3(cos(a) * .98, .75 + .15 * (i % 2), sin(a) * .98)
				k.rotation.y = -a + PI
				h.add_child(k)
				L(k, "gilt", .014, Vector3(0, -.7 - .15 * (i % 2), 0), Vector3(0, 1.62 - .15 * (i % 2), 0))
				if i == 4:
					M(k, "sinew", .16, Vector3(), Vector3(.8, .8, 1.6), .7)
					continue
				var c: Variant = ["ivory", "teal", "ink", "medred", "", "cylblue"][i]
				M(k, c, .19, Vector3(), Vector3(.62, .72, 1.4), .1, i)
				W(k, c, func(t: float) -> float: return .085 - .04 * t, [Vector3(0, .05, .17), Vector3(0, .22, .27), Vector3(0, .34, .32), Vector3(0, .31, .45)], 9, 16)
				for x: int in [-1, 1]:
					for z: int in [-1, 1]:
						W(k, c, .025, [Vector3(x * .07, -.05, z * .17), Vector3(x * .08, -.22, z * .26), Vector3(x * .08, -.36, z * .16)], 7, 10)
				S(k, "gilt", [[-.1, 0], [.1, 0], [.08, .05], [-.09, .08]], .17, Vector3(0, .1, 0), Vector3(), .01)
			V(n, "medred", [[0, 1.5], [.03, 1.52], [.2, 1.48], [.6, .5], [.72, .12], [.86, .05], [.88, 0]], Vector3(0, 2.4, 0), Vector3(), 50)
			for i in 24:
				var a := i * TAU / 24
				O(n, ["l_gold", "l_pink"][i % 2], .028, Vector3(cos(a) * 1.52, 2.46, sin(a) * 1.52), Vector3.ONE, 10)
			lamp(n, Color(1, .7, .4), 2.4, 6, Vector3(0, 2.1, 0))
		"fair_balloons":
			B(n, wood(.15), Vector3(.7, .55, .45), Vector3(0, .45, 0))
			for x: int in [-1, 1]:
				R(n, "gilt", .28, .02, Vector3(x * .38, .28, 0), Vector3(0, PI / 2, 0))
				for i in 8:
					L(n, "gilt", .007, Vector3(x * .38, .28, 0), Vector3(x * .38, .28 + cos(i * TAU / 8) * .27, sin(i * TAU / 8) * .27))
			T(n, "FREE", .14, "gilt", Vector3(0, .48, .235))
			for i in 11:
				var q := Vector3(cos(i * 2.4) * (.12 + .035 * i), 1.6 + .09 * ((i * 5) % 7), sin(i * 2.4) * (.12 + .03 * i))
				var h: Node3D = hub(n, ["rock", .8 + i * .09, .05], Vector3(0, .7, 0))
				V(h, glass([Color(1, .1, .05), Color(1, .75, .05), Color(.1, .5, 1), Color(.95, .2, .6)][i % 4], .8), [[-.02, 0], [0, .02], [.08, .09], [.2, .135], [.3, .12], [.36, .05], [.37, 0]], q - Vector3(0, .7, 0), Vector3(), 20)
				L(h, "medcloth", .002, Vector3(), q - Vector3(0, .72, 0))
		"fair_shooting":
			B(n, "medred", Vector3(2.0, .9, .3), Vector3(0, .45, .5))
			B(n, wood(.2), Vector3(2.1, .05, .45), Vector3(0, .92, .5))
			B(n, "cylblue", Vector3(2.0, 2.0, .04), Vector3(0, 1.0, -.6))
			for x: int in [-1, 1]:
				B(n, "cylblue", Vector3(.04, 2.0, 1.1), Vector3(x * 1.0, 1.0, -.05))
			tent_(n, 2.2, 1.7, 2.5, .45)
			for r_ in 2:
				B(n, "ivory", Vector3(1.9, .04, .08), Vector3(0, 1.05 + r_ * .45, -.5))
				for i in 5:
					if i == 3 and r_ == 0:
						sitter(n, Vector3(.4, .75, -.35), 0, [Vector3(0, .8, 0), 0, 0], [[Vector3(.25, .4, .1), Vector3(.2, .2, .3)], [Vector3(-.25, .4, .1), Vector3(-.2, .2, .3)]])
						continue
					S(n, "dozer", [[-.12, .02], [.08, .0], [.13, .06], [.07, .1], [.1, .16], [.16, .16], [.1, .22], [.04, .22], [0, .12], [-.12, .1]], .02, Vector3(-.75 + i * .37, 1.08 + r_ * .45, -.5), Vector3(0, PI / 2, 0), .004)
			for i in 2:
				L(n, "gun", .013, Vector3(-.5 + i * .9, .97, .3), Vector3(-.4 + i * .9, 1.0, -.1 + .2))
				S(n, "burl", [[-.2, -.04], [.0, -.02], [.0, .02], [-.2, .03]], .04, Vector3(-.5 + i * .9, .98, .48), Vector3(0, PI, 0), .008)
			bulbs(n, Vector3(-1.05, 2.0, .88), Vector3(1.05, 2.0, .88), 13)
			lamp(n, Color(1, .8, .5), 1.8, 4, Vector3(0, 1.9, 0))
		"fair_hammer":
			B(n, "medred", Vector3(.7, .14, .9), Vector3(0, .07, .2))
			C(n, "polymer", .17, .09, Vector3(0, .14, .45))
			B(n, "ivory", Vector3(.36, 2.8, .1), Vector3(0, 1.5, -.15))
			for z: int in [-1, 1]:
				for i in 7:
					T(n, ["WEAK", "SOFT", "FAIR", "GOOD", "STRONG", "MONSTER", "HIM"][i], .055, "ink" if i < 6 else "medred", Vector3(0, .5 + i * .34, -.15 + z * .056), Vector3(0, 0 if z > 0 else PI, 0))
			for x: int in [-1, 1]:
				bulbs(n, Vector3(x * .2, .3, -.09), Vector3(x * .2, 2.8, -.09), 14, .018)
			V(n, "brassy", [[0, .02], [.02, .16], [.08, .14], [.14, .07], [.16, 0]], Vector3(0, 2.9, -.15))
			var h := hub(n, ["slide", 1.1, 1.7], Vector3(.12, .5, -.085))
			O(h, "l_red", .03, Vector3())
			L(n, wood(.2), .02, Vector3(.45, .05, .7), Vector3(.35, .95, .3))
			C(n, wood(.14), .11, .3, Vector3(.33, .97, .15), Vector3(PI / 2, .1, 0))
			blood(n, .5, Vector3(0, .15, .45))
		"fair_teller":
			B(n, wood(.13), Vector3(.75, .9, .65), Vector3(0, .45, 0))
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					B(n, "gilt", Vector3(.05, 1.0, .05), Vector3(x * .35, 1.4, z * .3))
				pane(n, Color(.8, .9, 1), .12, Vector3(.01, .95, .55), Vector3(x * .35, 1.4, 0))
			for z: int in [-1, 1]:
				pane(n, Color(.8, .9, 1), .12, Vector3(.65, .95, .01), Vector3(0, 1.4, z * .3))
			B(n, "medred", Vector3(.85, .16, .75), Vector3(0, 1.97, 0))
			T(n, "SHE KNOWS", .1, "gilt", Vector3(0, 1.94, .385))
			var h := hub(n, ["look", 1.0, .7], Vector3(0, 1.62, -.05))
			O(h, "ivory", .1, Vector3(), Vector3(.9, 1.15, .95))
			V(h, "scarfred", [[-.05, .11], [.03, .115], [.09, .1], [.13, .04], [.14, 0]], Vector3(0, .02, -.01))
			for x: int in [-1, 1]:
				O(h, "l_green", .014, Vector3(x * .034, .01, .088), Vector3.ONE, 10)
			V(n, "scarfred", [[0, .24], [.2, .2], [.45, .12], [.55, .05], [.55, 0]], Vector3(0, .95, -.05))
			O(n, glass(Color(.6, .4, 1), .5), .09, Vector3(0, 1.05, .17))
			V(n, "gilt", [[0, .07], [.03, .06], [.04, 0]], Vector3(0, .94, .17))
			for i in 5:
				B(n, "paper", Vector3(.06, .003, .09), Vector3(-.2 + i * .1, .93, .25), Vector3(0, .2 * i, 0))
			B(n, "_void", Vector3(.2, .03, .01), Vector3(0, .65, .33))
			B(n, "paper", Vector3(.12, .003, .1), Vector3(0, .65, .37))
			T(n, "TODAY", .03, "ink", Vector3(0, .653, .375), Vector3(-PI / 2, 0, 0))
			lamp(n, Color(.7, .4, 1), 1.4, 2.5, Vector3(0, 1.75, .15))
		"fair_clownbox":
			var c := box_(n, Vector3(), Vector3(.7, .6, .7), .2)
			for z: int in [-1, 1]:
				T(c, "?", .4, "gilt", Vector3(0, .32, z * .37), Vector3(0, 0 if z > 0 else PI, 0))
			B(n, "medred", Vector3(.75, .04, .75), Vector3(0, .82, -.52), Vector3(1.35, 0, 0))
			var h := hub(n, ["swing", 2.1, .13], Vector3(0, .5, 0))
			var p := []
			for i in 50:
				p.append(Vector3(cos(i * .9) * .13, i * .015, sin(i * .9) * .13))
			W(h, "satin", .011, p, 6, 220)
			V(h, "hivis", [[.55, .2], [.7, .17], [.9, .08], [.92, 0]])
			O(h, "ivory", .15, Vector3(0, 1.02, 0), Vector3(1, 1.1, .95))
			for x: int in [-1, 1]:
				M(h, "flare", .09, Vector3(x * .15, 1.09, -.02), Vector3(1, 1.1, 1), .8, 3)
				O(h, "_void", .035, Vector3(x * .055, 1.06, .115), Vector3(1, 1.3, .6))
				O(h, "l_red", .009, Vector3(x * .055, 1.055, .14), Vector3.ONE, 8)
				L(h, "hivis", .03, Vector3(x * .1, .82, 0), Vector3(x * .33, .72, .2))
				O(h, "ivory", .05, Vector3(x * .35, .71, .23))
			O(h, "medred", .035, Vector3(0, 1.01, .15))
			W(h, "medred", .016, [Vector3(-.09, .97, .105), Vector3(-.04, .92, .13), Vector3(.04, .92, .13), Vector3(.09, .97, .105)])
			for i in 7:
				S(h, "tooth", [[-.006, 0], [.006, 0], [0, -.025]], .006, Vector3(-.055 + i * .018, .937 - .012 * cos((i - 3) * .5), .142), Vector3(0, PI / 2, 0), .001)
		"fair_popcorn":
			B(n, "medred", Vector3(.75, .75, .5), Vector3(0, .5, 0))
			wheels(n, .3, .2, .09)
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					L(n, "gilt", .016, Vector3(x * .34, .87, z * .22), Vector3(x * .34, 1.55, z * .22))
				pane(n, Color(1, .95, .8), .14, Vector3(.01, .65, .42), Vector3(x * .34, 1.2, 0))
			for z: int in [-1, 1]:
				pane(n, Color(1, .95, .8), .14, Vector3(.66, .65, .01), Vector3(0, 1.2, z * .22))
				T(n, "POPCORN", .12, "gilt", Vector3(0, .58, z * .255), Vector3(0, 0 if z > 0 else PI, 0))
			S(n, "medred", [[-.32, 0], [.32, 0], [.2, .18], [-.2, .18]], .85, Vector3(0, 1.55, 0), Vector3(), .02)
			C(n, "satin", .12, .13, Vector3(0, 1.32, 0))
			L(n, "satin", .008, Vector3(0, 1.45, 0), Vector3(0, 1.56, 0))
			for i in 60:
				M(n, "ivory" if i % 9 else "tooth", .028, Vector3(.3 * sin(i * 2.7), .9 + .16 * fposmod(i * .41, 1) * (1 - absf(sin(i * 2.7)) * .5), .17 * cos(i * 1.7)), Vector3.ONE, 1.2, i, 9)
			lamp(n, Color(1, .8, .4), 1.6, 3, Vector3(0, 1.45, .1))
		"fair_bumper":
			for i in 2:
				var k := Node3D.new()
				k.position = Vector3(-.55 + i * 1.15, 0, .1 - i * .25)
				k.rotation.y = .7 - i * 2.2
				n.add_child(k)
				S(k, "polymer", [[-.62, .1], [.62, .1], [.66, .2], [.62, .28], [-.62, .28], [-.66, .2]], .95, Vector3(), Vector3(), .06)
				S(k, ["cylblue", "medred"][i], [[-.55, .25], [.58, .25], [.5, .5], [.25, .58], [.1, .4], [-.3, .4], [-.4, .75], [-.55, .72]], .78, Vector3(), Vector3(), .05)
				S(k, "hide", [[-.36, .4], [.05, .4], [.05, .46], [-.3, .47], [-.38, .72], [-.42, .7]], .55, Vector3(), Vector3(), .02)
				R(k, "ink", .13, .014, Vector3(0, .68, .18), Vector3(.7, 0, 0))
				L(k, "satin", .016, Vector3(0, .6, -.5), Vector3(0, 2.4, -.5))
				S(k, "coppery", [[-.1, 0], [.1, 0], [.05, .06]], .1, Vector3(0, 2.4, -.5), Vector3(), .004)
				T(k, str(7 + i * 6), .2, "ivory", Vector3(.395, .36, .25), Vector3(0, PI / 2, 0))
				for x: int in [-1, 1]:
					C(k, "l_gold", .045, .02, Vector3(x * .22, .42, .54), Vector3(PI / 2, 0, 0), 16)
			skull(n, Vector3(.68, .55, -.05), .6, .3)
		"fair_mirrors":
			for i in 3:
				var k := Node3D.new()
				k.position = Vector3(-.75 + i * .75, 0, -.12 * absi(i - 1) * -1.6)
				k.rotation.y = .4 - i * .4
				n.add_child(k)
				B(k, "gilt", Vector3(.72, 2.0, .05), Vector3(0, 1.0, 0))
				sheet_(k, "mirror", .6, 1.8, func(x: float, z: float) -> float: return .035 * sin(z * [5.0, 9.0, 3.0][i] + 1.0) + .02 * cos(x * 7), Vector3(0, 1.0, .07), Vector3(PI / 2, 0, 0), 36)
				for q in 8:
					O(k, "l_gold", .02, Vector3(-.3 + (q % 4) * .2, .06 + (q / 4) * 1.88, .05), Vector3.ONE, 10)
				B(k, wood(.14), Vector3(.7, 1.96, .03), Vector3(0, 1.0, -.03))
				B(k, wood(.12), Vector3(.05, .06, .6), Vector3(0, .03, 0))
			for i in 4:
				B(n, "ivred", Vector3(.02, .16, .004), Vector3(-.06 + i * .035, 1.2, .24), Vector3(.25, 0, 0))
		"fair_wheel":
			for z: int in [-1, 1]:
				for x: int in [-1, 1]:
					L(n, "cylblue", .05, Vector3(x * .7, 0, z * .35), Vector3(0, 1.9, z * .28))
				L(n, "cylblue", .03, Vector3(-.35, .95, z * .32), Vector3(.35, .95, z * .32))
			var h := hub(n, ["spinz", .25], Vector3(0, 1.9, 0))
			C(h, "gilt", .1, .7, Vector3(0, 0, -.35), Vector3(PI / 2, 0, 0))
			for z: int in [-1, 1]:
				R(h, "medred", 1.35, .025, Vector3(0, 0, z * .2), Vector3(), 60)
				for i in 8:
					var a := i * TAU / 8
					L(h, "ivory", .016, Vector3(0, 0, z * .2), Vector3(cos(a) * 1.35, sin(a) * 1.35, z * .2))
					O(h, ["l_gold", "l_red"][i % 2], .035, Vector3(cos(a) * 1.35, sin(a) * 1.35, z * .24), Vector3.ONE, 12)
			for i in 8:
				var a := i * TAU / 8
				var q := Vector3(cos(a) * 1.35, sin(a) * 1.35, 0)
				L(h, "satin", .012, q - Vector3(0, 0, .2), q + Vector3(0, 0, .2))
				O(h, ["medred", "teal", "dozer", "cylblue"][i % 4], .13, q, Vector3(1, .8, 1.1), 18)
			B(n, "slate", Vector3(1.7, .08, .9), Vector3(0, .04, 0))
			lamp(n, Color(1, .6, .3), 2.0, 6, Vector3(0, 1.9, .8))
		"fair_ticket":
			B(n, "medred", Vector3(1.0, 1.0, .8), Vector3(0, .5, 0))
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					B(n, "gilt", Vector3(.07, 1.1, .07), Vector3(x * .46, 1.55, z * .36))
			tent_(n, 1.3, 1.2, 2.55, .45)
			B(n, "ivory", Vector3(1.1, .05, .95), Vector3(0, 1.02, 0))
			for x in 7:
				if x != 3:
					L(n, "gilt", .008, Vector3(-.36 + x * .12, 1.05, .38), Vector3(-.36 + x * .12, 2.0, .38))
			T(n, "TICKETS", .16, "gilt", Vector3(0, .62, .41))
			T(n, "ONE WAY", .09, "ivory", Vector3(0, .42, .41))
			T(n, "TICKETS", .16, "gilt", Vector3(0, .55, -.41), Vector3(0, PI, 0))
			C(n, "flare", .08, .05, Vector3(.25, 1.05, .2))
			for i in 9:
				B(n, "flare", Vector3(.05, .002, .09), Vector3(.25 + .04 * sin(i), 1.05 - maxf(0, i - 2) * .1, .3 + mini(i, 3) * .07), Vector3(minf(1.4, i * .4), 0, 0))
			bulbs(n, Vector3(-.6, 2.0, .63), Vector3(.6, 2.0, .63), 9)
			lamp(n, Color(1, .75, .4), 1.7, 4, Vector3(0, 1.8, 0))
		"fair_cannon":
			for x: int in [-1, 1]:
				R(n, "gilt", .42, .035, Vector3(x * .5, .42, -.2), Vector3(0, PI / 2, 0))
				for i in 10:
					L(n, "medred", .016, Vector3(x * .5, .42, -.2), Vector3(x * .5, .42 + cos(i * TAU / 10) * .4, -.2 + sin(i * TAU / 10) * .4))
			L(n, "cast", .04, Vector3(-.55, .42, -.2), Vector3(.55, .42, -.2))
			var k := Node3D.new()
			k.position = Vector3(0, .7, -.2)
			k.rotation.x = -.75
			n.add_child(k)
			V(k, "cylblue", [[-.7, 0], [-.68, .16], [-.6, .26], [1.0, .3], [1.05, .35], [1.12, .35], [1.12, .26], [.3, .24], [.3, 0]], Vector3(), Vector3(PI / 2, 0, 0), 36)
			for i in 6:
				S(k, "gilt", [[0, .09], [.026, .026], [.09, .026], [.04, -.02], [.055, -.08], [0, -.04], [-.055, -.08], [-.04, -.02], [-.09, .026], [-.026, .026]], .01, Vector3(sin(i * 1.05) * .285, cos(i * 1.05) * .285, .1 + .28 * (i % 3)), Vector3(-PI / 2, 0, -i * 1.05), .002)
			for s: int in [-1, 1]:
				S(k, "hide", [[-.1, 0], [.14, 0], [.12, .06], [0, .09], [-.03, .3], [-.1, .3]], .1, Vector3(s * .1, .05, 1.4), Vector3(PI / 2, s * .3, PI), .02)
			T(n, "THE GREAT NOBODY", .07, "gilt", Vector3(.0, .2, .32), Vector3(-.4, 0, 0))
			B(n, "medred", Vector3(1.0, .22, .04), Vector3(0, .22, .28), Vector3(-.4, 0, 0))
