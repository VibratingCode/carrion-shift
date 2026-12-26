class_name Yard extends Object
## Furniture and litter for the endless store and the yellow rooms. Each entry: [name on the tag, price].
const STORE := {sofa = ["SLÖMPA", 249], table = ["VINGLA", 59], lamp = ["BLÄNDA", 24], plant = ["DÖNDE", 9], bed = ["GNISSLA", 179], drawers = ["FASTNA", 89], armchair = ["SJUNKA", 119]}
const ROOMS := ["chair", "telly", "cabinet"]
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
	return n
