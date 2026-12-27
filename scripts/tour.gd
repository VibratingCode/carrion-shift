class_name Tour
## Walks through the Backrooms campaign, tries every level's rule and photographs it.
static func go(g: Node, what: String) -> void:
	g.bot = false
	match what:
		"tour_run": await run(g)
		"tour_caught": await caught(g)
		"tour_boss": await landlord(g)
		"tour_order": await order(g)
		"tour_maps": await maps(g)
		"tour_zoo": await zoo(g)
		_: await stop(g, int(what.substr(5)))
## Waits in the game's own time: a busy computer runs it slower, and a test should not care.
static func wait(g: Node, t: float) -> void:
	var c: float = g.clock + t; var T0 := Time.get_ticks_msec()
	while g.clock < c and g.state == "play" and Time.get_ticks_msec() - T0 < 1000 * maxf(3, t * 6): await g.get_tree().process_frame
	if g.state != "play": await g.wait(minf(t, .6))
static func enter(g: Node, i: int) -> void: g.fresh(); g.mode = "back"; g.surv = false; g.loop = 0; g.deep = Trip.ORDER.find(i) + 1; g.god = true; g.enter(i); g.player.give("carbine", 900); g.player.select(8)
static func only(g: Node, kind: String, p: Vector2) -> Horde.Mon:
	g.horde.clear(); g.queue.clear(); g.horde.stats.clear(); var m: Horde.Mon = g.horde.add(kind, p, false); m.yaw = atan2(g.player.p.x - p.x, g.player.p.y - p.y); return m
static func hold(g: Node, t: float) -> void: # nobody else walks in
	var c := 0.0
	c = g.clock
	while g.clock < c + t: await g.get_tree().process_frame; g.queue.clear(); if g.horde.mons.size() > 1: g.horde.mons.resize(1)
