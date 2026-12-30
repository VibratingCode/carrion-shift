class_name Story extends Node3D
## What makes a stage of the campaign more than a floor with nests on it: the yard outside, and the way back up.
## The order: the front gate, four floors down, the womb, the same four floors up, the long road.
const ORDER := [[8, 0], [0, 0], [1, 0], [2, 0], [3, 0], [4, 0], [3, 1], [2, 1], [1, 1], [0, 1], [9, 1]]
const HARD := {8: .85, 9: 2.3}
const YARD := [{gnawer = 7, husk = 5}, {gnawer = 10, husk = 8, skitter = 3}]
var g: Node
var up := false # climbing
var yard := 0
var lights: Array = [] # {n, cone, prop, c, t, hot, wait, on}
var drops_: Node3D
var bolt := 0.0
var bolt_cd := 6.0
var tide := -99.0
var flood: MeshInstance3D
var far_: PackedInt32Array
var hatch := 0.0
var vent := 3.0
var hold := -1.0
var told := false
static func step_of(i: int, leg: int) -> int:
	for k in ORDER.size():
		if ORDER[k][0] == i and ORDER[k][1] == leg: return k
	return 1
static func after(i: int, leg: int) -> Array: return ORDER[mini(step_of(i, leg) + 1, ORDER.size() - 1)]
static func hardness(i: int, leg: int) -> float: return HARD[i] if HARD.has(i) else 2.35 + .12 * (3 - i) if leg == 1 else 1 + i * .45
func clear() -> void:
	for l: Dictionary in lights: l.n.queue_free(); l.cone.queue_free()
	lights.clear(); if drops_: drops_.queue_free(); drops_ = null
	if flood: flood.queue_free(); flood = null
	up = false; yard = 0; tide = -99; hold = -1; bolt = 0; told = false
func open_air() -> void: drops_ = Outside.rain(); add_child(drops_)
func begin() -> void:
	if g.idx == 8:
		open_air(); g.level.den = ""; var m: Horde.Mon = g.bosses.call_up("maw", Vector2(40, 5.4), true); m.yaw = 0; g.boss = null; m.b.act = "asleep"; m.b.open = .2
		for x in [-1, 1]:
			var h: Horde.Mon = g.horde.add("part", m.p + Vector2(x * 4.9, 1.9), false); h.b = {boss = m, of = "aL" if x > 0 else "aR"}
		for q in [Vector2(20, 49), Vector2(60, 57), Vector2(61, 31), Vector2(19, 39)]: tower(q)
		g.drop("w_shotgun", g.player.p + Vector2(2.4, -2), 36); g.drop("w_rattler", g.level.spot(1, 1), 200); g.drop("ammo", g.level.spot(2, 1), 1); g.drop("med", g.level.spot(2, 1), 30)
		for r in 3: for k in 4: g.prop("barrel" if k % 2 else "crate", g.level.spot(r, 1.0), 25)
		for i in g.level.seen.size(): g.level.seen[i] = true
		for k in 5: g.later(2.0 + k * .8, "gnawer" if k % 2 else "husk", Vector2(-1, 0), 0)
	elif up:
		g.exit_open = true; g.level.unlock(); g.level.flow(g.player.p); far_ = g.level.dist.duplicate(); make_flood(); g.ui.say("It is coming up after you. Climb", 3)
		for k in 46: var p: Vector2 = g.level.spot(randi() % 9, .4); g.fx.splat(p.x, p.y, randf_range(.6, 2.2), false, .6)
		if g.idx == 3: for l: Node in g.get_tree().get_nodes_in_group("lamps"): l.set_meta("out", 1 if randf() < .16 else 0); if l.get_meta("out") == 1: l.light_color = Color(1, .12, .06)
	elif g.idx < 4 and g.level.den == "stoker": for p in [Vector2(4, 4), Vector2(20, 4), Vector2(4, 20), Vector2(20, 20)]: g.prop("coolant", Vector2(54, 54) + p, 60)
func tower(p: Vector2) -> void:
	g.prop("tower", p, 90); if g.props.is_empty() or g.props[-1][0] != "tower": return
	var n := SpotLight3D.new(); n.light_color = Color(.85, .93, 1); n.light_energy = 16; n.spot_range = 30; n.spot_angle = 11; Lib.casts(n); n.light_volumetric_fog_energy = 5; add_child(n); n.position = Vector3(p.x, 6.6, p.y)
	var c := Vfx.node("maw_beam", Forge.lathe([[0, .25], [1, 1.0]], 30)); add_child(c); lights.append({n = n, cone = c, prop = g.props[-1], c = p, t = randf() * 9, hot = 0.0, wait = 0.0, at = p + Vector2(0, 3), seen = 0.0})
