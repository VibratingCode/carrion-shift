extends RefCounted
## Uses the map maker the way a person would, plays what comes out, and photographs it.
const P := preload("res://dev/pieces.gd")
const Check := preload("res://dev/check.gd")
static func go(g: Node, what: String) -> void:
	g.bot = false; var k: Node = g.host; await g.wait(1.0)
	match what:
		"maker_set1": await load("res://dev/gallery.gd").go(g, k, [0, 1, 2, 3])
		"maker_set2": await load("res://dev/gallery.gd").go(g, k, [4, 5, 6, 7, 8])
		"maker_set3": await load("res://dev/gallery.gd").go(g, k, [9, 10, 11, 12])
		"maker_set4": await load("res://dev/gallery.gd").go(g, k, [13, 14])
		"maker_ward": await load("res://dev/gallery.gd").round_(g, k, 0, 300, Stage.WARD.keys() + Stage.MOUTHS.keys(), "ward")
		"maker_lobby": await load("res://dev/gallery.gd").round_(g, k, 0, 300, Stage.LOBBY.keys(), "lobby")
		"maker_scene": await load("res://dev/gallery.gd").round_(g, k, 0, 300, Stage.SCENE.keys(), "scene")
		"maker_trace": await load("res://dev/gallery.gd").round_(g, k, 0, 300, Stage.TRACE.keys(), "trace")
		"maker_wild": await load("res://dev/gallery.gd").round_(g, k, 0, 300, Stage.WILD.keys(), "wild")
		"maker_fin": await load("res://dev/gallery.gd").finishes(g, k)
		"maker_r1": await load("res://dev/gallery.gd").round_(g, k, 0, 144)
		"maker_r2": await load("res://dev/gallery.gd").round_(g, k, 144, 300)
		"maker_rx": await load("res://dev/gallery.gd").round_(g, k, 0, 300, "scrubsink optable wheelchair echair painting wmap wmirror scarecrow gramophone ladderdown sandbags roadblock beacon christmas penpost bath trophy bloodfridge drawersm server console vending fridge stove washer jukebox arcade cooler relay coldbank coolunit locker_ loo books piano wardrobe bar terminal powerpost tallclock altar safe pencrate pencryo liftcab wash workbench mailbox transformer locker blackboard hearth incubator dumpster zonesign wtelly stairup".split(" "))
		"maker_steps": await load("res://dev/gallery.gd").steps(g, k, [0, 8, 7, 2])
		"maker_look": await look(g, k)
		"maker_draw": await draw_(g, k)
		"maker_play": await play(g, k)
		"maker_boss1": await bosses(g, k, Made.BOSSES.slice(0, 3))
		"maker_boss2": await bosses(g, k, Made.BOSSES.slice(3))
		"maker_save": await save(g, k)
		"maker_pad": await pad(g, k)
		"maker_place", "maker_floors", "maker_haz", "maker_story", "maker_shots", "maker_ex", "maker_camp", "maker_old", "maker_group", "maker_never", "maker_sides", "maker_pets", "maker_world", "maker_eyes", "maker_chase", "maker_turns", "maker_ed", "maker_guns", "maker_speed", "maker_mine", "maker_climb", "maker_ride", "maker_fall", "maker_climb2", "maker_ride2": await load("res://dev/trial2.gd").go(g, k, what)
		"maker_out", "maker_keep", "maker_rooms", "maker_sky", "maker_walk", "maker_paint", "maker_mouths", "maker_solid", "maker_still", "maker_every1", "maker_every2", "maker_every3", "maker_every4", "maker_every5", "maker_every6", "maker_buttons", "maker_time": await load("res://dev/trial3.gd").go(g, k, what)
		"maker_w0", "maker_w1", "maker_w2", "maker_w3", "maker_w4", "maker_w5", "maker_w6", "maker_w7", "maker_w8", "maker_w9", "maker_w10", "maker_w11": await load("res://dev/gallery.gd").world(g, k, int(what.substr(7)))
		"maker_desk", "maker_skies", "maker_bars", "maker_places1", "maker_places2", "maker_places3", "maker_windows": await load("res://dev/trial4.gd").go(g, k, what)
		"maker_seen", "maker_smoke", "maker_own", "maker_kinds", "maker_pose", "maker_faux", "maker_bare", "maker_mag": await load("res://dev/trial5.gd").go(g, k, what)
		"maker_a": await places(g, k, [0, 1, 2, 3, 4])
		"maker_b": await places(g, k, [7, 8, 5, 6, 10])
		"maker_c": await places(g, k, [11, 12, 13, 14, 15, 16])
