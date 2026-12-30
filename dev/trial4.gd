extends RefCounted
const T2 := preload("res://dev/trial2.gd")
## The fourth part: the interface itself, by hand.
const P := preload("res://dev/pieces.gd")
const Check := preload("res://dev/check.gd")
const Trial := preload("res://dev/trial.gd")
const Samples := preload("res://dev/samples.gd")
static func go(g: Node, k: Node, what: String) -> void:
	match what:
		"maker_desk": await desk(g, k)
		"maker_skies": await skies(g, k)
		"maker_bars": await bars(g, k)
		"maker_places1": await places(g, k, 0, 6)
		"maker_places2": await places(g, k, 6, 11)
		"maker_places3": await places(g, k, 11, 16)
		"maker_windows": await windows(g, k)
static func mid(c: Control) -> Vector2: return c.get_global_rect().get_center()
static func rest(g: Node, c: Control) -> void:
	await Trial.say_mouse(g, mid(c), 0, false)
	await g.wait(.8)
static func row(k: Node, t: String) -> Slab:
	var o: Array = k.desk.rows.get_children().filter(func(q: Node) -> bool: return q is Slab and q.cap.text == t)
	return o[0] if not o.is_empty() else null
static func wheel(g: Node, p: Vector2, n: int) -> void:
	for i in n:
		for on in [true, false]:
			var e := InputEventMouseButton.new()
			e.position = g.get_viewport().get_screen_transform() * p
			e.global_position = e.position
			e.button_index = MOUSE_BUTTON_WHEEL_DOWN
			e.pressed = on
			Input.parse_input_event(e)
		await g.get_tree().process_frame
static func desk(g: Node, k: Node) -> void:
	var d: Control = k.desk
	k.fresh_map(Samples.make("street"), "Saint Orla")
	k.want_at = Vector2(40, 42)
	k.want_far = 60
	await g.wait(4)
	await g.snap("dk_1")
	# every tool, every group
	var off := []
	for id: String in d.tool_b:
		await Trial.click(g, mid(d.tool_b[id]))
		if k.tool != id: off.append(id)
	g.tell("every tool answers to a click", off.is_empty(), str(off))
	await rest(g, d.tool_b.scatter)
	await g.snap("dk_tip")
	off = []
	for j in P.GROUPS.size():
		await Trial.click(g, mid(d.groups[j]))
		await g.get_tree().process_frame
		if P.group(k.tab) != j: off.append(P.GROUPS[j][0])
		for i: int in d.tabs.keys():
			if not d.bottom.get_global_rect().encloses(d.tabs[i].get_global_rect()): off.append("%s sticks out" % P.TABS[i])
	g.tell("every group too, and no tab sticks out", off.is_empty(), str(off))
	# a card: the tip, the pick, the wheel
	await Trial.click(g, mid(d.groups[4]))
	await g.wait(.3)
	var ids: Array = d.card_b.keys()
	await rest(g, d.card_b[ids[5]])
	g.tell("a card shows a big picture of itself", d.tip.visible)
	await g.snap("dk_card")
	await Trial.click(g, mid(d.card_b[ids[5]]))
	g.tell("a card is picked", k.piece == ids[5], k.piece)
	await wheel(g, mid(d.card_b[ids[5]]), 4)
	await g.wait(.2)
	g.tell("the wheel scrolls the pieces", d.scroll.scroll_vertical > 0, str(d.scroll.scroll_vertical))
	# the pages on the right
	for q: Array in d.PAGES:
		await Trial.click(g, mid(d.side_b[q[0]]))
		await g.wait(.2)
		g.tell("page " + q[1], d.page == q[0] and d.rows.get_child_count() > 1)
		await g.snap("dk_page_" + q[0])
	await Trial.click(g, mid(d.side_b.look))
	await g.wait(.1)
	var was := JSON.stringify(k.m)
	for r: Node in d.rows.get_children():
		if r is Slab: await wheel(g, r.get_global_rect().end - Vector2(20, 17), 2)
	g.tell("the wheel changes nothing", JSON.stringify(k.m) == was)
	# a list
	var pl := row(k, "Place")
	var up: Node = pl
	while not up is ScrollContainer: up = up.get_parent()
	up.scroll_vertical = 0 # the wheel above has scrolled it away
	await g.wait(.2)
	pl = row(k, "Place")
	await Trial.click(g, pl.get_global_rect().end - Vector2(80, 17))
	await g.wait(.3)
	g.tell("the middle of a value opens the list", is_instance_valid(d.pop_))
	await g.snap("dk_list")
	var L: Array = d.pop_.find_children("*", "Slab", true, false).filter(func(q: Node) -> bool: return q is Slab)
	if L.is_empty():
		for q: Node in d.pop_.find_children("*", "Button", true, false): L.append(q)
	await Trial.click(g, mid(L[2]))
	await g.wait(.3)
	g.tell("and picks from it", Level.THEMES[k.m.theme].name == L[2].cap.text if is_instance_valid(L[2]) else k.m.theme == Made.PLACES[2], str(k.m.theme))
	k.undo()
	# a thing
	k.use("pick")
	k.sel = [k.m.things.filter(func(t: Dictionary) -> bool: return Horde.KIND.has(t.k))[0]]
	d.panel()
	await g.wait(.3)
	await g.snap("dk_thing")
	k.sel = []
	d.panel()
	# what you see
	var see: Slab = d.check_b.get_parent().get_child(0)
	await Trial.click(g, mid(see))
	await g.wait(.3)
	await g.snap("dk_view")
	await Trial.click(g, Vector2(800, 700))
	await g.wait(.2)
	g.tell("a click elsewhere shuts it", not is_instance_valid(d.pop_))
	# the search
	await Trial.key(g, KEY_SLASH)
	g.tell("/ goes to the search", d.find_.has_focus())
	d.find_.text = "bed"
	d.find_.text_changed.emit("bed")
	await g.wait(.3)
	g.tell("it finds beds", d.card_b.size() > 2, str(d.card_b.size()))
	await g.snap("dk_find")
	d.find_.release_focus()
	d.to_group(0)
	# more room
	d.fold()
	await g.wait(.3)
	g.tell("the pieces fold away", not d.bottom.visible)
	k.choose("sofa")
	k.use("brush")
	await g.wait(.2)
	await g.snap("dk_fold")
	d.fold()
	d.menu()
	await g.wait(.5)
	await g.snap("dk_menu")
	d.shut()
	for q: Array in [["dk_new", d.new_map], ["dk_help", d.help], ["dk_floors", d.floors]]:
		q[1].call()
		await g.wait(.5)
		await g.snap(q[0])
		d.shut()
