class_name Trip extends Node3D
## The Backrooms campaign: eight places in a row, each with its own rule, its own resident and its own way out.
const ORDER := [6, 10, 11, 12, 13, 14, 15, 16]
const OWN := ["tangle", "moth", "bather", "porter", "guest", "crush", "landlord"]
## thing: what you are after. time: how long you have to stand there. many: how full the place is kept.
const STOPS := {
	10: {thing = "battery", need = 4, time = 0.0, many = 5, goal = "Find car batteries: %d of %d", got = "Battery %d of %d", open = "The lift has power. Go", hint = "Shoot a car. They cannot resist an alarm", lost = "You are part of it now", stuff = ["cone", "pallet", "pallet", "barrel"]},
	11: {thing = "valve", need = 5, time = 1.7, many = 9, goal = "Turn the valves: %d of %d", got = "Valve %d of %d", open = "The pressure is off. Go", hint = "They come to the light of your gun", lost = "They only wanted the light", stuff = ["barrel", "crate", "barrel", "cabinet"]},
	12: {thing = "plug", need = 4, time = 1.2, many = 7, goal = "Pull the plugs: %d of %d", got = "Plug %d of %d", open = "It is dry. Go", hint = "Stay out of the water", lost = "No running by the pool", stuff = ["lounger", "lounger", "float"]},
	13: {thing = "key", need = 5, time = 0.0, many = 4, goal = "Find room keys: %d of %d", got = "Key %d of %d", open = "You may check out. Go", hint = "They will take your money", lost = "You never checked out", stuff = ["suitcase", "trolley", "armchair", "plant"]},
	14: {thing = "cake", need = 5, time = .9, many = 11, goal = "Blow out the candles: %d of %d", got = "Cake %d of %d", open = "The party is over. Go", hint = "When the music stops, run", lost = "So glad you could stay", stuff = ["feast", "gift", "feast", "chair"]},
	15: {many = 0, open = "It does not fit through. Go", hint = "Run", lost = "You did not run", need = 0},
	16: {many = 0, open = "There is a door behind the wallpaper", hint = "Nobody has ever left", lost = "Rent is due", need = 0}}
var g: Node
var hold := 0.0 # how far along the thing in your hands is
var at: Array = []
var bell := 0.0
var alarms: Array = [] # [car, seconds, next blink]
var knock := {}
var told := 0
var crush: Horde.Mon
var long := 0.0
static func after(i: int) -> int: return ORDER[mini(maxi(0, ORDER.find(i)) + 1, ORDER.size() - 1)]
func v3(p: Vector2, y := 0.0) -> Vector3: return Vector3(p.x, y, p.y)
func here() -> bool: return STOPS.has(g.idx) and g.level != null
func clear() -> void:
	for a: Array in alarms: if is_instance_valid(a[3]): a[3].queue_free()
	alarms.clear(); knock = {}; hold = 0; at = []; bell = 3.0; told = 0; crush = null
## ---------- setting out ----------
func furnish() -> void:
	clear(); var s: Dictionary = STOPS[g.idx]; g.need = s.need; g.night = false; g.shift = 24.0; for i in g.level.seen.size(): if i == 0 or g.idx > 14: g.level.seen[i] = true
	if g.idx == 15: corridor(); return
	if g.idx == 16: for k in 9: g.prop(["cabinet", "chair", "crate", "telly"][k % 4], g.level.spot(0, 2), 45); return
	var o := range(1, 9); o.shuffle()
	for k in g.need:
		var p: Vector2 = g.level.spot(o[k], 1.2)
		if g.idx == 12:
			for q in 90:
				if g.level.pool(p): break
				p = g.level.spot(o[k] if q < 60 else randi_range(1, 8), .9)
		var n := Yard.make(s.thing); add_child(n); n.position = v3(p, -Rooms.DEEP if g.level.pool(p) else 0.0); g.finds.append([p, n])
		var l := OmniLight3D.new(); l.light_color = {10: Color(1, .75, .2), 11: Color(1, .3, .1), 12: Color(1, .7, .25), 13: Color(1, .75, .3), 14: Color(1, .55, .2)}[g.idx]; l.omni_range = 4.5; l.light_energy = 2.6; l.position.y = 1.4; n.add_child(l)
	for r in 9:
		for k in 3: var w: String = s.stuff.pick_random(); g.prop(w, g.level.spot(r, 1.0), 25 if w == "barrel" else 40)
		if r % 2: g.prop("crate", g.level.spot(r, 1.0), 45)
	for k in 2 + s.many / 2: g.stray(g.brood())
