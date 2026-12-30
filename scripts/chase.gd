class_name Chase extends Node3D
## The way out. Something drives, you hold the gun, and everything that is left comes after you.
const WAVES := [[3, "gnawer", 13, 0.22], [11, "skitter", 10, 0.3], [18, "gnawer", 13, 0.15], [20, "husk", 7, 0.45], [28, "reaver", 4, 0.75], [30, "gnawer", 11, 0.19], [38, "marrow", 6, 0.6], [40, "skitter", 11, 0.22], [49, "brute", 3, 1.88], [51, "gnawer", 13, 0.22], [60, "spitter", 6, 0.6], [62, "reaver", 6, 0.68], [71, "gnawer", 25, 0.12], [80, "brute", 3, 1.12], [82, "skitter", 13, 0.22], [84, "marrow", 4, 0.6]]
const V := 17.0
const RIDES := {truck = ["Technical", "A pickup with a fifty on the bed. Low, loud, and they can reach you. Your grenades are fuel drums."], bird = ["Kite 2", "A helicopter with a minigun in the door. Higher up, until they start hanging off it. Your grenades are rockets."]}
var g: Node
var on := false
var ride := "truck"
var node: Node3D
var gun: Node3D
var mount := Vector3()
var home := Vector3(40, 0, 60)
var at := Vector3()
var t := 0.0
var speed := V
var spin := 0.0
var heat := 0.0
var jam := false
var cd := 0.0
var big := 0.0 # seconds until the second trigger is ready
var fired := 0.0
var sway := 0.0
var swerve := 0.0
var todo: Array = []
var bits: Array = [] # scenery
var road: ShaderMaterial
var land: ShaderMaterial
var lamp: SpotLight3D
var shots: Array = [] # drums and rockets: [node, pos, vel, seconds, radius, harm]
var over := -1.0
var boss_in := false
var deck := .95
var props: Array = []
func clear() -> void:
	on = false; for n in get_children(): n.queue_free()
	node = null; bits.clear(); shots.clear(); todo.clear(); over = -1; boss_in = false; props.clear()
## Both rides wait in the yard while you make up your mind.
func offer() -> void:
	clear(); g.state = "choose"; g.story.open_air(); var a := Rides.technical(); a.position = Vector3(37.4, 0, 40); a.rotation.y = .75; add_child(a); var b := Rides.bird(); b.position = Vector3(43.6, 0, 38.2); b.rotation.y = -.5; add_child(b); ground(); props = [a, b]
	for q in [[Vector3(35, 4.5, 45), Color(1, .8, .55), 9.0], [Vector3(47, 5, 45), Color(.7, .85, 1), 9.0], [Vector3(41, 6, 33), Color(1, .35, .15), 14.0]]: var l := OmniLight3D.new(); l.position = q[0]; l.light_color = q[1]; l.light_energy = q[2]; l.omni_range = 16; Lib.casts(l, q[2] < 10); add_child(l)
	g.cam.near = .1; g.cam.fov = 40; g.cam.position = Vector3(40.4, 2.7, 53.5); g.cam.look_at(Vector3(40.4, 1.5, 40)); g.player.p = Vector2(-50, -50); g.ui.pick_ride()
func ground() -> void:
	for q in [[420.0, -.03, false], [11.0, 0.0, true]]:
		var pm := PlaneMesh.new(); pm.size = Vector2(q[0], 420); var m := ShaderMaterial.new(); m.shader = load("res://shaders/road.gdshader"); m.set_shader_parameter("tar", 1.0 if q[2] else 0.0); m.set_shader_parameter("tiles", load("res://textures/floor_out.png")); m.set_shader_parameter("bump", load("res://textures/floor_out_n.png")); var n := MeshInstance3D.new(); n.mesh = pm; n.material_override = m; n.position = Vector3(40, q[1], 40); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
		if q[2]: road = m
		else: land = m