static func stroke(k: Node, a: Vector2, b: Vector2) -> void:
	k.hover = a; k.press(a); for i in 6: k.hover = a.lerp(b, (i + 1) / 6.0); k.drag(k.hover)
	k.release(b)
static func thing(k: Node, id: String, p: Vector2, more := {}) -> Dictionary:
	var t := P.make(id, p)
	if not more.has("hard"): t.erase("hard") # these tests are about other things
	t.merge(more, true); k.m.things.append(t); return t
## A map with a bit of everything on it.
static func sample(k: Node) -> void:
	k.fresh_map(Made.blank(), "Cold storage"); k.use("wipe"); for y in 40: for x in 40: k.grid[x + y * 40] = " ".unicode_at(0)
	var lay := func(i: int, x: int, y: int) -> void: k.pick_room(P.stamp(i)); k.put_stamp((Vector2(x, y) + Vector2(int(k.stamp.w) / 2, int(k.stamp.h) / 2) + Vector2(.5, .5)) * 2)
	lay.call(0, 3, 29); lay.call(1, 13, 26); lay.call(7, 13, 14); lay.call(8, 27, 24); lay.call(12, 1, 15); lay.call(13, 29, 4); lay.call(6, 14, 1)
	for r in [Rect2i(7, 37, 13, 2), Rect2i(18, 36, 3, 2), Rect2i(27, 31, 1, 2), Rect2i(19, 25, 3, 2), Rect2i(12, 20, 2, 2), Rect2i(27, 20, 6, 3), Rect2i(31, 10, 3, 14), Rect2i(19, 13, 3, 2)]: for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x): k.grid[x + y * 40] = ".".unicode_at(0)
	k.m.start = [16, 64]; k.m.exit = [40, 9]; k.stamp = {}
	thing(k, "w_shotgun", Vector2(12, 66)); thing(k, "med", Vector2(11, 63)); thing(k, "husk", Vector2(40, 61), {n = 3}); thing(k, "gnawer", Vector2(47, 63), {n = 6, wake = 0}); thing(k, "brute", Vector2(40, 40)); thing(k, "bather", Vector2(35, 36)); thing(k, "bather", Vector2(47, 45)); thing(k, "clerk", Vector2(60, 63), {n = 4}); thing(k, "stocker", Vector2(66, 63))
	thing(k, "door", Vector2(41, 26), {q = [19, 13, 3, 1], c = "red", p = [41, 27]}); thing(k, "card", Vector2(64, 14), {c = "red"}); thing(k, "door", Vector2(65, 22), {q = [31, 10, 3, 1], c = "blue", p = [65, 21]}); thing(k, "zone", Vector2(66, 60), {q = [28, 25, 10, 9], p = [66, 59], waves = 2, mobs = [["clerk", 5], ["skitter", 3]], lock = true, opens = "blue", say = "The store is closed"})
	thing(k, "text", Vector2(16, 68), {say = "GO BACK", s = 1.5}); thing(k, "body", Vector2(18, 61)); thing(k, "blood", Vector2(18, 61), {s = 1.6}); thing(k, "fire", Vector2(8, 34)); thing(k, "light", Vector2(8, 40), {c = "ff3820", e = 6.0, f = 1}); thing(k, "car", Vector2(37, 75), {r = 90}); thing(k, "portal", Vector2(5, 33), {c = "blue"}); thing(k, "portal", Vector2(65, 26), {c = "blue"})
	k.act(func() -> void: pass); k.changed(); k.use("brush"); k.desk.panel()
