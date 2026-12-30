class_name Ui extends CanvasLayer
const INK := Color(.045, .025, .022)
const BONE := Color(.93, .88, .81)
const BLOOD := Color(.78, .07, .05)
const DIM := Color(.66, .58, .53)
const GOLD := Color(.97, .77, .26)
var g: Node
var big := SystemFont.new()
var body := SystemFont.new()
var theme := Theme.new()
var hud := Control.new()
var title := Control.new()
var shop := Control.new()
var pause := Control.new()
var over := Control.new()
var opts := Control.new()
var modes := Control.new()
var files := Control.new()
var crewp := Control.new()
var loadp := Control.new()
var bindp := Control.new()
var hits := Hits.new()
var curtain: ColorRect
var post := ColorRect.new()
var l := {}
var bars := {}
var slots: Array[Label] = []
var icons := {}
var goods: Array = []
var map := Control.new()
var cross := Control.new()
var msg_t := 0.0
func setup(game: Node) -> void:
	g = game; hits.g = g; Sfx.hear = hits.hear; process_mode = PROCESS_MODE_ALWAYS; layer = 5
	big.font_names = PackedStringArray(["Impact", "Bahnschrift", "Arial Black"]); body.font_names = PackedStringArray(["Bahnschrift", "Segoe UI", "Arial"]); body.font_weight = 600; body.font_stretch = 85
	theme.default_font = body; theme.default_font_size = 20; theme.set_color("font_color", "Label", BONE)
	var fb := StyleBoxFlat.new(); fb.bg_color = Color(0, 0, 0, .75); fb.set_border_width_all(2); fb.border_color = Color(.3, .26, .24); fb.content_margin_left = 16; var ff := fb.duplicate(); ff.border_color = BONE
	theme.set_stylebox("normal", "LineEdit", fb); theme.set_stylebox("focus", "LineEdit", ff); theme.set_color("font_color", "LineEdit", BONE)
	var pl := CanvasLayer.new(); pl.layer = 2; add_child(pl); post.set_anchors_preset(15); post.mouse_filter = 2; post.material = ShaderMaterial.new(); post.material.shader = load("res://shaders/post.gdshader"); pl.add_child(post)
	for c: Control in [hud, title, shop, pause, over, opts, modes, files, crewp, loadp, bindp]: c.set_anchors_preset(15); c.theme = theme; add_child(c)
	hud.mouse_filter = 2
	# HUD
	label("hp", hud, "100", 60, 2, Vector2(28, -112), big); label("hpt", hud, "health", 19, 2, Vector2(150, -72)).modulate = DIM; label("nades", hud, "", 20, 2, Vector2(28, -148))
	bar("hp", Vector2(28, -44), BLOOD); var tick := ColorRect.new(); tick.color = Color(BONE, .75); tick.position = Vector2(300 * Player.MEND - 1, 0); tick.size = Vector2(2, 11); tick.mouse_filter = 2; bars.hp[2].add_child(tick); bar("ar", Vector2(28, -28), Color(.5, .68, .78))
	label("goal", hud, "", 21, 0, Vector2(28, 58)); label("sector", hud, "", 30, 0, Vector2(28, 20), big); label("cash", hud, "", 30, 0, Vector2(28, 88), big).modulate = GOLD
	label("ammo", hud, "", 60, 3, Vector2(-428, -112), big).horizontal_alignment = 2; l.ammo.size.x = 400; label("gun", hud, "", 21, 3, Vector2(-428, -140)).horizontal_alignment = 2; l.gun.size.x = 400
	for i in 4:
		var s := Label.new(); s.text = str(i + 1); s.horizontal_alignment = 1; s.set_anchors_preset(3); s.position = Vector2(-28 - (4 - i) * 31, -36); s.size = Vector2(27, 26); s.add_theme_font_size_override("font_size", 17); hud.add_child(s); slots.append(s)
	kit.set_anchors_preset(2); kit.position = Vector2(352, -112); kit.mouse_filter = 2; kit.draw.connect(draw_kit); hud.add_child(kit)
	label("msg", hud, "", 74, 5, Vector2(-700, 150), big).horizontal_alignment = 1; l.msg.size.x = 1400; l.msg.autowrap_mode = TextServer.AUTOWRAP_WORD
	label("combo", hud, "", 38, 5, Vector2(-300, 80), big).horizontal_alignment = 1; l.combo.size.x = 600; l.combo.modulate = Color(1, .32, .2)
	label("boss", hud, "The Matriarch", 28, 5, Vector2(-300, 18), big).horizontal_alignment = 1; l.boss.size.x = 600
	label("card", hud, "", 104, 8, Vector2(-900, -190), big).horizontal_alignment = 1; l.card.size.x = 1800; label("cardn", hud, "", 26, 8, Vector2(-900, -66)).horizontal_alignment = 1; l.cardn.size.x = 1800; l.cardn.modulate = GOLD; l.card.modulate.a = 0; l.cardn.modulate.a = 0
	bar("boss", Vector2(-300, 54), BLOOD, 5, 600, 14)
	map.set_anchors_preset(1); map.position = Vector2(-150, 125); map.rotation = PI / 4; map.draw.connect(draw_map); hud.add_child(map)
	cross.draw.connect(func() -> void:
		for a in 4: var u := Vector2.RIGHT.rotated(a * PI / 2); var k: float = 7 + g.player.kick * 7; cross.draw_line(u * k, u * (k + 9), Color(0, 0, 0, .6), 5); cross.draw_line(u * k, u * (k + 9), Color.WHITE, 2.4)
		cross.draw_circle(Vector2(), 2, Color(1, .2, .12)); hits.cross(cross))
	add_child(cross); cross.visible = false
	make_title(); make_boxes(); make_shop(); make_opts(); make_files(); make_crew(); make_kit(); make_binds(); g.get_viewport().size_changed.connect(enlarge)
	curtain = Slab.pane(CURTAIN, true); curtain.visible = false; add_child(curtain); marks.set_anchors_preset(15); marks.mouse_filter = 2; marks.draw.connect(draw_marks); hud.add_child(marks); device()
const CURTAIN := "shader_type canvas_item;" + Slab.LIB + "
uniform vec2 size = vec2(1600.0, 900.0); uniform float t = 0.0;
void fragment() { vec2 p = UV * size; float run = 0.45 * n1(p.x * 0.017) + 0.25 * n1(p.x * 0.06 + 9.0); float front = (t * t * 1.9 - 0.06) - run * t * 0.9; float y = UV.y; float a = smoothstep(front - 0.004, front + 0.004, y); float rim = smoothstep(0.05, 0.0, y - front) * a; vec3 c = mix(gore(bloodd), gore(bloodc), 0.35 + 0.6 * fbm(p * vec2(0.012, 0.004))); COLOR = vec4(c + rim * 0.2, a); }"
var curt := 9.0
## A sheet of blood runs down the screen and uncovers whatever is behind it.
func wipe() -> void: curt = 0.0; curtain.visible = true; curtain.material.set_shader_parameter("t", 0.0); Sfx.play("it_ui_open", -6)
func slab(p: Node, t: String, f: Callable, size := 28, h := 58.0, w := 0.0) -> Slab:
	var b := Slab.new(t, size, h); if w > 0: b.custom_minimum_size.x = w
	b.cap.add_theme_font_override("font", big); b.val.add_theme_font_override("font", big); b.val.modulate = GOLD; if f.is_valid(): b.pressed.connect(f)
	p.add_child(b); return b
func box(p: Node, sep := 8) -> VBoxContainer: var v := VBoxContainer.new(); v.add_theme_constant_override("separation", sep); p.add_child(v); return v
## Rows slide in one after the other whenever a menu opens.
func arrive(c: Control, from := -46.0) -> void:
	if not c.is_inside_tree(): return
	var x: float = c.get_meta("x", c.position.x); c.set_meta("x", x); var t := c.create_tween().set_parallel().set_ignore_time_scale(true); c.position.x = x + from; t.tween_property(c, "position:x", x, .4).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT); var i := 0
	for q in c.get_children(): if q is Control: q.modulate.a = 0; t.tween_property(q, "modulate:a", 1.0, .22).set_delay(i * .045); i += 1
func make_title() -> void:
	var shade := TextureRect.new(); var gr := GradientTexture2D.new(); gr.gradient = Gradient.new(); gr.gradient.set_color(0, Color(INK, .97)); gr.gradient.set_color(1, Color(INK, 0)); gr.fill_to = Vector2(.6, 0); shade.texture = gr; shade.set_anchors_preset(15); shade.stretch_mode = TextureRect.STRETCH_SCALE; shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; shade.mouse_filter = 2; title.add_child(shade)
	var ink := Slab.skin(Slab.LOGO)
	for q in [["CARRION", 26], ["SHIFT", 158]]: var a := label("logo" + q[0], title, q[0], 164, 0, Vector2(74, q[1] - 14), big); a.material = ink
	var dr := Slab.pane(Slab.DRIPS); dr.position = Vector2(82, 322); dr.size = Vector2(490, 74); title.add_child(dr); title.move_child(dr, 1)
	var tx := label("intro", title, "Sublevel nine stopped answering. You have one pistol, a bad contract,\nand several thousand things between you and the lift.", 21, 0, Vector2(82, 378)); tx.modulate = Color(BONE, .9)
	var v := box(title, 9); v.position = Vector2(80, 448); v.custom_minimum_size.x = 440; l.menu = v
	for b in [["cont", "Continue", func() -> void: wipe(); g.resume()], ["new", "New game", func() -> void: open_sub(modes)], ["load", "Load", func() -> void: want = "load"; open_sub(files)], ["opt", "Options", func() -> void: open_opts()], ["show", "Next monster", func() -> void: g.next_exhibit()], ["quit", "Quit", func() -> void: g.bye()]]: l[b[0]] = slab(v, b[1], b[2], 30, 60)
	l.cont.val.add_theme_font_size_override("font_size", 17)
	label("keys", title, "", 18, 3, Vector2(-840, -46)).horizontal_alignment = 2; l.keys.size.x = 800; l.keys.modulate = DIM
	label("beast", title, "", 34, 3, Vector2(-840, -92), big).horizontal_alignment = 2; l.beast.size.x = 800
## Bigger words: the picture over the game grows, and every plate as far as it still fits.
var plates: Array[Control] = []
var big_by := 1.0
func enlarge() -> void:
	big_by = [1.0, 1.15, 1.3][clampi(int(g.opt.text), 0, 2)]; var V := get_viewport().get_visible_rect().size
	hud.scale = Vector2.ONE * big_by; hud.offset_right = V.x / big_by - V.x; hud.offset_bottom = V.y / big_by - V.y
	var w := minf(1400, V.x / big_by - 40); l.msg.offset_left = -w / 2; l.msg.offset_right = w / 2
	for r: Control in plates: r.scale = Vector2.ONE * clampf(minf(V.x / r.size.x, V.y / r.size.y) * .985, 1.0, big_by)