func run(d: float) -> void:
	weather(d)
	if g.idx == 8: outside(d)
	elif up: climb(d)
	else: g.bosses.watch()
func weather(d: float) -> void:
	if drops_ == null: return
	drops_.material_override.set_shader_parameter("at", g.focus if g.seen() == 0 else g.cam.position); drops_.material_override.set_shader_parameter("wide", 34.0 if g.seen() == 0 else 26.0); bolt_cd -= d; bolt = maxf(0, bolt - d * 2.6)
	if not g.level.plan.is_empty() and Skies.kind(g.level) not in Skies.STORMS or not g.level.plan.is_empty() and not g.level.airy(): bolt = 0; return
	if bolt_cd < 0: bolt_cd = randf_range(8, 20); bolt = 1.0; get_tree().create_timer(randf_range(.4, 1.6)).timeout.connect(func() -> void: Sfx.play("it_thunder", -5, randf_range(.8, 1.1)))
	var k := bolt * (.5 + .5 * sin(bolt * 40)); if g.level.plan.is_empty() or g.level.sky(): g.sun.light_energy = (.42 if g.level.plan.is_empty() else float(Skies.now(g.level)[1])) + 2.6 * k
	if Skies.sky_: Skies.sky_.sky_material.set_shader_parameter("bolt", snappedf(k, .25))
	Outside.sky().sky_material.set_shader_parameter("bolt", snappedf(k, .25))
	if g.idx == 8 and randf() < d * 40: var p: Vector2 = Vector2(g.focus.x, g.focus.z) + Vector2(randf_range(-12, 12), randf_range(-12, 12)); if not g.level.solid(p.x, p.y) and not g.level.covered(p): g.fx.spawn(g.fx.mix, Vector3(p.x, .03, p.y), Vector3(0, .9, 0), .03, .16, Color(.4, .46, .55, .5), 0, .03, 9)
func alive() -> int: return g.horde.mons.filter(func(m: Horde.Mon) -> bool: return m.kind not in ["maw", "part"]).size()
func outside(d: float) -> void:
	var pl: Player = g.player
	if yard < 3 and g.clock > 6 and g.queue.is_empty() and alive() == 0:
		g.level.open_gate(yard); g.clutter = -1; Sfx.play("open", 0, .7); Sfx.play("alarm", -14, 1.2); yard += 1
		g.ui.say(["The first gate is open", "One more", "That is not a door"][yard - 1], 2.4)
		if yard < 3: for kind: String in YARD[yard - 1]: for q: int in YARD[yard - 1][kind]: g.later(.2 + q * .22, kind, Vector2(-1, 0), yard)
		if yard == 2: g.later(3, "spitter", Vector2(-1, 0), 2); g.later(9, "reaver", Vector2(-1, 0), 2)
	for m: Horde.Mon in g.horde.mons:
		if m.kind == "maw" and m.b.act == "asleep" and (yard == 3 and pl.p.y < 22):
			g.boss = m; g.bosses.act(m, "wake"); g.ui.herald(Bosses.WHO.maw.name, Bosses.WHO.maw.line); Sfx.play("it_boss_maw", 3); g.shake(.9)
		elif m.kind == "maw" and m.b.act == "asleep": m.b.t = -1.0
	for l: Dictionary in lights.duplicate():
		if not l.prop in g.props: l.n.queue_free(); l.cone.queue_free(); lights.erase(l); g.fx.boom(Vector3(l.c.x, 1, l.c.y), 2.5); Sfx.hit("glass", l.c, 2); continue
		l.t += d; l.hot = maxf(0, l.hot - d); l.wait -= d; var want: Vector2 = l.c + Vector2(sin(l.t * .5) * 11, cos(l.t * .33) * 7) + (Vector2(40, l.c.y) - l.c) * .45
		if l.hot > 0: want = pl.p
		l.at = l.at.lerp(want, minf(1, d * (2.4 if l.hot > 0 else 1.2))); var o := Vector3(l.c.x, 6.6, l.c.y); var e := Vector3(l.at.x, 0, l.at.y); l.n.look_at_from_position(o, e, Vector3.UP); var far := o.distance_to(e)
		l.cone.global_transform = Transform3D(Basis.looking_at(-(e - o).normalized(), Vector3.UP) * Basis.from_scale(Vector3(1.9, 1.9, far)), o); l.n.light_color = Color(1, .25, .15) if l.hot > 0 else Color(.85, .93, 1); l.cone.set_instance_shader_parameter("tint", l.n.light_color)
		if l.at.distance_to(pl.p) < 2.2 and pl.hp > 0 and l.wait <= 0: l.seen += d
		else: l.seen = maxf(0, l.seen - d)
		if l.seen > .3:
			l.seen = 0.0; l.hot = 3.5; l.wait = 11.0; g.horde.note("spotted"); g.ui.say("Spotted", 1.2); Sfx.play("alarm", -7, 1.3)
			for k in 6: var a := randf() * TAU; g.later(.5 + k * .15, ["gnawer", "husk", "gnawer"][k % 3], g.level.slide(pl.p + Vector2(cos(a), sin(a)) * 10, .5))
