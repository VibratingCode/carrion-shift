class_name Stack extends Node3D
## The floors of a handmade map, one on top of the other in one world. One of them is lived in at a time; the ones next to it are
## built already and stand where they belong, so that he can walk up a staircase and be upstairs, with nothing in between.
const TALL := 5.4
const HALF := TALL / 2
const N := 40
const T := 2.0
var g: Node
var m: Made
var ways := [] # {i: the floor it starts on, o, f, s, q, n: the staircase}
var on := false
var way := {} # the staircase he is on
var open := 0.0 # how far the floor above has opened round the staircase
var hid := {}
var parked := false
var last_seen := -1
var rides := [] # {i, o, k, f, s, low, top, n}
var trip := {} # the ladder, lift or hole he is in
var cost := 0 # how long the last change of floors took, in microseconds
var air_from := {}
var air_to := {}
var air_set := {}
var air_t := 0.0
var faded := {}
## ---------- where the stairs are ----------
## Every staircase between floor i and the next: whichever end was put down, the other one is there too.
static func pairs(d: Dictionary, i: int) -> Array:
	if i < 0 or i + 1 >= d.floors.size():
		return []
	var o := []
	for t: Dictionary in Made.things_on(d, i):
		if t.k == "stairup":
			o.append(snap(Made.v2(t.p), int(t.get("r", 0))))
	for t: Dictionary in Made.things_on(d, i + 1):
		if t.k == "stairdown":
			var e := snap(Made.v2(t.p), int(t.get("r", 0)))
			if not o.any(func(x: Dictionary) -> bool: return x.o.distance_to(e.o) < 7):
				o.append(e)
	return o
## On the tiles: 2 wide and 3 deep, facing one of the four ways.
static func snap(p: Vector2, r: int) -> Dictionary:
	var q := posmod(roundi(r / 90.0), 4)
	var a := q * PI / 2
	var half := Vector2(2, 3) if q % 2 == 0 else Vector2(3, 2)
	var c := Vector2(roundf((p.x - fmod(half.x, 2)) / 2) * 2 + fmod(half.x, 2), roundf((p.y - fmod(half.y, 2)) / 2) * 2 + fmod(half.y, 2))
	c = c.clamp(Vector2(4, 4) + half - Vector2(0, 0), Vector2(76, 76) - half)
	return {o = c, q = q, f = Vector2(sin(a), cos(a)).round(), s = Vector2(cos(a), -sin(a)).round()}
static func flights(d: Dictionary, i: int) -> Array:
	var o := []
	for e: Dictionary in pairs(d, i):
		e.up = true
		o.append(e)
	for e: Dictionary in pairs(d, i - 1):
		e.up = false
		o.append(e)
	return o
## The ways that go straight up, where both ends are over each other. k: ladder, lift or fall.
static func bores(d: Dictionary, i: int) -> Array:
	if i < 0 or i + 1 >= d.floors.size():
		return []
	var o := []
	var above := Made.things_on(d, i + 1)
	var tiles := Made.tiles_on(d, i)
	for t: Dictionary in Made.things_on(d, i):
		var want: String = {ladderup = "ladderdown", liftcab = "liftcab"}.get(t.k, "")
		if want != "":
			for u: Dictionary in above:
				if u.k == want and Made.v2(u.p).distance_to(Made.v2(t.p)) < 1.3:
					o.append(bore(Made.v2(u.p), t, u, "ladder" if t.k == "ladderup" else "lift"))
					break
	for u: Dictionary in above:
		if u.k == "shaft":
			var c := Vector2i(Made.v2(u.p) / T)
			if c.x > 0 and c.y > 0 and c.x < N - 1 and c.y < N - 1 and Made.CODE[tiles[c.x + c.y * N]][0] == 1:
				o.append(bore(Made.v2(u.p), {}, u, "fall"))
	return o
static func bore(o: Vector2, low: Dictionary, top: Dictionary, k: String) -> Dictionary:
	var a := deg_to_rad(top.get("r", 0))
	return {o = o, k = k, low = low, top = top, a = a, f = Vector2(sin(a), cos(a)), s = Vector2(cos(a), -sin(a))}
## Both ends of a ladder and all the cabins of a lift are brought exactly over each other.
static func line_up(d: Dictionary) -> void:
	for i in d.floors.size() - 1:
		for e: Dictionary in bores(d, i):
			if e.k == "ladder":
				var a := deg_to_rad(e.low.get("r", 0))
				var p := Made.v2(e.low.p) + Vector2(sin(a), cos(a)) * .45
				e.top.p = [p.x, p.y]
				e.top.r = e.low.get("r", 0)
			elif e.k == "lift":
				e.top.p = e.low.p.duplicate()
				e.top.r = e.low.get("r", 0)
			e.top.thru = true
