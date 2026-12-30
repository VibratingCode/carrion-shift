class_name Tale extends Node3D
## One floor of a handmade map, as far as the story goes: what can be read, pulled, carried, opened or set off,
## and what the ground, the walls and the machines do to him. Made owns one for every floor.
const N := 40
const T := 2.0
const HAZ := ["h_void", "h_fire", "h_acid", "h_lava", "h_steam", "h_shock", "h_gas", "h_faux"] # the last one only looks like fire
## How much a hazard hurts in a second. The last one is the end of him.
const HURT := [["Stings", 7.0], ["Burns", 20.0], ["Hurts badly", 45.0], ["Deadly", 110.0], ["Instant death", 1e6]]
const USUAL := {h_void = 4, h_fire = 2, h_acid = 2, h_lava = 3, h_steam = 2, h_shock = 2, h_gas = 1, h_faux = 0, fire = 2}
const SOUNDS := [["alarm", "Alarm"], ["roar", "Roar"], ["squeal", "Squeal"], ["it_tannoy", "Loudspeaker"], ["it_thunder", "Thunder"], ["it_knock", "Knocking"], ["it_creak", "Creak"], ["it_bell", "Bell"], ["it_static", "Static"], ["it_heart", "Heartbeat"], ["it_horn", "Horn"], ["it_choir", "Choir"], ["it_gurgle", "Gurgle"], ["it_clock", "Clock"]]
## What an event can do: id, name, kind of value (t text, c colour, m monsters, s sound, u music, n number, i item, w signal, l lights, - nothing)
const ACTS := [["say", "Say", "t"], ["title", "Title card", "t"], ["goal", "New goal", "t"], ["wait", "Wait", "n"], ["mobs", "Monsters come", "m"], ["open", "Open doors", "c"], ["shut", "Shut doors", "c"], ["wire", "Send signal", "w"], ["lights", "Lights", "l"], ["sound", "Sound", "s"], ["tune", "Music", "u"], ["shake", "Shake", "-"], ["give", "Give him", "i"], ["heal", "Heal him", "n"], ["hurt", "Hurt him", "n"], ["sky", "Weather", "y"], ["hour", "Time of day", "h"], ["look", "Look here", "n"], ["here", "Bring him here", "-"], ["win", "He wins", "-"], ["lose", "He loses", "-"]]
const LOADS := ["cell", "cargo", "cryo", "repel"]
const ROUND := {tgun = [11.0, 9.0], tflame = [5.2, 30.0], tlaser = [17.0, 34.0], trocket = [16.0, 40.0], tshock = [4.6, 24.0]} # how far, how hard
static var shaders := {}
static func wipe() -> void:
	shaders.clear()
var g: Node
var m: Made
var lives: Array = []
var uses: Array = [] # {p, r, say, act, t}
var pens: Array = [] # {t, n, hub, s, a}
var haz: Array = [] # {t, k, cells, n, on, dmg, beat, tick}
var mouths: Array = [] # where they come in: {t, p, u, on, cd, wait, sent, live}
var secrets: Array = [] # {t, cells, open}
var events: Array = [] # {t, r, state, wait}
var acting: Array = [] # {acts, i, wait, at}
var guns: Array = [] # {t, a, p, aim, yaw, on, side, cd, charge}
var folk: Array = []
var shells: Array = [] # [place, speed, life, mine, trail]
var leds: Array = [] # [node, colour]
var loose: Array = [] # things to carry: {t, p, n}
var gad := Gadgets.new()
var mists: Array = [] # fog: {t, m, on, k}
var by_node := {} # the piece a solid thing came from
var scan := {}
var heard := {}
var near_ := {} # what F would do now
var safe := Vector2.INF
var clock := 0.0
var pings: Array = [] # [place, name, seconds]
static func v3(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x, y, p.y)
static func facing(t: Dictionary) -> Vector2:
	var a := deg_to_rad(t.get("r", 0))
	return Vector2(sin(a), cos(a))
## The tiles of a hazard: its box, or the part of the box that was painted.
static func tiles(t: Dictionary) -> Array:
	var o := []
	var r := Made.rect(t)
	var s: String = t.get("mask", "")
	for y in r.size.y:
		for x in r.size.x:
			if s.length() != r.get_area() or s[x + y * r.size.x] == "1":
				o.append(r.position + Vector2i(x, y))
	return o
static func harm(t: Dictionary) -> float:
	return HURT[clampi(int(t.get("dmg", USUAL.get(t.k, 2))), 0, HURT.size() - 1)][1]