func recolour() -> void: map.queue_redraw(); marks.queue_redraw()
## What to press for it, on whatever he is holding.
func key(a: String) -> String: return Binds.say(a, g.pad)
## The same riveted plate carries the pause, the end and the options.
func plate(c: Control, w: float, h: float, solid := .94) -> Control:
	dim(c, .55); var r := Slab.pane(Slab.PLATE); r.material.set_shader_parameter("solid", solid); r.set_anchors_preset(8); r.position = Vector2(-w, -h) / 2; r.size = Vector2(w, h); r.pivot_offset = r.size / 2; plates.append(r); c.add_child(r); return r
func make_boxes() -> void:
	var q := box(plate(pause, 560, 540), 10); q.position = Vector2(60, 56); q.custom_minimum_size.x = 440; pause.set_meta("box", q)
	head(q, "Paused"); l.res = slab(q, "Resume", func() -> void: g.set_pause(false)); l.psave = slab(q, "Save game", func() -> void: want = "save"; open_sub(files)); slab(q, "Options", func() -> void: open_opts()); l.pquit = slab(q, "Quit to title", func() -> void: wipe(); g.to_title())
	var o := box(plate(over, 680, 520), 10); o.position = Vector2(60, 56); o.custom_minimum_size.x = 560; over.set_meta("box", o)
	l.endt = head(o, ""); l.endt.material = Slab.skin(Slab.LOGO); l.endp = Label.new(); l.endp.add_theme_font_size_override("font_size", 26); l.endp.custom_minimum_size.y = 118; o.add_child(l.endp); l.again = slab(o, "Try again", func() -> void: wipe(); g.retry()); l.equit = slab(o, "Quit to title", func() -> void: wipe(); g.to_title())
## ---------- choosing a game, and save slots ----------
var want := "load" # what a click on a slot does: load, save or new
var chosen := ""
var sure := -1
var parent: Control
var slot_rows: Array[Slab] = []
func make_files() -> void:
	var m := box(plate(modes, 820, 680, .97), 9); m.position = Vector2(60, 44); m.custom_minimum_size.x = 700; modes.set_meta("box", m); head(m, "New game")
	for q: Dictionary in g.MODES: var b := slab(m, q.name, func() -> void: chosen = q.id; want = "new"; open_sub(files), 30, 64); b.focus_entered.connect(func() -> void: l.modet.text = q.text); b.mouse_entered.connect(func() -> void: l.modet.text = q.text)
	l.modet = Label.new(); l.modet.custom_minimum_size = Vector2(700, 92); l.modet.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.modet.add_theme_font_size_override("font_size", 22); l.modet.modulate = Color(BONE, .85); m.add_child(l.modet); l.modeb = slab(m, "Back", func() -> void: shut(), 26, 52); l.modeb.tone = "ui_back"
	var f := box(plate(files, 980, 680, .97), 9); f.position = Vector2(60, 44); f.custom_minimum_size.x = 860; files.set_meta("box", f); l.filet = head(f, "Load")
	for i in g.SLOTS: var b := slab(f, "", func() -> void: use_slot(i), 27, 64); b.val.add_theme_font_size_override("font_size", 21); b.focus_exited.connect(func() -> void: if sure == i: sure = -1; list_slots()); slot_rows.append(b)
	l.filen = Label.new(); l.filen.custom_minimum_size = Vector2(860, 92); l.filen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.filen.add_theme_font_size_override("font_size", 22); l.filen.modulate = Color(BONE, .85); f.add_child(l.filen); l.fileb = slab(f, "Back", func() -> void: shut(), 26, 52); l.fileb.tone = "ui_back"
## ---------- the loadout ----------
var to_slot := 0
var ktab := 0
var ktabs: Array[Slab] = [] # one per slot, with the slot's name above the piece in it
var kgrid := GridContainer.new()
var kcards: Array = [] # [slab, id, name, note, icon, dot]
var klook := "" # the piece being looked at
var kbar := Control.new()
var kshow := TextureRect.new()
func make_kit() -> void:
	var r := plate(loadp, 1460, 830, .97); loadp.set_meta("box", r); head(r, "Loadout").position = Vector2(62, 26); label("kitn", r, "", 30, 0, Vector2(998, 52), big).modulate = GOLD; l.kitn.size.x = 400; l.kitn.horizontal_alignment = 2
	var tr := HBoxContainer.new(); tr.position = Vector2(62, 128); tr.size = Vector2(1336, 76); tr.add_theme_constant_override("separation", 6); r.add_child(tr)
	for i in Deeds.SLOTS.size():
		var b := slab(tr, "", func() -> void: turn_kit(i - ktab), 25, 76); b.focus_mode = Control.FOCUS_NONE; b.size_flags_horizontal = 3; b.inset = 20; b.cap.offset_top = 24; b.tone = "ui_tab"; ktabs.append(b)
		var a := Label.new(); a.text = Deeds.SLOTS[i][1]; a.position = Vector2(21, 8); a.add_theme_font_size_override("font_size", 18); a.modulate = Color(BONE, .7); a.mouse_filter = 2; b.add_child(a)
	kgrid.columns = 4; kgrid.position = Vector2(62, 222); kgrid.add_theme_constant_override("h_separation", 8); kgrid.add_theme_constant_override("v_separation", 8); r.add_child(kgrid)
	kshow.texture = view.get_texture(); kshow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; kshow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; kshow.position = Vector2(924, 216); kshow.size = Vector2(474, 276); kshow.mouse_filter = 2; r.add_child(kshow)
	label("kitp", r, "", 40, 0, Vector2(934, 498), big); label("kitt", r, "", 21, 0, Vector2(935, 556)); l.kitt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.kitt.size = Vector2(462, 90); l.kitt.modulate = Color(BONE, .88)
	kbar.position = Vector2(935, 668); kbar.mouse_filter = 2; r.add_child(kbar); kbar.draw.connect(draw_kbar)
	l.kitb = slab(r, "Back", func() -> void: close_kit(), 26, 56, 220); l.kitb.position = Vector2(62, 744); l.kitb.size = Vector2(220, 56); l.kitb.tone = "ui_back"; label("kitk", r, "", 19, 0, Vector2(306, 760)).modulate = DIM
	l.kithard = slab(r, "Difficulty", func() -> void: g.set_opt("hard", tough(1) if g.opt.hard < 1.99 else .25), 23, 62, 290); l.kithard.position = Vector2(796, 738); l.kithard.size = Vector2(290, 62); l.kithard.inset = 20; l.kithard.step = func(x: int) -> void: g.set_opt("hard", tough(x))
	sets.append(func() -> void: l.kithard.val.text = "‹ %d%% ›" % roundi(g.opt.hard * 100))
	l.kitgo = slab(r, "Start", func() -> void: start_run(), 34, 62, 300); l.kitgo.position = Vector2(1098, 738); l.kitgo.size = Vector2(300, 62)
func kit_keys() -> String: return "LB / RB  slot     A  take it     Start  go     B  back" if g.pad else "Q / E  slot     click to take it     Esc  back"
func piece(id: String) -> String: return Arms.find(id).name if id != "" else "Nothing"
func open_kit() -> void:
	files.visible = false; loadp.visible = true; ktab = 0; shown = "?"; view.render_target_update_mode = SubViewport.UPDATE_ALWAYS; Sfx.play("it_ui_open", -9); arrive(loadp.get_meta("box")); fill_kit(); device(); sync()
func close_kit() -> void: leave_kit(); files.visible = true; list_slots(); slot_rows[to_slot].grab_focus(); Sfx.play("it_ui_back", -8)
func leave_kit() -> void: loadp.visible = false; shown = "?"; view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
func start_run() -> void: leave_kit(); g.write_opt(); g.slot = to_slot; wipe(); g.begin(chosen)
func turn_kit(s: int) -> void: ktab = posmod(ktab + s, ktabs.size()); Sfx.play("it_ui_tab", -8); fill_kit()
func fill_kit() -> void:
	for c in kgrid.get_children(): kgrid.remove_child(c); c.queue_free()
	kcards.clear(); var ids: Array = g.deeds.pieces(Deeds.SLOTS[ktab][0]); var many := ids.size() > 16; kgrid.columns = 5 if many else 4 if ids.size() > 6 else 2; var w := 160.0 if many else 202.0 if ids.size() > 6 else 412.0; var h := 118.0 if ids.size() > 6 else 160.0
	for id: String in ids:
		var b := slab(kgrid, "", func() -> void: take(id), 22, h, w); b.tone = "ui_tick"; b.quiet = true; b.focus_entered.connect(func() -> void: look(id)); var q := [b, id]
		var t := TextureRect.new(); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.mouse_filter = 2; t.position = Vector2(14, 6); t.size = Vector2(w - 28, h - 46); b.add_child(t)
		for k in 2: var a := Label.new(); a.set_anchors_preset(15); a.offset_left = 10 if many else 16; a.offset_right = -a.offset_left; a.offset_bottom = -8; a.offset_top = 6; a.vertical_alignment = 0 if many and k == 1 else 2; a.horizontal_alignment = [0, 2][k]; a.add_theme_font_size_override("font_size", [16 if many else 22, 16 if many else 18][k]); a.modulate = [BONE, GOLD][k]; a.mouse_filter = 2; b.add_child(a); q.append(a)
		q[2].add_theme_font_override("font", big); q.append(t); kcards.append(q)
	list_kit(); focus_kit()
func focus_kit() -> void:
	for q: Array in kcards: if q[1] == g.deeds.kit[Deeds.SLOTS[ktab][0]]: q[0].grab_focus(); look(q[1])
func list_kit() -> void:
	var d: Deeds = g.deeds; l.kitn.text = "%d of %d unlocked" % [d.count(), Deeds.LIST.size()]; l.kitk.text = kit_keys()
	for i in ktabs.size(): ktabs[i].cap.text = piece(d.kit[Deeds.SLOTS[i][0]]); ktabs[i].bg.material.set_shader_parameter("on", 1.0 if i == ktab else 0.0); ktabs[i].cap.modulate = Color.WHITE if i == ktab else DIM
	for q: Array in kcards:
		var id: String = q[1]; var free_: bool = d.open(id); var mine: bool = d.kit[Deeds.SLOTS[ktab][0]] == id; q[2].text = piece(id); q[2].modulate = BONE if free_ else DIM
		q[3].text = "Taken" if mine else "New" if d.fresh_.has(id) else "" if free_ else "%d / %d" % [int(d.n.get(id, 0)), Deeds.LIST[id][1]] if Deeds.LIST[id][1] > 1 else "Locked"; q[3].modulate = GOLD if free_ else DIM
		q[0].bg.material.set_shader_parameter("lock", 0.0 if free_ else 1.0); q[0].bg.material.set_shader_parameter("on", 1.0 if mine else 0.0); q[4].texture = icons.get(id); q[4].modulate = Color.WHITE if free_ else Color(.02, .02, .02, .9)
