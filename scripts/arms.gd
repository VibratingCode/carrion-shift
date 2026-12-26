class_name Arms
## The armoury. Every item has its own model, its own moving parts and its own way of killing.
const GROUPS := ["Sidearms", "Automatics", "Explosives", "Heavies", "Artifacts", "Turrets", "Armour"]
const LIST := [
	{id = "nine", name = "Service Nine", group = 0, rate = .2, dmg = 21.0, ammo = -1, price = 0, blurb = "Company issue. Boring, honest, and it never runs dry."},
	{id = "shotgun", name = "Shotgun", group = 0, rate = .62, dmg = 17.0, ammo = 60, pack = 24, price = 500, refill = 60, blurb = "The old answer. Takes a husk apart in one pull."},
	{id = "pistols", tier = 1, name = "The Sisters", group = 0, rate = .12, dmg = 16.0, ammo = -1, price = 900, blurb = "One gold, one silver. They never run dry, and they never agree."},
	{id = "judge", tier = 1, name = "Judge", group = 0, rate = .52, dmg = 95.0, ammo = 48, pack = 24, price = 700, refill = 80, blurb = "The slug bounces from body to body until it runs out of guilty."},
	{id = "leech", tier = 2, name = "Leech", group = 0, rate = .34, dmg = 30.0, ammo = 80, pack = 40, price = 1100, refill = 90, blurb = "Something alive with a trigger. Drinks them and shares it with you."},
	{id = "rattler", name = "Rattler", group = 1, rate = .068, dmg = 12.0, ammo = 320, pack = 160, price = 350, refill = 50, blurb = "Cheap, loud and vague. Point it at a crowd."},
	{id = "carbine", name = "Carbine", group = 1, rate = .115, dmg = 27.0, ammo = 240, pack = 120, price = 900, refill = 80, blurb = "A proper assault rifle. Every fourth round is a tracer that punches straight through."},
	{id = "ripsaw", tier = 1, name = "Ripsaw", group = 1, rate = .19, dmg = 34.0, ammo = 180, pack = 80, price = 1600, refill = 100, blurb = "Throws circular blades. They ricochet, and they keep cutting."},
	{id = "hornet", tier = 2, name = "Hornet", group = 1, rate = .085, dmg = 17.0, ammo = 420, pack = 180, price = 2300, refill = 120, blurb = "Darts that pick their own target. The wings are for cooling."},
	{id = "grinder", tier = 3, name = "Grinder", group = 1, rate = .036, dmg = 21.0, ammo = 1200, pack = 450, price = 5200, refill = 200, spin = .5, slow = .62, blurb = "Six barrels. Runs red hot, and hits harder when it does."},
	{id = "thumper", name = "Thumper", group = 2, rate = 1.15, dmg = 150.0, ammo = 14, pack = 8, price = 1100, refill = 90, blurb = "One fat grenade at a time. Break it, load it, close it, again."},
	{id = "rainmaker", tier = 1, name = "Rainmaker", group = 2, rate = 1.0, dmg = 78.0, ammo = 20, pack = 10, price = 2800, refill = 150, blurb = "One shell goes up. Seven come down."},
	{id = "limpet", tier = 2, name = "Limpet", group = 2, rate = .3, dmg = 130.0, ammo = 36, pack = 16, price = 3300, refill = 160, blurb = "Sticks to whoever it hits. They run back to their friends."},
	{id = "sinkhole", tier = 3, name = "Sinkhole", group = 2, rate = 2.0, dmg = 420.0, ammo = 7, pack = 3, price = 7500, refill = 300, blurb = "Opens a small hole in everything. Everything goes in."},
	{id = "crematory", tier = 1, name = "Crematory", group = 3, rate = .05, dmg = 18.0, ammo = 600, pack = 250, price = 3000, refill = 120, slow = .8, blurb = "Liquid fire. It sticks to them, it spreads, and the floor keeps burning."},
	{id = "winter", tier = 2, name = "Winter", group = 3, rate = .05, dmg = 5.5, ammo = 600, pack = 250, price = 3800, refill = 120, slow = .8, blurb = "Freezes them solid, and grows spikes where they stood."},
	{id = "sunline", tier = 3, name = "Sunline", group = 3, rate = .05, dmg = 17.0, ammo = 700, pack = 260, price = 8800, refill = 220, slow = .7, blurb = "An unbroken beam. It reflects off walls and cuts limbs clean off."},
	{id = "choir", tier = 2, name = "Choir", group = 3, rate = .42, dmg = 30.0, ammo = 90, pack = 40, price = 4600, refill = 140, slow = .85, blurb = "Five throats and no hymn book. Walls do not stop it, and whatever hears four verses bursts."}]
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
			"pistols": Guns.sisters(n, twin)
			"judge": Guns.judge(n)
			"leech": Guns.leech(n)
			"shotgun": Guns.shotgun(n)
			"nine": Guns.nine(n)
			"rattler": Guns.rattler(n)
			"carbine": Guns.carbine(n)
			"thumper": Guns.thumper(n)
			"ripsaw": Guns.ripsaw(n)
			"hornet": Guns.hornet(n)
			"grinder": Guns.grinder(n)
			"rainmaker": Guns.rainmaker(n)
			"limpet": Guns.limpet(n)
			"sinkhole": Guns.sinkhole(n)
			"crematory": Guns.crematory(n)
			"winter": Guns.winter(n)
			"sunline": Guns.sunline(n)
			"choir": Guns.choir(n)
			_: Relics.build(n, w.id)
		if w.group < 4: Smith.weld(n); shelf_put(key, n)
	var c: Node3D = cache[key].duplicate(); return c
## Finished guns are kept on disk, so only the first start after an update has to build them.
static var shelf_ := ""
static func shelf() -> String:
	if shelf_ == "":
		var t := ""; for f: String in ["guns", "smith", "forge"]: for e: String in [".gdc", ".gd"]: if FileAccess.file_exists("res://scripts/" + f + e): t += FileAccess.get_md5("res://scripts/" + f + e); break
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
	if DisplayServer.get_name() == "headless": return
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
# ---------------------------------------------------------------- pistols
static func sisters(n: Node3D, silver: bool) -> void:
	var metal := "chrome" if silver else "gold"; var glow := "g_blue" if silver else "g_amber"
	Forge.put(n, Forge.plate([[-.055, .015], [-.03, -.02], [-.075, -.155], [-.015, -.172], [.03, -.03], [.075, -.035], [.085, -.075], [.095, -.075], [.1, -.02], [.27, -.018], [.285, .015]], .034, .009), "gun")
	Forge.put(n, Forge.plate([[-.038, -.035], [-.068, -.14], [-.022, -.152], [.008, -.04]], .045, .01), "ivory")
	for x in [-.0235, .0235]: Forge.put(n, Forge.ball(.0075, Vector3(.4, 1, 1), 14), metal, Vector3(x, -.092, -.03))
	var s := Forge.hub(n, "Slide")
	Forge.put(s, Forge.plate([[-.075, .02], [.3, .02], [.318, .035], [.31, .065], [.21, .078], [-.06, .078], [-.082, .055]], .042, .01), metal)
	for i in 7: Forge.put(s, Forge.box(.046, .038, .005, .002), "gun", Vector3(0, .05, -.055 + i * .011), Vector3(.25, 0, 0))
	Forge.put(s, Forge.box(.02, .012, .09, .003), "gun", Vector3(.013, .068, .09)); Forge.put(s, Forge.box(.006, .014, .012, .002), glow, Vector3(0, .085, .29)); Forge.put(s, Forge.box(.022, .012, .012, .003), "gun", Vector3(0, .083, -.05))
	for i in 3: Forge.put(s, Forge.box(.044, .02, .012, .003), "black", Vector3(0, .056, .2 + i * .028), Vector3(-.4, 0, 0))
	Forge.put(n, Forge.lathe([[-.1, .014], [.165, .014], [.165, .018], [.2, .018], [.2, .009], [.12, .009]], 28), "steel", Vector3(0, .05, .15))
	Forge.put(n, Forge.sweep([Vector3(0, -.028, .03), Vector3(0, -.075, .045), Vector3(0, -.078, .085), Vector3(0, -.03, .1)], .005, 10), "gun")
	Forge.put(Forge.hub(n, "Hammer", Vector3(0, .05, -.075)), Forge.plate([[-.012, -.02], [.012, -.02], [.01, .012], [-.024, .024], [-.03, .012], [-.01, .006]], .012, .003), "steel")
	n.set_meta("tip", .36); n.scale = Vector3.ONE * 1.12
