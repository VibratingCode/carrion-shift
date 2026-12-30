class_name Level extends Node3D
## Rooms and corridors on a 2 m grid, with a 1 m flow field that leads everything to the marine.
const T := 2.0
const N := 40
const SIZE := 80.0
const M := 80
const THEMES := [
	{name = "Receiving", floor = Color(0.66, 0.70, 0.78), wall = Color(0.38, 0.42, 0.47), lamp = Color(.72, .86, 1), flesh = .25},
	{name = "Waste treatment", floor = Color(0.56, 0.66, 0.51), wall = Color(0.28, 0.36, 0.27), lamp = Color(.72, 1, .55), flesh = .55},
	{name = "Reactor ring", floor = Color(0.78, 0.65, 0.53), wall = Color(0.46, 0.32, 0.23), lamp = Color(1, .6, .28), flesh = .5},
	{name = "Gene vault", floor = Color(0.66, 0.58, 0.78), wall = Color(0.32, 0.27, 0.42), lamp = Color(.72, .5, 1), flesh = .85},
	{name = "The womb", floor = Color(0.78, 0.51, 0.46), wall = Color(0.38, 0.17, 0.15), lamp = Color(1, .28, .2), flesh = 1.5},
	{name = "Ändlös", floor = Color(.95, .95, .95), wall = Color(.78, .78, .74), lamp = Color(1, .96, .88), flesh = 0.0, style = 1, tex = "floor_store"},
	{name = "The yellow rooms", floor = Color(.86, .86, .84), wall = Color(.8, .69, .3), lamp = Color(1, .88, .5), flesh = 0.0, style = 2, tex = "floor_back"},
	{name = "The last generator", floor = Color(.7, .66, .6), wall = Color(.4, .36, .32), lamp = Color(1, .74, .42), flesh = .12},
	{name = "The front gate", floor = Color(.78, .76, .72), wall = Color(.27, .3, .33), lamp = Color(1, .87, .66), flesh = 0.0, style = 3, tex = "floor_out"},
	{name = "The long road", floor = Color(.8, .84, .9), wall = Color(.3, .3, .3), lamp = Color(1, .8, .5), flesh = 0.0, style = 4, tex = "floor_out"},
	{name = "The car park", floor = Color(.8, .84, .9), wall = Color(.42, .44, .46), lamp = Color(.78, .92, 1), flesh = 0.0, style = 5, tex = "floor_park"},
	{name = "The pipe tunnels", floor = Color(.95, .85, .75), wall = Color(.3, .19, .13), lamp = Color(1, .5, .18), flesh = 0.0, style = 6, tex = "floor_pipe"},
	{name = "The pool rooms", floor = Color(1, 1, 1), wall = Color(.78, .83, .82), lamp = Color(.82, 1, .97), flesh = 0.0, style = 7, tex = "floor_park"},
	{name = "The hotel", floor = Color(1, .95, .9), wall = Color(.2, .035, .03), lamp = Color(1, .62, .28), flesh = 0.0, style = 8, tex = "floor_hotel"},
	{name = "The party rooms", floor = Color(.9, .9, .9), wall = Color(.92, .9, .86), lamp = Color(1, .85, .7), flesh = 0.0, style = 9, tex = "floor_party"},
	{name = "Run", floor = Color(.95, .8, .75), wall = Color(.5, .46, .38), lamp = Color(1, .09, .04), flesh = 0.0, style = 10, tex = "floor_run"},
	{name = "The Landlord's room", floor = Color(.86, .86, .84), wall = Color(.8, .69, .3), lamp = Color(1, .84, .5), flesh = 0.0, style = 11, tex = "floor_back"}]
var houses: Roofs # buildings on a map in the open
var outer: Array = [] # its walls: [where, tile, which way it looks, finish]
var plan := {} # a map made by hand, see Made
var den := "" # who lives in the last room
var flip := false # on the way back up you start at the lift
var gates: Array = []
var closed: Array = []
var shutter: Node3D
var burrow: Array = [] # tiles that are only shut while something is loose in here
## The openings into a room.
func ring_of(i: int) -> Array:
	var r := rooms[i].grow(1); var o := []
	for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x): if not rooms[i].has_point(Vector2i(x, y)) and at(x, y): o.append(Vector2i(x, y))
	return o
## The same for any stretch of floor.
func ring_in(q: Rect2i) -> Array:
	var r := q.grow(1); var o := []
	for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x): if not q.has_point(Vector2i(x, y)) and at(x, y): o.append(Vector2i(x, y))
	return o
func remake() -> void: nav.stop(); nav.setup(walks(), N); nav.fence(rails); nav.dirty = true; last_cell = -1
func shut(cells: Array) -> void:
	closed = cells; shutter = Node3D.new(); add_child(shutter); var xs := []
	for c: Vector2i in cells:
		open[c.x + c.y * N] = 0; what[c.x + c.y * N] = 0
		for q in [[1, 0], [-1, 0], [0, 1], [0, -1]]: if at(c.x + q[0], c.y + q[1]): xs.append(Transform3D(Basis(Vector3.UP, atan2(q[0], q[1])), Vector3((c.x + .5 + q[0] * .4) * T, 0, (c.y + .5 + q[1] * .4) * T)))
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 9: box(st, Vector3(0, .14 + k * .28, .02 * (k % 2)), Vector3(T, .27, .12))
	var n0 := get_child_count(); many(st.commit(), wmat(Color(.5, .16, .05), 0, .6), xs); st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); box(st, Vector3(0, 1.55, .1), Vector3(T, .1, .04)); many(st.commit(), wmat(Color(1, .1, .05), 0, 0, Color(1, .1, .04), 4.0), xs, false)
	for n in get_children().slice(n0): remove_child(n); shutter.add_child(n)
	shutter.position.y = 2.6; create_tween().tween_property(shutter, "position:y", 0.0, .45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); remake()
func unshut() -> void:
	for c: Vector2i in closed: open[c.x + c.y * N] = 1
	if shutter: var s := shutter; shutter = null; var t := create_tween(); t.tween_property(s, "position:y", -2.7, .8); t.tween_callback(s.queue_free)
	closed = []; remake()
func open_gate(i: int) -> void:
	for x in 4: open[Outside.LINES[i][1] + x + Outside.LINES[i][0] * N] = 1
	var n: Node3D = gates[i]; create_tween().tween_property(n.get_node("Leaf"), "position:y", -2.75, 1.6).set_trans(Tween.TRANS_SINE)
	for k in ["Lamp0", "Lamp1"]: n.get_node(k).material_override = Smith.fin("l_green")
	remake()
## The ring lights up green and means nothing by it.
func sham(on: bool) -> void:
	var m := lift.get_node("Ring").material_override as StandardMaterial3D; m.emission = Color(.2, 1, .4) if on else Color(1, .1, .05); m.emission_energy_multiplier = 6.0 if on else 1.5; lift_light.light_color = m.emission; lift_light.light_energy = 5.0 if on else 1.0