func start(id: String) -> void:
	clear(); ride = id; on = true; g.state = "play"; t = 0; speed = V; spin = 0; heat = 0; jam = false; big = 0; ground(); g.fx.wind = V
	node = Rides.technical() if id == "truck" else Rides.bird(); add_child(node); gun = node.get_node("gun"); mount = gun.position; deck = .95 if id == "truck" else .56; g.look = Vector2(base(), -.12)
	lamp = SpotLight3D.new(); lamp.light_energy = 13; lamp.spot_range = 62; lamp.spot_angle = 30; lamp.light_color = Color(1, .93, .8); Lib.casts(lamp); lamp.light_volumetric_fog_energy = .6; lamp.position = Vector3(0, .22, .1); lamp.rotation.y = PI; gun.add_child(lamp)
	if id == "truck": for x in [-.8, .8]: var l := OmniLight3D.new(); l.position = Vector3(x, 1.0, -3.1); l.light_color = Color(1, .1, .05); l.light_energy = 1.6; l.omni_range = 5; node.add_child(l)
	var pine := Outside.pine(); var bark := Outside.soft(Color(.055, .045, .04)); var rail := Smith.bar(.08, .3, 5.8, .01)
	for i in 7: # sixty metres of roadside each
		var c := Node3D.new(); add_child(c); c.position = Vector3(40, 0, -140 + i * 60); bits.append(c); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = pine; mm.instance_count = 54
		for k in 54: mm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, randf() * TAU) * Basis.from_scale(Vector3.ONE * randf_range(.7, 1.5)), Vector3((11 + pow(randf(), 1.6) * 46) * (1 if k % 2 else -1), -.1, randf() * 60)))
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = bark; c.add_child(n)
		for s in [-1, 1]: for k in 10: Smith.on(c, rail, "satin", Vector3(s * 5.9, .62, k * 6 + 3)); Smith.on(c, Smith.bar(.1, .8, .1, .01), "park", Vector3(s * 5.95, .35, k * 6))
		var s := 1 if i % 2 else -1; Smith.on(c, Forge.rod(.08, 7), "park", Vector3(s * 6.7, 3.5, 20), Vector3(PI / 2, 0, 0)); Smith.on(c, Smith.bar(2.2, .1, .1), "park", Vector3(s * 5.7, 7, 20)); Smith.on(c, Smith.bar(.7, .08, .3), "l_amber", Vector3(s * 4.8, 6.9, 20)); Smith.weld(c); n.reparent(c)
		var l := OmniLight3D.new(); l.position = Vector3(s * 4.6, 6.2, 20); l.light_color = Color(1, .72, .4); l.light_energy = 5; l.omni_range = 15; l.light_volumetric_fog_energy = 1.5; c.add_child(l)
		if i % 3 != 1: var w := Rides.technical(); w.position = Vector3(-s * 7.8, -.1, 40); w.rotation = Vector3(.1, randf() * 6, .25); c.add_child(w); w.get_node("gun").visible = false; var f := OmniLight3D.new(); f.position = Vector3(-s * 7.8, 1.6, 40); f.light_color = Color(1, .35, .08); f.light_energy = 5; f.omni_range = 11; c.add_child(f); c.set_meta("fire", Vector3(-s * 7.8, .8, 40))
	for w: Array in WAVES: for k: int in w[2]: todo.append([w[0] + k * float(w[3]), w[1]])
	if id == "bird": var c := OmniLight3D.new(); c.position = Vector3(-.2, 2.1, .1); c.light_color = Color(1, .3, .16); c.light_energy = 1.1; c.omni_range = 3; node.add_child(c)
	todo.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); place(0); g.ui.say("Hold them off", 2.6); Sfx.play("it_boss_matriarch", -4, .5); g.shake(.8); Outside.sky().sky_material.set_shader_parameter("burn", 1.6)