## One open map to try things on: he has a gun, nothing has to be done.
static func bare(k: Node, theme: int, add: Callable, floor_ := Rect2i(12, 12, 16, 16)) -> void:
	T2.fresh(k, floor_)
	k.act(func() -> void:
		k.m.theme = theme
		k.m.exit = null
		k.m.rules.goal = "none"
		k.m.rules.kit = 1
		k.m.start = [40.0, 52.0]
		add.call(k.m))
static func at(id: String, r: Rect2i, more := {}) -> Dictionary:
	var t := P.make(id, (Vector2(r.position) + Vector2(r.size) / 2) * 2)
	t.q = [r.position.x, r.position.y, r.size.x, r.size.y]
	t.merge(more, true)
	return t
## Skies, hours and ceilings.
static func skies(g: Node, k: Node) -> void:
	# a facility with no ceiling, one roofed room in it
	bare(k, 0, func(m: Dictionary) -> void:
		m.open = true
		m.tall = 4.0
		m.sky = 13
		m.hour = 18.0
		m.things.append(at("ceil", Rect2i(12, 12, 6, 6), {y = 3.5})))
	k.play()
	g.god = true
	await g.wait(.6)
	g.tell("any place can lie under the sky", g.level.sky() and g.env.background_mode == Environment.BG_SKY)
	g.tell("and one room of it has a ceiling", is_equal_approx(g.level.top_at(Vector2(30, 30)), 3.5) and g.level.top_at(Vector2(44, 44)) > 30, "%.1f %.1f" % [g.level.top_at(Vector2(30, 30)), g.level.top_at(Vector2(44, 44))])
	g.opt.view = 2
	await look(g, Vector2(44, 52), -2.6, .25)
	await g.snap("sk_open")
	for i in range(9, Skies.LIST.size()):
		g.level.plan.sky = i
		g.level.plan.hour = -1.0
		g.air(true)
		g.mood()
		Skies.fall(g)
		await g.wait(.3)
		await g.snap("sk_%d" % i)
	var lit := []
	for h in [0, 6, 12, 18.4]:
		g.level.plan.sky = 6
		g.level.plan.hour = float(h)
		g.air(true)
		g.mood()
		await g.wait(.25)
		lit.append(g.sun.light_energy)
		await g.snap("sk_h%d" % int(h))
	g.tell("noon is brighter than midnight", lit[2] > lit[0] * 1.5, str(lit))
	g.to_title()
	await g.wait(.3)
	# a high hall, a low room and a yard, all on one floor
	bare(k, 0, func(m: Dictionary) -> void:
		m.tall = 9.0
		m.sky = 9
		m.things.append(at("ceil", Rect2i(12, 12, 8, 6), {y = 2.8}))
		m.things.append(at("ceil", Rect2i(20, 12, 8, 6), {y = 6.0, open = true})))
	k.play()
	g.god = true
	g.opt.view = 2
	await look(g, Vector2(38, 50), PI, .3)
	g.tell("the hall is as high as it was told", is_equal_approx(g.level.top_at(Vector2(40, 48)), 9.0), str(g.level.top_at(Vector2(40, 48))))
	g.tell("the yard is open", g.level.top_at(Vector2(48, 30)) > 30 and g.level.airy() and not g.level.sky())
	await g.snap("sk_hall")
	await look(g, Vector2(48, 30), PI * .75, .35)
	await g.snap("sk_yard")
	await look(g, Vector2(30, 31), PI * .5, .1)
	await g.snap("sk_low")
	g.opt.view = 0
	await g.wait(.5)
	await g.snap("sk_above")
	g.to_title()
	await g.wait(.3)
	# the panel
	T2.fresh(k)
	k.sel = []
	k.desk.page = "look"
	k.desk.panel()
	await g.wait(.3)
	k.act(func() -> void: k.m.open = true)
	k.desk.panel()
	await g.wait(.6)
	g.tell("the look page has the hour and the weather", row(k, "Time of day") != null and row(k, "Weather") != null and row(k, "Walls stand") != null)
	await g.snap("sk_panel")
	k.act(func() -> void: k.m.open = false)
	k.choose("ceil")
	g.tell("ceilings go on with Fill", k.tool == "fill")
	Trial.stroke(k, C(16, 16), C(16, 16))
	await g.wait(.3)
	var t: Array = k.m.things.filter(func(q: Dictionary) -> bool: return q.k == "ceil")
	g.tell("one click takes the whole room", t.size() == 1 and Tale.tiles(t[0]).size() == 256, str(t.size()))
	k.want_at = Vector2(40, 40)
	k.want_far = 40
	await g.wait(1.2)
	await g.snap("sk_ceil")
