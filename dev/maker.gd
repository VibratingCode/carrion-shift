extends Node
## The map maker. Draws maps with the game's own rooms, lights and monsters, and lets you walk into them at once.
## Only exists in the copy made for whoever makes the game: the players' build leaves this folder out.
const P := preload("res://dev/pieces.gd")
const Check := preload("res://dev/check.gd")
const Trips := preload("res://dev/campaign.gd")
const Desk := preload("res://dev/desk.gd")
const N := 40
const T := 2.0
const TOOLS := [["pick", "Select", "V", "Click a thing to change it. Drag to move it, drag a white grip to resize it. Ctrl click picks more, Shift click everything up to there. Drag over nothing for a box"], ["brush", "Paint", "B", "Drag to paint. A thing goes down once: hold to slide it, hold Shift to aim it. [ and ] change the size"], ["box", "Box", "R", "Drag out a solid block of whatever is picked"], ["frame", "Room", "O", "Drag out a room: floor inside, wall round it"], ["line", "Line", "L", "Drag a straight line"], ["fill", "Fill", "F", "Fills everything joined to where you click"], ["wipe", "Erase", "X", "Drag to clear things away. On bare floor it fills the ground back in"], ["copy", "Copy", "C", "Click in a room to take all of it, doors and furniture too, or drag over a piece. Then click to put it down again. T turns it, Y mirrors it"], ["scatter", "Scatter", "U", "Drag to strew a thing about, turned every which way. [ and ] change how widely"], ["wire", "Connect", "J", "Click what sends the signal, then what it sets off. Again to unplug it"]]
const AROUND := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const LAYERS := ["Scenery", "Monsters", "Pickups", "Areas, hazards", "Lights, marks"]
var g: Node
var desk: Node # the interface
var m := {}
var grid := PackedByteArray()
var fl := PackedByteArray() # the finishes on it, see Coat
var wl := PackedByteArray()
var daubed := {} # what this stroke painted: Vector3i(x, y, side or -1)
var path := "" # where it was last saved
var saved_as := "" # what it looked like then
var tool := "brush"
var piece := "."
var tab := 0
var size := 1
var mirror := 0 # 0 none, 1 left and right, 2 top and bottom, 3 both
var snap := true
var lines := true # the grid
var bright := true
var trail := true
var stamp := {}
var sel: Array = []
var fresh: Array = [] # what the click that is still held put down: [thing, which mirror]
var clip := {} # Ctrl C. Stays when another map is opened
var cling := false # scenery turns its back to the wall
var below := true # the floor underneath shows through
var hide := {} # layers
var lock := {}
var prefs := {faves = [], seen = false, moves = false}
var recent: Array = []
var test := {god = false, guns = false, calm = false}
var grip: Variant = null # [which side, the box as it was, the thing as it was]
var wire_from: Variant = null
var painting: Variant = null # the hazard under the brush
var under: MeshInstance3D
var trip := Trips.new() # campaigns
var after := {} # the map this one leads to
var strayed := false # playing another map than the one on the table
var kept_at := -999.0
var refused := ""
var undo_: Array = []
var redo_: Array = []
var faults: Array = []
## the view
var at := Vector2(40, 40)
var want_at := Vector2(40, 40)
var far := 46.0
var want_far := 46.0
var yaw := PI / 4
var want_yaw := PI / 4
var tilt := .95
var want_tilt := .95
var over_top := false
## the hand
var hover := Vector2(40, 40) # where the cursor is on the ground
var down := false
var wiping := false
var began := Vector2()
var last := Vector2()
var stroke := "" # the map before this stroke
var touched := false
var moving: Array = [] # [thing, offset]
var picked_late := false # Ctrl or Shift did something with this click
var clicked: Variant = null
var before_grid := PackedByteArray()
var turn := 0
var sly := Vector2() # where a pad moves the cursor
var pad_tool := false
var stale := false # the ground has changed
var vis: Array = [] # [what it was built from, node]
var bodies: Array = []
var sheet: MeshInstance3D
var ghost: MultiMeshInstance3D
const AIDS := 1 << 18 # the layer of what only helps drawing, and stays out of pictures
var ghost_key := ""
var idle := 0.0
var clock := 0.0
var dirty_at := -1.0
var last_run := {} # where he went the last time
var built_ms := 0
var ready_ := false
func dir() -> String:
	if g.part != "": return g.shot_dir + "/maps_" + g.part
	for a in OS.get_cmdline_user_args(): if a.begins_with("--maps="): return a.substr(7)
	return OS.get_executable_path().get_base_dir() + "/maps" if not OS.has_feature("editor") else "user://maps"
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; get_window().title = "Carrion Shift Map Maker"; trip.k = self; for d in ["", "/rooms", "/old", "/campaigns"]: DirAccess.make_dir_recursive_absolute(dir() + d)
	var pm := PlaneMesh.new(); pm.size = Vector2(80, 80); sheet = MeshInstance3D.new(); sheet.mesh = pm; sheet.position = Vector3(40, .045, 40); sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var sm := ShaderMaterial.new(); sm.shader = Shader.new()
	sm.shader.code = "shader_type spatial; render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled; varying vec3 w; void vertex() { w = VERTEX + vec3(40.0, 0.0, 40.0); } void fragment() { vec2 e = abs(fract(w.xz / 2.0 + 0.5) - 0.5) * 2.0; vec2 d = fwidth(w.xz) * 1.1; float a = max(1.0 - smoothstep(0.0, 1.0, e.x / d.x), 1.0 - smoothstep(0.0, 1.0, e.y / d.y)); vec2 e5 = abs(fract(w.xz / 10.0 + 0.5) - 0.5) * 10.0; float b = max(1.0 - smoothstep(0.0, 1.0, e5.x / d.x), 1.0 - smoothstep(0.0, 1.0, e5.y / d.y)); vec2 m = abs(w.xz - 40.0); float c = 1.0 - smoothstep(0.0, 1.6, min(m.x, m.y) / d.x); ALBEDO = vec3(0.95, 0.88, 0.8); ALPHA = max(max(a * 0.13, b * 0.2), c * 0.3); }"
	sheet.material_override = sm; sheet.layers = AIDS; g.add_child(sheet)
	var gm := MultiMesh.new(); gm.transform_format = MultiMesh.TRANSFORM_3D; gm.use_colors = true; var bm := BoxMesh.new(); bm.size = Vector3(1.96, 1, 1.96); gm.mesh = bm; gm.instance_count = N * N; gm.visible_instance_count = 0
	ghost = MultiMeshInstance3D.new(); ghost.layers = AIDS; ghost.multimesh = gm; ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var gh := StandardMaterial3D.new(); gh.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; gh.vertex_color_use_as_albedo = true; gh.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; gh.disable_fog = true; ghost.material_override = gh; ghost.custom_aabb = AABB(Vector3(-5, -2, -5), Vector3(90, 9, 90)); g.add_child(ghost)
	under = MeshInstance3D.new()
	var um := PlaneMesh.new()
	um.size = Vector2(80, 80)
	under.mesh = um
	under.position = Vector3(40, .06, 40)
	under.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	under.visible = false
	g.add_child(under)
	var o: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir() + "/prefs.txt")) if FileAccess.file_exists(dir() + "/prefs.txt") else null
	if o is Dictionary: prefs.merge(o, true)
func keep_prefs() -> void: store(dir() + "/prefs.txt", JSON.stringify(prefs))
## ---------- coming and going ----------
func show_up() -> void:
	if not trip.now.is_empty() or strayed: last_run = {}
	elif g.made.on and g.made.data.has("tiles"): last_run = {track = g.made.track.duplicate(), tracks = g.made.tracks.duplicate(true), floor = int(g.made.data.at), hurts = g.made.hurts.duplicate(), at = g.made.end_at if g.state == "end" else g.player.p, dead = g.player.hp <= 0, kills = g.level_kills, time = g.clock}
	trip.now = {}; strayed = false
	g.clear_level(); g.state = "make"; g.get_tree().paused = false; Engine.time_scale = 1; g.slowmo = 0; g.sfx.want = 0; g.player.p = Vector2(-50, -50); g.player.fall = 0; g.player.torch.visible = false; g.air(false); g.pain = 1.0
	for a: Array in g.player.guns: for n: Node3D in a: n.visible = false
	for n: Node3D in g.player.relics.values() + g.player.wears.values() + [g.player.torch]: n.visible = false
	for n in g.player.get_children(): if n is Node3D and n != g.player.torch: n.visible = false
	for l: Node in g.get_tree().get_nodes_in_group("showlights"): l.visible = false
	for q: Control in [g.ui.hud, g.ui.title, g.ui.shop, g.ui.pause, g.ui.over, g.ui.opts, g.ui.modes, g.ui.files, g.ui.crewp, g.ui.loadp, g.ui.bindp, g.ui.ridep]: q.visible = false
	g.ui.cross.visible = false; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; g.env.volumetric_fog_enabled = false; g.cam.far = 400; g.cam.near = .3
	if m.is_empty():
		var old := Made.read(dir() + "/last.json"); var o: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir() + "/last.txt")) if FileAccess.file_exists(dir() + "/last.txt") else null
		take(old if not old.is_empty() else Made.blank()); if o is Dictionary: path = o.get("path", "") if FileAccess.file_exists(o.get("path", "")) else ""; saved_as = FileAccess.get_file_as_string(path) if path != "" else ""
		if saved_as == "" and old.is_empty(): saved_as = text()
	rebuild(); if desk == null: desk = Desk.new(); desk.k = self; g.ui.add_child(desk); desk.setup()
	desk.visible = true; ready_ = true; sheet.visible = lines; ghost.visible = true; desk.names(); desk.panel()
	if int(prefs.seen) < 19 and g.part == "": desk.tour(0)
func play(here := false) -> void:
	if not ready_ or g.state != "make": return
	settle(); keep(); var bad := faults.filter(func(q: Array) -> bool: return q[0] == 2 and q[1].begins_with("The start")); if not bad.is_empty() and not here: desk.say(bad[0][1]); return
	if here and (not Made.CODE.has(char(grid[idx(cell(hover))])) or Made.CODE[char(grid[idx(cell(hover))])][0] == 0): desk.say("Point at some floor first"); return
	leave_table()
	if test.god: g.god = true
	g.made.enter(readied(m.duplicate(true)), hover if here else Vector2.INF)
func leave_table() -> void:
	desk.visible = false; sheet.visible = false; ghost.visible = false; under.visible = false; wipe_vis(); bodies.clear(); g.cam.far = 90; g.set_quality(g.quality)
	for n in g.player.get_children(): if n is Node3D: n.visible = true
	if test.god: g.god = true
## The map with whatever is ticked under More.
func readied(d: Dictionary) -> Dictionary:
	if test.calm:
		for i in d.floors.size():
			var L: Array = Made.things_on(d, i).filter(func(t: Dictionary) -> bool: return not Horde.KIND.has(t.k))
			if i == int(d.at): d.things = L
			else: d.floors[i].things = L
	if test.guns: d.rules.kit = 3
	return d
## He is out: the name of what comes next, or nothing.
func what_next(M: Made) -> String:
	if not trip.now.is_empty(): return trip.won()
	var d := Made.read(dir() + "/" + String(M.rules.next) + ".json") if String(M.rules.next) != "" else {}
	if d.is_empty(): return ""
	after = d
	return Trips.title(d, M.rules.next)
func play_next(_n: String) -> void:
	if not trip.now.is_empty(): trip.onward()
	else: strayed = true; g.made.enter(readied(after))
## The same map once more, with what he had when he walked in.
func again() -> void:
	if not trip.now.is_empty(): trip.wear(trip.now.kit)
func wipe_vis() -> void:
	for q: Array in vis: if is_instance_valid(q[1]): q[1].queue_free()
	vis = []
## ---------- the map itself ----------
func text() -> String: return JSON.stringify(m, "\t")
func take(d: Dictionary) -> void: m = Made.mend(d); read_grid(); sel = []; stale = true; look_over()
func read_grid() -> void:
	grid = String(m.tiles).to_ascii_buffer()
	fl = String(m.fl if m.fl != "" else " ".repeat(N * N)).to_ascii_buffer()
	wl = String(m.wl if m.wl != "" else " ".repeat(N * N * 4)).to_ascii_buffer()
func write_grid() -> void:
	m.tiles = grid.get_string_from_ascii()
	m.fl = fl.get_string_from_ascii() if fl.count(32) < fl.size() else ""
	m.wl = wl.get_string_from_ascii() if wl.count(32) < wl.size() else ""
func look_over() -> void: faults = Check.run(m)
static func cell(p: Vector2) -> Vector2i: return Vector2i(floori(p.x / T), floori(p.y / T))
static func idx(c: Vector2i) -> int: return clampi(c.x, 0, N - 1) + clampi(c.y, 0, N - 1) * N
static func inside(c: Vector2i) -> bool: return c.x > 0 and c.y > 0 and c.x < N - 1 and c.y < N - 1
## Everything that changes the map goes through here, so it can all be taken back.
func act(f: Callable) -> void: var was := JSON.stringify(m); claim(); f.call(); write_grid(); note(was)
func note(was: String) -> void:
	if was == JSON.stringify(m): return
	undo_.append(was); if undo_.size() > 300: undo_.pop_front()
	redo_.clear(); changed()
func changed() -> void: look_over(); dirty_at = clock; stale = true; if desk: desk.sync()
func back(a: Array, b: Array) -> void:
	if a.is_empty() or down: Sfx.play("nope", -16); return
	b.append(JSON.stringify(m)); var n := sel.size(); take(JSON.parse_string(a.pop_back())); if n > 0: desk.panel()
	changed(); Sfx.play("it_ui_tick", -10)
