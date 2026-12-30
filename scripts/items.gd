class_name Items extends Node3D
## What every item does when it is used. Each one owns its projectile, its light, its sound and its mess.
var g: Node # Game
var live: Array = [] # [{n: node, t, life, tick: Callable, done: Callable}]
var turrets: Array = []
var lures: Array = [] # [pos, radius, until]
var pace := 1.0 # how fast time runs for the horde
var stop_t := 0.0
var jet: Array = []
var blaze := OmniLight3D.new()
var owed := 0.0 # fuel not thrown yet
var thrown := 0
var lead := 0.0 # how far the front of the stream has got
const THROW := 15.0
var nozzle := Vector3()
var aimed := Vector3() # where it pointed a frame ago
var breath: Array = []
var beams: Array = []
var kiss: Array = []
var pools: Array = [] # [pos, r, t]
var tents: Array = []
var haze: MeshInstance3D
var draw_in: MeshInstance3D
var now := 0.0
var mesh := {}
func setup(game: Node) -> void:
	g = game
	jet.append(keep("fire_jet")); blaze.visible = false; blaze.light_color = Color(1, .42, .1); blaze.omni_range = 15; blaze.omni_attenuation = 1.2; add_child(blaze)
	for i in 2: breath.append(keep("ice_breath"))
	for i in 4: beams.append(keep("sun_beam")); kiss.append(keep("sun_kiss"))
	draw_in = keep("ion_draw"); haze = keep("grind_haze", Forge.rod(.11, .5))
	mesh = {mine = Arms.mine_mesh(), saw = Forge.plate(Forge.disc_outline(.17, 16, .035, .12), .01, .002), sawdisc = Forge.lathe([[.0, 0], [.0, .23]], 40), dart = Forge.vase([[-.09, .002], [-.05, .022], [.03, .016], [.12, .001]], 16, 14), fang = Forge.horn(Vector3(0, 0, -.12), Vector3(0, .02, .05), Vector3(0, 0, .2), .03), wall = Forge.grid(4, 64, func(a: float, b: float) -> Vector3: return Vector3(cos(-b * TAU), a, sin(-b * TAU))), shell = Forge.vase([[-.13, .03], [-.1, .06], [.05, .06], [.15, .002]], 24, 24), pup = Forge.vase([[-.07, .02], [-.05, .035], [.04, .03], [.08, .002]], 16, 16), ball = Forge.ball(1.0, Vector3.ONE, 48), glob = Forge.ball(.17, Vector3.ONE, 28), nail = Forge.lathe([[-.14, 0], [-.14, .022], [-.125, .022], [-.12, .008], [.1, .008], [.15, 0]], 10), spike = Forge.lathe([[0, .13], [.5, .1], [1.0, 0]], 6), arm = tentacle(), hoop = Forge.ring(.2, .018, 40)}
func tentacle() -> ArrayMesh:
	return Forge.grid(60, 18, func(u: float, v: float) -> Vector3: var r := .26 * pow(1.02 - u, .85) * (1 + .05 * sin(u * 70)); return Vector3(cos(-v * TAU) * r, u * 2.6, sin(-v * TAU) * r))
func keep(id: String, m: Mesh = null) -> MeshInstance3D: var n := Vfx.node(id, m); n.visible = false; add_child(n); return n
func reset() -> void:
	for e: Dictionary in live:
		if e.has("extra"): e.extra.queue_free()
		if e.has("tidy"): e.tidy.call()
		if e.n: e.n.queue_free()
	for t: Dictionary in turrets:
		t.n.queue_free()
		if t.extra: t.extra.queue_free()
	live.clear(); turrets.clear(); hum.clear(); sewn = []; lures.clear(); pools.clear(); pace = 1; stop_t = 0
	for q: Array in [jet, breath, beams, kiss, [haze, draw_in]]: for n: Node3D in q: n.visible = false
	blaze.visible = false
## ---------- small tools ----------
func run_on(n: Node3D, life: float, tick := Callable(), done := Callable()) -> Dictionary:
	if n and n.get_parent() == null: add_child(n)
	var e := {n = n, t = 0.0, life = life, tick = tick, done = done, dead = false}; live.append(e); return e
func vis(id: String, x: Transform3D, life: float, tint := Color.WHITE, amt := 1.0, m: Mesh = null) -> Dictionary:
	var n := Vfx.node(id, m); n.set_instance_shader_parameter("tint", tint); n.set_instance_shader_parameter("amt", amt); n.set_instance_shader_parameter("age", 0.0); add_child(n); n.global_transform = x
	return run_on(n, life)
func board(id: String, p: Vector3, r: float, life: float, tint := Color.WHITE) -> Dictionary: return vis(id, Transform3D(Basis.from_scale(Vector3.ONE * r), p), life, tint)
func disc(id: String, p: Vector2, r: float, life: float, amt := 1.0, y := .05) -> Dictionary: return vis(id, Transform3D(Basis(Vector3.UP, randf() * TAU) * Basis.from_scale(Vector3(r, 1, r)), Vector3(p.x, y + randf() * .02, p.y)), life, Color.WHITE, amt)
func line(id: String, a: Vector3, b: Vector3, w: float, life: float, tint := Color.WHITE, amt := 1.0) -> Dictionary: return vis(id, Vfx.span(a, b, w), life, tint, amt)
func solid(m: Mesh, mat: Variant, x: Transform3D) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = m; n.material_override = Forge.mat(mat) if mat is String else mat; add_child(n); n.global_transform = x; return n
static func v3(p: Vector2, y := 1.05) -> Vector3: return Vector3(p.x, y, p.y)
static func v2(p: Vector3) -> Vector2: return Vector2(p.x, p.z)
## ---------- up and down ----------
## Looking through his eyes or over his shoulder, a shot climbs or dips towards whatever is under the crosshair. From above everything stays level.
var tilted := false
var tk := 0.0 # climb per metre
var ty := 1.05 # height at the muzzle
var td := 0.0 # how far out the muzzle is
var tb := 0.0 # the lowest ground a shot can come down to: less than nothing on a staircase
## Somebody on the stairs, higher or lower than he is, whom this shot is meant for.
func on_steps(u: Vector2) -> Horde.Mon:
	var best: Horde.Mon = null
	var bd := 22.0
	var pl: Player = g.player
	for m: Horde.Mon in g.horde.mons:
		var t: Vector2 = m.p - pl.p
		var l := t.length()
		if m.dead or m.ally or m.y < -3 or m.sunk() or t.dot(u) < 0 or absf(t.cross(u)) > m.k.r + .45 or l > bd or not g.level.sees(pl.p, m.p):
			continue
		bd = l
		best = m
	return best if best and absf(-best.low - g.high()) > .2 else null
func sight(m: Vector3) -> void:
	tilted = g.seen() > 0 and not g.chase.on; tk = 0; ty = 1.05; td = 0
	tb = minf(0, g.high())
	if g.level.stacked and not g.chase.on:
		var up := on_steps(g.player.aim)
		if up:
			tb = minf(tb, -up.low)
			if not tilted: # from above: the shot goes to him by itself
				tilted = true
				td = v2(m).distance_to(g.player.p)
				ty = m.y
				tk = clampf((chest(up).y - ty) / maxf(.5, up.p.distance_to(g.player.p) - td), -3, 3)
				return
	if not tilted: return
	var pl: Player = g.player; var o: Vector3 = g.aim_point(); td = v2(m).distance_to(pl.p); ty = m.y; var l: float = v2(o).distance_to(pl.p) - td
	tk = clampf((o.y - ty) / l if l > .8 else tan(g.look.y), -3, 3)
func hy(l: float) -> float: return clampf(ty + tk * (l - td), .04 + tb, g.level.top() - .04) if tilted else 1.05 + g.high()
func pt(q: Vector2) -> Vector3: return v3(q, hy(q.distance_to(g.player.p)))
func fw(u: Vector2) -> Vector3: return Vector3(u.x, tk if tilted else 0.0, u.y).normalized()
func limit() -> float: # where the line meets the floor or the ceiling
	if not tilted or absf(tk) < .001: return 999.0
	return maxf(.3, td + ((ty - .04 - tb) / -tk if tk < 0 else (g.level.top() - .04 - ty) / tk))
func foot(m: Horde.Mon) -> float: return m.y if g.level.flights.is_empty() else m.y - m.low
func ground(p: Vector2) -> float: return 0.0 if g.level.flights.is_empty() else g.level.climb(p)
func tall(m: Horde.Mon) -> float: return foot(m) + (m.lib.meta.h as float) * m.size
func meets(m: Horde.Mon, y: float) -> bool: return y < tall(m) + .3 and y > foot(m) - .5
func under(r: float, y: float) -> float: return r if y < 1.6 else sqrt(r * r - (y - 1.6) * (y - 1.6)) if y - 1.6 < r else -9.0 # how wide a burst overhead still is down here
func gone(b: Vector3) -> bool: return b.y > Roofs.H - .04 and b.y < Roofs.H + .8 and g.level.covered(v2(b)) or b.y < .06 + ground(v2(b)) or b.y > g.level.top() - .04
static func face(p: Vector3, u: Vector3) -> Transform3D: return Transform3D(Basis.looking_at(-u, Vector3.UP if absf(u.normalized().y) < .98 else Vector3.RIGHT), p)
func hits(p: Vector2, u: Vector2, far: float, fat := .05, y := INF) -> Array:
	var o := []
	for m: Horde.Mon in g.horde.mons:
		if m.dead or m.ally or m.y < -3 or m.sunk(): continue
		var t := m.p - p; var a := t.dot(u)
		if a < -.2 or a > far + m.k.r: continue
		var c := absf(t.cross(u)); var w: float = m.k.r * 1.12 + fat
		if c < w and (y == INF or meets(m, y)) and (not tilted or meets(m, hy(a))): o.append([maxf(.2, a - sqrt(w * w - c * c) * .6), m])
	o.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); return o
func reach(p: Vector2, u: Vector2, far: float, y := INF) -> Array: # [distance, wall normal or null, prop or null]
	var w: Array = g.level.ray(p, u, far, false, true); var o := [far, null, null]
	if not w.is_empty(): o = [w[0], w[1], null]
	if limit() < o[0]: o = [limit(), Vector2(), null]
	var q: Array = g.props_hit(p, u, o[0]); if not q.is_empty() and (y == INF or y < 1.5) and (not tilted or hy(q[0]) < 1.5): o = [q[0], null, q[1]]
	return o
func chest(m: Horde.Mon, k := .55) -> Vector3: return Vector3(m.p.x, clampf((m.lib.meta.h as float) * m.size * k, .3, 1.7) + foot(m), m.p.y)
func close(p: Vector2, r: float, skip := [], see := true) -> Horde.Mon:
	var best: Horde.Mon = null; var bd := r
	for m: Horde.Mon in g.horde.mons:
		if m.dead or m.ally or m.y < -3 or m in skip: continue
		var l: float = m.p.distance_to(p) - m.k.r
		if l < bd and (not see or g.level.sees(p, m.p)): bd = l; best = m
	return best
func hurt(m: Horde.Mon, dmg: float, u: Vector2, how := "bullet", up := 0.0) -> void: if not m.dead: g.horde.hurt(m, dmg, Vector3(u.x, up, u.y), chest(m, randf_range(.35, .75)), how)
func snd(k: String, p: Vector2, db := -6.0, pitch := 1.0, gap := .03) -> void: Sfx.hit("it_" + k, p, db, pitch, gap)
## ---------- triggers ----------
func fire(q: Dictionary, m: Vector3, side: int, s: Dictionary) -> void:
	var pl: Player = g.player; var p := pl.p; var u := pl.aim; var dmg: float = q.dmg * pl.power; sight(m); if g.made.on: g.made.tale.shot(p, u)
	match q.id:
		"nine": nine(p, u.rotated(randfn(0, .02)), m, dmg)
		"rattler": rattler(p, u.rotated(randfn(0, .075)), m, dmg)
		"carbine": carbine(p, u.rotated(randfn(0, .018)), m, dmg, int(s.n) % 4 == 0)
		"thumper": thumper(m, pl.target, dmg)
		"pistols": sisters(p, u.rotated(randfn(0, .022)), m, dmg, side)
		"judge": judge(p, u, m, dmg)
		"leech": leech(u, m, dmg)
		"shotgun": shotgun(p, u, m, dmg)
		"ripsaw": ripsaw(u, m, dmg)
		"hornet": hornet(u, m, dmg, s)
		"grinder": grinder(p, u.rotated(randfn(0, .035)), m, dmg * (1 + .5 * s.heat))
		"rainmaker": rainmaker(m, pl.target, dmg)
		"limpet": limpet(u, m, dmg)
		"sinkhole": sinkhole(m, pl.target, dmg)
		"crematory": crematory(p, u, dmg)
		"winter": winter(p, u, dmg)
		"sunline": sunline(p, u, dmg)
		"choir": choir(p, u, m, dmg)
		"laser": laser(p, u.rotated(randfn(0, .008)), m, dmg)
		"rocket": rocket(u, m, dmg)
		"plasma": plasma(u, m, dmg)
		"orb": orb(u, m, dmg)
		"ion": ion(p, u, m, dmg)
		"magma": magma(p, u.rotated(randfn(0, .04)), m, dmg * (1 + .3 * s.heat))
	tilted = false