func base() -> float: return PI if ride == "truck" else PI * .64
func wide() -> float: return 1.35 if ride == "truck" else 1.15
func left() -> int: return todo.size() + g.horde.mons.size() + int(not boss_in)
## ---------- every frame ----------
func dir() -> Vector3: return Vector3(sin(g.look.x) * cos(g.look.y), sin(g.look.y), cos(g.look.x) * cos(g.look.y))
func place(d: float) -> void:
	t += d; var hung := 0; for m: Horde.Mon in g.horde.mons: if m.road.get("act", "") == "cling": hung += 1
	swerve = move_toward(swerve, 0, d * 1.2); sway = lerpf(sway, swerve, minf(1, d * 5)); var x := sin(t * .43) * 1.7 + sway
	if ride == "truck": at = Vector3(40 + x, .035 * absf(sin(t * 13)) + .02 * sin(t * 21), home.z); node.transform = Transform3D(Basis.from_euler(Vector3(.012 * sin(t * 9), cos(t * .43) * .05, .02 * sin(t * 7) + sway * .05)), at)
	else: at.x = 34.5 + x * 1.3; at.z = home.z; at.y = lerpf(at.y if at.y > 0 else 4.4, 4.4 + .35 * sin(t * .9) - .32 * hung, minf(1, d * 1.5) if d > 0 else 1.0); node.transform = Transform3D(Basis.from_euler(Vector3(.09, .03 * sin(t * .7), -.05 - .035 * hung + sway * .04 + .02 * sin(t * 1.3))), at); node.get_node("rotor").rotation.y += d * 26; node.get_node("tail").rotation.x += d * 40
	for i in 4: if node.has_node("w%d" % i): node.get_node("w%d" % i).rotation.x += d * speed / .42
	g.look.x = base() + clampf(wrapf(g.look.x - base(), -PI, PI), -wide(), wide()); g.look.y = clampf(g.look.y, -.95 if ride == "truck" else -1.35, .4); var u := dir(); var f := Vector2(u.x, u.z).normalized(); var piv: Vector3 = node.transform * mount
	gun.global_transform = Transform3D(Basis.looking_at(-u, Vector3.UP), piv - u * .05 * exp(-fired * 20)); if gun.has_node("barrels"): gun.get_node("barrels").rotation.z += d * spin * 40
	var pl: Player = g.player; var p := Vector2(piv.x, piv.z) - f * .95; pl.p = p; pl.v = Vector2(); pl.push = Vector2(); pl.aim = f; pl.yaw = g.look.x; pl.hips = 0; pl.target = p + f * 12; pl.snare = 0; pl.step = 0
func view() -> void:
	var pl: Player = g.player; var u := dir(); var s: float = g.shaken * g.shaken; var w: float = g.elapsed * 34; var y := at.y + deck + 1.64; g.shaken = maxf(0, g.shaken - pl.dt - .02)
	g.focus = Vector3(pl.p.x + u.x * 14, 0, pl.p.y + u.z * 14); g.cam.near = .05; g.cam.fov = lerpf(62, 96, g.opt.wide); g.cam.position = Vector3(pl.p.x, y, pl.p.y)
	if g.seen() == 1: g.cam.position += Vector3(-u.x * 2.3, .95 - u.y * 1.2, -u.z * 2.3) + Vector3(-u.z, 0, u.x).normalized() * .65
	g.cam.position += Vector3(sin(w) * .1, sin(w * 1.3 + 2) * .08, 0) * s; g.cam.rotation = Vector3(g.look.y + sin(w * 1.7) * s * .015, g.look.x + PI, node.rotation.z * (.6 if ride == "bird" else .3) * -cos(g.look.x))
	RenderingServer.global_shader_parameter_set("eye", g.cam.position); RenderingServer.global_shader_parameter_set("hero", g.cam.position + Vector3(0, -.01, 0)); RenderingServer.global_shader_parameter_set("veil", 0.0)