func undo() -> void: back(undo_, redo_)
func redo() -> void: back(redo_, undo_)
func slug(s: String) -> String:
	var o := ""; for c in s.to_lower(): o += c if c in "abcdefghijklmnopqrstuvwxyz0123456789" else "-"
	while o.contains("--"): o = o.replace("--", "-")
	return o.trim_prefix("-").trim_suffix("-")
func store(p: String, s: String) -> bool:
	var f := FileAccess.open(p + ".new", FileAccess.WRITE); if f == null: return false
	f.store_string(s); f.close(); if FileAccess.get_file_as_string(p + ".new") != s: return false
	return DirAccess.rename_absolute(p + ".new", p) == OK
## Always on disk, whatever happens.
func keep() -> void:
	dirty_at = -1
	store(dir() + "/last.json", text())
	store(dir() + "/last.txt", JSON.stringify({path = path}))
	if clock - kept_at < 180 or not unsaved(): return
	kept_at = clock # and every few minutes a copy that stays: the oldest of twelve makes room
	var best := ""
	var bt := 1 << 62
	for i in 12:
		var f := "%s/old/auto-%d.json" % [dir(), i + 1]
		var t := FileAccess.get_modified_time(f) if FileAccess.file_exists(f) else 0
		if t < bt: bt = t; best = f
	store(best, text())
func earlier() -> Array:
	var o := []
	for f in DirAccess.get_files_at(dir() + "/old"):
		if f.ends_with(".json") and not f.begins_with("room-"): o.append([dir() + "/old/" + f, FileAccess.get_modified_time(dir() + "/old/" + f)])
	o.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	return o.slice(0, 24)
func save(as_new := false) -> bool:
	settle(); if String(m.name).strip_edges() == "": desk.ask_name(); return false
	var to: String = dir() + "/" + (slug(m.name) if slug(m.name) != "" else "map") + ".json"
	if slug(m.name) in ["last", "autosave"]: to = to.replace(".json", "-map.json")
	if to != path and FileAccess.file_exists(to) or as_new: var k := 2; var base := to.trim_suffix(".json"); while FileAccess.file_exists(to): to = "%s-%d.json" % [base, k]; k += 1
	if FileAccess.file_exists(to): store(dir() + "/old/" + to.get_file(), FileAccess.get_file_as_string(to))
	if not store(to, text()): desk.say("It could not be saved. Is the folder still there?"); Sfx.play("nope", -8); return false
	path = to; saved_as = text(); keep(); desk.say("Saved"); Sfx.play("it_ui_ok", -8); desk.sync(); return true
func unsaved() -> bool: return text() != saved_as
func fresh_map(d: Dictionary, name_ := "") -> void:
	settle(); if not m.is_empty() and unsaved(): undo_.append(JSON.stringify(m))
	take(d); m.name = name_; path = ""; saved_as = ""; last_run = {}; changed(); keep(); desk.names(); desk.panel(); want_at = Vector2(40, 40)
func open(p: String) -> bool:
	var d := Made.read(p); if d.is_empty(): desk.say("That file is not a map"); return false
	fresh_map(d, d.name); path = p; saved_as = text(); undo_.clear(); redo_.clear(); keep(); desk.names(); desk.sync(); return true
func maps() -> Array: # newest first
	var o := []; for f in DirAccess.get_files_at(dir()): if f.ends_with(".json") and f != "last.json": o.append([dir() + "/" + f, FileAccess.get_modified_time(dir() + "/" + f)])
	o.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1]); return o.map(func(q: Array) -> String: return q[0])
## Out of the way, not out of the world: it can still be fetched from the folder called old.
func bin(p: String) -> void: DirAccess.rename_absolute(p, dir() + "/old/" + p.get_file()); if p == path: path = ""; saved_as = ""
## ---------- painting ----------
func mirrored(c: Vector2i) -> Array:
	var o := [c]; if mirror & 1: o.append(Vector2i(N - 1 - c.x, c.y))
	if mirror & 2: for q: Vector2i in o.duplicate(): o.append(Vector2i(q.x, N - 1 - q.y))
	return o
func mirrored_p(p: Vector2) -> Array:
	var o := [[p, 0]]; if mirror & 1: o.append([Vector2(80 - p.x, p.y), 1])
	if mirror & 2: for q: Array in o.duplicate(): o.append([Vector2(q[0].x, 80 - q[0].y), q[1] + 2])
	return o
func ink(c: Vector2i, w: String) -> void:
	for q: Vector2i in mirrored(c):
		if inside(q):
			grid[idx(q)] = w.unicode_at(0)
			touched = true
			if w == " ": # nothing is left of it, its paint neither
				fl[idx(q)] = 32
				for d in 4: wl[idx(q) * 4 + d] = 32
func ground() -> bool: return piece.length() == 1
## ---------- finishes ----------
func coat() -> bool: return Coat.is_(piece)
## The sides of walls that belong to this tile: its own if it is wall, or those that look at it.
func sides_of(c: Vector2i) -> Array:
	var o := []
	for d in 4:
		if not floor_(c):
			if inside(c + Coat.WAYS[d]) and floor_(c + Coat.WAYS[d]): o.append(Vector3i(c.x, c.y, d))
		else:
			var n: Vector2i = c + Coat.WAYS[d]
			if not floor_(n): o.append(Vector3i(n.x, n.y, (d + 2) % 4))
	return o
func daub(c: Vector2i, id: int) -> void:
	for q: Vector2i in mirrored(c):
		if piece.begins_with("cf_"):
			if not floor_(q): continue
			fl[idx(q)] = 64 + id if id > 0 else 32
			daubed[Vector3i(q.x, q.y, -1)] = true
			touched = true
		else:
			for f: Vector3i in sides_of(q): put_side(f, id)
func put_side(f: Vector3i, id: int) -> void:
	wl[idx(Vector2i(f.x, f.y)) * 4 + f.z] = 64 + id if id > 0 else 32
	daubed[f] = true
	touched = true
## ---------- one side of a wall ----------
var facing := Vector3i(-1, -1, -1) # the side of a wall right under the cursor: its tile, and which way it looks
var facing_at := Vector2.INF # where the cursor was then
var way := -1 # the way the side looks that this stroke is about
var last_side := Vector3i(-1, -1, -1)
func bare(c: Vector2i, d: int) -> bool: return inside(c) and not floor_(c) and floor_(c + Coat.WAYS[d])
## The side of a wall that is seen at this spot of the screen. None on top of a wall or on the floor.
func side_seen(s: Vector2) -> Vector3i:
	var none := Vector3i(-1, -1, -1)
	var o: Vector3 = g.cam.project_ray_origin(s)
	var u: Vector3 = g.cam.project_ray_normal(s)
	var flat := Vector2(u.x, u.z)
	if u.y > -.02 or flat.length() < .02: return none
	var a := o + u * maxf(0, (o.y - 2.5) / -u.y)
	var p := Vector2(a.x, a.z)
	if not floor_(cell(p)): return none
	var hit: Array = g.level.ray(p, flat.normalized(), a.y / -u.y * flat.length(), true)
	if hit.is_empty(): return none
	var c := cell(p + flat.normalized() * hit[0] - hit[1] * .02)
	var d := Coat.WAYS.find(Vector2i(hit[1]))
	return Vector3i(c.x, c.y, d) if d >= 0 and bare(c, d) else none
## The one side that is meant here: what the cursor is on, else the one this stroke began with, else the nearest.
func side_at(p: Vector2) -> Vector3i:
	if facing.x >= 0 and facing_at.distance_to(p) < .001: return facing
	var best := Vector3i(-1, -1, -1)
	var bl := 1e9
	for f: Vector3i in sides_of(cell(p)):
		if down and f.z == way: return f
		var l := p.distance_to((Vector2(f.x, f.y) + Vector2(.5, .5) + Vector2(Coat.WAYS[f.z]) * .5) * T)
		if l < bl: bl = l; best = f
	return best
## The sides the brush takes here, along the wall when it is a wide one.
func sides_under(p: Vector2) -> Array:
	var f := side_at(p)
	if f.x < 0: return []
	var o := []
	var along: Vector2i = (Coat.WAYS[f.z] as Vector2i).abs()
	along = Vector2i(along.y, along.x)
	var from := Vector2i(last_side.x, last_side.y) if down and last_side.x >= 0 and last_side.z == f.z else Vector2i(f.x, f.y)
	for c: Vector2i in between(from, Vector2i(f.x, f.y)):
		for i in size:
			var q := c + along * (i - (size - 1) / 2)
			var s := Vector3i(q.x, q.y, f.z)
			if bare(q, f.z) and s not in o: o.append(s)
	return o
## The sides a box or a line takes. A box over floor does the walls round that floor; a line keeps to one side.
func sides_in(list: Array) -> Array:
	var o := []
	var f := side_at(began if down else hover)
	var room: bool = tool == "box" and list.any(func(q: Array) -> bool: return floor_(q[0]))
	for q: Array in list:
		if room and not floor_(q[0]): continue
		for s: Vector3i in sides_of(q[0]):
			if (room or s.z == f.z) and s not in o: o.append(s)
	return o
func other_sides(f: Vector3i) -> Array:
	var o := [f]
	if mirror & 1: o.append(Vector3i(N - 1 - f.x, f.y, [0, 3, 2, 1][f.z]))
	if mirror & 2: for q: Vector3i in o.duplicate(): o.append(Vector3i(q.x, N - 1 - q.y, [2, 1, 0, 3][q.z]))
	return o.filter(func(q: Vector3i) -> bool: return bare(Vector2i(q.x, q.y), q.z))
func daub_sides(list: Array, id: int) -> void: for f: Vector3i in list: for q: Vector3i in other_sides(f): put_side(q, id)
func daub_here(p: Vector2, id: int) -> void:
	daub_sides(sides_under(p), id)
	last_side = side_at(p)
	if last_side.x >= 0: way = last_side.z
func wallish() -> bool: return piece.begins_with("cw_")
## How far it is from wall to wall here, the short way.
func girth(c: Vector2i) -> int:
	var o := N
	for u: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
		var n := 1
		for s: int in [1, -1]:
			var q := c + u * s
			while floor_(q) and n < 9: n += 1; q += u * s
		o = mini(o, n)
	return o
## The whole room round a tile. It stops at doors, and where it gets narrow.
func room_of(c: Vector2i) -> Array:
	if not floor_(c): return []
	var gates := {}
	for t: Dictionary in m.things: if t.k == "door": for q: Vector2i in Tale.tiles(t): gates[q] = true
	var slim := girth(c) <= 3
	var seen := {c: true}
	var todo := [c]
	var edge := {}
	while not todo.is_empty():
		var q: Vector2i = todo.pop_back()
		for u: Vector2i in AROUND:
			var n := q + u
			if not floor_(n) or seen.has(n) or gates.has(n): continue
			if (girth(n) <= 3) != slim: edge[n] = true; continue
			seen[n] = true
			todo.append(n)
	if slim: return seen.keys()
	for e: Vector2i in edge: # a gap behind a pillar is still the same room, if it leads nowhere else
		if seen.has(e): continue
		var bit := {e: true}
		var ok := true
		todo = [e]
		while not todo.is_empty():
			var q: Vector2i = todo.pop_back()
			for u: Vector2i in AROUND:
				var n := q + u
				if not floor_(n) or seen.has(n) or bit.has(n): continue
				if gates.has(n) or girth(n) > 3: ok = false; continue
				bit[n] = true
				todo.append(n)
		if ok and bit.size() <= 16: seen.merge(bit)
	return seen.keys()
## The room to fill: the one a wall looks into, when a wall is what was clicked.
func room_here(p: Vector2) -> Array:
	var f := side_at(p) if wallish() else Vector3i(-1, -1, -1)
	return room_of(cell(p) if f.x < 0 or floor_(cell(p)) and facing.x < 0 else Vector2i(f.x, f.y) + Coat.WAYS[f.z])
func coat_at(p: Vector2) -> String:
	var c := cell(p)
	if floor_(c) and not piece.begins_with("cw_"): return "cf_%d" % (fl[idx(c)] - 64) if fl[idx(c)] > 64 else ""
	var f := side_at(p)
	var w := wl[idx(Vector2i(f.x, f.y)) * 4 + f.z] if f.x >= 0 else 32
	return "cw_%d" % (w - 64) if w > 64 else ""
func brush_cells(c: Vector2i) -> Array:
	var o := []; var a := -(size - 1) / 2; for y in size: for x in size: o.append(c + Vector2i(a + x, a + y))
	return o
static func between(a: Vector2i, b: Vector2i) -> Array:
	var o := []; var n := maxi(absi(b.x - a.x), absi(b.y - a.y)); for i in n + 1: o.append(Vector2i(Vector2(a).lerp(Vector2(b), i / float(maxi(1, n))).round()))
	return o
static func boxed(a: Vector2i, b: Vector2i) -> Rect2i: return Rect2i(Vector2i(mini(a.x, b.x), mini(a.y, b.y)), (b - a).abs() + Vector2i.ONE)
## The tiles the tool would change if you let go now.
func planned() -> Array:
	var a := cell(began); var b := cell(hover); var o := []
	match tool:
		"box": var r := boxed(a, b) if down else Rect2i(b, Vector2i.ONE); for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x): o.append([Vector2i(x, y), piece if ground() or coat() else "h" if P.paint(piece) else "."])
		"frame": var r := boxed(a, b) if down else Rect2i(b, Vector2i.ONE); for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x): o.append([Vector2i(x, y), (piece if ground() and piece not in [".", "~", " "] else "#") if x in [r.position.x, r.end.x - 1] or y in [r.position.y, r.end.y - 1] else "~" if piece == "~" else "."])
		"line": for c: Vector2i in (between(a, b) if down else [b]): for q: Vector2i in brush_cells(c): o.append([q, piece if ground() or coat() else "h" if P.paint(piece) else "."])
	return o