var style := 0
var skins: Array = [] # every wall in here, so a room can be repapered while you stand in it
var ground: ShaderMaterial
var wet := PackedByteArray() # tiles with a basin under them
var full := 1.0 # how much water is left
var surf: MeshInstance3D
var bed: ShaderMaterial
var rings: Array = [] # [place, age, strength]
var cars: Array = [] # [tiles, middle, way round, model]
var doors: Array = [] # [place, which way it opens]
var path: Array[Vector2] = [] # the way down the red corridor
var nooks: Array = []
func sky() -> bool: return style in [3, 4] or bare
var bare := false # a handmade floor with no ceiling at all, whatever place it is
var heights := PackedFloat32Array() # a room with a ceiling of its own: how high, tile by tile. 0 is the usual, below 0 has walls that high and nothing on top
var veto := PackedByteArray() # invisible barriers: 1 for him, 2 for monsters, 4 for shots
func vetoed(i: int, j: int, who: int) -> bool: return not veto.is_empty() and i >= 0 and j >= 0 and i < N and j < N and veto[i + j * N] & who != 0
## Where a shot ends: at a wall, or a barrier that keeps shots out.
func stops(x: float, z: float) -> bool: return solid(x, z) or vetoed(floori(x / T), floori(z / T), 4)
## Is there any sky to be seen from in here?
func airy() -> bool: return sky() or not heights.is_empty() and Array(heights).any(func(h: float) -> bool: return h < 0)
func height_at(i: int, j: int) -> float: return top() if heights.is_empty() or i < 0 or j < 0 or i >= N or j >= N or heights[i + j * N] == 0 else absf(heights[i + j * N])
func pool(p: Vector2) -> bool: return not wet.is_empty() and wet[clampi(floori(p.x / T), 0, N - 1) + clampi(floori(p.y / T), 0, N - 1) * N] == 1
func low(p: Vector2) -> float: return Rooms.DEEP if pool(p) else 0.0 if flights.is_empty() else -climb(p)
## Staircases to the floors next door, see Stack. Higher than this floor on the way up, lower on the way down.
var flights := []
var stacked := false # joined to another floor, by whatever it is
var rails := [] # lines nobody can walk through, though everybody can see and shoot past them
func climb(p: Vector2) -> float:
	for e: Dictionary in flights:
		var v := Stack.inside(e, p)
		if absf(v.x) <= 2 and absf(v.y) <= 3:
			if e.up: return Stack.height(v) if v.y < -1 or v.x < 0 else 0.0
			return Stack.height(v) - Stack.TALL
	return 0.0
func hollow(i: int, j: int) -> bool: return i >= 0 and j >= 0 and i < N and j < N and what[i + j * N] == 9
func inner(i: int, j: int) -> bool: return at(i, j) or i >= 0 and j >= 0 and i < N and j < N and what[i + j * N] in [9, 10]
func barred(a: Vector2, b: Vector2) -> bool:
	for r: Array in rails:
		if Geometry2D.segment_intersects_segment(a, b, r[0], r[1]) != null: return true
	return false
func wade(p: Vector2) -> bool: return full > .3 and pool(p)
func ripple(p: Vector2, k := 1.0) -> void: if pool(p) and full > .1: rings.append([p, 0.0, k]); if rings.size() > 12: rings.pop_front()
## New paper on every wall, new carpet on the floor.
func repaper(to: int, th: Dictionary) -> void:
	for m: ShaderMaterial in skins: m.set_shader_parameter("style", to); if m.get_shader_parameter("glow_power") <= 0: m.set_shader_parameter("tint", th.wall)
	ground.set_shader_parameter("tiles", load("res://textures/%s.png" % th.tex)); ground.set_shader_parameter("bump", load("res://textures/%s_n.png" % th.tex)); ground.set_shader_parameter("tint", th.floor)
	for l: OmniLight3D in get_tree().get_nodes_in_group("lamps"): if is_ancestor_of(l): l.light_color = th.lamp
var power := 1.0 # the store and the yellow rooms can lose theirs
var what := PackedByteArray() # 0 wall, 1 storage rack, 2 showroom partition
var core := PackedInt32Array() # a second flow field, towards the camp generator
var open := PackedByteArray()
var rooms: Array[Rect2i] = []
var seen: Array[bool] = []
var dist := PackedInt32Array()
var start := Vector2()
var goal := Vector2()
var lamps: Array = []
var last_cell := -1
var map: ImageTexture
var lift: Node3D
var lift_light: OmniLight3D
func at(i: int, j: int) -> bool: return i >= 0 and j >= 0 and i < N and j < N and open[i + j * N] == 1
func solid(x: float, z: float) -> bool: return not at(floori(x / T), floori(z / T))
func carve(r: Rect2i) -> void:
	for j in range(r.position.y, r.end.y): for i in range(r.position.x, r.end.x): open[i + j * N] = 1
func build(th: Dictionary, arena: bool, sd: int, gore: Texture2D) -> void:
	seed(sd)
	open.resize(N * N); open.fill(0); dist.resize(M * M); what.resize(N * N); what.fill(0); style = th.get("style", 0)
	if not plan.is_empty(): Lofts.read(self); Made.lay(self)
	elif style == 3: Outside.plan(self)
	elif style == 4: carve(Rect2i(1, 1, N - 2, N - 2)); rooms.append(Rect2i(1, 1, N - 2, N - 2))
	elif style > 4: Rooms.plan(self)
	elif style > 0: sprawl()
	elif arena:
		rooms.append(Rect2i(6, 6, 28, 28)); carve(rooms[0])
		for p in [[12, 12], [26, 12], [12, 26], [26, 26], [19, 10], [19, 28], [10, 19], [28, 19]]:
			for j in 2: for i in 2: open[p[0] + i + (p[1] + j) * N] = 0
	else:
		for j in 3: for i in 3:
			var w := randi_range(8, 10); var h := randi_range(8, 10)
			rooms.append(Rect2i(1 + i * 13 + randi_range(0, 11 - w), 1 + j * 13 + randi_range(0, 11 - h), w, h))
		if den != "": rooms[8] = Rect2i(27, 27, 12, 12)
		for r in rooms: carve(r)
		var links := []; var inn := [0]; var edges := []
		for j in 3: for i in 3:
			if i < 2: edges.append([i + j * 3, i + 1 + j * 3])
			if j < 2: edges.append([i + j * 3, i + j * 3 + 3])
		edges.shuffle()
		while inn.size() < 9:
			for e in edges:
				if inn.has(e[0]) != inn.has(e[1]): links.append(e); inn.append(e[1] if inn.has(e[0]) else e[0]); break
		for e in edges: if not links.has(e) and randf() < .4: links.append(e)
		for e in links:
			var a := rooms[e[0]]; var b := rooms[e[1]]
			if e[1] - e[0] == 1:
				var y := clampi(randi_range(maxi(a.position.y, b.position.y), mini(a.end.y, b.end.y) - 3), 1, N - 4)
				carve(Rect2i(a.end.x - 1, y, b.position.x - a.end.x + 2, 3))
			else:
				var x := clampi(randi_range(maxi(a.position.x, b.position.x), mini(a.end.x, b.end.x) - 3), 1, N - 4)
				carve(Rect2i(x, a.end.y - 1, 3, b.position.y - a.end.y + 2))
		for i in range(1, 9):
			var r := rooms[i]
			if i == 8 and den != "":
				for p: Vector2i in {forkman = [Vector2i(3, 3), Vector2i(8, 3), Vector2i(3, 8), Vector2i(8, 8)], stoker = [Vector2i(2, 5), Vector2i(9, 6)], voice = [Vector2i(2, 3), Vector2i(5, 2), Vector2i(9, 3), Vector2i(2, 8), Vector2i(6, 9), Vector2i(9, 8)], drain = []}[den]: open[r.position.x + p.x + (r.position.y + p.y) * N] = 0
				continue
			match (randi() % 4 if i < 8 else 0): # the lift room keeps its centre clear
				0: for p in [Vector2i(2, 2), Vector2i(r.size.x - 3, 2), Vector2i(2, r.size.y - 3), Vector2i(r.size.x - 3, r.size.y - 3)]: open[r.position.x + p.x + (r.position.y + p.y) * N] = 0
				1: for k in 2: open[r.position.x + r.size.x / 2 - 1 + k + (r.position.y + r.size.y / 2) * N] = 0
				2: for k in 3: open[r.position.x + 3 + (r.position.y + 3 + k) * N] = 0
	for r in rooms: seen.append(false)
	if plan.is_empty(): ends(arena)
	if fixed: seed(77)
	elif plan.is_empty(): randomize()
	else: seed(sd)
	nav.setup(walks(), N)
	nav.fence(rails)
	draw(th, gore)
	if not plan.is_empty() and not fixed: randomize()