func look(id: String) -> void:
	klook = id; present(id); var d: Deeds = g.deeds; var free_: bool = d.open(id); l.kitp.text = piece(id); kshow.modulate = Color.WHITE if free_ else Color(.03, .025, .025)
	l.kitt.text = "How to unlock: " + Deeds.LIST[id][0] if not free_ else Arms.find(id).blurb if id != "" else {main = "Just the sidearm. You will find more on the way.", relic = "No artifact. Osk and the armoury sell them.", wear = "Bare arms. Faster to wash."}[Deeds.SLOTS[ktab][0]]
	if d.fresh_.erase(id): d.save(); list_kit()
	kbar.queue_redraw()
func draw_kbar() -> void:
	var d: Deeds = g.deeds
	if d.open(klook) or Deeds.LIST[klook][1] <= 1: return
	var e: Array = Deeds.LIST[klook]; var v: float = d.n.get(klook, 0.0); kbar.draw_rect(Rect2(0, 0, 462, 12), Color(0, 0, 0, .7)); kbar.draw_rect(Rect2(0, 0, 462 * minf(1, v / e[1]), 12), GOLD); kbar.draw_string(body, Vector2(0, 38), "%d of %d  %s" % [int(v), e[1], e[2]], 0, -1, 19, DIM)
func take(id: String) -> void:
	if g.deeds.choose(Deeds.SLOTS[ktab][0], id): Sfx.play("it_ui_ok", -7); list_kit()
	else: Sfx.play("nope", -10)
## Slides in while you play when a feat unlocks something.
var toast: Control
var toast_t := 0.0
func run_toast(d: float) -> void:
	if toast == null:
		toast = Slab.pane(Slab.PLATE); toast.size = Vector2(430, 104); toast.material.set_shader_parameter("drip", .25); toast.material.set_shader_parameter("size", toast.size); hud.add_child(toast); toast.position = Vector2(-460, 150); var t := TextureRect.new(); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.position = Vector2(18, 18); t.size = Vector2(120, 68); t.mouse_filter = 2; toast.add_child(t); l.toasti = t
		label("toastn", toast, "", 32, 0, Vector2(152, 20), big); label("toastt", toast, "Unlocked for your loadout", 18, 0, Vector2(153, 62)).modulate = GOLD
	if not hud.visible or g.state != "play": return
	if toast_t <= 0 and not g.deeds.news.is_empty(): var id: String = g.deeds.news.pop_front(); toast_t = 4.2; l.toastn.text = piece(id); l.toasti.texture = icons.get(id); Sfx.play("upgrade", -6)
	toast_t = maxf(0, toast_t - d); toast.position.x = lerpf(toast.position.x, 24.0 if toast_t > .4 else -460.0, 1 - exp(-d * 10))
## ---------- the crew ----------
var crew_rows: Array = [] # [upgrade slab, order slab, name, note, pips]
var cview := SubViewport.new()
var cbody := MultiMeshInstance3D.new()
var cgun: Node3D
var cwho := -1
var ckit: Node3D
var ckits := {}
func make_crew() -> void:
	var r := plate(crewp, 1420, 800, .97); head(r, "The crew").position = Vector2(62, 30); label("crewc", r, "", 46, 0, Vector2(1000, 44), big).modulate = GOLD; l.crewc.size.x = 356; l.crewc.horizontal_alignment = 2
	var v := box(r, 9); v.position = Vector2(62, 140); v.custom_minimum_size.x = 920; crewp.set_meta("box", v)
	for i in Camp.CREW.size():
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); v.add_child(h)
		var b := slab(h, "", func() -> void: teach(i), 26, 92, 640); b.tone = "ui_tick"; var o := slab(h, "", func() -> void: g.camp.command(g.camp.crew[i], (g.camp.crew[i].order + 1) % 3); list_crew(), 21, 92, 272); o.inset = 18
		var q := []
		for k in 2: var a := Label.new(); a.position = [Vector2(26, 9), Vector2(28, 51)][k]; a.add_theme_font_size_override("font_size", [30, 20][k]); a.modulate = [BONE, Color(BONE, .78)][k]; a.mouse_filter = 2; b.add_child(a); q.append(a)
		b.val.offset_bottom = -38; q[0].add_theme_font_override("font", big)
		var pips := Control.new(); pips.mouse_filter = 2; pips.position = Vector2(180, 21); b.add_child(pips); pips.draw.connect(func() -> void: for k in 3: pips.draw_colored_polygon(PackedVector2Array([Vector2(k * 26 + 5, 0), Vector2(k * 26 + 24, 0), Vector2(k * 26 + 19, 16), Vector2(k * 26, 16)]), GOLD if g.camp.on and k < g.camp.crew[i].lvl else Color(0, 0, 0, .6)))
		for e: Slab in [b, o]: e.focus_entered.connect(func() -> void: portrait(i)); e.mouse_entered.connect(func() -> void: portrait(i))
		crew_rows.append([b, o, q[0], q[1], pips])
	var w := HBoxContainer.new(); w.add_theme_constant_override("separation", 8); v.add_child(w)
	for i in 3: var b := slab(w, "All: " + ["generator", "follow me", "hold here"][i], func() -> void: command_all(i), 21, 52, 301); b.inset = 18
	l.crewb = slab(r, "Back", func() -> void: close_crew(), 26, 52, 240); l.crewb.position = Vector2(62, 718); l.crewb.size = Vector2(240, 52); l.crewb.tone = "ui_back"; label("crewk", r, "", 19, 0, Vector2(330, 732)).modulate = DIM
	var sc := SubViewportContainer.new(); sc.stretch = true; sc.position = Vector2(1000, 130); sc.size = Vector2(370, 480); sc.mouse_filter = 2; r.add_child(sc); sc.add_child(cview)
	cview.own_world_3d = true; cview.transparent_bg = true; cview.msaa_3d = Viewport.MSAA_4X; cview.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE; var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 2.25; cview.add_child(cam); cam.position = Vector3(0, 1.5, 4); cam.look_at_from_position(cam.position, Vector3(0, .97, 0)); cam.environment = vcam.environment
	for q in [[Vector3(-.7, .6, 0), Color(1, .93, .85), 1.6], [Vector3(-.2, -2.4, 0), Color(1, .2, .12), 2.2]]: var s := DirectionalLight3D.new(); s.rotation = q[0]; s.light_color = q[1]; s.light_energy = q[2]; cview.add_child(s)
	cview.add_child(cbody); label("crewt", r, "", 21, 0, Vector2(1000, 618)); l.crewt.size = Vector2(370, 120); l.crewt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.crewt.horizontal_alignment = 1; l.crewt.modulate = Color(BONE, .85)
func command_all(i: int) -> void:
	for q: Dictionary in g.camp.crew: g.camp.command(q, i)
	list_crew()
func portrait(i: int) -> void:
	var q: Dictionary = g.camp.crew[i]; l.crewt.text = "“%s”" % q.w.lines[q.lvl % q.w.lines.size()]; cwho = i
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = q.kind.hi.mm.mesh; mm.instance_count = 1; mm.set_instance_transform(0, Transform3D()); mm.set_instance_color(0, Color(0, 0, 0, 1)); mm.set_instance_custom_data(0, Color(0, 0, 0, 0)); cbody.multimesh = mm; cbody.material_override = q.kind.mat
	if cgun: cgun.queue_free(); cgun = null
	if not ckits.has(q.w.kind): ckits[q.w.kind] = Folk.wear(q.w.kind); cbody.add_child(ckits[q.w.kind])
	ckit = ckits[q.w.kind]; for h: Node3D in ckits.values(): h.visible = h == ckit
	if q.gun: cgun = q.gun.duplicate(); cgun.visible = true; cgun.transform = Transform3D(Basis.from_scale(q.gun.get_meta("s")), Vector3(-.125, 1.22, .2)); cbody.add_child(cgun)
func list_crew() -> void:
	l.crewc.text = "$%d" % g.player.cash; l.crewk.text = "A  buy or change order     B  back" if g.pad else "Click a name to train, or an order to change it"
	for i in crew_rows.size():
		var e: Array = crew_rows[i]; var q: Dictionary = g.camp.crew[i]; var u: Array = g.camp.next_up(q); e[2].text = q.w.name; e[4].queue_redraw(); e[1].cap.text = g.camp.ORDERS[q.order]
		e[3].text = "Fully trained" if u.is_empty() else "%s. %s" % [u[1], u[2]]; e[0].val.text = "" if u.is_empty() else "$%d" % u[3]; e[0].val.modulate.a = 1.0 if u.is_empty() or g.player.cash >= u[3] else .45
func teach(i: int) -> void:
	if g.camp.train(g.camp.crew[i]): list_crew(); portrait(i)
func open_crew() -> void: g.camp.building = false; g.state = "crew"; show_only(crewp); list_crew(); portrait(0); Sfx.play("it_ui_open", -9); arrive(crewp.get_meta("box")); device(); crew_rows[0][0].grab_focus()
func close_crew() -> void: g.state = "play"; show_only(hud); g.camp.held = true; g.keep_run(); Sfx.play("it_ui_back", -8)
func list_slots() -> void:
	l.filet.text = {load = "Load", save = "Save", new = "Pick a slot"}[want]; l.filen.text = {load = "Loading puts you at the start of that sector, wave or floor.", save = "Keeps your guns, cash and upgrades as they are now. Loading starts this sector, wave or floor over.", new = "The game saves itself here as you go."}[want]
	for i in slot_rows.size():
		var r: Dictionary = g.runs[i]; var b := slot_rows[i]; b.cap.text = "%d   %s" % [i + 1, g.describe(r) if not r.is_empty() else "Empty"]; b.val.text = "Overwrite?" if sure == i else "" if r.is_empty() else "$%d    %s" % [r.get("cash", 0), r.get("when", "earlier version")]; b.cap.modulate.a = .5 if r.is_empty() and want == "load" else 1.0