func floor_(c: Vector2i) -> bool: return inside(c) and Made.CODE[char(grid[idx(c)])][0] == 1
## The nearest bit of wall to hang something on: [where, which way it faces].
func wall_near(p: Vector2, far_ := 3.2) -> Array:
	var best := []
	var bl := far_
	var c := cell(p)
	for y in range(c.y - 2, c.y + 3):
		for x in range(c.x - 2, c.x + 3):
			var f := Vector2i(x, y)
			if not floor_(f): continue
			for u: Vector2i in AROUND:
				if floor_(f + u): continue
				var mid := (Vector2(f) + Vector2(.5, .5)) * T + Vector2(u) * T / 2
				var along := Vector2(-u.y, u.x)
				var k := clampf((p - mid).dot(along), -1, 1)
				if snap: k = snappedf(k, .5)
				var w := mid + along * k
				if p.distance_to(w) < bl:
					bl = p.distance_to(w)
					best = [w - Vector2(u) * .06, fposmod(rad_to_deg(atan2(-u.x, -u.y)), 360)]
	return best
## Whatever stands where this would go.
func crowd(id: String, w: Vector2, ignore: Array) -> Variant:
	var a := P.wide(id)
	for t: Dictionary in m.things:
		if t.has("q") or ignore.any(func(q: Dictionary) -> bool: return is_same(q, t)): continue
		var l := w.distance_to(Made.v2(t.p))
		var b := P.wide(t.k)
		if a > 0 and b > 0 and l < (a + b) * .86 or a == 0 and t.k == id and l < .3 or Stage.on_wall(id) and Stage.on_wall(t.k) and l < .6: return t
	return null
## Where a thing really ends up when it is put down here: [place, turn, why not]
func aim(id: String, p: Vector2, r: float, ignore := [], near_too := true) -> Array:
	var w := snapped_(p, id)
	if Stage.on_wall(id):
		var q := wall_near(p)
		if q.is_empty(): return [w, r, "Point at a wall"]
		w = q[0]; r = q[1]
	elif id == "light" or Gadgets.is_air(id): # up in the air there is room for everything
		if inside(cell(w)): return [w, r, ""]
	elif id == "car":
		r = fposmod(snappedf(r, 90), 360)
		w = (Vector2(cell(w)) + Vector2(.5, .5)) * T
	elif cling and Stage.stands(id):
		var q := wall_near(p, 1.6)
		if not q.is_empty():
			r = q[1]
			w = q[0] + Vector2(sin(deg_to_rad(r)), cos(deg_to_rad(r))) * maxf(.1, P.wide(id) * .75)
	if not floor_(cell(w)): return [w, r, "There is no floor there"]
	var o: Variant = crowd(id, w, ignore)
	if o == null: return [w, r, ""]
	if near_too and not Stage.on_wall(id):
		for far_: float in [.5, 1.0, 1.5]:
			for i in 8:
				var x := w + Vector2.from_angle(i * TAU / 8) * far_
				if snap: x = snapped_(x, id)
				if floor_(cell(x)) and x.distance_to(w) < 1.7 and crowd(id, x, ignore) == null: return [x, r, ""]
	return [w, r, "%s is in the way" % P.find(o.k)[1]]
static func mirror_turn(r: float, code: int) -> float: return r if code == 0 else fposmod(-r if code == 1 else 180 - r if code == 2 else 180 + r, 360)
func put(id: String, p: Vector2, near_too := true, r := -1.0) -> void:
	if id in ["start", "exit"]:
		m[id] = [snappedf(p.x, .5), snappedf(p.y, .5)]
		m["sf" if id == "start" else "ef"] = m.at
		touched = true
		return
	if r < 0: r = turn
	for q: Array in mirrored_p(p):
		var a := aim(id, q[0], mirror_turn(r, q[1]), [], near_too)
		if a[2] != "":
			if q[1] == 0: refused = a[2]
			continue
		var t := P.make(id, a[0])
		t.r = int(a[1])
		m.things.append(t)
		fresh.append([t, q[1]])
		touched = true
	if not id in recent.slice(0, 1):
		recent.erase(id); recent.push_front(id); recent = recent.slice(0, 16)
func snapped_(p: Vector2, id := piece) -> Vector2: var k := 1.0 if id in ["car", "nest", "portal", "switch"] else .5; return (p / k).round() * k if snap else p
static func layer(t: Dictionary) -> int:
	if t.has("q"): return 3
	if Horde.KIND.has(t.k): return 1
	if t.k.begins_with("w_") or t.k.begins_with("t_") or t.k in ["card", "find", "cell"] or P.PICKUPS.any(func(q: Array) -> bool: return q[0] == t.k): return 2
	if t.k in ["light", "text", "blood", "fire", "body"] or Stage.has(t.k) and not Stage.stands(t.k): return 4
	return 0
func shown(t: Dictionary) -> bool: return hide.is_empty() or not hide.has(layer(t))
func free_to(t: Dictionary) -> bool: return hide.is_empty() and lock.is_empty() or not hide.has(layer(t)) and not lock.has(layer(t))
func near(p: Vector2, r := .9) -> Variant:
	var best: Variant = null; var bl := r
	for t: Dictionary in m.things:
		if t.has("q") or not free_to(t): continue
		var l := p.distance_to(Made.v2(t.p)); var reach: float = l - ({nest = .9, car = 1.0}.get(t.k, maxf(0, P.wide(t.k) - .5)) as float) - (1.0 if Made.BOSSES.has(t.k) else 0.0); if reach < bl: bl = reach; best = t
	if best != null: return best
	for id: String in ["start", "exit"]: if m[id] != null and int(m["sf" if id == "start" else "ef"]) == int(m.at) and p.distance_to(Made.v2(m[id])) < 1.2: return {k = id, p = m[id]}
	var small := 1e9
	for t: Dictionary in m.things: # an area is caught by any of its floor, the smallest first
		if t.has("q") and free_to(t) and (Made.field(Made.rect(t)).has_point(p) if t.get("mask", "") == "" else cell(p) in Tale.tiles(t)) and Made.rect(t).get_area() < small: small = Made.rect(t).get_area(); best = t
	return best
func is_sel(t: Dictionary) -> bool: return sel.any(func(q: Dictionary) -> bool: return is_same(q, t) or q.k == t.k and t.k in ["start", "exit"] or q.has("own") and q.own == t.get("own", ""))
## ---------- what came with the place: a lamp on its wall, a pipe, a door. It turns into a thing of this map as soon as anybody does something to it ----------
func claim() -> bool:
	var some := false
	for t: Dictionary in sel:
		if not t.has("own"): continue
		t.fit = t.own; t.erase("own"); m.things.append(t); some = true
		if t.fit not in m.gone: m.gone.append(t.fit)
	return some
## Lets the place have it back, the way it was.
func put_back() -> void:
	var L: Array = sel.filter(func(t: Dictionary) -> bool: return t.has("fit"))
	if L.is_empty(): return
	act(func() -> void:
		for t: Dictionary in L: m.gone.erase(t.fit)
		drop_out(L))
	sel = []; desk.panel(); desk.say("Back where it was")
## Every lamp of the place at once, or every fitting on its walls.
func take_all(lamps: bool) -> void:
	if stale: rebuild()
	var L: Array = g.level.fits.map(func(f: Dictionary) -> Dictionary: return f.t).filter(func(t: Dictionary) -> bool: return (t.k == "light") == lamps)
	if L.is_empty(): desk.say("There are none left"); Sfx.play("nope", -14); return
	use("pick"); sel = L; act(func() -> void: pass); desk.panel(); desk.say("%d of them are yours now" % L.size())
## ---------- by eye: whatever is really under the pointer, on a wall or up in the air ----------
var cursor := Vector2.INF # where a click came from, while it is being dealt with
var pointer := Vector2.INF # where the mouse is
static func box_of(n: Node3D, t: Dictionary) -> AABB:
	if n.has_meta("box"): return n.get_meta("box")
	var o := AABB(); var some := false; var inv := n.global_transform.affine_inverse()
	for q: Node in [n] + n.find_children("*", "GeometryInstance3D", true, false):
		if not q is GeometryInstance3D or not q.visible: continue
		var b: AABB = inv * q.global_transform * q.get_aabb()
		if b.size == Vector3(): continue
		o = o.merge(b) if some else b; some = true
	if t.k == "light": var c := AABB(Vector3(-.25, float(t.get("y", 2.7)) - .3, -.25), Vector3(.5, .5, .5)); o = o.merge(c) if some else c; some = true
	if some: o = o.grow(.05)
	n.set_meta("box", o); return o
func seen_at(s: Vector2) -> Variant:
	if g.level == null: return null
	var o: Vector3 = g.cam.project_ray_origin(s); var u: Vector3 = g.cam.project_ray_normal(s); var got := []
	var hit := func(x: Transform3D, b: AABB, t: Dictionary, wall: bool) -> void:
		if b.size == Vector3() or wall and x.basis.z.normalized().dot(u) > .12: return # its back is to us
		var inv := x.affine_inverse(); var h: Variant = b.intersects_ray(inv * o, inv.basis * u)
		if h != null: got.append([(x * (h as Vector3)).distance_to(o), b.get_volume() * absf(x.basis.determinant()), t])
	for q: Array in vis:
		if not is_instance_valid(q[1]) or q[2].has("q") or q[2].k == "person" or String(q[2].k).begins_with("stair") or not free_to(q[2]): continue
		hit.call(q[1].global_transform, box_of(q[1], q[2]), q[2], Stage.on_wall(q[2].k))
	for t: Dictionary in m.things:
		if t.has("q") or not free_to(t): continue
		var big := float(t.get("big", 1))
		if Horde.KIND.has(t.k) and g.lib.kinds.has(t.k): var r: float = Horde.KIND[t.k].r * Horde.KIND[t.k].size * big; hit.call(Transform3D(Basis(), v(Made.v2(t.p))), AABB(Vector3(-r, 0, -r), Vector3(r * 2, float(g.lib.kinds[t.k].meta.h) * Horde.KIND[t.k].size * big, r * 2)), t, false)
		elif t.k == "person": hit.call(Transform3D(Basis(), v(Made.v2(t.p))), AABB(Vector3(-.4, 0, -.4), Vector3(.8, 1.9, .8)), t, false)
	if hide.is_empty() or not hide.has(4): if lock.is_empty() or not lock.has(4): for f: Dictionary in g.level.fits: hit.call(f.x, (f.box as AABB).grow(.04), f.t, f.t.k != "light")
	if got.is_empty(): return null
	got.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var best: Array = got[0]
	for q: Array in got.slice(1): # something small inside or behind something big and open is what was meant
		if q[1] < best[1] * .3 and q[0] - best[0] < 3.5 and not (Stage.flat(q[2].k) or q[2].k in ["text"]): best = q
	return best[2]
func at_hand(p: Vector2, r := .9) -> Variant:
	if cursor != Vector2.INF:
		var t: Variant = seen_at(cursor)
		if t != null: return t
	return near(p, r)
## ---------- up and down ----------
const HEAVY := ["start", "exit", "stairup", "stairdown", "liftcab", "ladderup", "ladderdown", "shaft", "portal", "switch", "person", "body", "blood"]
static func lifts(t: Dictionary) -> bool: return not t.has("q") and t.k not in HEAVY and not Horde.KIND.has(t.k) and not Gadgets.is_logic(t.k) and t.k != "a_sound"
static func by_y(t: Dictionary) -> bool: return t.k == "light" or Gadgets.is_air(t.k)
static func height(t: Dictionary) -> float: return float(t.get("y", 2.7 if t.k == "light" else 0.0)) if by_y(t) else float(t.get("hi", 0))
static func set_height(t: Dictionary, h: float) -> void:
	h = snappedf(clampf(h, .05 if t.k == "light" else -3.0 if not by_y(t) else 0.0, 24), .01)
	if by_y(t): t.y = h
	elif h == 0: t.erase("hi")
	else: t.hi = h
func raise_sel(d: float) -> void:
	var L := sel.filter(func(t: Dictionary) -> bool: return lifts(t))
	if L.is_empty(): Sfx.play("nope", -16); return
	act(func() -> void: for t: Dictionary in L: set_height(t, height(t) + d))
	desk.sync(); desk.say("%.2f m off the floor" % height(L[0]))
var raising := {} # the handle over whatever is picked is being pulled: {y, px, was}
func anchor() -> Vector3:
	var t: Dictionary = sel[0]; var y := height(t); if not by_y(t) and not Stage.on_wall(t.k): y += .3
	return v(Made.v2(t.p), y + (1.4 if Stage.on_wall(t.k) else 0.0))
func handle() -> Vector2:
	if tool != "pick" or sel.is_empty() or not lifts(sel[0]) or g.cam.is_position_behind(anchor()): return Vector2.INF
	return g.cam.unproject_position(anchor()) + Vector2(0, -46)
func lift_on(y: float) -> void:
	if not raising.on:
		if absf(y - raising.y) < 3: return
		raising.on = true; if claim(): rebuild()
	var d: float = (raising.y - y) / raising.px; if snap: d = snappedf(d, .05)
	for i in sel.size():
		if not lifts(sel[i]): continue
		set_height(sel[i], raising.was[i] + d)
		for q: Array in vis: if is_same(q[2], sel[i]) and is_instance_valid(q[1]): if not q[1].has_meta("y0"): q[1].set_meta("y0", q[1].position.y - raising.was[i])
		for q: Array in vis: if is_same(q[2], sel[i]) and is_instance_valid(q[1]): q[1].position.y = float(q[1].get_meta("y0")) + height(sel[i])
	desk.say("%.2f m off the floor" % height(sel[0])); desk.sync()
func lift_off() -> void:
	if raising.get("on", false): note(stroke); desk.panel()
	raising = {}
## Puts it exactly there, however odd a place that is.
func set_at(i: int, x: float) -> void:
	act(func() -> void: for t: Dictionary in sel: t.p[i] = snappedf(clampf(x, .2, 79.8), .01); if t.k in ["start", "exit"]: m[t.k] = t.p)
	desk.sync()
