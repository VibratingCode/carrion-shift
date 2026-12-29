class_name Trials
## Plays the campaign's new pieces and photographs them.
static func go(g: Node, what: String) -> void:
	if what == "out": await outside(g)
	elif what == "limbs": await limbs(g)
	elif what == "climb": await climb(g)
	elif what == "misc": await misc(g)
	elif what == "speed": await speed(g)
	elif what == "legs": await legs(g)
	elif what == "fade": await fade(g)
	elif what == "flame": await flame(g)
	elif what.begins_with("aim"): await aim(g, int(what[3]))
	elif what.begins_with("ride_"): await ride(g, what.substr(5))
	else: await boss(g, what.substr(5))
static func kit(g: Node) -> void:
	for id in ["carbine", "shotgun", "rifle", "rattler"]: g.player.give(id, 900)
static func boss(g: Node, kind: String) -> void:
	var i := Bosses.DEN.find(kind); g.campaign(0); g.god = true; g.bot = false
	if kind == "maw":
		g.enter(8); await g.wait(.6); g.story.yard = 3; for k in 3: g.level.open_gate(k)
		g.queue.clear(); for m: Horde.Mon in g.horde.mons.duplicate(): if m.kind not in ["maw", "part"]: m.dead = true
		g.player.p = Vector2(40, 20)
	elif kind == "matriarch": g.enter(4); g.player.p = Vector2(40, 48)
	else:
		g.enter(i); await g.wait(.4); for m: Horde.Mon in g.horde.mons.duplicate(): g.horde.hurt(m, 99999, Vector3(1, 0, 0), Vector3(m.p.x, 1, m.p.y), "blast")
		g.queue.clear(); await g.wait(.5); g.tell("the lift stays shut", not g.exit_open and g.nests == 0); g.player.p = g.level.slide(g.level.centre(8) + Vector2(-7, 0), .5)
	kit(g); await g.wait(1.0); var m: Horde.Mon = g.boss; g.tell("%s wakes" % kind, m != null and m.kind == kind); if m == null: return
	if i >= 0: g.tell("the doors are shut", not g.level.closed.is_empty() and g.level.ring_of(8).is_empty())
	await g.snap("boss_%s_0" % kind); var seen := {}; var c: Vector2 = g.level.centre(8) if i >= 0 else g.player.p; var shots := 1; var hp0: float = g.player.hp
	for k in (260 if kind == "voice" else 150): # it gives itself away after sixteen seconds
		await g.wait(.1); if m.dead or not m in g.horde.mons: break
		var a := k * .035; g.player.p = g.level.slide(c + Vector2(cos(a), sin(a)) * (5.5 if i >= 0 else 4.0), .5); g.player.target = m.p; var act: String = m.b.act if m.state == "boss" else m.state
		if not seen.has(act): seen[act] = 0
		seen[act] += 1; if seen[act] == 6 and shots < 9: await g.snap("boss_%s_%d_%s" % [kind, shots, act]); shots += 1
		if k == 60: m.hp = minf(m.hp, m.top * .4)
	print("%s did " % kind, seen); g.tell("%s uses its moves" % kind, seen.size() >= (4 if kind != "matriarch" else 2), str(seen.keys()))
	if kind == "stoker" and m.b.heat < 1 and m.b.act != "vent": m.b.heat = 1; await g.wait(3.0); await g.snap("boss_stoker_vent")
	if kind == "stoker": m.b.act = "think"; g.bosses.burst(m.p); g.tell("coolant chills him", m.b.act == "chill"); await g.wait(.3); await g.snap("boss_stoker_chill")
	if kind == "voice": while not g.bosses.masks.is_empty(): for q: Dictionary in g.bosses.masks: if q.real: g.bosses.unmask(m, q, true); break
	m.b.act = "think"; m.y = 0
	var w0: int = m.mask; for part: String in Bosses.WHO[kind].parts: if not g.bosses.lost(m, part): g.bosses.wound(m, m.top * .3, Vector3(1, 0, 0), "bullet", part)
	g.tell("%s loses its parts" % kind, m.b.part.values().all(func(v: float) -> bool: return v <= 0), "mask %d to %d" % [w0, m.mask]); await g.wait(.6); await g.snap("boss_%s_cut" % kind)
	m.b.act = "think"; m.b.phase = 2; m.y = 0; m.hp = 1; g.horde.hurt(m, 999999, Vector3(1, 0, 0), Vector3(m.p.x, 1, m.p.y), "bullet"); await g.wait(1.0); await g.snap("boss_%s_dead" % kind); await g.wait(4.5)
	g.tell("%s dies and the way opens" % kind, g.boss == null and g.exit_open and g.level.closed.is_empty(), "boss %s exit %s" % [g.boss != null, g.exit_open]); g.report("boss " + kind); g.bot = true