func use_slot(i: int) -> void:
	var full: bool = not g.runs[i].is_empty()
	if want == "load":
		if not full: Sfx.play("nope", -10); return
		g.slot = i; g.saved = g.runs[i]; wipe(); g.resume(); return
	if full and sure != i and not (want == "save" and i == g.slot): sure = i; list_slots(); Sfx.play("it_ui_tick", -6); return
	sure = -1
	if want == "new": to_slot = i; open_kit(); return
	g.slot = i
	if want == "save": g.keep_run(); list_slots(); Sfx.play("it_ui_ok", -5); l.filen.text = "Saved in slot %d." % (i + 1)
func open_sub(c: Control) -> void:
	if c == files and modes.visible: modes.visible = false
	else: parent = title if title.visible else pause; parent.visible = false
	c.visible = true; sure = -1; list_slots(); Sfx.play("it_ui_open", -9); arrive(c.get_meta("box")); device()
	if c == modes: c.get_meta("box").get_child(1).grab_focus()
	else: slot_rows[g.slot].grab_focus()
func shut() -> void:
	Sfx.play("it_ui_back", -8)
	if files.visible and want == "new": files.visible = false; modes.visible = true; modes.get_meta("box").get_child(1).grab_focus(); return
	files.visible = false; modes.visible = false; parent.visible = true; (l.new if parent == title else l.psave).grab_focus()
func make_shop() -> void:
	shop.add_child(Slab.pane(Slab.ROOM, true))
	label("shopt", shop, "Armoury", 78, 0, Vector2(62, 14), big).material = Slab.skin(Slab.LOGO); label("shopc", shop, "", 54, 1, Vector2(-462, 30), big).horizontal_alignment = 2; l.shopc.size.x = 400; l.shopc.modulate = GOLD
	var tr := HBoxContainer.new(); tr.set_anchors_preset(10); tr.offset_left = 60; tr.offset_right = -60; tr.offset_top = 118; tr.offset_bottom = 170; tr.add_theme_constant_override("separation", 5); shop.add_child(tr)
	for i in Arms.GROUPS.size() + 2:
		var b := slab(tr, (Arms.GROUPS + ["Supplies", "Body"])[i], func() -> void: turn(i - tab), 23, 52); b.focus_mode = Control.FOCUS_NONE; b.size_flags_horizontal = 3; b.inset = 0; b.cap.horizontal_alignment = 1; b.tone = "ui_tab"; tabs.append(b)
	var sc := SubViewportContainer.new(); sc.stretch = true; sc.anchor_right = .54; sc.anchor_bottom = 1; sc.offset_left = 60; sc.offset_top = 182; sc.offset_right = -20; sc.offset_bottom = -272; sc.mouse_filter = 2; shop.add_child(sc); sc.add_child(view); studio()
	label("pname", shop, "", 54, 2, Vector2(62, -270), big); label("ptext", shop, "", 22, 2, Vector2(64, -200)); l.ptext.modulate = Color(BONE, .85); l.ptext.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.ptext.size = Vector2(720, 60)
	facts.set_anchors_preset(2); facts.position = Vector2(64, -134); facts.mouse_filter = 2; facts.draw.connect(draw_facts); shop.add_child(facts)
	rows.anchor_left = .54; rows.anchor_right = 1; rows.offset_left = 10; rows.offset_right = -60; rows.offset_top = 190; rows.add_theme_constant_override("separation", 8); shop.add_child(rows)
	l.next = slab(shop, "Descend", func() -> void: wipe(); g.leave_shop(), 34, 62, 340); l.next.set_anchors_preset(3); l.next.position = Vector2(-400, -84); l.next.size = Vector2(340, 62)
	label("shopk", shop, "", 19, 3, Vector2(-1130, -66)).horizontal_alignment = 2; l.shopk.size.x = 700; l.shopk.modulate = DIM
var facts := Control.new()
var bars_now := [0.0, 0.0, 0.0]
## How a gun compares: weight of a hit, how fast it cycles, how much it carries.
func measure(w: Dictionary) -> Array:
	if w.is_empty() or w.group > 3: return []
	return [clampf(log(1 + float(w.get("dmg", 1))) / log(420.0), .05, 1), clampf(1 - log(1 + float(w.get("rate", .1)) * 9) / log(30.0), .05, 1), 1.0 if int(w.ammo) < 0 else clampf(log(1 + float(w.ammo)) / log(420.0), .05, 1)]
func draw_facts() -> void:
	var m := measure(Arms.find(shown)); if m.is_empty(): return
	for i in 3:
		var y := i * 36.0; facts.draw_string(body, Vector2(0, y + 17), ["Hit", "Fire rate", "Ammo"][i], 0, -1, 20, DIM)
		for k in 24: var on: bool = k < bars_now[i] * 24; facts.draw_colored_polygon(PackedVector2Array([Vector2(110 + k * 21, y + 18), Vector2(116 + k * 21, y + 1), Vector2(131 + k * 21, y + 1), Vector2(125 + k * 21, y + 18)]), BONE.lerp(GOLD, .3) if on else Color(0, 0, 0, .55))
## ---------- options ----------
const LEAVES := ["Blood", "Picture", "Sound", "Controls", "Difficulty", "Comfort"]
var leaf := 0
var leaves: Array[Control] = []
var leaf_tabs: Array[Slab] = []
var sets: Array[Callable] = []
var back_to: Control
var preview: ColorRect
var ink_in := LineEdit.new()
func make_opts() -> void:
	var r := plate(opts, 1300, 790, .97); head(r, "Options").position = Vector2(62, 34)
	var tr := HBoxContainer.new(); tr.position = Vector2(420, 58); tr.size = Vector2(820, 52); tr.add_theme_constant_override("separation", 6); r.add_child(tr)
	for i in LEAVES.size(): var b := slab(tr, LEAVES[i], func() -> void: page(i - leaf), 24, 52); b.focus_mode = Control.FOCUS_NONE; b.size_flags_horizontal = 3; b.inset = 0; b.cap.horizontal_alignment = 1; b.tone = "ui_tab"; leaf_tabs.append(b)
	for i in LEAVES.size(): var v := box(r, 9); v.position = Vector2(62, 150); v.custom_minimum_size.x = 660 if i == 0 else 760; leaves.append(v)
	var a := leaves[0]; pick(a, "Gore", "gore", ["Low", "Medium", "High"]); var t := Label.new(); t.text = "Blood colour"; t.modulate = DIM; a.add_child(t)
	var gr := GridContainer.new(); gr.columns = 5; gr.add_theme_constant_override("h_separation", 6); gr.add_theme_constant_override("v_separation", 6); a.add_child(gr)
	for q: Array in Fx.INKS:
		var b := slab(gr, q[1], func() -> void: g.set_opt("blood", q[0]), 19, 58, 127); b.inset = 42; var c := ColorRect.new(); c.position = Vector2(12, 17); c.size = Vector2(24, 24); c.color = q[2]; c.mouse_filter = 2; b.add_child(c)
		if q[0] == "rain": var gt := GradientTexture2D.new(); gt.gradient = Gradient.new(); gt.gradient.offsets = PackedFloat32Array([0, .25, .5, .75, 1]); gt.gradient.colors = PackedColorArray([Color.RED, Color.YELLOW, Color.GREEN, Color.BLUE, Color.MAGENTA]); var tr2 := TextureRect.new(); tr2.texture = gt; tr2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; tr2.set_anchors_preset(15); tr2.mouse_filter = 2; c.add_child(tr2)
		sets.append(func() -> void: b.bg.material.set_shader_parameter("on", 1.0 if g.opt.blood == q[0] else 0.0))
	for k in 3:
		var b := slab(a, ["Red", "Green", "Blue"][k], Callable(), 24, 50); b.slide = true
		b.step = func(x: Variant) -> void: var c: Color = g.ink(); c[k] = x if x is float else clampf(c[k] + x * 5 / 255.0, 0, 1); g.opt.ink = c; g.set_opt("blood", "custom")
		sets.append(func() -> void: b.level = g.ink()[k]; b.val.text = str(roundi(g.ink()[k] * 255)))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); a.add_child(h); var hl := Label.new(); hl.text = "Or type it"; hl.modulate = DIM; h.add_child(hl); ink_in.custom_minimum_size = Vector2(220, 46); ink_in.placeholder_text = "0,0,0"; ink_in.text_submitted.connect(ink_text); h.add_child(ink_in)
	sets.append(func() -> void: var c: Color = g.ink(); if not ink_in.has_focus(): ink_in.text = "%d,%d,%d" % [c.r8, c.g8, c.b8])
	preview = Slab.pane(Slab.SPLAT); preview.position = Vector2(756, 150); preview.size = Vector2(484, 484); r.add_child(preview); sets.append(func() -> void: preview.material.set_shader_parameter("level", float(g.opt.gore)))
	var p := leaves[1]; pick(p, "Graphics", "quality", ["Low", "Medium", "High", "Ultra"]); flip(p, "Fullscreen", "full"); flip(p, "Vertical sync", "vsync"); level(p, "Screen shake", "shake"); p.custom_minimum_size.x = 570
	cams = box(r, 9); cams.position = Vector2(664, 150); cams.custom_minimum_size.x = 570; pick(cams, "View (experimental)", "view", ["From above", "Shoulder", "First person"])
	var hd1 := Label.new(); hd1.text = "From above"; hd1.modulate = DIM; cams.add_child(hd1); level(cams, "Distance", "near"); level(cams, "Height", "tilt"); swing(cams)
	var hd2 := Label.new(); hd2.text = "Shoulder and first person"; hd2.modulate = DIM; cams.add_child(hd2); level(cams, "Field of view", "wide"); level(cams, "Look speed", "look"); flip(cams, "Invert look", "flip")
	var s := leaves[2]; level(s, "Everything", "master"); level(s, "Music", "music"); level(s, "Effects", "effects")
	var c := leaves[3]; level(c, "Aim assist", "assist"); flip(c, "Vibration", "rumble"); slab(c, "Change keys and buttons", func() -> void: open_binds(), 26, 58); c.custom_minimum_size.x = 1176; help.custom_minimum_size = Vector2(1176, 350); help.draw.connect(draw_help); c.add_child(help)
	var hd := leaves[4]; hd.custom_minimum_size.x = 1176; var hb := slab(hd, "Monsters", Callable(), 26, 64); hb.slide = true; hb.step = func(x: Variant) -> void: g.set_opt("hard", tough(x))
	sets.append(func() -> void: hb.level = (g.opt.hard - .25) / 1.75; hb.val.text = "%d%%" % roundi(g.opt.hard * 100))
	var ht := Label.new(); ht.add_theme_font_size_override("font_size", 22); ht.modulate = Color(BONE, .85); hd.add_child(ht); sets.append(func() -> void: ht.text = "%s\nHow hard they hit you, your crew and your walls changes at once. How much they can take\nchanges for the ones that have not arrived yet. 90%% is where the game starts." % mood_of(g.opt.hard))
	var cm := leaves[5]; cm.custom_minimum_size.x = 1176; pick(cm, "Text on the screen", "text", ["Normal", "Large", "Huge"]); pick(cm, "Colours that are hard to tell apart", "sight", Hues.NAMES); flip(cm, "Write down important sounds", "captions"); flip(cm, "Mark on the crosshair when you hit", "hits"); flip(cm, "Damage numbers", "numbers"); flip(cm, "Arrows to threats off the screen", "arrows")
	var ct := Label.new(); ct.add_theme_font_size_override("font_size", 22); ct.modulate = Color(BONE, .85); cm.add_child(ct); sets.append(func() -> void: ct.text = ["Warnings on the floor, the map and the arrows keep their usual colours.", "Warnings on the floor turn blue, friends blue, monsters orange. Acid gets an outline.", "Warnings on the floor turn pink, friends turquoise, monsters red. Acid gets an outline."][clampi(int(g.opt.sight), 0, 2)])
	l.back = slab(r, "Back", func() -> void: close_opts(), 28, 56, 240); l.back.position = Vector2(62, 712); l.back.size = Vector2(240, 56); l.back.tone = "ui_back"; label("optk", r, "", 19, 0, Vector2(330, 727)).modulate = DIM