func ends(arena: bool) -> void:
	start = centre(0) + (Vector2(0, 23) if arena else Vector2()); goal = centre(rooms.size() - 1) - (Vector2(0, 12) if arena else Vector2())
	if style == 3: start = Vector2(40, 71); goal = Vector2(40, 12)
	if style == 4: goal = Vector2(-50, -50)
	if style == 10: start = path[0] + Vector2(15, 0); goal = Vector2(30, 75)
	if style == 11: start = Vector2(40, 60); goal = Vector2(40, 40)
	if flip: var q := start; start = goal; goal = q
## One huge floor instead of rooms: aisles and showrooms, or walls with no reason behind them.
func sprawl() -> void:
	carve(Rect2i(1, 1, N - 2, N - 2))
	for j in 3: for i in 3: rooms.append(Rect2i(1 + i * 13, 1 + j * 13, 12, 12))
	var wall := func(x: int, y: int, k: int) -> void: if x > 0 and y > 0 and x < N - 1 and y < N - 1: open[x + y * N] = 0; what[x + y * N] = k
	if style == 1:
		for r in 9:
			var o := rooms[r].position
			if (r % 2 == 0) != (randf() < .15): # storage aisles
				var turned := randf() < .5
				for a in [2, 5, 8]:
					var gap := randi_range(3, 8)
					for q in range(1, 11):
						if q == gap or q == gap + 1: continue
						if turned: wall.call(o.x + q, o.y + a, 1)
						else: wall.call(o.x + a, o.y + q, 1)
			else: # showrooms: little three-walled lives
				for y in [0, 6]: for x in [0, 6]:
					var side := randi() % 4
					for q in 5:
						if side != 0: wall.call(o.x + x + q, o.y + y, 2)
						if side != 1 and q < 4: wall.call(o.x + x, o.y + y + q, 2)
						if side == 2 and q < 3: wall.call(o.x + x + 4, o.y + y + q, 2)
	else:
		for b in range(0, 10): for a in range(0, 10):
			var x := 2 + a * 4; var y := 2 + b * 4
			if randf() < .12: wall.call(x + 1, y + 1, 0); continue
			if randf() < .2: wall.call(x, y, 0); continue
			var across := randf() < .5
			for q in randi_range(2, 5): wall.call(x + (q if across else 0), y + (0 if across else q), 0)
	for r in [0, 8]: carve(Rect2i(rooms[r].position + Vector2i(3, 3), Vector2i(6, 6)))
	join()
func join() -> void:
	var todo := [Vector2i(6, 6)]; var got := {Vector2i(6, 6): true}; var links := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	while true: # anything that cannot be reached is opened up, one wall at a time
		while not todo.is_empty():
			var c: Vector2i = todo.pop_back()
			for d: Vector2i in links: var n := c + d; if at(n.x, n.y) and not got.has(n): got[n] = true; todo.append(n)
		var lost := false
		for y in range(1, N - 1): for x in range(1, N - 1):
			if lost or at(x, y): continue
			var near := links.map(func(d: Vector2i) -> Vector2i: return Vector2i(x, y) + d)
			if near.any(func(n: Vector2i) -> bool: return got.has(n)) and near.any(func(n: Vector2i) -> bool: return at(n.x, n.y) and not got.has(n)): open[x + y * N] = 1; got[Vector2i(x, y)] = true; todo.append(Vector2i(x, y)); lost = true
		if not lost: break
	for y in N: for x in N: if at(x, y) and not got.has(Vector2i(x, y)): open[x + y * N] = 0
func centre(i: int) -> Vector2: return Vector2(rooms[i].position * 2 + rooms[i].size) * T / 2
func room_at(p: Vector2) -> int:
	for i in rooms.size(): if Rect2(Vector2(rooms[i].position) * T, Vector2(rooms[i].size) * T).has_point(p): return i
	return -1
func spot(i: int, clear := 1.0) -> Vector2:
	var r := rooms[i]
	for k in 60:
		var p := Vector2(randf_range(r.position.x * T + clear, r.end.x * T - clear), randf_range(r.position.y * T + clear, r.end.y * T - clear))
		if roomy(p, clear): return p
	return centre(i)
func roomy(p: Vector2, r: float) -> bool:
	for a in 8: if solid(p.x + cos(a * TAU / 8) * r, p.y + sin(a * TAU / 8) * r): return false
	return not solid(p.x, p.y)
func box(st: SurfaceTool, c: Vector3, s: Vector3) -> void:
	var m := BoxMesh.new(); m.size = s; st.append_from(m, 0, Transform3D(Basis(), c))
