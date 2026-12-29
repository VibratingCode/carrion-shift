extends Control
## Everything of the map maker that is not the map: tools down the left, pieces along the bottom, settings on the right.
const P := preload("res://dev/pieces.gd")
const Check := preload("res://dev/check.gd")
const Samples := preload("res://dev/samples.gd")
var k: Node # the maker
var g: Node
var ui: Ui
var stage := Control.new() # passes the mouse on to the map
var over := Control.new() # marks drawn on top of the picture
var top_ := Control.new()
var left := VBoxContainer.new()
var right: Control
var rows: VBoxContainer
var bottom := Control.new()
var tabs := {} # tab -> its button, for the group that is open
var groups: Array = []
var last: Array = [] # the tab each group was left at
var subs := HBoxContainer.new()
var open_ := -1
var cards := GridContainer.new()
var scroll := ScrollContainer.new()
var tool_b := {}
var card_b := {}
var pics := {}
var name_: Label
var hint: Label
var stat: Label
var toast: Label
var toast_t := 0.0
var undo_b: Slab
var redo_b: Slab
var save_b: Slab
var faults_box: VBoxContainer
var syncs: Array = []
var modal: Control
var held := false # a pad is in the settings
var mini := {}
var snaps := {} # small maps for the list
var pic_view: SubViewport
var small := SystemFont.new()
var find_: LineEdit
var asked := "" # what is typed in the search box
var floor_b: Slab
var mini_: Control
var mini_t: Texture2D
var mini_of := ""
const SIDES := [[[false, "against him"], [true, "his friend"]], [[false, "his friend"], [true, "against him"]]]
func setup() -> void:
	g = k.g; ui = g.ui; theme = ui.theme; set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; small.font_names = ui.body.font_names; small.font_weight = 500
	stage.set_anchors_preset(PRESET_FULL_RECT); stage.gui_input.connect(func(e: InputEvent) -> void: k.mouse(e)); add_child(stage)
	over.set_anchors_preset(PRESET_FULL_RECT); over.mouse_filter = MOUSE_FILTER_IGNORE; over.draw.connect(draw_over); add_child(over)
	bar(); toolbox(); side(); shelf(); storeys(); corner_map(); toast = Label.new(); toast.add_theme_font_override("font", ui.big); toast.add_theme_font_size_override("font_size", 34); toast.set_anchors_preset(PRESET_CENTER_TOP); toast.position = Vector2(-600, 84); toast.size = Vector2(1200, 50); toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; toast.add_theme_color_override("font_outline_color", Color(0, 0, 0, .8)); toast.add_theme_constant_override("outline_size", 10); toast.mouse_filter = MOUSE_FILTER_IGNORE; add_child(toast)
	tray(); panel(); photos()
func plate(p: Node, solid := .95) -> ColorRect: var r := Slab.pane(Slab.PLATE); r.material.set_shader_parameter("solid", solid); r.material.set_shader_parameter("drip", 0.0); r.mouse_filter = MOUSE_FILTER_STOP; p.add_child(r); return r
func btn(p: Node, t: String, f: Callable, s := 19, h := 38.0, w := 0.0) -> Slab:
	var b := ui.slab(p, t, f, s, h, w); b.inset = 14; b.val.offset_right = -14; b.val.add_theme_font_size_override("font_size", s); b.tone = "ui_tick"; b.focus_mode = FOCUS_NONE; return b
func words(p: Node, t: String, s := 17, c := Ui.BONE) -> Label: var a := Label.new(); a.text = t; a.add_theme_font_size_override("font_size", s); a.modulate = c; a.mouse_filter = MOUSE_FILTER_IGNORE; p.add_child(a); return a
func say(t: String) -> void: toast.text = t; toast_t = 2.6
## ---------- the bar along the top ----------
func bar() -> void:
	top_.set_anchors_preset(PRESET_TOP_WIDE); top_.custom_minimum_size.y = 64; top_.mouse_filter = MOUSE_FILTER_IGNORE; add_child(top_); var r := plate(top_); r.set_anchors_preset(PRESET_FULL_RECT); r.offset_left = -20; r.offset_right = 20; r.offset_top = -20; r.offset_bottom = 0
	name_ = words(top_, "", 30); name_.add_theme_font_override("font", ui.big); name_.position = Vector2(20, 12); name_.size = Vector2(330, 40); name_.clip_text = true
	var a := HBoxContainer.new(); a.position = Vector2(360, 13); a.add_theme_constant_override("separation", 5); top_.add_child(a)
	btn(a, "New", new_map, 19, 38, 78); btn(a, "Open", open_maps, 19, 38, 84); save_b = btn(a, "Save", func() -> void: k.save(), 19, 38, 84); undo_b = btn(a, "Undo", func() -> void: k.undo(), 19, 38, 84); redo_b = btn(a, "Redo", func() -> void: k.redo(), 19, 38, 84); btn(a, "Help", help, 19, 38, 78); btn(a, "More", more, 19, 38, 78); btn(a, "Campaigns", campaigns, 19, 38, 124)
	var b := HBoxContainer.new(); b.set_anchors_preset(PRESET_TOP_RIGHT); b.position = Vector2(-640, 13); b.size = Vector2(622, 38); b.alignment = BoxContainer.ALIGNMENT_END; b.add_theme_constant_override("separation", 5); top_.add_child(b)
	for q in [["From above", func() -> void: k.over_top = not k.over_top, func() -> bool: return k.over_top, 122], ["Work light", func() -> void: k.bright = not k.bright; k.mood(), func() -> bool: return k.bright, 118], ["Grid", func() -> void: k.lines = not k.lines; k.sheet.visible = k.lines, func() -> bool: return k.lines, 72]]:
		var s := btn(b, q[0], func() -> void: q[1].call(); sync(), 18, 38, q[3]); keep(func() -> void: s.bg.material.set_shader_parameter("on", 1.0 if q[2].call() else 0.0); s.cap.modulate = Color.WHITE if q[2].call() else Color(1, 1, 1, .55))
	var pl := btn(b, "Play", func() -> void: k.play(), 26, 38, 130); pl.cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; pl.inset = 0; pl.cap.modulate = Color(.55, 1, .5); pl.tone = "ui_ok"
var always: Array = []
func keep(f: Callable) -> void: always.append(f)
func toolbox() -> void:
	left.position = Vector2(14, 74); left.custom_minimum_size.x = 158; left.add_theme_constant_override("separation", 3); add_child(left)
	for t: Array in k.TOOLS:
		var b := btn(left, t[1], func() -> void: k.use(t[0]), 19, 32); b.val.text = t[2]; b.val.modulate = Color(1, 1, 1, .35); tool_b[t[0]] = b
	var gap := Control.new(); gap.custom_minimum_size.y = 4; left.add_child(gap)
	keep(value(left, "Size", func() -> String: return str(k.size), func(s: int) -> void: k.size = clampi(k.size + s, 1, 5)))
	keep(value(left, "Mirror", func() -> String: return ["off", "sides", "ends", "both"][k.mirror], func(s: int) -> void: k.mirror = posmod(k.mirror + s, 4)))
	keep(value(left, "Snap", func() -> String: return "on" if k.snap else "off", func(_s: int) -> void: k.snap = not k.snap))
	keep(value(left, "To walls", func() -> String: return "on" if k.cling else "off", func(_s: int) -> void: k.cling = not k.cling))
	keep(value(left, "Turn", func() -> String: return "%d°" % k.turn, func(s: int) -> void: k.spin(s)))
## Which floor is open, and the way to the others.
func storeys() -> void:
	var h := HBoxContainer.new(); h.position = Vector2(186, 74); h.add_theme_constant_override("separation", 4); add_child(h)
	btn(h, "▼", func() -> void: k.to_floor(int(k.m.at) - 1), 17, 34, 40); floor_b = btn(h, "", floors, 18, 34, 220); btn(h, "▲", func() -> void: k.to_floor(int(k.m.at) + 1), 17, 34, 40)
	keep(func() -> void: floor_b.cap.text = Made.floor_name(k.m, k.m.at); floor_b.val.text = "%d of %d" % [int(k.m.at) + 1, k.m.floors.size()])
## The whole floor, small, in the corner. A click goes there.
func corner_map() -> void:
	mini_ = Control.new(); mini_.set_anchors_preset(PRESET_BOTTOM_LEFT); mini_.offset_left = 186; mini_.offset_right = 306; mini_.offset_top = -424; mini_.offset_bottom = -304; mini_.texture_filter = TEXTURE_FILTER_NEAREST; add_child(mini_)
	mini_.gui_input.connect(func(e: InputEvent) -> void: if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventMouseMotion and e.button_mask & 1): k.want_at = (e.position / mini_.size * 80).clamp(Vector2(2, 2), Vector2(78, 78)))
	mini_.draw.connect(func() -> void:
		mini_.draw_rect(Rect2(Vector2(-3, -3), mini_.size + Vector2(6, 6)), Color(.05, .035, .035, .9))
		if mini_t: mini_.draw_texture_rect(mini_t, Rect2(Vector2(), mini_.size), false)
		var c: Vector2 = k.at / 80 * mini_.size; var w: float = clampf(k.far * .62, 6, 80) / 80 * mini_.size.x; var o := PackedVector2Array()
		for q in [Vector2(-.5, -.3), Vector2(.5, -.3), Vector2(.5, .3), Vector2(-.5, .3), Vector2(-.5, -.3)]: o.append((c + (q * w).rotated(-k.yaw)).clamp(Vector2(), mini_.size))
		mini_.draw_polyline(o, Color(1, .8, .4, .9), 1.5))
## A row with a value in it: click the left half of the value to go back, the right half to go on.
func value(p: Node, t: String, get_: Callable, step: Callable, s := 18, typed := Callable()) -> Callable:
	var b := btn(p, t, Callable(), s, 32 if p == left else 34); b.val.modulate = Ui.GOLD
	b.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			if typed.is_valid() and e.button_index == MOUSE_BUTTON_LEFT and e.position.x < b.cap.get_minimum_size().x + 18: ask_number(t, typed); b.accept_event(); return
			var w := b.val.get_minimum_size().x; var back: bool = e.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_WHEEL_DOWN] or e.button_index == MOUSE_BUTTON_LEFT and e.position.x > b.size.x - 22 - w and e.position.x < b.size.x - 14 - w / 2
			step.call(-1 if back else 1); Sfx.play("it_ui_tick", -12); sync(); b.accept_event())
	b.step = func(x: int) -> void: step.call(x); sync()
	return func() -> void: if is_instance_valid(b): b.val.text = "‹ %s ›" % get_.call()
## ---------- the pieces along the bottom ----------
func shelf() -> void:
	bottom.set_anchors_preset(PRESET_BOTTOM_WIDE); bottom.offset_top = -292; bottom.mouse_filter = MOUSE_FILTER_IGNORE; add_child(bottom); var r := plate(bottom); r.set_anchors_preset(PRESET_FULL_RECT); r.offset_left = -20; r.offset_right = 20; r.offset_bottom = 20; r.offset_top = 22
	var h := HBoxContainer.new(); h.position = Vector2(16, 4); h.add_theme_constant_override("separation", 4); bottom.add_child(h)
	for j in P.GROUPS.size(): var b := btn(h, P.GROUPS[j][0], to_group.bind(j), 22, 40, 164); b.tone = "ui_tab"; b.val.text = str(j + 1); b.val.modulate = Color(1, 1, 1, .3); groups.append(b); last.append(P.GROUPS[j][1][0])
	subs.position = Vector2(16, 48); subs.add_theme_constant_override("separation", 3); bottom.add_child(subs)
	find_ = LineEdit.new(); find_.placeholder_text = "Find a piece"; find_.position = Vector2(1428, 6); find_.size = Vector2(156, 32); find_.add_theme_font_size_override("font_size", 17); find_.focus_mode = FOCUS_CLICK; find_.clear_button_enabled = true; bottom.add_child(find_)
	find_.text_changed.connect(func(w: String) -> void: asked = w.strip_edges(); tray())
	find_.text_submitted.connect(func(_w: String) -> void: find_.release_focus(); if not card_b.is_empty(): k.choose(card_b.keys()[0]))
	scroll.set_anchors_preset(PRESET_FULL_RECT); scroll.offset_left = 16; scroll.offset_right = -16; scroll.offset_top = 84; scroll.offset_bottom = -30; scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; bottom.add_child(scroll); cards.add_theme_constant_override("h_separation", 6); cards.add_theme_constant_override("v_separation", 5); scroll.add_child(cards)
	scroll.gui_input.connect(wheel)
	hint = words(bottom, "", 17, Ui.DIM); hint.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE); hint.offset_left = 20; hint.offset_right = -640; hint.offset_top = -27; hint.offset_bottom = -4; hint.clip_text = true; stat = words(bottom, "", 17, Ui.DIM); stat.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT); stat.offset_left = -630; stat.offset_right = -20; stat.offset_top = -27; stat.offset_bottom = -4; stat.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
func wheel(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: scroll.scroll_horizontal += 130 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -130; scroll.accept_event()
func card(id: String, t: String, f: Callable, w := 98.0) -> Slab:
	var b := btn(cards, "", f, 16, 81, w); b.gui_input.connect(wheel); b.mouse_filter = MOUSE_FILTER_PASS; var p := TextureRect.new(); p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; p.position = Vector2(6, 4); p.size = Vector2(w - 12, 57); p.mouse_filter = MOUSE_FILTER_IGNORE; p.name = "Pic"; p.texture = pics.get(id); b.add_child(p)
	b.cap.text = t; b.cap.add_theme_font_override("font", small); b.cap.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; var fit := 13
	while fit > 10 and small.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fit).x > w - 6: fit -= 1
	b.cap.add_theme_font_size_override("font_size", fit); b.cap.offset_top = 61; b.cap.offset_bottom = -3; b.cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.inset = 0; b.cap.clip_text = true; b.cap.add_theme_color_override("font_shadow_color", Color.BLACK); return b
## The pieces in the tray right now.
func offered() -> Array:
	if asked != "": return P.search(asked)
	if k.tab == P.FAVES: return (k.prefs.faves + k.recent.filter(func(id: String) -> bool: return id not in k.prefs.faves)).map(func(id: String) -> Array: return P.find(id))
	return P.tab(k.tab)
