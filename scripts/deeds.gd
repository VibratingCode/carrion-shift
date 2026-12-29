class_name Deeds extends Node
## What you start a run with, and the feats that unlock each piece. Every piece has a condition of its own.
const PATH := "user://carrion_unlocks.cfg"
const SLOTS := [["side", "Sidearm"], ["main", "Main gun"], ["relic", "Artifact"], ["wear", "Armour"], ["tur", "Turret"]]
const START := {side = "nine", main = "", relic = "", wear = "", tur = "nailer"}
const FREE := ["", "nine", "shotgun", "rattler", "nailer"]
## id: [how to unlock it, how many times, what the counter counts]
const LIST := {
	pistols = ["Do ten glory kills.", 10, "glory kills"],
	judge = ["Make a charging Brute hit a wall, and kill it while it is stunned.", 1, ""],
	leech = ["Drop below 15 health, then get back to full without leaving the level.", 1, ""],
	carbine = ["Clear the first sector of the campaign.", 1, ""],
	ripsaw = ["Reach a 60 kill streak.", 60, "best streak"],
	hornet = ["Kill eight monsters while they are off the ground. A slam throws them up.", 8, "caught in the air"],
	grinder = ["Kill 25 monsters in one rage.", 25, "best rage"],
	thumper = ["Kill six monsters with one frag grenade.", 6, "best grenade"],
	rainmaker = ["Set off three barrels within two seconds.", 3, "best chain"],
	limpet = ["Stand so that charging Brutes trample five of their friends to death.", 5, "trampled"],
	sinkhole = ["Reach floor 3 of Ändlös.", 3, "deepest floor"],
	crematory = ["Destroy every nest in a sector within three minutes.", 1, ""],
	winter = ["Get through a power cut in the yellow rooms without firing a gun.", 1, ""],
	sunline = ["Kill the Matriarch.", 1, ""],
	laser = ["Kill 25 monsters from more than ten metres away.", 25, "long shots"],
	rocket = ["Kill two Brutes within ten seconds.", 1, ""],
	plasma = ["Kill 30 Spitters.", 30, "Spitters killed"],
	orb = ["Kill 12 monsters while you have 20 health or less.", 12, "killed near death"],
	ion = ["Destroy ten nests.", 10, "nests destroyed"],
	magma = ["Burn 60 monsters to death.", 60, "burned"],
	clock = ["Hold Grins still with your eyes for 20 seconds in total.", 20, "seconds"],
	heart = ["Finish wave 5 or later in Holdout with the whole crew standing.", 1, ""],
	eye = ["Reach wave 10 in Survival.", 10, "best wave"],
	bulwark = ["Let armour plates soak up 250 damage.", 250, "soaked up"],
	carapace = ["Clear a Survival wave, from wave 3 on, without being hurt.", 1, ""],
	echo = ["Dash through 12 attacks that would have hit you.", 12, "dodged"],
	coil = ["Have three turrets standing at once.", 3, "most at once"],
	choir = ["Kill three Grins.", 3, "Grins killed"],
	thread = ["Kill 12 monsters within one second.", 12, "best second"],
	bell = ["Finish a Brute with a glory kill.", 1, ""],
	lantern = ["Get 400 health back in total, by any means.", 400, "health back"],
	undertaker = ["Let turrets make 40 kills for you.", 40, "turret kills"],
	boiler = ["Cover three kilometres on foot.", 3000, "metres"],
	magpie = ["Hold $5000 at once.", 5000, "most held"],
	butcher = ["Punch ten monsters to death. Rage puts your fists up.", 10, "punched out"]}
var g: Node
var got := {}
var n := {}
var kit := START.duplicate()
var fresh_ := {} # unlocked, but not looked at yet
var news: Array[String] = []
var low := false
var clean := true
var quiet := false
var rage_n := 0
var bangs: Array[float] = []
var rush: Array[float] = []
var hp0 := 0.0
var felled := -99.0
func open(id: String) -> bool: return id in FREE or got.has(id)
func count() -> int: return LIST.keys().filter(open).size()
func add(id: String, by := 1.0) -> void: best(id, n.get(id, 0.0) + by)
func best(id: String, v: float) -> void:
	if g.made.on: return
	if got.has(id): return
	n[id] = maxf(n.get(id, 0.0), v)
	if n[id] < LIST[id][1]: return
	got[id] = true; fresh_[id] = true; news.append(id); save()
