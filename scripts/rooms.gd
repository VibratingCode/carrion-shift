class_name Rooms
## The places behind the yellow rooms: how each one is laid out, and what is bolted to its walls.
## Styles: 5 car park, 6 pipe tunnels, 7 pool rooms, 8 hotel, 9 party rooms, 10 the red corridor, 11 the Landlord's own room.
const N := 40
const TOP := {5: 3.6, 6: 3.0, 7: 4.4, 8: 3.1, 9: 3.6, 10: 3.0, 11: 7.0}
const DEEP := .8 # how far down the bottom of a basin is
static func shut_(L: Level, x: int, y: int, k := 0) -> void: if x > 0 and y > 0 and x < N - 1 and y < N - 1: L.open[x + y * N] = 0; L.what[x + y * N] = k
static func plan(L: Level) -> void:
	if L.style < 10: for j in 3: for i in 3: L.rooms.append(Rect2i(1 + i * 13, 1 + j * 13, 12, 12))
	match L.style:
		5: park(L)
		6: pipes(L)
		7: pools(L)
		8: hotel(L)
		9: party(L)
		10: corridor(L); return
		11:
			L.rooms.append(Rect2i(7, 7, 26, 26)); L.carve(L.rooms[0])
			for p in [[12, 12], [26, 12], [12, 26], [26, 26]]: for j in 2: for i in 2: L.open[p[0] + i + (p[1] + j) * N] = 0
			return
	for r in [0, 8]: L.carve(Rect2i(L.rooms[r].position + Vector2i(3, 3), Vector2i(6, 6)))
	L.join()
	var whole := []
	for c: Array in L.cars: # a car somebody had to be let through is not there any more
		if c[0].all(func(q: Vector2i) -> bool: return not L.at(q.x, q.y)): whole.append(c)
		else: for q: Vector2i in c[0]: L.open[q.x + q.y * N] = 1
	L.cars = whole
static func park(L: Level) -> void:
	L.carve(Rect2i(1, 1, N - 2, N - 2))
	for b in 7: for a in 7: if randf() > .1: shut_(L, 4 + a * 5, 4 + b * 5)
	for k in 9:
		var x := 4 + randi_range(0, 6) * 5; var y := 4 + randi_range(0, 6) * 5; var across := randf() < .5
		for q in randi_range(3, 5): shut_(L, x + (q if across else 0), y + (0 if across else q))
	for b in 7: for a in 7: for s in 2: # bays between the pillars
		if randf() > .36: continue
		var x := 5 + a * 5 + s * 2; var y := 5 + b * 5; var c := [Vector2i(x, y), Vector2i(x, y + 1)] if (a + b) % 2 else [Vector2i(y, x), Vector2i(y + 1, x)]
		if c.any(func(q: Vector2i) -> bool: return not L.at(q.x, q.y) or q.x > 37 or q.y > 37): continue
		if c.any(func(q: Vector2i) -> bool: return L.rooms[0].grow(-3).has_point(q) or L.rooms[8].grow(-3).has_point(q)): continue
		for q: Vector2i in c: shut_(L, q.x, q.y, 8)
		L.cars.append([c, Vector2(c[0] + c[1] + Vector2i.ONE) * Level.T / 2, 0.0 if (a + b) % 2 else PI / 2])
static func pipes(L: Level) -> void:
	var cell := func(c: Vector2i) -> Vector2i: return Vector2i(1 + c.x * 4, 1 + c.y * 4)
	var dig := func(a: Vector2i, b: Vector2i) -> void: var p: Vector2i = cell.call(a); var q: Vector2i = cell.call(b); var o := Vector2i(mini(p.x, q.x), mini(p.y, q.y)); L.carve(Rect2i(o, Vector2i(maxi(p.x, q.x), maxi(p.y, q.y)) - o + Vector2i(2, 2)))
	var got := {Vector2i(1, 1): true}; var todo := [Vector2i(1, 1)]; var D := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	while not todo.is_empty():
		var c: Vector2i = todo[-1]; var free := D.filter(func(d: Vector2i) -> bool: return Rect2i(0, 0, 9, 9).has_point(c + d) and not got.has(c + d))
		if free.is_empty(): todo.pop_back(); continue
		var n: Vector2i = c + free.pick_random(); got[n] = true; dig.call(c, n); todo.append(n)
	for y in 9: for x in 9: # no dead end stays one for long
		for d: Vector2i in [D[0], D[2]]: if randf() < .3 and x + d.x < 9 and y + d.y < 9: dig.call(Vector2i(x, y), Vector2i(x, y) + d)
	for k in 9: var p: Vector2i = cell.call(Vector2i(randi_range(1, 7), randi_range(1, 7))); L.carve(Rect2i(p - Vector2i.ONE, Vector2i(4, 4))) # pump rooms