func corridor() -> void:
	var L: Level = g.level; long = 0.0; for i in L.path.size() - 1: long += L.path[i].distance_to(L.path[i + 1])
	var s := 34.0
	while s < long - 14:
		var p := point(s); var u := (point(s + .5) - point(s - .5)).normalized(); var side := Vector2(-u.y, u.x); var turn := (point(s + 5) - point(s - 5)).normalized().dot(u) < .99
		if not turn:
			if randf() < .5:
				var hole := randi() % 4 # sometimes one of them has already been broken
				for k in 3: if k != hole: put("boards", p + side * (k - 1) * 2.0, 60, .95, atan2(u.x, u.y))
			else: put("gurney", p + side * [-1.6, 0.0, 1.6].pick_random(), 50, .6, atan2(u.x, u.y) + randfn(0, .5)); if randf() < .5: put("gurney", p + u * 5 + side * [-1.6, 1.6].pick_random(), 50, .6, randf() * TAU)
		s += randf_range(13, 21)
	for q: Vector2 in L.nooks: for k in 5: g.drop("cash", q, 45)
	for q: Vector2 in L.nooks: if randf() < .6: g.drop(["ammo", "med", "ammo", "nade"].pick_random(), q, 30)
	crush = g.bosses.call_up("crush", L.path[0]); crush.b.s = 0.0; crush.yaw = PI / 2
func put(kind: String, p: Vector2, hp: float, r: float, yaw: float) -> void:
	var n: int = g.props.size(); g.prop(kind, p, hp); if g.props.size() > n: g.props[-1][4] = r; g.props[-1][3].rotation.y = yaw
## A place on the way down the corridor, and how far along somebody is.
func point(s: float) -> Vector2:
	var P: Array[Vector2] = g.level.path; s = maxf(0, s)
	for i in P.size() - 1:
		var l := P[i].distance_to(P[i + 1])
		if s <= l: return P[i].lerp(P[i + 1], s / l)
		s -= l
	return P[-1]
func along(p: Vector2) -> float:
	var P: Array[Vector2] = g.level.path; var s := 0.0; var best := 0.0; var bd := 1e9
	for i in P.size() - 1:
		var u := P[i + 1] - P[i]; var l := u.length(); u /= l; var t := clampf((p - P[i]).dot(u), 0, l); var d := p.distance_to(P[i] + u * t); if d < bd: bd = d; best = s + t
		s += l
	return best
func goal() -> String:
	if g.exit_open: return "Get to the lift" if g.idx != 16 else "Leave"
	if g.idx == 15: return "Run: %d m" % maxi(0, int(long + 6 - along(g.player.p)))
	if g.idx == 16: return "Evict the Landlord" if g.boss else "Somebody is coming"
	return STOPS[g.idx].goal % [g.found, g.need]
