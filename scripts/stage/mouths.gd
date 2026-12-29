extends Stage
## Where monsters come out. The piece only shows the place: when, who and how many is in Tale.
static func build(n: Node3D, id: String) -> void:
	match id:
		"sp_mark": # only ever seen in the map maker
			var c := Arms.steel(Color(.1, .01, .01), 0, .5, Color(1, .12, .05) * 2.2)
			R(n, c, .62, .028, Vector3(0, .05, 0), Vector3(PI / 2, 0, 0))
			R(n, c, .4, .016, Vector3(0, .05, 0), Vector3(PI / 2, 0, 0))
			for i in 3:
				var h := hub(n, ["spin", .5], Vector3(0, .05, 0), Vector3(0, i * TAU / 3, 0))
				S(h, c, [[.68, 0], [.86, .07], [.86, -.07]], .02, Vector3(0, 0, 0), Vector3(), .002)
			S(n, c, [[.95, .0], [.7, .12], [.7, -.12]], .03, Vector3(0, .06, .15), Vector3(0, 0, PI / 2), .004)
			V(n, c, [[.3, 0], [.62, .13], [.66, .13], [.9, .05], [.92, 0]])
		"sp_vent":
			B(n, "graphite", Vector3(1.24, 1.06, .02), Vector3(0, .64, .012))
			for x in [-1, 1]:
				B(n, "slate", Vector3(.1, 1.2, .09), Vector3(x * .62, .64, .045))
				for y in [.12, .64, 1.16]:
					O(n, "steel", .018, Vector3(x * .62, y, .094))
			for y in [.09, 1.19]:
				B(n, "slate", Vector3(1.34, .1, .09), Vector3(0, y, .045))
			B(n, K(Color(.004, .004, .005)), Vector3(1.12, .98, .02), Vector3(0, .64, .024))
			for i in 4: # the duct goes on, into the dark
				R(n, K(Color(.05, .05, .055)), .2 + i * .1, .008, Vector3(0, .64, .036 + i * .001))
			# what is left of the grille, torn outwards and hanging by one corner
			var g := Node3D.new()
			g.position = Vector3(-.5, .3, .1)
			g.rotation = Vector3(.32, -.5, .42)
			n.add_child(g)
			for x in [-1, 1]:
				B(g, "steel", Vector3(.05, .92, .03), Vector3(.45 + x * .43, .3, 0))
			for y in [-.14, .74]:
				B(g, "steel", Vector3(.9, .05, .03), Vector3(.45, y, 0))
			for i in 7:
				B(g, "steel", Vector3(.84, .07, .012), Vector3(.45 + (.02 if i % 3 == 0 else 0.0), -.04 + i * .115, 0), Vector3(.7, .06 * sin(i * 2.3), .05 * sin(i * 3.1)))
			for i in 5: # claw marks on the frame
				L(n, "chrome", .006, Vector3(.5 + i * .022, 1.24, .093), Vector3(.62 + i * .022, 1.0, .093))
			paint(n, 22, Vector2(1.3, 1.0), Color.WHITE, Vector3(.1, .036, .72))
		"sp_shaft":
			for a in 4:
				var h := Node3D.new()
				h.rotation.y = a * PI / 2
				n.add_child(h)
				B(h, "slate", Vector3(1.5, .14, .12), Vector3(0, 2.42, .72))
				B(h, "graphite", Vector3(1.34, .5, .03), Vector3(0, 2.72, .66))
				for x in [-1, 1]:
					O(h, "steel", .022, Vector3(x * .6, 2.36, .74))
			B(n, K(Color(.003, .003, .004)), Vector3(1.34, .02, 1.34), Vector3(0, 2.94, 0))
			var h := hub(n, ["rock", 1.3, .07], Vector3(0, 2.4, -.66))
			var g := Node3D.new()
			g.rotation.x = -1.35
			h.add_child(g)
			for x in [-.6, .6]:
				B(g, "steel", Vector3(.06, .035, 1.24), Vector3(x, 0, -.62))
			for z in [-.02, -1.22]:
				B(g, "steel", Vector3(1.26, .035, .06), Vector3(0, 0, z))
			for i in 9:
				B(g, "steel", Vector3(.02, .03, 1.2), Vector3(-.48 + i * .12, 0, -.62))
			for i in 5:
				W(n, "black", .016, [Vector3(-.4 + i * .2, 2.6, .3), Vector3(-.36 + i * .19, 2.2, .26 + .03 * i), Vector3(-.4 + i * .21, 1.95 + .11 * sin(i * 2.0), .32)], 8, 18)
			for i in 4:
				W(n, "gut", func(t: float) -> float: return .022 * (1 - t) + .006, [Vector3(.3 - i * .2, 2.5, -.2 + i * .12), Vector3(.3 - i * .2, 2.1 - i * .07, -.18 + i * .12)], 8, 14)
			paint(n, 22, Vector2(1.6, 1.6), Color.WHITE, Vector3(0, .034, 0))
		"sp_hatch":
			B(n, K(Color(.003, .003, .004)), Vector3(1.3, .012, 1.3), Vector3(0, .012, 0))
			for a in 4:
				var h := Node3D.new()
				h.rotation.y = a * PI / 2
				n.add_child(h)
				B(h, "hazard", Vector3(1.62, .05, .16), Vector3(0, .03, .73))
				B(h, "steel", Vector3(1.3, .03, .03), Vector3(0, .04, .64))
			for i in 4: # rungs, going down
				L(n, "steel", .018, Vector3(-.25, .024, -.56 + i * .11), Vector3(.25, .024, -.56 + i * .11))
			var g := Node3D.new()
			g.position = Vector3(.72, .05, 0)
			g.rotation = Vector3(0, .12, 1.12)
			n.add_child(g)
			B(g, "slate", Vector3(1.34, .05, 1.34), Vector3(.67, 0, 0))
			B(g, "rust", Vector3(1.2, .02, 1.2), Vector3(.67, -.034, 0))
			for z in [-.45, 0, .45]:
				B(g, "slate", Vector3(1.24, .05, .06), Vector3(.67, -.045, z))
			R(g, "steel", .16, .02, Vector3(.67, .07, 0))
			for z in [-.5, .5]:
				C(g, "steel", .035, .2, Vector3(0, 0, z - .1), Vector3(PI / 2, 0, 0))
			for i in 4:
				B(g, "chrome", Vector3(.3, .004, .012), Vector3(.9, -.047, -.1 + i * .05), Vector3(0, .3, 0))
			paint(n, 22, Vector2(1.9, 1.9), Color.WHITE, Vector3(-.1, .034, .2))
		"sp_burrow":
			var dirt := K(Color(.09, .062, .042), 1.0)
			C(n, K(Color(.004, .002, .002)), .62, .02, Vector3(0, .015, 0))
			for i in 17:
				var a := i * TAU / 17
				var r := .74 + .09 * sin(i * 2.7)
				M(n, dirt, .2 + .07 * absf(sin(i * 1.9)), Vector3(cos(a) * r, .03, sin(a) * r), Vector3(1.2, .8, 1.2), .5, i, 18)
			for i in 9:
				var a := i * TAU / 9 + .2
				W(n, "flesh", func(t: float) -> float: return .05 * (1 - t) + .012, [Vector3(cos(a) * .5, -.02, sin(a) * .5), Vector3(cos(a) * .72, .17, sin(a) * .72), Vector3(cos(a + .2) * 1.0, .05, sin(a + .2) * 1.0), Vector3(cos(a + .35) * 1.25, .02, sin(a + .35) * 1.25)], 9, 22)
			for i in 12:
				var a := i * 2.4
				M(n, K(Color(.16, .15, .14)), .05 + .03 * sin(i), Vector3(cos(a) * (1.0 + .1 * (i % 3)), .03, sin(a) * (1.0 + .1 * (i % 3))), Vector3.ONE, .4, i, 10)
			lamp(n, Color(1, .1, .04), .7, 2.6, Vector3(0, .15, 0))
		"sp_door":
			B(n, K(Color(.003, .003, .004)), Vector3(1.3, 2.2, .02), Vector3(0, 1.1, .012))
			for x in [-1, 1]:
				B(n, "slate", Vector3(.14, 2.3, .14), Vector3(x * .7, 1.15, .07))
			B(n, "slate", Vector3(1.54, .16, .14), Vector3(0, 2.32, .07))
			B(n, "hazard", Vector3(1.26, .05, .02), Vector3(0, 2.3, .146))
			# two leaves, bent apart from the inside
			for x in [-1, 1]:
				var d := Node3D.new()
				d.position = Vector3(x * .62, 1.1, .1)
				d.rotation = Vector3(.03 * x, x * .75, .03)
				n.add_child(d)
				B(d, "steel", Vector3(.46, 2.14, .045), Vector3(-x * .22, 0, 0))
				B(d, "graphite", Vector3(.34, .7, .02), Vector3(-x * .22, .5, .026))
				B(d, "graphite", Vector3(.34, .7, .02), Vector3(-x * .22, -.5, .026))
				for i in 6: # the torn edge
					S(d, "steel", [[0, -.09], [.13 + .05 * sin(i * 2.0 + x), .02], [0, .11]], .02, Vector3(-x * .44, -.9 + i * .35, .01), Vector3(0, -x * PI / 2 + .3 * x, 0), .002)
				for i in 4:
					L(d, "chrome", .006, Vector3(-x * .1 - x * i * .05, .3, .026), Vector3(-x * .16 - x * i * .05, -.25, .026))
			var h := hub(n, ["blink", .8, .0], Vector3(0, 2.52, .08))
			O(h, "l_red", .06, Vector3())
			lamp(h, Color(1, .08, .04), 1.4, 5, Vector3(0, -.1, .3))
			C(n, "black", .08, .05, Vector3(0, 2.44, .08))
			paint(n, 22, Vector2(1.5, 1.5), Color.WHITE, Vector3(0, .035, .8))