static func judge(n: Node3D) -> void:
	Forge.put(n, Forge.plate([[-.09, .055], [-.075, .0], [-.05, -.03], [.0, -.035], [.17, -.035], [.17, -.01], [-.01, -.01], [-.01, .1], [.17, .1], [.17, .125], [-.05, .125], [-.075, .09]], .06, .012), "navy")
	Forge.put(n, Forge.plate([[-.09, .035], [-.045, -.03], [-.07, -.12], [-.095, -.19], [-.16, -.2], [-.165, -.13], [-.125, -.04]], .052, .018), "walnut")
	for x in [-.027, .027]: Forge.put(n, Forge.ball(.014, Vector3(.35, 1, 1), 18), "brass", Vector3(x, -.07, -.098))
	Forge.put(n, Forge.plate([[.16, .035], [.16, .13], [.5, .122], [.52, .1], [.52, .062], [.42, .035], [.3, .005], [.16, -.03]], .042, .012), "navy")
	Forge.put(n, Forge.lathe([[.2, .026], [.53, .026], [.54, .03], [.56, .03], [.565, .026], [.565, .015], [.4, .015]], 36), "brass", Vector3(0, .085, 0))
	for i in 5: Forge.put(n, Forge.box(.018, .014, .032, .004), "brass", Vector3(0, .137, .2 + i * .06))
	Forge.put(n, Forge.plate([[0, 0], [.05, 0], [.04, .03], [.028, .034]], .01, .003), "g_amber", Vector3(0, .13, .48))
	var c := Forge.hub(n, "Drum", Vector3(0, .045, .08))
	Forge.put(c, Forge.lathe([[-.07, 0], [-.07, .05], [-.062, .058], [.055, .058], [.07, .046], [.07, 0]], 48), "chrome")
	for i in 6: var a := i * TAU / 6; Forge.put(c, Forge.vase([[-.03, .001], [-.01, .013], [.05, .015], [.075, .013]], 14, 14, 1.3), "black", Vector3(cos(a) * .058, sin(a) * .058, 0), Vector3(0, 0, a)); Forge.put(c, Forge.lathe([[-.078, 0], [-.078, .0135], [-.068, .0135]], 18), "brass", Vector3(cos(a + .52) * .036, sin(a + .52) * .036, 0))
	Forge.put(Forge.hub(n, "Hammer", Vector3(0, .085, -.065)), Forge.plate([[-.015, -.03], [.018, -.03], [.016, .02], [-.012, .04], [-.045, .05], [-.05, .036], [-.018, .018]], .018, .005), "brass")
	Forge.put(n, Forge.sweep([Vector3(0, -.03, .02), Vector3(0, -.095, .035), Vector3(0, -.098, .09), Vector3(0, -.035, .115)], .007, 12), "navy"); n.set_meta("tip", .6); n.scale = Vector3.ONE * 1.25
static func leech(n: Node3D) -> void:
	Forge.put(n, Forge.sweep([Vector3(0, -.2, -.1), Vector3(0, -.09, -.05), Vector3(0, .0, -.02), Vector3(0, .05, .12), Vector3(0, .045, .3)], func(t: float) -> float: return .034 + .012 * sin(t * 9) + .01 * sin(t * PI), 26, 80), "chitin")
	for i in 7: var z := -.02 + i * .05; Forge.put(n, Forge.horn(Vector3(0, .07, z), Vector3(0, .115, z - .02), Vector3(0, .125, z - .07), .014 - i * .001), "bone")
	var s := Forge.hub(n, "Sac", Vector3(0, .015, .09)); Forge.put(s, Forge.lump(.075, Vector3(.85, .75, 1.25), .22, 5), "g_blood", Vector3(0, -.045, 0))
	for i in 5: var a := -.9 + i * .45; Forge.put(s, Forge.sweep([Vector3(sin(a) * .03, .03, -.09), Vector3(sin(a) * .078, -.05 - cos(a) * .035, 0), Vector3(sin(a) * .025, .01, .1)], .0055, 8, 24), "gut")
	for i in 3:
		var a := i * TAU / 3 + PI / 2; var j := Forge.hub(n, "Jaw%d" % i, Vector3(cos(a) * .025, .045 + sin(a) * .025, .3), Vector3(0, 0, a - PI / 2)); Forge.put(j, Forge.sweep([Vector3(0, 0, -.02), Vector3(0, .045, .04), Vector3(0, .03, .1), Vector3(0, -.012, .14)], func(t: float) -> float: return .021 * pow(1 - t, .6) + .001, 14, 26), "bone")
		for k in 3: Forge.put(j, Forge.horn(Vector3(0, .032, .035 + k * .025), Vector3(0, .012, .04 + k * .025), Vector3(0, -.006, .036 + k * .025), .005), "ivory")
	Forge.put(n, Forge.ball(.022, Vector3(1, 1, 1.4)), "flesh", Vector3(0, .045, .31)); for x in [-.036, .036]: Forge.put(n, Forge.ball(.012), "g_lime", Vector3(x, .07, .24))
	Forge.put(n, Forge.sweep([Vector3(.01, -.03, .1), Vector3(.07, -.09, .02), Vector3(.05, -.15, -.09), Vector3(.0, -.17, -.1)], .008, 10), "flesh"); n.set_meta("tip", .42); n.scale = Vector3.ONE * 1.3
static func shotgun(n: Node3D) -> void:
	# the scanned gun is one lump: cut the forend, its action bars and the bolt free so they can slide
	var src: ArrayMesh = load("res://models/gun_shotgun.res"); var x := Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * .0092), Vector3(0, .04, .1))
	var cut := split(src, func(k: int, c: Vector3) -> bool: return k == 0 and c.z < -20 or k == 1 or k == 2)
	for i in 2:
		var m := MeshInstance3D.new(); m.mesh = cut[i]; m.transform = x
		if i == 0: Forge.hub(n, "Forend").add_child(m)
		else: n.add_child(m)
	n.set_meta("tip", .82)