## The pieces that fit a slot, in the order the armoury has them. An empty id means going without.
func pieces(slot: String) -> Array:
	var out: Array = [] if slot in ["side", "tur"] else [""]
	for w: Dictionary in Arms.all(): if w.group in {side = [0], main = [1, 2, 3], relic = [4], wear = [6], tur = [5]}[slot]: out.append(w.id)
	return out
func choose(slot: String, id: String) -> bool:
	if not open(id): return false
	kit[slot] = id; save(); return true
func tidy() -> void:
	for q: Array in SLOTS: if not open(kit[q[0]]) or not kit[q[0]] in pieces(q[0]): kit[q[0]] = START[q[0]]
## Hands the chosen gear to a brand new run.
func equip(p: Player) -> void:
	tidy()
	for s: String in ["side", "main"]:
		if kit[s] in ["", "nine"]: continue
		p.give(kit[s], Arms.find(kit[s]).ammo); p.cur = Arms.LIST.find(Arms.find(kit[s]))
	if kit.relic != "": p.gear.append(kit.relic); p.relic = kit.relic
	if kit.wear != "": p.gear.append(kit.wear); p.dress(kit.wear)
	for t: String in p.kits: p.kits[t] = 1 if t == kit.tur else 0
	p.tur = kit.tur
## ---------- feats that need more than one line where they happen ----------
func entered() -> void: felled = -99.0; low = false; clean = true; quiet = false; bangs.clear(); rush.clear(); hp0 = 9999.0
func killed(m: Horde.Mon, how: String) -> void:
	if m.kind == "brute" and m.state == "stun": add("judge")
	if m.kind == "matriarch": add("sunline")
	if m.kind == "grin": add("choir")
	if m.kind == "spitter": add("plasma")
	if m.kind == "nest": add("ion")
	if m.kind == "brute": if g.clock - felled < 10: add("rocket")
	if m.kind == "brute": felled = g.clock
	if how == "fire": add("magma")
	if g.player.hp > 0 and g.player.hp <= 20: add("orb")
	if m.p.distance_to(g.player.p) > 10: add("laser")
	rush.append(g.clock); while rush[0] < g.clock - 1: rush.pop_front()
	best("thread", rush.size())
	if m.y > .3: add("hornet")
	if how == "fist": add("butcher")
	if g.player.rage > 0: rage_n += 1; best("grinder", rage_n)
	best("ripsaw", g.combo)
func bang() -> void:
	bangs.append(g.clock); while bangs[0] < g.clock - 2: bangs.pop_front()
	best("rainmaker", bangs.size())
func run(d: float) -> void:
	var p: Player = g.player; if p.hp > hp0: add("lantern", p.hp - hp0)
	hp0 = p.hp; best("magpie", p.cash); if p.v.length() > .5: add("boiler", p.v.length() * d)
	if p.hp > 0 and p.hp < 15: low = true
	if low and p.hp >= p.top: low = false; add("leech")
	best("coil", g.items.turrets.size())
func wave_done() -> void:
	if g.camp.on:
		if g.wave >= 5 and g.camp.crew.all(func(q: Dictionary) -> bool: return q.hp > 0): add("heart")
	elif g.wave >= 3 and clean: add("carapace")
func dark(on: bool) -> void:
	if on: quiet = true
	elif quiet: quiet = false; add("winter")
## ---------- file ----------
func load_() -> void:
	if g.part != "" or g.bot: return
	read(PATH)
func read(path: String) -> void:
	var c := ConfigFile.new(); if c.load(path) != OK: return
	for q in [["got", got], ["n", n], ["kit", kit], ["fresh", fresh_]]: var v: Variant = c.get_value("loadout", q[0], {}); if v is Dictionary: q[1].merge(v, true)
	tidy()
func save() -> void: if g.real(): write(PATH)
func write(path: String) -> void:
	var c := ConfigFile.new()
	for q in [["got", got], ["n", n], ["kit", kit], ["fresh", fresh_]]: c.set_value("loadout", q[0], q[1])
	c.save(path)