func seek() -> void: find_.grab_focus(); find_.select_all()
func star(id: String) -> void:
	if id in k.prefs.faves: k.prefs.faves.erase(id); say("No longer a favourite")
	else: k.prefs.faves.append(id); say("%s is a favourite now" % P.find(id)[1])
	k.keep_prefs(); tray.call_deferred()
const ACROSS := 15
## Only the tabs of the group that is open. The group remembers where it was left.
func show_group() -> void:
	var j := P.group(k.tab); last[j] = k.tab
	if j == open_: return
	open_ = j; tabs.clear()
	for c in subs.get_children(): subs.remove_child(c); c.queue_free()
	if P.GROUPS[j][1].size() < 2: return
	for i: int in P.GROUPS[j][1]: var b := btn(subs, P.TABS[i], to_tab.bind(i), 18, 31, 164); b.tone = "ui_tab"; b.inset = 12; tabs[i] = b
func to_tab(i: int) -> void: asked = ""; find_.text = ""; k.tab = i; tray(); sync()
func to_group(j: int) -> void: to_tab(last[j])
## The number keys: the group, and pressed again the next tab in it.
func number(j: int) -> void:
	if j >= P.GROUPS.size(): return
	var L: Array = P.GROUPS[j][1]
	if P.group(k.tab) == j and asked == "": to_tab(L[(L.find(k.tab) + 1) % L.size()])
	else: to_group(j)
func next_group(s: int) -> void: to_group(posmod(P.group(k.tab) + s, P.GROUPS.size())); first_piece()
func tray() -> void:
	for c in cards.get_children(): cards.remove_child(c); c.queue_free()
	card_b.clear(); scroll.scroll_horizontal = 0; show_group()
	if k.tab != P.ROOMS_TAB or asked != "":
		for q: Array in offered():
			var b := card(q[0], q[1], func() -> void: k.choose(q[0])); b.set_meta("say", q[2]); card_b[q[0]] = b
			b.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT: star(q[0]))
			if q[0] in k.prefs.faves: var a := words(b, "★", 18, Ui.GOLD); a.position = Vector2(8, 2)
		cards.columns = maxi(ACROSS, ceili(card_b.size() / 2.0)) # two rows, and to the right what does not fit
		if card_b.is_empty(): words(cards, "Nothing called that" if asked != "" else "Right click a piece to keep it here. What you used last shows up by itself", 20, Ui.DIM)
	else:
		var i := 0
		cards.columns = maxi(ACROSS, ceili(k.rooms().size() / 2.0))
		for d: Dictionary in k.rooms(): var id := "room%d" % i; if not pics.has(id): pics[id] = room_pic(d)
		i = 0
		for d: Dictionary in k.rooms():
			var id := "room%d" % i; if d.has("file"): pics[id] = room_pic(d)
			elif not pics.has(id): pics[id] = room_pic(d)
			var b := card(id, d.name, func() -> void: k.pick_room(d)); b.set_meta("say", "%d by %d. T turns it, Y mirrors it%s" % [d.w, d.h, ". Right click to throw it away" if d.has("file") else ""]); card_b[d.name] = b; i += 1
			if d.has("file"): b.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT: DirAccess.rename_absolute(d.file, k.dir() + "/old/" + String(d.file).get_file()); tray())
	sync()
func next_piece(s: int) -> void:
	if k.tab == P.ROOMS_TAB and asked == "": next_room(s); return
	var L := offered(); if L.is_empty(): return
	var i := -1; for j in L.size(): if L[j][0] == k.piece: i = j
	k.choose(L[posmod(i + s, L.size())][0]); Sfx.play("it_ui_tick", -12); if card_b.has(k.piece): scroll.ensure_control_visible(card_b[k.piece])
func next_room(s: int) -> void:
	var L: Array = k.rooms(); var i := -1 if s > 0 else 0; for j in L.size(): if L[j].name == k.stamp.get("name", ""): i = j
	k.pick_room(L[posmod(i + s, L.size())]); if card_b.has(k.stamp.name): scroll.ensure_control_visible(card_b[k.stamp.name])
func next_tab(s: int) -> void:
	asked = ""; find_.text = ""; var L := P.order(); k.tab = L[posmod(L.find(k.tab) + s, L.size())]; tray(); first_piece()
func first_piece() -> void:
	if k.tab == P.FAVES and offered().is_empty(): return
	if k.tab != P.ROOMS_TAB: k.choose(offered()[0][0])
	else: next_room(1)
## ---------- the settings on the right ----------
func side() -> void:
	right = Control.new(); right.set_anchors_preset(PRESET_RIGHT_WIDE); right.offset_left = -352; right.offset_right = -14; right.offset_top = 78; right.offset_bottom = -270; right.mouse_filter = MOUSE_FILTER_IGNORE; add_child(right); var r := plate(right, .93); r.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var s := ScrollContainer.new(); s.set_anchors_preset(PRESET_FULL_RECT); s.offset_left = 18; s.offset_right = -12; s.offset_top = 16; s.offset_bottom = -14; s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; right.add_child(s); rows = VBoxContainer.new(); rows.size_flags_horizontal = SIZE_EXPAND_FILL; rows.add_theme_constant_override("separation", 4); s.add_child(rows)
func head(t: String, s := 32) -> Label: var a := words(rows, t, s); a.add_theme_font_override("font", ui.big); return a
func gap(h := 6.0) -> void: var c := Control.new(); c.custom_minimum_size.y = h; rows.add_child(c)
func para(t: String, c := Ui.DIM) -> Label: var a := words(rows, t, 17, c); a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; a.custom_minimum_size.x = 290; return a
func line(t: String, get_: Callable, step: Callable, typed := Callable()) -> void: syncs.append(value(rows, t, get_, step, 18, typed))
## Room for more than one line.
func essay(t: String, was: String, put: Callable, h := 92.0) -> TextEdit:
	if t != "": words(rows, t, 17, Ui.DIM)
	var e := TextEdit.new(); e.text = was.replace("|", "\n"); e.custom_minimum_size = Vector2(290, h); e.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY; e.add_theme_font_size_override("font_size", 18); e.focus_mode = FOCUS_CLICK; rows.add_child(e)
	e.focus_exited.connect(func() -> void: if e.text != String(e.get_meta("was", was.replace("|", "\n"))): e.set_meta("was", e.text); put.call(e.text)); return e
func entry(t: String, was: String, put: Callable, most := 60) -> LineEdit:
	if t != "": words(rows, t, 17, Ui.DIM)
	var e := LineEdit.new(); e.text = was; e.max_length = most; e.custom_minimum_size.y = 38; e.add_theme_font_size_override("font_size", 19); e.focus_mode = FOCUS_CLICK; rows.add_child(e); var done := func() -> void: if e.text != String(e.get_meta("was", was)): e.set_meta("was", e.text); put.call(e.text)
	e.text_submitted.connect(func(_t: String) -> void: done.call(); e.release_focus()); e.focus_exited.connect(done); return e
static func turn(list: Array, now: Variant, s: int) -> Variant: return list[posmod(list.find(now) + s, list.size())]
func panel() -> void:
	for c in rows.get_children(): rows.remove_child(c); c.queue_free()
	syncs = []; faults_box = null
	if k.sel.is_empty(): map_panel()
	else: thing_panel()
	sync()
func map_panel() -> void:
	var m: Dictionary = k.m; var R: Dictionary = m.rules; head("This map"); entry("", m.name, func(t: String) -> void: k.act(func() -> void: k.m.name = t.strip_edges()); names(), 40).placeholder_text = "Give it a name"
	var set_ := func(key: String, v: Variant) -> void: k.act(func() -> void: k.m.rules[key] = v)
	line("Place", func() -> String: return Level.THEMES[k.m.theme].name, func(s: int) -> void: k.act(func() -> void: k.m.theme = turn(Made.PLACES, k.m.theme, s)); tiles_again(); panel.call_deferred())
	if m.theme == 8: line("Weather", func() -> String: return Skies.LIST[clampi(int(k.m.sky), 0, Skies.LIST.size() - 1)][0].to_lower(), func(s: int) -> void: k.act(func() -> void: k.m.sky = posmod(int(k.m.sky) + s, Skies.LIST.size())))
	line("To win", func() -> String: return Made.GOALS.filter(func(q: Array) -> bool: return q[0] == k.m.rules.goal)[0][1].replace("Whatever is on the map", "Automatic"), func(s: int) -> void: set_.call("goal", turn(Made.GOALS.map(func(q: Array) -> String: return q[0]), k.m.rules.goal, s)); panel.call_deferred())
	if R.goal == "hold": line("For", func() -> String: return "%d s" % k.m.rules.secs, func(s: int) -> void: set_.call("secs", clampi(k.m.rules.secs + s * 15, 15, 900)))
	entry("Tell him this at the start", R.intro, func(t: String) -> void: set_.call("intro", t), 200); entry("The goal in your own words", R.told, func(t: String) -> void: set_.call("told", t), 80); entry("When he gets out", R.outro, func(t: String) -> void: set_.call("outro", t), 80)
	line("Then on to", func() -> String: return "nothing" if k.m.rules.next == "" else k.m.rules.next, func(s: int) -> void: set_.call("next", turn([""] + k.maps().map(func(f: String) -> String: return f.get_file().trim_suffix(".json")), k.m.rules.next, s)))
	line("He starts with", func() -> String: return Made.KITS[k.m.rules.kit][0], func(s: int) -> void: set_.call("kit", posmod(k.m.rules.kit + s, 4)))
	line("Monsters are", func() -> String: return "%d%% tough" % roundi(k.m.rules.hard * 100), func(s: int) -> void: set_.call("hard", clampf(snappedf(k.m.rules.hard + s * .25, .25), .5, 5)))
	line("More keep coming", func() -> String: return ["never", "a few", "steadily", "constantly"][k.m.rules.flow], func(s: int) -> void: set_.call("flow", posmod(k.m.rules.flow + s, 4)))
	line("Lights", func() -> String: return "only yours" if k.m.rules.dark else "the place's own", func(_s: int) -> void: set_.call("dark", not k.m.rules.dark))
	line("Daylight", func() -> String: return "%d%%" % roundi(k.m.rules.power * 100), func(s: int) -> void: set_.call("power", clampf(snappedf(k.m.rules.power + s * .1, .1), 0, 1)))
	line("Music", func() -> String: return Made.TUNES.filter(func(q: Array) -> bool: return q[0] == k.m.rules.tune)[0][1], func(s: int) -> void: set_.call("tune", turn(Made.TUNES.map(func(q: Array) -> String: return q[0]), k.m.rules.tune, s)))
	line("Details", func() -> String: return "no. %d" % (k.m.seed % 1000), func(s: int) -> void: k.act(func() -> void: k.m.seed = maxi(1, k.m.seed + s)))
	if not k.last_run.is_empty(): line("Last run", func() -> String: return "shown" if k.trail else "hidden", func(_s: int) -> void: k.trail = not k.trail)
	entry("Notes to yourself", m.notes, func(t: String) -> void: k.act(func() -> void: k.m.notes = t), 300)
	gap(8); head("Before you play", 24); faults_box = VBoxContainer.new(); faults_box.add_theme_constant_override("separation", 3); rows.add_child(faults_box); syncs.append(list_faults)
func list_faults() -> void:
	if faults_box == null or not is_instance_valid(faults_box): return
	for c in faults_box.get_children(): faults_box.remove_child(c); c.queue_free()
	if k.faults.is_empty(): words(faults_box, "Nothing wrong with it", 18, Color(.5, 1, .5)); return
	for q: Array in k.faults.slice(0, 7):
		var b := btn(faults_box, q[1], go_to.bind(q), 17, 32); b.cap.add_theme_font_override("font", small); b.cap.add_theme_font_size_override("font_size", 16); b.cap.modulate = Color(1, .42, .34) if q[0] == 2 else Ui.GOLD; b.cap.clip_text = true; b.val.text = ""
	if k.faults.size() > 7: words(faults_box, "and %d more" % (k.faults.size() - 7), 16, Ui.DIM)
func go_to(q: Array) -> void:
	if q.size() > 3 and q[3] != int(k.m.at): k.to_floor(q[3])
	if q[2] != null: k.want_at = q[2]; k.want_far = minf(k.want_far, 34)