func drop_out(list: Array) -> void: m.things = m.things.filter(func(t: Dictionary) -> bool: return not list.any(func(q: Dictionary) -> bool: return is_same(q, t))); if list.any(func(q: Dictionary) -> bool: return q.k == "exit"): m.exit = null
func erase_at(p: Vector2) -> void:
	if wallish() and tool != "wipe":
		daub_here(p, 0)
		return
	if coat() and tool != "wipe": # only the paint
		for c: Vector2i in brush_cells(cell(p)): daub(c, 0)
		return
	var some := false
	for c: Vector2i in brush_cells(cell(p)): for q: Vector2i in mirrored(c):
		var gone: Array = m.things.filter(func(t: Dictionary) -> bool: return not t.has("q") and free_to(t) and cell(Made.v2(t.p)) == q)
		if not gone.is_empty(): drop_out(gone); some = true; touched = true
		for t: Dictionary in m.things.duplicate():
			if P.paint(t.k) and free_to(t) and Made.rect(t).has_point(q) and not wiping_ground:
				var L := Tale.tiles(t)
				if q in L: L.erase(q); set_cells(t, L); some = true; touched = true
	if not some and last == Vector2.INF or wiping_ground:
		wiping_ground = true; for c: Vector2i in brush_cells(cell(p)): ink(c, " ")
var wiping_ground := false
## Gives a hazard its shape: a box, and which tiles of the box it covers.
func set_cells(t: Dictionary, cells: Array) -> void:
	var d := {}
	for c: Vector2i in cells: if floor_(c): d[c] = true
	if d.is_empty(): drop_out([t]); return
	var a := Vector2i(N, N)
	var b := Vector2i()
	for c: Vector2i in d: a = a.min(c); b = b.max(c)
	var s := ""
	for y in range(a.y, b.y + 1): for x in range(a.x, b.x + 1): s += "1" if d.has(Vector2i(x, y)) else "0"
	t.mask = s if s.contains("0") else ""
	t.q = [a.x, a.y, b.x - a.x + 1, b.y - a.y + 1]
	var w := Vector2(a + b + Vector2i.ONE) * T / 2
	t.p = [w.x, w.y]
	touched = true
## Adds tiles to the hazard under the brush, or starts a new one.
func spread(cells: Array) -> void:
	var L := []
	for c: Vector2i in cells: for q: Vector2i in mirrored(c): if floor_(q): L.append(q)
	if L.is_empty(): return
	if painting == null:
		for t: Dictionary in m.things:
			if t.k != piece or not Made.rect(t).grow(1).has_point(L[0]): continue
			var had := Tale.tiles(t)
			if AROUND.any(func(u: Vector2i) -> bool: return L[0] + u in had) or L[0] in had: painting = t; break
	if painting == null: painting = P.make(piece, Vector2()); m.things.append(painting); painting.q = [L[0].x, L[0].y, 1, 1]
	set_cells(painting, Tale.tiles(painting) + L)
func grips(t: Dictionary) -> Array:
	var r := Made.field(Made.rect(t))
	var o := []
	for y in 3: for x in 3: if x != 1 or y != 1: o.append([r.position + r.size * Vector2(x, y) / 2, Vector2i(x - 1, y - 1)])
	return o
func grip_at(p: Vector2) -> Variant:
	if tool != "pick" or sel.size() != 1 or not sel[0].has("q"): return null
	var bl := clampf(far * .018, .45, 1.6)
	var best: Variant = null
	for q: Array in grips(sel[0]): if p.distance_to(q[0]) < bl: bl = p.distance_to(q[0]); best = q[1]
	return best
func stretch(p: Vector2) -> void:
	var u: Vector2i = grip[0]
	var r: Rect2i = grip[1]
	var c := Vector2i((p / T).round())
	var a := r.position
	var b := r.end
	if u.x < 0: a.x = clampi(c.x, 1, b.x - 1)
	if u.x > 0: b.x = clampi(c.x, a.x + 1, N - 1)
	if u.y < 0: a.y = clampi(c.y, 1, b.y - 1)
	if u.y > 0: b.y = clampi(c.y, a.y + 1, N - 1)
	var t: Dictionary = sel[0]
	var s: String = grip[2].get("mask", "")
	t.q = [a.x, a.y, b.x - a.x, b.y - a.y]
	var w := Vector2(a + b) * T / 2
	t.p = [w.x, w.y]
	if s != "": # a painted shape is pulled along
		var o := ""
		for y in b.y - a.y: for x in b.x - a.x: o += s[x * r.size.x / (b.x - a.x) + y * r.size.y / (b.y - a.y) * r.size.x]
		t.mask = o
	touched = true
func free_wire() -> int:
	for n in range(1, 21):
		var used := false
		for i in m.floors.size(): used = used or Made.things_on(m, i).any(func(t: Dictionary) -> bool: return int(t.get("sends", 0)) == n or int(t.get("on", 0)) == n)
		if not used: return n
	return 20
func connect_(t: Variant) -> void:
	if t == null: wire_from = null; return
	if wire_from == null:
		if P.sends(t): wire_from = t; desk.say("Now click what it sets off")
		else: desk.say("%s cannot send a signal" % P.find(t.k)[1])
		return
	if is_same(t, wire_from): wire_from = null; return
	if not P.hears(t): desk.say("%s does not listen to signals" % P.find(t.k)[1]); return
	var n := int(wire_from.get("sends", 0))
	if n > 0 and int(t.get("on", 0)) == n: t.on = 0; desk.say("Unplugged")
	else:
		if n == 0: n = int(t.get("on", 0)) if int(t.get("on", 0)) > 0 else free_wire()
		wire_from.sends = n; t.on = n
		if t.k == "event": t.when = "wire"
		if t.k == "door" and t.get("how", "card") == "card" and not m.things.any(func(q: Dictionary) -> bool: return q.k in ["card", "switch"] and q.c == t.c): t.how = "wire"
		desk.say("%s sets off %s" % [P.find(wire_from.k)[1], P.find(t.k)[1].to_lower()]); Sfx.play("it_ui_ok", -10)
	touched = true; wire_from = null
func press(p: Vector2, wipe := false) -> void:
	if down or g.state != "make": return
	way = side_at(p).z; last_side = Vector3i(-1, -1, -1); down = true; wiping = wipe or tool == "wipe"; began = p; last = Vector2.INF; stroke = JSON.stringify(m); touched = false; before_grid = grid.duplicate(); moving = []; fresh = []; painting = null; grip = null; refused = ""; picked_late = false; clicked = null; wiping_ground = false; daubed.clear()
	if wiping and coat() and tool != "wipe": erase_at(p); last = p; return
	if wiping:
		var t: Variant = near(p, .35) if wipe or tool == "wipe" else null
		if t != null and t.has("q") and Made.CODE[char(grid[idx(cell(p))])][0] == 1 and t.k in P.AREAS and size == 1: drop_out([t]); touched = true; last = p; sel = []; return
		erase_at(p); last = p; return
	if Input.is_key_pressed(KEY_CTRL) and tool != "pick": # one more for the group, whatever tool is out
		var was := began
		down = false; use("pick"); down = true; began = was
	match tool:
		"wire": connect_(at_hand(p, 1.5))
		"pick":
			var u: Variant = grip_at(p)
			if u != null: grip = [u, Made.rect(sel[0]), sel[0].duplicate()]; return
			var t: Variant = at_hand(p)
			if t == null:
				if not Input.is_key_pressed(KEY_SHIFT) and not Input.is_key_pressed(KEY_CTRL): sel = []
			else:
				if Input.is_key_pressed(KEY_CTRL):
					toggle([t]); picked_late = true; desk.panel(); return
				if Input.is_key_pressed(KEY_SHIFT):
					up_to(t); picked_late = true; desk.panel(); return
				if not is_sel(t): sel = [t]
				clicked = t
				if Input.is_key_pressed(KEY_ALT): sel = copies(sel)
				for q: Dictionary in sel: moving.append([q, Made.v2(q.p) - p, Vector2(q.q[0], q.q[1]) - p / T if q.has("q") else Vector2()])
			desk.panel()
		"copy": if not stamp.is_empty(): put_stamp(p)
		"fill":
			if coat(): for c: Vector2i in room_here(p): daub(c, int(piece.substr(3)))
			elif P.paint(piece): spread(filled(cell(p)))
			else: flood(cell(p))
		_ : drag(p)
func drag(p: Vector2) -> void:
	if not down: return
	if wiping:
		for c: Vector2i in between(cell(last if last != Vector2.INF else p), cell(p)): erase_at((Vector2(c) + Vector2(.5, .5)) * T)
		last = p; return
	if grip != null: stretch(p); last = p; return
	if tool == "pick":
		if moving.size() == 1 and not moving[0][0].has("q") and moving[0][0].k not in ["start", "exit"] and (p.distance_to(began) > .3 or last != Vector2.INF):
			if claim(): rebuild()
			var t: Dictionary = moving[0][0]
			var a := aim(t.k, p + (moving[0][1] if not Stage.on_wall(t.k) else Vector2()), t.get("r", 0), [t], false)
			if Made.WALLED.has(t.get("look", "")): # a lamp made for a wall looks for one
				var q := wall_near(p, 1.4); if not q.is_empty(): a = [q[0] + Vector2(sin(deg_to_rad(q[1])), cos(deg_to_rad(q[1]))) * (Made.WALLED[t.look] - .06), q[1], ""]
			if a[2] == "": t.p = [snappedf(a[0].x, .01), snappedf(a[0].y, .01)]; t.r = int(a[1]); touched = true
			refused = a[2]; last = p
		elif not moving.is_empty() and (p.distance_to(began) > .3 or last != Vector2.INF):
			if claim(): rebuild()
			for q: Array in moving:
				var w: Vector2 = p + q[1]; if snap: w = (w / .5).round() * .5
				if q[0].has("q"): var o := Vector2i((p / T + q[2]).round()); o = o.clamp(Vector2i.ONE, Vector2i(N - 1, N - 1) - Vector2i(int(q[0].q[2]), int(q[0].q[3]))); q[0].q[0] = o.x; q[0].q[1] = o.y; w = (Vector2(o) + Vector2(q[0].q[2], q[0].q[3]) / 2) * T
				w = w.clamp(Vector2(2, 2), Vector2(78, 78)); q[0].p = [snappedf(w.x, .01), snappedf(w.y, .01)]; if q[0].k in ["start", "exit"]: m[q[0].k] = q[0].p
			last = p; touched = true
		return
	if tool == "scatter":
		if P.area(piece) or ground(): return
		if last == Vector2.INF or p.distance_to(last) > .8 + size * .5:
			for k in maxi(1, size * size / 3): put(piece, p + Vector2.from_angle(randf() * TAU) * sqrt(randf()) * size, false, randi_range(0, 23) * 15.0)
			last = p; refused = ""
		return
	if tool != "brush": return
	if ground():
		for c: Vector2i in between(cell(last if last != Vector2.INF else p), cell(p)): for q: Vector2i in brush_cells(c): ink(q, piece)
	elif wallish(): daub_here(p, int(piece.substr(3)))
	elif coat():
		for c: Vector2i in between(cell(last if last != Vector2.INF else p), cell(p)): for q: Vector2i in brush_cells(c): daub(q, int(piece.substr(3)))
	elif P.paint(piece):
		var L := []
		for c: Vector2i in between(cell(last if last != Vector2.INF else p), cell(p)): L.append_array(brush_cells(c))
		spread(L)
	elif not P.area(piece):
		if fresh.is_empty() or piece in ["start", "exit"]:
			refused = ""; put(piece, p if piece not in ["start", "exit"] else snapped_(p))
		elif Input.is_key_pressed(KEY_SHIFT) and not Stage.on_wall(piece):
			var u: Vector2 = p - Made.v2(fresh[0][0].p)
			if u.length() > .5:
				turn = posmod(int(snappedf(rad_to_deg(atan2(u.x, u.y)), 15)), 360)
				for q: Array in fresh: q[0].r = int(mirror_turn(turn, q[1]))
		else: slide(p)
	last = p
## The thing that was just put down goes along with the hand until it is let go.
func slide(p: Vector2) -> void:
	var mine: Array = fresh.map(func(q: Array) -> Dictionary: return q[0])
	for w: Array in mirrored_p(p):
		for q: Array in fresh:
			if q[1] != w[1]: continue
			var a := aim(q[0].k, w[0], q[0].r, mine, false)
			if a[2] == "": q[0].p = [snappedf(a[0].x, .01), snappedf(a[0].y, .01)]; q[0].r = int(a[1])
			if q[1] == 0: refused = a[2]
func release(p: Vector2) -> void:
	if not down: return
	hover = p; var a := cell(began); var b := cell(p); down = false
	if not wiping and tool == "box" and piece in P.AREAS: area(boxed(a, b))
	elif not wiping:
		match tool:
			"box", "frame", "line":				
				down = true; var list := planned(); down = false
				if wallish():
					down = true
					var sides := sides_in(list)
					down = false
					daub_sides(sides, int(piece.substr(3)))
				elif coat(): for q: Array in list: daub(q[0], int(piece.substr(3)))
				elif P.paint(piece): spread(list.map(func(q: Array) -> Vector2i: return q[0]))
				else: for q: Array in list: ink(q[0], q[1])
			"copy":
				if stamp.is_empty() and a == b: take_room(a)
				elif stamp.is_empty(): stamp = lift(boxed(a, b)); photo(boxed(a, b), stamp); desk.say("Copied. Click to put it down, T turns it, Y mirrors it"); desk.sync()
			"pick":
				if clicked != null and not touched and sel.size() > 1 and p.distance_to(began) < .3 and not Input.is_key_pressed(KEY_ALT): sel = [clicked]; desk.panel() # only a click: that one alone
				if grip == null and moving.is_empty() and not picked_late and p.distance_to(began) > .6:
					var L := within(Rect2(began, Vector2()).expand(p))
					if Input.is_key_pressed(KEY_CTRL): toggle(L)
					elif Input.is_key_pressed(KEY_SHIFT): add_sel(L)
					else: sel = L
					desk.panel()
			"brush": if piece in P.AREAS: area(boxed(a, b))
	write_grid(); wiping = false; grip = null; daubed.clear()
	if fresh.is_empty() and refused != "" and tool == "brush": desk.say(refused); Sfx.play("nope", -14)
	refused = ""
	if painting != null and is_instance_valid(desk) and m.things.any(func(t: Dictionary) -> bool: return is_same(t, painting)): sel = [painting]; desk.panel()
	painting = null
	if touched: note(stroke)
