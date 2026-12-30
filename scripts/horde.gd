class_name Horde extends Node3D
## Everything that wants to eat you, and everything that used to.
const KIND := {
	gnawer = {hp = 20.0, speed = 6.4, r = .33, dmg = 5.0, reach = 1.05, cd = .75, cash = 3, size = 1.0, mass = .5, meat = 5, cry = "squeal", pitch = 1.5, ichor = false},
	husk = {hp = 48.0, speed = 3.1, r = .4, dmg = 11.0, reach = 1.35, cd = 1.1, cash = 6, size = 1.0, mass = 1.0, meat = 9, cry = "groan", pitch = 1.0, ichor = false},
	skitter = {hp = 40.0, speed = 5.5, r = .55, dmg = 8.0, reach = 1.4, cd = .9, cash = 8, size = 1.0, mass = .8, meat = 7, cry = "screech", pitch = 1.25, ichor = true},
	marrow = {hp = 85.0, speed = 2.5, r = .42, dmg = 15.0, reach = 7.2, cd = 3.6, cash = 14, size = 1.0, mass = 1.1, meat = 10, cry = "groan", pitch = 1.3, ichor = false},
	reaver = {hp = 135.0, speed = 5.2, r = .6, dmg = 18.0, reach = 2.0, cd = 1.2, cash = 20, size = 1.0, mass = 1.7, meat = 13, cry = "screech", pitch = .8, ichor = false},
	spitter = {hp = 120.0, speed = 2.3, r = .7, dmg = 16.0, reach = 11.0, cd = 2.4, cash = 22, size = 1.0, mass = 2.0, meat = 12, cry = "groan", pitch = .7, ichor = true},
	brute = {hp = 850.0, speed = 2.9, r = 1.15, dmg = 34.0, reach = 2.8, cd = 1.7, cash = 90, size = 1.0, mass = 9.0, meat = 30, cry = "roar", pitch = .9, ichor = false},
	matriarch = {hp = 11000.0, speed = 2.5, r = 2.3, dmg = 42.0, reach = 4.9, cd = 1.9, cash = 1500, size = 1.0, mass = 99.0, meat = 90, cry = "roar", pitch = .6, ichor = false},
	clerk = {hp = 95.0, speed = 3.7, r = .42, dmg = 14.0, reach = 1.75, cd = 1.0, cash = 10, size = 1.0, mass = 1.1, meat = 10, cry = "groan", pitch = .55, ichor = false},
	stocker = {hp = 520.0, speed = 2.3, r = .85, dmg = 26.0, reach = 2.2, cd = 2.0, cash = 45, size = 1.0, mass = 4.5, meat = 22, cry = "roar", pitch = 1.25, ichor = false},
	hound = {hp = 72.0, speed = 6.3, r = .5, dmg = 11.0, reach = 1.5, cd = .85, cash = 10, size = 1.0, mass = .9, meat = 8, cry = "screech", pitch = 1.5, ichor = false},
	lurk = {hp = 260.0, speed = 5.0, r = .45, dmg = 24.0, reach = 2.0, cd = 1.3, cash = 28, size = 1.0, mass = 1.4, meat = 5, cry = "it_lurk", pitch = 1.0, ichor = false},
	grin = {hp = 170.0, speed = 7.2, r = .5, dmg = 28.0, reach = 1.6, cd = 1.2, cash = 30, size = 1.0, mass = 1.3, meat = 6, cry = "it_grin", pitch = 1.0, ichor = false},
	maw = {hp = 3600.0, speed = 0.0, r = 2.2, dmg = 26.0, reach = 7.0, cd = 1.0, cash = 500, size = 1.0, mass = 99.0, meat = 70, cry = "roar", pitch = .55, ichor = false},
	part = {hp = 9999.0, speed = 0.0, r = 1.25, dmg = 0.0, reach = 0.0, cd = 1.0, cash = 0, size = 1.0, mass = 99.0, meat = 0, cry = "roar", pitch = .55, ichor = false},
	forkman = {hp = 4200.0, speed = 5.0, r = 1.25, dmg = 26.0, reach = 2.6, cd = 1.0, cash = 650, size = 1.0, mass = 99.0, meat = 45, cry = "roar", pitch = 1.1, ichor = false},
	drain = {hp = 4600.0, speed = 6.0, r = 1.5, dmg = 28.0, reach = 5.0, cd = 1.0, cash = 750, size = 1.0, mass = 99.0, meat = 55, cry = "groan", pitch = .5, ichor = true},
	stoker = {hp = 5000.0, speed = 2.6, r = 1.25, dmg = 28.0, reach = 3.0, cd = 1.0, cash = 850, size = 1.0, mass = 99.0, meat = 45, cry = "roar", pitch = .75, ichor = false},
	voice = {hp = 4800.0, speed = 5.4, r = .85, dmg = 22.0, reach = 3.0, cd = 1.0, cash = 1000, size = 1.0, mass = 99.0, meat = 30, cry = "screech", pitch = .6, ichor = false},
	firstborn = {hp = 8200.0, speed = 9.0, r = 1.7, dmg = 26.0, reach = 3.0, cd = 1.0, cash = 1500, size = 1.0, mass = 99.0, meat = 80, cry = "roar", pitch = .7, ichor = false},
	tangle = {hp = 430.0, speed = 5.2, r = .8, dmg = 19.0, reach = 1.7, cd = 1.3, cash = 42, size = 1.0, mass = 3.5, meat = 26, cry = "it_tangle", pitch = 1.0, ichor = false},
	moth = {hp = 58.0, speed = 6.0, r = .5, dmg = 8.0, reach = 1.4, cd = 1.1, cash = 10, size = 1.0, mass = .6, meat = 5, cry = "it_moth", pitch = 1.0, ichor = true},
	bather = {hp = 135.0, speed = 4.0, r = .42, dmg = 15.0, reach = 1.7, cd = 1.1, cash = 18, size = 1.0, mass = 1.2, meat = 11, cry = "it_bather", pitch = 1.0, ichor = false},
	porter = {hp = 300.0, speed = 4.2, r = .48, dmg = 15.0, reach = 1.95, cd = 1.2, cash = 30, size = 1.0, mass = 1.8, meat = 13, cry = "it_porter", pitch = 1.0, ichor = false},
	guest = {hp = 115.0, speed = 2.9, r = .42, dmg = 13.0, reach = 1.6, cd = 1.1, cash = 13, size = 1.0, mass = 1.1, meat = 10, cry = "it_guest", pitch = 1.0, ichor = false},
	crush = {hp = 9000.0, speed = 5.0, r = 2.0, dmg = 15.0, reach = 3.0, cd = 1.0, cash = 900, size = 1.0, mass = 99.0, meat = 90, cry = "it_boss_crush", pitch = 1.0, ichor = false},
	landlord = {hp = 6800.0, speed = 3.0, r = 1.25, dmg = 27.0, reach = 3.5, cd = 1.0, cash = 2500, size = 1.0, mass = 99.0, meat = 70, cry = "it_boss_landlord", pitch = 1.0, ichor = false},
	nest = {hp = 1300.0, speed = 0.0, r = 1.35, dmg = 0.0, reach = 0.0, cd = 2.6, cash = 150, size = 1.0, mass = 999.0, meat = 40, cry = "squelch_big", pitch = 1.0, ichor = false}}
class Mon:
	var never := false # nothing kills it
	var ally := false # on his side
	var via := {} # still on another floor, on its way up or down the stairs to him
	var off := false # and not to be hit yet
	var prey: Mon # the one of the other side it is after
	var prey_t := 0
	var mark: Node3D
	var deep := false # sound asleep: wakes for noise, running and light, not for being near
	var stir := 0.0
	var lookout := false # fetches the others
	var nap := 0.0 # has not noticed you yet, and will not until you come this close
	var heard := Vector2() # where it last thought something was
	var kind := ""
	var k: Dictionary
	var lib: Lib.Kind
	var p := Vector2()
	var y := 0.0
	var vy := 0.0
	var yaw := 0.0
	var hp := 1.0
	var top := 1.0
	var t := 0.0
	var state := "rise"
	var entry := 0 # 0 up from the ground, 1 out of a wall, 2 down from the ceiling
	var forth := Vector2() # which way out of the wall
	var cd := 0.0
	var struck := false
	var mask := 0
	var ice := 0.0
	var burn := 0.0
	var flash := 0.0
	var push := Vector2()
	var size := 1.0
	var hue := 0.0
	var sees := false
	var look := 0.0
	var dash := Vector2()
	var dead := false
	var power := 0.0
	var pace := 1.0
	var pin := 0.0
	var side := 1.0 # which way round it likes to go
	var mind := 0.0 # patience, or time spent on the current idea
	var rush := 0.0 # committed to the attack for this long
	var rest := 0.0 # backing off after a hit
	var mad := false # wounded and past caring
	var tried := false # has already had its chance to stagger
	var go := Vector2() # what the tactics decided this frame
	var gait := 1.0
	var stare := false # keeps facing the player while moving
	var scald := 22.0 # burn damage per second
	var slot := Vector2() # its place in the line
	var line := -9 # the last frame it had one
	var job: Corpse # the colleague it is putting back together
	var used := false # has been put back together once already
	var v := Vector2() # how it is really moving: nothing turns on the spot at full speed
	var clear := false # its whole body fits straight through to you, not just its eyes
	var way := Vector2() # the bit of the route it is walking to
	var way_t := 0 # frames until it looks at the map again
	var bend := 0.0 # leaning round something in the way
	var last := Vector2()
	var jam := 0
	var jam_t := 0.0
	var side_t := 0.0 # squeezing out of a jam
	var out := Vector2()
	var bias := 0.0 # keeps to its own part of the corridor
	var sly := false # takes the road you are not watching
	var road := {} # running after the vehicle
	var b := {} # a boss keeps its plans in here
	var loss := {} # how much each limb has taken
	var legs := 0 # gone
	var arms := 0
	var crawl := false
	var tilt := 0.0
	var blind := 0.0 # no head, still walking
	var low := 0.0 # standing in a basin
	var dive := 0.0 # and under the water in it
	var bag := 0 # your money
	var out_t := 0.0
	func sunk() -> bool: return off or low > 1.6 and dive > 0