static func look(g: Node, k: Node) -> void:
	await g.snap("mk_0"); sample(k); await g.wait(1.2); g.tell("faults are only small", k.faults.all(func(q: Array) -> bool: return q[0] < 2), str(k.faults)); await g.wait(3.0); await g.snap("mk_1"); g.report("editor"); print("rebuild ms ", k.built_ms)
	for i in P.TABS.size(): k.tab = i; k.desk.tray(); await g.wait(.3); await g.snap("mk_tab%d" % i)
	k.want_far = 100; k.over_top = true; await g.wait(1); await g.snap("mk_top"); k.over_top = false; k.want_far = 22; k.want_at = Vector2(64, 58); await g.wait(1)
	k.use("pick"); k.sel = [k.m.things.filter(func(t: Dictionary) -> bool: return t.k == "zone")[0]]; k.desk.panel(); await g.wait(.4); await g.snap("mk_zone")
	k.sel = [k.m.things.filter(func(t: Dictionary) -> bool: return t.k == "clerk")[0]]; k.desk.panel(); await g.wait(.4); await g.snap("mk_mob")
	k.bright = false; k.mood(); k.sel = []; k.desk.panel(); k.want_at = Vector2(40, 40); k.want_far = 40; await g.wait(1); await g.snap("mk_dark"); k.bright = true; k.mood()
	k.store(k.dir() + "/cold-storage.json", k.text())
	k.desk.menu(); await g.wait(.4); await g.snap("mk_menu"); k.desk.open_maps(); await g.wait(.4); await g.snap("mk_open"); k.desk.new_map(); await g.wait(.4); await g.snap("mk_new"); k.desk.help(); await g.wait(.4); await g.snap("mk_help"); k.desk.shut()
	k.pick_room(P.stamp(1)); k.hover = Vector2(60, 30); await g.wait(.3); await g.snap("mk_stamp"); while k.desk.pic_view != null: await g.get_tree().process_frame
	var none := []
	for i in P.TABS.size(): for q: Array in P.tab(i): if i > 0 and not k.desk.pics.has(q[0]): none.append(q[0])
	g.tell("pictures of everything", none.is_empty(), str(none))
