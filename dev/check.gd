extends RefCounted
## Reads a map the way a player would walk it, and says what is wrong before anybody plays it.
const N := 40
const P := preload("res://dev/pieces.gd")
static func cell(p: Array) -> Vector2i: return Vector2i(floori(p[0] / 2.0), floori(p[1] / 2.0))
static func walk(s: String, c: Vector2i) -> bool: return c.x >= 0 and c.y >= 0 and c.x < N and c.y < N and Made.CODE[s[c.x + c.y * N]][0] == 1
const AROUND := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
## Which card a locker or an event hands over, if it does.
static func card_in(w: String) -> String:
	return w.substr(5) if w.begins_with("card_") else ""
## Always on, and enough to kill him: nobody should have to walk through this.
static func deadly(t: Dictionary) -> bool:
	return P.hazard(t.k) and not t.get("off", false) and float(t.get("beat", 0)) == 0 and int(t.get("dmg", Tale.USUAL[t.k])) >= 3
## Every tile that can be stood on sooner or later, as (x, y, floor): cards, switches, signals, secrets and stairs
## are used as soon as they can be reached. Careful: he does not set foot in what would kill him.
static func reach(m: Dictionary, careful := false) -> Dictionary:
	var walls := []
	var shut := [] # for every floor: tile -> the doors and hazards in the way
	var stuff := []
	for i in m.floors.size():
		var s := Made.tiles_on(m, i)
		walls.append(s)
		var d := {}
		var L := Made.things_on(m, i)
		stuff.append(L)
		for t: Dictionary in L:
			var cells := []
			if t.k in ["door", "secret"]:
				cells = Tale.tiles(t)
			elif t.k == "car":
				cells = Made.car_cells(t)
			elif careful and deadly(t):
				cells = Tale.tiles(t)
			elif t.k == "unseen" and t.get("him", true) and not t.get("off", false):
				cells = Tale.tiles(t)
			for c: Vector2i in cells:
				if not d.has(c):
					d[c] = []
				d[c].append(t)
		shut.append(d)
	var got := {}
	var a := cell(m.start)
	if not walk(walls[int(m.sf)], a):
		return got
	var cards := {}
	var opened := {}
	var sent := {}
	var seen := {} # floors he has been on
	var pads := []
	for i in stuff.size():
		for t: Dictionary in stuff[i]:
			if t.k == "portal":
				pads.append([i, t])
	var first := Vector3i(a.x, a.y, int(m.sf))
	var todo := [first]
	var wait := {}
	got[first] = true
	var free := func(q: Vector3i) -> bool:
		for t: Dictionary in shut[q.z].get(Vector2i(q.x, q.y), []):
			var on := int(t.get("on", 0))
			if on > 0 and sent.has(on):
				continue
			match t.k:
				"door":
					var how: String = t.get("how", "card")
					if opened.has(t.c) and how in ["card", "wire"]:
						continue
					if how == "near" or how == "card" and cards.has(t.c) or how == "scan" and (not t.get("card", false) or cards.has(t.c)):
						continue
				"secret":
					if int(t.get("how", 0)) != 2:
						continue
			return false
		return true
	var been := func(t: Dictionary, i: int) -> bool:
		if t.has("q"):
			for c: Vector2i in Tale.tiles(t):
				if got.has(Vector3i(c.x, c.y, i)):
					return true
			return false
		var c := cell(t.p)
		if got.has(Vector3i(c.x, c.y, i)):
			return true
		return Stage.stands(t.k) and AROUND.any(func(u: Vector2i) -> bool: return got.has(Vector3i(c.x + u.x, c.y + u.y, i)))
	var go_to := func(i: int, p: Vector2) -> void:
		var c := Vector2i(p / 2.0)
		var q := Vector3i(c.x, c.y, i)
		if walk(walls[i], c) and not got.has(q):
			got[q] = true
			todo.append(q)
	var more := true
	while more:
		more = false
		while not todo.is_empty():
			var c: Vector3i = todo.pop_back()
			seen[c.z] = true
			for u: Vector2i in AROUND:
				var n := Vector3i(c.x + u.x, c.y + u.y, c.z)
				if got.has(n) or not walk(walls[n.z], Vector2i(n.x, n.y)):
					continue
				if not free.call(n):
					wait[n] = true
					continue
				got[n] = true
				todo.append(n)
		var had := cards.size() + opened.size() + sent.size()
		for i: int in seen.keys():
			for t: Dictionary in stuff[i]:
				var there: bool = been.call(t, i)
				if t.k == "event":
					match t.get("when", "enter"):
						"wire":
							there = sent.has(int(t.get("on", 0)))
						"time", "start":
							there = true
						_:
							there = there or int(t.get("on", 0)) > 0 and sent.has(int(t.on))
				if not there:
					continue
				if int(t.get("sends", 0)) > 0:
					sent[int(t.sends)] = true
				match t.k:
					"card":
						cards[t.c] = true
					"switch":
						opened[t.c] = true
					"locker_", "sbox":
						if card_in(t.get("w", "")) != "":
							cards[card_in(t.w)] = true
					"zone":
						if t.get("opens", "") != "":
							opened[t.opens] = true
					"event":
						for x: Dictionary in t.get("acts", []):
							if x.a == "open":
								opened[x.v] = true
							elif x.a == "wire":
								sent[int(x.n)] = true
							elif x.a == "give" and card_in(str(x.v)) != "":
								cards[card_in(str(x.v))] = true
					"stairup", "ladderup":
						if i + 1 < stuff.size():
							go_to.call(i + 1, Made.land(m, i + 1, t))
					"stairdown", "ladderdown", "shaft":
						if i > 0:
							go_to.call(i - 1, Made.land(m, i - 1, t))
					"liftcab":
						for j in stuff.size():
							if j != i and stuff[j].any(func(q: Dictionary) -> bool: return q.k == "liftcab"):
								go_to.call(j, Made.land(m, j, t))
					"portal":
						if not t.get("off", false) or sent.has(int(t.get("on", 0))):
							for q: Array in pads:
								if q[1].c == t.c:
									go_to.call(q[0], Made.v2(q[1].p))
		if cards.size() + opened.size() + sent.size() > had:
			more = true
		for n: Vector3i in wait.keys():
			if got.has(n) or free.call(n):
				wait.erase(n)
				if not got.has(n):
					got[n] = true
					todo.append(n)
		more = more or not todo.is_empty()
	return got
