extends RefCounted
## The third half: finishes, roofs, weather, the outside, and where they come from.
const P := preload("res://dev/pieces.gd")
const Trial := preload("res://dev/trial.gd")
const T2 := preload("res://dev/trial2.gd")
const Samples := preload("res://dev/samples.gd")
static func C(x: float, y: float) -> Vector2:
	return Vector2(x + .5, y + .5) * 2
static func go(g: Node, k: Node, what: String) -> void:
	match what:
		"maker_out": await out(g, k)
		"maker_rooms": await rooms(g, k)
		"maker_sky": await sky(g, k)
		"maker_keep": await mine(g, k)
		"maker_walk": await walk(g, k)
		"maker_paint": await paint(g, k)
		"maker_mouths": await mouths(g, k)
		"maker_solid": await solid(g, k)
		"maker_still": await still(g, k)
		"maker_every1": await every(g, k, [1, 2, 23, 10, 4, 5, 13])
		"maker_every2": await every(g, k, [6, 8, 11, 9, 0, 7, 21, 22, 12])
		"maker_every3": await every(g, k, [24, 30, 25, 17, 15])
		"maker_every4": await every(g, k, [28, 14, 3, 16, 26, 27, 18, 20, 19])
		"maker_every5": await every(g, k, [31, 32, 33, 34, 35, 36, 37, 38])
		"maker_every6": await every(g, k, [39, 40, 41, 42, 43, 44, 45])
		"maker_buttons": await buttons(g, k)
		"maker_time": await time(g, k)
static func out(g: Node, k: Node) -> void:
	k.fresh_map(Samples.make("street"), "Saint Orla")
	await g.wait(3)
	g.tell("the street has nothing wrong with it", T2.faults(k) == "", T2.faults(k))
	k.want_at = Vector2(40, 42)
	k.want_far = 70
	await g.wait(2)
	await g.snap("m3_street")
	k.want_at = Vector2(40, 26)
	k.want_far = 34
	await g.wait(1.5)
	await g.snap("m3_street_near")
	for q: Array in Samples.OUTSIDE:
		k.fresh_map(Samples.outside(q[0]))
		k.want_at = Vector2(40, 40)
		k.want_far = 66
		await g.wait(2.5)
		g.tell(q[0] + " has nothing wrong with it", T2.faults(k) == "", T2.faults(k))
		await g.snap("m3_o_" + q[0])
	k.desk.new_map()
	await g.wait(.5)
	await g.snap("m3_new")
	k.desk.shut()
static func rooms(g: Node, k: Node) -> void:
	T2.fresh(k, Rect2i(0, 0, 0, 0))
	var a := P.ROOMS.size() - 9
	for i in 9:
		if i == 6:
			await rooms_pic(g, k, "m3_rooms_in")
			T2.fresh(k, Rect2i(0, 0, 0, 0))
			k.m.theme = 8
		k.pick_room(P.stamp(a + i))
		k.put_stamp(C(7 + (i % 3) * 15 - (1 if i % 3 == 2 else 0), 8 + (i / 3 % 2) * 13))
	k.write_grid()
	k.changed()
	await rooms_pic(g, k, "m3_rooms_out")
	# a quarter turn takes the paint along
	T2.fresh(k, Rect2i(0, 0, 0, 0))
	var s := P.stamp(a + 2)
	k.pick_room(s)
	k.put_stamp(C(10, 10))
	k.pick_room(P.turned(s))
	k.put_stamp(C(28, 10))
	k.pick_room(P.flipped(s))
	k.put_stamp(C(10, 26))
	k.write_grid()
	k.changed()
	var n := [0, 0, 0]
	for y in 40:
		for x in 40:
			var w := 0 if x < 19 and y < 18 else 1 if y < 18 else 2
			for d in 4:
				n[w] += int(k.wl[(x + y * 40) * 4 + d] == 72)
	g.tell("turned and mirrored rooms keep every painted wall", n[0] > 20 and n[0] == n[1] and n[0] == n[2], str(n))
	await rooms_pic(g, k, "m3_rooms_turned")
static func rooms_pic(g: Node, k: Node, id: String) -> void:
	k.write_grid()
	k.changed()
	k.tool = "pick"
	k.stamp = {}
	k.want_at = Vector2(42, 28)
	k.want_far = 58
	await g.wait(3)
	await g.snap(id)