func pick_kind(now: String, s: int) -> String: return turn(P.FOLK, now, s)
func thing_panel() -> void:
	var t: Dictionary = k.sel[0]; var same: bool = k.sel.all(func(q: Dictionary) -> bool: return q.k == t.k); var info := P.find(t.k); head(info[1] if k.sel.size() == 1 else "%d %s" % [k.sel.size(), "things" if not same else "of these: " + info[1].to_lower()], 32 if k.sel.size() == 1 else 26); if same and info[2] != "": para(info[2])
	gap(2); var val := func(key: String, d: Variant) -> Variant: return k.sel[0].get(key, d) if not k.sel.is_empty() else d
	var num := func(cap: String, key: String, lo: float, hi: float, by: float, fmt: String) -> void: line(cap, func() -> String: return "mixed" if differ(k.sel, key, lo) else fmt % val.call(key, lo), func(s: int) -> void: k.set_all(key, clampf(snappedf(val.call(key, lo) + s * by, by), lo, hi)), func(x: float) -> void: k.set_all(key, clampf(x, lo, hi)))
	var pick := func(cap: String, key: String, list: Array, d: Variant, again := false) -> void:
		line(cap, func() -> String:
			if differ(k.sel, key, d): return "mixed"
			for q: Array in list: if q[0] == val.call(key, d) or str(q[0]) == str(val.call(key, d)): return q[1]
			return str(val.call(key, d)), func(s: int) -> void:
				var i := 0
				for j in list.size(): if str(list[j][0]) == str(val.call(key, d)) or list[j][0] is int and int(list[j][0]) == int(float(str(val.call(key, d)))) and not val.call(key, d) is String: i = j
				k.set_all(key, list[posmod(i + s, list.size())][0])
				if again: panel.call_deferred())
	var sig := func(cap: String, key: String) -> void: line(cap, func() -> String: return "mixed" if differ(k.sel, key, 0) else "none" if int(val.call(key, 0)) == 0 else "no. %d" % int(val.call(key, 0)), func(s: int) -> void: k.set_all(key, posmod(int(val.call(key, 0)) + s, 21)))
	var yes := func(cap: String, key: String, off_: String, on_: String, again := false) -> void: pick.call(cap, key, [[false, off_], [true, on_]], false, again)
	var tell_ := func(cap: String, h := 92.0) -> void: essay(cap, String(t.get("say", "")), func(w: String) -> void: k.set_all("say", w), h)
	var hue := func(cap: String, key: String, none := false) -> void: line(cap, func() -> String: return "mixed" if differ(k.sel, key, "red") else val.call(key, "red") if val.call(key, "red") != "" else "nothing", func(s: int) -> void: k.set_all(key, turn(([""] if none else []) + Made.HUES, val.call(key, "red"), s)))
	if same:
		if Horde.KIND.has(t.k) and t.k != "nest" and not Made.BOSSES.has(t.k):
			num.call("How many", "n", 1, 30, 1, "%d"); line("They", func() -> String: return ["wait for you", "hunt you at once", "ambush you", "are fast asleep", "keep a lookout"][int(val.call("wake", 0))], func(s: int) -> void: k.set_all("wake", posmod(int(val.call("wake", 0)) + s, 5)); panel.call_deferred())
			if int(t.get("wake", 0)) == 0: num.call("Notice you at", "s", 3, 30, 1, "%d m")
			elif int(t.get("wake", 0)) == 2: para("They come up out of the floor when you walk into the zone they stand in, or close to them.")
			elif int(t.wake) == 3: para("Only noise, running, a light in the face or a touch wakes them. Hold Ctrl to sneak, L puts the light out.")
			elif int(t.wake) == 4: num.call("Notice you at", "s", 3, 30, 1, "%d m"); para("If one sees him it screams, and a pack comes. Kill it quietly.")
			sig.call("Come on signal", "on")
		if Horde.KIND.has(t.k):
			yes.call("Can be killed", "never", "yes", "never", true)
			if t.get("never", false): para("Bullets, fire and holes do nothing to it. It does not count towards winning.")
		if Horde.KIND.has(t.k) or t.k == "person":
			pick.call("Side", "turned", SIDES[int(t.k == "person")], false, true)
			if t.get("turned", false): para("It fights the others and leaves him alone. It does not count towards winning." if t.k != "person" else "He shoots on sight, and can be shot. Has to be dead if To win is Kill everything.")
		if t.k == "person" and int(t.get("must", 0)) == 1: yes.call("Can be killed", "never", "yes", "never")
		if P.PROPS.any(func(q: Array) -> bool: return q[0] == t.k) and t.k != "car": yes.call("Can be broken", "hard", "yes", "never")
		if Made.BOSSES.has(t.k): para("Comes when you walk into the zone it stands in, or close to it. The whole fight happens in the room around it.")
		if t.k.begins_with("w_"): num.call("Ammo", "n", 0, 2000, 10, "%d"); para("At 0 it comes full.")
		if t.k == "cash": num.call("How much", "n", 0, 5000, 50, "$%d")
		match t.k:
			"card", "switch", "portal", "reader", "kiosk": hue.call("Colour", "c")
			"door": door_panel(t, hue, num, pick, yes, sig)
			"secret":
				pick.call("Given away by", "hint", P.HINTS, ""); pick.call("Opens", "how", [[0, "used or shot"], [2, "on a signal only"]], 0); yes.call("When found", "quiet", "it counts", "no fuss")
				para("Draw it over the floor of a passage, or in front of a small room. Nobody sees a door there.")
			"fog": num.call("How thick", "s", 1, 6, 1, "%d"); hue.call("Colour", "c")
			"event": event_panel(t)
			"person":
				pick.call("Who", "w", [["guard", "Dov, guard"], ["scout", "Marl, scout"], ["medic", "Tamsin, medic"], ["engineer", "Brill, engineer"], ["quarter", "Osk, quartermaster"]], "guard")
				pick.call("Does", "role", [[0, "stand there"], [1, "follow him"], [2, "guard this place"], [3, "join him after a talk"]], 0); pick.call("Has to live", "must", [[0, "no"], [1, "yes, or it is over"]], 0); tell_.call("Says, one line each time")
			"terminal": entry("Title", t.get("name", ""), func(w: String) -> void: k.set_all("name", w), 30); tell_.call("On the screen", 130.0); entry("Button that sends its signal", t.get("cmd", ""), func(w: String) -> void: k.set_all("cmd", w), 40)
			"keypad": entry("Code, numbers only", String(t.get("code", "1234")), func(w: String) -> void: k.set_all("code", w if w.is_valid_int() and w.length() > 0 else "1234"); panel.call_deferred(), 6); sig.call("Wrong code sends", "wrong")
			"locker_", "sbox": pick.call("Inside", "w", P.LOOT, "ammo")
			"cargo", "cryo": para("Set To win to Bring the cargo out, and he has to carry this to the exit.")
			"stairup", "stairdown", "ladderup", "ladderdown", "liftcab": btn(rows, "Make the other end", func() -> void: k.other_end(t), 19, 36); para({stairup = "The staircase already goes through to the floor above. This only makes that floor, or clears the ground there. It takes 2 by 3 tiles on both floors.", stairdown = "The staircase already comes up from the floor below. This only makes that floor, or clears the ground there. It takes 2 by 3 tiles on both floors.", liftcab = "Puts a lift in the same place on every floor. He rides it, with nothing in between, as long as they are over each other."}.get(t.k, "Puts the matching one on the next floor, right over or under this one, so that he climbs from one to the other. If there is no such floor yet it makes one."))
			"light":
				line("Colour", func() -> String: return P.HUE_NAMES[maxi(0, P.HUES.find(val.call("c", "ffd9a0")))], func(s: int) -> void: k.set_all("c", turn(P.HUES, val.call("c", "ffd9a0"), s))); num.call("Brightness", "e", .5, 16, .5, "%.1f"); num.call("Reach", "s", 2, 30, 1, "%d m"); num.call("Height", "y", .3, 6, .3, "%.1f m"); line("It", func() -> String: return ["burns steadily", "flickers", "breathes"][int(val.call("f", 0))], func(s: int) -> void: k.set_all("f", posmod(int(val.call("f", 0)) + s, 3))); yes.call("At first", "off", "on", "off")
			"text": entry("It says", t.say, func(w: String) -> void: k.set_all("say", w), 120); num.call("Size", "s", .25, 5, .25, "%.2f"); hue.call("Colour", "c"); line("It is", func() -> String: return "standing up" if val.call("up", false) else "on the floor", func(_s: int) -> void: k.set_all("up", not val.call("up", false)))
			"fire": num.call("Size", "s", .5, 3, .25, "%.2f"); pick.call("Hurts", "dmg", harms(), Tale.USUAL.fire)
			"blood": num.call("Size", "s", .5, 4, .25, "%.2f"); line("Colour", func() -> String: return "sour" if val.call("c", "") == "green" else "red", func(_s: int) -> void: k.act(func() -> void: for q: Dictionary in k.sel: q.c = "" if q.get("c", "") == "green" else "green"))
			"body": line("Who", func() -> String: return P.find(val.call("w", "husk"))[1], func(s: int) -> void: k.set_all("w", pick_kind(val.call("w", "husk"), s)))
			"zone": zone_panel(t)
			"roof":
				num.call("Storeys above", "up", 0, 6, 1, "%d"); pick.call("Its shape", "style", [[0, "flat"], [1, "pointed"]], 0)
				para("Drag it over the floor inside. The walls round it belong to it, and roofs that touch are one building. The storeys wear whatever the outside walls wear, so paint those with a front.")
			"note", "diary", "photo", "vial", "charm", "tags", "drive", "teddy", "ring", "hand", "radiokey": tell_.call("It says", 130.0)
			"recorder", "radioset", "phone": tell_.call("What he hears, line by line", 130.0)
			"neon", "plaque", "poster", "zonesign": tell_.call("It says", 60.0)
		if P.mouth(t.k):
			num.call("Its number", "no", 0, 9, 1, "%d"); pick.call("Lets out", "w", [["", "whoever comes"]] + P.FOLK.map(func(q: String) -> Array: return [q, P.find(q)[1]]), "")
			num.call("Not when he is within", "least", 0, 25, 1, "%d m"); yes.call("If he is looking", "sly", "they still come", "they wait"); yes.call("At first", "off", "open", "shut")
			line("By itself", func() -> String: return "sends nobody" if float(val.call("every", 0)) <= 0 else "one every %d s" % int(val.call("every", 0)), func(s: int) -> void: k.set_all("every", clampi(int(val.call("every", 0)) + s, 0, 120)); panel.call_deferred(), func(x: float) -> void: k.set_all("every", clampi(int(x), 0, 120)); panel.call_deferred())
			if float(t.get("every", 0)) > 0: num.call("Alive at once", "most", 1, 40, 1, "%d"); line("In all", func() -> String: return "no end to them" if int(val.call("all", 0)) == 0 else str(int(val.call("all", 0))), func(s: int) -> void: k.set_all("all", clampi(int(val.call("all", 0)) + s, 0, 200)), func(x: float) -> void: k.set_all("all", clampi(int(x), 0, 200)))
			para("As soon as a floor has one spawn point, whatever turns up during play on it comes out of spawn points and nowhere else. Zones and events can ask for one number. A signal opens or shuts it.")
		if P.hazard(t.k):
			pick.call("Hurts", "dmg", harms(), Tale.USUAL[t.k])
			if t.k == "h_void": para("Instant death swallows him. Anything less and he climbs back out, hurt.")
			line("Comes and goes", func() -> String: return "never stops" if float(val.call("beat", 0)) == 0 else "every %.1f s" % float(val.call("beat", 0)), func(s: int) -> void: k.set_all("beat", clampf(float(val.call("beat", 0)) + s * .5, 0, 20))); yes.call("At first", "off", "on", "off")
			para("%d tiles. Paint over its edge to make it grow, erase to trim it, or select it and drag a grip. Monsters walk round it." % Tale.tiles(t).size())
		if Pens.has(t.k) and t.k != "penbroke":
			line("Holds", func() -> String: return P.find(Pens.who(k.sel[0]))[1] if not k.sel.is_empty() else "", func(s: int) -> void: k.set_all("w", turn(Pens.KINDS, Pens.who(k.sel[0]), s)))
			pick.call("If it breaks", "out", [[0, "it gets out"], [1, "it dies"]], 0)
		if Stage.POSTS.has(t.k):
			pick.call("Shoots", "side", [[0, "at him"], [1, "at monsters"], [2, "at everybody"]], 0); num.call("Range", "s", 3, 30, 1, "%d m"); num.call("Sees", "arc", 30, 360, 30, "%d°"); num.call("Hits", "hit", .25, 5, .25, "%.2f times"); yes.call("At first", "off", "awake", "asleep"); pick.call("A signal", "then", [[0, "wakes or stops it"], [1, "turns it round to his side"]], 0)
		if Stage.stands(t.k) and int(Stage.info(t.k)[2]) > 0 and int(Stage.info(t.k)[2]) < 2000 and not Stage.TALE.has(t.k): yes.call("Can be broken", "hard", "yes", "never")
		if t.k in ["portal"]: yes.call("At first", "off", "on", "off")
		if P.hears(t) and not Horde.KIND.has(t.k): sig.call("Pens open on" if Pens.has(t.k) else "Listens to signal", "on")
		if P.sends(t): sig.call("Sends signal", "sends"); para("J, then click this, then what it should set off." if int(t.get("sends", 0)) == 0 else heard_by(int(t.sends)))
		if not t.has("q") and not Stage.on_wall(t.k) and t.k not in ["zone", "door", "light", "start", "exit", "blood", "fire", "portal", "switch", "card"]: line("Facing", func() -> String: return "%d°" % int(val.call("r", 0)), func(s: int) -> void: k.spin(s))
	else: group_panel()
	if k.sel.size() > 1:
		gap(4); btn(rows, "Line up, side to side", func() -> void: k.line_up(1), 18, 32); btn(rows, "Line up, front to back", func() -> void: k.line_up(0), 18, 32)
		if k.sel.size() > 2: btn(rows, "Space out evenly", func() -> void: k.space_out(), 18, 32)
		btn(rows, "Turn every which way", func() -> void: k.any_turn(), 18, 32)
	if not t.has("q") and t.k not in ["start", "exit"]:
		if not k.ground() and not P.area(k.piece) and k.piece not in ["start", "exit", t.k]: btn(rows, "Trade for: " + P.find(k.piece)[1], func() -> void: k.trade(), 18, 32)
		if same and k.sel.size() == 1: btn(rows, "All of these on this floor", func() -> void: k.same_kind(), 18, 32)
	gap(8)
	if t.k not in ["start", "exit"]: btn(rows, "Make another", func() -> void: k.twin(), 19, 36).val.text = "Ctrl D"
	if t.k != "start": btn(rows, "Take away", func() -> void: k.bin_sel(), 19, 36).val.text = "Del"
	btn(rows, "Done", func() -> void: k.sel = []; panel(), 19, 36).val.text = "Esc"
## Do these disagree about something?
static func differ(who: Array, key: String, d: Variant) -> bool:
	return who.any(func(q: Dictionary) -> bool: return str(q.get(key, d)) != str(who[0].get(key, d)) and not (q.get(key, d) is float or q.get(key, d) is int) or (q.get(key, d) is float or q.get(key, d) is int) and float(q.get(key, d)) != float(who[0].get(key, d)))
