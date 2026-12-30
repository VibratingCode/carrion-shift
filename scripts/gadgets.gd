class_name Gadgets extends RefCounted
## What a map can do that nobody sees at first: barriers, smoke, sounds from a place, wind, unseen harm, and signals that count, wait and choose.
const N := 40
const T := 2.0
const AREAS := ["unseen", "ceil", "push", "field"]
## id: [name, line]
const AIR := {
	a_smoke = ["Smoke", "A column of it. Any size, any colour, on and off by a signal"],
	a_steamjet = ["Steam jet", "Out of a pipe, a grate or a wall. Turn it and tilt it"],
	a_sparks = ["Sparks", "A broken cable that spits"],
	a_embers = ["Embers", "Glowing bits drifting up"],
	a_dustfall = ["Falling dust", "Trickles out of the ceiling"],
	a_drip = ["Dripping water", "Drop by drop, with a splash"],
	a_bleed = ["Dripping blood", "Something is lying up there"],
	a_flies = ["Flies", "Over whatever has been dead a while"],
	a_leaves = ["Blown leaves", "They tumble along with the wind"],
	a_fireflies = ["Fireflies", "Small lights that wander about"],
	a_mist = ["Creeping mist", "Low over the ground, spreads out"],
	a_confetti = ["Confetti", "Somebody was celebrating"]}
const LOGIC := {
	s_counter = ["Counter", "Sends its signal once it has heard enough of them. Three levers for one door"],
	s_clock_ = ["Clock", "Sends its signal again and again, every so many seconds"],
	s_delay = ["Delay", "Hears a signal, waits, sends its own"],
	s_dice = ["Dice", "Hears a signal and sends one of up to three, nobody knows which"],
	s_gate_ = ["Lock for signals", "Lets a signal through only while it is open. A second signal opens and shuts it"]}
const INKS := {black = Color(.05, .048, .045), grey = Color(.3, .29, .28), white = Color(.78, .8, .82), brown = Color(.3, .2, .11), red = Color(.55, .05, .03), orange = Color(.7, .27, .05), yellow = Color(.65, .55, .1), green = Color(.2, .5, .12), blue = Color(.12, .27, .62), purple = Color(.36, .12, .52), pink = Color(.75, .3, .5)}
var g: Node
var tale: Tale
var air: Array = []
var bars: Array = []
var fields: Array = []
var speakers: Array = []
var logic: Array = []
static func is_air(k: String) -> bool: return AIR.has(k)
static func is_logic(k: String) -> bool: return LOGIC.has(k)
static func mine(k: String) -> bool: return k in AREAS or AIR.has(k) or LOGIC.has(k) or k == "a_sound"
## Does it take a signal?
static func hears(k: String) -> bool: return mine(k) and k != "ceil"
func place(t: Dictionary) -> bool:
	if not mine(t.k): return false
	var on: bool = not t.get("off", false)
	var p := Made.v2(t.p)
	if AIR.has(t.k): air.append({t = t, p = p, on = on, due = 0.0})
	elif t.k == "unseen": bars.append({t = t, on = on, cells = Tale.tiles(t), n = null, k = 1.0 if on else 0.0})
	elif t.k in ["push", "field"]: fields.append({t = t, on = on, r = Made.field(Made.rect(t)), due = 0.0})
	elif t.k == "a_sound": speakers.append({t = t, p = p, on = on, wait = .5})
	elif LOGIC.has(t.k): logic.append({t = t, on = on, n = 0, wait = [], due = float(t.get("every", 5)), used = false})
	return true
func begin() -> void:
	for b: Dictionary in bars:
		b.n = curtain(b.t, b.cells)
		if b.n: tale.m.room.add_child(b.n); dim(b)
	if not bars.is_empty(): fence()
## What of the floor is barred, for whom: 1 for him, 2 for monsters, 4 for shots.
static func veto(t: Dictionary) -> int: return int(t.get("him", true)) + 2 * int(t.get("them", true)) + 4 * int(t.get("shots", false))
func fence() -> void:
	var o := PackedByteArray()
	o.resize(N * N)
	var some := false
	for b: Dictionary in bars:
		if not b.on: continue
		for c: Vector2i in b.cells:
			if c.x >= 0 and c.y >= 0 and c.x < N and c.y < N: o[c.x + c.y * N] |= veto(b.t); some = true
	g.level.veto = o if some else PackedByteArray()
	g.level.remake()
	g.clutter = -1
