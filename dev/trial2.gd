extends RefCounted
## The second half of the map maker, tried out: placing, floors, hazards, secrets, turrets, missions.
const P := preload("res://dev/pieces.gd")
const Check := preload("res://dev/check.gd")
const Trial := preload("res://dev/trial.gd")
const Samples := preload("res://dev/samples.gd")
static func go(g: Node, k: Node, what: String) -> void:
	match what:
		"maker_place": await place(g, k)
		"maker_floors": await floors(g, k)
		"maker_haz": await hazards(g, k)
		"maker_story": await story(g, k)
		"maker_shots": await shots(g, k)
		"maker_ex": await examples(g, k)
		"maker_camp": await camp(g, k)
		"maker_old": await old(g, k)
		"maker_group": await group(g, k)
		"maker_never": await never(g, k)
		"maker_sides": await sides(g, k)
		"maker_pets": await pets(g, k)
		"maker_world": await world(g, k, 0)
		"maker_eyes": await world(g, k, 2)
		"maker_chase": await chased(g, k)
		"maker_turns": await turns(g, k)
		"maker_mine": await mine(g, k)
		"maker_guns": await guns_(g, k)
		"maker_speed": await speed(g, k)
		"maker_ed": await looks_up(g, k)
		"maker_climb": await upright(g, k, "ladderup")
		"maker_ride": await upright(g, k, "liftcab")
		"maker_fall": await upright(g, k, "shaft")
		"maker_climb2": await upright(g, k, "ladderup", 2)
		"maker_ride2": await upright(g, k, "liftcab", 2)
static func C(x: float, y: float) -> Vector2:
	return Vector2(x + .5, y + .5) * 2
static func fresh(k: Node, floor_ := Rect2i(12, 12, 16, 16)) -> void:
	k.fresh_map(Made.blank(), "T")
	for y in range(floor_.position.y, floor_.end.y):
		for x in range(floor_.position.x, floor_.end.x):
			k.grid[x + y * 40] = 46
	k.write_grid()
	k.changed()
static func faults(k: Node) -> String:
	return " / ".join(Check.run(k.m).map(func(q: Array) -> String: return q[1]))
static func place(g: Node, k: Node) -> void:
	fresh(k)
	k.choose("barrel")
	Trial.stroke(k, C(14, 14), C(20, 20))
	g.tell("a click and a slide is one thing", k.m.things.size() == 1, str(k.m.things.size()))
	g.tell("and it went along", Made.v2(k.m.things[0].p).distance_to(C(20, 20)) < .6, str(k.m.things[0].p))
	k.undo()
	g.tell("one undo takes it back", k.m.things.is_empty())
	k.redo()
	Trial.stroke(k, C(20, 20), C(20, 20))
	var a := Made.v2(k.m.things[0].p)
	g.tell("nothing on top of anything", k.m.things.size() == 1 or Made.v2(k.m.things[1].p).distance_to(a) > .7, str(k.m.things))
	var n: int = k.m.things.size()
	Trial.stroke(k, C(2, 2), C(2, 2))
	g.tell("not off the floor", k.m.things.size() == n)
	k.choose("poster")
	Trial.stroke(k, C(16, 12), C(16, 12))
	var w: Dictionary = k.m.things[-1]
	g.tell("a poster goes to the wall", w.k == "poster" and absf(w.p[1] - 24) < .3 and int(w.r) == 0, str(w))
	k.mirror = 1
	k.choose("med")
	n = k.m.things.size()
	Trial.stroke(k, C(14, 24), C(15, 25))
	g.tell("mirrored makes two", k.m.things.size() == n + 2, str(k.m.things.size() - n))
	k.mirror = 0
	k.choose("crate")
	k.use("scatter")
	k.size = 3
	n = k.m.things.size()
	Trial.stroke(k, C(16, 17), C(25, 17))
	k.size = 1
	var close := 99.0
	for q: Dictionary in k.m.things:
		for u: Dictionary in k.m.things:
			if not is_same(q, u) and q.k == "crate" and u.k == "crate":
				close = minf(close, Made.v2(q.p).distance_to(Made.v2(u.p)))
	g.tell("scatter strews, with room between", k.m.things.size() > n + 3 and close > .8, "%d, %.2f" % [k.m.things.size() - n, close])
	fresh(k)
	k.choose("lever")
	Trial.stroke(k, C(14, 14), C(14, 14))
	k.choose("tgun")
	Trial.stroke(k, C(20, 14), C(20, 14))
	k.use("wire")
	Trial.stroke(k, C(14, 14), C(14, 14))
	Trial.stroke(k, C(20, 14), C(20, 14))
	g.tell("connected", int(k.m.things[0].get("sends", 0)) > 0 and int(k.m.things[0].sends) == int(k.m.things[1].get("on", 0)), str(k.m.things))
	k.choose("h_acid")
	Trial.stroke(k, C(14, 20), C(18, 20))
	var h: Dictionary = k.m.things[-1]
	g.tell("acid is painted", h.k == "h_acid" and Tale.tiles(h).size() == 5, str(h))
	Trial.stroke(k, C(18, 21), C(18, 23))
	g.tell("and grows", k.m.things[-1].k == "h_acid" and k.m.things.size() == 3 and Tale.tiles(k.m.things[-1]).size() == 8, str(k.m.things[-1]))
	k.use("wipe")
	Trial.stroke(k, C(16, 20), C(16, 20))
	g.tell("and can be trimmed", Tale.tiles(k.m.things[-1]).size() == 7 and k.grid[16 + 20 * 40] == 46, str(k.m.things[-1]))
	k.choose("h_fire")
	k.use("box")
	Trial.stroke(k, C(22, 20), C(24, 22))
	h = k.m.things[-1]
	g.tell("a box of fire", h.k == "h_fire" and Tale.tiles(h).size() == 9)
	k.use("pick")
	k.sel = [h]
	var from := Made.field(Made.rect(h)).end
	Trial.stroke(k, from, from + Vector2(4, 4))
	g.tell("pulled bigger", Tale.tiles(k.sel[0]).size() == 25, str(k.sel[0].q))
	k.cut_out(false)
	fresh(k)
	k.hover = C(20, 20)
	k.paste()
	g.tell("pasted on another map", k.m.things.size() == 1 and k.m.things[0].k == "h_fire", str(k.m.things))
	k.desk.find_.text = "acid"
	k.desk.asked = "acid"
	k.desk.tray()
	g.tell("search finds", k.desk.card_b.has("h_acid"), str(k.desk.card_b.keys()))
	await g.wait(.3)
	await g.snap("m2_search")
	k.desk.asked = ""
	k.desk.star("h_acid")
	k.tab = P.FAVES
	k.desk.tray()
	g.tell("favourites", k.desk.card_b.has("h_acid"))
	k.desk.star("h_acid")
	# with a real mouse
	fresh(k)
	k.over_top = true
	k.want_far = 60
	k.choose("barrel")
	await g.wait(.8)
	var s: Vector2 = g.cam.unproject_position(Vector3(33, 0, 41))
	await Trial.drag(g, s, s + Vector2(150, 0))
	g.tell("a real mouse too", k.m.things.size() == 1, str(k.m.things.size()))
	k.over_top = false
	# everything there is, put down once and drawn
	fresh(k, Rect2i(2, 2, 36, 36))
	var bad := []
	var x := 3
	var y := 3
	for i in P.TABS.size():
		if i in [0, 2, 4, 5, 21, 22, P.ROOMS_TAB, P.FAVES]:
			continue
		for q: Array in P.tab(i):
			if P.area(q[0]) or q[0] in ["start", "exit"] or Stage.on_wall(q[0]):
				continue
			var had: int = k.m.things.size()
			k.choose(q[0])
			Trial.stroke(k, C(x, y), C(x, y))
			if k.m.things.size() != had + 1:
				bad.append(q[0])
			x += 2
			if x > 36:
				x = 3
				y += 2
				if y > 36: # the sheet is full: a clean one
					y = 3
					fresh(k, Rect2i(2, 2, 36, 36))
	g.tell("every piece can be put down", bad.is_empty(), str(bad))
	k.want_at = Vector2(40, 40)
	k.want_far = 70
	await g.wait(4)
	await g.snap("m2_all")