func run(d: float, fire: bool, second: bool) -> void:
	var pl: Player = g.player; place(d); fired += d; cd -= d; big = maxf(0, big - d); pl.flash = maxf(0, pl.flash - d * 6); pl.hurt_t = maxf(0, pl.hurt_t - d * 1.4); pl.kick = lerpf(pl.kick, 0, minf(1, d * 13)); pl.dt = d; pl.dash = 0
	if pl.hp <= 0: pl.fall = minf(1, pl.fall + d * 1.2); fire = false; second = false
	pl.calm += d; if pl.calm > 3 and pl.hp > 0 and pl.hp < pl.top * .8: pl.hp += 5 * d
	for m: ShaderMaterial in [road, land]: m.set_shader_parameter("run", t * speed)
	for c: Node3D in bits:
		c.position.z -= speed * d; if c.position.z < -200: c.position.z += 420
		if c.has_meta("fire") and absf(c.position.z - 20) < 70 and randf() < d * 30: g.fx.spawn(g.fx.glow, c.position + (c.get_meta("fire") as Vector3) + Vector3(randfn(0, .8), 0, randfn(0, .8)), Vector3(0, 2.4, -speed), .8, .5, Color(1, .4, .08), 3, 0, 0, 0, .8, 1)
	if ride == "truck" and randf() < d * 30: for x in [-.84, .84]: g.fx.puff(at + Vector3(x, .1, -2.3), .35, Color(.35, .4, .45, .3), .7)
	for c: Horde.Corpse in g.horde.dead.duplicate(): c.p.y -= speed * d; c.pool = 0; if c.p.y < 3: g.horde.dead.erase(c)
	# the big gun
	var mini := ride == "bird"; spin = move_toward(spin, 1.0 if fire and not jam else 0.0, d * 2.4); heat = maxf(0, heat - d * (.34 if not fire or jam else .06)); if jam and heat < .25: jam = false
	if fire and jam and cd <= 0: Sfx.play("nope", -10, 1, .4)
	pl.firing = false
	while fire and not jam and cd <= 0 and (not mini or spin >= .9):
		cd += .042 if mini else .088; pl.firing = true; fired = 0; pl.kick = .6; heat += .0072 if mini else .0165; round_(29.0 if mini else 64.0, mini)
		if heat >= 1: jam = true; heat = 1; g.ui.say("Overheated", 1.2); Sfx.play("it_vent", -6, 1.6)
	cd = maxf(cd, 0) if not fire else cd
	if randf() < d * 40 * maxf(0, heat - .4): g.fx.puff((gun.get_node("tip") as Node3D).global_position, .12, Color(.7, .7, .7, .3), .6)
	if second and big <= 0 and pl.hp > 0: other()
	run_shots(d); spawn(d)
	if over >= 0:
		over += d; speed = V * (1 + over * .1)
		if over > 4.5 and g.state == "play": g.finish(true)
## Straight from the middle of the screen, so what you point at is what you hit.
func along(o: Vector3, u: Vector3, m: Horde.Mon) -> float:
	var h: float = m.lib.meta.h * m.size * (.5 if m.crawl else 1.0); var c := Vector3(m.p.x, m.y + h * .5, m.p.y); var s := (c - o).dot(u); if s < .7: return -1.0
	var q := o + u * s; var n := Vector3(m.p.x, clampf(q.y, m.y, m.y + h), m.p.y); return s - m.k.r * .5 if q.distance_to(n) < m.k.r * 1.05 + .08 + s * .004 else -1.0
