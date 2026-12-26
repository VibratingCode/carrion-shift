extends SceneTree
## Portraits of the crew. godot -s tools/folkshow.gd -- out_dir faces|full kind,kind
func _initialize() -> void: run()
func run() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args(); var faces := a[1] == "faces"; root.size = Vector2i(560, 640) if faces else Vector2i(640, 960)
	var w := Node3D.new(); root.add_child(w); var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.13, .14, .16); Studio.sky(e); e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.ambient_light_energy = .5; e.tonemap_mode = Environment.TONE_MAPPER_FILMIC; e.glow_enabled = true; e.glow_intensity = .35; we.environment = e; w.add_child(we)
	var l := DirectionalLight3D.new(); w.add_child(l); l.rotation = Vector3(-.75, .75, 0); l.light_energy = 1.7; l.shadow_enabled = true; l.directional_shadow_max_distance = 9; l.shadow_bias = .02; l.shadow_normal_bias = .4
	var l2 := DirectionalLight3D.new(); w.add_child(l2); l2.rotation = Vector3(-.2, -2.2, 0); l2.light_energy = .9; l2.light_color = Color(.7, .8, 1)
	var lib := Lib.new(); w.add_child(lib); var c := Camera3D.new(); w.add_child(c); c.current = true; c.fov = 24; root.msaa_3d = Viewport.MSAA_4X; await process_frame
	for id: String in a[2].split(","):
		var k: Lib.Kind = lib.kinds[id]; var im: Image = (load("res://models/%s_bones.res" % id) as Texture2D).get_image(); var n: Node3D
		if faces: n = Node3D.new(); Folk.build(n, id); Folk.face(n.get_node("head"), id, false)
		else: n = Folk.wear(id)
		w.add_child(n); for b: Node3D in n.get_children(): b.transform = Suit.bone(im, Suit.which(b, k.names), 0)
		lib.begin(); lib.put(k, true, Transform3D(), 0.0, 0); lib.finish()
		for q: Array in ([["f", Vector3(.12, 1.72, 1.05), Vector3(0, 1.68, .03)], ["q", Vector3(.85, 1.75, .7), Vector3(0, 1.68, .02)]] if faces else [["front", Vector3(1.7, 1.5, 4.6), Vector3(0, .97, .05)], ["back", Vector3(-2.0, 1.9, -4.5), Vector3(0, .97, 0)], ["bust", Vector3(.65, 1.75, 1.75), Vector3(0, 1.52, .05)]]):
			c.position = q[1]; c.look_at(q[2]); for i in 5: await process_frame
			root.get_texture().get_image().save_png("%s/%s_%s.png" % [a[0], id, q[0]])
		n.free()
	quit()
