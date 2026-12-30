extends Node3D
## Carrion Shift: state, camera, level flow, props, pickups, armoury.
const KIT := [
	{id = "med", kind = 0, name = "Field surgery", text = "Back to full health", cost = 120},
	{id = "plate", kind = 0, name = "Armour plates", text = "Fill armour to 100", cost = 200},
	{id = "nade", kind = 0, name = "Frag grenades", text = "Three more. Carrying %d", cost = 150},
	{id = "crate", kind = 0, name = "Ammo crate", text = "Tops up every gun you own", cost = 260},
	{id = "grudge", kind = 0, name = "Old grudge", text = "Your rage meter, full", cost = 220},
	{id = "top", name = "Thicker skin", text = "+25 health. Now %d", cost = 500, grow = 1.6},
	{id = "speed", name = "Leg implants", text = "+6%% speed. Level %d", cost = 450, grow = 1.7},
	{id = "power", name = "Hot loads", text = "+12%% damage. Level %d", cost = 700, grow = 1.6},
	{id = "magnet", name = "Scavenger rig", text = "Wider pickup reach. Level %d", cost = 300, grow = 1.7},
	{id = "vamp", name = "Blood tap", text = "Kills heal a little. Level %d", cost = 900, grow = 1.8},
	{id = "lungs", name = "Third lung", text = "Dash comes back 10%% sooner. Level %d", cost = 400, grow = 1.6},
	{id = "boots", name = "Lead boots", text = "Slam comes back 12%% sooner. Level %d", cost = 450, grow = 1.6},
	{id = "temper", name = "Short fuse", text = "Rage lasts a second longer. Level %d", cost = 600, grow = 1.7}]
const BROOD := [["gnawer", "gnawer", "gnawer", "husk"], ["gnawer", "gnawer", "husk", "skitter"], ["gnawer", "husk", "skitter", "marrow"], ["gnawer", "skitter", "husk", "reaver"], ["gnawer", "skitter", "husk"], ["clerk", "clerk", "clerk", "clerk", "clerk", "stocker"], ["hound", "hound", "hound", "grin", "lurk"], ["gnawer", "husk"], ["gnawer", "gnawer", "husk"], ["gnawer", "skitter"], ["tangle"], ["moth"], ["bather"], ["porter"], ["guest"], [], []]
const WAVES := [
	{gnawer = 9, husk = 8}, {gnawer = 10, husk = 8, skitter = 5, spitter = 1}, {gnawer = 11, husk = 9, skitter = 6, marrow = 5, spitter = 2, reaver = 1}, {gnawer = 12, husk = 9, skitter = 8, marrow = 5, spitter = 2, reaver = 4}, {gnawer = 10}, {clerk = 6, stocker = 1}, {hound = 4, grin = 1, lurk = 1}, {}, {}, {}, {tangle = 1}, {moth = 4}, {bather = 3}, {porter = 1}, {guest = 4}, {}, {}]
## Everything you can start from the title. sector: which entry of Level.THEMES it plays in.
const MODES := [
	{id = "story", name = "Campaign", sector = 8, text = "Fight your way in, down through every floor to the thing at the bottom, and all the way back out. Win it to unlock new game plus."},
	{id = "hold", name = "Holdout", sector = 7, text = "Five people, one generator. Build walls and guns, rest between waves, keep the lights on."},
	{id = "store", name = "Ändlös", sector = 5, text = "The furniture store that never ends. Staff are helpful until closing time. Find the parts of a door and build your way out."},
	{id = "back", name = "The Backrooms", sector = 6, text = "You fell through a wall. Eight levels, from the yellow rooms to whoever owns them. Every one has its own rule. Learn it quickly."},
	{id = "surv", name = "Survival", sector = -1, text = "One arena, endless waves, an armoury in between."}]
const SLOTS := 5
const TALES := {husk = "Husk. Used to work here.", reaver = "Reaver. Hears you breathe.", spitter = "Spitter. Do not stand close when it goes.", brute = "Brute. Knocks first.", gnawer = "Gnawer. Never just one.", skitter = "Skitter. Eight reasons to run.", marrow = "Marrow. The gun is part of him.", matriarch = "The Matriarch. Mother of all this.", maw = "The Gatekeeper. Swallowed the front door.", forkman = "Overtime. Never clocked out.", drain = "The Drain. Everything ends up down there.", stoker = "Meltdown. Hide when he opens up.", voice = "The Understudy. Has been practising people.", firstborn = "The Firstborn. Wants its mother back.", clerk = "Clerk. Burn it, or a colleague will put it back together.", stocker = "Stocker. Heavy items, aisle nine.", hound = "Hound. Do not run.", lurk = "Lurk. It heard that.", grin = "Grin. Do not look away.", tangle = "Tangle. They all wanted out of the same car.", moth = "Moth. Turn that light off.", bather = "Bather. Never got out of the pool.", porter = "Porter. Will take that for you.", guest = "Guest. So glad you could make it.", crush = "The Crush. Everyone who stopped.", landlord = "The Landlord. The door was always him."}
var lib := Lib.new()
var fx := Fx.new()
var sfx := Sfx.new()
var horde := Horde.new()
var player := Player.new()
var ui := Ui.new()
var items := Items.new()
var camp := Camp.new()
var deeds := Deeds.new()
var trip := Trip.new()
var made := Made.new() # maps drawn by hand
var console: Console
var host: Node = null # the map maker, when this is the copy that has one
func maze(i := -2) -> bool: var k := idx if i == -2 else i; return k in [5, 6] or k > 9 # the store and everything in the Backrooms
var mode := "story"
var loop := 0 # how many times this run has been through new game plus
var deep := 1 # floor of the store or the yellow rooms
var slot := 0
var runs: Array = []
var night := false
var shift := 0.0 # seconds left of day or night
var noise := 0.0
var lost := ""
var finds: Array = [] # [pos, node]
var found := 0
var need := 0
var pad := false # last input came from a controller
var pad_id := 0
var pad_aim := Vector2(1, 0)
var want_dash := false
var mark: Horde.Mon
var level: Level
var cam := Camera3D.new()
var env := Environment.new()
var sun := DirectionalLight3D.new()
var state := "title"
var idx := 0
var surv := false
var wave := 0
var focus := Vector3()
var shaken := 0.0
var max_alive := 170
var pain := 1.0
var god := false
var kills := 0
var level_kills := 0
var combo := 0
var combo_t := 0.0
var clock := 0.0
var queue: Array = [] # [time, kind, pos]
var exit_open := false
var nests := 0
var frenzy := 0.0
var boss: Horde.Mon
var slowmo := 0.0
var props: Array = [] # [kind, pos, hp, node, r]
var prop_hash := {}
var drops: Array = [] # [kind, pos, node, value, t]
var bombs: Array = [] # [pos3, vel, r, dmg, fuse, node, impact]
var ups := {top = 0, speed = 0, power = 0, magnet = 0, vamp = 0, lungs = 0, boots = 0, temper = 0}
var saved := {}
var exhibit := 0
var stage := Node3D.new()
var quality := 2
var meshes := {}
var bot := false
var cam_far := 0.0
var shot_dir := ""
var shot_t := 0.0
var shot_n := 0
var part := ""
var elapsed := 0.0
var frames := 0
var move_v := Vector2()
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; get_tree().auto_accept_quit = false
	add_child(sfx)
	camp.g = self; runs.resize(SLOTS); runs.fill({})
	deeds.g = self
	for n in [lib, fx, horde, player, items, camp, deeds]: add_child(n)
	bosses.g = self; story.g = self; chase.g = self; trip.g = self; made.g = self; for n in [bosses, story, chase, trip, made]: add_child(n)
	horde.g = self; player.setup(self); items.setup(self); pad_ui()
	cam.fov = 32; cam.far = 90; cam.near = .3; add_child(cam)
	env.background_mode = Environment.BG_COLOR; env.background_color = Color(.006, .004, .004); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(.5, .48, .55); env.ambient_light_energy = .75
	env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_exposure = 1.25; env.glow_enabled = true; env.glow_intensity = .55; env.glow_bloom = .04; env.glow_hdr_threshold = 1.1
	env.volumetric_fog_enabled = true; env.volumetric_fog_density = .012; env.volumetric_fog_albedo = Color(.8, .75, .7); env.volumetric_fog_length = 50; env.volumetric_fog_ambient_inject = .15
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	sun.rotation = Vector3(-1.05, 2.3, 0); sun.light_energy = .85; sun.light_color = Color(.75, .82, 1); sun.shadow_enabled = true; sun.directional_shadow_max_distance = 60; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sun.shadow_blur = 1.2; sun.light_volumetric_fog_energy = 0; add_child(sun)
	make_meshes()
	add_child(stage)
	ui.setup(self); add_child(ui); console = Console.new(); console.setup(self)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): shot_dir = a.substr(8); bot = true
		if a.begins_with("--part="): part = a.substr(7)
		if a == "--god": god = true
	if ResourceLoader.exists("res://dev/maker.gd") and (OS.has_feature("maker") or OS.get_executable_path().get_file().contains("Map Maker") or "--maker" in OS.get_cmdline_user_args() or part.begins_with("maker")): host = load("res://dev/maker.gd").new(); host.g = self; add_child(host)
	load_save(); deeds.load_(); to_title()
	if bot: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED); DisplayServer.window_set_size(Vector2i(1600, 900)); script_run()
	else: icons()
var bosses := Bosses.new()
var story := Story.new()
var chase := Chase.new()
var leg := 0 # 1 on the way back up
var seeds := {} # the same floors have to be there when you come back
func make_meshes() -> void:
	meshes.tower = Outside.tower(); meshes.coolant = Outside.coolant()
	var st := SurfaceTool.new()
	var barrel := Node3D.new(); Arms.part(barrel, Arms.tube(.36, .95), Arms.steel(Color(.5, .07, .03), .5, .45), Vector3(0, .48, 0))
	for y in [.06, .34, .64, .93]: Arms.part(barrel, Arms.tube(.385, .05), Arms.steel(Color(.2, .19, .18)), Vector3(0, y, 0))
	Arms.part(barrel, Arms.tube(.363, .13), Arms.steel(Color(.9, .6, .05), .1, .5, Color(.9, .45, .02) * .35), Vector3(0, .49, 0)); meshes.barrel = barrel
	var crate := Node3D.new(); Arms.part(crate, Arms.block(.86, .7, .86), Arms.steel(Color(.16, .2, .17), .5, .55), Vector3(0, .37, 0))
	for q in [[.42, .42], [-.42, .42], [.42, -.42], [-.42, -.42]]: Arms.part(crate, Arms.block(.1, .78, .1), Arms.steel(Color(.32, .32, .3)), Vector3(q[0], .39, q[1]))
	for y in [.04, .73]: Arms.part(crate, Arms.block(.95, .07, .95), Arms.steel(Color(.32, .32, .3)), Vector3(0, y, 0))
	Arms.part(crate, Arms.block(.3, .1, .88), Arms.steel(Color(.8, .6, .1), .1, .5, Color(.9, .6, .1) * .4), Vector3(0, .45, 0)); meshes.crate = crate
	var med := Node3D.new(); Arms.part(med, Arms.block(.42, .2, .34), Arms.steel(Color(.9, .9, .88), .1, .4), Vector3(0, .1, 0)); for s in [Vector3(.22, .02, .07), Vector3(.07, .02, .22)]: Arms.part(med, Arms.block(s.x, s.y, s.z), Arms.steel(Color(.9, .03, .03), 0, .4, Color(1, .05, .03)), Vector3(0, .21, 0))
	meshes.med = med
	for k: String in Yard.STORE.keys() + Yard.ROOMS + Yard.BEYOND + ["meatballs", "almond"]: meshes[k] = Yard.make(k)
	var am := Node3D.new(); Arms.part(am, Arms.block(.4, .24, .22), Arms.steel(Color(.22, .26, .13), .4, .5), Vector3(0, .12, 0)); Arms.part(am, Arms.block(.42, .04, .24), Arms.steel(Color(.8, .6, .1), .2, .4, Color(1, .65, .1)), Vector3(0, .2, 0)); meshes.ammo = am
	var ca := Node3D.new(); Arms.part(ca, Arms.block(.2, .05, .12), Arms.steel(Color(.8, .6, .15), .9, .25, Color(1, .65, .1) * .5), Vector3(0, .05, 0)); meshes.cash = ca
	var du := Node3D.new(); Forge.put(du, Forge.ball(.15, Vector3(.85, .7, 1.1)), "gold", Vector3(0, .13, 0)); Forge.put(du, Forge.ball(.095), "gold", Vector3(0, .29, .1)); Forge.put(du, Forge.horn(Vector3(0, .15, -.1), Vector3(0, .19, -.18), Vector3(0, .28, -.22), .06), "gold"); Forge.put(du, Forge.ball(.04, Vector3(1.1, .4, 1.2)), "copper", Vector3(0, .27, .2)); for x in [-1, 1]: Forge.put(du, Forge.ball(.016), "black", Vector3(x * .055, .32, .17)); Forge.put(du, Forge.ball(.09, Vector3(.35, .55, 1)), "gold", Vector3(x * .12, .15, -.02))
	meshes.duck = du
	var tn := Node3D.new(); var up := Vector3(-PI / 2, 0, 0); Forge.put(tn, Forge.lathe([[0, 0], [0, .08], [.02, .092], [.27, .092], [.3, .075], [.305, .07], [.295, 0]], 40), "red", Vector3(), up); Forge.put(tn, Forge.lathe([[.09, .0935], [.19, .0935]], 40), "g_lime", Vector3(), up); Forge.put(tn, Forge.ring(.074, .006), "chrome", Vector3(0, .302, 0), up); Forge.put(tn, Forge.box(.03, .008, .06, .003), "chrome", Vector3(0, .308, .015)); tn.rotation.z = .2
	var th := Node3D.new(); th.add_child(tn); meshes.tin = th
	var hb := Node3D.new(); Forge.put(hb, Forge.box(.42, .2, .24, .015), "olive", Vector3(0, .11, 0)); Forge.put(hb, Forge.box(.44, .025, .26, .006), "black", Vector3(0, .2, 0)); for k in 7: Forge.put(hb, Forge.lathe([[0, .018], [.1, .018], [.13, .012], [.16, 0]], 14), "g_amber" if k % 2 else "g_red", Vector3(-.165 + k * .055, .2, 0), up)
	meshes.hot = hb
	var pl := Node3D.new(); Arms.part(pl, Arms.block(.34, .4, .08), Arms.steel(Color(.25, .4, .5), .7, .3, Color(.1, .4, .7) * .6), Vector3(0, .22, 0)); meshes.plate = pl
	var na := Node3D.new(); Arms.part(na, Arms.tube(.075, .17), Arms.steel(Color(.14, .18, .1), .5, .5), Vector3(0, .1, 0)); Arms.part(na, Arms.tube(.03, .06), Arms.steel(Color(.5, .5, .5)), Vector3(0, .21, 0)); Arms.part(na, Arms.tube(.078, .02), Arms.steel(Color.RED, 0, .4, Color(1, .1, .05)), Vector3(0, .1, 0)); meshes.nade = na
## Armoury pictures, photographed from the real models. Also shows every effect once so nothing stutters later.
func icons() -> void:
	var v := SubViewport.new(); v.size = Vector2i(480, 270); v.own_world_3d = true; v.transparent_bg = true; v.msaa_3d = Viewport.MSAA_4X; add_child(v)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; v.add_child(c)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = .6; e.tonemap_mode = Environment.TONE_MAPPER_ACES; Studio.sky(e); c.environment = e
	for r in [Vector3(-.7, .6, 0), Vector3(-.2, -2.4, 0), Vector3(-1.4, 1.8, 0)]: var s := DirectionalLight3D.new(); s.rotation = r; s.light_energy = 1.4; v.add_child(s)
	for w: Dictionary in Arms.all():
		var n := Arms.build(w); v.add_child(n); Arms.move(n, w.id, {since = 9.0, n = 0, spin = 0.0, heat = 0.0, on = 0.0, up = 1.0, aim = 0.0, clock = 1.3}, .016); Studio.frame(c, n, w); v.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		if not is_inside_tree(): return
		ui.icons[w.id] = ImageTexture.create_from_image(v.get_texture().get_image()); n.free()
	v.queue_free()
	var warm := Node3D.new(); add_child(warm); warm.position = Vector3(focus.x, -.4, focus.z)
	for k: String in Vfx.S: var n := Vfx.node(k, items.mesh.ball if Vfx.S[k][0] == "mesh" else null); warm.add_child(n); n.scale = Vector3.ONE * .02; n.position.y = -.2
	await get_tree().create_timer(.3).timeout
	warm.queue_free()
	if state == "shop": ui.refresh()
	if ui.loadp.visible: ui.list_kit()
## ---------- flow ----------
func clear_level() -> void:
	for k: String in boosts.keys(): wear_off(k)
	for a: Array in props: a[3].queue_free()
	for a: Array in drops: a[2].queue_free()
	for a: Array in bombs: a[5].queue_free()
	for a: Array in finds: a[1].queue_free()
	finds.clear(); found = 0; need = 0; night = false; noise = 0; lost = ""; camp.stop(); bosses.clear(); story.clear(); chase.clear(); trip.clear(); made.clear(); sfx.enter(""); horde.clear(); sfx.tune = 0; sfx.buzz = 0; mood()
	items.reset(); mark = null; props.clear(); drops.clear(); bombs.clear(); prop_hash.clear(); queue.clear(); boss = null
	if level: level.queue_free(); level = null
func to_title() -> void:
	if host: host.show_up(); return
	clear_level(); state = "title"; get_tree().paused = false; Engine.time_scale = 1; sfx.want = 0
	level = Level.new(); add_child(level); level.build(Level.THEMES[4], true, 5, fx.vp.get_texture()); fx.reset(level)
	var c := level.centre(0)
	for i in 34: var p := c + Vector2(randfn(0, 2.2), randfn(0, 2.2)); fx.splat(p.x, p.y, randf_range(.5, 1.5), false, .5)
	fx.chunks(Vector3(c.x, .6, c.y), Vector3.UP, 34, 3.4, false, .055); player.p = Vector2(-50, -50); player.fall = 0; player.torch.visible = false
	for a: Array in player.guns: for n: Node3D in a: n.visible = false
	for n: Node3D in player.relics.values() + player.wears.values(): n.visible = false
	ui.l.cont.visible = not saved.is_empty(); ui.l.cont.val.text = describe(saved); ui.l.load.visible = runs.any(func(r: Dictionary) -> bool: return not r.is_empty()); ui.show_only(ui.title); ui.l.beast.text = TALES.values()[exhibit]
func next_exhibit() -> void: exhibit = (exhibit + 1) % TALES.size(); ui.l.beast.text = TALES.values()[exhibit]; Sfx.play(Horde.KIND[TALES.keys()[exhibit]].cry, -4, Horde.KIND[TALES.keys()[exhibit]].pitch)
func fresh() -> void:
	for k: String in boosts.keys(): wear_off(k)
	player.own = {nine = -1}; player.cur = 0; player.mag = Player.MAG; player.loading = -1.0; player.fury = 0; player.rage = 0; player.exe = {}; player.air = 0; player.land = 0; player.slam_cd = 0; player.cash = 0; player.nades = 3; player.armour = 0; kills = 0
	for k in ups: ups[k] = 0
	player.lit = true; player.gear = []; player.relic = ""; player.relic_cd = 0; player.dress(""); player.kits = {nailer = 1, coil = 0, butcher = 0, lantern = 0, undertaker = 0}; player.tur = "nailer"
	apply(); player.hp = player.top
func apply() -> void: player.top = 100 + 25 * ups.top; player.speed = 5.4 * (1 + .06 * ups.speed); player.power = 1 + .12 * ups.power; player.magnet = 2.6 + 1.1 * ups.magnet
func campaign(i: int) -> void: begin("story", i)
func survival() -> void: begin("surv")
func begin(id: String, at := -1) -> void:
	mode = id; surv = id in ["surv", "hold"]; loop = 0; deep = 1; wave = 0; leg = 0; seeds = {}; saved = {}; fresh()
	if id != "story": player.give("shotgun", 40); player.give("rattler", 200)
	if id == "hold": player.cash = 700
	deeds.equip(player)
	var i := at if at >= 0 else randi() % 4
	if at < 0: for m: Dictionary in MODES: if m.id == id and m.sector >= 0: i = m.sector
	enter(i); keep_run()
## Everything a run is made of, as plain data for a save slot.
func snapshot(i: int) -> Dictionary:
	return {mode = mode, idx = i, leg = leg, seeds = seeds.duplicate(), loop = loop, deep = deep, wave = wave, when = Time.get_datetime_string_from_system(false, true).substr(0, 16), camp = {core = camp.hp, works = camp.keep(), crew = camp.keep_crew()} if camp.on else {}, own = player.own.duplicate(), cash = player.cash, nades = player.nades, armour = player.armour, kills = kills, ups = ups.duplicate(), gear = player.gear.duplicate(), relic = player.relic, wear = player.wear, kits = player.kits.duplicate()}
func keep_run() -> void: saved = snapshot(idx); write_save()
func describe(r: Dictionary) -> String:
	if r.is_empty(): return ""
	var t: String = {surv = "Survival, wave %d" % (int(r.get("wave", 0)) + 1), hold = "Holdout, wave %d" % (int(r.get("wave", 0)) + 1), store = "Ändlös, floor %d" % r.get("deep", 1), back = "Backrooms, " + String(Level.THEMES[clampi(r.get("idx", 6), 0, 16)].name).to_lower()}.get(r.get("mode", "story"), Level.THEMES[clampi(r.get("idx", 0), 0, 9)].name + (", climbing" if r.get("leg", 0) == 1 and r.get("idx", 0) < 4 else ""))
	return t + ("  +%d" % r.loop if r.get("loop", 0) > 0 else "")
func resume() -> void:
	mode = saved.get("mode", "story"); surv = mode in ["surv", "hold"]; loop = saved.get("loop", 0); deep = saved.get("deep", 1); wave = saved.get("wave", 0); leg = saved.get("leg", 0); seeds = saved.get("seeds", {}).duplicate()
	fresh(); player.own = saved.own.duplicate(); player.own.nine = -1; player.cash = saved.cash; player.nades = saved.nades; kills = saved.kills; player.gear = saved.get("gear", []).duplicate(); player.relic = saved.get("relic", ""); player.dress(saved.get("wear", "")); player.kits.merge(saved.get("kits", player.kits), true)
	for id: String in player.own.keys(): if Arms.find(id).is_empty(): player.own.erase(id); player.cash += 1500 # guns from the first version are bought back
	for k in ups: ups[k] = saved.ups.get(k, 0)
	for q: String in player.kits: if player.kits[q] > 0 and player.kits[player.tur] <= 0: player.tur = q
	apply(); player.hp = player.top; player.armour = saved.armour; enter(saved.idx)
func retry() -> void:
	if made.on:
		if made.onto != "":
			host.play_next(made.onto)
		else:
			made.enter(made.orig, made.from)
			if host:
				host.again()
		return
	if saved.is_empty() or saved.get("mode", "story") != mode: begin(mode)
	else: resume()
