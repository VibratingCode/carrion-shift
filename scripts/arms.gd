class_name Arms
## The armoury. Every item has its own model, its own moving parts and its own way of killing.
const GROUPS := ["Sidearms", "Automatics", "Explosives", "Heavies", "Artifacts", "Turrets", "Armour"]
const LIST := [
	{id = "nine", name = "Service Pistol", group = 0, rate = .2, dmg = 21.0, ammo = -1, price = 0, blurb = "Standard 9 mm sidearm. Sixteen in the magazine, and he never runs out of magazines."},
	{id = "shotgun", name = "Riot Shotgun", group = 0, rate = .62, dmg = 17.0, ammo = 60, pack = 24, price = 500, refill = 60, blurb = "12 gauge pump action. Takes a husk apart in one pull."},
	{id = "pistols", tier = 1, name = "Twin .45s", group = 0, rate = .12, dmg = 16.0, ammo = -1, price = 900, blurb = "A matched pair of heavy automatics. Unlimited magazines."},
	{id = "judge", tier = 1, name = ".44 Magnum", group = 0, rate = .52, dmg = 95.0, ammo = 48, pack = 24, price = 700, refill = 80, blurb = "Heavy slugs that glance from body to body, up to six of them."},
	{id = "leech", tier = 2, name = "Siphon Pistol", group = 0, rate = .34, dmg = 30.0, ammo = 80, pack = 40, price = 1100, refill = 90, blurb = "A field transfusion injector. Draws their blood and gives it to you."},
	{id = "rattler", name = "Submachine Gun", group = 1, rate = .068, dmg = 12.0, ammo = 320, pack = 160, price = 350, refill = 50, blurb = "Cheap, fast and inaccurate. Point it at a crowd."},
	{id = "carbine", name = "Assault Rifle", group = 1, rate = .115, dmg = 27.0, ammo = 240, pack = 120, price = 900, refill = 80, blurb = "Accurate at any range. Every fourth round is a tracer that goes straight through."},
	{id = "ripsaw", tier = 1, name = "Disc Launcher", group = 1, rate = .19, dmg = 34.0, ammo = 180, pack = 80, price = 1600, refill = 100, blurb = "Fires hardened saw discs. They ricochet, and they keep cutting."},
	{id = "hornet", tier = 2, name = "Smart Rifle", group = 1, rate = .085, dmg = 17.0, ammo = 420, pack = 180, price = 2300, refill = 120, blurb = "Guided flechettes. Each one picks its own target."},
	{id = "laser", tier = 1, name = "Laser Rifle", group = 1, rate = .17, dmg = 40.0, ammo = 200, pack = 90, price = 2000, refill = 110, blurb = "Instant, dead straight, and it burns through three bodies before it stops."},
	{id = "grinder", tier = 3, name = "Minigun", group = 1, rate = .036, dmg = 21.0, ammo = 1200, pack = 450, price = 5200, refill = 200, spin = .5, slow = .62, blurb = "Six barrels and 4000 rounds a minute. Hits harder once it runs hot."},
	{id = "thumper", name = "Grenade Launcher", group = 2, rate = 1.15, dmg = 150.0, ammo = 14, pack = 8, price = 1100, refill = 90, blurb = "Single shot, 40 mm. Break it, load it, close it, again."},
	{id = "rainmaker", tier = 1, name = "Cluster Mortar", group = 2, rate = 1.0, dmg = 78.0, ammo = 20, pack = 10, price = 2800, refill = 150, blurb = "One shell goes up. Seven come down."},
	{id = "rocket", tier = 1, name = "Rocket Launcher", group = 2, rate = .95, dmg = 240.0, ammo = 16, pack = 8, price = 2600, refill = 170, blurb = "84 mm high explosive. Clears a corridor. Mind the walls, and mind yourself."},
	{id = "limpet", tier = 2, name = "Sticky Bomb Launcher", group = 2, rate = .3, dmg = 130.0, ammo = 36, pack = 16, price = 3300, refill = 160, blurb = "Charges that cling to whoever they hit. Let them run back to the pack."},
	{id = "sinkhole", tier = 3, name = "Gravity Cannon", group = 2, rate = 2.0, dmg = 420.0, ammo = 7, pack = 3, price = 7500, refill = 300, blurb = "Opens a singularity for three seconds. Everything nearby goes in."},
	{id = "crematory", tier = 1, name = "Flamethrower", group = 3, rate = .05, dmg = 18.0, ammo = 600, pack = 250, price = 3000, refill = 120, slow = .8, blurb = "Burning fuel. It sticks, it spreads, and the floor stays lit."},
	{id = "winter", tier = 2, name = "Freeze Rifle", group = 3, rate = .05, dmg = 5.5, ammo = 600, pack = 250, price = 3800, refill = 120, slow = .8, blurb = "Freezes them solid, and they shatter."},
	{id = "sunline", tier = 3, name = "Beam Laser", group = 3, rate = .05, dmg = 17.0, ammo = 700, pack = 260, price = 8800, refill = 220, slow = .7, blurb = "A mining cutter. One unbroken beam that reflects off walls and takes limbs off."},
	{id = "choir", tier = 2, name = "Sonic Cannon", group = 3, rate = .42, dmg = 30.0, ammo = 90, pack = 40, price = 4600, refill = 140, slow = .85, blurb = "Goes through walls. Whatever takes four pulses bursts."},
	{id = "plasma", tier = 1, name = "Plasma Rifle", group = 3, rate = 1.25, dmg = 330.0, ammo = 30, pack = 14, price = 3600, refill = 170, slow = .85, blurb = "Slow to charge. One bolt melts what it touches and splashes the rest."},
	{id = "orb", tier = 2, name = "Orb Rifle", group = 3, rate = 1.6, dmg = 34.0, ammo = -1, price = 5600, cost = 10.0, slow = .9, blurb = "Ball lightning. Needs no ammunition: every shot takes 10 of your health."},
	{id = "ion", tier = 2, name = "Ion Cannon", group = 3, rate = 1.1, dmg = 520.0, ammo = 24, pack = 10, price = 6800, refill = 230, spin = .8, slow = .55, blurb = "Hold to charge. Goes through everything in the line, all the way to the wall."},
	{id = "magma", tier = 3, name = "Magma Minigun", group = 3, rate = .07, dmg = 62.0, ammo = 700, pack = 260, price = 9800, refill = 280, spin = .7, slow = .5, blurb = "Molten slugs at full automatic. The last gun you will ever need to buy."}]