## All sorts of things at once: what is in there, and for each sort the settings its members share.
func group_panel() -> void:
	var kinds := {}
	for q: Dictionary in k.sel:
		if not kinds.has(q.k):
			kinds[q.k] = []
		kinds[q.k].append(q)
	para("Click a kind to keep only those")
	for id: String in kinds:
		var b := btn(rows, P.find(id)[1], func() -> void:
			k.sel = kinds[id]
			panel(), 18, 30)
		b.val.text = "x%d" % kinds[id].size()
	var of := func(f: Callable) -> Array: return k.sel.filter(f)
	var pick := func(who: Array, cap: String, key: String, list: Array, d: Variant) -> void:
		line(cap, func() -> String:
			if differ(who, key, d):
				return "mixed"
			for q: Array in list:
				if str(q[0]) == str(who[0].get(key, d)) or q[0] is int and (who[0].get(key, d) is float) and q[0] == int(who[0].get(key, d)):
					return q[1]
			return str(who[0].get(key, d)), func(s: int) -> void:
				var at := -1 if s > 0 else 0
				if not differ(who, key, d):
					for j in list.size():
						if str(list[j][0]) == str(who[0].get(key, d)) or list[j][0] is int and (who[0].get(key, d) is float) and list[j][0] == int(who[0].get(key, d)):
							at = j
				k.set_these(who, key, list[posmod(at + s, list.size())][0]))
	var num := func(who: Array, cap: String, key: String, lo: float, hi: float, by: float, fmt: String, d: float) -> void:
		line(cap, func() -> String: return "mixed" if differ(who, key, d) else fmt % float(who[0].get(key, d)), func(s: int) -> void: k.set_these(who, key, clampf(snappedf(float(who[0].get(key, d)) + s * by, by), lo, hi)), func(x: float) -> void: k.set_these(who, key, clampf(x, lo, hi)))
	var signals := [[0, "none"]]
	for i in range(1, 21):
		signals.append([i, "no. %d" % i])
	var on_off := [[false, "on"], [true, "off"]]
	var mobs: Array = of.call(func(q: Dictionary) -> bool: return Horde.KIND.has(q.k) and q.k != "nest" and not Made.BOSSES.has(q.k))
	if not mobs.is_empty():
		head("Monsters, %d" % mobs.size(), 22)
		num.call(mobs, "How many each", "n", 1, 30, 1, "%d", 1.0)
		pick.call(mobs, "They", "wake", [[0, "wait for you"], [1, "hunt you at once"], [2, "ambush you"], [3, "are fast asleep"], [4, "keep a lookout"]], 0)
		num.call(mobs, "Notice you at", "s", 3, 30, 1, "%d m", 10.0)
	var guns: Array = of.call(func(q: Dictionary) -> bool: return Stage.POSTS.has(q.k))
	if not guns.is_empty():
		head("Turrets, %d" % guns.size(), 22)
		pick.call(guns, "Shoot", "side", [[0, "at him"], [1, "at monsters"], [2, "at everybody"]], 0)
		num.call(guns, "Range", "s", 3, 30, 1, "%d m", 10.0)
		num.call(guns, "See", "arc", 30, 360, 30, "%d°", 360.0)
		num.call(guns, "Hit", "hit", .25, 5, .25, "%.2f times", 1.0)
		pick.call(guns, "At first", "off", [[false, "awake"], [true, "asleep"]], false)
	var traps: Array = of.call(func(q: Dictionary) -> bool: return P.hazard(q.k))
	if not traps.is_empty():
		head("Hazards, %d" % traps.size(), 22)
		pick.call(traps, "Hurt", "dmg", harms(), 2)
		num.call(traps, "Come and go, seconds", "beat", 0, 20, .5, "%.1f", 0.0)
		pick.call(traps, "At first", "off", on_off, false)
	var pens: Array = of.call(func(q: Dictionary) -> bool: return Pens.has(q.k) and q.k != "penbroke")
	if not pens.is_empty():
		head("Cages, %d" % pens.size(), 22)
		pick.call(pens, "Hold", "w", Pens.KINDS.map(func(q: String) -> Array: return [q, P.find(q)[1]]), "husk")
		pick.call(pens, "If they break", "out", [[0, "it gets out"], [1, "it dies"]], 0)
	head("All of them", 22)
	var alive: Array = of.call(func(q: Dictionary) -> bool: return Horde.KIND.has(q.k))
	if not alive.is_empty():
		pick.call(alive, "Can be killed", "never", [[false, "yes"], [true, "never"]], false)
		pick.call(alive, "Side", "turned", SIDES[0], false)
	var crew: Array = of.call(func(q: Dictionary) -> bool: return q.k == "person")
	if not crew.is_empty():
		pick.call(crew, "Side of the people", "turned", SIDES[1], false)
	var lit: Array = of.call(func(q: Dictionary) -> bool: return q.k in ["card", "door", "switch", "portal", "reader", "kiosk", "fog", "text"])
	if not lit.is_empty():
		pick.call(lit, "Colour", "c", Made.HUES.map(func(q: String) -> Array: return [q, q]), "red")
	var solid: Array = of.call(func(q: Dictionary) -> bool: return P.PROPS.any(func(w: Array) -> bool: return w[0] == q.k) and q.k != "car" or Stage.stands(q.k) and int(Stage.info(q.k)[2]) > 0 and int(Stage.info(q.k)[2]) < 2000 and not Stage.TALE.has(q.k))
	if not solid.is_empty():
		pick.call(solid, "Can be broken", "hard", [[false, "yes"], [true, "never"]], false)
	var ears: Array = of.call(func(q: Dictionary) -> bool: return P.hears(q))
	if not ears.is_empty():
		pick.call(ears, "Listen to signal", "on", signals, 0)
	var mouths: Array = of.call(func(q: Dictionary) -> bool: return P.sends(q))
	if not mouths.is_empty():
		pick.call(mouths, "Send signal", "sends", signals, 0)
	var turned: Array = of.call(func(q: Dictionary) -> bool: return not q.has("q") and not Stage.on_wall(q.k) and q.k not in ["light", "start", "exit", "blood", "fire", "portal", "switch", "card", "car"])
	if not turned.is_empty():
		num.call(turned, "Facing", "r", 0, 345, 15, "%d°", 0.0)
static func harms() -> Array:
	var o := []
	for i in Tale.HURT.size(): o.append([i, Tale.HURT[i][0].to_lower()])
	return o
func heard_by(n: int) -> String:
	var o := []
	for i in k.m.floors.size(): for q: Dictionary in Made.things_on(k.m, i): if int(q.get("on", 0)) == n: o.append(P.find(q.k)[1].to_lower() + ("" if i == int(k.m.at) else " on " + Made.floor_name(k.m, i)))
	return "Sets off: " + ", ".join(o) if not o.is_empty() else "Nothing listens to signal %d yet." % n
func door_panel(t: Dictionary, hue: Callable, num: Callable, pick: Callable, yes: Callable, _sig: Callable) -> void:
	hue.call("Colour", "c")
	var st := []
	for i in Made.STYLES.size(): st.append([i, Made.STYLES[i].to_lower()])
	pick.call("Looks like", "style", st, 0); pick.call("Opens with", "how", Made.HOWS.map(func(q: Array) -> Array: return [q[0], q[1].to_lower()]), "card", true)
	yes.call("Afterwards", "back", "stays open", "shuts again")
	if t.get("how", "card") == "scan":
		num.call("Scan rings", "scans", 1, 6, 1, "%d"); yes.call("Also needs", "card", "nothing", "its card")
		if not t.has("mobs"): t.mobs = [["gnawer", 5], ["husk", 2]]
		words(rows, "They come while he stands there", 17, Ui.DIM); mob_rows(t.mobs, "Each time")
func mob_rows(L: Array, cap: String) -> void:
	for i in L.size():
		line(cap, func() -> String: return P.find(L[i][0])[1] if i < L.size() else "", func(s: int) -> void: k.act(func() -> void: L[i][0] = pick_kind(L[i][0], s)))
		line("     how many", func() -> String: return str(int(L[i][1])) if i < L.size() else "", func(s: int) -> void: k.act(func() -> void: L[i][1] = clampi(int(L[i][1]) + s, 0, 40)), func(x: float) -> void: k.act(func() -> void: L[i][1] = clampi(int(x), 0, 40)))
	var h := HBoxContainer.new(); rows.add_child(h)
	if L.size() < 4: btn(h, "Another kind", func() -> void: k.act(func() -> void: L.append(["husk", 3])); panel.call_deferred(), 17, 32, 150)
	if L.size() > 1: btn(h, "One kind less", func() -> void: k.act(func() -> void: L.pop_back()); panel.call_deferred(), 17, 32, 150)
const WHENS := [["enter", "he walks in"], ["clear", "all in here are dead"], ["wire", "a signal comes"], ["time", "time is up"], ["start", "the floor begins"]]
func event_panel(t: Dictionary) -> void:
	line("When", func() -> String: return WHENS.filter(func(q: Array) -> bool: return q[0] == t.get("when", "enter"))[0][1], func(s: int) -> void: k.act(func() -> void: t.when = turn(WHENS.map(func(q: Array) -> String: return q[0]), t.get("when", "enter"), s)); panel.call_deferred())
	if t.get("when", "") == "time": line("After", func() -> String: return "%d s" % int(t.get("secs", 30)), func(s: int) -> void: k.act(func() -> void: t.secs = clampi(int(t.get("secs", 30)) + s * 5, 1, 900)), func(x: float) -> void: k.act(func() -> void: t.secs = clampi(int(x), 1, 900)))
	line("Happens", func() -> String: return "every time" if t.get("again", false) else "once", func(_s: int) -> void: k.act(func() -> void: t.again = not t.get("again", false)))
	for i in t.acts.size():
		var a: Dictionary = t.acts[i]; var kind := "-"
		for q: Array in Tale.ACTS: if q[0] == a.a: kind = q[2]
		gap(3)
		var put := func(key: String, v: Variant) -> void: k.act(func() -> void: a[key] = v)
		line("%d." % (i + 1), func() -> String: return Tale.ACTS.filter(func(q: Array) -> bool: return q[0] == a.a)[0][1], func(s: int) -> void: k.act(func() -> void: new_act(a, turn(Tale.ACTS.map(func(q: Array) -> String: return q[0]), a.a, s))); panel.call_deferred())
		var list := func(cap: String, L: Array) -> void: line("     " + cap, func() -> String:
			for q: Array in L: if str(q[0]) == str(a.get("v", "")): return q[1]
			return "?", func(s: int) -> void: var ids := L.map(func(q: Array) -> String: return str(q[0])); put.call("v", turn(ids, str(a.get("v", "")), s)))
		var count := func(cap: String, lo: int, hi: int, by: int) -> void: line("     " + cap, func() -> String: return str(int(a.get("n", 1))), func(s: int) -> void: put.call("n", clampi(int(a.get("n", 1)) + s * by, lo, hi)), func(x: float) -> void: put.call("n", clampi(int(x), lo, hi)))
		match kind:
			"t": entry("", String(a.get("v", "")), func(w: String) -> void: put.call("v", w), 200)
			"c": list.call("which", Made.HUES.map(func(q: String) -> Array: return [q, q]))
			"m": line("     who", func() -> String: return P.find(String(a.get("v", "husk")))[1], func(s: int) -> void: put.call("v", pick_kind(String(a.get("v", "husk")), s))); count.call("how many", 1, 40, 1); from_line(a)
			"s": list.call("which", Tale.SOUNDS)
			"u": list.call("which", Made.TUNES)
			"i": list.call("what", P.LOOT.slice(1))
			"w": count.call("number", 1, 20, 1)
			"l": line("     they are", func() -> String: return ["on", "all out", "out, but not yours"][clampi(int(a.get("n", 0)), 0, 2)], func(s: int) -> void: put.call("n", posmod(int(a.get("n", 0)) + s, 3)))
			"n": count.call("seconds" if a.a in ["wait", "look"] else "how much", 1, 500, 1 if a.a in ["wait", "look"] else 5)
	var h := HBoxContainer.new(); rows.add_child(h)
	if t.acts.size() < 16: btn(h, "And then...", func() -> void: k.act(func() -> void: t.acts.append({a = "wait", n = 2, v = ""})); panel.call_deferred(), 17, 32, 150)
	if t.acts.size() > 1: btn(h, "Drop the last", func() -> void: k.act(func() -> void: t.acts.pop_back()); panel.call_deferred(), 17, 32, 150)
static func new_act(a: Dictionary, id: String) -> void:
	a.a = id
	a.v = {say = "Listen", title = "Below|Nobody comes down here", goal = "Find a way out", mobs = "gnawer", open = "red", shut = "red", sound = "roar", tune = "siren", give = "ammo"}.get(id, "")
	a.n = {wait = 2, mobs = 6, wire = 1, lights = 1, heal = 50, hurt = 20, look = 3}.get(id, 1)
## Where a wave comes from.
static func from_words(n: int) -> String: return "inside it" if n < 0 else "any spawn point" if n == 0 else "spawn points no. %d" % n
func from_line(t: Dictionary) -> void:
	if not k.m.things.any(func(q: Dictionary) -> bool: return P.mouth(q.k)): return
	line("They come from", func() -> String: return from_words(int(t.get("from", 0))), func(s: int) -> void: k.act(func() -> void: t.from = posmod(int(t.get("from", 0)) + 1 + s, 11) - 1))
func zone_panel(t: Dictionary) -> void:
	entry("Its name, for terminals and signs", t.get("name", ""), func(w: String) -> void: k.set_all("name", w), 30)
	entry("When you walk in, say", t.say, func(w: String) -> void: k.set_all("say", w), 80)
	line("Waves", func() -> String: return "none" if int(t.waves) == 0 else str(int(t.waves)), func(s: int) -> void: k.act(func() -> void: t.waves = clampi(int(t.waves) + s, 0, 9)); panel.call_deferred())
	if int(t.waves) > 0: mob_rows(t.mobs, "Each wave"); from_line(t)
	line("The way out", func() -> String: return "shuts behind you" if t.lock else "stays open", func(_s: int) -> void: k.set_all("lock", not t.lock))
	line("Then opens", func() -> String: return "nothing" if t.opens == "" else "%s doors" % t.opens, func(s: int) -> void: k.set_all("opens", turn([""] + Made.HUES, t.opens, s)))
	para("Monsters and bosses standing in it that ambush you come out as well.")
## Hands the pad over to the settings, and back.
func take_pad() -> void:
	held = true; for b in rows.find_children("*", "Slab", true, false) + rows.find_children("*", "Button", true, false): b.focus_mode = FOCUS_ALL
	for b in rows.find_children("*", "Button", true, false): if b.is_visible_in_tree(): b.grab_focus(); break