func round_(dmg: float, mini: bool) -> void:
	var u := (dir() + Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)) * (.008 if mini else .003)).normalized(); var o: Vector3 = g.cam.position; var tip: Vector3 = (gun.get_node("tip") as Node3D).global_position; var got := []
	for m: Horde.Mon in g.horde.mons: if not m.dead: var s := along(o, u, m); if s > 0: got.append([s, m])
	got.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); var far := 90.0; if u.y < -.01: far = minf(far, o.y / -u.y)
	for s: Array in shots: if s[4] > 4 and Geometry3D.get_closest_point_to_segment(s[1], o, o + u * far).distance_to(s[1]) < .6: s[3] = 0.0
	for a: Array in got.slice(0, 1 if mini else 3): if a[0] < far: g.horde.hurt(a[1], dmg * g.player.power, u, o + u * a[0], "bullet"); g.fx.spray(o + u * a[0], u * .5 + Vector3.UP * .3, 8, 6, a[1].k.ichor, .5, .06)
	if not got.is_empty() and (mini or got.size() < 3): far = minf(far, got[-1][0] if not mini else got[0][0])
	var e := o + u * far; g.fx.tracer(tip, e, Color(1, .75, .35) if not mini else Color(1, .5, .3), .03); g.fx.flash(tip, Color(1, .7, .3), 3.2, .05, 9); g.shake(.09 if mini else .16); g.items.board("carbine_brake", tip, .34 if mini else .5, .05); Sfx.play("it_mini" if mini else "it_fifty", -8, 1, .03)
	if e.y < .1 and far < 89: g.fx.puff(e, .3, Color(.25, .22, .2, .5), .6, Vector3(0, 2.4, 0)); g.fx.sparks(e, Vector3.UP * .3, 2)
	g.fx.casing(gun.global_position, Vector3(-u.z, 0, u.x), false)
func other() -> void:
	var u := dir(); var o: Vector3 = g.cam.position; var far := clampf(o.y / maxf(.04, -u.y), 5, 42); var to := Vector3(o.x + u.x * far, 0, o.z + u.z * far)
	if ride == "truck":
		big = 7; var n: Node3D = g.meshes.barrel.duplicate(); add_child(n); var a := at + Vector3(0, 1.6, -2.6); shots.append([n, a, Vector3((to.x - a.x) / .9, 5, (to.z - a.z) / .9), .9 + .2, 6.5, 520.0]); Sfx.play("dash", -3, .6)
	else:
		big = 9; for k in 4: var n := Node3D.new(); Smith.on(n, Smith.turn([[-.3, 0], [-.3, .05], [.2, .05], [.32, 0]], 14), "flare"); add_child(n); var a := at + Vector3(1.4, .6, .5 - k * .3); var q := to + Vector3(randfn(0, 1.6), 0, randfn(0, 1.6)); shots.append([n, a, (q - a).normalized() * 44, a.distance_to(q) / 44 + k * .13, 4.0, 250.0, k * .13]); Sfx.play("it_rocket", -3)
func run_shots(d: float) -> void:
	for s: Array in shots.duplicate():
		s[3] -= d
		if s.size() > 6 and s[6] > 0: s[6] -= d; s[0].position = s[1]; continue
		if s.size() == 6: s[2].y -= 12 * d
		s[1] += s[2] * d; s[1].y = maxf(s[1].y, .3); s[0].position = s[1] - (Vector3(0, .5, 0) if s.size() == 6 else Vector3())
		if s.size() == 6: s[0].rotation += Vector3(-9, 0, 1) * d
		else: s[0].look_at(s[1] - s[2]); g.fx.puff(s[1], .16, Color(.6, .6, .6, .5), .7); g.fx.spawn(g.fx.glow, s[1], Vector3(), .25, .08, Color(1, .6, .2), 2)
		if s[3] <= 0: shots.erase(s); s[0].queue_free(); g.horde.blast(Vector2(s[1].x, s[1].z), s[4], s[5], false)
func spawn(d: float) -> void:
	while not todo.is_empty() and todo[0][0] < t and g.horde.mons.size() < 48: var q: Array = todo.pop_front(); add(q[1])
	if todo.is_empty() and not boss_in and g.horde.mons.size() < 5: boss_in = true; var m: Horde.Mon = g.bosses.call_up("firstborn", Vector2(40, 12)); m.b.x = 0.0; m.b.taken = 0.0; m.b.act = "think"
func add(kind: String) -> Horde.Mon:
	var bird := ride == "bird"; var x := randf_range(-4.5, 4.5) if not bird else randf_range(3, 13); var m: Horde.Mon = g.horde.add(kind, Vector2(40 + x, 9 + randf() * 5), false); m.state = "run"
	m.road = {act = "run", x = x, sp = randf_range(4.2, 6.4) * ({brute = .8, reaver = 1.25, marrow = .9, spitter = .8}.get(kind, 1.0) as float), t = 0.0, f = 0.0, slot = Vector3(), cd = randf_range(.5, 2)}; m.yaw = 0; return m
