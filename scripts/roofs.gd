class_name Roofs extends Node3D
## Buildings that stand in the open: a roof over part of a map under the sky. Walking in is just walking in.
## From above the roof gives way once he is inside; seen from the ground it stays, with the storeys above it.
const N := 40
const T := 2.0
const H := 2.5
var L: Level
var under := PackedByteArray() # which building covers a tile, 0 for none
var blocks: Array = [] # {mats, node, high, gone, box}
var low: Array = [] # only seen from the ground
static func rects(m: Dictionary) -> Array:
	return m.things.filter(func(t: Dictionary) -> bool: return t.k == "roof")
func at(p: Vector2) -> int:
	var x := floori(p.x / T)
	var y := floori(p.y / T)
	return 0 if x < 0 or y < 0 or x >= N or y >= N else under[x + y * N]
## A way through the wall round a building. The front carries on over it.
func gap(r: Rect2i, x: int, y: int) -> bool:
	var level_ := x >= r.position.x and x < r.end.x
	if level_ == (y >= r.position.y and y < r.end.y):
		return false # a corner
	var u := Vector2i(1, 0) if level_ else Vector2i(0, 1)
	for s: int in [-1, 1]:
		var hit := false
		for k in range(1, 9):
			var q := Vector2i(x, y) + u * s * k
			if q.x < 0 or q.y < 0 or q.x >= N or q.y >= N:
				break
			if L.plan.tiles[q.x + q.y * N] in ["#", "P"]:
				hit = true
				break
		if not hit:
			return false
	return true
func setup(lv: Level) -> void:
	L = lv
	under.resize(N * N)
	var list := rects(lv.plan)
	for i in list.size():
		var r := Made.rect(list[i])
		var some := []
		for y in range(maxi(0, r.position.y - 1), mini(N, r.end.y + 1)):
			for x in range(maxi(0, r.position.x - 1), mini(N, r.end.x + 1)): # the walls round it belong to it
				if r.has_point(Vector2i(x, y)) or lv.plan.tiles[x + y * N] in ["#", "P"] or gap(r, x, y):
					some.append(Vector2i(x, y))
		var id := i + 1
		for c: Vector2i in some: # touching roofs are one building
			var was := under[c.x + c.y * N]
			if was > 0 and was != id:
				for k in N * N:
					if under[k] == was:
						under[k] = id
		for c: Vector2i in some:
			under[c.x + c.y * N] = id
	var used := {}
	for i in list.size():
		var r := Made.rect(list[i])
		var id: int = under[r.position.x + r.position.y * N]
		if not used.has(id):
			used[id] = {t = list[i], cells = []}
	for k in N * N:
		if used.has(under[k]):
			used[under[k]].cells.append(Vector2i(k % N, k / N))
	var n := 0
	var renum := {}
	for id: int in used:
		n += 1
		renum[id] = n
	for k in N * N:
		under[k] = renum.get(under[k], 0)
	for id: int in used:
		raise(used[id].t, used[id].cells)
func mat(kind: int, tint := Color(.3, .3, .3)) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/roof.gdshader")
	m.set_shader_parameter("kind", kind)
	m.set_shader_parameter("tint", tint)
	return m
func put(st: SurfaceTool, m: Material, to: Node3D, shadow := false) -> MeshInstance3D:
	var q := MeshInstance3D.new()
	q.mesh = st.commit()
	q.material_override = m
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	to.add_child(q)
	return q
static func begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st
## A block, written straight into the mesh. A roof has a thousand of them, and asking the graphics card for each one took seconds.
static func brick(st: SurfaceTool, c: Vector3, s: Vector3) -> void:
	for u: Vector3 in [Vector3.RIGHT, Vector3.UP, Vector3.BACK]:
		for k: float in [1.0, -1.0]:
			var n := u * k
			var a := Vector3(u.z, u.x, u.y) * s / 2
			var b := n.cross(Vector3(u.z, u.x, u.y)) * s / 2
			var o := c + n * s / 2
			for v: Vector3 in [o - a - b, o + a + b, o + a - b, o - a - b, o - a + b, o + a + b]:
				st.set_normal(n)
				st.add_vertex(v)