## ---------- every frame ----------
func run(d: float) -> void:
	var s: Dictionary = STOPS[g.idx]; var pl: Player = g.player; var L: Level = g.level
	if told == 0 and g.clock > 3.2: told = 1; if g.idx != 15: g.ui.say(s.hint, 3.2)
	if s.many > 0 and g.horde.mons.size() < s.many + g.deep / 2 and randf() < d * .3: g.stray(g.brood())
	pick(d, s, pl); bell -= d
	match g.idx:
		10: park(d, pl, L)
		11: # steam comes up where you are going, less of it for every valve
			if bell < 0 and not g.exit_open:
				bell = randf_range(1.6, 3.0) + g.found * .9; var p: Vector2 = pl.p + pl.v * .5 + Vector2(randfn(0, 1.6), randfn(0, 1.6)); if g.level.roomy(p, .4) and p.distance_to(L.start) > 7: g.bosses.ring(p, 1.35, 1.15, 13, "steam"); Sfx.hit("spit", p, -9, .5)
			for m: Horde.Mon in g.horde.mons: # nothing is brighter than a fire
				if m.kind != "moth" or m.dead: continue
				for f: Array in g.items.pools: var u: Vector2 = f[0] - m.p; if u.length() < 7: m.push += u.normalized() * d * 34; if u.length() < 1.1: m.burn = maxf(m.burn, 1.0)
		12: water(d, pl, L)
		13: hotel(d, pl, L)
		14:
			g.shift -= d; var was: bool = g.night
			if g.shift <= 0: g.night = not g.night; g.shift = 6.5 + g.deep * .3 if g.night else randf_range(13, 20)
			if g.night != was: g.items.snd("needle" if g.night else "party_on", pl.p, 0); g.ui.say("Run" if g.night else "Dance", 1.2); if g.night: g.shake(.25); g.horde.note("music stops")
			L.power = move_toward(L.power, .3 if g.night else 1.0, d * 3); for m: Horde.Mon in g.horde.mons: if m.kind == "guest": m.mad = g.night or m.used
		15: chased(pl, L)
		16: if g.boss == null and not g.bosses.done and g.clock > 2.4: g.bosses.call_up("landlord", L.goal)
	g.mood(); g.sfx.amb = (0.0 if g.idx == 14 and g.night else 1.0) if not g.exit_open or g.idx != 14 else 0.0
func pick(d: float, s: Dictionary, pl: Player) -> void:
	var near: Array = []
	for a: Array in g.finds:
		if g.idx not in [11, 12, 14]: a[1].rotation.y += d; a[1].position.y = .12 * sin(g.clock * 2.4 + a[0].x)
		if a[0].distance_to(pl.p) < 1.5: near = a
	if near.is_empty() or near != at: at = near; hold = 0.0; if near.is_empty(): return
	hold += d
	if g.idx == 11: near[1].get_node("Wheel").rotation.y -= d * 5; if int(hold * 3) != int((hold - d) * 3): g.items.snd("valve", near[0], -5, 1, .1)
	if g.idx == 12: near[1].position.y += d * .25
	if hold < s.time: return
	for k in 6: g.drop("cash", near[0], 60 + 9 * g.deep)
	g.finds.erase(near); near[1].queue_free(); at = []; hold = 0; g.found += 1; g.items.snd("got", pl.p, -3); g.level.built(g.found / float(g.need)); g.ui.say(s.got % [g.found, g.need], 1.8)
	match g.idx:
		11: g.items.snd("vent", near[0], -2); for k in 26: g.fx.puff(v3(near[0] + Vector2(randfn(0, .6), randfn(0, .6)), .8), .5, Color(.8, .8, .78, .4), 1.1, Vector3(randfn(0, 1), randf_range(2, 5), randfn(0, 1)))
		12: g.items.snd("gurgle", pl.p, 0); g.level.ripple(near[0], 2.0)
		14: # surprise
			g.items.snd("blow", near[0], 0); for k in 70: g.fx.throw_bit(g.fx.meat, v3(near[0], 1.2), Vector3(randfn(0, 3), randf_range(3, 8), randfn(0, 3)), randf_range(.03, .06), Color.from_hsv(randf(), .8, .9), 0)
	for k in 2 + g.deep / 2: g.later(.5 + k * .35, g.brood())
	if g.finds.is_empty(): g.open_exit()