static func outside(g: Node) -> void:
	g.campaign(8); g.god = true; g.bot = false; kit(g); await g.wait(1.5); await g.snap("out_0"); g.tell("starts at the yard", g.idx == 8 and g.nests == 0 and g.level.gates.size() == 3)
	for v in [2, 1]: g.opt.view = v; g.look = Vector2(PI, .06); await g.wait(.5); await g.snap("out_view%d" % v)
	g.opt.view = 0; g.tell("gate is shut", not g.level.roomy(Vector2(52, 61), .5)); await g.wait(5)
	for r in 3:
		for t in 60:
			for m: Horde.Mon in g.horde.mons.duplicate(): if m.kind not in ["maw", "part"]: g.horde.hurt(m, 9999, Vector3(1, .3, 0), Vector3(m.p.x, 1, m.p.y), "bullet")
			await g.wait(.25); if g.story.yard > r: break
		g.tell("gate %d opens" % (r + 1), g.story.yard == r + 1 and g.level.roomy(Vector2((Outside.LINES[r][1] + 2) * 2, Outside.LINES[r][0] * 2 + 1), .5)); if r == 0: g.player.p = Vector2(50, 57); g.player.target = Vector2(44, 48); await g.wait(1.2); await g.snap("out_1")
		if r == 1: g.player.p = Vector2(26, 38); await g.wait(1.2); await g.snap("out_2")
	g.player.p = Vector2(40, 30); g.opt.view = 2; g.look = Vector2(PI, .12); await g.wait(.6); await g.snap("out_facade"); g.opt.view = 0; g.report("out")
	g.player.p = g.story.lights[0].at if not g.story.lights.is_empty() else g.player.p; await g.wait(.1); var hot := false; for k in 30:
		if g.story.lights.is_empty(): break
		g.player.p = g.level.slide(g.story.lights[0].at, .5); await g.wait(.1); hot = hot or g.story.lights[0].hot > 0
	g.tell("searchlight spots you", hot); for q: Array in g.props.duplicate(): if q[0] == "tower": g.prop_hurt(q, 200)
	await g.wait(.3); g.tell("towers can be shot out", g.story.lights.is_empty()); g.bot = true
static func limbs(g: Node) -> void:
	await g.arena(); g.bot = false; g.god = true; g.fx.gore = 2
	for kind in ["gnawer", "husk", "skitter", "reaver", "brute", "marrow", "spitter", "hound"]:
		if not g.horde.KIND.has(kind): continue
		g.horde.clear(); var m: Horde.Mon = g.horde.add(kind, g.player.p + Vector2(4, 0), false); m.pin = 0; var hp := m.hp
		for part in ["fL", "sL", "l0L", "u1L"]:
			for l: Array in m.lib.limbs: if l[2] == part and not m.dead: m.hp = hp; g.horde.sever(m, l, Vector3(2, 3, 0)); g.horde.maim(m, part, Vector3(1, 0, 0))
		await g.wait(.35); print(kind, " legs ", m.legs, " arms ", m.arms, " crawl ", m.crawl, " speed x", g.horde.lame(m)); g.tell("%s is slowed by losing limbs" % kind, m.dead or g.horde.lame(m) < 1 or m.arms > 0); await g.snap("limb_" + kind)
	g.horde.clear(); var got := 0; var all := []; for k in 40: var m: Horde.Mon = g.horde.add("husk", g.player.p + Vector2(3, 0), false); all.append(m); for j in 3: if not m.dead: g.horde.hurt(m, m.top * .28, Vector3(1, 0, 0), Vector3(m.p.x, .5, m.p.y), "bullet")
	for m: Horde.Mon in all: if (m.legs + m.arms > 0): got += 1
	print("gore ", g.horde.fx_gore(), " loss ", all[0].loss, " dead ", all.filter(func(m: Horde.Mon) -> bool: return m.dead).size()); g.tell("plain shooting maims", got > 10, "%d of 40" % got); g.bot = true