func raise(t: Dictionary, cells: Array) -> void:
	var b := {t = t, gone = 0.0, high = H * int(t.get("up", 0)), mats = []}
	var all := Node3D.new()
	add_child(all)
	var top := Node3D.new()
	all.add_child(top)
	b.top = top
	var has := {}
	for c: Vector2i in cells:
		has[c] = true
	var a := cells[0] as Vector2i
	var z := a
	for c: Vector2i in cells:
		a = a.min(c)
		z = z.max(c)
	var lid := begin()
	var tar := begin()
	var trim := begin()
	var peaked := int(t.get("style", 0)) == 1
	for c: Vector2i in cells:
		var o := Vector3((c.x + .5) * T, H, (c.y + .5) * T)
		brick(lid, o + Vector3(0, .05, 0), Vector3(T, .1, T))
		if not peaked:
			brick(tar, o + Vector3(0, .17, 0), Vector3(T, .1, T))
		for q: Vector2i in Coat.WAYS:
			if has.has(c + q):
				continue
			var along := Vector3(absf(q.y), 0, absf(q.x))
			var out := Vector3(q.x, 0, q.y)
			if not peaked: # a low wall round the edge with a coping on it
				brick(trim, o + out * .9 + Vector3(0, .32, 0), along * T + out.abs() * .2 + Vector3(0, .64, 0))
				brick(trim, o + out * .92 + Vector3(0, .67, 0), along * (T + .1) + out.abs() * .34 + Vector3(0, .09, 0))
			else: # a gutter
				brick(trim, o + out * 1.22 + Vector3(0, .02, 0), along * (T + .3) + out.abs() * .13 + Vector3(0, .14, 0))
	var cm := mat(0)
	b.mats.append(cm)
	put(lid, cm, all)
	var lids := begin()
	for c: Vector2i in cells:
		brick(lids, Vector3((c.x + .5) * T, H + .05, (c.y + .5) * T), Vector3(T, .1, T))
	put(lids, cm, all, true)
	var tm := mat(3, [Color(.3, .29, .27), Color(.12, .1, .09)][int(peaked)])
	b.mats.append(tm)
	put(trim, tm, top)
	if peaked:
		var size := z - a + Vector2i.ONE
		var wide := size.x >= size.y # which way the ridge runs
		var half := (size.y if wide else size.x) * T / 2 + .35
		var long := (size.x if wide else size.y) * T / 2 + .35
		var rise := minf(half * .62, 4.6)
		var mid := Vector3((a.x + z.x + 1) * T / 2, H, (a.y + z.y + 1) * T / 2)
		var turn := Basis(Vector3.UP, 0.0 if wide else PI / 2)
		var g := begin()
		for s: int in [-1, 1]:
			var n := (turn * Vector3(0, half, s * rise)).normalized()
			for v: Vector3 in [Vector3(-long, 0, s * half), Vector3(long, 0, s * half), Vector3(long, rise, 0), Vector3(-long, 0, s * half), Vector3(long, rise, 0), Vector3(-long, rise, 0)]:
				g.set_normal(n)
				g.add_vertex(mid + turn * v)
		var sm := mat(2, [Color(.2, .075, .05), Color(.11, .12, .14), Color(.16, .11, .07)][int(L.plan.seed) % 3])
		sm.set_shader_parameter("up", Vector2(0, 1) if wide else Vector2(1, 0))
		b.mats.append(sm)
		put(g, sm, top)
		var e := begin()
		for s: int in [-1, 1]: # the gable ends
			for v: Vector3 in [Vector3(s * (long - .3), 0, -half + .3), Vector3(s * (long - .3), 0, half - .3), Vector3(s * (long - .3), rise - .18, 0)]:
				e.set_normal(turn * Vector3(s, 0, 0))
				e.add_vertex(mid + turn * v)
		put(e, tm, top)
	else:
		var m := mat(1)
		b.mats.append(m)
		put(tar, m, top)
		var bits := Node3D.new() # what stands on every flat roof
		top.add_child(bits)
		seed(int(L.plan.seed) + cells.size())
		var junk := begin()
		for k in clampi(cells.size() / 28, 1, 7):
			var c: Vector2i = cells[randi() % cells.size()]
			if not has.has(c + Vector2i.RIGHT) or not has.has(c + Vector2i.LEFT) or not has.has(c + Vector2i.UP) or not has.has(c + Vector2i.DOWN):
				continue
			var o := Vector3((c.x + .5) * T, H + .2, (c.y + .5) * T)
			if k % 2 == 0:
				brick(junk, o + Vector3(0, .5, 0), Vector3(1.5, .8, 1.2))
				brick(junk, o + Vector3(0, .96, 0), Vector3(1.6, .1, 1.3))
				for i in 9:
					brick(junk, o + Vector3(-.64 + i * .16, .5, .62), Vector3(.05, .6, .05))
				brick(junk, o + Vector3(1.3, .25, 0), Vector3(1.2, .3, .4))
			else:
				brick(junk, o + Vector3(0, .5, 0), Vector3(.16, 1.0, .16))
				brick(junk, o + Vector3(0, 1.02, 0), Vector3(.36, .08, .36))
		randomize()
		var jm := mat(3, Color(.34, .35, .36))
		b.mats.append(jm)
		put(junk, jm, bits)
	# the storeys above, in whatever the outside walls wear
	if b.high > 0:
		var by := {}
		for f: Array in L.outer:
			var c: Vector2i = f[1]
			if not has.has(c) or has.has(c + (f[2] as Vector2i)):
				continue
			if not by.has(f[3]):
				by[f[3]] = []
			for k in int(t.up):
				by[f[3]].append((f[0] as Transform3D).translated(Vector3(0, H * (k + 1), 0)))
		# above a doorway the front has to carry on too
		for c: Vector2i in cells:
			for q: Vector2i in Coat.WAYS:
				if has.has(c + q) or not L.at(c.x, c.y):
					continue
				var id := 0
				for u: Vector2i in [Vector2i(q.y, q.x), -Vector2i(q.y, q.x)]:
					for k in range(1, 9):
						if id == 0:
							id = Coat.on_wall(L, c.x + u.x * k, c.y + u.y * k, q)
				if not by.has(id):
					by[id] = []
				for k in int(t.up):
					by[id].append(Transform3D(Basis(Vector3.UP, atan2(q.x, q.y)), Vector3((c.x + .5 + q.x * .5) * T, H * (k + 1), (c.y + .5 + q.y * .5) * T)))
		var tall := Node3D.new()
		all.add_child(tall)
		low.append(tall)
		tall.visible = false
		for id: int in by:
			var m := MultiMesh.new()
			m.transform_format = MultiMesh.TRANSFORM_3D
			m.mesh = Coat.sheet(L)
			m.instance_count = by[id].size()
			for i in by[id].size():
				m.set_instance_transform(i, by[id][i])
			var q := MultiMeshInstance3D.new()
			q.multimesh = m
			q.material_override = Coat.skin(L, id) if id > 0 else L.wmat(L.upper[2].wall if not L.upper.is_empty() else Color(.27, .3, .33), 0)
			tall.add_child(q)
	# strip lights, for whoever looks up
	var tubes := begin()
	var some := false
	for p: Vector3 in L.lamps:
		if p.y < 3 and has.has(Vector2i(floori(p.x / T), floori(p.z / T))):
			brick(tubes, Vector3(p.x, H - .03, p.z), Vector3(1.3, .05, .3))
			some = true
	if some:
		var tl := put(tubes, L.wmat(Color(1, .96, .88), 0, 0, Color(1, .96, .88), 3.0), all)
		tl.visible = false
		low.append(tl)
	blocks.append(b)