static func inside(e: Dictionary, p: Vector2) -> Vector2: # where that is in the staircase's own measure
	var v: Vector2 = p - (e.o as Vector2)
	return Vector2(v.dot(e.s), v.dot(e.f))
static func covers(e: Dictionary, p: Vector2, grow := 0.0) -> bool:
	var v := inside(e, p)
	return absf(v.x) <= 2 + grow and absf(v.y) <= 3 + grow
static func height(v: Vector2) -> float:
	if v.y < -1:
		return HALF
	if v.x < 0:
		return clampf((3 - v.y) / 4, 0, 1) * HALF
	return HALF + clampf((v.y + 1) / 4, 0, 1) * HALF
## Cuts them into a floor: the flight that belongs to it can be walked on, the other one cannot.
static func cut(L: Level) -> void:
	var here_ := int(L.plan.get("at", 0))
	L.flights = flights(L.plan, here_)
	L.stacked = not L.flights.is_empty() or not bores(L.plan, here_).is_empty() or not bores(L.plan, here_ - 1).is_empty()
	for e: Dictionary in L.flights:
		for y in 40:
			for x in 40:
				var p := Vector2(x + .5, y + .5) * T
				var v := inside(e, p)
				var i := x + y * N
				if absf(v.x) < 2 and absf(v.y) < 3:
					var mine: bool = v.y < -1 or (v.x < 0) == e.up
					L.open[i] = int(mine)
					L.what[i] = 0 if mine else 10 if e.up else 9
					if not L.wet.is_empty():
						L.wet[i] = 0
				elif absf(v.x) < 2 and v.y > 3 and v.y < 5: # somewhere to step off
					L.open[i] = 1
					L.what[i] = 0
					if not L.wet.is_empty():
						L.wet[i] = 0
		var c := func(x: float, z: float) -> Vector2: return (e.o as Vector2) + (e.s as Vector2) * x + (e.f as Vector2) * z
		if e.up:
			L.rails.append([c.call(-2, 3), c.call(-2, -3)])
			L.rails.append([c.call(2, -1), c.call(2, -3)])
		else:
			L.rails.append([c.call(2, 3), c.call(2, -3)])
			L.rails.append([c.call(-2, -1), c.call(-2, -3)])
		L.rails.append([c.call(-2, -3), c.call(2, -3)])
## Where the floor, or the ceiling, is open: a picture of the whole floor, an eighth of a metre to the dot.
static func holes(L: Level, down: bool) -> ImageTexture:
	var im := Image.create(640, 640, false, Image.FORMAT_L8)
	for e: Dictionary in L.flights:
		if e.up != down:
			var half := Vector2(2, 3) if e.q % 2 == 0 else Vector2(3, 2)
			im.fill_rect(Rect2i(Vector2i(((e.o as Vector2) - half) * 8), Vector2i(half * 16)), Color.WHITE)
	var at := int(L.plan.get("at", 0))
	for e: Dictionary in bores(L.plan, at - 1 if down else at):
		var c := Vector2i((e.o as Vector2) * 8)
		for y in range(maxi(0, c.y - 12), mini(640, c.y + 13)):
			for x in range(maxi(0, c.x - 12), mini(640, c.x + 13)):
				var v := inside(e, Vector2(x + .5, y + .5) / 8)
				if absf(v.x) < .92 and absf(v.y) < .87 if e.k == "lift" else v.length() < {ladder = .56, fall = .86}[e.k]:
					im.set_pixel(x, y, Color.WHITE)
	return ImageTexture.create_from_image(im)
static func open_up(L: Level) -> bool: # is there a way through its ceiling
	return L.flights.any(func(e: Dictionary) -> bool: return e.up) or not bores(L.plan, int(L.plan.get("at", 0))).is_empty()
static func open_down(L: Level) -> bool:
	return L.flights.any(func(e: Dictionary) -> bool: return not e.up) or not bores(L.plan, int(L.plan.get("at", 0)) - 1).is_empty()
static func model(d: Dictionary, i: int, e: Dictionary) -> Node3D:
	var th: int = Made.theme_on(d, i)
	var L_: Dictionary = Level.THEMES[th]
	var over := ceiling(int(L_.get("style", 0)))
	var n: Node3D = load("res://scripts/stage/stairs.gd").whole(int(L_.get("style", 0)), over, name_(d, i + 1), name_(d, i))
	n.position = Vector3(e.o.x, 0, e.o.y)
	n.rotation.y = e.q * PI / 2
	return n