var help := Control.new()
## The help is written from what the keys really are.
func help_rows() -> Array:
	var k := func(a: String) -> String: return Binds.say(a, g.pad)
	if g.pad: return [["Left stick", "Move"], ["Right stick", "Aim"], [k.call("fire"), "Fire"], [k.call("nade"), "Grenade"], [k.call("dash"), "Dash"], [k.call("next"), "Next weapon"], [k.call("use"), "Ground slam, or glory kill when one is staggered"], [k.call("rage"), "Rage, when the meter is full"], [k.call("relic"), "Use artifact"], [k.call("turret"), "Place turret"], [k.call("swap"), "Reload, change turret, or build in Holdout"], ["Hold " + k.call("swap"), "Right stick turns the camera, D-pad zooms"], [k.call("view"), "Change view"], [k.call("light"), "Flashlight, or crew orders in Holdout"], [k.call("gun1"), "Pistols. The other three classes are next to it" if Binds.own[1].is_empty() else "Pistols"], ["Start", "Pause"]]
	return [["%s %s %s %s" % [k.call("up"), k.call("left"), k.call("down"), k.call("right")], "Move"], ["Mouse", "Aim"], [k.call("fire"), "Fire"], [k.call("nade"), "Grenade"], [k.call("dash"), "Dash"], [k.call("slam"), "Ground slam"], [k.call("use"), "Glory kill, beside a staggered monster"], [k.call("rage"), "Rage, when the meter is full"], [k.call("relic"), "Use artifact"], ["%s, %s" % [k.call("turret"), k.call("swap")], "Place turret, reload or change turret"], [k.call("view"), "Change view"], ["Hold wheel", "Turn and tilt the camera"], ["Ctrl and wheel", "Zoom. %s puts it back" % k.call("home")], [k.call("light"), "Flashlight on or off"], ["Hold " + k.call("sneak"), "Sneak, in handmade maps"], ["%s to %s, wheel" % [k.call("gun1"), k.call("gun4")], "Choose a weapon"], ["%s and %s" % [k.call("build"), k.call("crew")], "Build, and crew orders, in Holdout"], ["Esc", "Pause"]]
## ---------- which key does what ----------
var asking := "" # the deed that is waiting for its key
var bind_b := {} # deed to its button
var bind_pad := false # which of the two lists is up
var bind_g := GridContainer.new()
func make_binds() -> void:
	var r := plate(bindp, 1480, 830, .985); bindp.set_meta("box", r); l.bindt = head(r, ""); l.bindt.position = Vector2(62, 26); bind_g.columns = 3; bind_g.position = Vector2(62, 124); bind_g.add_theme_constant_override("h_separation", 10); bind_g.add_theme_constant_override("v_separation", 7); r.add_child(bind_g)
	l.bindr = slab(r, "Put them all back", func() -> void: Binds.reset(int(bind_pad)); list_binds("Everything is back where it was"), 24, 52, 300); l.bindr.position = Vector2(296, 752); l.bindr.size = Vector2(300, 52)
	l.bindb = slab(r, "Back", func() -> void: close_binds(), 26, 52, 220); l.bindb.position = Vector2(62, 752); l.bindb.size = Vector2(220, 52); l.bindb.tone = "ui_back"; label("bindn", r, "", 20, 0, Vector2(620, 764)).modulate = GOLD; l.bindn.size.x = 800
func open_binds() -> void: opts.visible = false; bindp.visible = true; Sfx.play("it_ui_open", -9); arrive(bindp.get_meta("box")); fill_binds(); device()
func close_binds() -> void: asking = ""; bindp.visible = false; opts.visible = true; g.write_opt(); sync(); help.queue_redraw(); Sfx.play("it_ui_back", -8); leaves[3].get_child(2).grab_focus()
func fill_binds() -> void:
	asking = ""; bind_pad = g.pad; bind_b.clear(); l.bindt.text = "Buttons" if bind_pad else "Keys"
	for c in bind_g.get_children(): bind_g.remove_child(c); c.queue_free()
	for a: Array in Binds.ACTS:
		if not Binds.now[int(bind_pad)].has(a[0]): continue
		var b := slab(bind_g, {"use": "Slam, glory kill, use", "swap": "Change turret, build", "light": "Flashlight, crew orders"}.get(a[0], a[1]) if bind_pad else a[1], func() -> void: ask_key(a[0]), 22, 49, 446); b.inset = 18; b.tone = "ui_tick"; b.val.offset_right = -18; bind_b[a[0]] = b
	list_binds("Pick up a controller to change its buttons" if not bind_pad else "Use the keyboard or mouse to change those"); bind_b.values()[0].grab_focus()
func list_binds(note: String) -> void:
	l.bindn.text = note
	for a: String in bind_b: var c: int = Binds.now[int(bind_pad)][a]; bind_b[a].val.text = Binds.called(int(bind_pad), c); bind_b[a].val.modulate = GOLD if not Binds.own[int(bind_pad)].has(a) else Color(.55, .9, 1)
func ask_key(a: String) -> void:
	asking = a; list_binds("Press the new %s. %s leaves it as it was" % ["button" if bind_pad else "key or mouse button", "Start" if bind_pad else "Esc"]); bind_b[a].val.text = "..."
## Everything that is pressed while a deed waits for its key. True: it was meant for us.
func heard(e: InputEvent) -> bool:
	if not (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton or e is InputEventJoypadMotion): return false
	var c := 0; var w := int(bind_pad)
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE: stop_asking("It stays as it was"); return true
		if w == 0: c = e.keycode
	elif e is InputEventMouseButton and e.pressed and w == 0: c = -e.button_index
	elif e is InputEventJoypadButton and e.pressed and w == 1:
		if e.button_index == JOY_BUTTON_START: stop_asking("It stays as it was"); return true
		c = e.button_index + 1000
	elif e is InputEventJoypadMotion and w == 1 and e.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT] and e.axis_value > .6: c = 1000 + (Binds.LT if e.axis == JOY_AXIS_TRIGGER_LEFT else Binds.RT)
	if c == 0: return true
	if c >= 1000 and w == 1: c -= 1000
	if not Binds.allowed(w, c): l.bindn.text = "That one is taken by the menus or the camera. Try another"; Sfx.play("nope", -10); return true
	var a := asking; var other := Binds.set_(w, a, c); g.opt.keys = Binds.own[0]; g.opt.pads = Binds.own[1]; Sfx.play("it_ui_ok", -7)
	var name_ := func(q: String) -> String: return bind_b[q].cap.text if bind_b.has(q) else q
	stop_asking("%s is on %s now" % [name_.call(a), Binds.called(w, c)] + (", and %s went to %s" % [name_.call(other).to_lower(), Binds.called(w, Binds.now[w][other])] if other != "" else "")); return true
func stop_asking(note: String) -> void: asking = ""; list_binds(note)
var cams: VBoxContainer
## Left and right change things here, so down at the foot of one column goes on at the head of the next.
func link(a: Control, b: Control) -> void:
	var L: Array = (a.get_children() + b.get_children()).filter(func(q: Node) -> bool: return q is Slab) + [l.back]
	for i in L.size() - 1: L[i].focus_neighbor_bottom = L[i].get_path_to(L[i + 1]); L[i + 1].focus_neighbor_top = L[i + 1].get_path_to(L[i])
func draw_help() -> void:
	var L := help_rows()
	for i in L.size():
		var o := Vector2(i / 9 * 590, 6 + i % 9 * 38); var w := maxf(44, body.get_string_size(L[i][0], 0, -1, 21).x + 26); var s := StyleBoxFlat.new(); s.bg_color = Color(.86, .81, .74); s.set_corner_radius_all(6); s.border_width_bottom = 5; s.border_color = Color(.5, .45, .4)
		help.draw_style_box(s, Rect2(o, Vector2(w, 34))); help.draw_string(body, o + Vector2(0, 22), L[i][0], 1, w, 21, INK); help.draw_string(body, o + Vector2(maxf(w, 110) + 18, 23), L[i][1], 0, -1, 21, BONE)
func pick(p: Node, t: String, k: String, names: Array) -> void:
	var b := slab(p, t, func() -> void: g.set_opt(k, (int(g.opt[k]) + 1) % names.size()), 26, 58); b.step = func(x: int) -> void: g.set_opt(k, clampi(g.opt[k] + x, 0, names.size() - 1))
	sets.append(func() -> void: b.val.text = "‹  %s  ›" % names[g.opt[k]])
func flip(p: Node, t: String, k: String) -> void:
	var b := slab(p, t, func() -> void: g.set_opt(k, not g.opt.get(k, false)), 26, 58); b.step = func(_x: int) -> void: g.set_opt(k, not g.opt.get(k, false))
	sets.append(func() -> void: b.val.text = "‹  %s  ›" % ("On" if g.opt.get(k, false) else "Off"))
func level(p: Node, t: String, k: String) -> void:
	var b := slab(p, t, Callable(), 26, 58); b.slide = true; b.step = func(x: Variant) -> void: g.set_opt(k, x if x is float else clampf(g.opt[k] + x * .05, 0, 1))
	sets.append(func() -> void: b.level = g.opt[k]; b.val.text = "%d%%" % roundi(g.opt[k] * 100))