static func sky(g: Node, k: Node) -> void:
	var m := Samples.make("street")
	for i in Skies.LIST.size():
		m.sky = i
		k.fresh_map(m.duplicate(true), "S")
		k.play()
		g.god = true
		g.opt.view = 1
		await Trial.walk(g, C(19.5, 33), .1)
		g.look = Vector2(PI, .02)
		await Tour.wait(g, 1.2)
		await g.snap("m3_sky%d" % i)
		if i in [0, 6]:
			g.opt.view = 0
			await Tour.wait(g, .8)
			await g.snap("m3_top%d" % i)
		g.to_title()
		await g.wait(.2)
	g.opt.view = 0
	g.tell("every weather runs", true)
static func walk(g: Node, k: Node) -> void:
	var m := Samples.make("street")
	k.fresh_map(m, "S")
	k.play()
	g.god = true
	var R: Variant = g.made
	g.tell("it starts outside", g.state == "play" and R.on)
	for v: int in [0, 2]:
		g.opt.view = v
		var i := 0
		for q: Array in [[4.5, 31.5, 1.6], [19.5, 24, PI], [19.5, 20.6, PI], [19.5, 17.9, PI], [20, 11.5, PI], [12, 9.5, PI * .5], [9, 16.5, PI], [10, 7, PI], [18.5, 7, PI], [30, 17, 0], [30.5, 22, 0]]:
			await Trial.walk(g, C(q[0], q[1]), .1)
			g.look = Vector2(q[2], .02)
			await Tour.wait(g, .8)
			await g.snap("m3_w%d_%d" % [v, i])
			i += 1
	g.report("street")
	g.opt.view = 0
static func fresh_box(k: Node) -> void:
	T2.fresh(k)
	for y in range(11, 29):
		for x in range(11, 29):
			if k.grid[x + y * 40] == 32:
				k.grid[x + y * 40] = 35
	k.write_grid()
	k.changed()
## Two rooms with one thin wall between them: painting one side leaves the other alone.
static func one_side(g: Node, k: Node) -> void:
	var was: String = JSON.stringify(k.m)
	k.choose("#")
	k.use("line")
	Trial.stroke(k, C(20, 12), C(20, 27))
	var wl := func(x: int, y: int, d: int) -> int: return k.wl[(x + y * 40) * 4 + d] - 64
	k.choose("cw_5")
	k.use("brush")
	Trial.stroke(k, Vector2(40.4, 31), Vector2(40.4, 41)) # the left half of the wall itself
	g.tell("one side is painted", range(15, 21).all(func(y: int) -> bool: return wl.call(20, y, 3) == 5))
	g.tell("the other side is not", range(15, 21).all(func(y: int) -> bool: return wl.call(20, y, 1) != 5))
	k.choose("cw_7")
	Trial.stroke(k, Vector2(42.4, 31), Vector2(42.4, 41)) # from the floor on the right
	g.tell("each side its own", range(15, 21).all(func(y: int) -> bool: return wl.call(20, y, 1) == 7 and wl.call(20, y, 3) == 5))
	k.use("fill")
	Trial.stroke(k, C(25, 20), C(25, 20))
	g.tell("a room fills only its own sides", wl.call(20, 22, 1) == 7 and wl.call(20, 22, 3) != 7)
	k.press(Vector2(40.4, 35), true)
	k.release(Vector2(40.4, 35))
	g.tell("so does taking it off", wl.call(20, 17, 3) <= 0 and wl.call(20, 17, 1) == 7)
	k.take(JSON.parse_string(was))
	k.changed()
