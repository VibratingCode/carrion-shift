class_name Camp extends Node3D
## Holdout: a generator to protect, things to build, and people worth protecting.
## ups: three upgrades each, bought in order: [id, name, what it does, price]. has(id) switches the effect on.
## The crew is plain data. Change names, jobs, looks (kind = a model in models/), places and lines here.
const CREW := [
	{kind = "quarter", name = "Osk", job = "shop", ask = "Buy and reload", at = Vector2(-4.4, .6), lines = ["Prices are the same as yesterday. Yesterday was awful.", "Count your shells. I do.", "No refunds. No receipts. No survivors, usually."], fight = ["Behind the crates!", "That one owed me money!"], ups = [["haggle", "Haggling", "Everything he sells costs 15% less", 400], ["market", "Black market", "Exotic guns unlock four waves sooner", 900], ["drop", "Supply run", "Ammo, a grenade and a plate in every break", 1500]]},
	{kind = "medic", name = "Tamsin", job = "heal", ask = "Patch me up", at = Vector2(.4, -4.6), lines = ["Hold still. Most of this is not yours.", "Drink some water. The clear one.", "You are doing better than the last four."], fight = ["Stay on your feet!", "I can see bone, keep moving!"], ups = [["patch", "Field dressing", "You heal slowly while she is near, even in a fight", 400], ["salts", "Smelling salts", "She runs to fallen crew and gets them up again", 900], ["adrenaline", "Adrenaline", "Once per wave, dying does not take", 1800]]},
	{kind = "engineer", name = "Brill", job = "fix", ask = "Repair everything", at = Vector2(4.4, -.6), lines = ["She purrs if you kick her on the left.", "Barricades go in front of the guns. In front.", "I can fix that. I can fix nearly all of that."], fight = ["Keep them off my generator!", "She is taking hits!"], ups = [["weld", "Hot welding", "She mends damaged walls and guns near her during a wave", 450], ["over", "Overclock", "Your turrets fire a third faster", 1000], ["arc", "Live casing", "The generator electrocutes whatever touches it", 1700]]},
	{kind = "guard", name = "Dov", job = "talk", ask = "Talk", at = Vector2(-2.6, 5.0), lines = ["Quiet. I hate quiet.", "I had a cat. Has a cat. Has.", "You take the big ones."], fight = ["Contact!", "Reloading, hang on!"], ups = [["pump", "Trench gun", "Trades his carbine for a shotgun that throws them back", 500], ["taunt", "Loud mouth", "Monsters near him go for him, and he takes half the harm", 900], ["frag", "Pineapples", "Throws a grenade into any crowd", 1600]]},
	{kind = "scout", name = "Marl", job = "talk", ask = "Talk", at = Vector2(3.2, 4.4), lines = ["When this is over I am going to sit down.", "Nine waves is the record. Do not ask.", "Nice shooting. I saw all of it. From here."], fight = ["On your left!", "Eat it!"], ups = [["scope", "Long barrel", "Slow, heavy shots from much further away", 500], ["fire", "Incendiaries", "Whatever Marl hits keeps burning", 1000], ["cripple", "Kneecaps", "Leaves them staggered, ready for your glory kill", 1600]]}]
const WORKS := [
	{id = "wall", name = "Barricade", cost = 60, hp = 460.0, r = .92},
	{id = "spike", name = "Spike strip", cost = 90, hp = 420.0, r = 0.0},
	{id = "nailer", name = "Nailer", cost = 350, hp = 240.0, r = .5},
	{id = "coil", name = "Coil", cost = 600, hp = 240.0, r = .5},
	{id = "butcher", name = "Butcher", cost = 800, hp = 340.0, r = .5}]