## Two meshes: the triangles that pass the test, and the rest.
static func split(src: ArrayMesh, test: Callable) -> Array:
	var out := [ArrayMesh.new(), ArrayMesh.new()]
	for k in src.get_surface_count():
		var a := src.surface_get_arrays(k); var v: PackedVector3Array = a[0]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var q := [PackedInt32Array(), PackedInt32Array()]
		for i in range(0, ix.size(), 3):
			var c := (v[ix[i]] + v[ix[i + 1]] + v[ix[i + 2]]) / 3; var w := 0 if test.call(k, c) else 1
			for j in 3: q[w].append(ix[i + j])
		for w in 2:
			if q[w].is_empty(): continue
			var b := a.duplicate(); b[Mesh.ARRAY_INDEX] = q[w]; out[w].add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b); out[w].surface_set_material(out[w].get_surface_count() - 1, src.surface_get_material(k))
	return out
# ---------------------------------------------------------------- the basics
static func nine(n: Node3D) -> void:
	Forge.put(n, Forge.plate([[-.06, .02], [-.05, -.02], [-.085, -.15], [-.02, -.165], [.015, -.035], [.06, -.04], [.075, -.075], [.085, -.07], [.09, -.02], [.2, -.015], [.205, .02]], .032, .007), "black")
	for x in [-.0175, .0175]:
		for i in 6: Forge.put(n, Forge.box(.003, .004, .04, .001), "gun", Vector3(x, -.05 - i * .017, -.032 - i * .0045), Vector3(.2, 0, 0))
	var s := Forge.hub(n, "Slide"); Forge.put(s, Forge.plate([[-.07, .02], [.21, .02], [.215, .03], [.215, .062], [.205, .07], [-.065, .07], [-.07, .06]], .034, .006), "gun")
	for i in 6: Forge.put(s, Forge.box(.037, .036, .004, .001), "black", Vector3(0, .045, -.052 + i * .009))
	Forge.put(s, Forge.box(.018, .004, .05, .001), "steel", Vector3(.008, .0695, .06)); Forge.put(s, Forge.box(.005, .012, .008, .001), "white", Vector3(0, .075, .195)); Forge.put(s, Forge.box(.022, .01, .009, .002), "black", Vector3(0, .074, -.05))
	Forge.put(n, Forge.lathe([[0, .01], [.06, .01], [.06, .006], [0, .006]], 24), "steel", Vector3(0, .046, .165)); Forge.put(n, Forge.sweep([Vector3(0, -.02, .015), Vector3(0, -.068, .03), Vector3(0, -.07, .07), Vector3(0, -.02, .085)], .004, 10), "black")
	Forge.put(n, Forge.box(.026, .022, .06, .005), "black", Vector3(0, -.03, .15)); Forge.put(n, Forge.ball(.007, Vector3(1, 1, .5), 14), "g_white", Vector3(0, -.03, .182)); n.set_meta("tip", .24); n.scale = Vector3.ONE * 1.25
static func rattler(n: Node3D) -> void:
	Forge.put(n, Forge.lathe([[-.2, 0], [-.2, .034], [-.19, .038], [.2, .038], [.21, .03], [.21, 0]], 32), "gun", Vector3(0, .035, 0)); Forge.put(n, Forge.plate([[-.12, .02], [-.12, -.035], [.15, -.035], [.17, .02]], .05, .008), "black")
	Forge.put(n, Forge.lathe([[0, .024], [.2, .024], [.2, .028], [.23, .028], [.23, .012], [.05, .012]], 28), "steel", Vector3(0, .035, .2))
	for i in 5: for a in 4: Forge.put(n, Forge.ball(.0085, Vector3(1, 1, 1.3), 10), "black", Vector3(cos(a * PI / 2 + .78) * .021, .035 + sin(a * PI / 2 + .78) * .021, .235 + i * .035))
	Forge.put(n, Forge.plate([[-.02, 0], [-.045, -.13], [.01, -.14], [.03, 0]], .036, .01), "black", Vector3(0, -.03, -.05))
	Forge.put(n, Forge.plate([[-.025, 0], [-.03, -.26], [.02, -.265], [.025, 0]], .026, .005), "steel", Vector3(0, -.03, .12)); Forge.put(n, Forge.box(.036, .05, .07, .006), "gun", Vector3(0, -.05, .12))
	for x in [-.02, .02]: Forge.put(n, Forge.sweep([Vector3(x, .03, -.18), Vector3(x, .02, -.3), Vector3(x, -.0, -.42), Vector3(x * .6, -.09, -.43)], .006, 10), "steel")
	Forge.put(n, Forge.box(.05, .02, .012, .004), "black", Vector3(0, -.09, -.43)); var b := Forge.hub(n, "Bolt", Vector3(0, .035, .05)); Forge.put(b, Forge.rod(.009, .05), "chrome", Vector3(.052, 0, 0), Vector3(0, PI / 2, 0)); Forge.put(b, Forge.ball(.014, Vector3.ONE, 16), "chrome", Vector3(.078, 0, 0))
	Forge.put(n, Forge.box(.008, .024, .01, .002), "steel", Vector3(0, .075, .19)); Forge.put(n, Forge.box(.024, .018, .012, .003), "steel", Vector3(0, .075, -.12)); n.set_meta("tip", .46); n.scale = Vector3.ONE * 1.15
static func carbine(n: Node3D) -> void:
	Forge.put(n, Forge.plate([[-.12, .06], [-.12, .0], [-.06, -.035], [.12, -.035], [.16, -.01], [.16, .065], [.13, .075], [-.1, .075]], .05, .008), "gun"); Forge.put(n, Forge.plate([[-.13, .055], [-.4, .05], [-.43, .055], [-.44, -.09], [-.4, -.1], [-.3, -.03], [-.13, .005]], .042, .012), "olive"); Forge.put(n, Forge.box(.046, .16, .018, .005), "black", Vector3(0, -.02, -.44))
	Forge.put(n, Forge.plate([[-.02, 0], [-.05, -.12], [.0, -.13], [.03, 0]], .036, .01), "olive", Vector3(0, -.03, -.05))
	var mg := Forge.plate([[-.03, 0], [-.025, -.09], [.0, -.18], [.055, -.17], [.035, -.09], [.035, 0]], .028, .005); Forge.put(n, mg, "steel", Vector3(0, -.03, .09)); for i in 3: Forge.put(n, Forge.box(.031, .005, .05, .001), "gun", Vector3(0, -.075 - i * .04, .096 + i * .012), Vector3(.25, 0, 0))
	Forge.put(n, Forge.plate([[0, .0], [.28, .008], [.28, .058], [0, .066]], .056, .014), "olive", Vector3(0, 0, .165)); for x in [-.029, .029]: for i in 5: Forge.put(n, Forge.box(.004, .012, .032, .002), "black", Vector3(x, .036, .2 + i * .05))
	for i in 14: Forge.put(n, Forge.box(.026, .009, .011, .001), "black", Vector3(0, .081, -.09 + i * .02))
	Forge.put(n, Forge.lathe([[0, .013], [.16, .013], [.16, .019], [.24, .019], [.24, .008], [.1, .008]], 26), "steel", Vector3(0, .035, .44)); for i in 3: for x in [-.017, .017]: Forge.put(n, Forge.box(.006, .01, .013, .002), "black", Vector3(x, .035, .615 + i * .02))
	Forge.put(n, Forge.plate([[0, 0], [.04, 0], [.026, .055], [.014, .055]], .014, .003), "gun", Vector3(0, .045, .47)); Forge.put(n, Forge.lathe([[-.05, 0], [-.05, .022], [.05, .022], [.055, .017], [.055, 0]], 28), "black", Vector3(0, .115, .04)); Forge.put(n, Forge.ball(.016, Vector3(1, 1, .2), 18), "g_red", Vector3(0, .115, -.008))
	var b := Forge.hub(n, "Bolt", Vector3(.027, .045, .02)); Forge.put(b, Forge.box(.006, .022, .07, .002), "chrome"); Forge.put(b, Forge.box(.022, .01, .014, .003), "gun", Vector3(.012, .0, -.02)); Forge.put(n, Forge.sweep([Vector3(0, -.03, .0), Vector3(0, -.07, .012), Vector3(0, -.07, .045), Vector3(0, -.03, .055)], .004, 10), "gun"); n.set_meta("tip", .69); n.scale = Vector3.ONE * 1.08
