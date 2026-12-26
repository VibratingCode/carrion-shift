extends Control
## One window for every version of Carrion Shift: pick one, press play. Updates are only what changed.
const BONE := Color(.93, .88, .81)
const DIM := Color(.66, .58, .53)
const GOLD := Color(.97, .77, .26)
const LIST := "https://github.com/VibratingCode/carrion-shift/releases/latest/download/versions.json"
const FILES := "https://github.com/VibratingCode/carrion-shift/releases/download/"
const PICS := {v4 = "store", v5 = "crew", v6 = "loadout", v7 = "campaign"}
var store: Store
var big := SystemFont.new()
var body := SystemFont.new()
var rows := VBoxContainer.new()
var by := {} # version id -> its row
var pic := TextureRect.new()
var name_ := Label.new()
var when := Label.new()
var notes := Label.new()
var line := Label.new()
var go: Slab
var drop: Slab
var bar := ColorRect.new()
var web := HTTPRequest.new()
var pick := "latest"
var busy := false
var goal := 0.0
var had := 0.0
var sure := false
var online := {} # what the last list offered
var arg := {}
var pad := false
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): var q := a.trim_prefix("--").split("=", true, 1); arg[q[0]] = q[1] if q.size() > 1 else ""
	for q: Array in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]: var e := InputEventJoypadButton.new(); e.button_index = q[1]; e.device = -1; if not InputMap.action_has_event(q[0], e): InputMap.action_add_event(q[0], e)
	Sfx.me = self; big.font_names = PackedStringArray(["Impact", "Bahnschrift", "Arial Black"]); body.font_names = PackedStringArray(["Bahnschrift", "Segoe UI", "Arial"]); body.font_weight = 600; body.font_stretch = 85
	var th := Theme.new(); th.default_font = body; th.default_font_size = 21; theme = th; get_window().title = "Carrion Shift"
	store = Store.new(home()); pick = store.prefs.pick
	add_child(Slab.pane(Slab.ROOM, true)); var logo := text(self, "Carrion Shift", 92, Vector2(48, 14), big); logo.material = Slab.skin(Slab.LOGO)
	var left := Slab.pane(Slab.PLATE); left.position = Vector2(40, 142); left.size = Vector2(390, 530); add_child(left); left.material.set_shader_parameter("size", left.size)
	var sc := ScrollContainer.new(); sc.position = Vector2(26, 44); sc.size = Vector2(340, 460); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.follow_focus = true; left.add_child(sc); rows.size_flags_horizontal = 3; rows.add_theme_constant_override("separation", 5); sc.add_child(rows)
	pic.position = Vector2(462, 142); pic.size = Vector2(698, 330); pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; pic.clip_contents = true; add_child(pic)
	var sh := ColorRect.new(); sh.color = Color(.03, .02, .02, .93); sh.position = Vector2(462, 392); sh.size = Vector2(698, 200); add_child(sh)
	name_ = text(self, "", 40, Vector2(484, 398), big); when = text(self, "", 19, Vector2(700, 418)); when.modulate = DIM; when.size.x = 438; when.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	notes = text(self, "", 19, Vector2(486, 452)); notes.size = Vector2(654, 134); notes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; notes.modulate = Color(BONE, .88)
	var back := ColorRect.new(); back.color = Color(0, 0, 0, .7); back.position = Vector2(462, 594); back.size = Vector2(698, 6); add_child(back); bar.color = Color(.78, .07, .05); bar.position = back.position; bar.size = Vector2(0, 6); add_child(bar)
	go = slab(self, "Play", press, 34, 66); go.position = Vector2(462, 608); go.size = Vector2(440, 66); drop = slab(self, "Remove", remove, 24, 66); drop.position = Vector2(914, 608); drop.size = Vector2(246, 66); drop.tone = "ui_back"
	line = text(self, "", 18, Vector2(462, 682)); line.modulate = DIM; line.size.x = 698
	web.use_threads = true; web.max_redirects = 8; web.accept_gzip = false; add_child(web)
	fill(); go.grab_focus(); if arg.has("test"): test()
	else: look_up()
## Next to the launcher if that can be written to, otherwise in the user's own folder.
func home() -> String:
	if arg.has("root"): return arg.root
	var d := OS.get_executable_path().get_base_dir(); var f := FileAccess.open(d + "/launcher.json", FileAccess.READ_WRITE if FileAccess.file_exists(d + "/launcher.json") else FileAccess.WRITE)
	return d if f else OS.get_user_data_dir()
func text(p: Node, t: String, s: int, at: Vector2, f: Font = null) -> Label:
	var a := Label.new(); a.text = t; a.position = at; a.add_theme_font_size_override("font_size", s); a.mouse_filter = Control.MOUSE_FILTER_IGNORE; if f: a.add_theme_font_override("font", f)
	p.add_child(a); return a
func slab(p: Node, t: String, f: Callable, s := 26, h := 58.0) -> Slab:
	var b := Slab.new(t, s, h); b.cap.add_theme_font_override("font", big); b.val.add_theme_font_size_override("font_size", 18); b.val.modulate = GOLD; b.pressed.connect(f); p.add_child(b); return b