## ---------- what comes with a place: every lamp and fitting is known by name, so a handmade map can move it, change it or leave it out ----------
var gone := {} # names of the ones this map has taken over or thrown away
var fits: Array = [] # {key, t: the thing it would be, y, box}
var look_of := {} # the colours and all that it was built with
var lamp_no: Array = [] # which one each lamp was, before any were taken away
var lamp_turn := {}
var kit_nodes := {}
static func lamp_key(p: Vector3) -> String: return "L:%d,%d" % [roundi(p.x * 4), roundi(p.z * 4)]
## Fittings on walls. Only those that are still where the place put them get built.
func fit(id: String, list: Array) -> void:
	var o := list
	if not plan.is_empty():
		o = []
		var parts_ := Rooms.fitting(self, id)
		for t: Transform3D in ([] if plan.get("plain", false) else list):
			var u := t.basis.z.normalized(); var c := t.origin - u * .5; var way := roundi(rad_to_deg(atan2(u.x, u.z)))
			var key := "%s:%d,%d,%d" % [id, floori(c.x / T), floori(c.z / T), way]
			if gone.has(key): continue
			o.append(t)
			var th := {k = id, p = [snappedf(t.origin.x, .01), snappedf(t.origin.z, .01)], r = posmod(way, 360)}
			if t.origin.y > .01: th.hi = snappedf(t.origin.y, .01)
			var s := t.basis.get_scale()
			for q: Array in [["sx", s.x], ["sy", s.y], ["sz", s.z]]: if absf(q[1] - 1) > .01: th[q[0]] = snappedf(q[1], .01)
			var b: AABB = parts_[0][0].get_aabb()
			for q: Array in parts_.slice(1): b = b.merge(q[0].get_aabb())
			th.own = key; fits.append({key = key, t = th, x = t, box = b})
	for q: Array in Rooms.fitting(self, id): many(q[0], q[1], o, q[2])
## The same for a row of lamps on walls: out from the wall by this much and up by that.
func lamp_row(list: Array, out: float, up: float) -> Array:
	if plan.is_empty(): return list
	var o := []
	for t: Transform3D in list:
		var key := lamp_key(t.origin + t.basis.z * out + Vector3.UP * up); lamp_turn[key] = posmod(roundi(rad_to_deg(atan2(t.basis.z.x, t.basis.z.z))), 360)
		if not gone.has(key): o.append(t)
	return o
func own_lamps(th: Dictionary) -> void:
	var o := []
	for n in lamps.size():
		var p: Vector3 = lamps[n]; var key := lamp_key(p)
		if gone.has(key): continue
		var c: Color = Color.from_hsv(fmod(n * .19, 1.0), .42, 1) if style == 9 else th.lamp; c = Color(minf(c.r, 1), minf(c.g, 1), minf(c.b, 1))
		var e: float = {0: 3.4, 8: 1.8, 5: 2.6, 6: 2.4, 9: 2.8, 10: 2.7}.get(style, 2.3) * float(plan.rules.get("power", 1.0))
		var t := {k = "light", p = [snappedf(p.x, .01), snappedf(p.z, .01)], r = lamp_turn.get(key, 0), c = c.to_html(false), e = snappedf(e, .1), s = 7.5 if style == 8 else 10.0, f = 2 if style == 10 else int(n % 6 == 2 and style in [2, 5, 6, 8, 11]), y = snappedf(p.y + .15, .01), look = ({0: "bar", 6: "cage", 8: "sconce"}.get(style, "bulb") if lamp_turn.has(key) else "tube" if style in [1, 2, 5, 7, 9, 10, 11] or covered(Vector2(p.x, p.z)) else "none"), own = key}
		lamp_no.append(n); o.append(p); fits.append({key = key, t = t, x = Transform3D(Basis(Vector3.UP, deg_to_rad(t.r)), Vector3(p.x, 0, p.z)), box = AABB(Vector3(-.4, p.y - .3, -.4), Vector3(.8, .7, .8))})
	lamps.assign(o)
func _notification(what_: int) -> void:
	if what_ == NOTIFICATION_PREDELETE: for id: String in kit_nodes: if is_instance_valid(kit_nodes[id]): kit_nodes[id].free()
func many(mesh: Mesh, mat: Material, xs: Array, shadow := true) -> void:
	if xs.is_empty(): return
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = xs.size()
	for i in xs.size(): mm.set_instance_transform(i, xs[i])
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = mat
	if not shadow: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