func let_go() -> void:
	held = false; var f := get_viewport().gui_get_focus_owner(); if f and modal == null: f.release_focus()
	for b in rows.find_children("*", "Button", true, false): b.focus_mode = FOCUS_NONE
## ---------- windows ----------
func busy() -> bool: return modal != null
func shut() -> void: if modal: modal.queue_free(); modal = null; Sfx.play("it_ui_back", -10)
func step_back() -> void:
	if modal: shut()
	elif held: let_go(); k.sel = []; panel()
func window(t: String, w: float, h: float) -> VBoxContainer:
	if modal: modal.queue_free()
	modal = Control.new(); modal.set_anchors_preset(PRESET_FULL_RECT); add_child(modal); var r := ui.plate(modal, w, h, .97); r.material.set_shader_parameter("drip", .5); r.mouse_filter = MOUSE_FILTER_STOP; var v := ui.box(r, 8); v.position = Vector2(52, 34); v.custom_minimum_size = Vector2(w - 104, h - 70); v.size = v.custom_minimum_size; ui.head(v, t).add_theme_font_size_override("font_size", 52); Sfx.play("it_ui_open", -10); return v
func choice(p: Node, t: String, f: Callable, s := 24, h := 48.0, w := 0.0) -> Slab:
	var b := btn(p, t, f, s, h, w); b.focus_mode = FOCUS_ALL; b.inset = 20; if g.pad and modal and not modal.has_meta("first"): modal.set_meta("first", true); b.grab_focus.call_deferred()
	return b
func menu() -> void:
	var v := window("Map maker", 520, 780); choice(v, "Back to the map", shut); choice(v, "Play it", func() -> void: shut(); k.play()); choice(v, "Save", func() -> void: shut(); k.save()); choice(v, "Open a map", open_maps); choice(v, "New map", new_map); choice(v, "Campaigns", campaigns); choice(v, "Floors", floors); choice(v, "More", more); choice(v, "How it works", help); choice(v, "Quit", func() -> void: k.settle(); k.keep(); g.bye())
func ask_number(t: String, f: Callable) -> void:
	var v := window(t.strip_edges(), 460, 270); var e := LineEdit.new(); e.max_length = 6; e.custom_minimum_size.y = 52; e.placeholder_text = "Type a number"; e.add_theme_font_size_override("font_size", 26); v.add_child(e); e.grab_focus.call_deferred()
	var go := func(_t := "") -> void: if e.text.is_valid_float(): var x := e.text.to_float(); shut(); f.call(x); sync()
	e.text_submitted.connect(go); choice(v, "Set it", func() -> void: go.call())
## What does not fit on the bar.
func more() -> void:
	var v := window("More", 700, 740); var tick_ := func(t: String, get_: Callable, f: Callable) -> void:
		var b := choice(v, t, Callable(), 21, 42); b.val.text = get_.call(); b.val.modulate = Ui.GOLD; b.pressed.connect(func() -> void: f.call(); b.val.text = get_.call())
	words(v, "When you play it from here", 19, Ui.DIM)
	tick_.call("Nothing can hurt you", func() -> String: return "yes" if k.test.god else "no", func() -> void: k.test.god = not k.test.god; g.god = k.test.god)
	tick_.call("Every gun", func() -> String: return "yes" if k.test.guns else "no", func() -> void: k.test.guns = not k.test.guns)
	tick_.call("No monsters", func() -> String: return "yes" if k.test.calm else "no", func() -> void: k.test.calm = not k.test.calm)
	words(v, "On the drawing table", 19, Ui.DIM)
	tick_.call("Show the floor below", func() -> String: return "yes" if k.below else "no", func() -> void: k.below = not k.below; k.show_under())
	tick_.call("Animations", func() -> String: return "on" if k.prefs.moves else "off", func() -> void: k.prefs.moves = not k.prefs.moves; k.keep_prefs())
	choice(v, "Show, hide and lock layers", layers, 21, 42); choice(v, "All the floors", floors, 21, 42); choice(v, "Earlier versions", earlier, 21, 42); choice(v, "Show me round again", tour.bind(0), 21, 42); choice(v, "Back", shut, 21, 42)
func layers() -> void:
	var v := window("Layers", 760, 520); words(v, "Hidden or locked things cannot be picked or erased by accident. They are always there when you play.", 18, Ui.DIM).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for i in k.LAYERS.size():
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); v.add_child(h); var a := words(h, k.LAYERS[i], 22); a.custom_minimum_size.x = 260
		for q: Array in [[k.hide, "shown", "hidden"], [k.lock, "free", "locked"]]:
			var b := choice(h, q[2] if q[0].has(i) else q[1], Callable(), 20, 44, 170); b.pressed.connect(func() -> void:
				if q[0].has(i): q[0].erase(i)
				else: q[0][i] = true
				b.cap.text = q[2] if q[0].has(i) else q[1]; k.sel = []; k.stale = true; panel())
	choice(v, "Back", shut, 22, 46, 160)
func floors() -> void:
	k.settle(); k.write_grid(); var v := window("Floors", 1000, 780); words(v, "The top floor is at the top. Stairs, ladders, lifts, holes and portals lead from one to another.", 19, Ui.DIM)
	var s := ScrollContainer.new(); s.custom_minimum_size = Vector2(890, 500); s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; s.follow_focus = true; v.add_child(s); var o := ui.box(s, 8)
	for i in range(k.m.floors.size() - 1, -1, -1):
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); o.add_child(h); var x := TextureRect.new(); var d: Dictionary = {tiles = Made.tiles_on(k.m, i), things = Made.things_on(k.m, i), start = k.m.start if int(k.m.sf) == i else [-9, -9], exit = k.m.exit if int(k.m.ef) == i else null}
		x.texture = map_pic(d); x.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; x.custom_minimum_size = Vector2(104, 104); x.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; h.add_child(x)
		var c := ui.box(h, 4); c.custom_minimum_size.x = 330; var e := LineEdit.new(); e.text = k.m.floors[i].get("name", ""); e.placeholder_text = "Floor %d" % (i + 1); e.max_length = 24; e.custom_minimum_size.y = 40; e.add_theme_font_size_override("font_size", 20); c.add_child(e); e.text_changed.connect(func(w: String) -> void: k.name_floor(i, w); sync())
		words(c, "%d things%s%s" % [d.things.size(), ", he starts here" if int(k.m.sf) == i else "", ", the exit is here" if int(k.m.ef) == i and k.m.exit != null else ""], 17, Ui.DIM)
		choice(h, "You are here" if i == int(k.m.at) else "Go there", func() -> void: shut(); k.to_floor(i), 20, 44, 170)
		if k.m.floors.size() > 1: var b := choice(h, "Take away", Callable(), 20, 44, 150); b.pressed.connect(func() -> void:
			if b.cap.text != "Sure?": b.cap.text = "Sure?"; b.cap.modulate = Color(1, .4, .3)
			else: k.bin_floor(i); floors())
	var r1 := HBoxContainer.new(); r1.add_theme_constant_override("separation", 8); v.add_child(r1)
	for q in [["Above, empty", true, false], ["Above, same walls", true, true], ["Below, empty", false, false], ["Below, same walls", false, true]]: choice(r1, q[0], func() -> void: shut(); k.add_floor(q[1], q[2]), 19, 44, 184)
	choice(r1, "Back", shut, 19, 44, 90)
func earlier() -> void:
	var v := window("Earlier versions", 1240, 760); words(v, "Copies from before every save, one every few minutes while you draw, and what you threw away. Opening one leaves your files alone until you save.", 18, Ui.DIM); var o := grid_of(v, 4, 520); var L: Array = k.earlier()
	if L.is_empty(): words(v, "None yet.", 22, Ui.DIM)
	for f: String in L.map(func(q: Array) -> String: return q[0]):
		var d := Made.read(f); if d.is_empty(): continue
		var w := Time.get_datetime_dict_from_unix_time(FileAccess.get_modified_time(f) + int(Time.get_time_zone_from_system().bias) * 60)
		map_card(o, d, d.name if d.name != "" else "Untitled", "%d-%02d-%02d  %02d:%02d" % [w.year, w.month, w.day, w.hour, w.minute], func() -> void: shut(); k.fresh_map(d, d.name); tiles_again())
	choice(v, "Back", shut, 22, 46, 160)
const TOUR := [["Welcome back", "This is the big one: about 250 new pieces, more than one floor, traps, turrets, secrets and missions. A few quick pages and you know where everything is."],
	["Putting things down", "One click puts down one thing. Keep the button down to slide it, hold Shift to aim it. Nothing lands on top of anything else any more. If you do want to strew things about, that is its own tool now: Scatter, on U."],
	["Several at once", "Ctrl click picks one more, or lets one go. Shift click picks everything between. Or drag a box, with either key to add to what you have. Then change them all together on the right, whatever they are."],
	["Finding things", "The tray has eight groups, on the keys 1 to 8. Press the same key again for the next kind. Or press / and type what you want. Right click a piece to make it a favourite."],
	["Hazards", "Paint them like floor, or use Box and Fill. Paint over the edge to grow one, or select it and pull its grips. Hurts, on the right, goes from a sting to instant death. Monsters walk round them."],
	["Campaigns", "Campaigns, on the bar, puts your saved maps in a row: getting out of one leads into the next, and he can keep his guns on the way. It remembers how far you got."],
	["Making things happen", "Press J, click a lever, a terminal, a keypad or a cage, then click what it should set off: doors, lights, traps, turrets, events. Events run a list of things in order: talk, monsters, darkness, music."],
	["Floors", "The floor you are on is at the top left. Put down stairs, a ladder or a lift, select it, and press Make the other end. The floors stand on top of each other in one world: he walks up the stairs, climbs the ladder, rides the lift and falls through the hole. Only portals jump. Page Up and Page Down go from floor to floor. Under New map there are two example maps to take apart."]]
func tour(i: int) -> void:
	if i >= TOUR.size(): shut(); k.prefs.seen = true; k.keep_prefs(); return
	var v := window(TOUR[i][0], 760, 430); var a := words(v, TOUR[i][1], 23); a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; a.custom_minimum_size = Vector2(656, 190); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); v.add_child(h)
	choice(h, "Next" if i < TOUR.size() - 1 else "Start drawing", tour.bind(i + 1), 24, 50, 220); choice(h, "Skip the rest", tour.bind(99), 20, 50, 190); words(h, "%d of %d" % [i + 1, TOUR.size()], 18, Ui.DIM)
func ask_name() -> void:
	var v := window("What is it called?", 620, 300); var e := LineEdit.new(); e.max_length = 40; e.custom_minimum_size.y = 52; e.add_theme_font_size_override("font_size", 26); v.add_child(e); e.grab_focus.call_deferred()
	var go := func(_t := "") -> void: if e.text.strip_edges() != "": named(e.text.strip_edges())
	e.text_submitted.connect(go); choice(v, "Save it", func() -> void: go.call())
func named(n: String) -> void: shut(); k.act(func() -> void: k.m.name = n); names(); panel(); k.save()
func grid_of(v: VBoxContainer, cols: int, h: float) -> GridContainer:
	var s := ScrollContainer.new(); s.custom_minimum_size = Vector2(v.custom_minimum_size.x, h); s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; s.follow_focus = true; v.add_child(s); var o := GridContainer.new(); o.columns = cols; o.add_theme_constant_override("h_separation", 10); o.add_theme_constant_override("v_separation", 10); s.add_child(o); return o
func map_card(p: Node, d: Dictionary, t: String, sub: String, f: Callable, w := 262.0, h := 226.0) -> Slab:
	var b := choice(p, "", f, 20, h, w); var x := TextureRect.new(); x.texture = map_pic(d) if not d.is_empty() else null; x.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; x.position = Vector2((w - 150) / 2, 10); x.size = Vector2(150, 150); x.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; x.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(x)
	b.cap.text = t; b.cap.offset_top = h - 66; b.cap.offset_bottom = -30; b.inset = 16; b.cap.clip_text = true; var a := words(b, sub, 16, Ui.DIM); a.position = Vector2(16, h - 32); a.size.x = w - 30; a.clip_text = true; return b
## Maps in a row. Get out of one, walk into the next.
func campaigns() -> void:
	k.settle()
	var v := window("Campaigns", 1000, 720)
	words(v, "A row of your own maps. Getting out of one leads into the next.", 19, Ui.DIM)
	var s := ScrollContainer.new()
	s.custom_minimum_size = Vector2(890, 440)
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.follow_focus = true
	v.add_child(s)
	var o := ui.box(s, 8)
	var L: Array = k.trip.files()
	if L.is_empty():
		words(o, "None yet. Start one below, then put your saved maps in it." if not k.maps().is_empty() else "None yet. Save a map or two first.", 22, Ui.DIM)
	for f: String in L:
		var c: Dictionary = k.trip.read(f)
		if c.is_empty():
			continue
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		o.add_child(h)
		var a := ui.box(h, 0)
		a.custom_minimum_size.x = 290
		var t := words(a, c.name, 24)
		t.clip_text = true
		t.custom_minimum_size.x = 280
		words(a, "%d map%s" % [c.maps.size(), "" if c.maps.size() == 1 else "s"], 17, Ui.DIM)
		choice(h, "Play", func() -> void: play_trip(f, true), 20, 46, 110)
		if k.trip.far(f) > 0 and k.trip.far(f) < c.maps.size():
			choice(h, "Go on, map %d" % (k.trip.far(f) + 1), func() -> void: play_trip(f, false), 20, 46, 170)
		choice(h, "Change", func() -> void: campaign(f), 20, 46, 120)
		var x := choice(h, "Bin", Callable(), 20, 46, 100)
		x.pressed.connect(func() -> void:
			if x.cap.text == "Bin":
				x.cap.text = "Sure?"
				x.cap.modulate = Color(1, .4, .3)
			else:
				k.trip.bin(f)
				campaigns())
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 10)
	v.add_child(r)
	choice(r, "New campaign", func() -> void:
		var n := "Campaign %d" % (k.trip.files().size() + 1)
		var f: String = k.trip.fresh(n)
		k.trip.save(f, k.trip.blank(n))
		campaign(f), 22, 48, 220)
	choice(r, "Back", shut, 22, 48, 160)