static func thumper(n: Node3D) -> void:
	Forge.put(n, Forge.plate([[-.1, .05], [-.32, .02], [-.4, .015], [-.41, -.11], [-.37, -.115], [-.24, -.05], [-.1, -.045]], .05, .018), "walnut"); Forge.put(n, Forge.box(.054, .135, .024, .008), "rust", Vector3(0, -.048, -.41))
	Forge.put(n, Forge.plate([[-.11, .06], [-.11, -.05], [.03, -.06], [.09, -.05], [.09, -.015], [.03, .0], [.02, .06]], .06, .01), "steel"); Forge.put(n, Forge.plate([[0, 0], [-.05, -.11], [.0, -.12], [.045, 0]], .042, .014), "walnut", Vector3(0, -.045, -.08))
	Forge.put(n, Forge.sweep([Vector3(0, -.05, -.02), Vector3(0, -.095, .0), Vector3(0, -.095, .04), Vector3(0, -.055, .06)], .006, 10), "steel")
	var b := Forge.hub(n, "Barrel", Vector3(0, -.03, .08)); Forge.put(b, Forge.lathe([[-.055, .05], [-.055, .064], [-.03, .068], [.3, .062], [.31, .068], [.34, .068], [.34, .05], [0, .046]], 44), "gun", Vector3(0, .055, 0)); Forge.put(b, Forge.plate([[0, 0], [.2, .0], [.19, .03], [.02, .034]], .06, .014), "walnut", Vector3(0, -.035, .05))
	Forge.put(b, Forge.plate([[0, 0], [.03, 0], [.022, .05], [.006, .05]], .02, .003), "steel", Vector3(0, .118, .27)); Forge.put(Forge.hub(b, "Shell", Vector3(0, .055, -.05)), Forge.lathe([[-.012, 0], [-.012, .048], [-.004, .048], [-.004, .044], [.07, .044], [.09, .036], [.11, .0]], 28), "brass")
	Forge.put(n, Forge.lathe([[-.036, 0], [-.036, .016], [.036, .016], [.036, 0]], 24), "chrome", Vector3(0, -.03, .08), Vector3(0, PI / 2, 0)); Forge.put(Forge.hub(n, "Lever", Vector3(0, .062, -.04)), Forge.box(.018, .01, .07, .004), "chrome", Vector3(0, .004, -.02)); n.set_meta("tip", .44); n.scale = Vector3.ONE * 1.12
# ---------------------------------------------------------------- automatics
static func ripsaw(n: Node3D) -> void:
	Forge.put(n, Forge.plate([[-.28, .06], [-.28, -.05], [-.23, -.09], [-.1, -.02], [.18, -.03], [.3, -.075], [.42, -.075], [.42, -.03], [.46, .0], [.46, .05], [.3, .085], [-.1, .1]], .075, .014), "yellow")
	for x in [-.041, .041]: for i in 4: Forge.put(n, Forge.plate([[0, 0], [.03, 0], [.055, .07], [.025, .07]], .004, .001), "black", Vector3(x, .0, -.08 + i * .06))
	Forge.put(n, Forge.plate([[-.04, 0], [-.06, -.13], [.0, -.14], [.02, -.02]], .045, .012), "black", Vector3(0, -.02, -.03)); Forge.put(n, Forge.plate([[0, 0], [-.01, -.11], [.03, -.115], [.05, 0]], .04, .01), "black", Vector3(0, -.06, .32))
	for x in [-.055, .055]: Forge.put(n, Forge.plate([[0, -.018], [.34, -.018], [.37, 0], [.34, .018], [0, .018]], .012, .004), "steel", Vector3(x, .035, .38)); Forge.bolts(n, "chrome", .009, [Vector3(x * 1.13, .035, .41), Vector3(x * 1.13, .035, .52), Vector3(x * 1.13, .035, .66)])
	var b := Forge.hub(n, "Blade", Vector3(0, .035, .6)); var d := Forge.put(b, Forge.plate(Forge.disc_outline(.15, 18, .028, .12), .008, .002), "chrome"); d.position = Vector3()
	Forge.put(b, Forge.lathe([[-.016, 0], [-.016, .03], [-.01, .036], [.01, .036], [.016, .03], [.016, 0]], 32), "red", Vector3(), Vector3(0, PI / 2, 0)); for i in 5: var a := i * TAU / 5; Forge.put(b, Forge.ball(.016, Vector3(.4, 1, 1), 14), "black", Vector3(0, sin(a) * .09, cos(a) * .09))
	var k := Forge.hub(n, "Stack", Vector3(0, .13, .02)); for i in 6: Forge.put(k, Forge.plate(Forge.disc_outline(.075, 16, .014, .1), .007, .002), "steel", Vector3(-.032 + i * .013, 0, 0))
	Forge.put(n, Forge.plate([[-.1, -.03], [.1, -.03], [.1, .02], [.06, .09], [-.06, .09], [-.1, .02]], .1, .01), Forge.glass(Color(1, .5, .1)), Vector3(0, .13, .02)); Forge.put(n, Forge.coil(.022, .005, .22, 9), "copper", Vector3(.0, -.055, .02)); Forge.put(n, Forge.rod(.028, .2), "rust", Vector3(0, .015, -.32)); n.set_meta("tip", .78)