func settle() -> void:
	if not raising.is_empty(): lift_off()
	if down: release(hover)
func area(r: Rect2i) -> void:
	r = r.intersection(Rect2i(1, 1, N - 2, N - 2)); if r.get_area() == 0: return
	if piece in ["zone", "event", "fog", "roof"] and r.size == Vector2i.ONE: r = r.grow(2).intersection(Rect2i(1, 1, N - 2, N - 2))
	if piece in ["door", "secdoor"] and r.size == Vector2i.ONE: # one click shuts the whole gap
		for u: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
			var x := r.position; var y := r.position; while inside(x - u) and Made.CODE[char(grid[idx(x - u)])][0]: x -= u
			while inside(y + u) and Made.CODE[char(grid[idx(y + u)])][0]: y += u
			var w := boxed(x, y); if (w.get_area() < r.get_area() or r.size == Vector2i.ONE) and w.get_area() <= 6: r = w; if w.get_area() < 4: break
	var t := P.make(piece, (Vector2(r.position) + Vector2(r.size) / 2) * T); t.q = [r.position.x, r.position.y, r.size.x, r.size.y]; m.things.append(t); touched = true; sel = [t]; desk.panel()
func flood(c: Vector2i) -> void:
	if not inside(c): return
	if not ground(): return
	var was := grid[idx(c)]; if was == piece.unicode_at(0): return
	var todo := [c]; var seen := {c: true}
	while not todo.is_empty():
		var q: Vector2i = todo.pop_back(); grid[idx(q)] = piece.unicode_at(0); touched = true
		for u: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: var n := q + u; if inside(n) and not seen.has(n) and grid[idx(n)] == was: seen[n] = true; todo.append(n)
## What Fill takes: a hazard runs on through every doorway, a ceiling or a barrier stays in its room.
func filled(c: Vector2i) -> Array: return joined(c) if P.hazard(piece) else room_of(c)
func joined(c: Vector2i) -> Array:
	if not floor_(c): return []
	var todo := [c]
	var seen := {c: true}
	while not todo.is_empty():
		var q: Vector2i = todo.pop_back()
		for u: Vector2i in AROUND: if floor_(q + u) and not seen.has(q + u): seen[q + u] = true; todo.append(q + u)
	return seen.keys()
func lift(r: Rect2i) -> Dictionary:
	r = r.intersection(Rect2i(0, 0, N, N)); var o := {name = "", w = r.size.x, h = r.size.y, rows = [], things = []}
	for y in range(r.position.y, r.end.y):
		var s := ""; for x in range(r.position.x, r.end.x): s += char(grid[idx(Vector2i(x, y))])
		o.rows.append(s)
	for y in range(r.position.y, r.end.y):
		o.get_or_add("fl", []).append(fl.slice(r.position.x + y * N, r.end.x + y * N).get_string_from_ascii())
		o.get_or_add("wl", []).append(wl.slice((r.position.x + y * N) * 4, (r.end.x + y * N) * 4).get_string_from_ascii())
	for t: Dictionary in m.things:
		if not r.has_point(cell(Made.v2(t.p))): continue
		var c := t.duplicate(true); c.erase("fit"); c.p = [t.p[0] - r.position.x * T, t.p[1] - r.position.y * T]; o.things.append(c)
		if c.has("q"): c.q[0] -= r.position.x; c.q[1] -= r.position.y
	return o
## The whole room somebody clicked in: its floor, the walls and doors round it, and everything inside. What lies next door stays behind.
func take_room(c: Vector2i) -> void:
	var L := room_of(c)
	if L.is_empty(): desk.say("Click on the floor of a room, or drag a box over what you want"); Sfx.play("nope", -14); return
	var own := {}
	for q: Vector2i in L: own[q] = true
	for q: Vector2i in L:
		for y in range(-1, 2):
			for x in range(-1, 2):
				var n := q + Vector2i(x, y)
				if inside(n) and not floor_(n): own[n] = true
	for t: Dictionary in m.things:
		if t.k != "door": continue
		var its: Array = Tale.tiles(t)
		if its.any(func(q: Vector2i) -> bool: return AROUND.any(func(u: Vector2i) -> bool: return q + u in L)):
			for q: Vector2i in its: own[q] = true
	var r := Rect2i(c, Vector2i.ONE)
	for q: Vector2i in own: r = r.merge(Rect2i(q, Vector2i.ONE))
	var o := lift(r)
	for y in r.size.y:
		var s := ""
		for x in r.size.x: s += String(o.rows[y])[x] if own.has(r.position + Vector2i(x, y)) else " "
		o.rows[y] = s
	o.things = o.things.filter(func(t: Dictionary) -> bool: return own.has(cell(Made.v2(t.p)) + r.position))
	stamp = o; photo(r, o); desk.say("The whole room and %d thing%s in it. Click to put it down" % [o.things.size(), "" if o.things.size() == 1 else "s"]); Sfx.play("it_ui_ok", -12); desk.sync()
var pic_no := 0
var stamp_pic: Image # what was copied last, seen from above
func photo(r: Rect2i, of: Dictionary) -> void:
	stamp_pic = null
	pic_no += 1; var no := pic_no; var per := 320 / maxi(r.size.x, r.size.y); var v := SubViewport.new(); v.size = r.size * per; v.world_3d = get_viewport().find_world_3d(); v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(v)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = r.size.y * T; c.far = 90; c.cull_mask = 0xFFFFF & ~AIDS; c.position = Vector3((r.position.x + r.size.x / 2.0) * T, 60, (r.position.y + r.size.y / 2.0) * T); c.rotation.x = -PI / 2; v.add_child(c)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = .9; e.tonemap_mode = Environment.TONE_MAPPER_ACES; c.environment = e
	var rows: Array = of.rows.duplicate(); await RenderingServer.frame_post_draw
	if not is_inside_tree(): return
	var im := v.get_texture().get_image(); v.queue_free(); im.convert(Image.FORMAT_RGBA8)
	for y in rows.size(): for x in String(rows[y]).length(): if rows[y][x] == " ": im.fill_rect(Rect2i(x * per, y * per, per, per), Color(0, 0, 0, 0))
	if no == pic_no: stamp_pic = im
## Two of the same room must not work each other's doors: a signal that starts and ends inside gets a number of its own.
func own_wires(L: Array) -> void:
	var sent := {}
	for t: Dictionary in L:
		if int(t.get("sends", 0)) > 0: sent[int(t.sends)] = true
		for a: Dictionary in t.get("acts", []): if a.a == "wire": sent[int(a.n)] = true
	for n: int in sent:
		if not taken_wire(n, L): continue
		var to := 0
		for i in range(1, 21): if to == 0 and not sent.has(i) and not taken_wire(i, []): to = i
		if to == 0: desk.say("All twenty signals are in use: this room shares its signals with another"); return
		for t: Dictionary in L:
			if int(t.get("sends", 0)) == n: t.sends = to
			if int(t.get("on", 0)) == n: t.on = to
			for a: Dictionary in t.get("acts", []): if a.a == "wire" and int(a.n) == n: a.n = to
func taken_wire(n: int, but: Array) -> bool:
	for i in m.floors.size():
		for t: Dictionary in Made.things_on(m, i):
			if but.any(func(q: Dictionary) -> bool: return is_same(q, t)): continue
			if int(t.get("sends", 0)) == n or int(t.get("on", 0)) == n or t.get("acts", []).any(func(a: Dictionary) -> bool: return a.a == "wire" and int(a.n) == n): return true
	return false
func corner(p: Vector2) -> Vector2i: return cell(p) - Vector2i(int(stamp.w) / 2, int(stamp.h) / 2)
func put_stamp(p: Vector2) -> void:
	var o := corner(p); m.things = m.things.filter(func(t: Dictionary) -> bool: return t.has("q") or not under_stamp(cell(Made.v2(t.p)) - o))
	for y in int(stamp.h): for x in int(stamp.w): var c := o + Vector2i(x, y); if inside(c) and stamp.rows[y][x] != " ": stamp_tile(c, x, y)
	var put := []
	for t: Dictionary in stamp.things:
		var c := t.duplicate(true); c.p = [t.p[0] + o.x * T, t.p[1] + o.y * T]
		if c.has("q"):
			var r := Rect2i(int(c.q[0]) + o.x, int(c.q[1]) + o.y, int(c.q[2]), int(c.q[3])).intersection(Rect2i(1, 1, N - 2, N - 2)); if r.get_area() == 0: continue
			c.q = [r.position.x, r.position.y, r.size.x, r.size.y]; var w := (Vector2(r.position) + Vector2(r.size) / 2) * T; c.p = [w.x, w.y]
		if inside(cell(Made.v2(c.p))): m.things.append(c); put.append(c)
	own_wires(put); touched = true; Sfx.play("it_ui_ok", -12)
func stamp_tile(c: Vector2i, x: int, y: int) -> void:
	grid[idx(c)] = String(stamp.rows[y]).unicode_at(x)
	fl[idx(c)] = String(stamp.fl[y]).unicode_at(x) if stamp.has("fl") else 32
	for d in 4:
		var w := String(stamp.wl[y]).unicode_at(x * 4 + d) if stamp.has("wl") else 32
		if w > 64 or not stamp.has("wl") or inside(c + Coat.WAYS[d]) and under_stamp(Vector2i(x, y) + Coat.WAYS[d]): wl[idx(c) * 4 + d] = w
func under_stamp(c: Vector2i) -> bool: return c.x >= 0 and c.y >= 0 and c.x < stamp.w and c.y < stamp.h and stamp.rows[c.y][c.x] != " "
func copies(list: Array) -> Array:
	var o := []
	for t: Dictionary in list: if t.k not in ["start", "exit"]: var c := t.duplicate(true); c.erase("own"); c.erase("fit"); m.things.append(c); o.append(c); touched = true
	return o
func twin() -> void:
	if sel.is_empty(): return
	act(twin_sel); desk.panel()
func twin_sel() -> void:
	sel = copies(sel)
	for t: Dictionary in sel:
		t.p = [t.p[0] + 1.0, t.p[1] + 1.0]
		if t.has("q"): t.q[0] += 1; t.q[1] += 1; t.p = [t.p[0] + 1.0, t.p[1] + 1.0]
func bin_sel() -> void: if not sel.is_empty(): act(func() -> void: drop_out(sel)); sel = []; desk.panel(); Sfx.play("it_ui_back", -10)
func spin(k: int) -> void:
	if tool == "copy" and not stamp.is_empty():
		stamp = P.turned(stamp)
		if stamp_pic: stamp_pic.rotate_90(CLOCKWISE)
		return
	if not sel.is_empty() and tool == "pick": act(turn_sel.bind(k)); desk.sync()
	else: turn = posmod(turn + k * (15 if piece != "car" else 90), 360); desk.sync()
func turn_sel(k: int) -> void: for t: Dictionary in sel: t.r = fposmod(t.get("r", 0) + k * (90 if t.k == "car" else 15), 360)
func choose(id: String) -> void:
	piece = id; stamp = {}; if tool in ["pick", "wipe", "copy", "wire"] or P.area(id) and id not in P.AREAS and tool in ["frame", "scatter"] or id in P.AREAS and tool != "box" or tool == "scatter" or not ground() and not P.area(id) and tool in ["box", "line", "fill", "frame"]: tool = "brush"
	if id == "ceil": tool = "fill" # one click, one room
	sel = []; desk.panel(); desk.sync()
func use(t: String) -> void:
	settle(); tool = t; wire_from = null; if t != "copy": stamp = {}
	if t != "pick" and not sel.is_empty(): sel = []; desk.panel()
	if t in ["box", "line", "fill", "frame"] and not ground() and not ((P.paint(piece) or coat()) and t != "frame"): piece = "."; tab = 0; desk.tray()
	if t == "scatter" and (ground() or P.area(piece)): piece = "barrel"; tab = 1; desk.tray()
	desk.sync()
func eyedrop(p: Vector2) -> void:
	var t: Variant = near(p, .5)
	if (t == null or coat()) and coat_at(p) != "":
		piece = coat_at(p)
		if tool not in ["brush", "box", "line", "fill"]: tool = "brush"
		tab = P.home(piece)
		desk.tray(); desk.sync()
		return
	piece = t.k if t != null and (not t.has("q") or P.paint(t.k)) else char(grid[idx(cell(p))]); tool = "brush"; if P.home(piece) >= 0: tab = P.home(piece)
	if t != null: turn = int(t.get("r", 0))
	desk.tray(); desk.sync()
const FREE := ["never", "no", "every", "least", "sly", "most", "all", "from", "up", "style", "turned", "r", "n", "on", "sends", "style", "how", "back", "scans", "card", "mobs", "say", "off", "hard", "name", "cmd", "w", "out", "beat", "dmg", "s", "side", "arc", "hit", "then", "must", "role", "code", "wrong", "c", "hint", "quiet", "again", "secs", "when", "f", "hi", "big", "sx", "sy", "sz", "tip", "roll", "tint", "lum", "glow", "soft", "hp", "tough", "fast", "fierce", "fake", "look", "which"]
## ---------- picking several ----------
## Everything standing in a box, and the zones and hazards that are wholly in it.
func within(r: Rect2) -> Array:
	return m.things.filter(func(t: Dictionary) -> bool: return free_to(t) and (r.encloses(Made.field(Made.rect(t))) if t.has("q") else r.has_point(Made.v2(t.p))))