static func look(g: Node, p: Vector2, yaw: float, up: float) -> void:
	g.player.p = p
	g.look = Vector2(yaw, up)
	await g.wait(.5)
## Barriers, smoke and signals.
static func bars(g: Node, k: Node) -> void:
	var wall := at("unseen", Rect2i(12, 20, 16, 1), {on = 4, look = 1})
	bare(k, 0, func(m: Dictionary) -> void: m.things.append(wall))
	k.play()
	g.god = true
	await g.wait(.5)
	var p: Player = g.player
	p.p = Vector2(40, 48)
	await shove(g, Vector2(40, 30), 1.6)
	g.tell("a barrier stops him", p.p.y > 41.9, str(p.p))
	await g.snap("br_force")
	g.tell("shots go through it", g.level.ray(Vector2(40, 46), Vector2(0, -1), 20, false, true).is_empty())
	g.made.tale.hear(4)
	await shove(g, Vector2(40, 30), 2.2)
	g.tell("a signal takes it away", p.p.y < 39, str(p.p))
	g.to_title()
	await g.wait(.3)
	# only monsters, and only shots
	bare(k, 0, func(m: Dictionary) -> void:
		m.things.append(at("unseen", Rect2i(12, 20, 16, 1), {him = false}))
		m.things.append(at("unseen", Rect2i(12, 23, 16, 1), {him = false, them = false, shots = true}))
		Trial.thing(k, "gnawer", Vector2(40, 30), {n = 6, wake = 1}))
	k.play()
	g.god = true
	p = g.player
	var over := 0
	for i in 14:
		await g.wait(.15)
		for o: Horde.Mon in g.horde.mons: over += int(not o.dead and o.p.y > 42)
	g.tell("a barrier for monsters holds them", over == 0 and not g.horde.mons.is_empty(), str(over))
	g.tell("a barrier for shots stops a shot", not g.level.ray(Vector2(40, 50), Vector2(0, -1), 30, false, true).is_empty() and g.level.ray(Vector2(40, 50), Vector2(0, -1), 24).is_empty())
	p.p = Vector2(40, 50)
	await shove(g, Vector2(40, 36), 2.2)
	g.tell("and he walks through both", p.p.y < 43, str(p.p))
	g.to_title()
	await g.wait(.3)
	# signals
	bare(k, 0, func(m: Dictionary) -> void:
		for q: Array in [["s_counter", {n = 3, on = 1, sends = 2}], ["s_delay", {secs = .5, on = 2, sends = 3}], ["s_gate_", {on = 3, sends = 5, key = 6, off = true}], ["s_clock_", {every = .5, on = 8, off = true, sends = 7}], ["s_dice", {on = 9, sends = 10, b = 11, c = 12}]]: Trial.thing(k, q[0], Vector2(30, 30), q[1])
		m.things.append(at("push", Rect2i(12, 24, 4, 4), {s = 12.0, r = 90}))
		m.things.append(at("field", Rect2i(24, 24, 4, 4), {n = -30.0, on = 13})))
	k.play()
	g.god = false
	var T: Tale = g.made.tale
	for i in 2: T.hear(1)
	g.tell("two of three is not enough", not T.heard.has(2))
	T.hear(1)
	g.tell("three is", T.heard.has(2))
	await g.get_tree().process_frame
	var early: bool = T.heard.has(3)
	for i in 40:
		if T.heard.has(3): break
		await g.wait(.1)
	g.tell("the delay waits, then sends", T.heard.has(3) and not early)
	g.tell("a shut lock lets nothing by", not T.heard.has(5))
	T.hear(6)
	T.hear(3)
	await g.wait(.1)
	g.tell("an open one does", T.heard.has(5))
	T.hear(8)
	await g.wait(1.4)
	g.tell("the clock ticks", T.heard.has(7))
	T.hear(9)
	await g.wait(.1)
	g.tell("the dice sends one of three", [10, 11, 12].filter(func(n: int) -> bool: return T.heard.has(n)).size() == 1)
	p = g.player
	p.p = Vector2(26, 52)
	await g.wait(.7)
	g.tell("wind pushes him", p.p.x > 27, str(p.p))
	p.p = Vector2(52, 52)
	var was: float = p.hp + p.armour
	await g.wait(1.3)
	g.tell("an unseen field hurts", p.hp + p.armour < was - 12, "%.0f to %.0f" % [was, p.hp + p.armour])
	T.hear(13)
	await g.wait(.6)
	was = p.hp + p.armour
	await g.wait(1.0)
	g.tell("until a signal stops it", p.hp + p.armour >= was - .1)
	g.to_title()
	await g.wait(.3)
	# everything that drifts, in one row
	bare(k, 0, func(m: Dictionary) -> void:
		var i := 0
		for id: String in Gadgets.AIR:
			Trial.thing(k, id, Vector2(28 + (i % 6) * 4.6, 34 + (i / 6) * 8), {e = 4, s = 1.3, on = 2, c = "black" if id == "a_smoke" else "white"})
			i += 1)
	k.play()
	g.god = true
	g.player.p = Vector2(40, 46)
	await g.wait(2.2)
	await g.snap("br_air")
	g.opt.view = 2
	await look(g, Vector2(40, 50), PI, .0)
	await g.wait(1)
	await g.snap("br_air_eye")
	g.made.tale.hear(2)
	g.tell("a signal turns smoke off", g.made.tale.gad.air.all(func(q: Dictionary) -> bool: return not q.on))
	g.opt.view = 0
	g.to_title()
	await g.wait(.3)
	# and in the map maker
	bare(k, 0, func(m: Dictionary) -> void:
		m.things.append(at("push", Rect2i(12, 12, 4, 4), {r = 90}))
		m.things.append(at("field", Rect2i(12, 18, 4, 4)))
		m.things.append(at("unseen", Rect2i(18, 12, 6, 1), {look = 0}))
		m.things.append(at("unseen", Rect2i(18, 16, 6, 1), {look = 1}))
		m.things.append(at("unseen", Rect2i(18, 20, 6, 1), {look = 2}))
		var i := 0
		for id: String in Gadgets.LOGIC.keys() + ["a_sound", "a_smoke", "a_sparks"]:
			Trial.thing(k, id, Vector2(28 + i * 3.4, 50))
			i += 1)
	k.want_at = Vector2(38, 40)
	k.want_far = 34
	k.sel = [k.m.things[-2]]
	k.desk.panel()
	await g.wait(2.5)
	await g.snap("br_maker")
	k.tab = 31
	k.sel = []
	k.desk.tray()
	await g.wait(.6)
	await g.snap("br_tray")
	k.tab = 33
	k.desk.tray()
	await g.wait(.5)
	await g.snap("br_tray2")
	k.tab = 32
	k.sel = [k.m.things[2]]
	k.desk.tray()
	k.desk.panel()
	await g.wait(.5)
	await g.snap("br_tray3")