static func floors(g: Node, k: Node) -> void:
	fresh(k)
	k.choose("stairup")
	Trial.stroke(k, C(20, 20), C(20, 20))
	g.tell("stairs to nowhere are noticed", faults(k).contains("make the other end"), faults(k))
	k.other_end(k.m.things[0])
	g.tell("the other end", k.m.floors.size() == 2 and Made.things_on(k.m, 1).any(func(t: Dictionary) -> bool: return t.k == "stairdown"), str(k.m.floors.size()))
	g.tell("nothing wrong with it", faults(k) == "", faults(k))
	k.to_floor(1)
	g.tell("upstairs", int(k.m.at) == 1 and k.m.things.size() == 1, "%s %s" % [k.m.at, k.m.things.size()])
	await g.wait(1)
	await g.snap("m2_up")
	k.add_floor(false, true)
	g.tell("one put in between", k.m.floors.size() == 3 and int(k.m.at) == 1 and int(k.m.sf) == 0)
	k.undo()
	g.tell("undo takes it out", k.m.floors.size() == 2, str(k.m.floors.size()))
	k.to_floor(0)
	k.choose("liftcab")
	Trial.stroke(k, C(14, 14), C(14, 14))
	k.other_end(k.m.things[-1])
	k.to_floor(1)
	for yy in range(16, 24):
		for xx in range(16, 24):
			k.grid[xx + yy * 40] = 46
	k.write_grid()
	k.changed()
	k.act(func() -> void:
		Trial.thing(k, "husk", C(22, 22), {n = 2})
		Trial.thing(k, "nest", C(18, 22)))
	k.to_floor(0)
	k.m.rules.goal = "nests"
	k.desk.floors()
	await g.wait(.4)
	await g.snap("m2_floors")
	k.desk.shut()
	k.play()
	g.god = true
	await Tour.wait(g, .8)
	var M: Made = g.made
	g.tell("starts downstairs", int(M.data.at) == 0)
	for p: Vector2 in stairs_path(M):
		await tread(g, p, 5.0, func() -> void: pass)
	g.tell("up the stairs", int(M.data.at) == 1 and not g.level.solid(g.player.p.x, g.player.p.y), "%s %s" % [M.data.at, g.player.p])
	g.tell("they are up there", g.horde.mons.any(func(m: Horde.Mon) -> bool: return m.kind == "husk") or not M.hidden.is_empty())
	await g.snap("m2_play_up")
	Trial.clean(g)
	await Tour.wait(g, 1)
	var it: Dictionary = M.data.things.filter(func(t: Dictionary) -> bool: return t.k == "liftcab")[0]
	await Trial.walk(g, Made.v2(it.p) + Vector2(0, 1.6), .4)
	M.tale.use()
	await Tour.wait(g, 6)
	g.tell("the lift goes down", int(M.data.at) == 0, str(M.data.at))
	g.to_title()
	await g.wait(.4)
	k.bin_floor(1)
	g.tell("a floor can go", k.m.floors.size() == 1)
static func hazards(g: Node, k: Node) -> void:
	# a wall of acid across the hall with a dry gap at one end; they have to go round
	fresh(k)
	k.m.start = [40.0, 52.0]
	var acid := P.make("h_acid", C(18, 20))
	acid.q = [12, 19, 13, 3]
	k.act(func() -> void:
		k.m.things.append(acid)
		k.m.exit = null
		k.m.rules.goal = "none"
		k.m.rules.kit = 1
		Trial.thing(k, "husk", C(15, 14), {n = 3, wake = 1})
		Trial.thing(k, "gnawer", C(18, 14), {n = 6, wake = 1})
		Trial.thing(k, "brute", C(20, 13), {wake = 1}))
	k.play()
	g.god = true
	var wet := 0
	var all := 0
	var round_ := 0
	for i in 60:
		await Tour.wait(g, .15)
		for m: Horde.Mon in g.horde.mons:
			if m.dead:
				continue
			all += 1
			if Rect2(24, 38, 26, 6).grow(-.3).has_point(m.p):
				wet += 1
			if m.p.y > 45:
				round_ += 1
		if i == 14:
			await g.snap("m2_acid")
	g.tell("they keep out of the acid", wet < all * .02, "%d of %d" % [wet, all])
	g.tell("and still come", round_ > 20, str(round_))
	g.god = false
	Trial.clean(g)
	await Tour.wait(g, .5)
	g.player.hp = g.player.top
	g.player.armour = 0
	await Trial.walk(g, C(18, 20), 1.0)
	g.tell("acid hurts him", g.player.hp < g.player.top - 8, "%.0f of %.0f" % [g.player.hp, g.player.top])
	g.god = true
	g.to_title()
	await g.wait(.3)
	# each kind, on him
	for id: String in Tale.HAZ:
		fresh(k)
		k.m.exit = null
		k.m.rules.goal = "none"
		k.m.start = [40.0, 52.0]
		var h := P.make(id, C(20, 18))
		h.q = [16, 15, 8, 6]
		k.act(func() -> void: k.m.things.append(h))
		k.play()
		g.god = false
		await Tour.wait(g, .6)
		var was: float = g.player.hp + g.player.armour
		await Trial.walk(g, C(20, 22.5), .5)
		await g.snap("m2_" + id)
		await Trial.walk(g, C(20, 18), 1.3)
		if id == "h_faux":
			g.tell("h_faux only looks like it", g.player.hp + g.player.armour >= was and g.state == "play", "%.0f to %.0f" % [was, g.player.hp + g.player.armour])
		else: g.tell(id + " hurts", g.player.hp + g.player.armour < was - 5 or g.state == "end", "%.0f to %.0f, %s" % [was, g.player.hp + g.player.armour, g.state])
		g.god = true
		if g.state != "make":
			g.to_title()
		await g.wait(.3)
	# instant death over the whole way
	fresh(k)
	k.act(func() -> void: k.m.things.append(P.make("h_void", C(20, 20)).merged({q = [12, 18, 16, 2]}, true)))
	g.tell("a deadly only way is noticed", faults(k).contains("deadly"), faults(k))