static func hornet(n: Node3D) -> void:
	Forge.put(n, Forge.vase([[-.3, .004], [-.27, .045], [-.16, .062], [-.07, .04], [.0, .058], [.13, .07], [.26, .05], [.34, .036]], 40, 70, .8, 1), "chitin", Vector3(0, .03, 0))
	for i in 5: Forge.put(n, Forge.ring([.052, .06, .056, .062, .067][i] * .95, .007), "g_honey", Vector3(0, .03, [-.24, -.19, -.13, .06, .12][i]), Vector3(0, 0, 0)).scale = Vector3(.82, 1, 1)
	for i in 3: var a := i * TAU / 3 + PI / 2; Forge.put(n, Forge.lathe([[0, .013], [.33, .009], [.33, .013], [.36, .013], [.36, .006], [.2, .006]], 22), "gun", Vector3(cos(a) * .024, .03 + sin(a) * .024, .28)); Forge.put(n, Forge.ring(.013, .003, 20), "g_honey", Vector3(cos(a) * .024, .03 + sin(a) * .024, .55))
	for s in [-1, 1]:
		for q in 2:
			var h := Forge.hub(n, "Wing%s%d" % ["L" if s < 0 else "R", q], Vector3(s * .035, .085, .06 - q * .09), Vector3(0, 0, 0)); var L := .2 - q * .05
			Forge.put(h, Forge.grid(18, 12, func(u: float, v: float) -> Vector3: return Vector3(s * u * L, .02 * sin(u * PI) + .004 * sin(v * 20), (v - .5) * .1 * sin(clampf(u * 1.1 + .12, 0, 1) * PI) - u * .09)), wing_mat()); Forge.put(h, Forge.sweep([Vector3(0, 0, .015), Vector3(s * L * .5, .022, .015), Vector3(s * L, .002, -.09)], .004, 8), "black")
		Forge.put(n, Forge.ball(.026, Vector3(.7, 1, 1.3)), "g_amber", Vector3(s * .042, .055, .24)); Forge.put(n, Forge.sweep([Vector3(s * .02, .08, .25), Vector3(s * .05, .13, .32), Vector3(s * .035, .12, .42)], .004, 8), "black")
	Forge.put(n, Forge.plate([[0, 0], [-.03, -.13], [.025, -.14], [.05, 0]], .036, .012), "black", Vector3(0, -.01, -.06)); Forge.put(n, Forge.vase([[-.09, .002], [-.06, .03], [.0, .042], [.05, .035], [.06, .003]], 28, 30), "g_honey", Vector3(0, -.075, .09), Vector3(PI / 2, 0, 0)); n.set_meta("tip", .66)
static func wing_mat() -> StandardMaterial3D: var m := Forge.glass(Color(1, .75, .3), .4); m.cull_mode = BaseMaterial3D.CULL_DISABLED; return m
static func grinder(n: Node3D) -> void:
	var s := Forge.hub(n, "Spin", Vector3(0, 0, .2)); var hot: StandardMaterial3D = Forge.mat("steel").duplicate(); hot.emission_enabled = true; hot.emission = Color(1, .12, .01); hot.emission_energy_multiplier = 0
	for i in 6: var a := i * TAU / 6; Forge.put(s, Forge.lathe([[0, .021], [.5, .021], [.51, .026], [.6, .026], [.6, .013], [.3, .013]], 20), hot, Vector3(cos(a) * .062, sin(a) * .062, 0), Vector3(), "Hot%d" % i)
	for z in [.06, .3, .54]: Forge.put(s, Forge.lathe([[-.016, .02], [-.016, .092], [-.01, .098], [.01, .098], [.016, .092], [.016, .02]], 40), "gun", Vector3(0, 0, z))
	Forge.put(s, Forge.rod(.018, .6), "brass", Vector3(0, 0, .3)); Forge.put(n, Forge.lathe([[-.2, 0], [-.2, .07], [-.17, .11], [-.02, .125], [.0, .135], [.12, .135], [.14, .12], [.2, .12], [.2, .1]], 48), "olive"); for i in 12: var a := i * TAU / 12; Forge.put(n, Forge.box(.018, .012, .1, .004), "black", Vector3(cos(a) * .128, sin(a) * .128, -.08), Vector3(0, 0, a + PI / 2))
	Forge.put(n, Forge.lathe([[-.06, 0], [-.06, .05], [-.045, .058], [.05, .058], [.06, .04], [.06, 0]], 32), "red", Vector3(.1, .1, -.1)); Forge.put(n, Forge.box(.17, .2, .24, .02), "olive", Vector3(-.2, -.1, -.02)); Forge.put(n, Forge.box(.18, .03, .25, .01), "gun", Vector3(-.2, .01, -.02))
	var belt := Forge.hub(n, "Belt"); for i in 9: var a := i / 8.0 * 2.0; Forge.put(belt, Forge.lathe([[-.035, .009], [.015, .009], [.02, .006], [.036, .001]], 12), "brass", Vector3(-.2 + sin(a * .9) * .12, .02 + sin(a * 1.5) * .06, .0), Vector3(0, 0, 0))
	Forge.put(n, Forge.sweep([Vector3(0, .12, -.12), Vector3(0, .21, -.1), Vector3(0, .22, .03), Vector3(0, .13, .08)], .016, 14), "black"); n.set_meta("tip", .84)
# ---------------------------------------------------------------- explosives
static func rainmaker(n: Node3D) -> void:
	Forge.put(n, Forge.lathe([[-.02, .085], [0, .1], [.05, .1], [.07, .085], [.34, .085], [.36, .1], [.4, .1], [.47, .125], [.485, .125], [.485, .105], [.38, .078], [.05, .07]], 48), "teal", Vector3(0, .04, .16)); for i in 8: var a := i * TAU / 8; Forge.put(n, Forge.box(.012, .016, .24, .004), "brass", Vector3(cos(a) * .088, .04 + sin(a) * .088, .36), Vector3(0, 0, a - PI / 2))
	var d := Forge.hub(n, "Drum", Vector3(0, .02, .04)); Forge.put(d, Forge.lathe([[-.1, 0], [-.1, .1], [-.085, .125], [.085, .125], [.1, .11], [.1, 0]], 48), "gun")
	for i in 5: var a := i * TAU / 5; Forge.put(d, Forge.lathe([[-.115, 0], [-.115, .034], [-.1, .034]], 24), "brass", Vector3(cos(a) * .075, sin(a) * .075, 0)); Forge.put(d, Forge.lathe([[-.118, 0], [-.118, .01], [-.11, .01]], 16), "g_amber", Vector3(cos(a) * .075, sin(a) * .075, 0)); Forge.put(d, Forge.vase([[-.07, .001], [-.05, .02], [.05, .02], [.07, .001]], 14, 16), "black", Vector3(cos(a + .63) * .122, sin(a + .63) * .122, 0))
	Forge.put(n, Forge.plate([[-.08, .06], [-.34, .05], [-.4, .07], [-.42, -.07], [-.36, -.08], [-.2, -.02], [-.08, -.03]], .05, .016), "walnut"); Forge.put(n, Forge.box(.056, .15, .02, .006), "brass", Vector3(0, -.002, -.415)); Forge.put(n, Forge.plate([[0, 0], [-.04, -.13], [.015, -.14], [.045, 0]], .044, .014), "walnut", Vector3(0, -.06, -.08))
	var r := Forge.hub(n, "Sight", Vector3(.0, .14, .1)); Forge.put(r, Forge.plate([[-.01, 0], [.02, 0], [.015, .11], [-.005, .11]], .035, .004), "brass"); Forge.put(r, Forge.ring(.022, .004, 24), "g_amber", Vector3(0, .125, .005)); Forge.put(n, Forge.rod(.018, .2), "steel", Vector3(0, -.085, .33)); n.set_meta("tip", .68)