func enter(i: int) -> void:
	clear_level(); deeds.entered(); idx = i; state = "play"; exit_open = false; level_kills = 0; combo = 0; clock = 0; frenzy = 0; get_tree().paused = false; Engine.time_scale = 1
	var in_ := maze(i); var tale := mode == "story"; horde.hard = (1 + (deep - 1) * (.35 if i == 5 else .15) if in_ else Story.hardness(i, leg) if i != 7 else 1.0) + loop * 1.7; var arena := surv or i == 4
	var sd := randi(); if tale and i < 4: sd = seeds.get(i, sd); seeds[i] = sd
	level = Level.new(); add_child(level); story.up = tale and leg == 1 and i < 4; level.flip = story.up; level.den = Bosses.DEN[i] if tale and i < 4 else ""; air(i in [8, 9]); level.build(Level.THEMES[i], arena, sd, fx.vp.get_texture()); fx.reset(level); level.last_cell = -1
	sfx.enter({10: "park", 11: "pipes", 12: "pools", 13: "waltz", 14: "party", 15: "siren", 16: "park"}.get(i, "")); player.p = level.start; player.sink = level.low(player.p); player.v = Vector2(); player.push = Vector2(); player.fall = 0; player.hurt_t = 0; player.relic_cd = 0; want_dash = false; player.hp = maxf(player.hp, player.top * .5); focus = Vector3(player.p.x, 0, player.p.y)
	nests = 0
	if i == 7: level.nav.core = level.centre(0); player.p = level.centre(0) + Vector2(1.2, 3.0); focus = Vector3(player.p.x, 0, player.p.y)
	if i == 9: ui.l.sector.text = Level.THEMES[9].name; mood(); chase.offer(); return
	if i == 8: story.begin(); mood()
	elif i > 9: trip.furnish()
	elif in_: furnish()
	elif not arena:
		level.seen[0] = true; var o := range(1, 9); o.shuffle(); o.erase(8); o.push_front(8)
		if leg == 0: for k in 3 + int(i > 1) + int(i > 2): horde.add("nest", level.slide(level.spot(o[k], 2.5), 1.6)); nests += 1
		for r in range(0, 9):
			for k in 2 + randi() % 3: prop("barrel", level.spot(r, .9), 25)
			for k in 1 + randi() % 3: prop("crate", level.spot(r, .9), 45)
		if i == 0 and leg == 0: drop("w_shotgun" if not player.own.has("shotgun") else "ammo", player.p + Vector2(2, 1), 36); drop("w_rattler" if not player.own.has("rattler") else "ammo", level.spot(o[5], 1), 200)
		story.begin()
		if i == 1 and leg == 0: drop("w_thumper" if player.own.has("carbine") else "w_carbine", level.spot(o[5], 1), 120 if not player.own.has("carbine") else 8)
	elif i == 7:
		camp.start(saved.get("camp", {})); for k in 14: var q := level.spot(0, 2); if q.distance_to(level.centre(0)) > 11: prop("barrel" if k % 3 else "crate", q, 25)
	else:
		for k in 12: prop("barrel" if k % 3 else "crate", level.spot(0, 2), 25)
		if not surv: boss = bosses.call_up("matriarch", level.goal); exit_open = false; Sfx.play("roar", 3, .55)
	if surv and i != 7: next_wave()
	ui.l.sector.text = (Level.THEMES[i].name if mode != "surv" else "Survival") + (", floor %d" % deep if i == 5 else ", climbing" if story.up else "") + ("  +%d" % loop if loop > 0 else ""); ui.show_only(ui.hud); ui.say(ui.l.sector.text if not surv or i == 7 else "Wave %d" % wave, 2.6); Sfx.play("round", -8)
func next_wave() -> void:
	wave += 1; deeds.clean = true
	if mode == "surv": deeds.best("eye", wave)
	horde.hard = 1 + (wave - 1) * (.27 if camp.on else .22) + loop * 1.7; ui.say("Wave %d" % wave); Sfx.play("round", -8)
	var pool: Array = BROOD[mini(3, wave / 2)]; var n := 24 + wave * 11 if not camp.on else 16 + wave * 11
	for k in n: later(k * maxf(.05, .35 - wave * .02), pool.pick_random())
	for k in wave / 2: later(4 + k * 3, ["spitter", "reaver", "marrow"].pick_random())
	for k in (wave / 3 if camp.on else wave / 4): later(9 + k * 6, "brute")
func later(t: float, kind: String, p := Vector2(-1, 0), room := -1) -> void: queue.append([clock + t, kind, p, room])
func brood() -> String:
	if made.on and not made.rules.kinds.is_empty(): return made.rules.kinds.pick_random()
	if loop > 0 and idx < 5 and randf() < .1 + .05 * loop: return ["reaver", "marrow", "spitter"].pick_random() # the second time round, the worst ones come early
	return BROOD[mini(3, idx + loop) if idx < 4 else idx].pick_random()
## ---------- the store and the yellow rooms ----------
func furnish() -> void:
	var store := idx == 5; need = mini(8, 4 + deep / 2) if store else mini(7, 3 + deep / 2); var o := range(1, 9); o.shuffle()
	for k in need:
		var n := Yard.make("flatpack" if store else "fuse"); add_child(n); var p := level.spot(o[k], 1.2); n.position = Vector3(p.x, 0, p.y); finds.append([p, n])
		var l := OmniLight3D.new(); l.light_color = Color(1, .8, .25) if store else Color(.3, 1, .7); l.omni_range = 4.5; l.light_energy = 3; l.position.y = 1.2; n.add_child(l)
	for r in 9:
		if store:
			for k in 7:
				var id: String = Yard.STORE.keys().pick_random(); prop(id, level.spot(r, 1.1), 40)
				if props.size() > 0 and props[-1][0] == id and props[-1][3].get_node_or_null("Tag") == null:
					var t := Label3D.new(); t.name = "Tag"; t.text = "%s\n$%d" % Yard.STORE[id]; t.font_size = 40; t.outline_size = 14; t.pixel_size = .006; t.billboard = BaseMaterial3D.BILLBOARD_ENABLED; t.position.y = 1.95 if id == "lamp" else 1.35; t.modulate = Color(1, .85, .2); props[-1][3].add_child(t)
		elif randf() < .8: for k in 1 + randi() % 2: prop(Yard.ROOMS.pick_random(), level.spot(r, 1.0), 40)
		if r % 2 == 1: prop("crate", level.spot(r, 1.0), 45)
	night = false; shift = 38.0 if store else 26.0; level.seen[0] = true
	if store: for k in 12 + deep * 2: stray("clerk" if k % 7 else "stocker")
	else: for k in 3 + deep: stray("lurk" if k % 3 == 0 else "hound")
func stray(kind: String, clear := 13.0) -> void:
	for k in 40:
		var p := level.spot(randi() % mini(9, level.rooms.size()), 1.0)
		if p.distance_to(player.p) > clear: horde.add(kind, p, false).mind = randf(); return
## Opening hours, and power cuts.
func hours(d: float) -> void:
	var store := idx == 5; var was := shift; shift -= d; var want := 0.0 if night else 1.0
	if store and not night and was > 6 and shift <= 6: ui.say("The store is closing", 3); items.snd("closing", player.p, -4)
	if shift <= 0:
		night = not night; items.snd("lights_out" if night else "lights_on", player.p, 0); shake(.2)
		if store:
			shift = 30.0 + 3 * deep if night else 38.0; ui.say("Closed. Please leave" if night else "Open again", 2.6)
			if night: for k in 8 + 5 * deep: later(randf_range(1, 20), "stocker" if k % 6 == 5 else "clerk")
			else: for m in horde.mons: m.mad = false
		else:
			shift = 9.0 + deep if night else randf_range(22, 34); deeds.dark(night)
			if night: ui.say("Lights out", 1.6); for k in 1 + deep / 2 + int(randf() < .5): later(.5 + k, "grin")
	level.power = move_toward(level.power, want, d * (1.6 if night else .8)); mood()
	sfx.tune = level.power if store else 0.0; sfx.buzz = level.power if not store else 0.0
	if horde.mons.size() < (10 if store else 4) + deep * 2 and randf() < d * .25: stray(brood())
	for a: Array in finds.duplicate():
		a[1].rotation.y += d; a[1].position.y = .12 * sin(clock * 2.4 + a[0].x)
		if a[0].distance_to(player.p) < 1.5:
			for k in 6: drop("cash", a[0], (50 if store else 65) + 8 * deep) # there are no nests here, so this is where the money is
			finds.erase(a); a[1].queue_free(); found += 1; items.snd("got", player.p, -3); level.built(found / float(need)); ui.say(("Door part %d of %d" if store else "Fuse %d of %d") % [found, need], 1.8)
			for k in 3 + deep: later(.6 + k * .3, brood())
			for m in horde.mons: if m.p.distance_to(player.p) < 9: m.mad = true
			if finds.is_empty(): open_exit()
## Light and colour of the place you are in.
func mood() -> void:
	var s := level.style if level else 0; var k := level.power if level else 1.0
	var dim := .22 if level and story.up and idx == 3 else lerpf(.25, 1, k) if s == 0 else 1.0
	sun.light_energy = [.85 * dim, lerpf(.05, 1.0, k), lerpf(.02, .5, k), .42, .5, .32, .16, .5, .3, lerpf(.12, .75, k), .22, .5][s]; sun.light_color = [Color(.75, .82, 1), Color(1, .97, .9), Color(1, .92, .68), Color(.62, .74, 1), Color(.62, .74, 1), Color(.7, .82, 1), Color(1, .6, .3), Color(.88, 1, .98), Color(1, .72, .45), Color(1, .5, .45).lerp(Color(1, .95, .88), k), Color(1, .3, .2), Color(1, .9, .65)][s]
	env.ambient_light_color = [Color(.5, .48, .55), Color(.8, .8, .8).lerp(Color(.25, .35, .8), 1 - k), Color(.95, .87, .6), Color(.36, .44, .62), Color(.36, .44, .62), Color(.42, .5, .58), Color(.55, .42, .32), Color(.72, .92, .92), Color(.8, .58, .44), Color(.7, .16, .14).lerp(Color(.92, .84, .8), k), Color(.6, .2, .16), Color(.92, .82, .55)][s]; env.ambient_light_energy = [.75 * dim, lerpf(.35, .8, k), lerpf(.12, .7, k), .62, .6, .5, .5, .5, .72, lerpf(.4, .72, k), .55, .7][s]; env.volumetric_fog_density = [.012, .004, .014, .009, .006, .03, .022, .008, .009, .005, .024, .014][s]
	if level and not level.plan.is_empty() and level.airy(): Skies.light(self)
## Under the sky, or under a ceiling.
func air(on: bool) -> void:
	env.background_mode = Environment.BG_SKY if on else Environment.BG_COLOR; env.sky = null if not on else Skies.over(level) if made.on or state == "make" else Outside.sky(); env.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	if on: Outside.sky().sky_material.set_shader_parameter("burn", 0.0)
func ambush(r: int) -> void:
	var k := 0; if story.up and r % 2 == 0: return
	for kind: String in WAVES[idx]:
		for q in int(WAVES[idx][kind] * randf_range(.75, 1.3) * (.7 if story.up else 1.0)): later(.2 + k * .07 + (2.8 if q % 3 == 2 else 0.0), kind, Vector2(-1, 0), r); k += 1
	if idx >= 1 and idx < 5 and (r == 8 or randf() < .13 * idx): later(1.5, "brute", Vector2(-1, 0), r)
	Sfx.play("squeal", -5, .6); Sfx.play("alarm", -20, .8, 6)
func open_exit() -> void:
	if made.on: made.check(); return
	if idx < 4 and clock < 180: deeds.add("crematory")
	exit_open = true; frenzy = 0; level.unlock(); ui.say({5: "Your door is built. Leave", 6: "The lift has power", 4: "She is dead. Get out", 8: "The way in is open"}.get(idx, trip.STOPS[idx].open if idx > 9 else "Get to the lift")); Sfx.play("alarm", -8); Sfx.play("open", -4)
func killed(m: Horde.Mon, how: String) -> void:
	items.killed(m); if player.rage <= 0 and player.hp > 0: player.fury = minf(1, player.fury + .011 * sqrt(m.k.mass) * (1.0 if m.k.mass < 90 else .2))
	kills += 1; level_kills += 1; combo += 1; combo_t = 2.6; deeds.killed(m, how)
	if ups.vamp > 0 and player.hp > 0: player.hp = minf(player.top, player.hp + .5 * ups.vamp * m.k.mass)
	if chase.on:
		player.cash += int(m.k.cash * .8); if m.kind == "firstborn": chase.ended(m)
		return
	if randf() < .42 or m.k.mass > 1.5 or maze(): for i in clampi(int(m.k.cash / 25) + 1, 1, 12): drop("cash", m.p, int(m.k.cash * 2.1 / clampi(int(m.k.cash / 25) + 1, 1, 12)))
	if randf() < .022 or m.kind in ["brute", "stocker", "tangle", "porter"]: drop("med", m.p, 30)
	if randf() < .05 or m.kind in ["brute", "nest"]: drop("ammo", m.p, 1)
	if randf() < .012: drop("plate", m.p, 35)
	if m.kind == "nest":
		nests -= 1; slowmo = .5; horde.blast(m.p, 5, 90, false)
		if nests <= 0 and level.den != "" and not bosses.done: ui.say("Something is guarding the lift", 2.6)
		elif nests <= 0: open_exit()
		else: ui.say("%d nest%s left" % [nests, "" if nests == 1 else "s"])
	if Bosses.WHO.has(m.kind) and m.kind != "matriarch":
		bosses.fell(m); get_tree().create_timer(2.0, true, false, true).timeout.connect(func() -> void: if state == "play" and level and not exit_open: open_exit())
	if m.kind == "matriarch": boss = null; slowmo = 2.2; shake(1); for o: Horde.Mon in horde.mons.duplicate(): if o != m and not o.dead and (not made.on or o.p.distance_to(m.p) < 16): horde.hurt(o, 9999, Vector3(randfn(0, 1), .4, randfn(0, 1)).normalized(), Vector3(o.p.x, 1, o.p.y), "blast")
	if m.kind == "matriarch": get_tree().create_timer(4.5, true, false, true).timeout.connect(func() -> void: if state == "play": open_exit())
func died() -> void:
	slowmo = 1.6; get_tree().create_timer(2.6, true, false, true).timeout.connect(func() -> void: if state == "play" and player.hp <= 0: finish(false))
func finish(won: bool) -> void:
	if made.on: made.over(won); return
	state = "end"; quit_words(); ui.l.endt.text = ("It is quiet now" if mode != "back" else "You are outside") if won else lost if lost != "" else {5: "You work here now", 6: "Nobody will find you"}.get(idx, trip.STOPS[idx].lost if idx > 9 else "You were eaten"); ui.l.endp.text = "%d kill%s%s" % [kills, "" if kills == 1 else "s",  (", all the way down and back out.\n" if mode != "back" else ", eight levels, and a door that\nreally was a door.\n") + "Everything you own comes with you\ninto new game plus." if won else (" in %d waves" % wave if surv else "")]; ui.l.again.cap.text = "Try again" if not won else "New game plus"; ui.show_only(ui.over); Sfx.play("over", -6)
	if won: loop += 1; leg = 0; seeds = {}; deep = 1; saved = snapshot(8 if mode != "back" else 6); write_save()
func to_shop() -> void:
	if surv and not camp.on: deeds.wave_done()
	state = "shop"; for k: String in boosts.keys(): wear_off(k)
	if not camp.on: items.reset(); restock()
	ui.l.shopt.text = "Armoury" if not camp.on else "Osk's crates"; ui.l.next.cap.text = "Back to camp" if camp.on else ("Go inside" if idx == 8 else "To the vehicles" if idx == 0 and leg == 1 else "Climb" if idx == 4 or leg == 1 else "Descend") if mode == "story" else ("Next floor" if mode != "back" else "Meet the owner" if idx == 15 else "Deeper") if not surv else "Wave %d" % (wave + 1); ui.refresh(); ui.show_only(ui.shop); Sfx.play("roundend", -8)
## Between stages: patched up, and one box of ammo for every gun that is not already full.
func restock() -> void:
	player.hp = player.top
	for q: Dictionary in Arms.LIST: var n: int = player.own.get(q.id, -1); if n >= 0 and n < q.ammo: player.own[q.id] = mini(q.ammo, n + q.pack)
func leave_shop() -> void:
	if camp.on: state = "play"; ui.show_only(ui.hud); keep_run(); return
	if surv: state = "play"; ui.show_only(ui.hud); keep_run(); next_wave(); return
	var to := idx + 1
	if mode in ["store", "back"]: deep += 1; to = idx if mode == "store" else Trip.after(idx)
	if mode == "story" and idx == 0 and leg == 0: deeds.add("carbine")
	if mode == "story": var n := Story.after(idx, leg); to = n[0]; leg = n[1]
	if mode == "store": deeds.best("sinkhole", deep)
	saved = snapshot(to); write_save(); enter(to)
## Prices after Osk's discount.
func cut(c: int) -> int: return int(c * .85) if camp.has("haggle") else c
func kit_cost(i: int) -> int: return cut(kit_full(i))
func kit_full(i: int) -> int:
	var k: Dictionary = KIT[i]
	match k.id:
		"med": return 0 if player.hp >= player.top else k.cost
		"plate": return 0 if player.armour >= 100 else k.cost
		"nade": return k.cost
		"crate": return k.cost if player.own.values().any(func(n: int) -> bool: return n >= 0) else 0
		"grudge": return 0 if player.fury >= 1 else k.cost
	return 0 if ups[k.id] >= 6 + 3 * loop else int(k.cost * pow(k.grow, ups[k.id]) / 10) * 10
func kit_now(i: int) -> int:
	match KIT[i].id:
		"nade": return player.nades
		"top": return int(player.top)
	return ups.get(KIT[i].id, 0)
## The exotic guns arrive as you go deeper. Until then the armoury stocks the basics.
func depth() -> int: return 9 if loop > 0 else wave / 2 + (2 if camp.has("market") else 0) if surv else deep if maze() else idx
func locked(w: Dictionary) -> bool: return int(w.get("tier", 0)) > depth() and not (w.group < 4 and player.own.has(w.id))
func buy(id: String) -> void:
	var w := Arms.find(id); var p := player
	if w.is_empty():
		var i := 0; while KIT[i].id != id: i += 1
		var c := kit_cost(i)
		if c <= 0 or p.cash < c: Sfx.play("nope", -10); return
		p.cash -= c
		match id:
			"med": p.hp = p.top
			"plate": p.armour = 100
			"nade": p.nades += 3
			"crate": for q: Dictionary in Arms.LIST: if p.own.get(q.id, -1) >= 0: p.give(q.id, q.pack)
			"grudge": p.fury = 1
			_: ups[id] += 1; apply(); p.hp += 25 if id == "top" else 0
	elif id in p.gear:
		if w.group == 4: p.relic = "" if p.relic == id else id
		else: p.dress("" if p.wear == id else id)
		Sfx.play("open", -8, 1.4); ui.refresh(); return
	else:
		var got: bool = w.group < 4 and p.own.has(id); var c: int = cut(w.refill if got else w.price)
		if p.cash < c or locked(w) or got and p.own[id] < 0: Sfx.play("nope", -10); return
		p.cash -= c
		if w.group < 4:
			p.give(id, w.pack if got else w.ammo)
			if not got: p.cur = Arms.LIST.find(w)
		elif w.group == 5:
			p.kits[id] += 1; p.tur = id
		else:
			p.gear.append(id)
			if w.group == 4: p.relic = id
			else: p.dress(id)
	Sfx.play("cash", -6); ui.refresh()
func set_pause(p: bool) -> void:
	ui.l.psave.visible = not made.on; quit_words()
	if p and state == "play": state = "pause"; ui.show_only(ui.pause)
	elif not p and state == "pause": state = "play"; ui.show_only(ui.hud)
func goal_text() -> String:
	if made.on: return made.goal()
	if camp.on: return "Rest: %d s" % ceili(camp.rest) if camp.rest > 0 else "Wave %d: %d left" % [wave, horde.mons.size() + queue.size()]
	if idx > 9: return trip.goal()
	if idx in [5, 6]: return ("Get to the door" if idx == 5 else "Get to the lift") if exit_open else ("Find door parts: %d of %d" if idx == 5 else "Find fuses: %d of %d") % [found, need]
	if surv: return "%d left" % (horde.mons.size() + queue.size())
	if chase.on: return "Hold them off: %d left" % chase.left() if boss == null and chase.over < 0 else "Kill the Firstborn" if boss else "Away"
	if boss: return "Kill " + ("t" + String(Bosses.WHO[boss.kind].name).substr(1) if String(Bosses.WHO[boss.kind].name).begins_with("The ") else String(Bosses.WHO[boss.kind].name))
	if idx == 4: return "Get to the lift" if exit_open else "Done"
	if idx == 8: return "Go inside" if exit_open else ["Clear the landing zone", "Clear the first yard", "Clear the second yard", "Get to the front door"][story.yard]
	if story.up: return "Hold on: %d s" % ceili(story.hold) if story.hold > 0 else "Climb out" if idx else "Get to the surface"
	if not exit_open and nests <= 0 and level.den != "": return "Get to the lift"
	return "Get to the lift" if exit_open else "Destroy %d nest%s" % [nests, "" if nests == 1 else "s"]
## ---------- save and settings ----------
## Everything the options menu can change, with its defaults.
var opt := {quality = 2, gore = 2, blood = "red", ink = Color(1, .25, .62), full = true, vsync = true, shake = 1.0, rumble = true, assist = 1.0, hard = .9, master = 1.0, music = .8, effects = 1.0, view = 0, wide = .4, look = .5, flip = false, near = .5, tilt = .5, turn = 0.0, text = 0, sight = 0, captions = false, hits = true, numbers = false, arrows = true, keys = {}, pads = {}}
func load_save() -> void:
	if RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU: opt.quality = 0 # a handheld or a thin laptop starts light, until its owner says otherwise
	var c := ConfigFile.new()
	if c.load("user://carrion.cfg") == OK:
		legacy = c.get_value("run", "data", {}); runs[0] = legacy.duplicate(true)
		for k: String in opt: var v: Variant = c.get_value("opt", k, opt[k]); if typeof(v) == typeof(opt[k]): opt[k] = v
		tidy_blood()
	var r := ConfigFile.new()
	if r.load(RUNS) == OK: var L: Array = r.get_value("runs", "slots", []); slot = clampi(r.get_value("runs", "last", 0), 0, SLOTS - 1); for i in SLOTS: runs[i] = L[i] if i < L.size() and L[i] is Dictionary else {}
	saved = runs[slot]
	if part != "": opt.hard = .9
	if part != "" or bot: opt.merge({text = 0, sight = 0, captions = false, hits = true, numbers = false, arrows = true, keys = {}, pads = {}}, true)
	Binds.load_(opt.keys, opt.pads)
	if part != "" or bot: opt.view = 0; opt.wide = .4; opt.near = .5; opt.tilt = .5; opt.turn = 0.0
	eyes = Vector3(opt.near, opt.tilt, opt.turn)
	if part == "" and not bot: apply_opt()
	else: opt.erase("full"); apply_opt()
const RUNS := "user://carrion_runs.cfg" # separate, so older versions of the game keep their own save
var legacy := {}
func write_save() -> void:
	runs[slot] = saved
	if not real(): return
	write_runs(RUNS); write_opt()
## Tests, bots and tool scripts never touch the real saves.
func real() -> bool: return host == null and not made.on and not bot and part == "" and get_tree().get_script() == null
func write_opt() -> void:
	if not real(): return
	var c := ConfigFile.new(); c.set_value("run", "data", legacy)
	for k: String in opt: c.set_value("opt", k, opt[k])
	c.save("user://carrion.cfg")
func write_runs(path: String) -> void: var c := ConfigFile.new(); c.set_value("runs", "slots", runs); c.set_value("runs", "last", slot); c.save(path)
func ink() -> Color:
	for q: Array in Fx.INKS: if q[0] == opt.blood: return q[2]
	return opt.ink
