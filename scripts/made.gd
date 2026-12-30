class_name Made extends Node3D
## Maps made by hand. A map is plain data: forty rows of forty letters, a list of things standing on them, and a few rules.
## This file turns that into a level and runs it; the tool that draws the maps is in dev/ and is not part of the game.
const N := 40
const T := 2.0
## letter: [can you walk there, what stands there]
const CODE := {" ": [0, 0], ".": [1, 0], "~": [1, 0], "#": [0, 0], "R": [0, 1], "P": [0, 2], "F": [0, 4], "C": [0, 5], "B": [0, 6], "T": [0, 11], "H": [0, 12], "K": [0, 13], "I": [0, 14]}
const PLACES := [0, 1, 2, 3, 4, 7, 8, 5, 6, 10, 11, 12, 13, 14, 15, 16]
const COLS := {red = Color(1, .1, .05), blue = Color(.1, .4, 1), green = Color(.15, 1, .3), yellow = Color(1, .72, .08), white = Color(.85, .9, 1), orange = Color(1, .35, .04), purple = Color(.6, .15, 1)}
const HUES := ["red", "blue", "green", "yellow", "white", "orange", "purple"]
const KITS := [
	["Pistol only", {}],
	["Basic guns", {shotgun = 60, rattler = 320}],
	["Well armed", {shotgun = 60, carbine = 480, thumper = 24, plasma = 40}],
	["Every gun", {}],
	["No weapons", {}]]
const GOALS := [["auto", "Whatever is on the map"], ["reach", "Get to the exit"], ["nests", "Destroy the nests"], ["kill", "Kill everything"], ["boss", "Kill the boss"], ["finds", "Find the parts"], ["hold", "Hold out"], ["cargo", "Bring the cargo out"], ["none", "Never ends"]]
const TUNES := [["", "Normal"], ["park", "Car park"], ["pipes", "Pipes"], ["pools", "Pools"], ["waltz", "Waltz"], ["party", "Party"], ["siren", "Siren"]]
const FLOW := [0.0, 11.0, 6.0, 2.8] # seconds between strays
const RULES := {goal = "auto", secs = 90, hard = 1.0, kit = 1, flow = 0, dark = false, power = 1.0, tune = "", kinds = [], intro = "", outro = "", told = "", next = ""}
## How a door looks, and what opens it.
const STYLES := ["Shutter", "Sliding steel", "Glass", "Blast door", "Bars"]
const HOWS := [["card", "Card, switch or zone"], ["scan", "Security scan"], ["wire", "A signal"], ["near", "Walking up to it"]]
## What belongs to one floor. The floor he is on lies open in the map itself, the others are packed away in "floors".
const FLOOR := ["theme", "seed", "tiles", "things", "fl", "wl", "sky", "hour", "days", "open", "tall", "gone", "plain", "hl", "hw", "hf", "meat"]
## What each of those is when nobody has touched it.
const EMPTY := {sky = 0, hour = -1.0, days = 0, open = false, tall = 0.0, gone = [], plain = false, hl = "", hw = "", hf = "", meat = -1.0}
const BOSSES := ["forkman", "drain", "stoker", "voice", "matriarch", "landlord"]
var g: Node
var on := false
var data := {}
var onto := "" # what comes after this one, once he is out
var orig := {} # as it was before anybody played it
var from := Vector2.INF
var rules := {}
var doors: Array = [] # {cells, c, n, open}
var zones: Array = [] # {r, t, state, wave, live, wait}
var pads: Array = [] # portals: {p, c}
var plates: Array = [] # switches: {p, c, n, done}
var cards: Array = [] # {p, c, n}
var got := {}
var hidden: Array = [] # monsters that are not here yet: [thing, zone or null]
var rising: Array = [] # [when, kind, place, zone, thing]
var bulbs: Array = [] # [light, energy, flicker]
var fresh_pad := true
var tick := 0.0
var stray := 0.0
var won_ := false
var left := 0.0
var track: PackedVector2Array = [] # where he walked, for the map maker
var tracks := {} # the same, for every floor
var hurts: Array = [] # where it hurt: [place, how much, floor]
var room: Node3D # everything that belongs to the floor he is on
var tale: Tale
var away := {} # floors he has left, as he left them
var wires := {} # signals sent so far
var carry := {} # {t, n}: what he has in his arms
var checkpoint := {}
var secrets_all := 0
var secrets_got := 0
var told := "" # what an event says the goal is
var lines: Array = [] # still to be spoken
var line_t := 0.0
var blackout := 0
var gaze := Vector2()
var gaze_t := 0.0
var lift := {}
var last_hp := 0.0
var hurt_sum := 0.0
var end_at := Vector2()
static func v2(a: Variant) -> Vector2:
	return Vector2(a[0], a[1])
static func v3(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x, y, p.y)
static func blank() -> Dictionary:
	var s := ""
	for y in N:
		for x in N:
			s += "." if Rect2i(12, 12, 16, 16).has_point(Vector2i(x, y)) else " "
	return {v = 2, name = "", theme = 0, seed = 7, tiles = s, start = [40.0, 50.0], exit = [40.0, 29.0], things = [], rules = RULES.duplicate(true), floors = [{}], at = 0, sf = 0, ef = 0, notes = "", fl = "", wl = "", sky = 0, hour = -1.0, days = 0, open = false, tall = 0.0, gone = [], plain = false, hl = "", hw = "", hf = "", meat = -1.0, face = -1.0}
## Fills in whatever an older file does not have, and throws out what makes no sense.
static func mend(m: Dictionary) -> Dictionary:
	var b := blank()
	for k: String in b:
		if not m.has(k) or typeof(b[k]) == TYPE_DICTIONARY and typeof(m[k]) != TYPE_DICTIONARY:
			m[k] = b[k]
	for k: String in RULES:
		if not m.rules.has(k):
			m.rules[k] = RULES[k] if not RULES[k] is Array else []
	m.rules.kit = clampi(int(m.rules.kit), 0, 4)
	m.rules.flow = clampi(int(m.rules.flow), 0, 3)
	m.rules.secs = int(m.rules.secs)
	if not m.floors is Array or m.floors.is_empty():
		m.floors = [{}]
	m.at = clampi(int(m.at), 0, m.floors.size() - 1)
	m.sf = clampi(int(m.sf), 0, m.floors.size() - 1)
	m.ef = clampi(int(m.ef), 0, m.floors.size() - 1)
	mend_floor(m)
	for i in m.floors.size():
		if not m.floors[i] is Dictionary:
			m.floors[i] = {}
	for i in m.floors.size():
		if i == m.at:
			for k in FLOOR + ["dark", "power"]:
				m.floors[i].erase(k)
		else:
			for k in FLOOR:
				if not m.floors[i].has(k):
					m.floors[i][k] = b[k] if k not in ["tiles", "things", "gone"] else [] if k in ["things", "gone"] else " ".repeat(N * N)
			mend_floor(m.floors[i])
	if not (m.start is Array and m.start.size() == 2):
		m.start = b.start
	if not (m.exit is Array and m.exit.size() == 2):
		m.exit = null
	return m
static func mend_floor(m: Dictionary) -> void:
	m.theme = int(m.theme) if int(m.theme) in PLACES else 0
	m.seed = int(m.seed)
	m.fl = Coat.mend(m.fl, false)
	m.wl = Coat.mend(m.wl, true)
	m.sky = clampi(int(m.sky), 0, Skies.LIST.size() - 1)
	m.hour = clampf(float(m.hour), -1, 24)
	m["days"] = clampi(int(m["days"]), 0, 3)
	m.open = bool(m.open)
	m.tall = clampf(float(m.tall), 0, Lofts.HIGH)
	if not m.gone is Array:
		m.gone = []
	m.gone = m.gone.map(func(q: Variant) -> String: return str(q))
	m.plain = bool(m.plain)
	m.meat = clampf(float(m.meat), -1, 2)
	for k: String in ["hl", "hw", "hf"]:
		m[k] = str(m[k]) if str(m[k]).is_valid_html_color() else ""
	if not m.things is Array:
		m.things = []
	var s := String(m.tiles).rpad(N * N, " ").substr(0, N * N)
	var o := ""
	for i in N * N:
		var x := i % N
		var y := i / N
		o += s[i] if CODE.has(s[i]) and x > 0 and y > 0 and x < N - 1 and y < N - 1 else " "
	m.tiles = o
	m.things = m.things.filter(func(t: Variant) -> bool: return t is Dictionary and t.has("k") and t.get("p") is Array and t.p.size() == 2)
## Puts the floor that lies open away and opens another.
static func swap(m: Dictionary, i: int) -> void:
	if i == int(m.at) or i < 0 or i >= m.floors.size():
		return
	var was := {name = m.floors[m.at].get("name", ""), dark = m.rules.dark, power = m.rules.power}
	for k: String in FLOOR:
		was[k] = m[k]
	m.floors[m.at] = was
	var to: Dictionary = m.floors[i]
	for k: String in FLOOR:
		m[k] = to[k] if to.has(k) else EMPTY[k] if k != "gone" and EMPTY.has(k) else [] if k == "gone" else ""
	m.rules.dark = to.get("dark", false)
	m.rules.power = to.get("power", 1.0)
	m.floors[i] = {name = to.get("name", "")}
	m.at = i
static func things_on(m: Dictionary, i: int) -> Array:
	return m.things if i == int(m.at) else m.floors[i].get("things", [])
static func tiles_on(m: Dictionary, i: int) -> String:
	return m.tiles if i == int(m.at) else m.floors[i].get("tiles", "")
static func floor_name(m: Dictionary, i: int) -> String:
	return m.floors[i].get("name", "") if String(m.floors[i].get("name", "")) != "" else "Floor %d" % (i + 1)
