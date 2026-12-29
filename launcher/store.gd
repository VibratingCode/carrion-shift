class_name Store extends RefCounted
## The versions on this computer, the versions on offer, and the way from one to the other.
## versions/<id>/CarrionShift.pck is the game's data. The engine next to it is a second name for the launcher's own file, so it takes no space.
var root := ""
var all: Array[Dictionary] = [] # oldest first
var here: Array = [] # ids that were in the folder at the last look
var prefs := {pick = "latest", last = "", skip = "", maker = ""} # maker: the version whose map maker stands next to the launcher. skip: a launcher build that would not start here
func _init(at: String) -> void:
	root = at; DirAccess.make_dir_recursive_absolute(root + "/versions")
	var p: Variant = read(root + "/launcher.json"); if p is Dictionary: for k: String in prefs: if p.get(k) is String: prefs[k] = p[k]
	for id in DirAccess.get_directories_at(root + "/versions"): if good(id) and has(id): here.append(id); var v: Variant = read(root + "/versions/%s/info.json" % id); merge([v if fits(v) and v.id == id else {id = id, title = "", date = "", notes = [], size = 0.0, sha256 = ""}])
## Versions that were put in the folder while the launcher was open. Only whole ones: the note is written last and says how big the data is.
func arrived() -> Array:
	var new := []
	for id in DirAccess.get_directories_at(root + "/versions"):
		if not good(id) or id in here or not has(id): continue
		var v: Variant = read(root + "/versions/%s/info.json" % id); if not fits(v) or v.id != id: continue
		var o := FileAccess.open(pack(id), FileAccess.READ); if o and o.get_length() == int(v.size): merge([v]); here.append(id); new.append(id)
	here = here.filter(func(id: String) -> bool: return has(id)); return new
func picture(id: String) -> Texture2D:
	var f := root + "/versions/%s/pic.jpg" % id; var i := Image.new()
	return ImageTexture.create_from_image(i) if FileAccess.file_exists(f) and i.load_jpg_from_buffer(FileAccess.get_file_as_bytes(f)) == OK else null
static func read(f: String) -> Variant: var t := FileAccess.get_file_as_string(f) if FileAccess.file_exists(f) else ""; return JSON.parse_string(t) if t != "" else null
static func write(f: String, v: Variant) -> void: var o := FileAccess.open(f, FileAccess.WRITE); if o: o.store_string(JSON.stringify(v, " "))
func keep() -> void: write(root + "/launcher.json", prefs)
## Only names like v7 or v7.1 ever become a folder.
static func good(id: String) -> bool: var r := RegEx.create_from_string("^v[0-9]+(\\.[0-9]+)*$"); return r.search(id) != null
static func piece(v: Variant) -> bool: return v is Dictionary and v.get("file") is String and v.get("size") is float and not v.file.contains("..") and not v.file.contains(":") and not v.file.begins_with("/")
static func fits(v: Variant) -> bool:
	return v is Dictionary and v.get("id") is String and good(v.id) and v.get("title") is String and v.get("date") is String and v.get("notes") is Array and v.get("sha256") is String and v.get("size") is float and (not v.has("full") or piece(v.full)) and (not v.has("patch") or piece(v.patch) and v.patch.get("from") is String)
## What a list says about the launcher itself: its build number, its data and its engine.
static func lifts(v: Variant) -> bool:
	if not (v is Dictionary and v.get("build") is float): return false
	for k: String in ["data", "engine"]: if not (piece(v.get(k)) and v[k].get("sha256") is String): return false
	return true
static func rank(id: String) -> int:
	var n := 0; var p := id.substr(1).split(".")
	for i in 3: n = n * 1000 + (int(p[i]) if i < p.size() else 0)
	return n
func merge(more: Array) -> void:
	for v: Variant in more:
		if not fits(v): continue
		var old := find(v.id); if not old.is_empty(): all.erase(old)
		all.append(v)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return rank(a.id) < rank(b.id))
func find(id: String) -> Dictionary:
	if id == "latest": return all[-1] if all.size() > 0 else {}
	for v in all: if v.id == id: return v
	return {}
func pack(id: String) -> String: return root + "/versions/%s/CarrionShift.pck" % id
func has(id: String) -> bool: return FileAccess.file_exists(pack(id))
## The cheapest way to get a version: a chain of updates from one that is here, or the whole thing.
func plan(id: String) -> Dictionary:
	var v := find(id); var chain := []; var size := 0.0; var from := ""
	while v.has("patch"):
		chain.push_front(v); size += v.patch.size; from = v.patch.from
		if has(from): break
		v = find(from); if v.is_empty(): break
	v = find(id); var full: float = v.full.size if v.has("full") else INF
	if from != "" and has(from) and size < full: return {from = from, chain = chain, size = size}
	return {from = "", chain = [v], size = full} if v.has("full") else {}
