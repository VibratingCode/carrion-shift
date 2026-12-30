class_name Lore extends Kit
## What the story sets share: tables, crates, plaques, gears, cloth on a line.
static func legs(n: Node3D, f: Variant, x: float, z: float, h: float, r := .024) -> void:
	for a: int in [-1, 1]:
		for b: int in [-1, 1]:
			L(n, f, r, Vector3(a * x, 0, b * z), Vector3(a * x, h, b * z))
static func table(n: Node3D, top: Variant, w: float, d: float, h: float, leg: Variant = "slate") -> void:
	B(n, top, Vector3(w, .045, d), Vector3(0, h - .022, 0))
	B(n, leg, Vector3(w * .9, .06, .03), Vector3(0, h - .08, d * .42))
	B(n, leg, Vector3(w * .9, .06, .03), Vector3(0, h - .08, -d * .42))
	legs(n, leg, w * .44, d * .42, h - .04)
## A wooden box made of boards, with corner posts.
static func box_(n: Node3D, p: Vector3, s: Vector3, k := .17, yaw := 0.0) -> Node3D:
	var h := Node3D.new()
	h.position = p
	h.rotation.y = yaw
	n.add_child(h)
	var rows := maxi(2, int(s.y / .16))
	B(h, wood(k * .6), s * .96, Vector3(0, s.y / 2, 0))
	for i in rows:
		var y := (i + .5) * s.y / rows
		for a: int in [-1, 1]:
			B(h, wood(k * (1 + .12 * sin(i * 3.7 + a))), Vector3(s.x, s.y / rows - .012, .022), Vector3(0, y, a * s.z / 2))
			B(h, wood(k * (1 + .12 * sin(i * 2.3 + a))), Vector3(.022, s.y / rows - .012, s.z), Vector3(a * s.x / 2, y, 0))
	for a: int in [-1, 1]:
		for b: int in [-1, 1]:
			B(h, wood(k * .75), Vector3(.05, s.y, .05), Vector3(a * s.x / 2, s.y / 2, b * s.z / 2))
	return h
## A ring lying flat.
static func hoop(n: Node3D, f: Variant, r: float, th: float, p: Vector3) -> void: R(n, f, r, th, p, Vector3(PI / 2, 0, 0))
static func gear(n: Node3D, f: Variant, r: float, w: float, p: Vector3, rot := Vector3(), teeth := 14) -> void:
	var h := Node3D.new()
	h.position = p
	h.rotation = rot
	n.add_child(h)
	C(h, f, r, w, Vector3(0, -w / 2, 0), Vector3(), 34)
	for i in teeth:
		var a := i * TAU / teeth
		B(h, f, Vector3(r * .2, w, r * .2), Vector3(cos(a) * r * 1.05, 0, sin(a) * r * 1.05), Vector3(0, -a, 0))
	C(h, "satin", r * .22, w * 1.5, Vector3(0, -w * .75, 0))
static func candle_(n: Node3D, p: Vector3, h := .12) -> void: (load("res://scripts/stage/dread.gd") as GDScript).candle(n, p, h)
static func chair(n: Node3D, p: Vector3, yaw := 0.0, f: Variant = null, roll := 0.0) -> Node3D: return (load("res://scripts/stage/scene.gd") as GDScript).chair(n, p, yaw, f, roll)
static func sitter(n: Node3D, p: Vector3, yaw: float, head: Array, arms: Array, f: Variant = "bone") -> Node3D: return (load("res://scripts/stage/scene.gd") as GDScript).sitter(n, p, yaw, head, arms, f)
static func grass(n: Node3D, count: int, r: float, h: float, sd: int) -> void: (load("res://scripts/stage/wild.gd") as GDScript).grassy(n, count, r, h, sd)
static func plate_(n: Node3D, s: String, w: float, h: float, p: Vector3, r := Vector3(), f: Variant = "scrub", ink: Variant = "ink", size := 0.0) -> void:
	var k := Node3D.new()
	k.position = p
	k.rotation = r
	n.add_child(k)
	B(k, f, Vector3(w, h, .02), Vector3())
	T(k, s, size if size > 0 else minf(h * .6, w * 1.6 / maxi(1, s.length())), ink, Vector3(0, 0, .0125))
static func bottle(n: Node3D, c: Color, p: Vector3, h := .26, r := .036) -> void:
	V(n, glass(c, .55), [[0, 0], [0, r], [h * .55, r], [h * .72, r * .4], [h, r * .38], [h, 0]], p, Vector3(), 18)
	C(n, "gilt", r * .44, .02, p + Vector3(0, h, 0), Vector3(), 12)
	C(n, "paper", r * 1.03, h * .25, p + Vector3(0, h * .16, 0), Vector3(), 18)
static func rope(n: Node3D, a: Vector3, b: Vector3, sag := .1, r := .012, f: Variant = "cord") -> void:
	W(n, f, r, [a, a.lerp(b, .25) - Vector3(0, sag * .75, 0), a.lerp(b, .5) - Vector3(0, sag, 0), a.lerp(b, .75) - Vector3(0, sag * .75, 0), b], 7, 24)
static func blood(n: Node3D, w: float, p := Vector3(0, .02, 0)) -> void: paint(n, 22, Vector2(w, w * .85), Color.WHITE, p)
