class_name Bosses extends Node3D
## Every floor has something between you and the lift. Each one fights its own way, and changes when you shoot bits off it.
## parts: what can be shot off, and how much it takes (share of the whole).
const WHO := {
	maw = {name = "The Gatekeeper", line = "It swallowed the front door", parts = {aL = .15, aR = .15}},
	forkman = {name = "Overtime", line = "Never clocked out", parts = {fork = .1, tank = .1}},
	drain = {name = "The Drain", line = "Everything ends up down here", parts = {gL = .12, gR = .12}},
	stoker = {name = "Meltdown", line = "Hide when he opens up", parts = {aL = .13, aR = .17}},
	voice = {name = "The Understudy", line = "It has been practising people", parts = {bL = .1, bR = .1, aL = .12, aR = .12}},
	matriarch = {name = "The Matriarch", line = "Mother of all this", parts = {fL = .1, fR = .1, u0L = .07, u0R = .07, u2L = .07, u2R = .07}},
	crush = {name = "The Crush", line = "Everyone who stopped", parts = {}},
	landlord = {name = "The Landlord", line = "Nobody has ever left", parts = {jaw = .1, aL = .12, aR = .12}},
	firstborn = {name = "The Firstborn", line = "It wants its mother back", parts = {tb = .08, k0L = .1, k0R = .1}}}
const DEN := ["forkman", "drain", "stoker", "voice"] # who lives on which floor
var g: Node
var spots: Array = [] # things about to happen: {p, u, len, r, t, life, dmg, kind}
var fires: Array = [] # [place, radius, seconds, harm a second]
var rays: Array = [] # the Stoker's beams
var locked := false
var done := false
var tongue: MeshInstance3D
var lick := {t = 9.0, a = Vector2(), b = Vector2()}
var lorry: Node3D
var masks: Array = [] # the three figures of the Understudy
var hand := "" # the hand that is being hit, not the mouth
var hoax := 0.0 # it says you can leave
func v3(p: Vector2, y := 0.0) -> Vector3: return Vector3(p.x, y, p.y)
func pw() -> float: return 1 + (g.horde.hard - 1) * .12
func clear() -> void:
	for s: Dictionary in spots: if s.n: s.n.queue_free()
	for r: MeshInstance3D in rays: r.queue_free()
	for q: Dictionary in masks: q.kit.queue_free()
	if lorry: lorry.queue_free()
	if tongue: tongue.visible = false
	spots.clear(); fires.clear(); rays.clear(); masks.clear(); lorry = null; locked = false; done = false; hoax = 0; lick.t = 9.0
func call_up(kind: String, p: Vector2, quiet := false) -> Horde.Mon:
	var m: Horde.Mon = g.horde.add(kind, p, false); g.boss = m; m.b = {act = "wake", t = 0.0, n = 0, hit = false, part = {}, last = "", heat = 0.0, f = Lib.frame("idle", 0), open = 1.0, phase = 0, off = 0.0}
	for k: String in WHO[kind].parts: m.b.part[k] = WHO[kind].parts[k] * m.top
	if kind != "matriarch": m.state = "boss"
	if quiet: return m
	g.ui.herald(WHO[kind].name, WHO[kind].line); g.shake(.6); Sfx.play("it_boss_" + kind, 2); return m
func act(m: Horde.Mon, a: String) -> void: m.b.last = m.b.act; m.b.act = a; m.b.t = 0.0; m.b.hit = false; m.b.n = 0
## ---------- warnings on the floor, and what follows them ----------
func ring(p: Vector2, r: float, life: float, dmg: float, kind := "slam") -> void:
	var n := Vfx.node("warn"); add_child(n); n.position = v3(p, .07); n.scale = Vector3(r, 1, r); spots.append({n = n, p = p, u = Vector2(), len = 0.0, r = r, t = 0.0, life = life, dmg = dmg, kind = kind})
func lane(p: Vector2, u: Vector2, far: float, r: float, life: float, dmg: float, kind: String) -> void:
	var n := Vfx.node("warn_line", Vfx.plane if Vfx.plane else null); add_child(n); n.mesh = Vfx.plane; n.transform = Transform3D(Basis(Vector3.UP, atan2(u.x, u.y)) * Basis.from_scale(Vector3(r, 1, far / 2)), v3(p + u * far / 2, .07)); spots.append({n = n, p = p, u = u, len = far, r = r, t = 0.0, life = life, dmg = dmg, kind = kind})
func inside(s: Dictionary, p: Vector2) -> bool:
	if s.len <= 0: return p.distance_to(s.p) < s.r
	var v: Vector2 = p - s.p; var t := v.dot(s.u); return t > -.3 and t < s.len and absf(v.cross(s.u)) < s.r + .15
func land(s: Dictionary) -> void:
	var pl: Player = g.player; var hit := inside(s, pl.p) and pl.hp > 0
	match s.kind:
		"slam": g.shake(.7); g.fx.boom_dust(v3(s.p)); g.items.disc("boss_shock", s.p, s.r * 1.5, .5); g.fx.splat(s.p.x, s.p.y, s.r * .5, false, .4); Sfx.hit("crush", s.p, 5, .5); g.props_blast(s.p, s.r)
		"bite": pass
		"steam": Sfx.hit("it_vent", s.p, -6, 1.4); for k in 14: g.fx.puff(v3(s.p + Vector2(randfn(0, .5), randfn(0, .5)), .2), .45, Color(.8, .8, .78, .45), .9, Vector3(randfn(0, .6), randf_range(3, 7), randfn(0, .6)))
		"fire":
			g.shake(.5); Sfx.hit("boom", s.p, 0, .8); var n := int(s.len / 1.3)
			for i in n: var q: Vector2 = s.p + s.u * (i + .8) * 1.3; if not g.level.solid(q.x, q.y): fires.append([q, .95, 4.5 + i * .1, 20.0]); g.fx.scorch(q.x, q.y, 1.2)
		"slash": g.items.disc("boss_shock", s.p + s.u * s.len * .5, s.len * .6, .3); Sfx.hit("claw", s.p, 2, .8)
	if hit: pl.hurt(s.dmg * pw(), s.p); if s.kind in ["slam", "slash", "lick"]: pl.push += ((pl.p - s.p).normalized() if s.kind != "lick" else -s.u * 1.6) * 11