## ---------- how hazards look; the map maker uses these too ----------
static func pool(k: String, cells: Array) -> Node3D:
	if k == "h_faux":
		k = "h_fire"
	var n := Node3D.new()
	if cells.is_empty():
		return n
	var im := Image.create(N, N, false, Image.FORMAT_R8)
	var a := Vector2(1e9, 1e9)
	var b := Vector2(-1e9, -1e9)
	for c: Vector2i in cells:
		im.set_pixelv(c, Color.WHITE)
		a = a.min(Vector2(c) * T)
		b = b.max(Vector2(c + Vector2i.ONE) * T)
	a -= Vector2.ONE * .5
	b += Vector2.ONE * .5
	var mt := ShaderMaterial.new()
	if not shaders.has("h"):
		shaders.h = load("res://shaders/hazard.gdshader")
	mt.shader = shaders.h
	mt.set_shader_parameter("what", HAZ.find(k))
	mt.set_shader_parameter("mask", ImageTexture.create_from_image(im))
	mt.render_priority = 2
	var q := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = b - a
	q.mesh = pm
	q.material_override = mt
	q.position = v3((a + b) / 2, .04)
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	q.name = "Pool"
	n.add_child(q)
	if k in ["h_fire", "h_lava"]:
		var h := Node3D.new()
		Stage.fire(h, Vector3(), 1.0, false)
		var one: MeshInstance3D = h.get_child(0)
		var xs := []
		for c: Vector2i in cells:
			for i in (5 if k == "h_fire" else 1):
				var f := absf(sin(c.x * 12.9 + c.y * 78.2 + i * 37.7) * 43758.5)
				var u := fmod(f, 1.0)
				var w := fmod(f * 7.3, 1.0)
				var s := .75 + .9 * fmod(f * 3.1, 1.0)
				if k == "h_lava":
					s *= .55
				xs.append(Transform3D(Basis.from_scale(Vector3(.62, 1.0, .62) * s), v3((Vector2(c) + Vector2(.1 + .8 * u, .1 + .8 * w)) * T)))
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = one.mesh
		mm.instance_count = xs.size()
		for i in xs.size():
			mm.set_instance_transform(i, xs[i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = one.material_override
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.name = "Flames"
		mi.custom_aabb = AABB(v3(a), v3(b - a, 2.5))
		n.add_child(mi)
		h.free()
	var tint: Color = {h_fire = Color(1, .42, .1), h_acid = Color(.55, 1, .1), h_lava = Color(1, .3, .05), h_shock = Color(.35, .65, 1), h_gas = Color(.6, .7, .15)}.get(k, Color.BLACK)
	if tint != Color.BLACK:
		for i in cells.size():
			if i % maxi(4, cells.size() / 8) == 0:
				Stage.lamp(n, tint, 2.2 if k != "h_gas" else .7, 6.5, v3((Vector2(cells[i]) + Vector2(.5, .5)) * T, .8))
	return n
static func turned(n: Node3D, on: bool) -> void:
	var q: Node = n.get_node_or_null("Pool")
	if q:
		q.material_override.set_shader_parameter("on", 1.0 if on else 0.0)
	var f: Node = n.get_node_or_null("Flames")
	if f:
		f.visible = on
	for l in n.get_children():
		if l is OmniLight3D:
			l.visible = on
## Sparks, steam and fumes over some tiles. d: seconds since the last call.
static func smoke(fx: Fx, k: String, cells: Array, d: float) -> void:
	if cells.is_empty():
		return
	var c: Vector2 = (Vector2(cells.pick_random()) + Vector2(randf(), randf())) * T
	var k0 := sqrt(cells.size())
	match k:
		"h_steam":
			for i in 1 + int(cells.size() > 3):
				if randf() < d * 34:
					var o: Vector2 = (Vector2(cells.pick_random()) + Vector2(randf_range(.25, .75), randf_range(.25, .75))) * T
					fx.puff(v3(o, .1), .5, Color(.85, .88, .9, .3), .8, Vector3(randfn(0, .3), randf_range(3.5, 6), randfn(0, .3)))
		"h_gas":
			if randf() < d * 5 * k0:
				fx.puff(v3(c, .35), 1.3, Color(.42, .5, .1, .2), 2.6, Vector3(randfn(0, .3), .15, randfn(0, .3)))
		"h_acid":
			if randf() < d * 2.5 * k0:
				fx.puff(v3(c, .1), .3, Color(.5, .8, .1, .2), 1.1, Vector3(0, .7, 0))
		"h_fire", "h_lava", "h_faux":
			if randf() < d * 4 * k0:
				fx.spawn(fx.glow, v3(c, .2), Vector3(randfn(0, .4), randf_range(1.5, 3), randfn(0, .4)), randf_range(.03, .07), 1.1, Color(1, .4, .08), 3, 0, 0, .4, 0, 1)
		"h_shock":
			if randf() < d * 3 * k0:
				fx.sparks(v3(c, .1), Vector3.UP * .8, 5, Color(.5, .8, 1), 3)
## ---------- putting things down ----------
func use_(t: Dictionary, p: Vector2, r: float, say: Variant, act: Callable) -> Dictionary:
	var u := {p = p, r = r, say = say, act = act, t = t}
	uses.append(u)
	return u
func place(t: Dictionary, L: Level) -> bool:
	if gad.place(t): return true
	var p := Made.v2(t.p)
	if t.k in HAZ:
		haz.append({t = t, k = t.k, cells = tiles(t).filter(func(c: Vector2i) -> bool: return L.at(c.x, c.y) or not m.doors.is_empty()), on = not t.get("off", false), dmg = harm(t), beat = float(t.get("beat", 0)), tick = 0.0, live = true, n = null})
		return true
	match t.k:
		"stairup", "stairdown":
			return true # see Stack
		"event":
			events.append({t = t, r = Made.field(Made.rect(t)), state = 0, wait = 0.0, seen = false})
			return true
		"fog":
			fog(t)
			return true
		"roof":
			return true # see Roofs
		"secret":
			return true # already in the walls, see Made
		"person":
			person(t)
			return true
	if not Stage.has(t.k):
		return false
	var i := Stage.info(t.k)
	var src := Stage.stock(g, t.k)
	var n: Node3D
	var a: Array = []
	if Stage.MOUTHS.has(t.k):
		var u := facing(t)
		mouths.append({t = t, p = p, u = u, on = not t.get("off", false), cd = 0.0, wait = float(t.get("every", 0)) * .4, sent = 0, live = []})
		if t.k == "sp_mark":
			return true
	if t.k in LOADS:
		n = src.duplicate()
		m.room.add_child(n)
		n.position = v3(p, -L.low(p))
		n.rotation.y = deg_to_rad(t.get("r", 0))
		Made.pose(n, t)
		loose.append({t = t, p = p, n = n})
		lives.append_array(Stage.lives(n))
		return true
	if Stage.stands(t.k):
		a = m.stand(t, float(i[2]), i[1], Pens.has(t.k) or Stage.POSTS.has(t.k))
		n = m.last_
		if a.is_empty() and (Pens.has(t.k) or Stage.POSTS.has(t.k)):
			n.queue_free()
			return true
		if not a.is_empty():
			by_node[n] = t
	else:
		n = src.duplicate()
		m.room.add_child(n)
		n.position = v3(p, 0.0 if i[3] == "w" else -L.low(p))
		n.rotation.y = deg_to_rad(t.get("r", 0))
		Made.pose(n, t)
	lives.append_array(Stage.lives(n))
	if t.get("thru", false):
		var lid := Stage.part(n, "lid")
		if lid:
			lid.visible = false
	if t.has("say"):
		Stage.words(n, t.k, t.say)
	var led := Stage.part(n, "led")
	if led:
		leds.append([led, t.get("c", "red")])
	if Pens.has(t.k):
		pens.append({t = t, n = n, hub = Stage.part(n, "beast"), s = {}, a = a, p = p})
	if Stage.POSTS.has(t.k):
		guns.append({t = t, a = a, n = n, p = p, aim = Stage.part(n, "aim"), yaw = 0.0, base = deg_to_rad(t.get("r", 0)), on = not t.get("off", false), side = int(t.get("side", 0)), cd = 1.0, charge = 0.0, k = t.k, s = 0.0})
	var at := p + facing(t) * float(i[1])
	var r: float = i[1] + 1.25
	match t.k:
		"note", "diary", "photo", "vial", "charm", "tags", "drive", "teddy", "ring", "hand", "radiokey":
			if String(t.get("say", "")) != "":
				use_(t, p, 1.5, "Read it" if t.k in ["note", "diary"] else "Look at it", func() -> void: send(t); g.console.read(i[0], t.say))
		"recorder", "radioset", "phone":
			use_(t, at, r, "Answer it" if t.k == "phone" else "Play it", func() -> void: t.done = true; send(t); m.speak(t.get("say", "")))
		"terminal":
			use_(t, at, r, "Use the terminal", func() -> void: g.console.terminal(self, t))
		"keypad":
			use_(t, at, r, "Use the keypad", func() -> void: g.console.keypad(self, t))
		"lever":
			use_(t, at, r, "Pull it", func() -> void: g.items.snd("creak", p, 0, .7); Sfx.hit("open", p, -4, 1.3); throw_lever(n, t); send(t))
		"save":
			use_(t, p, 1.6, "Save here", func() -> void: m.checkpoint = {p = p, at = m.data.at}; g.items.snd("got", p, -2, .7); g.fx.flash(v3(p, 1), Color(.3, 1, .6), 4, .4, 6); g.ui.say("Saved. He gets up here", 1.8))
		"locker_", "sbox":
			use_(t, at, r, func() -> String: return "" if t.get("done", false) else "Search it", search.bind(t, at))
		"wash":
			use_(t, at, r, func() -> String: return "" if t.get("done", false) else "Wash it off", func() -> void: t.done = true; g.player.hp = minf(g.player.top, g.player.hp + 60); g.player.snare = 0; Sfx.hit("powerup", p, -6); for k in 12: g.fx.puff(v3(g.player.p, 1), .5, Color(.8, .9, 1, .3), .8, Vector3(randfn(0, 1), 1, randfn(0, 1))))
		"powerpost":
			use_(t, at, r, func() -> String: return "" if t.get("done", false) else "Put the cell in" if m.carry.get("t", {}).get("k", "") == "cell" else "It needs a power cell", plug.bind(t, n))
		"ladderup":
			use_(t, at, r, "Go up", func() -> void: m.travel(1, t))
		"ladderdown":
			use_(t, at, r, "Go down", func() -> void: m.travel(-1, t))
		"liftcab":
			use_(t, at, r, func() -> String: return m.lift_words(), func() -> void: m.call_lift(t))
	return true
func throw_lever(n: Node3D, _t: Dictionary) -> void:
	var h := Stage.part(n, "pull")
	if h:
		create_tween().tween_property(h, "rotation:x", -h.rotation.x, .25)
func search(t: Dictionary, at: Vector2) -> void:
	if t.get("done", false):
		return
	t.done = true
	Sfx.hit("open", at, -5, 1.4)
	send(t)
	var w: String = t.get("w", "ammo")
	if w == "":
		g.ui.say("Empty", 1.2)
		return
	give(w, at)
func give(w: String, at: Vector2) -> void:
	if w.begins_with("card_"):
		var c := w.substr(5)
		m.got[c] = true
		g.items.snd("got", at, -3)
		g.ui.say("The %s card" % c, 1.8)
		return
	if w == "find":
		g.found += 1
		g.items.snd("got", at, -3)
		g.ui.say("%d of %d" % [g.found, g.need], 1.6)
		return
	g.drop(w, at, int(Arms.find(w.substr(2)).get("ammo", 0)) if w.begins_with("w_") else {cash = 150, med = 30, plate = 35}.get(w, 1))
	m.still(at)
func plug(t: Dictionary, n: Node3D) -> void:
	if t.get("done", false):
		return
	if m.carry.is_empty() or m.carry.t.k != "cell":
		g.ui.say("It needs a power cell", 1.6)
		Sfx.play("nope", -10)
		return
	t.done = true
	m.carry.n.reparent(n)
	m.carry.n.position = Vector3(0, .82, .2)
	m.carry.n.rotation = Vector3()
	m.carry = {}
	Sfx.play("round", -4)
	g.shake(.3)
	Stage.lamp(n, Color(.3, .9, 1), 3, 7, Vector3(0, 1.6, .6))
	g.ui.say("Power is back", 1.8)
	send(t)
func fog(t: Dictionary) -> void:
	var r := Made.field(Made.rect(t))
	var f := FogVolume.new()
	f.size = Vector3(r.size.x, 3.2, r.size.y)
	f.position = v3(r.get_center(), 1.2)
	var fm := FogMaterial.new()
	fm.density = .12 + .16 * float(t.get("s", 2))
	mists.append({t = t, m = fm, d = fm.density, on = not t.get("off", false), k = 0.0 if t.get("off", false) else 1.0})
	fm.density *= mists[-1].k
	fm.edge_fade = .25
	var c: Color = Made.COLS.get(t.get("c", "white"), Color.WHITE)
	fm.albedo = c.lerp(Color(.7, .75, .8), .7)
	fm.emission = c * .012
	f.material = fm
	m.room.add_child(f)
## When everything stands where it should.
func begin(L: Level) -> void:
	for h: Dictionary in haz:
		h.n = pool(h.k, h.cells)
		m.room.add_child(h.n)
		turned(h.n, h.on)
	for t: Dictionary in m.data.things:
		if t.k == "secret":
			secrets.append({t = t, cells = Made.solid_cells(t), open = false})
			hint(t, L)
	gad.begin()
	warn()
	safe = g.player.p
	heard = {}
	for n: int in m.wires:
		heard[n] = 0
## Tells the level, and through it everybody who walks about in it, which ground to stay off.
func warn() -> void:
	var L: Level = g.level
	var b := PackedByteArray()
	b.resize(N * N)
	var some := false
	for h: Dictionary in haz:
		if h.on and h.k != "h_faux":
			for c: Vector2i in h.cells:
				b[c.x + c.y * N] = 1
				some = true
	for t: Dictionary in m.data.things:
		if t.k == "fire" and not t.get("fake", false) and float(t.get("hi", 0)) < 1.5:
			var c := Vector2i(Made.v2(t.p) / T)
			if Rect2i(0, 0, N, N).has_point(c):
				b[c.x + c.y * N] = 1
				some = true
	L.bad = b if some else PackedByteArray()
	g.clutter = -1
## Something small that gives a false wall away.
func hint(t: Dictionary, L: Level) -> void:
	var w: String = t.get("hint", "")
	if w == "" or not Stage.has(w):
		return
	for c: Vector2i in Made.solid_cells(t):
		for q: Vector2i in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]:
			if not L.at(c.x + q.x, c.y + q.y) or m.inside_secret(c + q):
				continue
			var n: Node3D = Stage.stock(g, w).duplicate()
			m.room.add_child(n)
			var o := (Vector2(c) + Vector2(.5, .5)) * T
			if Stage.on_wall(w):
				n.position = v3(o + Vector2(q) * 1.06)
				n.rotation.y = atan2(q.x, q.y)
				t.shown = n
			else:
				n.position = v3(o + Vector2(q) * 1.7)
				n.rotation.y = atan2(q.x, q.y)
			return
## ---------- signals ----------
func send(t: Dictionary) -> void:
	if int(t.get("sends", 0)) > 0:
		m.wire(int(t.sends))
func hear(n: int) -> void:
	if n <= 0:
		return
	heard[n] = m.wires.get(n, 0)
	gad.hear(n)
	for q: Dictionary in mists:
		if int(q.t.get("on", 0)) == n: q.on = not q.on
	for q: Dictionary in m.doors:
		if int(q.t.get("on", 0)) == n:
			if q.open:
				m.close_one(q)
			else:
				m.open_one(q)
	for h: Dictionary in haz:
		if int(h.t.get("on", 0)) == n:
			h.live = h.on if h.beat <= 0 else h.live
			set_haz(h, not h.on)
			if h.beat > 0:
				h.live = h.on
	for b: Array in m.bulbs:
		if int(b[4].get("on", 0)) == n:
			b[5] = not b[5]
			Sfx.hit("it_lights_on" if b[5] else "it_lights_out", Made.v2(b[4].p), -4)
	for q: Dictionary in guns:
		if int(q.t.get("on", 0)) != n:
			continue
		if int(q.t.get("then", 0)) == 1:
			q.side = 1 if q.side == 0 else 0
			q.on = true
		else:
			q.on = not q.on
		q.charge = 0
		q.cd = .8
		Sfx.hit("chirp", q.p, 0, 1.3 if q.on else .6)
	for q: Dictionary in pens.duplicate():
		if int(q.t.get("on", 0)) == n:
			free_(q)
	for s: Dictionary in secrets:
		if int(s.t.get("on", 0)) == n:
			reveal(s)
	for q: Dictionary in mouths:
		if int(q.t.get("on", 0)) == n:
			q.on = not q.on
			q.wait = 0.0
	for q: Dictionary in m.pads:
		if int(q.t.get("on", 0)) == n:
			q.on = not q.on
	for h: Array in m.hidden.duplicate():
		if int(h[0].get("on", 0)) == n:
			m.come(h)
	for e: Dictionary in events:
		if e.t.get("when", "enter") == "wire" and int(e.t.get("on", 0)) == n:
			set_off(e)
func set_haz(h: Dictionary, on: bool) -> void:
	h.on = on
	turned(h.n, on)
	warn()
	if not h.cells.is_empty():
		Sfx.hit({h_steam = "dash", h_shock = "hit_metal"}.get(h.k, "it_ui_tick"), (Vector2(h.cells[0]) + Vector2(.5, .5)) * T, -8, .6)
## ---------- secrets ----------
func reveal(s: Dictionary) -> void:
	if s.open:
		return
	s.open = true
	g.level.breach(s.cells)
	g.clutter = -1
	if s.t.has("shown") and is_instance_valid(s.t.shown):
		s.t.shown.queue_free()
		s.t.erase("shown")
	var c := Vector2()
	for q: Vector2i in s.cells:
		c += (Vector2(q) + Vector2(.5, .5)) * T / s.cells.size()
	Sfx.hit("open", c, 2, .55)
	Sfx.hit("crush", c, -6, .5)
	g.shake(.25)
	for q: Vector2i in s.cells:
		for i in 4:
			g.fx.puff(v3((Vector2(q) + Vector2(randf(), randf())) * T, .1), .6, Color(.4, .37, .33, .4), 1.6, Vector3(randfn(0, .5), .5, randfn(0, .5)))
	if not s.t.get("quiet", false):
		m.secrets_got += 1
		g.ui.herald("Secret found", "%d of %d" % [m.secrets_got, m.secrets_all])
		g.items.snd("got", g.player.p, 0, 1.4)
	send(s.t)
func in_reach(s: Dictionary, p: Vector2, r: float) -> bool:
	return s.cells.any(func(c: Vector2i) -> bool: return Rect2(Vector2(c) * T, Vector2(T, T)).grow(r).has_point(p))
func shot(p: Vector2, u: Vector2) -> void:
	for s: Dictionary in secrets:
		if s.open or int(s.t.get("how", 0)) == 2:
			continue
		var h: Array = g.level.ray(p, u, 26, false, true)
		if h.is_empty():
			return
		var w: Vector2 = p + u * (float(h[0]) + .3)
		if s.cells.has(Vector2i((w / T).floor())):
			reveal(s)
## ---------- pens ----------
func free_(q: Dictionary, broken := false) -> void:
	if not q in pens:
		return
	pens.erase(q)
	var t: Dictionary = q.t
	var p: Vector2 = q.p
	send(t)
	if not broken and not q.a.is_empty():
		q.a[2] = 0
		g.props.erase(q.a)
		g.prop_hash.erase(q.a[5])
		q.n.queue_free()
	var glassy: bool = t.k in ["pentank", "penwide", "pencell", "penjar", "pencryo"]
	Sfx.hit("glass" if glassy else "crush", p, 3)
	g.shake(.4)
	g.clutter = -1
	for i in 26:
		g.fx.throw_bit(g.fx.meat, v3(p, randf_range(.4, 2)), Vector3(randfn(0, 4), randf_range(1, 5), randfn(0, 4)), randf_range(.05, .14), Color(.6, .9, .8) if glassy else Color(.15, .15, .16), 0)
	if t.k in ["pentank", "penwide"]:
		for i in 14:
			g.fx.puff(v3(p + Vector2(randfn(0, .8), randfn(0, .8)), .2), .7, Color(.3, .8, .5, .35), 1.2)
	if t.k == "pentank":
		var a: Array = g.prop("penbroke", p, 500.0, deg_to_rad(t.get("r", 0)), .95) if Stage.stock(g, "penbroke") else []
		if not a.is_empty():
			lives.append_array(Stage.lives(a[3]))
	var w := Pens.who(t)
	if int(t.get("out", 0)) == 1:
		g.fx.chunks(v3(p, 1), Vector3.UP * .5, 12, 4, false, .07)
		g.fx.splat(p.x, p.y, 1.6, false, .9)
		return
	if Made.BOSSES.has(w):
		if g.boss == null:
			m.call_boss({k = w, p = [p.x, p.y]})
	else:
		var o: Horde.Mon = g.horde.add(w, g.level.slide(p + facing(t) * (float(Stage.info(t.k)[1]) + .5), .5), false)
		o.mad = true
		if t.k == "penjar":
			o.size *= .6
## A solid piece fell apart. True when nothing more should come of it.
func broke(a: Array) -> bool:
	for q: Dictionary in pens:
		if is_same(q.a, a):
			free_(q, true)
			return true
	for q: Dictionary in guns:
		if is_same(q.a, a):
			guns.erase(q)
			send(q.t)
			g.horde.blast(q.p, 2.4, 60, true)
			return true
	var t: Dictionary = by_node.get(a[3], {})
	by_node.erase(a[3])
	if t.is_empty():
		return false
	uses = uses.filter(func(u: Dictionary) -> bool: return not is_same(u.t, t))
	send(t)
	Sfx.hit("crush", a[1], -2)
	for i in 8:
		g.fx.throw_bit(g.fx.meat, v3(a[1], .6), Vector3(randfn(0, 3), randf_range(2, 5), randfn(0, 3)), randf_range(.06, .16), Color(.14, .13, .12), 0)
	return true
## ---------- what he can do here ----------
func use() -> bool:
	if g.player.hp <= 0:
		return false
	if not near_.is_empty():
		near_.act.call()
		return true
	if not m.carry.is_empty():
		drop()
		return true
	for s: Dictionary in secrets:
		if not s.open and int(s.t.get("how", 0)) != 2 and in_reach(s, g.player.p, 1.0):
			reveal(s)
			return true
	return false
func drop() -> void:
	var c: Dictionary = m.carry
	m.carry = {}
	var p: Vector2 = g.level.slide(g.player.p + g.player.aim * .7, .35)
	c.n.reparent(m.room)
	c.n.position = v3(p, -g.level.low(p))
	c.n.rotation = Vector3(0, g.player.yaw, 0)
	c.p = p
	loose.append(c)
	Sfx.play("thud", -4)
func lift_up(q: Dictionary) -> void:
	loose.erase(q)
	m.carry = q
	q.n.reparent(m)
	Sfx.play("thud", -8, 1.3)
	g.ui.say(Stage.info(q.t.k)[0], 1.2)
	send(q.t)
	q.t.sends = 0
## How much of his speed is left.
func drag() -> float:
	return .62 if not m.carry.is_empty() else .82 if haz.any(func(h: Dictionary) -> bool: return h.on and h.k == "h_gas" and h.cells.has(Vector2i(g.player.p / T))) else 1.0
func look_about() -> void:
	near_ = {}
	if m.stack.riding():
		return
	var p: Vector2 = g.player.p
	var best := 9.0
	if m.carry.is_empty():
		for q: Dictionary in loose:
			var l: float = q.p.distance_to(p)
			if l < 1.3 and l < best:
				best = l
				near_ = {p = q.p, say = "Pick it up", act = lift_up.bind(q)}
	for u: Dictionary in uses:
		var l: float = u.p.distance_to(p)
		if l > u.r or l > best:
			continue
		var s: String = u.say if u.say is String else u.say.call()
		if s == "":
			continue
		best = l
		near_ = {p = u.p, say = s, act = u.act}
	for q: Dictionary in folk:
		var l: float = q.p.distance_to(p)
		if q.role == 1 and not near_.is_empty(): # he is always about, the ladder is not
			continue
		if q.hp > 0 and not q.has("mon") and l < 1.8 and l < best and String(q.t.get("say", "")) != "":
			best = l
			near_ = {p = q.p, say = "Talk to " + String(q.w.name), act = talk.bind(q)}
	for q: Dictionary in m.doors:
		if q.open or q.how != "scan" or not scan.is_empty():
			continue
		if q.cells.any(func(c: Vector2i) -> bool: return Rect2(Vector2(c) * T, Vector2(T, T)).grow(1.6).has_point(p)):
			near_ = {p = q.mid, say = "Start the scan" if not q.t.get("card", false) or m.got.has(q.c) else "It needs the %s card" % q.c, act = start_scan.bind(q)}
## ---------- security scans ----------
func start_scan(q: Dictionary) -> void:
	if q.t.get("card", false) and not m.got.has(q.c):
		Sfx.play("nope", -6)
		g.ui.say("It needs the %s card" % q.c, 1.6)
		return
	var n := clampi(int(q.t.get("scans", 3)), 1, 6)
	var c := Vector2i(g.player.p / T)
	var from := {c: 0}
	var todo := [c]
	while not todo.is_empty():
		var x: Vector2i = todo.pop_front()
		if from[x] >= 9:
			continue
		for u: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var y := x + u
			if g.level.at(y.x, y.y) and not from.has(y) and not g.level.harm((Vector2(y) + Vector2(.5, .5)) * T):
				from[y] = from[x] + 1
				todo.append(y)
	var spots := []
	var last := g.player.p as Vector2
	var pool_ := from.keys()
	for i in n:
		var best := last
		var bl := -1.0
		for k in 24:
			var w: Vector2 = (Vector2(pool_.pick_random()) + Vector2(.5, .5)) * T
			var far := minf(w.distance_to(last), 11.0)
			if g.prop_hash.has(Vector2i(w / T)):
				far *= .2
			if far > bl:
				bl = far
				best = w
		spots.append(best)
		last = best
	scan = {q = q, spots = spots, i = 0, k = 0.0, t = 0.0, next = 1.0, ring = null, disc = null}
	Sfx.play("alarm", -4)
	g.ui.herald("Security scan", "Stand in the ring until it is done")
	ring_at(spots[0])
func ring_at(p: Vector2) -> void:
	if scan.ring:
		scan.ring.queue_free()
	var n := Node3D.new()
	m.room.add_child(n)
	n.position = v3(p, -g.level.low(p))
	var tr := TorusMesh.new()
	tr.inner_radius = 1.62
	tr.outer_radius = 1.74
	tr.rings = 64
	Arms.part(n, tr, Made.glow(Color(1, .12, .06), 4.0), Vector3(0, .06, 0))
	var d := Arms.tube(1.0, .015)
	scan.disc = Arms.part(n, d, Made.glow(Color(1, .25, .1), 1.2), Vector3(0, .045, 0))
	Stage.lamp(n, Color(1, .15, .08), 3, 7, Vector3(0, 1.2, 0))
	scan.ring = n
func run_scan(d: float) -> void:
	var s := scan
	var p: Vector2 = s.spots[s.i]
	var in_: bool = g.player.p.distance_to(p) < 1.75 and g.player.hp > 0
	s.t += d
	s.k = clampf(s.k + d * (.24 if in_ else -.07), 0, 1)
	if in_ and int(s.t * 4) != int((s.t - d) * 4):
		Sfx.play("it_ui_tick", -10, .7 + s.k)
	if is_instance_valid(s.disc):
		s.disc.scale = Vector3(maxf(.02, s.k) * 1.6, 1, maxf(.02, s.k) * 1.6)
	s.next -= d
	if s.next <= 0:
		s.next = 9.0
		Sfx.play("alarm", -14, .8, 6)
		var t: Dictionary = s.q.t
		var i := 0
		for w: Array in t.get("mobs", [["gnawer", 5], ["husk", 2]]):
			for k in int(w[1]):
				if g.horde.mons.size() < g.max_alive:
					m.rising.append([g.clock + .2 + i * .2, w[0], m.spot(9, 22), null, null, 0])
					i += 1
	if s.k >= 1:
		s.i += 1
		s.k = 0.0
		g.items.snd("got", p, -2, 1.2)
		if s.i >= s.spots.size():
			s.ring.queue_free()
			var q: Dictionary = s.q
			scan = {}
			g.ui.say("Scan complete", 2.0)
			m.open_one(q)
			send(q.t)
		else:
			ring_at(s.spots[s.i])
			g.ui.say("Scan %d of %d" % [s.i + 1, s.spots.size()], 1.6)
## ---------- hazards ----------
func run_haz(d: float) -> void:
	var pl: Player = g.player
	var c := Vector2i(pl.p / T)
	var up := pl.air > 0 or pl.dash > 0
	if not g.level.harm(pl.p) and not up:
		safe = pl.p
	for h: Dictionary in haz:
		if h.beat > 0 and h.live:
			var on: bool = fposmod(clock, h.beat * 2) < h.beat
			if on != h.on:
				h.on = on
				turned(h.n, on)
				if pl.p.distance_to((Vector2(h.cells[0]) + Vector2(.5, .5)) * T if not h.cells.is_empty() else Vector2()) < 20:
					Sfx.hit("dash", (Vector2(h.cells[0]) + Vector2(.5, .5)) * T, -8, .5)
		if not h.on:
			continue
		if not h.cells.is_empty() and (Vector2(h.cells[0]) * T).distance_to(pl.p) < 40:
			smoke(g.fx, h.k, h.cells, d)
		if h.k == "h_faux": # looks are all it has
			continue
		h.tick -= d
		if h.tick > 0:
			continue
		h.tick = .25
		for o: Horde.Mon in g.horde.mons:
			if not o.dead and o.y <= 0 and o.k.mass < 90 and o.kind not in ["nest", "part"] and o.b.is_empty() and o.state != "rise" and h.cells.has(Vector2i(o.p / T)):
				bite(h, o)
		if h.k == "h_void":
			for b: Horde.Corpse in g.horde.dead.duplicate():
				if h.cells.has(Vector2i(b.p / T)):
					g.horde.dead.erase(b)
		if up or pl.hp <= 0 or not h.cells.has(c):
			continue
		if h.k == "h_gas" and (m.carry.get("t", {}).get("k", "") == "repel" or loose.any(func(q: Dictionary) -> bool: return q.t.k == "repel" and q.p.distance_to(pl.p) < 6)):
			continue
		if h.k == "h_void":
			Sfx.play("dash", 0, .4)
			if h.dmg > 1e5:
				pl.armour = 0
				pl.hurt(1e6, pl.p, true)
				pl.sink = 3
				continue
			pl.p = safe
			pl.v = Vector2()
			pl.push = Vector2()
			g.fx.flash(v3(safe, 1), Color(.6, .7, 1), 3, .3, 5)
			pl.hurt(h.dmg, pl.p, true)
			g.shake(.5)
			g.ui.say("He climbed back out", 1.2)
			continue
		if h.dmg > 1e5:
			pl.armour = 0
		pl.hurt(h.dmg * .25, pl.p, true)
		g.shake(.06)
		match h.k:
			"h_shock":
				pl.snare = .3
				g.fx.sparks(v3(pl.p, 1), Vector3.UP, 8, Color(.5, .8, 1), 4)
				Sfx.play("hit_metal", -8, 1.6)
			"h_steam":
				pl.push += (pl.p - (Vector2(c) + Vector2(.5, .5)) * T).normalized() * 2.5
			"h_acid", "h_lava":
				Sfx.play("acid_hit", -10)
func bite(h: Dictionary, o: Horde.Mon) -> void:
	if o.never:
		return
	if h.k == "h_void":
		o.dead = true
		g.killed(o, "fall")
		Sfx.hit("squeal", o.p, -2, .7)
		for i in 6:
			g.fx.puff(v3(o.p, 0), .5, Color(.05, .05, .05, .6), .7)
		return
	if h.k in ["h_fire", "h_lava"]:
		o.burn = maxf(o.burn, 1.2)
	g.horde.hurt(o, h.dmg * .4, Vector3(0, .3, 0), v3(o.p, .6), "fire" if h.k != "h_shock" else "beam")
## ---------- turrets ----------
func run_guns(d: float) -> void:
	var pl: Player = g.player
	for q: Dictionary in guns.duplicate():
		q.s += d
		q.cd -= d
		if not is_instance_valid(q.n):
			guns.erase(q)
			continue
		var far: float = q.t.get("s", ROUND[q.k][0])
		var arc: float = deg_to_rad(q.t.get("arc", 360)) / 2
		var goal: Variant = null
		var mon: Horde.Mon = null
		var best := far
		var top: float = q.p.distance_to(pl.p)
		var fits := func(p: Vector2) -> bool: return absf(wrapf(atan2(p.x - q.p.x, p.y - q.p.y) - q.base, -PI, PI)) <= arc and (q.k == "tshock" or g.level.sees(q.p, p))
		if q.on:
			if q.side != 1 and pl.hp > 0 and top < best and fits.call(pl.p):
				best = top
				goal = pl.p
			if q.side != 0 or g.horde.mons.any(func(o: Horde.Mon) -> bool: return o.ally):
				for o: Horde.Mon in g.horde.mons:
					if not o.dead and o.state != "rise" and not o.sunk() and not o.deep and (q.side == 2 or not o.ally):
						var l: float = o.p.distance_to(q.p)
						if l < best and fits.call(o.p):
							best = l
							goal = o.p
							mon = o
		var want: float = wrapf(atan2(goal.x - q.p.x, goal.y - q.p.y) - q.base, -PI, PI) if goal != null else clampf(sin(q.s * .5) * arc, -1.2, 1.2) if q.on else q.yaw
		q.yaw = rotate_toward(q.yaw, want, d * (3.4 if q.k != "tlaser" else 1.9 if q.charge <= 0 else .75))
		if q.aim:
			q.aim.rotation.y = q.yaw
			q.aim.rotation.x = move_toward(q.aim.rotation.x, 0.0 if q.on else .35, d)
		var u := Vector2(sin(q.base + q.yaw), cos(q.base + q.yaw))
		var o3: Vector3 = v3(q.p + u * .55, 1.02)
		if goal == null:
			q.charge = maxf(0, q.charge - d)
			continue
		var on_it := absf(wrapf(want - q.yaw, -PI, PI)) < .16
		var dmg: float = ROUND[q.k][1] * float(q.t.get("hit", 1.0))
		match q.k:
			"tgun":
				if on_it:
					q.charge += d
				if q.charge < .45 or q.cd > 0 or not on_it:
					continue
				q.cd = .11
				q.n0 = q.get("n0", 0) + 1
				if q.n0 % 9 == 0:
					q.cd = .9
					q.charge = .2
				ray_(q, o3, u.rotated(randfn(0, .045)), far, dmg, Color(1, .8, .4))
				Sfx.hit("hit_metal", q.p, -4, 1.7)
				g.fx.flash(o3, Color(1, .7, .3), 2.5, .06, 5)
			"tflame":
				if not on_it:
					continue
				for i in 3:
					var v := u.rotated(randfn(0, .13))
					g.fx.spawn(g.fx.glow, o3, v3(v * randf_range(6, 9), randf_range(-.4, .6)), randf_range(.16, .3), .55, Color(1, .42, .08), 3, 0, 0, 1.5, 1.6, 1)
				if q.cd > 0:
					continue
				q.cd = .2
				Sfx.hit("dash", q.p, -8, .5)
				if q.side != 1 and top < 5.0 and absf(u.angle_to(pl.p - q.p)) < .35 and g.level.sees(q.p, pl.p):
					pl.hurt(dmg * .2, q.p, true)
				if q.side != 0:
					for o: Horde.Mon in g.horde.near(q.p + u * 2.6, 3.0):
						if absf(u.angle_to(o.p - q.p)) < .4:
							o.burn = maxf(o.burn, 1.5)
							g.horde.hurt(o, dmg * .5, v3(u, .2), v3(o.p, 1), "fire")
			"tlaser":
				if q.cd > 0:
					continue
				q.charge += d
				var h := reach_(q.p, u, far)
				if randf() < .8:
					g.fx.tracer(o3, v3(q.p + u * h, 1.0), Color(1, .05, .04) * (.25 + q.charge * .5))
				if q.charge < 1.25:
					if q.charge - d <= 0:
						Sfx.hit("chirp", q.p, -2, 2.0)
				else:
					q.charge = 0.0
					q.cd = 1.5
					for i in 3:
						ray_(q, o3, u, far, dmg / 3.0, Color(1, .2, .1), .32)
					g.fx.tracer(o3, v3(q.p + u * h, 1.0), Color(1, .12, .06) * 3.0, .09)
					Sfx.hit("it_laser", q.p, 0)
					g.fx.flash(o3, Color(1, .1, .05), 6, .2, 8)
			"trocket":
				if on_it:
					q.charge += d
				if q.charge < .8 or q.cd > 0:
					continue
				q.cd = 2.6
				q.charge = 0.0
				shells.append([o3, v3(u * 9.0, 0), far / 9.0 + .4, q.side, dmg])
				Sfx.hit("dash", q.p, 2, .6)
				g.fx.flash(o3, Color(1, .6, .2), 5, .12, 6)
			"tshock":
				q.charge += d
				if randf() < d * 26:
					g.fx.sparks(v3(q.p, 1.9), Vector3.UP, 2, Color(.5, .8, 1), 3)
				if q.charge < .9 or q.cd > 0:
					continue
				q.charge = 0.0
				q.cd = 1.5
				Sfx.hit("hit_metal", q.p, 2, .5)
				g.fx.flash(v3(q.p, 1.8), Color(.4, .7, 1), 8, .2, 9)
				if q.side != 1 and top < far:
					pl.hurt(dmg, q.p)
					pl.snare = .5
					bolt(v3(q.p, 1.8), v3(pl.p, 1.1))
				if q.side != 0:
					for o: Horde.Mon in g.horde.near(q.p, far):
						bolt(v3(q.p, 1.8), v3(o.p, .9))
						g.horde.hurt(o, dmg * 1.6, Vector3(0, .3, 0), v3(o.p, 1), "beam")
	for s: Array in shells.duplicate():
		var was: Vector3 = s[0]
		s[0] += s[1] * d
		s[2] -= d
		var p := Vector2(s[0].x, s[0].z)
		g.fx.puff(was, .16, Color(.5, .48, .45, .4), .6)
		g.fx.spawn(g.fx.glow, was, Vector3(), .2, .12, Color(1, .5, .15), 0, 0, 0, 0, 0, 1)
		if s[2] > 0 and not g.level.stops(p.x, p.y) and not (s[3] != 1 and p.distance_to(pl.p) < .7) and not (s[3] != 0 and not g.horde.near(p, .8).is_empty()):
			continue
		shells.erase(s)
		g.fx.boom(v3(p, .4), 2.4)
		Sfx.hit("boom", p, 0)
		g.shake(clampf(.8 - p.distance_to(pl.p) * .06, 0, .7))
		var l: float = p.distance_to(pl.p)
		if s[3] != 1 and l < 2.6:
			pl.hurt(s[4] * (1 - l / 3.4), p)
			pl.push += (pl.p - p).normalized() * 7
		for o: Horde.Mon in g.horde.near(p, 2.6):
			g.horde.hurt(o, s[4] * 2.5, v3((o.p - p).normalized(), .5), v3(o.p, 1), "blast")
func bolt(a: Vector3, b: Vector3) -> void:
	var was := a
	for i in 5:
		var q := a.lerp(b, (i + 1) / 5.0) + (Vector3(randfn(0, .2), randfn(0, .2), randfn(0, .2)) if i < 4 else Vector3())
		g.fx.tracer(was, q, Color(.5, .8, 1) * 2.0)
		was = q
func reach_(p: Vector2, u: Vector2, far: float) -> float:
	var h: Array = g.level.ray(p, u, far, false, true)
	return far if h.is_empty() else float(h[0])
func ray_(q: Dictionary, o: Vector3, u: Vector2, far: float, dmg: float, c: Color, wide := .1) -> void:
	var l := reach_(q.p, u, far)
	var pl: Player = g.player
	var hit: Horde.Mon = null
	var him := false
	if q.side != 1:
		var v := pl.p - (q.p as Vector2)
		var t := v.dot(u)
		if t > 0 and t < l and absf(v.cross(u)) < Player.R + wide:
			l = t
			him = true
	for b: Horde.Mon in g.horde.near(q.p + u * l * .5, l * .5 + 1):
		var v: Vector2 = b.p - q.p
		var t := v.dot(u)
		if not b.dead and (q.side != 1 or not b.ally) and t > .4 and t < l and absf(v.cross(u)) < b.k.r + wide:
			l = t
			hit = b
			him = false
	g.fx.tracer(o, v3(q.p + u * l, 1.0), c)
	if him:
		pl.hurt(dmg, q.p)
	elif hit:
		g.horde.hurt(hit, dmg * 1.8, v3(u, .1), v3(hit.p, 1), "bullet")
	else:
		g.fx.sparks(v3(q.p + u * l, 1), v3(-u, .3), 3)
## ---------- people ----------
func person(t: Dictionary) -> void:
	folk.append(dress(g, t, m.room))
	if t.get("turned", false):
		against(folk[-1])
## One of the crew who has changed sides. Bullets find him the way they find anything else.
func against(q: Dictionary) -> void:
	var o := Horde.Mon.new()
	o.kind = "man"
	o.k = {hp = 110.0, speed = 3.7, r = .4, dmg = 7.0, reach = 0.0, cd = 1.0, cash = 18, size = 1.0, mass = 1.2, meat = 8, cry = "die", pitch = 1.0, ichor = false}
	o.lib = q.kind
	o.p = q.p
	o.top = o.k.hp * g.opt.hard * float(q.t.get("tough", 1))
	o.hp = o.top
	o.state = "man"
	o.never = q.t.get("never", false)
	g.horde.mons.append(o)
	q.mon = o
	q.aim = 0.0
	q.shots = 0
	q.saw = Vector2()
	q.hunt = 0.0
	if q.gun == null:
		q.gun = Arms.build(Arms.find("carbine"))
		q.gun.set_meta("s", q.gun.scale)
		m.room.add_child(q.gun)
## Sees him, takes aim for a moment, fires a short burst, and moves.
func run_foe(q: Dictionary, d: float) -> void:
	var o: Horde.Mon = q.mon
	var L: Level = g.level
	var pl: Player = g.player
	if o.dead:
		q.hp = 0.0
		q.t0 = 0.0
		return
	o.flash = maxf(0, o.flash - d * 7)
	if o.burn > 0:
		o.burn -= d
		g.horde.hurt(o, o.scald * d, Vector3(), v3(o.p, 1), "fire")
		if o.dead:
			return
	if o.ice > 0:
		o.ice = maxf(0, o.ice - d * .25)
	var mark_: Variant = null # what he shoots at: him, or one of his friends
	var bl := 15.0
	var pet: Horde.Mon = null
	if pl.hp > 0 and pl.p.distance_to(q.p) < bl and L.sees(q.p, pl.p):
		mark_ = pl.p
		bl = pl.p.distance_to(q.p)
	for x: Horde.Mon in g.horde.mons:
		if x.ally and not x.dead and x.p.distance_to(q.p) < bl and L.sees(q.p, x.p):
			bl = x.p.distance_to(q.p)
			mark_ = x.p
			pet = x
	var dir := Vector2()
	var stay: bool = int(q.t.get("role", 0)) == 2
	if mark_ != null:
		q.saw = mark_
		q.hunt = 9.0
		var u: Vector2 = (mark_ - q.p).normalized()
		q.yaw = lerp_angle(q.yaw, atan2(u.x, u.y), minf(1, d * 9))
		q.aim += d * (1 - o.ice)
		if q.aim > .55 and q.cd <= 0:
			q.cd = .13
			q.since = 0.0
			q.shots += 1
			var v := u.rotated(randfn(0, .055))
			var a := v3(q.p + u * .7, 1.25)
			var l := reach_(q.p, v, 18.0)
			var side := absf((mark_ - q.p).cross(v))
			var hit: bool = side < .42 and bl < l
			g.fx.tracer(a, v3(q.p + v * (bl if hit else l), 1.05), Color(1, .5, .3))
			g.fx.flash(a, Color(1, .6, .25), 2.2, .06, 4)
			Sfx.hit("hit_metal", q.p, -6, 1.3)
			if hit and pet:
				g.horde.harm(pet, 11, q.p)
			elif hit:
				pl.hurt(o.k.dmg, q.p)
			if q.shots >= 4:
				q.shots = 0
				q.aim = -.7 - randf() * .5
				q.step = 1.0 if randf() < .5 else -1.0
		elif q.aim < 0 and not stay: # on his feet between two bursts
			dir = Vector2(-u.y, u.x) * q.get("step", 1.0) + u * (.8 if bl > 9 else -.8 if bl < 4.5 else 0.0)
	else:
		q.aim = 0.0
		q.shots = 0
		q.hunt -= d
		if q.hunt > 0 and not stay:
			dir = (L.way(q.p, .4, L.nav.small, pl.p) - q.p).normalized()
		elif q.p.distance_to(q.home) > .8 and stay:
			dir = (q.home - q.p).normalized()
	if o.hp < o.top and q.hunt <= 0:
		q.hunt = 9.0
	dir = dir.normalized()
	q.moving = move_toward(q.moving, 1.0 if dir != Vector2() else 0.0, d * 6)
	var sp: float = 3.7 * (1 - o.ice * .7)
	q.p = L.keep_out(q.p, L.slide(g.props_push(q.p + (dir * sp + o.push) * d, .35), .35, 2))
	o.push *= exp(-7 * d)
	if dir != Vector2():
		q.t0 += d * sp * .1
		if mark_ == null:
			q.yaw = lerp_angle(q.yaw, atan2(dir.x, dir.y), d * 9)
	o.p = q.p
	o.yaw = q.yaw
static func dress(g: Node, t: Dictionary, to: Node) -> Dictionary:
	var w: Dictionary = Camp.CREW.filter(func(c: Dictionary) -> bool: return c.kind == t.get("w", "guard"))[0]
	var q := {t = t, w = w, kind = g.lib.kinds[w.kind], p = Made.v2(t.p), home = Made.v2(t.p), yaw = deg_to_rad(t.get("r", 0)), hp = 220.0 * float(t.get("tough", 1)), t0 = randf(), moving = 0.0, cd = randf(), since = 9.0, gun = null, line = 0, gore = -1.0, bub = "", bub_t = 0.0, role = int(t.get("role", 0))}
	q.kit = Folk.wear(w.kind, .3, false)
	to.add_child(q.kit)
	q.plates = q.kit.find_children("*", "MeshInstance3D", true, false).filter(func(x: Node) -> bool: return x.name != &"Shade")
	for x: MeshInstance3D in q.plates:
		x.set_instance_shader_parameter("lift", 1.0)
	q.pose = (load("res://models/%s_bones.res" % w.kind) as Texture2D).get_image()
	if q.role > 0:
		q.gun = Arms.build(Arms.find("carbine"))
		q.gun.set_meta("s", q.gun.scale)
		to.add_child(q.gun)
	return q
func talk(q: Dictionary) -> void:
	var L_: PackedStringArray = String(q.t.get("say", "")).replace("|", "\n").split("\n", false)
	if L_.is_empty():
		return
	q.bub = L_[mini(q.line, L_.size() - 1)]
	q.bub_t = 1.6 + q.bub.length() * .06
	q.line += 1
	q.yaw = atan2(g.player.p.x - q.p.x, g.player.p.y - q.p.y)
	Sfx.play("chirp", -14, .7)
	if q.line == L_.size():
		send(q.t)
		if int(q.t.get("role", 0)) == 3:
			q.role = 1
func run_folk(d: float) -> void:
	var L: Level = g.level
	var pl: Player = g.player
	for q: Dictionary in folk:
		q.t0 += d * .3
		q.cd -= d
		q.since += d
		q.bub_t -= d
		if q.hp <= 0:
			continue
		if q.get("mon"):
			run_foe(q, d)
			continue
		if not q.get("via", {}).is_empty():
			continue
		var foe: Horde.Mon = null
		var bl := 10.0
		if q.gun:
			for o: Horde.Mon in g.horde.near(q.p, 10):
				if not o.deep and not o.ally and o.state != "rise":
					var l: float = o.p.distance_to(q.p)
					if l < bl and L.sees(q.p, o.p):
						bl = l
						foe = o
		var dir := Vector2()
		var sp := 5.0
		if q.role == 1:
			var l: float = q.p.distance_to(pl.p)
			q.going = l > (2.4 if q.get("going", false) else 4.0)
			if q.going:
				dir = (L.way(q.p, .4, L.nav.small, pl.p) - q.p).normalized()
				sp = 5.6 if l > 7 else 4.2
		elif q.role == 2 and q.p.distance_to(q.home) > .6:
			dir = (q.home - q.p).normalized()
		q.moving = move_toward(q.moving, 1.0 if dir != Vector2() else 0.0, d * 6)
		if dir != Vector2():
			q.p = L.keep_out(q.p, L.slide(g.props_push(q.p + dir * sp * d, .35), .35, 1))
			q.t0 += d * sp * .1
			q.yaw = lerp_angle(q.yaw, atan2(dir.x, dir.y), d * 9)
		if foe:
			var u: Vector2 = (foe.p - q.p).normalized()
			q.yaw = lerp_angle(q.yaw, atan2(u.x, u.y), d * 12)
			if q.cd <= 0:
				q.cd = .16 if randf() < .85 else 1.1
				q.since = 0.0
				var o := v3(q.p + u * .7, 1.25)
				g.fx.tracer(o, v3(foe.p, 1), Color(1, .8, .4))
				g.fx.flash(o, Color(1, .7, .3), 2.2, .06, 4)
				Sfx.hit("hit_metal", q.p, -8, 1.5)
				g.horde.hurt(foe, 13, v3(u, .1), v3(foe.p, 1))
			if foe.p.distance_to(q.p) < foe.k.r + 1.0 and int(q.t.get("must", 0)) == 1 and not q.t.get("never", false):
				q.hp -= float(foe.k.dmg) * d * .5
			if q.hp <= 0:
				q.hp = 0.0
				Sfx.hit("die", q.p, 0)
				g.fx.splat(q.p.x, q.p.y, 1.4, false, .9)
				m.failed(String(q.w.name) + " is dead")
func draw_folk(lib: Lib) -> void:
	for q: Dictionary in folk:
		show_(lib, q, q.via.low if not q.get("via", {}).is_empty() else g.level.low(q.p))
static func show_(lib: Lib, q: Dictionary, low: float) -> void:
	var x := Transform3D(Basis(Vector3.UP, q.yaw), v3(q.p, -low))
	var f := int(Lib.frame("die", .99) if q.hp <= 0 else Lib.frame("walk" if q.moving > .2 else "idle", q.t0))
	var hurt := clampf(1 - q.hp / 220.0, 0, 1) * .6
	lib.put(q.kind, true, x, f, 0, 0, 0, hurt, 0)
	lib.put(q.kind, false, x, f, 0)
	for b: Node3D in q.kit.get_children():
		b.transform = x * Suit.bone(q.pose, Suit.which(b, q.kind.names), f)
	if q.gun:
		q.gun.visible = q.hp > 0
		q.gun.transform = x * Transform3D(Basis.from_euler(Vector3(-.12 * exp(-q.since * 16), 0, 0)), Vector3(-.125, 1.22, .2 - .05 * exp(-q.since * 16))) * Transform3D(Basis.from_scale(q.gun.get_meta("s")), Vector3())
## ---------- events ----------
func set_off(e: Dictionary) -> void:
	if e.state == 1 and not e.t.get("again", false):
		return
	e.state = 1
	acting.append({acts = e.t.get("acts", []), i = 0, wait = 0.0, at = e.r.get_center(), r = Made.rect(e.t)})
	send(e.t)
func run_events(d: float) -> void:
	var p: Vector2 = g.player.p
	for e: Dictionary in events:
		var in_: bool = e.r.has_point(p)
		var fresh: bool = e.state == 0 or e.t.get("again", false)
		match e.t.get("when", "enter"):
			"enter":
				if in_ and not e.seen and fresh:
					set_off(e)
			"start":
				if e.state == 0:
					set_off(e)
			"time":
				e.wait += d
				if e.state == 0 and e.wait >= float(e.t.get("secs", 30)):
					set_off(e)
			"clear":
				if in_:
					e.seen_in = true
				if e.state == 0 and e.get("seen_in", false) and not g.horde.mons.any(func(o: Horde.Mon) -> bool: return not o.dead and not o.never and e.r.has_point(o.p)) and m.hidden.all(func(h: Array) -> bool: return not e.r.has_point(Made.v2(h[0].p))):
					set_off(e)
		e.seen = in_
	for a: Dictionary in acting.duplicate():
		a.wait -= d
		while a.wait <= 0 and a.i < a.acts.size():
			var x: Dictionary = a.acts[a.i]
			a.i += 1
			act(x, a)
		if a.i >= a.acts.size() and a.wait <= 0:
			acting.erase(a)
func act(x: Dictionary, a: Dictionary) -> void:
	var v: Variant = x.get("v", "")
	var n := float(x.get("n", 1))
	var pl: Player = g.player
	match x.get("a", ""):
		"say":
			m.speak(str(v))
		"title":
			var L_ := str(v).split("|")
			g.ui.herald(L_[0], L_[1] if L_.size() > 1 else "")
		"goal":
			m.told = str(v)
			g.items.snd("got", pl.p, -6, .8)
		"wait":
			a.wait = n
		"mobs":
			var cells: Array = Made.cells_of(a.r, g.level)
			for i in int(n):
				if not cells.is_empty() and Horde.KIND.has(str(v)):
					m.rising.append([g.clock + .1 + i * .12, str(v), (Vector2(cells.pick_random()) + Vector2(randf_range(.3, .7), randf_range(.3, .7))) * T, null, null, int(x.get("from", 0))])
		"open":
			m.open_doors(str(v), "Something opened")
		"shut":
			for q: Dictionary in m.doors:
				if q.open and q.c == str(v):
					m.close_one(q)
		"wire":
			m.wire(int(n))
		"lights":
			m.blackout = int(n)
			Sfx.play("it_lights_on" if int(n) == 0 else "it_lights_out", -3)
		"sound":
			Sfx.play(str(v), 0)
		"tune":
			g.sfx.enter(str(v))
		"shake":
			g.shake(1.0)
			Sfx.play("crush", 0, .4)
		"give":
			give(str(v), pl.p + pl.aim * 1.2)
		"heal":
			pl.hp = minf(pl.top, pl.hp + n)
			Sfx.play("powerup", -8)
		"hurt":
			pl.hurt(n, a.at)
		"sky", "hour":
			if x.a == "sky": g.level.plan.sky = clampi(int(n), 0, Skies.LIST.size() - 1); m.data.sky = g.level.plan.sky
			else: g.level.plan.hour = clampf(n, -1, 24); m.data.hour = g.level.plan.hour
			if g.level.airy():
				g.air(true)
				g.mood()
				if g.story.drops_ == null: g.story.open_air()
				Skies.fall(g)
		"look":
			m.gaze = a.at
			m.gaze_t = n
			a.wait = n
		"here":
			pl.p = g.level.slide(a.at, .5)
			pl.v = Vector2()
			pl.push = Vector2()
			g.focus = v3(pl.p)
			g.ui.wipe()
		"win":
			m.over(true)
		"lose":
			m.failed("")
## ---------- all of it, every frame ----------
## ---------- where they come in ----------
## The way in for one of them: {} if this floor leaves it open, {wait} if everything is busy.
## from: 0 any of them, -1 none, or only those with that number.
func mouth_for(kind: String, from: int) -> Dictionary:
	if mouths.is_empty() or from < 0:
		return {}
	var L: Level = g.level
	var pl: Player = g.player
	L.flow(pl.p)
	var some := []
	var fit := false
	for q: Dictionary in mouths:
		if not q.on or from > 0 and int(q.t.get("no", 0)) != from:
			continue
		if kind != "" and String(q.t.get("w", "")) not in ["", kind]:
			continue
		var w: Vector2 = q.p + q.u * .9
		var c := clampi(int(w.x), 0, 79) + clampi(int(w.y), 0, 79) * 80
		if L.dist[c] > 900: # behind a door that is shut
			continue
		var l: float = q.p.distance_to(pl.p)
		some.append([q, l, l >= float(q.t.get("least", 6)) and (not q.t.get("sly", false) or not L.sees(q.p + q.u * .6, pl.p))])
		fit = fit or some[-1][2]
	if some.is_empty():
		return {} if kind != "" else {wait = true}
	if fit:
		some = some.filter(func(a: Array) -> bool: return a[2])
	else: # he stands right on top of them all: the farthest, then
		some.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
		some = some.slice(0, 1)
	some = some.filter(func(a: Array) -> bool: return a[0].cd <= 0)
	if some.is_empty():
		return {wait = true}
	some.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1]) # mostly the near ones
	return some[mini(some.size() - 1, int(randf() * randf() * some.size() * 1.35))][0]