func apply_opt(k := "") -> void:
	if k in ["", "quality"]: set_quality(opt.quality)
	if k in ["", "gore"]: fx.set_gore(opt.gore)
	if k in ["", "blood", "ink"]:
		var c := ink(); fx.set_blood(opt.blood, c); ui.post.material.set_shader_parameter("tide", Vector3(.5, 0, 0) if opt.blood == "red" else Vector3(c.r, c.g, c.b) * .5)
		for n: String in lib.kinds: lib.kinds[n].mat.set_shader_parameter("blood", Color(.45, .01, .008) if opt.blood == "red" else Color(c.r * .75, c.g * .75, c.b * .75))
	if k in ["", "full"] and opt.has("full"): var m := DisplayServer.WINDOW_MODE_FULLSCREEN if opt.full else DisplayServer.WINDOW_MODE_WINDOWED; if DisplayServer.window_get_mode() != m: DisplayServer.window_set_mode(m)
	if k in ["", "vsync"]: DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if opt.vsync else DisplayServer.VSYNC_DISABLED)
	for q in [["master", "Master"], ["music", "Music"], ["effects", "Effects"]]: if k in ["", q[0]]: Sfx.loud(q[1], opt[q[0]])
	rumble = opt.rumble
	if k in ["", "text"]: ui.enlarge()
	if k in ["", "sight"]: Hues.set_(opt.sight); Vfx.recolour(); ui.recolour()
	if k == "rumble" and rumble and pad: Input.start_joy_vibration(pad_id, .5, .6, .2)
## A saved colour that is no longer on the list goes back to red.
func tidy_blood() -> void:
	if opt.blood != "custom" and not Fx.INKS.any(func(q: Array) -> bool: return q[0] == opt.blood): opt.blood = "red"
func set_opt(k: String, v: Variant) -> void: opt[k] = v; apply_opt(k); ui.sync()
func set_quality(q: int) -> void:
	quality = q; lib.hi_range = [0.0, 6.0, 14.0, 40.0][q]; lib.dress(q)
	var v := get_viewport(); var rid := v.get_viewport_rid()
	# Low is for a handheld at 1080p: drawn at two thirds and sharpened back up. High and Ultra spend on light.
	v.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if q == 0 else Viewport.SCALING_3D_MODE_BILINEAR; v.fsr_sharpness = .3; v.scaling_3d_scale = [.67, 1.0, 1.0, 1.0][q]; v.msaa_3d = [0, 0, 1, 2][q]; v.mesh_lod_threshold = [5.0, 2.0, 1.0, .5][q]
	env.ssao_enabled = q >= 2; env.ssil_enabled = q >= 3; env.ssil_intensity = .8; env.ssr_enabled = q >= 2; env.ssr_max_steps = 32 if q == 2 else 64; env.volumetric_fog_enabled = q >= 1; player.torch.shadow_enabled = q >= 1
	RenderingServer.directional_shadow_atlas_set_size([1536, 2048, 4096, 8192][q], q < 2); RenderingServer.viewport_set_positional_shadow_atlas_size(rid, [1024, 2048, 4096, 4096][q], q < 2); var soft: int = [RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_HIGH][q]
	RenderingServer.directional_soft_shadow_filter_set_quality(soft); RenderingServer.positional_soft_shadow_filter_set_quality(soft); RenderingServer.environment_glow_set_use_bicubic_upscale(q >= 2)
## ---------- props, drops, bombs ----------
func prop(kind: String, p: Vector2, hp: float, turn := INF, wide := .5) -> Array:
	if turn == INF and (p.distance_to(level.start) < 3 or level.pool(p)): return []
	var c := Vector2i(floori(p.x / 2), floori(p.y / 2))
	if prop_hash.has(c):
		if turn == INF: return []
		for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]: if not prop_hash.has(c + q): c += q; break
		if prop_hash.has(c): return []
	var n: Node3D = meshes[kind].duplicate(); n.position = Vector3(p.x, 0.0 if kind == "float" else -level.low(p), p.y); n.rotation.y = randf() * TAU if turn == INF else turn; add_child(n); var a := [kind, p, hp, n, wide, c]; props.append(a); prop_hash[c] = a; return a
## Keeps the horde's map up to date with whatever is standing about.
var clutter := -1
func find_way() -> void:
	var n := props.size() * 1000 + camp.works.size(); if camp.on: for w: Dictionary in camp.works: n += int(w.p.x * 7 + w.p.y * 13)
	if n != clutter or level.nav.at < 0:
		clutter = n; var a := []; for q: Array in props: a.append([q[1], q[4], 60])
		if camp.on: for w: Dictionary in camp.works: if w.k != "spike": a.append([w.p, .95 if w.k == "wall" else .45, 45])
		level.nav.clutter(a, level.bad)
	level.nav.now(player.p, player.aim) if level.nav.at < 0 else level.nav.track(player.p, player.aim)
func props_push(p: Vector2, r: float) -> Vector2:
	var c := Vector2i(floori(p.x / 2), floori(p.y / 2))
	var w := 2 if made.on else 1
	for j in range(-w, w + 1): for i in range(-w, w + 1):
		var a: Variant = prop_hash.get(c + Vector2i(i, j))
		if a == null: continue
		var d: Vector2 = p - a[1]; var l := d.length()
		if l < r + a[4] - .05 and l > .01: p = a[1] + d / l * (r + a[4] - .05)
	return p
func props_hit(p: Vector2, u: Vector2, far: float) -> Array:
	var best := []
	for a: Array in props:
		var t: Vector2 = a[1] - p; var l := t.dot(u)
		if l > 0 and l < far and absf(t.cross(u)) < a[4] and (best.is_empty() or l < best[0]): best = [l, a]
	return best
func props_ray(p: Vector2, u: Vector2, far: float, dmg: float) -> void:
	var h := props_hit(p, u, far)
	if not h.is_empty(): prop_hurt(h[1], dmg)
func prop_hurt(a: Array, dmg: float) -> void:
	if a[2] <= 0 or a[2] > 1e8: return
	a[2] -= dmg; var p: Vector2 = a[1]; fx.sparks(Vector3(p.x, .6, p.y), Vector3.UP * .4, 4); Sfx.hit("hit_metal", p, -8)
	if a[2] > 0: return
	props.erase(a); prop_hash.erase(a[5]); a[3].queue_free()
	if made.on and made.tale.broke(a): return
	if a[0] == "coolant": bosses.burst(p)
	elif a[0] == "barrel":
		deeds.bang(); get_tree().create_timer(.07).timeout.connect(barrel.bind(p))
	else:
		Sfx.hit("crush", p, 0); for i in 7: fx.throw_bit(fx.meat, Vector3(p.x, .5, p.y), Vector3(randfn(0, 3), randf_range(2, 5), randfn(0, 3)), randf_range(.06, .16), Color(.1, .12, .1), 0)
		loot(a[0], p)
func barrel(p: Vector2) -> void:
	if not level: return
	horde.blast(p, 4.3, 190); loot("barrel", p)
## What was inside. Everything has its own idea of what people hide in it, and now and then there is something good.
const LOOT := {crate = [1.0, ["ammo", "ammo", "med", "cash", "cash", "plate", "nade", "turret"]], barrel = [.3, ["cash", "nade", "ammo"]], sofa = [.75, ["change"]], armchair = [.6, ["change"]], bed = [.6, ["med", "med", "change"]], drawers = [.7, ["ammo", "plate", "nade", "cash"]], cabinet = [.7, ["ammo", "plate", "cash", "nade"]], telly = [.5, ["ammo", "turret"]], table = [.4, ["med", "cash"]], lamp = [.3, ["ammo"]], plant = [.35, ["cash", "med"]], chair = [.4, ["change", "cash"]]}
var lucky := .09 # chance of a real find
func loot(kind: String, p: Vector2) -> void:
	var q: Array = LOOT.get(kind, [.5, ["cash", "ammo", "med"]])
	if randf() < q[0]: for k in 1 + (randi() % 2 if kind == "crate" else 0):
		var w: String = q[1].pick_random()
		if w == "change": for i in 4 + randi() % 4: drop("cash", p, 12) # down the back of the cushions
		else: drop("t_" + String(player.kits.keys().pick_random()) if w == "turret" else w, p, 40)
	if randf() < lucky: find(["duck", "duck", "duck", "tin", "tin", "hot", "hot", "turret", "turret", "gun"].pick_random(), p)
func find(w: String, p: Vector2) -> void:
	items.board("lucky", Vector3(p.x, .9, p.y), 1.5, .9); items.snd("got", p, -4, 1.3)
	if w == "gun":
		var free: Array = Arms.LIST.filter(func(a: Dictionary) -> bool: return a.has("ammo") and not player.own.has(a.id) and not locked(a))
		if free.is_empty(): w = "duck"
		else: var a: Dictionary = free.pick_random(); drop("w_" + a.id, p, int(a.ammo * .5)); return
	drop("t_" + String(player.kits.keys().pick_random()) if w == "turret" else w, p, 1)
## Things that wear off: twice the damage, or half as fast again.
const BOOST := {hot = ["Hot rounds", "power", 2.0], tin = ["Red tin", "speed", 1.45]}
var boosts := {}
func boost(k: String) -> void:
	if not boosts.has(k): player.set(BOOST[k][1], player.get(BOOST[k][1]) * BOOST[k][2])
	boosts[k] = 10.0; items.snd("hotbox" if k == "hot" else "tin", player.p, -2); ui.say(BOOST[k][0], 1.6)
func wear_off(k: String) -> void: if boosts.erase(k): player.set(BOOST[k][1], player.get(BOOST[k][1]) / BOOST[k][2])
func run_boosts(d: float) -> void:
	for k: String in boosts.keys():
		boosts[k] -= d; if randf() < d * 18: fx.sparks(Vector3(player.p.x, .3 + randf(), player.p.y), Vector3.UP * .5, 1, Color(1, .5, .1) if k == "hot" else Color(.6, 1, .1), 1.5)
		if boosts[k] <= 0: wear_off(k); items.snd("rage_off", player.p, -8, 1.3)
func props_blast(p: Vector2, r: float) -> void:
	for a: Array in props.duplicate(): if p.distance_to(a[1]) < r + .4: prop_hurt(a, 200)
func drop(kind: String, p: Vector2, val: int) -> void:
	var n: Node3D
	if kind.begins_with("w_"): n = Node3D.new(); var g0 := Arms.build(Arms.find(kind.substr(2))); g0.position.y = .35; n.add_child(g0)
	if kind.begins_with("t_"): n = Node3D.new(); var q := Arms.build(Arms.find(kind.substr(2))); q.scale = Vector3.ONE * .42; n.add_child(q)
	if n == null: n = meshes[{5: "meatballs", 6: "almond"}.get(idx, "med" if idx < 10 else "almond") if kind == "med" else kind].duplicate()
	add_child(n); var q := level.slide(p + Vector2(randfn(0, .5), randfn(0, .5)), .3); n.position = Vector3(q.x, .1, q.y); n.rotation.y = randf() * TAU
	if kind != "cash": var l := OmniLight3D.new(); l.omni_range = 2.2; l.light_energy = 1.3; l.position.y = .6; l.light_color = {med = Color(1, .2, .15), ammo = Color(1, .7, .2), plate = Color(.3, .6, 1), nade = Color(1, .5, .2)}.get(kind, Color.WHITE); n.add_child(l)
	drops.append([kind, q, n, val, 0.0])
func run_drops(d: float) -> void:
	var keep := []
	for a: Array in drops:
		a[4] += d; var to: Vector2 = player.p - a[1]; var l := to.length(); var want: bool = player.hp > 0 and not (a[0] == "med" and player.hp >= player.top) and not (a[0] == "plate" and player.armour >= 100)
		if want and a[4] > .35 and l < player.magnet: a[1] += to / maxf(l, .1) * d * (11 - l * 1.5)
		a[2].position = Vector3(a[1].x, .12 + .07 * sin(a[4] * 3) + float(a[2].get_meta("hi", 0.0)), a[1].y); a[2].rotation.y += d * 1.6
		if want and l < .75: take(a); a[2].queue_free()
		elif a[0] == "cash" and a[4] > 40: a[2].queue_free()
		else: keep.append(a)
	drops = keep
func take(a: Array) -> void:
	var k: String = a[0]; var some := int(a[2].get_meta("n", 0)) if a[2] != null else 0 # a handmade map can say how much
	match k:
		"cash": items.pocket(); player.cash += a[3]; Sfx.play("pickup", -15, 1.4, .04)
		"med": player.hp = minf(player.top, player.hp + (some if some > 0 else 35)); Sfx.play("powerup", -8)
		"plate": player.armour = minf(100, player.armour + (some if some > 0 else 35)); Sfx.play("powerup", -8, .8)
		"duck": player.cash += some if some > 0 else 300; items.snd("duck", player.p, 0); ui.say("Golden duck, $%d" % (some if some > 0 else 300), 1.6)
		"tin", "hot": boost(k)
		"nade": player.nades += some if some > 0 else 2; Sfx.play("pickup", -6)
		"ammo":
			var o := player.own.keys().filter(func(x: String) -> bool: return player.own[x] >= 0); Sfx.play("pickup", -5, .8)
			if o.is_empty(): player.cash += 25; return
			var id: String = o.pick_random() if player.ammo() < 0 or randf() < .4 else player.w().id
			for w: Dictionary in Arms.LIST: if w.id == id: player.give(id, some if some > 0 else int(w.pack * .5))
		"t_nailer", "t_coil", "t_butcher", "t_lantern", "t_undertaker": player.kits[k.substr(2)] += maxi(1, some); Sfx.play("powerup", -5, 1.2); ui.say(Arms.find(k.substr(2)).name, 1.4)
		_: player.give(k.substr(2), a[3]); Sfx.play("powerup", -4); for i in Arms.LIST.size(): if "w_" + Arms.LIST[i].id == k:
			if player.w().id in ["nine", "fists"] or not player.w().id in [deeds.kit.side, deeds.kit.main]: player.select(i) # never out of the hands you packed it for
			ui.say(Arms.LIST[i].name, 1.4)
func lob(from: Vector2, to: Vector2, r: float, dmg: float, slow: bool) -> void:
	var v := to - from; var l := minf(v.length(), 15); var t := clampf(l / (12 if slow else 17), .25, 1.1); v = v.normalized() * l / t
	var n: Node3D = meshes.nade.duplicate(); n.position = Vector3(from.x, 1.2, from.y); add_child(n); bombs.append([n.position, Vector3(v.x, (6.5 * t * t - 1.1) / t, v.y), r, dmg, t + (.35 if slow else 0.0), n, not slow])
func run_bombs(d: float) -> void:
	for b: Array in bombs.duplicate():
		var p: Vector3 = b[0]; var v: Vector3 = b[1]; v.y -= 13 * d; b[4] -= d
		if level.solid(p.x + v.x * d, p.z + v.z * d): v.x *= -.4; v.z *= -.4; if b[6]: b[4] = 0
		p += v * d
		if p.y < .1: p.y = .1; v = Vector3(v.x * .4, -v.y * .3, v.z * .4); if b[6]: b[4] = 0
		if b[6]: for m: Horde.Mon in horde.near(Vector2(p.x, p.z), 1): if m.p.distance_to(Vector2(p.x, p.z)) < m.k.r + .1 and p.y < 1.8: b[4] = 0
		b[0] = p; b[1] = v; b[5].position = p; b[5].rotation += Vector3(9, 5, 0) * d; fx.puff(p, .07, Color(.4, .4, .4, .25), .4)
		if b[4] <= 0: bombs.erase(b); b[5].queue_free(); var was := kills; horde.blast(Vector2(p.x, p.z), b[2], b[3]); deeds.best("thumper", kills - was)
func shake(a: float) -> void:
	if pad and rumble and a > .04 and a > shaken: Input.start_joy_vibration(pad_id, minf(1, a * .7), minf(1, a * a * 1.2), .08 + a * .22)
	shaken = minf(1.1, maxf(shaken, a * float(opt.shake)))
var rumble := true
## ---------- frame ----------
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if ui.bindp.visible:
			if e.keycode == KEY_ESCAPE: ui.close_binds()
		elif ui.opts.visible and e.keycode in [KEY_ESCAPE, KEY_Q, KEY_E]:
			if e.keycode == KEY_ESCAPE: ui.close_opts()
			else: ui.page(-1 if e.keycode == KEY_Q else 1)
		elif e.keycode == KEY_ESCAPE and (ui.modes.visible or ui.files.visible): ui.shut()
		elif ui.loadp.visible:
			if e.keycode == KEY_ESCAPE: ui.close_kit()
			elif e.keycode in [KEY_Q, KEY_E]: ui.turn_kit(-1 if e.keycode == KEY_Q else 1)
		elif ui.crewp.visible:
			if e.keycode == KEY_ESCAPE or Binds.key(e.keycode) == KEY_T: ui.close_crew()
		elif e.keycode == KEY_ESCAPE and camp.building: camp.toggle()
		elif e.keycode == KEY_ESCAPE:
			if state in ["play", "pause"]: set_pause(state == "play")
		elif e.keycode == KEY_F11 or (e.keycode == KEY_ENTER and e.alt_pressed): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED else DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif Binds.key(e.keycode) == KEY_M: AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
		elif state == "play": key_press(Binds.key(e.keycode), e.keycode)
		elif state == "shop" and e.keycode in [KEY_Q, KEY_E]: ui.turn(-1 if e.keycode == KEY_Q else 1)
	if e is InputEventJoypadButton and not e.pressed and Binds.button(e.button_index) == JOY_BUTTON_BACK: back_up()
	if e is InputEventJoypadButton and e.pressed: pad_id = e.device; pad_press(e.button_index)
	if e is InputEventMouseButton and e.pressed and state == "play":
		if e.button_index not in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and not camp.building: key_press(Binds.key(-e.button_index))
		if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and not chase.on:
			var s := -1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1
			if e.ctrl_pressed and seen() == 0: nudge("near", s * .08)
			elif camp.building: camp.cycle(s)
			else: player.cycle(s)
		if e.button_index == MOUSE_BUTTON_RIGHT and camp.building: camp.sell()
	if e is InputEventMouseMotion and e.relative.length() > 2 or e is InputEventKey and e.pressed or e is InputEventMouseButton: set_pad(false)
	if e is InputEventJoypadButton or e is InputEventJoypadMotion and absf(e.axis_value) > .5: pad_id = e.device; set_pad(true)
## A key or a mouse button, already turned into the key the game was made for.
func key_press(k: int, real_key := 0) -> void:
	if chase.on:
		if k == KEY_V: next_view()
		return
	if camp.building and real_key >= KEY_1 and real_key <= KEY_5: camp.cycle(real_key - KEY_1 - camp.pick); return
	match k:
		KEY_1, KEY_2, KEY_3, KEY_4: player.pick(k - KEY_1)
		KEY_Q: player.use_relic()
		KEY_E: player.use_turret()
		KEY_R: if not player.reload(): player.next_turret()
		KEY_T: if camp.on: camp.shout()
		KEY_B: if camp.on: camp.toggle()
		KEY_F:
			if not (made.on and made.tale.use()) and not camp.use(): player.use_glory()
		KEY_L: player.switch_light()
		KEY_SHIFT: player.use_slam()
		KEY_C: player.use_rage()
		KEY_V: next_view()
		KEY_HOME: if seen() == 0: straighten()
var pulled := [false, false] # the two triggers, when they have been given something other than shooting
func triggers() -> void:
	for i in 2:
		var on := Input.get_joy_axis(pad_id, [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT][i]) > .5
		if on == pulled[i]: continue
		pulled[i] = on; var b := Binds.button(Binds.LT + i)
		if b < 0 or b >= Binds.LT: continue
		if on: pad_play(b)
		elif b == JOY_BUTTON_BACK: back_up()
func _input(e: InputEvent) -> void: # menus swallow events, so device changes are noticed here
	if ui.asking != "" and ui.heard(e): get_viewport().set_input_as_handled(); return
	if e is InputEventMouseMotion and state == "play" and seen() == 0 and e.button_mask & MOUSE_BUTTON_MASK_MIDDLE: nudge("turn", -e.relative.x * .006); nudge("tilt", e.relative.y * .0025)
	if grabbed and e is InputEventMouseMotion: turn_to(e.relative * lerpf(.0006, .0044, opt.look))
	if e is InputEventJoypadButton or e is InputEventJoypadMotion and absf(e.axis_value) > .5: pad_id = e.device; set_pad(true)
	elif e is InputEventMouseMotion and e.relative.length() > 2: set_pad(false)
func set_pad(on: bool) -> void:
	if on == pad: return
	pad = on; ui.device()
## Makes sure the pad can drive every menu, whatever the engine defaults are.
func pad_ui() -> void:
	for q in [["ui_accept", JOY_BUTTON_A], ["ui_up", JOY_BUTTON_DPAD_UP], ["ui_down", JOY_BUTTON_DPAD_DOWN], ["ui_left", JOY_BUTTON_DPAD_LEFT], ["ui_right", JOY_BUTTON_DPAD_RIGHT]]:
		var e := InputEventJoypadButton.new(); e.button_index = q[1]; e.device = -1
		if not InputMap.action_has_event(q[0], e): InputMap.action_add_event(q[0], e)
	for q in [["ui_up", JOY_AXIS_LEFT_Y, -1.0], ["ui_down", JOY_AXIS_LEFT_Y, 1.0], ["ui_left", JOY_AXIS_LEFT_X, -1.0], ["ui_right", JOY_AXIS_LEFT_X, 1.0]]:
		var e := InputEventJoypadMotion.new(); e.axis = q[1]; e.axis_value = q[2]; e.device = -1
		if not InputMap.action_has_event(q[0], e): InputMap.action_add_event(q[0], e)
func pad_press(b: int) -> void:
	if ui.bindp.visible:
		if b in [JOY_BUTTON_B, JOY_BUTTON_START]: ui.close_binds()
		return
	if ui.opts.visible:
		if b in [JOY_BUTTON_B, JOY_BUTTON_START]: ui.close_opts()
		elif b == JOY_BUTTON_LEFT_SHOULDER: ui.page(-1)
		elif b == JOY_BUTTON_RIGHT_SHOULDER: ui.page(1)
		return
	if ui.modes.visible or ui.files.visible:
		if b == JOY_BUTTON_B: ui.shut()
		return
	if ui.loadp.visible:
		if b == JOY_BUTTON_B: ui.close_kit()
		elif b == JOY_BUTTON_LEFT_SHOULDER: ui.turn_kit(-1)
		elif b == JOY_BUTTON_RIGHT_SHOULDER: ui.turn_kit(1)
		elif b == JOY_BUTTON_START: ui.start_run()
		return
	if ui.crewp.visible:
		if b in [JOY_BUTTON_B, JOY_BUTTON_RIGHT_STICK, JOY_BUTTON_START]: ui.close_crew()
		return
	if state == "play" and not camp.building: b = Binds.button(b)
	pad_play(b)
func pad_play(b: int) -> void:
	if b < 0: return
	if b == JOY_BUTTON_BACK: back_used = state != "play"; return
	if state == "play" and seen() == 0 and Binds.held("swap", pad_id): # held: the camera has the pad's attention
		if b == JOY_BUTTON_RIGHT_STICK: back_used = true; straighten(); return
		if b in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]: back_used = true; nudge("near", -.1 if b == JOY_BUTTON_DPAD_UP else .1); return
	if state == "play" and b == JOY_BUTTON_LEFT_STICK and not camp.building: next_view(); return
	if state == "play" and chase.on and b != JOY_BUTTON_START: return
	if state == "play" and camp.on:
		if b == JOY_BUTTON_RIGHT_STICK: camp.shout(); return
		if camp.building:
			match b:
				JOY_BUTTON_A: camp.build()
				JOY_BUTTON_X: camp.sell()
				JOY_BUTTON_B: camp.toggle()
				JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_DPAD_LEFT: camp.cycle(-1)
				JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_DPAD_RIGHT: camp.cycle(1)
				JOY_BUTTON_START: set_pause(true)
			return
		if b == JOY_BUTTON_A and camp.use(): return
	if made.on and state == "play" and b == JOY_BUTTON_A and made.tale.use(): return
	match state:
		"play":
			match b:
				JOY_BUTTON_LEFT_SHOULDER: want_dash = true
				JOY_BUTTON_RIGHT_SHOULDER: player.cycle(1)
				JOY_BUTTON_RIGHT_STICK:
					if player.prey(): player.use_glory()
					else: player.switch_light()
				JOY_BUTTON_Y: player.use_rage()
				JOY_BUTTON_B: player.use_relic()
				JOY_BUTTON_X: player.use_turret()
				JOY_BUTTON_A:
					if player.prey(): player.use_glory()
					else: player.use_slam()
				JOY_BUTTON_DPAD_UP: player.pick(0)
				JOY_BUTTON_DPAD_RIGHT: player.pick(1)
				JOY_BUTTON_DPAD_DOWN: player.pick(2)
				JOY_BUTTON_DPAD_LEFT: player.pick(3)
				JOY_BUTTON_START: set_pause(true)
		"pause": if b in [JOY_BUTTON_START, JOY_BUTTON_B]: set_pause(false)
		"shop":
			if b == JOY_BUTTON_LEFT_SHOULDER: ui.turn(-1)
			elif b == JOY_BUTTON_RIGHT_SHOULDER: ui.turn(1)
			elif b == JOY_BUTTON_START: leave_shop()