const RELICS := [
	{id = "clock", name = "The Stopped Clock", group = 4, price = 2500, cool = 24.0, blurb = "Time stops for them. Not for you. Six seconds."},
	{id = "heart", name = "The Second Heart", group = 4, price = 3500, cool = 20.0, blurb = "Every corpse nearby gives its blood back as something that hunts."},
	{id = "eye", name = "The Drowned Eye", group = 4, price = 6000, cool = 30.0, blurb = "It opens the floor. Something underneath has arms."},
	{id = "thread", name = "The Red Thread", group = 4, price = 3000, cool = 22.0, blurb = "Sews twelve of them together for eight seconds. What one feels, they all feel."},
	{id = "bell", name = "The Last Bell", group = 4, price = 4200, cool = 26.0, blurb = "Three tolls. The wounded stop and wait for you to finish it."}]
const TURRETS := [
	{id = "nailer", name = "Nailer", group = 5, price = 450, blurb = "Twin nail cannons on three legs. Pins them where they stand."},
	{id = "coil", name = "Coil", group = 5, price = 800, blurb = "A tower that rises, hums, and jumps from one body to the next."},
	{id = "butcher", name = "Butcher", group = 5, price = 650, blurb = "Two scythes on a post. Anything that comes close comes apart."},
	{id = "lantern", name = "Lamplighter", group = 5, price = 900, blurb = "Stand in its light and you mend. They stand in it and they smoulder."},
	{id = "undertaker", name = "Undertaker", group = 5, price = 1100, blurb = "Throws coffins over the walls, into wherever the crowd is thickest."}]
