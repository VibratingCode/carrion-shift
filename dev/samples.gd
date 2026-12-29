extends RefCounted
## Two finished maps to take apart: one to show how a mission hangs together, one full of traps and secrets.
const P := preload("res://dev/pieces.gd")
const N := 40
const LIST := [["street", "street into a hospital"], ["down", "a mission, three floors"], ["traps", "traps and secrets"]]
const OUTSIDE := [["road", "Street"], ["woods", "Woods"], ["yard", "Walled yard"], ["block", "Street and an empty building"]]
## Digs rooms out of nothing and puts walls round them.
static func ground(rooms: Array, extra := []) -> String:
	var a := PackedByteArray()
	a.resize(N * N)
	a.fill(32)
	for r: Rect2i in rooms:
		for y in range(r.position.y - 1, r.end.y + 1):
			for x in range(r.position.x - 1, r.end.x + 1):
				if a[x + y * N] == 32:
					a[x + y * N] = 35
	for r: Rect2i in rooms:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				a[x + y * N] = 46
	for q: Array in extra:
		var r: Rect2i = q[1]
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				a[x + y * N] = String(q[0]).unicode_at(0)
	return a.get_string_from_ascii()
## A thing in the middle of a tile.
static func at(L: Array, id: String, x: float, y: float, more := {}) -> void:
	var t := P.make(id, Vector2(x + .5, y + .5) * 2)
	t.erase("hard") # the examples were built with things that break
	t.merge(more, true)
	L.append(t)
## A thing that covers tiles.
static func over(L: Array, id: String, r: Rect2i, more := {}) -> void:
	var t := P.make(id, Vector2(r.position + r.end))
	t.q = [r.position.x, r.position.y, r.size.x, r.size.y]
	t.merge(more, true)
	L.append(t)
static func make(id: String) -> Dictionary:
	return Made.mend(street(true) if id == "street" else down() if id == "down" else traps())
## ---------- outside ----------
static func fill(a: PackedByteArray, r: Rect2i, c: String) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			a[x + y * N] = c.unicode_at(0)
static func lay(a: PackedByteArray, r: Rect2i, n: int) -> void: fill(a, r, char(64 + n))
## Paints the walls round a room, on the inside.
static func round_(tiles: PackedByteArray, wl: PackedByteArray, r: Rect2i, n: int) -> void:
	for y in range(r.position.y - 1, r.end.y + 1):
		for x in range(r.position.x - 1, r.end.x + 1):
			if tiles[x + y * N] == 35:
				for d in 4:
					if r.has_point(Vector2i(x, y) + Coat.WAYS[d]):
						wl[(x + y * N) * 4 + d] = 64 + n
static func fronts(tiles: PackedByteArray, wl: PackedByteArray, r: Rect2i, n: int) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			for d in 4:
				if tiles[x + y * N] == 35 and not r.has_point(Vector2i(x, y) + Coat.WAYS[d]):
					wl[(x + y * N) * 4 + d] = 64 + n
static func some(n: int, c := 32) -> PackedByteArray:
	var a := PackedByteArray()
	a.resize(n)
	a.fill(c)
	return a
## Somewhere to begin in the open, with nothing on it that has to go again.
static func outside(id: String) -> Dictionary:
	if id == "block":
		return Made.mend(street(false))
	var m := Made.blank()
	m.theme = 8
	var a := some(N * N, 84)
	var f := some(N * N)
	lay(f, Rect2i(0, 0, N, N), 25)
	var L := []
	match id:
		"road":
			fill(a, Rect2i(1, 12, 38, 16), ".")
			lay(f, Rect2i(0, 15, N, 2), 35)
			lay(f, Rect2i(0, 17, N, 6), 34)
			lay(f, Rect2i(0, 23, N, 2), 35)
			for i in 4:
				at(L, "oldlamp", 5 + i * 10, 15 if i % 2 else 24)
			m.start = [8.0, 40.0]
			m.exit = [72.0, 40.0]
		"woods":
			lay(f, Rect2i(0, 0, N, N), 32)
			var r := RandomNumberGenerator.new()
			r.seed = 11
			for i in 60: # a path that wanders, and three clearings
				var x := 4 + i * .54
				var y := 20 + 7 * sin(i * .13) + 2 * sin(i * .4)
				fill(a, Rect2i(int(x), int(y) - 2, 4, 5), ".")
				lay(f, Rect2i(int(x) + 1, int(y) - 1, 2, 2), 27)
			for q: Array in [[11, 27, 6], [22, 12, 6], [31, 24, 5]]:
				for y in range(q[1] - q[2], q[1] + q[2] + 1):
					for x in range(q[0] - q[2], q[0] + q[2] + 1):
						if Vector2(x - q[0], y - q[1]).length() < q[2] + .3 * r.randf():
							fill(a, Rect2i(x, y, 1, 1), ".")
							if Vector2(x - q[0], y - q[1]).length() < q[2] - 2:
								lay(f, Rect2i(x, y, 1, 1), 25)
			m.start = [13.0, 41.0]
			m.exit = [68.0, 48.0]
			m.sky = 1
		"yard":
			lay(f, Rect2i(8, 8, 24, 24), 38)
			fill(a, Rect2i(7, 7, 26, 26), "#")
			fill(a, Rect2i(8, 8, 24, 24), ".")
			var w := some(N * N * 4)
			round_(a, w, Rect2i(8, 8, 24, 24), 15)
			m.wl = w.get_string_from_ascii()
			m.start = [40.0, 60.0]
			m.exit = [40.0, 20.0]
			m.sky = 5
	m.tiles = a.get_string_from_ascii()
	m.fl = f.get_string_from_ascii()
	m.things = L
	return Made.mend(m)