static func paint(g: Node, k: Node) -> void:
	fresh_box(k)
	var fl := func(x: int, y: int) -> int: return k.fl[x + y * 40] - 64
	var wl := func(x: int, y: int, d: int) -> int: return k.wl[(x + y * 40) * 4 + d] - 64
	var count := func(n: int) -> int:
		var c := 0
		for b: int in k.fl:
			c += int(b == 64 + n)
		return c
	k.choose("cf_6")
	k.use("brush")
	k.size = 1
	Trial.stroke(k, C(14, 14), C(20, 14))
	g.tell("the brush paints the floor", count.call(6) == 7 and fl.call(17, 14) == 6, str(count.call(6)))
	k.use("box")
	Trial.stroke(k, C(14, 16), C(17, 18))
	g.tell("so does a box", count.call(6) == 7 + 12, str(count.call(6)))
	k.undo()
	g.tell("undo takes the box off", count.call(6) == 7, str(count.call(6)))
	k.redo()
	g.tell("redo puts it back", count.call(6) == 19)
	k.choose("cf_11")
	k.use("fill")
	Trial.stroke(k, C(25, 25), C(25, 25))
	g.tell("fill does the whole room", count.call(11) >= 16 * 16 - 19, str(count.call(11)))
	k.choose("cw_8")
	k.use("fill")
	Trial.stroke(k, C(25, 25), C(25, 25))
	g.tell("fill does every wall of a room", wl.call(11, 15, 1) == 8 and wl.call(28, 20, 3) == 8 and wl.call(15, 11, 0) == 8 and wl.call(20, 28, 2) == 8)
	g.tell("and not the outside of it", wl.call(11, 15, 3) <= 0)
	k.choose("cw_15")
	k.use("brush")
	Trial.stroke(k, C(15, 11), C(18, 11))
	g.tell("one wall by itself", wl.call(16, 11, 0) == 15 and wl.call(22, 11, 0) == 8)
	one_side(g, k)
	var t: String = JSON.stringify(k.m)
	var b := Made.mend(JSON.parse_string(t))
	g.tell("it is kept in the file", b.fl == k.m.fl and b.wl == k.m.wl and b.fl != "")
	await g.wait(1.5)
	k.want_at = Vector2(40, 40)
	k.want_far = 36
	await g.wait(1)
	await g.snap("m3_paint")
	var seen := {}
	for i: int in P.order():
		for q: Array in P.tab(i):
			seen[q[0]] = seen.get(q[0], 0) + 1
	var lost: Array = Stage.SETS.reduce(func(o: Array, d: Dictionary) -> Array: return o + d.keys(), []).filter(func(id: String) -> bool: return not seen.has(id))
	g.tell("every piece is in one tab, once", lost.is_empty() and seen.values().all(func(n: int) -> bool: return n == 1), str(lost) + str(seen.keys().filter(func(id: String) -> bool: return seen[id] > 1)))
	while k.desk.pic_view != null:
		await g.get_tree().process_frame
	for i: int in P.order():
		k.set("tab", i)
		k.desk.tray()
		await g.wait(.4)
		await g.snap("m3_tab%d" % i)
	k.play()
	await Tour.wait(g, 1)
	await g.snap("m3_paint_play")
	g.tell("the level wears it", Coat.on_floor(g.level, 17, 14) == 11 and Coat.on_wall(g.level, 16, 11, Vector2i(0, 1)) == 15)
	g.to_title()
static func far_off(g: Node, pts: Array) -> Array:
	var o := []
	for m: Horde.Mon in g.horde.mons:
		if m.kind != "part" and not m.has_meta("seen"):
			m.set_meta("seen", true)
			var d := 99.0
			for p: Vector2 in pts:
				d = minf(d, m.p.distance_to(p))
			o.append(snappedf(d, .1))
	return o