func wmat(tint: Color, flesh: float, metal := .4, glow := Color.BLACK, power := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/wall.gdshader")
	for p in [["style", 0 if style in [3, 4] else 2 if style == 11 else style], ["tint", tint], ["flesh", flesh], ["metal", metal], ["glow", glow], ["glow_power", power]]: m.set_shader_parameter(p[0], p[1])
	if style == 11 or not plan.is_empty(): skins.append(m)
	return m
func draw(th: Dictionary, gore: Texture2D) -> void:
	look_of = th; gone = {}; for key: Variant in plan.get("gone", []): gone[str(key)] = true
	var pm := PlaneMesh.new(); pm.size = Vector2(SIZE, SIZE)
	var fm := ShaderMaterial.new(); fm.shader = load("res://shaders/floor.gdshader")
	for p in [["tiles", load("res://textures/%s.png" % th.get("tex", "floor"))], ["bump", load("res://textures/%s_n.png" % th.get("tex", "floor"))], ["gore", gore], ["tint", th.floor], ["flesh", th.flesh * .8]]: fm.set_shader_parameter(p[0], p[1])
	var f := MeshInstance3D.new(); f.mesh = pm; f.material_override = fm; f.position = Vector3(SIZE / 2, 0, SIZE / 2); f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(f)
	if style in [1, 2] or style > 4: fm.set_shader_parameter("dry", {10: .35, 9: .6, 5: .8}.get(style, 1.0))
	ground = fm
	var painted := {}; var coats: bool = not plan.is_empty()
	if coats:
		Coat.spread(self, fm)
		if style == 3 and not Roofs.rects(plan).is_empty(): houses = Roofs.new(); add_child(houses)
	if stacked and Stack.open_down(self): fm.set_shader_parameter("wells", Stack.holes(self, true)); fm.set_shader_parameter("holed", true)
	if not plan.is_empty(): Made.scenery(self, th)
	elif style == 3: Outside.dress(self, th)
	if style == 4: f.queue_free()
	var dark: bool = not plan.is_empty() and plan.rules.dark
	var racks := []; var blocks := []; var faces := []; var lit := []; var pipes := []; var tumours := []
	for j in N: for i in N:
		if at(i, j) or sky() and plan.is_empty() or what[i + j * N] == 8 or what[i + j * N] in [4, 5, 6, 9, 10, 11, 12, 13, 14]: continue
		if what[i + j * N] == 1:
			var turned := (i > 0 and what[i - 1 + j * N] == 1) or (i < N - 1 and what[i + 1 + j * N] == 1)
			racks.append(Transform3D(Basis(Vector3.UP, 0.0 if turned else PI / 2), Vector3((i + .5) * T, 0, (j + .5) * T))); continue
		var edge := false
		for q in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
			if inner(i + q[0], j + q[1]):
				edge = true
				var b := Basis(Vector3.UP, atan2(q[0], q[1])); var o := Vector3((i + .5 + q[0] * .5) * T, 0, (j + .5 + q[1] * .5) * T)
				if coats:
					var id := Coat.on_wall(self, i, j, Vector2i(q[0], q[1])); if houses: outer.append([Transform3D(b, o), Vector2i(i, j), Vector2i(q[0], q[1]), id])
					if id > 0:
						if not painted.has(id): painted[id] = []
						painted[id].append(Transform3D(b, o))
						if style == 0 and (i * 7 + j * 5) % 5 == 0 and not dark: lit.append(Transform3D(b, o)); lamps.append(o + b.z * .55 + Vector3.UP * 1.95)
						continue
				faces.append(Transform3D(b, o))
				if style > 0: continue
				var k := i + j if q[0] == 0 else j + i
				if (i * 7 + j * 5) % 5 == 0 and not dark: lit.append(Transform3D(b, o)); lamps.append(o + b.z * .55 + Vector3.UP * 1.95)
				elif k % 3 == 0: pipes.append(Transform3D(b, o))
				if randf() < th.flesh * .28: tumours.append(Transform3D(b * Basis.from_scale(Vector3(randf_range(.4, 1.1), randf_range(.4, 1.3), randf_range(.2, .45))), o + b.x * randf_range(-.7, .7) + Vector3.UP * randf_range(0, 1.9)))
		if not edge: for q in [[1, 1], [-1, 1], [1, -1], [-1, -1]]: edge = edge or inner(i + q[0], j + q[1])
		if edge: blocks.append(Transform3D(Basis(), Vector3((i + .5) * T, 2.5, (j + .5) * T)))
	var backs := rear(blocks) # he can turn the camera round and see them
	var bm := PlaneMesh.new(); bm.size = Vector2(T, T)
	var wall: Color = th.wall
	many(bm, wmat(wall * .9, th.flesh), blocks)
	if not racks.is_empty(): shelve(racks)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if style > 0:
		box(st, Vector3(0, 1.25, -.03), Vector3(T, 2.5, .06)); box(st, Vector3(0, .08, .02), Vector3(T, .16, .06)); if style < 3: overhead()
		if style > 4: Rooms.hall_lamps(self); Rooms.dress(self, th, faces, f, gore)
	else: box(st, Vector3(0, 1.25, -.03), Vector3(T, 2.5, .06)); box(st, Vector3(0, .14, .06), Vector3(T, .28, .14)); box(st, Vector3(0, 2.38, .07), Vector3(T, .24, .18)); box(st, Vector3(-.92, 1.25, .05), Vector3(.16, 2.5, .13)); box(st, Vector3(.92, 1.25, .05), Vector3(.16, 2.5, .13))
	if style != 7 and not wet.is_empty(): Rooms.basin(self, f, gore)
	if not plan.is_empty(): Made.lights(self); Lofts.shine(self)
	if coats:
		Coat.spread(self, f.material_override); if houses: houses.setup(self); Roofs.lamps(self); houses.run(Vector2(-9, -9), 0, 0.0)
	if not flights.is_empty(): lamps.assign(lamps.filter(func(p: Vector3) -> bool: return not flights.any(func(e: Dictionary) -> bool: return Stack.covers(e, Vector2(p.x, p.z), .4))))
	if not plan.is_empty(): lit = lamp_row(lit, .55, 1.95); own_lamps(th)
	if style == 0: box(st, Vector3(0, .82, .02), Vector3(1.5, .92, .07)); box(st, Vector3(0, 1.78, .02), Vector3(1.5, .72, .07))
	if style == 0: for x in [-.66, .66]: for y in [.45, 1.18, 1.5, 2.06]: box(st, Vector3(x, y, .06), Vector3(.05, .05, .03))
	var skin := st.commit(); many(skin, wmat(wall, th.flesh * .8), faces); upper = [skin, faces, th, painted]; Coat.hang(self, painted); many(skin, wmat(wall, th.flesh * .8), backs[0]); Coat.hang(self, backs[1])
	fit("f_pipes", pipes)
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	box(st, Vector3(0, 1.98, .12), Vector3(1.0, .1, .06)); many(st.commit(), wmat(th.lamp, 0, 0, th.lamp, 4.5), lit, false)
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	box(st, Vector3(0, 2.08, .12), Vector3(1.2, .1, .2)); box(st, Vector3(0, 1.88, .12), Vector3(1.2, .08, .2)); many(st.commit(), wmat(wall * .6, 0, .8), lit)
	fit("f_growth", tumours)
	var n := 0
	for p: Vector3 in ([] if sky() and plan.is_empty() else lamps):
		var l := OmniLight3D.new(); l.position = p; l.light_color = th.lamp; l.light_energy = 3.4 if style == 0 else 2.3; l.omni_range = 10.0; l.omni_attenuation = 1.3; l.distance_fade_enabled = true; l.distance_fade_begin = 30; l.distance_fade_length = 8; l.light_volumetric_fog_energy = 1.4
		if not lamp_no.is_empty(): n = lamp_no[lamps.find(p)]
		l.set_meta("bad", n % 6 == 2); add_child(l); l.add_to_group("lamps")
		if style == 9: l.light_color = Color.from_hsv(fmod(n * .19, 1.0), .42, 1)
		if style == 8: l.light_energy = 1.7; l.omni_range = 7.5
		n += 1
	lift = Node3D.new(); lift.position = Vector3(goal.x, 0, goal.y); add_child(lift)
	var ring := MeshInstance3D.new(); var tr := TorusMesh.new(); tr.inner_radius = 1.5; tr.outer_radius = 1.68; tr.rings = 64; ring.mesh = tr; ring.scale.y = .3
	var rm := StandardMaterial3D.new(); rm.albedo_color = Color.BLACK; rm.emission_enabled = true; rm.emission = Color(1, .1, .05); rm.emission_energy_multiplier = 1.5; ring.material_override = rm; ring.name = "Ring"; lift.add_child(ring)
	lift_light = OmniLight3D.new(); lift_light.position.y = 1.5; lift_light.light_color = Color(1, .1, .05); lift_light.light_energy = 1; lift_light.omni_range = 6; lift.add_child(lift_light)
	if style in [1, 2] or style > 4: way_out()
	chart()
## Hanging lights: nothing on the walls, just pools from above.
func overhead() -> void:
	for j in range(3, N - 2, 5): for i in range(3 + (j % 2) * 2, N - 2, 5): lamps.append(Vector3((i + .5) * T, 2.9, (j + .5) * T))
## Tall storage racks, with three ways of stacking the same brown boxes.
func shelve(at_: Array) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in [-.97, .97]: for z in [-.62, .62]: box(st, Vector3(x, 1.5, z), Vector3(.07, 3.0, .07))
	many(st.commit(), wmat(Color(.02, .08, .3), 0, .3), at_)
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for y in [.2, 1.15, 2.1]: for z in [-.62, .62]: box(st, Vector3(0, y, z), Vector3(T, .1, .05))
	many(st.commit(), wmat(Color(.8, .3, .02), 0, .2), at_)
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for y in [.24, 1.19, 2.14]: box(st, Vector3(0, y, 0), Vector3(1.96, .03, 1.2))
	many(st.commit(), wmat(Color(.45, .42, .36), 0, 0), at_)
	for v in 3:
		var some := at_.filter(func(_t: Transform3D) -> bool: return randf() < 1.0 / (3 - v)); at_ = at_.filter(func(t: Transform3D) -> bool: return not t in some)
		var card := SurfaceTool.new(); card.begin(Mesh.PRIMITIVE_TRIANGLES); var tag := SurfaceTool.new(); tag.begin(Mesh.PRIMITIVE_TRIANGLES)
		for y in [.26, 1.21, 2.16]:
			var x := -.9
			while x < .75:
				var w := randf_range(.35, .8); w = minf(w, .92 - x); var h := randf_range(.35, .78)
				if randf() < .88: box(card, Vector3(x + w / 2, y + h / 2, randf_range(-.05, .05)), Vector3(w - .03, h, 1.05)); for z in [-1, 1]: box(tag, Vector3(x + w * .5, y + h * .5, z * .565), Vector3(w * .4, .1, .02))
				x += w
		if some.is_empty(): continue
		many(card.commit(), wmat([Color(.5, .33, .16), Color(.43, .27, .13), Color(.56, .4, .22)][v], 0, 0), some); many(tag.commit(), wmat([Color(.85, .84, .8), Color(.9, .65, .05), Color(.05, .2, .55)][v], 0, 0), some, false)
var door: Node3D
## The way out: a door you put together yourself, or a lift door standing in the middle of nothing.
func way_out() -> void:
	door = Node3D.new(); lift.add_child(door); var c := Color(.55, .4, .22) if style == 1 else Color(.3, .3, .28); var m := Arms.steel(c, .0 if style == 1 else .8, .5); var y := Arms.steel(Color(.1, .8, .35), 0, .5, Color(.1, 1, .4))
	for q in [[Vector3(-.75, 1.2, 0), Vector3(.14, 2.4, .3)], [Vector3(.75, 1.2, 0), Vector3(.14, 2.4, .3)], [Vector3(0, 2.4, 0), Vector3(1.64, .14, .3)], [Vector3(-.34, 1.17, 0), Vector3(.64, 2.3, .07)], [Vector3(.34, 1.17, 0), Vector3(.64, 2.3, .07)], [Vector3(0, 2.72, 0), Vector3(1.0, .3, .1)]]: Arms.part(door, Arms.block(q[1].x, q[1].y, q[1].z), m if q[0].y < 2.6 else y, q[0])
	door.rotation.y = PI / 4; door.position = Vector3(-1.0, 0, -1.0); built(0)
func built(k: float) -> void: if door: for i in door.get_child_count(): door.get_child(i).visible = i < ceili(k * door.get_child_count() - .01)
func unlock() -> void:
	built(1)
	(lift.get_node("Ring").material_override as StandardMaterial3D).emission = Color(.2, 1, .4)
	(lift.get_node("Ring").material_override as StandardMaterial3D).emission_energy_multiplier = 6
	lift_light.light_color = Color(.2, 1, .4); lift_light.light_energy = 5
## The sides of a wall that look at nothing, a rack or a car. Without them it is hollow as soon as somebody looks from there.
func rear(blocks: Array) -> Array:
	var tops := {}; var plain := []; var by := {}
	for x: Transform3D in blocks: tops[Vector2i(floori(x.origin.x / T), floori(x.origin.z / T))] = true
	for c: Vector2i in tops: for q: Vector2i in Coat.WAYS:
		var o := c + q
		if tops.has(o) or inner(o.x, o.y): continue
		var xf := Transform3D(Basis(Vector3.UP, atan2(q.x, q.y)), Vector3((c.x + .5 + q.x * .5) * T, 0, (c.y + .5 + q.y * .5) * T)); var id := Coat.on_wall(self, c.x, c.y, q)
		if houses: outer.append([xf, c, q, id])
		if id > 0: by.get_or_add(id, []).append(xf)
		else: plain.append(xf)
	return [plain, by]
## Distance to the first wall along a ray: [distance, wall normal], or [] when clear.
func ray(p: Vector2, d: Vector2, far: float, body := false, shot := false) -> Array:
	var i := floori(p.x / T); var j := floori(p.y / T)
	var sx := 1 if d.x > 0 else -1; var sy := 1 if d.y > 0 else -1
	var ix := absf(T / d.x) if absf(d.x) > 1e-5 else 1e9; var iy := absf(T / d.y) if absf(d.y) > 1e-5 else 1e9
	var tx := ((i + (1 if sx > 0 else 0)) * T - p.x) / d.x if absf(d.x) > 1e-5 else 1e9
	var ty := ((j + (1 if sy > 0 else 0)) * T - p.y) / d.y if absf(d.y) > 1e-5 else 1e9
	while true:
		var t := minf(tx, ty)
		if t > far: return []
		var n := Vector2(-sx, 0) if tx < ty else Vector2(0, -sy)
		if tx < ty: tx += ix; i += sx
		else: ty += iy; j += sy
		if not at(i, j) and (body or not hollow(i, j)) or shot and vetoed(i, j, 4): return [t, n]
	return []
func sees(a: Vector2, b: Vector2) -> bool:
	var d := b - a; var l := d.length()
	return l < .01 or ray(a, d / l, l).is_empty()
## Does a wall stand between this point and the camera?
func hides(p: Vector3, eye: Vector3) -> bool:
	var u := (eye - p).normalized() * .12; var q := p
	while q.y < 3.05:
		q += u
		if sky():
			if solid(q.x, q.z) and q.y < 2.6 and not inner(floori(q.x / T), floori(q.z / T)) and (not plan.is_empty() or what[clampi(floori(q.x / T), 0, N - 1) + clampi(floori(q.z / T), 0, N - 1) * N] in [5, 6, 7]): return true
			continue
		if solid(q.x, q.z) and not inner(floori(q.x / T), floori(q.z / T)) and q.y < {1: 3.05, 8: 1.0}.get(what[clampi(floori(q.x / T), 0, N - 1) + clampi(floori(q.z / T), 0, N - 1) * N], 2.5): return true
	return false
## The ground as monsters see it.
func walks() -> PackedByteArray:
	if veto.is_empty(): return open
	var o := open.duplicate()
	for i in o.size(): if veto[i] & 2: o[i] = 0
	return o
func slide(p: Vector2, r: float, who := 0) -> Vector2:
	for j in range(floori((p.y - r) / T), floori((p.y + r) / T) + 1): for i in range(floori((p.x - r) / T), floori((p.x + r) / T) + 1):
		if at(i, j) and (who == 0 or not vetoed(i, j, who)): continue
		var c := Vector2(clampf(p.x, i * T, i * T + T), clampf(p.y, j * T, j * T + T)); var d := p - c; var l := d.length()
		if l < 1e-4: continue
		if l < r: p = c + d / l * r
	for e: Array in rails:
		var c := Geometry2D.get_closest_point_to_segment(p, e[0], e[1]); var l := p.distance_to(c)
		if l < r and l > 1e-4: p = c + (p - c) / l * r
	return p
func flow(p: Vector2) -> void:
	var c := clampi(int(p.x), 0, M - 1) + clampi(int(p.y), 0, M - 1) * M
	if c == last_cell: return
	last_cell = c
	dist.fill(9999); dist[c] = 0
	var q := PackedInt32Array([c]); var h := 0
	while h < q.size():
		var k := q[h]; h += 1
		var e := dist[k] + 1; var x := k % M
		for o: int in [k + 1 if x < M - 1 else -1, k - 1 if x > 0 else -1, k + M, k - M]:
			if o < 0 or o >= M * M or dist[o] <= e: continue
			if open[(o % M) / 2 + (o / M) / 2 * N] == 0: continue
			dist[o] = e; q.append(o)
static var fixed := false # the self-test wants the same crates every time
## The other views look up, so the walls carry on and there is a ceiling. Built the first time it is wanted.
var upper: Array = []
var tall := 0.0 # how high the ceiling hangs, or the walls stand under the open sky, if the map says so
var roof: Node3D
func top() -> float:
	if bare: return 40.0
	if tall > 0 and not sky(): return tall
	if stacked and not sky(): return Stack.ceiling(style)
	return Rooms.TOP[style] if style > 4 else 40.0 if style > 2 else 3.0 if style == 2 else 7.5 if rooms.size() == 1 or style == 1 else 5.0
func lid(th: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/ceiling.gdshader")
	if stacked and Stack.open_up(self): m.set_shader_parameter("wells", Stack.holes(self, false)); m.set_shader_parameter("holed", true)
	for q in [["tint", (th.wall as Color).lerp(Color(.2, .19, .18), .5) if style == 0 else {1: Color(.5, .5, .5), 2: Color(.8, .74, .52), 5: Color(.2, .21, .22), 6: Color(.12, .09, .07), 7: Color(.75, .8, .8), 8: Color(.42, .34, .26), 9: Color(.62, .56, .46), 10: Color(.3, .26, .23), 11: Color(.5, .45, .3)}[style]], ["lamp", th.lamp], ["style", style]]: m.set_shader_parameter(q[0], q[1])
	return m
func indoors(on: bool) -> void:
	if roof: roof.visible = on
	if roof or not on or upper.is_empty() or sky() and tall <= 2.5: return
	if not plan.is_empty() and (sky() or tall > 0 or not heights.is_empty()): Lofts.raise(self); return
	roof = Node3D.new(); var th: Dictionary = upper[2]; var h := top(); var n0 := get_child_count(); var xs := []
	var y := 2.5
	while y < h - .01:
		for f: Transform3D in upper[1]: xs.append(Transform3D(f.basis * Basis.from_scale(Vector3(1, minf(2.5, h - y) / 2.5, 1)), f.origin + Vector3.UP * y))
		y += 2.5
	many(upper[0], wmat(th.wall * .8, th.flesh * .4), xs, false)
	for id: int in upper[3]:
		var ys := []; y = 2.5
		while y < h - .01:
			for f: Transform3D in upper[3][id]: ys.append(Transform3D(f.basis * Basis.from_scale(Vector3(1, minf(2.5, h - y) / 2.5, 1)), f.origin + Vector3.UP * y))
			y += 2.5
		many(Coat.sheet(self), Coat.skin(self, id), ys, false)
	var pm := PlaneMesh.new(); pm.size = Vector2(SIZE, SIZE); pm.flip_faces = true; var m := lid(th)
	var c := MeshInstance3D.new(); c.mesh = pm; c.material_override = m; c.position = Vector3(SIZE / 2, h, SIZE / 2); c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(c)
	if style > 0: # the tubes the light comes from
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); box(st, Vector3(), Vector3(1.7, .05, .55) if style in [1, 2, 5, 10] else Vector3(.6, .06, .6)); var at_ := []
		for p: Vector3 in (lamps if style not in [6, 8] else []): at_.append(Transform3D(Basis(), Vector3(p.x, minf(h - .04, 4.2), p.z)))
		many(st.commit(), wmat(th.lamp, 0, 0, th.lamp, 3.0), at_, false)
	elif h > 0: # girders
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); box(st, Vector3(0, -.05, 0), Vector3(.34, .1, SIZE)); box(st, Vector3(0, -.3, 0), Vector3(.08, .5, SIZE)); box(st, Vector3(0, -.55, 0), Vector3(.34, .08, SIZE)); var at_ := []
		for i in range(3, N, 3): if not flights.any(func(e: Dictionary) -> bool: return e.up and absf(e.o.x - i * T) < 3.4): at_.append(Transform3D(Basis(), Vector3(i * T, h, SIZE / 2)))
		many(st.commit(), Lofts.steel(self, th), at_, false)
		Lofts.trim(self, th)
	for n in get_children().slice(n0): remove_child(n); roof.add_child(n)
	add_child(roof)