func sisters(p: Vector2, u: Vector2, m: Vector3, dmg: float, side: int) -> void:
	var c := Color(1, .7, .38); var r := reach(p, u, 26); var h := hits(p, u, r[0])
	snd("pistols", p, -9, 1.18 if side else .92); g.shake(.04); g.fx.casing(m - fw(u) * .35, Vector3(-u.y, 0, u.x) * (1 if side else -1)); g.fx.flash(m, c, 2.6, .05)
	if h.size() > 0: r[0] = h[0][0]; hurt(h[0][1], dmg, u)
	elif r[2]: g.prop_hurt(r[2], dmg)
	elif r[1] != null: g.fx.sparks(pt(p + u * r[0]), v3(r[1], .2), 4, c)
	board("sisters_star", m, .34, .07, c); line("sisters_line", m, pt(p + u * r[0]), .035, .11, c)
func judge(p: Vector2, u: Vector2, m: Vector3, dmg: float) -> void:
	snd("judge", p, -1); g.shake(.42); g.fx.flash(m, Color(1, .5, .15), 6, .12, 11); board("judge_ring", m + fw(u) * .2, .85, .5)
	var r := reach(p, u, 30); var h := hits(p, u, r[0]); var a := m
	if h.is_empty(): line("judge_line", a, pt(p + u * r[0]), .06, .4); if r[2]: g.prop_hurt(r[2], dmg)
	if h.is_empty(): return
	var done := []; var o: Horde.Mon = h[0][1]; var delay := 0.0
	while o and done.size() < 6:
		done.append(o); var b := chest(o); var w := (v2(b) - v2(a)).normalized(); var from := a; var hit := o; var k := dmg; var first := done.size() == 1
		run_on(null, delay, Callable(), func(_e: Dictionary) -> void: line("judge_line", from, b, .07, .45); g.fx.flash(b, Color(1, .4, .1), 2.5, .08); hurt(hit, k, w); if not first: snd("judge_hop", v2(b), -5, 1 + done.find(hit) * .13, .01))
		delay += .055; dmg *= .84; a = b; o = close(o.p, 6.5, done)
func leech(u: Vector2, m: Vector3, dmg: float) -> void:
	snd("leech", v2(m), -4); g.fx.spray(m, fw(u), 5, 4, false, .2, .03)
	var n := solid(mesh.fang, "bone", face(m, fw(u))); var pos := [m]; var f := fw(u); var high := tilted
	run_on(n, 1.0, func(e: Dictionary, d: float) -> void:
		var a: Vector3 = pos[0]; var b := a + f * 27 * d; pos[0] = b; n.position = b; var h := hits(v2(a), u, 27 * d, .12, b.y if high else INF)
		if h.size() > 0: e.dead = true; suck(h[0][1], dmg, u)
		elif g.level.stops(b.x, b.z) or gone(b): e.dead = true; board("leech_kiss", a, .3, .3); g.fx.splat(a.x, a.z, .4))
func suck(o: Horde.Mon, dmg: float, u: Vector2) -> void:
	hurt(o, dmg, u); board("leech_kiss", chest(o), .55, .35); var v := vis("leech_vein", Vfx.span(chest(o), g.player.tip(), .06, .025), 1.3); var tick := [0.0]
	v.tick = func(e: Dictionary, d: float) -> void:
		var pl: Player = g.player; e.n.global_transform = Vfx.span(chest(o), pl.tip(), .075, .03); e.n.set_instance_shader_parameter("age", e.t / e.life); tick[0] += d
		if o.dead or o.p.distance_to(pl.p) > 16 or pl.hp <= 0: e.t = maxf(e.t, e.life * .8); return
		if tick[0] > .3: tick[0] = 0; hurt(o, dmg * .45, (pl.p - o.p).normalized() * .3); pl.hp = minf(pl.top, pl.hp + 1.6); snd("leech_sip", o.p, -13, 1, .1)
func shotgun(p: Vector2, u: Vector2, m: Vector3, dmg: float) -> void:
	Sfx.play("shotgun_shot_bay", -5, 1, .05); g.shake(.3); g.fx.flash(m, Color(1, .72, .35), 4, .06); run_on(null, .25, Callable(), rack_out); g.fx.spawn(g.fx.glow, m, fw(u) * .5, .3, .05, Color(1, .68, .3), 2, .35, 0, 0, .5, 3); g.fx.puff(m, .14, Color(.3, .3, .3, .25), .6, fw(u) * 1.5)
	var k := tk
	for i in 10:
		var w := u.rotated(randfn(0, .09)); tk = k + randfn(0, .06); var r := reach(p, w, 22); var h := hits(p, w, r[0])
		if h.size() > 0: r[0] = h[0][0]; hurt(h[0][1], dmg * randf_range(.8, 1.2) * clampf(1.25 - r[0] * .06, .35, 1), w)
		elif r[2]: g.prop_hurt(r[2], dmg)
		elif r[1] != null: g.fx.sparks(pt(p + w * r[0]), v3(r[1], .2), 3)
		g.fx.tracer(m, pt(p + w * r[0]), Color(1, .75, .4))
## The shell leaves when the forend comes back, not when the trigger is pulled.
func rack_out(_e: Dictionary) -> void:
	var pl: Player = g.player; snd("rack_back", pl.p, -5)
	run_on(null, .17, Callable(), func(_q: Dictionary) -> void: snd("rack_home", g.player.p, -4))
	g.fx.casing(pl.tip() - v3(pl.aim, 0) * .62, Vector3(-pl.aim.y, .2, pl.aim.x), true); g.fx.puff(pl.tip() - v3(pl.aim, 0) * .6, .05, Color(.3, .3, .3, .3), .5)
func nine(p: Vector2, u: Vector2, m: Vector3, dmg: float) -> void:
	var r := reach(p, u, 26); var h := hits(p, u, r[0]); snd("nine", p, -8); g.shake(.05); g.fx.casing(m - fw(u) * .25, Vector3(-u.y, 0, u.x)); g.fx.flash(m, Color(1, .75, .4), 2.2, .05); board("nine_pop", m, .2, .06)
	if h.size() > 0: r[0] = h[0][0]; hurt(h[0][1], dmg, u)
	elif r[2]: g.prop_hurt(r[2], dmg)
	elif r[1] != null: g.fx.sparks(pt(p + u * r[0]), v3(r[1], .2), 3)
	g.fx.tracer(m, pt(p + u * r[0]), Color(1, .8, .5), .016)
func rattler(p: Vector2, u: Vector2, m: Vector3, dmg: float) -> void:
	var r := reach(p, u, 18); var h := hits(p, u, r[0]); snd("rattler", p, -10, randf_range(.9, 1.12)); g.shake(.05); g.fx.casing(m - fw(u) * .5, Vector3(-u.y, .3, u.x)); g.fx.flash(m, Color(1, .6, .25), 1.8, .04); line("rattle_spit", m, m + fw(u) * randf_range(.35, .6), .13, .05)
	if h.size() > 0: r[0] = h[0][0]; hurt(h[0][1], dmg, u)
	elif r[2]: g.prop_hurt(r[2], dmg)
	elif r[1] != null: g.fx.sparks(pt(p + u * r[0]), v3(r[1], .2), 2, Color(1, .7, .3), 5)
	if randf() < .5: g.fx.tracer(m, pt(p + u * r[0]), Color(1, .65, .3), .013)
func carbine(p: Vector2, u: Vector2, m: Vector3, dmg: float, hot: bool) -> void:
	var r := reach(p, u, 30); var h := hits(p, u, r[0]); snd("carbine", p, -7, randf_range(.96, 1.05)); g.shake(.09); g.fx.casing(m - fw(u) * .6, Vector3(-u.y, .1, u.x)); g.fx.flash(m, Color(1, .7, .35), 3, .05); board("carbine_brake", m, .42, .06)
	var n := 0
	for q: Array in h:
		hurt(q[1], dmg * (1.35 if hot else 1.0), u); n += 1
		if not hot or n >= 4: r[0] = q[0]; r[1] = null; r[2] = null; break
	if r[2]: g.prop_hurt(r[2], dmg)
	elif r[1] != null: g.fx.sparks(pt(p + u * r[0]), v3(r[1], .2), 4)
	if hot: line("carbine_round", m, pt(p + u * r[0]), .05, .12); snd("carbine_hot", p, -14)
	else: g.fx.tracer(m, pt(p + u * r[0]), Color(1, .85, .6), .015)
func thumper(m: Vector3, to: Vector2, dmg: float) -> void:
	var a := v2(m); var far := clampf(a.distance_to(to), 2.0, 13.0); var u: Vector2 = g.player.aim; var t := .28 + far * .035; snd("thumper", a, -2); g.shake(.3); g.fx.flash(m, Color(1, .6, .25), 4, .08); board("thump_smoke", m + v3(u, 0) * .3, .75, .6)
	run_on(null, .22, Callable(), func(_e: Dictionary) -> void: snd("thump_open", g.player.p, -7); g.fx.throw_bit(g.fx.brass, g.player.tip() - v3(g.player.aim, 0) * .5, v3(-g.player.aim * 1.2, 2.2), 3.4, Color(1, .8, .4), 0)); run_on(null, .97, Callable(), func(_e: Dictionary) -> void: snd("thump_shut", g.player.p, -6))
	var n := solid(mesh.pup, "brass", Transform3D(Basis(), m)); var s := {p = m, v = Vector3(u.x * far / t, 12 * t * .5 - m.y / t + .3, u.y * far / t), hop = 0}; if tilted and tk > .06: s.v = fw(u) * 16 + Vector3.UP * 1.5 # pointed up, it goes up
	run_on(n, 2.2, func(e: Dictionary, d: float) -> void:
		s.v.y -= 12 * d; var b: Vector3 = s.p + s.v * d
		if g.level.stops(b.x, b.z): s.v.x *= -.45; s.v.z *= -.45; b.x = s.p.x; b.z = s.p.z; snd("thump_tink", v2(b), -10)
		if b.y > g.level.top() - .1: b.y = g.level.top() - .1; s.v.y *= -.4; snd("thump_tink", v2(b), -10)
		if b.y < .08:
			b.y = .08; s.v = Vector3(s.v.x * .45, absf(s.v.y) * .4, s.v.z * .45); s.hop += 1; snd("thump_tink", v2(b), -9)
			if s.hop >= 2: e.dead = true
		s.p = b; n.position = b; n.rotate(Vector3(u.y, 0, -u.x), d * 14); g.fx.puff(b, .06, Color(.35, .33, .3, .35), .5, Vector3())
		if close(v2(b), .25, [], false) and b.y < 1.7: e.dead = true
		if e.dead: g.horde.blast(v2(b), under(3.3, b.y), dmg); snd("thump_boom", v2(b), -1))
## ---------- the marine's own moves ----------
func slam(p: Vector2) -> void:
	var pw: float = g.player.power; snd("slam", p, 3); g.shake(.95); g.fx.scorch(p.x, p.y, .7); disc("slam_wave", p, 5.6, 1.1); vis("slam_wall", Transform3D(Basis.from_scale(Vector3(5.2, 1.5, 5.2)), v3(p, 0)), .6, Color.WHITE, 1, mesh.wall); g.fx.flash(v3(p, .6), Color(1, .55, .2), 7, .3, 12)
	for i in 14: g.fx.puff(v3(p + Vector2.from_angle(i * TAU / 14) * 1.2, .15), .5, Color(.13, .11, .1, .5), 1.0, v3(Vector2.from_angle(i * TAU / 14) * 5, .6))
	for o: Horde.Mon in g.horde.near(p, 7.5):
		var d: float = o.p.distance_to(p) - o.k.r
		if o.dead or d > 5.2 or not g.level.sees(p, o.p): continue
		var u: Vector2 = (o.p - p).normalized(); g.horde.hurt(o, (130 if d < 1.6 else 55) * pw, Vector3(u.x, .7, u.y), chest(o), "blast" if d < 1.6 else "slam")
		if not o.dead and o.k.mass < 90: o.push = u * (17 - 2 * d) / sqrt(o.k.mass); o.pin = 1.0; if o.k.mass < 5: o.vy = 5.5; o.y = maxf(o.y, .01)
	g.props_blast(p, 3)