static func near_wall(g: Node, p: Vector2, r: float) -> Vector2: return g.level.slide(p, r)
static func stop(g: Node, i: int) -> void:
	enter(g, i); await wait(g, 1.2); var L: Level = g.level; g.tell("things to find", g.finds.size() == g.need and g.need >= 4, "%d" % g.finds.size()); g.tell("only its own kind lives here", not g.horde.mons.is_empty() and g.horde.mons.all(func(m: Horde.Mon) -> bool: return m.kind == g.BROOD[i][0]), "%d here" % g.horde.mons.size()); await g.snap("t%d_a" % i)
	for q in [4, 2]: g.player.p = L.slide(L.spot(q, 1.0), .5); L.seen[q] = true; g.focus = Vector3(g.player.p.x, 0, g.player.p.y); await wait(g, .9); await g.snap("t%d_r%d" % [i, q]); g.horde.clear(); g.queue.clear()
	for v in [1, 2]:
		g.opt.view = v; g.look = Vector2(.6, -.04); var far := 0.0
		for a in 16: var w: Array = L.ray(g.player.p, Vector2(sin(a * TAU / 16), cos(a * TAU / 16)), 40); var f: float = w[0] if not w.is_empty() else 40.0; if f > far: far = f; g.look.x = a * TAU / 16
		await wait(g, .7); await g.snap("t%d_v%d" % [i, v])
	g.opt.view = 0; await wait(g, .2); g.report("t%d" % i)
	var c := L.slide(L.centre(0), .6); g.player.p = c; g.player.target = c + Vector2(6, 0); g.horde.clear(); await wait(g, .3)
	match i:
		10:
			var m := only(g, "tangle", L.slide(c + Vector2(7, 0), .9)); await hold(g, .8); await g.crop("t10_tangle"); await hold(g, 1.4); g.tell("tangle rolls at you", g.horde.stats.get("rolls", 0) > 0, str(g.horde.stats)); var x: Array = L.cars[0]; for a: Array in L.cars: if a[1].distance_to(c) < x[1].distance_to(c): x = a
			g.player.p = L.slide(x[1] + Vector2(0, 4.5), .5); if L.solid(g.player.p.x, g.player.p.y) or not L.sees(g.player.p, x[1] + Vector2(0, 2.3)): g.player.p = L.slide(x[1] + Vector2(4.5, 0), .5)
			g.player.target = x[1]; g.bot_fire = true; await wait(g, .8); g.bot_fire = false; g.tell("shooting a car sets off its alarm", g.horde.stats.get("alarm", 0) > 0 and not g.items.lures.is_empty(), "%d cars" % L.cars.size()); await g.snap("t10_alarm")
		11:
			var m := only(g, "moth", L.slide(c + Vector2(5, 0), .5)); g.noise = 0; await hold(g, 1.4); await g.crop("t11_moth"); g.tell("moth keeps away in the dark", m.p.distance_to(c) > 2.0, "%.1f" % m.p.distance_to(c)); g.player.target = c - Vector2(6, 0); g.bot_fire = true; await hold(g, .5); g.bot_fire = false; g.tell("and comes for the muzzle flash", g.horde.stats.get("to the light", 0) > 0); await hold(g, .8); g.god = false
			for k in 30: if g.bosses.spots.is_empty(): await wait(g, .15)
			g.god = true; g.trip.bell = 0; await wait(g, .6); await g.snap("t11_steam")
		12:
			var w := Vector2(); for k in 400: var p: Vector2 = L.spot(randi() % 9, .9); if L.pool(p) and L.pool(p + Vector2(3, 0)) and L.pool(p + Vector2(6, 0)) and L.pool(p + Vector2(8.6, 0)) and L.sees(p, p + Vector2(9, 0)): w = p; break
			g.player.p = w; g.player.target = w + Vector2(6, 0); await wait(g, .6); g.tell("he stands in the water", g.player.sink > .7); await g.snap("t12_wade"); var m := only(g, "bather", w + Vector2(8.5, 0)); m.rest = 3; await hold(g, .55); g.tell("bather goes under", m.dive > 0 and m.low > 1.6, "low %.1f" % m.low); var hp := m.hp; g.horde.hurt(m, 20, Vector3(1, 0, 0), Vector3(m.p.x, 1, m.p.y), "bullet"); g.tell("bullets do not reach it", m.hp == hp); m.rest = 0; m.cd = 0; await hold(g, 1.0); g.tell("and comes out at you", g.horde.stats.get("breaches", 0) > 0 or m.dive == 0, str(g.horde.stats)); await g.crop("t12_bather")
		13:
			var m := only(g, "porter", L.slide(c + Vector2(4, 0), .5)); await hold(g, .5); await g.crop("t13_porter"); g.player.cash = 1000; g.god = false; g.player.hp = 100; for k in 30: if m.bag == 0: await hold(g, .15)
			g.god = true; g.tell("porter takes your money", m.bag > 0 and g.player.cash < 1000, "$%d" % m.bag); await hold(g, 1.2); g.tell("and runs", m.p.distance_to(g.player.p) > 3.0, "%.1f" % m.p.distance_to(g.player.p)); var b: int = m.bag; var n: int = g.drops.size(); g.horde.hurt(m, 9999, Vector3(1, 0, 0), Vector3(m.p.x, 1, m.p.y), "bullet"); var back := 0; for a: Array in g.drops.slice(n): back += a[3] if a[0] == "cash" else 0
			g.tell("kill it and you get it back", back >= b, "$%d of $%d" % [back, b]); g.horde.clear(); g.queue.clear(); g.horde.stats.clear(); g.trip.knock = {}; g.trip.bell = 0; var door: Array = L.doors[0]; for a: Array in L.doors: if L.roomy(a[0] + a[1] * 7, .5) and L.sees(a[0] + a[1] * .8, a[0] + a[1] * 7): door = a
			g.player.p = door[0] + door[1] * 7; for k in 40: if g.horde.stats.get("room service", 0) == 0: await wait(g, .1)
			g.tell("room service comes out of a door", g.horde.stats.get("room service", 0) > 0); await wait(g, .45); await g.snap("t13_door")
		14:
			g.shift = 99; var m := only(g, "guest", L.slide(c + Vector2(4.5, 0), .5)); await hold(g, .8); await g.crop("t14_guest"); g.tell("polite while it plays", not m.mad); g.shift = .02; await hold(g, .5); g.tell("runs when the music stops", g.night and m.mad); m.p = L.slide(c + Vector2(6, 3), .5); await hold(g, .35); await g.snap("t14_off"); g.shift = .02; await hold(g, .4); g.tell("and stops when it starts", not m.mad); m.p = c + Vector2(3, 0); for l: Array in m.lib.limbs: if l[2] == "bal": g.horde.sever(m, l, Vector3.UP); g.horde.maim(m, "bal", Vector3.UP)
			g.tell("do not pop the balloon", m.mad and m.used)
	g.horde.clear(); g.queue.clear(); var L0: float = L.full
	for k in g.need: if not g.finds.is_empty(): g.player.p = L.slide(g.finds[0][0], .5); g.player.v = Vector2(); await wait(g, .5 + Trip.STOPS[i].time); if k == 1: await g.snap("t%d_find" % i)
	g.tell("the lift opens", g.exit_open, "%d of %d" % [g.found, g.need]); if i == 12: await wait(g, 3); g.tell("the pools run dry", L.full < .15, "%.2f" % L.full); g.player.p = L.slide(L.centre(4), .5); await wait(g, .6); await g.snap("t12_dry")
	var cash: int = g.player.cash; for a: Array in g.drops: if a[0] == "cash": cash += a[3]
	g.tell("it pays its way", cash > 1200, "$%d" % cash); g.player.p = L.goal; await wait(g, .5); g.tell("the lift leads on", g.state == "shop"); g.leave_shop(); await wait(g, .4); g.tell("to the next place", g.idx == Trip.after(i) and g.saved.idx == g.idx, Level.THEMES[g.idx].name)