class Corpse:
	var lib: Lib.Kind
	var p := Vector2()
	var y := 0.0
	var yaw := 0.0
	var size := 1.0
	var t := 0.0
	var mask := 0
	var tint := 0.0
	var hue := 0.0
	var v := Vector2()
	var meat := 5
	var ichor := false
	var pool := 0.0
	var len := .7
	var r := .4
	var trail := Vector2()
	var used := false
	var claim := 0 # somebody is on their way, until this frame
	var busy := 0.0 # being worked on right now
	var age := 0.0
var g: Node # Game
var mons: Array[Mon] = []
const STAY := 300.0 # seconds a body lies there, and then how long it takes to go
const GOES := 6.0
var dead: Array[Corpse] = []
var shots: Array = [] # [pos, vel, kind, dmg, trail]
var puddles: Array = [] # [pos, radius, life]
var hash := {}
var hard := 1.0
var tick := 0
var pack := 0 # gnawers circling, waiting for enough friends
var pack_was := 0
var page := 0.0 # the whole shop has been told where you are, for this long
var page_cd := 3.0
var beat := 0.0 # they march in step
var stats := {} # counts what the horde decided to do, for the self-test
func add(kind: String, p: Vector2, rise := true) -> Mon:
	var m := Mon.new()
	m.kind = kind; m.k = KIND[kind]; m.lib = g.lib.kinds["maw" if kind == "part" else kind]; m.p = p; m.yaw = randf() * TAU
	m.top = m.k.hp * (1.0 if kind == "nest" else 1 + (hard - 1) * .55) * (1.0 if kind != "nest" else 1 + (hard - 1) * .3) * g.opt.hard; m.hp = m.top
	m.size = m.k.size * (randf_range(.9, 1.14) if m.k.mass < 90 else 1.0); m.hue = maxf(0, randfn(-.1, .35)); m.t = randf(); m.cd = randf_range(.2, 1); m.pace = randf_range(.86, 1.16); m.side = 1.0 if randf() < .5 else -1.0; m.bias = randf_range(-1.6, 1.6); m.last = p; m.way_t = randi() % 8; m.sly = kind in ["reaver", "skitter", "hound"] and randf() < .7
	if rise and m.k.mass < 90: m.state = "rise"; m.t = 0
	else: m.state = "walk"
	m.sees = p.distance_to(g.player.p) < 24 and g.level.sees(p, g.player.p); mons.append(m)
	return m
## ---------- friends ----------
var fair := false # this harm comes from somebody who may hurt his friends
var tally := false # what is hurt now, he did
var mine := false # he is shooting: his friends are not there for him
## On his side from now on, with a ring under its feet to say so.
func befriend(m: Mon) -> void:
	m.ally = true
	m.mad = false
	m.mark = Node3D.new()
	add_child(m.mark)
	var tr := TorusMesh.new()
	tr.inner_radius = m.k.r * 1.25 + .12
	tr.outer_radius = tr.inner_radius + .05
	tr.rings = 40
	Arms.part(m.mark, tr, Arms.steel(Color(.02, .1, .04), 0, .5, Color(.2, 1, .4) * 1.6), Vector3(0, .04, 0))
	for i in 3:
		var a := i * TAU / 3
		var tick_ := Arms.part(m.mark, Arms.block(.05, .03, .22), Arms.steel(Color(.02, .1, .04), 0, .5, Color(.2, 1, .4) * 1.6), Vector3(sin(a), 0, cos(a)) * (tr.outer_radius + .1) + Vector3(0, .04, 0))
		tick_.rotation.y = a
func unmark(m: Mon) -> void:
	if m.mark:
		m.mark.queue_free()
		m.mark = null
## The nearest of the other side that it can see. Looked for a few times a second.
func rival(m: Mon, hero: Vector2) -> Mon:
	if m.prey and (m.prey.dead or m.prey.p.distance_to(m.p) > 18):
		m.prey = null
	if tick < m.prey_t:
		return m.prey
	m.prey_t = tick + 9
	m.prey = null
	if m.deep:
		return null
	var bd := 16.0 if m.ally else minf(10.0, m.p.distance_to(hero) * 1.15)
	for o: Mon in mons:
		if o.ally == m.ally or o.dead or o.kind == "part" or o.state in ["rise", "held"] or o.sunk() or o.kind == "man" and not m.ally:
			continue
		var l := o.p.distance_to(m.p) - (o.k.r as float)
		if l < bd and g.level.sees(m.p, o.p):
			bd = l
			m.prey = o
	return m.prey
func harm(o: Mon, dmg: float, from: Vector2, how := "bullet") -> void:
	var was := fair
	fair = true
	var u := (o.p - from).normalized()
	hurt(o, dmg, Vector3(u.x, .2, u.y), Vector3(o.p.x, minf(1.0, (o.lib.meta.h as float) * o.size * .6), o.p.y), how)
	fair = was
## One of them has a go at one of the others.
func maul(m: Mon, to: Vector2, far: float) -> void:
	var o := m.prey
	if m.kind in ["spitter", "marrow"] and far > 1.8:
		if m.kind == "spitter":
			spit(m, to, far)
			shots[-1].append(m.ally)
		else:
			var u := to.normalized()
			shots.append([Vector3(m.p.x + u.x, 1.2, m.p.y + u.y), Vector3(u.x, 0, u.y) * 8.0, "clot", m.k.dmg, 0.0, m.ally])
			Sfx.hit("marrow", m.p, -5)
		return
	if far > float(m.k.reach) + .9:
		return
	harm(o, float(m.k.dmg) * 2.6 * maxf(.3, 1.0 - .38 * m.arms) * (1.5 if m.ally else 1.0), m.p)
	o.nap = 0
	o.prey = m if not o.deep else null
	o.prey_t = tick + 40
	Sfx.hit("claw" if m.k.mass > .7 else "bite", m.p, -5)
## Nobody to fight: it keeps near him.
func heel(m: Mon, far: float, hero: Vector2, lv: Level) -> Vector2:
	if far < 3.2 + m.k.r + (1.5 if m.v.length() < .5 else 0.0) or m.k.speed <= 0:
		return Vector2()
	m.gait = 1.25 if far > 8 else .85
	return route(m, lv.nav.big if m.k.r > .8 else lv.nav.small, hero, lv)
func xf(m: Mon) -> Transform3D:
	if m.tilt > 0:
		var q := Basis(Vector3.UP, m.yaw) * Basis(Vector3.RIGHT, m.tilt); return Transform3D(q * Basis.from_scale(Vector3.ONE * m.size), Vector3(m.p.x - sin(m.yaw) * m.tilt * .6 * m.size, m.y - m.low + .06 * m.tilt, m.p.y - cos(m.yaw) * m.tilt * .6 * m.size))
	var c := cos(m.yaw) * m.size; var s := sin(m.yaw) * m.size
	return Transform3D(Vector3(c, 0, -s), Vector3(0, m.size, 0), Vector3(s, 0, c), Vector3(m.p.x, m.y - m.low, m.p.y))
func near(p: Vector2, r: float) -> Array:
	var o := []
	for j in range(floori((p.y - r) / 3), floori((p.y + r) / 3) + 1): for i in range(floori((p.x - r) / 3), floori((p.x + r) / 3) + 1):
		var c: Variant = hash.get(i + j * 64)
		if c == null: continue
		if not mine: o.append_array(c); continue
		for m: Mon in c:
			if not m.ally:
				o.append(m)
	return o