## Which way the camera from above looks. The middle is how it always was.
func swing(p: Node) -> void:
	var b := slab(p, "Turned", Callable(), 26, 58); b.slide = true
	b.step = func(x: Variant) -> void: g.set_opt("turn", snappedf(clampf((x - .5) * TAU if x is float else g.opt.turn + x * PI / 12, -PI, PI), PI / 12))
	sets.append(func() -> void: b.level = g.opt.turn / TAU + .5; b.val.text = "%d°" % roundi(rad_to_deg(g.opt.turn)))
## Difficulty goes from 25 to 200 percent in steps of five.
func tough(x: Variant) -> float: return snappedf(clampf(.25 + x * 1.75 if x is float else g.opt.hard + x * .05, .25, 2.0), .05)
func mood_of(h: float) -> String: return "A quiet night" if h < .55 else "Easier than usual" if h < .88 else "As intended" if h < 1.02 else "They are hungry" if h < 1.45 else "Nobody gets out"
func ink_text(t: String) -> void:
	var n: Array = Array(t.replace(",", " ").split(" ", false)); ink_in.release_focus()
	if n.size() == 3 and n.all(func(x: String) -> bool: return x.is_valid_int() and int(x) >= 0 and int(x) <= 255): g.opt.ink = Color8(int(n[0]), int(n[1]), int(n[2])); g.set_opt("blood", "custom"); Sfx.play("it_ui_ok", -7)
	else: Sfx.play("nope", -10); sync()
func sync() -> void: for f in sets: f.call()
func open_opts() -> void:
	back_to = title if title.visible else pause; back_to.visible = false; opts.visible = true; sync(); device(); leaf = 0; page(0); Sfx.play("it_ui_open", -9)
func close_opts() -> void:
	opts.visible = false; g.write_save(); back_to.visible = true; Sfx.play("it_ui_back", -8); (l.opt if back_to == title else l.res).grab_focus()
func page(s: int) -> void:
	leaf = posmod(leaf + s, LEAVES.size()); preview.visible = leaf == 0; cams.visible = leaf == 1; if s: Sfx.play("it_ui_tab", -9)
	l.back.focus_neighbor_top = NodePath()
	if leaf == 1: link(leaves[1], cams); arrive(cams, 40)
	for i in LEAVES.size(): leaves[i].visible = i == leaf; leaf_tabs[i].bg.material.set_shader_parameter("on", 1.0 if i == leaf else 0.0); leaf_tabs[i].cap.modulate = Color.WHITE if i == leaf else DIM
	arrive(leaves[leaf], 40); for q in leaves[leaf].get_children(): if q is Slab: q.grab_focus(); break
var tab := 0
var tabs: Array[Slab] = []
var rows := VBoxContainer.new()
var view := SubViewport.new()
var vcam := Camera3D.new()
var vbody := MultiMeshInstance3D.new()
var model: Node3D
var vsuit: Node3D
var shown := ""
var vs := {}
var vt := 0.0
func studio() -> void:
	view.own_world_3d = true; view.transparent_bg = true; view.msaa_3d = Viewport.MSAA_4X; view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE; vcam.projection = Camera3D.PROJECTION_ORTHOGONAL; view.add_child(vcam)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = .45; e.tonemap_mode = Environment.TONE_MAPPER_ACES; Studio.sky(e); vcam.environment = e
	for r in [[Vector3(-.7, .6, 0), Color(1, .93, .85), 1.6], [Vector3(-.2, -2.4, 0), Color(1, .2, .12), 2.2], [Vector3(-1.4, 1.8, 0), Color(.7, .8, 1), 1.0]]: var s := DirectionalLight3D.new(); s.rotation = r[0]; s.light_color = r[1]; s.light_energy = r[2]; view.add_child(s)
	var k: Lib.Kind = g.lib.kinds.marine; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = k.hi.mm.mesh; mm.instance_count = 1; mm.set_instance_transform(0, Transform3D()); mm.set_instance_color(0, Color(0, 0, 0, 1)); mm.set_instance_custom_data(0, Color(0, 0, 0, 0))
	vbody.multimesh = mm; vbody.material_override = k.mat.duplicate(); vbody.material_override.set_shader_parameter("bones", load("res://models/marine_bones.res")); view.add_child(vbody)
	vsuit = Suit.wear(); vbody.add_child(vsuit); var im: Image = (load("res://models/marine_bones.res") as Texture2D).get_image(); for b: Node3D in vsuit.get_children(): b.transform = Suit.bone(im, Suit.which(b, k.names), 0)
func present(id: String) -> void:
	if id == shown: return
	shown = id; vt = 0; bars_now = [0.0, 0.0, 0.0]; if model: model.queue_free(); model = null
	var w := Arms.find(id); vbody.visible = w.is_empty() or w.group == 6; Suit.under(vsuit, id if vbody.visible and not w.is_empty() else ""); vbody.rotation = Vector3(); vs = {since = 9.0, n = 0, spin = 0.0, heat = 0.0, on = 0.0, up = 0.0, aim = 0.0, clock = 0.0}
	if w.is_empty():
		for k in g.KIT.size(): if g.KIT[k].id == id: l.pname.text = g.KIT[k].name; l.ptext.text = words(k)
		vcam.size = 2.3; vcam.position = Vector3(1.4, 2.0, 3); vcam.look_at(Vector3(0, .95, 0)); return
	l.pname.text = w.name; l.ptext.text = w.blurb; model = Arms.build(w); view.add_child(model); vs.up = 1.0; Arms.move(model, id, vs, 0); Studio.frame(vcam, model, w); vs.up = 0.0
	if w.group < 4: vcam.size *= 1.25
	if w.group == 6: vcam.size = 2.5; vcam.position = Vector3(1.4, 1.9, 3); vcam.look_at(Vector3(0, 1.02, 0))
func words(k: int) -> String: var t: String = g.KIT[k].text; return t % g.kit_now(k) if t.contains("%") else t
func spin_model(d: float) -> void:
	if not shop.visible and not loadp.visible: return
	var me := measure(Arms.find(shown)); for i in me.size(): bars_now[i] = lerpf(bars_now[i], me[i], 1 - exp(-d * 9))
	facts.queue_redraw()
	vt += d; vbody.rotation.y = sin(vt * .7) * .7
	if model == null: return
	var w := Arms.find(shown); vs.clock += d; vs.since += d; vs.up = minf(1, vs.up + d * .9); model.rotation.y = sin(vt * .7) * (.7 if w.group > 3 else .35); var cyc := fmod(vt, 3.2); vs.on = move_toward(vs.on, 1.0 if cyc > 1.2 and cyc < 2.6 else 0.0, d * 4); vs.spin = vs.on; vs.heat = vs.on
	if cyc > 1.2 and cyc < 2.6 and vs.since > maxf(.12, float(w.get("rate", 1.5))): vs.since = 0.0; vs.n += 1
	Arms.move(model, shown, vs, d)
func turn(s: int) -> void:
	tab = posmod(tab + s, tabs.size()); Sfx.play("it_ui_tab", -8)
	for i in tabs.size(): tabs[i].bg.material.set_shader_parameter("on", 1.0 if i == tab else 0.0); tabs[i].cap.modulate = Color.WHITE if i == tab else DIM
	for c in rows.get_children(): rows.remove_child(c); c.queue_free()
	goods.clear()
	if tab < 7: for w: Dictionary in Arms.all(): if w.group == tab: card(rows, w.id, 0)
	if tab >= 7: for k: Dictionary in g.KIT: if int(k.get("kind", 1)) == tab - 7 and (k.id != "med" or g.camp.on): card(rows, k.id, 62)
	if tab < 7: for e: Array in goods: size_card(e, minf(152, (548 - 8 * (goods.size() - 1)) / goods.size()))
	refresh(); arrive(rows, 50)
	if goods.size() > 0: present(goods[0][2]); if shop.visible: goods[0][0].grab_focus()
func dim(c: Control, a := .9) -> void: var r := ColorRect.new(); r.color = Color(INK, a); r.set_anchors_preset(15); c.add_child(r)
func head(p: Node, t: String) -> Label: var a := Label.new(); a.text = t; a.add_theme_font_override("font", big); a.add_theme_font_size_override("font_size", 68); p.add_child(a); return a
func label(n: String, p: Control, t: String, s: int, anchor: int, pos: Vector2, f: Font = null) -> Label:
	var a := Label.new(); a.text = t; a.set_anchors_preset(anchor); a.position = pos; a.add_theme_font_size_override("font_size", s); a.mouse_filter = 2
	a.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .85)); a.add_theme_constant_override("shadow_offset_y", 2)
	if f: a.add_theme_font_override("font", f)
	p.add_child(a); l[n] = a; return a
func bar(n: String, pos: Vector2, c: Color, anchor := 2, w := 300.0, h := 11.0) -> void:
	var a := ColorRect.new(); a.color = Color(0, 0, 0, .6); a.set_anchors_preset(anchor); a.position = pos; a.size = Vector2(w, h); a.mouse_filter = 2; hud.add_child(a); var b := ColorRect.new(); b.color = c; b.size = a.size; b.mouse_filter = 2; a.add_child(b); bars[n] = [b, w, a]
func card(p: Node, id: String, h: float) -> void:
	var b := slab(p, "", func() -> void: g.buy(id), 26, maxf(h, 58)); b.tone = "ui_tick"; b.focus_entered.connect(func() -> void: present(id)); var small := h > 0; var q := []
	for i in 3:
		var a := Label.new(); a.set_anchors_preset(15); a.vertical_alignment = 1; a.add_theme_font_size_override("font_size", [28 if small else 31, 20 + int(g.opt.text) * 2, 28][i]); a.modulate = [BONE, DIM, GOLD][i]; a.mouse_filter = 2
		if i != 1: a.add_theme_font_override("font", big)
		b.add_child(a); q.append(a)
	q[0].offset_left = 24 if small else 214; q[1].offset_left = 270 if small else 216; q[2].horizontal_alignment = 2; q[2].offset_right = -26
	if not small: q[0].offset_bottom = -30; q[1].offset_top = 38; var t := TextureRect.new(); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.mouse_filter = 2; b.add_child(t); q.append(t)
	goods.append([b, q, id])