static func draw_(g: Node, k: Node) -> void:
	k.fresh_map(Made.blank(), "T"); k.undo_.clear(); await g.wait(.5); var at := func(x: int, y: int) -> String: return char(k.grid[x + y * 40])
	var C := func(x: float, y: float) -> Vector2: return Vector2(x + .5, y + .5) * 2
	k.choose("#"); k.use("brush"); stroke(k, C.call(14, 14), C.call(20, 14)); g.tell("paint", range(14, 21).all(func(x: int) -> bool: return at.call(x, 14) == "#"))
	k.undo(); g.tell("undo", at.call(16, 14) == "."); k.redo(); g.tell("redo", at.call(16, 14) == "#")
	k.choose("~"); k.use("box"); stroke(k, C.call(14, 16), C.call(17, 19)); g.tell("box", at.call(14, 16) == "~" and at.call(17, 19) == "~" and at.call(18, 19) == "."); await g.wait(.3); g.tell("water is water", g.level.pool(C.call(15, 17)) and g.level.surf != null)
	k.choose("."); k.use("frame"); stroke(k, C.call(2, 2), C.call(8, 8)); g.tell("room", at.call(2, 2) == "#" and at.call(5, 5) == "." and at.call(8, 5) == "#")
	k.choose("R"); k.use("line"); stroke(k, C.call(20, 20), C.call(24, 20)); g.tell("line", at.call(22, 20) == "R"); k.choose("#"); k.use("fill"); stroke(k, C.call(15, 17), C.call(15, 17)); g.tell("fill", at.call(14, 16) == "#" and at.call(17, 19) == "#" and at.call(18, 18) == ".")
	k.mirror = 3; k.use("brush"); stroke(k, C.call(13, 24), C.call(13, 24)); g.tell("mirror", at.call(26, 24) == "#" and at.call(13, 15) == "#" and at.call(26, 15) == "#"); k.mirror = 0
	k.choose("husk"); stroke(k, C.call(22, 24), C.call(22, 24)); g.tell("monster", k.m.things.size() == 1 and k.m.things[0].k == "husk"); k.choose("barrel"); k.use("scatter"); k.size = 3; stroke(k, C.call(20, 17), C.call(26, 18)); k.use("brush"); g.tell("scatter", k.m.things.size() > 4, str(k.m.things.size())); k.size = 1
	var n: int = k.m.things.size(); k.use("pick"); stroke(k, C.call(22, 24), C.call(20, 26)); await g.wait(.2); g.tell("move", Made.v2(k.m.things[0].p).distance_to(C.call(20, 26)) < .5, str(k.m.things[0].p)); k.set_all("n", 5); g.tell("change", int(k.m.things[0].n) == 5); k.twin(); g.tell("another", k.m.things.size() == n + 1); k.bin_sel(); g.tell("take away", k.m.things.size() == n)
	k.use("copy"); stroke(k, C.call(13, 13), C.call(17, 19)); g.tell("copied", k.stamp.get("w", 0) == 5 and k.stamp.h == 7); k.spin(1); g.tell("turned", k.stamp.w == 7 and k.stamp.h == 5); k.hover = C.call(33, 33); stroke(k, k.hover, k.hover); g.tell("put down", at.call(30, 32) != " " or at.call(34, 34) != " ")
	k.use("wipe"); stroke(k, C.call(15, 17), C.call(15, 17)); g.tell("erase", at.call(15, 17) == " ")
	k.choose("zone"); stroke(k, C.call(19, 16), C.call(22, 18)); g.tell("zone", k.m.things[-1].k == "zone" and k.m.things[-1].q == [19, 16, 4, 3], str(k.m.things[-1])); k.choose("door"); stroke(k, C.call(5, 5), C.call(5, 5)); g.tell("door fills the gap", k.m.things[-1].k == "door" and Made.rect(k.m.things[-1]).get_area() > 1, str(k.m.things[-1].q))
	for i in 60: k.undo()
	g.tell("undo to the start", k.m.things.is_empty() and at.call(16, 14) == "." and k.undo_.is_empty()); for i in 60: k.redo()
	g.tell("redo to the end", k.m.things[-1].k == "door")
	# by hand: a real mouse, on real buttons
	k.fresh_map(Made.blank(), "T"); k.over_top = true; k.want_far = 60; await g.wait(1); var box: Slab = k.desk.tool_b.box; await click(g, box.get_global_rect().get_center()); g.tell("a click picks the tool", k.tool == "box"); await click(g, k.desk.groups[1].get_global_rect().get_center()); await click(g, k.desk.tabs[23].get_global_rect().get_center()); g.tell("and the tab", k.tab == 23); await click(g, k.desk.groups[4].get_global_rect().get_center()); await click(g, k.desk.groups[1].get_global_rect().get_center()); g.tell("a group remembers its tab", k.tab == 23); await click(g, k.desk.tabs[2].get_global_rect().get_center()); await click(g, k.desk.card_b.gnawer.get_global_rect().get_center()); g.tell("and the piece", k.piece == "gnawer" and k.tool == "brush")
	var s: Vector2 = g.cam.unproject_position(Vector3(37, 0, 41)); await click(g, s); g.tell("and puts it down", k.m.things.size() == 1 and Made.v2(k.m.things[0].p).distance_to(Vector2(37, 41)) < .6, str(k.m.things)); await key(g, KEY_Z, true); g.tell("ctrl z", k.m.things.is_empty()); await key(g, KEY_L); g.tell("keys pick tools", k.tool == "line")
	await key(g, KEY_6); g.tell("a number opens a group", k.tab == 28); await key(g, KEY_6); g.tell("and again the next tab", k.tab == 14); await key(g, KEY_1); g.tell("one is the ground", k.tab == 0); k.choose("#"); k.use("brush"); var a: Vector2 = g.cam.unproject_position(Vector3(33, 0, 33)); var b: Vector2 = g.cam.unproject_position(Vector3(45, 0, 33)); await drag(g, a, b); g.tell("dragging paints", char(k.grid[19 + 16 * 40]) == "#" and char(k.grid[21 + 16 * 40]) == "#"); await g.wait(.3); await g.snap("mk_drawn")
	for q in [["room", P.stamp(7)], ["husk", null], ["R", null]]:
		if q[1] != null: k.pick_room(q[1])
		else: k.choose(q[0])
		await say_mouse(g, g.cam.unproject_position(Vector3(40, 0, 42)), 0, false); await g.wait(.3); g.tell("shows %s first" % q[0], k.ghost.multimesh.visible_instance_count > 0 or q[0] == "husk", str(k.ghost.multimesh.visible_instance_count)); await g.snap("mk_g_" + q[0])
	k.stamp = {}; k.choose("#"); k.use("brush")
	await click(g, a, MOUSE_BUTTON_RIGHT); g.tell("the right button erases", char(k.grid[16 + 16 * 40]) == " "); k.desk.panel(); await g.wait(.1)
	k.desk.page = "rules"; k.desk.panel(); await g.wait(.1); var before: String = k.m.rules.goal; var row: Slab = k.desk.rows.get_children().filter(func(q: Node) -> bool: return q is Slab and q.cap.text == "To win")[0]; await click(g, row.get_global_rect().end - Vector2(20, 17)); g.tell("settings change", k.m.rules.goal != before, k.m.rules.goal)