func size_of(n: float) -> String: return "%.0f MB" % (n / 1e6) if n >= 1e7 else "%.1f MB" % (n / 1e6) if n >= 1e5 else "%d KB" % ceili(n / 1000)
func fill() -> void:
	var held := get_viewport().gui_get_focus_owner(); var on: String = by.find_key(held) if held and held in by.values() else ""
	for c in rows.get_children(): rows.remove_child(c); c.queue_free()
	by.clear(); row("latest", "Always the newest"); for i in range(store.all.size() - 1, -1, -1): row(store.all[i].id, store.all[i].id + "  " + store.all[i].title)
	if store.find(pick).is_empty() and pick != "latest": pick = "latest"
	show_(); if on != "" and by.has(on): by[on].grab_focus()
func row(id: String, t: String) -> void:
	var b := slab(rows, t, func() -> void: choose(id), 23, 51); b.inset = 18; b.val.offset_right = -16; by[id] = b; b.tone = "ui_tick"; var v := store.find(id); if v.is_empty(): return
	b.val.text = v.id if id == "latest" else "Ready" if store.has(id) else size_of(store.plan(id).get("size", 0.0))
func choose(id: String) -> void:
	if busy: return
	pick = id; sure = false; store.prefs.pick = id; store.keep(); show_()
func show_() -> void:
	for id: String in by: by[id].bg.material.set_shader_parameter("on", 1.0 if id == pick else 0.0); by[id].cap.modulate = Color.WHITE if id == pick else Color(1, 1, 1, .72)
	var v := store.find(pick); drop.visible = not v.is_empty() and store.has(v.id) and online.has(v.id); drop.cap.text = "Sure?" if sure else "Remove"; go.size.x = 440 if drop.visible else 698
	if v.is_empty(): name_.text = "Nothing here yet"; when.text = ""; notes.text = "The launcher needs the internet once, to fetch the game."; go.cap.text = "Try again"; go.val.text = ""; pic.texture = load("res://pics/title.jpg"); return
	name_.text = v.id + "  " + v.title; when.text = v.date; notes.text = "\n".join(v.notes.map(func(s: Variant) -> String: return "•  " + str(s))); pic.texture = load("res://pics/%s.jpg" % PICS.get(v.id, "title"))
	go.cap.text = "Play" if store.has(v.id) else "Update and play" if store.plan(v.id).get("from", "") != "" else "Download and play"; go.val.text = "" if store.has(v.id) else size_of(store.plan(v.id).get("size", 0.0))
func fetch(url: String, to := "") -> Array:
	web.download_file = to; web.timeout = 12.0 if to == "" else 0.0
	if web.request(url) != OK: return [0, PackedByteArray()]
	var r: Array = await web.request_completed; return [r[1] if r[0] == HTTPRequest.RESULT_SUCCESS else 0, r[3]]
func look_up() -> void:
	busy = true; line.text = "Looking for updates"; var r := await fetch(arg.get("list", LIST)); busy = false; var had_ := store.all.map(func(v: Dictionary) -> String: return v.id)
	var j: Variant = JSON.parse_string(r[1].get_string_from_utf8()) if r[0] == 200 else null
	if j is Dictionary and j.get("versions") is Array:
		store.merge(j.versions); for v: Variant in j.versions: if Store.fits(v) and v.has("full"): online[v.id] = true
		var new := store.all.filter(func(v: Dictionary) -> bool: return not v.id in had_).size(); line.text = "Up to date" if new == 0 else "1 new version" if new == 1 else "%d new versions" % new
	else: line.text = "No update list could be reached. Everything marked Ready still plays."
	fill()
func press() -> void:
	if busy: return
	var v := store.find(pick); if v.is_empty(): look_up(); return
	if not store.has(v.id): await get_it(v.id)
	if store.has(v.id): await play(v.id)
func get_it(id: String, whole := false) -> void:
	var how := store.plan(id); if whole: how = {from = "", chain = [store.find(id)], size = store.find(id).full.size} if store.find(id).has("full") else {}
	if how.is_empty(): line.text = "%s cannot be downloaded right now." % id; return
	busy = true; goal = how.size; had = 0; var files := []
	for v: Dictionary in how.chain:
		var q: Dictionary = v.patch if how.from != "" else v.full; var to := store.root + "/versions/%d.tmp" % files.size(); line.text = "Fetching %s, %s" % [v.id, size_of(goal)]; var r := await fetch(arg.get("files", FILES) + q.file, to); files.append(to); had += q.size
		if r[0] != 200:
			for f: String in files: DirAccess.remove_absolute(f)
			busy = false; line.text = "The download stopped. Press again to retry."; show_(); return
	line.text = "Putting %s together" % id; var out := []; var t := Thread.new(); t.start(func() -> void: out.append(store.build(id, how, files))); while t.is_alive(): await get_tree().process_frame
	t.wait_to_finish(); busy = false; had = 0; goal = 0
	if out[0] == "damaged" and how.from != "" and store.find(id).has("full"): line.text = "That update did not fit. Fetching the whole version."; await get_it(id, true); return
	line.text = {"": "%s is ready" % id, "damaged": "The download was damaged and has been thrown away.", "disk": "There is no room, or the folder cannot be written to."}[out[0]]; fill()
