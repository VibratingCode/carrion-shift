class_name Player extends Node3D
const R := .4
var g: Node # Game
var p := Vector2()
var v := Vector2()
var push := Vector2()
var aim := Vector2(1, 0)
var target := Vector2()
var yaw := 0.0
var hips := 0.0
var step := 0.0
var hp := 100.0
var top := 100.0
var armour := 0.0
var speed := 5.4
var power := 1.0
var magnet := 2.6
var nades := 3
var cash := 0
var own := {nine = -1}
var cur := 0
var cd := 0.0
var spin := 0.0
var kick := 0.0
var dash := 0.0
var dash_cd := 0.0
var nade_cd := 0.0
var fall := 0.0
var firing := false
var flash := 0.0
var hurt_t := 0.0
var bloody := 0.0
var foot := 0
var lib: Lib.Kind
var img: Image
var tex: ImageTexture
var row := PackedFloat32Array()
var baked: Texture2D
var suit: Node3D
var plates: Array[MeshInstance3D] = []
var falls: Image
var guns: Array = []
var torch := SpotLight3D.new()
var bounce := OmniLight3D.new() # what the walls throw back of it, so a ceiling is a ceiling and not a hole
var lit := true # the light is switched on
var W: Array[Transform3D] = []
func setup(game: Node) -> void:
	g = game; lib = g.lib.kinds.marine
	baked = load("res://models/marine_bones.res")
	row.resize(lib.names.size() * 12)
	img = Image.create_from_data(lib.names.size() * 3, 1, false, Image.FORMAT_RGBAF, row.to_byte_array()); tex = ImageTexture.create_from_image(img)
	var t0 := Time.get_ticks_msec()
	for w: Dictionary in Arms.LIST:
		var a := [Arms.build(w)]
		if w.id == "pistols": a.append(Arms.build(w, true))
		sts[w.id] = {since = 9.0, n = 0, spin = 0.0, heat = 0.0, on = 0.0, clock = 0.0, sides = [9.0, 9.0], draw = 9.0}
		for n: Node3D in a: n.set_meta("k", n.scale.x)
		for n: Node3D in a: add_child(n); n.visible = false
		guns.append(a)
	sts.nine.load = 0.0; sts.nine.empty = false; sts.fists = {since = 9.0, n = 0, spin = 0.0, heat = 0.0, on = 0.0, clock = 0.0, sides = [9.0, 9.0], draw = 9.0}
	print("guns ready in ", Time.get_ticks_msec() - t0, " ms")
	suit = Suit.wear(.35); add_child(suit); falls = baked.get_image(); for m: MeshInstance3D in suit.find_children("Plates", "MeshInstance3D", true, false): plates.append(m); m.set_instance_shader_parameter("lift", 1.3)
	for r: Dictionary in Arms.RELICS: relics[r.id] = Arms.build(r); add_child(relics[r.id]); relics[r.id].visible = false
	for r: Dictionary in Arms.WEAR: wears[r.id] = Arms.build(r); add_child(wears[r.id]); wears[r.id].visible = false
	torch.spot_range = 24; torch.spot_angle = 31; torch.spot_angle_attenuation = .7; torch.light_energy = 4.2; torch.light_color = Color(1, .95, .85); torch.shadow_enabled = true; torch.shadow_blur = 1.4; torch.light_volumetric_fog_energy = .5; torch.spot_attenuation = .7
	add_child(torch)
	bounce.omni_range = 9; bounce.omni_attenuation = .8; bounce.light_color = Color(1, .93, .82); bounce.light_specular = 0; bounce.light_volumetric_fog_energy = 0; bounce.visible = false; add_child(bounce)
## Nothing in his hands and nothing he could take into them.
const FISTS := {id = "fists", name = "Bare hands", group = -1, rate = .3, dmg = 45.0}
func unarmed() -> bool:
	for id: String in own: if own[id] != 0: return false
	return true
func w() -> Dictionary: return Arms.LIST[cur] if not unarmed() else FISTS
func has(i: int) -> bool: return own.has(Arms.LIST[i].id)
func ammo() -> int: return own.get(w().id, 0)
## ---------- the pistol: endless magazines, but one at a time ----------
const MAG := 16
const LOAD := 1.15
var mag := MAG
var loading := -1.0 # how far along he is, or -1
func reload() -> bool:
	if hp <= 0 or w().id != "nine" or mag >= MAG or loading >= 0 or bare(): return false
	loading = 0.0; st().empty = mag == 0; g.items.snd("mag_out", p, -7); return true
func run_mag(d: float) -> void:
	var s: Dictionary = sts.nine
	if loading >= 0 and w().id != "nine": loading = -1.0 # put away half done: the next time from the start
	if loading < 0:
		s.load = 0.0; s.empty = mag == 0
		if mag == 0 and cd <= 0: reload()
		return
	if bare(): return
	var was := loading; loading += d / LOAD
	if was < .25 and loading >= .25: g.items.dropped_mag(guns[cur][0])
	if was < .58 and loading >= .58: g.items.snd("mag_in", p, -5); mag = MAG if not s.empty else 0
	if was < .76 and loading >= .76: mag = MAG; if s.empty: g.items.snd("mag_home", p, -5)
	if loading >= 1: loading = -1.0; s.load = 0.0; s.empty = false; return
	s.load = loading