static func story(g: Node, k: Node) -> void:
	fresh(k, Rect2i(12, 6, 16, 22))
	k.m.start = [40.0, 52.0]
	k.m.exit = [40.0, 15.0]
	k.act(func() -> void:
		for x in range(12, 28):
			k.grid[x + 14 * 40] = 35
			k.grid[x + 20 * 40] = 35
		for x in [19, 20]:
			k.grid[x + 14 * 40] = 46
		k.grid[15 + 20 * 40] = 46
		k.grid[24 + 20 * 40] = 46
		var L := []
		Samples.over(L, "door", Rect2i(19, 14, 2, 1), {c = "red", style = 3, how = "scan", scans = 2, card = true, mobs = [["gnawer", 4]]})
		Samples.over(L, "secret", Rect2i(24, 20, 1, 1), {hint = "crack", sends = 4})
		Samples.over(L, "door", Rect2i(15, 20, 1, 1), {c = "blue", style = 1, how = "near", back = true})
		Samples.at(L, "locker_", 13, 22, {r = 90, w = "card_red"})
		Samples.at(L, "tgun", 16, 9, {side = 1, on = 4, off = true})
		Samples.at(L, "tlaser", 24, 9, {r = 180, off = false, hit = .25})
		Samples.at(L, "penjar", 22, 24, {w = "gnawer"})
		Samples.at(L, "pencage", 14, 17, {w = "husk", on = 4})
		Samples.at(L, "terminal", 26, 24, {r = 270})
		Samples.over(L, "event", Rect2i(12, 6, 16, 6), {acts = [{a = "say", v = "Hello", n = 1}, {a = "give", v = "nade", n = 1}, {a = "wire", v = "", n = 7}]})
		Samples.over(L, "h_fire", Rect2i(26, 7, 1, 2), {on = 7, off = true})
		k.m.things.append_array(L)
		k.m.rules.goal = "reach")
	g.tell("nothing wrong with it", not faults(k).contains("Nobody") and not faults(k).contains("nobody"), faults(k))
	k.play()
	g.god = true
	await Tour.wait(g, .8)
	var M: Made = g.made
	var U: Tale = M.tale
	g.tell("the secret is a wall", g.level.solid(49, 41) and U.secrets.size() == 1)
	await g.snap("m2_secret_shut")
	var before: int = g.horde.mons.size()
	await Trial.walk(g, Vector2(49, 42.6), .3)
	U.use()
	await Tour.wait(g, 1.5)
	g.tell("F opens the secret", not g.level.solid(49, 41) and U.secrets[0].open)
	await g.snap("m2_secret")
	g.tell("the cage opened with it", g.horde.mons.size() > before or U.pens.size() < 2, "%d, %d" % [before, g.horde.mons.size()])
	g.tell("and the turret woke", U.guns[0].on)
	await Trial.walk(g, Vector2(31, 43.2), .8)
	g.tell("a door that opens by itself", not g.level.solid(31, 41))
	await Trial.walk(g, Vector2(40, 48), 3.0)
	g.tell("and shuts behind him", g.level.solid(31, 41))
	await Trial.walk(g, Vector2(29, 45), .4)
	U.use()
	await Tour.wait(g, 1.2)
	for i in 4:
		if M.got.has("red"):
			break
		var got_: Array = M.cards.filter(func(q: Dictionary) -> bool: return q.c == "red")
		if not got_.is_empty():
			await Trial.walk(g, got_[0].p, .4)
	g.tell("a card out of a locker", M.got.has("red"))
	await Trial.walk(g, Vector2(40, 31.4), .4)
	g.tell("the scan is offered", String(U.near_.get("say", "")).contains("scan"), str(U.near_.get("say", "")))
	U.use()
	await Tour.wait(g, .6)
	await g.snap("m2_scan")
	for i in 60:
		if U.scan.is_empty():
			break
		g.player.p = U.scan.spots[mini(U.scan.i, U.scan.spots.size() - 1)]
		await Tour.wait(g, .5)
	g.tell("the scan opens it", not g.level.solid(39, 29), str(U.scan))
	Trial.clean(g)
	var hp: float = g.player.hp
	await Trial.walk(g, Vector2(42, 20), .4)
	await g.snap("m2_turrets")
	await Tour.wait(g, 2.0)
	g.tell("the event lit the fire", U.haz[0].on)
	var beam: bool = g.lamp_on if "lamp_on" in g else true
	await Trial.key(g, KEY_L)
	await Tour.wait(g, .4)
	await g.snap("m2_dark")
	print("lamp ", beam, " hp ", hp)
	g.to_title()
	await g.wait(.3)
static func shots(g: Node, k: Node) -> void:
	for q: Array in Samples.LIST:
		k.fresh_map(Samples.make(q[0]), Samples.make(q[0]).name)
		await g.wait(2.0)
		g.tell(q[0] + " has nothing wrong with it", faults(k) == "", faults(k))
		k.want_at = Vector2(40, 40)
		k.want_far = 62
		await g.wait(1.6)
		await g.snap("m2_ex_" + q[0])
	k.sel = [k.m.things.filter(func(t: Dictionary) -> bool: return t.k == "event")[0]]
	k.desk.panel()
	await g.wait(.3)
	await g.snap("m2_p_event")
	for id: String in ["tflame", "door", "h_acid", "pencage"]:
		k.sel = [k.m.things.filter(func(t: Dictionary) -> bool: return t.k == id)[0]]
		k.want_at = Made.v2(k.sel[0].p)
		k.want_far = 24
		k.desk.panel()
		await g.wait(.9)
		await g.snap("m2_p_" + id)
	k.sel = []
	k.desk.panel()
	for w: String in ["more", "layers", "help", "new_map", "earlier"]:
		k.desk.call(w)
		await g.wait(.4)
		await g.snap("m2_w_" + w)
		k.desk.shut()
	k.desk.tour(4)
	await g.wait(.4)
	await g.snap("m2_w_tour")
	k.desk.shut()
static func examples(g: Node, k: Node) -> void:
	for q: Array in Samples.LIST:
		k.fresh_map(Samples.make(q[0]), Samples.make(q[0]).name)
		g.tell(q[0] + " has nothing wrong with it", faults(k) == "", faults(k))
		k.play()
		g.god = true
		await Tour.wait(g, 1.5)
		await g.snap("m2_run_" + q[0])
		g.report(q[0])
		var M: Made = g.made
		for i in range(M.data.floors.size() - 1, -1, -1):
			if i != int(M.data.at):
				M.go(i, M.landing(i, M.data.things.filter(func(t: Dictionary) -> bool: return t.k in ["stairdown", "ladderdown"])[0]))
				await Tour.wait(g, 1.5)
				await g.snap("m2_run_%s%d" % [q[0], i])
				g.report("%s %d" % [q[0], i])
		g.tell(q[0] + " runs", g.state == "play" and M.on)
		if q[0] == "down":
			var box: Dictionary = M.tale.loose.filter(func(x: Dictionary) -> bool: return x.t.k == "cargo")[0]
			M.tale.lift_up(box)
			M.go(2, Made.v2(M.data.start) if M.data.start is Array else Vector2(20, 25))
			await Tour.wait(g, 1.0)
			await Trial.walk(g, Vector2(14, 14), 1.5)
			g.tell("the cargo comes out with him", g.state == "end", "%s %s" % [g.state, g.goal_text()])
			await g.snap("m2_run_end")
		g.to_title()
		await g.wait(.4)