static var shader: Shader
## What there is to see of a barrier: nothing, a field of force, or glass. Along every edge of it.
static func curtain(t: Dictionary, cells: Array, always := false) -> Node3D:
	var look := int(t.get("look", 0)) if t.k == "unseen" else 0
	if look == 0 and not always: return null
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h := float(t.get("y", 2.5))
	for c: Vector2i in cells:
		for q: Vector2i in Coat.WAYS:
			if cells.has(c + q): continue
			var o := (Vector2(c) + Vector2(.5, .5) + Vector2(q) * .49) * T
			var s := Vector2(q.y, -q.x) * T / 2
			var a := Tale.v3(o - s)
			var b := Tale.v3(o + s)
			var up := Vector3(0, h, 0)
			for w: Array in [[a, Vector2(0, 0)], [b, Vector2(1, 0)], [b + up, Vector2(1, 1)], [a, Vector2(0, 0)], [b + up, Vector2(1, 1)], [a + up, Vector2(0, 1)]]:
				st.set_normal(Vector3(q.x, 0, q.y))
				st.set_uv(w[1])
				st.add_vertex(w[0])
	if shader == null:
		shader = Shader.new()
		shader.code = "shader_type spatial; render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, unshaded; uniform vec3 hue : source_color = vec3(0.2, 0.6, 1.0); uniform int look = 1; uniform float on = 1.0; varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float hex(vec2 p) { p *= vec2(1.0, 1.1547); vec2 a = mod(p, vec2(1.0, 2.0)) - vec2(0.5, 1.0); vec2 b = mod(p + vec2(0.5, 1.0), vec2(1.0, 2.0)) - vec2(0.5, 1.0); vec2 q = dot(a, a) < dot(b, b) ? a : b; q = abs(q); return max(q.x, q.x * 0.5 + q.y * 0.75); }
void fragment() { float s = w.x + w.z; float edge = max(smoothstep(0.96, 1.0, UV.y), smoothstep(0.05, 0.0, UV.y)); vec3 c = hue; float a;
	if (look == 1) { float h = smoothstep(0.42, 0.5, hex(vec2(s, w.y) * 3.2)); float wave = pow(0.5 + 0.5 * sin(w.y * 2.6 - TIME * 2.4 + sin(s * 1.7 + TIME) * 0.8), 5.0); a = 0.1 + h * 0.34 + wave * 0.24 + edge * 0.6; c = hue * (1.1 + 1.6 * h + 1.4 * edge); }
	else if (look == 2) { float gl = smoothstep(0.93, 1.0, sin((s + w.y * 0.8) * 1.4)) * 0.18; a = 0.13 + gl + edge * 0.45; c = mix(vec3(0.6, 0.72, 0.75), hue, 0.25); }
	else { float d = step(0.5, fract((s + w.y) * 0.9)); a = 0.08 + 0.2 * d + edge * 0.5; }
	ALBEDO = c; ALPHA = clamp(a, 0.0, 0.9) * on; }"
	var m := ShaderMaterial.new()
	m.shader = shader
	var c: Color = Made.COLS.get(t.get("c", "blue"), Color.WHITE)
	if t.k == "ceil": c = Color(.35, .85, .8)
	elif look == 0: c = [Color(.5, .5, .5), Color(.3, .6, 1), Color(1, .3, .2), Color(1, .95, .85)][int(t.get("him", true)) + 2 * int(t.get("them", true))]
	m.set_shader_parameter("hue", c)
	m.set_shader_parameter("look", look)
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
func dim(b: Dictionary) -> void:
	b.n.visible = b.k > .01
	b.n.material_override.set_shader_parameter("on", b.k)