static func halls(L: Level, wide: int) -> void: # nine halls with archways between them
	L.carve(Rect2i(1, 1, N - 2, N - 2))
	for k in [13, 26]: for q in range(1, N - 1): shut_(L, k, q); shut_(L, q, k)
	for k in [13, 26]: for r in 3: for turned in 2:
		var o := 1 + r * 13 + randi_range(1, 11 - wide); L.carve(Rect2i(k, o, 1, wide) if turned else Rect2i(o, k, wide, 1))
static func pools(L: Level) -> void:
	halls(L, 5); L.wet.resize(N * N); L.wet.fill(0)
	var pour := func(r: Rect2i) -> void: for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x): if L.at(x, y): L.wet[x + y * N] = 1
	for r in 9:
		var o := L.rooms[r].position; var s := 0 if r in [0, 8] else 1 + randi() % 5
		match s:
			0: pour.call(Rect2i(o + Vector2i(9, 1), Vector2i(2, 10)))
			1: pour.call(Rect2i(o + Vector2i(2, 2), Vector2i(8, 8)))
			2: pour.call(Rect2i(o + Vector2i(1, 1), Vector2i(10, 10))); for y in range(4, 8): for x in range(4, 8): L.wet[o.x + x + (o.y + y) * N] = 0 # an island
			3: pour.call(Rect2i(o + Vector2i(1, 2), Vector2i(4, 9))); pour.call(Rect2i(o + Vector2i(7, 1), Vector2i(4, 9)))
			4: pour.call(Rect2i(o + Vector2i(1, 4), Vector2i(10, 4))); pour.call(Rect2i(o + Vector2i(4, 1), Vector2i(4, 10)))
			5: pour.call(Rect2i(o, Vector2i(12, 12))) # the whole floor
		if s in [1, 3, 5]: for p in [[2, 2], [9, 2], [2, 9], [9, 9]]: if randf() < .75: shut_(L, o.x + p[0], o.y + p[1])
		if s == 0: for p in [[2, 2], [2, 9]]: shut_(L, o.x + p[0], o.y + p[1])
	for i in N * N: if L.open[i] == 0: L.wet[i] = 0
static func hotel(L: Level) -> void:
	for k in [4, 18, 32]: L.carve(Rect2i(1, k, 38, 3)); L.carve(Rect2i(k, 1, 3, 38))
	for by in 2: for bx in 2: # four blocks of four rooms, each with a door on the corridor
		var o := Vector2i(7 + bx * 14, 7 + by * 14)
		for ry in 2: for rx in 2:
			var a := o + Vector2i(1 + rx * 5, 1 + ry * 5); L.carve(Rect2i(a, Vector2i(4, 4)))
			var side := randf() < .5; var q := randi_range(0, 3); var ways := [side] if randf() < .6 else [true, false]
			for w: bool in ways: var c := Vector2i(o.x + rx * 10, a.y + q) if w else Vector2i(a.x + q, o.y + ry * 10); L.open[c.x + c.y * N] = 1
		if randf() < .7: L.open[o.x + 5 + (o.y + 2) * N] = 1
		if randf() < .7: L.open[o.x + 2 + (o.y + 5) * N] = 1
		if randf() < .4: L.open[o.x + 5 + (o.y + 8) * N] = 1
	for k in 10: # alcoves off the outside corridors
		var q := randi_range(8, 30); var e: Rect2i = [Rect2i(q, 2, 2, 2), Rect2i(2, q, 2, 2), Rect2i(q, 35, 2, 2), Rect2i(35, q, 2, 2)].pick_random(); L.carve(e)