func run(d: float) -> void:
	tick += 1; pack_was = pack; pack = 0
	var pl: Player = g.player; var lv: Level = g.level; var hero := pl.p; var alive := pl.hp > 0
	hash.clear()
	for m in mons:
		var c := floori(m.p.x / 3) + floori(m.p.y / 3) * 64
		if hash.has(c): hash[c].append(m)
		else: hash[c] = [m]
	var ring := PackedInt32Array(); ring.resize(8)
	for m in mons: if m.kind != "nest" and m.p.distance_squared_to(hero) < 49: ring[posmod(int((m.p - hero).angle() / TAU * 8), 8)] += 1
	page = maxf(0, page - d); page_cd -= d; line_up(hero, alive, d)
	var i := 0; var friends := 0
	for m in mons: friends += int(m.ally and not m.dead)
	for m: Mon in mons.duplicate():
		if m.dead: continue
		if m.mark:
			m.mark.position = Vector3(m.p.x, -m.low, m.p.y)
			m.mark.rotation.y += d * .7
		if m.state in ["held", "man"] or m.kind == "part" or not m.via.is_empty(): continue
		i += 1
		m.flash = maxf(0, m.flash - d * 7); if m.low != 0 or not lv.wet.is_empty() or not lv.flights.is_empty(): m.low = move_toward(m.low, lv.low(m.p) + m.dive, d * (4 if m.dive > 0 else 7))
		m.pin -= d
		var stood := m.p
		var bait: Variant = g.items.lure(m.p, hero) if not g.items.lures.is_empty() and m.kind != "nest" else null
		if bait == null and g.camp.on: bait = g.camp.bait(m, hero)
		var prey: Mon = rival(m, hero) if friends > 0 and m.kind != "nest" and m.state in ["walk", "atk"] else null
		if prey:
			bait = prey.p + (m.p - prey.p).limit_length(maxf(0, float(prey.k.r) - .3))
			m.nap = 0
		var to := (hero if bait == null else bait as Vector2) - m.p; var far := to.length(); var k := m.k
		if m.burn > 0:
			m.burn -= d
			if randf() < d * 16: g.items.clings(m)
			hurt(m, m.scald * d, Vector3(), Vector3(m.p.x, 1, m.p.y), "fire")
			if m.dead: continue
		if m.ice > 0 and m.ice < 1: m.ice = maxf(0, m.ice - d * .18)
		elif m.ice >= 1:
			m.power += d
			if m.power > 3.5: m.ice = .5; m.power = 0
			continue
		var slow := 1 - m.ice * .75
		if (tick + i) % 8 == 0: m.sees = far < 24 and lv.sees(m.p, hero); m.clear = m.sees and lv.lane(m.p, hero, minf(k.r * .9, .85))
		if prey: m.sees = true
		if m.state == "boss":
			if g.chase.on: g.chase.lead(m, d * slow, to, far)
			else: g.bosses.drive(m, d * slow, to, far)
			continue
		if g.chase.on: g.chase.runner(m, d * slow, to, far); continue
		m.tilt = move_toward(m.tilt, (1.22 if k.mass < 5 else .5) if m.crawl else 0.0, d * 5)
		if m.blind > 0:
			m.blind -= d; m.sees = false; if randf() < d * 26: g.fx.spray(Vector3(m.p.x, (m.lib.meta.h as float) * m.size * .85, m.p.y), Vector3.UP, 3, 4, k.ichor, .4, .05)
			if m.blind <= 0: kill(m, 1, Vector3(sin(m.yaw), 0, cos(m.yaw)) * .3, "blast_"); continue
		if m.kind == "nest":
			m.t += d * .35; m.cd -= d * (1.0 if m.hp > m.top * .5 else 1.9) # a dying nest panics
			if m.cd <= 0 and far < 34 and alive and mons.size() < g.max_alive:
				m.cd = k.cd * randf_range(.7, 1.2) / (1 + hard * .1)
				for q in 1 + int(hard * .7 * randf() + .4):
					var a := randf() * TAU; var n := add(g.brood(), lv.slide(m.p + Vector2(cos(a), sin(a)) * 1.9, .5), false)
					if m.ally: befriend(n)
					n.y = 1.2; n.vy = 4; n.push = Vector2(cos(a), sin(a)) * 6
				g.fx.spray(Vector3(m.p.x, 2, m.p.y), Vector3.UP, 14, 4); Sfx.hit("squelch", m.p, -4)
			continue
		if m.y > 0 or m.vy != 0:
			m.vy -= 16 * d; m.y += m.vy * d
			if m.y <= 0: m.y = 0; m.vy = 0
		match m.state:
			"rise":
				if m.t == 0: Sfx.hit("crush", m.p, -8); for q in 5: g.fx.puff(Vector3(m.p.x, .1, m.p.y), .5, Color(.1, .08, .07, .5), .9)
				if m.entry > 0:
					m.t += d * 1.7
					if m.entry == 1: m.p += m.forth * d * 2.7; m.yaw = atan2(m.forth.x, m.forth.y)
					else: m.y = 2.6 * maxf(0, 1 - m.t * m.t * 1.6)
					m.vy = 0
					if m.t >= 1: m.state = "walk"; m.y = 0; m.t = randf(); m.last = m.p; if m.entry == 2: g.fx.puff(Vector3(m.p.x, .1, m.p.y), .5, Color(.1, .08, .07, .5), .9)
					continue
				m.t += d * 1.9; m.y = -1.9 * m.size * (1 - ease(m.t, .4)); m.vy = 0
				if m.t >= 1: m.state = "walk"; m.y = 0; m.t = randf()
				if far > .1: m.yaw = atan2(to.x, to.y)
				continue
			"unfold": # out of a doorway far too small for it
				m.t += d * .85; m.yaw = lerp_angle(m.yaw, atan2(to.x, to.y), d * 3); if m.t >= 1: m.state = "walk"; m.t = randf(); m.cd = .3
			"walk":
				var dir := Vector2(); var calm := false
				m.gait = 1.0; m.stare = false; m.rest = maxf(0, m.rest - d); m.rush = maxf(0, m.rush - d)
				if m.ally:
					calm = prey == null
					dir = heel(m, far, hero, lv) if calm else to / maxf(far, .01) if far > float(k.reach) * .6 else Vector2()
				elif alive:
					var idle: Variant = drift(m, far, hero, d) if (m.nap > 0 or m.kind in ["clerk", "stocker", "lurk"]) and bait == null else null; calm = idle != null
					if calm: dir = idle
					elif bait != null and g.camp.on and far > 6: dir = route(m, lv.nav.home_big if k.r > .8 else lv.nav.home, g.camp.c, lv)
					elif m.kind == "clerk" and bait == null and fetch(m, far): dir = m.go
					elif not m.sees or bait != null:
						dir = route(m, lv.nav.big if k.r > .8 else lv.nav.sly if m.sly else lv.nav.small, hero, lv) if bait == null else to / maxf(far, .01)
						if m.kind in ["clerk", "stocker"] and bait == null: m.gait = 1.6 if page > 0 else .6 # nobody has told them yet
					else:
						think(m, to, far, pl, d); dir = m.go; var u := to / maxf(far, .01)
						if m.kind != "nest" and not m.clear and m.line != tick and dir.dot(u) > .5: dir = route(m, lv.nav.big if k.r > .8 else lv.nav.small, hero, lv) # it can see you, but it would not fit
						elif not m.stare and dir.dot(u) > .85 and far > 2.4:
							if k.speed > 4 and far > 3.5 and pl.v.length() > 2: dir = (to + pl.v * clampf(far / float(k.speed), 0, .9) * .75).normalized() # cuts you off instead of trailing behind
							if far < 7 and k.mass < 3 and m.line != tick: # this side is full, take the next one
								var s := posmod(int((-to).angle() / TAU * 8), 8); var l := ring[posmod(s - 1, 8)]; var r := ring[(s + 1) % 8]
								if ring[s] > mini(l, r) + 2: note("flank"); dir = dir.rotated(.85 if r > l else -.85) if l != r else dir.rotated(.85 * m.side)
					if m.dead: continue
				for o: Mon in near(m.p, 1.2 + k.r):
					if o == m or o.y > 1.5: continue
					var v := m.p - o.p; var need: float = (k.r + o.k.r) * .95; var l := v.length_squared()
					if l < need * need:
						l = sqrt(l); if l < .01: v = Vector2(randf() - .5, randf() - .5); l = .5
						m.p += v / l * (need - l) * minf(.5, o.k.mass / (o.k.mass + k.mass))
				if m.blind > 0: dir = Vector2.from_angle(m.hue * 40 + sin(m.t * 5) * 1.4); m.cd = 1; m.gait = 1.3
				if m.pin > 0: dir = Vector2()
				if m.low > .3 and lv.wade(m.p) and m.kind != "bather": m.gait *= .7
				var sp: float = k.speed * m.pace * slow * (1 + (hard - 1) * .05) * m.gait * lame(m)
				# nothing stands still beside a live grenade if it has the wits to run
				if (m.kind in ["reaver", "skitter", "hound", "clerk", "marrow", "husk"]) and not g.bombs.is_empty() and not (m.kind == "husk" and m.mad):
					for b: Array in g.bombs: var v := m.p - Vector2(b[0].x, b[0].z); if v.length() < 3.4 and b[0].y < 1.6: dir = v.normalized(); m.gait = maxf(m.gait, 1.3); sp = k.speed * m.pace * slow * 1.4 * lame(m); note("scatter"); break
				dir = feel(m, dir, lv, i, d)
				m.jam_t += d
				if dir != Vector2() and m.jam_t > .4:
					m.jam_t = 0.0
					if m.p.distance_to(m.last) < sp * .13 and far > float(k.reach) + 1.2:
						m.jam += 1
						if m.jam >= 2: m.jam = 0; m.side_t = .7; smash(m); m.out = gap(m, lv); m.side = -m.side; m.way_t = 0; note("unstuck")
					else: m.jam = 0
					m.last = m.p
				if m.pin > 0: m.v = Vector2()
				m.v = m.v.lerp(dir * sp, 1 - exp(-d * (45.0 if m.kind == "grin" else 2.6 if m.kind == "tangle" else 13.0 if k.mass < 1 else 9.0 if k.mass < 3 else 5.0))); m.p += m.v * d
				if m.stare and (tick + i) % 20 == 0 and dir != Vector2() and lv.slide(m.p + dir * .4, minf(k.r, .95)).distance_to(m.p) < .15: m.side = -m.side # hit a wall, go round the other way
				m.t += d * sp * clampf(m.v.length() / maxf(sp, .1), 0, 1) * {gnawer = .42, skitter = .36, husk = .42, reaver = .26, spitter = .42, brute = .22, marrow = .42, matriarch = .13, clerk = .34, stocker = .3, hound = .34, lurk = .3, grin = .2, tangle = .185, moth = .3, bather = .4, porter = .25, guest = .36}.get(m.kind, .16)
				var face := to if (m.stare or m.v.length() < .3) else m.v
				m.yaw = lerp_angle(m.yaw, atan2(face.x, face.y), minf(1, d * (9 if k.mass < 5 else 3.5)))
				m.cd -= d * slow
				if alive and not calm and m.cd <= 0 and (m.sees or far < 2):
					if far < k.reach + (pl.R * .5 if prey == null else .3):
						m.state = "atk"; m.t = 0; m.struck = false
						if randf() < .4: Sfx.hit(k.cry, m.p, -7, k.pitch, .25)
					elif bait != null: pass
					elif m.crawl or m.arms > 1: pass
					elif m.kind == "stocker" and m.rest <= 0 and far > 4.5 and far < 12: m.state = "atk"; m.t = 0; m.struck = false; Sfx.hit("roar", m.p, -3, 1.3)
					elif m.kind == "reaver" and m.rest <= 0 and far > 3.6 and far < 9 and (m.mind > 2.6 or pl.aim.dot(-to / far) < .25 and m.mind > .5): note("ambush" if m.mind <= 2.6 else "leap"); m.mind = 0; m.state = "leap"; m.t = 0; m.dash = to / far * (far + .5) / .62; m.vy = 5; m.y = .01; m.struck = false; Sfx.hit("screech", m.p, -2, .8)
					elif m.kind == "brute" and m.clear and far > 4.5 and far < 14 and randf() < d * 1.3 and lv.sees(m.p, hero + to / far * .5): m.state = "charge"; m.t = -.55; m.dash = to / far; m.struck = false; Sfx.hit("roar", m.p, 0, .9)
					elif m.kind == "matriarch" and far > 6 and randf() < d * (1.1 if m.hp > m.top * .4 else 2.0): m.rest = 4.5; m.state = "brood"; m.t = 0; m.struck = false; Sfx.hit("roar", m.p, 2, .65)
			"atk":
				m.t += d * slow * (.85 if m.kind == "marrow" else 1.9 if k.mass < 1.5 else 1.35 if k.mass < 5 else 1.0)
				if far > .1 and m.t < .4: m.yaw = lerp_angle(m.yaw, atan2(to.x, to.y), d * 9)
				if m.t > .5 and not m.struck:
					m.struck = true
					var arms := maxf(.3, 1.0 - .38 * m.arms)
					if prey: maul(m, to, far)
					elif m.ally: pass
					elif m.kind == "spitter": # leads the target, and now and then lays one behind to cut off the way back
						var aim_at := hero + pl.v * clampf(far / 11, .4, 1.4) * randf_range(.7, 1.05)
						if pl.v.length() < 1 and randf() < .35: aim_at = hero + to.normalized() * 2.2
						if bait != null: aim_at = m.p + to
						note("lead"); spit(m, aim_at - m.p, (aim_at - m.p).length())
					elif m.kind == "marrow":
						var u := to.normalized().rotated(randfn(0, .04)); var side := Vector2(u.y, -u.x) * -.38 * m.size; var o := Vector3(m.p.x + side.x + u.x * .95, 1.2, m.p.y + side.y + u.y * .95); var v := (to - side - u * .95).normalized() * 6.4
						shots.append([o, Vector3(v.x, 0, v.y), "clot", k.dmg * arms, 0.0]); g.fx.flash(o, Color(1, .45, .08), 2.4, .12, 6); g.fx.spray(o, Vector3(u.x, .2, u.y), 10, 4, false, .3, .04); g.fx.puff(o, .16, Color(.35, .1, .06, .4), .6); Sfx.hit("marrow", m.p, -3)
					elif m.kind == "stocker" and bait == null and far > 4: # whatever was on the pallet
						var t := clampf(far / 12, .4, 1.1); var u := (hero + pl.v * t * .7 - m.p) / t; shots.append([Vector3(m.p.x, 2.0, m.p.y), Vector3(u.x, (6 * t * t - 1.6) / t, u.y), "box", k.dmg * .8, 0.0]); note("throw"); Sfx.hit("dash", m.p, 0, .5)
					elif bait != null and g.camp.on and far < k.reach + .7: g.camp.strike(bait, k.dmg * arms); Sfx.hit("claw", m.p, -5)
					elif bait == null and far < k.reach + pl.R + .35:
						pl.hurt(k.dmg * arms * (1 + (hard - 1) * .12), m.p)
						g.trip.struck(m, to)
						if m.kind == "husk" and pl.dash <= 0: pl.snare = .55 # hands on you
						Sfx.hit("claw" if k.mass > .7 else "bite", m.p, -2)
						if k.mass > 5: g.shake(.5); pl.push += to.normalized() * 9
					if k.mass > 5: g.fx.boom_dust(Vector3(m.p.x + to.normalized().x * k.reach * .7, 0, m.p.y + to.normalized().y * k.reach * .7)); g.shake(.3); Sfx.hit("crush", m.p, 2, .6)
				if m.t >= 1: m.state = "walk"; m.t = randf(); m.cd = k.cd * randf_range(.7, 1.3); m.rest = {reaver = 1.5, marrow = 1.3, skitter = .7, stocker = 3.0}.get(m.kind, 0.0); m.side = -m.side if randf() < .4 else m.side
			"call": # may I have your attention please
				m.t += d; m.yaw = lerp_angle(m.yaw, atan2(to.x, to.y), d * 6)
				if m.t > 1.7: page = 9.0; page_cd = 17.0; note("paged"); g.items.snd("tannoy", m.p, 2); g.items.board("tannoy", Vector3(m.p.x, 2.5, m.p.y), 2.2, 1.3); m.state = "walk"; m.t = randf()
			"mend": # one allen key, four screws, no instructions
				var c := m.job; m.t += d
				if c == null or not c in dead: m.job = null; m.state = "walk"; continue
				c.busy = .2; c.claim = tick + 30; c.t = 1 - .75 * clampf(m.t / 2.6, 0, 1); var u := c.p - m.p; if u.length() > .05: m.yaw = lerp_angle(m.yaw, atan2(u.x, u.y), d * 8)
				if int(m.t / .55) != int((m.t - d) / .55): g.items.snd("allen", c.p, -3, randf_range(.9, 1.15), .1); g.fx.sparks(Vector3(c.p.x, .6, c.p.y), Vector3.UP * .4, 4, Color(1, .8, .3), 2)
				if m.t > 2.6:
					dead.erase(c); m.job = null; m.state = "walk"; m.t = randf(); note("rebuilt"); g.items.snd("built", c.p, 0); g.items.disc("plan", c.p, 1.5, .8)
					var n := add(String(c.lib.name), c.p, false); n.hp = n.top * .6; n.tried = true; n.mask = c.mask; n.yaw = c.yaw; n.size = c.size; n.hue = c.hue; n.mad = true; n.used = true; n.k = n.k.duplicate(); n.k.cash = 1
			"leap":
				m.t += d; m.p += m.dash * d
				if far < 1.5 and not m.struck: m.struck = true; pl.hurt(k.dmg, m.p); Sfx.hit("claw", m.p)
				if m.y <= 0 and m.t > .2: m.state = "walk"; m.cd = .5
			"charge":
				m.t += d; var was := m.p
				if m.t < 0: # paws the ground and lines you up; this is the moment to move
					m.dash = m.dash.slerp(to / maxf(far, .01), minf(1, d * 5)) if m.dash.dot(to) > 0 else m.dash; m.yaw = lerp_angle(m.yaw, atan2(m.dash.x, m.dash.y), d * 8)
					if randf() < d * 14: g.fx.puff(Vector3(m.p.x, .1, m.p.y), .45, Color(.13, .11, .1, .5), .7, Vector3(-m.dash.x * 3, .8, -m.dash.y * 3))
					m.p = lv.slide(m.p, minf(k.r, .95), 2); continue
				m.yaw = atan2(m.dash.x, m.dash.y); m.p += m.dash * 11.5 * d * slow
				for o: Mon in near(m.p, 2.2): # it does not go round its friends
					if o != m and not o.dead and o.k.mass < 3 and o.y <= 0 and o.p.distance_to(m.p) < k.r + o.k.r: o.push += (o.p - m.p).normalized() * 9; o.vy = 4; o.y = .01; hurt(o, 30, Vector3(m.dash.x, .5, m.dash.y), Vector3(o.p.x, 1, o.p.y), "slam"); if o.dead: g.deeds.add("limpet")
				if far < 2 and not m.struck: m.struck = true; pl.hurt(k.dmg * 1.1, m.p); pl.push += m.dash * 16; g.shake(.7); Sfx.hit("crush", m.p, 3, .6)
				if int(m.t * 7) != int((m.t - d) * 7): g.shake(.12); Sfx.hit("thud", m.p, -2, .6)
				var wall := lv.slide(m.p, k.r).distance_to(m.p) > .02
				if wall and m.t > .12: # missed you, found the wall: helpless for a while
					m.state = "stun"; m.t = 0; note("stun"); g.shake(.5); Sfx.hit("crush", was, 4, .5); g.fx.boom_dust(Vector3(was.x + m.dash.x, 1, was.y + m.dash.y))
				elif m.t > 1.3: m.state = "walk"; m.cd = 1.2
			"stun":
				m.t += d
				if randf() < d * 9: g.fx.sparks(Vector3(m.p.x, 2.2 * m.size, m.p.y), Vector3.UP * .3, 1, Color(1, .85, .4), 2)
				if m.t > 2.2: m.state = "walk"; m.t = randf(); m.cd = .8
			"reel":
				m.t += d; m.p += Vector2(sin(m.t * 5 + m.hue * 9), cos(m.t * 4)) * .25 * d
				if randf() < d * 12: g.fx.spray(Vector3(m.p.x, (m.lib.meta.h as float) * m.size * .7, m.p.y), Vector3(0, .5, 0), 1, 2.2, k.ichor, .5, .05)
				if m.t > 3.2: m.state = "walk"; m.t = randf(); m.cd = .4; m.mad = true
			"brood":
				m.t += d * .8; m.yaw = lerp_angle(m.yaw, atan2(to.x, to.y), d * 3)
				if m.t > .5 and not m.struck:
					m.struck = true
					if randf() < .55 or mons.size() > 90:
						for q in 7: spit(m, to.rotated((q - 3) * .2), clampf(far + randfn(0, 2), 4, 16))
					else:
						for q in 9:
							var a := randf() * TAU
							add(["gnawer", "gnawer", "skitter", "husk"].pick_random(), lv.slide(m.p + Vector2(cos(a), sin(a)) * 4, .5))
				if m.t >= 1: m.state = "walk"; m.cd = 1.4
		if m.push.length_squared() > .01: m.p += m.push * d; m.push *= exp(-7 * d)
		m.p = lv.slide(m.p, minf(k.r, .95), 2)
		if not lv.bad.is_empty() and m.y <= 0 and m.push.length_squared() < 6: m.p = lv.keep_out(stood, m.p)
	mons.assign(mons.filter(func(m: Mon) -> bool: return not m.dead))
	run_shots(d, pl, lv)
	run_dead(d, lv)