func run(d: float) -> void:
	for s: Dictionary in spots.duplicate():
		s.t += d; s.n.set_instance_shader_parameter("age", clampf(s.t / s.life, 0, 1))
		if s.t >= s.life: spots.erase(s); s.n.queue_free(); land(s)
	var pl: Player = g.player
	for f: Array in fires:
		f[2] -= d
		if randf() < d * 16: g.fx.spawn(g.fx.glow, v3(f[0] + Vector2(randfn(0, .4), randfn(0, .4)), .1), Vector3(0, randf_range(1, 2.4), 0), randf_range(.2, .45), .5, Color(1, .36, .06), 3, 0, 0, 1, .7, 1)
		if f[3] > 0 and pl.hp > 0 and pl.p.distance_to(f[0]) < f[1] and pl.air <= 0: pl.hurt(f[3] * d, f[0], true)
	fires = fires.filter(func(f: Array) -> bool: return f[2] > 0)
	if tongue and tongue.visible:
		lick.t += d; var k := smoothstep(0, .12, lick.t) * (1 - smoothstep(.3, .6, lick.t)); tongue.visible = lick.t < .6
		tongue.transform = Transform3D(Basis(Vector3.UP, atan2(lick.b.x, lick.b.y)) * Basis.from_scale(Vector3(1, 1, maxf(.01, lick.len * k))), v3(lick.a, 1.0))
	if hoax > 0: hoax -= d
## Between the nests and the lift: the door shuts behind you and it wakes up.
func watch() -> void:
	if done or locked or g.level == null or g.level.den == "" or g.level.rooms.size() < 9 or g.nests > 0: return
	var r: Rect2i = g.level.rooms[8]
	if Rect2(Vector2(r.position) * 2, Vector2(r.size) * 2).grow(-1.6).has_point(g.player.p): begin()
func begin() -> void:
	locked = true; g.level.shut(g.level.ring_of(8)); g.level.seen[8] = true; g.queue.clear(); for m: Horde.Mon in g.horde.mons.duplicate(): if not m.dead and g.level.room_at(m.p) != 8 and m.p.distance_to(g.player.p) < 40: m.dead = true
	g.clutter = -1; Sfx.play("open", 2, .6); var c: Vector2 = g.level.centre(8); var away: Vector2 = c + (c - g.player.p).normalized() * 6; var kind: String = g.level.den
	if kind == "forkman": dress_lorry()
	call_up(kind, g.level.slide(away, 1.0))
	if kind == "voice": disguise(g.boss)
func fell(m: Horde.Mon) -> void:
	done = true; g.boss = null; for q: Horde.Mon in g.horde.mons: if q.kind == "part": q.dead = true
	g.slowmo = 2.0; g.shake(1); hoax = 0
	for s: Dictionary in spots: s.n.queue_free()
	for r: MeshInstance3D in rays: r.queue_free()
	for q: Dictionary in masks: q.kit.queue_free()
	spots.clear(); rays.clear(); masks.clear(); fires.clear()
	for o: Horde.Mon in g.horde.mons.duplicate():
		if o.kind == "part": o.dead = true
		elif o != m and not o.dead and (not g.made.on or o.p.distance_to(m.p) < 16): g.horde.hurt(o, 9999, Vector3(randfn(0, 1), .4, randfn(0, 1)).normalized(), v3(o.p, 1), "blast")
	for k in 14: g.drop("cash", m.p + Vector2(randfn(0, 1.5), randfn(0, 1.5)), int(m.k.cash / 14.0))
	for k in 2: g.drop("med", m.p + Vector2(randfn(0, 2), randfn(0, 2)), 30); g.drop("ammo", m.p + Vector2(randfn(0, 2), randfn(0, 2)), 1)
	if locked: g.level.unshut(); g.clutter = -1
	locked = false
## ---------- being shot ----------
## Which part of it are you hitting? The one nearest your line of fire, on the side you stand on.
func aimed(m: Horde.Mon, dir: Vector3, how: String) -> String:
	var u := Vector2(dir.x, dir.z).normalized(); var q: Vector2 = m.p - u * m.k.r
	if how in ["bullet", "beam", "fire", "ice"] and u != Vector2(): var pl: Vector2 = g.player.p; var a: Vector2 = g.player.aim; if a.dot(m.p - pl) > 0: q = pl + a * ((m.p - pl).dot(a) - m.k.r)
	q += Vector2(randfn(0, .25), randfn(0, .25)) * m.k.r; var x: Transform3D = g.horde.xf(m); var best := ""; var bd: float = m.k.r * .8
	for k: String in m.b.part:
		if m.b.part[k] <= 0: continue
		var c := Vector3()
		match k:
			"fork": c = Vector3(0, .5, 2.2)
			"tank": c = Vector3(0, 1, -1.5)
			_: for l: Array in m.lib.limbs: if l[2] == k: c = l[1]
		var w := x * c; var far := Vector2(w.x, w.z).distance_to(q); if far < bd: bd = far; best = k
	return best
func wound(m: Horde.Mon, dmg: float, dir: Vector3, how: String, part := "") -> float:
	if m.b.is_empty() or m.b.act == "wake" or m.b.act == "asleep": return dmg * (.3 if m.b.get("act") == "wake" else 0.0)
	if m.kind == "crush" and not m.b.has("over"): m.b.off = minf(1, m.b.off + dmg / 420.0); g.horde.note("slowed"); return .01
	if m.kind == "landlord" and m.b.act == "sink": return 0.0
	if m.kind == "drain" and m.b.act == "under": return dmg * .6 if how in ["blast", "slam"] and force_up(m) else 0.0
	if m.kind == "voice" and m.b.act == "hidden": return 0.0
	if part == "": part = hand
	if part == "": part = aimed(m, dir, how)
	if part != "" and m.b.part.get(part, 0.0) > 0:
		m.b.part[part] -= dmg * (1.6 if part in ["tank", "fork"] else 1.0)
		if m.b.part[part] <= 0: lose(m, part, dir)
	return dmg * m.b.open
func lose(m: Horde.Mon, part: String, dir: Vector3) -> void:
	g.horde.note("part " + part); g.shake(.6); g.slowmo = maxf(g.slowmo, .35)
	for l: Array in m.lib.limbs: if l[2] == part and (int(l[0]) & m.mask) == 0: g.horde.sever(m, l, dir * 4 + Vector3(0, 4, 0)); var w: Vector3 = g.horde.xf(m) * (l[1] as Vector3); g.fx.spray(w, Vector3.UP * .6, 60, 6, m.k.ichor, .8, .08); g.fx.chunks(w, dir + Vector3.UP * .4, 14, 5, m.k.ichor, .12)
	Sfx.hit("squelch_big", m.p, 4); Sfx.play("it_boss_" + m.kind, -2, 1.25, .5)
	match part:
		"tank": g.horde.blast(m.p - Vector2(sin(m.yaw), cos(m.yaw)) * 1.6, 4, 40, true); m.hp -= m.top * .08; act(m, "stun"); if lorry: lorry.get_node("tank").visible = false
		"fork": if lorry: lorry.get_node("fork").visible = false; g.fx.sparks(v3(m.p, .6), Vector3.UP, 50); Sfx.hit("crush", m.p, 4)
	if m.kind in ["maw", "voice", "stoker", "landlord"] and m.b.act != "sink": act(m, "stun")
	if m.kind == "maw": for o: Horde.Mon in g.horde.mons: if o.kind == "part" and o.b.of == part: o.dead = true
	if m.kind == "matriarch" and m.state != "reel": m.state = "stun"; m.t = .6