func come_out(q: Dictionary, kind: String) -> Horde.Mon:
	if String(q.t.get("w", "")) != "":
		kind = q.t.w
	var K: Dictionary = Horde.KIND[kind]
	var r: float = K.r
	q.cd = .45 + r * .5
	var o: Horde.Mon = g.horde.add(kind, q.p)
	o.mad = true
	match q.t.k:
		"sp_vent", "sp_door":
			o.entry = 1
			o.forth = q.u
			o.p = q.p - q.u * .5
			g.items.snd("creak", q.p, -9, randf_range(1.1, 1.5))
		"sp_shaft":
			o.entry = 2
			o.p = q.p + Vector2(randf_range(-.2, .2), randf_range(-.2, .2))
			o.y = 2.6
			g.items.snd("creak", q.p, -10, randf_range(1.3, 1.7))
		_:
			o.p = q.p + Vector2(randf_range(-.2, .2), randf_range(-.2, .2))
	if K.mass >= 90: # too big to be squeezed through anything
		o.entry = 0
		o.y = 0
		o.p = g.level.slide(q.p + q.u * (r + .3), r)
	o.last = o.p
	return o
## Those that send something out by themselves.
func run_mouths(d: float) -> void:
	for q: Dictionary in mouths:
		q.cd = maxf(0, q.cd - d)
		if not q.on or float(q.t.get("every", 0)) <= 0:
			continue
		q.wait -= d
		if q.wait > 0:
			continue
		q.live = q.live.filter(func(o: Horde.Mon) -> bool: return not o.dead)
		var most := int(q.t.get("all", 0))
		if most > 0 and q.sent >= most or q.live.size() >= int(q.t.get("most", 8)) or g.horde.mons.size() >= g.max_alive or q.cd > 0 or q.p.distance_to(g.player.p) < float(q.t.get("least", 6)):
			continue
		if q.t.get("sly", false) and g.level.sees(q.p + q.u * .6, g.player.p):
			continue
		q.wait = float(q.t.every) * randf_range(.85, 1.15)
		q.sent += 1
		q.live.append(come_out(q, g.brood()))