## Follows the map. Looks at it a few times a second, not every frame.
func route(m: Mon, f: Nav.Field, end: Vector2, lv: Level) -> Vector2:
	m.way_t -= 1
	if m.way_t <= 0 or m.p.distance_squared_to(m.way) < .3: m.way_t = 7; m.way = lv.way(m.p, m.k.r, f, end, m.bias if m.k.r < .7 else 0.0)
	return (m.way - m.p).normalized()
## The last look before stepping: round a crate, along a wall, or out of a jam.
func feel(m: Mon, dir: Vector2, lv: Level, i: int, d: float) -> Vector2:
	if dir == Vector2(): return dir
	if m.side_t > 0: m.side_t -= d; return m.out
	if (tick + i) % 4 == 0:
		var r: float = minf(m.k.r, .85); var far := r + .9; var bend := 0.0
		if not fits(m.p, dir, far, r, lv, m.k.mass):
			var s := signf(m.bend) if m.bend != 0 else m.side
			for a: float in [.45, .9, 1.35, -.45, -.9, -1.35]: if fits(m.p, dir.rotated(a * s), far, r, lv, m.k.mass): bend = a * s; break
		m.bend = bend
	return dir.rotated(m.bend)
## Boxed in by furniture? Then the furniture goes.
func smash(m: Mon) -> void:
	for a: Array in g.props: if a[0] != "barrel" and a[1].distance_to(m.p) < m.k.r + a[4] + .35: g.prop_hurt(a, 25); Sfx.hit("claw", m.p, -8); note("smash"); return