func lost(m: Horde.Mon, part: String) -> bool: return m.b.part.get(part, 1.0) <= 0
## ---------- the fights ----------
func drive(m: Horde.Mon, d: float, to: Vector2, far: float) -> void:
	m.b.t += d; m.t += d; var pl: Player = g.player
	if m.b.act == "wake":
		m.b.f = Lib.frame("two" if m.kind in ["voice", "maw", "stoker", "landlord"] else "atk", clampf(m.b.t / 1.6, 0, 1)); turn(m, to, d, 6)
		if m.b.t > 1.6: act(m, "think")
	elif m.b.act == "stun":
		m.b.f = Lib.frame("idle", m.t * 1.7); m.b.open = 1.5; if randf() < d * 12: g.fx.spray(v3(m.p, m.lib.meta.h * .6), Vector3.UP * .5, 2, 3, m.k.ichor, .5, .06)
		if m.b.t > 2.4: m.b.open = 1.0; act(m, "think")
	elif pl.hp <= 0: m.b.f = Lib.frame("idle", m.t * .3)
	else: call(m.kind, m, d, to, far)
func turn(m: Horde.Mon, to: Vector2, d: float, k: float) -> void: if to.length() > .1: m.yaw = lerp_angle(m.yaw, atan2(to.x, to.y), minf(1, d * k))
func fwd(m: Horde.Mon) -> Vector2: return Vector2(sin(m.yaw), cos(m.yaw))
func step(m: Horde.Mon, v: Vector2, d: float) -> bool: # true: ran into a wall
	var q := m.p + v * d; var r := minf(m.k.r, 1.3); m.p = g.level.slide(q, r, 2)
	for a: Array in g.props.duplicate(): if a[1].distance_to(m.p) < m.k.r + a[4]: g.prop_hurt(a, 500)
	return m.p.distance_to(q) > d * v.length() * .5 and v.length() > 1
func hunt(m: Horde.Mon, to: Vector2, sp: float, d: float) -> void:
	var u := to.normalized(); if not m.clear: u = g.horde.route(m, g.level.nav.big, g.player.p, g.level)
	step(m, u * sp, d); turn(m, u, d, 7)
## Fills the entrance. Hands, tongue, and a mouth full of children.
func maw(m: Horde.Mon, d: float, to: Vector2, far: float) -> void:
	var b: Dictionary = m.b; m.yaw = lerp_angle(m.yaw, clampf(atan2(to.x, to.y), -.6, .6), minf(1, d * 2)); var pl: Player = g.player; var mouth := m.p + fwd(m) * 1.8; var mad := m.hp < m.top * .45
	match b.act:
		"think":
			b.f = Lib.frame("idle", m.t * .3); b.open = .4
			if b.t > (.5 if mad else 1.0):
				var can := []; if not lost(m, "aL") or not lost(m, "aR"): can.append_array(["slam", "slam"])
				can.append("lick"); can.append("lick"); if g.horde.mons.size() < 22: can.append_array(["spew", "spew"])
				can = can.filter(func(x: String) -> bool: return x != b.last or can.count(x) == can.size()); act(m, can.pick_random() if not can.is_empty() else "lick")
		"slam": # the hands come down wherever you are
			var n := 4 if mad else 3; b.f = Lib.frame("atk", fposmod(b.t, .75) / .75)
			if b.n < n and b.t > b.n * .75: b.n += 1; ring(g.level.slide(pl.p + pl.v * .35, .3), 2.3, 1.05, 24); Sfx.hit("dash", m.p, -2, .4)
			if b.t > n * .75 + .9: act(m, "think")
		"lick":
			b.f = Lib.frame("two", clampf(b.t / 1.7, 0, 1))
			if b.n == 0: b.n = 1; b.u = (pl.p + pl.v * .3 - mouth).normalized(); lane(mouth, b.u, 17, .8, .85, 22, "lick"); Sfx.hit("spit", m.p, 2, .4)
			if b.t > .85 and not b.hit: b.hit = true; whip(mouth, b.u, 17)
			if b.t > 1.7: act(m, "lick" if mad and b.last != "lick" else "think")
		"spew": # breathes in, and that is when it can be hurt
			b.f = Lib.frame("two", .3 + .06 * sin(b.t * 9)); b.open = 1.7
			if b.t < 2.3:
				if far < 16: pl.push += (mouth - pl.p).normalized() * 11 * d * (0 if pl.dash > 0 else 1)
				for k in 2: var q := mouth + Vector2(randfn(0, 3), randf_range(3, 11)); g.fx.puff(v3(q, randf_range(.2, 2)), .2, Color(.5, .45, .42, .25), .5, v3((mouth - q) * 1.6))
				if not b.hit: b.hit = true; Sfx.hit("it_inhale", m.p, 3)
			elif b.n < 8:
				b.f = Lib.frame("two", .55)
				if b.t > 2.3 + b.n * .12: b.n += 1; var o: Horde.Mon = g.horde.add("gnawer" if b.n % 4 else "skitter", g.level.slide(mouth + fwd(m) * 1.2, .5), false); o.y = 1.0; o.vy = 5; o.push = fwd(m).rotated(randf_range(-.7, .7)) * randf_range(9, 17); g.horde.spit(m, fwd(m).rotated(randf_range(-.8, .8)), randf_range(4, 11)); g.fx.spray(v3(mouth, 1.4), v3(fwd(m), .3), 16, 7, false, .5, .07)
			else: b.open = .4; act(m, "think")
func whip(a: Vector2, u: Vector2, far: float) -> void:
	if tongue == null: tongue = MeshInstance3D.new(); tongue.mesh = Forge.sweep([Vector3(), Vector3(.12, .1, .3), Vector3(-.1, -.1, .7), Vector3(0, 0, 1)], func(t: float) -> float: return .34 - .16 * t + .1 * smoothstep(.9, .97, t) * (1 - smoothstep(.98, 1.0, t)), 18, 60); tongue.material_override = Forge.mat("flesh"); add_child(tongue)
	tongue.visible = true; lick = {t = 0.0, a = a, b = u, len = far}; g.shake(.3); Sfx.hit("squelch_big", a + u * 4, 3, 1.3)