func select(i: int) -> void:
	if i >= 0 and i < Arms.LIST.size() and has(i) and i != cur: cur = i; cd = .18; spin = 0; st().draw = 0.0; Sfx.play("open", -14, 1.6)
func cycle(s: int) -> void:
	var i := cur
	for k in Arms.LIST.size():
		i = posmod(i + s, Arms.LIST.size())
		if has(i) and own[Arms.LIST[i].id] != 0: select(i); return
func give(id: String, n: int) -> void:
	if not own.has(id): own[id] = 0
	if own[id] >= 0: own[id] = mini(own[id] + n, 9999)
	if own.get(Arms.LIST[cur].id, 0) == 0 and own[id] != 0: cur = Arms.LIST.find(Arms.find(id)); sts[id].draw = 0.0; loading = -1.0 # the first thing he can shoot with goes into his hands
## Attrition: left alone for a while you patch yourself up, slowly, and never past MEND of your health.
const MEND := .45
var calm := 0.0
var hurt_from := Vector2()
func switch_light() -> void: lit = not lit; Sfx.play("it_ui_tick", -4, .7 if lit else .5); g.ui.say("Light on" if lit else "Light off", .8)
func hurt(d: float, from: Vector2, soft := false) -> void:
	if hp > 0 and dash > 0 and not soft and d > 0: g.deeds.add("echo")
	if hp <= 0 or dash > 0 or not exe.is_empty() or air > 0 or g.god: return
	if g.made.on and g.level.stacked and not soft and absf(g.high() - g.level.climb(from)) > 1.6: return # they are a storey apart
	calm = 0; hurt_from = from
	if rage > 0: d *= .35
	d = g.items.guard(d * g.pain * g.opt.hard, from, soft)
	var a := minf(armour, d * .65); armour -= a; hp -= d - a; g.deeds.clean = false; if a > 0: g.deeds.add("bulwark", a)
	flash = 1; hurt_t = minf(1, hurt_t + d * .035 + .03)
	if not soft:
		var u := (p - from).normalized(); if g.seen() != 2: g.fx.spray(Vector3(p.x, 1.2, p.y), Vector3(u.x, .3, u.y), clampi(int(d * .7), 3, 14), 4, false, .4, .04); Sfx.play("hurt", -6, 1, .2); g.shake(minf(.4, d * .02))
	if hp <= 0 and g.camp.revive(): return
	if hp <= 0: hp = 0; fall = .001; Sfx.play("die", 2, .7); g.fx.spray(Vector3(p.x, 1.2, p.y), Vector3.UP, 60, 6, false, .7, .06); g.fx.splat(p.x, p.y, 1.4, false, .9); g.died()