## Not one of those that have to go before he has won.
static func spared(t: Dictionary) -> bool:
	return t.get("never", false) or t.get("turned", false)
static func theme_on(m: Dictionary, i: int) -> int:
	return int(m.theme if i == int(m.at) else m.floors[i].get("theme", 0))
## The place as this map wants it: its own colours for lamps, walls and floor, and how much flesh there is.
static func theme_of(m: Dictionary, i := -1) -> Dictionary:
	var f: Dictionary = m if i < 0 or i == int(m.get("at", 0)) else m.floors[i]
	var th: Dictionary = Level.THEMES[int(f.get("theme", 0))]
	if f.get("hl", "") == "" and f.get("hw", "") == "" and f.get("hf", "") == "" and float(f.get("meat", -1)) < 0:
		return th
	th = th.duplicate()
	for q: Array in [["hl", "lamp"], ["hw", "wall"], ["hf", "floor"]]:
		if f.get(q[0], "") != "":
			th[q[1]] = Color(str(f[q[0]]))
	if float(f.get("meat", -1)) >= 0:
		th.flesh = float(f.meat)
	return th
static func solid_cells(t: Dictionary) -> Array:
	var o := []
	var r := rect(t)
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if x > 0 and y > 0 and x < N - 1 and y < N - 1:
				o.append(Vector2i(x, y))
	return o
func inside_secret(c: Vector2i) -> bool:
	return data.things.any(func(t: Dictionary) -> bool: return t.k == "secret" and rect(t).has_point(c))
static func read(path: String) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return mend(d) if d is Dictionary and d.has("tiles") else {}
## ---------- the ground ----------
static func car_cells(t: Dictionary) -> Array:
	var c := Vector2i(floori(t.p[0] / T), floori(t.p[1] / T))
	return [c, c + (Vector2i(1, 0) if int(t.get("r", 0)) % 180 else Vector2i(0, 1))]
static func lay(L: Level) -> void:
	var m := L.plan
	var s: String = m.tiles
	if s.contains("~"):
		L.wet.resize(N * N)
		L.wet.fill(0)
	for i in N * N:
		var c: Array = CODE[s[i]]
		L.open[i] = c[0]
		L.what[i] = c[1] if s[i] != " " or L.style != 3 else 4
		if s[i] == "~":
			L.wet[i] = 1
	for j in 3:
		for i in 3:
			L.rooms.append(Rect2i(1 + i * 13, 1 + j * 13, 12, 12))
	for t: Dictionary in m.things:
		if t.k == "car":
			var cells := car_cells(t)
			for c: Vector2i in cells:
				if c.x > 0 and c.y > 0 and c.x < N - 1 and c.y < N - 1:
					L.open[c.x + c.y * N] = 0
					L.what[c.x + c.y * N] = 8
					if not L.wet.is_empty():
						L.wet[c.x + c.y * N] = 0
			L.cars.append([cells, Vector2(cells[0] + cells[1] + Vector2i.ONE) * T / 2, deg_to_rad(t.get("r", 0))])
		if t.k == "secret":
			for c: Vector2i in solid_cells(t):
				L.open[c.x + c.y * N] = 0
				L.what[c.x + c.y * N] = 0
				if not L.wet.is_empty():
					L.wet[c.x + c.y * N] = 0
		if BOSSES.has(t.k) and not t.get("turned", false):
			var c := Vector2i(floori(t.p[0] / T), floori(t.p[1] / T))
			L.rooms[8] = Rect2i(c - Vector2i(6, 6), Vector2i(12, 12))
	Stack.cut(L)
	L.start = v2(m.start) if int(m.get("at", 0)) == int(m.get("sf", 0)) else Vector2(-50, -50)
	L.goal = v2(m.exit) if m.exit != null and int(m.get("at", 0)) == int(m.get("ef", 0)) else Vector2(-50, -50)
## The lamps every place comes with, wherever there is floor under them.
static func lights(L: Level) -> void:
	if L.plan.rules.dark:
		L.lamps.clear()
		return
	if L.style in [3, 10, 11]:
		L.lamps.clear()
		var step := 7 if L.style == 3 else 5
		for j in range(2, N - 1, step):
			for i in range(2 + (j % 2), N - 1, step):
				L.lamps.append(Vector3((i + .5) * T, 4.6 if L.style == 3 else 2.7, (j + .5) * T))
	L.lamps = L.lamps.filter(func(p: Vector3) -> bool: return not L.solid(p.x, p.z))
	if L.lamps.is_empty():
		L.lamps.append(Vector3(L.start.x, 2.8, L.start.y))
static func car_of(L: Level, c: Array) -> Dictionary:
	for t: Dictionary in L.plan.get("things", []):
		if t.k == "car" and car_cells(t)[0] == c[0][0]:
			return t
	return {}
static func car(L: Level, c: Array) -> Node3D:
	var any := randi() % 3
	var t := car_of(L, c)
	var n := Yard.make("car%d" % (any if int(t.get("which", 0)) <= 0 else mini(int(t.which), 3) - 1))
	L.add_child(n)
	n.position = v3(c[1])
	n.rotation.y = c[2]
	pose(n, t)
	return n
## ---------- how one thing stands: higher, bigger, leaning, another colour ----------
const POSE := ["hi", "big", "sx", "sy", "sz", "tip", "roll", "tint", "lum", "glow"]
static func pose(n: Node3D, t: Dictionary) -> void:
	if not POSE.any(func(k: String) -> bool: return t.has(k)):
		return
	n.position.y += float(t.get("hi", 0))
	var s := Vector3(float(t.get("sx", 1)), float(t.get("sy", 1)), float(t.get("sz", 1))) * float(t.get("big", 1))
	n.basis = Basis.from_euler(Vector3(deg_to_rad(float(t.get("tip", 0))), n.rotation.y, deg_to_rad(float(t.get("roll", 0))))) * Basis.from_scale(s.clampf(.02, 40))
	var tint := str(t.get("tint", ""))
	var lum := float(t.get("lum", 1))
	var glow_ := str(t.get("glow", ""))
	for q: Node in [n] + n.find_children("*", "Node3D", true, false):
		if q is GeometryInstance3D and tint != "" and not q is Label3D:
			q.material_overlay = wash(tint)
		if q is Light3D:
			q.light_energy *= lum
			if lum <= 0:
				q.visible = false
			if glow_ != "":
				q.light_color = Color(glow_)
static var washes := {}
static func wash(c: String) -> StandardMaterial3D: # colours whatever it lies over
	if not washes.has(c):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.blend_mode = BaseMaterial3D.BLEND_MODE_MUL
		m.disable_fog = true
		m.disable_receive_shadows = true
		m.albedo_color = Color(c)
		washes[c] = m
	return washes[c]
## The same for somebody alive.
static func suit(m: Horde.Mon, t: Dictionary) -> void:
	var big := clampf(float(t.get("big", 1)), .3, 4)
	var fast := float(t.get("fast", 1))
	var fierce := float(t.get("fierce", 1))
	m.size *= big
	if big != 1 or fast != 1 or fierce != 1:
		m.k = m.k.duplicate()
		m.k.r *= big
		m.k.speed *= fast
		m.k.dmg *= fierce
	m.top *= float(t.get("tough", 1))
	m.hp = m.top
## How high the ceiling is over a spot, or 0 where there is none.
static func above(L: Level, p: Vector2) -> float:
	if L == null:
		return 0.0
	var i := clampi(floori(p.x / T), 0, N - 1)
	var j := clampi(floori(p.y / T), 0, N - 1)
	if not L.covered(p) and not Lofts.over(L, i, j):
		return 0.0
	var h := L.top_at(p)
	return h if h < 39 else 0.0
## What a light hangs in: on a cable from the ceiling, on a wall, or nothing at all.
const LOOKS := [["", "bulb on a cable"], ["bulb", "bare bulb"], ["tube", "ceiling light"], ["bar", "strip on a wall"], ["cage", "caged lamp on a wall"], ["sconce", "wall lamp"], ["none", "nothing, only light"]]
const WALLED := {bar = .55, cage = .5, sconce = .45}
static func lamp_body(n: Node3D, t: Dictionary, L: Level) -> void:
	var c := Color(String(t.get("c", "ffd9a0")))
	var y: float = t.get("y", 2.7)
	var dark := Arms.steel(Color(.12, .12, .13), .7, .5)
	var top := above(L, v2(t.p))
	var look: String = t.get("look", "")
	match look:
		"none":
			pass
		"tube":
			Arms.part(n, Arms.block(1.3, .07, .34), dark, Vector3(0, y + .02, 0))
			Arms.part(n, Arms.block(1.2, .05, .26), glow(c, 4.0), Vector3(0, y - .03, 0))
			if top > y + .1:
				for x in [-.5, .5]:
					Arms.part(n, Arms.tube(.012, top - y), dark, Vector3(x, (y + top) / 2, 0))
		"bar":
			Arms.part(n, Arms.block(1.0, .1, .06), glow(c, 4.5), Vector3(0, y - .12, -.43))
			Arms.part(n, Arms.block(1.2, .1, .2), dark, Vector3(0, y - .02, -.43))
			Arms.part(n, Arms.block(1.2, .08, .2), dark, Vector3(0, y - .22, -.43))
		"cage":
			Arms.part(n, Arms.block(.2, .28, .16), glow(c, 5.0), Vector3(0, y - .1, -.4))
			var by := Level.new()
			Arms.part(n, Rooms.mesh(Rooms.cage.bind(by)), Arms.steel(Color(.2, .12, .075), .7, .55), Vector3(0, y - 2.05, -.5))
			by.free()
		"sconce":
			var s := CylinderMesh.new()
			s.top_radius = .13
			s.bottom_radius = .085
			s.height = .22
			Arms.part(n, s, glow(c, 3.2), Vector3(0, y - .15, -.25))
			var gilt := Arms.steel(Color(.75, .5, .16), .95, .25)
			Arms.part(n, Arms.block(.1, .34, .05), gilt, Vector3(0, y - .28, -.42))
			Arms.part(n, Arms.block(.03, .03, .2), gilt, Vector3(0, y - .3, -.33))
		_:
			Arms.part(n, Arms.tube(.16, .1, .1), dark, Vector3(0, y + .1, 0))
			Arms.part(n, Forge.ball(.11), glow(c, 6.0), Vector3(0, y, 0))
			if look == "" and top > y + .2:
				Arms.part(n, Arms.tube(.013, top - y - .12), dark, Vector3(0, (y + .12 + top) / 2, 0))
				Arms.part(n, Arms.tube(.07, .04), dark, Vector3(0, top - .02, 0))