## The roomiest way out from here, whichever way that is.
func gap(m: Mon, lv: Level) -> Vector2:
	var a0 := randf() * TAU; var best := Vector2(); var most := -1.0; var r: float = minf(m.k.r, .85)
	for i in 12:
		var u := Vector2.from_angle(a0 + i * TAU / 12); var q := m.p + u * .5; q = lv.slide(q, r)
		if m.k.mass < 5: q = g.props_push(q, minf(r, .5))
		if g.camp.on: q = g.camp.block(q, minf(r, .6))
		var l := (q - m.p).dot(u) + (.4 if fits(m.p, u, 1.6, r, lv, m.k.mass) else 0.0)
		if l > most: most = l; best = u
	return best
func fits(p: Vector2, u: Vector2, far: float, r: float, lv: Level, mass: float) -> bool:
	if not lv.lane(p, p + u * far, r * .8): return false
	if mass < 5:
		var c := Vector2i(floori(p.x / 2), floori(p.y / 2))
		for y in range(-1, 2): for x in range(-1, 2):
			var a: Variant = g.prop_hash.get(c + Vector2i(x, y))
			if a == null: continue
			var v: Vector2 = a[1] - p; var t := v.dot(u); if t > 0 and t < far + a[4] and absf(v.cross(u)) < r + a[4]: return false
	return true
## Closing time. Clerks who can see you link up shoulder to shoulder and sweep the aisle towards the tills, with you in front of them.
func line_up(hero: Vector2, alive: bool, d: float) -> void:
	beat = fposmod(beat + d * .95, 1.0); if not alive: return
	var side := [[], [], [], []]
	for m: Mon in mons:
		if m.kind != "clerk" or m.dead or m.state != "walk" or not m.clear or m.rush > 0 or m.job != null or m.y > 0 or m.ice > .5 or g.idx == 5 and not g.night and not m.mad: continue
		var v := m.p - hero; var l := v.length(); if l > 2 and l < 15: side[posmod(roundi(v.angle() / (PI / 2)), 4)].append(m)
	for s: Array in side:
		if s.size() < 3: continue
		var mid := Vector2(); var deep := 0.0; for m: Mon in s: mid += (m.p - hero).normalized(); deep += m.p.distance_to(hero) / s.size()
		var out := mid.normalized(); var along := Vector2(-out.y, out.x); s.sort_custom(func(a: Mon, b: Mon) -> bool: return a.p.dot(along) < b.p.dot(along))
		if deep < 3.6:
			note("closing"); Sfx.hit("groan", s[0].p, -1, .5); for m: Mon in s: m.rush = 1.8
			continue
		var wide := mini(6, s.size()); if s.size() >= 4: note("line")
		for i in s.size(): var m: Mon = s[i]; var row := i / wide; var here := mini(wide, s.size() - row * wide); m.slot = hero + out * (deep - .65 + row * 1.15) + along * ((i % wide) - (here - 1) * .5) * .95; m.line = tick; m.t = beat
## A dead colleague is only a colleague in pieces. Burn them or blow them apart if you want them to stay down.
func fetch(m: Mon, far: float) -> bool:
	if m.rush > 0 or m.rest > 0 or far < 3.2: m.job = null; return false
	if m.job == null:
		if (tick + m.get_instance_id()) % 12 != 0: return false
		for c in dead: if c.lib.name in ["clerk", "stocker"] and not c.used and c.age < STAY and c.tint >= 0 and c.t >= 1 and c.claim < tick and c.p.distance_to(m.p) < 7 and g.level.sees(m.p, c.p): m.job = c; break
		if m.job == null: return false
	if not m.job in dead: m.job = null; return false
	m.job.claim = tick + 30; var u := m.job.p - m.p; m.go = u.normalized(); m.gait = 1.2
	if u.length() < .95: m.state = "mend"; m.t = 0
	return true
func note(k: String) -> void: stats[k] = stats.get(k, 0) + 1
## Tactics. Every kind has its own idea of how to kill you. Sets m.go, m.gait and m.stare.
func think(m: Mon, to: Vector2, far: float, pl: Player, d: float) -> void:
	var u := to / maxf(far, .01); var round_ := Vector2(-u.y, u.x) * m.side; var watched := pl.aim.dot(-u) # 1: you are looking straight at it
	m.go = u
	match m.kind:
		"gnawer": # cowards alone, a tide together: they circle out of reach until there are enough, then all come at once
			if m.rush > 0: m.gait = 1.15; m.go = u.rotated(sin(m.hue * 40 + tick * .05 * m.pace) * .35)
			elif far < 3.0: m.rush = 1.0
			elif far < 9.0:
				pack += 1; m.mind += d; m.stare = true; m.gait = .85; m.go = (round_ + u * clampf((far - 6.2) * .6, -1, 1)).normalized()
				if pack_was >= 7 or m.mind > 2.4:
					note("pack rush"); Sfx.hit("squeal", m.p, -1, .75, .5); pack_was = 0
					for o: Mon in near(m.p, 9): if o.kind == "gnawer": o.rush = 3.5; o.mind = randf_range(-.6, .3)
		"husk": # walks, grabs, holds you still for the others; runs when it has nothing left to lose
			if not m.mad and m.hp < m.top * .55: m.mad = true; note("berserk"); Sfx.hit("groan", m.p, 0, 1.5)
			if m.mad: m.gait = 2.05
			elif far > 3: m.go = u.rotated(sin(m.hue * 31) * .45)
		"skitter": # never where you are pointing: sidesteps the muzzle and works its way behind you
			if m.rest > 0: m.go = (round_ - u * .5).normalized(); m.stare = true; m.gait = 1.2
			elif m.mind > 0: m.mind -= d; m.go = round_; m.stare = true; m.gait = 2.1 if m.mind > .55 else 1.0
			elif watched > .93 and far > 2.2 and far < 12: note("dodge"); m.mind = .9; m.side = -signf(pl.aim.cross(-u)) if absf(pl.aim.cross(-u)) > .02 else m.side
			elif far > 2.4 and watched > -.1: m.side = -signf(pl.aim.cross(-u)) if absf(watched) < .97 else m.side; round_ = Vector2(-u.y, u.x) * m.side; m.go = (round_ + u * clampf((far - 4) * .35, -.2, 1)).normalized(); m.gait = 1.2
			else: m.gait = 1.25
		"reaver": # stalks the edge of the light, waits for your back, hits once and is gone again
			if m.rest > 0: m.go = (-u + round_ * .5).normalized(); m.stare = true; m.gait = 1.15
			elif far > 9.5: m.gait = 1.1
			elif far > 3: m.mind += d; m.stare = true; m.gait = .8; m.go = (round_ + u * clampf((far - 6.8) * .6, -1, 1)).normalized()
		"marrow": # keeps its distance, backs away if you come close, moves after every shot
			m.stare = true
			if far < 4.0: m.go = (-u + round_ * .35).normalized(); m.gait = 1.45
			elif m.rest > 0: m.go = round_; m.gait = 1.3
			elif far < 5.8: m.go = Vector2()
			else: m.stare = false
		"spitter": # stands back and shells where you are going; when it is dying it brings the last one in person
			if m.hp < m.top * .4: m.mad = true
			if m.mad:
				m.gait = 2.5; m.cd = 1
				if far < 1.7: note("suicide"); pl.hurt(14, m.p); hurt(m, m.hp + 1, Vector3(u.x, .3, u.y), Vector3(m.p.x, 1, m.p.y), "blast")
			elif far < 5: m.go = -u; m.stare = true
			elif far < k_hold(m): m.go = round_ * .6; m.stare = true
		"clerk": # shop staff to the end: they call it in, close the aisle in a line, and put each other back together
			if m.rush > 0: m.gait = 1.45
			elif m.line == tick and (m.slot.distance_to(m.p) < .5 or g.level.lane(m.p, m.slot, .3)): var v := m.slot - m.p; m.stare = true; m.gait = clampf(v.length() * 1.15, 0, 1.3); m.go = v.normalized()
			elif page_cd <= 0 and far > 4.5 and mons.size() > 2: page_cd = 4.0; m.state = "call"; m.t = 0; note("call"); g.items.snd("allen", m.p, -4, .6)
			elif far > 3: m.go = u.rotated(sin(m.hue * 31) * .35)
		"stocker": m.stare = far < 11 and far > 5 and m.rest <= 0; m.gait = .7 if m.stare else 1.0
		"hound": # stare it down and it hesitates; turn your back and it does not
			if m.rush > 0 or far < 2.6: m.gait = 1.25
			elif watched > .8 and far < 8 and m.mind < 2.2: m.mind += d; m.stare = true; m.gait = .5; m.go = (round_ - u * clampf((6 - far) * .5, -.4, 1)).normalized(); note("stared down")
			elif far < 8: m.rush = 2.0; m.mind = 0; note("pounce"); Sfx.hit("screech", m.p, -3, 1.6)
		"grin": # cannot move while you look at it. Never look away
			m.stare = true
			if watched > .86 and far < 15: m.go = Vector2(); m.gait = 0; m.cd = maxf(m.cd, .25); note("held by the eyes"); g.deeds.add("clock", d)
		"brute": m.gait = 1.0 if far > 5 else 1.25
		"tangle", "moth", "bather", "porter", "guest": g.trip.think(m, to, far, pl, d)
		"matriarch": # hides behind her children while there are any, then comes herself
			if m.hp < m.top * .35: m.gait = 1.5
			elif m.rest > 0 and mons.size() > 6 and far < 10: m.go = (-u + round_ * .8).normalized(); m.stare = true