static func party(L: Level) -> void:
	halls(L, 6)
	for r in range(1, 8):
		var o := L.rooms[r].position
		match randi() % 5:
			0: for p in [[3, 3], [8, 3], [3, 8], [8, 8]]: shut_(L, o.x + p[0], o.y + p[1])
			1: for q in 5: shut_(L, o.x + 3 + q, o.y + 5)
			2: for q in 4: shut_(L, o.x + 3, o.y + 2 + q); shut_(L, o.x + 8, o.y + 6 + q)
			3: for q in 3: shut_(L, o.x + 4 + q, o.y + 4); shut_(L, o.x + 4, o.y + 4 + q)
## One corridor, folded up. Six lengths of it, then a door too narrow for what is behind you.
static func corridor(L: Level) -> void:
	for k in 6:
		var y := 2 + k * 6; L.carve(Rect2i(2, y, 36, 3)); L.rooms.append(Rect2i(2, y, 36, 3)); var way := [Vector2(3.5, y + 1.5), Vector2(36.5, y + 1.5)]; if k % 2: way.reverse()
		for q: Vector2 in way: L.path.append(q * Level.T)
		if k < 5: L.carve(Rect2i(35 if k % 2 == 0 else 2, y + 3, 3, 3))
		for a in 3: # somewhere to look, if you dare
			var x := randi_range(8, 30); L.carve(Rect2i(x, y + 3, 2, 1)); L.nooks.append(Vector2(x + 1, y + 3.4) * Level.T)
	L.rooms.append(Rect2i(2, 36, 16, 3)); L.carve(Rect2i(2, 36, 16, 3)); L.carve(Rect2i(3, 35, 1, 1)); L.nooks = L.nooks.filter(func(q: Vector2) -> bool: return q.y < 70)
	for x in range(4, 38): L.open[x + 35 * N] = 0
## ---------- what they look like ----------
static func bar(st: SurfaceTool, y: float, r: float, z := .14, sides := 14) -> void:
	var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = 2.02; c.radial_segments = sides; c.rings = 0; st.append_from(c, 0, Transform3D(Basis(Vector3(0, 0, 1), PI / 2), Vector3(0, y, z)))
static func mesh(f: Callable) -> ArrayMesh: var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); f.call(st); return st.commit()
static func hall_lamps(L: Level) -> void:
	match L.style:
		5: for j in range(2, N - 2, 5): for i in range(2, N - 2, 5): if (i + j) % 2 == 0 or randf() < .4: L.lamps.append(Vector3((i + .5) * 2, 2.9, (j + .5) * 2))
		7, 9: for j in range(3, N - 2, 6): for i in range(3 + (j % 4), N - 2, 6): L.lamps.append(Vector3((i + .5) * 2, 3.3, (j + .5) * 2))
		10:
			for k in L.path.size() - 1:
				var a := L.path[k]; var b := L.path[k + 1]; var n := int(a.distance_to(b) / 8)
				for q in n: var p := a.lerp(b, (q + .5) / n); L.lamps.append(Vector3(p.x, 2.7, p.y))
			if not L.path.is_empty(): L.lamps.append(Vector3(20, 2.7, 75))
		11: for k in 9: L.lamps.append(Vector3(40, 3.4, 40) + (Vector3(cos(k * TAU / 8), 0, sin(k * TAU / 8)) * 17 if k < 8 else Vector3()))