var nav := Nav.new()
func _exit_tree() -> void: nav.stop()
## Can a body this wide walk straight from a to b?
func lane(a: Vector2, b: Vector2, r: float) -> bool:
	var u := b - a; var l := u.length()
	if l < .05: return true
	if not bad.is_empty() and crosses(a, b): return false
	u /= l; var s := Vector2(-u.y, u.x) * r
	if not rails.is_empty() and (barred(a, b) or barred(a + s, b + s) or barred(a - s, b - s)): return false
	if not veto.is_empty():
		for k in int(l) + 2: var q := a + u * minf(k, l); if vetoed(floori(q.x / T), floori(q.y / T), 2): return false
	return ray(a + s, u, l, true).is_empty() and ray(a - s, u, l, true).is_empty() and not solid(a.x + s.x, a.y + s.y) and not solid(a.x - s.x, a.y - s.y)
## Where the ground itself does harm: one byte a tile, empty when it does not anywhere.
func covered(p: Vector2) -> bool: return houses != null and houses.at(p) > 0
## The same, above one place: under a roof it is lower than under the sky.
func top_at(p: Vector2) -> float:
	if covered(p): return Roofs.H
	if heights.is_empty(): return top()
	var h := heights[clampi(floori(p.x / T), 0, N - 1) + clampi(floori(p.y / T), 0, N - 1) * N]
	return top() if h == 0 else 40.0 if h < 0 else h