static func mouths(g: Node, k: Node) -> void:
	fresh_box(k)
	k.m.start = [40.0, 40.0]
	k.m.rules.flow = 3
	var A := {}
	A.v = Trial.thing(k, "sp_vent", Vector2(30, 24), {no = 1})
	A.s = Trial.thing(k, "sp_shaft", Vector2(52, 52), {no = 2})
	A.b = Trial.thing(k, "sp_burrow", Vector2(28, 52), {no = 3, off = true, on = 5})
	k.changed()
	k.play()
	g.god = true
	var M: Variant = g.made
	var all := []
	for i in 40:
		await Tour.wait(g, .5)
		all += far_off(g, [Vector2(30, 24), Vector2(52, 52)])
		if i == 12:
			await g.snap("m3_mouths")
	g.tell("strays only come out of them", all.size() >= 4 and all.all(func(d: float) -> bool: return d < 2.6), str(all))
	Trial.clean(g)
	far_off(g, [])
	for i in 6: # a wave that may only use number 2
		M.rising.append([g.clock + .1 + i * .1, "gnawer", Vector2(40, 40), null, null, 2])
	M.stray = 99.0
	var two := []
	print("mouths ", M.tale.mouths.map(func(q: Dictionary) -> Array: return [q.t.k, q.t.no, q.on, q.cd, q.p, q.u]), " alive ", g.horde.mons.size(), " of ", g.max_alive, " state ", g.state)
	var no: Array = [Vector2(52, 52)]
	for i in 24:
		await Tour.wait(g, .25)
		two += far_off(g, no)
		if i % 6 == 0: print(i, " rising ", M.rising.size(), " mons ", g.horde.mons.size(), " ", M.tale.mouth_for("gnawer", 2).keys())
	g.tell("a wave keeps to its number", two.size() == 6 and two.all(func(d: float) -> bool: return d < 2.6), str(two))
	var burrow: Dictionary = M.tale.mouths.filter(func(q: Dictionary) -> bool: return q.t.k == "sp_burrow")[0]
	g.tell("one that is shut stays shut", not burrow.on)
	M.wire(5) if M.has_method("wire") else M.tale.wire(5)
	await Tour.wait(g, .3)
	g.tell("a signal opens it", burrow.on)
	var stuck := 0
	for m: Horde.Mon in g.horde.mons:
		stuck += int(m.kind != "part" and not g.level.at(int(m.p.x / 2), int(m.p.y / 2)))
	g.tell("nobody is left in a wall", stuck == 0, str(stuck))
	g.to_title()
	# a zone's waves and an event's monsters use them too
	fresh_box(k)
	k.m.start = [40.0, 40.0]
	Trial.thing(k, "sp_vent", Vector2(30, 24), {no = 1})
	Trial.thing(k, "sp_shaft", Vector2(52, 52), {no = 2})
	Trial.thing(k, "zone", Vector2(40, 40), {q = [18, 18, 4, 4], waves = 1, mobs = [["gnawer", 5]], from = 1})
	Trial.thing(k, "event", Vector2(40, 40), {q = [18, 18, 4, 4], when = "enter", acts = [{a = "mobs", v = "husk", n = 3, from = 2}]})
	k.changed()
	k.play()
	g.god = true
	var z := {gnawer = [], husk = []}
	for i in 28:
		await Tour.wait(g, .25)
		for m: Horde.Mon in g.horde.mons:
			if z.has(m.kind) and not m.has_meta("seen"):
				m.set_meta("seen", true)
				z[m.kind].append(snappedf(m.p.distance_to(Vector2(30, 24) if m.kind == "gnawer" else Vector2(52, 52)), .1))
	g.tell("a zone sends its wave through its own", z.gnawer.size() == 5 and z.gnawer.all(func(d: float) -> bool: return d < 2.6), str(z.gnawer))
	g.tell("an event does too", z.husk.size() == 3 and z.husk.all(func(d: float) -> bool: return d < 2.6), str(z.husk))
	g.to_title()
	# without any, it is as it always was
	fresh_box(k)
	k.m.rules.flow = 3
	k.changed()
	k.play()
	g.god = true
	await Tour.wait(g, 9)
	g.tell("without any they still come", far_off(g, []).size() > 0)
	g.to_title()
	# they work the clock by themselves
	fresh_box(k)
	Trial.thing(k, "sp_hatch", Vector2(30, 30), {every = 1, all = 5, w = "husk", least = 2})
	k.changed()
	k.play()
	g.god = true
	await Tour.wait(g, 9)
	var h: Array = g.horde.mons.filter(func(m: Horde.Mon) -> bool: return m.kind == "husk")
	g.tell("one that works by itself stops at five", h.size() == 5, str(h.size()))
	g.to_title()
## Walls are solid from every side, however the camera is turned.
static func solid(g: Node, k: Node) -> void:
	var f := OS.get_environment("CS_MAP")
	var maps := [["street", Samples.make("street")]]
	if f != "":
		maps.push_front(["own", JSON.parse_string(FileAccess.get_file_as_string(f))])
	for q: Array in maps:
		k.fresh_map(q[1], "S")
		k.want_at = Made.v2(q[1].start) + Vector2(0, -8)
		k.want_far = 30
		await g.wait(.6)
		var n := hollow(g.level)
		g.tell(q[0] + ": no wall is hollow", n[0] > 0 and n[1] == 0, str(n))
		for i in 4:
			k.want_yaw = PI / 4 + i * PI / 2
			k.want_tilt = .6
			await g.wait(1.6)
			await g.snap("m3_solid_%s%d" % [q[0], i])
	k.play()
	g.god = true
	await Tour.wait(g, 1.5)
	await g.snap("m3_solid_play")
	g.to_title()
	await g.wait(.3)
