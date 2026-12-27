class_name Yard extends Object
## Furniture and litter for the endless store and the yellow rooms. Each entry: [name on the tag, price].
const STORE := {sofa = ["SLÖMPA", 249], table = ["VINGLA", 59], lamp = ["BLÄNDA", 24], plant = ["DÖNDE", 9], bed = ["GNISSLA", 179], drawers = ["FASTNA", 89], armchair = ["SJUNKA", 119]}
const ROOMS := ["chair", "telly", "cabinet"]
const BEYOND := ["cone", "pallet", "lounger", "float", "suitcase", "trolley", "feast", "gift", "gurney", "boards"] # what stands about further in
static func paint(c: Color, r := .7, m := 0.0, glow := Color.BLACK) -> StandardMaterial3D: return Arms.steel(c, m, r, glow)
static func b(n: Node3D, s: Vector3, at: Vector3, mt: Material, rx := 0.0) -> void: Arms.part(n, Arms.block(s.x, s.y, s.z), mt, at, rx)
static func t(n: Node3D, r: float, h: float, at: Vector3, mt: Material, r2 := -1.0) -> void: Arms.part(n, Arms.tube(r, h, r2), mt, at)
static func make(k: String) -> Node3D:
	var n := Node3D.new(); var wood := paint(Color(.62, .43, .24), .55); var white := paint(Color(.82, .81, .78), .4); var dark := paint(Color(.05, .05, .055), .5)
	match k:
		"sofa", "armchair":
			var w := 1.7 if k == "sofa" else .85; var c := paint(Color(.1, .25, .34) if k == "sofa" else Color(.55, .16, .08), .95)
			b(n, Vector3(w, .26, .78), Vector3(0, .28, 0), c); b(n, Vector3(w, .52, .2), Vector3(0, .62, -.34), c, -.14)
			for s in [-1, 1]: b(n, Vector3(.16, .46, .8), Vector3(s * (w / 2 - .02), .4, 0), c)
			for i in 2 if k == "sofa" else 1: b(n, Vector3(.68, .14, .58), Vector3((i - .5) * .74 if k == "sofa" else 0.0, .47, .06), c); b(n, Vector3(.36, .3, .12), Vector3((i - .5) * .95 if k == "sofa" else 0.0, .66, -.16), paint(Color(.8, .6, .1), .95), -.3)
			for x in [-1, 1]: for z in [-1, 1]: t(n, .025, .16, Vector3(x * (w / 2 - .1), .08, z * .3), wood)
		"table":
			t(n, .62, .05, Vector3(0, .72, 0), wood); t(n, .05, .68, Vector3(0, .36, 0), white); t(n, .3, .04, Vector3(0, .02, 0), white)
			t(n, .09, .05, Vector3(.2, .77, .1), white, .06); t(n, .05, .2, Vector3(-.15, .84, -.1), paint(Color(.1, .4, .3), .15), .03)
		"lamp": t(n, .2, .03, Vector3(0, .015, 0), dark); t(n, .018, 1.5, Vector3(0, .76, 0), dark); t(n, .26, .3, Vector3(0, 1.58, 0), paint(Color(.95, .85, .65), .8, 0, Color(1, .75, .4) * 1.4), .17)
		"plant":
			t(n, .15, .28, Vector3(0, .14, 0), white, .2)
			for i in 11: var a := i * 2.4; var l := MeshInstance3D.new(); l.mesh = Forge.horn(Vector3(0, .26, 0), Vector3(cos(a) * .16, .75 + .05 * (i % 3), sin(a) * .16), Vector3(cos(a) * .5, .7 + .1 * (i % 4), sin(a) * .5), .045); l.material_override = paint(Color(.06, .22 + .03 * (i % 3), .05), .5); n.add_child(l)
		"bed":
			b(n, Vector3(1.3, .2, 1.7), Vector3(0, .24, 0), wood); b(n, Vector3(1.24, .2, 1.64), Vector3(0, .42, 0), white); b(n, Vector3(1.3, .12, 1.05), Vector3(0, .5, .32), paint(Color(.12, .2, .4), .95)); b(n, Vector3(1.36, .85, .07), Vector3(0, .43, -.86), wood)
			for s in [-1, 1]: b(n, Vector3(.52, .13, .34), Vector3(s * .3, .57, -.58), white, .12)
		"drawers":
			b(n, Vector3(.9, 1.0, .46), Vector3(0, .52, 0), wood)
			for i in 4: b(n, Vector3(.82, .21, .03), Vector3(0, .16 + i * .24, .235), white); b(n, Vector3(.16, .025, .03), Vector3(0, .19 + i * .24, .26), dark)
		"chair":
			var c := paint(Color(.17, .13, .1), .95); b(n, Vector3(.48, .08, .48), Vector3(0, .48, 0), c); b(n, Vector3(.44, .5, .07), Vector3(0, .82, -.24), c, -.12); t(n, .03, .3, Vector3(0, .3, 0), dark)
			for i in 5: var a := i * TAU / 5; b(n, Vector3(.05, .04, .3), Vector3(sin(a) * .15, .1, cos(a) * .15), dark); n.get_child(-1).rotation.y = a; t(n, .035, .05, Vector3(sin(a) * .28, .035, cos(a) * .28), dark)
		"telly":
			b(n, Vector3(.7, .5, .5), Vector3(0, .5, 0), paint(Color(.1, .09, .08), .6)); b(n, Vector3(.52, .38, .02), Vector3(-.05, .52, .255), paint(Color(.02, .03, .03), .1, 0, Color(.25, .4, .45) * .9)); b(n, Vector3(.8, .24, .56), Vector3(0, .12, 0), wood)
			for i in 2: t(n, .022, .03, Vector3(.29, .62 - i * .09, .255), white)
		"cabinet":
			b(n, Vector3(.5, 1.3, .6), Vector3(0, .66, 0), paint(Color(.34, .33, .26), .5, .5))
			for i in 4: b(n, Vector3(.44, .28, .02), Vector3(0, .18 + i * .31, .305), paint(Color(.4, .39, .31), .45, .5)); b(n, Vector3(.14, .03, .04), Vector3(0, .24 + i * .31, .325), dark)
		"flatpack": # what you are looking for in the store
			var card := paint(Color(.55, .36, .17), .9); b(n, Vector3(1.15, .16, .5), Vector3(0, .5, 0), card); b(n, Vector3(1.16, .17, .09), Vector3(0, .5, 0), paint(Color(.9, .75, .1), .4, 0, Color(1, .8, .1) * .9)); b(n, Vector3(.3, .01, .2), Vector3(.35, .585, .12), white)
		"fuse": # and in the yellow rooms
			t(n, .11, .42, Vector3(0, .5, 0), paint(Color(.7, .75, .7), .1, 0, Color(.3, 1, .7) * 1.2)); for y in [.27, .73]: t(n, .135, .1, Vector3(0, y, 0), paint(Color(.6, .42, .12), .25, .9))
		"meatballs":
			t(n, .24, .03, Vector3(0, .04, 0), white, .16)
			for i in 7: var a := i * TAU / 6; Arms.part(n, Forge.ball(.055, Vector3.ONE, 14), paint(Color(.2, .075, .03), .35), Vector3(cos(a) * .1 * float(i < 6), .1 + .05 * float(i == 6), sin(a) * .1 * float(i < 6)))
			t(n, .012, .16, Vector3(.0, .24, 0), wood); b(n, Vector3(.1, .065, .005), Vector3(.05, .3, 0), paint(Color(.05, .2, .6), .6, 0, Color(.05, .2, .6) * .4))
		"almond": t(n, .085, .26, Vector3(0, .14, 0), paint(Color(.75, .8, .78), .08), .075); t(n, .035, .08, Vector3(0, .3, 0), white); t(n, .088, .11, Vector3(0, .14, 0), paint(Color(.75, .45, .15), .5, 0, Color(1, .6, .2) * .4), .083)
		"car0", "car1", "car2": # nobody is coming back for it
			var c: String = {car0 = "furnace", car1 = "slate", car2 = "sand"}[k]; var S := func(o: Array, w: float, f: String, x := 0.0) -> void: Smith.on(n, Smith.slab(o, w, .05, .07), f, Vector3(x, 0, 0))
			S.call([[-1.95, .34], [1.9, .34], [1.98, .5], [1.92, .74], [1.0, .86], [-.95, .9], [-1.9, .86], [-2.0, .6]], 1.68, c); S.call([[-1.15, .84], [.95, .82], [.4, 1.3], [-.65, 1.34]], 1.44, "ink"); S.call([[-.72, 1.29], [.46, 1.26], [.36, 1.35], [-.62, 1.38]], 1.3, c)
			for z in [[-.98, -.62, .86, 1.31], [.9, .42, .84, 1.28], [-.12, -.1, .86, 1.32]]: for x in [-.7, .7]: Smith.on(n, Forge.sweep([Vector3(x * 1.02, z[2], z[0]), Vector3(x * .95, (z[2] + z[3]) / 2, (z[0] + z[1]) / 2), Vector3(x * .9, z[3], z[1])], .035, 8, 8), c)
			for x in [-.8, .8]: for z in [-1.22, 1.22]:
				Smith.on(n, Smith.turn([[-.1, .17], [-.1, .29], [-.06, .33], [.06, .33], [.1, .29], [.1, .17]], 26, .015), "polymer", Vector3(x, .33 if k != "car1" or z < 0 else .24, z), Vector3(0, PI / 2, 0)); Smith.on(n, Smith.turn([[-.11, 0], [-.11, .18], [.11, .18], [.11, 0]], 16, .01), "satin", Vector3(x, .33, z), Vector3(0, PI / 2, 0))
			for x in [-.6, .6]: Smith.on(n, Smith.bar(.32, .13, .05, .01), "ceramic", Vector3(x, .64, 1.95)); Smith.on(n, Smith.bar(.3, .12, .05, .01), "crimson", Vector3(x, .68, -1.97)); Smith.on(n, Smith.bar(.16, .1, .07, .02), "ink", Vector3(x * 1.55, .95, .62)); Smith.on(n, Smith.bar(.03, .03, .16, .006), "satin", Vector3(x * 1.41, .76, -.2))
			for z in [-2.0, 1.97]: Smith.on(n, Smith.bar(1.6, .13, .1, .03), "park", Vector3(0, .44, z)); Smith.on(n, Smith.bar(.44, .1, .02, .004), "stencil", Vector3(0, .5, z * 1.035))
			Smith.on(n, Smith.bar(.9, .07, .03, .01), "ink", Vector3(0, .6, 1.97)); Smith.weld(n)
		"cone": Smith.on(n, Smith.turn([[0, .2], [.03, .2], [.05, .13], [.62, .035], [.64, 0]], 26, .006), "flare", Vector3(), Vector3(-PI / 2, 0, 0)); Smith.on(n, Smith.turn([[.28, .092], [.42, .07]], 26, .004), "ceramic", Vector3(0, .012, 0), Vector3(-PI / 2, 0, 0)); Smith.on(n, Smith.bar(.44, .04, .44, .01), "polymer", Vector3(0, .02, 0))
		"pallet":
			for y in 3:
				for i in 5: Smith.on(n, Smith.bar(1.1, .025, .16, .004), "hide", Vector3(0, .13 + y * .16, -.42 + i * .21))
				for x in [-.48, 0, .48]: Smith.on(n, Smith.bar(.1, .1, 1.0, .006), "hide", Vector3(x, .06 + y * .16, 0))
			Smith.weld(n)
		"battery": # in the car park
			Smith.on(n, Smith.bar(.46, .32, .26, .02, .02), "ink", Vector3(0, .5, 0)); Smith.on(n, Smith.bar(.48, .05, .28, .01), "alert", Vector3(0, .68, 0)); for x in [-.15, .15]: Smith.on(n, Forge.rod(.028, .08), "brassy", Vector3(x, .74, .05), Vector3(PI / 2, 0, 0)); Smith.on(n, Forge.ball(.03), "l_red" if x > 0 else "l_blue", Vector3(x, .79, .05))
			Smith.on(n, Forge.sweep([Vector3(-.2, .7, 0), Vector3(-.12, .9, 0), Vector3(.12, .9, 0), Vector3(.2, .7, 0)], .016, 8, 20), "polymer"); Smith.on(n, Smith.bar(.3, .14, .01, .003), "hazard", Vector3(0, .5, .135))
		"valve": # in the tunnels
			Smith.on(n, Forge.rod(.09, .9), "scrap", Vector3(0, .45, 0), Vector3(PI / 2, 0, 0)); Smith.on(n, Forge.rod(.15, .07), "cast", Vector3(0, .05, 0), Vector3(PI / 2, 0, 0)); Smith.on(n, Forge.ball(.17, Vector3(1, .8, 1)), "cast", Vector3(0, .86, 0)); Smith.on(n, Forge.rod(.03, .3), "satin", Vector3(0, 1.05, 0), Vector3(PI / 2, 0, 0))
			var w := Node3D.new(); w.name = "Wheel"; w.position.y = 1.2; n.add_child(w); Smith.on(w, Forge.ring(.27, .028), "alert", Vector3(), Vector3(PI / 2, 0, 0)); for i in 5: Smith.on(w, Smith.bar(.27, .025, .03, .005), "alert", Vector3(cos(i * TAU / 5) * .13, 0, sin(i * TAU / 5) * .13), Vector3(0, -i * TAU / 5, 0))
		"plug": # at the bottom of the pools
			Smith.on(n, Smith.turn([[0, .16], [.05, .19], [.12, .17], [.13, 0]], 26, .008), "polymer", Vector3(0, .06, 0), Vector3(-PI / 2, 0, 0)); for i in 9: Smith.on(n, Forge.ring(.045, .012, 16), "satin", Vector3(0, .22 + i * .07, 0), Vector3(0, (i % 2) * PI / 2, 0))
			Smith.on(n, Forge.ring(.11, .02, 28), "brassy", Vector3(0, .95, 0))
		"key": # in the hotel
			Smith.on(n, Forge.ring(.085, .02, 28), "brassy", Vector3(0, .95, 0)); Smith.on(n, Forge.rod(.02, .36), "brassy", Vector3(0, .69, 0), Vector3(PI / 2, 0, 0)); for y in [.54, .62]: Smith.on(n, Smith.bar(.11, .035, .02, .004), "brassy", Vector3(.055, y, 0))
			Smith.on(n, Smith.bar(.17, .27, .03, .02, .02), "crimson", Vector3(.2, .8, 0), Vector3(0, 0, .35)); Smith.on(n, Smith.bar(.1, .1, .035, .004), "gilt", Vector3(.2, .8, 0), Vector3(0, 0, .35))
		"cake": # in the party rooms
			Smith.on(n, Smith.turn([[0, .42], [.03, .44], [.05, .1], [.45, .07], [.47, .4], [.5, .42], [.52, 0]], 36, .008), "ceramic", Vector3(), Vector3(-PI / 2, 0, 0))
			for q in [[.52, .36, "pearl"], [.74, .25, "hymn"]]: Smith.on(n, Smith.turn([[0, q[1]], [.2, q[1]], [.22, q[1] - .03], [.22, 0]], 36, .012), q[2] if q[2] != "hymn" else "shellred", Vector3(0, q[0], 0), Vector3(-PI / 2, 0, 0)); for i in 12: Smith.on(n, Forge.ball(.035, Vector3.ONE, 12), "ceramic", Vector3(cos(i * TAU / 12) * q[1], q[0] + .21, sin(i * TAU / 12) * q[1]))
			for i in 6: var a := i * TAU / 6; Smith.on(n, Forge.rod(.013, .16), "glacier", Vector3(cos(a) * .15, 1.04, sin(a) * .15), Vector3(PI / 2, 0, 0)); Smith.on(n, Forge.ball(.02, Vector3(1, 2, 1), 10), "l_amber", Vector3(cos(a) * .15, 1.15, sin(a) * .15)).name = "Fire%d" % i
		"lounger":
			var rail := "ceramic"; for x in [-.3, .3]: Smith.on(n, Forge.sweep([Vector3(x, .3, .85), Vector3(x, .32, -.2), Vector3(x, .75, -.8)], .022, 8, 20), rail); for z in [.6, -.25]: Smith.on(n, Forge.rod(.02, .3), rail, Vector3(x, .15, z), Vector3(PI / 2, 0, 0))
			for i in 11: var z := .78 - i * .15; Smith.on(n, Smith.bar(.6, .018, .11, .004), "glacier" if i % 2 else "polar", Vector3(0, .335 + maxf(0, -.2 - z) * .72, z), Vector3(.62 if z < -.2 else 0.0, 0, 0))
			Smith.weld(n)
		"float":
			Smith.on(n, Forge.ring(.36, .13, 36), "ceramic", Vector3(0, .14, 0), Vector3(PI / 2, 0, 0)); for i in 6: var a := i * TAU / 6; Smith.on(n, Forge.ball(.137, Vector3(.7, 1, 1.0), 18), "shellred", Vector3(cos(a) * .36, .14, sin(a) * .36), Vector3(0, -a + PI / 2, 0))
			Smith.weld(n)
		"suitcase":
			for q in [[0.0, .2, .62, .36, "hide"], [.02, .47, .5, .26, "oxblood"]]: Smith.on(n, Smith.bar(q[2] * 1.2, q[3] * .8, .42, .03, .03), q[4], Vector3(q[0], q[1], 0), Vector3(0, .2 * q[0] * 20, 0)); for x in [-.2, .2]: Smith.on(n, Smith.bar(.04, q[3] * .83, .43, .006), "ink", Vector3(q[0] + x, q[1], 0)); Smith.on(n, Smith.bar(.07, .06, .03, .006), "brassy", Vector3(q[0] + x * .6, q[1] + .05, .225))
			Smith.weld(n)
		"trolley": # for the bags
			Smith.on(n, Smith.bar(.8, .05, 1.1, .02), "crimson", Vector3(0, .24, 0)); for x in [-.36, .36]: Smith.on(n, Forge.sweep([Vector3(x, .26, -.5), Vector3(x, 1.3, -.5), Vector3(x, 1.75, 0), Vector3(x, 1.3, .5), Vector3(x, .26, .5)], .022, 10, 40), "gilt"); for z in [-.42, .42]: Smith.on(n, Smith.turn([[-.03, .04], [-.03, .1], [.03, .1], [.03, .04]], 18, .008), "polymer", Vector3(x, .1, z), Vector3(0, PI / 2, 0))
			Smith.on(n, Forge.rod(.018, .74), "gilt", Vector3(0, 1.68, 0), Vector3(0, PI / 2, 0)); Smith.on(n, Smith.bar(.6, .36, .3, .03, .03), "oxblood", Vector3(0, .45, -.2)); Smith.on(n, Smith.bar(.5, .3, .26, .03, .03), "hide", Vector3(.05, .42, .22), Vector3(0, .2, 0)); Smith.weld(n)
		"feast":
			Smith.on(n, Smith.turn([[0, .62], [.62, .6], [.7, .66], [.73, .66], [.74, 0]], 44, .01), "ceramic", Vector3(), Vector3(-PI / 2, 0, 0)); Smith.on(n, Smith.turn([[.735, .3], [.75, .3], [.755, 0]], 40, .004), "shellred", Vector3(), Vector3(-PI / 2, 0, 0))
			for i in 5: var a := i * TAU / 5; Smith.on(n, Smith.turn([[0, .06], [.18, 0]], 16, .003), ["hymn", "glacier", "comb", "flare", "polar"][i], Vector3(cos(a) * .46, .75, sin(a) * .46), Vector3(-PI / 2, 0, 0)); Smith.on(n, Forge.lathe([[0, 0], [0, .1], [.012, .12]], 20), "pearl", Vector3(cos(a + .5) * .44, .76, sin(a + .5) * .44), Vector3(-PI / 2, 0, 0))
			Smith.on(n, Forge.lump(.13, Vector3(1.2, .6, 1), .4), "flesh", Vector3(0, .82, 0)); Smith.weld(n)
		"gift":
			for q in [[-.12, .22, .44, "hymn", "gilt"], [.24, .14, .28, "polar", "ceramic"], [-.08, .56, .26, "comb", "shellred"]]: Smith.on(n, Smith.bar(q[2], q[2], q[2], .01), q[3] if q[3] != "hymn" else "crimson", Vector3(q[0], q[1], q[0] * .4), Vector3(0, q[0] * 2, 0)); Smith.on(n, Smith.bar(q[2] * 1.02, q[2] * 1.02, .06, .004), q[4], Vector3(q[0], q[1], q[0] * .4), Vector3(0, q[0] * 2, 0)); Smith.on(n, Forge.ring(.06, .016, 18), q[4], Vector3(q[0], q[1] + q[2] * .6, q[0] * .4), Vector3(0, .6, 0))
			Smith.weld(n)
		"gurney":
			for x in [-.36, .36]: Smith.on(n, Forge.sweep([Vector3(x, .62, -.9), Vector3(x, .62, .9)], .025, 8, 4), "satin"); Smith.on(n, Forge.sweep([Vector3(x, .85, -.6), Vector3(x, .85, .5)], .018, 8, 4), "satin"); for z in [-.75, .75]: Smith.on(n, Forge.sweep([Vector3(x, .62, z), Vector3(x * .9, .15, z * .8)], .02, 8, 4), "satin"); Smith.on(n, Smith.turn([[-.025, .02], [-.025, .08], [.025, .08], [.025, .02]], 16, .006), "polymer", Vector3(x * .9, .08, z * .8), Vector3(0, PI / 2, 0))
			Smith.on(n, Smith.bar(.72, .13, 1.75, .04, .04), "scrub", Vector3(0, .7, 0)); Smith.on(n, Smith.bar(.5, .1, .32, .04, .04), "ceramic", Vector3(0, .81, -.66)); Smith.on(n, Forge.lump(.3, Vector3(1, .16, 1.6), .3), "ivred", Vector3(.05, .765, .1)); for z in [-.2, .4]: Smith.on(n, Smith.bar(.78, .02, .07, .004), "strapping", Vector3(0, .78, z))
			Smith.weld(n)
		"boards": # somebody hoped this would hold
			for x in [-.8, .8]: Smith.on(n, Smith.bar(.1, 1.7, .1, .01), "hide", Vector3(x, .85, 0)); Smith.on(n, Smith.bar(.1, .1, .9, .01), "hide", Vector3(x, .05, 0))
			for i in 6: Smith.on(n, Smith.bar(1.95, .2, .045, .006), "hide" if i % 2 else "burl", Vector3(.03 * (i % 3), .2 + i * .27, .06 * (1 if i % 2 else -1)), Vector3(0, 0, .05 * sin(i * 2.3)))
			Smith.weld(n)
	return n
