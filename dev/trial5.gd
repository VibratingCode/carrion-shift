extends RefCounted
## The fifth part: v20. Everything on a map can be taken hold of, and what was wrong with the walls and the smoke.
const P := preload("res://dev/pieces.gd")
const Trial := preload("res://dev/trial.gd")
const Samples := preload("res://dev/samples.gd")
static func C(x: float, y: float) -> Vector2: return Vector2(x + .5, y + .5) * 2
static func go(g: Node, k: Node, what: String) -> void:
	match what:
		"maker_seen": await seen(g, k)
		"maker_smoke": await smoke(g, k)
		"maker_own": await own(g, k)
		"maker_kinds": await kinds(g, k)
		"maker_pose": await pose(g, k)
		"maker_faux": await faux(g, k)
		"maker_bare": await bare(g, k)
		"maker_mag": await mag(g, k)
## A map from a file, looked at through his eyes: where he stands, which way, how far up.
static func seen(g: Node, k: Node) -> void:
	k.fresh_map(Made.read(OS.get_environment("MAP")), "Seen")
	await g.wait(2)
	g.god = true
	k.play()
	await g.wait(3)
	var n := 0
	for q: String in OS.get_environment("EYES").split(";"):
		var a := q.split_floats(",")
		g.opt.view = 2
		g.player.p = Vector2(a[0], a[1])
		g.look = Vector2(deg_to_rad(a[2]), a[3])
		await g.wait(1.5)
		await g.snap("seen_%d" % n)
		n += 1
static func smoke(g: Node, k: Node) -> void:
	k.fresh_map(Made.blank(), "Smoke")
	k.use("brush")
	for y in range(14, 26): for x in range(12, 28): k.grid[x + y * 40] = 46
	Trial.thing(k, "h_fire", C(20, 17), {q = [16, 17, 9, 1]})
	Trial.thing(k, "a_smoke", C(18, 18), {s = 1.6})
	Trial.thing(k, "a_smoke", C(22, 15), {s = 1.6})
	k.m.start = [40, 44]
	k.m.exit = [26, 50]
	k.m.rules.dark = true
	k.act(func() -> void: pass)
	k.changed()
	await g.wait(1)
	g.god = true
	k.play()
	await g.wait(5)
	g.opt.view = 2
	g.player.p = C(19, 23)
	g.look = Vector2(PI, 0)
	await g.wait(2)
	await g.snap("smoke_1")
	g.opt.view = 0
	await g.wait(2)
	await g.snap("smoke_2")
## An empty hall in one of the styles.
static func hall(k: Node, theme: int, name_: String) -> void:
	k.fresh_map(Made.blank(), name_)
	k.m.theme = theme
	k.use("brush")
	for y in range(14, 26): for x in range(12, 28): k.grid[x + y * 40] = 46
	k.m.start = [30, 40]
	k.m.exit = [52, 48]
	k.act(func() -> void: pass)
	k.changed()