## View does its old job when it is let go, unless it was held to move the camera.
func back_up() -> void:
	if back_used or state != "play" or chase.on: back_used = false; return
	if camp.on: camp.toggle()
	elif not player.reload(): player.next_turret()
static func stick(x: float, y: float, dead: float) -> Vector2:
	var v := Vector2(x, y); var l := v.length()
	return Vector2() if l < dead else v / l * minf(1, (l - dead) / (.95 - dead))
## Left stick moves, right stick aims. Leave the right stick alone and he looks where he walks.
func pad_read(d: float) -> Array:
	var a := stick(Input.get_joy_axis(pad_id, JOY_AXIS_LEFT_X), Input.get_joy_axis(pad_id, JOY_AXIS_LEFT_Y), .18); var b := stick(Input.get_joy_axis(pad_id, JOY_AXIS_RIGHT_X), Input.get_joy_axis(pad_id, JOY_AXIS_RIGHT_Y), .22)
	if seen() > 0:
		var f := ahead(); mark = aim_help(f, .2 * opt.assist); var off := f.angle_to(mark.p - player.p) if mark else 9.0; var easy := lerpf(1.0, .5, opt.assist) if absf(off) < .12 else 1.0
		turn_to(Vector2(b.x * absf(b.x) * 4.4, b.y * absf(b.y) * 2.4) * lerpf(.4, 1.6, opt.look) * easy * d)
		if mark and absf(off) < .2 and (b.length() > .05 or a.length() > .2): look.x -= off * minf(1, d * 2.6 * opt.assist) # leans towards what you are nearly pointing at
		if mark and absf(off) < .2 and absf(b.y) < .05: var up := atan2(mark.y + (mark.lib.meta.h as float) * mark.size * .6 - cam.position.y, (mark.p - Vector2(cam.position.x, cam.position.z)).length()); if absf(up - look.y) < .35: look.y = lerpf(look.y, up, minf(1, d * 3 * opt.assist))
		pad_aim = f; var q := point_at(); player.target = mark.p if mark and absf(off) < .09 * opt.assist else q; var go := want_dash; want_dash = false
		return [f * -a.y + Vector2(-f.y, f.x) * a.x, Binds.held("fire", pad_id), Binds.held("nade", pad_id), go]
	if Binds.held("swap", pad_id) and b.length() > .05: back_used = true; nudge("turn", b.x * absf(b.x) * 2.4 * d); nudge("tilt", -b.y * absf(b.y) * d); b = Vector2()
	var turn := func(v: Vector2) -> Vector2: return across() * v.x + closer() * v.y
	var mv: Vector2 = turn.call(a); var am: Vector2 = turn.call(b); var fire := Binds.held("fire", pad_id); var free := am.length() < .05
	if not free: pad_aim = am.normalized()
	elif mv.length() > .15 and not (fire and mark): pad_aim = mv.normalized()
	mark = aim_help(pad_aim, (.5 if free else .24) * maxf(.02, opt.assist)); var far: float = 4 + 9 * am.length() if not free else 8.0
	var want: Vector2 = player.p + pad_aim * far
	if mark: want = mark.p if absf((mark.p - player.p).angle_to(pad_aim)) < (.5 if free else .16) * float(opt.assist) else want
	player.target = player.p + (player.target - player.p).lerp(want - player.p, minf(1, d * 26)); var dash := want_dash; want_dash = false
	return [mv, fire, Binds.held("nade", pad_id), dash]
## The mouse on somebody who stands higher or lower than he does, on a staircase: that is who is meant, not the spot behind.
func on_stairs(o: Vector3, u: Vector3) -> void:
	for m in horde.mons:
		if m.dead or m.ally or m.sunk() or absf(-m.low - high()) < .2: continue
		var h := o + u * ((1.05 - m.low - o.y) / u.y)
		if Vector2(h.x, h.z).distance_to(m.p) < m.k.r + .7:
			player.target = m.p
			return
func aim_help(u: Vector2, wide: float) -> Horde.Mon:
	var best: Horde.Mon = null; var bs := 1e9
	for m in horde.mons:
		var t := m.p - player.p; var l := t.length()
		if m.dead or m.ally or m.y < -3 or m.kind == "part" or l > (16 if not chase.on else 48) or l < .3: continue
		var a := maxf(0, absf(t.angle_to(u)) - m.k.r / l); if a > wide: continue
		var s := a * 14 + l - (1.5 if m == mark else 0.0)
		if s < bs and level.sees(player.p, m.p): bs = s; best = m
	return best
func bye() -> void:
	set_process(false); sfx.hush(); items.reset(); Arms.drop_cache(); await get_tree().process_frame
	# shared resources must go before the renderer does, or the exported game crashes on the way out
	Studio.pano = null; Slab.shaders.clear(); Camp.tint_ = null; Arms.cache.clear(); Smith.fins.clear(); Smith.parts.clear(); Smith.shader = null; Forge.mats.clear(); Vfx.mats.clear(); Vfx.strip = null; Stage.wipe(); Tale.wipe(); Vfx.quad = null; Vfx.plane = null
	for k: String in meshes: if is_instance_valid(meshes[k]) and not meshes[k].is_inside_tree(): meshes[k].free()
	for a: AudioStreamPlayer in [sfx.calm, sfx.hot, sfx.flame]: if not a.is_inside_tree(): a.free()
	meshes.clear(); get_tree().quit()
func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT and part == "" and is_node_ready(): set_pause(true)
	if w == NOTIFICATION_WM_CLOSE_REQUEST: bye()
func _process(real: float) -> void:
	frames += 1; elapsed += real
	var d := minf(real, .04); slowmo = maxf(0, slowmo - real)
	if slowmo > 0: d *= .3
	sfx.ear = player.p
	lib.begin()
	if state == "title" : show_title(real)
	elif state == "make": host.run(real)
	elif state == "choose": story.weather(real)
	elif level:
		if state in ["play", "end"]: step(d)
		if made.on: made.stack.show_()
		camera(d if state in ["play", "end"] else 0.0); horde.render(lib, focus); player.render(); camp.render(lib); bosses.render(lib); items.streams(d)
		if made.on and made.tale: made.tale.render(lib); made.stack.render(lib)
	hold_mouse()
	fx.tick(d if state in ["play", "end", "title"] else 0.0, lib, focus)
	lib.finish(); ui.tick(real)
func show_title(d: float) -> void:
	clock += d; var c := level.centre(0); var n: String = TALES.keys()[exhibit]; var k: Lib.Kind = lib.kinds[n]; var h: float = k.meta.h; var s := 1.9 / pow(h, .82)
	if n in ["matriarch", "skitter", "firstborn", "maw"]: s *= .78 if n != "maw" else .62
	var w: Vector3 = {gnawer = Vector3(1.0, 0, 0), skitter = Vector3(.8, 0, 0), reaver = Vector3(.55, 0, 0), matriarch = Vector3(.55, 0, 0)}.get(n, Vector3(.85, 0, 0)) 
	focus = Vector3(c.x, 0, c.y); var a := .55 + sin(clock * .25) * .45
	lib.put(k, true, Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3.ONE * s * 1.0), focus), Lib.frame("idle", clock * .32), 0, 0, 0, .22, 0)
	cam.position = focus + Vector3(-w.x, 1.25, 4.6); cam.look_at(focus + Vector3(-w.x, 1.0, 0)); cam.fov = 38; cam.near = .3
	RenderingServer.global_shader_parameter_set("eye", cam.position); RenderingServer.global_shader_parameter_set("hero", cam.position + Vector3(0, -.01, 0))
	if not has_node("Key"):
		for q in [["Key", Vector3(2.2, 2.6, 2.6), Color(1, .86, .74), 7.5], ["Rim", Vector3(-1.4, 2.4, -2.4), Color(1, .12, .06), 15.0], ["Fill", Vector3(-3, 1, 2), Color(.35, .5, .8), 2.0]]:
			var l := SpotLight3D.new(); l.name = q[0]; l.light_color = q[2]; l.light_energy = q[3]; l.spot_range = 9; l.spot_angle = 40; l.shadow_enabled = q[0] != "Fill"; l.light_volumetric_fog_energy = .25; add_child(l); l.position = focus + q[1]; l.look_at(focus + Vector3(0, .9, 0)); l.add_to_group("showlights")
	for l: SpotLight3D in get_tree().get_nodes_in_group("showlights"): l.visible = true
## 0: you can see him, everything stays solid. 1: something is in the way and opens up.
var veil := 0.0
## ---------- the view from above, set the way you like it ----------
var eyes := Vector3(.5, .5, 0) # how far (0 close, 1 far), how steep (0 low, 1 straight down), and turned by how much; follows the settings softly
func heading() -> float: return PI / 4 + eyes.z
func across() -> Vector2: return Vector2(cos(heading()), -sin(heading())) # to the right on the screen
func closer() -> Vector2: return Vector2(sin(heading()), cos(heading())) # down the screen
func reach() -> float: return pow(2.0, (eyes.x - .5) * 1.7)
func slope() -> float: return lerpf(.6, .9432, eyes.y * 2) if eyes.y < .5 else lerpf(.9432, 1.48, eyes.y * 2 - 1)
## How far out things are still worth drawing.
func sight() -> float: return 38.0 * maxf(1, reach()) + maxf(0, .9432 - slope()) * 30
func nudge(what: String, by: float) -> void:
	if by == 0 or seen() > 0: return
	opt[what] = wrapf(opt[what] + by, -PI, PI) if what == "turn" else clampf(opt[what] + by, 0.0, 1.0); moved_view = 1.5
func straighten() -> void: opt.near = .5; opt.tilt = .5; opt.turn = 0.0; moved_view = 1.5; ui.say("Camera reset", 1.2)
var moved_view := 0.0 # counts down to keeping it
var back_used := false
func aim_view(d: float) -> void:
	eyes.x = lerpf(eyes.x, opt.near, minf(1, d * 12)); eyes.y = lerpf(eyes.y, opt.tilt, minf(1, d * 12)); eyes.z = lerp_angle(eyes.z, opt.turn, minf(1, d * 12))
	if moved_view > 0:
		moved_view -= d
		if moved_view <= 0: write_opt()
	if state != "play" or seen() > 0: return
	if pad: return
	var key := func(a: String, b: String) -> float: return float(Binds.down(b)) - float(Binds.down(a))
	nudge("turn", key.call("turn_l", "turn_r") * d * 1.8); nudge("tilt", key.call("tilt_d", "tilt_u") * d * .8); nudge("near", key.call("zoom_i", "zoom_o") * d * .8)
func covered() -> bool:
	var side := Vector3(across().x, 0, across().y) * .28
	for y: float in [.35, 1.0, 1.7]: for s: float in [-1.0, 0.0, 1.0]: if level.hides(Vector3(player.p.x, y, player.p.y) + side * s, cam.position): return true
	return false
## ---------- the other two views (experimental) ----------
## 0: from above, as always. 1: over his shoulder. 2: through his eyes.
var look := Vector2() # which way, and how far up
var was_seen := 0
var back := 2.6
var grabbed := false
func seen() -> int:
	if camp.building or level == null or not state in ["play", "pause", "end", "crew"]: return 0
	if chase.on: return 2 if opt.view == 2 or chase.ride == "bird" else 1
	return 1 if opt.view == 2 and player.hp <= 0 else int(opt.view)
func ahead() -> Vector2: return Vector2(sin(look.x), cos(look.x))
func next_view() -> void: set_opt("view", (int(opt.view) + 1) % 3); ui.say(["From above", "Over the shoulder", "First person"][opt.view], 1.6)
## The mouse belongs to the game only while you are looking around with it.
func hold_mouse() -> void:
	var want := seen() > 0 and state == "play" and not pad and part == "" and not bot and get_window().has_focus()
	if want and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif not want and grabbed and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if state == "play" else Input.MOUSE_MODE_VISIBLE
	grabbed = want
func turn_to(v: Vector2) -> void: look.x = wrapf(look.x - v.x, -PI, PI); look.y = clampf(look.y - v.y * (-1 if opt.flip else 1), -1.2, 1.2)
## What the middle of the screen is pointing at, on the floor plan.
func point_at() -> Vector2:
	var f := ahead(); var o := player.p if seen() == 2 else Vector2(cam.position.x, cam.position.z); var least := 1.5 if seen() == 2 else (player.p - o).dot(f) + 2.0; var far := 16.0 + least
	var w := level.ray(o + f * (0.0 if seen() == 2 else maxf(0, least - 2.0)), f, far); if not w.is_empty(): far = minf(far, w[0] + (0.0 if seen() == 2 else maxf(0, least - 2.0)))
	if look.y < -.05: far = minf(far, cam.position.y / tan(-look.y))
	for m in horde.mons:
		var v := m.p - o; var t := v.dot(f); if not m.dead and not m.ally and t > least - .5 and t < far and absf(v.cross(f)) < m.k.r + .12: far = t
	return o + f * maxf(least, far)
## The same in three dimensions: a body near the crosshair, or else the wall, floor or ceiling behind it.
func aim_point() -> Vector3:
	var f := ahead(); var o := Vector2(cam.position.x, cam.position.z); var skip := 0.0 if seen() == 2 else maxf(0, (player.p - o).dot(f)); var k := tan(look.y); var far := 40.0
	var w := level.ray(o + f * skip, f, far); if not w.is_empty(): far = w[0] + skip
	if k < -.001: far = minf(far, cam.position.y / -k)
	elif k > .001: far = minf(far, (level.top_at(o) - cam.position.y) / k)
	var y := cam.position.y + k * far; var best := far + 1.0
	for m in horde.mons:
		var v := m.p - o; var t := v.dot(f); if m.dead or m.ally or m.y < -3 or t < skip + .3 or t > (best if m.low < .5 or not w.is_empty() else 40.0) or absf(v.cross(f)) > m.k.r + .2: continue
		var h: float = m.y + (m.lib.meta.h as float) * m.size; var at := cam.position.y + k * t
		h -= m.low if not level.flights.is_empty() else 0.0; if at < h + .7 + .03 * t and at > m.y - m.low - .8: best = t; far = t; y = clampf(at, m.y + .15 * (h - m.y), m.y + .88 * (h - m.y))
	return Vector3(o.x + f.x * far, y, o.y + f.y * far)
func view_cam(d: float) -> void:
	if chase.on: chase.view(); return
	var n := seen(); var f := ahead(); var r := Vector2(-f.y, f.x); var j := shaken * shaken; var t := elapsed * 34; var p := player.p
	if not player.exe.is_empty(): look.x = lerp_angle(look.x, player.yaw, minf(1, d * 9)); look.y = lerpf(look.y, 0.0, minf(1, d * 6))
	focus = Vector3(p.x + f.x * 7, 0, p.y + f.y * 7); shaken = maxf(0, shaken - d * 2.2)
	if n == 2:
		cam.near = .03; cam.fov = lerpf(60, 100, opt.wide)
		cam.position = Vector3(p.x, 1.64 + player.rise() - player.squat() + .035 * absf(cos(player.step)) * minf(1, player.v.length() / player.speed), p.y)
	else:
		cam.near = .1; cam.fov = lerpf(52, 82, opt.wide); var w := level.ray(p, r, .95); var side := minf(.62, (w[0] as float) - .3) if not w.is_empty() else .62
		var a := p + r * side; var far := 2.7 if boss == null else 4.2; w = level.ray(a, -f, far + .3); var most := maxf(.35, minf(far, (w[0] as float) - .3)) if not w.is_empty() else far; back = most if most < back else lerpf(back, most, minf(1, d * 5))
		var c := a - f * back * cos(look.y * .7); cam.position = Vector3(c.x, clampf(1.92 + high() + (player.rise() - high()) * .7 - sin(look.y) * back, .35 + high(), maxf(level.top_at(p) - .3, 0) if high() < 1 else 99.0), c.y)
	cam.position += Vector3(sin(t) * .16, sin(t * 1.3 + 2) * .12, cos(t * .9) * .16) * j * (1.0 if n == 1 else .3); cam.rotation = Vector3(look.y + sin(t * 1.7) * j * .02 + player.kick * .006, look.x + PI, sin(t * 1.1) * j * .025)
	RenderingServer.global_shader_parameter_set("eye", cam.position); RenderingServer.global_shader_parameter_set("hero", Vector3(p.x, 1.0, p.y)); veil = 0; RenderingServer.global_shader_parameter_set("veil", 0.0)
## How far up or down a staircase he is.
func high() -> float: return -player.sink if made.on and (level.stacked or made.stack.riding()) and not level.pool(player.p) else 0.0
func camera(d: float) -> void:
	for l: SpotLight3D in get_tree().get_nodes_in_group("showlights"): l.visible = false
	if seen() != was_seen:
		if was_seen == 0: look = Vector2(atan2(player.aim.x, player.aim.y), -.06)
		if seen() == 0: focus = Vector3(player.p.x, high(), player.p.y)
		was_seen = seen()
	level.indoors(seen() > 0)
	if level.houses: level.houses.run(player.p, seen(), d)
	env.volumetric_fog_length = 50 if seen() == 0 else 34
	aim_view(d)
	if seen() > 0: view_cam(d); return
	cam.near = .3
	var lead := (player.target - player.p).limit_length(9) * .24
	if boss and boss.kind == "maw": lead = (boss.p + Vector2(0, 5) - player.p).limit_length(18) * .5 # it cannot come to you, so the picture goes to it
	var to_ := Vector3(player.p.x + lead.x, high(), player.p.y + lead.y); if made.on and made.gaze_t > 0: to_ = Vector3(made.gaze.x, 0, made.gaze.y)
	focus = focus.lerp(to_, minf(1, d * 6)); shaken = maxf(0, shaken - d * 2.2)
	var j := shaken * shaken; var t := elapsed * 34
	cam.fov = 33; cam.position = focus + Vector3(closer().x * cos(slope()), sin(slope()), closer().y * cos(slope())) * reach() * (18.0 if boss == null else 27.0 if boss.kind == "maw" else 21.0 if boss.kind == "crush" else 23.0) + Vector3(sin(t) * .55, sin(t * 1.3 + 2) * .4, cos(t * .9)) * j; cam.rotation = Vector3(-slope(), heading(), sin(t * 1.1) * j * .02)
	RenderingServer.global_shader_parameter_set("eye", cam.position); RenderingServer.global_shader_parameter_set("hero", Vector3(player.p.x, 1.0 + high(), player.p.y)); veil = move_toward(veil, 1.0 if high() != 0 or covered() else 0.0, d * 7); RenderingServer.global_shader_parameter_set("veil", veil); camp.peek(cam.position, d)
func step(d: float) -> void:
	clock += d; combo_t -= d
	if combo_t <= 0: combo = 0
	var mv := Vector2(); var fire := false; var nade := false; var evade := false
	if bot:
		var b := think(d); mv = b[0]; fire = b[1]; nade = b[2]; if seen() > 0: look.x = lerp_angle(look.x, atan2(player.target.x - player.p.x, player.target.y - player.p.y), minf(1, d * 9))
	elif state == "play":
		var way := func(a: String, arrow: int) -> float: return float(Binds.down(a) or Binds.free_key(arrow) and Input.is_key_pressed(arrow))
		var x: float = way.call("right", KEY_RIGHT) - way.call("left", KEY_LEFT); var y: float = way.call("up", KEY_UP) - way.call("down", KEY_DOWN)
		if pad: triggers(); var b := pad_read(d); mv = b[0]; fire = b[1]; nade = b[2]; evade = b[3]
		if not pad: mv = (across() * x - closer() * y).normalized(); fire = Binds.down("fire") or bot_fire; nade = Binds.down("nade") or Binds.free_key(KEY_G) and Input.is_key_pressed(KEY_G); evade = Binds.down("dash")
		if not pad and seen() > 0: var f := ahead(); mv = (f * y + Vector2(-f.y, f.x) * x).normalized()
		if seen() > 0 and not pad and (part == "" or free_look): player.target = point_at()
		if not pad and part == "" and seen() == 0: var m := get_viewport().get_mouse_position(); var o := cam.project_ray_origin(m); var u := cam.project_ray_normal(m); var h := o + u * ((1.05 + high() - o.y) / u.y); player.target = Vector2(h.x, h.z); if made.on and level.stacked: on_stairs(o, u)
	if chase.on:
		horde.tally = true; chase.run(d, fire, nade); horde.tally = false; horde.run(d); items.run(d); return
	if camp.building:
		if fire and not camp.held: camp.build()
		camp.held = fire; fire = false; nade = false
	if made.on and not pad and Binds.down("sneak"): mv *= .5 # softly
	noise = maxf(0, noise - d); horde.mine = true; horde.tally = true; player.run(d, mv, fire, nade, evade); horde.mine = false; horde.tally = false; camp.run(d)
	find_way(); horde.run(d * items.pace); bosses.run(d); if mode == "story": story.run(d)
	horde.mine = true; horde.tally = true; items.run(d); run_bombs(d); horde.mine = false; horde.tally = false; run_drops(d); run_boosts(d); deeds.run(d)
	if player.hp <= 0 or state != "play": return
	if made.on: made.run(d)
	elif idx > 9: trip.run(d)
	elif maze(): hours(d)
	for q: Array in queue.duplicate():
		if q[0] > clock or horde.mons.size() >= max_alive: continue
		queue.erase(q); var p: Vector2 = q[2]
		if p.x < 0 and made.on: p = made.spot()
		elif p.x < 0:
			for k in 12 if idx < 5 else 40:
				p = level.spot(q[3] if q[3] >= 0 else randi() % level.rooms.size() if maze() else level.rooms.size() - 1 if not surv else 0, 1.0)
				if p.distance_to(player.p) > (5 if q[3] >= 0 else 9 if idx < 5 else 13) and (not camp.on or p.distance_to(camp.c) > 17): break
		horde.add(q[1], p, not maze()).mad = idx == 5
	for m in horde.mons: if m.kind != "nest" and m.via.is_empty(): m.p = props_push(m.p, minf(m.k.r, .5)) if m.k.mass < 5 else m.p
	if camp.on: for m in horde.mons: m.p = camp.block(m.p, minf(m.k.r, .6))
	var r := level.room_at(player.p)
	if not surv and not made.on and idx not in [4, 5] and r >= 0 and not level.seen[r]: level.seen[r] = true; ambush(r)
	var close := 0
	for m in horde.mons: if m.kind != "nest" and not m.ally and m.p.distance_squared_to(player.p) < 200: close += 1
	sfx.want = clampf(close / 12.0, 0, 1) if boss == null else 1.0
	if camp.on and camp.rest <= 0 and queue.is_empty() and horde.mons.is_empty(): deeds.wave_done(); camp.breathe()
	if surv and not camp.on and queue.is_empty() and horde.mons.is_empty() and not bot and part == "": to_shop()
	var foe := boss if boss and not boss.never else null # one that cannot die does not keep him in
	if foe and foe.kind != "matriarch":
		frenzy += d; if frenzy > 12 and horde.mons.size() < 16 and boss.kind not in ["maw", "crush", "landlord"]: frenzy = 0; for k in 4: later(k * .2, ["gnawer", "gnawer", "husk", "skitter"].pick_random(), Vector2(-1, 0), 8)
	elif foe:
		frenzy += d
		if frenzy > 7 and horde.mons.size() < 50:
			frenzy = 0
			for k in 8: later(k * .15, ["gnawer", "husk", "skitter", "gnawer"].pick_random(), Vector2(-1, 0), 0)
	elif exit_open:
		frenzy -= d
		if frenzy <= 0 and horde.mons.size() < 70 and idx < 15 and not made.on: frenzy = 1.8 if maze() else 2.6 if story.up or idx in [4, 8] else 1.1; var a := randf() * TAU; var p := player.p + Vector2(cos(a), sin(a)) * (11 if idx < 5 else 15); if level.roomy(p, .6): later(0, brood(), p)
		if player.p.distance_to(level.goal) < 1.6 and not bot and story.ready_to_leave():
			if made.on: made.leave()
			elif idx == 16 and mode == "back": finish(true)
			else: to_shop()