const HANG := {truck = [Vector3(-.65, .55, -3.25), Vector3(.05, .6, -3.3), Vector3(.7, .55, -3.25), Vector3(1.35, .5, -1.7), Vector3(-1.35, .5, -1.7)], bird = [Vector3(1.8, -.9, -1.7), Vector3(1.85, -.95, -.9), Vector3(1.85, -.95, -.1), Vector3(1.8, -.9, .7)]}
func free_spot() -> Vector3:
	for q: Vector3 in HANG[ride]: if not g.horde.mons.any(func(m: Horde.Mon) -> bool: return m.road.get("act", "") in ["cling", "jump"] and m.road.slot == q): return q
	return Vector3()
func runner(m: Horde.Mon, d: float, _to: Vector2, _far: float) -> void:
	if m.road.is_empty(): m.dead = true; return
	var r := m.road; var pl: Player = g.player; var bird := ride == "bird"; r.t += d; r.cd -= d; var slow := lame_(m); var back := Vector2(at.x + (4.2 if bird else 0.0), at.z - (2.0 if bird else 4.4))
	match r.act:
		"run":
			m.t += d * {gnawer = 3.2, skitter = 2.7, husk = 2.6, reaver = 2.0, brute = 1.5, marrow = 2.4, spitter = 2.2}.get(m.kind, 2.4) * slow; r.f = Lib.frame("walk", m.t); var keep: float = {marrow = 13.0, spitter = 15.0, brute = 1.0}.get(m.kind, 1.2); var want := back.y - keep
			var v: float = (minf(r.sp, (want - m.p.y) * 1.5) if want > m.p.y else maxf(-6.0, (want - m.p.y))) if slow > .75 else -V * (1 - slow) * .8
			var x: float = lerpf(40 + r.x, back.x + r.x * (.25 if keep < 5 else .8), clampf(1 - (want - m.p.y) / 30, 0, 1)) + sin(r.t * 2.2 + m.hue * 40) * .9; m.p += Vector2(clampf((x - m.p.x) * 2.4, -5, 5), v) * d
			for o: Horde.Mon in g.horde.near(m.p, 1.6): if o != m: var q := m.p - o.p; var need: float = (m.k.r + o.k.r) * .9; if q.length_squared() < need * need and q.length() > .01: m.p += q.normalized() * (need - q.length()) * .3
			m.yaw = lerp_angle(m.yaw, clampf((x - m.p.x) * .25, -.6, .6), minf(1, d * 6)); if randf() < d * 5: g.fx.puff(Vector3(m.p.x, .08, m.p.y), .25, Color(.3, .32, .35, .3), .5)
			if m.p.y < 4: m.dead = true; return # left behind
			if pl.hp <= 0 or r.cd > 0: return
			if m.kind in ["marrow", "spitter"]:
				if m.p.y > want - 9 and m.arms < 2: r.cd = randf_range(2.2, 3.4); r.act = "aim"; r.t = 0.0
			elif m.p.y > want - .7: 
				if m.kind == "brute": r.act = "ram"; r.t = 0.0; Sfx.hit("roar", m.p, 2, .9)
				else:
					var s := free_spot(); if s == Vector3(): r.cd = .5
					else: r.act = "jump"; r.t = 0.0; r.slot = s; r.from = Vector3(m.p.x, 0, m.p.y); Sfx.hit(m.k.cry, m.p, -3, m.k.pitch)
		"jump":
			var e: Vector3 = node.transform * (r.slot as Vector3); var k := clampf(r.t / (.6 if bird else .42), 0, 1); var q: Vector3 = (r.from as Vector3).lerp(e, k); m.p = Vector2(q.x, q.z); m.y = q.y + sin(k * PI) * (1.6 if bird else .7); r.f = Lib.frame("atk", .3); if k >= 1: r.act = "cling"; r.t = 0.0; g.shake(.25); Sfx.hit("thud", m.p, 0)
		"cling":
			var e: Vector3 = node.transform * (r.slot as Vector3); m.p = Vector2(e.x, e.z); m.y = e.y; var u := pl.p - m.p; m.yaw = lerp_angle(m.yaw, atan2(u.x, u.y), minf(1, d * 9)); r.f = Lib.frame("atk", fposmod(r.t, 1.0))
			if int(r.t + .5) != int(r.t - d + .5) and pl.hp > 0: pl.hurt((m.k.dmg as float) * .55 * maxf(.3, 1 - .4 * m.arms), m.p); Sfx.hit("claw", m.p, -3)
			if m.legs > 1 or m.crawl: r.act = "run"; m.y = 0
		"aim":
			r.f = Lib.frame("atk", clampf(r.t / 1.0, 0, 1)); m.p.y += -d * .5; m.t += d
			if r.t > .5 and not m.struck: m.struck = true; shoot(m)
			if r.t > 1: r.act = "run"; m.struck = false
		"ram":
			m.t += d * 2.2; r.f = Lib.frame("walk", m.t) if r.t < .5 else Lib.frame("atk", .5); if r.t < .55: m.p.y += d * 5
			elif not m.struck: m.struck = true; g.shake(.9); swerve = 2.4 * (1 if randf() < .5 else -1); Sfx.hit("crush", m.p, 5, .7); g.fx.sparks(Vector3(m.p.x, 1, m.p.y + 1), Vector3.UP, 30); pl.hurt(13 if not bird else 6, m.p)
			else: m.p.y -= d * 9
			if r.t > 1.5: r.act = "run"; r.cd = 2.5; m.struck = false