static func say_mouse(g: Node, p: Vector2, b: int, on: bool, held := 0) -> void:
	var f := func(q: Vector2) -> Vector2: return g.get_viewport().get_screen_transform() * q
	var mv := InputEventMouseMotion.new(); mv.position = f.call(p); mv.global_position = mv.position; mv.relative = Vector2(3, 0); mv.button_mask = held; Input.parse_input_event(mv); await g.get_tree().process_frame
	if b: var e := InputEventMouseButton.new(); e.position = f.call(p); e.global_position = e.position; e.button_index = b; e.pressed = on; e.button_mask = (1 if b == 1 else 2) if on else 0; Input.parse_input_event(e); await g.get_tree().process_frame
static func click(g: Node, p: Vector2, b := MOUSE_BUTTON_LEFT) -> void: await say_mouse(g, p, 0, false); await g.wait(.08); await say_mouse(g, p, b, true); await say_mouse(g, p, b, false); await g.wait(.12)
static func drag(g: Node, a: Vector2, b: Vector2) -> void:
	await say_mouse(g, a, 1, true); for i in 8: await say_mouse(g, a.lerp(b, (i + 1) / 8.0), 0, true, 1)
	await say_mouse(g, b, 1, false); await g.wait(.1)
static func key(g: Node, c: Key, ctrl := false) -> void:
	for on in [true, false]: var e := InputEventKey.new(); e.keycode = c; e.physical_keycode = c; e.ctrl_pressed = ctrl; e.pressed = on; Input.parse_input_event(e); await g.wait(.06)