func size_card(e: Array, h: float) -> void: e[0].custom_minimum_size.y = h; e[1][3].position = Vector2(12, 6); e[1][3].size = Vector2(190, h - 12)
func refresh() -> void:
	var p: Player = g.player; l.shopc.text = "$%d" % p.cash
	for e: Array in goods:
		var q: Array = e[1]; var id: String = e[2]; var w := Arms.find(id); var cost := 0; var note := ""; var price := ""; var free := false
		if w.is_empty():
			var k := 0; while g.KIT[k].id != id: k += 1
			cost = g.kit_cost(k); q[0].text = g.KIT[k].name; note = words(k); price = "$%d" % cost if cost > 0 else "Full"; free = cost <= 0; if shown == id: l.ptext.text = note
		else:
			q[0].text = w.name; cost = g.cut(w.price); price = "$%d" % cost
			if w.group < 4 and p.own.get(id, 0) < 0: note = "Never runs dry"; price = "Owned"; free = true
			elif g.locked(w): note = "Unlocks after sector %d" % (w.tier + 1) if not g.surv else "Unlocks at wave %d" % (w.tier * 2 - (4 if g.camp.has("market") else 0)); price = "Locked"; cost = 1 << 30
			elif w.group < 4 and p.own.has(id): cost = g.cut(w.refill); note = "%d rounds" % p.own[id]; price = "+%d  $%d" % [w.pack, cost]
			elif w.group < 4: note = "%d rounds" % w.ammo if w.ammo > 0 else "%d health a shot" % w.cost if w.has("cost") else "Never runs dry"
			elif w.group == 5: note = "Carrying %d" % p.kits[id]
			elif id in p.gear: free = true; price = "Equipped" if id in [p.relic, p.wear] else "Equip"; note = "Owned"
			else: note = "Recharges in %d seconds" % w.cool if w.group == 4 else "Worn until you change it"
			if g.ui.icons.has(id): q[3].texture = icons[id]
			var shut: bool = w.group < 7 and g.locked(w); e[0].bg.material.set_shader_parameter("lock", 1.0 if shut else 0.0); q[3].modulate = Color(.02, .02, .02, .9) if shut else Color.WHITE; q[2].modulate = DIM if shut else GOLD
		q[1].text = note; q[2].text = price; var can: bool = free or p.cash >= cost; q[0].modulate.a = 1.0 if can else .55; q[2].modulate.a = 1.0 if can else .5
func device() -> void:
	var pad: bool = g.pad
	l.keys.text = "A  select     B  back" if pad else "Click to select     %s  mute     F11  window" % Binds.say("mute", false)
	l.shopk.text = "LB / RB  page     A  buy or equip     Start  go" if pad else "Q / E  page     click to buy or equip"
	l.optk.text = "LB / RB  page     left / right  change     B  back" if pad else "Q / E  page     left / right or click  change     Esc  back"
	help.queue_redraw(); if bindp.visible and bind_pad != g.pad and asking == "": fill_binds()
	if loadp.visible: l.kitk.text = kit_keys()
	if g.state in ["title", "shop", "pause", "end", "crew"]: Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if pad else Input.MOUSE_MODE_VISIBLE
	if pad: focus_first()
func focus_first() -> void:
	if get_viewport() == null or get_viewport().gui_get_focus_owner() != null and get_viewport().gui_get_focus_owner().is_visible_in_tree(): return
	if bindp.visible: bind_b.values()[0].grab_focus()
	elif opts.visible: page(0)
	elif modes.visible: modes.get_meta("box").get_child(1).grab_focus()
	elif crewp.visible: crew_rows[0][0].grab_focus()
	elif loadp.visible: focus_kit()
	elif files.visible: slot_rows[g.slot].grab_focus()
	elif title.visible: (l.cont if l.cont.visible else l.new).grab_focus()
	elif shop.visible and goods.size() > 0: goods[0][0].grab_focus()
	elif pause.visible: l.res.grab_focus()
	elif over.visible: l.again.grab_focus()
func tight(t: String) -> int: return 16 if t.length() < 11 else 13
func draw_kit() -> void:
	var p: Player = g.player; var i := 0
	for id: String in [p.relic, p.tur]:
		var r := Rect2(i * 118, 0, 108, 84); i += 1; var got: bool = id != "" and (i == 1 or p.kits[id] > 0)
		kit.draw_rect(r, Color(0, 0, 0, .45))
		if got and icons.has(id): kit.draw_texture_rect(icons[id], Rect2(r.position + Vector2(2, 10), Vector2(104, 58.5)), false, Color.WHITE if i == 2 or p.relic_cd <= 0 else Color(.35, .3, .3))
		if i == 1 and got: var k := 1 - p.relic_cd / float(Arms.find(id).cool); kit.draw_rect(Rect2(r.position + Vector2(0, 80), Vector2(108 * k, 4)), GOLD if k >= 1 else BLOOD)
		kit.draw_string(body, r.position + Vector2(6, 19), key("relic" if i == 1 else "turret"), 0, 100, tight(key("relic" if i == 1 else "turret")), BONE if got else Color(1, 1, 1, .3))
		if i == 2: kit.draw_string(big, r.position + Vector2(84, 76), str(p.kits[id]), 0, -1, 22, BONE if got else Color(1, 1, 1, .3))
	for q in [[key("slam"), "Slam", 1 - p.slam_cd / 9.0], [key("rage"), "Rage", p.rage / Player.RAGE if p.rage > 0 else p.fury]]:
		var r := Rect2(i * 118, 0, 108, 84); i += 1; var full: bool = q[2] >= 1 or i == 4 and p.rage > 0; kit.draw_rect(r, Color(0, 0, 0, .45))
		var c := BONE if full else Color(.5, .44, .42); var o := r.position + Vector2(54, 46)
		if i == 4 and full: c = Color(1, .3 + .15 * sin(Time.get_ticks_msec() * .012), .15)
		if i == 3: for y in [-14.0, 0.0]: kit.draw_polyline(PackedVector2Array([o + Vector2(-15, y - 6), o + Vector2(0, y + 7), o + Vector2(15, y - 6)]), c, 5)
		if i == 3: kit.draw_line(o + Vector2(-26, 18), o + Vector2(26, 18), c, 5)
		if i == 4: kit.draw_colored_polygon(PackedVector2Array([o + Vector2(-2, -26), o + Vector2(8, -10), o + Vector2(13, -16), o + Vector2(19, 4), o + Vector2(12, 18), o + Vector2(0, 22), o + Vector2(-13, 18), o + Vector2(-19, 3), o + Vector2(-12, -9), o + Vector2(-8, -4)]), c)
		kit.draw_rect(Rect2(r.position + Vector2(0, 80), Vector2(108 * clampf(q[2], 0, 1), 4)), GOLD if full else BLOOD); kit.draw_string(body, r.position + Vector2(6, 19), q[0], 0, 100, tight(q[0]), BONE if full else DIM)
var marks := Control.new()
func spot_of(v: Vector3) -> Vector2: return Vector2(-9999, -9999) if g.cam.is_position_behind(v) else g.cam.unproject_position(v) / big_by
## Anything staggered wears a closing ring; the one in reach also shows which button finishes it.
func bubble(at: Vector3, t: String, name_ := "") -> void:
	var o: Vector2 = spot_of(at); var w := body.get_string_size(t, 0, -1, 19).x + 24 if t != "" else 0.0
	if t != "": var s := StyleBoxFlat.new(); s.bg_color = Color(INK, .82); s.set_corner_radius_all(5); marks.draw_style_box(s, Rect2(o - Vector2(w / 2, 34), Vector2(w, 30))); marks.draw_string(body, o + Vector2(-w / 2, -13), t, 1, w, 19, BONE)
	if name_ != "": marks.draw_string(body, o + Vector2(-80, 14), name_, 1, 160, 17, GOLD)
func draw_camp() -> void:
	var c: Camp = g.camp; var far := func(p: Vector2) -> float: return p.distance_to(g.player.p)
	for q: Dictionary in c.crew: if far.call(q.p) < 15: bubble(Vector3(q.p.x, 2.25 if q.hp > 0 else .8, q.p.y), q.line if q.line_t > 0 else "", q.w.name + "  " + "I".repeat(q.lvl) if q.hp > 0 else q.w.name + ", down")
	for w: Dictionary in c.works:
		var k: float = w.hp / w.w.hp; if k > .99: continue
		var o: Vector2 = spot_of(Vector3(w.p.x, 1.5, w.p.y)); marks.draw_rect(Rect2(o - Vector2(23, 3), Vector2(46, 6)), Color(0, 0, 0, .65)); marks.draw_rect(Rect2(o - Vector2(22, 2), Vector2(44 * maxf(0, k), 4)), GOLD if k > .4 else BLOOD)
	var S := marks.size; var u := c.offer()
	if not u.is_empty():
		var o: Vector2 = spot_of(Vector3(u.p.x, 1.2 if u.who == null else .2, u.p.y)); var t: String = key("use") + "   " + u.ask; var w := body.get_string_size(t, 0, -1, 23).x + 30; marks.draw_rect(Rect2(o + Vector2(-w / 2, 14), Vector2(w, 36)), Color(INK, .88)); marks.draw_rect(Rect2(o + Vector2(-w / 2, 46), Vector2(w, 4)), GOLD); marks.draw_string(body, o + Vector2(-w / 2, 39), t, 1, w, 23, BONE)
	if c.building:
		var n := c.WORKS.size(); var W := 176.0; var x0 := S.x / 2 - n * W / 2
		for i in n:
			var w: Dictionary = c.WORKS[i]; var r := Rect2(x0 + i * W, S.y - 232, W - 8, 74); var on := i == c.pick; marks.draw_rect(r, Color(INK, .9)); marks.draw_rect(Rect2(r.position + Vector2(0, 70), Vector2(r.size.x, 4)), GOLD if on else Color(.3, .26, .24))
			marks.draw_string(big, r.position + Vector2(12, 32), w.name, 0, -1, 23, BONE if on else DIM); marks.draw_string(body, r.position + Vector2(12, 58), "$%d" % w.cost, 0, -1, 20, GOLD if g.player.cash >= w.cost else BLOOD)
		marks.draw_string(body, Vector2(0, S.y - 134), "A  place     X  sell     LB / RB  choose     B  done" if g.pad else "Left click  place     Right click  sell     Wheel  choose     %s  done" % Binds.say("build", false), 1, S.x, 19, BONE)
	elif c.rest > 0: marks.draw_string(body, Vector2(0, S.y - 134), key("build") + "  build        " + key("crew") + "  crew", 1, S.x, 20, DIM)
	else: marks.draw_string(body, Vector2(0, S.y - 134), key("crew") + "  order: " + c.ORDERS[c.crew[0].order].to_lower(), 1, S.x, 19, DIM)