static func run(g: Node) -> void:
	enter(g, 15); await wait(g, 1.0); var L: Level = g.level; var c: Horde.Mon = g.boss; g.tell("it is behind you", c != null and c.kind == "crush" and g.trip.along(g.player.p) > c.b.s + 8); await g.snap("run_0"); var low := 99.0; var t := 0.0; var n := 0; var last: float = g.clock
	var U := Time.get_ticks_usec(); var worst := 0; var sum := 0; var cnt := 0
	while t < 150 and not g.exit_open: # runs like a person: straight ahead, and shoots what is in the way
		await g.get_tree().process_frame; var c0: float = g.clock; var d: float = clampf(c0 - last, 0, .1); last = c0; t += d; var w := Time.get_ticks_usec() - U; U += w; worst = maxi(worst, w); sum += w; cnt += 1; if sum > 4000000: print("frames: ", cnt * 1000000 / sum, " a second, worst ", worst / 1000, " ms"); sum = 0; cnt = 0; worst = 0
		var me: float = g.trip.along(g.player.p); if me >= g.trip.long - .6: g.player.p = g.player.p.move_toward(Vector2(7, 75), d * 5.4); g.player.target = Vector2(20, 75); continue
		var to: Vector2 = g.trip.point(me + 2.5); var u: Vector2 = (to - g.player.p).normalized(); g.player.target = g.player.p + u * 6; var hit: Array = g.props_hit(g.player.p, u, 7); g.bot_fire = not hit.is_empty(); if hit.is_empty() or hit[0] > 1.3: g.player.p = L.slide(g.player.p + u * 5.4 * d, .4); g.player.v = Vector2()
		low = minf(low, me - c.b.s); if t > 6: g.horde.note("gap%d" % int(clampf((me - c.b.s) / 5, 0, 8)))
		if n < 5 and t > [2.5, 14.0, 30.0, 48.0, 66.0][n]: if n == 2: g.opt.view = 1; g.look = Vector2(atan2(-u.x, -u.y), .05); await wait(g, .3)
		if n < 5 and t > [2.5, 14.0, 30.0, 48.0, 66.0][n]: await g.snap("run_%d" % (n + 1)); n += 1; g.opt.view = 0
	print("run took %.0f s, closest %.1f m, " % [t, low], g.horde.stats); g.report("run"); g.tell("the corridor can be run", g.exit_open and t < 150, "%.0f s" % t); g.tell("and it is close", low < 14, "%.1f m" % low); await wait(g, .5); await g.snap("run_end"); g.tell("the door stops it", not c in g.horde.mons)
	g.player.p = L.goal; await wait(g, .5); g.tell("on to the landlord", g.state == "shop"); g.leave_shop(); await wait(g, .3); g.tell("his room", g.idx == 16)