func play_trip(f: String, first: bool) -> void:
	var c: Dictionary = k.trip.read(f)
	if k.trip.after(c, 0) < 0:
		say("Put a map in it first")
		Sfx.play("nope", -12)
		return
	shut()
	k.keep()
	k.trip.start(f, first)
## What is in one of them, and in what order.
func campaign(f: String) -> void:
	var c: Dictionary = k.trip.read(f)
	var v := window("Campaign", 1320, 800)
	var put := func() -> void:
		if not k.trip.save(f, c):
			say("It could not be saved")
	var both := HBoxContainer.new()
	both.add_theme_constant_override("separation", 26)
	v.add_child(both)
	var a := ui.box(both, 6)
	a.custom_minimum_size.x = 590
	for q in [["name", "Its name", 40], ["intro", "Told when it begins. | starts a new line", 300], ["outro", "At the very end", 80]]:
		words(a, q[1], 16, Ui.DIM)
		var e := LineEdit.new()
		e.text = c[q[0]]
		e.max_length = q[2]
		e.custom_minimum_size = Vector2(580, 38)
		e.add_theme_font_size_override("font_size", 19)
		e.text_changed.connect(func(w: String) -> void:
			c[q[0]] = w
			put.call())
		a.add_child(e)
	var kb := choice(a, "He keeps his guns from map to map", Callable(), 19, 40, 580)
	kb.val.text = "yes" if c.keep else "no"
	kb.val.modulate = Ui.GOLD
	kb.pressed.connect(func() -> void:
		c.keep = not c.keep
		kb.val.text = "yes" if c.keep else "no"
		put.call())
	var s := ScrollContainer.new()
	s.custom_minimum_size = Vector2(590, 316)
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.follow_focus = true
	a.add_child(s)
	var o := ui.box(s, 6)
	if c.maps.is_empty():
		words(o, "Empty. Click the maps on the right in the order he plays them.", 19, Ui.DIM)
	for i in c.maps.size():
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		o.add_child(h)
		var d: Dictionary = k.trip.fetch(c.maps[i])
		var x := TextureRect.new()
		x.texture = map_pic(d) if not d.is_empty() else null
		x.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		x.custom_minimum_size = Vector2(52, 52)
		x.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		h.add_child(x)
		var t := words(h, "%d.  %s" % [i + 1, k.trip.title(d, c.maps[i])] + ("" if not d.is_empty() else ", gone. It is skipped"), 20, Ui.BONE if not d.is_empty() else Color(1, .4, .3))
		t.custom_minimum_size.x = 290
		t.clip_text = true
		var move := func(by: int) -> void:
			if i + by < 0 or i + by >= c.maps.size():
				return
			c.maps.insert(i + by, c.maps.pop_at(i))
			put.call()
			campaign(f)
		choice(h, "▲", move.bind(-1), 16, 44, 50)
		choice(h, "▼", move.bind(1), 16, 44, 50)
		choice(h, "Out", func() -> void:
			c.maps.remove_at(i)
			put.call()
			campaign(f), 18, 44, 76)
	var b := ui.box(both, 6)
	words(b, "Your saved maps. Click one to put it at the end", 16, Ui.DIM)
	b.custom_minimum_size.x = 590
	var g_ := grid_of(b, 3, 590)
	for m_: String in k.maps():
		var d: Dictionary = k.trip.fetch(m_.get_file())
		if d.is_empty():
			continue
		map_card(g_, d, k.trip.title(d, m_.get_file()), Level.THEMES[d.theme].name, func() -> void:
			c.maps.append(m_.get_file())
			put.call()
			campaign(f), 184.0, 216.0)
	if k.maps().is_empty():
		words(b, "None yet. Save a map first.", 20, Ui.DIM)
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 10)
	v.add_child(r)
	choice(r, "Play it", func() -> void: play_trip(f, true), 22, 46, 160)
	choice(r, "Back", campaigns, 22, 46, 160)
func open_maps() -> void:
	k.settle(); var v := window("Your maps", 1240, 760); var L: Array = k.maps(); var o := grid_of(v, 4, 540)
	if L.is_empty(): words(v, "None yet. Save one and it shows up here.", 22, Ui.DIM)
	for f: String in L:
		var d := Made.read(f); if d.is_empty(): continue
		var b := map_card(o, d, d.name if d.name != "" else f.get_file().trim_suffix(".json"), Level.THEMES[d.theme].name, func() -> void: if k.open(f): shut())
		var x := btn(b, "Bin", Callable(), 16, 28, 54); x.position = Vector2(202, 8); x.pressed.connect(bin_it.bind(x, f))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); v.add_child(h); choice(h, "Back", shut, 22, 46, 160); choice(h, "Show the folder", func() -> void: OS.shell_open(ProjectSettings.globalize_path(k.dir())), 22, 46, 230)
func bin_it(x: Slab, f: String) -> void:
	if x.cap.text == "Bin": x.cap.text = "Sure?"; x.cap.modulate = Color(1, .4, .3)
	else: k.bin(f); open_maps()
func new_map() -> void:
	k.settle(); var v := window("New map", 1240, 830); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); v.add_child(h); words(h, "Start empty, or from a ready made level of the game. Those come out different every time.", 20, Ui.DIM); var o := grid_of(v, 5, 520)
	for th: int in Made.PLACES:
		var c := choice(o, Level.THEMES[th].name, Callable(), 20, 118, 214); c.cap.offset_bottom = -62; c.focus_mode = FOCUS_NONE; c.disabled = true; var col: Color = Level.THEMES[th].wall; var sw := ColorRect.new(); sw.color = Color(col, 1).lightened(.12); sw.position = Vector2(12, 0); sw.size = Vector2(190, 5); c.add_child(sw)
		var r := HBoxContainer.new(); r.position = Vector2(12, 66); r.add_theme_constant_override("separation", 6); c.add_child(r)
		choice(r, "Empty", func() -> void: var d := Made.blank(); d.theme = th; shut(); k.fresh_map(d); tiles_again(), 17, 38, 72); choice(r, "Ready made", func() -> void: shut(); k.fresh_map(Check.from_game(g, th, randi())); tiles_again(), 17, 38, 118)
	var out := HBoxContainer.new(); out.add_theme_constant_override("separation", 10); v.add_child(out); words(out, "Start outside", 22, Ui.GOLD)
	for q: Array in Samples.OUTSIDE: choice(out, q[1], func() -> void: shut(); k.fresh_map(Samples.outside(q[0])); tiles_again(), 20, 46, 330 if q[0] == "block" else 190)
	var ex := HBoxContainer.new(); ex.add_theme_constant_override("separation", 10); v.add_child(ex); choice(ex, "Back", shut, 22, 46, 120)
	for q: Array in Samples.LIST: choice(ex, "Example: " + q[1], func() -> void: shut(); var d := Samples.make(q[0]); k.fresh_map(d, d.name); tiles_again(), 20, 46, 325)
const HELP := [["Look around", [["W A S D", "move"], ["Q  E", "turn"], ["Wheel", "closer, further"], ["Middle mouse", "drag the map"], ["Shift + middle", "tilt and turn"], ["Tab", "from above"], ["Space", "the whole map"]]],
	["Draw", [["Left mouse", "use the tool"], ["Right mouse", "erase"], ["Hold and move", "slide it into place"], ["Hold + Shift", "aim it"], ["1 to 8", "group, again: next kind"], ["/", "find a piece"], ["[  ]", "size"], ["T", "turn it"], ["Y", "mirror a copy"], ["M", "mirror as you draw"], ["I, or Alt + click", "pick what is there"], ["K", "snap"]]],
	["Change", [["V, then click", "change a thing"], ["Ctrl + click", "one more"], ["Shift + click", "all up to there"], ["Alt + drag", "a copy of it"], ["Ctrl D", "make another"], ["Del", "take away"], ["Ctrl Z   Ctrl Y", "undo, redo"], ["Arrows", "nudge it"], ["Ctrl C  X  V", "copy, cut, paste"], ["J", "connect two things"], ["Ctrl S", "save"]]],
	["Play", [["F5", "play, and back again"], ["F6", "play from the cursor"], ["F2, playing", "nothing can hurt you"], ["V, playing", "the other views"], ["L, Ctrl playing", "light off, sneak"], ["PgUp  PgDn", "the other floors"], ["P", "show the last run"], ["N,  G", "work light, grid"]]]]
const HELP_PAD := [["Look around", [["Left stick", "move"], ["Right stick", "turn, closer"], ["L3", "from above"]]], ["Draw", [["A", "use the tool"], ["B", "erase"], ["Down", "next tool"], ["Left, right", "next piece"], ["Up", "next kind"], ["LT, RT", "next group"], ["Y", "turn it"], ["R3", "size"], ["Hold A", "slide it into place"]]], ["Change", [["X", "change what is here"], ["B", "back to the map"], ["LB, RB", "undo, redo"]]], ["Play", [["Start", "play"], ["Back", "menu, floors, save"], ["Back, More", "test options, layers"]]]]
func help() -> void:
	var v := window("How it works", 1240, 780); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 26); v.add_child(h)
	for q: Array in (HELP_PAD if g.pad else HELP):
		var c := ui.box(h, 5); c.custom_minimum_size.x = 264; var a := words(c, q[0], 28, Ui.GOLD); a.add_theme_font_override("font", ui.big)
		for r: Array in q[1]: words(c, r[0], 20); var b := words(c, r[1], 17, Ui.DIM); b.custom_minimum_size.y = 20
	choice(v, "Back", shut, 22, 46, 160)
## ---------- keeping it all up to date ----------
func names() -> void: name_.text = k.m.name if k.m.name != "" else "Untitled"
func sync() -> void:
	if not is_inside_tree() or k.m.is_empty(): return
	for id: String in tool_b: tool_b[id].bg.material.set_shader_parameter("on", 1.0 if id == k.tool else 0.0); tool_b[id].cap.modulate = Color.WHITE if id == k.tool else Color(1, 1, 1, .62)
	for j in groups.size(): var on: bool = j == P.group(k.tab) and asked == ""; groups[j].bg.material.set_shader_parameter("on", 1.0 if on else 0.0); groups[j].cap.modulate = Ui.GOLD if on else Color(1, 1, 1, .75)
	for i: int in tabs: tabs[i].bg.material.set_shader_parameter("on", 1.0 if i == k.tab and asked == "" else 0.0); tabs[i].cap.modulate = Color.WHITE if i == k.tab else Color(1, 1, 1, .6)
	for id: String in card_b: var on: bool = id == k.piece and k.tool not in ["pick", "wipe", "copy"] or not k.stamp.is_empty() and id == k.stamp.get("name", ""); card_b[id].bg.material.set_shader_parameter("on", 1.0 if on else 0.0); card_b[id].cap.modulate = Ui.GOLD if on else Color(1, 1, 1, .8)
	for f: Callable in always + syncs: f.call()
	undo_b.cap.modulate.a = 1.0 if not k.undo_.is_empty() else .35; redo_b.cap.modulate.a = 1.0 if not k.redo_.is_empty() else .35; stat.text = Check.count(k.m); var un: bool = k.unsaved(); save_b.cap.text = "Save" if not un else "Save •"; save_b.cap.modulate = Color(1, 1, 1, .6) if not un else Color.WHITE
func clear_() -> bool: return modal == null and (g.pad or get_viewport().gui_get_hovered_control() == stage)
func hint_text() -> String:
	for id: String in card_b: if card_b[id].is_hovered() and card_b[id].has_meta("say"): return (P.find(id)[1] if k.tab != P.ROOMS_TAB or asked != "" else id) + (". " + card_b[id].get_meta("say") if card_b[id].get_meta("say") != "" else "")
	for id: String in tool_b: if tool_b[id].is_hovered(): return k.TOOLS.filter(func(q: Array) -> bool: return q[0] == id)[0][3]
	if g.pad: return "A  use    B  erase    X  change    left, right  piece    up  kind    down  tool    LB RB  undo    Back  menu    Start  play" if not held else "Up, down  choose    left, right  change    B  back"
	if k.tool == "wire": return "Now click what it sets off. Esc lets go" if k.wire_from != null else "Click a lever, terminal, keypad, cage, event... whatever should send the signal"
	if k.refused != "" and k.down: return k.refused
	if k.coat() and k.tool in ["brush", "box", "fill", "line"]: return P.find(k.piece)[1] + (". Paint it over any floor" if k.piece.begins_with("cf_") else ". Paint along a wall: the sides that face you take it. On the wall itself all its sides do") + ". Fill does the whole room, right mouse takes it off again"
	if P.mouth(k.piece) and k.tool == "brush": return P.find(k.piece)[1] + ". " + P.find(k.piece)[2] + ". With one of these on a floor nothing turns up anywhere else"
	if P.hazard(k.piece) and k.tool in ["brush", "box", "fill", "line"]: return "Paint it like floor. Box and Fill work too. Over the edge of one it grows; then set how much it hurts on the right"
	if k.piece in ["event", "fog", "secret", "roof"] and k.tool == "brush": return P.find(k.piece)[2]
	if k.piece == "zone" and k.tool == "brush": return "Drag a box over the floor. Walking in sets it off"
	if k.piece in ["door", "secdoor"] and k.tool == "brush": return "Click in a doorway to shut all of it, or drag over the tiles"
	if k.tool == "copy" and not k.stamp.is_empty(): return "Click to put it down. T turns it, Y mirrors it, Esc drops it"
	return k.TOOLS.filter(func(q: Array) -> bool: return q[0] == k.tool)[0][3] + ("" if k.tool in ["pick", "wipe", "copy"] else "        " + P.find(k.piece)[1])
func tick(d: float) -> void:
	toast_t -= d; toast.modulate.a = clampf(toast_t * 2, 0, 1); hint.text = hint_text(); over.queue_redraw(); keep_btn(); mini_.queue_redraw()
	if mini_of != str(k.undo_.size()) + str(k.m.at) + k.m.name + str(k.redo_.size()) and not k.down: mini_of = str(k.undo_.size()) + str(k.m.at) + k.m.name + str(k.redo_.size()); mini_t = map_pic(k.m, int(k.m.sf) == int(k.m.at), int(k.m.ef) == int(k.m.at))