static func name_(d: Dictionary, i: int) -> String:
	if i < 0 or i >= d.floors.size():
		return "NOWHERE"
	return Made.floor_name(d, i).to_upper().substr(0, 18)
static func ceiling(style: int) -> float:
	return 0.0 if style in [3, 4] else minf(5.0, Rooms.TOP[style] if style > 4 else 3.0 if style == 2 else 5.0)
## ---------- building and showing ----------
func clear() -> void:
	on = false
	way = {}
	ways.clear()
	rides.clear()
	trip = {}
	hid.clear()
	faded.clear()
	open = 0
	parked = false
	last_seen = -1
	air_to = {}
	for n in get_children():
		n.queue_free()
	RenderingServer.global_shader_parameter_set("storey", 0.0)
	RenderingServer.global_shader_parameter_set("reveal", Vector4(0, 0, 0, 1e6))
## Builds all the other floors before he sets off.
func build() -> void:
	var d: Dictionary = m.data
	for i in d.floors.size() - 1:
		for e: Dictionary in pairs(d, i):
			e.i = i
			e.n = model(d, i, e)
			add_child(e.n)
			ways.append(e)
		for e: Dictionary in bores(d, i):
			e.i = i
			var st := int(Level.THEMES[Made.theme_on(d, i)].get("style", 0))
			e.n = load("res://scripts/stage/stairs.gd").bore(e.k, st, ceiling(st))
			e.n.position = Vector3(e.o.x, 0, e.o.y)
			e.n.rotation.y = e.a
			add_child(e.n)
			rides.append(e)
	if ways.is_empty() and rides.is_empty():
		return
	on = true
	RenderingServer.global_shader_parameter_set("storey", TALL)
	var here := int(d.at)
	for i in d.floors.size():
		if i != here and (ways + rides).any(func(e: Dictionary) -> bool: return e.i == i or e.i + 1 == i):
			tint(g.level, m.room, int(d.at))
			m.stash()
			m.open_floor(i)
	if int(d.at) != here:
		tint(g.level, m.room, int(d.at))
		m.stash()
		m.open_floor(here)
	tint(g.level, m.room, here)
	settle()
## The lamps of one floor do not shine on the next one through the ground.
func tint(L: Node, room: Node, i: int) -> void:
	var bit := 1 << (10 + i % 3)
	for r: Node in [L, room]:
		for n: Node in r.find_children("*", "VisualInstance3D", true, false):
			if n is Light3D:
				n.light_cull_mask = 1 | bit
			else:
				n.layers = bit
## The light and the haze of the place he comes from turn into those of the place he comes to.
func airs() -> Dictionary:
	var o := {}
	for k: String in ["ambient_light_color", "ambient_light_energy", "fog_density", "fog_light_color", "fog_light_energy", "volumetric_fog_density", "volumetric_fog_albedo", "background_color", "background_energy_multiplier"]:
		o[k] = g.env.get(k)
	for k: String in ["light_energy", "light_color"]:
		o["sun_" + k] = g.sun.get(k)
	return o
func breathe(o: Dictionary) -> void:
	for k: String in o:
		if k.begins_with("sun_"):
			g.sun.set(k.substr(4), o[k])
		else:
			g.env.set(k, o[k])
func blend(d: float) -> void:
	if air_to.is_empty():
		return
	if airs() != air_set: # something else has changed the light meanwhile
		air_to = {}
		return
	air_t = minf(1, air_t + d / 1.2)
	if air_t >= 1:
		breathe(air_to)
		air_to = {}
		return
	var o := {}
	for k: String in air_to:
		o[k] = lerp(air_from[k], air_to[k], smoothstep(0, 1, air_t))
	breathe(o)
	air_set = airs()
func offset(i: int) -> float:
	return (i - int(m.data.at)) * TALL
## Everything where it belongs, seen from the floor he is on.
func settle() -> void:
	if g.story.drops_:
		Skies.fall(g)
	for e: Dictionary in ways + rides:
		e.n.position.y = offset(e.i)
		e.n.visible = absi(e.i - int(m.data.at)) <= 1 and e.i <= int(m.data.at)
	for i: int in m.away:
		put(m.away[i], offset(i))
	last_seen = -1
static func put(a: Dictionary, y: float) -> void:
	for n: Variant in a.nodes:
		if is_instance_valid(n):
			if not a.has("y0"):
				a.y0 = {}
			if not a.y0.has(n):
				a.y0[n] = n.position.y
			n.position.y = a.y0[n] + y