const WEAR := [
	{id = "bulwark", name = "Bulwark", group = 6, price = 2400, blurb = "Takes a third off every hit. A hard hit makes the plates burst outward."},
	{id = "carapace", name = "Carapace", group = 6, price = 3600, blurb = "Grown, not made. Attackers are impaled, and kills knit you together."},
	{id = "echo", name = "Echo", group = 6, price = 5000, blurb = "Every dash leaves a ghost of you. They chase it. Then it bursts."},
	{id = "boiler", name = "Boiler", group = 6, price = 3000, blurb = "Runs on your footsteps. Keep moving, and every few seconds it blows off steam."},
	{id = "magpie", name = "Magpie", group = 6, price = 4200, blurb = "Every bit of cash you pick up becomes a blade. Get hit, and they all fly."}]
static var cache := {}
static func all() -> Array: return LIST + RELICS + TURRETS + WEAR
static func find(id: String) -> Dictionary:
	for w: Dictionary in all(): if w.id == id: return w
	return {}
static func steel(c: Color, m := .85, r := .35, glow := Color.BLACK) -> StandardMaterial3D:
	var s := StandardMaterial3D.new(); s.albedo_color = c; s.metallic = m; s.roughness = r
	if glow != Color.BLACK: s.emission_enabled = true; s.emission = glow; s.emission_energy_multiplier = 3
	return s
static func part(n: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rx := 0.0) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = mesh; m.material_override = mat; m.position = pos; m.rotation.x = rx; n.add_child(m); return m
static func tube(r: float, l: float, r2 := -1.0) -> CylinderMesh:
	var c := CylinderMesh.new(); c.top_radius = r if r2 < 0 else r2; c.bottom_radius = r; c.height = l; c.radial_segments = 28; return c
static func block(x: float, y: float, z: float) -> BoxMesh:
	var b := BoxMesh.new(); b.size = Vector3(x, y, z); return b
## A copy of the finished model. Barrels point along +z, the grip is near the origin.
static func build(w: Dictionary, twin := false) -> Node3D:
	var key: String = w.id + ("2" if twin else "")
	if not cache.has(key):
		if w.group < 4: var old := shelf_get(key); if old: cache[key] = old; return old.duplicate()
		var n := Node3D.new(); cache[key] = n
		match w.id:
			"pistols": Steel.twin(n, twin)
			"judge": Guns.judge(n)
			"leech": Steel.siphon(n)
			"shotgun": Guns.shotgun(n)
			"nine": Guns.nine(n)
			"rattler": Guns.rattler(n)
			"carbine": Guns.carbine(n)
			"thumper": Guns.thumper(n)
			"ripsaw": Guns.ripsaw(n)
			"hornet": Steel.smart(n)
			"grinder": Guns.grinder(n)
			"rainmaker": Guns.rainmaker(n)
			"limpet": Steel.sticky(n)
			"sinkhole": Steel.gravity(n)
			"crematory": Guns.crematory(n)
			"winter": Guns.winter(n)
			"sunline": Steel.beam(n)
			"choir": Steel.sonic(n)
			"laser": Steel.laser(n)
			"rocket": Steel.rocket(n)
			"plasma": Steel.plasma(n)
			"ion": Steel.ion(n)
			"orb": Steel.orb(n)
			"magma": Steel.magma(n)
			_: Relics.build(n, w.id)
		if w.group < 4: Smith.weld(n); shelf_put(key, n)
	var c: Node3D = cache[key].duplicate(); return c