static func scenery(L: Level, th: Dictionary) -> void:
	if ["F", "C", "B"].any(func(c: String) -> bool: return L.plan.tiles.contains(c)) or L.style == 3:
		Outside.pieces(L, th)
	if ["T", "H", "K", "I"].any(func(c: String) -> bool: return L.plan.tiles.contains(c)):
		Wilds.build(L)
	if L.style != 5:
		for c: Array in L.cars:
			c.append(car(L, c))
	if L.style != 3:
		return
	var xs := []
	for k in 420:
		var p := Vector2(randf_range(-22, 102), randf_range(-22, 104))
		var free := true
		for j in range(-2, 3):
			for i in range(-2, 3):
				if L.at(floori(p.x / T) + i, floori(p.y / T) + j):
					free = false
		if free:
			xs.append(Transform3D(Basis(Vector3.UP, randf() * TAU) * Basis.from_scale(Vector3.ONE * randf_range(.7, 1.35)), v3(p, -.1)))
	Outside.woods(L, xs)
## ---------- things that are only in handmade maps ----------
static func glow(c: Color, k := 2.5) -> StandardMaterial3D:
	return Arms.steel(c * .3, .1, .4, c * k)
static func label(s: String, c: Color, size := 1.0) -> Label3D:
	var a := Label3D.new()
	a.text = s
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Impact", "Bahnschrift", "Arial Black"])
	a.font = f
	a.font_size = 150
	a.pixel_size = .006 * size
	a.modulate = c
	a.outline_size = 0
	a.width = 1600
	a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return a
static func things_look(t: Dictionary, g: Node) -> Node3D:
	var n := Node3D.new()
	var c: Color = COLS.get(t.get("c", "white"), Color.WHITE)
	match t.k:
		"card":
			var h := Node3D.new()
			h.position.y = .55
			h.scale = Vector3.ONE * 1.15
			n.add_child(h)
			load("res://scripts/stage/cells.gd").card(h, c)
			var l := OmniLight3D.new()
			l.light_color = c
			l.omni_range = 3.5
			l.light_energy = 2
			l.position.y = .9
			n.add_child(l)
		"portal":
			for q in [[.95, .1], [.7, .05]]:
				var tr := TorusMesh.new()
				tr.inner_radius = q[0]
				tr.outer_radius = q[0] + q[1]
				tr.rings = 48
				Arms.part(n, tr, glow(c, 4.0), Vector3(0, .05, 0))
			var d := Arms.tube(.68, .02)
			Arms.part(n, d, Arms.steel(Color(.01, .01, .015), .2, .05), Vector3(0, .03, 0))
			var l := OmniLight3D.new()
			l.light_color = c
			l.omni_range = 5
			l.light_energy = 3
			l.position.y = 1
			n.add_child(l)
		"switch":
			Arms.part(n, Arms.block(1.3, .06, 1.3), Arms.steel(Color(.12, .12, .13), .7, .5), Vector3(0, .03, 0))
			var b := Node3D.new()
			b.name = "Pad"
			n.add_child(b)
			Arms.part(b, Arms.block(.95, .07, .95), glow(c, 1.6), Vector3(0, .085, 0))
			for x in [-1, 1]:
				for z in [-1, 1]:
					Arms.part(n, Arms.tube(.05, .1), Arms.steel(Color(.4, .4, .4)), Vector3(x * .57, .06, z * .57))
		"light":
			c = Color(String(t.get("c", "ffd9a0")))
			var y: float = t.get("y", 2.7)
			lamp_body(n, t, g.level)
			var l := OmniLight3D.new()
			l.name = "L"
			l.light_color = c
			l.omni_range = t.get("s", 9.0)
			l.light_energy = t.get("e", 3.0)
			l.omni_attenuation = 1.3
			l.position.y = y - .15
			l.light_volumetric_fog_energy = 1.4
			l.distance_fade_enabled = true
			l.distance_fade_begin = 40
			n.add_child(l)
		"text":
			var a := label(String(t.get("say", "")), c if t.get("c", "") != "red" else Color(.55, .02, .015), t.get("s", 1.0))
			n.add_child(a)
			a.shaded = t.get("c", "") == "red"
			if t.get("up", false):
				a.position.y = 1.5
				a.double_sided = true
			else:
				a.rotation.x = -PI / 2
				a.position.y = .035
		"find":
			var th: int = g.made.data.get("theme", 0) if g.made.on else int(t.get("th", 0))
			n.add_child(Yard.make({5: "flatpack", 10: "battery", 11: "valve", 12: "plug", 13: "key", 14: "cake"}.get(th, "fuse")))
			var l := OmniLight3D.new()
			l.light_color = Color(1, .75, .3)
			l.omni_range = 4.5
			l.light_energy = 2.6
			l.position.y = 1.4
			n.add_child(l)
		"fire":
			g.fx.scorch(t.p[0], t.p[1], t.get("s", 1.0) * 1.2)
			Stage.fire(n, Vector3(), 1.5 * t.get("s", 1.0), false)
			Stage.fire(n, Vector3(.35, 0, .2) * t.get("s", 1.0), 1.1 * t.get("s", 1.0), false)
			var l := OmniLight3D.new()
			l.light_color = Color(1, .42, .1)
			l.omni_range = 5
			l.light_energy = 2.4
			l.position.y = .7
			n.add_child(l)
		"blood":
			for k in 3:
				g.fx.splat(t.p[0] + sin(k * 2.1) * .3 * t.get("s", 1.0), t.p[1] + cos(k * 2.1) * .3 * t.get("s", 1.0), t.get("s", 1.0) * (1.0 - .2 * k), t.get("c", "") == "green", .6)
	n.position = v3(v2(t.p))
	n.rotation.y = deg_to_rad(t.get("r", 0))
	pose(n, t)
	return n
static func body(t: Dictionary, g: Node) -> Horde.Corpse:
	var c := Horde.Corpse.new()
	var kind: String = t.get("w", "husk")
	c.lib = g.lib.kinds[kind]
	c.p = v2(t.p)
	c.yaw = deg_to_rad(t.get("r", 0))
	c.t = 1.0
	c.pool = 0
	c.meat = Horde.KIND[kind].meat if Horde.KIND.has(kind) else 5
	c.r = .4
	c.trail = c.p
	c.age = -1e9
	return c
static func rect(t: Dictionary) -> Rect2i:
	return Rect2i(int(t.q[0]), int(t.q[1]), int(t.q[2]), int(t.q[3]))
static func field(r: Rect2i) -> Rect2:
	return Rect2(Vector2(r.position) * T, Vector2(r.size) * T)
## A steel shutter over some tiles.
static func leaf(L: Level, cells: Array, c: Color) -> Node3D:
	var n := Node3D.new()
	L.add_child(n)
	var xs := []
	for q: Vector2i in cells:
		for u in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
			if L.at(q.x + u[0], q.y + u[1]) and not cells.has(Vector2i(q.x + u[0], q.y + u[1])):
				xs.append(Transform3D(Basis(Vector3.UP, atan2(u[0], u[1])), Vector3((q.x + .5 + u[0] * .3) * T, 0, (q.y + .5 + u[1] * .3) * T)))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 9:
		L.box(st, Vector3(0, .14 + k * .28, .02 * (k % 2)), Vector3(T, .27, .12))
	var n0 := L.get_child_count()
	L.many(st.commit(), L.wmat(Color(.16, .165, .17).lerp(c * .6, .25), 0, .7), xs)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	L.box(st, Vector3(0, 1.55, .1), Vector3(T, .16, .04))
	L.box(st, Vector3(0, .5, .1), Vector3(T, .05, .04))
	L.many(st.commit(), L.wmat(c, 0, 0, c, 4.0), xs, false)
	if not cells.is_empty():
		var top := BoxMesh.new()
		top.size = Vector3(T, .1, T * .62)
		L.many(top, L.wmat(Color(.2, .2, .21).lerp(c, .4), 0, .6), cells.map(func(q: Vector2i) -> Transform3D: return Transform3D(Basis(Vector3.UP, 0.0 if L.at(q.x, q.y + 1) or L.at(q.x, q.y - 1) else PI / 2), Vector3((q.x + .5) * T, 2.53, (q.y + .5) * T))))
	for q in L.get_children().slice(n0):
		L.remove_child(q)
		n.add_child(q)
	return n