const ORDERS := ["Guard the generator", "Follow me", "Hold here"]
const SHOUTS := ["Back to the generator!", "On me!", "Hold there!"]
const BREAK := 60.0
const FULL := 1600.0
var g: Node
var on := false
var c := Vector2()
var hp := FULL
var crew: Array = []
var works: Array = []
var building := false
var pick := 0
var rest := 0.0
var held := true
var core: Node3D
var coil_: Node3D
var glow: OmniLight3D
var ghost: Node3D
var hurt_t := 0.0
var chat := 4.0
var clock := 0.0
var second_life := false
var arc_t := 0.0
func stop() -> void:
	on = false; building = false; crew.clear(); works.clear()
	for n in get_children(): n.queue_free()
	core = null; ghost = null
func start(old: Dictionary) -> void:
	on = true; c = g.level.centre(0); hp = old.get("core", FULL); rest = BREAK; core = generator(); core.position = v3(c); add_child(core)
	glow = OmniLight3D.new(); glow.position = v3(c, 2.4); glow.light_color = Color(1, .72, .38); glow.omni_range = 13; glow.light_energy = 3.2; glow.shadow_enabled = true; add_child(glow)
	for w: Dictionary in CREW:
		var n := {w = w, kind = g.lib.kinds[w.kind], p = c + w.at, home = c + w.at, yaw = atan2(w.at.x, w.at.y), hp = 220.0, t = randf(), moving = 0.0, line = "", line_t = 0.0, cd = randf(), gun = null, since = 9.0, n = randi() % 9, lvl = 0, order = 0, up_t = 0.0}
		for a: Array in old.get("crew", []): if a[0] == w.name: n.lvl = clampi(a[1], 0, w.ups.size()); n.order = clampi(a[2], 0, 2); n.home = Vector2(a[3], a[4]); n.p = n.home
		arm(n); n.kit = Folk.wear(w.kind, .3, false); add_child(n.kit); n.plates = n.kit.find_children("*", "MeshInstance3D", true, false).filter(func(m: Node) -> bool: return m.name != &"Shade"); for m: MeshInstance3D in n.plates: m.set_instance_shader_parameter("lift", 1.0)
		n.pose = (load("res://models/%s_bones.res" % w.kind) as Texture2D).get_image(); n.gore = -1.0; crew.append(n)
	for q: Array in old.get("works", []): put(q[0], Vector2(q[1], q[2]), q[4], q[3])
func v3(p: Vector2, y := 0.0) -> Vector3: return Vector3(p.x, y, p.y)
func keep() -> Array: return works.map(func(w: Dictionary) -> Array: return [w.k, w.p.x, w.p.y, w.hp, w.turn])
func keep_crew() -> Array: return crew.map(func(q: Dictionary) -> Array: return [q.w.name, q.lvl, q.order, q.home.x, q.home.y])
## ---------- upgrades and orders ----------
func owner_of(id: String) -> Dictionary:
	for q: Dictionary in crew: for i in q.lvl: if q.w.ups[i][0] == id: return q
	return {}
## Is this upgrade bought, and is the one who does it on their feet?
func has(id: String) -> bool: var q := owner_of(id); return on and not q.is_empty() and q.hp > 0
func arm(q: Dictionary) -> void:
	if q.w.job != "talk": return
	if q.gun: q.gun.queue_free()
	var ids: Array = q.w.ups.slice(0, q.lvl).map(func(u: Array) -> String: return u[0])
	q.gun = Arms.build(Arms.find("shotgun" if "pump" in ids else "carbine")); if "scope" in ids: q.gun.scale.z *= 1.45
	q.gun.set_meta("s", q.gun.scale); add_child(q.gun)
func next_up(q: Dictionary) -> Array: return q.w.ups[q.lvl] if q.lvl < q.w.ups.size() else []
func train(q: Dictionary) -> bool:
	var u := next_up(q)
	if u.is_empty() or g.player.cash < u[3]: Sfx.play("nope", -10); return false
	g.player.cash -= u[3]; q.lvl += 1; arm(q); g.items.snd("got", g.player.p, -4); return true