static func fade(g: Node) -> void:
	await g.arena(); g.fx.gore = 2; g.player.p += Vector2(0, 2.5)
	for k in 9: var m: Horde.Mon = g.horde.add(["husk", "reaver", "gnawer"][k % 3], g.player.p + Vector2(k % 3 * 2.2 - 2.2, -1.6 - floorf(k / 3.0) * 1.5), false); g.horde.hurt(m, m.hp + 1, Vector3(randfn(0, .1), 0, .1), Vector3(m.p.x, 1, m.p.y), "slam")
	await g.wait(1.6); var n: int = g.horde.dead.size(); var l: int = g.fx.limbs.size(); print("bodies ", n, " limbs ", l); await g.crop("fade_0")
	for c: Horde.Corpse in g.horde.dead: c.age = Horde.STAY - 2
	for q: Fx.Limb in g.fx.limbs: q.age = Horde.STAY - 2
	await g.wait(1); g.tell("they lie there for five minutes", Horde.STAY == 300 and n > 4 and g.horde.dead.size() == n and g.fx.limbs.size() == l); await g.wait(2.5); await g.crop("fade_1"); await g.wait(1.7); await g.crop("fade_2"); g.tell("still going", g.horde.dead.size() == n)
	await g.wait(3.5); g.tell("then they are gone, limbs too", g.horde.dead.is_empty() and g.fx.limbs.is_empty(), "%d %d" % [g.horde.dead.size(), g.fx.limbs.size()]); await g.crop("fade_3")
	var a: Horde.Mon = g.horde.add("husk", g.player.p + Vector2(2, 0), false); g.horde.hurt(a, a.hp + 1, Vector3(1, 0, 0), Vector3(a.p.x, 1, a.p.y), "slam"); await g.wait(.5); g.tell("a fresh one stays", g.horde.dead.size() == 1 and g.horde.dead[0].age < 2)
static func flame(g: Node) -> void:
	await g.arena(); g.player.give("crematory", 9000); g.player.cur = Arms.LIST.find(Arms.find("crematory")); var c: Vector2 = g.player.p; await g.wait(.4)
	for q: Array in [["open", Vector2(1, .15), 1.1], ["down", Vector2(-.4, 1), .9], ["up", Vector2(-1, -.6), .9]]:
		var t := 0.0; while t < q[2]: g.player.target = c + (q[1] as Vector2).normalized() * 9; g.bot_fire = true; await g.get_tree().process_frame; t += g.get_process_delta_time()
		await g.snap("flame_" + q[0])
	var t := 0.0; while t < .7: g.player.target = c + Vector2.from_angle(t * 4.5) * 9; g.bot_fire = true; await g.get_tree().process_frame; t += g.get_process_delta_time()
	await g.snap("flame_sweep"); g.bot_fire = false; await g.wait(1.0); await g.snap("flame_after")
	var u := Vector2(1, 0); var w: Array = g.level.ray(c, u, 60); if not w.is_empty(): g.player.p = c + u * (w[0] - 4.0)
	t = 0; while t < 1.2: g.player.target = g.player.p + u * 9; g.bot_fire = true; await g.get_tree().process_frame; t += g.get_process_delta_time()
	await g.snap("flame_wall"); g.player.p = c; await g.wait(1)
	for q: int in [1, 2]:
		g.set_opt("view", q); g.look = Vector2(0, -.12); g.bot_fire = false; await g.wait(.5); t = 0
		while t < 1.0: g.player.target = g.player.p + g.ahead() * 9; g.bot_fire = true; await g.get_tree().process_frame; t += g.get_process_delta_time()
		await g.snap("flame_view%d" % q)
	g.set_opt("view", 0); await g.wait(.3); g.ring(["husk", "gnawer", "reaver", "husk", "husk", "brute", "gnawer", "husk"], 5, 2.2); var h: float = g.health(); var n := Engine.get_frames_drawn(); await g.hold(1.6, "flame_horde", 1.0); print("fps with it on ", (Engine.get_frames_drawn() - n) / 1.6); g.tell("it still burns them", g.health() < h, "%d to %d" % [h, g.health()])
