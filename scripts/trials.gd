class_name Trials
## Plays the campaign's new pieces and photographs them.
static func go(g: Node, what: String) -> void:
	if what == "out": await outside(g)
	elif what == "limbs": await limbs(g)
	elif what == "gore_walls": await gore_walls(g)
	elif what == "marks": await marks(g)
	elif what == "binds": await binds(g)
	elif what == "read": await read(g)
	elif what == "climb": await climb(g)
	elif what == "misc": await misc(g)
	elif what == "speed": await speed(g)
	elif what.begins_with("looks"): await looks(g, int(what.substr(5)))
	elif what.begins_with("cost"): await cost(g, int(what.substr(4)))
	elif what == "swing": await swing(g)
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
## The same crowd in the same room on every graphics setting: a picture of each, and how long the graphics card needs for it at 1080p.
static func looks(g: Node, i: int) -> void:
	seed(5); g.campaign(i); g.bot = false; g.god = true; g.opt.full = false; g.opt.vsync = false; g.apply_opt(); Engine.max_fps = 0; g.get_window().size = Vector2i(1920, 1080)
	await g.wait(.5); var v: Viewport = g.get_viewport(); var id := v.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(id, true); var who := ["husk", "gnawer", "reaver", "husk", "spitter", "brute", "husk", "skitter"]; var h: Array = g.horde.mons; h.clear()
	var many := []; for k in 5: many.append_array(who)
	g.ring(many, 3.5)
	g.ui.show_only(g.ui.hud); await g.wait(.7); Engine.time_scale = .02
	for q in [3, 2, 1, 0]:
		g.set_quality(q); await g.wait(.7); var a := []; var c := []
		for k in 60: await RenderingServer.frame_post_draw; a.append(RenderingServer.viewport_get_measured_render_time_gpu(id)); c.append(RenderingServer.viewport_get_measured_render_time_cpu(id))
		a.sort(); c.sort(); print("LOOKS level %d quality %d gpu %.2f ms, slowest tenth %.2f, cpu %.2f ms, %d triangles, %d draws, memory %d MB, %d monsters fps" % [i, q, a[30], a[54], c[30], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576, h.size()])
		await g.snap("looks%d_%d" % [i, q])
	Engine.time_scale = 1; g.bot = true