var bad := PackedByteArray()
func harm(p: Vector2) -> bool: return not bad.is_empty() and p.x > 0 and p.y > 0 and p.x < N * T and p.y < N * T and bad[int(p.x / T) + int(p.y / T) * N] == 1
func crosses(a: Vector2, b: Vector2) -> bool:
	if harm(a): return false # already in it: any way out will do
	var n := int(a.distance_to(b) * 2.5) + 1
	for i in n: if harm(a.lerp(b, (i + 1.0) / n)): return true
	return false
## Nobody walks into fire by choice. Thrown, shoved hard or in mid air is another matter.
func keep_out(was: Vector2, p: Vector2) -> Vector2:
	var u := (p - was).normalized() * .3
	if harm(was) or not harm(p + u): return p
	for q: Vector2 in [Vector2(p.x, was.y), Vector2(was.x, p.y)]: if not harm(q + (q - was).normalized() * .3): return q
	return was
## A wall that was never a wall. Its faces come down, whatever hung on them goes, and what lay behind gets walls of its own.
func breach(cells: Array) -> void:
	var gone := func(x: Transform3D) -> bool: var b := x.basis.z.normalized(); return x.origin.y < 9 and cells.has(Vector2i(floori((x.origin.x - b.x * .15) / T), floori((x.origin.z - b.z * .15) / T)))
	if upper.is_empty(): return
	var nul := Transform3D(Basis.from_scale(Vector3.ONE * .0001), Vector3(0, -40, 0)); var slab: Array = upper[1].filter(gone); var th: Dictionary = upper[2]
	for n in get_children():
		if n is MultiMeshInstance3D: for i in n.multimesh.instance_count: if gone.call(n.multimesh.get_instance_transform(i)): n.multimesh.set_instance_transform(i, nul)
	for c: Vector2i in cells: open[c.x + c.y * N] = 1; what[c.x + c.y * N] = 0
	var faces := []; var caps := []; var fresh := {}; var slabs := {}
	for c: Vector2i in cells: for q in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
		var i: int = c.x + q[0]; var j: int = c.y + q[1]; if at(i, j): continue
		var xf := Transform3D(Basis(Vector3.UP, atan2(-q[0], -q[1])), Vector3((i + .5 - q[0] * .5) * T, 0, (j + .5 - q[1] * .5) * T)); var id := Coat.on_wall(self, i, j, Vector2i(-q[0], -q[1])) if not plan.is_empty() else 0
		if id > 0:
			if not fresh.has(id): fresh[id] = []
			fresh[id].append(xf)
		else: faces.append(xf)
		caps.append(Transform3D(Basis(), Vector3((i + .5) * T, 2.49, (j + .5) * T)))
	many(upper[0], wmat(th.wall, th.flesh * .8), faces); var pm := PlaneMesh.new(); pm.size = Vector2(T, T); many(pm, wmat(th.wall * .9, th.flesh), caps)
	upper[1] = upper[1].filter(func(x: Transform3D) -> bool: return not gone.call(x)) + faces
	for id: int in upper[3]: slabs[id] = upper[3][id].filter(gone); upper[3][id] = upper[3][id].filter(func(x: Transform3D) -> bool: return not gone.call(x))
	Coat.hang(self, fresh)
	for id: int in fresh: upper[3][id] = upper[3].get(id, []) + fresh[id]
	var s := Node3D.new(); add_child(s); var n0 := get_child_count(); Coat.hang(self, slabs); many(upper[0], wmat(th.wall, th.flesh * .8), slab); many(pm, wmat(th.wall * .9, th.flesh), cells.map(func(c: Vector2i) -> Transform3D: return Transform3D(Basis(), Vector3((c.x + .5) * T, 2.5, (c.y + .5) * T))))
	for n in get_children().slice(n0): remove_child(n); s.add_child(n)
	var tw := create_tween(); tw.tween_property(s, "position:y", -2.7, 2.2).set_trans(Tween.TRANS_SINE).set_delay(.15); tw.tween_callback(s.queue_free)
	if roof: roof.queue_free(); roof = null
	chart(); remake()