var keep_b: Slab
func keep_btn() -> void:
	var want: bool = k.tool == "copy" and not k.stamp.is_empty() and k.stamp.get("name", "") == ""
	if want and keep_b == null: keep_b = btn(self, "Keep it as a room", func() -> void: k.keep_room(), 20, 40, 220); keep_b.position = Vector2(188, 116)
	elif not want and keep_b: keep_b.queue_free(); keep_b = null
func pt(p: Vector2, y := .05) -> Vector2: return g.cam.unproject_position(Vector3(p.x, y, p.y)) if not g.cam.is_position_behind(Vector3(p.x, y, p.y)) else Vector2(-9999, -9999)
func ring(p: Vector2, r: float, c: Color, w := 2.0, y := .06) -> void:
	var o := PackedVector2Array(); for i in 33: o.append(pt(p + Vector2.from_angle(i * TAU / 32) * r, y))
	over.draw_polyline(o, c, w, true)
func quad(r: Rect2, c: Color, fill := .12, w := 2.0) -> void: var o := PackedVector2Array([pt(r.position), pt(Vector2(r.end.x, r.position.y)), pt(r.end), pt(Vector2(r.position.x, r.end.y))]); draw_quad(o, c, fill, w)
func draw_quad(o: PackedVector2Array, c: Color, fill: float, w: float) -> void:
	if fill > 0: over.draw_colored_polygon(o, Color(c, fill))
	o.append(o[0]); over.draw_polyline(o, c, w, true)
func note(p: Vector2, t: String, c: Color, y := 2.3, s := 17) -> void:
	var q := pt(p, y); var w := ui.big.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x; q.x -= w / 2; over.draw_string_outline(ui.big, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, 7, Color(0, 0, 0, .8)); over.draw_string(ui.big, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, c)
func draw_over() -> void:
	if g.level == null or k.m.is_empty() or g.state != "make": return
	var m: Dictionary = k.m; var close: bool = k.far < 75
	for t: Dictionary in m.things:
		if not k.shown(t): continue
		var p := Made.v2(t.p); var on: bool = k.is_sel(t)
		if t.k == "zone":
			var c := Color(1, .75, .2) if not on else Color.WHITE; quad(Made.field(Made.rect(t)).grow(-.08), c, .1 if not on else .2, 2.0 if not on else 3.5)
			var s := [] ; if int(t.waves) > 0: for q: Array in t.mobs: s.append("%d %s" % [int(q[1]), P.find(q[0])[1].to_lower()])
			note(p, "Zone" + (", locks" if t.lock else "") + (", opens %s" % t.opens if t.opens != "" else ""), c, .1, 19); if not s.is_empty() and close: note(p + Vector2(.9, .9), ("%d waves: " % int(t.waves) if int(t.waves) > 1 else "") + ", ".join(s), Color(c, .8), .1, 15)
		elif t.k in ["event", "secret", "fog"]:
			var c: Color = {event = Color(.45, .75, 1), secret = Color(1, .45, 1), fog = Color(.75, .8, .85)}[t.k] if not on else Color.WHITE
			quad(Made.field(Made.rect(t)).grow(-.12), c, .12 if not on else .22, 2.0 if not on else 3.5)
			if close: note(p, P.find(t.k)[1] + (": " + WHENS.filter(func(q: Array) -> bool: return q[0] == t.get("when", "enter"))[0][1] if t.k == "event" else ""), c, .1 if t.k != "secret" else 2.7, 16)
		elif t.k == "roof":
			quad(Made.field(Made.rect(t)).grow(.35), Color(.55, .8, .6) if not on else Color.WHITE, .05 if not on else .12, 2.0 if not on else 3.5)
			if close: note(p, "Roof" + (", %d storeys above" % int(t.up) if int(t.get("up", 0)) > 0 else ""), Color(.6, .9, .65), 2.7, 15)
		elif P.hazard(t.k):
			if on: quad(Made.field(Made.rect(t)), Color.WHITE, .05, 3.0)
			if close: note(p, P.find(t.k)[1] + ", " + Tale.HURT[clampi(int(t.get("dmg", 2)), 0, 4)][0].to_lower() + (", off" if t.get("off", false) else ""), Color(1, .7, .4), .1, 15)
		elif t.k == "door": quad(Made.field(Made.rect(t)), Made.COLS[t.c] if not on else Color.WHITE, .15, 3.0)
		elif on: ring(p, 1.0 if not Made.BOSSES.has(t.k) else 2.4, Color.WHITE, 3)
		if P.mouth(t.k):
			var c := Color(1, .25, .15) if not t.get("off", false) else Color(.6, .55, .5)
			if close or int(t.get("no", 0)) > 0: note(p, ("%d" % int(t.no) if int(t.get("no", 0)) > 0 else "") + ("" if String(t.get("w", "")) == "" else "  " + P.find(t.w)[1].to_lower()) + ("  every %d s" % int(t.every) if float(t.get("every", 0)) > 0 else "") + ("  shut" if t.get("off", false) else ""), c, 1.3, 17)
			if on and float(t.get("least", 6)) > 0: ring(p, float(t.get("least", 6)), Color(1, .4, .3, .6), 1.5)
		if on and Horde.KIND.has(t.k) and int(t.get("wake", 1)) == 0 and t.has("s"): ring(p, t.s, Color(1, .8, .3, .6), 1.5)
		if on and t.has("q") and k.sel.size() == 1 and k.tool == "pick": for q: Array in k.grips(t): var c := pt(q[0]); over.draw_circle(c, 8, Color(0, 0, 0, .7), true, -1, true); over.draw_circle(c, 6, Color.WHITE, true, -1, true)
		if on and Stage.POSTS.has(t.k): ring(p, t.get("s", 10.0), Color(1, .35, .2, .7), 1.5); if float(t.get("arc", 360)) < 360: for x in [-1, 1]: var b := deg_to_rad(float(t.get("r", 0)) + x * float(t.arc) / 2); over.draw_line(pt(p), pt(p + Vector2(sin(b), cos(b)) * float(t.s)), Color(1, .35, .2, .7), 1.5, true)
		if close and (t.get("never", false) or t.get("hard", false)): note(p, "cannot be %s" % ("killed" if t.get("never", false) else "broken"), Color(1, .8, .35), 2.5, 14)
		if t.get("turned", false):
			var ours: bool = t.k != "person"
			ring(p, .9 if not Made.BOSSES.has(t.k) else 2.2, Color(.3, 1, .45) if ours else Color(1, .2, .12), 3)
			if close: note(p, "friend" if ours else "foe", Color(.4, 1, .55) if ours else Color(1, .4, .3), 2.9, 15)
		if close and int(t.get("sends", 0)) > 0: note(p, "sends %d" % int(t.sends), Color(.5, 1, .8), 1.5, 14)
		if close and int(t.get("on", 0)) > 0: note(p, "hears %d" % int(t.on), Color(.5, .85, 1), 1.2, 14)
		if on and t.k == "light": ring(p, t.s, Color(String(t.c)), 1.5)
		if on and t.has("r") and not t.has("q"): var u := Vector2(sin(deg_to_rad(t.r)), cos(deg_to_rad(t.r))); over.draw_line(pt(p + u * 1.0), pt(p + u * 1.7), Color.WHITE, 3, true)
		if close and Horde.KIND.has(t.k):
			if int(t.get("n", 1)) > 1: note(p, "×%d" % int(t.n), Ui.GOLD, 2.2, 21)
			if int(t.get("wake", 0)) in [3, 4]: note(p, "asleep" if int(t.wake) == 3 else "lookout", Color(.6, .8, 1), 1.7 if int(t.get("n", 1)) > 1 else 2.2, 14)
			if int(t.get("wake", 0)) == 2: note(p, "ambush", Color(1, .5, .3), 1.7 if int(t.get("n", 1)) > 1 else 2.2, 14)
		if t.k == "portal": for o: Dictionary in m.things: if o.k == "portal" and o.c == t.c and not is_same(o, t): over.draw_dashed_line(pt(p), pt(Made.v2(o.p)), Color(Made.COLS[t.c], .45), 2, 8)
		if t.k == "text" and String(t.say) == "": note(p, "(says nothing)", Ui.DIM, .1, 14)
	var from := {}
	for t: Dictionary in m.things: if int(t.get("sends", 0)) > 0: from[int(t.sends)] = from.get(int(t.sends), []) + [Made.v2(t.p)]
	for t: Dictionary in m.things: for w: Vector2 in from.get(int(t.get("on", 0)), []): over.draw_dashed_line(pt(w, .6), pt(Made.v2(t.p), .6), Color(.4, 1, .75, .75), 2, 9)
	if k.wire_from != null: over.draw_dashed_line(pt(Made.v2(k.wire_from.p), .6), pt(k.hover, .1), Color(1, .85, .3), 3, 9)
	var a := Made.v2(m.start)
	if int(m.at) == int(m.sf): ring(a, 1.1, Color(.3, 1, .4), 3); note(a, "Start", Color(.4, 1, .5), 2.4, 22)
	if m.exit != null and int(m.at) == int(m.ef): var b := Made.v2(m.exit); ring(b, 1.75, Color(.3, .8, 1), 3); note(b, "Exit", Color(.5, .85, 1), 3.0, 22)
	for q: Array in k.faults: if q[2] != null and (q.size() < 4 or q[3] == int(m.at)): var s := pt(q[2], 3.0); var c := Color(1, .2, .12) if q[0] == 2 else Ui.GOLD; over.draw_circle(s, 11, Color(0, 0, 0, .7), true, -1, true); over.draw_circle(s, 9, c, true, -1, true); over.draw_string(ui.big, s + Vector2(-3, 6), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.BLACK)
	var been: PackedVector2Array = k.last_run.get("tracks", {}).get(int(m.at), PackedVector2Array())
	if k.trail and been.size() > 1:
		var o := PackedVector2Array(); for q: Vector2 in been: o.append(pt(q, .1))
		over.draw_polyline(o, Color(.35, .75, 1, .7), 3, true); for q: Array in k.last_run.hurts: if q[2] == int(m.at): ring(q[0], clampf(sqrt(q[1]) * .16, .15, 1.2), Color(1, .15, .1, .75), 2)
		if k.last_run.dead and k.last_run.floor == int(m.at): note(k.last_run.at, "You died here", Color(1, .3, .2), .3, 20)
	if modal: return
	if (clear_() or k.down) and k.tool != "copy":
		if k.down and (k.tool in ["box", "frame", "line"] or P.area(k.piece) and k.tool != "brush" or k.piece in P.AREAS or k.tool == "copy") and not k.wiping and k.tool not in ["pick", "wire", "fill"]:
			var r: Rect2i = k.boxed(k.cell(k.began), k.cell(k.hover)); quad(Made.field(r), Ui.BONE, .06, 2); note(k.hover, "%d × %d" % [r.size.x, r.size.y], Ui.BONE, 1.2, 20)
		elif k.down and k.tool == "pick" and k.moving.is_empty(): quad(Rect2(k.began, Vector2()).expand(k.hover), Ui.BONE, .08, 2)
		elif k.tool == "scatter": ring(k.hover, float(k.size), Ui.BONE, 2)
		elif k.tool == "brush" and not k.ground() and not P.area(k.piece) and not k.wiping:
			var w: Array = k.aim(k.piece, k.hover, k.turn) if k.fresh.is_empty() else [Made.v2(k.fresh[0][0].p), float(k.fresh[0][0].r), k.refused]
			var no: bool = w[2] != "" and k.piece not in ["start", "exit"]; ring(w[0], maxf(.35, P.wide(k.piece)), Ui.BONE if not no else Color(1, .2, .12), 2)
			if not no: var u := Vector2(sin(deg_to_rad(w[1])), cos(deg_to_rad(w[1]))); over.draw_line(pt(w[0] + u * maxf(.35, P.wide(k.piece))), pt(w[0] + u * (maxf(.35, P.wide(k.piece)) + .5)), Ui.BONE, 3, true)
	if k.tool == "copy" and (clear_() or k.down):
		var r: Rect2i = Rect2i(k.corner(k.hover), Vector2i(int(k.stamp.w), int(k.stamp.h))) if not k.stamp.is_empty() else k.boxed(k.cell(k.began), k.cell(k.hover)) if k.down else Rect2i(k.cell(k.hover), Vector2i.ONE); quad(Made.field(r), Color(.5, .8, 1), .08, 2)
	if k.tool == "pick" and not k.down and clear_():
		var t: Variant = k.near(k.hover)
		if t != null and not k.is_sel(t):
			if t.has("q"): quad(Made.field(Made.rect(t)), Color(1, 1, 1, .6), .05, 2)
			else: ring(Made.v2(t.p), 1.0, Color(1, 1, 1, .6), 2)
	if g.pad and not held: var c := over.size / 2; for i in 4: var u := Vector2.from_angle(i * PI / 2); over.draw_line(c + u * 5, c + u * 15, Color.WHITE, 2.5, true)
