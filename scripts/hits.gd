class_name Hits
## What the screen tells you about a fight: that you hit, how hard, and what is coming from outside the picture. And what you would have heard.
var g: Node
var tick := 0.0 # the mark on the crosshair, from 1 to 0
var fell := false # that last one went down
var sums := {} # monster -> {at, n, t, dead}
const MOST := 40
const RINGS := 12
const SAYS := {roar = "Something big roars", alarm = "Alarm", boom = "Explosion", screech = "A screech", spit = "Something spits", crush = "A heavy blow", round = "Another wave is coming", roundend = "The wave is over",
	it_boss_maw = "The Gatekeeper bellows", it_boss_forkman = "Overtime bellows", it_boss_drain = "The Drain gurgles", it_boss_stoker = "Meltdown roars", it_boss_voice = "The Understudy calls", it_boss_matriarch = "The Matriarch screams", it_boss_crush = "The Crush moans", it_boss_landlord = "The Landlord speaks", it_boss_firstborn = "The Firstborn cries",
	it_reel = "One of them staggers", it_tannoy = "A call for staff", it_lurk = "Something in the dark", it_grin = "Laughter", it_tangle = "Cables drag along the floor", it_moth = "Wings", it_porter = "A porter mutters", it_bather = "Wet footsteps", it_guest = "A guest moans", it_knock = "Knocking", it_lights_out = "The lights go out", it_lights_on = "The lights come on",
	it_horn = "A horn", it_bell = "A bell", it_vent = "Steam hisses", it_static = "Static", it_inhale = "It breathes in", it_thunder = "Thunder", it_skid = "Tyres screech", it_ruin = "Something falls down", it_splash = "A splash", it_closing = "The store is closing", it_party_on = "Party music", it_heart = "A heartbeat"}
var lines: Array = [] # [words, where (INF: nowhere in particular), seconds left]
func struck(m: Horde.Mon, dmg: float, how: String) -> void:
	if m.ally or dmg <= 0: return
	var dead: bool = m.hp <= 0
	if how in ["blast", "slam", "fist", "glory"] or g.chase.on or g.player.st().since < 1.0: tick = 1.0; fell = dead or fell and tick > .5
	if not g.opt.numbers: return
	var id := m.get_instance_id()
	if not sums.has(id):
		if sums.size() >= MOST: sums.erase(sums.keys()[0])
		sums[id] = {n = 0.0, t = 0.0, at = Vector3(), dead = false, side = randf_range(-14, 14)}
	var q: Dictionary = sums[id]; q.n += dmg; q.t = 0.0; q.dead = dead; q.at = Vector3(m.p.x, m.y + (m.lib.meta.h as float) * m.size + .25, m.p.y)
func clear() -> void: tick = 0; fell = false; sums.clear(); lines.clear()
func run(d: float) -> void:
	tick = maxf(0, tick - d * 5.5)
	if tick <= 0: fell = false
	for id: int in sums.keys():
		sums[id].t += d
		if sums[id].t > .8: sums.erase(id)
	for q: Array in lines: q[2] -= d
	lines = lines.filter(func(q: Array) -> bool: return q[2] > 0)
func hear(k: String, at := Vector2.INF) -> void:
	if not g.opt.captions or g.state != "play" or not SAYS.has(k): return
	for q: Array in lines:
		if q[0] == SAYS[k]:
			if at != Vector2.INF: q[1] = at
			return
	lines.append([SAYS[k], at, 2.6]); if lines.size() > 4: lines.pop_front()
## Which way that is on the screen, whatever the view.
func toward(at: Vector2) -> Vector2:
	var v: Vector2 = at - g.player.p; if v.length() < .5: return Vector2()
	v = v.normalized()
	if g.seen() == 0: return Vector2(v.dot(g.across()), v.dot(g.closer())).normalized()
	var f: Vector2 = g.ahead(); return Vector2(v.dot(Vector2(-f.y, f.x)), -v.dot(f))
func cross(c: Control) -> void:
	if tick <= 0 or not g.opt.hits: return
	var col := Hues.of("foe") if fell else Color.WHITE; col.a = clampf(tick * 1.6, 0, 1); var r := 11.0 + 7.0 * (1 - tick) + (4.0 if fell else 0.0); var l := 13.0 if fell else 9.0
	for i in 4: var u := Vector2.RIGHT.rotated(PI / 4 + i * PI / 2); c.draw_line(u * r, u * (r + l), Color(0, 0, 0, col.a * .7), 6.5 if fell else 5.0, true); c.draw_line(u * r, u * (r + l), col, 3.5 if fell else 2.4, true)
