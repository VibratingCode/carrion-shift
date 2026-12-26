extends SceneTree
## Portraits of the marine in his rest pose. godot -s tools/marineshow.gd -- out_dir [wear id]
func _initialize() -> void: run()
func run() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args(); root.size = Vector2i(760, 1000)
	var w := Node3D.new(); root.add_child(w); var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.13, .14, .16); Studio.sky(e); e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.ambient_light_energy = .5; e.tonemap_mode = Environment.TONE_MAPPER_FILMIC; e.glow_enabled = true; e.glow_intensity = .35; we.environment = e; w.add_child(we)
	var l := DirectionalLight3D.new(); w.add_child(l); l.rotation = Vector3(-.8, .6, 0); l.light_energy = 1.7; l.shadow_enabled = true
	var l2 := DirectionalLight3D.new(); w.add_child(l2); l2.rotation = Vector3(-.2, -2.2, 0); l2.light_energy = .9; l2.light_color = Color(.7, .8, 1)
	var lib := Lib.new(); w.add_child(lib); await process_frame; var k: Lib.Kind = lib.kinds.marine; lib.begin(); lib.put(k, true, Transform3D(), 0.0, 0); lib.finish(); var im: Image = (load("res://models/marine_bones.res") as Texture2D).get_image()
	var suit := Suit.wear(); w.add_child(suit); pose(suit, k, im)
	if a.size() > 1: var g := Arms.build(Arms.find(a[1])); w.add_child(g); pose(g, k, im); Suit.under(suit, a[1])
	var c := Camera3D.new(); w.add_child(c); c.current = true; c.fov = 24; var tag: String = a[1] if a.size() > 1 else "bare"
	for q: Array in [["front", Vector3(1.7, 1.5, 4.6), Vector3(0, .95, .05)], ["back", Vector3(-2.0, 1.9, -4.5), Vector3(0, .95, 0)], ["bust", Vector3(1.0, 1.8, 2.1), Vector3(0, 1.5, .05)], ["iso", Vector3(2.6, 4.2, 2.6), Vector3(0, .95, 0)]]:
		c.position = q[1]; c.look_at(q[2]); for i in 5: await process_frame
		root.get_texture().get_image().save_png("%s/s_%s_%s.png" % [a[0], tag, q[0]])
	quit()
func pose(n: Node3D, k: Lib.Kind, im: Image) -> void:
	for b: Node3D in n.get_children(): var i := Suit.which(b, k.names); if i >= 0: b.transform = Suit.bone(im, i, 0)