static func camp(g: Node, k: Node) -> void:
	for f: String in k.maps() + k.trip.files():
		DirAccess.remove_absolute(f)
	for i in 3:
		var m := Made.blank()
		m.theme = [0, 12, 2][i]
		m.start = [40.0, 50.0]
		m.exit = [40.0, 29.0]
		m.rules.goal = "reach"
		if i == 0:
			m.things = [P.make("w_shotgun", Vector2(40, 46)), P.make("w_plasma", Vector2(36, 46))]
		k.fresh_map(m, ["First", "Second", "Third"][i])
		k.save()
	var f: String = k.trip.fresh("Long night")
	var c: Dictionary = k.trip.blank("Long night")
	c.maps = ["first.json", "not-there.json", "second.json", "third.json"]
	c.intro = "It starts here"
	c.outro = "It is morning"
	k.trip.save(f, c)
	k.desk.campaigns()
	await g.wait(.4)
	await g.snap("m2_c_list")
	k.desk.campaign(f)
	await g.wait(.4)
	await g.snap("m2_c_edit")
	k.desk.shut()
	var was: String = k.text()
	k.trip.start(f)
	g.god = true
	await Tour.wait(g, .6)
	g.tell("the first map", g.made.data.name == "First", g.made.data.name)
	await Trial.walk(g, Vector2(36, 46), .4)
	g.tell("a gun from the floor", g.player.own.has("plasma"))
	await Trial.walk(g, Vector2(40, 29), 1.0)
	g.tell("out of the first", g.state == "end" and g.made.onto == "Second", "%s <%s>" % [g.state, g.made.onto])
	await g.snap("m2_c_end")
	await Trial.click(g, g.ui.l.again.get_global_rect().get_center())
	await Tour.wait(g, .6)
	g.tell("into the second, past the missing one", g.state == "play" and g.made.data.name == "Second", g.made.data.name)
	g.tell("with his gun", g.player.own.has("plasma"), str(g.player.own))
	await g.snap("m2_c_second")
	g.god = false
	g.player.armour = 0
	g.player.hurt(9999, g.player.p + Vector2(1, 0))
	await g.wait(4.5)
	g.tell("he can die in it", g.state == "end" and g.made.onto == "")
	g.retry()
	await Tour.wait(g, .5)
	g.tell("and try that map again, still armed", g.made.data.name == "Second" and g.player.own.has("plasma"))
	g.to_title()
	await g.wait(.5)
	g.tell("back at the table, nothing changed", g.state == "make" and k.text() == was)
	g.tell("it knows how far he got", k.trip.far(f) == 2, str(k.trip.far(f)))
	k.trip.start(f, false)
	await Tour.wait(g, .5)
	g.tell("goes on from there", g.made.data.name == "Second" and g.player.own.has("plasma"))
	g.god = true
	await Trial.walk(g, Vector2(40, 29), 1.0)
	g.retry()
	await Tour.wait(g, .5)
	g.tell("the third", g.made.data.name == "Third")
	await Trial.walk(g, Vector2(40, 29), 1.0)
	g.tell("the end of it", g.state == "end" and g.made.onto == "" and g.ui.l.endt.text == "It is morning", g.ui.l.endt.text)
	await g.snap("m2_c_done")
	g.tell("and it starts over next time", k.trip.far(f) == 0)
	g.to_title()
	await g.wait(.4)
	k.m.rules.next = "first"
	k.play()
	await Tour.wait(g, .5)
	await Trial.walk(g, Vector2(40, 29), 1.0)
	g.retry()
	await Tour.wait(g, .5)
	g.tell("then on to, without a campaign", g.made.data.name == "First", g.made.data.name)
	g.to_title()
	await g.wait(.3)
	k.trip.bin(f)
	g.tell("bin", k.trip.files().is_empty())
## Maps made before this version still open and play. Put copies of them in the test's own folder first.
static func old(g: Node, k: Node) -> void:
	for f: String in k.maps():
		g.tell("opens " + f.get_file(), k.open(f), "%s, %d things, %s" % [k.m.name, k.m.things.size(), faults(k)])
		k.want_far = 70
		await g.wait(1.5)
		await g.snap("m2_old_" + f.get_file().trim_suffix(".json"))
		g.god = true
		k.play()
		await Tour.wait(g, 1.5)
		g.tell("and plays", g.state == "play")
		await g.snap("m2_oldp_" + f.get_file().trim_suffix(".json"))
		g.to_title()
		await g.wait(.3)
static func hold(c: Key, on: bool, g: Node) -> void:
	var e := InputEventKey.new()
	e.keycode = c
	e.physical_keycode = c
	e.pressed = on
	Input.parse_input_event(e)
	await g.wait(.08)
static func group(g: Node, k: Node) -> void:
	fresh(k)
	k.act(func() -> void:
		for i in 5:
			Trial.thing(k, "husk", C(14 + i * 2, 20))
		Trial.thing(k, "tgun", C(16, 23))
		Trial.thing(k, "tflame", C(20, 23))
		Trial.thing(k, "barrel", C(24, 23))
		Samples.over(k.m.things, "h_acid", Rect2i(14, 15, 3, 2)))
	k.over_top = true
	k.want_far = 60
	k.use("brush")
	await g.wait(1)
	var spot := func(x: float, y: float) -> Vector2: return g.cam.unproject_position(Vector3(x * 2 + 1, 0, y * 2 + 1))
	var n: int = k.m.things.size()
	await hold(KEY_CTRL, true, g)
	await Trial.click(g, spot.call(14, 20))
	await Trial.click(g, spot.call(18, 20))
	await Trial.click(g, spot.call(22, 20))
	g.tell("ctrl picks one after another, from any tool", k.sel.size() == 3 and k.tool == "pick" and k.m.things.size() == n, "%d %s" % [k.sel.size(), k.tool])
	await Trial.click(g, spot.call(18, 20))
	g.tell("and lets one go", k.sel.size() == 2, str(k.sel.size()))
	await hold(KEY_CTRL, false, g)
	k.set_all("wake", 3)
	g.tell("changed together", k.m.things.filter(func(t: Dictionary) -> bool: return int(t.get("wake", 0)) == 3).size() == 2)
	k.desk.panel()
	await Trial.click(g, spot.call(14, 20))
	g.tell("a plain click picks one", k.sel.size() == 1)
	await hold(KEY_SHIFT, true, g)
	await Trial.click(g, spot.call(20, 20))
	g.tell("shift picks everything up to there", k.sel.size() == 4, str(k.sel.size()))
	k.want_far = 90
	await g.wait(1.2)
	await Trial.drag(g, spot.call(12.6, 13.6), spot.call(25, 24))
	g.tell("shift and a box adds", k.sel.size() == 9, str(k.sel.map(func(q: Dictionary) -> String: return q.k)))
	await hold(KEY_SHIFT, false, g)
	await g.wait(.3)
	await g.snap("m2_group")
	var row: Array = k.desk.rows.get_children().filter(func(q: Node) -> bool: return q is Slab and q.cap.text == "Range")
	g.tell("settings for the turrets among them", row.size() == 1)
	var guns: Array = k.m.things.filter(func(t: Dictionary) -> bool: return t.k in ["tgun", "tflame"])
	k.set_these(guns, "side", 1)
	g.tell("only they change", guns.all(func(t: Dictionary) -> bool: return t.side == 1) and not k.m.things[0].has("side"))
	k.undo()
	g.tell("one undo", k.m.things.filter(func(t: Dictionary) -> bool: return int(t.get("side", 0)) == 1).is_empty())
	k.sel = k.m.things.duplicate()
	var was: Array = k.m.things.map(func(t: Dictionary) -> Vector2: return Made.v2(t.p))
	await Trial.drag(g, spot.call(18, 20), spot.call(20, 21))
	var ok := true
	for i in was.size():
		ok = ok and (Made.v2(k.m.things[i].p) - was[i]).distance_to(Vector2(4, 2)) < .6
	g.tell("and they move together", ok, str(k.m.things[0].p))