## [sides that stand free, sides with nothing on them]
static func hollow(L: Level) -> Array:
	var tops := {}
	var skins := {}
	for n in L.get_children():
		if not n is MultiMeshInstance3D:
			continue
		for i in n.multimesh.instance_count:
			var x: Transform3D = n.multimesh.get_instance_transform(i)
			if n.multimesh.mesh is PlaneMesh and absf(x.origin.y - 2.5) < .02:
				tops[Vector2i(floori(x.origin.x / 2), floori(x.origin.z / 2))] = true
			elif absf(x.origin.y) < .01:
				skins[Vector4i(roundi(x.origin.x), roundi(x.origin.z), roundi(x.basis.z.x), roundi(x.basis.z.z))] = true
	var all := 0
	var bad := 0
	for c: Vector2i in tops:
		for q: Vector2i in Coat.WAYS:
			if tops.has(c + q):
				continue
			all += 1
			if not skins.has(Vector4i(c.x * 2 + 1 + q.x, c.y * 2 + 1 + q.y, q.x, q.y)):
				bad += 1
	return [all, bad]
## Nothing on the table moves until it is asked to.
static func still(g: Node, k: Node) -> void:
	var m := Made.blank()
	var i := 0
	for id: String in ["husk", "brute", "clerk", "beacon", "fan", "light", "acid"]:
		if not (Horde.KIND.has(id) or Stage.has(id) or id in ["light", "acid"]):
			continue
		m.things.append({k = id, p = [34.0 + (i % 4) * 4, 36.0 + (i / 4) * 5], n = 1, r = 0, e = 2.0, f = 1, c = "white", s = 1.0})
		i += 1
	k.fresh_map(m, "T")
	k.want_at = Vector2(40, 40)
	k.want_far = 24
	var was: bool = k.prefs.moves
	for on: bool in [false, true]:
		k.prefs.moves = on
		await g.wait(6.0)
		var a: Image = g.get_viewport().get_texture().get_image()
		await g.wait(.9)
		var b: Image = g.get_viewport().get_texture().get_image()
		var n := 0
		for y in range(80, 500, 3):
			for x in range(200, 980, 3):
				var p := a.get_pixel(x, y)
				var q := b.get_pixel(x, y)
				if absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b) > .12:
					n += 1
		g.tell("moving" if on else "standing still", n > 60 if on else n < 30, str(n))
		await g.snap("m3_still%d" % int(on))
	k.prefs.moves = was
	k.desk.more()
	await g.wait(.4)
	await g.snap("m3_more")
	k.desk.shut()
## Every piece of these tabs: put down with the mouse, picked up again, every row beside it pressed, saved, read back, undone.
static func every(g: Node, k: Node, tabs: Array) -> void:
	var count := 0
	var pressed := 0
	var wrong := []
	for i: int in tabs:
		for q: Array in P.tab(i):
			var id: String = q[0]
			var m := Made.blank()
			for y in range(24, 28):
				m.tiles[17 + y * 40] = "#"
			if i == P.ROOMS_TAB:
				continue
			k.fresh_map(m, "T")
			k.tab = i
			k.choose(id)
			var before: String = JSON.stringify([k.m.things, k.m.tiles, k.m.get("fl"), k.m.get("wl"), Array(k.grid), Array(k.fl), Array(k.wl), k.m.start, k.m.exit])
			var a := C(20, 21)
			if id.begins_with("cw_"):
				a = C(17, 25)
			elif Stage.on_wall(id):
				a = Vector2(36.5, 51)
			var b := C(23, 23) if P.area(id) else a
			k.hover = a
			Trial.stroke(k, a, b)
			k.write_grid()
			k.stale = false
			var after: String = JSON.stringify([k.m.things, k.m.tiles, k.m.get("fl"), k.m.get("wl"), Array(k.grid), Array(k.fl), Array(k.wl), k.m.start, k.m.exit])
			if after == before and id not in [".", "cf_0", "cw_0"]:
				wrong.append(id + " cannot be put on open floor")
				continue
			count += 1
			if k.m.things.is_empty():
				continue
			var t: Dictionary = k.m.things[-1]
			k.use("pick")
			k.sel = [t]
			k.desk.panel()
			var tries := 0
			while tries < 40:
				var rows: Array = k.desk.rows.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c is Slab)
				if tries >= rows.size():
					break
				var s: Slab = rows[tries]
				tries += 1
				if s.cap.text.begins_with("Play"):
					continue
				if s.step.is_valid():
					s.step.call(1)
					if is_instance_valid(s):
						s.step.call(1)
				else:
					s.pressed.emit()
				pressed += 1
				if k.desk.modal:
					k.desk.shut()
				if g.state != "make":
					wrong.append("%s: %s leaves the table" % [id, s.cap.text if is_instance_valid(s) else "?"])
					return
				if k.sel.is_empty() or not is_same(k.sel[0], t):
					if t not in k.m.things:
						break
					k.sel = [t]
					k.desk.panel()
			k.stale = true # built once, with everything about it changed
			await g.get_tree().process_frame
			var kept: Dictionary = JSON.parse_string(JSON.stringify(k.m))
			var again := Made.mend(kept)
			if again.things.size() != k.m.things.size():
				wrong.append("%s is lost when the map is read back, %d of %d" % [id, again.things.size(), k.m.things.size()])
	g.tell("every piece can be put down and changed", wrong.is_empty() and count > 0, "%d pieces, %d presses. %s" % [count, pressed, ", ".join(wrong)])