## A door as he sees it: what he walks up to, and how it moves away. Returned with its moving halves in the note "halves".
static func gate(L: Level, cells: Array, c: Color, style: int) -> Node3D:
	if cells.is_empty() or style <= 0:
		return leaf(L, cells, c)
	var a: Vector2i = cells[0]
	var b: Vector2i = cells[0]
	for q: Vector2i in cells:
		a = a.min(q)
		b = b.max(q)
	var s := b - a + Vector2i.ONE
	if s.x > 1 and s.y > 1:
		return leaf(L, cells, c)
	var across := s.x > 1 or s.x == 1 and s.y == 1 and (L.at(a.x, a.y + 1) or L.at(a.x, a.y - 1)) # it runs from left to right
	var n := Node3D.new()
	L.add_child(n)
	n.position = v3(Vector2(a + b + Vector2i.ONE) * T / 2)
	n.rotation.y = 0.0 if across else PI / 2
	var w: float = maxi(s.x, s.y) * T
	var h := w / 2
	var halves := []
	var lit := glow(c, 3.0)
	for x: int in [-1, 1]:
		var k := Node3D.new()
		n.add_child(k)
		k.position.x = x * h / 2
		halves.append([k, x * h * .94])
		match style:
			1:
				Stage.B(k, "slate", Vector3(h - .02, 2.44, .2), Vector3(0, 1.23, 0))
				Stage.B(k, "titan", Vector3(h - .3, .5, .24), Vector3(0, 1.7, 0))
				Stage.B(k, "titan", Vector3(h - .3, .7, .24), Vector3(0, .62, 0))
				Stage.B(k, "hazard", Vector3(.09, 2.44, .23), Vector3(-x * (h / 2 - .06), 1.23, 0))
				Arms.part(k, Arms.block(h - .3, .06, .25), lit, Vector3(0, 1.2, 0))
			2:
				Stage.B(k, Stage.glass(Color(.7, .9, 1), .16), Vector3(h - .1, 2.3, .04), Vector3(0, 1.2, 0))
				for y in [.05, 2.38]:
					Stage.B(k, "titan", Vector3(h - .02, .1, .1), Vector3(0, y, 0))
				Stage.B(k, "titan", Vector3(.07, 2.4, .1), Vector3(-x * (h / 2 - .04), 1.2, 0))
				Stage.L(k, "satin", .02, Vector3(-x * (h / 2 - .16), .8, .09), Vector3(-x * (h / 2 - .16), 1.5, .09))
				Arms.part(k, Arms.block(h - .2, .04, .06), lit, Vector3(0, 1.75, 0))
			3:
				Stage.B(k, "park", Vector3(h - .02, 2.46, .5), Vector3(0, 1.24, 0))
				for y in [.45, 1.25, 2.05]:
					Stage.B(k, "slate", Vector3(h - .2, .34, .62), Vector3(0, y, 0))
				Stage.B(k, "hazard", Vector3(.2, 2.46, .56), Vector3(-x * (h / 2 - .11), 1.24, 0))
				for z in [-1, 1]:
					Arms.part(k, Arms.block(.3, .12, .04), lit, Vector3(-x * (h / 2 - .5), 1.65, z * .32))
					Stage.bolts(k, "satin", .04, [Vector3(x * h * .2, .45, z * .31), Vector3(x * h * .2, 1.25, z * .31), Vector3(x * h * .2, 2.05, z * .31)])
			4:
				for i in maxi(2, int(h / .17)):
					Stage.L(k, "satin", .022, Vector3(-h / 2 + .09 + i * .17, .03, 0), Vector3(-h / 2 + .09 + i * .17, 2.42, 0))
				for y in [.1, 1.25, 2.38]:
					Stage.B(k, "slate", Vector3(h - .02, .07, .07), Vector3(0, y, 0))
				Stage.B(k, "park", Vector3(.26, .36, .12), Vector3(-x * (h / 2 - .16), 1.1, 0)) if x > 0 else null
				Arms.part(k, Arms.block(.12, .05, .14), lit, Vector3(-x * (h / 2 - .16), 1.17, 0))
	for x in [-1, 1]:
		Stage.B(n, "slate", Vector3(.16, 2.5, .62), Vector3(x * (h + .02), 1.25, 0))
	Stage.B(n, "slate", Vector3(w, .12, .62), Vector3(0, 2.5, 0))
	for z in [-1, 1]:
		Arms.part(n, Arms.block(minf(1.0, w * .4), .07, .03), lit, Vector3(0, 2.5, z * .32))
	n.set_meta("halves", halves)
	return n
static func cells_of(r: Rect2i, L: Level) -> Array:
	var o := []
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if L.at(x, y):
				o.append(Vector2i(x, y))
	return o
## ---------- playing one ----------
var stack: Stack
func clear() -> void:
	on = false
	if stack:
		stack.clear()
	g.fx.one_page()
	if tale:
		tale.scan = {}
	for n in get_children():
		if n != stack:
			n.queue_free()
	for i: int in away:
		for n: Variant in away[i].nodes:
			if is_instance_valid(n):
				n.queue_free()
	away.clear()
	room = null
	tale = null
	tracks = {}
	wires = {}
	carry = {}
	checkpoint = {}
	secrets_all = 0
	secrets_got = 0
	told = ""
	lines = []
	blackout = 0
	gaze_t = 0
	lift = {}
	if g.get("console") and g.console and g.console.on:
		g.console.shut()
	doors.clear()
	zones.clear()
	pads.clear()
	plates.clear()
	cards.clear()
	got.clear()
	hidden.clear()
	rising.clear()
	bulbs.clear()
	won_ = false
	fresh_pad = true
func enter(m: Dictionary, at := Vector2.INF) -> void:
	g.mode = "made"
	g.surv = false
	g.loop = 0
	g.deep = 1
	g.wave = 0
	g.leg = 0
	g.fresh()
	g.clear_level()
	g.deeds.entered()
	data = mend(m.duplicate(true))
	Stack.line_up(data)
	orig = data.duplicate(true)
	onto = ""
	if at == Vector2.INF:
		swap(data, data.sf)
	rules = data.rules
	from = at
	on = true
	g.state = "play"
	g.exit_open = false
	g.level_kills = 0
	g.combo = 0
	g.clock = 0
	g.frenzy = 0
	g.get_tree().paused = false
	Engine.time_scale = 1
	g.horde.hard = rules.hard
	g.nests = 0
	g.night = false
	g.shift = 1e9
	g.sfx.enter(rules.tune)
	var pl: Player = g.player
	pl.p = v2(data.start) if at == Vector2.INF else at
	if float(data.face) >= 0:
		var u := deg_to_rad(float(data.face))
		pl.aim = Vector2(sin(u), cos(u))
		pl.target = pl.p + pl.aim * 6
		pl.yaw = u
		g.look = Vector2(u, 0)
	pl.v = Vector2()
	pl.push = Vector2()
	pl.fall = 0
	pl.hurt_t = 0
	pl.relic_cd = 0
	g.want_dash = false
	g.need = 0
	g.found = 0
	told = rules.told
	for i in data.floors.size():
		for t: Dictionary in things_on(data, i):
			g.need += int(t.k == "find" or t.get("w", "") == "find" and t.k in ["locker_", "sbox"])
			secrets_all += int(t.k == "secret" and not t.get("quiet", false))
	if rules.kit == 4: # with what he was born with
		pl.own = {}
		pl.nades = 0
	for id: String in KITS[rules.kit][1]:
		pl.give(id, KITS[rules.kit][1][id])
	if rules.kit == 3:
		for w: Dictionary in Arms.LIST:
			if w.group < 4:
				pl.give(w.id, 9999)
	if rules.kit in [2, 3]:
		pl.armour = 100
	if rules.kit in [1, 2, 3]:
		pl.select(clampi(Arms.LIST.find(Arms.find(["nine", "shotgun", "carbine", "carbine"][rules.kit])), 0, 99))
	if stack == null:
		stack = Stack.new()
		stack.g = g
		stack.m = self
		add_child(stack)
	g.fx.turn_to(int(data.at))
	raise()
	stack.build()
	pl.p = g.level.slide(pl.p, .5)
	pl.sink = g.level.low(pl.p)
	g.focus = v3(pl.p)
	tale.safe = pl.p
	left = rules.secs
	tick = 0
	stray = 4.0
	track = PackedVector2Array([pl.p])
	tracks = {data.at: track}
	hurts.clear()
	last_hp = pl.hp
	hurt_sum = 0
	got.clear()
	g.ui.l.sector.text = data.name if data.name != "" else "Untitled"
	g.ui.show_only(g.ui.hud)
	g.ui.say(g.ui.l.sector.text, 2.6)
	Sfx.play("round", -8)
	if rules.intro != "":
		speak(rules.intro, 2.8)
## Builds the floor that lies open.
func raise() -> void:
	var i: int = data.theme
	g.idx = i
	g.story.up = false
	var L := Level.new()
	g.level = L
	L.plan = data
	g.add_child(L)
	L.build(theme_of(data), false, data.seed, g.fx.vp.get_texture())
	g.air(L.airy())
	g.fx.reset(L)
	L.last_cell = -1
	L.power = rules.power
	if L.airy() or g.story.drops_:
		if g.story.drops_ == null:
			g.story.open_air()
		Skies.fall(g)
	room = Node3D.new()
	add_child(room)
	tale = Tale.new()
	tale.g = g
	tale.gad.g = g
	tale.gad.tale = tale
	tale.m = self
	add_child(tale)
	for t: Dictionary in data.things:
		if t.k == "zone":
			zones.append({r = field(rect(t)), q = rect(t), t = t, state = 0, wave = 0, live = [], wait = 0.0})
	for t: Dictionary in data.things:
		if t.k == "door":
			place(t, L)
	for t: Dictionary in data.things:
		if t.k != "door":
			place(t, L)
	for q: Dictionary in doors:
		for c: Vector2i in q.cells:
			L.open[c.x + c.y * N] = 0
			L.what[c.x + c.y * N] = 0
	if not doors.is_empty():
		L.remake()
	g.mood()
	tale.begin(L)
	if g.exit_open:
		L.unlock()