static func C(x: int, y: int) -> Vector2: return Vector2(x * 2 + 1, y * 2 + 1)
## Pushed along, the way anybody walks: whatever is in the way counts.
static func shove(g: Node, to: Vector2, secs: float) -> void:
	var t := 0.0
	while t < secs:
		g.player.push = (to - g.player.p).normalized() * 9
		await g.get_tree().process_frame
		t += g.get_process_delta_time()
## A picture of every place, for the New map window. Kept in dev/places.
static func places(g: Node, k: Node, from: int, to: int) -> void:
	k.desk.visible = false
	k.bright = false
	for th: int in Made.PLACES.slice(from, to):
		k.fresh_map(Check.from_game(g, th, 4400 + th))
		k.want_at = Made.v2(k.m.start) + Vector2(0, -4)
		k.want_far = 15
		k.want_tilt = .62
		k.want_yaw = .7
		k.ghost.visible = false
		await g.wait(2.2)
		var im: Image = g.get_viewport().get_texture().get_image()
		var w := im.get_width()
		var h := im.get_height()
		im = im.get_region(Rect2i(0, (h - w * 104 / 214) / 2, w, w * 104 / 214))
		im.resize(428, 208, Image.INTERPOLATE_LANCZOS)
		im.save_jpg(ProjectSettings.globalize_path("res://dev/places/%d.jpg" % th), .88)
	g.tell("photographed", true)