## He is set down in a street, walks in through the front doors, and does not notice where outside ends.
static func street(full: bool) -> Dictionary:
	var m := Made.blank()
	m.theme = 8
	m.name = "Saint Orla" if full else ""
	m.sky = 0
	var a := some(N * N, 84)
	var f := some(N * N)
	var w := some(N * N * 4)
	lay(f, Rect2i(0, 0, N, N), 25)
	fill(a, Rect2i(2, 20, 36, 18), ".")
	fill(a, Rect2i(5, 4, 30, 16), "#")
	lay(f, Rect2i(0, 29, N, 5), 34)
	lay(f, Rect2i(0, 27, N, 2), 35)
	lay(f, Rect2i(0, 34, N, 2), 35)
	lay(f, Rect2i(17, 20, 6, 7), 35)
	lay(f, Rect2i(28, 20, 5, 9), 34)
	var lobby := Rect2i(14, 12, 12, 7)
	var hall := Rect2i(6, 9, 28, 2)
	var ward := Rect2i(6, 12, 7, 7)
	var er := Rect2i(27, 12, 7, 7)
	var theatre := Rect2i(6, 5, 8, 3)
	var files := Rect2i(15, 5, 8, 3)
	var cold := Rect2i(24, 5, 10, 3)
	var all := [[lobby, 6, 8], [hall, 1, 1], [ward, 2, 2], [er, 4, 4], [theatre, 5, 6], [files, 13, 11], [cold, 18, 31]]
	for q: Array in all:
		fill(a, q[0], ".")
		lay(f, q[0], q[1])
	var gaps := [Rect2i(18, 19, 4, 1), Rect2i(19, 11, 2, 1), Rect2i(9, 11, 1, 1), Rect2i(30, 11, 1, 1), Rect2i(30, 19, 2, 1), Rect2i(9, 8, 1, 1), Rect2i(18, 8, 1, 1), Rect2i(28, 8, 2, 1)]
	for r: Rect2i in gaps:
		fill(a, r, ".")
		lay(f, r, 6 if r.position.y == 19 else 1)
	for q: Array in all:
		round_(a, w, q[0], q[2])
	fronts(a, w, Rect2i(5, 4, 30, 16), 34)
	m.tiles = a.get_string_from_ascii()
	m.fl = f.get_string_from_ascii()
	m.wl = w.get_string_from_ascii()
	m.start = [9.0, 63.0]
	m.exit = [65.0, 13.0]
	var L := []
	over(L, "roof", Rect2i(6, 5, 28, 14), {up = 3, style = 0})
	for x: int in [5, 15, 25, 35]:
		at(L, "oldlamp", x, 28)
	m.things = L
	if not full:
		return m
	# the street
	at(L, "waysign", 6, 27)
	at(L, "policecar", 12, 30.5, {r = 62})
	at(L, "buswreck", 23, 32, {r = 82})
	at(L, "burntcar", 32, 31.5, {r = 250})
	at(L, "ambul", 30.2, 24, {r = 180})
	at(L, "erporch", 30.5, 20.4)
	at(L, "bollards", 19.5, 26.6)
	at(L, "billboard", 9, 36.6)
	at(L, "manhole", 17, 31)
	at(L, "markers", 9.5, 31)
	at(L, "petrol", 36, 35)
	at(L, "pickup", 34.5, 36.4, {r = 95})
	at(L, "w_shotgun", 7, 31)
	at(L, "ammo", 8, 32)
	for q: Array in [["oak", 4, 24], ["pine", 13, 22], ["birch", 25, 23], ["pine", 36, 22], ["bramble", 3, 21], ["wildflow", 10, 24], ["swings", 7.5, 22.5], ["bench", 15, 26], ["oak", 24, 36.6], ["reeds", 3.2, 36.6], ["trashcans", 27, 27], ["bikerack", 24.6, 26.6], ["flowersfor", 17.3, 20.8]]:
		at(L, q[0], q[1], q[2])
	# the lobby
	for q: Array in [["reception", 19.5, 14, 0], ["logo", 23.4, 11.55, 0], ["directory", 16.3, 11.55, 0], ["waitrow", 15.2, 15.6, 90], ["waitrow", 16.9, 15.6, 270], ["magtable", 16, 17.3, 0], ["aquarium", 24.8, 14.5, 270], ["couch", 23.2, 16.6, 0], ["planter", 14.4, 12.4, 0], ["planter", 25, 12.4, 0], ["healer", 19.5, 16.4, 0], ["queue", 17.3, 13.4, 0], ["wetsign", 21.6, 17.4, 30], ["cashm", 14.2, 17.7, 90], ["leaflets", 24.9, 17.9, 0],
		# the corridor
		["bodygurn", 12.5, 9.1, 90], ["linen", 23.8, 8.9, 0], ["callbell", 7.9, 8 + .55, 0], ["lostdoll", 16, 9.8, 20], ["crutches", 22, 10.2, 180], ["bulletw", 25.6, 8.55, 0],
		# the ward
		["hbed", 7.2, 12.3, 0], ["hbedx", 9.6, 12.7, 0], ["traction", 11.6, 12.5, 0], ["bedhead", 7.2, 11.55, 0], ["nursest", 7.4, 16.4, 90], ["medcart", 12.2, 15.4, 270], ["wardboard", 10.8, 18.45, 180], ["walker", 9.8, 15, 40],
		# emergency
		["cot", 28.4, 13.4, 20], ["crashcart", 27.3, 16, 90], ["biobins", 32.5, 18, 180], ["decontent", 32.4, 13.4, 0], ["sharps", 26.55, 14.4, 90],
		# the theatre
		["optable", 9.6, 6, 90], ["oplight", 9.6, 5.69, 0], ["anaes", 11.6, 5.2, 0], ["sterile", 7.6, 6.9, 90], ["organbox", 12.8, 6.8, 270],
		# files and the cold room
		["caseboard", 17.6, 4.55, 0], ["deskend", 20.2, 5.8, 0], ["bookfall", 16.4, 6.8, 0], ["openpod", 25.4, 5.6, 0], ["bagpile", 27.4, 5.2, 0], ["suits", 30.4, 4.9, 0]]:
		at(L, q[0], q[1], q[2], {r = q[3]})
	for q: Array in [[16, 15, "ffe8c8", 0], [23, 15, "ffe8c8", 0], [9, 9.5, "d8ffe8", 1], [20, 9.5, "d8ffe8", 0], [31, 9.5, "ff3820", 1], [9, 15, "d8ffff", 0], [30, 15, "e8fff8", 1], [10, 6, "e8fff8", 0], [19, 6, "ffd9a0", 0], [29, 6, "40d8ff", 1]]:
		at(L, "light", q[0], q[1], {c = q[2], f = q[3], s = 10.0})
	over(L, "door", Rect2i(30, 19, 2, 1), {c = "green", style = 2, how = "near", back = true})
	over(L, "door", Rect2i(28, 8, 2, 1), {c = "red", style = 3, how = "scan", scans = 2, card = true, mobs = [["gnawer", 6], ["husk", 3]]})
	at(L, "reader", 27, 9.1, {c = "red"})
	at(L, "card", 12.6, 5.6, {c = "red"})
	at(L, "med", 6.4, 18)
	at(L, "ammo", 15.4, 7)
	at(L, "w_rattler", 32.5, 16.2)
	# where they come from: nowhere else
	at(L, "sp_vent", 15.4, 8.55, {no = 1})
	at(L, "sp_shaft", 24.6, 10, {no = 1})
	at(L, "sp_door", 5.6, 9.5, {r = 90, no = 1})
	at(L, "sp_vent", 33.45, 9.5, {r = 270, no = 2})
	at(L, "sp_hatch", 32, 6.6, {no = 2})
	at(L, "sp_burrow", 13.2, 24.6)
	at(L, "sp_burrow", 35.4, 25)
	over(L, "zone", Rect2i(14, 12, 12, 5), {name = "the lobby", say = "", waves = 2, mobs = [["gnawer", 6], ["husk", 2]], from = 1})
	over(L, "event", Rect2i(6, 12, 7, 6), {when = "enter", acts = [{a = "say", v = "They moved everybody. Nobody wrote down where", n = 1}, {a = "wait", v = "", n = 4}, {a = "mobs", v = "skitter", n = 4}]})
	at(L, "husk", 11, 10, {n = 2})
	at(L, "gnawer", 21, 30, {n = 4})
	at(L, "husk", 30, 28, {n = 3})
	at(L, "reaver", 8, 7, {n = 1})
	m.rules.merge({goal = "reach", flow = 1, kit = 0, intro = "Saint Orla does not answer|Find out why", told = "Get into the cold room", outro = "Everybody they moved is down there"}, true)
	return m