## [how bad (2 broken, 1 worth a look), what, where or null, which floor]
static func run(m: Dictionary) -> Array:
	var o := []
	var many_floors: bool = m.floors.size() > 1
	var add := func(bad: int, what: String, p: Variant, i: int) -> void:
		o.append([bad, what + (", on " + Made.floor_name(m, i) if many_floors and p != null and i != int(m.at) else ""), p, i])
	var sf := int(m.sf)
	var ef := int(m.ef)
	if not walk(Made.tiles_on(m, sf), cell(m.start)):
		return [[2, "The start is inside a wall", Made.v2(m.start), sf]]
	var got := reach(m)
	var n := {}
	var many := {}
	var all := []
	var senders := {}
	var mortal := {} # how many of each kind can be killed
	var hearers := {}
	for i in m.floors.size():
		for t: Dictionary in Made.things_on(m, i):
			all.append([i, t])
			if int(t.get("sends", 0)) > 0:
				senders[int(t.sends)] = true
			if int(t.get("wrong", 0)) > 0:
				senders[int(t.wrong)] = true
			if int(t.get("on", 0)) > 0:
				hearers[int(t.on)] = true
			if t.k == "s_dice":
				for w: String in ["b", "c"]: if int(t.get(w, 0)) > 0: senders[int(t[w])] = true
			if t.k == "s_gate_" and int(t.get("key", 0)) > 0:
				hearers[int(t.key)] = true
			for x: Dictionary in t.get("acts", []):
				if x.a == "wire":
					senders[int(x.n)] = true
	if m.exit != null:
		var e := cell(m.exit)
		var at := Vector3i(e.x, e.y, ef)
		if not walk(Made.tiles_on(m, ef), e):
			add.call(2, "The exit is inside a wall", Made.v2(m.exit), ef)
		elif not got.has(at):
			add.call(2, "Nobody can get to the exit", Made.v2(m.exit), ef)
		elif all.any(func(q: Array) -> bool: return deadly(q[1])) and not reach(m, true).has(at):
			add.call(1, "The only way to the exit goes through something deadly", Made.v2(m.exit), ef)
	for q: Array in all:
		var i: int = q[0]
		var t: Dictionary = q[1]
		var p := Made.v2(t.p)
		var s := Made.tiles_on(m, i)
		var name_: String = P.find(t.k)[1]
		var mob := Horde.KIND.has(t.k)
		n[t.k] = n.get(t.k, 0) + 1
		if mob:
			many[i] = many.get(i, 0) + int(t.get("n", 1))
			mortal[t.k] = mortal.get(t.k, 0) + int(not Made.spared(t))
			if t.get("never", false) and Made.BOSSES.has(t.k):
				if all.any(func(x: Array) -> bool: return x[0] == i and Made.BOSSES.has(x[1].k) and not is_same(x[1], t)):
					add.call(1, "%s cannot be killed, so no other boss will come here" % name_, p, i)
		var on := int(t.get("on", 0))
		if on > 0 and not senders.has(on):
			add.call(1, "%s waits for signal %d, and nothing sends it" % [name_, on], p, i)
		if int(t.get("sends", 0)) > 0 and not hearers.has(int(t.sends)):
			add.call(1, "%s sends signal %d, and nothing listens" % [name_, int(t.sends)], p, i)
		if Gadgets.is_logic(t.k):
			if on == 0 and t.k != "s_clock_": add.call(1, "%s hears no signal, so it never does anything" % name_, p, i)
			if int(t.get("sends", 0)) == 0: add.call(1, "%s sends no signal, so nothing comes of it" % name_, p, i)
			continue
		if t.k == "unseen" and not (t.get("him", true) or t.get("them", true) or t.get("shots", false)):
			add.call(1, "A barrier that stops nobody", p, i)
		match t.k:
			"door":
				door(t, s, all, p, i, add)
				continue
			"secret":
				var cells := Tale.tiles(t)
				if not cells.any(func(c: Vector2i) -> bool: return walk(s, c)):
					add.call(1, "A secret wall with nothing but wall behind it", p, i)
				elif not cells.any(func(c: Vector2i) -> bool: return got.has(Vector3i(c.x, c.y, i))):
					add.call(1, "A secret nobody can get to", p, i)
				continue
			"zone":
				if t.get("opens", "") != "" and not all.any(func(x: Array) -> bool: return x[1].k == "door" and x[1].c == t.opens):
					add.call(1, "A zone opens a %s door, but there is none" % t.opens, p, i)
				if int(t.get("waves", 0)) > 0:
					for x: Array in t.get("mobs", []):
						many[i] = many.get(i, 0) + int(x[1])
				continue
			"event":
				if t.get("when", "enter") == "wire" and on == 0:
					add.call(1, "An event waits for a signal, but none is chosen", p, i)
				continue
			"roof":
				if Made.theme_on(m, i) != 8:
					add.call(1, "A roof does nothing in here, only outside", p, i)
				elif not Tale.tiles(t).any(func(c: Vector2i) -> bool: return walk(s, c)):
					add.call(1, "A roof with no floor under it", p, i)
				continue
			"stairup", "ladderup", "stairdown", "ladderdown", "shaft":
				var to := i + (1 if t.k.ends_with("up") else -1)
				if to < 0 or to >= m.floors.size():
					add.call(2, "%s with no floor there. Select it, and make the other end" % name_, p, i)
				elif t.k not in ["shaft", "stairup", "stairdown"]: # a staircase has both its ends
					var want: String = {stairup = "stairdown", stairdown = "stairup", ladderup = "ladderdown", ladderdown = "ladderup"}[t.k]
					if not Made.things_on(m, to).any(func(x: Dictionary) -> bool: return x.k == want):
						add.call(1, "%s with no way back. Select it, and make the other end" % name_, p, i)
					elif not (Stack.bores(m, mini(i, to)) as Array).any(func(x: Dictionary) -> bool: return (x.o as Vector2).distance_to(Made.v2(t.p)) < 1.4):
						add.call(1, "The ends of the ladder are not over each other, so he jumps there instead of climbing", p, i)
			"liftcab":
				if not all.any(func(x: Array) -> bool: return x[0] != i and x[1].k == "liftcab"):
					add.call(2, "A lift with nowhere to go. Select it, and make the other end", p, i)
				elif i + 1 < m.floors.size() and Made.things_on(m, i + 1).any(func(x: Dictionary) -> bool: return x.k == "liftcab") and not (Stack.bores(m, i) as Array).any(func(x: Dictionary) -> bool: return x.k == "lift" and (x.o as Vector2).distance_to(Made.v2(t.p)) < 1.4):
					add.call(1, "The lift is not over itself on the next floor, so he jumps there instead of riding", p, i)
			"portal":
				if all.filter(func(x: Array) -> bool: return x[1].k == "portal" and x[1].c == t.c).size() < 2:
					add.call(1, "The %s portal goes nowhere" % t.c, p, i)
			"powerpost":
				if not all.any(func(x: Array) -> bool: return x[1].k == "cell"):
					add.call(1, "A power station, but no power cell anywhere", p, i)
		if t.has("q") or t.k in ["car", "light", "blood", "text"] or Stage.on_wall(t.k):
			continue
		if not t.k.begins_with("stair") and (Stack.flights(m, i) as Array).any(func(e: Dictionary) -> bool: return Stack.covers(e, Made.v2(t.p))):
			add.call(1, "%s stands where the stairs are" % name_, p, i)
			continue
		var c := cell(t.p)
		if not walk(s, c):
			add.call(2, "%s inside a wall" % name_, p, i)
		elif not got.has(Vector3i(c.x, c.y, i)):
			var around := AROUND.any(func(u: Vector2i) -> bool: return got.has(Vector3i(c.x + u.x, c.y + u.y, i)))
			if mob:
				add.call(2 if t.k == "nest" else 1, "%s nobody can get to" % name_, p, i)
			elif t.k in ["find", "card", "switch", "portal"] or t.k.begins_with("w_") or not around and (t.k in Stage.JOB or t.k in Stage.WAYS or t.k in ["terminal", "keypad", "lever"]):
				add.call(2, "%s nobody can get to" % name_, p, i)
	spawns(m, all, got, add)
	var bosses := 0
	for b: String in Made.BOSSES:
		bosses += n.get(b, 0)
	var slain := 0
	for b: String in Made.BOSSES:
		slain += mortal.get(b, 0)
	var loads: int = n.get("cargo", 0) + n.get("cryo", 0)
	var parts: int = n.get("find", 0) + all.filter(func(q: Array) -> bool: return q[1].k in ["locker_", "sbox"] and q[1].get("w", "") == "find").size()
	var crowd := 0
	for i: int in many:
		crowd += many[i]
		if many[i] > 170:
			add.call(1, "%d monsters on one floor. More than 170 at once will wait their turn" % many[i], null, i)
	match m.rules.goal:
		"nests":
			if n.get("nest", 0) == 0:
				add.call(1, "The goal is nests, but there are none", null, sf)
			elif mortal.get("nest", 0) == 0:
				add.call(2, "The goal is nests, but none of them can be killed", null, sf)
		"boss":
			if bosses == 0:
				add.call(1, "The goal is a boss, but there is none", null, sf)
			elif slain == 0:
				add.call(2, "The goal is a boss that cannot be killed", null, sf)
		"finds":
			if parts == 0:
				add.call(1, "The goal is parts, but there are none", null, sf)
		"cargo":
			if loads == 0:
				add.call(2, "The goal is the cargo, but there is none", null, sf)
			if m.exit == null:
				add.call(2, "There is no exit to bring the cargo to", null, sf)
		"reach":
			if m.exit == null:
				add.call(2, "The goal is the exit, but there is none", null, sf)
		"auto":
			if m.exit == null and mortal.get("nest", 0) + slain + parts == 0:
				add.call(2, "There is no way to win. Add an exit", null, sf)
		"kill":
			if crowd == 0:
				add.call(1, "The goal is to kill everything, and nothing lives here", null, sf)
	o.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	return o