static func walk(g: Node, p: Vector2, t := .5) -> void: g.player.p = p; g.focus = Vector3(p.x, 0, p.y); await Tour.wait(g, t)
static func clean(g: Node) -> void: for m: Horde.Mon in g.horde.mons.duplicate(): if m.kind != "part" and not m.dead: g.horde.hurt(m, 99999, Vector3(0, .3, 1), Vector3(m.p.x, 1, m.p.y), "blast")
static func play(g: Node, k: Node) -> void:
	sample(k); await g.wait(.5); g.god = true; k.play(); await Tour.wait(g, 1.2); var M: Made = g.made; g.tell("it plays", g.state == "play" and M.on and g.level.start.distance_to(g.player.p) < 1.5); g.tell("he has what the map gives him", g.player.own.has("shotgun") and g.player.own.has("rattler")); await g.snap("mp_start")
	g.tell("they wait", g.horde.mons.any(func(m: Horde.Mon) -> bool: return m.nap > 0) and g.nests == 2, "%d" % g.horde.mons.size()); g.tell("the goal says so", g.goal_text().contains("nest"), g.goal_text()); g.tell("the red door is shut", g.level.solid(41, 27))
	await walk(g, Vector2(40, 64), 2.0); g.tell("until they notice", g.horde.stats.get("woke", 0) > 0 or g.horde.mons.any(func(m: Horde.Mon) -> bool: return m.nap <= 0)); await g.snap("mp_hall"); clean(g)
	await walk(g, Vector2(41, 30), .8); g.tell("no card, no way through", g.level.solid(41, 27)); await walk(g, Vector2(64, 59), 1.2); g.tell("the zone shuts", not g.level.closed.is_empty() and M.zones[0].state == 1, str(M.zones[0].state)); await g.snap("mp_zone"); var w := 0
	for i in 30: clean(g); await Tour.wait(g, .5); w = maxi(w, M.zones[0].wave); if M.zones[0].state == 2: break
	g.tell("both waves came, then it opens", w == 2 and M.zones[0].state == 2 and g.level.closed.is_empty(), "%d waves" % w); await Tour.wait(g, 1); g.tell("the blue door opened with it", not g.level.solid(65, 21))
	await walk(g, Vector2(64, 14), .5); g.tell("the card", M.got.has("red")); await walk(g, Vector2(41, 29.3), 1.2); g.tell("opens the red door", not g.level.solid(41, 27)); await g.snap("mp_door")
	await walk(g, Vector2(5, 33), .4); g.tell("the portal", g.player.p.distance_to(Vector2(65, 26)) < 3, str(g.player.p)); await Tour.wait(g, .5); await g.snap("mp_portal")
	await walk(g, Vector2(8, 38), .6); await g.snap("mp_nest"); clean(g); await Tour.wait(g, 1.5); g.tell("the exit opens", g.exit_open and g.nests == 0, g.goal_text()); await walk(g, Vector2(40, 9), 1.0); g.tell("and he is out", g.state == "end"); await g.wait(.8); await g.snap("mp_end")
	g.retry(); await Tour.wait(g, .5); g.tell("play it again", g.state == "play" and g.nests == 2); g.set_pause(true); await g.wait(.5); await g.snap("mp_pause"); g.set_pause(false); await walk(g, Vector2(40, 60), .6); await walk(g, Vector2(42, 42), .6); await key(g, KEY_F5); await g.wait(1.0); g.tell("F5 brings you back", g.state == "make" and k.last_run.track.size() > 2); await g.snap("mp_back")
	k.hover = Vector2(64, 60); k.play(true); await Tour.wait(g, .3); g.tell("from the cursor", g.player.p.distance_to(Vector2(64, 60)) < 2); g.god = false; for v in [1, 2]: g.opt.view = v; await Tour.wait(g, .6); await g.snap("mp_v%d" % v)
	g.opt.view = 0; g.player.hurt(9999, g.player.p + Vector2(1, 0)); await g.wait(5); g.tell("dying ends it", g.state == "end"); g.to_title(); await g.wait(.6); g.tell("and shows where", k.last_run.dead); await g.snap("mp_died")
	for goal in ["kill", "hold", "reach", "none"]:
		k.m.rules.goal = goal; k.m.rules.secs = 2; g.god = true; k.play(); await Tour.wait(g, .8); g.tell("goal " + goal, g.exit_open == (goal == "reach"), g.goal_text()); if goal == "hold": await Tour.wait(g, 2.2); g.tell("held", g.exit_open)
		g.to_title(); await g.wait(.3)
static func bosses(g: Node, k: Node, list: Array) -> void:
	g.god = true
	for b: String in list:
		var m := Made.blank(); m.exit = null; k.fresh_map(m, b); k.act(func() -> void: thing(k, b, Vector2(40, 32))); await g.wait(.2); k.play(); await Tour.wait(g, .5); g.tell("waits", g.boss == null, g.goal_text()); await walk(g, Vector2(40, 42), 2.4); var up: bool = g.boss != null and g.boss.kind == b; await g.snap("mp_b_" + b)
		await Tour.wait(g, 1.5); if g.boss: g.horde.kill(g.boss, 999, Vector3(0, 0, 1), "bullet")
		await Tour.wait(g, 5.5); g.tell("boss " + b, up and g.state == "end", "%s %s" % [up, g.state]); g.to_title(); await g.wait(.3)