func aura() -> void:
	run_on(null, Player.RAGE, func(_e: Dictionary, d: float) -> void:
		var pl: Player = g.player; if randf() < d * 26: g.fx.spawn(g.fx.glow, v3(pl.p + Vector2(randfn(0, .25), randfn(0, .25)), randf_range(.4, 1.7)), Vector3(0, 1.6, 0), .1, .4, Color(1, .15, .05), 3, 0, 0, 1, .8, 1.3)
		if randf() < d * 6: g.fx.flash(v3(pl.p, 1.4), Color(1, .12, .05), 2.2, .3, 6))
## The empty one hits the floor.
func dropped_mag(gun: Node3D) -> void:
	var n := Node3D.new(); add_child(n); Guns.magazine(n); n.global_transform = (gun.get_node("Well") as Node3D).global_transform * Transform3D(Basis(), Vector3(0, -.2, 0)); var s := {v = Vector3(randf_range(-.4, .4), -1.2, randf_range(-.4, .4)), hit = 0, w = Vector3(randf_range(-7, 7), randf_range(-4, 4), randf_range(-7, 7))}
	run_on(n, 9.0, func(_e: Dictionary, d: float) -> void:
		if s.hit > 2: return
		s.v.y -= 9.8 * d; n.position += s.v * d; n.rotation += s.w * d
		if n.position.y < .03 and s.v.y < 0:
			n.position.y = .03; s.hit += 1; s.v = Vector3(s.v.x * .5, -s.v.y * .3, s.v.z * .5); s.w *= .5
			if s.hit == 1: snd("thump_tink", v2(n.position), -16, .7)
			if s.hit > 2: n.rotation = Vector3(PI / 2, n.rotation.y, PI / 2))
func punch(p: Vector2, u: Vector2, side: int, hard := 0.0) -> void:
	var pw: float = g.player.power; snd("punch", p, -7, randf_range(.9, 1.15)); board("fist_arc", v3(p + u * 1.15, 1.25), .95, .16, Color(1, .22, .08, randf()))
	var n := 0
	for o: Horde.Mon in g.horde.near(p, 4.5):
		var to := o.p - p; if o.dead or to.length() > 2.3 + o.k.r or to.normalized().dot(u) < .25 and to.length() > 1: continue
		n += 1; g.horde.hurt(o, (120.0 if hard <= 0 else hard) * pw, Vector3(u.x - u.y * .5 * side, .35, u.y + u.x * .5 * side), chest(o), "fist")
	if n > 0: snd("punch_hit", p, -1, randf_range(.85, 1.1)); g.shake(.28); if hard <= 0: g.player.hp = minf(g.player.top, g.player.hp + .8 * n)
	for a: Array in g.props.duplicate(): if (a[1] as Vector2).distance_to(p + u) < 1.4: g.prop_hurt(a, 60)
func ripsaw(u: Vector2, m: Vector3, dmg: float) -> void:
	snd("ripsaw", v2(m), -8, randf_range(.95, 1.1)); g.shake(.08); var n := Node3D.new(); add_child(n); n.position = m; var b := solid(mesh.saw, "chrome", Transform3D()); b.reparent(n, false); b.rotation = Vector3(0, 0, PI / 2); var f := Vfx.node("saw_blur", mesh.sawdisc); n.add_child(f); f.rotation.x = PI / 2; f.position.y = .012
	var s := {p = v2(m), v = u.rotated(randfn(0, .03)) * 19 * Vector2(fw(u).x, fw(u).z).length(), left = 4, cut = {}, y = m.y, k = fw(u).y}; var high := tilted
	run_on(n, 2.6, func(e: Dictionary, d: float) -> void:
		var sp: float = s.v.length(); var w: Vector2 = s.v / sp; var r: Array = g.level.ray(s.p, w, sp * d + .15, false, true)
		b.rotation.y += d * 45; n.rotation.z = sin(e.t * 9) * .12
		if not r.is_empty() and r[0] < sp * d + .15:
			s.left -= 1; s.v = s.v.bounce(r[1]) * .9; s.cut.clear(); var at := v3(s.p + w * r[0], n.position.y); board("saw_gash", at, .55, .22); g.fx.flash(at, Color(1, .8, .5), 2, .06, 5); snd("saw_wall", s.p, -10, randf_range(.8, 1.3))
			if s.left <= 0: e.dead = true; g.fx.throw_bit(g.fx.brass, at, v3(s.v * .15, 2.5), 2.2, Color(.8, .85, .9), 0); return
		else: s.p += s.v * d
		s.y += s.k * 19 * d; if gone(v3(s.p, s.y)): s.k = -s.k; s.y = clampf(s.y, .08, g.level.top() - .06); s.left -= 1; snd("saw_wall", s.p, -12, randf_range(.8, 1.3)); if s.left <= 0: e.dead = true
		n.position = v3(s.p, s.y); var q: Array = g.props_hit(s.p, w, .3); if not q.is_empty() and s.y < 1.5: g.prop_hurt(q[1], dmg)
		for o: Horde.Mon in g.horde.near(s.p, 1.4):
			if o.dead or e.t < s.cut.get(o, -1.0) or o.p.distance_to(s.p) > o.k.r + .26 or high and not meets(o, s.y): continue
			s.cut[o] = e.t + .22; hurt(o, dmg, w); g.fx.spray(v3(s.p), v3(w.orthogonal() * (1 if randf() < .5 else -1), .5), 9, 6, o.k.ichor, .15, .05); s.v = s.v.rotated(randfn(0, .12))
			var free: Array = o.lib.limbs.filter(func(l: Array) -> bool: return (int(l[0]) & o.mask) == 0 and (l[2] as String).begins_with("f"))
			if not o.dead and o.k.mass < 5 and free.size() > 0 and randf() < .3: g.horde.sever(o, free.pick_random(), v3(w * 4, 3)))
func hornet(u: Vector2, m: Vector3, dmg: float, s: Dictionary) -> void:
	snd("hornet", v2(m), -13, randf_range(.9, 1.15)); var a := (int(s.n) % 3) * TAU / 3 + PI / 2; m += Vector3(-u.y, 0, u.x) * cos(a) * .035 + Vector3.UP * sin(a) * .035; g.fx.flash(m, Color(1, .8, .55), 1.4, .04, 5)
	var n := solid(mesh.dart, "chrome", face(m, fw(u))); var tr := Vfx.node("hornet_helix"); add_child(tr); var st := {p = m, v = (fw(u.rotated(randfn(0, .16))) + Vector3.UP * randf_range(-.04, .08)) * 15, o = null, look = 0.0}
	run_on(n, 1.5, func(e: Dictionary, d: float) -> void:
		st.look -= d
		if st.look < 0 or (st.o and st.o.dead):
			st.look = .12; st.o = null; var bd := 99.0
			for o: Horde.Mon in g.horde.mons: var w := o.p - v2(st.p); var l := w.length(); var c := l + 9 * absf(w.angle_to(v2(st.v))); if not o.dead and not o.ally and l < 13 and c < bd and g.level.sees(v2(st.p), o.p): bd = c; st.o = o
		if st.o: var want: Vector3 = (chest(st.o) - st.p).normalized(); st.v = (st.v.normalized().slerp(want, minf(1, d * 9 * (1 + e.t))) as Vector3) * (15 + e.t * 9)
		st.p += st.v * d; n.global_transform = face(st.p, st.v); tr.global_transform = Vfx.span(st.p - st.v.normalized() * minf(1.5, e.t * 14 + .05), st.p, .03)
		for o: Horde.Mon in g.horde.near(v2(st.p), 1.2):
			if not o.dead and o.p.distance_to(v2(st.p)) < o.k.r + .12 and st.p.y < tall(o) + .5: hurt(o, dmg, v2(st.v).normalized() * .6); e.dead = true; if randf() < .6: board("hornet_comb", st.p, .36, .3)
			if e.dead: break
		if not e.dead and (g.level.stops(st.p.x, st.p.z) or gone(st.p)): e.dead = true; board("hornet_comb", st.p - st.v * d, .28, .25)
		var q: Array = g.props_hit(v2(st.p), v2(st.v).normalized(), .25); if not q.is_empty() and st.p.y < 1.5: g.prop_hurt(q[1], dmg); e.dead = true
	, func(_e: Dictionary) -> void: tr.queue_free())
	live.back().extra = tr
func grinder(p: Vector2, u: Vector2, m: Vector3, dmg: float) -> void:
	snd("grinder", p, -7, randf_range(.96, 1.05), .03); g.shake(.09); g.fx.flash(m, Color(1, .4, .08), 3.6, .04); board("grind_petal", m + fw(u) * .1, randf_range(.26, .42), .045); g.fx.casing(m - fw(u) * .75, Vector3(-u.y, 0, u.x))
	var r := reach(p, u, 26); var left := 2; var stop: float = r[0]
	for h: Array in hits(p, u, r[0]):
		hurt(h[1], dmg, u); dmg *= .75; left -= 1
		if left <= 0: stop = h[0]; break
	if left > 0 and r[2]: g.prop_hurt(r[2], dmg)
	elif left > 0 and r[1] != null: g.fx.sparks(pt(p + u * stop), v3(r[1], .3), 5, Color(1, .4, .1)); g.fx.puff(pt(p + u * stop), .13, Color(.25, .22, .2, .4), .5)
	line("grind_line", m, pt(p + u * stop), .045, .07)
func rainmaker(m: Vector3, to: Vector2, dmg: float) -> void:
	snd("rainmaker", v2(m), -3); g.shake(.3); g.fx.flash(m, Color(1, .6, .2), 5, .1); for i in 7: g.fx.puff(m, .2, Color(.5, .45, .4, .35), .9, Vector3(randfn(0, .8), 1.8, randfn(0, .8)))
	var from := v2(m); to = from + (to - from).limit_length(15); var marks := []
	for i in 7: var o := to + (Vector2.from_angle(i * TAU / 6) * 2.1 if i < 6 else Vector2()) + Vector2(randfn(0, .25), randfn(0, .25)); marks.append(g.level.slide(o, .3)); var mk := disc("rain_mark", marks[i], .8, 1.0 + i * .07); mk.n.rotation.y = 0
	var n := solid(mesh.shell, Smith.fin("drab"), Transform3D(Basis(), m))
	run_on(n, .5, func(e: Dictionary, _d: float) -> void: var k: float = e.t / .5; var a := v3(from.lerp(to, k * .6), m.y + sin(k * PI / 2) * 5.5); var v := a - n.position; n.global_transform = face(a, v if v.length() > .001 else Vector3.UP); g.fx.puff(a, .1, Color(.6, .55, .5, .35), .7)
	, func(_e: Dictionary) -> void:
		var top := v3(from.lerp(to, .6), m.y + 5.5); g.fx.flash(top, Color(1, .8, .5), 1.2, .12, 9); snd("rain_split", v2(top), -8)
		for i in 7:
			var b := solid(mesh.pup, "brass", Transform3D(Basis(), top)); var at: Vector2 = marks[i]
			run_on(b, .48 + i * .07, func(e: Dictionary, _d: float) -> void: var k: float = e.t / e.life; var a := top.lerp(v3(at, 0), k) + Vector3.UP * sin(k * PI) * 1.2; var v := a - b.position; b.global_transform = face(a, v if v.length() > .001 else Vector3.DOWN); g.fx.spawn(g.fx.glow, a, Vector3(), .07, .18, Color(1, .5, .1), 2)
			, func(_f: Dictionary) -> void: vis("rain_ball", Transform3D(Basis.from_scale(Vector3.ONE * 1.25), v3(at, .35)), .75, Color.WHITE, 1, mesh.ball); g.fx.scorch(at.x, at.y, 1.1); g.fx.flash(v3(at, 1), Color(1, .5, .15), 2, .22, 7); snd("rain_hit", at, 0, randf_range(.85, 1.2), .02); g.horde.blast(at, 2.3, dmg, true, false)))