func command(q: Dictionary, o: int) -> void:
	q.order = o
	if o == 0: q.home = c + q.w.at
	elif o == 2: q.home = q.p
## One button: opens the crew screen in a break, shouts the next order to everybody in a fight.
func shout() -> void:
	if resting(): g.ui.open_crew(); return
	var o: int = (crew[0].order + 1) % 3
	for q: Dictionary in crew: command(q, o)
	g.ui.say(SHOUTS[o], 1.2); Sfx.play("it_ui_tab", -5)
## The upgrade that turns a killing blow into a second wind.
func revive() -> bool:
	if not has("adrenaline") or second_life or rest > 0: return false
	second_life = true; g.player.hp = g.player.top * .5; g.player.fury = 1; g.slowmo = .8; g.horde.blast(g.player.p, 4.5, 60, false, false); g.fx.flash(v3(g.player.p, 1), Color(.4, 1, .6), 6, .5, 12); Sfx.play("powerup", 0); g.ui.say("Not yet", 1.6); say(owner_of("adrenaline"), "Get up! You are not done!"); return true
func skills(d: float) -> void:
	var pl: Player = g.player
	if has("patch") and pl.hp > 0 and pl.p.distance_to(owner_of("patch").p) < 6: pl.hp = minf(pl.top, pl.hp + 3.5 * d)
	if has("weld"):
		var q := owner_of("weld")
		for w: Dictionary in works:
			if w.hp < w.w.hp and w.p.distance_to(q.p) < 9: w.hp = minf(w.w.hp, w.hp + 14 * d); if randf() < d * 5: g.fx.sparks(v3(w.p, .7), Vector3.UP * .5, 3, Color(.7, .85, 1))
	arc_t -= d
	if has("arc") and arc_t <= 0 and rest <= 0:
		var hit := 0
		for m: Horde.Mon in g.horde.near(c, 5): if not m.dead and m.p.distance_to(c) < 3.2 + m.k.r and hit < 6: hit += 1; g.items.line("coil_bolt", v3(c, 1.9), v3(m.p, 1), .09, .2); m.pin = maxf(m.pin, .3); g.horde.hurt(m, 45, v3((m.p - c).normalized(), .2), v3(m.p, 1))
		if hit > 0: arc_t = .8; g.items.snd("coil", c, -4, .8)
func generator() -> Node3D:
	var n := Node3D.new(); var dark := Arms.steel(Color(.09, .1, .11), .7, .4); var paint := Arms.steel(Color(.5, .3, .03), .4, .45); var hot := Arms.steel(Color(.2, .1, .02), .1, .4, Color(1, .55, .12))
	Arms.part(n, Arms.tube(1.55, .22), dark, Vector3(0, .11, 0)); Arms.part(n, Arms.tube(1.15, .5, 1.3), paint, Vector3(0, .46, 0)); Arms.part(n, Arms.tube(.62, 1.7), hot, Vector3(0, 1.4, 0)); Arms.part(n, Arms.tube(1.0, .28, .7), dark, Vector3(0, 2.3, 0)); Arms.part(n, Arms.tube(.4, .3, .9), paint, Vector3(0, 2.58, 0))
	for i in 6: var a := i * TAU / 6; Arms.part(n, Arms.block(.13, 1.8, .13), dark, Vector3(cos(a) * .92, 1.45, sin(a) * .92)); Arms.part(n, Arms.block(.34, .5, .34), dark, Vector3(cos(a) * 1.42, .36, sin(a) * 1.42))
	coil_ = Node3D.new(); n.add_child(coil_); coil_.position.y = 1.4
	for i in 4: var r := MeshInstance3D.new(); var t := TorusMesh.new(); t.inner_radius = .68; t.outer_radius = .78; r.mesh = t; r.material_override = paint; r.position.y = -.6 + i * .4; r.rotation.x = .22 * (1 if i % 2 else -1); coil_.add_child(r)
	return n