static func never(g: Node, k: Node) -> void:
	fresh(k)
	k.m.exit = null
	k.m.rules.goal = "nests"
	k.m.start = [40.0, 52.0]
	k.act(func() -> void:
		Trial.thing(k, "nest", C(15, 15), {never = true}))
	g.tell("nothing but unkillable nests is noticed", faults(k).contains("none of them can be killed"), faults(k))
	k.act(func() -> void:
		Trial.thing(k, "nest", C(25, 15))
		Trial.thing(k, "husk", C(20, 14), {never = true, s = 3.0})
		Trial.thing(k, "barrel", C(24, 24), {hard = true}))
	k.sel = [k.m.things[0]]
	k.desk.panel()
	await g.wait(.6)
	await g.snap("m2_never")
	g.tell("one that can is enough", not faults(k).contains("killed"), faults(k))
	k.play()
	g.god = true
	await Tour.wait(g, .8)
	g.tell("only one counts", g.nests == 1, str(g.nests))
	for i in 3:
		for m: Horde.Mon in g.horde.mons.duplicate():
			g.horde.hurt(m, 99999, Vector3(0, .3, 1), v3(m.p), "blast")
			if m.never and not m.dead:
				g.horde.kill(m, 99999, Vector3(0, 0, 1), "bullet")
		await Tour.wait(g, .3)
	var left: Array = g.horde.mons.filter(func(m: Horde.Mon) -> bool: return m.never and not m.dead and m.hp == m.top)
	g.tell("the marked ones live", left.size() == 2 and left.any(func(m: Horde.Mon) -> bool: return m.kind == "nest"), str(left.size()))
	g.tell("the other nest does not, and the map is won", g.nests == 0 and g.exit_open, "%d" % g.nests)
	var box: Array = g.props.filter(func(a: Array) -> bool: return a[0] == "barrel")
	g.prop_hurt(box[0], 9999)
	g.tell("the barrel stays", g.props.has(box[0]))
	await g.snap("m2_never_play")
	g.to_title()
	await g.wait(.3)
	fresh(k)
	# what he places himself holds, until he says it can break
	for q: Array in [["barrel", 14], ["crate", 18], ["sofa", 22]]: k.put(q[0], C(q[1], 16))
	var set_down: Array = k.m.things.filter(func(t: Dictionary) -> bool: return P.breaks(t.k))
	g.tell("placed props cannot be broken", set_down.size() == 3 and set_down.all(func(t: Dictionary) -> bool: return t.get("hard", false)), str(set_down))
	k.sel = [set_down[1]]
	k.desk.panel()
	await g.wait(.3)
	await g.snap("m2_break")
	k.set_all("hard", false)
	k.sel = []
	var back := Made.mend(JSON.parse_string(JSON.stringify(k.m)))
	g.tell("saving keeps which is which", back.things.filter(func(t: Dictionary) -> bool: return P.breaks(t.k)).map(func(t: Dictionary) -> bool: return t.get("hard", false)) == [true, false, true])
	Trial.thing(k, "crate", C(26, 16)) # as an older map has it
	g.tell("cages and guns still break", not P.make(Pens.HOLD.keys()[0], Vector2()).has("hard") and not P.make("tgun", Vector2()).has("hard"))
	k.play()
	await Tour.wait(g, .5)
	for a: Array in g.props.duplicate(): g.prop_hurt(a, 9999)
	await Tour.wait(g, .3)
	var stay: Array = g.props.map(func(a: Array) -> String: return a[0])
	g.tell("only the breakable ones went", stay.size() == 2 and not stay.has("crate"), str(stay))
	g.to_title()
	await g.wait(.3)
	fresh(k)
	k.m.rules.goal = "reach"
	k.act(func() -> void: Trial.thing(k, "forkman", C(20, 16), {never = true}))
	k.play()
	await Tour.wait(g, .4)
	await Trial.walk(g, C(20, 22), 2.0)
	g.tell("the boss comes", g.boss != null and g.boss.never)
	g.horde.hurt(g.boss, 999999, Vector3(0, 0, 1), v3(g.boss.p), "bullet")
	await Tour.wait(g, .4)
	g.tell("and does not go", g.boss != null and not g.boss.dead)
	await Trial.walk(g, Made.v2(k.m.exit), 1.0)
	g.tell("he can still get out", g.state == "end", g.state)
static func v3(p: Vector2) -> Vector3:
	return Vector3(p.x, 1, p.y)