## The one floor's lamps must not flicker to another floor's tune, and nothing runs on a floor he is not on.
static func rest(a: Dictionary, asleep: bool) -> void:
	for n: Variant in a.nodes:
		if is_instance_valid(n):
			n.process_mode = Node.PROCESS_MODE_DISABLED if asleep else Node.PROCESS_MODE_INHERIT
func riding() -> bool: return not trip.is_empty()
func here() -> Dictionary:
	if trip.is_empty():
		return on_way(g.player.p)
	if trip.phase != 1:
		return {}
	var i: int = floori(trip.y / TALL + .001) if trip.dir > 0 else ceili(trip.y / TALL - .001) - 1
	return {i = clampi(i, 0, m.data.floors.size() - 2), o = trip.c, q = 0, f = trip.f, s = trip.s, k = trip.k}
## Is there an unbroken way from here to that floor, straight up or down?
func leads(t: Dictionary, to: int) -> Dictionary:
	var at := int(m.data.at)
	var o := {}
	for i in range(mini(at, to), maxi(at, to)):
		var hit := rides.filter(func(e: Dictionary) -> bool: return e.i == i and (e.o as Vector2).distance_to(Made.v2(t.p)) < 1.4 and e.k == {ladderup = "ladder", ladderdown = "ladder", liftcab = "lift", shaft = "fall"}[t.k])
		if hit.is_empty():
			return {}
		o = hit[0]
	return o
## Off he goes. False if the two ends do not meet: then it stays a jump.
func depart(t: Dictionary, to: int) -> bool:
	if not on or not trip.is_empty():
		return not trip.is_empty()
	var e := leads(t, to)
	if e.is_empty():
		return false
	var pl: Player = g.player
	var at := int(m.data.at)
	trip = {k = e.k, c = e.o, f = e.f, s = e.s, y = at * TALL, to = to, dir = signi(to - at), phase = 0, t = 0.0, v = 0.0, was = at, step = 0.0, riders = [], folk = []}
	if e.k != "ladder": # whoever is with him comes along
		var close := 9.0
		trip.riders = g.horde.mons.filter(func(o: Horde.Mon) -> bool: return not o.dead and o.ally and o.kind != "nest" and o.k.mass < 5 and o.b.is_empty() and o.p.distance_to(pl.p) < close).slice(0, 3)
		trip.folk = m.tale.folk.filter(func(q: Dictionary) -> bool: return q.role == 1 and not q.has("mon") and q.hp > 0 and q.p.distance_to(pl.p) < close).slice(0, 3)
		var n := 0
		# they stand behind him, not in his face
		var back := -Vector2(sin(g.look.x), cos(g.look.x)) if g.seen() > 0 else -(e.f as Vector2)
		for o: Horde.Mon in trip.riders:
			o.via = {ride = true, at = back.rotated([.0, .95, -.95, 1.6, -1.6, 0.4][n]) * .62}
			n += 1
		for q: Dictionary in trip.folk:
			q.via = {ride = true, at = back.rotated([.0, .95, -.95, 1.6, -1.6, 0.4][n]) * .62, low = 0.0}
			n += 1
	return true
func go_on(d: float) -> void:
	var pl: Player = g.player
	var q := trip
	q.t += d
	var last: float = q.to * TALL
	if q.phase == 0:
		pl.p = pl.p.move_toward(q.c, d * (5.0 if q.k != "fall" else 9.0))
		var all: bool = pl.p.distance_to(q.c) < .05
		for list: Array in [q.riders, q.folk]:
			for o: Variant in list:
				var to: Vector2 = q.c + o.via.at
				var u: Vector2 = to - o.p
				if u.length() > .05:
					o.p = o.p.move_toward(to, d * 6)
					o.yaw = lerp_angle(o.yaw, atan2(u.x, u.y), minf(1, d * 10))
					all = false
		pl.sink = g.level.low(pl.p)
		if all or q.t > 2.2:
			q.phase = 1
			q.t = 0.0
	elif q.phase == 1:
		pl.p = q.c
		match q.k:
			"ladder":
				q.v = 2.6
				q.step += d * q.v
				if q.step > .54:
					q.step = 0.0
					Sfx.play("step", -8, 1.5)
			"lift":
				q.v = minf(q.v + d * 3.0, minf(3.4, .35 + 2.2 * absf(last - q.y)))
			"fall":
				q.v = minf(q.v + d * 15.0, 14.0)
		q.y = move_toward(q.y, last, q.v * d)
		var on_ := roundi(q.y / TALL)
		if on_ != int(m.data.at):
			pl.sink = int(m.data.at) * TALL - q.y
			hop(signi(on_ - int(m.data.at)))
		pl.sink = int(m.data.at) * TALL - q.y
		for o: Horde.Mon in q.riders:
			o.p = q.c + o.via.at
			o.low = pl.sink
		for o: Dictionary in q.folk:
			o.p = q.c + o.via.at
			o.via.low = pl.sink
		cabins()
		if q.y == last:
			q.phase = 2
			q.t = 0.0
			land_()
	elif q.phase == 2:
		var to: Vector2 = q.c if q.k == "fall" else q.c + (q.f as Vector2) * (1.5 if q.k == "ladder" else 1.9)
		pl.p = pl.p.move_toward(to, d * 4.5)
		pl.sink = 0.0
		if pl.p.distance_to(to) < .05:
			trip = {}
			cabins()
			for o: Horde.Mon in q.riders:
				o.p = g.level.slide(to + (o.via.at as Vector2) * 2.6, .5)
				o.via = {}
				o.off = false
				o.low = 0.0
			for o: Dictionary in q.folk:
				o.p = g.level.slide(to + (o.via.at as Vector2) * 2.6, .4)
				o.via = {}
				o.home = o.p