func run(d: float, move: Vector2, fire: bool, throw: bool, evade: bool) -> void:
	flash = maxf(0, flash - d * 6); hurt_t = maxf(0, hurt_t - d * 1.4); cd -= d; dash_cd -= d; nade_cd -= d; kick = lerpf(kick, 0, minf(1, d * 13))
	if hp <= 0: fall = minf(1, fall + d * 1.2); return
	calm += d; if calm > 5 and hp < top * MEND: hp = minf(top * MEND, hp + 1.5 * d)
	var lv: Level = g.level; if g.made.on: var q: float = g.made.tale.drag(); move *= q; if q < .8: fire = false; throw = false
	if g.made.on and g.made.stack.riding(): move = Vector2(); evade = false; push = Vector2(); v = Vector2()
	slam_cd = maxf(0, slam_cd - d); snare = maxf(0, snare - d); fist_t += d; bare_t = maxf(0, bare_t - d)
	if rage > 0:
		rage -= d; fury = maxf(0, rage / (RAGE + g.ups.temper))
		if rage <= 0: rage = 0; fury = 0; g.items.snd("rage_off", p, -2); st().draw = 0.0
	if not exe.is_empty(): run_glory(d); return
	if air > 0:
		air -= d / .5
		if air <= 0: air = 0; land = .3; bare_t = .3; g.items.slam(p); st().draw = -.25
	land = maxf(0, land - d)
	if evade and dash_cd <= 0 and air <= 0 and move != Vector2(): snare = 0; dash = .2; dash_cd = (.65 if wear == "echo" else 1.1) * pow(.9, g.ups.lungs); push = move.normalized() * 17; Sfx.play("dash", -8); g.items.dashed()
	dash = maxf(0, dash - d); sink = move_toward(sink, lv.low(p), d * 5) if not g.made.on or not g.made.stack.riding() else sink
	var sp := speed * (float(w().get("slow", 1.0)) if fire and rage <= 0 else 1.0) * (1.35 if rage > 0 else 1.0) * (.5 if snare > 0 and dash <= 0 else 1.0) * (.25 if land > 0 else 1.0) * (.68 if sink > .3 and lv.wade(p) else 1.0)
	v = v.lerp(move * sp, minf(1, d * 14))
	p += (v + push) * d; push *= exp(-9 * d)
	p = g.props_push(lv.slide(p, R, 1), R)
	if g.camp.on: p = g.camp.block(p, R)
	p = lv.slide(p, R, 1)
	var to := target - p
	if to.length() > .5: aim = to.normalized()
	yaw = lerp_angle(yaw, atan2(aim.x, aim.y), minf(1, d * 22))
	var moving := v.length()
	if moving > .4:
		var rel := wrapf(atan2(v.x, v.y) - yaw, -PI, PI); var back := absf(rel) > 1.9
		if back: rel = wrapf(rel + PI, -PI, PI)
		hips = lerp_angle(hips, clampf(rel, -1.35, 1.35), minf(1, d * 12))
		step += d * moving * 1.95 * (-1 if back else 1)
		var f := floori(step / PI)
		if f != foot:
			foot = f; Sfx.play("step", -19)
			if bloody > 0: var s := Vector2(aim.y, -aim.x) * (.13 if f % 2 else -.13); g.fx.splat(p.x + s.x, p.y + s.y, .13, false, minf(.6, bloody), false); bloody -= .07
	else: hips = lerp_angle(hips, 0, minf(1, d * 8))
	firing = false; dt = d
	if rage > 0 or air > 0 or land > 0:
		if rage > 0 and air <= 0 and fire and fist_t > .17: fist_t = 0; fist = -fist; push += aim * 3.2; g.items.punch(p, aim, fist)
		fire = false; throw = false
	run_mag(d)
	if unarmed() and fire and exe.is_empty():
		if cd <= 0: cd = FISTS.rate; fist_t = 0; fist = -fist; push += aim * 2.0; g.items.punch(p, aim, fist, FISTS.dmg)
		fire = false
	if loading >= 0 or w().id == "nine" and mag == 0: g.noise = maxf(g.noise, .3); fire = false
	var q := w(); var s := st(); var trig := fire and ammo() != 0
	for k: Dictionary in sts.values(): k.since += d; k.clock += d; k.sides[0] += d; k.sides[1] += d; k.draw += d; k.heat = maxf(0, k.heat - d * .3); k.on = move_toward(k.on, 1.0 if trig and k == s and (not q.has("spin") or spin >= 1) else 0.0, d * 7)
	if q.has("spin"): s.spin = spin; s.heat = minf(1, s.heat + d * .55 * float(trig and spin >= 1))
	relic_cd = maxf(0, relic_cd - d); relic_s.clock += d; relic_s.since += d; relic_s.on = maxf(0, relic_s.on - d * .35); wear_s.clock += d; wear_s.since += d
	if q.has("spin"): spin = move_toward(spin, 1.0 if fire and ammo() != 0 else 0.0, d / float(q.spin))
	if fire or air > 0 or dash > 0: g.noise = maxf(g.noise, .8)
	if fire and cd <= 0:
		if ammo() == 0: Sfx.play("nope", -10, 1, .3); cd = .25; cycle(-1)
		elif q.has("cost") and hp <= q.cost: Sfx.play("nope", -8, .8, .4); cd = .4; g.ui.say("Not enough blood", 1.0)
		elif not q.has("spin") or spin >= 1: shoot(q)
	if throw and nade_cd <= 0 and nades > 0:
		nades -= 1; nade_cd = .55; g.lob(p + aim * .5, target, 4.4, 220, true); Sfx.play("dash", -10, 1.5)
func tip(i := -1) -> Vector3:
	var n: Node3D = guns[cur][side % guns[cur].size() if i < 0 else i]
	return n.global_transform * Vector3(0, .03, n.get_meta("tip"))
var side := 0
var dt := 0.0
var sts := {}
var gear: Array = [] # artifacts and armour owned
var relic := ""
var relic_cd := 0.0
var relic_s := {since = 9.0, on = 0.0, clock = 0.0}
var relics := {}
var wear := ""
var wear_s := {since = 9.0, on = 0.0, clock = 0.0}
var wears := {}
var kits := {nailer = 0, coil = 0, butcher = 0, lantern = 0, undertaker = 0}
var tur := "nailer"
func st() -> Dictionary: return sts[w().id]
func shoot(q: Dictionary) -> void:
	cd = q.rate; firing = true; kick = 1; g.deeds.quiet = false
	if own[q.id] > 0: own[q.id] -= 1
	if q.id == "nine": mag -= 1; loading = -1.0
	if q.has("cost") and not g.god: hp -= q.cost; calm = 0; hurt_t = minf(1, hurt_t + .15)
	side = (side + 1) % guns[cur].size(); var s := st(); s.n += 1; s.since = 0.0; s.sides[side] = 0.0
	g.items.fire(q, tip(side), side, s)
## ---------- moves ----------
const RAGE := 8.0
var exe := {} # the glory kill in progress: {m, t, kind, len, hit, from}
var air := 0.0 # 1 at take-off, 0 at landing
var land := 0.0
var slam_cd := 0.0
var fury := 0.0 # 0..1, filled by killing
var rage := 0.0
var fist := 1
var fist_t := 9.0
var bare_t := 0.0
var snare := 0.0
var sink := 0.0 # standing in a basin
func bare() -> bool: return g.chase.on or not exe.is_empty() or rage > 0 or air > 0 or land > 0 or bare_t > 0 or unarmed()
func prey() -> Horde.Mon:
	var best: Horde.Mon = null; var bd := 3.6
	for m: Horde.Mon in g.horde.mons:
		var l: float = m.p.distance_to(p) - m.k.r
		if not m.dead and not m.ally and m.state == "reel" and l < bd and g.level.sees(p, m.p): bd = l; best = m
	return best