func lame_(m: Horde.Mon) -> float: return (1 - m.ice * .5) * (.2 if m.crawl or m.blind > 0 else 1.0 - .5 * m.legs / Horde.LEGS[m.kind] if Horde.LEGS.has(m.kind) else 1.0)
func shoot(m: Horde.Mon) -> void:
	var a := Vector3(m.p.x, 1.3, m.p.y); var e: Vector3 = Vector3(g.player.p.x, at.y + deck + 1.1, g.player.p.y) + Vector3(randfn(0, .4), 0, 0)
	if m.kind == "spitter": var k := a.distance_to(e) / 13.0; g.horde.shots.append([a, Vector3((e.x - a.x) / k, (e.y - a.y + 6 * k * k) / k, (e.z - a.z) / k), "acid", 12.0, 0.0]); Sfx.hit("spit", m.p, 2)
	else: g.horde.shots.append([a, (e - a).normalized() * 12, "clot", 12.0, 0.0]); Sfx.hit("marrow", m.p, 0)
## ---------- the last one ----------
func wound(m: Horde.Mon, dmg: float, dir_: Vector3, how: String) -> float:
	if randf() < .3:
		var c: Array = m.b.part.keys().filter(func(k: String) -> bool: return m.b.part[k] > 0)
		if not c.is_empty(): var k: String = c.pick_random(); m.b.part[k] -= dmg * 2.2; if m.b.part[k] <= 0: g.bosses.lose(m, k, dir_); m.b.slow = m.b.get("slow", 0.0) + .5; if m.b.act != "ride": fall(m)
	m.b.taken += dmg; return dmg