func play(id: String) -> void:
	busy = true; line.text = "Starting %s" % id; go.cap.text = "Starting"; var saves: String = arg.get("saves", OS.get_data_dir() + "/Godot/app_userdata/Carrion Shift"); store.guard(id, saves); await get_tree().create_timer(.15).timeout
	var exe := store.engine(id, OS.get_executable_path()); var pid := OS.create_process(exe, arg.get("game", "").split(" ", false)) if exe != "" else -1
	if pid < 0: busy = false; line.text = "%s would not start." % id; show_(); return
	store.prefs.last = id; store.keep(); arg.pid = str(pid); if arg.has("test"): busy = false; show_(); return
	await get_tree().create_timer(1.2).timeout; get_tree().quit()
## Only versions that can be fetched again can be removed.
func remove() -> void:
	if busy: return
	if not sure: sure = true; show_(); return
	sure = false; var id: String = store.find(pick).id; var d := store.root + "/versions/" + id; var ok := true
	for f in ["CarrionShift.pck", "CarrionShift.exe", "info.json"]: if FileAccess.file_exists(d + "/" + f): ok = DirAccess.remove_absolute(d + "/" + f) == OK and ok
	if ok: DirAccess.remove_absolute(d)
	line.text = "%s removed. Your saves stay." % id if ok else "%s is still running." % id; fill(); go.grab_focus()
func _process(_d: float) -> void:
	var k := clampf((had + (web.get_downloaded_bytes() if busy and goal > 0 else 0)) / goal, 0, 1) if goal > 0 else 0.0; bar.size.x = 698 * k
func _unhandled_input(e: InputEvent) -> void: if e.is_action_pressed("ui_cancel") and not busy: get_tree().quit()
# ---------------------------------------------------------------- self-test
func tell(n: String, ok: bool, more := "") -> void: print("PASS " if ok else "ERROR FAIL ", n, " ", more)
func snap(n: String) -> void:
	await get_tree().create_timer(.5).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(arg.shots + "/" + n + ".png")
func tap(b: int) -> void:
	for on in [true, false]: var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = on; Input.parse_input_event(e); await get_tree().create_timer(.08).timeout
func gone(pid: int) -> bool:
	for k in 60: if OS.is_process_running(pid): await get_tree().create_timer(.4).timeout
	return not OS.is_process_running(pid)
## Starts with only v5 on disk and a server that offers v5 to v7.
func test() -> void:
	tell("finds what is installed", store.has("v5") and store.all.size() == 1); var list: String = arg.list; arg.list = "http://127.0.0.1:9/none"; await look_up(); tell("offline still plays", store.find("latest").id == "v5" and go.cap.text == "Play" and not drop.visible, line.text); await snap("la_offline")
	arg.list = list; await look_up(); tell("sees new versions", store.all.size() == 7 and store.find("latest").id == "v7", line.text); var how := store.plan("v7"); tell("goes by updates", how.from == "v5" and how.chain.size() == 2, size_of(how.size)); await snap("la_update")
	go.grab_focus(); await tap(JOY_BUTTON_A); while busy: await get_tree().process_frame
	tell("pad updates and starts v7", store.has("v7") and not store.has("v6") and store.prefs.last == "v7", line.text); tell("saves were put aside", FileAccess.file_exists(arg.saves + "/backups/before v7/carrion.cfg")); tell("v7 ran and closed", await gone(int(arg.pid)))
	choose("v1"); tell("old one needs the whole file", store.plan("v1").from == "" and go.cap.text == "Download and play"); await press(); tell("v1 downloads and starts", store.has("v1") and store.prefs.last == "v1"); tell("v1 closed", await gone(int(arg.pid)))
	choose("v6"); var w := store.find("v6"); var good: Dictionary = w.patch.duplicate(); w.patch.file = "v7/v6-v7.patch"; await get_it("v6"); tell("a wrong update falls back to the whole file", store.has("v6"), line.text); w.patch = good; await snap("la_ready")
	choose("v3"); var s3: String = store.find("v3").sha256; store.find("v3").sha256 = "0"; await get_it("v3"); tell("a damaged file is never used", not store.has("v3"), line.text); store.find("v3").sha256 = s3
	choose("v6"); remove(); tell("asks first", store.has("v6") and drop.cap.text == "Sure?"); remove(); tell("then removes", not store.has("v6") and not store.find("v6").is_empty())
	var n := store.all.size(); store.merge([{id = "../x", title = "", date = "", notes = [], sha256 = "", size = 1.0}, {id = "v99", title = "", date = "", notes = [], sha256 = "", size = 1.0, full = {file = "../../a", size = 1.0}}, 5]); tell("bad entries are ignored", store.all.size() == n)
	tell("no leftovers", Array(DirAccess.get_files_at(store.root + "/versions")).is_empty()); var again := Store.new(store.root); tell("remembers", again.prefs.pick == "v6" and again.has("v7") and again.has("v1") and again.find("v7").title == store.find("v7").title)
	print("PART OK launcher"); get_tree().quit()