## What a thing does when it is not hunting: a direction to stroll in, or null when it has you.
func drift(m: Mon, far: float, hero: Vector2, d: float) -> Variant:
	if m.deep:
		var pl: Player = g.player; var u := (m.p - hero) / maxf(far, .1); var lit: bool = pl.lit and m.sees and far < 9 and u.dot(pl.aim) > .93
		m.stir = clampf(m.stir + d * (1.1 if lit else -.4), 0, 1)
		if m.hp < m.top or far < 1.15 or m.stir >= 1 or g.noise > 0 and far < 15 or far < 6 and pl.v.length() > 3.1:
			for o: Mon in near(m.p, 5): o.nap = 0; o.deep = false; o.stir = 0
			m.nap = 0; note("woke"); g.items.snd("creak", m.p, 0, 1.6); Sfx.hit("screech", m.p, -5, .8); if m.lookout: g.made.fetched(m)
			return null
		return Vector2()
	if m.nap > 0:
		if m.hp < m.top or m.sees and far < m.nap or g.noise > 0 and far < m.nap * 1.3 and g.level.nav.small.dist.size() > 0 and g.level.nav.small.dist[Nav.cell(m.p)] < Nav.FAR:
			for o: Mon in near(m.p, 5): o.nap = 0; o.mad = o.mad or o.kind in ["clerk", "stocker"]
			m.nap = 0; note("woke"); if m.lookout: g.made.fetched(m)
			return null
	elif m.kind == "lurk": # blind. It comes to where the noise was
		if g.noise > 0 and far < 22:
			if m.rush <= 0: note("heard"); g.items.snd("lurk", m.p, -4, randf_range(.9, 1.1), .6)
			m.rush = 3.0; m.heard = hero
		if far < 2.2 or m.rush > 0 and m.heard.distance_to(hero) < 5: return null
	elif g.idx != 5 or g.night or m.mad: return null
	m.gait = .33; m.mind -= d
	if m.mind <= 0 or m.p.distance_to(m.heard) < 1: m.mind = randf_range(3, 8); var a := randf() * TAU; m.heard = g.level.slide(m.p + Vector2(cos(a), sin(a)) * randf_range(3, 9), 1.0); m.mind = m.mind if g.level.sees(m.p, m.heard) else .3
	if m.kind != "lurk" and far < 4: m.stare = true; return Vector2() # may it help you?
	return (m.heard - m.p).normalized() if m.mind < 5 else Vector2()
func k_hold(m: Mon) -> float: return m.k.reach * .8
## The marine tears one apart with his hands.
func glory(m: Mon, how: int, dir: Vector3) -> void:
	if m.kind == "brute": g.deeds.add("bell")
	var top: Array = m.lib.limbs.filter(func(l: Array) -> bool: return String(l[2]).begins_with("head") and (int(l[0]) & m.mask) == 0)
	if how == 1 and top.size() > 0: # uppercut: the head goes through the ceiling
		sever(m, top[0], Vector3(dir.x * 1.5, 11, dir.z * 1.5)); kill(m, 1, dir * .3, "beam"); g.fx.spray(Vector3(m.p.x, 1.5, m.p.y), Vector3(0, 1.4, 0), 60, 6, m.k.ichor, .35, .08)
	else: kill(m, m.top * 2, Vector3(dir.x, .6 if how == 0 else .1, dir.z), "glory")
	g.fx.splat(m.p.x, m.p.y, 1.7 * sqrt(m.k.r / .4), m.k.ichor, .9)
func spit(m: Mon, to: Vector2, far: float) -> void:
	var u := to.normalized(); var t := clampf(far / 11, .4, 1.4); var h := 1.35 * m.size if m.kind == "spitter" else 3.0
	shots.append([Vector3(m.p.x + u.x * .9 * m.k.r, h, m.p.y + u.y * .9 * m.k.r), Vector3(u.x * far / t, (6 * t * t - h) / t, u.y * far / t), "acid", m.k.dmg if m.kind == "spitter" else 14.0, 0.0]); Sfx.hit("spit", m.p, 0, .8)
func run_shots(d: float, pl: Player, lv: Level) -> void:
	var keep := []
	for s: Array in shots:
		var v: Vector3 = s[1]; var p: Vector3 = s[0]; var acid: bool = s[2] == "acid"
		if acid or s[2] == "box": v.y -= 12 * d
		p += v * d; s[0] = p; s[1] = v; s[4] += d
		if acid: g.fx.spawn(g.fx.glow, p, Vector3(randfn(0, .3), 0, randfn(0, .3)), .2, .28, Color(.55, .9, .08), 2, 0, 0, 0, -.6, 1.2)
		elif s[2] == "box": crate(s, p, d)
		else:
			g.fx.spawn(g.fx.glow, p, Vector3(), .3 + .05 * sin(s[4] * 30), .05, Color(1, .42, .06), 2, 0, 0, 0, 0, 1.5); g.fx.spawn(g.fx.mix, p + Vector3(sin(s[4] * 22), cos(s[4] * 22), 0) * .06, v, .13, .05, Color(.42, .1, .05)); g.fx.spawn(g.fx.mix, p - Vector3(sin(s[4] * 22), cos(s[4] * 22), 0) * .09, v, .06, .05, Color(.75, .62, .42))
			if randf() < d * 30: g.fx.spawn(g.fx.mix, p, Vector3(randfn(0, .4), .3, randfn(0, .4)), .035, .5, Color(.25, .01, .005), 0, .03, 9)
		if acid: g.fx.spawn(g.fx.mix, p, v * .2, .1, .3, Color(.45, .55, .04), 0, .02, 8)
		var hit: bool = pl.hp > 0 and Vector2(p.x, p.z).distance_to(pl.p) < pl.R + .3 and p.y < 2
		if s.size() > 5 and s[2] != "box":
			if s[5]: hit = false
			for o: Mon in near(Vector2(p.x, p.z), 2.2):
				if not hit and not o.dead and o.ally != s[5] and p.y < 2.4 and o.p.distance_to(Vector2(p.x, p.z)) < float(o.k.r) + .3:
					harm(o, s[3] * 3.0, Vector2(p.x - v.x, p.z - v.z))
					hit = true
					s[3] = 0
		if g.chase.on: hit = pl.hp > 0 and p.distance_to(Vector3(pl.p.x, g.chase.at.y + g.chase.deck + 1.1, pl.p.y)) < 1.1
		if hit and s[3] > 0: pl.hurt(s[3], Vector2(p.x - v.x, p.z - v.z))
		if hit or lv.stops(p.x, p.z) or p.y < .05 or s[4] > 4:
			if g.camp.on: g.camp.strike(Vector2(p.x, p.z), s[3] * .6)
			if s[2] == "box":
				(s[5] as Node3D).queue_free(); g.items.snd("ruin", Vector2(p.x, p.z), -4, 1.3); g.fx.boom_dust(Vector3(p.x, 0, p.z)); for q in 12: g.fx.throw_bit(g.fx.meat, p, Vector3(randfn(0, 3), randf_range(1, 5), randfn(0, 3)), randf_range(.05, .14), Color(.5, .34, .17), 0)
				continue
			if g.chase.on: g.fx.spray(p, Vector3.UP * .5, 16, 4, acid, .5, .06); Sfx.hit("acid_hit", Vector2(p.x, p.z), -3); continue
			if acid and s.size() > 5: g.fx.splat(p.x, p.z, 1.0, true, .7); g.fx.spray(Vector3(p.x, .2, p.z), Vector3.UP, 16, 3.5, true)
			elif acid: puddles.append([Vector2(p.x, p.z), 1.3, 3.5]); Sfx.hit("acid_hit", Vector2(p.x, p.z), -3); g.fx.splat(p.x, p.z, 1.0, true, .7); g.fx.spray(Vector3(p.x, .2, p.z), Vector3.UP, 16, 3.5, true)
			else: g.fx.chunks(p, -v.normalized() * .4 + Vector3.UP * .3, 7, 4, false, .05); g.fx.spray(p, -v.normalized() * .4, 14, 4, false, .5, .05); g.fx.flash(p, Color(1, .4, .06), 2, .12, 5); g.fx.splat(p.x, p.z, .6, false, .7); Sfx.hit("squelch", Vector2(p.x, p.z), -4)
		else: keep.append(s)
	shots = keep
	keep = []
	for u: Array in puddles:
		u[2] -= d
		if randf() < d * 9: g.fx.puff(Vector3(u[0].x + randfn(0, .5), .1, u[0].y + randfn(0, .5)), .3, Color(.4, .5, .08, .35), .8)
		if pl.hp > 0 and pl.p.distance_to(u[0]) < u[1]: pl.hurt(13 * d, u[0], true)
		if u[2] > 0: keep.append(u)
	puddles = keep