func add_sel(list: Array) -> void:
	for t: Dictionary in list:
		if not is_sel(t): sel.append(t)
func toggle(list: Array) -> void:
	for t: Dictionary in list:
		if is_sel(t): sel = sel.filter(func(q: Dictionary) -> bool: return not is_same(q, t) and not (q.k == t.k and t.k in ["start", "exit"]))
		else: sel.append(t)
## From the last one picked to this one, and whatever stands between.
func up_to(t: Dictionary) -> void:
	if not sel.is_empty(): add_sel(within(Rect2(Made.v2(sel[-1].p), Vector2()).expand(Made.v2(t.p)).grow(.05)))
	if not is_sel(t): sel.append(t)
	else: sel.append(sel.pop_at(sel.find(t)))
## Changes only these.
func set_these(who: Array, key: String, w: Variant) -> void:
	act(func() -> void: for t: Dictionary in who: t[key] = w)
	desk.sync()
func set_all(key: String, w: Variant) -> void: act(set_each.bind(key, w)); desk.sync()
func set_each(key: String, w: Variant) -> void:
	for t: Dictionary in sel:
		if not t.has(key) and key not in FREE: continue
		if key in PLAIN and str(w) == str(PLAIN[key]): t.erase(key)
		else: t[key] = w
## What these are when nobody has changed them. Not worth writing down.
const PLAIN := {hi = 0.0, big = 1.0, sx = 1.0, sy = 1.0, sz = 1.0, tip = 0.0, roll = 0.0, tint = "", lum = 1.0, glow = "", soft = false, tough = 1.0, fast = 1.0, fierce = 1.0, fake = false, look = "", which = 0}
func keep_room(called := "") -> void:
	if stamp.is_empty(): return
	var n := 1; while FileAccess.file_exists("%s/rooms/room-%d.json" % [dir(), n]): n += 1
	var f := "%s/rooms/room-%d" % [dir(), n]; stamp.name = room_name(called if called.strip_edges() != "" else "Mine %d" % n)
	if stamp_pic: stamp_pic.save_png(f + ".png")
	if store(f + ".json", JSON.stringify(stamp, "\t")): tab = P.ROOMS_TAB; desk.tray(); desk.say("%s is kept. You find it under Rooms, on every map" % stamp.name)
	else: stamp.name = ""; desk.say("It could not be saved. Is the disk full?")
## No two rooms go by the same name.
func room_name(s: String, but := "") -> String:
	var o := s.strip_edges(); var i := 2
	while rooms().any(func(d: Dictionary) -> bool: return d.name == o and d.get("file", "ready-made") != but): o = "%s %d" % [s.strip_edges(), i]; i += 1
	return o
func call_room(d: Dictionary, s: String) -> void:
	if s.strip_edges() == "": return
	var c := d.duplicate(true); c.erase("file"); c.name = room_name(s, d.file); if stamp.get("name", "") == d.name: stamp.name = c.name
	store(d.file, JSON.stringify(c, "\t")); desk.tray(); desk.sync()
func bin_room(d: Dictionary) -> void:
	var at := "%s/old/%d-" % [dir(), int(Time.get_unix_time_from_system())]
	for f: String in [d.file, d.file.get_basename() + ".png"]: if FileAccess.file_exists(f): DirAccess.rename_absolute(f, at + f.get_file())
	if stamp.get("name", "") == d.name: stamp = {}
	desk.tray(); desk.sync()
## ---------- several at once ----------
func line_up(axis: int) -> void:
	var c := 0.0
	for t: Dictionary in sel: c += t.p[axis] / sel.size()
	act(func() -> void: for t: Dictionary in sel: if not t.has("q"): t.p[axis] = snappedf(c, .5))
func space_out() -> void:
	var L: Array = sel.filter(func(t: Dictionary) -> bool: return not t.has("q"))
	if L.size() < 3: return
	var a := Vector2(INF, INF)
	var b := -a
	for t: Dictionary in L: a = a.min(Made.v2(t.p)); b = b.max(Made.v2(t.p))
	var x := 0 if b.x - a.x > b.y - a.y else 1
	L.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return p.p[x] < q.p[x])
	act(func() -> void: for i in L.size(): L[i].p[x] = snappedf(lerpf(a[x], b[x], i / float(L.size() - 1)), .01))
func any_turn() -> void: act(func() -> void: for t: Dictionary in sel: if not Stage.on_wall(t.k): t.r = randi_range(0, 23) * 15)
## Trades everything selected for the piece picked in the tray.
func trade() -> void:
	if ground() or P.area(piece) or piece in ["start", "exit"]: desk.say("Pick a thing in the tray first"); return
	act(trade_sel); desk.panel()
func trade_sel() -> void:
	var o := []
	for t: Dictionary in sel:
		if t.has("q") or t.k in ["start", "exit"]: continue
		var n := P.make(piece, Made.v2(t.p))
		n.r = t.get("r", 0); m.things[m.things.find(t)] = n; o.append(n)
	sel = o
func same_kind() -> void: var k: String = sel[0].k; sel = m.things.filter(func(t: Dictionary) -> bool: return t.k == k and free_to(t)); desk.panel()
func nudge(u: Vector2) -> void:
	var a := u.rotated(-yaw) # along whatever is up on the screen, squared off
	a = Vector2(signf(a.x), 0) if absf(a.x) > absf(a.y) else Vector2(0, signf(a.y))
	var k := .1 if Input.is_key_pressed(KEY_SHIFT) else .5
	act(func() -> void:
		for t: Dictionary in sel:
			if t.has("q"): t.q[0] = clampi(int(t.q[0]) + int(a.x), 1, N - 1 - int(t.q[2])); t.q[1] = clampi(int(t.q[1]) + int(a.y), 1, N - 1 - int(t.q[3])); t.p = [t.q[0] * T + t.q[2], t.q[1] * T + t.q[3]]
			else:
				t.p = [snappedf(clampf(t.p[0] + a.x * k, 2, 78), .01), snappedf(clampf(t.p[1] + a.y * k, 2, 78), .01)]
				if t.k in ["start", "exit"]: m[t.k] = t.p)
func cut_out(gone: bool) -> void:
	var L: Array = sel.filter(func(t: Dictionary) -> bool: return t.k not in ["start", "exit"])
	if L.is_empty(): return
	var c := Vector2()
	for t: Dictionary in L: c += Made.v2(t.p) / L.size()
	clip = {at = [c.x, c.y], things = L.duplicate(true)}
	for t: Dictionary in clip.things: t.erase("own"); t.erase("fit")
	if gone: bin_sel()
	desk.say("%d thing%s %s. Ctrl V puts %s down where you point, on any map" % [L.size(), "" if L.size() == 1 else "s", "cut" if gone else "copied", "it" if L.size() == 1 else "them"])
func paste() -> void:
	if clip.is_empty(): return
	use("pick"); act(paste_here); desk.panel(); Sfx.play("it_ui_ok", -12)
func paste_here() -> void:
	var o := ((hover - Made.v2(clip.at)) / T).round() * T if clip.things.any(func(t: Dictionary) -> bool: return t.has("q")) else ((hover - Made.v2(clip.at)) / .5).round() * .5
	sel = []
	for t: Dictionary in clip.things.duplicate(true):
		t.p = [t.p[0] + o.x, t.p[1] + o.y]
		if t.has("q"): t.q[0] += int(o.x / T); t.q[1] += int(o.y / T)
		if inside(cell(Made.v2(t.p))) and (not t.has("q") or Rect2i(1, 1, N - 2, N - 2).encloses(Made.rect(t))): m.things.append(t); sel.append(t)
## ---------- floors ----------
func to_floor(i: int) -> void:
	settle()
	if i < 0 or i >= m.floors.size() or i == int(m.at): Sfx.play("nope", -16); return
	write_grid(); Made.swap(m, i); landed()
func landed() -> void:
	read_grid(); sel = []; wire_from = null; stale = true; look_over(); desk.panel(); desk.sync(); desk.tiles_again(); show_under(); Sfx.play("it_ui_tab", -10)
func add_floor(up: bool, same: bool) -> void:
	settle(); write_grid()
	var was := JSON.stringify(m)
	raise_floor(up, same); note(was); landed(); desk.say("%s, %s" % [Made.floor_name(m, m.at), "above" if up else "below"])
func raise_floor(up: bool, same: bool) -> void:
	var i := int(m.at) + (1 if up else 0)
	m.floors.insert(i, {name = "", theme = m.theme, seed = m.seed + 1, tiles = m.tiles if same else " ".repeat(N * N), things = [], fl = m.fl if same else "", wl = m.wl if same else "", sky = m.sky, dark = m.rules.dark, power = m.rules.power, gone = [], plain = m.plain, hl = m.hl, hw = m.hw, hf = m.hf, meat = m.meat})
	for k: String in ["at", "sf", "ef"]: if int(m[k]) >= i: m[k] = int(m[k]) + 1
	Made.swap(m, i)
func bin_floor(i: int) -> void:
	if m.floors.size() < 2: desk.say("A map needs one floor"); return
	settle(); write_grid()
	var was := JSON.stringify(m)
	if i == int(m.at): Made.swap(m, i - 1 if i > 0 else 1)
	m.floors.remove_at(i)
	if int(m.at) > i: m.at = int(m.at) - 1
	if int(m.sf) == i: m.sf = m.at
	elif int(m.sf) > i: m.sf = int(m.sf) - 1
	if int(m.ef) == i: m.ef = m.at; m.exit = null
	elif int(m.ef) > i: m.ef = int(m.ef) - 1
	note(was); landed()
func name_floor(i: int, s: String) -> void: act(func() -> void: m.floors[i].name = s.strip_edges())
## Puts the matching half of a flight of stairs on the next floor, with ground under it, and the floor too if there is none.
func other_end(t: Dictionary) -> void:
	settle(); write_grid()
	var was := JSON.stringify(m)
	var up: bool = t.k in ["stairup", "ladderup"]
	var here := int(m.at)
	if t.k == "liftcab":
		if m.floors.size() == 1: raise_floor(true, false); Made.swap(m, here)
		for i in m.floors.size(): if i != here and not Made.things_on(m, i).any(func(q: Dictionary) -> bool: return q.k == "liftcab"): dig_for(i, t, "liftcab")
	else:
		if here + (1 if up else -1) < 0 or here + (1 if up else -1) >= m.floors.size(): raise_floor(up, false); Made.swap(m, here if up else here + 1)
		dig_for(int(m.at) + (1 if up else -1), t, {stairup = "stairdown", stairdown = "stairup", ladderup = "ladderdown", ladderdown = "ladderup"}.get(t.k, ""))
	note(was); look_over(); desk.panel(); desk.say("The other end is in place")
func dig_for(i: int, t: Dictionary, id: String) -> void:
	var f: Dictionary = m.floors[i]
	var s: String = f.tiles
	var c := cell(Made.v2(t.p))
	for y in range(-2, 3): for x in range(-2, 3): var q := c + Vector2i(x, y); if inside(q) and Made.CODE[s[idx(q)]][0] == 0: s = s.substr(0, idx(q)) + "." + s.substr(idx(q) + 1)
	f.tiles = s
	if id != "": var o := P.make(id, Made.v2(t.p)); o.r = t.get("r", 0); f.things.append(o)
## The floor below, showing through where there is ground on it.
func show_under() -> void:
	var i := int(m.at) - 1
	under.visible = below and i >= 0 and g.state == "make"
	if not under.visible: return
	var im := Image.create(N, N, false, Image.FORMAT_RGBA8)
	var s := Made.tiles_on(m, i)
	for k in N * N: im.set_pixel(k % N, k / N, Color(.25, .6, 1, .22 if Made.CODE[char(grid[k])][0] == 0 else .05) if Made.CODE[s[k]][0] else Color(0, 0, 0, 0))
	for t: Dictionary in Made.things_on(m, i): if Stage.WAYS.has(t.k) and not t.k.begins_with("stair"): im.set_pixelv(cell(Made.v2(t.p)), Color(1, .8, .2, .75))
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.albedo_texture = ImageTexture.create_from_image(im); mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; mt.disable_fog = true
	under.material_override = mt
func rooms() -> Array: # the ready-made ones, then your own
	var o := []; for i in P.ROOMS.size(): o.append(P.stamp(i))
	for f in DirAccess.get_files_at(dir() + "/rooms"): var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir() + "/rooms/" + f)) if f.ends_with(".json") else null; if d is Dictionary and d.has("rows"): d.file = dir() + "/rooms/" + f; o.append(d)
	return o