func limpet(u: Vector2, m: Vector3, dmg: float) -> void:
	snd("limpet", v2(m), -5); g.fx.flash(m, Color(1, .6, .3), 2, .06); var n := solid(mesh.mine, "gun", face(m, fw(u))); var bulb := MeshInstance3D.new(); bulb.mesh = Forge.ball(.025, Vector3.ONE, 14); bulb.material_override = Smith.fin("l_red"); bulb.position.z = -.03; n.add_child(bulb)
	var s := {o = null, off = Vector3(), stuck = -1.0, p = m, v = fw(u) * 21 + Vector3.UP * 1.2, ping = null, beep = 0.0}; var high := tilted
	run_on(n, 9.0, func(e: Dictionary, d: float) -> void:
		if s.stuck < 0:
			s.v.y -= 9 * d; var b: Vector3 = s.p + s.v * d
			for h: Array in hits(v2(s.p), v2(s.v).normalized(), v2(s.v).length() * d, .1, s.p.y if high else INF): s.o = h[1]; s.off = Vector3(-u.x * s.o.k.r * .8, chest(s.o).y - s.o.y, -u.y * s.o.k.r * .8); hurt(s.o, 8, u * .2); break
			if s.o or gone(b) or g.level.stops(b.x, b.z): s.stuck = 0.0; snd("limpet_stick", v2(s.p), -4); s.ping = Vfx.node("limpet_ping"); add_child(s.ping); s.p.y = maxf(s.p.y, .06)
			else: s.p = b; n.global_transform = face(b, s.v)
		else:
			s.stuck += d; s.beep -= d
			if s.o and not s.o.dead: s.p = v3(s.o.p, s.o.y) + s.off
			elif s.p.y > .07: s.p.y = maxf(.06, s.p.y - d * 5)
			n.position = s.p; bulb.scale = Vector3.ONE * (1.6 if fmod(s.stuck * (2 + s.stuck * 5), 1.0) < .5 else .7); s.ping.global_transform = Transform3D(Basis.from_scale(Vector3(.8, 1, .8)), v3(v2(s.p), .06)); s.ping.set_instance_shader_parameter("amt", 1.5 + floorf(s.stuck * 3))
			if s.beep < 0: s.beep = .34 - s.stuck * .15; snd("limpet_beep", v2(s.p), -13, 1 + s.stuck * .4, .02)
			if s.stuck > 1.45: e.dead = true
	, func(_e: Dictionary) -> void:
		if s.ping: s.ping.queue_free()
		var p := v2(s.p); g.fx.flash(s.p + Vector3.UP, Color(1, .5, .2), 8, .25, 12); vis("limpet_dome", Transform3D(Basis.from_scale(Vector3.ONE * 3.3), v3(p, .2)), .45, Color.WHITE, 1, mesh.ball); snd("limpet_boom", p, 0, randf_range(.9, 1.1)); g.fx.sparks(s.p, Vector3.UP * .5, 26, Color(1, .55, .2), 13); g.fx.scorch(p.x, p.y, 1.3); g.horde.blast(p, 3.3, dmg, true, false))
	live.back().tidy = func() -> void: if s.ping: s.ping.queue_free()
func sinkhole(m: Vector3, to: Vector2, dmg: float) -> void:
	snd("sinkhole", v2(m), -2); g.shake(.4); g.fx.flash(m, Color(.5, .2, 1), 7, .2, 10); var n := Node3D.new(); add_child(n); n.position = m; var core := solid(mesh.ball, black(), Transform3D()); core.reparent(n, false); core.scale = Vector3.ONE * .13
	var lens := Vfx.node("hole_lens", mesh.ball); n.add_child(lens); lens.scale = Vector3.ONE * .4; var acc := Vfx.node("hole_disc"); n.add_child(acc); acc.scale = Vector3(.45, 1, .45)
	var p0 := v2(m); to = p0 + (to - p0).limit_length(14); var u := (to - p0).normalized(); var w: Array = g.level.ray(p0, u, p0.distance_to(to), false, true); if not w.is_empty(): to = p0 + u * maxf(0, w[0] - .5)
	var up := clampf(hy(p0.distance_to(to)), .8, 2.8) if tilted else 1.1; var fly := maxf(.1, p0.distance_to(to) / 11); var s := {open = false, bite = 0.0}
	run_on(n, fly + 3.4, func(e: Dictionary, d: float) -> void:
		if e.t < fly: n.position = m.lerp(v3(to, up), e.t / fly); return
		if not s.open: s.open = true; snd("hole_open", to, 1)
		var k: float = (e.t - fly) / 3.4; var big := sin(minf(1, k * 5) * PI / 2) * (1 - pow(k, 9)); core.scale = Vector3.ONE * (.13 + .42 * big); lens.scale = Vector3.ONE * (.4 + 2.0 * big); acc.scale = Vector3(1, 1, 1) * (.45 + 2.0 * big); acc.rotation = Vector3(.25 * sin(e.t * 2), 0, .25 * cos(e.t * 1.7)); g.shake(.16); s.bite -= d; var eat: bool = s.bite < 0; if eat: s.bite = .16
		if randf() < d * 40: var a := randf() * TAU; var o := Vector3(cos(a), randf_range(-.2, .8), sin(a)) * randf_range(3, 6); g.fx.spawn(g.fx.glow, n.position + o, -o * 2.2, .03, .42, Color(.6, .3, 1), 0, .05, 0, 0, 0, 2)
		for o: Horde.Mon in g.horde.near(to, 7.5):
			var t: Vector2 = to - o.p; var l := t.length(); if o.dead or l > 7.5 or o.k.mass > 50: continue
			o.p += (t / maxf(l, .1)).rotated(.45) * minf(l, d * (9.5 - l) * 1.5 / maxf(1, sqrt(o.k.mass)))
			if l < 2: o.y = lerpf(o.y, .6, d * 6); o.vy = 0
			if eat and l < 1.0 + o.k.r: hurt(o, 60 if o.k.mass > 5 else 400, -t / maxf(l, .1), "blast", 1.0)
		for c: Horde.Corpse in g.horde.dead: var t: Vector2 = to - c.p; if t.length() < 6: c.v = t.normalized().rotated(.5) * (6.5 - t.length()) * 1.3
	, func(_e: Dictionary) -> void: snd("hole_snap", to, 3); g.shake(1); g.fx.flash(v3(to), Color(.6, .3, 1), 12, .4, 18); board("hole_snap", v3(to), 5.5, .45); g.horde.blast(to, 4.4, dmg, false, false); for i in 40: var v := Vector3(randfn(0, 1), randf_range(.2, 1), randfn(0, 1)).normalized(); g.fx.spawn(g.fx.glow, v3(to), v * randf_range(5, 16), .025, .7, Color(.7, .4, 1), 0, .05, 6, 1.5, 0, 2))
static func black() -> StandardMaterial3D:
	if not Forge.mats.has("_void"): var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color.BLACK; Forge.mats["_void"] = m
	return Forge.mats["_void"]
func cone(p: Vector2, u: Vector2, far: float, wide: float) -> Array:
	return g.horde.mons.filter(func(o: Horde.Mon) -> bool: var t: Vector2 = o.p - p; var l: float = t.length() - o.k.r; return not o.dead and not o.ally and l < far and absf(t.angle_to(u)) < wide + o.k.r / maxf(t.length(), .5) and (not tilted or hy(t.length()) < tall(o) + .9) and g.level.sees(p, o.p))
func crematory(p: Vector2, u: Vector2, dmg: float) -> void:
	snd("crematory", p, -10, randf_range(.9, 1.1), .11); var a := fw(u); var up := tilted; tilted = false; var m: Vector3 = g.player.tip(); var land := landing(m, a); var r := reach(p, u, land); var far := minf(land, lead + 1.5); var lit: Array = cone(p, u, far, .2)
	if up: lit = lit.filter(func(o: Horde.Mon) -> bool: return stream_y(m, a, o.p.distance_to(p)) < tall(o) + .7)
	for o: Horde.Mon in lit: if randf() < .3: clings(o)
	for o: Horde.Mon in lit: o.burn = maxf(o.burn, 4); o.scald = 80 * g.player.power; hurt(o, dmg, (o.p - p).normalized() * .5, "fire")
	if r[2]: g.prop_hurt(r[2], dmg)
	var end: float = minf(r[0] - .3, far)
	for i in 3: # most of it comes down at the far end, the rest drips on the way
		var l: float = randf_range(.62, 1.0) * end if randf() < .7 else randf_range(minf(2.5, end), end)
		if end > .6: pool_at(p + u * l + u.orthogonal() * randfn(0, .12 + l * .1))
	if randf() < .4: var a_ := p + u * minf(r[0], far); g.fx.spawn(g.fx.glow, v3(a_, .6), v3(u * 2 + Vector2(randfn(0, 1.5), randfn(0, 1.5)), randf_range(1, 4)), .02, .8, Color(1, .5, .1), 0, .03, 5, .6, 0, 3)
## Fire on a body: it climbs, and goes along with whoever is wearing it.
func clings(o: Horde.Mon) -> void:
	var h: float = (o.lib.meta.h as float) * o.size; var a := randf() * TAU
	g.fx.gob(2, v3(o.p + Vector2.from_angle(a) * o.k.r * .6, o.y + h * randf_range(.15, .8)), v3(o.v, randf_range(.8, 1.8)), .16 + .12 * o.k.r, 1.3, randf_range(.35, .6), -1.5, .5, 9, Vector3(), .9)
## Burning fuel leaves at 22 metres a second and slows and falls from there.
static func drift(t: float) -> float: return (1 - exp(-.6 * t)) / .6
static func falls(y: float, vy: float) -> float: # when it reaches the ground
	var t := (vy + sqrt(vy * vy + 18 * maxf(.05, y))) / 9
	for i in 4: t = maxf(.02, t - (y + vy * drift(t) - 4.5 * t * t) / minf(-.5, vy * exp(-.6 * t) - 9 * t))
	return t
func rises(y: float, vy: float) -> float: # when it reaches the ceiling, if it does
	var q := vy * vy - 18 * maxf(0, g.level.top() - .15 - y); return (vy - sqrt(q)) / 9 if vy > 0 and q > 0 else 99.0
func landing(m: Vector3, a: Vector3) -> float: var v := (a + Vector3.UP * .135) * 22; return clampf(.5 + v2(v).length() * drift(minf(rises(m.y, v.y), falls(m.y - .2, v.y))), 1.0, 22.0)
func stream_y(m: Vector3, a: Vector3, l: float) -> float:
	var v := (a + Vector3.UP * .135) * 22; var t := -log(maxf(.05, 1 - maxf(0, l - .5) * .6 / maxf(1, v2(v).length()))) / .6; return m.y + v.y * drift(t) - 4.5 * t * t