## Friends that bite the others, and one of the crew who shoots at him.
static func sides(g: Node, k: Node) -> void:
	fresh(k)
	k.m.start = [40.0, 50.0]
	k.m.rules.goal = "kill"
	k.act(func() -> void:
		Trial.thing(k, "reaver", C(18, 20), {turned = true, wake = 1})
		Trial.thing(k, "brute", C(22, 20), {turned = true, wake = 1})
		Trial.thing(k, "husk", C(20, 14), {n = 6, wake = 1})
		Trial.thing(k, "gnawer", C(16, 14), {n = 4, wake = 1})
		Trial.thing(k, "person", C(20, 27), {turned = true, w = "guard", say = ""}))
	k.sel = [k.m.things[0]]
	k.desk.panel()
	await g.wait(.6)
	await g.snap("m2_sides_edit")
	k.play()
	g.god = true
	await Tour.wait(g, .3)
	var M: Made = g.made
	g.tell("only the others count", M.remaining() == 11, str(M.remaining()))
	var pals: Array = g.horde.mons.filter(func(m: Horde.Mon) -> bool: return m.ally)
	g.tell("two friends", pals.size() == 2)
	g.player.p = C(20, 23)
	g.focus = Vector3(40, 0, 44)
	var foe: Dictionary = M.tale.folk[0]
	var struck := false
	var kills0: int = g.kills
	var shot := false
	for i in 24:
		await Tour.wait(g, .25)
		struck = struck or pals.any(func(m: Horde.Mon) -> bool: return m.hp < m.top)
		if i in [3, 7, 12]:
			await g.snap("m2_sides_%d" % i)
		shot = shot or M.hurt_sum > 0
	g.tell("they fight", g.kills > kills0 + 2, "%d killed" % (g.kills - kills0))
	g.tell("and get hurt", struck)
	g.tell("the man shoots", foe.since < 3 or foe.shots > 0 or foe.aim != 0.0, str(foe.aim))
	g.god = false
	var hp0: float = g.player.hp
	g.player.p = foe.p + Vector2(4, 1)
	for m: Horde.Mon in g.horde.mons.duplicate():
		if not m.ally and m.kind != "man":
			g.horde.hurt(m, 99999, Vector3(0, .3, 1), v3(m.p), "blast")
	for m: Horde.Mon in pals:
		m.p = C(13, 14)
	for i in 14:
		await Tour.wait(g, .25)
	g.tell("and hits him", g.player.hp < hp0 or g.player.hp <= 0, "%.0f of %.0f" % [g.player.hp, hp0])
	g.god = true
	await g.snap("m2_sides_man")
	var pal: Horde.Mon = pals.filter(func(m: Horde.Mon) -> bool: return not m.dead)[0]
	var h: float = pal.hp
	g.horde.mine = true
	g.tell("his shots go past a friend", not g.horde.near(pal.p, 1).has(pal))
	g.horde.mine = false
	g.horde.hurt(pal, 500, Vector3(0, 0, 1), v3(pal.p), "blast")
	g.tell("and never hurt one", pal.hp == h)
	g.player.p = C(20, 24)
	for i in 14:
		await Tour.wait(g, .25)
	g.tell("a friend comes along", pal.p.distance_to(g.player.p) < 7, "%.1f" % pal.p.distance_to(g.player.p))
	g.horde.hurt(foe.mon, 9999, Vector3(0, .1, 1), v3(foe.p), "bullet")
	await Tour.wait(g, .5)
	g.tell("the man can be shot", foe.hp <= 0)
	await g.snap("m2_sides_end")
	g.tell("friends do not keep him from winning", g.exit_open and M.remaining() == 0, str(M.remaining()))
## Every kind there is, on his side.
static func pets(g: Node, k: Node) -> void:
	var kinds: Array = Horde.KIND.keys().filter(func(q: String) -> bool: return q in P.MONSTERS.map(func(x: Array) -> String: return x[0]) or Made.BOSSES.has(q) or q == "nest")
	for part in 3:
		fresh(k, Rect2i(4, 6, 32, 28))
		k.m.start = [40.0, 60.0]
		var here: Array = kinds.slice(part * 8, part * 8 + 8)
		k.act(func() -> void:
			for i in here.size():
				Trial.thing(k, String(here[i]), C(8 + (i % 4) * 7, 12 + (i / 4) * 9), {turned = true, wake = 1})
				Trial.thing(k, "husk", C(10 + (i % 4) * 7, 14 + (i / 4) * 9), {wake = 1, n = 2}))
		k.play()
		g.god = true
		await Tour.wait(g, .2)
		var n: int = g.horde.mons.filter(func(m: Horde.Mon) -> bool: return m.ally).size()
		g.tell("all of them are friends", n >= here.size() and g.boss == null, "%d of %d: %s" % [n, here.size(), here])
		g.focus = Vector3(38, 0, 34)
		var left := 99
		for i in 10: # they have to find each other first
			await Tour.wait(g, 1.0)
			left = g.horde.mons.filter(func(m: Horde.Mon) -> bool: return not m.ally).size()
			if left <= here.size() / 2:
				break
		g.tell("the others lose", left <= here.size(), "%d of %d left" % [left, here.size() * 2])
		await g.snap("m2_pets%d" % part)
		g.to_title()
		await g.wait(.3)
## Two floors, a staircase, and he walks up it and down again. Nothing may jump on the way.
static func two(k: Node, r := 0, th := [0, 0], more := []) -> void:
	fresh(k, Rect2i(10, 10, 20, 20))
	k.act(func() -> void:
		k.m.theme = th[0]
		Trial.thing(k, "stairup", Vector2(40, 39), {r = r})
		for t: Array in more:
			Trial.thing(k, t[0], t[1], t[2] if t.size() > 2 else {}))
	k.raise_floor(true, false)
	k.m.theme = th[1]
	for y in range(10, 30):
		for x in range(10, 30):
			k.grid[x + y * 40] = 46
	k.write_grid()
	k.m.things.append(P.make("sofa", Vector2(50, 40)))
	k.m.things.append(P.make("light", Vector2(46, 36)))
	k.m.things.append(P.make("husk", Vector2(28, 28)))
	k.changed()
	k.to_floor(0)
static func stairs_path(M: Made) -> Array:
	var e: Dictionary = M.stack.ways[0]
	var o := []
	for q: Vector2 in [Vector2(-1, 5), Vector2(-1, 2), Vector2(-1, -1.8), Vector2(1, -2), Vector2(1, 1), Vector2(1, 5)]:
		o.append(e.o + e.s * q.x + e.f * q.y)
	return o
static func tread(g: Node, to: Vector2, sp: float, each: Callable) -> void: # on his own feet
	for i in 600:
		var v: Vector2 = to - g.player.p
		if v.length() < .12:
			return
		var d: float = minf(g.get_process_delta_time(), .04)
		g.player.p = g.level.slide(g.player.p + v.normalized() * minf(sp * d, v.length()), .35)
		g.player.v = v.normalized() * sp
		await g.get_tree().process_frame
		each.call()