func model(id: String) -> Node3D:
	if id in ["nailer", "coil", "butcher"]: return Arms.build(Arms.find(id))
	var n := Node3D.new(); var dark := Arms.steel(Color(.12, .12, .125), .6, .5); var grey := Arms.steel(Color(.25, .245, .23), 0, .85); var yel := Arms.steel(Color(.62, .4, .03), .1, .5)
	if id == "wall":
		Arms.part(n, Arms.block(1.86, .32, .85), grey, Vector3(0, .16, 0)); Arms.part(n, Arms.block(1.8, .8, .42), grey, Vector3(0, .72, 0))
		for i in 4: Arms.part(n, Arms.block(.2, .13, .44), yel, Vector3(-.68 + i * .45, .98, 0))
		for i in 5: var s := Arms.part(n, Arms.tube(.022, .75), dark, Vector3(-.75 + i * .375, 1.22, .1), .95); s.rotation.z = .12 * (i - 2)
	else:
		Arms.part(n, Arms.block(1.8, .05, 1.8), dark, Vector3(0, .03, 0))
		for i in 5: for j in 5: var s := Arms.part(n, Arms.tube(.001, .5, .055), Arms.steel(Color(.5, .5, .52), .95, .25), Vector3(-.7 + i * .35, .28, -.7 + j * .35)); s.rotation = Vector3(.2 * sin(i * 3 + j), 0, .2 * cos(i + j * 2))
	return n
func work(id: String) -> Dictionary:
	for w: Dictionary in WORKS: if w.id == id: return w
	return {}
## ---------- building ----------
func cell() -> Vector2:
	var t: Vector2 = g.player.p + (g.player.target - g.player.p).limit_length(8); return (t / 2).floor() * 2 + Vector2.ONE
func vacant(p: Vector2) -> bool:
	return g.level.roomy(p, .9) and p.distance_to(c) > 2.6 and p.distance_to(g.player.p) > 1.35 and works.all(func(w: Dictionary) -> bool: return w.p.distance_to(p) > 1) and crew.all(func(q: Dictionary) -> bool: return q.home.distance_to(p) > 1.3) and not g.prop_hash.has(Vector2i(floori(p.x / 2), floori(p.y / 2)))
func put(id: String, p: Vector2, turn: float, life := -1.0) -> void:
	var w := work(id); var q := {k = id, w = w, p = p, hp = w.hp if life < 0 else life, turn = turn, n = null, t = null, flash = 0.0}
	if id in ["nailer", "coil", "butcher"]: g.items.set_down(id, p, 1e9); q.t = g.items.turrets.back()
	else: q.n = model(id); add_child(q.n); q.n.position = v3(p); q.n.rotation.y = turn
	works.append(q)
func build() -> void:
	var w: Dictionary = WORKS[pick]; var p := cell()
	if g.player.cash < w.cost or not vacant(p): Sfx.play("nope", -12, 1, .2); return
	g.player.cash -= w.cost; var a: Vector2 = p - c; put(w.id, p, 0.0 if absf(a.y) > absf(a.x) else PI / 2); g.items.snd("build", p, -2); g.fx.boom_dust(v3(p)); g.shake(.12)
func sell() -> void:
	for w: Dictionary in works: if w.p.distance_to(cell()) < 1: g.player.cash += int(w.w.cost * .7 * w.hp / w.w.hp); lose(w); Sfx.play("cash", -6); return
func lose(w: Dictionary) -> void:
	works.erase(w)
	if w.n: w.n.queue_free()
	if w.t: w.t.life = w.t.t + .5
func toggle() -> void: building = not building; Sfx.play("it_ui_tab", -8); held = true
func cycle(s: int) -> void: pick = posmod(pick + s, WORKS.size()); Sfx.play("it_ui_tick", -8)
## Nothing walks through a wall or the generator.
func block(p: Vector2, r: float) -> Vector2:
	var l := p.distance_to(c); if l < 1.6 + r and l > .01: p = c + (p - c) / l * (1.6 + r)
	for w: Dictionary in works:
		if w.k == "spike": continue
		var h := .9 if w.k == "wall" else .42; var q: Vector2 = Vector2(clampf(p.x, w.p.x - h, w.p.x + h), clampf(p.y, w.p.y - h, w.p.y + h)); var d := p - q; var m := d.length()
		if m < r and m > .001: p = q + d / m * r
	return p