func chart() -> void:
	var im := Image.create(N * 4, N * 4, false, Image.FORMAT_RGBA8)
	for y in N * 4: for x in N * 4: if at(x / 4, y / 4): im.set_pixel(x, y, Color(.62, .5, .45, .55))
	map = ImageTexture.create_from_image(im)
## Is there furniture in the way?
func messy(a: Vector2, b: Vector2) -> bool:
	var n := int(a.distance_to(b) * 2)
	for i in range(2, n + 1): if nav.extra[Nav.cell(a.lerp(b, i / float(n)))] > 0: return true
	return false
## Where to head right now to follow the route: the farthest point along it that can be walked to in a straight line.
## bias spreads a crowd over the width of the corridor.
func way(p: Vector2, r: float, f: Nav.Field, end: Vector2, bias := 0.0) -> Vector2:
	if f.next.is_empty(): return end
	var k := Nav.cell(p)
	if f.next[k] < 0: return end
	var a := PackedInt32Array(); for i in 10:
		if f.next[k] < 0: break
		k = f.next[k]; a.append(k)
	var w := minf(r * .9, .85); var last := a.size() - 1
	for i: int in [last, 6, 4, 2, 1]:
		if i > last or i < 0: continue
		var q := end if f.dist[a[i]] == 0 else Nav.mid(a[i])
		if not lane(p, q, w) or i > 1 and r < .8 and messy(p, q): continue
		if bias != 0 and i > 1: var u := (q - p).normalized(); var side := q + Vector2(-u.y, u.x) * bias; if lane(p, side, w) and not messy(p, side): return side
		return q
	return Nav.mid(a[0])
func steer(p: Vector2, field := PackedInt32Array()) -> Vector2:
	var dist := field if not field.is_empty() else self.dist
	var x := clampi(int(p.x), 1, M - 2); var y := clampi(int(p.y), 1, M - 2); var best := dist[x + y * M]; var g := Vector2()
	for j in range(-1, 2): for i in range(-1, 2):
		var d := dist[x + i + (y + j) * M]
		if d < best and (i == 0 or j == 0 or (dist[x + i + y * M] < 9999 and dist[x + (y + j) * M] < 9999)): best = d; g = Vector2(x + i + .5, y + j + .5)
	return (g - p).normalized() if g != Vector2() else Vector2()
func _process(d: float) -> void:
	if surf:
		for r: Array in rings: r[1] += d
		rings = rings.filter(func(r: Array) -> bool: return r[1] < 3); var v := PackedVector4Array(); for r: Array in rings: v.append(Vector4(r[0].x, r[0].y, r[1], r[2]))
		v.resize(12); var h := lerpf(-Rooms.DEEP + .02, -.14, full); surf.position.y = h; var m := surf.material_override as ShaderMaterial; m.set_shader_parameter("rings", v); m.set_shader_parameter("full", full); bed.set_shader_parameter("water", h)
	var t := Time.get_ticks_msec() / 1000.0
	for l: OmniLight3D in get_tree().get_nodes_in_group("lamps"):
		if style in [3, 4] or stacked and not is_ancestor_of(l): continue
		if l.has_meta("out"): l.light_energy = 2.2 * float(l.get_meta("out") == 1 and sin(t * 31 + l.position.x) * sin(t * 5.1 + l.position.z) > .2); continue
		if style > 0:
			var bad: bool = l.get_meta("bad") and style in [2, 5, 6, 8, 11]; var on := power if power >= 1 or power <= 0 else power * float(sin(t * 47 + l.position.x * 3) > -.2)
			if style == 10: l.light_energy = 1.1 + 3.2 * pow(maxf(0, sin(t * 3.2 - l.position.x * .09)), 3); continue
			l.light_energy = {5: 2.6, 6: 2.4, 8: 1.8, 9: 2.8}.get(style, 2.3) * on * (1.0 if not bad or sin(t * 23 + l.position.x) * sin(t * 7.3 + l.position.z) > -.25 else .2); continue
		if l.get_meta("bad"): l.light_energy = 3.4 if sin(t * 23 + l.position.x) * sin(t * 7.3 + l.position.z) > -.25 else .15