## Whoever asks for spawn points has to find some that are open.
static func spawns(m: Dictionary, all: Array, got: Dictionary, add: Callable) -> void:
	for i in m.floors.size():
		var L: Array = Made.things_on(m, i)
		var some: Array = L.filter(func(t: Dictionary) -> bool: return P.mouth(t.k))
		if some.is_empty():
			continue
		for t: Dictionary in some:
			var p := Made.v2(t.p) + Vector2(sin(deg_to_rad(t.get("r", 0))), cos(deg_to_rad(t.get("r", 0)))) * (.9 if Stage.on_wall(t.k) else 0.0)
			var c := Vector2i(floori(p.x / 2), floori(p.y / 2))
			if not got.has(Vector3i(c.x, c.y, i)):
				add.call(1, "Nothing can get out of this spawn point to him", Made.v2(t.p), i)
		var asks := []
		for t: Dictionary in L:
			if t.k == "zone" and int(t.get("waves", 0)) > 0 and int(t.get("from", 0)) > 0:
				asks.append([int(t.from), t])
			for x: Dictionary in t.get("acts", []):
				if x.a == "mobs" and int(x.get("from", 0)) > 0:
					asks.append([int(x.from), t])
		for q: Array in asks:
			if not some.any(func(t: Dictionary) -> bool: return int(t.get("no", 0)) == q[0]):
				add.call(1, "It sends them through spawn points no. %d, and there are none" % q[0], Made.v2(q[1].p), i)