## ---------- what the horde sees ----------
func bait(m: Horde.Mon, hero: Vector2) -> Variant:
	var far := m.p.distance_to(hero)
	if g.player.hp > 0 and (far < 3.2 or m.side > 0 and m.sees and far < 11): return null
	if has("taunt"): var q := owner_of("taunt"); if m.p.distance_to(q.p) < 6: return q.p
	var best := edge(c, 1.6, m.p); var bd := m.p.distance_to(best); var reach: float = 2.0 + m.k.r
	for w: Dictionary in works:
		if w.k == "spike": continue
		var q := edge(w.p, w.w.r, m.p); var l := m.p.distance_to(q); if l < reach and l < bd: bd = l; best = q
	for q: Dictionary in crew: if q.hp > 0: var l := m.p.distance_to(q.p); if l < 2.6 and l < bd: bd = l; best = q.p
	return best
func edge(p: Vector2, r: float, from: Vector2) -> Vector2: return p + (from - p).limit_length(r)
func strike(p: Vector2, dmg: float) -> void:
	dmg *= g.opt.hard
	var best := {}; var bd := 1.0
	for w: Dictionary in works: if w.k != "spike": var l: float = maxf(0, w.p.distance_to(p) - w.w.r); if l < bd: bd = l; best = w
	for q: Dictionary in crew: if q.hp > 0: var l: float = q.p.distance_to(p); if l < bd: bd = l; best = q
	if best.is_empty():
		if c.distance_to(p) < 2.8:
			hp -= dmg; hurt_t = 1; g.fx.sparks(v3(p, 1.2), v3((p - c).normalized(), .3), 8); Sfx.hit("hit_metal", p, 0, .7)
			if hp <= 0 and g.state == "play": hp = 0; for i in 5: g.fx.boom(v3(c + Vector2(randfn(0, 1.4), randfn(0, 1.4)), .5), 4); g.shake(1); g.slowmo = 1.4; g.lost = "The generator is gone"; g.finish(false)
		return
	best.hp -= dmg * (.5 if best.get("lvl", 0) > 1 and best.w.ups[1][0] == "taunt" else 1.0)
	if best.has("w") and best.has("k"):
		g.fx.sparks(v3(p, .7), Vector3.UP * .4, 5); Sfx.hit("hit_metal", p, -5, .8)
		if best.hp <= 0: lose(best); g.items.snd("ruin", p, 0); g.fx.boom_dust(v3(best.p)); g.shake(.25)
	else:
		g.fx.spray(v3(best.p, 1.2), Vector3(0, .3, 0), 10, 3); Sfx.hit("hurt", best.p, -5, 1.1)
		if best.hp <= 0: say(best, "I am down!"); g.fx.splat(best.p.x, best.p.y, .8, false, .7)
func say(q: Dictionary, t: String) -> void: q.line = t; q.line_t = 3.4
## ---------- between waves ----------
func resting() -> bool: return on and rest > 0
func breathe() -> void:
	rest = BREAK; var pay: int = 150 + 50 * g.wave; g.player.cash += pay; g.ui.say("Breathe", 2.6); Sfx.play("roundend", -8)
	second_life = false
	for q: Dictionary in crew: q.hp = 220.0
	if has("drop"): for k: String in ["ammo", "ammo", "nade", "plate"]: g.drop(k, c + Vector2(randf_range(-1, 1), 3.0), 1)
	var q: Dictionary = crew.pick_random(); say(q, "That is $%d for the wave. Spend it." % pay); g.keep_run()