func land_() -> void:
	match trip.k:
		"lift":
			g.items.snd("bell", g.player.p, -4)
		"fall":
			g.player.hurt(12, g.player.p, true)
			g.shake(.6)
			Sfx.play("thud", 0, .6)
			for i in 8:
				g.fx.puff(v3(trip.c + Vector2.from_angle(i * .8) * .5, .15), .5, Color(.2, .18, .16, .4), .9)
## The cabin he stands in goes with him, and there is no second one in its way.
func cabins() -> void:
	for e: Dictionary in rides:
		if e.k != "lift":
			continue
		for i: int in [e.i, e.i + 1]:
			var tale: Tale = m.tale if i == int(m.data.at) else m.away[i].tale if m.away.has(i) else null
			if tale == null:
				continue
			for n: Node3D in tale.by_node:
				if is_instance_valid(n) and tale.by_node[n].k == "liftcab" and Vector2(n.position.x, n.position.z).distance_to(e.o) < .5:
					var mine: bool = not trip.is_empty() and trip.k == "lift" and (trip.c as Vector2).distance_to(e.o) < .5
					n.scale = Vector3.ONE if not mine or i == int(m.data.at) else Vector3.ONE * .001
					n.position.y = offset(i) if not mine or i != int(m.data.at) else -g.player.sink
					if m.away.has(i) and m.away[i].has("y0"):
						m.away[i].y0[n] = 0.0
func hop(dir: int) -> void:
	var pl: Player = g.player
	var was := int(m.data.at)
	var come := []
	var e := here()
	for o: Horde.Mon in g.horde.mons.duplicate():
		if o.dead:
			continue
		var close: float = o.p.distance_to(pl.p)
		var hunts: bool = trip.k == "ladder" and o.via.is_empty() and o.kind not in ["nest", "man", "part"] and o.b.is_empty() and o.state in ["walk", "atk", "leap"] and o.k.mass < 5 and close < 14 and (o.ally or o.nap <= 0 and o.sees)
		if o in trip.riders or hunts or not o.via.is_empty():
			g.horde.mons.erase(o)
			come.append(o)
	var kin: Array = m.tale.folk.filter(func(q: Dictionary) -> bool: return q in trip.folk or trip.k == "ladder" and q.role == 1 and not q.has("mon") and q.hp > 0 and q.p.distance_to(pl.p) < 14)
	trade(e, dir, come, kin)
func on_way(p: Vector2, grow := 0.0) -> Dictionary:
	for e: Dictionary in ways:
		if (e.i == int(m.data.at) or e.i + 1 == int(m.data.at)) and covers(e, p, grow):
			return e
	return {}
func climbed() -> float: # how high he stands above the lower of the two floors
	return (TALL if way.i + 1 == int(m.data.at) else 0.0) - g.player.sink
static func radius(k: float) -> float:
	return 0.0 if k < .1 else 74 * pow((k - .1) / .9, 1.9)
func run(d: float) -> void:
	if not on:
		return
	blend(d)
	var pl: Player = g.player
	if not trip.is_empty():
		go_on(d)
	way = here()
	if trip.is_empty() and not way.is_empty() and pl.hp > 0:
		var v := inside(way, pl.p)
		var at := int(m.data.at)
		if v.y < -.7:
			if at == way.i and v.x > .15:
				cross(way, 1)
			elif at == way.i + 1 and v.x < -.15:
				cross(way, -1)
	for o: Horde.Mon in g.horde.mons.duplicate():
		if o.via.is_empty() or o.dead:
			continue
		follow(o, d)
	for q: Dictionary in m.tale.folk:
		if not q.get("via", {}).is_empty():
			tag(q, d)