## The stream itself. Every gob keeps the direction it was thrown in, so swinging the gun bends the whole thing.
func spew(d: float, m: Vector3, a: Vector3, on: float) -> void:
	var up := on > .03; jet[0].visible = up; blaze.visible = up
	if not up: owed = 0; lead = 0; nozzle = m; aimed = a; return
	lead = minf(22, lead + 17 * v2(a).length() * d)
	if nozzle.distance_to(m) > 1.5: nozzle = m
	var pl: Player = g.player; var r: Array = reach(pl.p, pl.aim, 24); var back := v2(m - v3(pl.p, m.y)).length(); var room: float = maxf(.25, r[0] - back); var wall: bool = r[1] != null or r[2] != null
	jet[0].global_transform = Vfx.span(m, m + a * minf(room, 2.4) + Vector3.UP * .16 * minf(room, 2.4) / 2.4, .022, .075); jet[0].set_instance_shader_parameter("amt", on)
	blaze.position = m + a * minf(room * .6, 2.0 + lead * .35) + Vector3.UP * .5; blaze.light_energy = on * (5.0 + 1.6 * sin(g.clock * 41) + 1.1 * sin(g.clock * 67 + 1))
	owed += d * 300 * on; var n := int(owed); owed -= n; var side := v3(pl.aim.orthogonal(), 0); if aimed.dot(a) < .2: aimed = a
	for i in n:
		var k := (i + randf()) / n; var from := m.lerp(nozzle, k); var ago := k * d; thrown += 1; var raw := thrown % 3 == 0
		var v := (a.slerp(aimed, k) + side * randfn(0, .03 if not raw else .007) + Vector3.UP * (.135 + randfn(0, .012 if raw else .022))) * randf_range(19, 24.5) * (.45 + .55 * on)
		var dr := .6; var sag := 9.0; var hit := 9.0; var then := Vector3()
		var gone := room * dr / maxf(.5, v2(v).length())
		if gone < .97: hit = -log(1 - gone) / dr
		var low := falls(from.y - .22, v.y); var high := rises(from.y, v.y)
		if low < hit: hit = low; then = v3(pl.aim.rotated(randfn(0, .95)) * randf_range(2, 6.5), randf_range(.0, .5))
		if high < hit: hit = high; then = v3(pl.aim.rotated(randfn(0, 1.3)) * randf_range(1.5, 5), -1.0) # rolls along the ceiling
		elif low > hit and wall: # up it, and out to both sides
			var w: Vector2 = r[1] if r[1] != null else -pl.aim; then = v3(w * randf_range(.3, 1.6) + w.orthogonal() * randfn(0, 3.4), randf_range(-1.2, 4.5))
		if raw: g.fx.gob(0, from, v, .026, 7.0, minf(randf_range(.45, .75), hit + .05), sag, dr, hit, then, 1.15, ago)
		else: g.fx.gob(1, from, v, randf_range(.032, .046), randf_range(17, 25), minf(hit, 2.4) + randf_range(.35, .7), sag, dr, hit, then, 1, ago)
		if thrown % 9 == 4: g.fx.gob(3, from + v3(v2(a) * minf(room, lead) * randf_range(.6, 1.0), .6 + 2 * maxf(0, a.y)), v3(v2(a) * 1.5, randf_range(1.2, 2.2)), .3, 2.2, randf_range(1.1, 1.9), -.8, .8, 9, Vector3())
		if thrown % 11 == 5: g.fx.spawn(g.fx.glow, from + a * minf(room, 1.0), v * randf_range(.2, .5) + Vector3(randfn(0, .8), randf_range(0, 2), randfn(0, .8)), .014, randf_range(.5, .9), Color(1, .45, .08), 0, .03, 9, .5, 0, 3) # drips
	nozzle = m; aimed = a
func pool_at(p: Vector2) -> void:
	if g.level.stops(p.x, p.y): return
	for q: Array in pools: if q[0].distance_to(p) < .75: q[2] = maxf(q[2], 5.0); return
	if pools.size() > 130: return
	var r := randf_range(1.2, 1.85); var e := disc("fire_pool", p, r, 6.5); pools.append([p, r, 6.0]); g.fx.scorch(p.x, p.y, r * .7)
	var n: Node3D = e.n; var full := n.scale; n.scale = Vector3(full.x * .3, 1, full.z * .3)
	e.tick = func(q: Dictionary, _d: float) -> void: var k := .3 + .7 * (1 - pow(1 - minf(1, q.t / .7), 3)); n.scale = Vector3(full.x * k, 1, full.z * k) # it runs outwards
func winter(p: Vector2, u: Vector2, dmg: float) -> void:
	snd("winter", p, -12, randf_range(.92, 1.1), .12); var r := reach(p, u, 8); g.fx.flash(pt(p + u * minf(2.5, r[0])), Color(.35, .7, 1), 2.2, .1, 8); if r[2]: g.prop_hurt(r[2], dmg)
	for o: Horde.Mon in cone(p, u, 8, .25): var was := o.ice; hurt(o, dmg, (o.p - p).normalized() * .4, "ice"); if was < 1 and o.ice >= 1 and not o.dead: snd("winter_set", o.p, -4, randf_range(.9, 1.2)); spikes(o.p, 5, o.k.r + .15); disc("ice_fern", o.p, 1.3 + o.k.r, 6.0, 1.0, .045)
	if randf() < .09 and r[0] > 2 and hy(r[0]) < 1.6: var a := p + u.rotated(randfn(0, .15)) * randf_range(1.8, r[0] - .2); spikes(a, 2, .15); disc("ice_fern", a, .9, 5.0, 1.0, .045); for o: Horde.Mon in g.horde.near(a, 1): if o.p.distance_to(a) < .9: hurt(o, 25, (o.p - a).normalized() * .3); o.ice = minf(1, o.ice + .3)
func spikes(p: Vector2, n: int, r: float) -> void:
	for i in n: var a := randf() * TAU; var o := p + Vector2.from_angle(a) * r * randf_range(.7, 1.3); var h := randf_range(.4, 1.0); vis("ice_shard", Transform3D(Basis.from_euler(Vector3(sin(a) * .45, randf() * TAU, -cos(a) * .45)) * Basis.from_scale(Vector3(.75, h, .75)) * Basis(Vector3(1, 0, 0), -PI / 2), v3(o, -.03)), randf_range(4, 6), Color.WHITE, 1, spike_mesh())
func spike_mesh() -> Mesh: return mesh.spike
func sunline(p: Vector2, u: Vector2, dmg: float) -> void:
	snd("sunline", p, -11, 1, .13); g.shake(.05); var a := p; var far := 30.0; var seg := []; var hit_ := {}
	for i in 4:
		var w: Array = g.level.ray(a, u, far, false, true); var l: float = w[0] if not w.is_empty() else far; if limit() < l: l = limit(); w = []
		var y0 := hy(td if i == 0 else 0.0); var y1 := hy(l); var q: Array = g.props_hit(a, u, l); if not q.is_empty() and hy(q[0]) < 1.5: g.prop_hurt(q[1], dmg)
		for h: Array in hits(a, u, l, .08):
			var o: Horde.Mon = h[1]; if hit_.has(o): continue
			hit_[o] = true; hurt(o, dmg, u * .35, "beam"); if randf() < .3: g.fx.puff(chest(o), .12, Color(.25, .02, .01, .5), .6)
		var b := a + u * l; seg.append([a, b, y0, y1])
		if randf() < .5 and y1 < 1.6: var k := randf_range(minf(1.5, l * .5), l); var c := a + u * k; vis("sun_scar", Transform3D(Basis(Vector3.UP, -u.angle()) * Basis.from_scale(Vector3(.75, 1, .16)), v3(c, .055)), 2.6); g.fx.scorch(c.x, c.y, .16)
		far -= l; if w.is_empty() or far < 1: break
		u = u.bounce(w[1]); a = b + w[1] * .06; ty = y1; td = 0; g.fx.flash(v3(b + w[1] * .3, y1), Color(1, .15, .08), 3, .09, 7); if randf() < .5: g.fx.sparks(v3(b, y1), v3(w[1], .3), 3, Color(1, .4, .2), 8)
	set_meta("seg", seg)
## Sound goes through walls. Every verse a thing hears is counted, and the fourth one shakes it apart.
var hum := {}
func choir(p: Vector2, u: Vector2, m: Vector3, dmg: float) -> void:
	snd("choir", p, -2, randf_range(.97, 1.03)); g.shake(.12); g.fx.flash(m, Color(.8, .88, 1), 2.0, .1, 8)
	for y: float in [.25, .75, 1.25]: vis("choir_wave", Transform3D(Basis(Vector3(-u.y, 0, u.x), atan(tk) if tilted else 0.0) * Basis(Vector3.UP, -u.angle()) * Basis.from_scale(Vector3(11, 1, 11)), v3(p, y)), .5)
	for o: Horde.Mon in g.horde.near(p, 13):
		var t: Vector2 = o.p - p; if o.dead or t.length() - o.k.r > 10.5 or absf(t.angle_to(u)) > .4 + o.k.r / maxf(t.length(), .5): continue
		hurt(o, dmg, t.normalized() * .5, "sound"); verse(o, 1)
func verse(o: Horde.Mon, n: int) -> void:
	if o.dead: hum.erase(o); return
	hum[o] = hum.get(o, 0) + n; o.push += Vector2(randfn(0, 1.4), randfn(0, 1.4))
	if hum[o] < 4: return
	hum.erase(o); var c := chest(o); board("choir_burst", c, 1.5 + o.k.r, .42); snd("choir_burst", o.p, -1, randf_range(.9, 1.15), .05); hurt(o, 240 * g.player.power, Vector2(randfn(0, 1), randfn(0, 1)).normalized(), "blast", .8)
	for q: Horde.Mon in g.horde.near(o.p, 3.4): if q != o and not q.dead and q.p.distance_to(o.p) < 2.4 + q.k.r: hum[q] = mini(3, hum.get(q, 0) + 1); hurt(q, 45 * g.player.power, (q.p - o.p).normalized())
## ---------- second issue ----------
## A pulse: there and gone. Burns through three bodies, or one wall.
func laser(p: Vector2, u: Vector2, m: Vector3, dmg: float) -> void:
	snd("laser", p, -8, randf_range(.96, 1.05)); g.shake(.05); g.fx.flash(m, Color(1, .1, .05), 2.6, .06); var r := reach(p, u, 34); var end: float = r[0]; var left := 3
	for h: Array in hits(p, u, r[0]):
		var c := v3(p + u * h[0], hy(h[0]) if tilted else chest(h[1]).y); hurt(h[1], dmg, u * .3, "beam"); board("laser_burn", c, .3, .22); g.fx.puff(c, .1, Color(.2, .04, .03, .5), .5); left -= 1; dmg *= .85
		if left <= 0: end = h[0]; break
	var at := pt(p + u * end)
	if left > 0:
		if r[2]: g.prop_hurt(r[2], dmg)
		board("laser_burn", at, .38, .5); if r[1] != null: g.fx.sparks(at, v3(r[1], .3), 4, Color(1, .3, .15), 6)
	line("laser_bolt", m, at, .055, .16); g.fx.flash(at, Color(1, .12, .06), 1.6, .08, 4)
## Leaves slowly, arrives fast. Anything standing behind you gets the back end of it.
func rocket(u: Vector2, m: Vector3, dmg: float) -> void:
	var p: Vector2 = g.player.p; snd("rocket", p, -1); g.shake(.35); g.fx.flash(m, Color(1, .65, .3), 5, .12, 10); var back := v3(p - u * .75, 1.5)
	for i in 9: g.fx.puff(back, .24, Color(.42, .4, .37, .45), .9, v3(-u * randf_range(2, 7) + Vector2(randfn(0, .8), randfn(0, .8)), randf_range(-.4, .8)))
	for o: Horde.Mon in cone(p, -u, 2.6, .5): hurt(o, 55 * g.player.power, -u, "fire"); o.burn = maxf(o.burn, 2.0); o.scald = maxf(o.scald, 30)
	var n := solid(mesh.pup, Smith.fin("drab"), face(m, fw(u))); n.scale = Vector3.ONE * 1.7; var tail := Vfx.node("rocket_plume"); add_child(tail); var s := {p = m, v = 7.0}; var f := fw(u); var high := tilted; var flat := v2(f).length()
	run_on(n, 2.4, func(e: Dictionary, d: float) -> void:
		s.v = minf(34, s.v + 70 * d); var go: float = s.v * d; var a := v2(s.p); var r := reach(a, u, go * flat + .1, s.p.y if high else INF); var far: float = r[0]
		var h := hits(a, u, far, .1, s.p.y if high else INF); if h.size() > 0: far = minf(far, h[0][0]); e.dead = true; hurt(h[0][1], dmg * .5, u, "blast")
		elif r[1] != null or r[2] or gone(s.p + f * go): e.dead = true
		s.p += f * minf(go, maxf(.02, far / flat - .05 if e.dead else go)); n.position = s.p; tail.global_transform = Vfx.span(s.p - f * (.5 + s.v * .03), s.p, .11)
		g.fx.puff(s.p - f * .3, .13, Color(.55, .53, .5, .4), .8, Vector3(randfn(0, .3), .3, randfn(0, .3)))
	, func(e: Dictionary) -> void:
		tail.queue_free(); if not e.dead: return
		var b := v2(s.p); snd("rocket_hit", b, 1, randf_range(.92, 1.08)); g.horde.blast(b, under(3.9, s.p.y), dmg, true, s.p.y < 1.6)
		if s.p.y < 1.6: disc("rocket_front", b, 5.2, .55); g.fx.scorch(b.x, b.y, 1.9)
		else: g.fx.boom(s.p, 2.6); Sfx.hit("boom", b, 1)
		g.fx.sparks(s.p, Vector3.UP * .6, 30, Color(1, .7, .35), 14))
	live.back().extra = tail
