class_name Console extends Control
## The screens he stops to use: a page to read, a terminal, a keypad. The world waits while one is open.
var g: Node
var ui: Ui
var on := false
var plate_: Control
var from: Tale
var it := {}
var typed := ""
var out: Label
func setup(game: Node) -> void:
	g = game
	ui = g.ui
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = ui.theme
	visible = false
	mouse_filter = MOUSE_FILTER_IGNORE
	ui.add_child(self)
func open(title: String, w: float, h: float) -> VBoxContainer:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	on = true
	visible = true
	g.state = "crew"
	ui.show_only(self)
	visible = true
	Sfx.play("it_ui_open", -9)
	plate_ = ui.plate(self, w, h, .97)
	plate_.material.set_shader_parameter("drip", .4)
	var v := ui.box(plate_, 10)
	v.position = Vector2(54, 38)
	v.custom_minimum_size = Vector2(w - 108, h - 76)
	v.size = v.custom_minimum_size
	ui.head(v, title).add_theme_font_size_override("font_size", 46)
	return v
func shut() -> void:
	if not on:
		return
	on = false
	visible = false
	g.state = "play"
	ui.show_only(ui.hud)
	Sfx.play("it_ui_back", -8)
	for c in get_children():
		c.queue_free()
func text(v: Node, s: String, size_ := 24, c := Color.WHITE) -> Label:
	var a := Label.new()
	a.text = s
	a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	a.add_theme_font_size_override("font_size", size_)
	a.modulate = c
	v.add_child(a)
	return a
func key(v: Node, s: String, f: Callable, w := 0.0, h := 50.0, size_ := 24) -> Slab:
	return ui.slab(v, s, f, size_, h, w)
func first(b: Control) -> void:
	b.grab_focus.call_deferred()
func read(title: String, s: String) -> void:
	var v := open(title, 820, 560)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(712, 330)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var a := text(sc, s.replace("|", "\n"), 25, Color(.95, .9, .82))
	a.custom_minimum_size.x = 690
	first(key(v, "Put it back", shut, 240))
## What a terminal knows: its messages, and where the things on this floor are.
func terminal(t: Tale, thing: Dictionary, page := "") -> void:
	from = t
	it = thing
	var v := open(String(thing.get("name", "")) if String(thing.get("name", "")) != "" else "Terminal", 940, 640)
	var green := Color(.55, 1, .65)
	if page == "":
		text(v, String(thing.get("say", "")).replace("|", "\n") if String(thing.get("say", "")) != "" else "No messages.", 23, green).custom_minimum_size = Vector2(832, 210)
		var b := key(v, "Find something on this floor", func() -> void: terminal(t, thing, "list"), 520)
		first(b)
		if int(thing.get("sends", 0)) > 0:
			key(v, String(thing.get("cmd", "")) if String(thing.get("cmd", "")) != "" else "Run the command", func() -> void: shut(); g.items.snd("got", g.player.p, -4, .8); g.ui.say("Command sent", 1.4); t.send(thing), 520)
		key(v, "Step away", shut, 520)
	else:
		var sc := ScrollContainer.new()
		sc.custom_minimum_size = Vector2(832, 400)
		sc.follow_focus = true
		v.add_child(sc)
		var l := ui.box(sc, 6)
		var n := 0
		for q: Array in t.m.known():
			var b := key(l, "%s  in  %s" % [q[0], q[2]], func() -> void: t.pings = [[q[1], q[0], 25.0]]; shut(); g.items.snd("bell", q[1], 6); Sfx.play("it_bell", -8), 800, 44, 21)
			if n == 0:
				first(b)
			n += 1
		if n == 0:
			text(l, "Nothing left on this floor.", 23, green)
		var back := key(v, "Back", func() -> void: terminal(t, thing), 240)
		if n == 0:
			first(back)
func keypad(t: Tale, thing: Dictionary) -> void:
	if thing.get("done", false):
		g.ui.say("It is open already", 1.4)
		return
	from = t
	it = thing
	typed = ""
	var v := open("Enter the code", 520, 640)
	out = text(v, "", 54, Color(1, .75, .25))
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	out.custom_minimum_size = Vector2(412, 70)
	show_typed()
	var o := GridContainer.new()
	o.columns = 3
	o.add_theme_constant_override("h_separation", 8)
	o.add_theme_constant_override("v_separation", 8)
	v.add_child(o)
	for s: String in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Clear", "0", "Back"]:
		var b := key(o, s, func() -> void: press(s), 132, 74, 30)
		b.cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.inset = 0
		if s == "5":
			first(b)
func code() -> String:
	return String(it.get("code", "1234"))
func show_typed() -> void:
	out.text = " ".join((typed + "_".repeat(code().length())).substr(0, code().length()).split(""))
func press(s: String) -> void:
	if s == "Back":
		shut()
		return
	if s == "Clear":
		typed = ""
		show_typed()
		return
	typed += s
	show_typed()
	Sfx.play("it_ui_tick", -6, 1.0 + s.to_int() * .04)
	if typed.length() < code().length():
		return
	if typed == code():
		it.done = true
		shut()
		g.items.snd("got", g.player.p, -2)
		g.ui.say("That is the one", 1.6)
		from.send(it)
		return
	typed = ""
	Sfx.play("nope", -2)
	out.text = "Wrong"
	if int(it.get("wrong", 0)) > 0:
		shut()
		g.ui.say("Wrong code", 1.6)
		Sfx.play("alarm", -4)
		from.m.wire(int(it.wrong))
func _input(e: InputEvent) -> void:
	if not on:
		return
	var out_: bool = e is InputEventKey and e.pressed and e.keycode in [KEY_ESCAPE, KEY_F] and not e.echo or e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_B, JOY_BUTTON_START]
	if out_:
		get_viewport().set_input_as_handled()
		shut()
		return
	if e is InputEventKey and e.pressed and not e.echo and out != null and is_instance_valid(out) and out.is_inside_tree():
		var c: int = e.keycode
		if c >= KEY_KP_0 and c <= KEY_KP_9:
			c = c - KEY_KP_0 + KEY_0
		if c >= KEY_0 and c <= KEY_9:
			press(str(c - KEY_0))
			get_viewport().set_input_as_handled()