func park(d: float, pl: Player, L: Level) -> void:
	if pl.firing: # did that hit a car?
		var w := L.ray(pl.p, pl.aim, 22)
		if not w.is_empty():
			var q := pl.p + pl.aim * ((w[0] as float) + .1); var c := Vector2i(floori(q.x / 2), floori(q.y / 2)); if L.what[c.x + c.y * Rooms.N] == 8: for a: Array in L.cars: if c in a[0]: alarm(a)
	for a: Array in alarms.duplicate():
		a[1] -= d; a[3].light_energy = 7.0 * float(fmod(a[1], .5) > .25)
		if a[1] <= 0: alarms.erase(a); a[3].queue_free()
func alarm(c: Array) -> void:
	if alarms.any(func(a: Array) -> bool: return a[0] == c): return
	var l := OmniLight3D.new(); l.light_color = Color(1, .5, .05); l.omni_range = 9; l.position = v3(c[1], 1.7); add_child(l); alarms.append([c, 7.0, 0.0, l]); g.items.lures.append([c[1], 30.0, g.items.now + 7.0]); g.items.snd("car", c[1], 2); g.horde.note("alarm")
func water(d: float, pl: Player, L: Level) -> void:
	L.full = move_toward(L.full, 1.0 - g.found / float(maxi(1, g.need)), d * .12)
	if L.wade(pl.p) and pl.v.length() > 1 and int(g.clock * 3.4) != int((g.clock - d) * 3.4): L.ripple(pl.p, .7); g.items.snd("splash", pl.p, -13, 1.3); g.fx.spray(v3(pl.p, -.1), Vector3.UP * .5, 0, 1)
	for m: Horde.Mon in g.horde.mons:
		if m.dead: continue
		if m.kind == "bather":
			var far := m.p.distance_to(pl.p); var hide := L.wade(m.p) and L.full > .4 and m.state == "walk" and m.y <= 0 and far > (3.3 if m.dive > 0 else 5.0) and m.burn <= 0
			if hide != (m.dive > 0): L.ripple(m.p, 1.3); splash(m.p, 10 if hide else 26); g.items.snd("splash", m.p, -4 if hide else 0)
			m.dive = 1.25 if hide else 0.0
		if L.wade(m.p) and m.v.length() > .6 and randf() < d * 1.6: L.ripple(m.p, .55)
func splash(p: Vector2, n: int) -> void: for k in n: g.fx.spawn(g.fx.mix, v3(p + Vector2(randfn(0, .3), randfn(0, .3)), -.1), Vector3(randfn(0, 1.5), randf_range(1.5, 5), randfn(0, 1.5)), randf_range(.03, .09), .7, Color(.75, .92, .92, .7), 0, .02, 10)
func hotel(d: float, pl: Player, L: Level) -> void:
	if knock.is_empty():
		if bell < 0 and g.horde.mons.size() < STOPS[13].many + 2 + g.deep / 2:
			bell = randf_range(7, 12); var some := L.doors.filter(func(q: Array) -> bool: var f: float = (q[0] as Vector2).distance_to(pl.p); return f > 5 and f < 14 and L.sees(q[0] + q[1] * .8, pl.p)); if not some.is_empty(): knock = {door = some.pick_random(), t = 0.0}; g.items.snd("knock", knock.door[0], 2)
	else:
		knock.t += d
		if knock.t > 1.5: var q: Array = knock.door; knock = {}; var m: Horde.Mon = g.horde.add("porter", q[0] + q[1] * .85, false); m.state = "unfold"; m.t = 0.0; m.yaw = atan2(q[1].x, q[1].y); g.items.snd("porter", m.p, 0); g.horde.note("room service"); for k in 5: g.fx.puff(v3(q[0] + q[1] * .4, .3 + k * .3), .4, Color(.12, .09, .08, .5), .8)
	for m: Horde.Mon in g.horde.mons.duplicate(): # gone with your money
		if m.kind == "porter" and m.bag > 0 and not m.dead:
			m.out_t += d; if randf() < d * 5: g.fx.sparks(v3(m.p, 1.5), Vector3.UP * .3, 1, Color(1, .8, .2), 1.5)
			if m.out_t > 9 and m.p.distance_to(pl.p) > 13: m.dead = true; g.ui.say("A porter got away with $%d" % m.bag, 2.4); g.horde.note("got away")