func offer() -> Dictionary:
	if not resting() or building: return {}
	var best := {}; var bd := 2.3
	for q: Dictionary in crew: var l: float = q.p.distance_to(g.player.p); if l < bd: bd = l; best = {who = q, ask = q.w.ask, p = q.p}
	if best.is_empty() and g.player.p.distance_to(c) < 3.4: best = {who = null, ask = "Start the wave", p = c}
	return best
func use() -> bool:
	var o := offer(); if o.is_empty(): return false
	if o.who == null: rest = 0; g.next_wave(); return true
	var q: Dictionary = o.who; var pl: Player = g.player; say(q, q.w.lines.pick_random())
	match q.w.job:
		"shop": Sfx.play("it_ui_ok", -7); g.to_shop()
		"heal": pl.hp = pl.top; pl.armour = maxf(pl.armour, 50); Sfx.play("powerup", -4); g.fx.flash(v3(pl.p, 1), Color(.4, 1, .6), 3, .3)
		"fix":
			hp = FULL; g.items.snd("repair", q.p, -1)
			for w: Dictionary in works: w.hp = w.w.hp; g.fx.sparks(v3(w.p, .6), Vector3.UP * .5, 8)
		_: Sfx.play("it_ui_tick", -10)
	return true
func run(d: float) -> void:
	if not on: return
	clock += d; hurt_t = maxf(0, hurt_t - d * 2); coil_.rotation.y += d * (1.2 + 2 * float(rest <= 0)); var life := hp / FULL
	glow.light_energy = 3.2 * (1.0 if life > .4 else .55 + .45 * absf(sin(clock * 9) * sin(clock * 3.1))); glow.light_color = Color(1, .72, .38).lerp(Color(1, .15, .06), maxf(hurt_t, (1 - life) * .6))
	if life < .5 and randf() < d * 9: g.fx.puff(v3(c + Vector2(randfn(0, .5), randfn(0, .5)), 2.4), .4, Color(.05, .05, .05, .5), 1.8, Vector3(0, 1.4, 0))
	if rest > 0 and g.player.hp > 0:
		var was := rest; rest -= d
		if was > 10 and rest <= 10: g.ui.say("Ten seconds"); Sfx.play("alarm", -14)
		if rest <= 0: rest = 0; g.next_wave()
	chat -= d
	if chat <= 0:
		chat = randf_range(6, 11); var up := crew.filter(func(q: Dictionary) -> bool: return q.hp > 0 and q.line_t <= 0)
		if not up.is_empty(): var q: Dictionary = up.pick_random(); say(q, (q.w.lines if rest > 0 else q.w.fight).pick_random())
	skills(d)
	for w: Dictionary in works:
		if w.k != "spike": continue
		for m: Horde.Mon in g.horde.near(w.p, 2):
			if m.dead or m.y > .5 or maxf(absf(m.p.x - w.p.x), absf(m.p.y - w.p.y)) > 1.0: continue
			m.pin = maxf(m.pin, .03); if (g.horde.tick + m.get_instance_id()) % 12 == 0: g.horde.hurt(m, 14, Vector3(0, .6, 0), v3(m.p, .4)); w.hp -= 2.5
	for w: Dictionary in works.duplicate(): if w.k == "spike" and w.hp <= 0: lose(w); g.items.snd("ruin", w.p, -6)
	for q: Dictionary in crew: person(q, d)
	if ghost and (not building or ghost.get_meta("id") != WORKS[pick].id): ghost.queue_free(); ghost = null
	if building:
		if ghost == null: ghost = model(WORKS[pick].id); ghost.set_meta("id", WORKS[pick].id); add_child(ghost); for m: MeshInstance3D in ghost.find_children("*", "MeshInstance3D", true, false): m.material_override = tint()
		var p := cell(); var a := p - c; ghost.position = v3(p); ghost.rotation.y = 0.0 if absf(a.y) > absf(a.x) else PI / 2; var ok: bool = vacant(p) and g.player.cash >= WORKS[pick].cost; tint().albedo_color = Color(.25, 1, .4, .45) if ok else Color(1, .15, .1, .45)