## ---------- from floor to floor ----------
func stash(walking := false) -> void:
	g.level.nav.stop()
	var nodes := [g.level, room, tale]
	nodes.append_array(g.props.map(func(a: Array) -> Node: return a[3]))
	nodes.append_array(g.drops.map(func(a: Array) -> Node: return a[2]))
	nodes.append_array(g.finds.map(func(a: Array) -> Node: return a[1]))
	for t: Dictionary in g.items.turrets:
		if g.player.kits.has(t.id) and t.life < 1e6:
			g.player.kits[t.id] += 1 # he takes them along
	g.items.reset()
	for b: Array in g.bombs:
		b[5].queue_free()
	g.bombs.clear()
	for n: Node3D in nodes:
		n.visible = false
	for o: Horde.Mon in g.horde.mons:
		g.horde.unmark(o)
	away[int(data.at)] = {nodes = nodes, L = g.level, room = room, tale = tale, doors = doors, zones = zones, pads = pads, plates = plates, cards = cards, hidden = hidden, rising = rising.map(func(q: Array) -> Array: return [q[0] - g.clock] + q.slice(1)), bulbs = bulbs, mons = g.horde.mons.duplicate(), dead = g.horde.dead.duplicate(), props = g.props.duplicate(), hash = g.prop_hash.duplicate(), drops = g.drops.duplicate(), finds = g.finds.duplicate(), fires = g.bosses.fires.duplicate()}
	if stack.on:
		Stack.rest(away[int(data.at)], true)
	doors = []
	zones = []
	pads = []
	plates = []
	cards = []
	hidden = []
	rising = []
	bulbs = []
	g.horde.clear()
	g.props.clear()
	g.prop_hash.clear()
	g.drops.clear()
	g.finds.clear()
	g.bosses.fires.clear()
## Lives on that floor from now on: the way he left it, or built if he has never been there.
func open_floor(to: int) -> void:
	swap(data, to)
	g.fx.turn_to(to)
	rules = data.rules
	if away.has(to):
		var a: Dictionary = away[to]
		away.erase(to)
		for n: Variant in a.nodes:
			if is_instance_valid(n):
				n.visible = true
		if stack.on:
			Stack.put(a, 0.0)
			Stack.rest(a, false)
		g.level = a.L
		room = a.room
		tale = a.tale
		doors = a.doors
		zones = a.zones
		pads = a.pads
		plates = a.plates
		cards = a.cards
		hidden = a.hidden
		bulbs = a.bulbs
		rising = a.rising.map(func(q: Array) -> Array: return [q[0] + g.clock] + q.slice(1))
		g.horde.mons.assign(a.mons)
		for o: Horde.Mon in g.horde.mons:
			if o.ally:
				g.horde.befriend(o)
		g.horde.dead.assign(a.dead)
		g.props.assign(a.props)
		g.prop_hash = a.hash
		g.drops.assign(a.drops)
		g.finds.assign(a.finds)
		g.bosses.fires = a.fires
		g.idx = data.theme
		g.air(g.level.airy())
		g.fx.level = g.level
		g.level.last_cell = -1
		g.level.nav.at = -1
		g.level.nav.dirty = true
		g.mood()
		if g.exit_open:
			g.level.unlock()
		for o: Horde.Mon in g.horde.mons:
			if BOSSES.has(o.kind) and not o.dead and not o.ally:
				g.boss = o
	else:
		raise()
## He came up or down the stairs and is on another floor, without having noticed.
func arrived(was: int) -> void:
	var pl: Player = g.player
	was_dark = -1
	g.clutter = -1
	tale.safe = pl.p
	var at := int(data.at)
	if not tracks.has(at):
		tracks[at] = PackedVector2Array()
	track = tracks[at]
	track.append(pl.p)
	for n: int in wires:
		if int(wires[n]) > int(tale.heard.get(n, 0)):
			tale.hear(n)
	if at != was:
		g.ui.say(floor_name(data, at), 1.6)
	check()
func go(to: int, at: Vector2) -> void:
	stack.trip = {}
	var pl: Player = g.player
	var kin: Array = tale.folk.filter(func(q: Dictionary) -> bool: return q.role == 1 and not q.has("mon") and q.hp > 0 and q.p.distance_to(pl.p) < 9)
	for q: Dictionary in kin:
		tale.folk.erase(q)
	var after: Array = g.horde.mons.filter(func(o: Horde.Mon) -> bool: return not o.dead and o.ally and o.kind != "nest" and o.p.distance_to(pl.p) < 10 or o.kind != "man" and not o.ally and o.sees and o.nap <= 0 and o.k.mass < 5 and o.state == "walk" and o.b.is_empty() and o.p.distance_to(pl.p) < 6).slice(0, 8)
	for o: Horde.Mon in after:
		g.horde.mons.erase(o)
	stash()
	open_floor(to)
	stack.settle()
	stack.show_()
	was_dark = -1
	g.clutter = -1
	pl.p = g.level.slide(at, .5)
	pl.v = Vector2()
	pl.push = Vector2()
	pl.sink = g.level.low(pl.p)
	g.focus = v3(pl.p)
	g.ui.wipe()
	tale.safe = pl.p
	if not tracks.has(to):
		tracks[to] = PackedVector2Array()
	track = tracks[to]
	track.append(pl.p)
	tracks[to] = track
	fresh_pad = false
	for q: Dictionary in kin:
		q.p = g.level.slide(pl.p + Vector2(randfn(0, 1), randfn(0, 1)), .4)
		q.home = q.p
		tale.folk.append(q)
		for n: Node in [q.kit, q.gun]:
			if n and is_instance_valid(n):
				n.reparent(room)
	for i in after.size():
		if after[i].ally:
			after[i].p = g.level.slide(pl.p + Vector2.from_angle(i * 2.4) * 1.6, .5)
			after[i].low = g.level.low(after[i].p)
			g.horde.mons.append(after[i])
		else:
			rising.append([g.clock + 1.3 + i * .5, after[i].kind, at, null, null])
	for n: int in wires:
		if int(wires[n]) > int(tale.heard.get(n, 0)):
			tale.hear(n)
	g.ui.say(floor_name(data, to), 1.8)
	check()
## The far end of a flight of stairs: its other half if there is one, or the same place a floor away.
func landing(to: int, t: Dictionary) -> Vector2:
	if t.k in ["stairup", "stairdown"]: # where he steps off
		var e := Stack.snap(v2(t.p), int(t.get("r", 0)))
		return e.o + e.s * (1.0 if t.k == "stairup" else -1.0) + e.f * 4.0
	return land(data, to, t)
static func land(data: Dictionary, to: int, t: Dictionary) -> Vector2:
	var want: String = {stairup = "stairdown", stairdown = "stairup", ladderup = "ladderdown", ladderdown = "ladderup", liftcab = "liftcab"}.get(t.k, "")
	var best := v2(t.p)
	if t.k in ["stairup", "stairdown"]:
		var e := Stack.snap(best, int(t.get("r", 0)))
		best = e.o + e.s * (1.0 if t.k == "stairup" else -1.0) + e.f * 4.0
		want = "none"
	var bl := 1e9
	for q: Dictionary in things_on(data, to):
		if q.k == want:
			var l := v2(q.p).distance_to(v2(t.p))
			if l < bl:
				bl = l
				best = v2(q.p) + Tale.facing(q) * 1.9
	var s := tiles_on(data, to)
	var at := Vector2i(best / T)
	var bd := 1e9
	var o := best # the nearest floor to stand on
	if at.x < 0 or at.y < 0 or at.x >= N or at.y >= N or CODE[s[at.x + at.y * N]][0] == 0:
		for y in N:
			for x in N:
				if CODE[s[x + y * N]][0] == 1:
					var p := Vector2(x + .5, y + .5) * T
					if p.distance_to(best) < bd:
						bd = p.distance_to(best)
						o = p
	return o
func held() -> bool:
	if g.boss == null:
		return false
	if g.boss.never: # he may walk away from it
		g.boss = null
		return false
	Sfx.play("nope", -6)
	g.ui.say("Not while that is alive", 1.6)
	return true
func travel(up: int, t: Dictionary) -> void:
	var to := int(data.at) + up
	if to < 0 or to >= data.floors.size():
		Sfx.play("nope", -6)
		g.ui.say("It leads nowhere", 1.6)
		return
	if held():
		return
	Sfx.play("step", 0, .8)
	if not stack.depart(t, to):
		go(to, landing(to, t))
func stops() -> Array:
	var o := range(data.floors.size())
	return o.filter(func(i: int) -> bool: return things_on(data, i).any(func(t: Dictionary) -> bool: return t.k == "liftcab"))
func lift_words() -> String:
	return "To " + floor_name(data, lift.to) + "... press again for another" if not lift.is_empty() else "Call the lift"
func call_lift(t: Dictionary) -> void:
	var s := stops()
	if s.size() < 2:
		Sfx.play("nope", -6)
		g.ui.say("It has nowhere to go", 1.6)
		return
	if held():
		return
	var i: int = lift.to if not lift.is_empty() else data.at
	i = s[(s.find(i) + 1) % s.size()]
	if i == int(data.at):
		i = s[(s.find(i) + 1) % s.size()]
	lift = {to = i, t = 1.6, it = t}
	g.items.snd("bell", g.player.p, -4)
func hollow(f: Callable) -> int:
	var n := 0
	for i in data.floors.size():
		if i != int(data.at):
			n += f.call(away.get(i), things_on(data, i))
	return n
## ---------- signals and speech ----------
func wire(n: int) -> void:
	if n > 0:
		wires[n] = int(wires.get(n, 0)) + 1
		tale.hear(n)
func speak(s: String, wait := 0.0) -> void:
	if wait > 0 and lines.is_empty():
		line_t = wait
	for l: String in s.replace("|", "\n").split("\n", false):
		lines.append(l.strip_edges())