func use_glory() -> void:
	if hp <= 0 or not exe.is_empty() or air > 0: return
	var m := prey()
	if m == null: Sfx.play("nope", -14, 1.3, .3); return
	glory_n += 1; m.state = "held"; m.flash = 0
	exe = {m = m, t = 0.0, kind = 3 if m.k.mass > 5 else glory_n % 3, len = 1.05 if m.k.mass > 5 else .62, hit = 0, from = p}; g.slowmo = .1; Sfx.hit(m.k.cry, m.p, -2, m.k.pitch * 1.2)
var glory_n := 0
func run_glory(d: float) -> void:
	dt = d; firing = false; var m: Horde.Mon = exe.m; var was: float = exe.t; exe.t += d / exe.len; var t: float = exe.t; bare_t = .12; v = Vector2()
	var u: Vector2 = (m.p - exe.from).normalized() if m.p.distance_to(exe.from) > .05 else aim
	aim = u; target = m.p; yaw = lerp_angle(yaw, atan2(u.x, u.y), minf(1, d * 30)); m.yaw = lerp_angle(m.yaw, atan2(-u.x, -u.y), minf(1, d * 20))
	var spot: Vector2 = m.p - u * (m.k.r * (.55 if exe.kind == 3 else 1.0) + .52); p = g.level.slide((exe.from as Vector2).lerp(spot, smoothstep(0, .3, t)), R)
	for at: float in ([.42, .6, .78] if exe.kind == 3 else [.55]):
		if was < at and t >= at:
			exe.hit += 1; var last: bool = exe.kind != 3 or exe.hit == 3; if last and not m.dead: g.deeds.add("pistols")
			g.shake(.35 if not last else .7); Sfx.hit("it_glory" if last else "it_punch_hit", m.p, 1)
			var c := Vector3(m.p.x, (m.lib.meta.h as float) * m.size * .7, m.p.y)
			if not last: g.fx.spray(c, Vector3(0, .8, 0), 30, 6, m.k.ichor, .8, .07); g.fx.chunks(c, Vector3.UP, 4, 5, m.k.ichor, .07)
			elif not m.dead:
				g.horde.glory(m, exe.kind, Vector3(u.x, 0, u.y)); g.slowmo = .16; hp = minf(top, hp + (45 if m.k.mass > 5 else 20)); fury = minf(1, fury + (.0 if rage > 0 else .08)); bloody = 1.6
				g.fx.flash(c, Color(1, .3, .15), 3, .15); Sfx.play("powerup", -9, 1.3)
	if t >= 1: exe = {}; st().draw = 0.0; push = -u * 3
func use_slam() -> void:
	if hp <= 0 or not exe.is_empty() or air > 0: return
	if slam_cd > 0: Sfx.play("nope", -12, 1.2, .3); return
	air = 1.0; slam_cd = 9.0 * pow(.88, g.ups.boots); Sfx.play("dash", -4, .7)
func use_rage() -> void:
	if hp <= 0 or rage > 0: return
	if fury < 1: Sfx.play("nope", -12, .8, .3); return
	g.deeds.rage_n = 0; rage = RAGE + g.ups.temper; fist_t = 9; g.items.snd("rage", p, 3); g.shake(.6); g.slowmo = .2; hp = minf(top, hp + 20); g.items.aura()
	for m: Horde.Mon in g.horde.near(p, 5): if not m.dead and m.k.mass < 90: m.push += (m.p - p).normalized() * 9 / sqrt(m.k.mass)
func use_relic() -> void:
	if relic == "" or hp <= 0: return
	if relic_cd > 0: Sfx.play("nope", -12, 1.2, .3); return
	relic_cd = Arms.find(relic).cool; relic_s.on = 1.0; relic_s.since = 0.0; g.items.invoke(relic)
func use_turret() -> void:
	if hp <= 0: return
	if kits[tur] <= 0: next_turret()
	if kits[tur] > 0 and g.items.place(tur): kits[tur] -= 1
	else: Sfx.play("nope", -12, 1, .3)
func next_turret() -> void:
	var k := kits.keys()
	for i in k.size():
		tur = k[(k.find(tur) + 1) % k.size()]
		if kits[tur] > 0: return
func pick(group: int) -> void:
	for i in range(1, Arms.LIST.size() + 1):
		var j := (cur + i) % Arms.LIST.size()
		if Arms.LIST[j].group == group and has(j) and own[Arms.LIST[j].id] != 0: select(j); return
func dress(id: String) -> void:
	wear = id; wear_s.n = 0
	for k: String in wears: wears[k].visible = k == id
	Suit.under(suit, id)