## What is to be seen of the other floors from here. Called for every picture.
func show_() -> void:
	if not on:
		return
	var pl: Player = g.player
	var at := int(m.data.at)
	var deep: bool = g.seen() > 0
	var up := -1
	var down := -1
	var k := 1.0
	var c := Vector2()
	way = here()
	for e: Dictionary in ways + rides:
		var l: float = (e.o as Vector2).distance_to(pl.p)
		if e.i == at - 1 and l < (34.0 if deep else 26.0):
			down = at - 1
		if e.i == at and deep and l < 34:
			up = at + 1
	if not way.is_empty() and not deep:
		k = climbed() / TALL
		c = way.o
		if way.i == at and k > .1:
			up = at + 1
		if way.i + 1 == at:
			down = at - 1
	open = 999.0 if deep or way.is_empty() or way.i + 1 == at and k > .985 else radius(k)
	for i: int in m.away:
		var a: Dictionary = m.away[i]
		var want := i == up or i == down
		if a.get("shown", false) != want:
			a.shown = want
			for n: Variant in a.nodes:
				if is_instance_valid(n):
					n.visible = want
			if not want:
				unhide(i)
		if want and deep:
			a.L.indoors(true)
		elif want and a.L.roof:
			a.L.roof.visible = false
	for e: Dictionary in ways + rides:
		e.n.visible = e.i == at or e.i == at - 1
		(e.n.get_node("Top") as Node3D).visible = e.i < at or deep or open > 2 and e.i == at and e.o == way.get("o", Vector2.INF)
	# the floor above opens round the staircase, as far as he has climbed
	var above := at if not way.is_empty() and way.i + 1 == at else up
	var y := offset(above) - .7 if above >= 0 else 1e6
	RenderingServer.global_shader_parameter_set("reveal", Vector4(c.x, c.y, open, y if open < 900 else 1e6))
	if open < 900 and above >= 0:
		sift(above, c)
	elif not hid.is_empty():
		for i: int in hid.keys():
			unhide(i)
	var want_park := not deep and up < 0
	if want_park != parked:
		parked = want_park
		g.fx.park(parked, TALL)
	if g.seen() == 0:
		cover()
## Furniture, lamps and all that stand beyond the opening are not there yet.
func sift(i: int, c: Vector2) -> void:
	if not hid.has(i):
		hid[i] = {}
	var h: Dictionary = hid[i]
	var roots: Array = m.away[i].nodes if m.away.has(i) else [g.level, m.room, m.tale] + g.props.map(func(a: Array) -> Node: return a[3]) + g.drops.map(func(a: Array) -> Node: return a[2]) + g.finds.map(func(a: Array) -> Node: return a[1])
	for r: Variant in roots:
		if not is_instance_valid(r):
			continue
		var list: Array = r.get_children() if r is Level or r == m.room or r is Tale or r.position.is_equal_approx(Vector3(0, r.position.y, 0)) else [r]
		for n: Node in list:
			if not n is Node3D:
				continue
			var p := Vector2(n.position.x, n.position.z)
			var spread: bool = n is MultiMeshInstance3D or p == Vector2()
			if n is MultiMeshInstance3D and n.material_override is ShaderMaterial:
				continue # opens by itself
			if n is MeshInstance3D and n.material_override is ShaderMaterial and p.distance_to(Vector2(40, 40)) < 1:
				continue
			var far := p.distance_to(c) if not spread else 24.0
			far = maxf(far, 1.6)
			if n is Light3D:
				far -= 4
			if far > open:
				if n.visible:
					n.visible = false
					h[n] = true
			elif h.has(n):
				n.visible = true
				h.erase(n)
func unhide(i: int) -> void:
	for n: Variant in hid.get(i, {}):
		if is_instance_valid(n):
			n.visible = true
	hid.erase(i)
## A staircase between him and the camera turns to glass while he is behind it.
func cover() -> void:
	var pl: Player = g.player
	for e: Dictionary in ways:
		var hides := false
		if e.i == int(m.data.at) and not is_same(e, way):
			var u: Vector3 = (g.cam.position - v3(pl.p, 1)).normalized()
			for i in 12:
				var q := v3(pl.p, .9) + u * (i * .6)
				var v := inside(e, Vector2(q.x, q.z))
				if absf(v.x) < 2.1 and absf(v.y) < 3.1 and q.y < height(v) + 1.0:
					hides = true
		var was: float = faded.get(e.n, 0.0)
		var now := move_toward(was, .78 if hides else 0.0, .06)
		if now != was:
			faded[e.n] = now
			for x: GeometryInstance3D in e.n.find_children("*", "GeometryInstance3D", true, false):
				x.transparency = now