func fetched(m: Horde.Mon) -> void:
	m.lookout = false
	g.ui.herald("It called the others", "They are coming")
	Sfx.play("roar", 2, 1.5)
	g.shake(.5)
	for i in 11:
		rising.append([g.clock + 1.0 + i * .25, ["gnawer", "gnawer", "husk", "skitter"][i % 4], spot(8, 22), null, null, 0])
func failed(why: String) -> void:
	g.lost = why
	checkpoint = {}
	over(false)
## Everything on this floor worth looking for: [name, place, room].
func known() -> Array:
	var o := []
	var add := func(n: String, p: Vector2) -> void: o.append([n, p, where(p)])
	for a: Array in g.drops:
		var k: String = a[0]
		if k != "cash":
			add.call({med = "Med kit", ammo = "Ammo", plate = "Armour", nade = "Grenades", hot = "Hot rounds", tin = "Red tin", duck = "Something golden"}.get(k, Arms.find(k.substr(2)).name if k.contains("_") else k), a[1])
	for q: Dictionary in cards:
		add.call("%s card" % String(q.c).capitalize(), q.p)
	for a: Array in g.finds:
		add.call("Part", a[0])
	for q: Dictionary in tale.loose:
		add.call(Stage.info(q.t.k)[0], q.p)
	for u: Dictionary in tale.uses:
		if u.t.k in ["locker_", "sbox"] and not u.t.get("done", false):
			var w: String = u.t.get("w", "ammo")
			if w.begins_with("card_"):
				add.call("%s card" % w.substr(5).capitalize(), v2(u.t.p))
			elif w == "find":
				add.call("Part", v2(u.t.p))
	return o
## The name of the zone a place is in, or roughly where that is.
func where(p: Vector2) -> String:
	for t: Dictionary in data.things:
		if t.k == "zone" and String(t.get("name", "")) != "" and field(rect(t)).has_point(p):
			return t.name
	return ["the north", "the middle", "the south"][clampi(int(p.y / 26.7), 0, 2)] + ["-west", "", "-east"][clampi(int(p.x / 26.7), 0, 2)] if int(p.y / 26.7) != 1 else ["the west", "the middle", "the east"][clampi(int(p.x / 26.7), 0, 2)]
func zone_at(p: Vector2) -> Variant:
	for z: Dictionary in zones:
		if z.r.has_point(p):
			return z
	return null
func place(t: Dictionary, L: Level) -> void:
	var p := v2(t.p)
	if BOSSES.has(t.k) and not t.get("turned", false):
		hidden.append([t, zone_at(p)])
		return
	if tale.place(t, L):
		return
	if t.k == "nest":
		var it: Horde.Mon = g.horde.add("nest", L.slide(p, 1.2))
		it.never = t.get("never", false)
		suit(it, t)
		g.nests += int(not spared(t))
		if t.get("turned", false):
			g.horde.befriend(it)
		return
	if Horde.KIND.has(t.k):
		if int(t.get("wake", 0)) == 2 or int(t.get("on", 0)) > 0:
			hidden.append([t, zone_at(p)])
		else:
			spawn(t, false)
		return
	if t.k.begins_with("w_"):
		g.drop(t.k, p, int(Arms.find(t.k.substr(2)).get("ammo", 0)) if int(t.get("n", 0)) <= 0 else int(t.n))
		still(p, t)
		return
	if t.k.begins_with("t_") or t.k in ["cash", "med", "plate", "ammo", "nade", "duck", "tin", "hot"]:
		g.drop(t.k, p, int(t.get("n", {cash = 100, med = 30, plate = 35}.get(t.k, 1))))
		still(p, t)
		return
	match t.k:
		"door":
			var r := rect(t)
			var cells := cells_of(r, L)
			doors.append({cells = cells, c = t.get("c", "red"), n = gate(L, cells, COLS[t.get("c", "red")], int(t.get("style", 0))), open = false, t = t, how = t.get("how", "card"), mid = field(r).get_center(), idle = 0.0})
			return
		"zone", "car":
			return
		"body":
			g.horde.dead.append(body(t, g))
			return
		"find":
			var n := things_look(t, g)
			g.add_child(n)
			n.position.y -= L.low(p)
			g.finds.append([p, n])
			return
		"card", "portal", "switch", "light", "text", "fire", "blood":
			var n := things_look(t, g)
			room.add_child(n)
			match t.k:
				"card":
					cards.append({p = p, c = t.get("c", "red"), n = n})
				"portal":
					pads.append({p = p, c = t.get("c", "blue"), t = t, on = not t.get("off", false)})
				"switch":
					plates.append({p = p, c = t.get("c", "red"), n = n, done = false, t = t})
				"light":
					bulbs.append([n.get_node("L"), t.get("e", 3.0), int(t.get("f", 0)), randf() * 9, t, not t.get("off", false)])
				"fire":
					g.bosses.fires.append([p, .95 * t.get("s", 1.0), 1e9, minf(9999, Tale.harm(t)) if not t.get("fake", false) and float(t.get("hi", 0)) < 1.5 else 0.0])
			return
	if g.meshes.has(t.k):
		stand(t, {barrel = 25.0, crate = 45.0, coolant = 60.0}.get(t.k, 40.0), .5)
## Something solid, or only the look of it if he is to walk through or under it. Gives back what the game keeps of it, or nothing.
func stand(t: Dictionary, hp: float, wide: float, must := false) -> Array:
	var p := v2(t.p)
	var a: Array = []
	if must or not airy(t):
		a = g.prop(t.k, p, 1e9 if t.get("hard", false) or hp <= 0 else float(t.hp) if float(t.get("hp", 0)) > 0 else hp, deg_to_rad(t.get("r", 0)), wide * clampf(float(t.get("big", 1)), .1, 4))
	if a.is_empty():
		var n: Node3D = g.meshes[t.k].duplicate()
		room.add_child(n)
		n.position = v3(p, 0.0 if t.k == "float" else -g.level.low(p))
		n.rotation.y = deg_to_rad(t.get("r", 0))
		pose(n, t)
		last_ = n
		return []
	pose(a[3], t)
	last_ = a[3]
	return a
var last_: Node3D
static func airy(t: Dictionary) -> bool:
	return t.get("soft", false) or float(t.get("hi", 0)) > 1.9 or float(t.get("hi", 0)) < -1.5
## Pickups are put down exactly where they were drawn.
func still(p: Vector2, t := {}) -> void:
	var a: Array = g.drops[-1]
	a[1] = p
	a[2].position = v3(p, .1)
	pose(a[2], t)
	a[2].set_meta("hi", float(t.get("hi", 0)))
	if int(t.get("n", 0)) > 0:
		a[2].set_meta("n", int(t.n))
func spawn(t: Dictionary, rise: bool) -> Array:
	var o := []
	var n := clampi(int(t.get("n", 1)), 1, 30)
	for k in n:
		var p := v2(t.p)
		if k > 0:
			p = g.level.slide(p + Vector2.from_angle(k * 2.4) * .75 * sqrt(k) * (1.0 + Horde.KIND[t.k].r), Horde.KIND[t.k].r)
		if g.level.solid(p.x, p.y):
			p = v2(t.p)
		var m: Horde.Mon = g.horde.add(t.k, p, rise)
		m.never = t.get("never", false)
		suit(m, t)
		if t.get("turned", false):
			g.horde.befriend(m)
			o.append(m)
			continue
		if k == 0 and t.has("r"):
			m.yaw = deg_to_rad(t.r)
		if int(t.get("wake", 0)) in [3, 4] and k == 0 and rise:
			m.mad = true
		if int(t.get("wake", 0)) == 0 and not rise:
			m.nap = t.get("s", 10.0)
			m.heard = m.p
		elif int(t.get("wake", 0)) in [3, 4]:
			m.nap = .5 if int(t.wake) == 3 else t.get("s", 12.0)
			m.heard = m.p
			m.deep = int(t.wake) == 3
			m.lookout = int(t.wake) == 4
		else:
			m.mad = m.kind in ["clerk", "stocker"]
		o.append(m)
	return o
func call_boss(t: Dictionary) -> Horde.Mon:
	var m: Horde.Mon = g.bosses.call_up(t.k, v2(t.p))
	m.never = t.get("never", false)
	m.top *= float(t.get("tough", 1))
	m.hp = m.top
	if t.k == "voice":
		g.bosses.disguise(m)
	return m
## Somewhere on the floor that can be walked to, out of his way.
func spot(near := 11.0, far := 30.0) -> Vector2:
	var L: Level = g.level
	L.flow(g.player.p)
	var best: Vector2 = g.player.p
	for k in 80:
		var x := randi_range(1, N - 2)
		var y := randi_range(1, N - 2)
		if not L.at(x, y) or L.dist[x * 2 + y * 2 * 80] > 900:
			continue
		var p := Vector2(x + .5, y + .5) * T
		var l: float = p.distance_to(g.player.p)
		if l > near and l < far and (k > 40 or not L.sees(p, g.player.p)):
			return p
		if l > best.distance_to(g.player.p) and l < far:
			best = p
	return best
func open_one(q: Dictionary, quiet := false) -> bool:
	if q.open:
		return false
	q.open = true
	q.idle = 0.0
	for k: Vector2i in q.cells:
		g.level.open[k.x + k.y * N] = 1
	slide_(q, 1.0)
	if not quiet:
		Sfx.hit("open", q.mid, 2, .8 if int(q.t.get("style", 0)) != 2 else 1.4)
	g.level.remake()
	g.clutter = -1
	return true
func close_one(q: Dictionary) -> void:
	if not q.open:
		return
	q.open = false
	q.idle = 0.0
	for k: Vector2i in q.cells:
		g.level.open[k.x + k.y * N] = 0
	for m: Horde.Mon in g.horde.mons:
		if q.cells.has(Vector2i(m.p / T)) and not m.dead:
			g.horde.hurt(m, 9999 if m.k.mass < 20 else 200, Vector3(0, .5, 0), v3(m.p, 1), "slam")
	slide_(q, 0.0)
	Sfx.hit("open", q.mid, 0, .65)
	g.level.remake()
	g.clutter = -1