func show_gear(x: Transform3D, dead: bool) -> void:
	for k: String in relics:
		var n: Node3D = relics[k]; n.visible = k == relic and not dead
		if n.visible: var c: float = relic_s.clock; var r := Vector3(p.x, 1.95 + .06 * sin(c * 2), p.y) + Vector3(cos(yaw), 0, -sin(yaw)) * .62 - Vector3(sin(yaw), 0, cos(yaw)) * .2; n.position = r if n.position.distance_to(r) > 4 else n.position.lerp(r, minf(1, dt * 9)); n.rotation = Vector3(-.5, lerp_angle(n.rotation.y, PI / 4, .1), 0); n.scale = Vector3.ONE * (1.15 + relic_s.on * .5) * (.75 if relic_cd > 0 and relic_s.on <= 0 else 1.0); Relics.move(n, k, relic_s, dt)
	if wear != "":
		var n: Node3D = wears[wear]; n.visible = not dead
		if n.visible:
			for b: Node3D in n.get_children(): b.transform = x * W[lib.names.find(String(b.name))]
			Relics.move(n, wear, wear_s, dt)
func pose() -> Dictionary:
	var a := minf(1, v.length() / speed); var o := {}; var s := sin(step); var A := .85 * a
	o.root = Vector3(.1 * a, hips, .04 * s * a); o.spine = Vector3(.04 - kick * .06, -hips + .05 * s * a, -.03 * s * a); o.head = Vector3(.05, 0, 0)
	for q in [["L", 0.0], ["R", PI]]:
		var ph: float = step + q[1]; var th := -A * sin(ph) - .06; var k := A * 1.35 * maxf(0, cos(ph)) + .12
		o["t" + q[0]] = Vector3(th, 0, .05 if q[1] == 0.0 else -.05); o["s" + q[0]] = Vector3(k, 0, 0); o["k" + q[0]] = Vector3(-(th + k) * .6, 0, 0)
	if not exe.is_empty():
		var t: float = exe.t; var a0 := smoothstep(.05, .32, t); var go := smoothstep(.4, .56, t); var end := 1 - smoothstep(.8, 1.0, t)
		match int(exe.kind):
			0: o.spine = Vector3(.45 * a0 - .75 * go, 0, 0) * end; o.head = Vector3(-.2 * a0 + .5 * go, 0, 0) * end; o.tL = Vector3(-.5 * a0, 0, .1); o.sL = Vector3(.5 * a0, 0, 0); o.tR = Vector3(.35 * a0, 0, -.1)
			1: o.root = Vector3(.25 * a0 - .3 * go, .5 * a0 - 1.0 * go, 0) * end; o.spine = Vector3(.35 * a0 - .55 * go, .5 * a0 - .9 * go, .1) * end; o.tL = Vector3(-.75 * a0 * (1 - go), 0, .08); o.sL = Vector3(1.0 * a0 * (1 - go), 0, 0); o.tR = Vector3(.1 * a0, 0, -.08); o.sR = Vector3(.7 * a0 * (1 - go), 0, 0)
			2: o.spine = Vector3(-.25 * a0 + .6 * go, .2 * a0, 0) * end; o.tR = Vector3(-1.75 * a0 + 1.35 * go, 0, 0) * end; o.sR = Vector3(1.6 * a0 - 1.3 * go, 0, 0) * end; o.tL = Vector3(.12, 0, .05); o.kR = Vector3()
			3: var b := absf(sin(clampf((t - .24) / .18, 0, 3) * PI)); o.spine = Vector3(.6 - 1.0 * b, .25 * sin(t * 17), 0) * end * a0; o.tL = Vector3(-1.2 * a0 * end, 0, .5 * a0); o.tR = Vector3(-1.0 * a0 * end, 0, -.5 * a0); o.sL = Vector3(1.6 * a0 * end, 0, 0); o.sR = Vector3(1.5 * a0 * end, 0, 0)
	elif air > 0:
		var u := 1 - air; var tuck := sin(u * PI); o.spine = Vector3(-.45 * smoothstep(0, .5, u) + 1.0 * smoothstep(.6, 1, u), 0, 0); o.root = Vector3(.15, 0, 0); for q in ["L", "R"]: o["t" + q] = Vector3(-1.1 * tuck, 0, 0); o["s" + q] = Vector3(1.5 * tuck, 0, 0)
	elif land > 0:
		var k := smoothstep(0, .2, land); o.root = Vector3(.35 * k, 0, 0); o.spine = Vector3(.75 * k, 0, 0); o.head = Vector3(-.6 * k, 0, 0); o.tL = Vector3(-1.3 * k, 0, .1); o.sL = Vector3(1.7 * k, 0, 0); o.kL = Vector3(-.5 * k, 0, 0); o.tR = Vector3(-.2 * k, 0, -.1); o.sR = Vector3(1.6 * k, 0, 0); o.kR = Vector3(-.2 * k, 0, 0)
	elif rage > 0 or unarmed():
		var j := Arms.ex(fist_t, 9); o.spine = Vector3((.22 if rage > 0 else .08) + .1 * j, -hips - .75 * j * fist, .05 * sin(step)); o.head = Vector3(-.15, .55 * j * fist, 0)
	elif w().id == "shotgun":
		var k := Arms.rack(st().since); o.spine += Vector3(-.09 * Arms.ex(st().since, 9) + .07 * k, .16 * k, 0)
	return o