func pick_room(d: Dictionary) -> void: tool = "copy"; stamp = d.duplicate(true); sel = []; desk.panel(); desk.sync()
## ---------- what you see ----------
func rebuild() -> void:
	stale = false; var t0 := Time.get_ticks_msec(); write_grid(); if g.level: g.level.queue_free(); g.level = null
	var i: int = m.theme; g.idx = i; var L := Level.new(); g.level = L; L.plan = m.duplicate(true); g.add_child(L); L.build(Made.theme_of(m), false, m.seed, g.fx.vp.get_texture()); L.power = m.rules.power; L.unlock(); if L.door: L.door.visible = m.exit != null and int(m.at) == int(m.ef)
	g.fx.reset(L); g.mood(); mood(); seed(m.seed); var had := vis; vis = []; bodies.clear(); airs.clear()
	for t: Dictionary in m.things:
		if not shown(t): continue
		if t.k == "body": bodies.append(t); continue
		if Gadgets.is_air(t.k): airs.append({t = t, p = Vector2(), due = 0.0}); continue
		if Horde.KIND.has(t.k) or t.k in ["zone", "event", "secret", "fog", "roof"]: continue
		if t.k == "car": # already stands there, built with the ground
			for c: Array in L.cars: if c.size() > 3 and Made.car_cells(t)[0] == c[0][0]: vis.append(["", c[3], t, [], {}])
			continue
		var key := JSON.stringify(t) + str(i if t.k in ["find", "med"] else "%d %d" % [i, m.at] if t.k.begins_with("stair") else "%.2f" % Made.above(L, Made.v2(t.p)) if t.k == "light" else str(L.look_of.hash()) if String(t.k).begins_with("f_") else 0); var node: Node3D = null; var old_: Array = []
		if t.k not in ["door", "blood", "fire"]: for q: Array in had: if q[0] == key and is_instance_valid(q[1]) and not q[1].is_queued_for_deletion(): node = q[1]; old_ = q; had.erase(q); break
		if node == null: node = model(t, L); if node == null: continue
		if old_.is_empty(): vis.append([key, node, t, Stage.lives(node) if Stage.has(t.k) else [], Tale.dress(g, t, node) if t.k == "person" else {}])
		else: old_[2] = t; vis.append(old_)
	for q: Array in had: if is_instance_valid(q[1]) and q[2].k != "car": q[1].queue_free()
	for n: Node3D in other_ends:
		n.queue_free()
	other_ends.clear()
	for e: Dictionary in Stack.flights(m, int(m.at)): # stairs that were put down on the floor next door
		if not m.things.any(func(t: Dictionary) -> bool: return t.k == ("stairup" if e.up else "stairdown") and Stack.snap(Made.v2(t.p), 0).o.distance_to(e.o) < 7):
			var n := Stack.model(m, int(m.at) - int(not e.up), e)
			n.position.y = 0.0 if e.up else -Stack.TALL
			g.add_child(n)
			other_ends.append(n)
	if L.houses: L.houses.run(Vector2(-9, -9), 0, 0, true)
	randomize(); g.lib.hi_range = 60.0; show_under(); built_ms = Time.get_ticks_msec() - t0
var airs := []
var other_ends: Array[Node3D] = []
func model(t: Dictionary, L: Level) -> Node3D:
	var n: Node3D; var p := Made.v2(t.p)
	if t.k in ["stairup", "stairdown"]: # the staircase between the two floors, where it will really stand
		var e := Stack.snap(p, int(t.get("r", 0)))
		var low := int(m.at) - int(t.k == "stairdown")
		n = Stack.model(m, clampi(low, 0, maxi(0, m.floors.size() - 1)), e)
		n.position.y = -Stack.TALL if t.k == "stairdown" else 0.0
		g.add_child(n)
		return n
	if t.k in P.PAINTED:
		n = Gadgets.curtain(t, Tale.tiles(t), true)
		n.material_override.set_shader_parameter("on", .55 if t.get("off", false) or t.k == "ceil" else 1.0)
		g.add_child(n)
		return n
	if t.k == "door": var c := Made.cells_of(Made.rect(t), L); return Made.gate(L, c, Made.COLS[t.c], int(t.get("style", 0)))
	if t.k in ["card", "portal", "switch", "light", "text", "find", "fire", "blood"]: var q := t.duplicate(); q.th = m.theme; n = Made.things_look(q, g)
	elif t.k.begins_with("w_"): n = Node3D.new(); var q: Node3D = Arms.build(Arms.find(t.k.substr(2))); q.position.y = .35; n.add_child(q)
	elif t.k.begins_with("t_"): n = Node3D.new(); var q := Arms.build(Arms.find(t.k.substr(2))); q.scale = Vector3.ONE * .42; n.add_child(q)
	elif t.k == "med": n = g.meshes[{5: "meatballs", 6: "almond"}.get(m.theme, "med" if m.theme < 10 else "almond")].duplicate()
	elif g.meshes.has(t.k) and not Stage.has(t.k): n = g.meshes[t.k].duplicate()
	elif P.hazard(t.k): n = Tale.pool(t.k, Tale.tiles(t)); g.add_child(n); Tale.turned(n, not t.get("off", false)); return n
	elif t.k == "person": n = Node3D.new(); g.add_child(n); return n
	elif Stage.has(t.k): n = Stage.stock(g, t.k).duplicate(); Stage.words(n, t.k, String(t.get("say", "")).replace("|", "\n"))
	else: return null
	n.position = Made.v3(p, 0.0 if Stage.on_wall(t.k) or t.k == "float" or t.k in ["text", "light"] else -L.low(p)); n.rotation.y = deg_to_rad(t.get("r", 0))
	if t.k not in ["card", "portal", "switch", "light", "text", "find", "fire", "blood"]: Made.pose(n, t)
	elif float(t.get("hi", 0)) != 0: n.position.y += float(t.hi)
	g.add_child(n); return n
## Working light, so that a dark map can still be drawn.
func mood() -> void:
	g.air(g.level.airy() and not bright); g.mood(); g.env.volumetric_fog_enabled = false
	if bright: g.env.ambient_light_energy = .5; g.env.ambient_light_color = Color(.86, .84, .82); g.sun.light_energy = maxf(g.sun.light_energy, .9); g.sun.light_color = Color(1, .97, .92)
	for l: OmniLight3D in g.get_tree().get_nodes_in_group("lamps"): l.distance_fade_enabled = not bright and far > 60; l.distance_fade_begin = 90
func v(p: Vector2, y := 0.0) -> Vector3: return Vector3(p.x, y, p.y)
func floor_at(s: Vector2) -> Vector2:
	var o: Vector3 = g.cam.project_ray_origin(s); var u: Vector3 = g.cam.project_ray_normal(s); if u.y > -.02: return hover
	var h := o - u * (o.y / u.y); return Vector2(h.x, h.z).clamp(Vector2(.1, .1), Vector2(79.9, 79.9))
func look_at_(s: Vector2) -> void:
	hover = floor_at(s)
	facing = side_seen(s) if wallish() else Vector3i(-1, -1, -1)
	facing_at = hover
## Creatures, machines and flickering lights stand still while you draw, unless you ask for them (More). They always move when you play.
func beat() -> float: return clock if prefs.moves else 0.0
func run(d: float) -> void:
	clock += d; keys(d); if stale and not down: rebuild()
	if dirty_at >= 0 and clock - dirty_at > 2.0 and not down: keep()
	var e := 1 - exp(-d * 14); at = at.lerp(want_at, e); far = lerpf(far, want_far, e); yaw = lerp_angle(yaw, want_yaw, e); tilt = lerpf(tilt, 1.5705 if over_top else want_tilt, e)
	var f := Vector3(at.x, 0, at.y); g.focus = f; g.cam.fov = 36; var u := Vector3(sin(yaw) * cos(tilt), sin(tilt), cos(yaw) * cos(tilt)); g.cam.position = f + u * far; g.cam.rotation = Vector3(-tilt, yaw, 0)
	RenderingServer.global_shader_parameter_set("eye", g.cam.position); RenderingServer.global_shader_parameter_set("hero", Vector3(0, -99, 0)); RenderingServer.global_shader_parameter_set("veil", 0.0); g.sun.directional_shadow_max_distance = maxf(60, far * 1.6)
	if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE and not g.pad: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var lib: Lib = g.lib
	for t: Dictionary in m.things: if Horde.KIND.has(t.k) and shown(t): var k := clampi(int(t.get("n", 1)), 1, 30); for i in k: beast(lib, t, i)
	for t: Dictionary in bodies: var c := Made.body(t, g); lib.put(c.lib, true, Transform3D(Basis(Vector3.UP, c.yaw), v(c.p, -g.level.low(c.p))), Lib.frame("die", 1.0), 0, 0, 0, .6)
	for t: Dictionary in m.things: if t.k == "fire" and randf() < d * 26 * t.get("s", 1.0): g.fx.spawn(g.fx.glow, v(Made.v2(t.p) + Vector2(randfn(0, .4), randfn(0, .4)) * t.get("s", 1.0), .1), Vector3(0, randf_range(1, 2.4), 0), randf_range(.2, .45), .5, Color(1, .36, .06), 3, 0, 0, 1, .7, 1)
	if int(m.at) == int(m.sf): lib.put(lib.kinds.marine, true, Transform3D(Basis(Vector3.UP, beat() * .5), v(Made.v2(m.start), .02)), Lib.frame("idle", beat() * .3), 0)
	if not moving.is_empty() and down:
		for q: Array in vis:
			if not is_instance_valid(q[1]) or q[2].has("q") or q[2].k == "person" or not moving.any(func(x: Array) -> bool: return is_same(x[0], q[2])): continue
			if q[2].k == "car": continue
			q[1].position.x = q[2].p[0]; q[1].position.z = q[2].p[1]
			if Stage.on_wall(q[2].k) or q[2].k == "light": q[1].rotation.y = deg_to_rad(q[2].r)
	for q: Array in vis:
		if not is_instance_valid(q[1]): continue
		if not q[3].is_empty() and far < 90: Stage.move(q[3], beat(), v(hover, 1.2) if prefs.moves else q[1].position + Vector3(0, 1.2, 3))
		if Pens.has(q[2].k): Pens.put(lib, Stage.part(q[1], "beast"), q[2], beat(), v(hover, 1.0) if prefs.moves else q[1].position + Vector3(0, 1, 3), q[4])
		if q[2].k == "person": q[4].p = Made.v2(q[2].p); q[4].t0 = beat() * .3; Tale.show_(lib, q[4], g.level.low(q[4].p))
		if prefs.moves and P.hazard(q[2].k) and not q[2].get("off", false): Tale.smoke(g.fx, q[2].k, Tale.tiles(q[2]), d)
	for q: Array in vis: if is_instance_valid(q[1]) and q[2].k == "light": var l: OmniLight3D = q[1].get_node("L"); l.light_energy = q[2].e * float(q[2].get("lum", 1)) * (1.0 if int(q[2].f) == 0 or not prefs.moves else (1.0 if sin(clock * 23 + q[2].p[0]) * sin(clock * 7.3 + q[2].p[1]) > -.25 else .15) if int(q[2].f) == 1 else .25 + .75 * absf(sin(clock * 1.6 + q[2].p[0])))
	for q: Dictionary in airs: # smoke and the like: whatever is picked, and all of it once things may move
		if (prefs.moves or is_sel(q.t)) and not q.t.get("off", false): q.p = Made.v2(q.t.p); Gadgets.puff(g.fx, q, d)
	phantom(lib); desk.tick(d)
func beast(lib: Lib, t: Dictionary, i: int) -> void:
	var K: Dictionary = Horde.KIND[t.k]; var p := Made.v2(t.p); if i > 0: p = g.level.slide(p + Vector2.from_angle(i * 2.4) * .75 * sqrt(i) * (1.0 + K.r), K.r)
	var ambush := int(t.get("wake", 0)) == 2 or Made.BOSSES.has(t.k)
	lib.put(lib.kinds[t.k], true, Transform3D(Basis(Vector3.UP, deg_to_rad(t.get("r", 0)) + i * 1.3).scaled(Vector3.ONE * K.size * float(t.get("big", 1))), v(p, -g.level.low(p))), Lib.frame("idle", beat() * .32 + p.x * .37 + i * .21), 0, (.25 + .1 * sin(clock * 3)) if is_sel(t) else 0.0, .35 if ambush else 0.0)