static func limpet(n: Node3D) -> void:
	Forge.put(n, Forge.plate([[-.22, .02], [-.2, -.05], [-.08, -.05], [.1, -.075], [.35, -.05], [.38, .02], [.33, .09], [.0, .11], [-.14, .09]], .11, .03), "violet")
	Forge.put(n, Forge.lathe([[0, .05], [.12, .062], [.15, .075], [.2, .075], [.2, .06], [.08, .045]], 40), "gun", Vector3(0, .02, .36), Vector3(), "Cup"); for i in 4: var a := i * TAU / 4 + PI / 4; var j := Forge.hub(n, "Claw%d" % i, Vector3(cos(a) * .07, .02 + sin(a) * .07, .53), Vector3(0, 0, a - PI / 2)); Forge.put(j, Forge.sweep([Vector3(0, 0, -.03), Vector3(0, .03, .03), Vector3(0, .012, .08), Vector3(0, -.025, .1)], func(t: float) -> float: return .012 * (1.1 - t), 10), "chrome")
	Forge.put(Forge.hub(n, "Load", Vector3(0, .02, .54)), mine_mesh(), "gun"); Forge.put(n.get_node("Load"), Forge.ball(.02, Vector3(1, 1, .5)), "g_pink", Vector3(0, 0, .035))
	var h := Forge.hub(n, "Hopper", Vector3(0, .15, .04)); for i in 7: var a := i * TAU / 6; var o := Vector3(cos(a) * .06, 0, sin(a) * .06) if i < 6 else Vector3(); Forge.put(h, Forge.lump(.03, Vector3(1, .8, 1), .1, i), "gun", o); Forge.put(h, Forge.ball(.009), "g_pink", o + Vector3(0, .026, 0))
	Forge.put(n, Forge.grid(14, 40, func(u: float, v: float) -> Vector3: return Vector3(cos(-v * TAU) * sin(u * PI / 2) * .105, cos(u * PI / 2) * .085, sin(-v * TAU) * sin(u * PI / 2) * .105)), Forge.glass(Color(1, .15, .6), .22), Vector3(0, .125, .04)); Forge.put(n, Forge.ring(.105, .012), "chrome", Vector3(0, .125, .04), Vector3(PI / 2, 0, 0))
	for x in [-.058, .058]: for i in 3: Forge.put(n, Forge.box(.006, .016, .06, .003), "g_pink", Vector3(x, .04 - i * .03, .2 + i * .02), Vector3(.25, 0, 0))
	Forge.put(n, Forge.plate([[0, 0], [-.05, -.13], [.01, -.145], [.05, 0]], .046, .014), "black", Vector3(0, -.035, -.08)); n.set_meta("tip", .62)
static func mine_mesh() -> ArrayMesh: return Forge.lathe([[-.03, 0], [-.03, .05], [-.015, .062], [.0, .062], [.02, .045], [.03, .02], [.03, 0]], 32)
static func sinkhole(n: Node3D) -> void:
	for s in [-1, 1]: Forge.put(n, Forge.sweep([Vector3(s * .02, .0, -.2), Vector3(s * .06, .03, .0), Vector3(s * .15, .04, .2), Vector3(s * .16, .03, .38), Vector3(s * .05, .02, .58)], func(t: float) -> float: return .036 * (1.05 - t * .72), 18, 70), "obsidian"); for i in 4: Forge.put(n, Forge.box(.03, .006, .05, .002), "g_violet", Vector3(s * (.085 + .025 * i - .006 * i * i), .072 - i * .003, .07 + i * .065), Vector3(0, s * .3, 0))
	var c := Forge.hub(n, "Core", Vector3(0, .03, .3)); Forge.put(c, Forge.ball(.052), "black", Vector3(), Vector3(), "Ball"); for i in 3: Forge.put(Forge.hub(c, "Orbit%d" % i, Vector3(), Vector3(i * 1.05, i * .8, 0)), Forge.ring(.075 + i * .014, .0045, 56), ["gold", "g_violet", "chrome"][i]); Forge.put(c.get_node("Orbit%d" % i), Forge.ball(.012), "g_violet", Vector3(.075 + i * .014, 0, 0))
	Forge.put(n, Forge.vase([[-.32, .002], [-.3, .05], [-.2, .065], [-.1, .045], [.02, .05], [.08, .01]], 36, 40, .8, 1), "obsidian", Vector3(0, .01, 0)); for i in 4: Forge.put(n, Forge.ring(.066 - absf(i - 1) * .006, .006), "gold", Vector3(0, .01, -.27 + i * .06)).scale.x = .82
	Forge.put(n, Forge.plate([[0, 0], [-.05, -.13], [.01, -.14], [.05, 0]], .042, .016), "obsidian", Vector3(0, -.02, -.08)); Forge.put(n, Forge.horn(Vector3(0, .05, -.1), Vector3(0, .15, -.06), Vector3(0, .17, .08), .02), "gold"); n.set_meta("tip", .62)
# ---------------------------------------------------------------- heavies
static func crematory(n: Node3D) -> void:
	for x in [-.075, .075]: Forge.put(n, Forge.lathe([[-.26, 0], [-.26, .03], [-.23, .065], [.14, .065], [.19, .035], [.2, .018], [.24, .018], [.24, 0]], 40), "red", Vector3(x, -.07, .02)); Forge.put(n, Forge.ring(.066, .008), "brass", Vector3(x, -.07, -.12)); Forge.put(n, Forge.ring(.066, .008), "brass", Vector3(x, -.07, .08))
	Forge.put(n, Forge.lathe([[-.2, .03], [.1, .03], [.12, .045], [.34, .045], [.36, .03], [.56, .03]], 32), "gun", Vector3(0, .03, 0)); for i in 9: Forge.put(n, Forge.lathe([[-.006, .03], [-.006, .062], [.006, .062], [.006, .03]], 32), "copper", Vector3(0, .03, .14 + i * .022))
	Forge.put(n, Forge.lathe([[0, .03], [.05, .042], [.13, .075], [.15, .075], [.15, .066], [.05, .03]], 40), "rust", Vector3(0, .03, .56)); for i in 10: var a := i * TAU / 10; Forge.put(n, Forge.ball(.009, Vector3.ONE, 10), "black", Vector3(cos(a) * .06, .03 + sin(a) * .06, .655))
	for s in [-1, 1]: Forge.put(n, Forge.sweep([Vector3(s * .075, -.07, .25), Vector3(s * .09, .0, .33), Vector3(s * .03, .02, .4)], .011, 12), "brass"); Forge.put(n, Forge.sweep([Vector3(0, -.03, .3), Vector3(0, -.065, .5), Vector3(0, -.05, .7)], .008, 10), "copper")
	var p := Forge.hub(n, "Pilot", Vector3(0, -.05, .72)); Forge.put(p, Forge.vase([[-.02, .001], [.0, .014], [.03, .008], [.06, .0]], 14, 16), "g_blue"); var v := Forge.hub(n, "Valve", Vector3(0, .1, -.05), Vector3(-PI / 2, 0, 0)); Forge.put(v, Forge.ring(.045, .008), "red"); for i in 3: Forge.put(v, Forge.box(.08, .009, .009, .003), "red", Vector3(), Vector3(0, 0, i * PI / 3)); Forge.put(v, Forge.rod(.01, .06), "brass", Vector3(0, 0, -.02))
	var g := Forge.hub(n, "Needle", Vector3(.062, .085, .05), Vector3(0, 0, 0)); Forge.put(n, Forge.lathe([[-.014, 0], [-.014, .034], [.0, .036], [.0, .029]], 28), "brass", Vector3(.062, .085, .05), Vector3(-PI / 2, 0, 0)); Forge.put(g, Forge.box(.003, .004, .026, .001), "g_red", Vector3(0, .004, .01)); Forge.put(n, Forge.plate([[0, 0], [-.05, -.14], [.0, -.15], [.045, 0]], .042, .014), "leather", Vector3(0, -.03, -.14)); n.set_meta("tip", .74)