static func caught(g: Node) -> void:
	enter(g, 15); await wait(g, 3.4); var c: Horde.Mon = g.boss; var s0: float = c.b.s; await wait(g, 1); var free: float = c.b.s - s0; for k in 10: g.horde.hurt(c, 60, Vector3(-1, 0, 0), Vector3(c.p.x + 2, 1.2, c.p.y), "bullet"); await wait(g, .02)
	s0 = c.b.s; await wait(g, 1); g.tell("shooting slows it", c.b.s - s0 < free * .75, "%.1f to %.1f m/s" % [free, c.b.s - s0])
	enter(g, 15); g.god = false; await wait(g, .3); c = g.boss; g.player.hp = 100; for k in 140: await wait(g, .1); if g.player.hp <= 0: break
	g.tell("stand still and it is over", g.player.hp <= 0 or g.player.hp < 40, "%.0f health" % g.player.hp); await g.snap("run_caught"); g.god = true
static func landlord(g: Node) -> void:
	enter(g, 16); await wait(g, 1); await g.snap("ll_0"); await wait(g, 2.2); var m: Horde.Mon = g.boss; g.tell("he comes home", m != null and m.kind == "landlord"); if m == null: return
	await g.snap("ll_wake"); var c := Vector2(40, 40); var seen := {}
	for k in 330:
		await wait(g, .1); if m.dead: break
		var a := k * .03; g.player.p = g.level.slide(c + Vector2(cos(a), sin(a)) * 7.5, .5); g.player.target = m.p; var act: String = m.b.act; seen[act] = seen.get(act, 0) + 1
		if seen[act] == {open = 13, slam = 5, rip = 5, knock = 9}.get(act, 4): await g.snap("ll_%s" % act)
		if k in [95, 200]: m.hp = m.top * (.66 if k < 100 else .34)
		if k in [135, 245]: g.opt.view = 1; g.look = Vector2(atan2(m.p.x - g.player.p.x, m.p.y - g.player.p.y), .12); await wait(g, .4); await g.snap("ll_phase%d" % m.b.phase); g.opt.view = 0
	g.report("landlord"); print("landlord did ", seen); g.tell("he uses everything", ["slam", "rip", "knock", "open", "sink"].all(func(q: String) -> bool: return seen.has(q)), str(seen.keys())); g.tell("he repapers twice", m.b.phase == 2)
	m.y = 0; m.b.act = "think"; for part: String in Bosses.WHO.landlord.parts: if not g.bosses.lost(m, part): g.bosses.wound(m, m.top * .3, Vector3(1, 0, 0), "bullet", part)
	g.tell("he loses his door and arms", m.b.part.values().all(func(v: float) -> bool: return v <= 0)); await wait(g, .5); await g.snap("ll_cut"); m.b.act = "think"; m.hp = 1; g.horde.hurt(m, 99999, Vector3(1, 0, 0), Vector3(m.p.x, 1, m.p.y), "bullet"); await wait(g, 1); await g.snap("ll_dead"); await wait(g, 3); g.tell("and the way out is open", g.exit_open and g.boss == null)
	g.player.p = g.level.goal; await wait(g, .7); g.tell("you get out", g.state == "end" and g.saved.idx == 6 and g.saved.loop == 1 and g.saved.deep == 1); await wait(g, .6); await g.snap("ll_won"); g.retry(); await wait(g, .5); g.tell("new game plus starts in the yellow rooms", g.idx == 6 and g.loop == 1 and g.deep == 1 and g.mode == "back")