## Finished guns are kept on disk, so only the first start after an update has to build them.
static var shelf_ := ""
static func shelf() -> String:
	if shelf_ == "":
		var t := ""; for f: String in ["guns", "steel", "smith", "forge"]: for e: String in [".gdc", ".gd"]: if FileAccess.file_exists("res://scripts/" + f + e): t += FileAccess.get_md5("res://scripts/" + f + e); break
		shelf_ = "user://guns/" + (t + Engine.get_version_info().string).md5_text().left(12)
		if not DirAccess.dir_exists_absolute(shelf_): DirAccess.make_dir_recursive_absolute(shelf_)
	return shelf_
static func shelf_get(key: String) -> Node3D:
	var f := shelf() + "/" + key + ".scn"
	if not FileAccess.file_exists(f): return null
	var p := ResourceLoader.load(f, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene; var n := p.instantiate() as Node3D if p else null
	if n: for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): if m.has_meta("fin"): m.material_override = Smith.fin(m.get_meta("fin"))
	return n
static func shelf_put(key: String, n: Node3D) -> void:
	if DisplayServer.get_name() == "headless" or FileAccess.file_exists(shelf() + "/" + key + ".scn"): return
	var ids := {}; for k: String in Forge.mats: ids[Forge.mats[k]] = k
	for k: String in Smith.fins: ids[Smith.fins[k]] = k
	var c := n.duplicate() as Node3D
	for q: Node in c.find_children("*", "", true, false):
		q.owner = c
		if q is MeshInstance3D and ids.has(q.material_override): q.set_meta("fin", ids[q.material_override]); q.material_override = null
	var p := PackedScene.new(); var tmp := "%s/%s_%d.scn" % [shelf(), key, OS.get_process_id()]
	if p.pack(c) == OK and ResourceSaver.save(p, tmp, ResourceSaver.FLAG_COMPRESS) == OK: DirAccess.rename_absolute(tmp, shelf() + "/" + key + ".scn")
	c.free()
static func drop_cache() -> void:
	for n: Node3D in cache.values(): n.free()
	cache.clear(); Smith.fins.clear(); Smith.parts.clear(); Smith.shader = null; Forge.mats.clear(); Vfx.mats.clear(); Vfx.strip = null; Vfx.quad = null; Vfx.plane = null