## ---------- self-test: plays the game and photographs it ----------
func think(d: float) -> Array:
	var best: Horde.Mon = null; var bd := 1e9
	for m in horde.mons:
		var l := m.p.distance_to(player.p)
		if l < bd and level.sees(player.p, m.p): bd = l; best = m
	if best: player.target = player.target.lerp(best.p, minf(1, d * 12))
	var mv := Vector2()
	if best and bd < 5 and best.kind != "nest": mv = (player.p - best.p).normalized().rotated(.7)
	elif best == null or bd > 12 and best.kind == "nest":
		var to := level.goal if exit_open else Vector2(); var l := 1e9
		if not exit_open: for m in horde.mons: if m.kind == "nest" and m.p.distance_to(player.p) < l: l = m.p.distance_to(player.p); to = m.p
		if to != Vector2(): level.last_cell = -1; level.flow(to); mv = level.steer(player.p); level.last_cell = -1; player.target = player.p + mv * 6
	return [mv, best != null and bd < 15, best != null and bd > 5 and bd < 10 and randf() < d * .3]
func snap(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(shot_dir + "/" + n + ".png")
func wait(t: float) -> void: await get_tree().create_timer(t, true, false, true).timeout
func report(n: String) -> void: print(n, " fps ", Engine.get_frames_per_second(), " mons ", horde.mons.size(), " dead ", horde.dead.size(), " kills ", kills, " hp ", int(player.hp), " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
func script_run() -> void:
	match part:
		"title":
			await icons()
			for i in TALES.size(): exhibit = i; ui.l.beast.text = TALES.values()[i]; await wait(.4); await snap("title_" + TALES.keys()[i])
			fresh(); player.cash = 5000; player.give("rifle", 200); idx = 0; to_shop(); await wait(.3); await snap("shop")
		"play", "play2":
			campaign(0); god = true
			for w: Dictionary in Arms.LIST: player.give(w.id, 3000)
			for i in range(0 if part == "play" else 12, 12 if part == "play" else Arms.LIST.size()): player.select(i); await wait(2.2); await snap("play_%d_%s" % [i, Arms.LIST[i].id]); report("play%d" % i)
		"flow":
			campaign(0); await wait(1); var ok := func(n: String, c: bool) -> void: print("PASS " if c else "ERROR FAIL ", n)
			ok.call("weapon lies near the start", drops.any(func(a: Array) -> bool: return a[0] == "w_shotgun") or player.own.has("shotgun"))
			god = true
			for r in range(1, 9): player.p = level.centre(r) if level.roomy(level.centre(r), .5) else level.spot(r); await wait(.7)
			ok.call("rooms ambush", horde.mons.size() + kills > 60); print("peak mons ", horde.mons.size(), " fps ", Engine.get_frames_per_second()); await snap("flow_swarm")
			for m in horde.mons.duplicate(): if m.kind == "nest": horde.hurt(m, 99999, Vector3(1, 0, 0), Vector3(m.p.x, 1, m.p.y), "blast")
			await wait(1.2); ok.call("the boss is next", not exit_open and nests == 0); player.p = level.centre(8) + Vector2(5, 0); await wait(.6); ok.call("the boss comes", boss != null and boss.kind == "forkman"); await wait(2.4); horde.hurt(boss, 9999999, Vector3(1, 0, 0), Vector3(boss.p.x, 1, boss.p.y), "bullet"); await wait(3); ok.call("exit opens", exit_open and nests == 0); horde.blast(player.p, 9, 900, false); await wait(.25); await snap("flow_blast"); await wait(1)
			ok.call("cash earned", player.cash > 0 or drops.size() > 0); ok.call("limbs and corpses", fx.limbs.size() > 5 and horde.dead.size() + kills > 5)
			bot = false; player.p = level.goal; await wait(.6); print("lift state ", state, " dist ", player.p.distance_to(level.goal), " open ", level.roomy(level.goal, 1.0)); ok.call("lift leads to shop", state == "shop"); player.cash = 9000; player.cash = 30000; buy("grinder"); ok.call("exotics are locked at first", not player.own.has("grinder")); idx = 3; for q in ["judge", "grinder", "top", "clock", "carapace", "coil"]: buy(q)
			idx = 0
			print("bought ", player.own.keys(), " top ", player.top, " relic ", player.relic, " wear ", player.wear, " kits ", player.kits, " cash ", player.cash)
			ok.call("buying works", player.own.has("grinder") and player.top == 125 and player.relic == "clock" and player.wear == "carapace" and player.kits.coil >= 1); bot = true
			leave_shop(); ok.call("next sector", idx == 1 and state == "play"); await wait(.5)
			enter(4); await wait(1); player.p = Vector2(40, 40); await wait(1.5); await snap("flow_boss"); horde.hurt(boss, 999999, Vector3(1, 0, 0), Vector3(boss.p.x, 1, boss.p.y), "bullet"); await wait(1.5); await snap("flow_bosskill"); await wait(4.5); ok.call("the way up opens", state == "play" and exit_open); finish(true); await wait(.5); ok.call("getting out wins", state == "end"); await snap("flow_win")
			survival(); await wait(1); god = false; player.hurt(9999, player.p + Vector2(1, 0)); await wait(1); await snap("flow_dead"); await wait(2.4); ok.call("death ends run", state == "end"); retry(); await wait(.3); ok.call("retry", state == "play" and player.hp == player.top)
			to_title(); await wait(.3); ok.call("title", state == "title")
		"arms": await try_arms()
		_ when part.begins_with("maker"): await load("res://dev/trial.gd").go(self, part)
		"tour_run", "tour_caught", "tour_boss", "tour_order", "tour_maps", "tour_zoo", "tour_10", "tour_11", "tour_12", "tour_13", "tour_14": await Tour.go(self, part)
		"gore_walls", "marks", "binds", "read", "looks0", "looks2", "looks5", "looks6", "looks8", "looks11", "looks13", "cost2", "cost6", "swing", "fade", "flame", "aim1", "aim2", "misc", "speed", "out", "limbs", "climb", "legs", "ride_truck", "ride_bird", "boss_maw", "boss_forkman", "boss_drain", "boss_stoker", "boss_voice", "boss_matriarch": await Trials.go(self, part)
		"w0", "w1", "w2", "w3", "w4": for i in Arms.LIST.size(): if Arms.LIST[i].group + int(Arms.LIST[i].id in ["plasma", "orb", "ion", "magma"]) == int(part[1]): await try_gun(i)
		"gear": for e in ["clock", "heart", "eye", "nailer"]: await try_gear(e)
		"gear2": for e in ["coil", "butcher", "bulwark", "carapace", "echo"]: await try_gear(e)
		"new": for e in ["thread", "bell", "lantern", "undertaker", "boiler", "magpie"]: await try_gear(e)
		"new2": await try_new()
		"staff": await try_staff()
		"pay": await try_pay()
		"loot": await try_loot()
		"pad": await try_pad()
		"marrow":
			await arena(); horde.add("marrow", level.slide(player.p + Vector2(-4.2, -1.5), .5), false); god = false; var hp := player.hp; var t0 := -1.0; var n := 0; var c := 0.0; var gaps := []; var last := 0
			while c < 14:
				await get_tree().process_frame; c += get_process_delta_time()
				if horde.shots.size() > last: gaps.append(c); n += 1; print("shot at ", c, " speed ", (horde.shots[-1][1] as Vector3).length())
				if horde.shots.size() > 0 and t0 < 0 and horde.shots[0][4] > .35: t0 = c; await snap("marrow_shot")
				last = horde.shots.size()
				if n >= 2 and last > 0: player.p += Vector2(1, -1).normalized() * get_process_delta_time() * 5 * (1 if fmod(c, 4) < 2 else -1)
			print("PASS " if n >= 2 and player.hp < hp else "ERROR FAIL ", "marrow shoots, first clot hurts: ", hp - player.hp, " after ", n, " shots; seconds apart ", (gaps[-1] - gaps[0]) / maxf(1, n - 1) if n > 0 else 0.0)
		"save":
			fresh(); enter(0); await wait(.5); to_shop(); idx = 3; player.cash = 200000
			for w: Dictionary in Arms.all(): if w.id != "nine": buy(w.id)
			buy("top"); await wait(.2)
			var all := Arms.all().all(func(w: Dictionary) -> bool: return player.own.has(w.id) if w.group < 4 else player.kits.get(w.id, 0) > 0 if w.group == 5 else w.id in player.gear)
			print("PASS " if all else "ERROR FAIL ", "every item can be bought ", Arms.all().size()); player.kits.nailer = 0
			var was := [player.own.duplicate(), player.gear.duplicate(), player.relic, player.wear, player.kits.duplicate(), player.cash, player.top]
			leave_shop(); var c := ConfigFile.new(); c.set_value("run", "data", saved); c.save("user://selftest.cfg"); saved = {}; fresh()
			c = ConfigFile.new(); c.load("user://selftest.cfg"); DirAccess.remove_absolute(ProjectSettings.globalize_path("user://selftest.cfg")); saved = c.get_value("run", "data", {}); resume()
			print("PASS " if was == [player.own, player.gear, player.relic, player.wear, player.kits, player.cash, player.top] and player.kits[player.tur] > 0 else "ERROR FAIL ", "gear survives save and load")
			saved = {idx = 1, own = {pistols = 0, rifle = 50, raygun = 9}, cash = 100, nades = 2, armour = 0, kills = 3, ups = {top = 1}}; resume(); await wait(1)
			print("PASS " if player.cash == 3100 and not player.own.has("rifle") else "ERROR FAIL ", "first version saves load, cash ", player.cash)
		"tactics": await try_tactics()
		"view": await try_view()
		"husks": await try_husks()
		"view5", "view6", "view0": await try_scene(int(part[4]))
		"guns0", "guns1", "guns2", "guns3", "guns4": await try_hands(int(part[4]))
		"nav0", "nav5", "nav6", "nav4", "nav10", "nav11", "nav12", "nav13", "nav14": await try_nav(int(part.substr(3)))
		"store": await try_store()
		"back", "back2", "back3", "back4": await try_back()
		"hold": await try_hold()
		"feats": await try_feats()
		"kit": await try_kit()
		"see", "see2": await try_see()
		"crew", "crew2", "crew3": await try_crew()
		"siege2": await try_siege(true)
		"alone": await try_alone(false)
		"alone2": await try_alone(true)
		"files": await try_files()
		"siege": await try_siege()
		"siegecost": await try_siege(); await Trials.price(self)
		"menus": await try_menus()
		"inks": await try_inks()
		"hero": await try_hero()
		"shop":
			await icons(); fresh(); player.cash = 9000; player.gear = ["clock", "echo"]; player.dress("echo"); player.relic = "clock"; to_shop()
			for i in 8: await wait(1.9); await snap("shop_%d" % i); ui.turn(1)
		"maps":
			var bad := 0; var short := 1e9; var T0 := Time.get_ticks_msec(); var n := 0
			while Time.get_ticks_msec() - T0 < 28000:
				var L := Level.new(); L.build(Level.THEMES[0], false, 1000 + n, fx.vp.get_texture()); L.last_cell = -1; L.flow(L.start); n += 1
				for r in range(1, 9): for q in 6: var p := L.slide(L.spot(r, 2.5), 1.6); if L.dist[int(p.x) + int(p.y) * Level.M] >= 9999: bad += 1
				if L.dist[int(L.goal.x) + int(L.goal.y) * Level.M] >= 9999: bad += 1
				L.free(); if n % 8 == 0: await get_tree().process_frame
			print("PASS " if bad == 0 else "ERROR FAIL ", n, " layouts, unreachable spots ", bad)
		"moves":
			fresh(); god = true; bot = false; enter(4); await wait(.5)
			for t: Array in [["reaver", "leap", 6.0], ["brute", "charge", 8.0], ["matriarch", "brood", 9.0]]:
				var seen := false; var end := Time.get_ticks_msec() + 9000
				while not seen and Time.get_ticks_msec() < end:
					if not horde.mons.any(func(m: Horde.Mon) -> bool: return m.kind == t[0]): horde.add(t[0], level.slide(player.p + Vector2(t[2], 0), 1.0))
					for m in horde.mons:
						if m.kind == t[0]:
							if m.state == t[1]: seen = true
							elif (m.p.distance_to(player.p) < 6.3 or m.p.distance_to(player.p) > 11) and t[1] == "brood" or m.p.distance_to(player.p) < 4.5 and m.state == "walk": m.p = level.slide(player.p + Vector2(t[2], 0), 1.0)
					await get_tree().process_frame
				print("PASS " if seen else "ERROR FAIL ", t[0], " ", t[1]); await wait(.3); await snap("move_" + t[1])
		"late":
			fresh(); god = true
			for w: Dictionary in Arms.LIST: player.give(w.id, 3000)
			enter(3); player.select(6); await wait(9); await snap("vault"); report("vault")
			enter(4); player.select(2); await wait(4); await snap("boss1"); player.select(6); await wait(7); await snap("boss2"); report("boss")
			survival(); wave = 11; next_wave(); await wait(8); await snap("wave12"); report("wave12")
	print("PART OK ", part); bye()

func ring(kinds: Array, r0: float, spread := TAU) -> void:
	horde.mons.clear(); horde.dead.clear(); queue.clear()
	for i in kinds.size(): var a := PI * .25 + (i / float(kinds.size()) - .5) * spread; horde.add(kinds[i], level.slide(player.p + Vector2(cos(a), sin(a)) * (r0 + 1.6 * (i % 3)), .6), false)
func arena() -> void:
	part = part if part != "" else "x"; bot = false; god = true; surv = true; fresh(); enter(1); queue.clear(); horde.mons.clear(); player.p = level.slide(level.centre(0) + Vector2(3, 3), .6); await wait(.3)
func crop(n: String) -> void:
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image(); im.get_region(Rect2i(350, 90, 900, 640)).save_png(shot_dir + "/" + n + ".png")
func health() -> float: return horde.mons.reduce(func(h: float, m: Horde.Mon) -> float: return h + m.hp, 0.0)
func hold(t: float, n := "", at := 0.0, f := Callable()) -> void:
	var c := 0.0; var took := n == ""
	while c < t:
		var m := aim_help(player.aim, PI); if m: player.target = m.p
		bot_fire = true; if f.is_valid(): f.call()
		await get_tree().process_frame; c += get_process_delta_time()
		if not took and c > at: took = true; await crop(n)
	bot_fire = false
var bot_fire := false
var free_look := false
func try_gun(i: int) -> void:
	var w: Dictionary = Arms.LIST[i]; await arena(); player.give(w.id, 900); player.cur = i; ring(["husk", "gnawer", "reaver", "husk", "husk", "gnawer", "skitter", "husk", "spitter", "husk", "gnawer", "husk"], 4.5, 1.7); await wait(.3); var h := health(); var k := kills
	var at: float = {rainmaker = 1.25, limpet = 1.5, sinkhole = 2.4, judge = .16, leech = .55, grinder = 1.3, crematory = 1.2, winter = 1.4, sunline = .8, ripsaw = .7, rocket = .3, plasma = .22, orb = 1.0, ion = .9, magma = 1.3}.get(w.id, .5)
	await hold(at + .4, "gun_%s_a" % w.id, at); ring(["husk", "gnawer", "gnawer", "husk", "reaver", "gnawer", "brute", "husk", "marrow", "husk"], 5, 2.2); h = maxf(h, 0); var h2 := health(); await hold(2.0, "gun_%s_b" % w.id, 1.6)
	print("PASS " if kills > k or health() < h2 else "ERROR FAIL ", w.id, " kills ", kills - k, " fps ", Engine.get_frames_per_second(), " nodes ", items.get_child_count())
func try_gear(id: String) -> void:
	await arena(); var w := Arms.find(id); var k := kills; ring(["husk", "gnawer", "husk", "gnawer", "reaver", "husk", "gnawer", "husk", "skitter", "husk", "gnawer", "husk"], 4.5); var ok := false
	match int(w.group):
		4:
			if id == "heart": for m in horde.mons.duplicate(): horde.hurt(m, m.hp + 1, Vector3(1, 0, 0), Vector3(m.p.x, 1, m.p.y), "bullet")
			if id == "heart": await wait(.8); var old := horde.dead.duplicate(); ring(["husk", "reaver", "husk", "husk", "gnawer", "husk", "husk"], 7); horde.dead.assign(old); k = kills
			await wait(.1); player.relic = id; player.target = player.p + Vector2(3, 3); player.use_relic(); await wait(.35); var p0 := horde.mons[0].p; if id == "thread": for q in 6: horde.hurt(horde.mons[0], 30, Vector3(1, 0, 0), Vector3(horde.mons[0].p.x, 1, horde.mons[0].p.y), "bullet"); await wait(.05)
			await wait(.4); await crop("gear_%s_a" % id); ok = horde.mons.size() > 0 and horde.mons[0].p.distance_to(p0) < .8; await wait(1.1); await crop("gear_%s_b" % id); if id != "clock": ok = kills > k
			if id == "clock": print("moved ", horde.mons[0].p.distance_to(p0), " pace ", items.pace)
			await wait(5.8); if id == "clock": print("pace after ", items.pace)
			ok = ok and is_equal_approx(items.pace, 1)
		5:
			player.kits[id] = 1; player.tur = id; player.aim = Vector2(.7, .7); player.target = player.p + Vector2(3, 3); player.use_turret(); await wait(.4); await crop("gear_%s_a" % id); player.p = level.slide(player.p - Vector2(1.5, 1.5), .5)
			for q in 20: await wait(.2); if q in [5, 8, 11]: await crop("gear_%s_%d" % [id, q])
			ok = kills > k and player.kits[id] == 0
		6:
			player.gear = [id]; player.dress(id); await wait(.3); await crop("gear_%s_a" % id); god = id == "echo"; var hp := player.hp
			if id == "echo": player.push = Vector2(14, 0); items.dashed(); await wait(.7); await crop("gear_echo_b"); await wait(1.7); await crop("gear_echo_c"); await wait(.5); ok = kills > k
			elif id == "boiler": player.wear_s.n = 98.0; player.push = Vector2(5, 0); await wait(.25); await crop("gear_boiler_b"); await wait(.4); await crop("gear_boiler_c"); ok = player.wear_s.n < 60 and kills > k
			elif id == "magpie": for i in 14: items.pocket()
			if id == "magpie": ok = player.wear_s.n == 12; await wait(.4); await crop("gear_magpie_a"); k = kills; var h0 := health(); player.hurt(10, player.p + Vector2(1, 0)); await wait(.08); await crop("gear_magpie_b"); ok = ok and health() < h0 - 300 and player.wear_s.n == 0
			if not id in ["echo", "boiler", "magpie"]: player.hp = 90; player.wear_s.since = 9.0; player.hurt(20, player.p + Vector2(1, 0)); await wait(.12); await crop("gear_%s_b" % id); ok = health() < 1e9 and player.hp > 45 and player.wear_s.since < .5
			god = true; hp = 0
	print("PASS " if ok else "ERROR FAIL ", id, " kills ", kills - k)
func joy(axis: int, v: float) -> void: var e := InputEventJoypadMotion.new(); e.axis = axis; e.axis_value = v; e.device = 0; Input.parse_input_event(e)
func tap(b: int) -> void:
	for on in [true, false]: var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = on; e.device = 0; Input.parse_input_event(e); await wait(.07)
func watch(t: float, f: Callable) -> void:
	var c := 0.0
	while c < t: await get_tree().process_frame; c += get_process_delta_time(); f.call(c)
func only(kinds: Array, r: float, spread := TAU) -> void: player.p = level.slide(level.centre(0) + Vector2(3, 3), .6); ring(kinds, r, spread); horde.stats.clear(); horde.shots.clear(); horde.puddles.clear(); player.target = player.p + Vector2(5, 5)
func try_menus() -> void:
	var ok := func(n: String, c: bool, s := "") -> void: print("PASS " if c else "ERROR FAIL ", n, " ", s)
	bot = false; await icons(); saved = {idx = 2}; to_title(); await wait(1.2); await snap("menu_title"); var was := opt.duplicate(); pad = true; ui.device()
	ui.l.opt.grab_focus(); await wait(.4); await snap("menu_title_b"); await tap(JOY_BUTTON_A); await wait(.8); ok.call("A opens options", ui.opts.visible); await snap("menu_blood")
	set_opt("gore", 2); await wait(.1)
	await tap(JOY_BUTTON_DPAD_LEFT); ok.call("pad lowers gore", opt.gore == 1 and fx.gore == 1); await tap(JOY_BUTTON_DPAD_RIGHT); ok.call("pad raises gore", opt.gore == 2)
	for i in 3: await tap(JOY_BUTTON_DPAD_DOWN)
	ok.call("focus never gets lost", get_viewport().gui_get_focus_owner() != null and ui.opts.is_ancestor_of(get_viewport().gui_get_focus_owner()))
	for i in 3: await tap(JOY_BUTTON_RIGHT_SHOULDER); await wait(.5); await snap("menu_opt%d" % i)
	ok.call("RB turns option pages", ui.leaf == 3); await tap(JOY_BUTTON_B); await wait(.3); ok.call("B closes options", not ui.opts.visible and ui.title.visible)
	ui.ink_text("0,0,0"); ok.call("typed colour", opt.blood == "custom" and opt.ink == Color(0, 0, 0)); ui.ink_text("300, 20, x"); ok.call("nonsense is refused", opt.ink == Color(0, 0, 0)); ui.ink_text("255 0 128"); ok.call("spaces work too", opt.ink.is_equal_approx(Color8(255, 0, 128)))
	opt.blood = "white"; tidy_blood(); ok.call("a removed preset turns red", opt.blood == "red"); ui.ink_text("255 0 128")
	ui.open_opts(); await wait(.7); await snap("menu_custom"); ui.close_opts(); for k: String in was: set_opt(k, was[k])
	await arena(); await wait(.4); set_pause(true); await wait(.7); await snap("menu_pause"); await tap(JOY_BUTTON_DPAD_DOWN); await tap(JOY_BUTTON_DPAD_DOWN); await tap(JOY_BUTTON_A); await wait(.5); ok.call("options from pause", ui.opts.visible); await tap(JOY_BUTTON_B); await wait(.2); ok.call("back to pause", ui.pause.visible and state == "pause"); set_pause(false)
	surv = false; idx = 1; player.cash = 2600; player.own = {nine = -1, shotgun = 32, rattler = 200}; player.gear = []; to_shop(); await wait(1.2); await snap("menu_shop0")
	for i in 7: ui.turn(1); await wait(.6); if i in [0, 1, 3, 6]: await snap("menu_shop%d" % (i + 1))
	leave_shop(); await wait(.3); kills = 312; finish(false); await wait(1.0); await snap("menu_over")
func try_inks() -> void:
	await arena(); god = true; var im: Array = []; var L: Array = [["red", 2], ["red", 1], ["red", 0], ["pink", 2], ["green", 2], ["blue", 2], ["black", 2], ["rain", 2]]
	for q: Array in L:
		set_opt("blood", q[0]); set_opt("gore", q[1]); horde.dead.clear(); fx.reset(level); only(["husk", "skitter", "reaver", "husk", "gnawer", "husk", "skitter", "husk", "gnawer"], 3.2); await wait(.1)
		for i in horde.mons.size(): var m := horde.mons[i]; if i < 8: horde.hurt(m, m.top * (3 if i % 2 else 1.02), Vector3(randfn(0, .4), .3, randfn(0, .4)), Vector3(m.p.x, 1, m.p.y), "bullet")
		await wait(1.2); await RenderingServer.frame_post_draw; var c := get_viewport().get_texture().get_image(); im.append(c.get_region(Rect2i(420, 170, 760, 560)))
	var W := Image.create(760 * 4, 1120, false, im[0].get_format()); for i in im.size(): W.blit_rect(im[i], Rect2i(0, 0, 760, 560), Vector2i(i % 4 * 760, i / 4 * 560))
	W.resize(1900, 700); W.save_png(shot_dir + "/inks.png"); print("PASS inks")
func try_tactics() -> void:
	var ok := func(n: String, c: bool, s := "") -> void: print("PASS " if c else "ERROR FAIL ", n, " ", s)
	await arena(); var st := {}; var low := [9.0, 9.0, 0.0]
	var few := []; for i in 12: few.append("gnawer")
	only(few, 6.0); await watch(1.0, func(_c: float) -> void: low[2] = maxf(low[2], horde.pack_was)); await crop("tac_gnawer"); await wait(1.8); ok.call("gnawers gather, then rush", low[2] >= 4 and horde.stats.get("pack rush", 0) > 0, "gathered %d" % low[2])
	only(["skitter", "skitter", "skitter"], 7.0, .5); await watch(5.0, func(_c: float) -> void: for m in horde.mons: low[0] = minf(low[0], player.aim.dot((m.p - player.p).normalized()))); ok.call("skitters dodge and get behind", horde.stats.get("dodge", 0) > 0 and low[0] < -.2, "lowest %.2f" % low[0])
	only(["reaver"], 7.5, .1); var far := [0.0]; var close_ := [9.0]
	await watch(9.0, func(_c: float) -> void: if not horde.mons.is_empty(): var l := horde.mons[0].p.distance_to(player.p); close_[0] = minf(close_[0], l); if close_[0] < 2.2: far[0] = maxf(far[0], l))
	ok.call("reaver stalks, strikes, withdraws", horde.stats.get("leap", 0) + horde.stats.get("ambush", 0) > 0 and far[0] > 3.4, "%s closest %.1f then %.1f" % [horde.stats, close_[0], far[0]])
	only(["marrow"], 2.4, .1); await wait(2.2); ok.call("marrow backs away", horde.mons[0].p.distance_to(player.p) > 3.4, "%.1f" % horde.mons[0].p.distance_to(player.p))
	only(["spitter"], 6.5, .1); joy(JOY_AXIS_LEFT_X, 1); pad = true; var led := [false]
	await watch(5.0, func(_c: float) -> void: if horde.shots.size() > 0 and player.v.length() > 2: var s: Array = horde.shots[0]; if s[4] < .1: led[0] = led[0] or Vector2(s[1].x, s[1].z).normalized().cross((player.p - Vector2(s[0].x, s[0].z)).normalized()) * player.v.normalized().cross((player.p - Vector2(s[0].x, s[0].z)).normalized()) > .01)
	joy(JOY_AXIS_LEFT_X, 0); pad = false; ok.call("spitter leads a moving target", led[0], str(horde.stats))
	only(["spitter"], 5.0, .1); horde.mons[0].tried = true; horde.mons[0].hp = 20; await wait(3); ok.call("dying spitter runs in and bursts", horde.stats.get("suicide", 0) > 0)
	only(["husk"], 6.0, .1); horde.mons[0].tried = true; horde.mons[0].hp = 20; var a := horde.mons[0].p; await wait(.5); ok.call("wounded husk runs", horde.mons[0].p.distance_to(a) > 2.0, "%.1f m in half a second" % horde.mons[0].p.distance_to(a))
	only(["brute", "husk"], 5.0, .3); var b := horde.mons[0]; b.state = "charge"; b.t = 0; b.dash = Vector2(1, 0); b.struck = true; await watch(3.0, func(_c: float) -> void: if b.state == "charge" and b.t > 1.1: b.t = .5); ok.call("brute stuns itself on a wall", horde.stats.get("stun", 0) > 0)
func try_hero() -> void:
	var ok := func(n: String, c: bool, s := "") -> void: print("PASS " if c else "ERROR FAIL ", n, " ", s)
	await arena(); god = false; await icons()
	for i in 4:
		var kind: String = ["husk", "reaver", "marrow", "brute"][i]; only([kind], 2.6, .1); player.hp = 40; player.glory_n = i + 2; var m := horde.mons[0]; m.state = "walk"; horde.hurt(m, m.hp - m.top * .2, Vector3(1, 0, 0), Vector3(m.p.x, 1, m.p.y), "ice"); m.ice = 0; m.state = "reel"; m.t = 0
		await wait(.12); if i == 0: await crop("glory_mark")
		player.use_glory(); var began := not player.exe.is_empty(); var L: float = player.exe.get("len", 1.0); var k: int = player.exe.get("kind", -1)
		for q: float in [.3, .5, .62]:
			while not player.exe.is_empty() and player.exe.t < q: await get_tree().process_frame
			await crop("glory%d_%d" % [k, int(q * 100)])
		await wait(L); for t in 30: if not player.exe.is_empty(): await wait(.1)
		ok.call("glory kill %d on %s" % [k, kind], began and m.dead and player.hp > 55 and player.exe.is_empty(), "health %d" % player.hp)
	only(["husk", "gnawer", "husk", "gnawer", "husk", "gnawer", "husk", "gnawer", "brute"], 2.4); var was := kills; player.use_slam(); await wait(.25); await crop("slam_up"); while player.air > 0: await get_tree().process_frame
	await crop("slam_hit"); await wait(.12); await crop("slam_wave"); ok.call("slam throws them back", kills > was and horde.mons.all(func(m: Horde.Mon) -> bool: return m.p.distance_to(player.p) > 2.0), "killed %d" % (kills - was)); ok.call("slam recharges", player.slam_cd > 7)
	await wait(.5); only(["husk", "gnawer", "husk", "reaver", "husk", "gnawer", "husk", "marrow", "husk", "skitter"], 2.6, 1.6); player.use_rage(); ok.call("no rage without fury", player.rage <= 0); player.fury = 1; was = kills; player.use_rage(); bot_fire = true
	await watch(2.4, func(_c: float) -> void: var m := aim_help(player.aim, PI); if m: player.target = m.p); await crop("rage_a"); await wait(.13); await crop("rage_b"); bot_fire = false; ok.call("rage tears through them", kills - was >= 4, "killed %d" % (kills - was)); await wait(6.5); ok.call("rage ends", player.rage <= 0 and player.fury < .5)
	for id: String in ["shotgun", "thumper"]:
		god = true; only([], 5.0); player.give(id, 50); player.cur = Arms.LIST.find(Arms.find(id)); player.sts[id].draw = 9.0; await wait(.3); player.shoot(player.w()); var im: Array = []
		for q: float in ([.05, .22, .32, .41, .5] if id == "shotgun" else [.05, .3, .5, .75, .95]):
			while player.st().since < q: await get_tree().process_frame
			await RenderingServer.frame_post_draw; var c := get_viewport().get_texture().get_image(); var at := cam.unproject_position(Vector3(player.p.x, 1.2, player.p.y)); im.append(c.get_region(Rect2i(Vector2i(at) - Vector2i(120, 110), Vector2i(240, 220))))
		var strip := Image.create(240 * im.size(), 220, false, im[0].get_format()); for i in im.size(): strip.blit_rect(im[i], Rect2i(0, 0, 240, 220), Vector2i(i * 240, 0))
		strip.resize(strip.get_width() * 2, 440); strip.save_png(shot_dir + "/hands_%s.png" % id)
func try_pad() -> void:
	var ok := func(n: String, c: bool) -> void: print("PASS " if c else "ERROR FAIL ", n)
	bot = false; runs.fill({}); saved = {}; await icons(); await tap(JOY_BUTTON_DPAD_DOWN); ok.call("pad noticed", pad); ok.call("menu has focus", get_viewport().gui_get_focus_owner() is Button); await wait(.2); await snap("pad_title")
	ui.l.new.grab_focus(); await tap(JOY_BUTTON_A); await wait(.4); await tap(JOY_BUTTON_A); await wait(.4); await tap(JOY_BUTTON_A); await wait(.4); ok.call("then the loadout", ui.loadp.visible); await tap(JOY_BUTTON_START); await wait(.8); ok.call("Start starts the game", state == "play")
	await arena(); pad = true; for id in ["judge", "hornet", "limpet", "winter"]: player.give(id, 100)
	var p0 := player.p; joy(JOY_AXIS_LEFT_X, 1); await wait(.5); var mv := player.p - p0; ok.call("left stick moves right", mv.length() > 1 and absf(mv.angle_to(Vector2(1, -1))) < .3); joy(JOY_AXIS_LEFT_X, 0)
	joy(JOY_AXIS_RIGHT_Y, -1); await wait(.4); ok.call("right stick aims up", absf(player.aim.angle_to(Vector2(-1, -1))) < .1); joy(JOY_AXIS_RIGHT_Y, 0)
	horde.add("husk", level.slide(player.p + Vector2(-1, -1).rotated(.18) * 4, .5), false); joy(JOY_AXIS_RIGHT_Y, -1); await wait(.4); ok.call("aim help finds a target", mark != null); joy(JOY_AXIS_TRIGGER_RIGHT, 1); await wait(1.2); ok.call("right trigger fires", player.sts.nine.n > 2); joy(JOY_AXIS_TRIGGER_RIGHT, 0)
	var n0 := player.nades; joy(JOY_AXIS_TRIGGER_LEFT, 1); await wait(.2); joy(JOY_AXIS_TRIGGER_LEFT, 0); ok.call("left trigger throws", player.nades < n0)
	joy(JOY_AXIS_LEFT_X, 1); await wait(.1); await tap(JOY_BUTTON_LEFT_SHOULDER); ok.call("LB dashes", player.dash_cd > 0); joy(JOY_AXIS_LEFT_X, 0)
	await tap(JOY_BUTTON_DPAD_RIGHT); ok.call("D-pad picks a class", player.w().id == "hornet"); await tap(JOY_BUTTON_RIGHT_SHOULDER); ok.call("RB next weapon", player.w().id == "limpet")
	player.gear = ["clock"]; player.relic = "clock"; await tap(JOY_BUTTON_B); ok.call("B uses the artifact", player.relic_cd > 0); player.kits.nailer = 1; await tap(JOY_BUTTON_X); ok.call("X places a turret", items.turrets.size() == 1); await wait(.4); await snap("pad_play")
	await tap(JOY_BUTTON_START); ok.call("Start pauses", state == "pause"); await tap(JOY_BUTTON_START); ok.call("Start resumes", state == "play")
	player.cash = 9000; to_shop(); await wait(.2); await tap(JOY_BUTTON_RIGHT_SHOULDER); ok.call("RB turns shop page", ui.tab == 1); await tap(JOY_BUTTON_DPAD_DOWN); await tap(JOY_BUTTON_A); ok.call("A buys", player.cash < 9000); await tap(JOY_BUTTON_START); ok.call("Start leaves shop", state == "play")
func quit_words() -> void: for q: Slab in [ui.l.pquit, ui.l.equit]: q.cap.text = "Quit to title" if host == null else "Back to the map maker"
func tell(n: String, c: bool, s := "") -> void: print("PASS " if c else "ERROR FAIL ", n, " ", s)
func try_store() -> void:
	bot = false; god = true; begin("store"); await wait(1.2); await snap("store_day"); report("store day"); var hp := player.hp
	tell("shelves and showrooms", level.what.count(1) > 40 and level.what.count(2) > 20, "%d racks, %d walls, %d props" % [level.what.count(1), level.what.count(2), props.size()])
	god = false; for m in horde.mons.slice(0, 3): m.p = level.slide(player.p + Vector2(randf_range(-2, 2), 2.0), .5)
	await wait(3); tell("staff are harmless by day", player.hp >= hp); await snap("store_help"); god = true; tell("staff look at you", horde.mons.any(func(m: Horde.Mon) -> bool: return m.stare))
	var v := horde.mons[0]; horde.hurt(v, 5, Vector3(1, 0, 0), Vector3(v.p.x, 1, v.p.y), "bullet"); tell("hurt one and it turns", v.mad)
	shift = 6.3; await wait(1.2); shift = .1; await wait(2.0); tell("lights go out", night and level.power < .05); god = false; player.hp = player.top
	for k in 60: if player.hp >= player.top: await wait(.15)
	tell("staff attack at night", player.hp < player.top, "health %d" % player.hp); god = true; player.hp = player.top; await snap("store_night")
	horde.clear(); queue.clear(); var c := level.slide(level.centre(0), .6); player.p = c; horde.stats.clear(); var t := horde.add("stocker", level.slide(c + Vector2(6, 0), .9), false); t.mad = true; t.cd = 0; await wait(1.6); await snap("store_throw"); await wait(2.4); tell("stocker throws boxes", horde.stats.get("throw", 0) > 0)
	shift = .1; await wait(1.5); tell("morning comes", not night and level.power > .9)
	for k in need: player.p = level.slide(finds[0][0], .5); await wait(.25)
	tell("door gets built", exit_open and level.door.get_child_count() > 0 and level.door.get_child(-1).visible); player.p = level.slide(level.goal + Vector2(1.9, 1.9), .5); await wait(1.0); await snap("store_door"); player.p = level.goal; await wait(.5); tell("door leads to the armoury", state == "shop"); leave_shop(); await wait(.6); tell("next floor", deep == 2 and idx == 5 and saved.deep == 2); await reachable(5)
func reachable(i: int) -> void:
	var bad := 0; var n := 0; var T0 := Time.get_ticks_msec()
	while n < 12 or Time.get_ticks_msec() - T0 < 4000:
		var L := Level.new(); L.build(Level.THEMES[i], false, 500 + n, fx.vp.get_texture()); L.last_cell = -1; L.flow(L.start); n += 1
		for y in 40: for x in 40: if L.at(x, y) and L.dist[x * 2 + y * 2 * Level.M] >= 9999: bad += 1
		L.free(); await get_tree().process_frame
	tell("every tile can be reached", bad == 0, "%d layouts, %d bad" % [n, bad])
func try_back() -> void:
	bot = false; god = true; begin("back"); await wait(1.2); await snap("back_a"); report("back"); shift = 99; tell("fuses laid out", finds.size() == need and need >= 3)
	var c := level.slide(level.centre(0), .6); var put := func(kind: String, r: float) -> Horde.Mon: horde.clear(); queue.clear(); horde.stats.clear(); player.p = c; player.aim = Vector2(1, 0); player.target = c + Vector2(6, 0); var m := horde.add(kind, level.slide(c + Vector2(r, 0), .5), false); m.cd = 9; return m
	var m: Horde.Mon = put.call("grin", 4.5); await wait(.4); var a := m.p; await wait(1.0); tell("grin is held by your eyes", m.p.distance_to(a) < .2, "moved %.2f from %s to %s, player %s aim %s sees %s state %s props %s" % [m.p.distance_to(a), a, m.p, player.p, player.aim, m.sees, m.state, props_push(a, .5).distance_to(a)]); await snap("back_grin"); player.target = c - Vector2(6, 0); await wait(.6); tell("and comes when you look away", m.p.distance_to(player.p) < 3.0, "%.1f" % m.p.distance_to(player.p))
	m = put.call("hound", 5.0); await wait(1.0); tell("hound hesitates when watched", m.p.distance_to(player.p) > 3.0, "%.1f" % m.p.distance_to(player.p)); await snap("back_hound"); player.target = c - Vector2(6, 0); await wait(1.2); tell("hound pounces when you turn", horde.stats.get("pounce", 0) > 0)
	m = put.call("lurk", 5.5); noise = 0; await wait(1.4); var quiet := m.p.distance_to(player.p); player.target = c - Vector2(6, 0); bot_fire = true; await wait(1.1); bot_fire = false; tell("lurk hears gunfire", quiet > 2.5 and m.p.distance_to(player.p) < quiet - .8, "%.1f to %.1f" % [quiet, m.p.distance_to(player.p)]); await snap("back_lurk")
	shift = .05; await wait(1.4); tell("power cut", night and level.power < .05); await snap("back_dark"); await wait(1.5); tell("grins come with the dark", horde.mons.any(func(q: Horde.Mon) -> bool: return q.kind == "grin")); shift = .05; await wait(1.5)
	for k in need: player.p = level.slide(finds[0][0], .5); await wait(.25)
	tell("lift gets power", exit_open); player.p = level.goal; await wait(.5); tell("lift leads on", state == "shop"); leave_shop(); await wait(.4); tell("next level", deep == 2 and idx == 10); await reachable(6)
func try_hold() -> void:
	await icons(); bot = false; god = true; begin("hold"); player.cash = 6000; await wait(1.4); await snap("hold_rest"); tell("camp is up", camp.on and camp.crew.size() == 5 and camp.resting() and horde.mons.is_empty())
	var c := camp.c; camp.toggle(); var spent := player.cash
	for q: Array in [[0, Vector2(7, 1)], [0, Vector2(7, 3)], [0, Vector2(7, -1)], [2, Vector2(5, 5)], [3, Vector2(-5, 5)], [1, Vector2(9, 1)], [4, Vector2(-7, -1)], [0, Vector2(1, 9)]]:
		player.p = camp.block(level.slide(c + q[1] * .55, .5), .4); camp.pick = q[0]; player.target = c + q[1]; camp.build(); await wait(.12); if q[0] == 1: await snap("hold_build")
	tell("everything can be built", camp.works.size() == 8, "%d built, $%d spent" % [camp.works.size(), spent - player.cash]); var n := camp.works.size(); player.p = c + Vector2(1, 6); player.target = c + Vector2(1, 9); camp.sell(); tell("and sold", camp.works.size() == n - 1); camp.toggle()
	var gone := camp.keep(); tell("camp is saved", saved.mode == "hold" and gone.size() == n - 1)
	for q: Dictionary in camp.crew:
		player.p = camp.block(q.p + Vector2(.8, .8), .4); player.hp = 40; camp.hp = 900; await wait(.15); var o := camp.offer(); if o.is_empty() or o.who != q: tell("talk to " + q.w.name, false, str(o.get("ask"))); continue
		camp.use(); await wait(.2); var good: bool = {shop = state == "shop", heal = player.hp == player.top, fix = camp.hp == Camp.FULL}.get(q.w.job, q.line_t > 0); tell("talk to " + q.w.name, good, q.w.job); if state == "shop": await snap("hold_shop"); leave_shop()
		if q.w.job == "heal": await snap("hold_talk")
	tell("building survives the shop", camp.works.size() == n - 1 and items.turrets.size() == 3)
	player.p = c + Vector2(2.2, 0); await wait(.1); player.p = camp.block(c + Vector2(1.0, 1.9), .4); camp.crew.map(func(q: Dictionary) -> void: q.p = q.home); await wait(.1); var o2 := camp.offer(); tell("generator starts the wave", not o2.is_empty() and o2.who == null or camp.rest > 0); camp.rest = .05; await wait(.3); tell("wave comes", wave == 1 and queue.size() + horde.mons.size() > 10)
	await wait(9.0); await snap("hold_fight"); report("hold"); await wait(5); tell("horde goes for the camp", camp.hp < Camp.FULL or camp.works.size() < n - 1 or camp.works.any(func(w: Dictionary) -> bool: return w.hp < w.w.hp) or kills > 5, "generator %d, %d works, %d kills" % [camp.hp, camp.works.size(), kills])
	queue.clear(); for m in horde.mons.duplicate(): horde.hurt(m, 9999, Vector3(1, 0, 0), Vector3(m.p.x, 1, m.p.y), "bullet")
	await wait(.4); tell("rest after the wave", camp.resting() and camp.crew.all(func(q: Dictionary) -> bool: return q.hp > 0)); var w0 := camp.works.size(); saved = saved.duplicate(true); resume(); await wait(.3); tell("load restores the camp", camp.on and wave == 1 and camp.works.size() == w0 and camp.resting())
	camp.rest = 0; next_wave(); queue.clear(); later(0, "husk", c + Vector2(4, 0)); await wait(.2); camp.hp = 5; camp.strike(c + Vector2(1.6, 0), 50); await wait(.3); tell("losing the generator ends it", state == "end"); await wait(1.2); await snap("hold_lost")
func try_files() -> void:
	bot = false; await icons(); runs.fill({}); saved = {}; slot = 0; to_title(); await wait(.4); pad = true; ui.device(); tell("no save, no continue", not ui.l.cont.visible and not ui.l.load.visible)
	ui.l.new.grab_focus(); await tap(JOY_BUTTON_A); await wait(.6); tell("A opens new game", ui.modes.visible); await tap(JOY_BUTTON_DPAD_DOWN); await wait(.3); await snap("files_modes"); await tap(JOY_BUTTON_B); await wait(.2); tell("B goes back", ui.title.visible); await tap(JOY_BUTTON_A); await wait(.3); await tap(JOY_BUTTON_A); await wait(.3); tell("then pick a slot", ui.files.visible); await tap(JOY_BUTTON_DPAD_DOWN); await tap(JOY_BUTTON_A); await wait(.4); await tap(JOY_BUTTON_START); await wait(.6)
	tell("campaign starts in slot 2", state == "play" and mode == "story" and slot == 1 and not runs[1].is_empty() and runs[0].is_empty(), "%s %s slot %d to %d kit %s full %s" % [state, mode, slot, ui.to_slot, ui.loadp.visible, runs.map(func(r: Dictionary) -> int: return r.size())])
	horde.clear(); queue.clear(); god = true; player.cash = 4321; set_pause(true); await wait(.2); ui.l.psave.grab_focus(); await tap(JOY_BUTTON_A); await wait(.3); for i in 2: await tap(JOY_BUTTON_DPAD_DOWN)
	await tap(JOY_BUTTON_A); await wait(.3); tell("saved into slot 4", runs[3].get("cash", 0) == 4321); await snap("files_save"); await tap(JOY_BUTTON_DPAD_UP); await tap(JOY_BUTTON_DPAD_UP); await tap(JOY_BUTTON_A); await wait(.2); tell("asks before overwriting", ui.sure == 1 and runs[1].cash != 4321); await tap(JOY_BUTTON_B); await wait(.2); tell("back in pause", ui.pause.visible); set_pause(false)
	write_runs("user://selftest_runs.cfg"); var f := ConfigFile.new(); f.load("user://selftest_runs.cfg"); DirAccess.remove_absolute(ProjectSettings.globalize_path("user://selftest_runs.cfg")); runs.assign(f.get_value("runs", "slots", [])); tell("slots survive the disk", runs.size() == 5 and runs[3].cash == 4321)
	to_title(); player.cash = 0; ui.want = "load"; ui.open_sub(ui.files); await wait(.4); await snap("files_load"); ui.use_slot(0); tell("empty slot refuses", state == "title"); ui.use_slot(3); await wait(.4); tell("load brings it back", state == "play" and player.cash == 4321 and slot == 3)
	begin("story", 4); god = true; await wait(.3); player.cash = 777; player.give("judge", 30); horde.hurt(boss, 999999, Vector3(1, 0, 0), Vector3(boss.p.x, 1, boss.p.y), "bullet"); await wait(5.2); finish(true); tell("win offers new game plus", state == "end" and saved.loop == 1 and saved.idx == 8); await wait(.8); await snap("files_won"); retry(); await wait(.5)
	tell("new game plus keeps your things", loop == 1 and idx == 8 and player.cash >= 777 and player.own.has("judge") and horde.hard > 2.5, "hard %.2f" % horde.hard); var k := {}; for i in 400: k[brood()] = 1
	var lost := []; var odd := ["clerk", "stocker", "hound", "lurk", "grin", "tangle", "moth", "bather", "porter", "guest"]; var was_i := idx; var was_l := loop
	for l in 4: for i in 15:
		loop = l; idx = i; var ok_: Array = [] if i < 5 or i == 7 else odd.slice(0, 2) if i == 5 else odd.slice(2, 5) if i == 6 else BROOD[i] if i > 9 else []
		for q in 400: var b := brood(); if b in odd and not b in ok_ or maze(i) and not b in ok_: lost.append([i, l, b])
	loop = was_l; idx = was_i; tell("store staff and yellow room things stay home", lost.is_empty(), str(lost.slice(0, 5))); to_title(); await wait(.4); tell("title says so", ui.l.cont.val.text.contains("+1"), ui.l.cont.val.text); await snap("files_title")
## Plays Holdout with a modest camp and a mediocre shot, three times as fast.
func try_siege(trained := false) -> void:
	bot = false; begin("hold"); god = true; player.give("rattler", 3000); player.select(Arms.LIST.find(Arms.find("rattler"))); var c := camp.c
	for q: Array in [["wall", Vector2(7, 1)], ["wall", Vector2(-7, 1)], ["spike", Vector2(1, 11)], ["nailer", Vector2(5, 5)], ["wall", Vector2(1, -7)]]: camp.put(q[0], c + q[1], 0.0)
	if trained: player.cash = 99999; for q: Dictionary in camp.crew: while camp.train(q): pass
	Engine.time_scale = 3; var log_ := []; var T0 := Time.get_ticks_msec(); var took := 0.0; var low := Camp.FULL; var paid := player.cash
	while Time.get_ticks_msec() - T0 < 46000 and state == "play" and log_.size() < 5:
		if camp.resting():
			if wave > log_.size(): log_.append("wave %d: %d s, generator %d, works %d, crew up %d, cash +%d" % [wave, took, camp.hp, camp.works.size(), camp.crew.filter(func(q: Dictionary) -> bool: return q.hp > 0).size(), player.cash - paid]); print(log_[-1])
			camp.rest = 0; next_wave(); took = 0; paid = player.cash
		var m := aim_help(player.aim, PI); bot_fire = m != null
		if m: player.target = m.p + Vector2(randfn(0, .35), randfn(0, .35))
		if player.p.distance_to(c) > 6: player.p = camp.block(c + Vector2(0, 4), .4)
		await get_tree().process_frame; took += get_process_delta_time()
	bot_fire = false; Engine.time_scale = 1; tell("waves end by themselves", log_.size() >= 3, "%d finished, wave %d has %d left at %s" % [log_.size(), wave, horde.mons.size() + queue.size(), horde.mons.slice(0, 4).map(func(m: Horde.Mon) -> String: return m.kind + str(m.p.round()) + m.state)]); report("siege"); await snap("siege")
func try_crew() -> void:
	await icons(); bot = false; god = true; begin("hold"); player.cash = 20000; await wait(.5); pad = true; ui.device(); await tap(JOY_BUTTON_RIGHT_STICK); await wait(.8); tell("right stick opens the crew", ui.crewp.visible and state == "crew"); await snap("crew_a")
	await tap(JOY_BUTTON_A); tell("A trains Osk", camp.crew[0].lvl == 1 and player.cash == 19600); await tap(JOY_BUTTON_DPAD_RIGHT); await tap(JOY_BUTTON_A); tell("pad changes his order", camp.crew[0].order == 1)
	for i in 3: await tap(JOY_BUTTON_DPAD_DOWN)
	await wait(.3); await tap(JOY_BUTTON_DPAD_LEFT); await tap(JOY_BUTTON_A); await wait(.5); tell("pad reaches Dov", camp.crew[3].lvl == 1); await snap("crew_b"); var w := Arms.find("shotgun"); tell("discount", cut(w.price) < w.price or w.price == 0)
	await tap(JOY_BUTTON_B); await wait(.2); tell("B goes back", state == "play" and ui.hud.visible); pad = false
	for q: Dictionary in camp.crew: for i in 2: camp.train(q)
	ui.open_crew(); await wait(.7); await snap("crew_c"); ui.close_crew()
	for q: Dictionary in camp.crew: while camp.train(q): pass
	tell("everyone fully trained", camp.crew.all(func(q: Dictionary) -> bool: return q.lvl == 3)); tell("black market", depth() == 2)
	saved = snapshot(7).duplicate(true); resume(); await wait(.3); tell("training is saved", camp.crew.all(func(q: Dictionary) -> bool: return q.lvl == 3) and camp.crew[0].order == 1)
	var c := camp.c; camp.breathe(); tell("supplies arrive", drops.size() >= 4); camp.rest = 0; wave = 1; var calm := func() -> void: horde.clear(); queue.clear(); queue.append([1e9, "husk", c, -1])
	calm.call(); for q: Dictionary in camp.crew: camp.command(q, 0)
	camp.shout(); tell("shout: follow", camp.crew.all(func(q: Dictionary) -> bool: return q.order == 1)); player.p = c + Vector2(12, 3); await wait(3.2); tell("they follow you", camp.crew.all(func(q: Dictionary) -> bool: return q.p.distance_to(player.p) < 6.5), str(camp.crew.map(func(q: Dictionary) -> float: return snappedf(q.p.distance_to(player.p), .1)))); await snap("crew_follow")
	camp.shout(); player.p = c + Vector2(3, 0); await wait(1.0); tell("they hold there", camp.crew[3].p.distance_to(c) > 7); camp.shout(); await wait(3.6); tell("and go back", camp.crew[3].p.distance_to(camp.crew[3].home) < 1.0, "%.1f" % camp.crew[3].p.distance_to(camp.crew[3].home))
	var dov: Dictionary = camp.crew[3]; var marl: Dictionary = camp.crew[4]; var brill: Dictionary = camp.crew[2]; player.p = camp.crew[1].p + Vector2(1, -1); player.hp = 30; await wait(1); tell("dressing heals", player.hp > 32, "%.0f" % player.hp)
	brill.hp = 0.0; await wait(5.5); tell("salts get her up", brill.hp > 0); camp.put("wall", brill.home + Vector2(4, 0), 0.0); camp.works[-1].hp = 200.0; await wait(1.0); tell("welding", camp.works[-1].hp > 208)
	calm.call(); var m := horde.add("reaver", c + Vector2(2.4, 0), false); m.hp = 900; m.top = 900; m.tried = true; await wait(1.0); tell("live casing bites", m.hp < 860 or m.dead, "%d" % m.hp)
	calm.call(); for i in 6: horde.add("husk", dov.p + Vector2(-2 + .8 * i, 4), false)
	var b: Variant = camp.bait(horde.mons[0], player.p + Vector2(30, 0)); await wait(.35); await snap("crew_dov"); await wait(2.5); tell("Dov clears a pack and draws them", kills > 2 and (b == null or (b as Vector2).distance_to(dov.p) < .1), "%d kills" % kills)
	calm.call(); horde.stats.clear(); dov.hp = 0.0; camp.crew[1].hp = 0.0; for i in 4: var t := horde.add("brute", marl.p + Vector2(-6 + 4 * i, 11), false); t.tried = true
	var burnt := false; marl.hp = 220.0; for i in 110: if not burnt or not horde.stats.has("kneecap"): await wait(.1); marl.hp = 220.0; burnt = burnt or horde.mons.any(func(x: Horde.Mon) -> bool: return x.burn > 0)
	tell("Marl burns and cripples", burnt and horde.stats.get("kneecap", 0) > 0, "%s burnt %s" % [horde.stats, burnt]); await snap("crew_marl"); calm.call(); camp.crew[1].hp = 220.0; god = false; player.fall = 0; player.hp = 10; player.armour = 0; player.hurt(500, player.p + Vector2(1, 0)); tell("adrenaline saves you once", player.hp > 40); player.dash = 0; player.hurt(5000, player.p + Vector2(1, 0)); tell("but only once", player.hp <= 0)
## The crew fights three waves without you.
func try_alone(trained: bool) -> void:
	bot = false; begin("hold"); god = true; player.cash = 99999
	if trained: for q: Dictionary in camp.crew: while camp.train(q): pass
	Engine.time_scale = 2; var took := 0.0; var T0 := Time.get_ticks_msec(); wave = 2; camp.rest = 0; next_wave()
	while Time.get_ticks_msec() - T0 < 40000 and state == "play" and not camp.resting(): player.p = Vector2(18, 18); await get_tree().process_frame; took += minf(.04, get_process_delta_time())
	Engine.time_scale = 1; print("PASS alone, trained ", trained, ": wave 3 took %d s, kills %d, generator %d, crew up %d, resting %s" % [took, kills, camp.hp, camp.crew.filter(func(q: Dictionary) -> bool: return q.hp > 0).size(), camp.resting()])
## Stands in front of, behind and beside a wall and checks which one opens.
func try_see() -> void:
	bot = false; god = true
	for i: int in [1, 5, 6]:
		mode = "story"; surv = false; deep = 1; fresh(); enter(i); horde.clear(); queue.clear(); var spots := {}
		for y in range(3, 36): for x in range(3, 36):
			if level.at(x, y) or not (level.at(x + 1, y + 1) and level.at(x - 1, y - 1) and level.at(x + 1, y) and level.at(x, y + 1) and level.at(x - 1, y) and level.at(x, y - 1)) and i == 0: continue
			var o := Vector2(x + .5, y + .5) * 2
			for q: Array in [["front", Vector2(1, 1)], ["behind", Vector2(-1, -1)]]:
				var p: Vector2 = o + q[1] * 1.35
				if spots.has(q[0]) or not level.roomy(p, .4) or q[0] == "front" and not (level.roomy(p + Vector2(1.5, 1.5), .9)): continue
				spots[q[0]] = p
		for k: String in spots:
			player.p = spots[k]; player.target = player.p + Vector2(3, 0); focus = Vector3(player.p.x, 0, player.p.y); shift = 99; for n in 40: await get_tree().process_frame
			horde.clear()
			tell("%s %s the wall" % [Level.THEMES[i].name, "in front of" if k == "front" else k], veil < .01 if k == "front" else veil > .99, "veil %.2f" % veil); await snap("see_%d_%s" % [i, k])
	begin("hold"); player.p = camp.c + Vector2(2.4, 2.4); await wait(.6); tell("generator solid in front", camp.ghostly < .01); player.p = camp.c - Vector2(1.6, 1.6); await wait(.6); tell("glass when hidden", camp.ghostly > .6); await snap("see_gen")
## Pulls off feats the way a player would and checks what they unlock.
func try_feats() -> void:
	bot = false; god = false; await icons(); begin("story", 0); tell("nothing unlocked at first", deeds.count() == 0); tell("first run is the old one", player.own.size() == 1 and player.own.has("nine") and player.gear.is_empty() and player.kits.nailer == 1)
	var pen := func() -> void: horde.clear(); queue.clear(); player.p = level.slide(level.centre(0), .6); player.hp = player.top; player.target = player.p + Vector2(5, 0); player.aim = Vector2(1, 0)
	begin("surv", 1); await wait(.3); pen.call(); for i in 9: horde.add("gnawer", player.p + Vector2(4 + .15 * i, .1 * i), false)
	horde.blast(player.p + Vector2(4.5, .4), .1, 1); lob(player.p, player.p + Vector2(4.5, .4), 4, 400, false); await wait(1.6); tell("one grenade", deeds.open("thumper"), str(deeds.n.get("thumper")))
	pen.call(); for i in 10: var m := horde.add("husk", player.p + Vector2(1.2 + .1 * i, 0), false); m.state = "reel"; m.t = 0; player.exe = {}; player.use_glory(); await wait(.75); horde.clear(); player.hp = player.top
	tell("ten glory kills", deeds.open("pistols"), str(deeds.n.get("pistols")))
	pen.call(); var b := horde.add("brute", player.p + Vector2(4, 0), false); b.state = "stun"; b.t = 0; horde.hurt(b, 99999, Vector3(1, 0, 0), Vector3(b.p.x, 1, b.p.y), "bullet"); tell("stunned Brute", deeds.open("judge"))
	pen.call(); player.hp = 9; await wait(.4); tell("not yet", not deeds.open("leech")); player.hp = player.top; await wait(.15); tell("back from the brink", deeds.open("leech"))
	pen.call(); player.fury = 1; player.use_rage(); for i in 26: var m := horde.add("gnawer", player.p + Vector2(1.2, 0), false); if i == 0: m.y = 1.0
	await wait(.05); for m: Horde.Mon in horde.mons.duplicate(): horde.hurt(m, 9999, Vector3(1, 0, 0), Vector3(m.p.x, .5, m.p.y), "fist")
	tell("rage and fists", deeds.open("grinder") and deeds.open("butcher"), str(deeds.n)); await wait(.6); await snap("feat_toast")
	player.rage = 0; pen.call(); player.armour = 100; for i in 12: player.dash = .2; player.hurt(9, player.p + Vector2(1, 0))
	tell("dodges", deeds.open("echo")); player.dash = 0; for i in 5: player.armour = 100; player.hp = player.top; player.exe = {}; player.air = 0; player.hurt(90, player.p + Vector2(1, 0))
	tell("plates soak", deeds.open("bulwark"), str(deeds.n.get("bulwark"))); player.hp = player.top; for i in 3: prop("barrel", player.p + Vector2(9 + i, 5), 25); prop_hurt(props.back(), 99)
	tell("barrel chain", deeds.open("rainmaker")); player.kits.nailer = 3; for i in 3: player.aim = Vector2.from_angle(i * 2.1); player.tur = "nailer"; player.cd = 0; player.use_turret()
	await wait(.1); tell("three turrets", deeds.open("coil"), str(items.turrets.size())); pen.call(); items.reset()
	var ch := horde.add("brute", player.p + Vector2(6, 0), false); for i in 9: var m := horde.add("gnawer", player.p + Vector2(4.6 - .3 * i, .1), false); m.hp = 5
	player.p += Vector2(0, 3); ch.state = "charge"; ch.t = 0; ch.dash = Vector2(-1, 0); ch.struck = true; await wait(.8); tell("trampled friends", deeds.open("limpet"), str(deeds.n.get("limpet")))
	pen.call(); wave = 3; deeds.clean = false; to_shop(); tell("hurt, so no", not deeds.open("carapace")); state = "play"; deeds.clean = true; to_shop(); tell("clean wave", deeds.open("carapace")); wave = 9; leave_shop(); tell("wave ten", wave == 10 and deeds.open("eye"))
	combo = 59; combo_t = 9; pen.call(); var h := horde.add("husk", player.p + Vector2(3, 0), false); horde.hurt(h, 9999, Vector3(1, 0, 0), Vector3(h.p.x, 1, h.p.y), "bullet"); tell("streak", deeds.open("ripsaw"))
	begin("story", 0); clock = 100; nests = 1; open_exit(); tell("quick nests", deeds.open("crematory")); to_shop(); leave_shop(); tell("first sector", deeds.open("carbine") and idx == 1)
	begin("back"); god = true; await wait(.3); pen.call(); shift = .02; await wait(.3); tell("lights out", night and deeds.quiet); shift = .02; await wait(.2); tell("quiet blackout", deeds.open("winter")); shift = 99
	pen.call(); horde.add("grin", player.p + Vector2(4, 0), false); player.target = player.p + Vector2(6, 0); var c0: float = deeds.n.get("clock", 0.0); await wait(2); var c1: float = deeds.n.get("clock", 0.0); tell("staring counts real seconds", c1 - c0 > 1.4 and c1 - c0 < 2.4, "%.2f" % (c1 - c0)); deeds.add("clock", 20)
	begin("store"); deep = 2; to_shop(); leave_shop(); tell("third floor", deeds.open("sinkhole"))
	begin("hold"); wave = 5; camp.crew[1].hp = 0; deeds.wave_done(); tell("one down, so no", not deeds.open("heart")); camp.crew[1].hp = 9; deeds.wave_done(); tell("all standing", deeds.open("heart"))
	begin("story", 4); await wait(.3); horde.hurt(boss, 999999, Vector3(1, 0, 0), Vector3(boss.p.x, 1, boss.p.y), "bullet"); for i in 8: if not deeds.open("hornet"): deeds.add("hornet")
	await arena(); for k in 3: var gr := horde.add("grin", player.p + Vector2(4 + k, 0), false); horde.hurt(gr, 9999, Vector3(1, 0, 0), Vector3(gr.p.x, 1, gr.p.y), "bullet")
	tell("three Grins", deeds.open("choir")); horde.glory(horde.add("brute", player.p + Vector2(4, 0), false), 0, Vector3(1, 0, 0)); tell("Brute torn apart", deeds.open("bell"))
	player.hp = 1; await wait(.1); deeds.n.lantern = 330.0; player.hp = 90; await wait(.1); tell("health back", deeds.open("lantern"), str(deeds.n.lantern))
	player.cash = 5000; await wait(.1); tell("rich", deeds.open("magpie")); deeds.n.boiler = 2999.5; player.v = Vector2(6, 0); joy(JOY_AXIS_LEFT_X, 1); await wait(.6); joy(JOY_AXIS_LEFT_X, 0); tell("long walk", deeds.open("boiler"), str(deeds.n.boiler))
	deeds.n.undertaker = 39.0; player.kits.nailer = 1; player.tur = "nailer"; player.use_turret(); var gn := horde.add("gnawer", player.p + Vector2(3, 0), false); gn.hp = 1; for k in 30: if not deeds.open("undertaker"): await wait(.2)
	tell("turret kills", deeds.open("undertaker"))
	deeds.n.laser = 24.0; deeds.n.plasma = 29.0; deeds.n.ion = 9.0; deeds.n.magma = 59.0; deeds.n.orb = 11.0; player.hp = player.top; var fell := func(kind: String, far: float, how: String) -> void: var fm := horde.add(kind, player.p + Vector2(far, 0), false); horde.hurt(fm, 999999, Vector3(1, 0, 0), Vector3(fm.p.x, 1, fm.p.y), how)
	fell.call("husk", 3, "bullet"); tell("too close, too healthy", not deeds.open("laser") and not deeds.open("orb") and not deeds.open("magma")); fell.call("husk", 11, "bullet"); tell("long shots", deeds.open("laser")); fell.call("spitter", 3, "bullet"); tell("Spitters", deeds.open("plasma")); fell.call("nest", 4, "bullet"); tell("nests", deeds.open("ion")); fell.call("husk", 3, "fire"); tell("burned", deeds.open("magma"))
	player.hp = 15; fell.call("husk", 3, "bullet"); tell("near death", deeds.open("orb")); player.hp = player.top; deeds.felled = -99.0; deeds.got.erase("rocket"); deeds.n.erase("rocket"); fell.call("brute", 4, "bullet"); tell("one Brute is not enough", not deeds.open("rocket")); fell.call("brute", 4, "bullet"); tell("two Brutes", deeds.open("rocket"))
	tell("everything can be unlocked", deeds.count() == Deeds.LIST.size(), "%d missing %s" % [deeds.count(), Deeds.LIST.keys().filter(func(k: String) -> bool: return not deeds.open(k))])
	tell("every piece has a condition", Deeds.SLOTS.all(func(q: Array) -> bool: return deeds.pieces(q[0]).all(func(k: String) -> bool: return k in Deeds.FREE or Deeds.LIST.has(k))))
## Walks the loadout screen with a pad.
func try_kit() -> void:
	bot = false; god = true; runs.fill({}); saved = {}; await icons(); to_title(); await wait(.4); pad = true; ui.device(); for k: String in ["pistols", "judge", "carbine", "thumper", "clock", "echo", "coil"]: deeds.got[k] = true
	deeds.fresh_ = {judge = true}; deeds.n = {ripsaw = 41.0, hornet = 3.0}; ui.l.new.grab_focus(); for i in 3: await tap(JOY_BUTTON_A); await wait(.4)
	tell("loadout opens", ui.loadp.visible and state == "title"); await wait(.8); await snap("kit_side"); await tap(JOY_BUTTON_DPAD_RIGHT); await tap(JOY_BUTTON_DPAD_DOWN); await tap(JOY_BUTTON_A); tell("pad takes a sidearm", deeds.kit.side == "judge", deeds.kit.side)
	await tap(JOY_BUTTON_RIGHT_SHOULDER); await wait(.6); await snap("kit_main"); await tap(JOY_BUTTON_DPAD_RIGHT); await tap(JOY_BUTTON_DPAD_RIGHT); await tap(JOY_BUTTON_A); tell("pad takes a main gun", deeds.kit.main == "carbine", deeds.kit.main); await tap(JOY_BUTTON_DPAD_RIGHT); await tap(JOY_BUTTON_A); tell("locked stays locked", deeds.kit.main == "carbine" and ui.klook == "ripsaw", ui.klook); await wait(.8); await snap("kit_locked")
	for q: Array in [["relic", "clock"], ["wear", "echo"], ["tur", "coil"]]: await tap(JOY_BUTTON_RIGHT_SHOULDER); await wait(.2); for e: Array in ui.kcards: if e[1] == q[1]: e[0].grab_focus(); await tap(JOY_BUTTON_A); await wait(.7); await snap("kit_" + q[0]); tell("takes " + q[1], deeds.kit[q[0]] == q[1])
	await tap(JOY_BUTTON_B); await wait(.3); tell("B goes back to the slots", ui.files.visible and runs[0].is_empty()); await tap(JOY_BUTTON_A); await wait(.3); await tap(JOY_BUTTON_START); await wait(.7)
	tell("you start with it", state == "play" and player.own.get("judge", 0) == 48 and player.own.get("carbine", 0) == 240 and player.relic == "clock" and player.wear == "echo" and player.kits.nailer == 0 and player.kits.coil == 1 and player.w().id == "carbine", str(snapshot(0))); await snap("kit_play")
	begin("hold"); tell("works in Holdout too", player.own.has("shotgun") and player.own.has("judge") and player.relic == "clock"); deeds.write("user://selftest_kit.cfg"); var k := deeds.kit.duplicate(); deeds.got = {}; deeds.kit = Deeds.START.duplicate(); deeds.read("user://selftest_kit.cfg"); DirAccess.remove_absolute(ProjectSettings.globalize_path("user://selftest_kit.cfg")); tell("survives the disk", deeds.kit == k and deeds.got.has("judge")); deeds.got.erase("judge"); deeds.tidy(); tell("locked gear is dropped", deeds.kit.side == "nine")
## Waits for whatever is in the air to arrive, however slowly this machine is drawing.
func landed() -> void:
	for t in 40:
		await wait(.1)
		if items.live.is_empty(): return
## The energy weapons: each has a rule of its own to check.
func try_arms() -> void:
	bot = false; await arena(); god = false; pain = 0
	for q: Array in props.duplicate(): props.erase(q); prop_hash.erase(Vector2i(floori(q[1].x / 2), floori(q[1].y / 2))); q[3].queue_free()
	var row := func(kind: String, k: int, gap_: float) -> Array:
		horde.clear(); player.p = level.slide(level.centre(0), .6); player.target = player.p + Vector2(8, 0); player.aim = Vector2(1, 0); look = Vector2(1, 0); var o := []
		for j in k: var m := horde.add(kind, player.p + Vector2(2.2 + j * gap_, 0), false); m.pin = 9; m.hp = 5000; m.top = 5000; o.append(m)
		return o
	var at := func() -> Vector3: return Vector3(player.p.x + .6, 1.2, player.p.y)
	var hurt_n := func(o: Array) -> int: return o.filter(func(m: Horde.Mon) -> bool: return m.hp < 4999).size()
	var o: Array = row.call("husk", 5, .8); items.laser(player.p, Vector2(1, 0), at.call(), 40); tell("laser goes through three", hurt_n.call(o) == 3, str(hurt_n.call(o)))
	o = row.call("husk", 5, .8); player.spin = 1; items.ion(player.p, Vector2(1, 0), at.call(), 500); tell("ion goes through all, and must recharge", hurt_n.call(o) == 5 and player.spin == 0, str(hurt_n.call(o)))
	o = row.call("husk", 4, .7); items.plasma(Vector2(1, 0), at.call(), 330); await landed(); tell("plasma splashes", hurt_n.call(o) >= 3 and o[0].hp < o[1].hp, "%d hurt, %.0f and %.0f left" % [hurt_n.call(o), o[0].hp, o[1].hp]); tell("bolt is gone", items.live.all(func(e: Dictionary) -> bool: return not e.has("extra") or e.dead == false))
	o = row.call("husk", 4, .8); items.rocket(Vector2(1, 0), at.call(), 240); await landed(); tell("rocket blast reaches", hurt_n.call(o) >= 3, str(hurt_n.call(o)))
	o = row.call("husk", 4, .8); await wait(.1); items.magma(player.p, Vector2(1, 0), at.call(), 60); await wait(.2); tell("magma sets them alight", o[0].burn > 1 and o[0].hp < 4999, "%.0f" % o[0].hp)
	o = row.call("husk", 4, 1.0); player.give("orb", -1); player.own.orb = -1; player.cur = Arms.LIST.find(Arms.find("orb")); player.hp = 50; player.cd = 0; player.shoot(player.w()); tell("the orb takes ten health", is_equal_approx(player.hp, 40), "%.1f" % player.hp); items.reset(); items.orb(Vector2(1, 0), at.call(), 34); await wait(1.0); tell("and zaps several", hurt_n.call(o) >= 3, str(hurt_n.call(o)))
	player.hp = 10; player.armour = 0; player.st().n = 0; bot_fire = true; await wait(.6); bot_fire = false; tell("it never kills you", player.hp > 0 and player.st().n == 0, "%.1f" % player.hp)
	horde.clear(); player.hp = player.top; player.give("ion", 20); player.cur = Arms.LIST.find(Arms.find("ion")); player.spin = 0; player.cd = 0; var n0: int = player.own.ion; bot_fire = true; await wait(.4); tell("ion charges first", player.own.ion == n0); await wait(.9); bot_fire = false; tell("then fires", player.own.ion < n0, "%d" % player.own.ion)
## The second delivery to the armoury, and the difficulty slider.
func try_new() -> void:
	await arena(); await icons(); part = "new2"; var i := Arms.LIST.find(Arms.find("choir")); await try_gun(i)
	await arena(); items.hum.clear(); var a := horde.add("brute", player.p + Vector2(4, 0), false); var hp0 := a.hp; await wait(.1); for k in 4: items.choir(player.p, Vector2(1, 0), Vector3(player.p.x, 1, player.p.y), 30.0); if k == 2: tell("three verses only hurt", hp0 - a.hp < 120, "%.0f" % (hp0 - a.hp))
	tell("the fourth one bursts it", hp0 - a.hp > 300, "%.0f" % (hp0 - a.hp))
	await arena(); var ms := []; for k in 5: ms.append(horde.add("husk", player.p + Vector2(3 + k * .8, 1), false))
	await wait(.1); items.sew(player.p); var h := (ms[4] as Horde.Mon).hp; horde.hurt(ms[0], 40, Vector3(1, 0, 0), Vector3(ms[0].p.x, 1, ms[0].p.y), "bullet"); tell("what one feels, all feel", absf(h - ms[4].hp - 20) < 1, "%.1f" % (h - ms[4].hp)); await wait(8.3); h = ms[4].hp; if not ms[0].dead: horde.hurt(ms[0], 5, Vector3(1, 0, 0), Vector3(ms[0].p.x, 1, ms[0].p.y), "bullet"); tell("until the thread runs out", ms[4].hp == h and items.sewn.is_empty())
	await arena(); player.hp = 40; player.calm = -99; player.kits.lantern = 1; player.tur = "lantern"; player.use_turret(); await wait(3); tell("lamplight mends", player.hp > 48, "%.0f" % player.hp)
	await arena(); player.hp = 40; player.calm = 0; await wait(4); tell("no mending in the first seconds", player.hp == 40); await wait(3.0); tell("then slowly", player.hp > 41.5 and player.hp < 44.5, "%.1f" % player.hp); player.hp = 44.8; await wait(.8); tell("and only part of the way", is_equal_approx(player.hp, 45), "%.1f" % player.hp)
	await arena(); god = false; for q: float in [.25, .9, 2.0]: opt.hard = q; player.hp = 100; player.armour = 0; player.hurt(20, player.p, true); var m := horde.add("husk", player.p + Vector2(9, 0), false); tell("difficulty %d%%" % roundi(q * 100), absf(100 - player.hp - 20 * q) < .01 and is_equal_approx(m.top, Horde.KIND.husk.hp * q * (1 + (horde.hard - 1) * .55)), "took %.1f, husk %.0f" % [100 - player.hp, m.top]); horde.clear()
	opt.hard = .9; god = true; ui.back_to = null; set_pause(true); ui.open_opts(); ui.page(4); await wait(.6); await snap("new_hard"); pad = true; await tap(JOY_BUTTON_DPAD_RIGHT); tell("pad moves the slider", is_equal_approx(opt.hard, .95), str(opt.hard)); await tap(JOY_BUTTON_DPAD_LEFT); tell("and back", is_equal_approx(opt.hard, .9), str(opt.hard)); opt.hard = .9; ui.close_opts(); set_pause(false)
	fresh(); player.cash = 9999; player.give("shotgun", 5); var f0: int = player.own.shotgun; surv = false; idx = 3; to_shop(); buy("crate"); buy("grudge"); buy("lungs"); buy("boots"); buy("temper"); tell("supplies and body", player.own.shotgun > f0 and player.fury == 1 and ups.lungs == 1 and ups.boots == 1 and ups.temper == 1)
	for t in 9: await wait(.6); await snap("new_shop%d" % t); var last: Control = ui.goods.back()[0]; tell("page %d fits" % t, last.global_position.y + last.size.y < 812, "%d things" % ui.goods.size()); ui.turn(1)
## The store's staff behave like staff.
func try_staff() -> void:
	bot = false; god = true; begin("store"); night = true; shift = 99; deep = -20; await wait(1); horde.clear(); queue.clear(); horde.stats.clear()
	var c := level.slide(level.centre(4), .6); var w := Vector2(); var best := 0.0
	for r in 9: for a in 16: # the longest clear stretch in the place
		var o := level.slide(level.centre(r), .6); var u := Vector2.from_angle(a * TAU / 16); var l := 0.0; if u.x + u.y > -.2: continue
		while l < 13 and not level.solid(o.x + u.x * l, o.y + u.y * l) and not level.solid(o.x + u.x * l - u.y * 2, o.y + u.y * l + u.x * 2) and not level.solid(o.x + u.x * l + u.y * 2, o.y + u.y * l - u.x * 2): l += .5
		if l > best: best = l; c = o; w = u
	player.p = c; await wait(.3); print("clear stretch ", best); var at := minf(best - 1, 7.0)
	horde.page_cd = 99; for i in 6: horde.add("clerk", level.slide(c + w * (at - (i % 2) * 1.6) + Vector2(-w.y, w.x) * (i - 2.5) * .7, .5), false).pace = 1.0
	await wait(.8); var s: Array = []; for k in 25: s = horde.mons.map(func(m: Horde.Mon) -> float: return (m.p - c).dot(w)); if s.max() - s.min() >= 1.6 or horde.stats.get("line", 0) <= 20: await wait(.08)
	await snap("staff_line"); tell("they close the aisle in a line", horde.stats.get("line", 0) > 20 and s.max() - s.min() < 1.6, "depth %.1f, held %d" % [s.max() - s.min(), horde.stats.get("line", 0)])
	for k in 40: if not horde.stats.has("closing"): await wait(.15)
	tell("and rush at the end", horde.stats.has("closing")); await snap("staff_rush")
	horde.clear(); horde.stats.clear(); horde.page_cd = 0; for i in 3: horde.add("clerk", level.slide(c + w * at * [.7, 1, 1][i] + Vector2(-w.y, w.x) * [0, 1, -1][i], .5), false); horde.mons[i].sees = i == 0
	horde.mons[1].state = "reel"; horde.mons[1].t = -5; horde.mons[2].state = "reel"; horde.mons[2].t = -5
	await wait(1); await snap("staff_call"); tell("one calls it in", horde.stats.get("call", 0) == 1); for k in 20: if horde.page <= 0: await wait(.15)
	await wait(.2); await snap("staff_page"); tell("and the shop knows", horde.page > 6, "%.1f %s %s" % [horde.page, horde.stats, horde.mons.map(func(m: Horde.Mon) -> String: return "%s %.1f" % [m.state, m.t])])
	horde.clear(); horde.stats.clear(); horde.page_cd = 0; for i in 3: horde.add("clerk", level.slide(c + w * at * [.8, 1, 1][i] + Vector2(-w.y, w.x) * [0, 1, -1][i], .5), false); if i: horde.mons[i].state = "reel"; horde.mons[i].t = -5
	horde.page = 0; await wait(.7); var m := horde.mons[0]; horde.hurt(m, 5, Vector3(w.x, 0, w.y), Vector3(m.p.x, 1, m.p.y), "bullet"); await wait(1.5); tell("a hit stops the call", horde.stats.has("interrupted") and horde.page == 0)
	horde.clear(); horde.stats.clear(); horde.page_cd = 99; var v := horde.add("clerk", level.slide(c + w * at * .85, .5), false); await wait(.1); horde.kill(v, 1, Vector3(), "bullet"); await wait(.9); horde.add("clerk", level.slide(c + w * at, .5), false); var paid := v.k.cash as int
	await wait(2.2); await snap("staff_mend"); for k in 20: if not horde.stats.has("rebuilt"): await wait(.2)
	tell("a dead one is put back together", horde.stats.get("rebuilt", 0) == 1 and horde.mons.size() == 2); await snap("staff_built"); var n: Horde.Mon = horde.mons[1]; tell("but not quite right, and once only", n.used and n.hp < n.top * .61 and n.k.cash == 1 and Horde.KIND.clerk.cash == paid)
	horde.kill(n, 1, Vector3(), "bullet"); await wait(3); tell("it stays down the second time", horde.stats.rebuilt == 1)
	horde.clear(); horde.stats.clear(); v = horde.add("clerk", level.slide(c + w * at * .85, .5), false); await wait(.1); horde.kill(v, 1, Vector3(), "fire"); await wait(.9); horde.add("clerk", level.slide(c + w * at, .5), false); await wait(4); tell("fire keeps them down", not horde.stats.has("rebuilt"))
## What a floor pays: everything that starts there and everything finding the parts brings, killed once, against a campaign sector.
func try_pay() -> void:
	bot = false; god = true
	for i: int in [0, 2, 5, 6]:
		fresh(); mode = "story" if i < 5 else ["store", "back"][i - 5]; deep = 1; surv = false; enter(i); await wait(.5); shift = 99; var got := 0
		if i < 5: for r in range(1, 9): ambush(r)
		for a: Array in finds.duplicate(): player.p = level.slide(a[0], .5); await wait(.2)
		for k in 25: await wait(.2); for m: Horde.Mon in horde.mons.duplicate(): horde.hurt(m, 99999, Vector3(1, 0, 0), Vector3(m.p.x, 1, m.p.y), "bullet")
		got = player.cash; for a: Array in drops: if a[0] == "cash": got += a[3]
		print("pay ", Level.THEMES[i].name, " $", got, " kills ", level_kills); if i > 4: tell("a floor pays its way", got > 1200, str(got))
	fresh(); surv = false; mode = "store"; player.give("shotgun", 5); player.give("rattler", 9000); player.hp = 12; to_shop(); tell("patched up between stages", player.hp == player.top); tell("and a box for each gun", player.own.shotgun == 29 and player.own.rattler == 9000, str(player.own))
	camp.on = false
## Break a lot of things and see what was in them.
func try_loot() -> void:
	await arena(); var n := {}; await icons(); part = "loot"
	for kind: String in LOOT:
		var some := 0
		for k in 200: var was := drops.size(); loot(kind, player.p + Vector2(6, 0)); some += int(drops.size() > was); for a: Array in drops.slice(was): n[a[0]] = n.get(a[0], 0) + 1; a[2].queue_free()
		drops.clear(); tell("%s is worth breaking" % kind, some > 40 and (kind == "crate" or some < 190), "%d of 200" % some)
	print("loot ", n); tell("ducks, tins, hot rounds, turrets and guns turn up", n.has("duck") and n.has("tin") and n.has("hot") and n.keys().any(func(k: String) -> bool: return k.begins_with("w_")))
	await arena(); var x := 0; for w: String in ["duck", "tin", "hot", "turret", "gun"]: find(w, player.p + Vector2(-2.4 + x * 1.2, 2.4 - x * 1.2) + Vector2(1.5, 1.5)); x += 1
	player.magnet = 0.0; await wait(.25); await crop("loot_finds"); await wait(1); await crop("loot_finds2")
	var p0 := player.power; var s0 := player.speed; var c0 := player.cash; take(["duck", player.p, null, 1, 0.0]); take(["hot", player.p, null, 1, 0.0]); take(["hot", player.p, null, 1, 0.0]); take(["tin", player.p, null, 1, 0.0]); tell("they do something", player.cash == c0 + 300 and is_equal_approx(player.power, p0 * 2) and is_equal_approx(player.speed, s0 * 1.45)); await wait(.5); await crop("loot_boost")
	for k: String in boosts: boosts[k] = .1
	for t in 20: if not boosts.is_empty(): await wait(.1)
	tell("and wear off", boosts.is_empty() and is_equal_approx(player.power, p0) and is_equal_approx(player.speed, s0)); boost("hot"); to_shop(); tell("not kept through the shop", is_equal_approx(player.power, p0))
## Lets forty monsters find their own way across a map, draws every path, and scores how sane they look.
func try_nav(i: int) -> void:
	bot = false; god = true; fresh(); surv = false; Level.fixed = true; seed(11); enter(i); Level.fixed = false; queue.clear(); horde.clear(); shift = 99; await wait(.3); shift = 99; seed(5); boss = null
	var home := level.slide(level.centre(0), .6); player.p = home; player.target = home + Vector2(0, 5); var kinds: Array = {5: ["clerk", "clerk", "clerk", "stocker"], 6: ["hound", "hound", "grin", "lurk"], 10: ["tangle"], 11: ["moth"], 12: ["bather"], 13: ["porter"], 14: ["guest"]}.get(i, ["husk", "gnawer", "skitter", "reaver", "husk", "brute", "marrow", "spitter"]); var log := {}; var spots := []
	for r in range(1, 9): for q in 5: spots.append(level.slide(level.spot(r % level.rooms.size(), 1.0), 1.0)) # the womb is one room
	for k in spots.size(): var m := horde.add(kinds[k % kinds.size()], spots[k], false); m.mad = true; log[m] = {path = [m.p], turn = 0.0, stall = 0.0, went = 0.0, head = Vector2(), at = -1.0, wait = 0.0, was = m.p, kind = m.kind}
	var c := 0.0; var n := 0; var why := {}; var where := []; print("props ", props.map(func(a: Array) -> Array: return [a[1].snapped(Vector2(.1, .1)), a[4]]))
	while c < 24:
		await get_tree().process_frame; var d := minf(get_process_delta_time(), .04); c += d; n += 1; queue.clear(); shift = 99
		for m: Horde.Mon in log:
			var q: Dictionary = log[m]; if q.at >= 0: continue
			if m.p.distance_to(home) < 7 or m.dead: q.at = c; continue
			q.wait += d
			if q.wait >= .25:
				var u: Vector2 = m.p - q.was; q.went += u.length(); q.path.append(m.p)
				if u.length() < m.k.speed * .25 * .25: q.stall += .25; var w := "%s %s sees=%s clear=%s" % [m.kind, m.state, m.sees, m.clear]; why[w] = why.get(w, 0.0) + .25; if m.state == "walk": where.append([m.kind, m.p.snapped(Vector2(.1, .1)), m.way.snapped(Vector2(.1, .1)), snappedf(m.bend, .01), snappedf(m.gait, .1)])
				elif q.head != Vector2(): q.turn += absf(q.head.angle_to(u))
				q.head = u if u.length() > .05 else q.head; q.was = m.p; q.wait = 0.0
	var home_ := 0; var turn := 0.0; var went := 0.0; var stall := 0.0; var late := 0.0; var im := Image.create(800, 800, false, Image.FORMAT_RGB8)
	for y in 800: for x in 800: im.set_pixel(x, y, Color(.16, .16, .19) if level.at(x / 20, y / 20) else Color(.42, .4, .38))
	for a: Array in props: for y in range(-4, 5): for x in range(-4, 5): im.set_pixelv(Vector2i(a[1] * 10).clamp(Vector2i(4, 4), Vector2i(795, 795)) + Vector2i(x, y), Color(.6, .35, .1))
	for m: Horde.Mon in log:
		var q: Dictionary = log[m]; home_ += int(q.at >= 0); late += q.at if q.at >= 0 else 24.0; turn += q.turn; went += q.went; stall += q.stall; var col := Color.from_hsv(randf(), .8, 1)
		for k in q.path.size() - 1: for j in 24: var o := Vector2i((q.path[k] as Vector2).lerp(q.path[k + 1], j / 24.0) * 10); if Rect2i(1, 1, 797, 797).has_point(o): im.set_pixelv(o, col); im.set_pixelv(o + Vector2i(1, 0), col)
		if q.at < 0: print("  never arrived: ", q.kind, " at ", m.p, " state ", m.state)
	im.save_png(shot_dir + "/nav_%d.png" % i); print("why ", why); for k in range(0, where.size(), maxi(1, where.size() / 14)): print("where ", where[k])
	print("NAV map %d: arrived %d of 40, average %.1f s, turning %.0f degrees a metre, stuck %.1f s in all, fps %d" % [i, home_, late / 40, rad_to_deg(turn) / maxf(1, went), stall, Engine.get_frames_per_second()])
## First person and over the shoulder.
func try_scene(i: int) -> void:
	bot = false; god = true; fresh(); player.give("carbine", 900); player.give("shotgun", 90)
	if i == 5: begin("store")
	elif i == 6: begin("back")
	else: surv = false; enter(i)
	god = true; player.give("carbine", 900); player.select(8); await wait(1.0); bot = true
	for v in [1, 2]: opt.view = v; look.y = -.05; for k in 3: await wait(2.2); await snap("view_%d_%d_%d" % [i, v, k])
	report("view%d" % i); bot = false
func try_hands(g_: int) -> void:
	await arena(); opt.view = 2; free_look = true
	for i in Arms.LIST.size():
		if Arms.LIST[i].group + int(Arms.LIST[i].id in ["plasma", "orb", "ion", "magma"]) != g_: continue
		player.give(Arms.LIST[i].id, 900); player.cur = i; look = Vector2(.8, -.03); await wait(.9); await snap("hand_" + Arms.LIST[i].id); bot_fire = true; await wait(.55); await snap("fire_" + Arms.LIST[i].id); bot_fire = false; await wait(.2)
func try_husks() -> void: # a crowd of them, seen from over his shoulder and from above
	await arena(); free_look = true; opt.view = 1; look = Vector2(.5, 0); await wait(.3); var f := ahead(); var s := Vector2(-f.y, f.x); horde.clear(); god = true
	for q in [[2.6, .55], [3.6, -.9], [4.4, 1.7], [5.6, .2], [6.4, -1.9], [7.2, 1.1]]: var m := horde.add("husk", player.p + f * q[0] + s * q[1], false); m.pin = 9; m.yaw = atan2(-f.x, -f.y)
	await wait(.5); tell("they stand before him", horde.mons.size() == 6); await snap("husks_tps"); opt.view = 0; await wait(.5); await snap("husks_top"); opt.view = 2; await wait(2.6); await snap("husks_fps")
func try_view() -> void:
	await arena(); free_look = true; opt.view = 0; await wait(.3); var iso := cam.position; next_view(); await wait(.2); tell("over the shoulder", seen() == 1 and cam.position.y < 3 and cam.position.distance_to(iso) > 5); await snap("view_tps")
	for n in [1, 2]:
		opt.view = n; look = Vector2(1.1, 0); await wait(.3); var f := ahead(); horde.clear(); var m := horde.add("brute", player.p + f * 5, false); m.pin = 9; await wait(.1); var h := m.hp; bot_fire = true; await wait(.6); bot_fire = false; tell("what you point at gets hit, view %d" % n, m.hp < h, "%.0f to %.0f" % [h, m.hp]); await snap("view_hit_%d" % n)
		horde.clear(); turn_to(Vector2(.4, 0)); tell("mouse right turns right", (Vector2(-f.y, f.x)).dot(ahead()) > .3); tell("the picture agrees", Vector2(-cam.basis.z.x, -cam.basis.z.z).normalized().dot(f) > .99)
	var at := cam.unproject_position(Vector3(player.p.x + ahead().x * 5, 1.4, player.p.y + ahead().y * 5)); await wait(.1); tell("crosshair in the middle", ui.cross.position.distance_to(ui.cross.get_viewport().get_visible_rect().size / 2) < 2, str(at))
	pad = true
	for blocked in [true, false]:
		for q: Array in props.duplicate(): props.erase(q); prop_hash.erase(Vector2i(floori(q[1].x / 2), floori(q[1].y / 2))); q[3].queue_free()
		player.p = level.slide(level.centre(0) + Vector2(3, 0), .6); look = Vector2(0, 0); var p1 := player.p; if blocked: prop("crate", p1 + Vector2(.35, 1.4), 45)
		await wait(.2); joy(JOY_AXIS_LEFT_Y, -1); await wait(.5); joy(JOY_AXIS_LEFT_Y, 0); var straight := (player.p - p1).normalized().dot(Vector2(0, 1)); await wait(.2)
		if blocked: tell("a crate pushes him aside", straight < .99, "%.3f" % straight)
		else: tell("stick forward walks forward", straight > .99, "%.3f" % straight)
	var x0 := look.x; joy(JOY_AXIS_RIGHT_X, 1); await wait(.3); joy(JOY_AXIS_RIGHT_X, 0); tell("right stick turns", look.x < x0 - .4, "%.2f" % (look.x - x0)); pad = false
	ring(["husk"], 2.2); horde.mons[0].state = "reel"; horde.mons[0].t = 0; player.use_glory(); await wait(.3); await snap("view_glory"); await wait(1.0); player.fury = 1; player.use_rage(); await wait(.5); bot_fire = true; await wait(.5); await snap("view_rage"); bot_fire = false; player.rage = .01; await wait(.2); player.slam_cd = 0; player.use_slam(); await wait(.3); await snap("view_slam"); await wait(.6); for k in 60: if player.air > 0 or player.land > 0 or not player.exe.is_empty(): await wait(.05)
	god = false; player.hurt(20, player.p + Vector2(3, 0)); await wait(.05); await snap("view_hurt"); player.hp = 1; player.armour = 0; player.hurt(9, player.p + Vector2(3, 0)); await wait(.2); tell("you see him fall", seen() == 1); await wait(.7); await snap("view_dead"); opt.view = 0; await wait(.1); tell("and back to above", cam.position.y > 8 and not level.roof.visible)