static func save(g: Node, k: Node) -> void:
	for f: String in k.maps(): DirAccess.remove_absolute(f)
	sample(k); var was: String = k.text(); g.tell("knows it is not saved", k.unsaved()); var did: bool = k.save(); g.tell("saves", did and not k.unsaved(), "%s, %s, <%s>" % [did, k.unsaved(), k.m.name]); g.tell("one file", k.maps().size() == 1 and k.maps()[0].ends_with("cold-storage.json"), str(k.maps())); k.fresh_map(Made.blank()); g.tell("opens", k.open(k.maps()[0]) and k.m.name == "Cold storage"); g.tell("over a saved one", k.m.things.size() > 9); g.tell("nothing lost", JSON.stringify(Made.mend(JSON.parse_string(was))) == JSON.stringify(Made.mend(JSON.parse_string(k.text()))))
	k.save(true); g.tell("save as another", k.maps().size() == 2, str(k.maps())); k.m.things.clear(); k.keep(); var old: Dictionary = Made.read(k.dir() + "/last.json"); g.tell("what you were doing is kept", old.name == "Cold storage" and old.things.is_empty()); k.bin(k.maps()[0]); g.tell("bin", k.maps().size() == 1)
	k.use("copy"); k.stamp = k.lift(Rect2i(12, 12, 6, 6)); var n: int = k.rooms().size(); k.keep_room(); g.tell("your own room", k.rooms().size() == n + 1); for q: Dictionary in k.rooms(): if q.has("file"): DirAccess.remove_absolute(q.file)
	g.tell("rubbish is not a map", Made.read("res://project.godot").is_empty()); var junk := Made.mend({tiles = "x~#", start = 4, things = [{}, {k = "husk", p = [3, 3]}, 7], rules = 3, theme = 99}); g.tell("a broken one is mended", junk.tiles.length() == 1600 and junk.things.size() == 1 and junk.theme == 0)
	for t in [["exit", func(m: Dictionary) -> void: m.exit = [2.5, 2.5], "exit"], ["no way", func(m: Dictionary) -> void: m.tiles = m.tiles.substr(0, 20 * 40) + "#".repeat(40) + m.tiles.substr(21 * 40), "Nobody"], ["no goal", func(m: Dictionary) -> void: m.exit = null, "no way to win"], ["door", func(m: Dictionary) -> void: m.things = [P.make("door", Vector2(40, 40))]; m.things[0].q = [12, 20, 16, 1], "Nobody"]]:
		var m := Made.blank(); t[1].call(m); var r := Check.run(m); g.tell("notices: " + t[0], not r.is_empty() and r.any(func(q: Array) -> bool: return q[1].contains(t[2])), str(r))