## Part of a forklift. Rams, spins, throws the stock; and when the machine gives up he does not.
func forkman(m: Horde.Mon, d: float, to: Vector2, far: float) -> void:
	var b: Dictionary = m.b; var pl: Player = g.player; var u := fwd(m)
	if b.phase == 0 and m.hp < m.top * .38:
		b.phase = 1; g.fx.boom(v3(m.p, .5), 4); Sfx.hit("boom", m.p, 5, .7); g.shake(1); b.part.fork = 0.0; b.part.tank = 0.0; if lorry: wreck(m)
		act(m, "stun"); g.ui.say("He got off", 1.6); return
	if b.phase == 1:
		b.f = Lib.frame("walk", m.t * 1.7)
		match b.act:
			"think":
				hunt(m, to, 5.1, d)
				if far < 2.4 and b.t > .5: act(m, "grab")
				elif far > 4 and far < 10 and b.t > 1.6 and m.clear: act(m, "lunge")
			"grab": b.f = Lib.frame("atk", b.t / .8); turn(m, to, d, 4); if b.t > .4 and not b.hit: b.hit = true; Sfx.hit("claw", m.p, 0, .7); if far < 3.0: pl.hurt(22 * pw(), m.p); pl.snare = .7
			"lunge":
				if b.t < .45: b.f = Lib.frame("atk", .2); turn(m, to, d, 9); b.u = to / maxf(far, .1)
				else: b.f = Lib.frame("atk", .5); step(m, b.u * 15, d); if far < 2.0 and not b.hit: b.hit = true; pl.hurt(26 * pw(), m.p); pl.push += b.u * 12
		if b.act == "grab" and b.t > .85 or b.act == "lunge" and b.t > 1.0: act(m, "think")
		return
	b.f = Lib.frame("idle", m.t * .6)
	match b.act:
		"think": # a forklift cannot turn on the spot, and neither can he
			b.sp = move_toward(b.get("sp", 0.0), 4.6, d * 6); turn(m, to, d, 2.1); if step(m, u * b.sp, d): turn(m, g.level.centre(8) - m.p, d, 4)
			if far < 3.6 and b.t > .7 and not lost(m, "fork"): act(m, "spin")
			elif b.t > 1.5 and absf(u.angle_to(to)) < .5: act(m, "crate" if b.last == "ram" and randf() < .6 else "ram")
		"ram":
			if b.t < .95: turn(m, to + pl.v * .35, d, 5); if not b.hit: b.hit = true; Sfx.hit("it_horn", m.p, 3)
			if b.n == 0 and b.t >= .55: b.n = 1; lane(m.p + u, u, 20, 1.2, .4, 0, "ram"); b.u = u
			if b.n > 0 and b.t < .95: m.yaw = atan2(b.u.x, b.u.y)
			if b.t >= .95:
				b.f = Lib.frame("atk", .5); g.fx.puff(v3(m.p - b.u * 1.5, .3), .3, Color(.1, .1, .1, .5), .7); var bang := step(m, b.u * 15.5, d); var q := pl.p - m.p
				if b.n == 1 and q.dot(b.u) > -.5 and q.dot(b.u) < 3.0 and absf(q.cross(b.u)) < 1.25: b.n = 2; pl.hurt((16.0 if lost(m, "fork") else 32.0) * pw(), m.p); pl.push += b.u * 20; g.shake(.8); Sfx.hit("crush", m.p, 4, .8)
				if bang: g.shake(.8); Sfx.hit("crush", m.p, 6, .5); g.fx.boom_dust(v3(m.p + b.u * 2)); g.fx.sparks(v3(m.p + b.u * 2, .8), v3(-b.u, .5), 40); b.sp = 0.0; act(m, "stun")
				elif b.t > 2.6: b.sp = 5.0; act(m, "think")
		"spin":
			if b.n == 0: b.n = 1; ring(m.p, 3.7, .6, 20, "slash"); Sfx.hit("it_skid", m.p, 1)
			if b.t > .45: m.yaw += d * 13; if randf() < d * 40: g.fx.puff(v3(m.p + Vector2.from_angle(randf() * TAU) * 1.4, .15), .35, Color(.3, .3, .3, .4), .8)
			if b.t > 1.0: act(m, "think")
		"crate":
			b.f = Lib.frame("atk", b.t / 1.1); turn(m, to, d, 4)
			if b.n < 3 and b.t > .4 + b.n * .25: b.n += 1; var q: Vector2 = pl.p + pl.v * .5 + Vector2(randfn(0, .8), randfn(0, .8)) * (b.n - 1); var t := clampf(far / 13, .5, 1.1); var v: Vector2 = (q - m.p) / t; g.horde.shots.append([v3(m.p, 2.4), Vector3(v.x, (6 * t * t - 2.0) / t, v.y), "box", 17.0 * pw(), 0.0]); Sfx.hit("dash", m.p, 0, .5)
			if b.t > 1.3: act(m, "think")
func dress_lorry() -> void:
	lorry = Node3D.new(); add_child(lorry); var n := Node3D.new(); lorry.add_child(n)
	Smith.on(n, Smith.slab([[-1.35, .32], [1.0, .32], [1.12, .5], [1.1, .82], [.5, .92], [-.3, .95], [-.55, 1.28], [-1.3, 1.24], [-1.5, 1.0], [-1.5, .5]], 1.25, .04, .06), "dozer")
	for x in [-.62, .62]:
		Smith.on(n, Smith.slab([[-1.3, .5], [-.7, .5], [-.7, .72], [-1.3, .72]], .04, .01, .02), "hazard", Vector3(x * 1.03, 0, 0))
		for z in [-.95, .75]: Smith.on(n, Smith.turn([[-.15, .1], [-.15, .4], [-.1, .44], [.1, .44], [.15, .4], [.15, .1]], 30, .02), "polymer", Vector3(x * 1.05, .42, z), Vector3(0, PI / 2, 0)); Smith.on(n, Smith.turn([[-.165, 0], [-.165, .2], [.165, .2], [.165, 0]], 18, .01), "dozer", Vector3(x * 1.05, .42, z), Vector3(0, PI / 2, 0))
		for q in [[-.6, 1.25], [.5, .85]]: Smith.on(n, Forge.rod(.045, 2.7 - q[1]), "park", Vector3(x, (2.7 + q[1]) / 2, q[0]), Vector3(PI / 2, 0, 0))
		Smith.on(n, Smith.bar(.09, 3.0, .14, .01), "park", Vector3(x * .6, 1.6, 1.25)); Smith.on(n, Forge.ball(.12), "l_white", Vector3(x * .85, 1.05, 1.1))
	for y in [.5, 1.6, 2.9]: Smith.on(n, Smith.bar(.85, .1, .1, .01), "park", Vector3(0, y, 1.25))
	Smith.on(n, Smith.bar(1.3, .06, 1.2, .02), "park", Vector3(0, 2.7, -.05)); Smith.on(n, Forge.rod(.03, 2.3), "satin", Vector3(0, 1.6, 1.3), Vector3(PI / 2, 0, 0)); Smith.on(n, Forge.ball(.1), "l_orange", Vector3(0, 2.82, -.3)); Smith.weld(n)
	var f := Node3D.new(); f.name = "fork"; lorry.add_child(f)
	for x in [-.34, .34]: Smith.on(f, Smith.slab([[0, .1], [1.5, .13], [1.5, .16], [.08, .2], [.08, 1.0], [0, 1.0]], .15, .008, .01), "satin", Vector3(x, 0, 1.33))
	for y in [.45, .9]: Smith.on(f, Smith.bar(1.05, .1, .06, .01), "park", Vector3(0, y, 1.33))
	Smith.on(f, Forge.lump(.16, Vector3(1.4, .5, 1), .3), "flesh", Vector3(.2, .25, 1.7)); Smith.weld(f)
	var t := Node3D.new(); t.name = "tank"; lorry.add_child(t); Smith.on(t, Smith.turn([[-.5, 0], [-.48, .2], [-.4, .28], [.4, .28], [.48, .2], [.5, 0]], 30, .02), "flare", Vector3(0, 1.45, -1.15), Vector3(0, PI / 2, 0)); for x in [-.25, .25]: Smith.on(t, Forge.ring(.29, .025), "park", Vector3(x, 1.45, -1.15), Vector3(0, 0, PI / 2))
	Smith.weld(t)
	for x in [-.5, .5]: var l := SpotLight3D.new(); l.position = Vector3(x, 1.05, 1.2); l.rotation = Vector3(-.12, PI, 0); l.light_color = Color(1, .85, .55); l.light_energy = 7; l.spot_range = 15; l.spot_angle = 24; Lib.casts(l, x > 0); lorry.add_child(l)