## Lamps hang lower in here than out there, and closer together.
static func lamps(L: Level) -> void:
	if L.houses == null:
		return
	var u: Roofs = L.houses
	L.lamps = L.lamps.filter(func(p: Vector3) -> bool: return u.at(Vector2(p.x, p.z)) == 0)
	for j in range(2, N - 1, 3):
		for i in range(2 + (j % 2), N - 1, 4):
			if under_(u, i, j) and L.at(i, j):
				L.lamps.append(Vector3((i + .5) * T, 2.25, (j + .5) * T))
static func under_(u: Roofs, i: int, j: int) -> bool:
	return u.under[i + j * N] > 0
## see: from above (0) or from the ground. maker: they stay out of the way while he draws.
func run(p: Vector2, see: int, d: float, maker := false) -> void:
	for q: Node3D in low:
		q.visible = see > 0
	var here := 0
	for r: float in [0.0, .9]:
		for a in 8:
			here = maxi(here, at(p + Vector2.from_angle(a * TAU / 8) * r))
	for i in blocks.size():
		var b: Dictionary = blocks[i]
		var to := 1.0 if maker or see == 0 and here == i + 1 else 0.0
		b.gone = move_toward(b.gone, to, d * 4) if not maker else 1.0
		b.top.position.y = b.high if see > 0 else 0.0
		for m: ShaderMaterial in b.mats:
			m.set_shader_parameter("gone", b.gone)
## A dot for every covered tile, to keep the rain out.
func dry() -> ImageTexture:
	var im := Image.create(N, N, false, Image.FORMAT_L8)
	for k in N * N:
		if under[k] > 0:
			im.set_pixel(k % N, k / N, Color.WHITE)
	return ImageTexture.create_from_image(im)