static func down() -> Dictionary:
	var m := Made.blank()
	m.theme = 2
	m.name = "The long way down"
	# the top: where they set him down, and where he has to come back to
	var top := []
	at(top, "dropcage", 9, 9)
	at(top, "w_shotgun", 12, 9)
	at(top, "worklight", 14, 6, {r = 200})
	at(top, "stackb", 6, 13)
	at(top, "med", 7, 12)
	at(top, "ammo", 8, 13)
	at(top, "recorder", 13, 12, {r = 180, say = "If you are hearing this, the lift is dead|There is a case down there. Bring it up|Do not wake them"})
	at(top, "light", 10, 9, {c = "ffd9a0"})
	at(top, "stairdown", 25, 9, {r = 270})
	at(top, "light", 22, 10, {c = "ff3820", f = 1})
	at(top, "husk", 20, 9, {n = 2, wake = 3})
	at(top, "zonesign", 21, 7.45, {say = "ZONE 7"})
	over(top, "event", Rect2i(5, 5, 11, 10), {when = "wire", on = 9, acts = [{a = "title", v = "The alarm carried|They are above you too", n = 1}, {a = "mobs", v = "gnawer", n = 10}, {a = "wait", v = "", n = 6}, {a = "mobs", v = "reaver", n = 3}]})
	# the middle: a terminal knows where the card is
	var mid := []
	at(mid, "stairup", 25, 9, {r = 270})
	at(mid, "terminal", 21, 8, {name = "Section B", say = "Type of day: bad|The red card went into a locker, west side|Do not run in the long hall. They hear it"})
	at(mid, "light", 22, 10, {c = "40d8ff"})
	at(mid, "gnawer", 13, 10, {n = 5, wake = 3})
	at(mid, "husk", 9, 12, {n = 3, wake = 3})
	at(mid, "gnawer", 11, 15, {n = 1, wake = 4, s = 9})
	at(mid, "locker_", 5, 8, {r = 90, w = "card_red"})
	at(mid, "locker_", 5, 11, {r = 90, w = "ammo"})
	at(mid, "sbox", 5, 15, {r = 90, w = "med"})
	at(mid, "hivep", 8, 16)
	at(mid, "column", 12, 7)
	over(mid, "zone", Rect2i(4, 6, 12, 12), {name = "the west hall", waves = 0, mobs = []})
	over(mid, "fog", Rect2i(4, 6, 12, 12), {s = 2})
	over(mid, "door", Rect2i(21, 15, 3, 1), {c = "red", style = 3, how = "scan", scans = 3, card = true, mobs = [["gnawer", 6], ["husk", 3]]})
	at(mid, "reader", 24, 14, {c = "red"})
	at(mid, "ladderdown", 22, 24)
	at(mid, "save", 25, 19)
	at(mid, "tgun", 19, 18, {r = 45, side = 1, off = true, on = 3})
	at(mid, "lever", 26, 22, {r = 270, sends = 3})
	at(mid, "ammo", 19, 23)
	# the bottom
	var low := []
	at(low, "ladderup", 22, 24)
	at(low, "light", 22, 21, {c = "40ff90"})
	at(low, "pentank", 18, 22, {r = 90})
	at(low, "keypad", 20, 15, {code = "2814", sends = 5})
	at(low, "note", 27, 24, {say = "Two eight one four|Burn this"})
	over(low, "door", Rect2i(21, 14, 3, 1), {c = "blue", style = 1, how = "wire", on = 5})
	over(low, "h_acid", Rect2i(17, 7, 4, 3), {dmg = 2})
	over(low, "h_steam", Rect2i(23, 8, 3, 3), {beat = 2.5})
	at(low, "reactor", 14, 6)
	at(low, "light", 13, 9, {c = "c8ff40", e = 4.0})
	at(low, "brute", 12, 9, {wake = 3})
	at(low, "cargo", 10, 11, {sends = 9})
	at(low, "husk", 26, 6, {n = 3, wake = 3})
	m.floors = [{name = "Section C", theme = 7, seed = 3, tiles = ground([Rect2i(17, 15, 12, 11), Rect2i(21, 14, 3, 1), Rect2i(8, 4, 21, 10)], [["#", Rect2i(20, 14, 1, 1)]]), things = low, dark = true, power = .5},
		{name = "Section B", theme = 2, seed = 5, tiles = ground([Rect2i(18, 6, 10, 9), Rect2i(4, 6, 12, 12), Rect2i(16, 9, 2, 3), Rect2i(21, 15, 3, 1), Rect2i(18, 16, 10, 10)]), things = mid, dark = true, power = .6}, {name = "The drop"}]
	m.at = 2
	m.sf = 2
	m.ef = 2
	m.tiles = ground([Rect2i(5, 5, 11, 10), Rect2i(16, 9, 2, 3), Rect2i(18, 7, 9, 7)])
	m.things = top
	m.start = [20.0, 25.0]
	m.exit = [14.0, 14.0]
	m.rules.merge({goal = "cargo", dark = true, power = .7, kit = 1, intro = "Get in quietly|Bring the case back up", told = "Bring the case up to the drop", outro = "They wanted the case. Nobody asked about you"}, true)
	return m