static var tint_: StandardMaterial3D
static func tint() -> StandardMaterial3D:
	if tint_ == null: tint_ = StandardMaterial3D.new(); tint_.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; tint_.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return tint_
func person(q: Dictionary, d: float) -> void:
	q.line_t -= d; q.since += d; q.cd -= d; var goal: Vector2 = q.home; var tail: bool = q.order == 1 and g.player.hp > 0; var near := .25; var pace := 2.4
	if tail: goal = g.player.p; near = 2.4 + .5 * crew.find(q); pace = 5.0
	if q.w.job == "heal" and has("salts") and rest <= 0:
		for o: Dictionary in crew:
			if o.hp > 0 or o == q: continue
			goal = o.p; near = 1.1; pace = 4.2; tail = false
			if q.p.distance_to(o.p) < 1.4:
				o.up_t += d; if randf() < d * 9: g.fx.sparks(v3(o.p, .5), Vector3.UP * .5, 2, Color(.4, 1, .6))
				if o.up_t > 1.6: o.up_t = 0; o.hp = 130.0; say(o, "I am up. I am up."); g.items.snd("got", o.p, -6)
			break
	if q.p.distance_to(goal) > 3: pace = maxf(pace, 4.6)
	var to: Vector2 = goal - q.p; var look: float = q.yaw; q.moving = 0.0
	if q.hp > 0:
		var foe: Horde.Mon = g.items.close(q.p, 19.0 if q.w.ups[0][0] == "scope" and q.lvl > 0 else 13.0) if q.gun else null; var scare: Horde.Mon = g.items.close(q.p, 3.0) if not q.gun else null
		if foe:
			var u: Vector2 = (foe.p - q.p).normalized(); look = atan2(u.x, u.y)
			if q.cd <= 0 and absf(angle_difference(q.yaw, look)) < .25:
				q.n += 1; q.since = 0.0; q.cd = .16 if q.n % 7 else 1.5; var ids: Array = q.w.ups.slice(0, q.lvl).map(func(x: Array) -> String: return x[0])
				if ids.size() > 0: special(q, foe, u, ids); return
				var a: Vector3 = v3(q.p + u * .95 - Vector2(u.y, -u.x) * .12, 1.3); var b := v3(foe.p, .9 * foe.size); g.fx.tracer(a, b, Color(1, .75, .35)); g.fx.flash(a, Color(1, .7, .3), 2, .05, 6); Sfx.hit("it_carbine", q.p, -13, 1.1, .04); g.horde.hurt(foe, 15 + 2 * g.wave, v3(u, .1), b)
		elif scare: to = q.p - scare.p # non-fighters back off
		elif g.player.p.distance_to(q.p) < 4 and rest > 0: var u: Vector2 = g.player.p - q.p; look = atan2(u.x, u.y)
		if to.length() > near and (not foe or tail and to.length() > near + 2.5):
			q.moving = 1.0; var u := to.normalized()
			if tail and not g.level.sees(q.p, goal): u = (g.level.way(q.p, .4, g.level.nav.small, g.player.p) - q.p).normalized()
			q.p = block(g.level.slide(q.p + u * d * pace, .4), .4); if not foe: look = atan2(u.x, u.y)
	q.yaw = lerp_angle(q.yaw, look, minf(1, d * 8)); q.t = fposmod(q.t + d * (.95 if q.moving > 0 else .3), 1.0)