## Where each empty hand goes, in the chest's own space. Second value: the other hand.
func fists() -> Array:
	if g.chase.on: return [Vector3(.1, 1.2, .43), Vector3(-.1, 1.2, .43)]
	var L := Vector3(.17, 1.3, .4); var R_ := Vector3(-.17, 1.28, .38)
	if not exe.is_empty():
		var t: float = exe.t; var a0 := smoothstep(.05, .32, t); var go := smoothstep(.4, .56, t)
		match int(exe.kind):
			0: return [L.lerp(Vector3(.09, 1.36, .66), a0).lerp(Vector3(.72, 1.6, .22), go), R_.lerp(Vector3(-.09, 1.36, .66), a0).lerp(Vector3(-.72, 1.6, .22), go)]
			1: return [L.lerp(Vector3(.12, 1.4, .5), a0).lerp(Vector3(.25, 1.1, .1), go), R_.lerp(Vector3(-.34, .95, -.05), a0).lerp(Vector3(-.1, 2.05, .4), go)]
			2: return [L.lerp(Vector3(.45, 1.55, .3), a0).lerp(Vector3(.4, 1.0, .1), go), R_.lerp(Vector3(-.5, 1.45, .1), a0).lerp(Vector3(-.4, 1.05, -.1), go)]
			3: var b := absf(sin(clampf((t - .24) / .18, 0, 3) * PI)); return [L.lerp(Vector3(.07, 1.15, .62).lerp(Vector3(.1, 2.05, .12), b), a0), R_.lerp(Vector3(-.07, 1.15, .62).lerp(Vector3(-.1, 2.05, .12), b), a0)]
	if air > 0:
		var u := 1 - air; var up := smoothstep(0, .45, u); var dn := smoothstep(.62, .95, u); return [L.lerp(Vector3(.07, 2.08, .02), up).lerp(Vector3(.09, 1.0, .5), dn), R_.lerp(Vector3(-.07, 2.08, .02), up).lerp(Vector3(-.09, 1.0, .5), dn)]
	if land > 0: return [Vector3(.12, .95, .52), Vector3(-.12, .95, .52)]
	var j := Arms.ex(fist_t, 11); var out := Vector3(0, 1.36, .74); var back := Vector3(0, 1.22, .16)
	if fist > 0: return [L.lerp(out + Vector3(.05, 0, 0), j), R_.lerp(back - Vector3(.24, 0, 0), j)]
	return [L.lerp(back + Vector3(.24, 0, 0), j), R_.lerp(out - Vector3(.05, 0, 0), j)]
## Two-bone reach: shoulder, elbow and hand as sculpted, bent so the hand lands on the target.
func reach_arm(q: String, hand: Vector3, to: Vector3, chest: Transform3D) -> void:
	var ai := lib.names.find("a" + q); var fi := lib.names.find("f" + q); var S := lib.piv[ai]; var E := lib.piv[fi]; var l1 := S.distance_to(E); var l2 := E.distance_to(hand); var most := (l1 + l2) * .985
	var S2 := S + (to - S).limit_length(clampf(S.distance_to(to) - most * .94, 0, .15)); var d := to - S2; var far := clampf(d.length(), absf(l1 - l2) + .02, most); var u := d.normalized()
	var pole := Vector3(.75 if q == "L" else -.75, -.8, -.25); pole = (pole - u * pole.dot(u)).normalized()
	var along := (l1 * l1 - l2 * l2 + far * far) / (2 * far); var E2 := S2 + u * along + pole * sqrt(maxf(0, l1 * l1 - along * along)); var H2 := S2 + u * far
	W[ai] = chest * Transform3D(Basis(), S2) * Transform3D(turn(E - S, E2 - S2), Vector3()) * Transform3D(Basis(), -S)
	W[fi] = chest * Transform3D(Basis(), E2) * Transform3D(turn(hand - E, H2 - E2), Vector3()) * Transform3D(Basis(), -E)
static func turn(a: Vector3, b: Vector3) -> Basis:
	a = a.normalized(); b = b.normalized(); return Basis() if a.dot(b) > .99999 or a.dot(b) < -.9999 else Basis(Quaternion(a, b))
## Each gun's place in the chest's space, kick and handling included.
func hold(i: int) -> Transform3D:
	var id: String = w().id; var two: bool = guns[cur].size() > 1; var at := Vector3(-.165, 1.24, .2)
	if two: at = Vector3(.1, 1.26, .42) if i else Vector3(-.17, 1.24, .28)
	elif id not in ["leech"]: at.x = -.1 if id in ["nine", "judge"] else -.125
	if id in ["nine", "judge"]: at.z = .36
	var s := st(); var was: float = s.since
	if two: s.since = s.sides[i]
	var up := exp(-maxf(0, s.draw) * 11); var x := Transform3D(Basis.from_euler(Vector3(.9 * up, 0, 0)), at - Vector3(0, .22 * up, 0)) * Arms.recoil(id, s); s.since = was
	if lift != 0: var c := Vector3(-.05, 1.36, .02); x = Transform3D(Basis(), c) * Transform3D(Basis(Vector3.RIGHT, -lift * .6), Vector3()) * Transform3D(Basis(), -c) * x
	return x
func squat() -> float:
	if land > 0: return .34 * smoothstep(0, .2, land)
	if exe.is_empty(): return 0.0
	return .16 * smoothstep(.05, .3, exe.t) * (1 - smoothstep(.42, .55, exe.t)) if exe.kind == 1 else 0.0