func draw(ui: Ui) -> void:
	var M: Control = ui.marks
	if Hues.mode > 0: for u: Array in g.horde.puddles: loop(ui, u[0], u[1])
	for q: Dictionary in sums.values():
		var o: Vector2 = ui.spot_of(q.at); if o.x < -900: continue
		var s := clampi(int(17 + 5 * log(maxf(1, q.n)) / log(10)) + (4 if q.dead else 0), 17, 38); var pop := 1.0 + .35 * clampf(1 - q.t * 9, 0, 1); var c := Ui.GOLD if q.dead else Ui.BONE; c.a = clampf((.8 - q.t) * 3, 0, 1); o += Vector2(q.side - 60, -q.t * 34)
		M.draw_string_outline(ui.big, o, str(maxi(1, roundi(q.n))), 1, 120, int(s * pop), 6, Color(0, 0, 0, c.a * .85)); M.draw_string(ui.big, o, str(maxi(1, roundi(q.n))), 1, 120, int(s * pop), c)
	if g.opt.arrows and not g.chase.on: arrows(M, ui)
	captions(M, ui)
## A dashed edge round something burning on the floor, for whoever cannot see it against the blood.
func loop(ui: Ui, p: Vector2, r: float) -> void:
	if p.distance_to(g.player.p) > 18: return
	for i in 14:
		var a := ui.spot_of(Vector3(p.x + cos(i * TAU / 14) * r, .05, p.y + sin(i * TAU / 14) * r)); var b := ui.spot_of(Vector3(p.x + cos((i + .6) * TAU / 14) * r, .05, p.y + sin((i + .6) * TAU / 14) * r))
		if a.x > -900 and b.x > -900: ui.marks.draw_line(a, b, Color(0, 0, 0, .7), 6, true); ui.marks.draw_line(a, b, Hues.of("acid"), 3, true)
var shown := 0 # how many arrows there were just now
func arrows(M: Control, ui: Ui) -> void:
	var S := M.size; var box := Rect2(Vector2(), S).grow(-24); var far: float = 17.0 * maxf(1.0, g.reach()); var ways := []; ways.resize(RINGS); shown = 0
	for m: Horde.Mon in g.horde.mons:
		if m.dead or m.ally or m.nap > 0 or m.kind in ["part", "nest"] or m.y < -3 or m.sunk() or not m.via.is_empty() or m.state in ["held", "reel"]: continue
		var l: float = m.p.distance_to(g.player.p); if l > (far if m != g.boss else 60.0): continue
		var u := toward(m.p); if u == Vector2(): continue
		if g.seen() == 0:
			if box.has_point(ui.spot_of(Vector3(m.p.x, 1, m.p.y))): continue
		elif -u.y > 0 and box.has_point(ui.spot_of(Vector3(m.p.x, 1, m.p.y))): continue # he can see it
		var i := posmod(roundi(u.angle() / TAU * RINGS), RINGS)
		if ways[i] == null: ways[i] = [l, 0, u, false]
		ways[i][1] += 1; ways[i][3] = ways[i][3] or m == g.boss
		if l < ways[i][0]: ways[i][0] = l; ways[i][2] = u
	for w: Variant in ways:
		if w == null: continue
		shown += 1; var u: Vector2 = w[2]; var o: Vector2 = S / 2 + u * (Vector2(S.x / 2 - 120, S.y / 2 - 125) if g.seen() == 0 else Vector2(210, 210)); var k := clampf(1.4 - w[0] / far, .7, 1.0); var s: float = (19.0 + minf(11, w[1] * 2.0)) * (1.5 if w[3] else 1.0); var c := Hues.of("foe"); c.a = k; var side := u.orthogonal()
		var shape := func(e: float) -> PackedVector2Array: return PackedVector2Array([o + u * (s + e), o - u * (s * .7 + e * .7) + side * (s * .85 + e), o - u * s * .25, o - u * (s * .7 + e * .7) - side * (s * .85 + e)])
		M.draw_colored_polygon(shape.call(6.5), Color(0, 0, 0, k * .6)); M.draw_colored_polygon(shape.call(3.5), Color(Ui.BONE, k)); M.draw_colored_polygon(shape.call(0.0), c)
func captions(M: Control, ui: Ui) -> void:
	for i in lines.size():
		var q: Array = lines[-1 - i]; var a := clampf(q[2] * 2, 0, 1); var t: String = q[0]; var w := ui.body.get_string_size(t, 0, -1, 21).x + 58; var r := Rect2(M.size.x - 28 - w, M.size.y - 212 - i * 38, w, 33); M.draw_rect(r, Color(Ui.INK, .85 * a)); M.draw_string(ui.body, r.position + Vector2(14, 24), t, 0, -1, 21, Color(Ui.BONE, a))
		var c := r.position + Vector2(w - 22, 16.5); var u := toward(q[1]) if q[1] != Vector2.INF else Vector2()
		if u == Vector2(): M.draw_circle(c, 4, Color(Ui.GOLD, a))
		else: M.draw_colored_polygon(PackedVector2Array([c + u * 10, c - u * 7 + u.orthogonal() * 7, c - u * 7 - u.orthogonal() * 7]), Color(Ui.GOLD, a))