static func world(g: Node, k: Node, view: int) -> void:
	two(k, 0)
	g.tell("nothing wrong with it", faults(k) == "", faults(k))
	k.m.start = [38.0, 50.0]
	k.play()
	g.god = true
	g.opt.view = view
	var M: Made = g.made
	g.tell("both floors stand", M.stack.on and M.away.size() == 1, str(M.away.size()))
	await Tour.wait(g, .6)
	g.fx.splat(38, 48, 1.4, false, .9)
	var path := stairs_path(M)
	var last := [g.cam.position, g.player.p, 0.0, 0.0, -1, 0.0, 0.0]
	var each := func() -> void:
		var c: Vector3 = g.cam.position
		var up: float = int(M.data.at) * Stack.TALL
		var y: float = up - g.player.sink
		if last[4] >= 0:
			last[2] = maxf(last[2], (c + Vector3(0, up, 0)).distance_to(last[0]))
			last[3] = maxf(last[3], absf(y - last[5]))
		last[0] = c + Vector3(0, up, 0)
		last[5] = y
		last[4] = 1
		last[6] = maxf(last[6], g.get_process_delta_time())
	g.look = Vector2(PI, .25)
	var n := 0
	for p: Vector2 in path:
		var v: Vector2 = p - g.player.p
		if view > 0:
			g.look = Vector2(atan2(v.x, v.y), .22 if n < 5 else 0.0)
			last[4] = -1
		await tread(g, p, 4.6, each)
		await g.snap("w%d_%d" % [view, n])
		last[4] = -1
		n += 1
	g.tell("he is upstairs", int(M.data.at) == 1 and absf(g.player.sink) < .1, "%s %.2f" % [M.data.at, g.player.sink])
	g.tell("the picture never jumps", last[2] < .75, "%.2f m in one frame at most, slowest frame %.0f ms" % [last[2], last[6] * 1000])
	g.tell("changing floors is quick", M.stack.cost < 16000, "%.1f ms" % (M.stack.cost / 1000.0))
	g.tell("nor does he", last[3] < .3, "%.2f" % last[3])
	await Tour.wait(g, .5)
	await g.snap("w%d_up" % view)
	path.reverse()
	for p: Vector2 in path:
		var v: Vector2 = p - g.player.p
		if view > 0:
			g.look = Vector2(atan2(v.x, v.y), -.3)
			last[4] = -1
		await tread(g, p, 4.6, each)
		await g.snap("w%d_%d" % [view, n])
		last[4] = -1
		n += 1
	g.tell("and down again", int(M.data.at) == 0 and absf(g.player.sink) < .1, "%s %.2f" % [M.data.at, g.player.sink])
	g.tell("still no jump", last[2] < .75 and last[3] < .3, "%.2f %.2f, slowest frame %.0f ms" % [last[2], last[3], last[6] * 1000])
	await Tour.wait(g, .5)
	await g.snap("w%d_back" % view)
	g.report("world")
	g.opt.view = 0
## They come up after him, his friends too, and one of the crew.
static func chased(g: Node, k: Node) -> void:
	for turn in 2:
		var list := [["husk", Vector2(52, 50), {n = 3, wake = 1}], ["gnawer", Vector2(54, 46), {n = 3, wake = 1}]] if turn == 0 else [["reaver", Vector2(44, 52), {turned = true}], ["person", Vector2(46, 50), {role = 1}]]
		two(k, 90, [0, 8], list)
		k.m.start = [46.0, 46.0]
		k.play()
		g.god = true
		var M: Made = g.made
		if turn == 0:
			g.tell("they count over all floors", M.remaining() == 7, str(M.remaining()))
		await Tour.wait(g, .4)
		var path := stairs_path(M)
		for p: Vector2 in path:
			await tread(g, p, 5.5, func() -> void: pass)
		await g.snap("wc%d_0" % turn)
		var came := {}
		for i in 100:
			await Tour.wait(g, .1)
			if i in [5, 15, 40]:
				await g.snap("wc%d_%d" % [turn, i])
			for o: Horde.Mon in g.horde.mons:
				if o.via.is_empty() and not o.dead and absf(o.low) < 3 and o.p.distance_to(g.player.p) < 9:
					came[o] = o.ally
		if turn == 0:
			g.tell("they came up the stairs", came.size() == 6, "%d of 6, left below %d" % [came.size(), M.away[0].mons.size()])
		else:
			g.tell("his friend came up", came.values().has(true), str(came.size()))
			g.tell("and the guard", M.tale.folk.any(func(q: Dictionary) -> bool: return q.role == 1 and q.get("via", {}).is_empty() and q.p.distance_to(g.player.p) < 9))
		path.reverse()
		for p: Vector2 in path:
			await tread(g, p, 5.5, func() -> void: pass)
		await Tour.wait(g, 5)
		await g.snap("wc%d_down" % turn)
		g.tell("back down, and they too", int(M.data.at) == 0 and (turn == 0 or g.horde.mons.any(func(o: Horde.Mon) -> bool: return o.ally and o.via.is_empty())))
		g.to_title()
		await g.wait(.3)
## Every way round, and places that look different from each other.
static func turns(g: Node, k: Node) -> void:
	for q: Array in [[90, [2, 5]], [180, [8, 11]], [270, [12, 0]]]:
		two(k, q[0], q[1])
		k.m.start = [30.0, 30.0]
		k.play()
		g.god = true
		var M: Made = g.made
		await Tour.wait(g, .4)
		var path := stairs_path(M)
		g.player.p = path[0]
		g.focus = Vector3(g.player.p.x, 0, g.player.p.y)
		for i in path.size():
			await tread(g, path[i], 5.0, func() -> void: pass)
			if i in [1, 2, 3, 5]:
				await g.snap("wt_%d_%d" % [q[0], i])
		g.tell("up at %d" % q[0], int(M.data.at) == 1, str(M.data.at))
		g.to_title()
		await g.wait(.3)
## A ladder, a lift or a hole: he is never put anywhere, he goes there.
static func upright(g: Node, k: Node, what: String, view := 0) -> void:
	fresh(k, Rect2i(10, 10, 20, 20))
	k.act(func() -> void:
		k.m.start = [40.0, 46.0]
		if what != "shaft":
			Trial.thing(k, what, Vector2(41, 41))
			Trial.thing(k, "person", Vector2(38, 46), {role = 1})
			Trial.thing(k, "reaver", Vector2(44, 46), {turned = true}))
	if what != "shaft":
		k.other_end(k.m.things[0])
	else:
		k.raise_floor(true, false)
	k.to_floor(1)
	k.m.theme = 8 if what == "ladderup" else 13
	for y in range(10, 30):
		for x in range(10, 30):
			k.grid[x + y * 40] = 46
	k.write_grid()
	if what == "shaft":
		k.act(func() -> void:
			Trial.thing(k, "shaft", Vector2(41, 41))
			Trial.thing(k, "person", Vector2(38, 46), {role = 1}))
		k.m.sf = 1
	k.changed()
	await g.wait(1.0)
	await g.snap("wu_%s_make" % what)
	k.to_floor(0)
	g.tell("nothing wrong with it", faults(k) == "", faults(k))
	k.play()
	g.god = true
	g.opt.view = view
	var M: Made = g.made
	var from := int(M.data.at)
	var to := 1 - from
	await Tour.wait(g, .6)
	g.tell("it is one way", M.stack.rides.size() == 1, str(M.stack.rides.size()))
	for turn in (1 if what == "shaft" else 2):
		var t: Dictionary = M.data.things.filter(func(q: Dictionary) -> bool: return q.k in ["ladderup", "ladderdown", "liftcab", "shaft"])[0]
		var c := Made.v2(t.p)
		var most := 0.0
		var last := -99.0
		var shots := 0
		if view > 0:
			g.look = Vector2(PI, .15)
		if what == "shaft":
			await tread(g, c + Vector2(0, .7), 5.0, func() -> void: pass)
		else:
			await tread(g, c + Vector2(0, 1.9), 5.0, func() -> void: pass)
			await Tour.wait(g, .2)
			g.tell("F is offered", not M.tale.near_.is_empty(), str(M.tale.near_.get("say", "")))
			M.tale.use()
		await g.get_tree().process_frame
		var t0: float = g.clock
		while (M.stack.riding() or not M.lift.is_empty() or g.clock - t0 < .3) and g.clock - t0 < 9:
			var h: float = int(M.data.at) * Stack.TALL - g.player.sink
			if last > -90:
				most = maxf(most, absf(h - last))
			last = h
			if M.stack.riding() and M.stack.trip.phase == 1 and shots < 4 and absf(h - from * Stack.TALL) > [.6, 2.0, 3.4, 4.6][shots]:
				await g.snap("wu_%s%d_%d%d" % [what, view, turn, shots])
				shots += 1
				last = -99.0
			await g.get_tree().process_frame
		g.tell("he is there, on his feet", int(M.data.at) == to and absf(g.player.sink) < .05 and not M.stack.riding(), "%s %.2f after %.1f s" % [M.data.at, g.player.sink, g.clock - t0])
		g.tell("without a jump", most < .6, "%.2f m in a frame" % most)
		await Tour.wait(g, 5 if what == "ladderup" else 1)
		await g.snap("wu_%s%d_%dz" % [what, view, turn])
		g.tell("the guard came along", M.tale.folk.any(func(q: Dictionary) -> bool: return q.role == 1 and q.get("via", {}).is_empty()), str(M.tale.folk.size()))
		if what != "shaft":
			g.tell("and his friend", g.horde.mons.any(func(o: Horde.Mon) -> bool: return o.ally and o.via.is_empty()))
		var x := to
		to = from
		from = x
	g.opt.view = 0