static func winter(n: Node3D) -> void:
	Forge.put(n, Forge.plate([[-.24, .07], [-.26, -.03], [-.1, -.06], [.26, -.05], [.32, .0], [.3, .07], [.1, .1], [-.1, .11]], .1, .026), "white"); Forge.put(n, Forge.plate([[-.2, -.02], [.24, -.02], [.22, .02], [-.2, .02]], .112, .006), "navy", Vector3(0, .02, 0))
	Forge.put(n, Forge.lathe([[-.15, 0], [-.15, .04], [-.13, .055], [.13, .055], [.15, .04], [.15, 0]], 36), Forge.glass(Color(.2, .75, 1), .35), Vector3(0, -.08, .06)); var h := Forge.hub(n, "Screw", Vector3(0, -.08, -.07)); Forge.put(h, Forge.coil(.032, .007, .26, 6), "g_cyan"); for z in [-.09, .21]: Forge.put(n, Forge.lathe([[-.02, .05], [-.02, .064], [.02, .064], [.02, .05]], 36), "chrome", Vector3(0, -.08, z))
	Forge.put(n, Forge.lathe([[0, .035], [.3, .024], [.3, .012]], 32), "chrome", Vector3(0, .03, .3)); for i in 6: var a := i * TAU / 6; var pet := Forge.hub(n, "Fin%d" % i, Vector3(cos(a) * .03, .03 + sin(a) * .03, .42), Vector3(0, 0, a - PI / 2)); Forge.put(pet, Forge.plate([[-.06, 0], [.02, .05], [.15, .035], [.19, .0], [.03, .006]], .009, .003), "white"); Forge.put(pet, Forge.plate([[-.02, .012], [.03, .034], [.12, .024]], .012, .002), "g_cyan")
	for i in 9: var a := i * 2.4; var L := .05 + .05 * absf(sin(i * 3.1)); Forge.put(n, Forge.lathe([[0, .013], [L * .7, .01], [L, 0]], 6), Forge.glass(Color(.5, .9, 1), .75), Vector3(cos(a) * .045, .085 + .01 * sin(a), -.16 + i * .045), Vector3(-1.2 + .5 * sin(i * 5.0), cos(a) * .7, 0))
	Forge.put(n, Forge.plate([[0, 0], [-.045, -.13], [.01, -.14], [.05, 0]], .044, .014), "navy", Vector3(0, -.04, -.17)); n.set_meta("tip", .64)
static func sunline(n: Node3D) -> void:
	Forge.put(n, Forge.vase([[-.3, .002], [-.29, .06], [-.2, .085], [-.06, .07], [.02, .045], [.06, .04]], 44, 50, .85, 1), "gold", Vector3(0, .03, 0)); for i in 3: Forge.put(n, Forge.sweep([Vector3(cos(i * TAU / 3) * .06, .03 + sin(i * TAU / 3) * .06, -.05), Vector3(cos(i * TAU / 3 + .5) * .085, .03 + sin(i * TAU / 3 + .5) * .085, .2), Vector3(cos(i * TAU / 3 + 1) * .05, .03 + sin(i * TAU / 3 + 1) * .05, .52)], func(t: float) -> float: return .016 * (1.1 - t * .5), 14), "gold")
	Forge.put(n, Forge.rod(.024, .5), Forge.glass(Color(1, .75, .3), .4), Vector3(0, .03, .27)); Forge.put(n, Forge.rod(.01, .5), "g_white", Vector3(0, .03, .27), Vector3(), "Rod")
	for i in 3: var h := Forge.hub(n, "Lens%d" % i, Vector3(0, .03, .12 + i * .15)); Forge.put(h, Forge.ring(.07 - i * .01, .009), "chrome"); for k in 8: Forge.put(h, Forge.horn(Vector3(cos(k * PI / 4) * (.075 - i * .01), sin(k * PI / 4) * (.075 - i * .01), 0), Vector3(cos(k * PI / 4) * .095, sin(k * PI / 4) * .095, .01), Vector3(cos(k * PI / 4) * .118, sin(k * PI / 4) * .118, .035), .009), "gold")
	Forge.put(n, Forge.ball(.04, Vector3(1, 1, .55)), Forge.glass(Color(1, .6, .2), .5), Vector3(0, .03, .55)); Forge.put(n, Forge.ball(.034), "g_white", Vector3(0, .115, -.18)); Forge.put(n, Forge.ring(.042, .008), "chrome", Vector3(0, .108, -.18), Vector3(PI / 2, 0, 0))
	for x in [-.03, .03]: Forge.put(n, Forge.sweep([Vector3(x, .1, -.24), Vector3(x * 1.8, .13, -.05), Vector3(x * 1.2, .06, .1)], .006, 10), "copper")
	Forge.put(n, Forge.plate([[0, 0], [-.05, -.13], [.01, -.145], [.05, 0]], .044, .016), "leather", Vector3(0, -.03, -.13)); n.set_meta("tip", .6)
static func choir(n: Node3D) -> void:
	Forge.put(n, Forge.plate([[-.27, .05], [-.29, -.03], [-.12, -.07], [.2, -.07], [.27, -.02], [.24, .05], [.0, .075], [-.2, .08]], .13, .022), "walnut"); Forge.put(n, Forge.plate([[-.2, -.02], [.2, -.03], [.18, .015], [-.2, .025]], .138, .004), "gold")
	var b := Forge.hub(n, "Bellows", Vector3(0, -.08, .12)); for i in 7: Forge.put(b, Forge.box(.1 - .012 * (i % 2), .012, .2 - .02 * (i % 2), .004), "red" if i % 2 == 0 else "leather", Vector3(0, -.008 - i * .012, 0))
	Forge.put(b, Forge.box(.11, .01, .21, .003), "brass", Vector3(0, -.092, 0))
	for i in 5: # the pipes, each with its own open mouth
		var x := (i - 2) * .036; var L: float = [.26, .36, .44, .33, .23][i]; var h := Forge.hub(n, "Pipe%d" % i, Vector3(x, .078 + .014 * (2 - absi(i - 2)), .0), Vector3(-.05, (i - 2) * .07, 0))
		Forge.put(h, Forge.lathe([[0, .006], [.04, .015], [.05, .017], [L, .017], [L + .012, .02], [L + .012, .013], [.05, .012]], 26), "brass" if i % 2 else "gold"); Forge.put(h, Forge.box(.018, .004, .022, .002), "black", Vector3(0, .0165, .075)); Forge.put(h, Forge.ring(.018, .003, 24), "copper", Vector3(0, 0, .11))
	var m := Forge.hub(n, "Horn", Vector3(0, .0, .26)); Forge.put(m, Forge.lathe([[0, .03], [.08, .034], [.17, .05], [.25, .085], [.3, .135], [.31, .142], [.312, .134], [.25, .076], [.12, .03]], 60), "gold")
	Forge.put(m, Forge.ring(.108, .014, 50), "gut", Vector3(0, 0, .282)); for i in 14: var a := i * TAU / 14; Forge.put(m, Forge.horn(Vector3(cos(a) * .1, sin(a) * .1, .28), Vector3(cos(a) * .085, sin(a) * .085, .296), Vector3(cos(a) * .066, sin(a) * .066, .3), .01), "ivory")
	Forge.put(m, Forge.sweep([Vector3(0, -.03, .16), Vector3(.0, -.035, .25), Vector3(.01, -.05, .31), Vector3(.015, -.085, .335)], func(t: float) -> float: return .024 * (1.05 - t * .7), 12, 24), "flesh", Vector3(), Vector3(), "Tongue"); Forge.put(m, Forge.ball(.026), "g_red", Vector3(0, 0, .13))
	for x in [-1, 1]: Forge.put(n, Forge.sweep([Vector3(x * .06, .03, -.22), Vector3(x * .085, .09, -.12), Vector3(x * .07, .1, .05), Vector3(x * .05, .02, .27)], .007, 10, 30), "copper")
	Forge.put(n, Forge.plate([[0, 0], [-.045, -.13], [.01, -.145], [.05, 0]], .044, .016), "leather", Vector3(0, -.04, -.17)); n.set_meta("tip", .58)