static func dress(L: Level, th: Dictionary, faces: Array, floor_: MeshInstance3D, gore: Texture2D) -> void:
	match L.style:
		5:
			for c: Array in L.cars: var n := Made.car(L, c); var flip := (PI if randf() < .5 else 0.0) + randfn(0, .03); n.rotation.y += flip if not Made.car_of(L, c).get("which", 0) else 0.0; c.append(n)
			(floor_.material_override as ShaderMaterial).set_shader_parameter("wet", 1.0)
		6:
			fit6(L, faces)
			var rust := Arms.steel(Color(.2, .12, .075), .7, .55)
			var lit := []
			for i in faces.size(): if i % 9 == 4: var t: Transform3D = faces[i]; lit.append(t); L.lamps.append(t.origin + t.basis.z * .5 + Vector3.UP * 1.9)
			lit = L.lamp_row(lit, .5, 1.9)
			L.many(mesh(func(st: SurfaceTool) -> void: L.box(st, Vector3(0, 1.95, .1), Vector3(.2, .28, .16))), L.wmat(th.lamp, 0, 0, th.lamp, 5.0), lit, false); L.many(mesh(cage.bind(L)), rust, lit)
		7: if not L.wet.is_empty(): basin(L, floor_, gore)
		8:
			var gilt := Arms.steel(Color(.75, .5, .16), .95, .25); var doors := []; var lit := []
			for i in faces.size():
				var t: Transform3D = faces[i]; var p := t.origin + t.basis.z * 3.0; var c := Vector2i(floori(p.x / 2), floori(p.z / 2)); if not L.at(c.x, c.y): continue # only where there is room to stand back from it
				if i % 5 == 1: doors.append(t); L.doors.append([Vector2(t.origin.x, t.origin.z), Vector2(t.basis.z.x, t.basis.z.z)])
				elif i % 5 == 3 and i % 2: lit.append(t); L.lamps.append(t.origin + t.basis.z * .45 + Vector3.UP * 1.85)
			L.fit("f_hdoor", doors); lit = L.lamp_row(lit, .45, 1.85)
			L.many(mesh(func(st: SurfaceTool) -> void: var c := CylinderMesh.new(); c.top_radius = .13; c.bottom_radius = .085; c.height = .22; st.append_from(c, 0, Transform3D(Basis(), Vector3(0, 1.85, .2)))), L.wmat(th.lamp, 0, 0, th.lamp, 3.2), lit, false)
			L.many(mesh(func(st: SurfaceTool) -> void: L.box(st, Vector3(0, 1.72, .03), Vector3(.1, .34, .05)); L.box(st, Vector3(0, 1.7, .12), Vector3(.03, .03, .2)); L.box(st, Vector3(0, 1.72, .2), Vector3(.05, .05, .05))), gilt, lit)
		9:
			var where := []; for t: Transform3D in faces: if randf() < .3: where.append(t)
			for k in 4: # bunches tied along the walls
				L.fit("f_ball%d" % k, where.filter(func(_t: Transform3D) -> bool: return randf() < .4))
		10:
			L.fit("f_rail", faces)
			for k in range(1, L.path.size() - 1, 2): # over every bend: this way
				var s := Node3D.new(); L.add_child(s); var a := L.path[k]; var u := (L.path[k + 1] - a).normalized(); var f := (a - L.path[k - 1]).normalized(); Arms.part(s, Arms.block(1.5, .42, .08), Arms.steel(Color(.02, .3, .1), 0, .4, Color(.05, 1, .3) * 1.3), Vector3()); s.position = Vector3(a.x + f.x * 2.85, 1.95, a.y + f.y * 2.85); s.rotation.y = atan2(-f.x, -f.y)
				var t := Label3D.new(); t.text = "EXIT  >" if Vector2(-f.y, f.x).dot(u) > 0 else "<  EXIT"; t.font_size = 60; t.pixel_size = .006; t.position.z = .06; t.modulate = Color(1, 1, 1); s.add_child(t)
				var l := OmniLight3D.new(); l.light_color = Color(.1, 1, .35); l.omni_range = 5; l.light_energy = 2; l.position.z = .8; s.add_child(l)
		11:
			var some := []; for i in faces.size(): if i % 3 == 1: some.append(faces[i])
			L.fit("f_ldoor", some)
			for t: Transform3D in some: L.doors.append([Vector2(t.origin.x, t.origin.z), Vector2(t.basis.z.x, t.basis.z.z)])
static func fit6(L: Level, faces: Array) -> void:
	L.fit("f_lines", faces)
	L.fit("f_hot", faces.filter(func(_t: Transform3D) -> bool: return randf() < .14))