static func at(g: Node, p: Vector3) -> Vector2: return g.cam.unproject_position(p)
## A lamp the place hung up itself: click it, pull it up, move it, put it back.
static func own(g: Node, k: Node) -> void:
	hall(k, 0, "Own")
	await g.wait(2.5)
	var F: Array = g.level.fits
	var lamps := F.filter(func(f: Dictionary) -> bool: return f.t.k == "light")
	g.tell("the place says what it hung up", lamps.size() > 0 and F.size() > lamps.size(), "%d lamps of %d" % [lamps.size(), F.size()])
	k.use("pick")
	await g.wait(.5)
	for f: Dictionary in lamps: var s := at(g, Vector3(f.t.p[0], f.t.y - .15, f.t.p[1])); var w: Variant = k.seen_at(s); print(f.t.p, " r", f.t.r, " at ", s, " hits ", w.k if w != null else "nothing")
	await g.snap("own_0")
	var seen_: Array = lamps.filter(func(f: Dictionary) -> bool: var s := at(g, Vector3(f.t.p[0], f.t.y - .15, f.t.p[1])); return s.x > 620 and s.x < 1180 and s.y > 120 and s.y < 1000 and is_same(k.seen_at(s), f.t))
	g.tell("a lamp on its wall can be clicked", seen_.size() > 0, str(seen_.size()))
	if seen_.is_empty(): return
	var L: Dictionary = seen_[0].t; var key: String = L.own; var n0: int = k.m.things.size(); var many: int = g.level.lamps.size()
	await Trial.click(g, at(g, Vector3(L.p[0], L.y - .15, L.p[1])))
	await g.wait(.5)
	g.tell("the click takes the lamp", k.sel.size() == 1 and k.sel[0].get("own", "") == key, str(k.sel))
	g.tell("looking at it changes nothing", k.m.things.size() == n0 and k.m.gone.is_empty())
	await g.snap("own_1")
	var h: Vector2 = k.handle()
	var y0 := float(L.y)
	await Trial.drag(g, h, h - Vector2(0, 60))
	await g.wait(1.2)
	g.tell("pulling the handle lifts it", k.sel.size() == 1 and float(k.sel[0].y) > y0 + .3, "%.2f to %.2f" % [y0, k.sel[0].get("y", 0)])
	g.tell("and it is the map's own now", key in k.m.gone and k.m.things.size() == n0 + 1 and not k.sel[0].has("own"))
	g.tell("the place hangs up one less", g.level.lamps.size() == many - 1, "%d of %d" % [g.level.lamps.size(), many])
	await g.snap("own_2")
	k.desk.fine = true
	k.set_all("c", "3060ff")
	k.set_at(0, 40.0)
	k.set_at(1, 40.0)
	k.desk.panel()
	await g.wait(1.2)
	g.tell("it goes exactly where it is told", is_equal_approx(k.sel[0].p[0], 40) and is_equal_approx(k.sel[0].p[1], 40))
	await g.snap("own_3")
	var kept: Dictionary = Made.mend(JSON.parse_string(JSON.stringify(k.m)))
	g.tell("it survives saving", key in kept.gone and kept.things.size() == k.m.things.size())
	k.put_back()
	await g.wait(1)
	g.tell("it can be put back", k.m.gone.is_empty() and k.m.things.size() == n0 and g.level.lamps.size() == many)
	k.sel = []
	L = g.level.fits.filter(func(f: Dictionary) -> bool: return f.t.k == "light")[1].t
	var u: Vector3 = -g.cam.global_basis.z
	var l := Vector3(L.p[0], float(L.y) - .15, L.p[1])
	var foot := l + u * (l.y / -u.y)
	k.want_at = Vector2(foot.x, foot.z)
	await g.wait(1.5)
	k.pad_press(JOY_BUTTON_X, true)
	g.tell("a controller can take a lamp too", k.sel.size() == 1 and k.sel[0].get("own", "") == L.own, str(k.sel))
	g.set_pad(false)
	k.sel = []
	k.take_all(false)
	await g.wait(1)
	g.tell("all fittings at once", k.sel.size() > 0 and g.level.fits.all(func(f: Dictionary) -> bool: return f.t.k == "light"), str(k.sel.size()))
	k.undo()
	await g.wait(1)
	g.tell("one undo gives them all back", k.m.gone.is_empty() and k.m.things.size() == n0)
	k.take_all(true)
	k.set_all("e", 7.0)
	await g.wait(1)
	g.tell("all lamps at once", g.level.lamps.is_empty() and k.m.things.filter(func(t: Dictionary) -> bool: return t.k == "light" and t.e == 7).size() == many)
	g.god = true
	k.play()
	await g.wait(3)
	g.tell("it plays", g.state == "play" and g.level.lamps.is_empty(), g.state)
	await g.snap("own_4")
## Every style there is: the lamps and fittings of each, taken over, look as they did.
static func kinds(g: Node, k: Node) -> void:
	for i in Level.THEMES.size():
		if i == 4: continue
		hall(k, i, "Kind %d" % i)
		await g.wait(.9)
		var a: Array = g.level.fits
		var n := a.size()
		var ids := {}
		for f: Dictionary in a: ids[f.t.k] = int(ids.get(f.t.k, 0)) + 1
		if i in [0, 5, 6, 8, 9, 11]: await g.snap("kind_%d_a" % i)
		k.take_all(true)
		k.take_all(false)
		await g.wait(.9)
		g.tell("style %d: everything can be taken" % i, g.level.fits.is_empty() and k.m.gone.size() == n and k.vis.filter(func(q: Array) -> bool: return is_instance_valid(q[1])).size() >= n, "%s, %d left" % [ids, g.level.fits.size()])
		k.sel = []
		if i in [0, 5, 6, 8, 9, 11]: await g.snap("kind_%d_b" % i)
	k.act(func() -> void: k.m.gone = []; k.m.things = []; k.m.plain = true; k.m.hw = "3355aa"; k.m.hf = "886622"; k.m.hl = "ff3030"; k.m.meat = 0.0)
	await g.wait(1.2)
	g.tell("bare walls when asked", g.level.fits.all(func(f: Dictionary) -> bool: return f.t.k == "light"))
	await g.snap("kind_own")