func hear(n: int) -> void:
	for q: Dictionary in air + speakers + fields:
		if int(q.t.get("on", 0)) == n:
			if q.t.k == "a_sound" and float(q.t.get("every", 0)) <= 0: say(q)
			else: q.on = not q.on
	for b: Dictionary in bars:
		if int(b.t.get("on", 0)) == n:
			b.on = not b.on
			fence()
			if int(b.t.get("look", 0)) > 0: Sfx.hit("it_lights_on" if b.on else "it_lights_out", Made.v2(b.t.p), -3)
	for q: Dictionary in logic:
		var t: Dictionary = q.t
		if t.k == "s_gate_" and int(t.get("key", 0)) == n: q.on = not q.on
		if int(t.get("on", 0)) != n: continue
		match t.k:
			"s_clock_":
				q.on = not q.on
				q.due = float(t.get("every", 5))
			"s_counter":
				if q.used and not t.get("again", false): continue
				q.n += 1
				if q.n >= int(t.get("n", 3)):
					q.n = 0
					q.used = true
					tale.send(t)
				elif t.get("tell", true): g.ui.say("%d of %d" % [q.n, int(t.get("n", 3))], 1.2)
			"s_delay": q.wait.append(float(t.get("secs", 3)))
			"s_gate_": if q.on: tale.send(t)
			"s_dice":
				var L: Array = ["sends", "b", "c"].filter(func(k: String) -> bool: return int(t.get(k, 0)) > 0)
				if not L.is_empty(): tale.m.wire(int(t[L.pick_random()]))
func say(q: Dictionary) -> void:
	Sfx.hit(str(q.t.get("w", "it_creak")), q.p, float(q.t.get("loud", 0)), randf_range(.96, 1.04))
func run(d: float) -> void:
	var pl: Player = g.player
	for q: Dictionary in air:
		if q.on and q.p.distance_squared_to(pl.p) < 38 * 38: puff(g.fx, q, d)
	for b: Dictionary in bars:
		var to := 1.0 if b.on else 0.0
		if b.k != to:
			b.k = move_toward(b.k, to, d * 3)
			if b.n: dim(b)
	for q: Dictionary in speakers:
		if float(q.t.get("every", 0)) <= 0 or not q.on: continue
		q.wait -= d
		if q.wait <= 0:
			q.wait = float(q.t.every) * randf_range(.8, 1.2)
			say(q)
	for q: Dictionary in logic:
		if q.t.k == "s_clock_" and q.on:
			q.due -= d
			if q.due <= 0:
				q.due += maxf(.5, float(q.t.get("every", 5)))
				tale.send(q.t)
		for i in range(q.wait.size() - 1, -1, -1):
			q.wait[i] -= d
			if q.wait[i] <= 0:
				q.wait.remove_at(i)
				tale.send(q.t)
	for q: Dictionary in fields:
		if not q.on: continue
		var him: bool = q.t.get("him", true) and pl.hp > 0 and q.r.has_point(pl.p)
		var them: Array = g.horde.mons.filter(func(o: Horde.Mon) -> bool: return not o.dead and q.r.has_point(o.p)) if q.t.get("them", true) else []
		if q.t.k == "push":
			var u := Tale.facing(q.t) * float(q.t.get("s", 4))
			if him: pl.push += u * d * 6.0
			for o: Horde.Mon in them: o.push += u * d * 6.0 / maxf(1, sqrt(o.k.mass))
			if randf() < d * minf(18, q.r.get_area() * .12):
				var a: Vector2 = q.r.position + Vector2(randf(), randf()) * q.r.size
				g.fx.puff(Tale.v3(a, randf_range(.2, 1.8)), .16, Color(.7, .7, .68, .1), .8, Tale.v3(u * 1.4))
		else:
			q.due -= d
			if q.due > 0: continue
			q.due = .5
			var n := float(q.t.get("n", -10)) / 2
			if him:
				if n < 0: pl.hurt(-n, pl.p)
				else: pl.hp = minf(pl.top, pl.hp + n)
			for o: Horde.Mon in them:
				if n < 0: g.horde.hurt(o, -n, Vector3(), Tale.v3(o.p, 1), "hit")