func slide_(q: Dictionary, k: float) -> void:
	if q.has("tw") and q.tw:
		q.tw.kill()
	var tw: Tween = q.n.create_tween()
	q.tw = tw
	if not q.n.has_meta("halves"):
		tw.tween_property(q.n, "position:y", -2.75 * k, .8).set_trans(Tween.TRANS_SINE)
		return
	tw.set_parallel(true)
	for h: Array in q.n.get_meta("halves"):
		var x0: float = h[0].get_meta("x") if h[0].has_meta("x") else h[0].position.x
		h[0].set_meta("x", x0)
		tw.tween_property(h[0], "position:x", x0 + h[1] * k, .55 if int(q.t.get("style", 0)) != 3 else 1.5).set_trans(Tween.TRANS_SINE)
func open_doors(c: String, why := "") -> void:
	var some := false
	for q: Dictionary in doors:
		if q.c == c and q.how in ["card", "wire"]:
			some = open_one(q) or some
	if some and why != "":
		g.ui.say(why, 1.8)
func inside(q: Dictionary, p: Vector2, r: float) -> bool:
	return q.cells.any(func(c: Vector2i) -> bool: return Rect2(Vector2(c) * T, Vector2(T, T)).grow(r).has_point(p))
## Doors that shut again: once nobody of ours stands in them.
func run_doors(d: float) -> void:
	var p: Vector2 = g.player.p
	for q: Dictionary in doors:
		if not q.open:
			if q.how == "card" and got.has(q.c) or q.how == "near":
				if inside(q, p, 1.6):
					if q.t.get("back", false):
						open_one(q)
					elif q.how == "card":
						open_doors(q.c, "Something opened")
					else:
						open_one(q)
		elif q.t.get("back", false):
			q.idle = 0.0 if inside(q, p, 1.5) or tale.folk.any(func(f: Dictionary) -> bool: return f.hp > 0 and inside(q, f.p, .8)) else q.idle + d
			if q.idle > 1.4:
				close_one(q)
func come(h: Array) -> void:
	hidden.erase(h)
	if BOSSES.has(h[0].k):
		call_boss(h[0])
	else:
		spawn(h[0], true)
func fire(z: Dictionary) -> void:
	z.state = 1
	z.wave = 0
	z.wait = 0.0
	var t: Dictionary = z.t
	if String(t.get("say", "")) != "":
		g.ui.say(t.say, 3.0)
	if t.get("lock", false) and g.level.closed.is_empty():
		g.level.shut(g.level.ring_in(z.q))
		g.clutter = -1
		z.shut = true
		Sfx.play("open", 2, .6)
	for h: Array in hidden.duplicate():
		if h[1] == null or not is_same(h[1], z):
			continue
		if BOSSES.has(h[0].k) and g.boss != null:
			continue # one at a time
		hidden.erase(h)
		if BOSSES.has(h[0].k):
			z.live.append(call_boss(h[0]))
		else:
			rising.append([g.clock + randf() * .5, "", Vector2(), z, h[0]])
	if int(t.get("waves", 0)) > 0 or not z.live.is_empty() or not rising.is_empty():
		Sfx.play("squeal", -5, .6)
		Sfx.play("alarm", -20, .8, 6)
func wave(z: Dictionary) -> void:
	z.wave += 1
	var cells := cells_of(z.q, g.level)
	if cells.is_empty():
		return
	var k := 0
	for q: Array in z.t.get("mobs", []):
		for i in int(q[1]):
			if not Horde.KIND.has(q[0]):
				continue
			var p := Vector2()
			for w in 14:
				p = (Vector2(cells.pick_random()) + Vector2(randf_range(.3, .7), randf_range(.3, .7))) * T
				if p.distance_to(g.player.p) > 3.5:
					break
			rising.append([g.clock + .15 + k * .12, q[0], p, z, null, int(z.t.get("from", 0))])
			k += 1
func run_zones(d: float) -> void:
	var pl: Player = g.player
	for z: Dictionary in zones:
		if z.state == 0 and z.r.grow(-.65 if z.t.get("lock", false) else 0.0).has_point(pl.p):
			fire(z)
		if z.state != 1:
			continue
		z.live = z.live.filter(func(m: Horde.Mon) -> bool: return not m.dead and not m.never and not m.ally)
		var busy := rising.any(func(q: Array) -> bool: return is_same(q[3], z))
		if busy or not z.live.is_empty():
			z.wait = .8
			continue
		z.wait -= d
		if z.wait > 0:
			continue
		if z.wave < int(z.t.get("waves", 0)) and not z.t.get("mobs", []).is_empty():
			wave(z)
			z.wait = .8
			continue
		z.state = 2
		if z.has("shut"):
			g.level.unshut()
			g.clutter = -1
			z.erase("shut")
		if z.t.get("opens", "") != "":
			open_doors(z.t.opens, "Something opened")
		tale.send(z.t)
const SPEED := [0.0, .25, 1.0, 4.0] # hours that go by in a minute
var due_ := 0.0
## The day goes by, if the map wants it to.
func hours(d: float) -> void:
	var k := int(data.get("days", 0))
	if k == 0 or float(data.get("hour", -1)) < 0: return
	data.hour = fmod(float(data.hour) + d / 60 * SPEED[k], 24.0)
	due_ -= d
	if due_ < 0 and stack.air_to.is_empty():
		due_ = .2
		g.level.plan.hour = data.hour
		g.mood()
func run(d: float) -> void:
	var pl: Player = g.player
	var L: Level = g.level
	if L.airy():
		g.story.weather(d)
		hours(d)
	for b: Array in bulbs:
		b[0].light_energy = float(b[5]) * float(blackout != 1) * b[1] * (1.0 if b[2] == 0 else (1.0 if sin(g.clock * 23 + b[3]) * sin(g.clock * 7.3 + b[3] * 2) > -.25 else .15) if b[2] == 1 else .25 + .75 * absf(sin(g.clock * 1.6 + b[3])))
	if pl.hp < last_hp - .5:
		hurts.append([pl.p, last_hp - pl.hp, int(data.at)])
		hurt_sum += last_hp - pl.hp
	last_hp = pl.hp
	for q: Array in rising.duplicate():
		if g.clock < q[0] or g.horde.mons.size() > g.max_alive:
			continue
		var by: Dictionary = tale.mouth_for(q[1], int(q[5])) if q[4] == null and q.size() > 5 else {}
		if by.has("wait") and not by.has("t"): # a way in has a clock of its own by that name
			continue # somebody is still in the way
		rising.erase(q)
		if q[4] != null:
			q[3].live.append_array(spawn(q[4], true))
		else:
			var m: Horde.Mon = g.horde.add(q[1], q[2]) if by.is_empty() else tale.come_out(by, q[1])
			m.mad = true
			if q[3] != null:
				q[3].live.append(m)
	run_zones(d)
	run_doors(d)
	stack.run(d)
	L = g.level
	tale.run(d)
	if not on:
		return
	line_t -= d
	if line_t <= 0 and not lines.is_empty():
		var l: String = lines.pop_front()
		line_t = 1.5 + l.length() * .062
		g.ui.say(l, line_t)
		Sfx.play("it_static", -22, 1.4)
	if blackout != was_dark:
		was_dark = blackout
		for l: OmniLight3D in L.find_children("*", "OmniLight3D", true, false):
			if l.is_in_group("lamps"):
				l.visible = blackout == 0
				l.set_meta("bad", l.get_meta("bad") if l.has_meta("bad") else false)
	if gaze_t > 0:
		gaze_t -= d
	if not lift.is_empty():
		lift.t -= d
		if lift.t <= 0:
			var to: int = lift.to
			var it: Dictionary = lift.it
			lift = {}
			if pl.p.distance_to(v2(it.p)) < 4.5:
				if not stack.depart(it, to):
					go(to, landing(to, it))
				return
	for t: Dictionary in data.things:
		if t.k == "shaft" and pl.air <= 0 and pl.dash <= 0 and pl.p.distance_to(v2(t.p)) < .8 and pl.hp > 0 and not stack.riding():
			if int(data.at) == 0 or held():
				continue
			var to := int(data.at) - 1
			var at := landing(to, t)
			Sfx.play("dash", 0, .5)
			if stack.depart(t, to):
				return
			go(to, at)
			pl.hurt(12, pl.p, true)
			g.shake(.6)
			Sfx.play("thud", 0, .6)
			return
	for h: Array in hidden.duplicate():
		if int(h[0].get("on", 0)) > 0:
			continue
		if h[1] != null and h[1].state == 0 or BOSSES.has(h[0].k) and g.boss != null:
			continue
		if h[1] == null and pl.p.distance_to(v2(h[0].p)) > (13.0 if BOSSES.has(h[0].k) else 9.0):
			continue
		hidden.erase(h)
		if BOSSES.has(h[0].k):
			call_boss(h[0])
		else:
			spawn(h[0], true)
	for q: Dictionary in cards.duplicate():
		q.n.rotation.y += d * 1.8
		q.n.position.y = .1 * sin(g.clock * 2.4)
		if q.p.distance_to(pl.p) < 1.2:
			got[q.c] = true
			cards.erase(q)
			q.n.queue_free()
			g.items.snd("got", pl.p, -3)
			g.ui.say("The %s card" % q.c, 1.8)
	for q: Dictionary in plates:
		if not q.done and q.p.distance_to(pl.p) < .75 and pl.air <= 0:
			q.done = true
			q.n.get_node("Pad").position.y = -.05
			Sfx.hit("open", q.p, -4, 1.5)
			open_doors(q.c, "Something opened")
			tale.send(q.t)
	var here: Variant = null
	for q: Dictionary in pads:
		if q.on and q.p.distance_to(pl.p) < .8:
			here = q
	if here == null:
		fresh_pad = true
	elif fresh_pad:
		var kin := []
		for i in data.floors.size():
			for t: Dictionary in things_on(data, i):
				if t.k == "portal" and t.get("c", "blue") == here.c:
					kin.append([i, v2(t.p)])
		if kin.size() > 1:
			var k := 0
			for i in kin.size():
				if kin[i][0] == int(data.at) and kin[i][1].distance_to(here.p) < .1:
					k = i
			var to: Array = kin[(k + 1) % kin.size()]
			g.fx.flash(v3(pl.p, 1), COLS[here.c], 5, .2, 7)
			fresh_pad = false
			if to[0] != int(data.at):
				if held():
					return
			if to[0] != int(data.at):
				go(to[0], to[1])
			else:
				pl.p = to[1]
				pl.push = Vector2()
				g.focus = v3(pl.p)
			g.fx.flash(v3(pl.p, 1), COLS[here.c], 5, .3, 7)
			g.items.snd("got", pl.p, -2, .6)
			if to[0] != int(data.at):
				return
			L = g.level
	for a: Array in g.finds.duplicate():
		a[1].rotation.y += d
		if a[0].distance_to(pl.p) < 1.5:
			g.finds.erase(a)
			a[1].queue_free()
			g.found += 1
			g.items.snd("got", pl.p, -3)
			L.built(g.found / float(g.need))
			g.ui.say("%d of %d" % [g.found, g.need], 1.6)
	if FLOW[rules.flow] > 0:
		stray -= d
		if stray <= 0:
			stray = FLOW[rules.flow] * randf_range(.7, 1.3)
			if g.horde.mons.size() < 60:
				if tale.mouths.is_empty():
					g.horde.add(g.brood(), spot()).mad = true
				else:
					var by: Dictionary = tale.mouth_for("", 0)
					if by.has("t"):
						tale.come_out(by, g.brood()).mad = true
	if left > 0:
		left -= d
	tick -= d
	if tick <= 0:
		tick = .25
		check()
		if track[-1].distance_to(pl.p) > .4:
			track.append(pl.p)
			tracks[int(data.at)] = track