## One slow, heavy bolt. What it touches melts; what stands near gets splashed.
func plasma(u: Vector2, m: Vector3, dmg: float) -> void:
	snd("plasma", v2(m), -1, randf_range(.96, 1.04)); g.shake(.28); g.fx.flash(m, Color(.25, 1, .5), 6, .16, 10)
	var n := Vfx.node("plasma_bolt", mesh.ball); add_child(n); n.position = m; n.scale = Vector3.ONE * .2; var tail := Vfx.node("plasma_tail"); add_child(tail); var s := {p = m, far = 0.0}; var f := fw(u); var high := tilted; var flat := v2(f).length()
	run_on(n, 1.8, func(e: Dictionary, d: float) -> void:
		var go := 21 * d; var a := v2(s.p); var r := reach(a, u, go * flat + .15, s.p.y if high else INF); var far: float = r[0]; var h := hits(a, u, far, .16, s.p.y if high else INF)
		if h.size() > 0: far = h[0][0]; e.dead = true; hurt(h[0][1], dmg, u, "beam"); e.hit = h[0][1]
		elif r[1] != null or r[2] or gone(s.p + f * go): e.dead = true; if r[2]: g.prop_hurt(r[2], dmg)
		s.p += f * (minf(go, maxf(.02, far / flat - .1)) if e.dead else go); s.far += go; n.position = s.p; n.rotation.y += d * 9; tail.global_transform = Vfx.span(s.p - f * minf(2.2, s.far), s.p, .02, .2)
		if randf() < d * 60: g.fx.spawn(g.fx.glow, s.p, Vector3(randfn(0, 1), randfn(.4, 1), randfn(0, 1)), .03, .35, Color(.3, 1, .5), 2, .05, 0, 0, 0, 2)
	, func(e: Dictionary) -> void:
		tail.queue_free(); if not e.dead: return
		var b := v2(s.p); snd("plasma_hit", b, 0, randf_range(.93, 1.08)); g.shake(.3); g.fx.flash(s.p, Color(.25, 1, .5), 8, .28, 12); vis("plasma_burst", Transform3D(Basis.from_scale(Vector3.ONE * 2.5), v3(b, maxf(.5, s.p.y) if high else .5)), .5, Color.WHITE, 1, mesh.ball); if s.p.y < 1.6: disc("plasma_melt", b, 1.9, 4.5)
		for o: Horde.Mon in g.horde.near(b, 5.0):
			var l: float = o.p.distance_to(b) - o.k.r; if o.dead or l > under(2.7, s.p.y) or o == e.get("hit") or not g.level.sees(b, o.p): continue
			hurt(o, dmg * .55 * (1 - .5 * maxf(0, l) / 2.7), (o.p - b).normalized(), "blast", .3); o.burn = maxf(o.burn, 2.5); o.scald = maxf(o.scald, 45)
		g.props_blast(b, under(2.2, s.p.y)))
	live.back().extra = tail
## Ball lightning. It wanders forward and reaches for whatever is nearest. The trigger takes the payment.
func orb(u: Vector2, m: Vector3, dmg: float) -> void:
	snd("orb", v2(m), -2); g.shake(.2); g.fx.flash(m, Color(.4, .55, 1), 6, .2, 10); g.fx.spray(g.player.tip() - v3(u, 0) * .6, Vector3(0, -.4, 0), 5, 1.5, false, .3, .03)
	var n := Vfx.node("orb_core"); add_child(n); n.position = m; n.scale = Vector3.ONE * .55; var s := {p = m, bite = .1}; var f := fw(u)
	run_on(n, 5.5, func(e: Dictionary, d: float) -> void:
		var go := 4.6 * d; var r: Array = g.level.ray(v2(s.p), u, go + .45, false, true); if not r.is_empty() and r[0] < go + .45: e.t = maxf(e.t, e.life - .35)
		else: s.p += f * go; s.p.y = clampf(s.p.y, .5, minf(3.2, g.level.top() - .5)) # it hangs where things can feel it
		n.position = s.p + Vector3(0, .12 * sin(e.t * 7), 0); n.set_instance_shader_parameter("amt", minf(1, (e.life - e.t) * 3)); s.bite -= d; if s.bite > 0: return
		s.bite = .17; g.fx.flash(s.p, Color(.4, .55, 1), 3.5, .16, 9); var near_: Array = g.horde.near(v2(s.p), 6.5).filter(func(o: Horde.Mon) -> bool: return not o.dead and o.p.distance_to(v2(s.p)) < 4.8 + o.k.r and g.level.sees(v2(s.p), o.p)); near_.sort_custom(func(a: Horde.Mon, b: Horde.Mon) -> bool: return a.p.distance_squared_to(v2(s.p)) < b.p.distance_squared_to(v2(s.p)))
		if near_.size() > 0: snd("orb_zap", v2(s.p), -9, randf_range(.85, 1.2), .06)
		for o: Horde.Mon in near_.slice(0, 6): line("orb_arc", n.position, chest(o), .035, .17); hurt(o, dmg, (o.p - v2(s.p)).normalized() * .25, "beam" if randf() < .3 else "arc")
	, func(_e: Dictionary) -> void: g.fx.flash(s.p, Color(.5, .65, 1), 6, .2, 10); g.fx.sparks(s.p, Vector3.UP * .4, 18, Color(.5, .65, 1), 8); snd("orb_zap", v2(s.p), -2, .6))
## Charged by holding the trigger, then everything in the line is hit at once.
func ion(p: Vector2, u: Vector2, m: Vector3, dmg: float) -> void:
	g.player.spin = 0; snd("ion", p, 1); g.shake(.6); g.fx.flash(m, Color(.4, .5, 1), 9, .2, 14); g.player.push -= u * 5; var w: Array = g.level.ray(p, u, 40, false, true); var far: float = w[0] if not w.is_empty() else 40.0; if limit() < far: far = limit(); w = [far, Vector2()]
	for h: Array in hits(p, u, far, .28): hurt(h[1], dmg, u * 1.6, "blast" if h[1].k.mass < 5 else "beam", .3); if not h[1].dead: h[1].push += u * 9 / sqrt(h[1].k.mass)
	for i in 6:
		var q: Array = g.props_hit(p, u, far)
		if q.is_empty(): break
		g.prop_hurt(q[1], dmg)
	var b := v3(p + u * far, hy(far) if tilted else m.y); var f := (b - m).normalized(); line("ion_lance", m, b, .2, .55, Color.WHITE, m.distance_to(b)); var k := 1.0
	while k < m.distance_to(b): vis("ion_ring", face(m + f * k, f), .3 + k * .025, Color.WHITE, 1, mesh.hoop); g.fx.flash(m + f * k, Color(.35, .5, 1), 2.2, .16, 6); k += 2.6
	if not w.is_empty(): g.fx.sparks(b, v3(w[1], .4), 24, Color(.6, .75, 1), 12); board("hole_snap", b, 1.1, .3); g.fx.scorch(b.x - u.x * .2, b.z - u.y * .2, .8)
## Molten metal at full automatic. It splashes, it clings, and the floor takes a while to cool.
func magma(p: Vector2, u: Vector2, m: Vector3, dmg: float) -> void:
	snd("magma", p, -6, randf_range(.94, 1.06), .04); g.shake(.12); g.fx.flash(m, Color(1, .35, .05), 4.2, .05); board("magma_spit", m, randf_range(.3, .45), .11); var r := reach(p, u, 24); var h := hits(p, u, r[0], .1)
	if h.size() > 0: r[0] = h[0][0]; hurt(h[0][1], dmg, u)
	elif r[2]: g.prop_hurt(r[2], dmg)
	var at: Vector2 = p + u * r[0]; line("magma_slug", m, pt(at), .075, .1); g.fx.flash(pt(at), Color(1, .4, .06), 1.6, .08, 4)
	var hot := pt(at).y
	for o: Horde.Mon in g.horde.near(at, 2.6): if not o.dead and hot < tall(o) + 1 and o.p.distance_to(at) < 1.0 + o.k.r: o.burn = maxf(o.burn, 2.0); o.scald = maxf(o.scald, 40 * g.player.power); if h.is_empty() or o != h[0][1]: hurt(o, dmg * .35, (o.p - at).normalized() * .3, "fire")
	if randf() < .5: g.fx.sparks(pt(at), v3(-u * .5, .6), 4, Color(1, .5, .1), 7)
	if randf() < .22 and pt(at).y < 2: var o := at - u * .15 + Vector2(randfn(0, .4), randfn(0, .4)); if not g.level.stops(o.x, o.y): disc("magma_drop", o, randf_range(.35, .75), 3.6); pools.append([o, .6, 2.0, true])
## Streams stay attached to the muzzle between ticks, so they are placed every frame.
func streams(d: float) -> void:
	var pl: Player = g.player; var s: Dictionary = pl.st(); var id: String = pl.w().id; var on: float = s.on if pl.hp > 0 else 0.0; var m := pl.tip(); sight(m); var a := fw(pl.aim)
	spew(d, m, a, on if id == "crematory" else 0.0)
	for i in 2:
		var n: Node3D = breath[i]; n.visible = id == "winter" and on > .03
		if n.visible: var r: float = minf(8.2, reach(pl.p, pl.aim, 8.2)[0]) / maxf(.3, v2(a).length()); n.global_transform = Vfx.span(m, m + a.rotated(Vector3.UP, (i - .5) * .09) * maxf(1.2, minf(r, 8.2)) * (.3 + .7 * on) + Vector3.DOWN * .3, .06, 1.5); n.set_instance_shader_parameter("amt", on); n.set_instance_shader_parameter("sd", i * 5.1)
	var seg: Array = get_meta("seg", []); var lit: bool = id == "sunline" and on > .3 and s.since < .1 and pl.hp > 0
	for i in 4:
		beams[i].visible = lit and i < seg.size(); kiss[i].visible = beams[i].visible
		if lit and i < seg.size():
			var p0 := m if i == 0 else v3(seg[i][0], seg[i][2]); var p1 := v3(seg[i][1], seg[i][3])
			if i == 0: var f: Array = g.level.ray(pl.p, pl.aim, 30, false, true); p1 = pt(pl.p + pl.aim * minf(limit(), f[0] if not f.is_empty() else 30.0))
			beams[i].global_transform = Vfx.span(p0, p1, .15); beams[i].set_instance_shader_parameter("amt", p0.distance_to(p1) * .1); kiss[i].global_transform = Transform3D(Basis.from_scale(Vector3.ONE * .6), p1)
	var up: bool = id == "ion" and pl.hp > 0 and pl.spin > .02; draw_in.visible = up
	if up: draw_in.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * (.75 - .35 * pl.spin)), m); draw_in.set_instance_shader_parameter("amt", pl.spin); if pl.spin < .15: snd("ion_up", pl.p, -7, 1, .7)
	var gr: bool = id == "grinder" and pl.hp > 0 and s.heat > .15; haze.visible = gr
	if gr: haze.global_transform = face(m - a * .3, a) * Transform3D(Basis(), Vector3()); haze.set_instance_shader_parameter("amt", s.heat)
	tilted = false
## ---------- artifacts ----------
var sewn: Array = [] # monsters the Red Thread runs through
var sewing := false
## What one of them feels, all of them feel.

func share(m: Horde.Mon, dmg: float, how: String) -> void:
	if sewing or not m in sewn: return
	sewing = true
	for o: Horde.Mon in sewn.duplicate(): if o != m and not o.dead: hurt(o, dmg * .5, Vector2.from_angle(randf() * TAU) * .4, "fire" if how in ["fire", "ice"] else "thread")
	sewing = false
func sew(p: Vector2) -> void:
	var pick: Array = g.horde.near(p, 13).filter(func(o: Horde.Mon) -> bool: return not o.dead and o.kind != "nest" and o.p.distance_to(p) < 12); pick.sort_custom(func(a: Horde.Mon, b: Horde.Mon) -> bool: return a.p.distance_squared_to(p) < b.p.distance_squared_to(p)); sewn = pick.slice(0, 12); snd("thread", p, 0)
	var lines := []; for i in sewn.size(): var n := keep("thread_line"); lines.append(n); board("thread_stitch", chest(sewn[i]), .5, .6)
	var tidy := func() -> void: sewn = []; for n: Node3D in lines: if is_instance_valid(n): n.queue_free()
	var e := run_on(null, 8.0, func(_e: Dictionary, _d: float) -> void:
		var was := sewn.size(); sewn = sewn.filter(func(o: Horde.Mon) -> bool: return not o.dead); if sewn.size() < was: snd("thread_snap", p, -5, randf_range(.9, 1.2), .08)
		for i in lines.size():
			lines[i].visible = i < sewn.size() - 1
			if lines[i].visible: var a := chest(sewn[i], .6); var b := chest(sewn[i + 1], .6); lines[i].global_transform = Vfx.span(a, b, .035); lines[i].set_instance_shader_parameter("amt", a.distance_to(b) * .4), func(_e: Dictionary) -> void: tidy.call())
	e.tidy = tidy