static func aim(g: Node, view: int) -> void:
	await g.arena(); g.free_look = true; g.opt.view = view; var c: Vector2 = g.player.p; var off := []; var miss := []; var over := []
	for i in Arms.LIST.size():
		var w: Dictionary = Arms.LIST[i]; if w.group > 3: continue
		g.items.reset(); g.horde.clear(); g.player.p = c; g.player.give(w.id, 900); g.player.cur = i; g.player.spin = 0
		for up: float in [-.5, .55]: # does the barrel follow?
			g.look = Vector2(.8, up); await g.wait(.28); var n: Node3D = g.player.guns[i][0]; var b := (n.global_basis.z as Vector3).normalized(); var to: Vector3 = (g.aim_point() - g.player.tip(0)).normalized()
			if absf(asin(b.y) - asin(to.y)) > .22: off.append("%s %.2f not %.2f" % [w.id, b.y, to.y])
			if up > 0: g.bot_fire = true; await g.wait(.45 if w.id not in ["grinder", "magma", "ion", "crematory"] else 1.1); await g.snap("aim%d_%s" % [view, w.id]); g.bot_fire = false
		if w.id in ["rainmaker", "sinkhole", "choir", "orb", "thumper", "limpet"]: continue
		for up: float in [.9, 0.0]: # over its head misses, at its chest hits
			g.items.reset(); g.horde.clear(); g.look = Vector2(.8, up if up > 0 else -.05); await g.wait(.12); var m: Horde.Mon = g.horde.add("husk", c + g.ahead() * 4.5, false); m.pin = 9; m.hp = 5000; m.top = 5000; g.bot_fire = true; await g.wait(.6 if w.id not in ["grinder", "magma", "ion", "crematory", "rocket"] else 1.3); g.bot_fire = false; await g.wait(.12)
			if up > 0 and m.hp < 5000 and w.id not in ["hornet", "crematory"]: over.append("%s %.0f" % [w.id, 5000 - m.hp])
			if up == 0 and m.hp >= 5000: miss.append(w.id)
	g.tell("every barrel follows the eye", off.is_empty(), str(off)); g.tell("at the chest every gun hits", miss.is_empty(), str(miss)); g.tell("over the head they miss", over.is_empty(), str(over)); g.opt.view = 0
static func climb(g: Node) -> void:
	g.campaign(0); g.god = true; g.bot = false; var walls: PackedByteArray = g.level.open.duplicate(); g.leg = 1
	for i in [0, 3, 2, 1, 0]:
		g.enter(i); kit(g); if i == 0 and walls != PackedByteArray(): g.tell("the same floor as on the way down", g.level.open == walls); walls = PackedByteArray()
		g.tell("floor %d upside down" % i, g.story.up and g.nests == 0 and g.player.p.distance_to(Vector2(g.level.start)) < 3 and g.exit_open); await g.wait(.5); g.story.tide = 2.0; await g.wait(2.0); await g.snap("climb_%d" % i); g.report("climb%d" % i)
		var hp: float = g.player.hp; g.god = false; g.player.calm = 0; g.story.tide = g.story.reach(g.player.p) + 5; await g.wait(1); g.tell("the flesh hurts", g.player.hp < hp, "%.0f to %.0f" % [hp, g.player.hp]); g.god = true; g.player.hp = g.player.top
	g.player.p = g.level.goal + Vector2(2, 0); g.story.tide = 0; await g.wait(.4); g.tell("the shutter sticks", g.story.hold > 0 and not g.exit_open); await g.wait(3); await g.snap("climb_hold"); g.story.hold = .1; await g.wait(1); g.tell("and gives", g.exit_open and g.story.ready_to_leave()); g.player.p = g.level.goal; await g.wait(.5); g.tell("to the depot", g.state == "shop"); await g.snap("climb_shop"); g.leave_shop(); await g.wait(.6); g.tell("to the vehicles", g.state == "choose"); await g.snap("ride_pick"); print(g.ui.ridep.get_children().map(func(c: Control) -> Rect2: return c.get_global_rect()), g.ui.l.ride_truck.get_global_rect()); g.bot = true
static func legs(g: Node) -> void:
	g.campaign(8); g.god = true; g.bot = false; var way := []; await g.wait(.2)
	for k in 11:
		way.append([g.idx, g.leg]); if g.state == "choose": break
		g.queue.clear(); g.to_shop(); await g.wait(.1); var s: Dictionary = g.saved.duplicate(true); if k == 6: print("saved ", s.idx, " leg ", s.leg, " seeds ", s.seeds.size())
		g.leave_shop(); await g.wait(.2)
	print(way); g.tell("the whole way down and out", way == Story.ORDER, str(way)); g.bot = true