## Pictures of the editor itself with stairs, from both floors, and of the big example map.
static func looks_up(g: Node, k: Node) -> void:
	two(k, 0, [0, 2])
	k.want_at = Vector2(40, 40)
	k.want_far = 34
	await g.wait(2.2)
	await g.snap("ed_0")
	k.to_floor(1)
	await g.wait(1.5)
	await g.snap("ed_1")
	k.m.start = [38.0, 50.0]
	k.to_floor(0)
	k.play()
	await Tour.wait(g, .5)
	g.to_title()
	await g.wait(.6)
	await g.snap("ed_2")
	k.fresh_map(Samples.make("down"), "down")
	await g.wait(1.5)
	await g.snap("ed_3")
	k.play()
	g.god = true
	await Tour.wait(g, 1)
	for e: Dictionary in g.made.stack.ways:
		g.player.p = e.o + e.f * 5.0
		g.focus = Vector3(g.player.p.x, 0, g.player.p.y)
		await Tour.wait(g, 1)
		await g.snap("ed_4")
## Real maps somebody made with an older version: they still open, and they still play.
static func mine(g: Node, k: Node) -> void:
	for f in DirAccess.get_files_at("res://shots/mine"):
		if not f.ends_with(".json"):
			continue
		var d: Dictionary = Made.read("res://shots/mine/" + f)
		if d.is_empty():
			g.tell(f + " can be read", false)
			continue
		k.fresh_map(d, f)
		await g.wait(.8)
		k.play()
		g.god = true
		await Tour.wait(g, 2.5)
		g.tell(f + " plays", g.state == "play" and g.made.on, "%d things, %d monsters, %d floors" % [d.things.size(), g.made.remaining(), d.floors.size()])
		await g.snap("mine_%s_play" % f.get_basename())
		g.to_title()
		await g.wait(.3)
## How long a map with three floors takes to build, and how it runs on each of them once it has settled.
static func speed(g: Node, k: Node) -> void:
	k.fresh_map(Samples.make("down"), "down")
	for again in 2:
		var t0 := Time.get_ticks_msec()
		k.play()
		print("never build ", Time.get_ticks_msec() - t0, " ms")
		if again == 0:
			g.to_title()
			await g.wait(.5)
	g.god = true
	var M: Made = g.made
	for i in [2, 1, 0]:
		if i != int(M.data.at):
			M.go(i, M.landing(i, M.data.things.filter(func(t: Dictionary) -> bool: return t.k in ["stairdown", "ladderdown"])[0]))
		await g.wait(3.0)
		for view in [0, 2]:
			g.opt.view = view
			await g.wait(1.0)
			var n := Engine.get_frames_drawn()
			var t := Time.get_ticks_msec()
			await g.wait(2.0)
			var ms := (Time.get_ticks_msec() - t) / float(Engine.get_frames_drawn() - n)
			print("never floor ", i, " view ", view, " ", snappedf(ms, .1), " ms a frame, script ", snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000, .1), " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " tris ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		g.opt.view = 0
## Shots up and down the stairs, from above and through his eyes.
static func guns_(g: Node, k: Node) -> void:
	two(k, 0)
	k.m.start = [38.0, 50.0]
	k.play()
	g.god = true
	var M: Made = g.made
	await Tour.wait(g, .4)
	var path := stairs_path(M)
	var e: Dictionary = M.stack.ways[0]
	var c := func(x: float, z: float) -> Vector2: return e.o + e.s * x + e.f * z
	for view in [0, 2]:
		for q: Array in [["up at one on the steps", 0, c.call(-1, 5.5), c.call(-1, -.5)], ["down from the landing", 0, c.call(-1, -1.6), c.call(-1, 2.6)], ["down from upstairs", 1, c.call(1, 5), c.call(1, 0)], ["up from the landing", 1, c.call(1, -1.6), c.call(1, 2.4)], ["along the flat", 0, c.call(-1, 12), c.call(-1, 6)]]:
			g.horde.clear()
			if int(M.data.at) != q[1]:
				M.go(q[1], q[2])
			g.player.p = q[2]
			g.player.sink = g.level.low(q[2])
			g.opt.view = view
			await Tour.wait(g, .3)
			var m: Horde.Mon = g.horde.add("husk", q[3], false)
			m.hp = 9000.0
			m.top = 9000.0
			var d: Vector2 = q[3] - q[2]
			for id: String in ["shotgun", "plasma"]:
				var hp := m.hp
				g.player.give(id, 200)
				g.player.cur = Arms.LIST.find(Arms.find(id))
				var t0 := Time.get_ticks_msec()
				while Time.get_ticks_msec() - t0 < 1300:
					m.p = q[3]
					m.low = g.level.low(q[3])
					m.push = Vector2()
					g.player.p = q[2]
					g.player.target = q[3]
					g.free_look = true
					var from: float = 1.64 - g.player.sink
					g.look = Vector2(atan2(d.x, d.y), atan2(1.1 - m.low - from, d.length()))
					g.bot_fire = Time.get_ticks_msec() - t0 > 120
					await g.get_tree().process_frame
				await Tour.wait(g, .5)
				g.bot_fire = false
				g.tell("%s, view %d, %s" % [q[0], view, id], m.hp < hp - 5, "%d" % (hp - m.hp))
				await Tour.wait(g, .1)
	g.opt.view = 0