## What a fitting is made of: [mesh, material, does it throw a shadow], back to the wall, front to +z.
static func fitting(L: Level, id: String) -> Array:
	var th: Dictionary = L.look_of; var wall: Color = th.get("wall", Color(.3, .29, .28)); var flesh: float = th.get("flesh", 0.0)
	match id:
		"f_pipes":
			return [[mesh(func(st: SurfaceTool) -> void:
				for p in [[-.45, .06], [-.25, .045], [.42, .075]]:
					var c := CylinderMesh.new(); c.top_radius = p[1]; c.bottom_radius = p[1]; c.height = 2.3; c.radial_segments = 12; st.append_from(c, 0, Transform3D(Basis(), Vector3(p[0], 1.2, .14)))
					for y in [.5, 1.3, 2.0]: L.box(st, Vector3(p[0], y, .1), Vector3(p[1] * 2.7, .06, .2))
				L.box(st, Vector3(.05, 1.15, .1), Vector3(.34, .5, .16))), L.wmat(wall.lerp(Color(.3, .18, .1), .35), flesh * .6, .7), true]]
		"f_growth":
			var sp := SphereMesh.new(); sp.radius = .5; sp.height = 1; sp.radial_segments = 20; sp.rings = 12
			var tm := StandardMaterial3D.new(); tm.albedo_color = Color(.3, .025, .025); tm.roughness = .22
			var ns := NoiseTexture2D.new(); ns.as_normal_map = true; ns.bump_strength = 14; var fn := FastNoiseLite.new(); fn.frequency = .03; ns.noise = fn; ns.seamless = true
			tm.normal_enabled = true; tm.normal_texture = ns; return [[sp, tm, true]]
		"f_lines":
			return [[mesh(func(st: SurfaceTool) -> void: bar(st, .32, .13, .16); bar(st, 2.2, .1, .13)), Arms.steel(Color(.2, .12, .075), .7, .55), true],
				[mesh(func(st: SurfaceTool) -> void: bar(st, .66, .075, .11); bar(st, .82, .05, .09)), Arms.steel(Color(.42, .39, .33), .0, .85), true],
				[mesh(straps.bind(L)), Arms.steel(Color(.45, .27, .08), .9, .35), true]]
		"f_hot": return [[mesh(func(st: SurfaceTool) -> void: bar(st, 1.62, .085, .12)), Arms.steel(Color(.3, .06, .02), .6, .5, Color(1, .2, .02) * .7), true]]
		"f_hdoor":
			return [[mesh(func(st: SurfaceTool) -> void: L.box(st, Vector3(0, 1.07, .03), Vector3(.94, 2.1, .06)); for y in [.55, 1.55]: for x in [-.22, .22]: L.box(st, Vector3(x, y, .07), Vector3(.3, .76, .03))), Arms.steel(Color(.2, .075, .03), .0, .3), true],
				[mesh(frame.bind(L)), Arms.steel(Color(.08, .03, .015), .0, .35), true],
				[mesh(func(st: SurfaceTool) -> void: L.box(st, Vector3(0, 1.62, .1), Vector3(.17, .09, .02)); L.box(st, Vector3(.38, 1.02, .1), Vector3(.05, .16, .02)); var s := SphereMesh.new(); s.radius = .04; s.height = .08; st.append_from(s, 0, Transform3D(Basis(), Vector3(.38, 1.05, .15)))), Arms.steel(Color(.75, .5, .16), .95, .25), true]]
		"f_ball0", "f_ball1", "f_ball2", "f_ball3":
			var k := int(id.substr(6)); var c: Color = [Color(.75, .02, .05), Color(.9, .55, .02), Color(.02, .25, .7), Color(.05, .45, .1)][k]
			return [[mesh(func(st: SurfaceTool) -> void: for q in 2: st.append_from(Forge.ball(.2, Vector3(.9, 1.15, .9), 18), 0, Transform3D(Basis(), Vector3(-.5 + k * .3 + q * .17, 1.95 + .2 * ((k + q) % 2) - q * .18, .34 + .14 * q)))), Arms.steel(c, .0, .12), true],
				[mesh(func(st: SurfaceTool) -> void: for q in 2: L.box(st, Vector3(-.5 + k * .3 + q * .17, 1.2, .34 + .14 * q), Vector3(.008, 1.2, .008))), Arms.steel(Color(.7, .7, .7), 0, .8), false]]
		"f_rail": return [[mesh(func(st: SurfaceTool) -> void: bar(st, 1.0, .03, .1, 8); L.box(st, Vector3(.5, 1.0, .05), Vector3(.05, .05, .1))), Arms.steel(Color(.25, .13, .06), .1, .4), true]]
		"f_ldoor":
			return [[mesh(func(st: SurfaceTool) -> void: L.box(st, Vector3(0, 1.07, .03), Vector3(.94, 2.1, .06)); for y in [.55, 1.55]: L.box(st, Vector3(0, y, .07), Vector3(.7, .76, .03))), Arms.steel(Color(.17, .09, .04), .0, .4), true],
				[mesh(func(st: SurfaceTool) -> void: var s := SphereMesh.new(); s.radius = .045; s.height = .09; st.append_from(s, 0, Transform3D(Basis(), Vector3(.36, 1.05, .12)))), Arms.steel(Color(.7, .45, .14), .95, .25), true]]
	return []