func run(d: float) -> void:
	clock += d
	run_mouths(d)
	gad.run(d)
	for q: Dictionary in mists:
		q.k = move_toward(q.k, 1.0 if q.on else 0.0, d * .6)
		q.m.density = q.d * q.k
	var pl: Player = g.player
	Stage.move(lives, g.clock, v3(pl.p, 1.5))
	look_about()
	g.horde.fair = true # traps and turrets do not care whose it is
	run_haz(d)
	run_guns(d)
	g.horde.fair = false
	run_folk(d)
	run_events(d)
	if not scan.is_empty():
		run_scan(d)
	for q: Dictionary in pens:
		if q.p.distance_to(pl.p) < 6 and is_instance_valid(q.n) and q.s.get("hit", false):
			Sfx.hit("hit_metal", q.p, -3, .5, .3)
			g.shake(.05)
	for l: Array in leds:
		if is_instance_valid(l[0]) and l[0].get_child_count() > 0:
			l[0].get_child(0).set_surface_override_material(0, Smith.fin("l_green" if m.got.has(l[1]) else "l_red"))
			l[0].get_child(0).material_override = Smith.fin("l_green" if m.got.has(l[1]) else "l_red")
	for q: Array in pings:
		q[2] -= d
	pings = pings.filter(func(q: Array) -> bool: return q[2] > 0)
	if not m.carry.is_empty():
		m.carry.n.position = v3(pl.p + pl.aim * .55, .72 if m.carry.t.k != "repel" else .8)
		m.carry.n.rotation.y = pl.yaw
	for u: Dictionary in uses:
		if u.t.k == "phone" and not u.t.get("done", false) and pl.p.distance_to(u.p) < 14 and int(clock / 2.4) != int((clock - d) / 2.4):
			g.items.snd("bell", u.p, -6, 1.5)
func render(lib: Lib) -> void:
	draw_folk(lib)
	var see := v3(g.player.p, 1.2)
	for q: Dictionary in pens:
		if q.p.distance_to(g.player.p) < 30:
			q.s.hit = Pens.put(lib, q.hub, q.t, g.clock, see, q.s)
func draw(u: Ui) -> void:
	var key := u.key("use")
	if not near_.is_empty():
		u.bubble(v3(near_.p, 1.9), key + "   " + near_.say)
	elif not m.carry.is_empty():
		u.bubble(v3(g.player.p, 2.35), key + "   Put it down")
	for q: Dictionary in folk:
		if q.bub_t > 0:
			u.bubble(v3(q.p, 2.4), q.bub, q.w.name)
	for q: Array in pings:
		u.bubble(v3(q[0], 1.6), "%s, %d m" % [q[1], roundi(q[0].distance_to(g.player.p))])
	if not scan.is_empty():
		var p: Vector2 = scan.spots[scan.i]
		u.bubble(v3(p, 1.9), "%d%%" % int(scan.k * 100) if g.player.p.distance_to(p) < 1.75 else "Stand here, %d m" % roundi(p.distance_to(g.player.p)))