# ---------------------------------------------------------------- motion
## s: since (time since last shot), n (shots), spin, heat, on (0..1 held trigger), clock
## How far the shotgun's forend is racked, 0 to 1: back hard, a beat, then slammed home.
static func rack(t: float) -> float: return smoothstep(.17, .28, t) * (1 - smoothstep(.36, .46, t))
## How far the Thumper is broken open, and where its loading hand is: 0 on the forend, 1 at the belt, 2 at the breech.
static func broke(t: float) -> float: return smoothstep(.16, .3, t) * (1 - smoothstep(.9, 1.0, t))
## Where the hands hold each gun, in the gun's own space.
const GRIP := {nine = Vector3(.015, -.1, -.03), shotgun = Vector3(0, -.03, .42), judge = Vector3(.02, -.13, -.09), leech = Vector3(.03, -.06, .08), rattler = Vector3(0, -.13, .14), carbine = Vector3(0, -.03, .33), ripsaw = Vector3(0, -.13, .33), hornet = Vector3(0, -.05, .22), grinder = Vector3(.12, .02, .16), thumper = Vector3(0, -.05, .26), rainmaker = Vector3(0, -.1, .34), limpet = Vector3(0, -.08, .26), sinkhole = Vector3(.1, -.02, .2), crematory = Vector3(0, -.06, .36), winter = Vector3(0, -.14, .22), sunline = Vector3(.04, -.05, .28), choir = Vector3(0, -.13, .2)}
static func left_hand(id: String, s: Dictionary) -> Vector3:
	var h: Vector3 = GRIP.get(id, Vector3(0, -.05, .28)); var t: float = s.since
	if id == "shotgun": h.z -= .1 * rack(t)
	elif id == "thumper":
		h.y -= .1 * broke(t)
		var go := smoothstep(.34, .48, t) * (1 - smoothstep(.84, .96, t)); var load := smoothstep(.56, .7, t)
		h = h.lerp(Vector3(.2, -.32, -.12).lerp(Vector3(.02, .04, -.03), load), go)
	return h
static func right_hand(id: String) -> Vector3: return {shotgun = Vector3(0, -.06, .03), grinder = Vector3(0, .17, -.05), rattler = Vector3(0, -.09, -.06), carbine = Vector3(0, -.09, -.07)}.get(id, Vector3(-.005, -.1, -.06))
static func ex(t: float, k: float) -> float: return exp(-t * k) if t >= 0 else 0.0
static func move(n: Node3D, id: String, s: Dictionary, d: float) -> void:
	var t: float = s.since; var c: float = s.clock
	match id:
		"nine": n.get_node("Slide").position.z = -.06 * ex(t, 26)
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
		"leech":
			var p := pow(maxf(0, sin(c * 5)), 6) * .1; n.get_node("Sac").scale = Vector3.ONE * (1 + p + .32 * ex(maxf(0, t - .08), 7) - .35 * ex(t, 30)); for i in 3: n.get_node("Jaw%d" % i).rotation.x = -.12 - .85 * ex(t, 9) - .05 * sin(c * 3 + i)
		"ripsaw": var b: Node3D = n.get_node("Blade"); b.rotation.x -= d * (10 + 60 * s.on); b.scale = Vector3.ONE * clampf(t / .11, .02, 1); n.get_node("Stack").rotation.x += d * 9 * ex(t, 10); n.get_node("Stack").position.x = .013 * ex(t, 20)
		"hornet":
			for q in 2: for w in ["L", "R"]: n.get_node("Wing%s%d" % [w, q]).rotation.z = (1 if w == "R" else -1) * (.35 - .25 * (1 - s.on) + sin(c * 95 + q * 2) * .55 * s.on)
		"grinder":
			n.get_node("Spin").rotation.z += d * 48 * s.spin; n.get_node("Belt").position.y = .012 * sin(c * 90) * s.on
			(n.get_node("Spin/Hot0") as MeshInstance3D).material_override.emission_energy_multiplier = pow(s.heat, 2) * 5
		"rainmaker": var k := clampf((t - .25) / .4, 0, 1); n.get_node("Drum").rotation.z = (s.n - 1 + ease(k, -3)) * TAU / 5; n.get_node("Drum").position.z = .04 - .05 * sin(k * PI); n.get_node("Sight").rotation.x = -1.3 * ex(t, 3.5)
		"limpet": n.get_node("Load").scale = Vector3.ONE * clampf((t - .1) * 7, .01, 1); n.get_node("Hopper").rotation.y += d * 14 * ex(t, 5); for i in 4: n.get_node("Claw%d" % i).rotation.x = -.95 * ex(t, 8)
		"sinkhole":
			var o := n.get_node("Core"); var g := clampf(t / 1.8, 0, 1); o.get_node("Ball").scale = Vector3.ONE * (.05 + g * (1 + .08 * sin(c * 9))); for i in 3: var r: Node3D = o.get_node("Orbit%d" % i); r.rotate_object_local(Vector3(1, 0, 0) if i == 1 else Vector3(0, 1, 0), d * (3 + i + 26 * ex(t, 2))); r.scale = Vector3.ONE * (1 + .6 * ex(t, 5))
		"crematory": n.get_node("Pilot").scale = Vector3(1, 1, 1.1 + .35 * sin(c * 47) + .9 * s.on); n.get_node("Valve").rotation.z = s.on * 4.2; n.get_node("Needle").rotation.y = -2.2 + 3.6 * s.on + .16 * sin(c * 61) * s.on
		"winter": n.get_node("Screw").rotation.z += d * (1.5 + 16 * s.on); for i in 6: n.get_node("Fin%d" % i).rotation.x = -.05 - .55 * s.on - .04 * sin(c * 31 + i) * s.on
		"choir":
			var v := ex(s.since, 5); n.get_node("Bellows").scale.y = 1.0 - .55 * v + .05 * sin(c * 2.0); var h: Node3D = n.get_node("Horn"); h.scale = Vector3(1 + .22 * v, 1 + .22 * v, 1 - .1 * v); h.get_node("Tongue").rotation.x = .25 * sin(c * 44) * v
			for i in 5: n.get_node("Pipe%d" % i).position.z = .055 * maxf(0, sin(c * 9 + i * 1.9)) * maxf(v, .1)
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
		"nine": r.x = -.3 * ex(t, 15); p.z = -.025 * ex(t, 20)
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
	return Transform3D(Basis.from_euler(r), p)