func wreck(m: Horde.Mon) -> void:
	for l in lorry.find_children("*", "SpotLight3D", true, false): l.queue_free()
	lorry.rotation.z = .35; lorry.position += Vector3(0, .1, 0); lorry.set_meta("left", true); for k in 20: g.fx.throw_bit(g.fx.meat, v3(m.p, 1), Vector3(randfn(0, 5), randf_range(3, 8), randfn(0, 5)), randf_range(.06, .2), Color(.4, .24, .03), 0)
	fires.append([m.p, 1.2, 14.0, 18.0])
## Lives under the floor. The bubbles say where; the ring says when.
func force_up(m: Horde.Mon) -> bool:
	if m.b.act != "under" or m.b.n > 0: return false
	g.horde.note("forced up"); m.b.part_up = true; act(m, "stun"); m.y = 0; m.b.up = 0.0; Sfx.play("it_boss_drain", 0, 1.3, .5); return true
func drain(m: Horde.Mon, d: float, to: Vector2, far: float) -> void:
	var b: Dictionary = m.b; var pl: Player = g.player; var mad := m.hp < m.top * .4; var gills := int(lost(m, "gL")) + int(lost(m, "gR"))
	if b.act in ["think", "bite", "sweep"]: b.up = b.get("up", 0.0) + d
	match b.act:
		"think":
			b.f = Lib.frame("idle", m.t * .5); turn(m, to, d, 4); m.y = 0
			if b.up > 5.0 + gills * 3.0: act(m, "dive"); b.up = 0.0
			elif b.t > .6: act(m, "bite" if far < 5 else "sweep")
		"bite":
			if b.n == 0: b.n = 1; b.u = to.normalized(); lane(m.p, b.u, 5.6, 1.1, .55, 26, "slash")
			b.f = Lib.frame("atk", b.t / 1.1); if b.t < .5: m.yaw = lerp_angle(m.yaw, atan2(b.u.x, b.u.y), d * 14)
			if b.t > 1.1: act(m, "think")
		"sweep": # a hose of the stuff, from one side to the other
			b.f = Lib.frame("two", b.t / 2.0); if b.t < .5: turn(m, to, d, 5); b.a = m.yaw
			else:
				var k: float = (b.t - .5) / 1.4; m.yaw = b.a + sin(k * PI * (2 if mad else 1) - PI / 2 * (1 if not mad else 0)) * .75
				if b.n < 16 and b.t > .5 + b.n * .085: b.n += 1; g.horde.spit(m, fwd(m), clampf(far + randf_range(-2.5, 2.5), 3, 15)); b.hit = true
			if b.t > 2.0: act(m, "think")
		"dive":
			b.f = Lib.frame("atk", .2); m.y = -5.5 * ease(b.t / .7, 2.0); g.fx.puff(v3(m.p, .2), .8, Color(.3, .4, .1, .5), .7)
			if b.t > .7: act(m, "under"); m.y = -7
		"under":
			m.y = -7; var life := maxf(1.1, 2.4 - gills * .6)
			if b.n == 0:
				step(m, to.normalized() * minf(7.5, far * 3), d)
				if randf() < d * 26: g.fx.puff(v3(m.p + Vector2(randfn(0, .5), randfn(0, .5)), .08), randf_range(.15, .35), Color(.45, .6, .1, .6), .7, Vector3(0, .5, 0))
				if int(b.t * 5) != int((b.t - d) * 5): g.items.disc("boss_bubble", m.p, 1.1, .9); Sfx.hit("acid_hit", m.p, -9, .5)
				if b.t > life: b.n = 1; b.up_t = b.t; m.p = g.level.slide(pl.p + pl.v * .3, 1.2); ring(m.p, 2.4, .85, 32, "bite"); Sfx.hit("groan", m.p, 0, .4)
			elif b.t > b.up_t + .8: act(m, "rise"); g.shake(.8); g.fx.boom_dust(v3(m.p)); g.fx.spray(v3(m.p, .3), Vector3.UP, 70, 7, true, .6, .08); g.fx.splat(m.p.x, m.p.y, 2.6, true, .8); Sfx.hit("squelch_big", m.p, 5, .7); for k in (3 if mad else 1): g.horde.puddles.append([m.p + Vector2.from_angle(k * 2.1) * 2.6, 1.2, 4.0])
		"rise": b.f = Lib.frame("atk", .3 + b.t * .7); m.y = -5.5 * (1 - ease(clampf(b.t / .28, 0, 1), .4)); if b.t > .9: act(m, "think"); b.up = 0.0
