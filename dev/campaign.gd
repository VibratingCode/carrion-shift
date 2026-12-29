extends RefCounted
## Maps put in a row: get out of one and you walk into the next. One small file each, in maps/campaigns.
const FOLDER := "/campaigns"
var k: Node # the maker
var now := {} # the one being played: {file, c, i, kit}
func dir() -> String:
	return k.dir() + FOLDER
func files() -> Array:
	var o := []
	for f in DirAccess.get_files_at(dir()):
		if f.ends_with(".json"):
			o.append(dir() + "/" + f)
	return o
static func blank(n: String) -> Dictionary:
	return {name = n, intro = "", outro = "", keep = true, maps = []}
static func read(f: String) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(f))
	if not d is Dictionary or not d.get("maps") is Array:
		return {}
	var o := blank("Campaign")
	for q: String in ["name", "intro", "outro"]:
		if d.get(q) is String:
			o[q] = d[q]
	o.keep = d.get("keep", true) == true
	o.maps = d.maps.filter(func(q: Variant) -> bool: return q is String and q == String(q).get_file())
	return o
func save(f: String, c: Dictionary) -> bool:
	return k.store(f, JSON.stringify(c, "\t"))
## A file name nobody uses yet.
func fresh(n: String) -> String:
	var s: String = k.slug(n)
	if s == "":
		s = "campaign"
	var f := dir() + "/" + s + ".json"
	var i := 2
	while FileAccess.file_exists(f):
		f = "%s/%s-%d.json" % [dir(), s, i]
		i += 1
	return f
## Out of the way, into the folder called old.
func bin(f: String) -> void:
	DirAccess.rename_absolute(f, "%s/old/campaign-%s-%d.txt" % [k.dir(), f.get_file().trim_suffix(".json"), int(Time.get_unix_time_from_system())])
	k.prefs.get("far", {}).erase(f.get_file())
	k.keep_prefs()
## The map as it is on the drawing table if it is the one that lies open, or else as it was saved.
func fetch(n: String) -> Dictionary:
	var f: String = k.dir() + "/" + n
	if f == k.path:
		return k.m.duplicate(true)
	return Made.read(f) if FileAccess.file_exists(f) else {}
static func title(d: Dictionary, n: String) -> String:
	return String(d.name) if String(d.get("name", "")) != "" else n.trim_suffix(".json")
func far(f: String) -> int:
	return int(k.prefs.get("far", {}).get(f.get_file(), {}).get("i", 0))
## The next map from here on that is really there, or -1.
func after(c: Dictionary, i: int) -> int:
	while i < c.maps.size():
		if not fetch(c.maps[i]).is_empty():
			return i
		i += 1
	return -1
func start(f: String, from_start := true) -> void:
	var c := read(f)
	if c.is_empty():
		return
	var kept: Dictionary = k.prefs.get("far", {}).get(f.get_file(), {})
	var i := after(c, 0 if from_start else int(kept.get("i", 0)))
	if i < 0:
		k.desk.say("There is no map in it yet")
		return
	now = {file = f, c = c, i = i, kit = {} if from_start else kept.get("kit", {})}
	k.leave_table()
	go()
func go() -> void:
	var d := fetch(now.c.maps[now.i])
	if int(now.i) == after(now.c, 0) and now.c.intro != "":
		d.rules.intro = now.c.intro + ("|" + d.rules.intro if d.rules.intro != "" else "")
	k.g.made.enter(k.readied(d))
	wear(now.kit)
## Everything he carries, written down.
func pack() -> Dictionary:
	var p: Player = k.g.player
	return {own = p.own.duplicate(), cur = p.cur, nades = p.nades, armour = p.armour, cash = p.cash, gear = p.gear.duplicate(), relic = p.relic, wear = p.wear, kits = p.kits.duplicate(), tur = p.tur}
func wear(q: Dictionary) -> void:
	if q.is_empty() or not now.c.keep:
		return
	var p: Player = k.g.player
	for id: String in q.own: # what the map hands out comes on top
		if not Arms.find(id).is_empty():
			p.own[id] = -1 if id == "nine" else maxi(int(q.own[id]), int(p.own.get(id, 0)))
	p.nades = maxi(p.nades, int(q.nades))
	p.armour = maxf(p.armour, q.armour)
	p.cash = int(q.cash)
	p.gear = q.gear.duplicate()
	p.relic = q.relic
	p.dress(q.wear)
	for id: String in q.kits:
		p.kits[id] = maxi(int(q.kits[id]), int(p.kits.get(id, 0)))
	p.tur = q.tur
	if int(q.cur) < Arms.LIST.size() and p.own.has(Arms.LIST[int(q.cur)].id):
		p.select(int(q.cur))
## He got out. What the button says now, or "" when there is nothing after this.
func won() -> String:
	if now.is_empty():
		return ""
	var i := after(now.c, now.i + 1)
	if not k.prefs.has("far"):
		k.prefs.far = {}
	if i < 0:
		k.prefs.far.erase(now.file.get_file())
		k.keep_prefs()
		return ""
	now.next = i
	now.kit = pack()
	k.prefs.far[now.file.get_file()] = {i = i, kit = now.kit}
	k.keep_prefs()
	return title(fetch(now.c.maps[i]), now.c.maps[i])
func onward() -> void:
	now.i = now.next
	now.erase("next")
	go()
func line() -> String:
	return "" if now.is_empty() else "\n%s, map %d of %d" % [now.c.name, now.i + 1, now.c.maps.size()]