func crate(s: Array, p: Vector3, d: float) -> void:
	if s.size() < 6: var n := Yard.make("flatpack"); add_child(n); s.append(n)
	s[5].position = p - Vector3(0, .5, 0); s[5].rotation += Vector3(4, 2.5, 0) * d
func clear() -> void:
	for s: Array in shots:
		if s[2] == "box": s[5].queue_free()
	for m in mons: unmark(m)
	mons.clear(); dead.clear(); shots.clear(); puddles.clear(); if g.ui: g.ui.hits.clear()
func run_dead(d: float, lv: Level) -> void:
	for c in dead:
		if c.age < STAY or c.busy <= 0 and c.claim < tick: c.age += d # not while a colleague is on it
		if c.busy > 0: c.busy -= d; continue
		if c.t < 1: c.t = minf(1, c.t + d / c.len)
		if c.v.length_squared() > .05:
			c.p = lv.slide(c.p + c.v * d, minf(c.r, .9)); c.v *= exp(-3.6 * d)
			if c.t > .5 and c.p.distance_to(c.trail) > .16: c.trail = c.p; g.fx.splat(c.p.x, c.p.y, .3 * c.r / .4, c.ichor, .32)
		elif c.pool > 0 and c.t >= 1:
			c.pool -= d
			if randf() < d * 7 and c.tint <= 0: g.fx.splat(c.p.x + randfn(0, .16), c.p.y + randfn(0, .16), c.r * (2.3 - c.pool * .5) * randf_range(.6, 1), c.ichor, .14)
	if dead.any(func(c: Corpse) -> bool: return c.age >= STAY + GOES): dead.assign(dead.filter(func(c: Corpse) -> bool: return c.age < STAY + GOES))
	while dead.size() > 260: dead.pop_front()
## how: bullet, blast, fire, ice, beam
func hurt(m: Mon, dmg: float, dir: Vector3, pos: Vector3, how := "bullet") -> void:
	if m.dead or m.state == "rise" and m.t < .3: return
	var k := m.k; var fx: Fx = g.fx
	if m.ally and not fair: # he cannot hurt his own
		m.burn = 0
		m.ice = 0
		return
	if m.ice >= 1: dmg *= 2.2
	if m.state == "stun": dmg *= 1.6
	if m.state == "held" and how != "glory": return
	if m.off: return
	if m.sunk() and how not in ["blast", "slam"]: return # under the water
	if not g.items.sewn.is_empty():
		g.items.share(m, dmg, how)
		if m.dead: return
	if m.kind == "part": g.bosses.hand = m.b.of; hurt(m.b.boss, dmg, dir, pos, how); g.bosses.hand = ""; return
	if m.never: # it feels it, and that is all
		m.hp = m.top
		m.nap = 0
		if how not in ["fire", "ice"]:
			m.flash = .6
			fx.sparks(pos, -dir + Vector3.UP * .3, 4)
			Sfx.hit("hit_metal", m.p, -9, .8)
			if k.mass < 90 and m.kind != "nest": m.push += Vector2(dir.x, dir.z) * minf(4, dmg * .04 / k.mass)
		if stats.get("never", 0) == 0:
			note("never")
			g.ui.say("It cannot be killed", 1.8)
		return
	if not m.b.is_empty():
		dmg = g.bosses.wound(m, dmg, dir, how) if m.kind != "firstborn" else g.chase.wound(m, dmg, dir, how)
		if dmg <= 0 or m.dead: return
	m.hp -= dmg
	if tally: g.ui.hits.struck(m, dmg, how)
	if m.kind in ["clerk", "stocker"] and not m.mad: for o: Mon in near(m.p, 5): if o.kind in ["clerk", "stocker"]: o.mad = true # an unhappy customer
	if m.kind == "lurk": m.heard = g.player.p; m.rush = 3.0
	if how == "ice":
		m.ice = minf(1, m.ice + dmg / m.top * 1.5 + .05 / k.mass)
		if m.ice >= 1 and k.mass < 5: m.power = 0
		elif k.mass >= 5: m.ice = minf(m.ice, .8)
	if m.state in ["call", "mend"]: note("interrupted"); m.state = "walk"; m.t = randf(); m.job = null; m.rest = 2.5
	if how != "fire" and how != "ice":
		m.flash = 1
		if k.mass < 90: m.push += Vector2(dir.x, dir.z) * minf(9, dmg * .085 / k.mass)
		var amount := clampi(int(dmg * .22), 3, 16)
		if how != "blast" and m.ice < 1:
			fx.spray(pos, dir * .8, amount, 5.5, k.ichor, .34, .045 + minf(.03, dmg * .0006)); fx.mist(pos, dir, .28 + minf(.3, dmg * .003), k.ichor)
			Sfx.hit("hit_flesh", m.p, -5)
			if randf() < .22: fx.chunks(pos, dir, 1, 4, k.ichor, .05)
	if m.hp <= 0: kill(m, dmg, dir, how); return
	if m.hp < m.top * .34 and not m.tried and m.kind not in ["gnawer", "nest", "matriarch", "man"] and not m.ally and m.ice < 1 and m.b.is_empty() and not m.crawl and m.blind <= 0 and not g.chase.on:
		m.tried = true
		if (k.mass > 5 or randf() < .5) and m.state in ["walk", "atk", "charge", "stun"] and m.y <= 0: m.state = "reel"; m.t = 0; m.burn = 0; note("reel"); g.items.snd("reel", m.p, -8, 1, .1)
	if how in ["bullet", "beam", "blast", "slam", "fist"] and m.kind not in ["nest", "man"] and m.b.is_empty() and m.ice < 1 and dmg > .5: tear(m, dmg, dir, pos, how)
## Limbs come off while it is still coming at you, and it has to make do with what is left.
const TOUGH := {head = .5, tail = .4, a = .3, f = .22, t = .32, s = .24, u = .15, l = .12}
const LEGS := {gnawer = 4, hound = 4, skitter = 8}
func lame(m: Mon) -> float: return (.36 if m.k.mass < 5 else .42) if m.crawl else 1.0 - .8 * m.legs / LEGS[m.kind] if LEGS.has(m.kind) else 1.0
func tear(m: Mon, dmg: float, dir: Vector3, pos: Vector3, how: String) -> void:
	if fx_gore() == 0 or m.lib.limbs.is_empty(): return
	var side := signf(pos.x * dir.z - pos.z * dir.x - m.p.x * dir.z + m.p.y * dir.x); var pick: Array = []; var most := 0.0
	for l: Array in m.lib.limbs:
		var n: String = l[2]; if n == "jaw" or int(l[0]) & m.mask: continue
		var w: float = randf() * ({head = .55, tail = .5 if m.kind == "spitter" else .2}.get(n, .7 if n[0] in "ts" else 1.0) as float) * (1.0 if side == 0 or n in ["head", "tail"] else 1.15) + m.loss.get(n, 0.0) / m.top * 4 # what is half off already goes first
		if w > most: most = w; pick = l
	if pick.is_empty(): return
	var n: String = pick[2]; m.loss[n] = m.loss.get(n, 0.0) + dmg * (.55 if how in ["blast", "slam"] else 1.0)
	if m.loss[n] < m.top * TOUGH.get(n if n in ["head", "tail"] else n[0], .3) * (1.4 if fx_gore() == 1 else 1.0): return
	sever(m, pick, dir * 4 + Vector3(0, 3, 0)); maim(m, n, dir)
func fx_gore() -> int: return g.fx.gore
func maim(m: Mon, n: String, dir: Vector3) -> void:
	if g.trip.maim(m, n, dir): return
	if g.chase.on and m.road.get("act", "") in ["cling", "jump"] and n != "head" and m.arms + m.legs > 1: m.road.act = "run"; m.y = 0
	note("lost " + ("head" if n == "head" else "tail" if n == "tail" else "arm" if n[0] in "af" else "leg"))
	if n == "head":
		if m.kind in ["husk", "clerk", "marrow"] and randf() < .55: m.blind = randf_range(1.6, 3.4); m.hp = minf(m.hp, m.top * .25); note("headless")
		else: kill(m, 1, dir, "beam")
	elif n == "tail":
		if m.kind == "spitter": # the sac goes, over everybody
			note("sac"); m.mad = true; puddles.append([m.p, 1.7, 4.0]); g.fx.splat(m.p.x, m.p.y, 2.0, true, .8); g.fx.spray(Vector3(m.p.x, 1, m.p.y), Vector3.UP, 50, 6, true, .9, .07); Sfx.hit("squelch_big", m.p, 2)
			for o: Mon in near(m.p, 2.8): if o != m and not o.dead and o.kind != "part": hurt(o, 45, Vector3(o.p.x - m.p.x, .3, o.p.y - m.p.y).normalized(), Vector3(o.p.x, 1, o.p.y), "fire"); o.burn = maxf(o.burn, .6)
	elif n[0] in "tsul":
		m.legs += 1
		if not LEGS.has(m.kind) and m.kind != "grin" and not m.crawl:
			m.crawl = true; m.stare = false; note("crawls"); Sfx.hit(m.k.cry, m.p, -2, (m.k.pitch as float) * 1.2)
			if m.k.mass < 5: m.k = m.k.duplicate(); m.k.reach = minf(m.k.reach, 1.25) if m.kind != "marrow" and m.kind != "spitter" else m.k.reach
			if m.state in ["charge", "leap"]: m.state = "stun" if m.kind == "brute" else "walk"; m.t = 0
	else:
		m.arms += 1
		if m.kind == "marrow" and n in ["aR", "fR"]: m.k = m.k.duplicate(); m.k.reach = 1.3; m.k.cd = 1.0; m.kind = "husk"; m.mad = true; note("disarmed") # that was his gun. Now he is only angry