var was_dark := 0
func waiting(list: Array) -> int:
	var n := 0
	for z: Dictionary in list:
		if z.state < 2:
			for q: Array in z.t.get("mobs", []):
				n += int(q[1]) * (int(z.t.get("waves", 0)) - int(z.wave))
	return n
func remaining() -> int:
	var n := 0
	for h: Array in hidden:
		if spared(h[0]):
			continue
		n += int(h[0].get("n", 1)) if not BOSSES.has(h[0].k) else 1
	n += waiting(zones)
	n += hollow(func(a: Variant, L: Array) -> int:
		if a != null:
			return waiting(a.zones) + a.rising.size() + a.mons.filter(func(o: Horde.Mon) -> bool: return not o.dead and not o.never and not o.ally and o.kind != "part").size() + a.hidden.reduce(func(s: int, h: Array) -> int: return s + (0 if spared(h[0]) else 1 if BOSSES.has(h[0].k) else int(h[0].get("n", 1))), 0)
		var k := 0
		for t: Dictionary in L:
			if Horde.KIND.has(t.k) and not spared(t):
				k += int(t.get("n", 1))
			elif t.k == "person" and t.get("turned", false) and not t.get("never", false):
				k += 1
			elif t.k == "zone":
				for q: Array in t.get("mobs", []):
					k += int(q[1]) * int(t.get("waves", 0))
		return k)
	return n + rising.size() + g.horde.mons.filter(func(m: Horde.Mon) -> bool: return m.kind != "part" and not m.dead and not m.never and not m.ally).size()
func bosses_left() -> int:
	return hidden.filter(func(h: Array) -> bool: return BOSSES.has(h[0].k) and not spared(h[0])).size() + int(g.boss != null and not g.boss.never) + hollow(func(a: Variant, L: Array) -> int: return L.filter(func(t: Dictionary) -> bool: return BOSSES.has(t.k) and not spared(t)).size() if a == null else a.mons.filter(func(o: Horde.Mon) -> bool: return BOSSES.has(o.kind) and not o.dead and not o.never and not o.ally).size() + a.hidden.filter(func(h: Array) -> bool: return BOSSES.has(h[0].k) and not spared(h[0])).size())
func nests_away() -> int:
	return hollow(func(a: Variant, L: Array) -> int: return L.filter(func(t: Dictionary) -> bool: return t.k == "nest" and not spared(t)).size() if a == null else 0)
## Heavy things that have to come along: how many are not at the way out yet.
func cargo_left() -> int:
	var n := 0
	var e := v2(data.exit) if data.exit != null and int(data.at) == int(data.ef) else Vector2(-99, -99)
	if not carry.is_empty() and carry.t.k in ["cargo", "cryo"] and g.player.p.distance_to(e) > 4:
		n += 1
	for q: Dictionary in tale.loose:
		if q.t.k in ["cargo", "cryo"] and q.p.distance_to(e) > 4:
			n += 1
	return n + hollow(func(a: Variant, L: Array) -> int: return L.filter(func(t: Dictionary) -> bool: return t.k in ["cargo", "cryo"]).size() if a == null else a.tale.loose.filter(func(q: Dictionary) -> bool: return q.t.k in ["cargo", "cryo"]).size())
func done() -> bool:
	match rules.goal:
		"none":
			return false
		"reach":
			return true
		"nests":
			return g.nests + nests_away() <= 0
		"cargo":
			return cargo_left() == 0
		"kill":
			return remaining() == 0
		"boss":
			return bosses_left() == 0
		"finds":
			return g.found >= g.need
		"hold":
			return left <= 0
	return g.nests + nests_away() <= 0 and bosses_left() == 0 and g.found >= g.need
func check() -> void:
	if not on or g.exit_open or not done():
		return
	g.exit_open = true
	g.level.unlock()
	if g.clock > 1:
		Sfx.play("alarm", -8)
		Sfx.play("open", -4)
	if data.exit != null:
		if g.clock > 1:
			g.ui.say("Get to the exit", 2.4)
	elif rules.goal != "reach" and g.clock > 1:
		won_ = true
		get_tree().create_timer(2.0).timeout.connect(func() -> void: if on and g.state == "play": over(true))
func leave() -> void:
	if data.exit != null and int(data.at) == int(data.ef):
		over(true)
func goal() -> String:
	var t := goal_line()
	for c: String in got:
		t += "    %s card" % c.capitalize()
	return t
func goal_line() -> String:
	if told != "":
		return told
	if g.exit_open:
		return "Get to the exit" + ("" if int(data.at) == int(data.ef) else ", on " + floor_name(data, data.ef)) if data.exit != null else "Done"
	match rules.goal:
		"none":
			return "%d kills" % g.level_kills
		"kill":
			return "%d left" % remaining()
		"cargo":
			return "Bring the cargo to the exit: %d left" % cargo_left()
		"hold":
			return "Hold on: %d s" % ceili(left)
	if g.boss and not g.boss.never:
		return "Kill " + String(Bosses.WHO[g.boss.kind].name).replace("The ", "the ")
	if g.nests + nests_away() > 0 and rules.goal in ["auto", "nests"]:
		return "Destroy %d nest%s" % [g.nests + nests_away(), "" if g.nests + nests_away() == 1 else "s"]
	if g.found < g.need and rules.goal in ["auto", "finds"]:
		return "Find the parts: %d of %d" % [g.found, g.need]
	if bosses_left() > 0:
		return "Find the boss"
	return "Get to the exit"
func over(won: bool) -> void:
	if g.state == "end":
		return
	if not won and not checkpoint.is_empty():
		var pl: Player = g.player
		pl.hp = pl.top * .7
		pl.fall = 0
		pl.hurt_t = 0
		pl.calm = 0
		if checkpoint.at != int(data.at):
			g.boss = null
			go(checkpoint.at, checkpoint.p)
		pl.p = g.level.slide(checkpoint.p, .5)
		pl.sink = g.level.low(pl.p)
		pl.v = Vector2()
		pl.push = Vector2()
		g.focus = v3(pl.p)
		g.fx.flash(v3(pl.p, 1), Color(.3, 1, .6), 6, .5, 8)
		g.items.snd("got", pl.p, 0, .7)
		last_hp = pl.hp
		for m: Horde.Mon in g.horde.near(pl.p, 9):
			if m.b.is_empty() and m.kind != "nest":
				m.p = g.level.slide(spot(12, 30), .5)
		return
	end_at = g.player.p
	g.state = "end"
	g.quit_words()
	var u: Ui = g.ui
	u.l.endt.text = (String(rules.outro) if String(rules.outro) != "" else "You got out") if won else g.lost if g.lost != "" else "You were eaten"
	u.l.endp.text = "%d kill%s in %d:%02d.\n%d damage taken." % [g.level_kills, "" if g.level_kills == 1 else "s", int(g.clock) / 60, int(g.clock) % 60, roundi(hurt_sum)] + ("\n%d of %d secret%s." % [secrets_got, secrets_all, "" if secrets_all == 1 else "s"] if secrets_all > 0 else "")
	u.l.again.cap.text = "Play it again"
	if g.host:
		u.l.endp.text += g.host.trip.line()
		if won:
			onto = g.host.what_next(self)
			if onto != "":
				u.l.again.cap.text = "On to " + onto
			elif not g.host.trip.now.is_empty() and g.host.trip.now.c.outro != "":
				u.l.endt.text = g.host.trip.now.c.outro
	u.show_only(u.over)
	Sfx.play("over", -6)