## One moment of smoke, sparks and the like. The map maker shows them with this too.
static func puff(fx: Fx, q: Dictionary, d: float) -> void:
	var t: Dictionary = q.t
	var beat := float(t.get("beat", 0))
	if beat > 0:
		q.due += d
		if fposmod(q.due, beat) > beat * .45: return
	var s := float(t.get("s", 1.0))
	var much := float(t.get("e", 2)) / 2
	var c: Color = INKS.get(str(t.get("c", "grey")), Color(.3, .3, .3))
	var y := float(t.get("y", 0.0))
	var at: Vector2 = q.p
	var u := Tale.facing(t)
	var r := func(k: float) -> Vector2: return Vector2(randfn(0, k), randfn(0, k))
	match t.k:
		"a_smoke":
			if randf() < d * 13 * much: fx.puff(Tale.v3(at + r.call(.16 * s), y + .1), .42 * s, Color(c, .42), 2.2 + s * .7, Vector3(randfn(0, .12), 1.25 + .35 * s, randfn(0, .12)))
		"a_steamjet":
			for i in 2: if randf() < d * 26 * much: fx.puff(Tale.v3(at, y + .1), .17 * s, Color(.85, .88, .9, .32), .7, (Tale.v3(u) * float(t.get("tilt", 1)) + Vector3.UP * (1 - float(t.get("tilt", 1)))) * randf_range(3.5, 5.5) * s)
		"a_sparks":
			if randf() < d * 1.6 * much:
				fx.sparks(Tale.v3(at, y), Vector3.UP * .4 + Tale.v3(u) * .3, int(10 * s) + 4, Color(1, .72, .3), 4.5)
				fx.flash(Tale.v3(at, y + .1), Color(.7, .8, 1), 2.5 * s, .1, 5 * s)
				Sfx.hit("it_static", at, -16, randf_range(1.4, 2))
		"a_embers":
			if randf() < d * 16 * much: fx.spawn(fx.glow, Tale.v3(at + r.call(.7 * s), y + .1), Vector3(randfn(0, .3), randf_range(.7, 1.6), randfn(0, .3)), randf_range(.012, .03), randf_range(1.6, 3.2), Color(1, .38, .07), 0, 0, -.1, .2, 0, 2.5)
		"a_dustfall":
			if randf() < d * 20 * much: fx.spawn(fx.smoke, Tale.v3(at + r.call(.2 * s), maxf(y, .5)), Vector3(0, -.6, 0), .07 * s, 1.5, Color(.42, .37, .3, .4), 1, 0, 1.2, .3, 1.4)
		"a_drip", "a_bleed":
			var col := Color(.45, .55, .62, .8) if t.k == "a_drip" else Color(.42, .012, .01)
			q.due += d * much
			if q.due > .55:
				q.due = randf_range(0, .3)
				var top := maxf(y, .4)
				var p: Vector2 = at + r.call(.05 * s)
				var fall := sqrt(2 * top / 12.0)
				fx.spawn(fx.mix, Tale.v3(p, top), Vector3(0, -.05, 0), .022 * s, fall, col, 0, .04, 12)
				for i in 4: fx.spawn(fx.mix, Tale.v3(p, .03), Vector3(randfn(0, .5), randf_range(.5, 1.1), randfn(0, .5)), .011 * s, .22, col, 0, .01, 9)
				if t.k == "a_bleed" and randf() < .3: fx.splat(p.x, p.y, randf_range(.12, .3) * s)
				Sfx.hit("it_clock", p, -26, randf_range(1.7, 2.3))
		"a_flies":
			if randf() < d * 26 * much: fx.spawn(fx.mix, Tale.v3(at + r.call(.35 * s), y + .5 + randf() * .7), Vector3(randfn(0, 1.5), randfn(0, .8), randfn(0, 1.5)), .009, .5, Color(.012, .012, .014), 0, .004, 0, 2)
		"a_leaves":
			if randf() < d * 9 * much:
				var L: Color = [Color(.45, .2, .04), Color(.38, .27, .05), Color(.3, .09, .03)].pick_random()
				fx.spawn(fx.mix, Tale.v3(at + r.call(1.4 * s), y + randf() * 1.4), Tale.v3(u) * randf_range(1.5, 3.4) + Vector3(0, randfn(.2, .4), 0), randf_range(.03, .05), randf_range(1.6, 2.6), L, 3, 0, .7, .1)
		"a_fireflies":
			if randf() < d * 5 * much: fx.spawn(fx.glow, Tale.v3(at + r.call(1.6 * s), y + .3 + randf() * 1.5), Vector3(randfn(0, .3), randfn(0, .15), randfn(0, .3)), .016, 2.2, Color(.7, 1, .25), 0, 0, 0, 0, 0, 1.6)
		"a_mist":
			if randf() < d * 9 * much: fx.puff(Tale.v3(at + r.call(.8 * s), y + .15), .95 * s, Color(c, .13), 4.0, Vector3(randfn(0, .4), .02, randfn(0, .4)))
		"a_confetti":
			if randf() < d * 30 * much: fx.spawn(fx.mix, Tale.v3(at + r.call(.9 * s), maxf(y, .5)), Vector3(randfn(0, .4), -.5, randfn(0, .4)), randf_range(.018, .034), 2.4, Color.from_hsv(randf(), .8, .8), 3, 0, .5, .6)