## ---------- from one floor to the next ----------
func cross(e: Dictionary, dir: int) -> void:
	var pl: Player = g.player
	if m.held():
		pl.p -= (e.s as Vector2) * dir * .5
		pl.push = -(e.s as Vector2) * dir * 5
		return
	var come := []
	for o: Horde.Mon in g.horde.mons.duplicate():
		if o.dead:
			continue
		var follows: bool = o.kind not in ["nest", "man", "part"] and o.b.is_empty() and o.state in ["walk", "atk", "leap"] and o.k.mass < 9.5
		var close: float = o.p.distance_to(pl.p)
		if not o.via.is_empty() or covers(e, o.p, .1) and follows or follows and (o.ally and close < 14 or not o.ally and o.nap <= 0 and close < 22 and (o.sees or close < 16)):
			g.horde.mons.erase(o)
			come.append(o)
	var kin: Array = m.tale.folk.filter(func(q: Dictionary) -> bool: return q.role == 1 and not q.has("mon") and q.hp > 0 and (q.p.distance_to(pl.p) < 14 or not q.get("via", {}).is_empty()))
	trade(e, dir, come, kin)
## He is on the other floor from here on. Whoever comes after him is taken along, and still has the way to walk.
func trade(e: Dictionary, dir: int, come: Array, kin: Array) -> void:
	var pl: Player = g.player
	var t0 := Time.get_ticks_usec()
	air_from = airs()
	var was := int(m.data.at)
	var dy := -dir * TALL
	for q: Dictionary in kin:
		m.tale.folk.erase(q)
	for i: int in hid.keys():
		unhide(i)
	m.stash(true)
	m.open_floor(was + dir)
	g.fx.shift(dy)
	g.focus.y += dy
	pl.sink -= dy
	settle()
	for o: Horde.Mon in come:
		if o.via.has("ride"):
			g.horde.mons.append(o)
			continue
		var from: int = o.via.get("i", was)
		if from == int(m.data.at):
			o.via = {}
		else:
			o.via = {i = from, e = e, L = m.away[from].L, t = 0.0}
			o.state = "walk"
		o.low -= dy
		g.horde.mons.append(o)
	for q: Dictionary in kin:
		q.home = q.p
		var from: int = q.get("via", {}).get("i", was)
		if not q.get("via", {}).has("ride"): q.via = {} if from == int(m.data.at) else {i = from, e = e, L = m.away[from].L, t = 0.0, low = -offset(from) + m.away[from].L.low(q.p)}
		m.tale.folk.append(q)
		for n: Node in [q.kit, q.gun]:
			if n and is_instance_valid(n):
				n.reparent(m.room)
	m.arrived(was)
	air_to = airs()
	air_t = 0.0
	breathe(air_from)
	air_set = airs()
	show_()
	cost = Time.get_ticks_usec() - t0
## Somebody who is still on the floor he just left, on the way to the stairs.
func along(p: Vector2, via: Dictionary, r: float, sp: float, d: float) -> Vector2:
	var e: Dictionary = via.e
	var L: Level = via.L
	var v := inside(e, p)
	var side := 1.0 if via.i == e.i else -1.0 # which half of the landing he is making for
	if e.has("k"): # a ladder: to the foot of it, and then up one after the other
		var foot: Vector2 = (e.o as Vector2) + (e.f as Vector2) * 1.3
		if not via.has("h"):
			via.t += d
			var w := (foot if p.distance_to(foot) < 1.5 or L.lane(p, foot, r * .8) else L.way(p, r, L.nav.small, foot)) - p
			via.u = w.normalized()
			if p.distance_to(foot) < .5 and g.clock > float(e.get("next", 0.0)):
				e.next = g.clock + .9
				via.h = 0.0
				via.u = -(e.f as Vector2)
			return p if p.distance_to(foot) < .4 else L.slide(p + via.u * sp * d, minf(r, .8))
		via.h += d * minf(3.0, sp)
		return p.move_toward(e.o if via.h < TALL else foot, d * 3)
	var c := func(x: float, z: float) -> Vector2: return (e.o as Vector2) + (e.s as Vector2) * x + (e.f as Vector2) * z
	var to: Vector2 = c.call(side * .7, -2.0)
	if absf(v.x) < 2.05 and absf(v.y) < 3.05:
		if v.y > -1.3:
			to = c.call(-side, -1.8)
	elif v.y > 2.9 and absf(v.x + side) < .5:
		to = c.call(-side, 1.0)
	else:
		var foot: Vector2 = c.call(-side, 3.6)
		to = foot if p.distance_to(foot) < 1.5 or L.lane(p, foot, r * .8) else L.way(p, r, L.nav.small, foot)
	via.t += d
	var u := (to - p).normalized()
	via.u = u
	return L.slide(p + u * sp * d, minf(r, .8))