## What the two guards do once they have been trained.
func special(q: Dictionary, foe: Horde.Mon, u: Vector2, ids: Array) -> void:
	var a: Vector3 = v3(q.p + u * .95 - Vector2(u.y, -u.x) * .12, 1.3); var dmg: float = 15 + 2 * g.wave; q.yaw = atan2(u.x, u.y)
	if "pump" in ids:
		q.cd = .95; Sfx.hit("it_shotgun", q.p, -8, .9, .04); Sfx.hit("shotgun", q.p, -8, .9, .04); g.fx.flash(a, Color(1, .7, .3), 4, .07, 8)
		for i in 6: var v := u.rotated((i - 2.5) * .09); g.fx.tracer(a, a + v3(v) * 6.0, Color(1, .75, .35))
		for m: Horde.Mon in g.horde.near(q.p, 7): var t: Vector2 = m.p - q.p; if not m.dead and t.length() < 6.5 and absf(t.angle_to(u)) < .32 + m.k.r / maxf(t.length(), 1): g.horde.hurt(m, dmg * 2.6 * (1 - t.length() / 11), v3(t.normalized(), .25), v3(m.p, 1)); if m.k.mass < 4: m.push += t.normalized() * 7
		if "frag" in ids and q.n % 5 == 0:
			var far: Horde.Mon = g.items.close(q.p, 14.0); if far and g.horde.near(far.p, 3).size() >= 3 and far.p.distance_to(q.p) > 3.5: g.lob(q.p + u * .5, far.p, 3.6, 160, true); say(q, "Pineapple!")
	else:
		q.cd = .85; var b := v3(foe.p, .9 * foe.size); Sfx.hit("it_carbine", q.p, -7, .62, .04); g.fx.flash(a, Color(1, .8, .5), 4, .06, 8); g.fx.tracer(a, b, Color(1, .5, .15) if "fire" in ids else Color(1, .95, .8), .05)
		if "fire" in ids: foe.burn = 3.0; foe.scald = maxf(foe.scald, 22)
		g.horde.hurt(foe, dmg * 4.5, v3(u, .1), b)
		if "cripple" in ids and not foe.dead and foe.kind not in ["nest", "matriarch"] and foe.state in ["walk", "atk"] and foe.y <= 0 and randf() < .4: foe.tried = true; foe.state = "reel"; foe.t = 0; foe.burn = 0; g.horde.note("kneecap")
## The generator turns to glass only while you are hidden behind it.
var ghostly := 0.0
func peek(eye: Vector3, d: float) -> void:
	if not on or core == null: return
	var to: Vector2 = Vector2(eye.x, eye.z) - g.player.p; var u: Vector2 = to.normalized(); var t: float = (c - g.player.p).dot(u); var hidden: bool = t > 0 and t < 3.6 and absf((c - g.player.p).cross(u)) < 1.3
	ghostly = move_toward(ghostly, .65 if hidden else 0.0, d * 4)
	for n: GeometryInstance3D in core.find_children("*", "GeometryInstance3D", true, false): n.transparency = ghostly
func render(lib: Lib) -> void:
	if not on: return
	for q: Dictionary in crew:
		var x := Transform3D(Basis(Vector3.UP, q.yaw), v3(q.p)); var f := int(Lib.frame("die", .99) if q.hp <= 0 else Lib.frame("walk" if q.moving > 0 else "idle", q.t)); var hurt := clampf(1 - q.hp / 220.0, 0, 1) * .6; lib.put(q.kind, true, x, f, 0, 0, 0, hurt, 0); lib.put(q.kind, false, x, f, 0)
		for b: Node3D in q.kit.get_children(): b.transform = x * Suit.bone(q.pose, Suit.which(b, q.kind.names), f)
		if absf(hurt - q.gore) > .02: q.gore = hurt; for m: MeshInstance3D in q.plates: m.set_instance_shader_parameter("gore", hurt)
		if q.gun: q.gun.visible = q.hp > 0; q.gun.transform = x * Transform3D(Basis.from_euler(Vector3(-.12 * exp(-q.since * 16), 0, 0)), Vector3(-.125, 1.22, .2 - .05 * exp(-q.since * 16))) * Transform3D(Basis.from_scale(q.gun.get_meta("s")), Vector3())