## Rebuilds a pack from the one before it.
static func join(old: PackedByteArray, p: PackedByteArray) -> PackedByteArray:
	var none := PackedByteArray(); if p.size() < 16 or p.slice(0, 4).get_string_from_ascii() != "CSP1": return none
	var n := p.decode_u32(4); if p.size() < 16 + 16 * n: return none
	var lit := p.slice(16 + 16 * n).decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP); var out := PackedByteArray(); var k := 0
	for i in n:
		var o := p.decode_s64(8 + 16 * i); var l := p.decode_s64(16 + 16 * i)
		if l < 0 or o < -1: return none
		if o == -1: out.append_array(lit.slice(k, k + l)); k += l
		else: out.append_array(old.slice(o, o + l))
	return out
static func sum(b: PackedByteArray) -> String: var h := HashingContext.new(); h.start(HashingContext.HASH_SHA256); h.update(b); return h.finish().hex_encode()
## Runs on a thread. files: what was downloaded, in the order of the plan. Nothing that fails its checksum is ever put in place.
func build(id: String, how: Dictionary, files: Array) -> String:
	var v := find(id); var b := PackedByteArray()
	if how.from == "": b = FileAccess.get_file_as_bytes(files[0]).decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	else:
		b = FileAccess.get_file_as_bytes(pack(how.from))
		for f: String in files: b = join(b, FileAccess.get_file_as_bytes(f))
	for f: String in files: DirAccess.remove_absolute(f)
	if b.is_empty() or sum(b) != v.sha256: return "damaged"
	return put(id, b, v)
func put(id: String, b: PackedByteArray, v: Dictionary) -> String:
	var d := root + "/versions/" + id; DirAccess.make_dir_recursive_absolute(d); var o := FileAccess.open(d + "/new.tmp", FileAccess.WRITE)
	if o == null or not o.store_buffer(b): return "disk"
	o.close(); if not id in here: here.append(id)
	write(d + "/info.json", v); return "" if DirAccess.rename_absolute(d + "/new.tmp", pack(id)) == OK else "disk"
## The engine only opens data with its own name beside it, so every version folder holds a link to the same file.
func engine(id: String, exe: String) -> String:
	var to := root + "/versions/%s/CarrionShift.exe" % id; var size := func(f: String) -> int: var o := FileAccess.open(f, FileAccess.READ); return o.get_length() if o else -1
	if FileAccess.file_exists(to):
		if size.call(to) == size.call(exe): return to
		if DirAccess.remove_absolute(to) != OK: return to
	OS.execute("fsutil", ["hardlink", "create", to.replace("/", "\\"), exe.replace("/", "\\")])
	if not FileAccess.file_exists(to): DirAccess.copy_absolute(exe, to)
	return to if FileAccess.file_exists(to) else ""
## From v16 on the game brings its map maker along. It stands next to the launcher under its own name: two more names for files that are there already, so it takes no space.
const EDITOR := "Carrion Shift Map Maker"
static func edits(id: String) -> bool: return good(id) and rank(id) >= rank("v16")
func editor() -> String: return root + "/" + EDITOR + ".exe"
## Puts the newest one there. The maps next to it are never touched. False when it is still open.
func furnish(exe: String) -> bool:
	var best := ""
	for v in all: if edits(v.id) and has(v.id): best = v.id
	if best == "" or prefs.maker == best and FileAccess.file_exists(editor()) and FileAccess.file_exists(root + "/" + EDITOR + ".pck"): return best != ""
	for q: Array in [[root + "/" + EDITOR + ".pck", pack(best)], [editor(), exe]]:
		if FileAccess.file_exists(q[0]) and DirAccess.remove_absolute(q[0]) != OK: return false
		OS.execute("fsutil", ["hardlink", "create", q[0].replace("/", "\\"), q[1].replace("/", "\\")])
		if not FileAccess.file_exists(q[0]) and DirAccess.copy_absolute(q[1], q[0]) != OK: return false
	prefs.maker = best; keep(); return true
## All versions share your saves. Before a different one touches them, a copy is put aside.
func guard(id: String, saves: String) -> bool:
	if prefs.last == id: return false
	var some := false; var to := saves + "/backups/before %s" % id
	for f in (DirAccess.get_files_at(saves) if DirAccess.dir_exists_absolute(saves) else PackedStringArray()): if f.begins_with("carrion") and f.ends_with(".cfg"): DirAccess.make_dir_recursive_absolute(to); some = DirAccess.copy_absolute(saves + "/" + f, to + "/" + f) == OK or some
	return some