func draw_marks() -> void:
	if g.level == null or g.state != "play": return
	hits.draw(self)
	var by := 0; for k: String in g.boosts: var o: Vector2 = (spot_of(Vector3(g.player.p.x, 0, g.player.p.y)) if g.seen() == 0 else Vector2(marks.size.x / 2, marks.size.y * .68)) + Vector2(0, 34 + by); by += 26; marks.draw_string(body, o + Vector2(-60, 0), g.BOOST[k][0], 1, 120, 16, GOLD); marks.draw_rect(Rect2(o + Vector2(-40, 5), Vector2(80, 4)), Color(0, 0, 0, .65)); marks.draw_rect(Rect2(o + Vector2(-40, 5), Vector2(8 * g.boosts[k], 4)), GOLD)
	for m: Horde.Mon in g.horde.mons: if m.state == "call" and not m.dead: bubble(Vector3(m.p.x, 2.35, m.p.y), "Staff to this aisle, please" if m.t > .2 else "...")
	if g.camp.on: draw_camp()
	g.trip.draw(self)
	if g.made.on and g.made.tale: g.made.tale.draw(self)
	for q: Dictionary in g.bosses.masks: if q.p.distance_to(g.player.p) < 16: bubble(Vector3(q.p.x, 2.25, q.p.y), q.line)
	if g.chase.on:
		var c: Vector2 = marks.size / 2; var h: float = g.chase.heat; marks.draw_arc(c, 34, PI * .75, PI * .75 + PI * .5 * h, 24, Color(1, .75 - .65 * h, .15 * (1 - h), .9), 5, true); marks.draw_arc(c, 34, PI * .25, PI * .25 - PI * .5 * (1 - g.chase.big / 9.0), 24, Color(BONE, .75 if g.chase.big <= 0 else .3), 5, true)
	if g.seen() > 0 and g.player.hurt_t > .02: # where that came from
		var f: Vector2 = g.ahead(); var u: Vector2 = (g.player.hurt_from - g.player.p).normalized(); var a := f.angle_to(u) - PI / 2; marks.draw_arc(marks.size / 2, 150, a - .32, a + .32, 20, Color(Hues.of("foe") if Hues.mode > 0 else Color(.95, .08, .04), clampf(g.player.hurt_t * 2.2, 0, .9)), 9, true)
	var near_: Horde.Mon = g.player.prey()
	if g.idx == 5 and not g.night and not g.made.on:
		for m: Horde.Mon in g.horde.mons: if m.stare and not m.mad and m.p.distance_to(g.player.p) < 4: bubble(Vector3(m.p.x, 2.7, m.p.y), ["May I help you?", "Did you find everything?", "Have a lovely day.", "Follow the arrows."][m.get_instance_id() % 4])
	for m: Horde.Mon in g.horde.mons:
		if m.dead or m.state != "reel": continue
		var h: float = m.lib.meta.h * m.size; var o: Vector2 = spot_of(Vector3(m.p.x, h + .45, m.p.y)); var on := m == near_; var c := Color(1, .62, .12) if on else Color(1, .62, .12, .6); var R := 17.0
		marks.draw_circle(o, R + 3, Color(0, 0, 0, .65)); marks.draw_arc(o, R, -PI / 2, -PI / 2 + TAU * clampf(1 - m.t / 3.2, 0, 1), 28, c, 4.5, true)
		if on: var t := key("use"); marks.draw_string(big, o + (Vector2(-20, 8) if t.length() < 3 else Vector2(-80, 44)), t, 1, 40 if t.length() < 3 else 160, 21, BONE)
var kit := Control.new()
func show_only(c: Control) -> void:
	for q: Control in [hud, title, shop, pause, over, opts, modes, files, crewp, loadp, bindp, ridep]: q.visible = q == c or (q == hud and c == pause)
	cross.visible = c == hud; Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if c == hud or g.pad else Input.MOUSE_MODE_VISIBLE
	if c == shop: tab = 0 if goods.is_empty() else tab; turn(0)
	if c == title: arrive(l.menu)
	if c in [pause, over]: arrive(c.get_meta("box"))
	if c == shop: view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	if g.pad: focus_first()
var card_t := 0.0
## Somebody has arrived.
func herald(name_: String, line: String) -> void: l.card.text = name_; l.cardn.text = line; card_t = 3.6; msg_t = 0
var ridep := Control.new()
func pick_ride() -> void:
	if ridep.get_child_count() == 0:
		ridep.set_anchors_preset(15); ridep.theme = theme; add_child(ridep); ridep.mouse_filter = 2; var t := Label.new(); t.text = "Pick your way out"; t.add_theme_font_override("font", big); t.add_theme_font_size_override("font_size", 64); t.set_anchors_preset(5); t.position = Vector2(-500, 46); t.size.x = 1000; t.horizontal_alignment = 1; ridep.add_child(t)
		var i := 0
		for id: String in Chase.RIDES:
			var v := box(ridep, 12); v.set_anchors_preset(7); v.offset_left = -560 + i * 600; v.offset_right = v.offset_left + 520; v.offset_top = -230; v.offset_bottom = -60; v.custom_minimum_size.x = 520; var b := slab(v, Chase.RIDES[id][0], func() -> void: show_only(hud); g.chase.start(id), 34, 74, 520); b.set_meta("ride", id); l["ride_" + id] = b
			var n := Label.new(); n.text = Chase.RIDES[id][1]; n.autowrap_mode = TextServer.AUTOWRAP_WORD; n.custom_minimum_size.x = 520; n.modulate = BONE; v.add_child(n); i += 1
	show_only(ridep); l.ride_truck.grab_focus()
func say(t: String, s := 2.2) -> void: l.msg.text = t; msg_t = s
func _process(d: float) -> void:
	if curt < 1.0: curt += minf(d / maxf(.05, Engine.time_scale), .04) / .75; curtain.material.set_shader_parameter("t", curt); curtain.visible = curt < 1.0
func tick(d: float) -> void:
	var p: Player = g.player; msg_t -= d; l.msg.modulate.a = clampf(msg_t * 2, 0, 1) * float(card_t <= 0)
	l.hp.text = str(ceili(p.hp)); l.hpt.position.x = 38 + l.hp.get_minimum_size().x; bars.hp[0].size.x = 300 * p.hp / p.top; bars.ar[0].size.x = 300 * minf(1, p.armour / 100)
	l.cash.text = "$%d" % p.cash; l.nades.text = ("%s ready" % ["Drum" if g.chase.ride == "truck" else "Rockets"] if g.chase.big <= 0 else "%s in %d" % ["Drum" if g.chase.ride == "truck" else "Rockets", ceili(g.chase.big)]) if g.chase.on else "%d grenades" % p.nades if p.nades != 1 else "1 grenade"
	var gun_: String = p.w().id; l.ammo.text = "%d / ∞" % p.mag if gun_ == "nine" else "" if gun_ == "fists" else "∞" if p.ammo() < 0 else str(p.ammo()); l.gun.text = p.w().name if p.loading < 0 else "Reloading"
	for i in slots.size(): slots[i].modulate = Color(1, .25, .18) if i == p.w().group else (BONE if Arms.LIST.any(func(w: Dictionary) -> bool: return w.group == i and p.own.get(w.id, 0) != 0) else Color(.4, .35, .33, .6))
	l.goal.text = g.goal_text(); l.combo.text = "%d kill streak" % g.combo if g.combo >= 10 else ""; l.combo.modulate.a = clampf(g.combo_t, 0, 1)
	var b: Horde.Mon = g.boss; l.boss.visible = b != null or g.camp.on; bars.boss[2].visible = l.boss.visible; l.boss.text = "The generator" if g.camp.on else String(Bosses.WHO[b.kind].name) if b else ""; kit.visible = not g.chase.on; for q in slots: q.visible = not g.chase.on
	map.visible = not g.chase.on; card_t -= d; l.card.modulate.a = clampf(card_t * 1.5, 0, 1) * clampf((3.6 - card_t) * 4, 0, 1); l.cardn.modulate.a = l.card.modulate.a
	if g.chase.on: l.ammo.text = "%d°" % int(40 + g.chase.heat * 360); l.gun.text = "Barrel, " + ("cooling" if g.chase.jam else "fifty" if g.chase.ride == "truck" else "minigun")
	if g.camp.on: bars.boss[0].size.x = 600 * maxf(0, g.camp.hp / Camp.FULL)
	if b: bars.boss[0].size.x = 600 * maxf(0, b.hp / b.top)
	if crewp.visible and cbody.multimesh: vt += d; cbody.rotation.y = .35 + sin(vt * .7) * .5; var cf := Lib.frame("idle", vt * .3); cbody.multimesh.set_instance_custom_data(0, Color(cf, 0, 0, 0)); var cq: Dictionary = g.camp.crew[cwho]; for h: Node3D in ckit.get_children(): h.transform = Suit.bone(cq.pose, Suit.which(h, cq.kind.names), int(cf))
	run_toast(d); hits.run(d); marks.queue_redraw(); spin_model(d); kit.queue_redraw(); if g.level: map.rotation = g.heading() if g.seen() == 0 else g.look.x - PI; cross.position = cross.get_viewport().get_visible_rect().size / 2 if g.seen() > 0 else cross.get_viewport().get_mouse_position() if not g.pad else spot_of(Vector3(p.target.x, 1.05, p.target.y)) * big_by
	cross.queue_redraw(); map.queue_redraw()
	post.material.set_shader_parameter("hurt", p.hurt_t); post.material.set_shader_parameter("low", clampf(1 - p.hp / 35, 0, 1) if g.state == "play" else 0.0)
func draw_map() -> void:
	if g.level == null: return
	var k := 1.9; var o: Vector2 = g.player.p; var R := 60.0
	map.draw_rect(Rect2(-R - 6, -R - 6, R * 2 + 12, R * 2 + 12), Color(0, 0, 0, .4))
	map.draw_texture_rect_region(g.level.map, Rect2(-R, -R, R * 2, R * 2), Rect2((o - Vector2(R, R) / k) * 2, Vector2(R, R) * 4 / k))
	var dot := func(p: Vector2, s: float, c: Color, stick := false) -> void:
		var q := (p - o) * k
		if stick: q = q.clamp(Vector2(-R, -R), Vector2(R, R))
		if absf(q.x) <= R and absf(q.y) <= R: map.draw_rect(Rect2(q - Vector2(s, s) / 2, Vector2(s, s)), c)
	for m: Horde.Mon in g.horde.mons: if not m.sunk(): dot.call(m.p, 9.0 if m.kind == "nest" else 3.0, Hues.of("friend") if m.ally else Hues.of("nest") if m.kind == "nest" else Hues.of("foe"), m.kind == "nest")
	for a: Array in g.finds: dot.call(a[0], 8.0, GOLD, true)
	if g.camp.on: dot.call(g.camp.c, 8.0, GOLD, true)
	for q: Dictionary in g.camp.crew: dot.call(q.p, 4.0, Hues.of("friend") if Hues.mode > 0 else Color(.3, .9, .5))
	if not g.surv: dot.call(g.level.goal, 9.0, Hues.of("way") if g.exit_open else Color(.5, .5, .5, .5), g.exit_open)
	dot.call(o, 5.0, Color.WHITE)