## Heats up all the time. When he is full he opens, and then only cover helps. Cold makes him brittle.
func stoker(m: Horde.Mon, d: float, to: Vector2, far: float) -> void:
	var b: Dictionary = m.b; var pl: Player = g.player; var mad := m.hp < m.top * .45
	if b.act != "vent" and b.act != "chill": b.heat = minf(1, b.heat + d / (11.0 if mad else 14.0))
	if randf() < d * 30 * b.heat: g.fx.spawn(g.fx.glow, v3(m.p + Vector2(randfn(0, .5), randfn(0, .5)), randf_range(1, 3)), Vector3(0, 1.8, 0), .28, .5, Color(1, .4, .06), 3, 0, 0, 1, .7, 1)
	match b.act:
		"think":
			hunt(m, to, 2.5 + 1.6 * b.heat, d); b.f = Lib.frame("walk", m.t * (.45 + .3 * b.heat)); b.open = .8
			if b.heat >= 1: act(m, "vent")
			elif far < 2.9 and b.t > .5: act(m, "punch")
			elif b.t > (1.1 if mad else 1.8) and m.clear: act(m, "hammer")
		"punch":
			b.f = Lib.frame("atk", b.t / .9); turn(m, to, d, 4); if b.n == 0: b.n = 1; ring(m.p + to.normalized() * 1.6, 2.1, .45, 24)
			if b.t > 1.0: act(m, "think")
		"hammer":
			b.f = Lib.frame("atk", b.t / 1.25); var k := 1 if lost(m, "aR") else 3 if mad else 2 if b.heat > .5 else 1
			if b.n == 0: b.n = 1; turn(m, to, 1, 20); var u := (to + pl.v * .4).normalized(); for i in k: lane(m.p + u, u.rotated((i - (k - 1) * .5) * .5), 12 if not lost(m, "aR") else 6, .75, .75, 20, "fire")
			if b.t > 1.4: act(m, "think")
		"vent":
			if b.t < 1.5:
				b.f = Lib.frame("two", b.t / 1.5 * .45); if b.n == 0: b.n = 1; g.ui.say("Get behind something", 1.5); Sfx.hit("it_vent", m.p, 4)
				if step(m, (g.level.centre(8) + Vector2(0, 3) - m.p).limit_length(1) * 3, d): pass
				return
			b.f = Lib.frame("two", .5 + .05 * sin(b.t * 14)); b.open = 1.5; var n := 3 if mad else 2
			if rays.is_empty(): b.a = m.yaw + .9; b.s = 1 if randf() < .5 else -1; for i in n: var r := Vfx.node("boss_ray"); add_child(r); rays.append(r)
			b.a += b.s * d * (.62 if mad else .72); m.yaw = b.a
			for i in rays.size():
				var u := Vector2.from_angle(PI / 2 - b.a + i * TAU / rays.size()); var w: Array = g.level.ray(m.p, u, 20); var l: float = 20.0 if w.is_empty() else w[0]
				var q: Array = g.props_hit(m.p, u, l); if not q.is_empty(): l = q[0]; g.prop_hurt(q[1], 26 * d)
				rays[i].global_transform = Vfx.span(v3(m.p + u * .8, 1.3), v3(m.p + u * l, 1.0), .55); rays[i].set_instance_shader_parameter("age", .5); var e := m.p + u * l; if randf() < d * 30: g.fx.sparks(v3(e, 1), v3(-u, .5), 3, Color(1, .6, .2)); g.fx.scorch(e.x, e.y, .5)
				var v := pl.p - m.p; if v.dot(u) > 0 and v.dot(u) < l + .2 and absf(v.cross(u)) < .55 and pl.air <= 0: pl.hurt(48 * d, m.p, true); pl.hurt_t = minf(1, pl.hurt_t + d)
			if int(b.t * 6) != int((b.t - d) * 6): g.shake(.12); Sfx.hit("it_sunline", m.p, 0, .5)
			if b.t > 7.0: cool(m); act(m, "stun")
		"chill": b.f = Lib.frame("idle", 0); b.open = 2.4; m.ice = .8; if b.t > 3.4: m.ice = 0; act(m, "think")
func cool(m: Horde.Mon) -> void:
	m.b.heat = 0.0; m.b.open = .8
	for r: MeshInstance3D in rays: r.queue_free()
	rays.clear()
## A coolant tank bursts.
func burst(p: Vector2) -> void:
	g.items.disc("boss_shock", p, 5, .6); Sfx.hit("shatter", p, 3); Sfx.hit("it_winter_set", p, 2); for k in 40: var u := Vector2.from_angle(randf() * TAU); g.fx.puff(v3(p, .5), .6, Color(.7, .85, .95, .5), 1.4, v3(u * randf_range(1, 6), .8))
	for o: Horde.Mon in g.horde.near(p, 5): if o.p.distance_to(p) < 4.5 and not o.dead and o.kind != "stoker": g.horde.hurt(o, 160, v3((o.p - p).normalized()), v3(o.p, 1), "ice")
	var m: Horde.Mon = g.boss; if m and m.kind == "stoker" and m.p.distance_to(p) < 5: cool(m); act(m, "chill"); g.horde.note("chilled"); g.ui.say("He is brittle", 1.6)
	g.get_tree().create_timer(16.0).timeout.connect(func() -> void: if g.boss and g.boss.kind == "stoker" and g.state == "play": g.prop("coolant", p, 60))
## It learned how people look and what they say. Three of them; one is it, and it cannot quite keep still.
const CALLS := ["Over here! I am one of you!", "Do not shoot! Please!", "They took the others. Help me.", "I know the way out.", "Is that you? Thank God.", "My leg. I cannot walk."]
const STATIC := ["Command: stand down. That is an order.", "Command: the lift is clear. Go now.", "Command: you are shooting survivors.", "Command: we are not coming."]
func disguise(m: Horde.Mon) -> void:
	act(m, "hidden"); m.y = -9; m.b.real = randi() % 3; var c: Vector2 = g.level.centre(8); var a := randf() * TAU; g.items.disc("boss_shock", m.p, 6, .6); g.level.power = .15; Sfx.play("it_lights_out", 0); var who := ["medic", "guard", "scout", "engineer", "quarter"]; who.shuffle()
	for q: Dictionary in masks: q.kit.queue_free()
	masks.clear()
	for i in 3:
		var p: Vector2 = g.level.slide(c + Vector2.from_angle(a + i * TAU / 3) * 7.2, .8); var kit := Folk.wear(who[i], .3, false); add_child(kit); for q: Node in kit.find_children("*", "MeshInstance3D", true, false): if q.name != &"Shade": q.set_instance_shader_parameter("lift", 1.0); q.set_instance_shader_parameter("gore", .75)
		masks.append({p = p, yaw = 0.0, kit = kit, kind = g.lib.kinds[who[i]], pose = (load("res://models/%s_bones.res" % who[i]) as Texture2D).get_image(), line = CALLS.pick_random(), hp = 60.0, t = randf(), real = i == m.b.real, twitch = 0.0})
	for i in 3: masks[i].line = CALLS[(i * 2 + randi() % 2) % CALLS.size()]
	g.ui.say("One of them is lying", 2.2)