func chased(pl: Player, L: Level) -> void:
	if crush == null or crush.dead or g.exit_open: return
	if pl.p.y > 72.6 and pl.p.x < 36: # through the door it cannot follow
		L.shut([Vector2i(3, 35)]); crush.p = Vector2(7, 66.6); g.shake(1); Sfx.play("crush", 5, .5); g.boss = crush; crush.b.act = "think"; crush.hp = 1; crush.b.over = true; g.horde.hurt(crush, 9999, Vector3(0, 0, -1), v3(crush.p, 1.3), "slam"); g.open_exit()
## ---------- how they think ----------
func think(m: Horde.Mon, to: Vector2, far: float, pl: Player, d: float) -> void:
	var u := to / maxf(far, .01); var round_ := Vector2(-u.y, u.x) * m.side; var L: Level = g.level
	match m.kind:
		"tangle": # picks a line and rolls. It cannot steer, and it does not brake
			if m.rush > 0:
				m.dash = m.dash.slerp(u, minf(1, d * .8)) if m.dash.dot(u) > .3 else m.dash; m.go = m.dash; m.gait = 1.75
				if far < 1.7 and m.cd <= 0: m.cd = 1.4; pl.hurt(m.k.dmg * 1.15, m.p); pl.push += m.dash.rotated(.5 * m.side) * 13; g.shake(.5); Sfx.hit("crush", m.p, 0, .8); g.horde.note("rolled over")
				var q := m.p + m.dash * 1.2; if L.slide(q, .85).distance_to(q) > .45 and m.v.dot(m.dash) > 4: m.state = "stun"; m.t = 0; m.rush = 0; g.horde.note("stun"); g.shake(.35); Sfx.hit("crush", m.p, 2, .7); g.fx.boom_dust(v3(m.p + m.dash, .6)); g.fx.spray(v3(m.p, 1), v3(-m.dash, .5), 30, 5, false, .5, .06)
				if m.rush <= .05 and m.state == "walk": m.rest = 1.2
			elif m.rest <= 0 and far > 3 and far < 15 and m.clear: m.rush = 2.4; m.dash = (to + pl.v * .35).normalized(); g.horde.note("rolls"); Sfx.hit("it_tangle", m.p, 0, 1.2)
			else: m.gait = .6
		"moth": # keeps to the dark and circles. Fire a gun and you are the brightest thing in the room
			if g.noise > 0 or m.rush > 0:
				if m.rush <= 0: m.rush = 1.5; g.horde.note("to the light")
				m.gait = 1.25; m.go = u.rotated(sin(m.t * 5 + m.hue * 30) * .5)
			elif m.rest > 0: m.go = (-u + round_ * .6).normalized(); m.stare = true
			else: m.mind += d; m.stare = true; m.gait = .62; m.go = (round_ + u * clampf((far - 5.5) * .5, -1, 1)).normalized().rotated(sin(m.t * 3 + m.hue * 20) * .5); if m.mind > 5.0: m.mind = randf(); m.rush = 1.4
		"bather": # under the water it is quick and you cannot see it. On the tiles it is neither
			var in_ := L.wade(m.p)
			if m.rest > 0 and not in_: m.go = -u; m.stare = true; m.gait = .7
			elif in_:
				m.gait = 1.75; if far < 5.0 and far > 2.0 and m.rest <= 0 and m.cd <= 0: m.state = "leap"; m.t = 0; m.dash = u * (far + .3) / .62; m.vy = 5; m.y = .01; m.struck = false; m.rest = 2.5; m.cd = 1.2; L.ripple(m.p, 2.0); splash(m.p, 34); g.items.snd("splash", m.p, 3, .8); g.horde.note("breaches")
			else: m.gait = .8
		"porter": # all it wants is what you are carrying
			if m.bag > 0:
				var away := -u.rotated(m.side * .4); m.go = away if L.lane(m.p, m.p + away * 2, .5) else round_; m.gait = 1.35; m.cd = 1
				if not L.lane(m.p, m.p + m.go * 1.5, .5): m.side = -m.side
				if far < 2.0 and m.out_t > 4: m.cd = 0
			else: m.gait = 1.15 if far > 5 else .9
		"guest": # polite while the music plays
			m.gait = 2.35 if m.mad else .8; if m.mad: m.go = u.rotated(sin(m.hue * 31 + m.t) * .25)
			else: m.stare = true; if far > 2.5: m.go = u.rotated(sin(g.clock * 1.7 + m.hue * 20) * .9)