## Every button on the bar, in the windows, and beside the map.
static func buttons(g: Node, k: Node) -> void:
	k.fresh_map(Samples.make("street"), "Buttons")
	await g.wait(1)
	k.save()
	var n := 0
	for w: String in ["menu", "new_map", "open_maps", "help", "more", "campaigns", "floors", "layers", "earlier"]:
		var i := 0
		while i < 40:
			k.desk.call(w)
			await g.get_tree().process_frame
			var all: Array = k.desk.modal.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c is Slab)
			if i >= all.size():
				break
			var s: Slab = all[i]
			i += 1
			if s.cap.text in ["Quit", "Play it"] or s.cap.text.begins_with("Play"):
				continue
			var what := w + ": " + s.cap.text
			var t0 := Time.get_ticks_msec()
			printerr("press ", what)
			s.pressed.emit()
			n += 1
			await g.get_tree().process_frame
			if Time.get_ticks_msec() - t0 > 1500:
				printerr("slow ", what, " ", Time.get_ticks_msec() - t0)
			if g.state != "make":
				g.tell("%s in %s stays on the table" % [s.cap.text if is_instance_valid(s) else "?", w], false)
				return
			k.desk.shut()
	g.tell("every window button works", n > 40, "%d presses" % n)
	k.fresh_map(Samples.make("street"), "Buttons")
	k.sel = []
	k.desk.panel()
	n = 0
	for i in 160:
		if i % 40 == 0:
			k.sel = []
			k.desk.page = k.desk.PAGES[i / 40][0]
			k.desk.panel()
		var all: Array = k.desk.rows.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c is Slab)
		var at: int = i % 40
		if at >= all.size():
			continue
		if all[at].step.is_valid():
			all[at].step.call(1)
		else:
			all[at].pressed.emit()
		n += 1
		await g.wait(.05)
		if k.desk.modal:
			k.desk.shut()
	g.tell("every map setting works", n > 8 and Level.THEMES.size() > int(k.m.theme), "%d presses" % n)
	for i in 80:
		k.undo()
	for i in 80:
		k.redo()
	g.tell("a long way back and forth", not k.m.is_empty())
## How long the big things take, in ms.
static func time(g: Node, k: Node) -> void:
	for w: String in ["new_map", "open_maps", "campaigns", "floors", "help"]:
		var t := Time.get_ticks_msec()
		k.desk.call(w)
		await g.get_tree().process_frame
		await g.get_tree().process_frame
		printerr("open ", w, " ", Time.get_ticks_msec() - t)
	k.desk.shut()
	for q: Array in Samples.LIST:
		var t := Time.get_ticks_msec()
		var m := Samples.make(q[0])
		var t1 := Time.get_ticks_msec()
		k.fresh_map(m, q[0])
		var t2 := Time.get_ticks_msec()
		await g.get_tree().process_frame
		await g.get_tree().process_frame
		printerr("sample ", q[0], " make ", t1 - t, " take ", t2 - t1, " draw ", Time.get_ticks_msec() - t2, " built ", k.built_ms)
		t = Time.get_ticks_msec()
		k.changed()
		await g.get_tree().process_frame
		await g.get_tree().process_frame
		printerr("   one change ", Time.get_ticks_msec() - t)
		g.tell("an edit does not hold him up: " + q[0], Time.get_ticks_msec() - t < 900, "%d ms" % (Time.get_ticks_msec() - t))