## ---------- pictures ----------
const PEN := {".": Color(.66, .6, .53), "~": Color(.15, .5, .62), "#": Color(.27, .22, .21), "R": Color(.72, .38, .1), "P": Color(.62, .6, .55), "F": Color(.4, .47, .52), "C": Color(.5, .2, .1), "B": Color(.48, .47, .45), " ": Color(.06, .045, .045), "T": Color(.09, .2, .07), "H": Color(.15, .34, .1), "K": Color(.34, .33, .31), "I": Color(.3, .31, .36)}
const HAZE := {h_void = Color(0, 0, 0), h_fire = Color(1, .4, .05), h_acid = Color(.45, .85, .1), h_lava = Color(.9, .2, .02), h_steam = Color(.8, .85, .9), h_shock = Color(.4, .65, 1), h_gas = Color(.55, .6, .15)}
func map_pic(m: Dictionary, start := true, exit := true) -> Texture2D:
	var im := Image.create(80, 80, false, Image.FORMAT_RGBA8); for y in 80: for x in 80: im.set_pixel(x, y, PEN[m.tiles[x / 2 + y / 2 * 40]])
	var fl: String = m.get("fl", "")
	if fl != "" and not tints.is_empty(): for y in 80: for x in 80: var c := fl.unicode_at(x / 2 + y / 2 * 40) - 64; if c > 0 and Made.CODE[m.tiles[x / 2 + y / 2 * 40]][0] == 1: im.set_pixel(x, y, tints.get(c, Color.GRAY))
	var dot := func(p: Array, c: Color, r: int) -> void: for y in range(-r, r + 1): for x in range(-r, r + 1): var q := Vector2i(int(p[0]) + x, int(p[1]) + y); if Rect2i(0, 0, 80, 80).has_point(q): im.set_pixelv(q, c)
	for t: Dictionary in m.things:
		if P.hazard(t.k): for c: Vector2i in Tale.tiles(t): for u in 4: im.set_pixel(clampi(c.x * 2 + u % 2, 0, 79), clampi(c.y * 2 + u / 2, 0, 79), HAZE[t.k])
		if Stage.WAYS.has(t.k): dot.call(t.p, Color(1, .8, .2), 1)
	for t: Dictionary in m.things: if Horde.KIND.has(t.k): dot.call(t.p, Color(.85, .1, .06), 1 if t.k == "nest" or Made.BOSSES.has(t.k) else 0)
	if start and (not m.has("sf") or int(m.sf) == int(m.at)): dot.call(m.start, Color(.3, 1, .4), 1)
	if exit and m.exit != null and (not m.has("ef") or int(m.ef) == int(m.at)): dot.call(m.exit, Color(.4, .8, 1), 1)
	return ImageTexture.create_from_image(im)
var tints := {} # the colour of every floor finish, from its own picture
func room_pic(d: Dictionary) -> Texture2D:
	var n: int = maxi(d.w, d.h); var s := 96 / maxi(1, n); var im := Image.create(maxi(1, n * s), maxi(1, n * s), false, Image.FORMAT_RGBA8); var o := Vector2i((n - int(d.w)) * s / 2, (n - int(d.h)) * s / 2)
	for y in int(d.h): for x in int(d.w): if d.rows[y][x] != " ": im.fill_rect(Rect2i(o + Vector2i(x, y) * s, Vector2i(s, s) - Vector2i.ONE * int(s > 4)), tints.get(String(d.fl[y]).unicode_at(x) - 64, PEN[d.rows[y][x]]) if d.has("fl") and Made.CODE[d.rows[y][x]][0] == 1 else PEN[d.rows[y][x]])
	for t: Dictionary in d.things: im.fill_rect(Rect2i(o + Vector2i((Made.v2(t.p) / 2 - Vector2(.25, .25)) * s), Vector2i.ONE * maxi(2, s / 2)), Color(.9, .15, .08) if Horde.KIND.has(t.k) else Ui.GOLD)
	return ImageTexture.create_from_image(im)
func show_pic(id: String, im: Image) -> void: pics[id] = ImageTexture.create_from_image(im); if card_b.has(id): card_b[id].get_node("Pic").texture = pics[id]
func booth() -> Array:
	var v := SubViewport.new(); v.size = Vector2i(220, 180); v.own_world_3d = true; v.transparent_bg = true; v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(v); var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.far = 200; v.add_child(c)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = .7; e.tonemap_mode = Environment.TONE_MAPPER_ACES; Studio.sky(e); c.environment = e
	for r in [Vector3(-.8, .5, 0), Vector3(-.3, -2.2, 0)]: var s := DirectionalLight3D.new(); s.rotation = r; s.light_energy = 1.5; v.add_child(s)
	return [v, c]
func shoot(v: SubViewport, id: String) -> void: v.render_target_update_mode = SubViewport.UPDATE_ONCE; await RenderingServer.frame_post_draw; show_pic(id, v.get_texture().get_image())
## Photographs every piece once, from the real models.
func photos() -> void:
	var b := booth(); var v: SubViewport = b[0]; var c: Camera3D = b[1]; pic_view = v; tiles_again(); finishes(); var lib := Lib.new(); v.add_child(lib)
	for q in [["roof", Color(.5, .8, .55), 1], ["start", Color(.3, 1, .4), 0], ["exit", Color(.3, .8, 1), 0], ["zone", Color(1, .75, .2), 1], ["door", Color(1, .1, .05), 2], ["secdoor", Color(1, .55, .05), 2], ["event", Color(.45, .75, 1), 1], ["secret", Color(1, .45, 1), 1], ["fog", Color(.75, .8, .85), 3], ["blood", Color(.4, .01, .01), 3], ["fire", Color(1, .45, .08), 4], ["h_fire", Color(1, .4, .05), 4], ["h_void", Color(.12, .1, .13), 3], ["h_acid", Color(.45, .9, .1), 3], ["h_lava", Color(1, .25, .02), 3], ["h_steam", Color(.85, .9, .95), 4], ["h_shock", Color(.35, .6, 1), 3], ["h_gas", Color(.6, .65, .15), 4]]: show_pic(q[0], sign_(q[1], q[2]))
	var todo := []
	for i: int in P.order(): if i not in [0, 2, P.ROOMS_TAB, P.FAVES] + P.PAINTS: todo.append_array(P.tab(i))
	while not todo.is_empty():
		var at := 0 # whatever is in the tray right now goes first
		for j in todo.size():
			if card_b.has(todo[j][0]):
				at = j
				break
		var q: Array = todo.pop_at(at)
		if P.area(q[0]) or q[0] in ["body", "start", "exit", "blood", "fire", "person"]: continue
		var t := P.make(q[0], Vector2()); if q[0] == "text": t.say = "Text"; t.up = true
		var n: Node3D = Yard.make("car0") if q[0] == "car" else k.model(t, g.level); if n == null: continue
		n.reparent(v, false) if n.is_inside_tree() else v.add_child(n); n.position = Vector3(); for l in n.find_children("*", "OmniLight3D", true, false): l.visible = false
		var a := Studio.bounds(n); var mid := n.transform * a.get_center(); var gun: bool = q[0].begins_with("w_"); c.size = maxf(maxf(a.size.x, a.size.z) * (.8 if not gun else .85), a.size.y * 1.35) * (1.0 if not q[0].begins_with("t_") else .5) + .1; c.position = mid + Vector3(3.4 if gun else 2.4, 2.2, .8 if gun else 3.4) * 4; c.look_at(mid)
		if q[0] == "text": c.size = 2.0; c.position = Vector3(0, 1.5, 9); c.rotation = Vector3()
		var pen := Pens.has(q[0]); if pen: lib.begin(); Pens.put(lib, Stage.part(n, "beast"), t, 3.0, Vector3(1, 1, 9), {}); lib.finish()
		await shoot(v, q[0]); if not is_inside_tree() or g.meshes.is_empty(): return
		if pen: lib.begin(); lib.finish()
		n.queue_free()
	for q: Array in P.MONSTERS + P.BOSSES:
		var K: Lib.Kind = lib.kinds[q[0]]; var h: float = K.meta.h; lib.begin(); lib.put(K, true, Transform3D(Basis(Vector3.UP, .5)), Lib.frame("idle", .2), 0); lib.finish(); c.size = h * 1.25 + .15; c.position = Vector3(0, h * .52, 0) + Vector3(0, h * .25 + .5, 9); c.look_at(Vector3(0, h * .5, 0)); await shoot(v, q[0]); if not is_inside_tree(): return
		if q[0] == "husk": show_pic("body", v.get_texture().get_image())
	lib.begin(); lib.put(lib.kinds.guard, true, Transform3D(Basis(Vector3.UP, .5)), Lib.frame("idle", .2), 0); lib.finish(); c.size = 2.4; c.position = Vector3(0, 1.4, 9); c.look_at(Vector3(0, .95, 0)); await shoot(v, "person"); if not is_inside_tree(): return
	lib.queue_free()
	v.queue_free(); pic_view = null
static func sign_(c: Color, kind: int) -> Image:
	var im := Image.create(220, 180, false, Image.FORMAT_RGBA8); var n := FastNoiseLite.new(); n.frequency = .03; n.seed = 4
	for y in 180: for x in 220:
		var p := Vector2(x - 110, y - 90); var a := 0.0; var w := c
		match kind:
			0: var r := (p * Vector2(1, 1.7)).length(); a = clampf(1 - absf(r - 84) / 6, 0, 1) + .22 * float(r < 84) + clampf(1 - absf(r - 50) / 4, 0, 1)
			1: var q := p.abs(); var e := maxf(q.x / 92, q.y / 66); a = (1.0 if e > .94 and e < 1.0 and fmod(absf(p.x + p.y) + 400, 26) < 16 else .16) if e < 1 else 0.0
			2: if absf(p.x) < 84 and absf(p.y) < 74: a = 1; w = Color(.2, .2, .21).lerp(Color.BLACK, .4 * float(int(y) % 18 < 3)); if absf(p.y + 12) < 6: w = c
			3: a = float(p.length() < 62 + n.get_noise_2d(p.x, p.y) * 60) + float((p - Vector2(72, 44)).length() < 11) + float((p + Vector2(76, 32)).length() < 8)
			4: var q := Vector2(p.x, p.y - 40); var wd := 52.0 * clampf((q.y + 120) / 120, 0, 1) * (1 - clampf(q.y / 50, 0, 1) * .6); var z := absf(q.x + n.get_noise_2d(q.x, q.y * 1.4) * 34); if z < wd and q.y > -120 and q.y < 46: a = 1; w = c.lerp(Color(1, .9, .4), clampf(1 - z / maxf(1, wd * .7), 0, 1))
		im.set_pixel(x, y, Color(w, clampf(a, 0, 1)))
	return im
## Every floor and wall finish on a real floor and a real wall. They are the same in every place, so once is enough.
func finishes() -> void:
	await get_tree().process_frame
	while tiling: await get_tree().process_frame
	var b := booth(); var v: SubViewport = b[0]; var c: Camera3D = b[1]
	for l in v.get_children(): if l is DirectionalLight3D: l.light_energy *= .42
	c.environment.ambient_light_energy = .3
	var s := ".".repeat(1600).to_ascii_buffer(); var f := " ".repeat(1600).to_ascii_buffer(); var w := " ".repeat(6400).to_ascii_buffer()
	for i in 1600: if i % 40 in [0, 39] or i / 40 in [0, 39]: s[i] = 32
	for i in Coat.FLOOR.size(): for y in 3: for x in 3: f[1 + (i % 12) * 3 + x + (1 + i / 12 * 3 + y) * 40] = 65 + i
	for i in Coat.WALL.size(): for x in 2: var a := 2 + (i % 12) * 3 + x + (17 + i / 12 * 5) * 40; s[a] = 35; for d in 4: w[a * 4 + d] = 65 + i
	var m := Made.blank(); m.theme = 0; m.tiles = s.get_string_from_ascii(); m.fl = f.get_string_from_ascii(); m.wl = w.get_string_from_ascii(); m.exit = null; m.rules.dark = true
	var L := Level.new(); L.plan = m; v.add_child(L); L.build(Level.THEMES[0], false, 3, g.fx.vp.get_texture()); await get_tree().process_frame
	for i in Coat.FLOOR.size():
		var o := Vector3(2.5 + (i % 12) * 3, 0, 2.5 + i / 12 * 3) * 2; c.size = 3.3; c.position = o + Vector3(1, 2.1, 1.6) * 12; c.look_at(o); await shoot(v, "cf_%d" % (i + 1)); if not is_inside_tree(): return
		var im: Image = pics["cf_%d" % (i + 1)].get_image(); im.resize(1, 1, Image.INTERPOLATE_LANCZOS); tints[i + 1] = Color(im.get_pixel(0, 0), 1)
	for i in Coat.WALL.size():
		var o := Vector3(3 + (i % 12) * 3, 0, 18 + i / 12 * 5) * 2 + Vector3(0, 1.2, 0); c.size = 3.0; c.position = o + Vector3(1.2, 1.0, 3.2) * 6; c.look_at(o); await shoot(v, "cw_%d" % (i + 1)); if not is_inside_tree(): return
	show_pic("cf_0", sign_(Color(.5, .42, .38), 1)); show_pic("cw_0", sign_(Color(.5, .42, .38), 1)); v.queue_free(); mini_of = ""
	for id: String in pics.keys(): if id.begins_with("room"): pics.erase(id)
	if k.tab == P.ROOMS_TAB: tray()
var tiling := false
## The ground looks different in every place, so its pictures are taken again whenever that changes.
func tiles_again() -> void:
	if tiling: return
	tiling = true; var th: int = k.m.theme; var b := booth(); var v: SubViewport = b[0]; var c: Camera3D = b[1]; var m := Made.blank(); m.theme = th; var s := ""; var spots := {}
	for y in 40: for x in 40: s += "." if x > 0 and y > 0 and x < 39 and y < 39 else " "
	var i := 0
	for q: Array in P.GROUND:
		var o := Vector2i(5 + (i % 4) * 9, 5 + (i / 4) * 9); spots[q[0]] = o; i += 1; if q[0] in [".", " "]: continue
		for u: Vector2i in ([Vector2i(), Vector2i(1, 0), Vector2i(-1, 0)] if q[0] == "C" else [Vector2i(), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)] if q[0] == "~" else [Vector2i()]): var a: int = o.x + u.x + (o.y + u.y) * 40; s = s.substr(0, a) + q[0] + s.substr(a + 1)
	m.tiles = s; m.exit = null; m.rules.dark = true; var L := Level.new(); L.plan = m; v.add_child(L); L.build(Level.THEMES[th], false, 3, g.fx.vp.get_texture()); await get_tree().process_frame
	for q: Array in P.GROUND:
		var o: Vector2 = (Vector2(spots[q[0]]) + (Vector2(1, 1) if q[0] == "~" else Vector2(.5, .5))) * 2; c.size = {".": 3.4, "~": 5.6, "C": 6.0}.get(q[0], 4.2); c.position = Vector3(o.x, 1.0 if q[0] not in [".", "~"] else 0.0, o.y) + Vector3(1, 1.25, 1.6) * 14; c.look_at(Vector3(o.x, 1.1 if q[0] not in [".", "~"] else 0.0, o.y))
		if q[0] == " ": show_pic(" ", sign_(Color(.5, .42, .38), 1))
		else: await shoot(v, q[0])
	v.queue_free(); tiling = false; if k.m.theme != th: tiles_again()