func unmask(m: Horde.Mon, q: Dictionary, shot: bool) -> void:
	masks.erase(q); q.kit.queue_free(); g.fx.spray(v3(q.p, 1.2), Vector3.UP, 50, 6, false, .8, .07); g.fx.chunks(v3(q.p, 1), Vector3.UP * .5, 12, 5); g.fx.splat(q.p.x, q.p.y, 1.6)
	if q.real:
		m.p = q.p; m.y = 0; for o: Dictionary in masks: o.kit.queue_free(); g.fx.spray(v3(o.p, 1), Vector3.UP, 20, 4)
		masks.clear(); g.level.power = 1.0; Sfx.play("it_boss_voice", 3)
		if shot: m.hp -= m.top * .06; g.horde.note("caught"); act(m, "stun")
		else: act(m, "scream")
	else: Sfx.hit("squeal", q.p, 2); for k in 5: var o: Horde.Mon = g.horde.add(["gnawer", "skitter", "gnawer"][k % 3], g.level.slide(q.p + Vector2.from_angle(k * 1.3) * .6, .4), false); o.push = Vector2.from_angle(k * 1.3) * 7
func voice(m: Horde.Mon, d: float, to: Vector2, far: float) -> void:
	var b: Dictionary = m.b; var pl: Player = g.player; b.f = Lib.frame("idle", m.t * .5); var arms := 4 - int(lost(m, "bL")) - int(lost(m, "bR")) - int(lost(m, "aL")) - int(lost(m, "aR"))
	if b.phase < 2 and b.act not in ["hidden", "dead"] and m.hp < m.top * [.66, .33][b.phase]:
		b.phase += 1
		if b.phase == 1: disguise(m); return
		act(m, "dead"); hoax = 5.0; g.fx.splat(m.p.x, m.p.y, 2.2); Sfx.hit("die", m.p, 4, .6); g.ui.say("Get to the lift", 2.4); g.level.sham(true); return
	match b.act:
		"hidden":
			for q: Dictionary in masks.duplicate():
				q.t += d * .3; var v: Vector2 = pl.p - q.p; q.yaw = lerp_angle(q.yaw, atan2(v.x, v.y), d * 5); q.twitch -= d; if q.real and randf() < d * .55: q.twitch = .3
				if v.length() < 2.6: unmask(m, q, false); return
				if pl.firing and pl.aim.dot(-v.normalized()) > cos(.55 / maxf(1, v.length())) and g.level.sees(pl.p, q.p): q.hp -= 14; g.fx.spray(v3(q.p, 1.2), v3(-v.normalized(), .2), 6, 4); if q.hp <= 0: unmask(m, q, true); return
			if b.t > 16: for q: Dictionary in masks: if q.real: unmask(m, q, false); return
			if int(b.t / 5) != int((b.t - d) / 5): g.ui.say(STATIC.pick_random(), 2.6); Sfx.play("it_static", -6)
		"dead":
			b.f = Lib.frame("die", minf(1, b.t / 1.2)); b.open = 1.0
			if b.t > 3.6 or b.t > 1.4 and far < 3: g.level.sham(false); hoax = 0; b.f = Lib.frame("idle", 0); act(m, "scream")
		"think":
			var side := Vector2(-to.y, to.x).normalized() * m.side; var u := (side + to.normalized() * clampf((far - 5) * .5, -.6, 1)).normalized() if m.clear else Vector2()
			if u == Vector2(): hunt(m, to, 5.4, d)
			elif step(m, u * 5.2, d): m.side = -m.side
			if m.clear: turn(m, to, d, 9)
			b.f = Lib.frame("walk", m.t * 1.1); if b.t > (.7 if b.phase == 2 else 1.1): act(m, "scream" if b.last == "slash" and randf() < .4 else "slash")
		"slash": # one cut for every arm it still has
			b.f = Lib.frame("atk", fposmod(b.t, .5) / .5)
			if b.n < maxi(1, arms) and b.t > b.n * .5: b.n += 1; b.u = to.normalized(); turn(m, to, 1, 20); lane(m.p, b.u, 4.6, 1.0, .34, 17, "slash"); b.go = b.t
			if b.t - b.get("go", 0.0) > .22 and far > 1.4: step(m, b.u * 13, d)
			if b.t > maxi(1, arms) * .5 + .3: act(m, "think"); m.side = -m.side
		"scream":
			b.f = Lib.frame("two", b.t / 1.5); turn(m, to, d, 5)
			if b.t > .55 and not b.hit:
				b.hit = true; Sfx.play("it_boss_voice", 4, 1.1, .2); g.shake(.8); for k in 3: g.items.disc("boss_shock", m.p, 4 + k * 3, .5 + k * .15)
				if far < 9 and m.clear: pl.hurt(9 * pw(), m.p); pl.snare = 1.2; pl.push += to.normalized() * 14
				for k in 3 + b.phase: g.later(.3 + k * .2, ["skitter", "gnawer", "husk"].pick_random(), g.level.slide(m.p + Vector2.from_angle(randf() * TAU) * 5, .5))
			if b.t > 1.5: act(m, "think")
## ---------- drawing ----------
func render(lib: Lib) -> void:
	if lorry and not lorry.has_meta("left") and g.boss: lorry.transform = Transform3D(Basis(Vector3.UP, g.boss.yaw), v3(g.boss.p, .015 * sin(g.clock * 40)))
	for q: Dictionary in masks:
		var j := Vector2(sin(g.clock * 70), cos(g.clock * 53)) * .05 if q.twitch > 0 else Vector2(); var x := Transform3D(Basis(Vector3.UP, q.yaw + j.x * 6) * Basis(Vector3.RIGHT, j.y * 5), v3(q.p + j)); var f := int(Lib.frame("idle", q.t)); lib.put(q.kind, true, x, f, 0, 0, 0, .5, 0); lib.put(q.kind, false, x, f, 0)
		for n: Node3D in q.kit.get_children(): n.transform = x * Suit.bone(q.pose, Suit.which(n, q.kind.names), f)