static func door(t: Dictionary, s: String, all: Array, p: Vector2, i: int, add: Callable) -> void:
	if not Tale.tiles(t).any(func(c: Vector2i) -> bool: return walk(s, c)):
		add.call(1, "A door with wall behind it", p, i)
		return
	var how: String = t.get("how", "card")
	var card := all.any(func(q: Array) -> bool:
		if q[1].k == "card":
			return q[1].c == t.c
		if q[1].k in ["locker_", "sbox"]:
			return card_in(q[1].get("w", "")) == t.c
		return q[1].get("acts", []).any(func(x: Dictionary) -> bool: return x.a == "give" and card_in(str(x.v)) == t.c))
	if how == "scan" and t.get("card", false) and not card:
		add.call(1, "The %s scan door needs a card, and there is none" % t.c, p, i)
	if how not in ["card", "wire"] or int(t.get("on", 0)) > 0 or how == "card" and card:
		return
	var other := all.any(func(q: Array) -> bool:
		if q[1].k == "switch":
			return q[1].c == t.c
		if q[1].k == "zone":
			return q[1].get("opens", "") == t.c
		return q[1].get("acts", []).any(func(x: Dictionary) -> bool: return x.a == "open" and str(x.v) == t.c))
	if not other:
		add.call(1, "Nothing opens the %s door" % t.c, p, i)