static func traps() -> Dictionary:
	var m := Made.blank()
	m.theme = 1
	m.name = "Watch your step"
	var L := []
	m.tiles = ground([Rect2i(4, 26, 9, 9), Rect2i(13, 29, 3, 3), Rect2i(16, 24, 14, 12), Rect2i(6, 23, 3, 3), Rect2i(4, 12, 9, 11), Rect2i(21, 21, 3, 3), Rect2i(17, 8, 13, 13), Rect2i(31, 28, 5, 4), Rect2i(30, 29, 1, 2)])
	m.start = [17.0, 65.0]
	m.exit = [47.0, 19.0]
	at(L, "light", 8, 30, {c = "ffd9a0"})
	at(L, "w_rattler", 10, 28)
	at(L, "poster", 8, 25.55, {say = "MIND THE GAP"})
	# acid with a dry way round, and a crack in the wall
	over(L, "h_acid", Rect2i(19, 27, 6, 5), {mask = "111100111110111111011111001110"})
	at(L, "light", 22, 29, {c = "c8ff40"})
	over(L, "secret", Rect2i(30, 29, 1, 2), {hint = "crack"})
	at(L, "plate", 33, 29)
	at(L, "duck", 34, 30)
	at(L, "w_plasma", 32, 30)
	at(L, "light", 33, 29, {c = "ff2a90", e = 2.0})
	at(L, "husk", 27, 34, {n = 4})
	at(L, "gnawer", 26, 26, {n = 5})
	# steam that comes and goes, in front of a cage somebody can open
	over(L, "h_steam", Rect2i(6, 23, 3, 2), {beat = 2.0})
	at(L, "pencage", 6, 15, {r = 90, w = "reaver", on = 2})
	at(L, "pentank", 10, 14, {w = "bather"})
	at(L, "lever", 11, 20, {r = 270, sends = 1})
	at(L, "card", 5, 20, {c = "red"})
	at(L, "med", 11, 17)
	# the lever puts out the fire in the way
	over(L, "h_fire", Rect2i(21, 21, 3, 2), {on = 1})
	at(L, "tflame", 18, 10, {r = 45, arc = 120})
	at(L, "tgun", 28, 19, {r = 225, off = true, on = 1, side = 1})
	over(L, "door", Rect2i(21, 23, 3, 1), {c = "red", style = 1, how = "card", back = true})
	over(L, "h_void", Rect2i(24, 13, 4, 3), {})
	at(L, "light", 23, 12, {c = "3a70ff"})
	at(L, "marrow", 27, 10, {n = 2})
	over(L, "event", Rect2i(17, 16, 13, 4), {acts = [{a = "say", v = "It heard the fire go out", n = 1}, {a = "wire", v = "", n = 2}, {a = "mobs", v = "skitter", n = 5}]})
	m.things = L
	m.rules.merge({goal = "reach", told = "Get out. Look where you walk"}, true)
	return m