## What each thing costs on Low: the picture without it, one thing at a time.
static func cost(g: Node, i: int) -> void:
	seed(5); g.campaign(i); g.bot = false; g.god = true; g.opt.full = false; g.opt.vsync = false; g.apply_opt(); Engine.max_fps = 0; g.get_window().size = Vector2i(1920, 1080)
	await g.wait(.5); var id: RID = g.get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(id, true); g.horde.mons.clear()
	var many := []; for k in 5: many.append_array(["husk", "gnawer", "reaver", "husk", "spitter", "brute", "husk", "skitter"])
	g.ring(many, 3.5); g.ui.show_only(g.ui.hud); g.set_quality(0); await g.wait(1.5); Engine.time_scale = .02
	var ask := func(n: String) -> void:
		await g.wait(.4); var a := []
		for k in 80: await RenderingServer.frame_post_draw; a.append(RenderingServer.viewport_get_measured_render_time_gpu(id))
		a.sort(); print("COST %-22s %.2f ms %8d triangles %4d draws fps" % [n, a[40], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	await ask.call("everything"); await ask.call("everything again")
	var without := func(n: String, off: Callable, on: Callable) -> void: off.call(); await ask.call("no " + n); on.call()
	await without.call("sun shadow", func() -> void: g.sun.shadow_enabled = false, func() -> void: g.sun.shadow_enabled = true)
	await without.call("creatures", func() -> void: g.lib.visible = false, func() -> void: g.lib.visible = true)
	await without.call("armour", func() -> void: g.player.suit.visible = false; g.player.set_process(false), func() -> void: g.player.suit.visible = true)
	await without.call("level", func() -> void: g.level.visible = false, func() -> void: g.level.visible = true)
	await without.call("glow", func() -> void: g.env.glow_enabled = false, func() -> void: g.env.glow_enabled = true)
	await without.call("sharpening", func() -> void: g.get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR, func() -> void: g.get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR)
	var L: Array = g.level.find_children("*", "OmniLight3D", true, false) + g.level.find_children("*", "SpotLight3D", true, false); var lit: Array = L.filter(func(l: Light3D) -> bool: return l.visible); print("COST lights ", lit.size(), " with shadows ", lit.filter(func(l: Light3D) -> bool: return l.shadow_enabled).size(), " fps")
	await without.call("level lights", func() -> void: for l: Light3D in lit: l.visible = false, func() -> void: for l: Light3D in lit: l.visible = true)
	Engine.time_scale = 1
## What the end of a long Holdout wave costs, with its bodies and its crew, on every setting.
static func price(g: Node) -> void:
	g.opt.full = false; g.opt.vsync = false; g.apply_opt(); Engine.max_fps = 0; g.get_window().size = Vector2i(1920, 1080); Engine.time_scale = .02; var id: RID = g.get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(id, true)
	var ask := func(n: String) -> void:
		await g.get_tree().create_timer(.7, true, false, true).timeout; var a := []
		for k in 80: await RenderingServer.frame_post_draw; a.append(RenderingServer.viewport_get_measured_render_time_gpu(id))
		a.sort(); print("COST %-18s %.2f ms %9d triangles %4d draws %d bodies fps" % [n, a[40], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), g.horde.dead.size()])
	print("COST body ", g.lib.kinds.husk.flat.mm.mesh.surface_get_array_index_len(0) / 3, " of ", g.lib.kinds.husk.lo.mm.mesh.surface_get_array_index_len(0) / 3)
	for q in [3, 2, 1, 0]: g.set_quality(q); await ask.call("quality %d" % q)
	var big := {}
	for m: GeometryInstance3D in g.find_children("*", "GeometryInstance3D", true, false):
		if not m.is_visible_in_tree(): continue
		var me: Mesh = m.mesh if m is MeshInstance3D else m.multimesh.mesh if m is MultiMeshInstance3D and m.multimesh else null; if me == null: continue
		var n := 0; for i in me.get_surface_count(): n += (me.surface_get_array_index_len(i) if me is ArrayMesh and me.surface_get_array_index_len(i) > 0 else 300) / 3
		var c: int = 1 if m is MeshInstance3D else m.multimesh.visible_instance_count if m.multimesh.visible_instance_count >= 0 else m.multimesh.instance_count
		var w := str(g.get_path_to(m.get_parent())).left(40) + " " + me.resource_path.get_file() + " shadow%d" % m.cast_shadow; var was: Array = big.get(w, [0, 0]); big[w] = [was[0] + n * c, was[1] + c]
	var ks := big.keys(); ks.sort_custom(func(x: String, y: String) -> bool: return big[x][0] > big[y][0]); for k: String in ks.slice(0, 14): print("BIG %9d of %4d  %s fps" % [big[k][0], big[k][1], k])
	await g.snap("siege_low")
	g.lib.visible = false; await ask.call("Low, no bodies"); g.lib.visible = true
	g.camp.visible = false; await ask.call("Low, no camp"); g.camp.visible = true
	g.sun.shadow_enabled = false; await ask.call("Low, no shadow"); g.sun.shadow_enabled = true; Engine.time_scale = 1
## The camera from above: turned, tilted, near and far, by mouse, keys, pad and settings.
static func swing(g: Node) -> void:
	await g.arena(); g.free_look = true; await g.wait(.4)
	var cam: Camera3D = g.cam; var way := func() -> Vector2: return Vector2(-cam.basis.z.x, -cam.basis.z.z).normalized()
	g.tell("it starts as it always was", cam.rotation.distance_to(Vector3(-atan(1.95 / 1.4142), PI / 4, 0)) < .01 and absf(cam.position.distance_to(g.focus) - 18.0) < .05, str(cam.rotation))
	var drag := func(v: Vector2) -> void: var e := InputEventMouseMotion.new(); e.relative = v; e.button_mask = MOUSE_BUTTON_MASK_MIDDLE; Input.parse_input_event(e)
	drag.call(Vector2(-150, 0)); await g.wait(.6); g.tell("holding the wheel turns it", absf(g.opt.turn - .9) < .01 and absf(cam.rotation.y - PI / 4 - .9) < .03, str(cam.rotation.y))
	drag.call(Vector2(0, 100)); await g.wait(.5); g.tell("and tilts it", cam.rotation.x < -1.1, str(cam.rotation.x))
	var roll := InputEventMouseButton.new(); roll.button_index = MOUSE_BUTTON_WHEEL_DOWN; roll.pressed = true; roll.ctrl_pressed = true; var gun: String = g.player.w().id; Input.parse_input_event(roll); await g.wait(.5)
	g.tell("Ctrl and wheel zooms out, same gun in hand", cam.position.distance_to(g.focus) > 19 and g.player.w().id == gun, str(cam.position.distance_to(g.focus)))
	for q: Array in [[KEY_PERIOD, "turn"], [KEY_PAGEUP, "tilt"], [KEY_MINUS, "near"]]:
		var was: float = g.opt[q[1]]; var e := InputEventKey.new(); e.keycode = q[0]; e.pressed = true; Input.parse_input_event(e); await g.wait(.25); e = e.duplicate(); e.pressed = false; Input.parse_input_event(e); await g.wait(.05); g.tell("key for %s" % q[1], g.opt[q[1]] > was, str(g.opt[q[1]]))
	# wherever it looks, up on the keys is up on the screen
	for turn: float in [0.0, 1.5, 3.0, -2.0]:
		g.set_opt("turn", turn); g.eyes.z = turn; await g.wait(.3); g.player.p = g.level.slide(g.level.centre(0), .6); g.player.v = Vector2(); var p: Vector2 = g.player.p
		var e := InputEventKey.new(); e.keycode = KEY_W; e.pressed = true; Input.parse_input_event(e); await g.wait(.35); e = e.duplicate(); e.pressed = false; Input.parse_input_event(e)
		g.tell("W walks away from the camera at %.1f" % turn, (g.player.p - p).length() > .5 and absf((g.player.p - p).angle_to(way.call())) < .15, "%.2f" % (g.player.p - p).angle_to(way.call()))
		g.tell("the map agrees at %.1f" % turn, absf(angle_difference(g.ui.map.rotation, cam.rotation.y)) < .02); await g.snap("swing_%d" % roundi(turn * 10))
	g.pad = true; g.player.p = g.level.slide(g.level.centre(0), .6); g.player.v = Vector2(); var p1: Vector2 = g.player.p; g.joy(JOY_AXIS_LEFT_X, 1.0); await g.wait(.35); g.joy(JOY_AXIS_LEFT_X, 0.0); var u: Vector2 = way.call(); g.tell("left stick right is right on the screen", absf((g.player.p - p1).angle_to(Vector2(-u.y, u.x))) < .2, "%s %s" % [g.player.p - p1, u])
	var b := InputEventJoypadButton.new(); b.button_index = JOY_BUTTON_BACK; b.pressed = true; Input.parse_input_event(b); await g.wait(.1); var t0: float = g.opt.turn; g.joy(JOY_AXIS_RIGHT_X, 1.0); await g.wait(.3); g.joy(JOY_AXIS_RIGHT_X, 0.0); g.tell("View and right stick turns it", absf(angle_difference(g.opt.turn, t0)) > .3)
	var n0: float = g.opt.near; await g.tap(JOY_BUTTON_DPAD_UP); g.tell("View and D-pad zooms in", g.opt.near < n0 and g.player.w().id == gun); await g.tap(JOY_BUTTON_RIGHT_STICK); g.tell("View and click puts it back", g.opt.turn == 0 and g.opt.near == .5 and g.opt.tilt == .5)
	b = b.duplicate(); b.pressed = false; Input.parse_input_event(b); await g.wait(.5)
	for q: Array in [["near", 0.0], ["near", 1.0], ["tilt", 0.0], ["tilt", 1.0]]: g.opt.near = .5; g.opt.tilt = .5; g.set_opt(q[0], q[1]); await g.wait(.8); await g.snap("swing_%s%d" % [q[0], q[1]])
	g.pad = false; g.straighten(); g.ui.back_to = null; g.set_pause(true); g.ui.open_opts(); g.ui.page(1); await g.wait(.6); await g.snap("swing_opts"); for i in 6: await g.tap(JOY_BUTTON_DPAD_DOWN)
	await g.tap(JOY_BUTTON_DPAD_RIGHT); g.tell("the pad reaches the camera settings", g.opt.tilt > .5, str(g.opt)); g.straighten(); g.ui.page(2); await g.wait(.5); await g.snap("swing_help"); g.pad = true; g.ui.device(); await g.wait(.3); await g.snap("swing_helppad")
static func speed(g: Node) -> void:
	g.campaign(8); g.bot = false; g.god = true; g.opt.full = false; g.opt.vsync = false; g.apply_opt(); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; g.get_window().size = Vector2i(2560, 1600)
	for q in [0, 1, 2, 3]: g.set_quality(q); await g.wait(.8); var n := Engine.get_frames_drawn(); await g.wait(2); print("SPEED yard quality %d fps %d" % [q, (Engine.get_frames_drawn() - n) / 2])
	g.leg = 1; g.enter(9); g.ui.show_only(g.ui.hud); g.chase.start("bird")
	await g.wait(14); for q in [0, 1, 2, 3]: g.set_quality(q); await g.wait(.8); var n := Engine.get_frames_drawn(); await g.wait(2); print("SPEED road quality %d fps %d with %d monsters" % [q, (Engine.get_frames_drawn() - n) / 2, g.horde.mons.size()])
	print(g.get_window().size, g.get_viewport().get_visible_rect().size); g.bot = true

static func ring(g: Node, kinds: Array, far: float) -> Array:
	var o := []; g.horde.mons.clear()
	for i in kinds.size(): var m: Horde.Mon = g.horde.add(kinds[i], g.player.p + Vector2.from_angle(i * TAU / kinds.size()) * far); m.state = "walk"; m.y = 0; m.nap = 0; o.append(m)
	return o
## Hits, numbers and arrows, in all three views.
static func marks(g: Node) -> void:
	await g.arena(); g.opt.numbers = true; g.player.give("rifle", 500); var h: Hits = g.ui.hits; g.player.p = g.level.slide(g.level.centre(0), .6); await g.wait(.3)
	var m: Horde.Mon = ring(g, ["husk"], 3.0)[0]; g.horde.hurt(m, 5, Vector3(1, 0, 0), Vector3(m.p.x, 1, m.p.y), "bullet"); g.tell("others' hits say nothing", h.sums.is_empty() and h.tick == 0)
	g.player.target = m.p; g.player.aim = (m.p - g.player.p).normalized() if "aim" in g.player else Vector2(); g.horde.tally = true; g.player.st().since = 0.0
	g.horde.hurt(m, 7, Vector3(1, 0, 0), Vector3(m.p.x, 1, m.p.y), "bullet"); g.horde.hurt(m, 8, Vector3(1, 0, 0), Vector3(m.p.x, 1, m.p.y), "bullet"); g.horde.tally = false
	g.tell("his do, added up", h.sums.size() == 1 and h.sums.values()[0].n > 10, str(h.sums)); g.tell("mark on the crosshair", h.tick > 0 and not h.fell); await g.snap("marks_hit")
	g.horde.tally = true; g.player.st().since = 0.0; g.horde.hurt(m, 9999, Vector3(1, 0, 0), Vector3(m.p.x, 1, m.p.y), "bullet"); g.horde.tally = false; g.tell("red when it falls", h.fell); await g.snap("marks_kill"); await g.wait(2.5); g.tell("gone again", h.sums.is_empty() and h.tick == 0)
	var all := ring(g, ["husk", "gnawer", "spitter", "husk", "husk", "gnawer", "husk", "brute"], 4.0); for w in 30: g.horde.tally = true; g.horde.hurt(all[w % 8], 9.0 + w, Vector3(1, 0, 0), Vector3(all[w % 8].p.x, 1, all[w % 8].p.y), "bullet"); g.horde.tally = false
	g.tell("one number for each", h.sums.size() == 8, str(h.sums.size())); await g.snap("marks_many"); g.opt.numbers = false
	for v in 3:
		while g.seen() != v: g.next_view(); await g.wait(.1)
		await g.wait(.6); ring(g, ["husk", "husk", "gnawer", "gnawer", "spitter", "husk"], 15.0 if v == 0 else 6.0); await g.get_tree().process_frame; await g.get_tree().process_frame
		g.tell("arrows in view %d" % v, h.shown > 0 and h.shown <= 6, str(h.shown)); await g.snap("marks_view%d" % v)
	g.opt.arrows = false; h.shown = 0; await g.wait(.1); g.tell("arrows can be off", h.shown == 0)
static func press(g: Node, c: int) -> void:
	for on in [true, false]:
		if c > 0: var e := InputEventKey.new(); e.keycode = c; e.physical_keycode = c; e.pressed = on; Input.parse_input_event(e)
		else: var e := InputEventMouseButton.new(); e.button_index = -c; e.pressed = on; e.position = Vector2(5, 5); Input.parse_input_event(e)
		await g.wait(.07)
## Other keys and other buttons, through the menu and in play.
static func binds(g: Node) -> void:
	await g.wait(.5); var u: Ui = g.ui; g.pad = false; g.to_title(); await g.wait(.3); u.open_opts(); u.page(3 - u.leaf); await g.wait(.2); await g.snap("binds_help"); u.open_binds(); await g.wait(.4); await g.snap("binds_keys")
	g.tell("every key is there", u.bind_b.size() == Binds.ACTS.filter(func(a: Array) -> bool: return a[2] != 0).size(), str(u.bind_b.size()))
	u.ask_key("dash"); await g.wait(.1); await g.snap("binds_ask"); await press(g, KEY_X); g.tell("dash on X", Binds.now[0].dash == KEY_X and u.asking == "", u.l.bindn.text)
	u.ask_key("rage"); await press(g, KEY_F); g.tell("they trade places", Binds.now[0].rage == KEY_F and Binds.now[0].use == KEY_C, u.l.bindn.text); await g.snap("binds_trade")
	u.ask_key("nade"); await press(g, -MOUSE_BUTTON_XBUTTON1); g.tell("a mouse button", Binds.now[0].nade == -MOUSE_BUTTON_XBUTTON1)
	u.ask_key("light"); await press(g, KEY_ESCAPE); g.tell("Esc leaves it", Binds.now[0].light == KEY_L and u.asking == "" and u.bindp.visible)
	u.ask_key("light"); await press(g, KEY_F11); g.tell("not a key of the menus", Binds.now[0].light == KEY_L and u.asking == "light"); u.stop_asking("")
	u.ask_key("light"); await press(g, -MOUSE_BUTTON_RIGHT); u.ask_key("up"); await press(g, KEY_I)
	g.tell("written down", g.opt.keys.size() == 6 and Binds.now[0].size() == 27 - 0 or Binds.now[0].size() == u.bind_b.size(), str(g.opt.keys)); var kept: Dictionary = JSON.parse_string(JSON.stringify({k = g.opt.keys})).k; var was: Dictionary = Binds.now[0].duplicate(); Binds.load_(kept, {}); g.tell("the same after a restart", Binds.now[0] == was); g.opt.keys = Binds.own[0]; g.opt.pads = Binds.own[1]
	Binds.load_({dash = 70, up = 70, rage = "x"}, {}); g.tell("a spoiled file does no harm", Binds.now[0].values().size() == u.bind_b.size() and Binds.now[0].up != Binds.now[0].dash); Binds.load_(kept, {}); g.opt.keys = Binds.own[0]; g.opt.pads = Binds.own[1]
	await press(g, KEY_ESCAPE); g.tell("Esc goes back to the options", not u.bindp.visible and u.opts.visible); u.close_opts()
	await g.arena(); g.pad = false; g.god = true; var lit: bool = g.player.dark if "dark" in g.player else false; await g.wait(.3); await g.snap("binds_hud")
	var v: int = g.seen(); await press(g, KEY_V); g.tell("what stayed still works", g.seen() != v); while g.seen() != 0: g.next_view()
	var on := InputEventKey.new(); on.keycode = KEY_I; on.physical_keycode = KEY_I; on.pressed = true; var p: Vector2 = g.player.p; Input.parse_input_event(on); await g.wait(.5); on = on.duplicate(); on.pressed = false; Input.parse_input_event(on); g.tell("walks with the new key", g.player.p.distance_to(p) > .8, str(g.player.p.distance_to(p)))
	p = g.player.p; on = on.duplicate(); on.keycode = KEY_W; on.physical_keycode = KEY_W; on.pressed = true; Input.parse_input_event(on); await g.wait(.4); on = on.duplicate(); on.pressed = false; Input.parse_input_event(on); g.tell("and not with the old one", g.player.p.distance_to(p) < .4, str(g.player.p.distance_to(p)))
	Binds.reset(0); g.tell("back to how it was", Binds.own[0].is_empty() and Binds.now[0].dash == KEY_SPACE and g.opt.keys.is_empty())
	# --- the controller
	g.pad = true; g.to_title(); u.device(); u.open_opts(); u.page(3 - u.leaf); await g.wait(.2); await g.snap("binds_help_pad"); u.open_binds(); await g.wait(.4); await g.snap("binds_pad")
	u.ask_key("view"); await g.tap(JOY_BUTTON_LEFT_SHOULDER); g.tell("LB changes the view", Binds.now[1].view == JOY_BUTTON_LEFT_SHOULDER and Binds.now[1].dash == JOY_BUTTON_LEFT_STICK, u.l.bindn.text)
	u.ask_key("next"); g.joy(JOY_AXIS_TRIGGER_LEFT, 1.0); await g.wait(.1); g.joy(JOY_AXIS_TRIGGER_LEFT, 0.0); await g.wait(.1); g.tell("a trigger can do it too", Binds.now[1].next == Binds.LT and Binds.now[1].nade == JOY_BUTTON_RIGHT_SHOULDER)
	await g.tap(JOY_BUTTON_B); g.tell("B goes back", not u.bindp.visible); u.close_opts(); await g.arena(); g.pad = true; g.player.give("rifle", 90); g.player.give("shotgun", 90); await g.wait(.3); await g.snap("binds_hud_pad")
	v = g.seen(); await g.tap(JOY_BUTTON_LEFT_SHOULDER); g.tell("LB in play", g.seen() != v); while g.seen() != 0: g.next_view()
	var gun: Variant = g.player.cur; g.joy(JOY_AXIS_TRIGGER_LEFT, 1.0); await g.wait(.2); g.joy(JOY_AXIS_TRIGGER_LEFT, 0.0); await g.wait(.1); g.tell("the trigger changes the gun", g.player.cur != gun, "%s %s" % [gun, g.player.cur]); Binds.reset(1)
## Bigger words, other colours, written sounds.
static func read(g: Node) -> void:
	await g.arena(); var u: Ui = g.ui; g.player.give("rifle", 200); g.pad = false
	for s in 3:
		g.set_opt("text", s); g.pad = s == 2; u.device(); u.say("Another wave is coming") if u.has_method("say") else null; ring(g, ["husk", "gnawer", "spitter"], 4.0); await g.wait(.5); await g.snap("read_text%d" % s)
		var S: Vector2 = g.get_viewport().get_visible_rect().size; var r := u.hud.get_global_rect(); g.tell("the picture over the game still fits, %d" % s, r.position.length() < 2 and (r.size * u.hud.scale if r.size.x < S.x - 2 else r.size).distance_to(S) < 4, "%s %s" % [r, S])
		var m: Horde.Mon = g.horde.mons[0]; var a: Vector2 = u.spot_of(Vector3(m.p.x, 1, m.p.y)) * u.big_by; g.tell("things are marked where they are, %d" % s, a.distance_to(g.cam.unproject_position(Vector3(m.p.x, 1, m.p.y))) < 1)
	g.horde.mons.clear(); g.pad = false; u.device(); u.open_opts()
	for p in 6: await g.wait(.15); await g.snap("read_opts%d" % u.leaf); u.page(1)
	u.close_opts(); u.open_binds(); await g.wait(.3); await g.snap("read_binds"); u.close_binds(); u.close_opts(); g.to_title(); await g.wait(.4); await g.snap("read_title"); g.player.cash = 5000; g.to_shop(); await g.wait(.4); await g.snap("read_shop"); g.set_opt("text", 0); await g.arena()
	for i in 3:
		g.set_opt("sight", i); ring(g, ["husk", "nest", "husk"], 5.0)[2].ally = true; g.horde.puddles.append([g.player.p + Vector2(-3, 1), 1.4, 9.0]); g.fx.splat(g.player.p.x - 3, g.player.p.y + 1, 1.4, true, .8)
		for k in 2: var n := Vfx.node("warn"); g.level.add_child(n); n.position = Vector3(g.player.p.x + 2.5 + k * 3, .08, g.player.p.y + 1); n.scale = Vector3.ONE * 1.3; n.set_instance_shader_parameter("age", .3 + k * .6)
		await g.wait(.4); await g.snap("read_sight%d" % i)
	g.set_opt("sight", 0); g.horde.puddles.clear(); Sfx.play("alarm", -40); g.tell("no captions unless asked", u.hits.lines.is_empty()); g.set_opt("captions", true); await g.wait(.3); await g.wait(.3); Sfx.play("alarm", -40); Sfx.hit("roar", g.player.p + Vector2(8, 0), -40); Sfx.hit("it_boss_maw", g.player.p + Vector2(0, -9), -40); g.tell("written down", u.hits.lines.size() == 3, str(u.hits.lines)); await g.wait(.1); await g.snap("read_captions"); await g.wait(3.0); g.tell("and gone", not u.hits.lines.any(func(q: Array) -> bool: return q[0] in ["Alarm", "The Gatekeeper bellows"]), str(u.hits.lines)); g.set_opt("captions", false)

## Blood on walls lies on them, round every corner, and hangs nowhere in the air.
static func gore_walls(g: Node) -> void:
	await g.arena()
	g.player.p = g.level.slide(g.level.centre(0), .6)
	await g.wait(.3)
	var q: Vector2 = g.player.p
	var best := []
	for i in 720:
		var a := q + Vector2.from_angle(i * 2.4) * (.5 + i * .03)
		if g.level.solid(a.x, a.y): continue
		for u: Vector2 in [Vector2(0, -1), Vector2(-1, 0), Vector2(1, 0)]:
			var h: Array = g.level.ray(a, u, 3.0)
			if not h.is_empty() and h[0] < 1.4: best.append([a, u])
		if best.size() > 60: break
	for w: Array in best:
		for k in 3: g.fx.spray(Vector3(w[0].x, 1.3, w[0].y), Vector3(w[1].x, .12, w[1].y), 40, 7.0, false, .55, .09)
	await g.wait(1.5)
	g.tell("walls took blood", g.fx.wall_at != 0, str(best.size()))
	await g.snap("gore_top")
	for v: int in [1, 2]:
		while g.seen() != v:
			g.next_view()
			await g.wait(.1)
		g.player.p = g.level.slide(Vector2(best[0][0]) - Vector2(best[0][1]) * .9, .5)
		await g.wait(.8)
		for i in 5: # along whatever it is he looks at, up to the corner
			var f: Vector3 = -g.cam.global_transform.basis.z
			var u: Vector2 = Vector2(f.x, f.z).normalized().rotated((i - 2) * .22)
			for k in 3: g.fx.spray(Vector3(g.player.p.x, 1.3, g.player.p.y), Vector3(u.x, .12, u.y), 30, 8.0, false, .3, .09)
		await g.wait(1.6)
		await g.snap("gore_view%d" % v)