func fall(m: Horde.Mon) -> void: m.b.act = "fall"; m.b.t = 0.0; m.b.taken = 0.0; g.horde.note("shaken off"); Sfx.hit("it_boss_firstborn", m.p, 0, 1.3)
func lead(m: Horde.Mon, d: float, _to: Vector2, _far: float) -> void:
	var b: Dictionary = m.b; b.t += d; m.t += d; var pl: Player = g.player; var bird := ride == "bird"; var tail := Vector2(at.x + (4.6 if bird else 0.0), at.z - (1.0 if bird else 5.2)); b.f = Lib.frame("walk", m.t * 1.55)
	match b.act:
		"think":
			var want := Vector2(tail.x + sin(m.t * 1.3) * 3.4, tail.y - 9 - 3 * sin(m.t * .7)); m.p += (want - m.p).limit_length(7) * d * 1.5; m.yaw = lerp_angle(m.yaw, clampf((want.x - m.p.x) * .15, -.5, .5), d * 5); m.y = move_toward(m.y, 0, d * 8)
			if b.t > 2.2 + b.get("slow", 0.0) and m.p.y > tail.y - 14 and pl.hp > 0: b.act = ["leap", "swipe", "leap", "howl"].pick_random(); b.t = 0.0; b.hit = false
		"howl":
			b.f = Lib.frame("two", b.t / 1.3); m.p.y -= d * 2; if b.t > .5 and not b.hit: b.hit = true; Sfx.play("it_boss_firstborn", 2, .9); g.shake(.5); for k in 5: add("gnawer" if k % 3 else "skitter")
			if b.t > 1.3: b.act = "think"; b.t = 0.0
		"swipe":
			var side := 1 if m.p.x > at.x or bird else -1; var want := Vector2(at.x + side * (3.4 if not bird else 4.0), at.z - 2.5); m.p += (want - m.p).limit_length(9) * d * 1.6
			if b.t > 1.1: b.f = Lib.frame("two", (b.t - 1.1) / .8)
			if b.t > 1.5 and not b.hit: b.hit = true; swerve = -side * 3.0; g.shake(.9); Sfx.hit("crush", m.p, 5); if m.p.distance_to(Vector2(at.x, at.z)) < 6.5: pl.hurt(15 * g.bosses.pw() * .8, m.p)
			if b.t > 2: b.act = "think"; b.t = 0.0
		"leap": # it sinks onto its haunches first
			if b.t < .75:
				b.f = Lib.frame("atk", .15 + .05 * sin(b.t * 30)); b.from = Vector3(m.p.x, 0, m.p.y)
				if not b.hit: b.hit = true; b.taken = 0.0; g.ui.say("It is going to jump", 1.0); Sfx.hit("roar", m.p, 3, .6)
			else:
				var k := clampf((b.t - .75) / .65, 0, 1); var e := Vector3(tail.x, at.y + (.4 if not bird else -2.4), tail.y + (1.0 if not bird else 0.0)); var q: Vector3 = (b.from as Vector3).lerp(e, k); m.p = Vector2(q.x, q.z); m.y = maxf(0, q.y) + sin(k * PI) * 3; b.f = Lib.frame("atk", .35)
				if k >= 1: b.act = "ride"; b.t = 0.0; g.shake(1); swerve = randf_range(-1.5, 1.5); Sfx.hit("crush", m.p, 6, .6)
		"ride":
			m.p = tail + Vector2(0, 1.0 if not bird else 0.0); m.y = maxf(0, at.y + (.4 if not bird else -2.4)); var u := pl.p - m.p; m.yaw = lerp_angle(m.yaw, atan2(u.x, u.y), minf(1, d * 8)); b.f = Lib.frame("atk", fposmod(b.t / 1.25, 1.0))
			if int(b.t / 1.25 + .5) != int((b.t - d) / 1.25 + .5): g.shake(.5); pl.hurt(15 * g.bosses.pw() * .8, m.p); Sfx.hit("bite", m.p, 5, .5)
			if b.taken > m.top * .055 or b.t > 5.6: fall(m)
		"fall": b.f = Lib.frame("die", minf(.42, b.t * .6)); m.y = maxf(0, m.y - d * 7); m.p.y = maxf(14, m.p.y - d * 13); if b.t > 1.3: b.act = "think"; b.t = 0.0
func ended(m: Horde.Mon) -> void:
	over = 0; g.bosses.fell(m); todo.clear(); g.ui.say("Nothing left behind you", 4); Sfx.play("it_thunder", 0, .7)