## ---------- further in ----------
## Fills the corridor. You cannot kill it here, but it does slow down when it hurts.
func crush(m: Horde.Mon, d: float, _to: Vector2, _far: float) -> void:
	var b: Dictionary = m.b; var pl: Player = g.player; var T: Trip = g.trip; b.off = maxf(0, b.off - d * .3); var gap: float = T.along(pl.p) - b.s
	var sp: float = (7.8 if gap > 19 else 5.95 if gap > 9.5 else 4.9) * (1 - .72 * b.off) * (1 + .04 * g.loop); if g.clock < 3.0: sp *= .35
	b.s = minf(b.s + sp * d, T.long); m.p = T.point(b.s); var u := (T.point(b.s + 1.8) - T.point(b.s - 1.8)).normalized(); if u != Vector2(): m.yaw = lerp_angle(m.yaw, atan2(u.x, u.y), minf(1, d * 5))
	b.f = Lib.frame("walk", b.s * .17) if gap > 3.4 else Lib.frame("idle", m.t * 1.6); b.open = 1.0
	for a: Array in g.props.duplicate(): if (a[1] - m.p).dot(u) < 1.9 and a[1].distance_to(m.p) < 3.9: g.prop_hurt(a, 500)
	if int(b.s * .45) != int((b.s - sp * d) * .45): g.shake(clampf(.5 - gap * .015, .06, .4)); Sfx.hit("crush", m.p, 1, .5)
	if randf() < d * .9: Sfx.hit(["it_boss_crush", "groan", "groan"].pick_random(), m.p, 2, randf_range(.6, 1.1))
	if randf() < d * 9: g.fx.splat(m.p.x + randfn(0, 1.6), m.p.y + randfn(0, 1.2), randf_range(.5, 1.6), false, .6)
	if gap < 2.5 and pl.hp > 0 and b.t > .45: b.t = 0.0; pl.hurt(15 * pw(), m.p); pl.push += u * 9; Sfx.hit("claw", m.p, 2)
## The place is his. He has the keys to all of it, and he repapers when he is losing.
const PAPER := [[2, 6], [8, 13], [9, 14]]
const TENANTS := [["hound", "hound", "lurk"], ["porter", "moth", "moth"], ["guest", "guest", "tangle"]]
func landlord(m: Horde.Mon, d: float, to: Vector2, far: float) -> void:
	var b: Dictionary = m.b; var pl: Player = g.player; var K: int = b.phase
	if K < 2 and m.hp < m.top * [.68, .36][K] and b.act != "sink": act(m, "sink"); g.shake(.8); Sfx.play("it_boss_landlord", 1, .7); return
	match b.act:
		"think":
			hunt(m, to, 2.9 + K * .5, d); b.f = Lib.frame("walk", m.t * (.36 + .05 * K)); b.open = 1.4 if lost(m, "jaw") else .85
			if far < 4.0 and b.t > .5 and b.last != "slam": act(m, "slam")
			elif b.t > 1.7 - K * .3: var can := ["rip", "knock", "open"].filter(func(x: String) -> bool: return x != b.last and (x != "open" or g.horde.mons.size() < 9)); act(m, can.pick_random())
		"slam":
			b.f = Lib.frame("atk", b.t / 1.15); turn(m, to, d, 3)
			if b.n == 0: b.n = 1; ring(m.p + to.normalized() * minf(far, 3.2), 2.6 if not (lost(m, "aL") or lost(m, "aR")) else 1.8, .62, 27)
			if K > 0 and b.n == 1 and b.t > .55: b.n = 2; ring(pl.p + pl.v * .3, 2.1, .7, 22)
			if b.t > 1.25: act(m, "think")
		"rip": # tears the paper off the floor in strips
			b.f = Lib.frame("atk", minf(.32, b.t * .5) if b.t < .8 else b.t - .45); turn(m, to, d, 2)
			if b.n == 0: b.n = 1; Sfx.hit("it_rip", m.p, 3); var n := 3 + K * 2; for i in n: lane(m.p, to.normalized().rotated((i - (n - 1) * .5) * .42), 15, .75, .95, 21, "slash")
			if b.t > 1.4: act(m, "think")
		"knock": # three times, from underneath
			b.f = Lib.frame("idle", m.t * .4); turn(m, to, d, 3); if b.n < 3 + K and b.t > b.n * .5: b.n += 1; ring(g.level.slide(pl.p + pl.v * .4, .3), 1.8, .85, 22); Sfx.hit("it_knock", pl.p, 0, .8)
			if b.t > 2.2 + K * .4: act(m, "think")
		"open": # his face is a door, and somebody always lives behind it. This is when it hurts him
			b.f = Lib.frame("two", b.t / 3.6); turn(m, to, d, 1.5); b.open = 2.0 if b.t > .5 and b.t < 3.0 else 1.0; var q := m.p + fwd(m) * 1.3
			if b.t < .1 and b.n == 0: b.n = 1; Sfx.hit("it_creak", m.p, 4)
			if b.t > .5 and b.t < 2.8 and far < 15: pl.push += (q - pl.p).normalized() * 9 * d * (0 if pl.dash > 0 else 1); for k in 2: var w := q + fwd(m).rotated(randfn(0, .5)) * randf_range(2, 8); g.fx.puff(v3(w, randf_range(.5, 3)), .18, Color(.8, .7, .35, .3), .5, (v3(q, 4.0) - v3(w, 1.5)) * 1.4)
			if b.n > 0 and b.n < 4 + K and b.t > .7 + b.n * .4: var o: Horde.Mon = g.horde.add(TENANTS[K][(b.n - 1) % 3], g.level.slide(q, .8), false); o.y = 2.6; o.vy = 2; o.push = fwd(m).rotated(randf_range(-.6, .6)) * randf_range(7, 13); o.mad = true; o.used = true; b.n += 1; g.fx.flash(v3(q, 4), Color(1, .9, .5), 4, .15, 8)
			if b.t > 3.6: b.open = 1.0; act(m, "think")
		"sink": # into the floor, and up again in another room that is the same room
			if b.t < 1.0:
				b.f = Lib.frame("idle", m.t); m.y = -6.5 * ease(b.t, 2.0); if randf() < d * 40: g.fx.puff(v3(m.p + Vector2(randfn(0, .8), randfn(0, .8)), .2), .6, Color(.5, .42, .15, .5), .9)
			elif b.n == 0:
				b.n = 1; m.y = -7; b.phase = K + 1; g.level.repaper(PAPER[K + 1][0], Level.THEMES[PAPER[K + 1][1]]); Sfx.play("it_rip", 4, .6); g.shake(.6); g.ui.say(["Welcome to the hotel", "It is your birthday"][K], 2.0); for o: Horde.Mon in g.horde.mons.duplicate(): if o != m and not o.dead: g.horde.hurt(o, 9999, Vector3.UP, v3(o.p, 1), "blast")
			elif b.n == 1 and b.t > 1.9: b.n = 2; m.p = g.level.slide(pl.p + pl.v * .3, 1.3); ring(m.p, 2.9, 1.0, 30, "slam")
			elif b.n == 2 and b.t > 2.85:
				b.f = Lib.frame("atk", .2); m.y = -6.5 * (1 - clampf((b.t - 2.85) / .35, 0, 1)); if b.t > 3.3: m.y = 0; act(m, "think")