static func order(g: Node) -> void:
	g.begin("back"); g.god = true; var went := [g.idx]
	for k in 7: g.exit_open = true; g.horde.clear(); g.to_shop(); g.leave_shop(); await wait(g, .5); went.append(g.idx)
	g.tell("eight places in order", went == Trip.ORDER, str(went)); g.saved = g.snapshot(13); print(g.describe(g.saved)); g.resume(); await wait(g, .3); g.tell("a save brings you back to the hotel", g.idx == 13 and g.mode == "back" and g.state == "play")
	var old: Dictionary = g.snapshot(6); old.deep = 5; g.saved = old; print(g.describe(old)); g.resume(); await wait(g, .3); g.tell("a save from before still loads", g.idx == 6 and g.state == "play"); g.exit_open = true; g.to_shop(); g.leave_shop(); await wait(g, .3); g.tell("and goes on from there", g.idx == 10)
	g.exit_open = false; g.god = false; g.player.hp = 1; g.player.armour = 0; g.player.hurt(50, g.player.p + Vector2(1, 0)); await wait(g, 3.2); g.tell("dying says where", g.state == "end", g.ui.l.endt.text); await g.snap("order_lost"); g.to_title(); await wait(g, .3); await g.snap("order_title"); g.ui.open_sub(g.ui.modes); await wait(g, .5); await g.snap("order_modes")
static func maps(g: Node) -> void:
	for i in [10, 11, 12, 13, 14, 15, 16]:
		var bad := 0; var short := 0; var n := 0; var T0 := Time.get_ticks_msec(); var tiles := 0
		while n < 10 or Time.get_ticks_msec() - T0 < 2600:
			var L := Level.new(); L.build(Level.THEMES[i], false, 900 + n, g.fx.vp.get_texture()); L.last_cell = -1; L.flow(L.start); n += 1
			for y in 40: for x in 40: if L.at(x, y): tiles += 1; if L.dist[x * 2 + y * 2 * Level.M] >= 9999: bad += 1
			if L.solid(L.start.x, L.start.y) or L.solid(L.goal.x, L.goal.y) or L.dist[int(L.goal.x) + int(L.goal.y) * Level.M] >= 9999: short += 1
			L.free(); await g.get_tree().process_frame
		g.tell("%s: every tile can be reached" % Level.THEMES[i].name, bad == 0 and short == 0, "%d layouts, %d tiles each, %d bad, %d broken" % [n, tiles / n, bad, short])
static func zoo(g: Node) -> void:
	for kind: String in ["tangle", "moth", "bather", "porter", "guest"]:
		await g.arena(); g.god = true; g.bot = false; g.horde.clear(); g.opt.view = 2; g.free_look = true; var p: Vector2 = g.player.p; g.look = Vector2(.8, -.06); g.player.target = p + g.ahead() * 6
		var m: Horde.Mon = g.horde.add(kind, p + g.ahead() * 3.3, false); m.pin = 99; m.cd = 99; m.state = "held"; m.t = .3; m.yaw = atan2(-g.ahead().x, -g.ahead().y) + .3; await wait(g, .7); await g.snap("zoo_%s_a" % kind); m.state = "atk"; m.struck = true; m.t = .2; await wait(g, .2); await g.snap("zoo_%s_b" % kind); m.state = "walk"
		for part in ["fL", "a1", "vL"]: for l: Array in m.lib.limbs: if l[2] == part: g.horde.sever(m, l, Vector3(1, 3, 0))
		g.horde.hurt(m, 9999, Vector3(g.ahead().x, .1, g.ahead().y), Vector3(m.p.x, 1, m.p.y), "slam"); await wait(g, 1.0); g.look.y = -.35; await wait(g, .3); await g.snap("zoo_%s_c" % kind)
	g.opt.view = 0