## The windows and the new shelf, to look at.
static func windows(g: Node, k: Node) -> void:
	bare(k, 0, func(m: Dictionary) -> void:
		m.open = true
		m.sky = 13
		var i := 0
		for id: String in ["cas_throne", "cas_armour", "holy_window", "sch_lockers", "fair_carousel", "west_gallows", "war_howitzer", "orb_pod", "farm_tractor", "din_booth", "sea_lighthouse", "jail_stocks"]:
			Trial.thing(k, id, Vector2(29 + (i % 4) * 7.4, 30 + (i / 4) * 8), {r = 20 * (i % 3) - 20})
			i += 1)
	k.want_at = Vector2(40, 40)
	k.want_far = 38
	k.sel = []
	k.tab = 44
	k.desk.tray()
	k.desk.page = "look"
	k.desk.panel()
	await g.wait(3)
	await g.snap("wd_world")
	k.desk.asked = "medieval"
	k.desk.tray()
	await g.wait(.5)
	await g.snap("wd_find")
	k.desk.asked = ""
	k.desk.tray()
	k.desk.new_map()
	await g.wait(.6)
	await g.snap("wd_new")
	k.desk.help()
	await g.wait(.5)
	await g.snap("wd_help")
	k.desk.menu()
	await g.wait(.5)
	await g.snap("wd_menu")
	k.desk.shut()
	k.play()
	g.god = true
	g.opt.view = 0
	g.player.p = Vector2(41, 42)
	await g.wait(1.5)
	await g.snap("wd_play")
	g.opt.view = 1
	await look(g, Vector2(40, 52), PI, .05)
	await g.wait(.5)
	await g.snap("wd_play1")
	g.tell("the new pieces stand in the game", g.props.size() >= 12, str(g.props.size()))
	g.opt.view = 0