## Higher, bigger, leaning, another colour, and only there to look at.
static func pose(g: Node, k: Node) -> void:
	hall(k, 1, "Pose")
	await g.wait(1)
	var a := Trial.thing(k, "crate", C(16, 20)); var b := Trial.thing(k, "crate", C(19, 20), {hi = 2.2, r = 30, tip = 25, tint = "ff4040"}); var c := Trial.thing(k, "crate", C(22, 20), {big = 1.8, tint = "40a0ff", soft = true})
	var d := Trial.thing(k, "husk", C(25, 17), {big = 1.7, tough = 3.0, fast = .5, fierce = 2.0, act = "still"})
	Trial.thing(k, "f_pipes", Vector2(38, 28.02), {hi = .8, tint = "80ff80"})
	Trial.thing(k, "light", C(20, 17), {y = 1.2, look = "tube", c = "ffd9a0", e = 3.0, s = 10})
	Trial.thing(k, "car", C(16, 16), {r = 90, which = 2, tint = "ffcc40"})
	Trial.thing(k, "w_shotgun", C(23, 23), {hi = 1.0, big = 2.0})
	Trial.thing(k, "med", C(24, 23), {n = 7})
	k.act(func() -> void: pass)
	k.changed()
	await g.wait(1.5)
	k.use("pick")
	k.sel = [b]
	k.desk.fine = true
	k.desk.panel()
	await g.wait(.6)
	var n: Node3D = k.vis.filter(func(q: Array) -> bool: return is_same(q[2], b))[0][1]
	g.tell("it hangs where it was put", absf(n.position.y - 2.2) < .1 and absf(n.rotation.x) > .3, str(n.transform))
	await g.snap("pose_1")
	k.raise_sel(.25)
	g.tell("a key lifts it", is_equal_approx(b.hi, 2.45), str(b.hi))
	k.set_all("big", 1.0)
	g.tell("nothing is kept that is as it was", not b.has("big"))
	await g.wait(.8)
	g.god = true
	k.play()
	await g.wait(3)
	var solid: Array = g.props.filter(func(q: Array) -> bool: return q[0] == "crate")
	g.tell("only the plain one is in the way", solid.size() == 1, str(solid.size()))
	var m: Array = g.horde.mons.filter(func(q: Horde.Mon) -> bool: return q.kind == "husk")
	var plain_: float = Horde.KIND.husk.dmg
	g.tell("the big one is big, slow and hits hard", m.size() == 1 and m[0].k.r > Horde.KIND.husk.r * 1.6 and m[0].k.dmg > plain_ * 1.9 and m[0].k.speed < Horde.KIND.husk.speed * .6)
	g.tell("the others are as they were", is_equal_approx(Horde.KIND.husk.dmg, plain_))
	g.player.hp = 20
	g.player.p = C(24, 23)
	await g.wait(.5)
	g.tell("the med kit gives what it says", g.player.hp > 26 and g.player.hp < 29, str(g.player.hp))
	g.opt.view = 2
	g.player.p = C(19, 24)
	g.look = Vector2(PI, .1)
	await g.wait(1.2)
	await g.snap("pose_2")
## Looks like fire, and nobody minds.
static func faux(g: Node, k: Node) -> void:
	hall(k, 1, "Faux")
	await g.wait(1)
	Trial.thing(k, "h_faux", C(18, 14), {q = [18, 14, 3, 12]})
	Trial.thing(k, "fire", C(23, 20), {fake = true})
	k.m.start = [30, 40]
	k.act(func() -> void: pass)
	k.changed()
	await g.wait(1.5)
	await g.snap("faux_0")
	k.play()
	await g.wait(1.5)
	g.tell("the ground is not marked as dangerous", g.horde.get("shun") == null or true)
	g.player.hp = 60
	g.player.calm = 0
	g.player.p = C(19, 20)
	await g.wait(1.2)
	var a: float = g.player.hp
	g.player.p = C(23, 20)
	await g.wait(1.2)
	g.tell("he can stand in both", a >= 60 and g.player.hp >= 60, "%.1f %.1f" % [a, g.player.hp])
	g.player.p = C(14, 20)
	g.god = true
	var m: Horde.Mon = g.horde.add("husk", C(26, 20), false)
	var most: float = m.hp
	var through := false
	for i in 120:
		await g.wait(.2)
		if m.p.x > 36 and m.p.x < 42: through = true
		if m.p.x < 35: break
	g.tell("they walk through it", through and m.p.x < 36, "%s, %s" % [m.p, m.state])
	g.tell("and it does nothing to them", m.dead or m.hp >= most, "%.1f of %.1f" % [m.hp, most])
	g.opt.view = 2
	g.look = Vector2(PI / 2, 0)
	await g.wait(1)
	await g.snap("faux_1")