static func ride(g: Node, id: String) -> void:
	g.campaign(0); g.leg = 1; g.enter(9); await g.wait(.3); g.ui.show_only(g.ui.hud); g.chase.start(id); g.god = true; g.bot = false; g.free_look = true; await g.wait(1); await g.snap("ride_%s_0" % id)
	g.pad = true; var x0: float = g.look.x; g.joy(JOY_AXIS_RIGHT_X, 1); await g.wait(.25); g.joy(JOY_AXIS_RIGHT_X, 0); g.tell("stick turns the gun", absf(g.look.x - x0) > .1); g.pad = false
	var k0: int = g.kills; var n := 0; var t0: float = g.chase.t; var clung := 0
	while g.state == "play" and g.chase.t < 170 and n < 1200:
		var best: Horde.Mon = null; var bd := 1e9
		for m: Horde.Mon in g.horde.mons: var u: Vector2 = m.p - g.player.p; var off := absf(wrapf(atan2(u.x, u.y) - g.chase.base(), -PI, PI)); if off < g.chase.wide() + .1 and u.length() < bd and not m.dead: bd = u.length(); best = m
		clung += int(g.horde.mons.any(func(m: Horde.Mon) -> bool: return m.road.get("act", "") == "cling"))
		if best: var v := Vector3(best.p.x, best.y + best.lib.meta.h * best.size * .5, best.p.y) - (g.cam.position as Vector3); g.look = Vector2(atan2(v.x, v.z), atan2(v.y, Vector2(v.x, v.z).length()))
		g.bot_fire = (clung > 12 or g.chase.t > 40) and best != null and n % 14 > 1; await g.wait(.1); n += 1
		if clung == 6: await g.snap("ride_%s_cling" % id)
		if n in [110, 230, 330, 480]: await g.snap("ride_%s_%d" % [id, n]); g.report("ride")
		if n == 30: Engine.time_scale = 1.0
		if g.boss and n % 50 == 0: g.boss.hp = minf(g.boss.hp, g.boss.top * .3)
		if n > 200 and not g.chase.boss_in: Engine.time_scale = 4.0
		elif g.boss and g.boss.b.act in ["ride", "leap"] and not g.has_meta("shot_" + g.boss.b.act): g.set_meta("shot_" + g.boss.b.act, 1); Engine.time_scale = 1; await g.wait(.25); await g.snap("ride_%s_%s" % [id, g.boss.b.act])
		elif g.boss: Engine.time_scale = 1.0 if g.boss.b.act == "ride" else 4.0
	Engine.time_scale = 1; g.bot_fire = false; print("chase %s took %.0f s, kills %d, something on board %d times, left %d" % [id, g.chase.t - t0, g.kills - k0, clung, g.chase.left()]); g.tell("monsters get aboard", clung > 0); await g.wait(1.0); g.tell("you get away", g.state == "end"); await g.snap("ride_%s_end" % id); g.bot = true
static func misc(g: Node) -> void:
	g.campaign(2); g.bot = false; g.god = true; var old: Dictionary = g.snapshot(2).duplicate(true); for k in ["leg", "seeds"]: old.erase(k)
	g.saved = old; g.resume(); await g.wait(.3); g.tell("a save from before still loads", g.idx == 2 and g.leg == 0 and g.state == "play" and g.nests > 0)
	g.leg = 1; g.enter(9); await g.wait(.3); g.saved = g.snapshot(9).duplicate(true); g.pad = true; g.tell("the first ride is picked out for the controller", g.get_viewport().gui_get_focus_owner() == g.ui.l.ride_truck)
	g.ui.show_only(g.ui.hud); g.chase.start("truck"); await g.wait(.5); g.joy(JOY_AXIS_TRIGGER_RIGHT, 1); await g.wait(.4); g.tell("trigger fires the big gun", g.chase.heat > 0); g.joy(JOY_AXIS_TRIGGER_RIGHT, 0); g.pad = false
	g.god = false; g.player.armour = 0; g.player.hurt(9999, g.player.p + Vector2(1, 0)); await g.wait(4); g.tell("dying on the road ends the run", g.state == "end"); g.retry(); await g.wait(.4); g.tell("and you get to pick again", g.state == "choose" and g.leg == 1)
	g.to_title(); await g.wait(.4); g.tell("title after the road", g.state == "title" and not g.chase.on and g.fx.wind == 0); g.begin("store"); await g.wait(.5); g.tell("other modes have no story in them", not g.story.up and g.level.den == "" and g.env.background_mode == Environment.BG_COLOR); g.bot = true
static func speed(g: Node) -> void:
	g.campaign(8); g.bot = false; g.god = true; g.opt.full = false; g.opt.vsync = false; g.apply_opt(); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; g.get_window().size = Vector2i(2560, 1600)
	for q in [0, 1, 2, 3]: g.set_quality(q); await g.wait(.8); var n := Engine.get_frames_drawn(); await g.wait(2); print("SPEED yard quality %d fps %d" % [q, (Engine.get_frames_drawn() - n) / 2])
	g.leg = 1; g.enter(9); g.ui.show_only(g.ui.hud); g.chase.start("bird")
	await g.wait(14); for q in [0, 1, 2, 3]: g.set_quality(q); await g.wait(.8); var n := Engine.get_frames_drawn(); await g.wait(2); print("SPEED road quality %d fps %d with %d monsters" % [q, (Engine.get_frames_drawn() - n) / 2, g.horde.mons.size()])
	print(g.get_window().size, g.get_viewport().get_visible_rect().size); g.bot = true