## What is about to happen, in see-through.
var roomy := Vector3i(-1, -1, -1)
var roomed := []
func phantom(lib: Lib) -> void:
	var o := []; var c := cell(hover); var on: bool = desk.clear_() or down
	var glow := []
	if on and wallish() and tool == "brush": glow = sides_under(hover)
	elif on and wallish() and tool in ["box", "line"] and not wiping: glow = sides_in(planned())
	elif on and tool in ["box", "frame", "line"] and not wiping:
		for q: Array in planned(): for w: Vector2i in mirrored(q[0]): if inside(w): o.append([w, q[1]])
	elif on and coat() and tool == "wipe":
		for q: Vector2i in brush_cells(c): for w: Vector2i in mirrored(q): if inside(w): o.append([w, "!"])
	elif on and coat() and tool in ["brush", "fill"]:
		if tool == "fill" and (Vector3i(c.x, c.y, facing.z) != roomy or stale): roomy = Vector3i(c.x, c.y, facing.z); roomed = room_here(hover)
		for q: Vector2i in (brush_cells(c) if tool == "brush" else roomed): for w: Vector2i in mirrored(q): if inside(w): o.append([w, piece])
	elif on and tool in ["brush", "fill"] and P.paint(piece) and not wiping:
		for q: Vector2i in (brush_cells(c) if tool == "brush" else filled(c)): for w: Vector2i in mirrored(q): if floor_(w): o.append([w, "h"])
	elif on and (tool in ["brush", "fill"] and ground() or tool == "wipe"):
		for q: Vector2i in (brush_cells(c) if tool != "fill" else [c]): for w: Vector2i in mirrored(q): if inside(w): o.append([w, piece if tool != "wipe" else "!"])
	elif on and tool == "copy" and not stamp.is_empty():
		var a := corner(hover); for y in int(stamp.h): for x in int(stamp.w): if stamp.rows[y][x] != " " and inside(a + Vector2i(x, y)): o.append([a + Vector2i(x, y), stamp.rows[y][x]])
	if down and (ground() and tool == "brush" or wiping): for i in N * N: if grid[i] != before_grid[i]: o.append([Vector2i(i % N, i / N), char(grid[i])])
	var z := []
	for q: Array in o:
		if not Coat.is_(q[1]): z.append(q)
		elif q[1].begins_with("cf_"): if floor_(q[0]): z.append([q[0], "f"])
		else: for f: Vector3i in sides_of(q[0]): z.append([Vector2i(f.x, f.y), "w", f.z])
	for f: Vector3i in glow: for w: Vector3i in other_sides(f): z.append([Vector2i(w.x, w.y), "w", w.z])
	for f: Vector3i in daubed: z.append([Vector2i(f.x, f.y), "f"] if f.z < 0 else [Vector2i(f.x, f.y), "w", f.z])
	o = z
	var mm := ghost.multimesh; mm.visible_instance_count = mini(o.size(), N * N)
	for i in mm.visible_instance_count:
		var w: String = o[i][1]; var h: float = {"#": 2.5, "P": 2.5, "R": 3.0, "F": 3.0, "C": 2.6, "B": 2.0, ".": .12, "~": .12, " ": 2.52, "!": .3, "h": .14, "f": .1, "w": 2.46, "T": 3.0, "H": 2.0, "K": 1.9, "I": 2.3}[w]
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(1, h, 1)), Vector3((o[i][0].x + .5) * T, h / 2 + .02, (o[i][0].y + .5) * T))); mm.set_instance_color(i, {"f": Color(.45, .9, 1, .34), "w": Color(.45, .9, 1, .42), "T": Color(.15, .5, .15, .5), "H": Color(.2, .65, .2, .5), "K": Color(.55, .53, .5, .5), "I": Color(.4, .4, .45, .5), "#": Color(.95, .85, .7, .5), "P": Color(.95, .95, .9, .5), "R": Color(1, .55, .15, .5), "F": Color(.6, .7, .8, .45), "C": Color(.7, .3, .15, .55), "B": Color(.75, .75, .72, .5), ".": Color(.4, 1, .55, .42), "~": Color(.2, .75, 1, .5), " ": Color(.08, .06, .06, .82), "!": Color(1, .1, .06, .4), "h": Color(1, .5, .05, .5)}[w])
		if w == "w":
			var u: Vector2i = Coat.WAYS[o[i][2]]
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(1 if u.x == 0 else .05, h, 1 if u.y == 0 else .05)), Vector3((o[i][0].x + .5 + u.x * .52) * T, h / 2 + .02, (o[i][0].y + .5 + u.y * .52) * T)))
	if on and not down and tool == "brush" and Horde.KIND.has(piece): var p: Vector2 = aim(piece, hover, turn)[0]; lib.put(lib.kinds[piece], true, Transform3D(Basis(Vector3.UP, deg_to_rad(turn)).scaled(Vector3.ONE * Horde.KIND[piece].size), v(p)), Lib.frame("idle", beat() * .32), 0, .35)
	var key := piece if on and tool == "brush" and (not down or not fresh.is_empty()) and not wiping and not ground() and not Horde.KIND.has(piece) and not P.area(piece) and piece not in ["start", "exit", "body", "fire", "blood", "person"] else ""
	if key != ghost_key:
		ghost_key = key; if is_instance_valid(shade): shade.queue_free()
		shade = null
		if key == "car": shade = Yard.make("car0"); g.add_child(shade)
		elif key != "": shade = model(P.make(key, hover), g.level)
	if is_instance_valid(shade):
		var a := aim(piece, hover, turn) if fresh.is_empty() else [Made.v2(fresh[0][0].p), float(fresh[0][0].r), ""]
		var p: Vector2 = a[0]
		if piece == "car": p = (Vector2(cell(p)) + (Vector2(1, .5) if int(a[1]) % 180 else Vector2(.5, 1))) * T
		shade.position.x = p.x; shade.position.z = p.y; shade.rotation.y = deg_to_rad(a[1]); shade.visible = a[2] == ""
var shade: Node3D
## ---------- hands on the keyboard, the mouse and the pad ----------
func typing() -> bool: var f := get_viewport().gui_get_focus_owner(); return f is LineEdit or f is TextEdit
func shift_view(v2: Vector2) -> void: want_at = (want_at + v2.rotated(-yaw)).clamp(Vector2(2, 2), Vector2(78, 78))
func zoom(k: float, to := Vector2.INF) -> void:
	var was := want_far; want_far = clampf(want_far * k, 9, 150); if to != Vector2.INF and want_far < was: want_at = want_at.lerp(to, 1 - want_far / was)
func keys(d: float) -> void:
	if desk.busy() or typing(): return
	if not Input.is_key_pressed(KEY_CTRL):
		var ar := float(sel.is_empty()); var x := maxf(float(Input.is_key_pressed(KEY_D)), ar * float(Input.is_key_pressed(KEY_RIGHT))) - maxf(float(Input.is_key_pressed(KEY_A)), ar * float(Input.is_key_pressed(KEY_LEFT))); var y := maxf(float(Input.is_key_pressed(KEY_S)), ar * float(Input.is_key_pressed(KEY_DOWN))) - maxf(float(Input.is_key_pressed(KEY_W)), ar * float(Input.is_key_pressed(KEY_UP)))
		if x != 0 or y != 0: shift_view(Vector2(x, y).normalized() * want_far * d * .95 * (2.0 if Input.is_key_pressed(KEY_SHIFT) else 1.0))
		if Input.is_key_pressed(KEY_Q): want_yaw -= d * 1.9
		if Input.is_key_pressed(KEY_E): want_yaw += d * 1.9
	if g.pad and not desk.held: pad_run(d)
func pad_run(d: float) -> void:
	var id: int = g.pad_id; var a: Vector2 = g.stick(Input.get_joy_axis(id, JOY_AXIS_LEFT_X), Input.get_joy_axis(id, JOY_AXIS_LEFT_Y), .18); var b: Vector2 = g.stick(Input.get_joy_axis(id, JOY_AXIS_RIGHT_X), Input.get_joy_axis(id, JOY_AXIS_RIGHT_Y), .22)
	if a != Vector2(): want_at = (want_at + (a * a.length()).rotated(-yaw) * want_far * d * .8).clamp(Vector2(2, 2), Vector2(78, 78))
	want_yaw -= b.x * d * 2.2; want_far = clampf(want_far * (1 + b.y * d * 1.5), 9, 150); hover = at
	if down: drag(hover)
	var pull := int(Input.get_joy_axis(id, JOY_AXIS_TRIGGER_RIGHT) > .5) - int(Input.get_joy_axis(id, JOY_AXIS_TRIGGER_LEFT) > .5)
	if pull != pulled and pull != 0: desk.next_group(pull)
	pulled = pull
var pulled := 0 # which trigger is still held
func pad_press(b: int, on: bool) -> bool:
	if not on:
		if b in [JOY_BUTTON_A, JOY_BUTTON_B] and down: release(hover)
		return false
	hover = at
	match b:
		JOY_BUTTON_A: cursor = g.cam.unproject_position(v(at)); press(hover); cursor = Vector2.INF
		JOY_BUTTON_B:
			if tool == "copy" and not stamp.is_empty(): stamp = {}
			else: press(hover, true)
		JOY_BUTTON_X when tool == "copy" and not stamp.is_empty() and stamp.get("name", "") == "": desk.ask_room()
		JOY_BUTTON_X: use("pick"); cursor = g.cam.unproject_position(v(at)); var t: Variant = at_hand(hover); cursor = Vector2.INF; sel = [t] if t != null else []; desk.panel(); desk.take_pad()
		JOY_BUTTON_Y: spin(1)
		JOY_BUTTON_LEFT_SHOULDER: undo()
		JOY_BUTTON_RIGHT_SHOULDER: redo()
		JOY_BUTTON_DPAD_LEFT: desk.next_piece(-1)
		JOY_BUTTON_DPAD_RIGHT: desk.next_piece(1)
		JOY_BUTTON_DPAD_UP: desk.next_tab(1)
		JOY_BUTTON_DPAD_DOWN: cycle_tool()
		JOY_BUTTON_LEFT_STICK: over_top = not over_top; desk.sync()
		JOY_BUTTON_RIGHT_STICK: size = size % 5 + 1; desk.sync()
		JOY_BUTTON_BACK: desk.menu()
		JOY_BUTTON_START: play()
	return true
func _input(e: InputEvent) -> void:
	if not ready_ or g.state != "make": return
	if e is InputEventJoypadButton and not desk.busy() and not desk.held:
		pad_press(e.button_index, e.pressed)
		get_viewport().set_input_as_handled()
	elif e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_B, JOY_BUTTON_START, JOY_BUTTON_BACK]: desk.step_back(); get_viewport().set_input_as_handled()
func cycle_tool() -> void: for k in TOOLS.size(): if TOOLS[k][0] == tool: use(TOOLS[(k + 1) % TOOLS.size()][0]); return
func _unhandled_key_input(e: InputEvent) -> void:
	if not ready_ or not e.pressed: return
	if g.state != "make":
		if g.made.on and e.keycode == KEY_F5 and not e.echo: g.ui.wipe(); g.to_title()
		if g.made.on and e.keycode == KEY_F2 and not e.echo: g.god = not g.god; g.ui.say("Nothing can hurt you" if g.god else "You can be hurt again", 1.6)
		return
	var ctrl: bool = e.ctrl_pressed; var c: int = e.keycode
	if desk.busy() and c == KEY_ESCAPE: desk.step_back(); get_viewport().set_input_as_handled(); return
	if typing() and c == KEY_ESCAPE: get_viewport().gui_get_focus_owner().release_focus(); return
	if desk.busy() or typing(): return
	get_viewport().set_input_as_handled()
	if ctrl:
		match c:
			KEY_Z: redo() if e.shift_pressed else undo()
			KEY_Y: redo()
			KEY_S: if not e.echo: save(e.shift_pressed)
			KEY_O: desk.open_maps()
			KEY_N: desk.new_map()
			KEY_D: twin()
			KEY_C: cut_out(false)
			KEY_X: cut_out(true)
			KEY_V: paste()
			KEY_F: desk.seek()
			KEY_A: use("pick"); sel = m.things.filter(func(t: Dictionary) -> bool: return not t.has("q") and free_to(t)); desk.panel()
		return
	for t: Array in TOOLS: if c == OS.find_keycode_from_string(t[2]) and not e.echo: use(t[0]); return
	if not sel.is_empty() and c in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		nudge({KEY_LEFT: Vector2(-1, 0), KEY_RIGHT: Vector2(1, 0), KEY_UP: Vector2(0, -1), KEY_DOWN: Vector2(0, 1)}[c]); desk.sync(); return
	match c:
		KEY_PAGEUP, KEY_PAGEDOWN:
			var way_ := 1 if c == KEY_PAGEUP else -1
			if sel.any(func(t: Dictionary) -> bool: return lifts(t)): raise_sel(way_ * (.05 if e.shift_pressed else .25))
			else: to_floor(int(m.at) + way_)
		KEY_SLASH: desk.seek()
		KEY_QUOTELEFT: desk.fold()
		KEY_F5: play()
		KEY_F6: play(true)
		KEY_F1, KEY_H: desk.help()
		KEY_F11: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED else DisplayServer.WINDOW_MODE_FULLSCREEN)
		KEY_T: spin(-1 if e.shift_pressed else 1)
		KEY_Y: if tool == "copy" and not stamp.is_empty(): stamp = P.flipped(stamp); if stamp_pic: stamp_pic.flip_x()
		KEY_I: eyedrop(hover)
		KEY_G: lines = not lines; sheet.visible = lines; desk.sync()
		KEY_N: bright = not bright; mood(); desk.sync()
		KEY_K: snap = not snap; desk.sync()
		KEY_M: mirror = (mirror + 1) % 4; desk.sync()
		KEY_P: trail = not trail; desk.sync()
		KEY_TAB: over_top = not over_top; desk.sync()
		KEY_HOME, KEY_SPACE: want_at = Vector2(40, 40); want_far = 100.0 if want_far < 90 else 46.0
		KEY_BRACKETLEFT: size = maxi(1, size - 1); desk.sync()
		KEY_BRACKETRIGHT: size = mini(5, size + 1); desk.sync()
		KEY_DELETE, KEY_BACKSPACE: bin_sel()
		KEY_ESCAPE:
			if not stamp.is_empty(): stamp = {}
			elif wire_from != null: wire_from = null
			elif not sel.is_empty(): sel = []; desk.panel()
			else: desk.menu()
			desk.sync()
		_: if c >= KEY_1 and c <= KEY_9: desk.number(c - KEY_1)
## The empty part of the screen passes everything on to here.
func mouse(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if e.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			if e.shift_pressed or e.alt_pressed: want_yaw -= e.relative.x * .007; want_tilt = clampf(want_tilt + e.relative.y * .006, .35, 1.5); over_top = false
			else: want_at = (want_at - (Vector2(e.relative.x, e.relative.y / maxf(.4, sin(tilt)))).rotated(-yaw) * far * .00072).clamp(Vector2(2, 2), Vector2(78, 78)); at = want_at
		look_at_(e.position); pointer = e.position
		if not raising.is_empty(): lift_on(e.position.y)
		elif down: drag(hover)
	elif e is InputEventMouseButton:
		if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and e.pressed:
			var up: bool = e.button_index == MOUSE_BUTTON_WHEEL_UP
			if up: zoom(.86, hover)
			else: zoom(1.16)
		elif e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			look_at_(e.position); pointer = e.position
			if not e.pressed and not raising.is_empty(): lift_off()
			elif not e.pressed: release(hover)
			elif e.button_index == MOUSE_BUTTON_LEFT and handle().distance_to(e.position) < 17:
				var a := anchor(); var px: float = g.cam.unproject_position(a).distance_to(g.cam.unproject_position(a + Vector3.UP)); desk.let_go(); stroke = JSON.stringify(m)
				raising = {y = e.position.y, px = maxf(px, 40), was = sel.map(func(t: Dictionary) -> float: return height(t)), on = false}
			elif e.alt_pressed and tool != "pick": desk.let_go(); eyedrop(hover)
			else: desk.let_go(); cursor = e.position; press(hover, e.button_index == MOUSE_BUTTON_RIGHT); cursor = Vector2.INF