func toll(p: Vector2, first: bool) -> void:
	vis("bell_dome", Transform3D(Basis.from_scale(Vector3(8.5, 4.5, 8.5)), v3(p, 0)), 1.0, Color.WHITE, 1, mesh.ball); disc("bell_ripple", p, 9, 1.1); g.shake(.55); g.fx.flash(v3(p, 2.4), Color(1, .65, .25), 7, .3, 14)
	for o: Horde.Mon in g.horde.near(p, 10):
		var u: Vector2 = o.p - p; if o.dead or u.length() > 8.5 + o.k.r: continue
		hurt(o, 60 * g.player.power, u.normalized() * .4, "slam"); if o.dead or o.k.mass > 90: continue
		o.push += u.normalized() * 6 / sqrt(o.k.mass); o.pin = maxf(o.pin, .8)
		if first and o.kind == "brute": o.state = "stun"; o.t = 0
		elif o.hp < o.top * .75 and o.state in ["walk", "atk"] and o.y <= 0 and o.ice < 1: o.state = "reel"; o.t = 0
func invoke(id: String) -> void:
	var pl: Player = g.player; var p := pl.p; var mod: float = pl.power
	match id:
		"thread": sew(p); g.fx.flash(v3(p), Color(1, .05, .05), 5, .4, 12)
		"bell":
			snd("bell", p, 2); var big := Arms.build(Arms.find("bell")); add_child(big); big.global_transform = Transform3D(Basis(Vector3.UP, PI / 4), v3(p, 3.0)); var s := {since = 0.0, on = 1.0, clock = 0.0, n = 0}
			run_on(big, 3.3, func(e: Dictionary, d: float) -> void:
				s.clock += d; s.since += d; big.scale = Vector3.ONE * 5.5 * smoothstep(0, .2, e.t) * smoothstep(3.3, 3.0, e.t); big.position = v3(p, 2.9 + .25 * sin(e.t * 2)); Relics.move(big, "bell", s, d)
				if s.n < 3 and e.t > .12 + s.n * 1.05: s.since = 0.0; s.n += 1; if s.n > 1: snd("bell", p, 1, 1 - .06 * s.n)
				if s.since == 0.0: toll(p, s.n == 1))
		"clock":
			stop_t = 6; snd("clock", p, 0); var back := p - Vector2(2.4, 2.4); disc("clock_dial", p, 9, 6.2).n.rotation.y = -PI * .75; g.fx.flash(v3(p, 2), Color(1, .8, .35), 8, .5, 16); g.shake(.3); var big := Arms.build(Arms.RELICS[0]); add_child(big); big.global_transform = Transform3D(Basis(Vector3.UP, PI / 4), v3(back, 2.6))
			var parts := big.find_children("*", "MeshInstance3D", true, false); for q: MeshInstance3D in parts: q.material_override = Vfx.mat("clock_ghost"); q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			run_on(big, 1.5, func(e: Dictionary, _d: float) -> void: big.scale = Vector3.ONE * (3 + 6 * ease(e.t / 1.5, .3)); for q: MeshInstance3D in parts: q.set_instance_shader_parameter("age", e.t / 1.5))
		"heart":
			snd("heart", p, 1); disc("heart_veins", p, 9, 3.2, 1, .06); g.shake(.4); g.fx.flash(v3(p), Color(1, .05, .03), 6, .5, 14); var from := []
			for c: Horde.Corpse in g.horde.dead.duplicate():
				if from.size() < 26 and c.p.distance_to(p) < 13 and c.lib.name != "matriarch": g.horde.dead.erase(c); from.append(c.p); g.fx.chunks(v3(c.p, .3), Vector3.UP, 3, 4, c.ichor, .06); g.fx.spray(v3(c.p, .2), Vector3.UP, 16, 5, c.ichor, .35, .06)
			while from.size() < 7: from.append(p + Vector2.from_angle(from.size() * TAU / 7) * .8)
			for i in from.size(): glob(from[i], i * .03, 75 * mod)
		"eye":
			var to := p + (pl.target - p).limit_length(10); to = g.level.slide(to, 1.0); snd("eye", to, 2); disc("eye_void", to, 4.4, 6.5, 1, .07); g.shake(.6); g.fx.flash(v3(to), Color(.1, 1, .6), 6, .7, 14); var arms := []
			for i in 8: var o := to + (Vector2.from_angle(i * TAU / 7) * 2.6 if i < 7 else Vector2()); arms.append(o); var v := vis("eye_arm", Transform3D(Basis(Vector3.UP, randf() * TAU) * Basis.from_scale(Vector3(1.15, 1.35, 1.15) * (1.0 if i < 7 else 1.4)), v3(o, 0)), 6.4, Color.WHITE, 1, mesh.arm); v.lean = 0.0; arms[i] = [o, v]
			var s := {t = .7}
			run_on(null, 5.8, func(_e: Dictionary, d: float) -> void:
				s.t -= d
				for a: Array in arms: if a[1].n and is_instance_valid(a[1].n): a[1].lean = maxf(0, a[1].lean - d * 3.2); (a[1].n as Node3D).rotation.x = a[1].lean * 1.15
				if s.t > 0: return
				s.t = .16; var o: Horde.Mon = null; var pick: Array = g.horde.near(to, 6.5).filter(func(q: Horde.Mon) -> bool: return not q.dead and q.p.distance_to(to) < 5.6 + q.k.r); if pick.is_empty(): return
				o = pick.pick_random(); var best: Array = arms[0]; for a: Array in arms: if a[0].distance_to(o.p) < best[0].distance_to(o.p): best = a
				if is_instance_valid(best[1].n): var w: Vector2 = o.p - best[0]; best[1].n.rotation.y = atan2(w.x, w.y); best[1].lean = 1.0
				snd("eye_slap", o.p, -4, randf_range(.8, 1.2)); g.shake(.2); g.fx.flash(chest(o), Color(.1, 1, .6), 2, .1, 5); hurt(o, 130 * mod, (to - o.p).normalized(), "blast" if randf() < .5 else "bullet", 1.0); if not o.dead and o.k.mass < 50: o.push = (to - o.p) * 3)
func glob(p: Vector2, wait: float, dmg: float) -> void:
	var n := Vfx.node("heart_glob", mesh.glob); add_child(n); n.visible = false; n.position = v3(p, .2); var s := {p = v3(p, .2), v = Vector3(randfn(0, 2.5), randf_range(5, 8), randfn(0, 2.5)), o = null}
	run_on(n, 5.0 + wait, func(e: Dictionary, d: float) -> void:
		if e.t < wait: return
		n.visible = true; var t: float = e.t - wait
		if t < .35: s.v.y -= 9 * d
		else:
			if s.o == null or s.o.dead: s.o = close(v2(s.p), 16, [], false)
			var to: Vector3 = chest(s.o) if s.o else v3(g.player.p, 1.1); s.v = s.v.lerp((to - s.p).normalized() * (13 + t * 3), minf(1, d * 6))
			if s.p.distance_to(to) < (.5 + s.o.k.r * .7 if s.o else .6):
				e.dead = true; g.fx.spray(s.p, s.v.normalized() * .5, 18, 5, false, .6, .06); snd("heart_hit", v2(s.p), -5, randf_range(.8, 1.2), .02)
				if s.o: hurt(s.o, dmg, v2(s.v).normalized()); g.player.hp = minf(g.player.top, g.player.hp + 1)
				else: g.player.hp = minf(g.player.top, g.player.hp + 3)
		s.p += s.v * d; s.p.y = maxf(.12, s.p.y); n.position = s.p; if randf() < d * 22: g.fx.splat(s.p.x, s.p.z, randf_range(.1, .22), false, .5, false))
## ---------- turrets ----------
func place(id: String) -> bool:
	var pl: Player = g.player; var p: Vector2 = g.level.slide(pl.p + pl.aim * 1.3, .5)
	if not g.level.roomy(p, .4) or turrets.any(func(t: Dictionary) -> bool: return t.p.distance_to(p) < 1): return false
	set_down(id, p, 50.0, pl.yaw)
	var timed := turrets.filter(func(t: Dictionary) -> bool: return t.life < 1e6)
	if timed.size() > 6: timed[0].t = maxf(timed[0].t, timed[0].life - .5)
	return true
func set_down(id: String, p: Vector2, life: float, yaw := 0.0) -> void:
	var n := Arms.build(Arms.find(id)); add_child(n); n.position = v3(p, 0); n.scale = Vector3.ONE * 1.15; turrets.append({id = id, n = n, p = p, t = 0.0, cd = .8, life = life, s = {since = 9.0, n = 0, on = 0.0, up = 0.0, aim = yaw, clock = 0.0}, extra = null}); snd(id + "_up", p, -3); g.shake(.15); g.fx.boom_dust(v3(p, 0))
	if id in ["coil", "butcher", "lantern"]: var x := Vfx.node({coil = "coil_corona", butcher = "butcher_sweep", lantern = "lamp_pool"}[id]); add_child(x); x.set_instance_shader_parameter("amt", 0.0); turrets.back().extra = x
func run_turrets(d: float) -> void:
	for t: Dictionary in turrets.duplicate():
		var s: Dictionary = t.s; var pw: float = g.player.power; t.t += d; t.cd -= d * (1.35 if g.camp.has("over") else 1.0); s.clock += d; s.since += d; var end: float = t.life - t.t; s.up = clampf(minf(t.t / .7, end / .5), 0, 1); Relics.move(t.n, t.id, s, d); t.n.position.y = -.9 * (1 - clampf(end / .5, 0, 1))
		if end <= 0: turrets.erase(t); t.n.queue_free(); if t.extra: t.extra.queue_free()
		if end <= 0: continue
		var was: int = g.kills; work(t, s, pw, d); if g.kills > was: g.deeds.add("undertaker", g.kills - was)