# ---------------------------------------------------------------- motion
## s: since (time since last shot), n (shots), spin, heat, on (0..1 held trigger), clock
static func mine_mesh() -> ArrayMesh: return Forge.lathe([[-.03, 0], [-.03, .05], [-.015, .062], [.0, .062], [.02, .045], [.03, .02], [.03, 0]], 32)
## How far the shotgun's forend is racked, 0 to 1: back hard, a beat, then slammed home.
static func rack(t: float) -> float: return smoothstep(.17, .28, t) * (1 - smoothstep(.36, .46, t))
## How far the Thumper is broken open, and where its loading hand is: 0 on the forend, 1 at the belt, 2 at the breech.
static func broke(t: float) -> float: return smoothstep(.16, .3, t) * (1 - smoothstep(.9, 1.0, t))
## Where the hands hold each gun, in the gun's own space.
const GRIP := {nine = Vector3(.015, -.1, -.03), shotgun = Vector3(0, -.03, .42), judge = Vector3(.02, -.13, -.09), leech = Vector3(.02, -.09, -.02), rattler = Vector3(0, -.13, .14), carbine = Vector3(0, -.03, .33), ripsaw = Vector3(0, -.13, .33), hornet = Vector3(0, -.03, .18), grinder = Vector3(.12, .02, .16), thumper = Vector3(0, -.05, .26), rainmaker = Vector3(0, -.1, .34), limpet = Vector3(0, -.065, .11), sinkhole = Vector3(.1, -.03, .12), crematory = Vector3(0, -.06, .36), winter = Vector3(0, -.14, .22), sunline = Vector3(.05, -.06, .02), choir = Vector3(0, -.08, .08), laser = Vector3(0, -.03, .26), rocket = Vector3(0, -.05, .24), plasma = Vector3(0, -.07, .12), ion = Vector3(0, -.11, .1), orb = Vector3(0, -.065, .08), magma = Vector3(.12, .02, .14)}
## The pistol's magazine: how far out of the grip it is, while the reload runs from 0 to 1.
static func mag_off(u: float) -> float: return 0.0 if u <= .1 else -7.0 * (u - .1) * (u - .1) - .04 * smoothstep(.1, .14, u) if u < .3 else -.24 * (1 - smoothstep(.42, .58, u))
static func left_hand(id: String, s: Dictionary) -> Vector3:
	var h: Vector3 = GRIP.get(id, Vector3(0, -.05, .28)); var t: float = s.since
	if id == "shotgun": h.z -= .1 * rack(t)
	elif id == "nine" and s.get("load", 0.0) > 0:
		var u: float = s.load; var low := Vector3(0, -.175, -.078) + Vector3(0, .964, .267) * mag_off(u) if u > .3 else Vector3(0, -.42, -.15)
		h = h.lerp(Vector3(.16, -.42, -.2).lerp(low, smoothstep(.32, .45, u)), smoothstep(.06, .24, u)).lerp(h, smoothstep(.62, .8, u))
	elif id == "thumper":
		h.y -= .1 * broke(t)
		var go := smoothstep(.34, .48, t) * (1 - smoothstep(.84, .96, t)); var load := smoothstep(.56, .7, t)
		h = h.lerp(Vector3(.2, -.32, -.12).lerp(Vector3(.02, .04, -.03), load), go)
	return h