## ---------- the way up ----------
func make_flood() -> void:
	var im := Image.create(80, 80, false, Image.FORMAT_RF); var v := PackedFloat32Array(); v.resize(6400); for i in 6400: v[i] = far_[i]
	for pass_ in 2:
		var o := v.duplicate(); for y in range(1, 79): for x in range(1, 79):
			var i := x + y * 80; if v[i] > 9000: o[i] = minf(minf(v[i - 1], v[i + 1]), minf(v[i - 80], v[i + 80])) + 1
		v = o
	im.set_data(80, 80, false, Image.FORMAT_RF, v.to_byte_array()); flood = MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(80, 80); pm.subdivide_width = 239; pm.subdivide_depth = 239; flood.mesh = pm; flood.position = Vector3(40, 0, 40); flood.custom_aabb = AABB(Vector3(-41, -1, -41), Vector3(82, 4, 82)); flood.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/tide.gdshader"); m.set_shader_parameter("far", ImageTexture.create_from_image(im)); m.set_shader_parameter("acid", 1.0 if g.idx == 1 else 0.0); flood.material_override = m; add_child(flood); tide = -16
func reach(p: Vector2) -> int: return far_[clampi(int(p.x), 0, 79) + clampi(int(p.y), 0, 79) * 80]
func climb(d: float) -> void:
	var pl: Player = g.player; var me := reach(pl.p); var gap := me - tide; var top: int = reach(g.level.goal)
	tide += d * (1.7 if gap > 34 else 1.0 if gap > 18 else .55); if hold >= 0: tide = minf(tide, top - 7.0)
	flood.material_override.set_shader_parameter("front", tide)
	if gap < 0 and pl.hp > 0 and pl.air <= 0: pl.hurt((17 if g.idx == 1 else 12) * d, pl.p, true); pl.snare = maxf(pl.snare, .15); if randf() < d * 9: Sfx.hit("acid_hit" if g.idx == 1 else "squelch", pl.p, -6)
	hatch -= d
	if hatch < 0 and g.horde.mons.size() < 46:
		hatch = 2.6
		for k in 60: # climbs out of the edge of it, somewhere close
			var p := pl.p + Vector2(randf_range(-15, 15), randf_range(-15, 15)); if absf(reach(p) - tide) > 3 or not g.level.roomy(p, .6) or p.distance_to(pl.p) < 4: continue
			for q in 2: g.later(q * .2, g.brood(), g.level.slide(p + Vector2(q, 0), .5))
			g.fx.spray(Vector3(p.x, .3, p.y), Vector3.UP, 20, 5); break
	if g.idx == 2:
		vent -= d; if vent < 0: vent = randf_range(.9, 2.0); for k in 2: var p: Vector2 = g.level.slide(pl.p + pl.v * .7 + Vector2(randfn(0, 2.4), randfn(0, 2.4)), .5); g.bosses.ring(p, 1.7, 1.15, 13 / g.bosses.pw(), "steam")
	if g.idx == 0:
		if hold < 0 and not told and pl.p.distance_to(g.level.goal) < 5: told = true; hold = 40.0; g.ui.say("The shutter is stuck. Hold on", 2.8); Sfx.play("it_horn", -4, .6); g.exit_open = false; g.level.sham(false)
		if hold > 0:
			var was := hold; hold -= d
			if int(was / 4) != int(hold / 4): for k in 7: g.later(k * .15, g.brood() if k else ["reaver", "marrow", "spitter"].pick_random(), Vector2(-1, 0), [1, 3, 0][k % 3])
			if hold <= 0: hold = -1; g.exit_open = true; g.level.unlock(); g.ui.say("Go", 2); Sfx.play("open", 0)
func ready_to_leave() -> bool: return not up or g.idx != 0 or told and hold < 0