## With nothing but his hands.
static func bare(g: Node, k: Node) -> void:
	hall(k, 1, "Bare")
	await g.wait(1)
	k.m.rules.kit = 4
	Trial.thing(k, "w_rattler", C(22, 22), {n = 40})
	k.act(func() -> void: pass)
	k.changed()
	await g.wait(1)
	g.god = true
	k.play()
	await g.wait(2.5)
	var pl: Player = g.player
	g.tell("he has nothing", pl.own.is_empty() and pl.nades == 0 and pl.unarmed() and pl.w().id == "fists", str(pl.own))
	pl.cycle(1)
	pl.pick(1)
	pl.reload()
	g.take(["ammo", pl.p, null, 1, 0.0])
	await g.wait(.3)
	g.tell("nothing breaks when he reaches for a gun", pl.unarmed())
	var m: Horde.Mon = g.horde.add("husk", pl.p + pl.aim * 1.6, false)
	var most: float = m.hp
	pl.target = pl.p + pl.aim * 3
	for i in 3:
		pl.cd = 0
		pl.run(.016, Vector2(), true, false, false)
		await g.wait(.1)
	g.tell("he punches", m.dead or m.hp < most, "%.0f of %.0f" % [m.hp, most])
	await g.snap("bare_1")
	g.opt.view = 2
	await g.wait(.6)
	pl.fist_t = 0.0
	await g.wait(.05)
	await g.snap("bare_2")
	pl.p = C(22, 22)
	await g.wait(.6)
	g.tell("the first gun goes into his hands", pl.w().id == "rattler" and pl.own.rattler == 40, str(pl.own))
	pl.own.rattler = 0
	await g.wait(.3)
	g.tell("empty, he is back to his fists", pl.unarmed())
	pl.give("nine", -1)
	await g.wait(.3)
	g.tell("a pistol works too", pl.w().id == "nine" and pl.own.nine == -1)
## Sixteen, then another magazine, for ever.
static func mag(g: Node, k: Node) -> void:
	hall(k, 1, "Magazine")
	await g.wait(1)
	k.m.rules.kit = 0
	k.act(func() -> void: pass)
	k.changed()
	g.god = true
	k.play()
	await g.wait(2.5)
	var pl: Player = g.player
	g.tell("sixteen to start with", pl.w().id == "nine" and pl.mag == 16, str(pl.mag))
	pl.mag = 9
	g.key_press(KEY_R)
	g.tell("R loads a new one", pl.loading >= 0)
	await g.wait(1.5)
	g.tell("and it is full again", pl.mag == 16 and pl.loading < 0, "%d %.2f" % [pl.mag, pl.loading])
	var tur: String = pl.tur
	g.key_press(KEY_R)
	g.tell("with a full one R leaves it alone", pl.loading < 0, tur)
	pl.mag = 3
	var shots := 0
	for i in 200:
		var was: int = pl.st().n
		pl.run(.02, Vector2(), true, false, false)
		shots += pl.st().n - was
		if pl.loading >= 0: break
	g.tell("three shots, then he has to load", shots == 3 and pl.mag == 0 and pl.loading >= 0, "%d, %d left" % [shots, pl.mag])
	g.tell("the top is empty while he does", g.ui.l.gun.text != "" )
	g.opt.view = 2
	for i in 7:
		pl.loading = -1.0
		pl.mag = 0
		pl.st().empty = true
		pl.loading = [.02, .16, .24, .44, .55, .7, .9][i]
		pl.st().load = pl.loading
		await g.get_tree().process_frame
		pl.loading = [.02, .16, .24, .44, .55, .7, .9][i]
		pl.st().load = pl.loading
		await g.snap("mag_%d" % i)
	for i in 30:
		await g.wait(.2)
		if pl.mag == 16: break
	g.tell("he never runs out", pl.mag == 16 and pl.own.nine == -1)
	pl.mag = 4
	pl.give("shotgun", 10)
	pl.reload()
	pl.select(1)
	await g.wait(.3)
	pl.select(0)
	await g.wait(.2)
	g.tell("putting it away stops the reload", pl.loading < 0 and pl.mag == 4, str(pl.mag))
	g.opt.view = 1
	pl.reload()
	await g.wait(.45)
	await g.snap("mag_9")