static func right_hand(id: String) -> Vector3: return {shotgun = Vector3(0, -.06, .03), grinder = Vector3(0, .17, -.05), magma = Vector3(0, .17, -.05), hornet = Vector3(-.005, -.1, -.05), sinkhole = Vector3(-.005, -.12, -.17), sunline = Vector3(-.005, -.12, -.16), choir = Vector3(-.005, -.11, -.14), plasma = Vector3(-.005, -.1, -.11), ion = Vector3(-.005, -.12, -.14), limpet = Vector3(-.005, -.1, -.1), rocket = Vector3(-.005, -.05, -.05), rattler = Vector3(0, -.09, -.06), carbine = Vector3(0, -.09, -.07)}.get(id, Vector3(-.005, -.1, -.06))
const LOAD_S := 1.15 # seconds a reload takes
static func ex(t: float, k: float) -> float: return exp(-t * k) if t >= 0 else 0.0
static func move(n: Node3D, id: String, s: Dictionary, d: float) -> void:
	var t: float = s.since; var c: float = s.clock
	match id:
		"nine":
			var u: float = s.get("load", 0.0); n.get_node("Slide").position.z = -.06 * maxf(ex(t, 26), float(s.get("empty", false)) * (1 - smoothstep(.74, .78, u)))
			var m: Node3D = n.get_node("Well/Mag"); m.position.y = mag_off(u); m.visible = u < .25 or u > .42
		"shotgun": n.get_node("Forend").position.z = -.1 * rack(t)
		"rattler": n.get_node("Bolt").position.z = .05 - .07 * absf(sin(c * 46)) * s.on
		"carbine": n.get_node("Bolt").position.z = .02 - .06 * ex(t, 30)
		"thumper":
			var o := broke(t); n.get_node("Barrel").rotation.x = .62 * o; n.get_node("Lever").rotation.y = .7 * smoothstep(.12, .2, t) * (1 - smoothstep(.95, 1.05, t)); n.get_node("Barrel/Shell").visible = t < .3 or t > .7
			n.get_node("Barrel/Shell").position.z = -.05 - .14 * (1 - smoothstep(.7, .84, t)) * float(t > .5)
		"pistols": n.get_node("Slide").position.z = -.075 * ex(t, 24); n.get_node("Hammer").rotation.x = -.9 * ex(t, 15)
		"judge":
			var k := clampf((t - .1) / .22, 0, 1); var q: Node3D = n.get_node("Drum"); q.rotation.z = -(s.n - 1 + ease(k, -2.5)) * TAU / 6; n.get_node("Hammer").rotation.x = lerpf(.0, -.85, clampf((t - .16) * 7, 0, 1)) if t > .02 else .1
			var open := sin(clampf((t - .06) / .44, 0, 1) * PI) if int(s.n) % 6 == 0 and s.n > 0 else 0.0; q.position = Vector3(-.1 * open, .045 - .03 * open, .08)
		"leech": var g := ex(maxf(0, t - .1), 4) if t > .1 else 0.0; n.get_node("Needle").position.z = .25 + .05 * ex(t, 14); n.get_node("Plunger").position.z = -.08 - .055 * g; n.get_node("Sac").scale = Vector3(1, 1, .45 + .55 * g + .012 * sin(c * 7))
		"ripsaw": var b: Node3D = n.get_node("Blade"); b.rotation.x -= d * (10 + 60 * s.on); b.scale = Vector3.ONE * clampf(t / .11, .02, 1); n.get_node("Stack").rotation.x += d * 9 * ex(t, 10); n.get_node("Stack").position.x = .013 * ex(t, 20)
		"hornet": n.get_node("Eye").rotation.y = lerpf(.45 * sin(c * 1.7) + .15 * sin(c * 5.3), .05 * sin(c * 37), s.on); for w in ["L", "R"]: n.get_node("Flap" + w).rotation.z = (1 if w == "R" else -1) * (.08 + .75 * s.on)
		"grinder":
			n.get_node("Spin").rotation.z += d * 48 * s.spin; n.get_node("Belt").position.y = .012 * sin(c * 90) * s.on
			(n.get_node("Spin/Hot0") as MeshInstance3D).material_override.emission_energy_multiplier = pow(s.heat, 2) * 5
		"rainmaker": var k := clampf((t - .25) / .4, 0, 1); n.get_node("Drum").rotation.z = (s.n - 1 + ease(k, -3)) * TAU / 5; n.get_node("Drum").position.z = .04 - .05 * sin(k * PI); n.get_node("Sight").rotation.x = -1.3 * ex(t, 3.5)
		"limpet": n.get_node("Load").position.z = .405 - .1 * (1 - clampf((t - .08) * 6, 0, 1)); n.get_node("Load").visible = t > .08; n.get_node("Hopper").rotation.y = (s.n + smoothstep(.04, .2, t)) * TAU / 7; for i in 4: n.get_node("Rack%d/Claw" % i).rotation.x = -.7 * ex(t, 9)
		"sinkhole":
			var o := n.get_node("Core"); var g := clampf(t / 1.8, 0, 1); o.get_node("Ball").scale = Vector3.ONE * (.05 + g * (1 + .08 * sin(c * 9))); for i in 3: var r: Node3D = o.get_node("Orbit%d" % i); r.rotate_object_local(Vector3(1, 0, 0) if i == 1 else Vector3(0, 1, 0), d * (3 + i + 26 * ex(t, 2))); r.scale = Vector3.ONE * (1 + .6 * ex(t, 5))
		"crematory": n.get_node("Pilot").scale = Vector3(1, 1, 1.1 + .35 * sin(c * 47) + .9 * s.on); n.get_node("Valve").rotation.z = s.on * 4.2; n.get_node("Needle").rotation.y = -2.2 + 3.6 * s.on + .16 * sin(c * 61) * s.on
		"winter": n.get_node("Screw").rotation.z += d * (1.5 + 16 * s.on); for i in 6: n.get_node("Fin%d" % i).rotation.x = -.05 - .55 * s.on - .04 * sin(c * 31 + i) * s.on
		"choir": for i in 7: n.get_node("Driver%d" % i).position.z = .352 + .026 * ex(maxf(0, t - .012 * i), 7) * sin(c * 70 + i) + .0025 * sin(c * 9 + i * 2.1)
		"laser": n.get_node("Cell").position.y = -.034 - .012 * ex(t, 22); for i in 6: var v: Node3D = n.get_node("Rack%d/Vane" % i); v.position.y = .024 + .016 * s.on + .006 * ex(t, 16); v.rotation.x = -.05 * s.on
		"rocket": var k := smoothstep(.45, .85, t); n.get_node("Rocket").visible = t > .45; n.get_node("Rocket").position.z = .33 - .24 * (1 - k); n.get_node("Hatch").rotation.x = 1.1 * smoothstep(.1, .25, t) * (1 - smoothstep(.6, .8, t))
		"plasma":
			var k := smoothstep(.25, 1.15, t); var o := .05 + .3 * k * k; n.get_node("JawT").rotation.x = -o; n.get_node("JawB").rotation.x = o; n.get_node("Glow").scale = Vector3.ONE * maxf(.02, k * (1 + .12 * sin(c * 31))); for i in 3: n.get_node("Bottle%d" % i).position.y = .115 - .014 * ex(absf(t - .3 - i * .22), 14)
		"ion": for i in 4: n.get_node("Ring%d" % i).position.z = .16 + i * .145 - .05 * ex(maxf(0, t), 5) + .012 * s.spin * sin(c * 30 - i * 1.5); n.get_node("Ring%d" % i).rotation.z += d * (1 if i % 2 else -1) * (.3 + 9 * s.spin * s.spin)
		"orb": n.get_node("Arc").scale = Vector3.ONE * (clampf(t / 1.4, .02, 1) * (1 + .2 * sin(c * 43) * sin(c * 17))); n.get_node("Arc").rotation.y = c * 7; for i in 4: n.get_node("Rack%d/Prong" % i).rotation.x = -.42 * ex(t, 4) - .03 * sin(c * 13 + i * 2)
		"magma":
			n.get_node("Spin").rotation.z -= d * 24 * s.spin; n.get_node("Pump").position.y = .085 + .03 * absf(sin(c * 13)) * s.on; (n.get_node("Spin/Hot0") as MeshInstance3D).material_override.emission_energy_multiplier = s.heat * s.heat * 3.5
		"sunline": for i in 3: n.get_node("Lens%d" % i).rotation.z += d * (.6 + 15 * s.on) * (1 if i % 2 else -1); n.get_node("Lens%d" % i).position.z = .12 + i * .15 + .035 * s.on * sin(c * 8 + i * 2)
		_: Relics.move(n, id, s, d)