## One of them by itself, in the colours of the place it is put in.
static func fitting_node(L: Level, id: String) -> Node3D:
	if L and L.kit_nodes.has(id) and is_instance_valid(L.kit_nodes[id]): return L.kit_nodes[id]
	var by := L if L else Level.new()
	var n := Node3D.new()
	for q: Array in fitting(by, id): var one := Arms.part(n, q[0], q[1], Vector3()); if not q[2]: one.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if L: L.kit_nodes[id] = n
	else: by.free()
	return n
## Water: the edge, the bottom a step down, the sides, ladders, and the surface.
static func basin(L: Level, floor_: MeshInstance3D, gore: Texture2D) -> void:
	var im := Image.create(N, N, false, Image.FORMAT_L8); for y in N: for x in N: if L.wet[x + y * N]: im.set_pixel(x, y, Color.WHITE)
	var tex := ImageTexture.create_from_image(im); var pm := PlaneMesh.new(); pm.size = Vector2(80, 80)
	var mk := func(sh: String, y: float) -> ShaderMaterial:
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh); m.set_shader_parameter("basin", tex); m.set_shader_parameter("gore", gore)
		var n := MeshInstance3D.new(); n.mesh = pm; n.material_override = m; n.position = Vector3(40, y, 40); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; L.add_child(n); if sh == "water": L.surf = n
		return m
	if L.style == 7: floor_.material_override = mk.call("pool", 0.0); L.get_child(-1).queue_free()
	else: L.ground.set_shader_parameter("basin", tex); L.ground.set_shader_parameter("cut", true)
	L.bed = mk.call("pool", -DEEP); L.bed.set_shader_parameter("bottom", true); mk.call("water", -.14)
	var sides := []; var ladders := []
	for y in N: for x in N:
		if not L.wet[x + y * N]: continue
		for q in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
			if L.wet[x + q[0] + (y + q[1]) * N]: continue
			var t := Transform3D(Basis(Vector3.UP, atan2(-q[0], -q[1])), Vector3((x + .5 + q[0] * .5) * 2, 0, (y + .5 + q[1] * .5) * 2)); sides.append(t)
			if L.at(x + q[0], y + q[1]) and (x * 7 + y * 3) % 11 == 0: ladders.append(t)
	L.many(mesh(func(st: SurfaceTool) -> void: L.box(st, Vector3(0, -DEEP / 2 - .011, -.02), Vector3(2, DEEP, .04))), L.wmat(Color(.74, .79, .78), 0), sides, false)
	L.many(mesh(ladder.bind(L)), Arms.steel(Color(.75, .78, .8), 1.0, .12), ladders)
static func straps(st: SurfaceTool, L: Level) -> void:
	for y in [[.32, .16], [2.2, .13]]: for x in [-.9, 0.0]: var c := CylinderMesh.new(); c.top_radius = y[1]; c.bottom_radius = y[1]; c.height = .07; c.radial_segments = 14; st.append_from(c, 0, Transform3D(Basis(Vector3(0, 0, 1), PI / 2), Vector3(x, y[0], .15)))
	L.box(st, Vector3(.6, 1.2, .05), Vector3(.05, 2.2, .1))
static func cage(st: SurfaceTool, L: Level) -> void:
	for x in [-.12, 0, .12]: L.box(st, Vector3(x, 1.95, .19), Vector3(.02, .34, .02))
	L.box(st, Vector3(0, 2.14, .1), Vector3(.3, .05, .22)); L.box(st, Vector3(0, 1.77, .1), Vector3(.3, .05, .22))
static func frame(st: SurfaceTool, L: Level) -> void:
	for x in [-.54, .54]: L.box(st, Vector3(x, 1.1, .05), Vector3(.13, 2.24, .13))
	L.box(st, Vector3(0, 2.2, .05), Vector3(1.24, .15, .15))
static func ladder(st: SurfaceTool, L: Level) -> void:
	for x in [-.26, .26]: st.append_from(Forge.sweep([Vector3(x, -.75, .12), Vector3(x, .5, .12), Vector3(x, .8, -.1), Vector3(x, .5, -.36), Vector3(x, 0, -.38)], .024, 8, 20), 0, Transform3D())
	for y in [-.55, -.28, .0]: L.box(st, Vector3(0, y, .12), Vector3(.5, .03, .08))