## Something of theirs came off. True when that was all there was to say about it.
func maim(m: Horde.Mon, n: String, dir: Vector3) -> bool:
	if m.kind == "tangle" and n != "head": g.horde.note("one less in the tangle"); return true
	if m.kind == "moth" and n not in ["head", "jaw"]: if n[0] in "wv": g.horde.note("grounded"); g.horde.kill(m, 1, dir * .4, "beam")
	if m.kind == "moth": return n != "head"
	if m.kind == "guest" and n == "bal": m.used = true; m.mad = true; g.items.snd("pop", m.p, 2); g.horde.note("popped"); return true
	if m.kind == "porter" and n == "tail": g.horde.note("dropped the bags"); pay_back(m); return true
	return false
func struck(m: Horde.Mon, to: Vector2) -> void:
	if m.kind == "porter" and m.bag == 0 and g.player.cash > 0: m.bag = mini(g.player.cash, 60 + int(g.player.cash * .08)); g.player.cash -= m.bag; m.out_t = 0.0; g.ui.say("It took $%d" % m.bag, 1.6); g.horde.note("took the bags"); g.items.snd("magpie_coin", m.p, 0)
	if m.kind == "bather":
		m.rest = 1.6; for k in 8: var u := Vector2.from_angle(k * TAU / 8); if g.level.wade(g.player.p + u * 2.4): g.player.push += u * 9; g.horde.note("dragged in"); break
	if m.kind == "moth": m.rest = 1.6; m.rush = 0
func pay_back(m: Horde.Mon) -> void:
	if m.bag > 0: for k in 6: g.drop("cash", m.p, ceili(m.bag / 6.0))
	m.bag = 0
const TALK := {guest = ["So glad you came", "Have some cake", "You are just in time", "Stay for the games"], porter = ["May I take that?", "This way, please", "No luggage?", "Your room is ready"]}
func draw(ui: Ui) -> void:
	if not here(): return
	if not at.is_empty() and STOPS[g.idx].time > 0: var o: Vector2 = ui.spot_of(v3(at[0], 1.5)); ui.marks.draw_circle(o, 21, Color(0, 0, 0, .6)); ui.marks.draw_arc(o, 17, -PI / 2, -PI / 2 + TAU * clampf(hold / STOPS[g.idx].time, 0, 1), 30, Color(1, .75, .25), 5, true)
	for m: Horde.Mon in g.horde.mons: if TALK.has(m.kind) and not m.mad and m.bag == 0 and not m.dead and m.state == "walk" and m.p.distance_to(g.player.p) < 5: ui.bubble(v3(m.p, (m.lib.meta.h as float) * m.size + .5), TALK[m.kind][m.get_instance_id() % 4])