## A room he made himself: taken with one click, put down again, kept, renamed and thrown away.
static func mine(g: Node, k: Node) -> void:
	for f in DirAccess.get_files_at(k.dir() + "/rooms"): DirAccess.remove_absolute(k.dir() + "/rooms/" + f)
	k.fresh_map(Made.blank()); await g.wait(.5)
	for y in 40: for x in 40: k.ink(Vector2i(x, y), "#")
	for y in range(4, 11): for x in range(4, 12): k.ink(Vector2i(x, y), ".")
	for x in range(12, 18): k.ink(Vector2i(x, 7), ".")
	k.act(func() -> void:
		for q: Array in [["sofa", 6, 6, 0], ["lever", 9, 5, 0], ["crate", 10, 9, 0], ["husk", 7, 9, 0], ["barrel", 15.5, 7.5, 0]]:
			var t: Dictionary = P.make(q[0], Vector2(q[1], q[2]) * 2); t.r = q[3]; k.m.things.append(t)
		k.m.things[1].sends = 3
		var d: Dictionary = P.make("door", Vector2(25, 15)); d.q = [12, 7, 1, 1]; d.how = "wire"; d.on = 3; k.m.things.append(d))
	await g.wait(1.5); k.use("copy"); k.hover = Vector2(14, 14); var n: int = k.m.things.size()
	k.press(Vector2(14, 14)); k.release(Vector2(14, 14)); await g.wait(.4)
	var s: Dictionary = k.stamp; g.tell("one click takes the room", not s.is_empty() and s.w == 10 and s.h == 9, "%s by %s" % [s.get("w"), s.get("h")])
	g.tell("with what is in it and its door", s.things.size() == 5 and s.things.any(func(t: Dictionary) -> bool: return t.k == "door"), str(s.things.map(func(t: Dictionary) -> String: return t.k)))
	g.tell("nothing taken from the map", k.m.things.size() == n); g.tell("photographed", k.stamp_pic != null); await g.snap("mine_1")
	k.press(Vector2(50, 50)); k.release(Vector2(50, 50)); await g.wait(.8)
	var levers: Array = k.m.things.filter(func(t: Dictionary) -> bool: return t.k == "lever"); var doors: Array = k.m.things.filter(func(t: Dictionary) -> bool: return t.k == "door")
	g.tell("put down again", levers.size() == 2 and doors.size() == 2); g.tell("each lever works its own door", int(levers[0].sends) != int(levers[1].sends) and int(doors[1].on) == int(levers[1].sends) and int(doors[0].on) == 3, "%s %s" % [levers, doors])
	k.spin(1); k.desk.ask_room(); await g.wait(.3); await g.snap("mine_2"); k.desk.shut(); k.keep_room("Cell"); await g.wait(.3)
	var L: Array = k.rooms().filter(func(d: Dictionary) -> bool: return d.has("file")); g.tell("kept under its name", L.size() == 1 and L[0].name == "Cell" and FileAccess.file_exists(L[0].file.get_basename() + ".png")); if L.is_empty(): return
	g.tell("turned with its picture", L[0].w == 9 and Image.load_from_file(L[0].file.get_basename() + ".png").get_width() < Image.load_from_file(L[0].file.get_basename() + ".png").get_height())
	k.desk.next_room(-1); await g.wait(.4); await g.snap("mine_3"); k.desk.room_menu(L[0]); await g.wait(.3); await g.snap("mine_4"); k.desk.shut()
	k.call_room(L[0], "Quarantine"); k.stamp.name = ""; k.keep_room("Quarantine"); L = k.rooms().filter(func(d: Dictionary) -> bool: return d.has("file")); var names := L.map(func(d: Dictionary) -> String: return d.name); g.tell("renamed, and no two alike", "Quarantine" in names and "Quarantine 2" in names, str(names))
	k.fresh_map(Made.blank()); k.pick_room(L[0]); k.put_stamp(Vector2(40, 40)); g.tell("works on another map", k.m.things.filter(func(t: Dictionary) -> bool: return t.k == "sofa").size() == 1)
	for d: Dictionary in L: k.bin_room(d)
	g.tell("thrown away", k.rooms().all(func(d: Dictionary) -> bool: return not d.has("file")) and DirAccess.get_files_at(k.dir() + "/rooms").is_empty())