func work(t: Dictionary, s: Dictionary, pw: float, d: float) -> void:
		match t.id:
			"lantern":
				var x: Node3D = t.extra; x.global_transform = Transform3D(Basis.from_scale(Vector3(4, 1, 4)), v3(t.p, .06)); x.set_instance_shader_parameter("amt", s.up * (.9 + .1 * sin(s.clock * 13))); if t.cd > 0: return
				t.cd = .5; g.fx.flash(v3(t.p, 1.5), Color(1, .7, .3), 2.4, .5, 7); var pl: Player = g.player
				if pl.hp > 0 and pl.hp < pl.top and pl.p.distance_to(t.p) < 4: pl.hp = minf(pl.top, pl.hp + 2.0); board("lamp_mend", v3(pl.p, 1.1), 1.0, .7); snd("lantern", pl.p, -12, randf_range(.95, 1.1), .4)
				for o: Horde.Mon in g.horde.near(t.p, 5): if not o.dead and o.p.distance_to(t.p) < 4 + o.k.r: o.burn = maxf(o.burn, .9); o.scald = maxf(o.scald, 38 * pw)
			"undertaker":
				if t.cd > .6: return
				var best: Horde.Mon = null; var top := 0
				for o: Horde.Mon in g.horde.mons:
					var l: float = o.p.distance_to(t.p); if o.dead or o.ally or l > 17 or l < 3.5 or randf() < .5 and g.horde.mons.size() > 40: continue
					var c: int = g.horde.near(o.p, 2).size() + int(o.k.mass); if c > top: top = c; best = o
				if best == null: return
				var u: Vector2 = best.p - t.p; s.aim = rotate_toward(s.aim, atan2(u.x, u.y), d * 5); if t.cd > 0 or absf(angle_difference(s.aim, atan2(u.x, u.y))) > .1: return
				t.cd = 2.4; s.since = 0.0; snd("undertaker", t.p, 0, randf_range(.95, 1.06)); var a := v3(t.p + u.normalized() * .35, .85); var to: Vector2 = best.p + best.push * .1; board("grave_puff", a, .8, .7); g.fx.flash(a, Color(.6, 1, .25), 4, .12, 8); var n := Node3D.new(); Relics.coffin(n, 2.0); add_child(n); n.global_position = a; var sp := randf_range(5, 9); var fl := clampf(u.length() / 14, .55, 1.1)
				run_on(n, fl, func(e: Dictionary, _d: float) -> void: var k: float = e.t / fl; n.position = a.lerp(v3(to, .2), k) + Vector3.UP * 3.6 * 4 * k * (1 - k); n.rotation = Vector3(e.t * sp, atan2(u.x, u.y), e.t * 2), func(_e: Dictionary) -> void:
					var was: int = g.kills; g.horde.blast(to, 2.9, 170 * pw, false, false); snd("coffin", to, 1, randf_range(.92, 1.08)); board("bone_burst", v3(to, .6), 2.6, .6); g.fx.boom_dust(v3(to, 0)); if g.kills > was: g.deeds.add("undertaker", g.kills - was)
					for i in 6: g.fx.throw_bit(g.fx.meat, v3(to, .4), Vector3(randfn(0, 4), randf_range(3, 7), randfn(0, 4)), randf_range(.06, .14), Color(.17, .065, .03), 0))
			"nailer":
				var o := close(t.p, 13); if o == null: s.aim += sin(s.clock * .8) * d * .6; return
				var u: Vector2 = (o.p - t.p).normalized(); s.aim = rotate_toward(s.aim, atan2(u.x, u.y), d * 7); if t.cd > 0 or absf(angle_difference(s.aim, atan2(u.x, u.y))) > .15: return
				t.cd = .15; s.n += 1; s.since = 0.0; var side := Vector2(u.y, -u.x) * (-.17 if s.n % 2 == 0 else .17); var m := v3(t.p + side + u * .65, .88); line("nail_diamond", m, m + v3(u, 0) * .75, .11, .07); line("nail_line", m, chest(o), .03, .13, Color.WHITE, t.p.distance_to(o.p) * .12); g.fx.flash(m, Color(.6, .75, 1), 2.4, .05, 6); snd("nailer", t.p, -7, randf_range(.95, 1.08)); hurt(o, 24 * pw, u * .5); o.pin = .55 if o.k.mass < 5 else .1
				var at := chest(o) - v3(o.p, o.y); var k := solid(mesh.nail, "steel", face(chest(o), v3(u, 0))); run_on(k, 2.0, func(e: Dictionary, _d: float) -> void: e.dead = o.dead; k.position = v3(o.p, o.y) + at)
			"coil":
				var x: Node3D = t.extra; var top := v3(t.p, 1.72 * s.up); x.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * .62), top); x.set_instance_shader_parameter("amt", .3 + 1.2 * exp(-s.since * 5)); if t.cd > 0: return
				var o := close(t.p, 8); if o == null: return
				t.cd = .75; s.since = 0.0; var a := top; var done := []; var dmg := 62.0 * pw; snd("coil", t.p, -3, randf_range(.9, 1.1)); g.fx.flash(top, Color(.4, .6, 1), 7, .16, 12)
				while o and done.size() < 7: done.append(o); var b := chest(o); line("coil_bolt", a, b, .09, .2); line("coil_bolt", a, b, .05, .16); hurt(o, dmg, (o.p - v2(a)).normalized() * .4); g.fx.sparks(b, Vector3.UP * .3, 5, Color(.5, .7, 1)); dmg *= .85; o.pin = maxf(o.pin, .25); a = b; o = close(done.back().p, 4.5, done)
			"butcher":
				var near: Array = g.horde.near(t.p, 5).filter(func(o: Horde.Mon) -> bool: return not o.dead and o.p.distance_to(t.p) < 4.5 + o.k.r); s.on = 1.0 if near.size() > 0 else 0.0; var x: Node3D = t.extra; var w: float = s.get("w", 0.0) / 17.0
				x.global_transform = Transform3D(Basis(Vector3.UP, (t.n.get_node("Rotor") as Node3D).rotation.y + PI / 2) * Basis.from_scale(Vector3(1.75, 1, 1.75)), v3(t.p, .78)); x.set_instance_shader_parameter("sd", 0.0); x.set_instance_shader_parameter("amt", maxf(0, w * 1.3 - .3)); lures.append([t.p, 6.5, now + .1])
				if near.size() > 0: snd("butcher", t.p, -10, .8 + w * .4, .16)
				if t.cd > 0 or w < .5: return
				t.cd = .11; for o: Horde.Mon in near: if o.p.distance_to(t.p) < 1.8 + o.k.r: var r: Vector2 = (o.p - t.p).normalized(); hurt(o, 36 * pw, (r + Vector2(r.y, -r.x)).normalized()); g.fx.spray(chest(o), v3(Vector2(r.y, -r.x), .3), 7, 8, o.k.ichor, .15, .05); snd("butcher_cut", o.p, -7, randf_range(.8, 1.2))
## ---------- armour ----------
## The Boiler: every metre you move is steam.
func stoke(d: float) -> void:
	var pl: Player = g.player; if pl.wear != "boiler" or pl.hp <= 0: return
	var s: Dictionary = pl.wear_s; s.n = s.get("n", 0) + (pl.v.length() + pl.push.length()) * d * 5.0; if s.n > 50 and randf() < d * 14 * s.n / 100.0: g.fx.puff(v3(pl.p - pl.aim * .35, 2.0), .22, Color(.9, .88, .85, .3), .7, Vector3(0, 1.6, 0))
	if s.n < 100: return
	s.n = 0.0; s.since = 0.0; snd("boiler", pl.p, -2); g.shake(.2); for y: float in [.1, .6, 1.1]: disc("steam_ring", pl.p, 4.2 - y, .8, 1, y)
	for i in 12: g.fx.puff(v3(pl.p + Vector2.from_angle(i * TAU / 12) * .7, .7), .5, Color(.42, .39, .36, .22), .8, v3(Vector2.from_angle(i * TAU / 12) * 5, .5))
	for o: Horde.Mon in g.horde.near(pl.p, 5): var u: Vector2 = o.p - pl.p; if not o.dead and u.length() < 3.8 + o.k.r: hurt(o, 85 * pl.power, u.normalized()); o.push += u.normalized() * 9 / sqrt(o.k.mass)
## The Magpie: twelve blades at most, one for every bit of cash.
func pocket() -> void:
	var s: Dictionary = g.player.wear_s; if g.player.wear == "magpie" and s.get("n", 0) < 12: s.n = int(s.get("n", 0)) + 1; snd("magpie_coin", g.player.p, -14, .9 + .04 * s.n)
func scatter() -> void:
	var pl: Player = g.player; var s: Dictionary = pl.wear_s; var n: int = s.get("n", 0); if n <= 0: return
	var near: Array = g.horde.near(pl.p, 11).filter(func(o: Horde.Mon) -> bool: return not o.dead and o.p.distance_to(pl.p) < 10); if near.is_empty(): return
	near.sort_custom(func(a: Horde.Mon, b: Horde.Mon) -> bool: return a.p.distance_squared_to(pl.p) < b.p.distance_squared_to(pl.p)); s.n = 0; s.since = 0.0; snd("magpie", pl.p, 1); g.shake(.2)
	for i in n: var o: Horde.Mon = near[i % near.size()]; line("quill_cut", v3(pl.p, 1.5), chest(o), .07, .28); if not o.dead: hurt(o, 80 * pl.power, (o.p - pl.p).normalized())
func guard(dmg: float, from: Vector2, soft: bool) -> float:
	var pl: Player = g.player; var s: Dictionary = pl.wear_s
	match pl.wear:
		"boiler": return dmg * .8
		"magpie":
			if not soft: scatter()
			return dmg * .88
		"bulwark":
			if dmg > 6 and s.since > 3 and not soft:
				s.since = 0.0; snd("bulwark", pl.p, 0); g.shake(.4); g.fx.flash(v3(pl.p), Color(.4, .7, 1), 6, .25, 10); vis("bulwark_hex", Transform3D(Basis.from_scale(Vector3.ONE * 3.4), v3(pl.p, .3)), .5, Color.WHITE, 1, mesh.ball)
				for o: Horde.Mon in g.horde.near(pl.p, 5): var u: Vector2 = (o.p - pl.p).normalized(); if o.p.distance_to(pl.p) < 3.6 + o.k.r: hurt(o, 70 * pl.power, u); if o.k.mass < 50: o.push = u * 15 / sqrt(o.k.mass)
			return dmg * .67
		"carapace":
			if from.distance_to(pl.p) < 3.6 and s.since > .7 and not soft:
				s.since = 0.0; snd("carapace", pl.p, -2); disc("thorn_ring", pl.p, 2.7, .55, 1, .4)
				for o: Horde.Mon in g.horde.near(pl.p, 4): var u: Vector2 = (o.p - pl.p).normalized(); if o.p.distance_to(pl.p) < 2.6 + o.k.r: hurt(o, 55 * pl.power, u); g.fx.spray(chest(o), v3(u, .3), 12, 6, o.k.ichor, .25, .06)
			return dmg * .85
	return dmg
func killed(m: Horde.Mon) -> void:
	if m.burn > 0 and m.scald > 50: # the fire jumps to whoever stood next to it
		pool_at(m.p)
		for o: Horde.Mon in g.horde.near(m.p, 2): if not o.dead and o.burn <= 0 and o.p.distance_to(m.p) < 1.9: o.burn = 2.5; o.scald = 60
	if g.player.wear == "carapace" and g.player.hp > 0: g.player.hp = minf(g.player.top, g.player.hp + .7 * minf(6, m.k.mass)); g.player.wear_s.since = minf(g.player.wear_s.since, .35)
func dashed() -> void:
	var pl: Player = g.player; if pl.wear != "echo": return
	pl.wear_s.since = 0.0; var at := pl.p; snd("echo", at, -4); var n := Vfx.node("echo_holo", load("res://models/marine_1.res")); add_child(n); n.global_transform = Transform3D(Basis(Vector3.UP, pl.yaw), v3(at, 0)); lures.append([at, 11.0, now + 2.3])
	run_on(n, 2.3, func(e: Dictionary, _d: float) -> void: n.set_instance_shader_parameter("age", .0 if e.t < 1.9 else .5 * float(fmod(e.t * 14, 1) < .5)), func(_e: Dictionary) -> void: snd("echo_pop", at, 0); board("echo_glitch", v3(at, 1), 3.0, .4); g.fx.flash(v3(at), Color(.2, 1, 1), 7, .25, 11); g.horde.blast(at, 3.1, 140 * pl.power, false, false))
func lure(p: Vector2, hero: Vector2) -> Variant:
	var best: Variant = null; var bd := p.distance_to(hero) * 1.4
	for l: Array in lures: var d: float = l[0].distance_to(p); if d < l[1] and d < bd: bd = d; best = l[0]
	return best
## ---------- frame ----------
func run(d: float) -> void:
	now += d; stop_t -= d; pace = move_toward(pace, .035 if stop_t > 0 else 1.0, d * 5); lures = lures.filter(func(l: Array) -> bool: return l[2] > now)
	for q: Array in pools:
		if q.size() > 3: continue # molten metal does not flicker
		if randf() < d * 11 * minf(1, q[2]) * minf(1, 55.0 / pools.size()): g.fx.gob(2, v3(q[0] + Vector2.from_angle(randf() * TAU) * q[1] * .7 * sqrt(randf()), .1), Vector3(randfn(0, .15), randf_range(.5, 1.3), randfn(0, .15)), randf_range(.12, .2), 1.6, randf_range(.45, .85), -1.2, .4, 9, Vector3(), .85)
		if randf() < d * .8 * minf(1, 20.0 / pools.size()): g.fx.gob(3, v3(q[0], .8), Vector3(randfn(0, .2), 1.3, randfn(0, .2)), .22, 2.2, 1.6, -.5, .6, 9, Vector3())
	for q: Array in pools:
		q[2] -= d; for o: Horde.Mon in g.horde.near(q[0], 1.5): if o.p.distance_to(q[0]) < q[1] + o.k.r * .5: o.burn = maxf(o.burn, 1.2); o.scald = maxf(o.scald, 45)
	pools = pools.filter(func(q: Array) -> bool: return q[2] > 0)
	for e: Dictionary in live.duplicate():
		e.t += d
		if e.tick.is_valid(): e.tick.call(e, d)
		elif e.n and e.n.material_override is ShaderMaterial: e.n.set_instance_shader_parameter("age", minf(1, e.t / maxf(.001, e.life)))
		if e.dead or e.t >= e.life:
			live.erase(e); if e.n: e.n.queue_free(); e.n = null
			if e.done.is_valid(): e.done.call(e)
	run_turrets(d); stoke(d)
	if hum.size() > 0 and randf() < d: for o: Horde.Mon in hum.keys(): if o.dead: hum.erase(o)