static func count(m: Dictionary) -> String:
	var mobs := 0
	var loot := 0
	var ground := 0
	var things := 0
	for i in m.floors.size():
		var s := Made.tiles_on(m, i)
		for k in N * N:
			ground += int(Made.CODE[s[k]][0])
		for t: Dictionary in Made.things_on(m, i):
			things += 1
			if Horde.KIND.has(t.k):
				mobs += int(t.get("n", 1))
			elif t.k.begins_with("w_") or t.k.begins_with("t_") or P.PICKUPS.any(func(q: Array) -> bool: return q[0] == t.k):
				loot += 1
	return "%s%d tiles, %d monsters, %d pickups, %d things in all" % ["%d floors, " % m.floors.size() if m.floors.size() > 1 else "", ground, mobs, loot, things]
## One of the game's own levels, written down as a map to work from.
static func from_game(g: Node, th: int, sd: int) -> Dictionary:
	var L := Level.new(); g.add_child(L); L.visible = false; var arena := th == 4; L.build(Level.THEMES[th], arena, sd, g.fx.vp.get_texture()); var m := Made.blank(); m.theme = th; m.seed = sd % 100000; m.things = []; var s := ""
	for i in N * N:
		var x := i % N; var y := i / N; var near := false; for q in [[1, 0], [-1, 0], [0, 1], [0, -1]]: near = near or L.at(x + q[0], y + q[1])
		if L.open[i]: s += "~" if not L.wet.is_empty() and L.wet[i] else "."
		else: s += {1: "R", 2: "P", 5: "C", 6: "B", 7: ".", 8: "." if th != 8 else " "}.get(L.what[i], "#" if near and L.what[i] == 0 else " ")
	m.tiles = s; m.start = [L.start.x, L.start.y]; m.exit = [L.goal.x, L.goal.y] if th != 8 else [40.0, 9.0]; seed(sd)
	for c: Array in L.cars: var t := P.make("car", (Vector2(c[0][0]) + Vector2(.5, .5)) * 2); t.r = 90 if c[0][1].x != c[0][0].x else 0; m.things.append(t)
	var used := {}
	var put := func(id: String, r: int, clear: float) -> Dictionary:
		for k in 12:
			var p := L.spot(r, clear); var c := Vector2i(p / 2.0)
			if used.has(c) or L.solid(p.x, p.y) or p.distance_to(L.start) < 5 or p.distance_to(L.goal) < 3: continue
			used[c] = true; var t := P.make(id, p); m.things.append(t); return t
		return {}
	var rooms := range(L.rooms.size()); var stuff: Array = Trip.STOPS[th].stuff if Trip.STOPS.has(th) and Trip.STOPS[th].has("stuff") else Yard.STORE.keys() if th == 5 else Yard.ROOMS if th == 6 else ["barrel", "barrel", "crate"]; var kinds: Array = g.BROOD[th]
	for r: int in rooms:
		for k in (7 if th == 5 else 4): var t: Dictionary = put.call(stuff.pick_random(), r, 1.0); if not t.is_empty(): t.r = randi_range(0, 23) * 15
		if randf() < .5: put.call("med" if randf() < .5 else "ammo", r, 1.0)
		if r > 0 and not kinds.is_empty(): for k in (6 if arena else 2): var t: Dictionary = put.call(kinds.pick_random(), r, 1.0); if not t.is_empty(): t.n = (4 if t.k in ["gnawer", "clerk"] else 1); t.r = randi_range(0, 23) * 15
	rooms.shuffle()
	for r: int in rooms.slice(0, 4): if r > 0 or arena: put.call("nest" if th < 4 or th in [7, 8] else "find", r, 2.0)
	if arena: put.call("matriarch", 0, 4.0)
	put.call("w_shotgun", 0, 1.0); L.queue_free(); randomize(); return m