## How far below the floor he is on somebody is who climbs a ladder after him, and whether they are there.
func rung(via: Dictionary) -> float:
	var up := 1.0 if via.e.i == via.i else -1.0
	return -offset(via.i) - up * minf(via.h, TALL)
func follow(o: Horde.Mon, d: float) -> void:
	var via: Dictionary = o.via
	if via.has("ride"):
		o.off = true
		o.v = Vector2()
		return
	if via.has("h"):
		o.p = along(o.p, via, o.k.r, o.k.speed * o.pace, d)
		o.low = rung(via)
		o.t += d * .8
		o.off = true
		if via.h > TALL + 1.4:
			o.via = {}
			o.off = false
			o.low = 0.0
			o.way_t = 0
			o.last = o.p
		return
	var sp: float = o.k.speed * o.pace * g.horde.lame(o)
	o.p = along(o.p, via, o.k.r, sp, d)
	o.v = via.u * sp
	o.t += d * sp * .34
	o.yaw = lerp_angle(o.yaw, atan2(via.u.x, via.u.y), minf(1, d * 8))
	o.y = maxf(0, o.y - d * 4)
	o.low = move_toward(o.low, -offset(via.i) + via.L.low(o.p), d * 6)
	if via.e.has("k"):
		o.off = true
		if via.t > 25:
			o.via = {}
			o.off = false
			o.low = 0.0
			g.horde.mons.erase(o)
			if m.away.has(via.i):
				m.away[via.i].mons.append(o)
		return
	var v := inside(via.e, o.p)
	o.off = not covers(via.e, o.p, .2)
	if v.y < -.9 and (v.x > .1) == (via.i == via.e.i) and absf(v.x) < 2:
		o.via = {}
		o.off = false
		o.way_t = 0
		o.last = o.p
	elif via.t > 25: # lost its way: it stays where it is
		o.via = {}
		o.off = false
		o.low = 0.0
		g.horde.mons.erase(o)
		if m.away.has(via.i):
			m.away[via.i].mons.append(o)
func tag(q: Dictionary, d: float) -> void:
	var via: Dictionary = q.via
	if via.has("ride"):
		q.moving = 0.0
		return
	if via.has("h"):
		q.p = along(q.p, via, .4, 3.0, d)
		via.low = rung(via)
		q.t0 += d * .5
		if via.h > TALL + 1.4:
			q.via = {}
			q.home = q.p
		return
	q.p = along(q.p, via, .4, 5.2, d)
	q.t0 += d * .52
	q.moving = 1.0
	q.yaw = lerp_angle(q.yaw, atan2(via.u.x, via.u.y), minf(1, d * 9))
	via.low = move_toward(via.low, -offset(via.i) + via.L.low(q.p), d * 6)
	if via.e.has("k"):
		if via.t > 25:
			q.via = {}
			q.p = g.level.slide(g.player.p, .4)
		return
	var v := inside(via.e, q.p)
	if v.y < -.9 and (v.x > .1) == (via.i == via.e.i) and absf(v.x) < 2 or via.t > 25:
		q.via = {}
		q.home = q.p
## Who stands about on the floors next door, and what lies there.
func render(lib: Lib) -> void:
	if not on:
		return
	for i: int in m.away:
		var a: Dictionary = m.away[i]
		if not a.get("shown", false):
			continue
		var y := offset(i)
		var up := i > int(m.data.at)
		var c: Vector2 = way.o if not way.is_empty() else g.player.p
		for o: Horde.Mon in a.mons:
			if o.dead or o.kind == "part" or o.state == "man" or o.p.distance_to(c) > (minf(open, 24.0) if up else 18.0):
				continue
			var x: Transform3D = g.horde.xf(o)
			x.origin.y += y
			lib.put(o.lib, true, x, Lib.frame("idle", g.clock * .3 + o.hue * 3), o.mask, 0, 0, clampf(1 - o.hp / o.top, 0, 1) * .75, o.hue)
		for o: Horde.Corpse in a.dead:
			if o.p.distance_to(c) > (minf(open, 24.0) if up else 18.0):
				continue
			lib.put(o.lib, true, Transform3D(Basis(Vector3.UP, o.yaw) * Basis.from_scale(Vector3.ONE * o.size), Vector3(o.p.x, y, o.p.y)), Lib.frame("die", minf(o.t, .999)), o.mask, 0, o.tint, .6, o.hue)
static func v3(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x, y, p.y)