func rise() -> float:
	if g.chase.on: return g.chase.at.y + g.chase.deck
	if not exe.is_empty() and exe.kind == 3: return (exe.m.lib.meta.h as float) * exe.m.size * .5 * smoothstep(.08, .32, exe.t) * (1 - smoothstep(.82, 1.0, exe.t))
	return (1.7 * sin((1 - air) * PI) if air > 0 else 0.0) - sink
## Where his eyes sit in his own space when you look through them; the arms and the gun hang from the camera.
var hands: Array = [] # two of [fist, forearm], only seen from inside
func show_hands(x: Transform3D, on: bool, free: bool) -> void:
	if hands.is_empty():
		if not on: return
		for i in 2: hands.append([Guns.fist(), Guns.forearm()]); add_child(hands[i][0]); add_child(hands[i][1])
		for h: Array in hands: for q in h[0].find_children("*", "GeometryInstance3D", true, false) + h[1].find_children("*", "GeometryInstance3D", true, false): q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for h: Array in hands: h[0].visible = on; h[1].visible = on
	if not on: return
	var id: String = w().id; var k: float = guns[cur][0].get_meta("k"); var F := []
	if free: # knuckles forward, backs up
		var f := fists(); for i in 2: var u := Basis.from_euler(Vector3(.12, .12 if i else -.12, 0)); F.append(Transform3D(u * Basis(Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)), (f[1 - i] as Vector3) + Vector3(0, .04, .06)))
	else:
		var a := hold(0); F.append(Transform3D(a.basis.orthonormalized() * Basis(Vector3.RIGHT, -.3), a * ((Arms.right_hand(id) + Vector3(0, .04 if id != "grinder" else 0.0, 0)) * k)))
		if guns[cur].size() > 1: var c := hold(1); F.append(Transform3D(c.basis.orthonormalized() * Basis(Vector3.RIGHT, -.3), c * (Vector3(.005, -.06, -.06) * k)))
		else: var at := Arms.left_hand(id, st()) * k; F.append(Transform3D(a.basis.orthonormalized() * Basis(Vector3(0, 1, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0)), a * at))
	for i in 2:
		var f: Transform3D = F[i]; var mirror: bool = i == 1 and (free or guns[cur].size() > 1)
		f.basis = f.basis * Basis.from_scale(Vector3(-1 if mirror and not free else 1, 1, 1) * (1.5 if free else 1.25))
		var wrist: Vector3 = f * Vector3(-.03, 0, -.06)
		var elbow := Vector3(-.3 if i == 0 else .34, 1.0, -.14); var u := (wrist - elbow).normalized(); var up := (Vector3(-.5 if i == 0 else .5, 1, 0)).normalized()
		hands[i][0].transform = x * f; hands[i][1].transform = x * Transform3D(Basis.looking_at(-u, up), wrist)
const EYE := Vector3(0, 1.5, -.04)
const NUDGE := {rocket = Vector3(-.12, -.2, .3), plasma = Vector3(-.03, -.13, .22), magma = Vector3(-.06, -.14, .26), leech = Vector3(0, -.03, .14), sinkhole = Vector3(-.03, -.07, .16), sunline = Vector3(-.03, -.08, .16), choir = Vector3(-.02, -.05, .12), orb = Vector3(0, .02, .08), ion = Vector3(-.02, -.05, .12), laser = Vector3(0, -.01, .08), nine = Vector3(0, .05, .1), judge = Vector3(0, .05, .1), pistols = Vector3(0, .05, .06), rattler = Vector3(0, .06, .1), carbine = Vector3(0, .03, .12), shotgun = Vector3(0, .03, .1), grinder = Vector3(-.05, -.12, .22), ripsaw = Vector3(-.03, -.04, .16), limpet = Vector3(-.02, -.03, .1), hornet = Vector3(0, -.02, .1), crematory = Vector3(0, 0, .12)}
var sway := Vector2()
var lift := 0.0 # how far up he is pointing, over the shoulder
var saw := Vector2()
func eyes(near_wall: float) -> Transform3D:
	var turned: Vector2 = Vector2(wrapf(g.look.x - saw.x, -PI, PI), g.look.y - saw.y); saw = g.look; sway = sway.lerp((turned / maxf(dt, .004) * .012).limit_length(.07), minf(1, dt * 10)); var a := minf(1, v.length() / speed)
	var bob := Vector3(sin(step) * .012, -absf(cos(step)) * .014, 0) * a
	return Transform3D(g.cam.basis * Basis(Vector3.UP, PI), g.cam.position) * Transform3D(Basis.from_euler(Vector3(near_wall * .7 + sway.y, -sway.x, 0)), bob - Vector3(0, near_wall * .12, near_wall * .22)) * Transform3D(Basis(), -EYE + (NUDGE.get(w().id, Vector3(0, .015, .03)) if not bare() else Vector3()))