static func pad(g: Node, k: Node) -> void:
	k.fresh_map(Made.blank(), "Pad"); g.set_pad(true); await g.wait(.5);
	k.want_at = Vector2(37, 41); k.at = k.want_at; k.choose("#"); await g.wait(.3); await g.tap(JOY_BUTTON_A); await g.wait(.2); g.tell("A paints", char(k.grid[18 + 20 * 40]) == "#"); await g.tap(JOY_BUTTON_LEFT_SHOULDER); g.tell("LB undoes", char(k.grid[18 + 20 * 40]) == "."); await g.tap(JOY_BUTTON_RIGHT_SHOULDER); g.tell("RB redoes", char(k.grid[18 + 20 * 40]) == "#")
	g.joy(JOY_AXIS_LEFT_X, 1.0); await g.wait(.4); g.joy(JOY_AXIS_LEFT_X, 0.0); g.tell("the stick moves", k.want_at.distance_to(Vector2(37, 41)) > 2); await g.tap(JOY_BUTTON_DPAD_UP); g.tell("up changes the kind", k.tab == 7); g.joy(JOY_AXIS_TRIGGER_RIGHT, 1.0); await g.wait(.2); g.joy(JOY_AXIS_TRIGGER_RIGHT, 0.0); await g.wait(.1); g.tell("RT opens the next group, once", k.tab == 2, str(k.tab)); g.joy(JOY_AXIS_TRIGGER_LEFT, 1.0); await g.wait(.2); g.joy(JOY_AXIS_TRIGGER_LEFT, 0.0); await g.wait(.1); g.tell("LT goes back", P.group(k.tab) == 0, str(k.tab)); k.desk.to_tab(1); k.choose("barrel"); await g.tap(JOY_BUTTON_DPAD_RIGHT); g.tell("right changes the piece", k.piece == "crate", k.piece); k.want_at = Vector2(42, 36); k.at = k.want_at; await g.wait(.2); await g.tap(JOY_BUTTON_A); g.tell("and puts it down", k.m.things.size() == 1)
	await g.tap(JOY_BUTTON_DPAD_DOWN); g.tell("down changes the tool", k.tool == "box", k.tool); await g.tap(JOY_BUTTON_X); await g.wait(.2); g.tell("X changes a thing", k.sel.size() == 1 and k.desk.held and g.get_viewport().gui_get_focus_owner() is Slab); await g.snap("mk_pad"); await g.tap(JOY_BUTTON_DPAD_DOWN); await g.tap(JOY_BUTTON_DPAD_RIGHT); g.tell("right turns it", int(k.m.things[0].r) == 15, str(k.m.things[0].r)); await g.tap(JOY_BUTTON_B); g.tell("B goes back", not k.desk.held)
	await g.tap(JOY_BUTTON_BACK); await g.wait(.2); g.tell("menu", k.desk.busy()); await g.tap(JOY_BUTTON_DPAD_DOWN); await g.tap(JOY_BUTTON_A); await g.wait(.6); g.tell("the menu works", g.state == "play", g.state); await g.tap(JOY_BUTTON_START); g.tell("pause", g.state == "pause"); g.set_pause(false); g.to_title(); await g.wait(.3); await g.tap(JOY_BUTTON_START); await g.wait(.3); g.tell("Start plays", g.state == "play")
static func places(g: Node, k: Node, list: Array) -> void:
	g.god = true
	for th: int in list:
		k.fresh_map(Check.from_game(g, th, 11 + th), "P"); await g.wait(.8); var bad: Array = k.faults.filter(func(q: Array) -> bool: return q[0] == 2); g.tell("%s comes out whole" % Level.THEMES[th].name, bad.is_empty() and k.m.things.size() > 5, "%d things %s" % [k.m.things.size(), bad]); await g.snap("pl_%d" % th); print("rebuild ms ", k.built_ms)
		var m := Made.blank(); m.theme = th; m.start = [41, 41]; k.fresh_map(m, "E"); k.pick_room(P.stamp(10)); k.hover = Vector2(40, 40); k.act(func() -> void: k.put_stamp(Vector2(40, 40)); k.grid[14 + 26 * 40] = "~".unicode_at(0); k.grid[15 + 26 * 40] = "~".unicode_at(0); k.grid[14 + 25 * 40] = "R".unicode_at(0); k.grid[15 + 14 * 40] = "P".unicode_at(0); thing(k, "car", Vector2(25, 45)))
		var stand := Vector2(); for i in 1600: if k.grid[i] == 46 and Vector2(i % 40, i / 40).distance_to(Vector2(19, 21)) < stand.distance_to(Vector2(39, 43)) / 2: stand = Vector2(i % 40 + .5, i / 40 + .5) * 2
		k.act(func() -> void: k.m.start = [stand.x, stand.y])
		k.use("brush"); await g.wait(.4); await g.snap("pm_%d" % th); k.play(); await Tour.wait(g, 1.0); await walk(g, stand, .8); g.tell("and plays", g.state == "play"); await g.snap("pp_%d" % th); g.opt.view = 1; g.look = Vector2(2.6, -.05); await Tour.wait(g, .6); await g.snap("pv_%d" % th); g.opt.view = 0; g.report("p%d" % th); g.to_title(); await g.wait(.2)