## How the whole gun moves in the hands. No two kick alike.
static func recoil(id: String, s: Dictionary) -> Transform3D:
	var t: float = s.since; var c: float = s.clock; var r := Vector3(); var p := Vector3()
	match id:
		"pistols": r.x = -.42 * ex(t, 17); p.z = -.03 * ex(t, 22)
		"judge": r = Vector3(-1.05 * ex(t, 8), 0, .25 * ex(t, 6)); p = Vector3(0, .06, -.09) * ex(t, 9)
		"leech": p = Vector3(sin(c * 40) * .012 * ex(t, 7), 0, .07 * ex(t, 11)); r.y = sin(c * 26) * .16 * ex(t, 7)
		"shotgun":
			# kick, then the whole gun rolls and dips against the hand that racks it
			var k := rack(t); var jolt := ex(absf(t - .29), 34) - ex(absf(t - .47), 30)
			r = Vector3(-.34 * ex(t, 10) - .2 * k, .1 * k, .34 * k); p = Vector3(.0, .03 * k, -.17 * ex(t, 10) + .05 * k - .045 * jolt)
		"nine":
			var u: float = s.get("load", 0.0); var k := smoothstep(0, .14, u) * (1 - smoothstep(.8, 1, u)); var jolt := ex(absf(u - .58) * LOAD_S, 24) * float(u > 0) - .7 * ex(absf(u - .77) * LOAD_S, 26) * float(u > 0)
			r = Vector3(-.3 * ex(t, 15) - .32 * k, .18 * k, .5 * k); p = Vector3(.02 * k, .12 * k + .018 * jolt, -.025 * ex(t, 20) - .03 * k)
		"rattler": p = Vector3(sin(c * 131), cos(c * 113), 0) * .009 * s.on; r = Vector3(-.04, sin(c * 37) * .02, .03 * sin(c * 61)) * s.on
		"carbine": p.z = -.045 * ex(t, 18); r.x = -.05 * ex(t, 14) - .03 * s.on
		"thumper": var o := broke(t); r = Vector3(-.7 * ex(t, 7) - .22 * o, 0, -.3 * o); p = Vector3(.02 * o, -.03 * o, -.18 * ex(t, 8)); p.y += .035 * ex(absf(t - 1.0), 26)
		"ripsaw": r.z = .2 * ex(t, 14) * (1 if int(s.n) % 2 else -1); p.z = -.05 * ex(t, 16)
		"hornet": p = Vector3(sin(c * 71), cos(c * 83), 0) * .006 * s.on; r.x = -.05 * s.on
		"grinder": p = Vector3(sin(c * 120) * .009, cos(c * 97) * .009, -.05) * s.on * s.spin; r.z = .05 * s.spin
		"rainmaker": r.x = -.75 * ex(t, 5) * (1 - ex(t, 40)); p = Vector3(0, -.05, -.2) * ex(t, 7)
		"limpet": p.z = -.1 * ex(t, 12) + .04 * ex(t, 4) * sin(t * 30)
		"sinkhole": var a := ex(t, 2.2); r = Vector3(-.5 * a, .1 * sin(c * 50) * a, 0); p = Vector3(sin(c * 60) * .02, .03, -.22) * a
		"crematory": p = Vector3(sin(c * 23) * .01, sin(c * 17) * .012, -.05) * s.on; r.y = sin(c * 3.1) * .06 * s.on
		"winter": p = Vector3(0, 0, -.03) * s.on; r.z = sin(c * 55) * .02 * s.on
		"choir": p = Vector3(0, .02, -.05) * ex(t, 6); r = Vector3(-.16 * ex(t, 5), 0, .05 * sin(c * 38) * ex(t, 6))
		"sunline": p = Vector3(0, .03, -.02) * s.on; r.x = -.06 * s.on
		"laser": p.z = -.02 * ex(t, 26); r.x = -.02 * ex(t, 20)
		"rocket": p = Vector3(0, .02, .1) * ex(t, 7) + Vector3(0, 0, -.05) * ex(absf(t - .85), 16); r = Vector3(-.16 * ex(t, 5), 0, .06 * ex(t, 4))
		"plasma": var k := smoothstep(.3, 1.2, t); p = Vector3(sin(c * 90), cos(c * 77), 0) * .003 * k + Vector3(0, .02, -.2) * ex(t, 6); r.x = -.38 * ex(t, 5)
		"ion": p = Vector3(sin(c * 140), cos(c * 125), 0) * .007 * s.spin * s.spin + Vector3(0, 0, -.32) * ex(t, 5); r.x = -.2 * ex(t, 4)
		"orb": p = Vector3(0, .05, -.06) * ex(t, 4); r = Vector3(-.25 * ex(t, 4), .1 * sin(c * 33) * ex(t, 5), 0)
		"magma": p = Vector3(sin(c * 66) * .013, cos(c * 58) * .013, -.07) * s.on * s.spin; r.x = -.05 * s.on * absf(sin(c * 45))
	return Transform3D(Basis.from_euler(r), p)