var soaked := 0.0
func render() -> void:
	var fps: bool = g.seen() == 2; var high := rise(); var wall := 0.0
	if fps: var hit: Array = g.level.ray(p, g.ahead(), 1.3); if not hit.is_empty(): wall = clampf((1.3 - float(hit[0])) / .9, 0, 1)
	var x := Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, high, p.y)) if not fps else eyes(wall)
	var want := 0.0
	if g.seen() == 1 and not g.chase.on and fall <= 0 and exe.is_empty() and air <= 0 and land <= 0 and rage <= 0: var q: Vector3 = g.aim_point(); want = clampf(atan2(q.y - 1.3 - high, maxf(1.2, Vector2(q.x, q.z).distance_to(p) - .3)), -1.05, 1.1)
	lift = lerpf(lift, want, minf(1, dt * 22)) if g.seen() == 1 else 0.0
	var o := pose(); W.clear(); if lift != 0: o.spine += Vector3(-lift * .4, 0, 0); o.head += Vector3(-lift * .35, 0, 0)
	if fps: o = {spine = Vector3(-kick * .02, 0, 0)}
	for b in lib.names.size():
		var e: Vector3 = o.get(lib.names[b], Vector3()); var c := lib.piv[b]
		var t := Transform3D(Basis.from_euler(e), c) * Transform3D(Basis(), -c)
		if b == 0: t.origin.y -= .035 - .05 * absf(cos(step)) * minf(1, v.length() / speed) + squat() if not fps else 0.0
		else: t = W[lib.parents[b]] * t
		W.append(t)
	var chest := W[lib.names.find("spine")]; var free := bare()
	if fall <= 0:
		var hl := Vector3(.1, 1.2, .52); var hr := Vector3(-.17, 1.17, .24)
		if free: var f := fists(); reach_arm("L", hl, f[0], chest); reach_arm("R", hr, f[1], chest)
		else:
			var id: String = w().id; var a := hold(0); var k: float = guns[cur][0].get_meta("k"); reach_arm("R", hr, a * (Arms.right_hand(id) * k), chest)
			if guns[cur].size() > 1: reach_arm("L", hl, hold(1) * (Vector3(.005, -.1, -.06) * k), chest)
			else: reach_arm("L", hl, a * (Arms.left_hand(id, st()) * k), chest)
	for b in lib.names.size():
		var t := W[b]
		for i in 3: var k := b * 12 + i * 4; row[k] = t.basis.x[i]; row[k + 1] = t.basis.y[i]; row[k + 2] = t.basis.z[i]; row[k + 3] = t.origin[i]
	var dead := fall > 0
	if not dead: img.set_data(lib.names.size() * 3, 1, false, Image.FORMAT_RGBAF, row.to_byte_array()); tex.update(img)
	lib.mat.set_shader_parameter("bones", baked if dead else tex)
	show_hands(x, fps and not dead, free)
	if not fps: g.lib.put(lib, true, x, Lib.frame("die", fall) if dead else 0.0, 0, flash * .4, 0, clampf(1 - hp / top, 0, 1) * .7, 0)
	suit.visible = not fps
	if not fps:
		var f := int(Lib.frame("die", fall)); for b: Node3D in suit.get_children(): var i := Suit.which(b, lib.names); b.transform = x * (W[i] if not dead else Suit.bone(falls, i, f))
		var gore := clampf((1 - hp / top) * .9, 0, 1); if absf(gore - soaked) > .02: soaked = gore; for m in plates: m.set_instance_shader_parameter("gore", gore)
	for i in guns.size(): for n: Node3D in guns[i]: n.visible = i == cur and not dead and not free
	var sp := x * chest
	for i in (guns[cur].size() if not unarmed() else 0):
		var n: Node3D = guns[cur][i]
		var s := st(); var was: float = s.since
		if guns[cur].size() > 1: s.since = s.sides[i]
		n.transform = sp * hold(i) * Transform3D(Basis.from_scale(Vector3.ONE * n.get_meta("k")), Vector3()); Arms.move(n, w().id, s, dt); s.since = was
	show_gear(x, dead or fps); dt = 0
	torch.position = Vector3(p.x + aim.x * .35, 1.75, p.y + aim.y * .35); torch.rotation = Vector3(-.13, yaw + PI, 0); torch.visible = not dead and lit
	if g.seen() > 0: torch.rotation = Vector3(g.look.y - .04, g.look.x + PI, 0)
	if fps: var f: Vector2 = g.ahead() * (.95 - wall * .7); torch.position = g.cam.position + Vector3(f.x, .12, f.y)
	var glare := 1.0 # he dips the light when a friend is right in front of him
	if fps and g.camp.on:
		for q: Dictionary in g.camp.crew:
			var to: Vector2 = q.p - p; var far := to.length()
			if far < 6.0 and to.dot(g.ahead()) > far * .8: glare = minf(glare, clampf(far * far / 30.0, .07, 1.0))
	var hit: Array = g.level.ray(p, g.ahead(), 14.0) if g.level and g.seen() > 0 else []
	if not hit.is_empty(): glare *= clampf(pow(float(hit[0]) / 8.0, 1.5), .035, 1.0) # and in front of a wall, so it does not burn white
	torch.light_energy = lerpf(torch.light_energy, 4.2 * glare, .15)
	bounce.visible = torch.visible and g.seen() > 0
	if bounce.visible:
		var far: float = hit[0] if not hit.is_empty() else 14.0
		var to: Vector2 = p + g.ahead() * maxf(.4, far * .6)
		var at := Vector3(to.x, 1.9 - sink, to.y)
		bounce.position = at if bounce.position.distance_to(at) > 12 else bounce.position.lerp(at, .2)
		bounce.light_energy = torch.light_energy * lerpf(.2, .08, clampf(far / 14, 0, 1))