func sever(m: Mon, l: Array, vel: Vector3) -> void:
	var x := xf(m); m.mask |= int(l[0])
	g.fx.throw_limb(m.lib, l, x, m.size, vel + Vector3(randfn(0, 1.5), randf_range(.5, 2.5), randfn(0, 1.5)), 1.0 if m.ice >= 1 else (-.9 if m.burn > 0 and m.hp <= 0 else 0.0), m.k.ichor)
	if m.ice < 1: g.fx.spray(x * (l[1] as Vector3), vel.normalized() * .5 + Vector3(0, .5, 0), 14, 5, m.k.ichor, .4, .06)
	Sfx.hit("squelch", m.p, -3)
func kill(m: Mon, dmg: float, dir: Vector3, how: String) -> void:
	if m.dead or m.never: return
	m.dead = true
	var k := m.k; var fx: Fx = g.fx; var mid := Vector3(m.p.x, m.y + (m.lib.meta.h as float) * m.size * .5, m.p.y)
	unmark(m)
	if not m.ally:
		g.killed(m, how)
		g.trip.pay_back(m)
	if m.kind == "man": # his body is drawn where the rest of him was
		Sfx.hit("die", m.p, 0)
		fx.spray(mid, dir * .7, 30, 5, false, .5, .06)
		fx.splat(m.p.x, m.p.y, 1.4, false, .9)
		return
	if m.kind == "spitter" and how != "ice":
		puddles.append([m.p, 1.9, 4.0]); fx.splat(m.p.x, m.p.y, 2.2, true, .8); Sfx.hit("squelch_big", m.p)
		for o: Mon in near(m.p, 2.6): if o != m and not o.dead and o.kind != "part": hurt(o, 40, Vector3(o.p.x - m.p.x, .3, o.p.y - m.p.y).normalized(), Vector3(o.p.x, 1, o.p.y), "blast")
	var frozen := m.ice >= 1
	var gib: bool = frozen or m.kind == "spitter" or m.kind == "nest" or (how in ["blast", "fist", "glory"] and k.mass < 50) or (how in ["bullet", "beam"] and dmg > m.top * .62 and k.mass < 5)
	Sfx.hit("shatter" if frozen else ("squelch" if k.mass < 3 else "squelch_big"), m.p, 0); if randf() < .5: Sfx.hit("die" if k.mass < 5 else k.cry, m.p, -4, k.pitch)
	if gib:
		var f := 5.0 if how != "blast" else 7.5
		for l: Array in m.lib.limbs:
			if int(l[0]) & m.mask: continue
			if randf() < [.12, .45, .8][fx.gore]: sever(m, l, dir * f + Vector3(0, 2, 0))
		if k.mass >= 5: Sfx.hit("squelch_big", m.p, 3); g.shake(.4)
		fx.chunks(mid, dir * .8, k.meat, f, k.ichor, .07 + .05 * minf(k.mass, 5) * .5, frozen)
		if not frozen:
			fx.spray(mid, dir * .5, 34 + mini(60, int(k.mass * 10)), 6.5, k.ichor, .75, .07); fx.mist(mid, dir * .5, .8 + .2 * minf(k.mass, 6), k.ichor)
			fx.splat(m.p.x, m.p.y, 1.05 * sqrt(k.r / .35), k.ichor, .8); fx.splat(m.p.x + dir.x * .9, m.p.y + dir.z * .9, .8 * sqrt(k.r / .35), k.ichor, .6)
		return
	var c := Corpse.new()
	if how != "fire":
		for q in (1 + randi() % 2):
			var l: Array = m.lib.limbs.pick_random()
			if randf() < [.0, .35, .75][fx.gore] and (int(l[0]) & m.mask) == 0 and l[2] != "jaw": sever(m, l, dir * 4.5 + Vector3(0, 2.5, 0))
		fx.spray(mid, dir * .7, 22, 5, k.ichor, .5, .06)
	else: c.tint = -1
	c.lib = m.lib; c.p = m.p; c.yaw = m.yaw if randf() < .7 or m.kind == "matriarch" else m.yaw + randfn(0, .9); c.size = m.size; c.mask = m.mask; c.hue = m.hue; c.meat = k.meat; c.ichor = k.ichor; c.pool = 3.0; c.r = k.r; c.trail = m.p; c.used = m.used
	if m.crawl or m.tilt > .3: c.t = .75
	c.v = Vector2(dir.x, dir.z) * minf(8, 2.5 + dmg * .05) / sqrt(k.mass); c.len = .55 if k.mass < 5 else 1.5
	dead.append(c)
func blast(p: Vector2, r: float, dmg: float, own := true, look := true) -> void:
	g.shake(clampf(1.1 - p.distance_to(g.player.p) * .05, .1, .9))
	if look: g.fx.boom(Vector3(p.x, .2, p.y), r); Sfx.hit("boom", p, 1)
	for m: Mon in near(p, r + 2.4):
		if m.kind == "part": continue
		var d: float = m.p.distance_to(p) - m.k.r
		if not m.dead and d < r and g.level.sees(p, m.p):
			var v := (m.p - p).normalized(); if v == Vector2(): v = Vector2.RIGHT
			hurt(m, dmg * (1 - .6 * maxf(0, d) / r), Vector3(v.x, .5, v.y), Vector3(m.p.x, 1, m.p.y), "blast")
	for c: Corpse in dead.duplicate():
		if c.p.distance_to(p) < r * .75 and not Bosses.WHO.has(c.lib.name):
			dead.erase(c); var v := (c.p - p).normalized(); g.fx.chunks(Vector3(c.p.x, .3, c.p.y), Vector3(v.x, .6, v.y), c.meat, 6, c.ichor, .08); g.fx.spray(Vector3(c.p.x, .3, c.p.y), Vector3(v.x, .6, v.y) * .6, 24, 6, c.ichor, .6, .06)
			for l: Array in c.lib.limbs: if (int(l[0]) & c.mask) == 0 and randf() < .5: g.fx.throw_limb(c.lib, l, Transform3D(Basis(Vector3.UP, c.yaw) * Basis.from_scale(Vector3.ONE * c.size), Vector3(c.p.x, .2, c.p.y)), c.size, Vector3(v.x * 5, randf_range(3, 7), v.y * 5), c.tint, c.ichor)
	if own and g.player.p.distance_to(p) < r * .7: g.player.hurt(dmg * .12, p)
	g.props_blast(p, r)
func render(lib: Lib, cam: Vector3) -> void:
	for m in mons:
		if g.made.on and g.made.stack.open < 40 and m.p.distance_to(g.made.stack.way.get("o", m.p)) > g.made.stack.open and m.via.is_empty() and m.low < 1: continue
		if m.kind == "part" or m.state == "man" or absf(m.p.x - cam.x) + absf(m.p.y - cam.z) > (90.0 if g.chase.on else g.sight() if g.seen() == 0 else 38.0): continue
		var f := 0.0
		match m.state:
			"unfold": f = Lib.frame("two", m.t)
			"walk", "rise": f = Lib.frame("two", fposmod(m.t, 1.0)) if m.kind == "guest" and m.mad and m.state == "walk" else Lib.frame("walk", m.t) if m.kind != "nest" else Lib.frame("idle", m.t)
			"atk", "brood": f = Lib.frame("atk", m.t)
			"leap": f = Lib.frame("atk", .3)
			"call": f = Lib.frame("atk", .3 + .04 * sin(m.t * 9))
			"mend": f = Lib.frame("atk", .42 + .16 * sin(m.t * 11.4))
			"charge": f = Lib.frame("walk", m.t * 2.2) if m.t >= 0 else Lib.frame("atk", .18 + .1 * sin(m.t * 24))
			"reel", "stun": f = Lib.frame("idle", m.t * 1.6)
			"boss": f = m.b.f
			"run": f = m.road.get("f", 0.0)
			"held": f = Lib.frame("idle", .1)
		lib.put(m.lib, m.p.distance_to(Vector2(cam.x, cam.z)) < lib.hi_range, xf(m), f, m.mask, m.flash * .5 + (.2 + .2 * sin(m.t * 15) if m.state == "reel" else 0.0), m.ice if m.ice > 0 else (-.5 if m.burn > 0 else 0.0), clampf(1 - m.hp / m.top, 0, 1) * .75, m.hue)
	for c in dead:
		if absf(c.p.x - cam.x) + absf(c.p.y - cam.z) > (g.sight() if g.seen() == 0 else 38.0): continue
		lib.put(c.lib, c.p.distance_to(Vector2(cam.x, cam.z)) < lib.hi_range * .6, Transform3D(Basis(Vector3.UP, c.yaw) * Basis.from_scale(Vector3.ONE * c.size), Vector3(c.p.x, 0.0 if g.level == null else -g.level.low(c.p) if not g.level.pool(c.p) else maxf(-Rooms.DEEP, lerpf(-Rooms.DEEP, -.3, g.level.full)), c.p.y)), Lib.frame("die", c.t), c.mask, 0, c.tint, .85, c.hue, clampf((c.age - STAY) / GOES, 0, 1), c.t >= 1)
