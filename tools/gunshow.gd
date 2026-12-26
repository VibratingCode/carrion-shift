extends SceneTree
## Side portraits of the guns. godot -s tools/gunshow.gd -- out_dir id id ...
func _initialize() -> void: run()
func run() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args(); var out := a[0]; root.size = Vector2i(900, 460)
	var w := Node3D.new(); root.add_child(w); var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.13, .14, .16); Studio.sky(e); e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.ambient_light_energy = .5; e.tonemap_mode = Environment.TONE_MAPPER_FILMIC; e.glow_enabled = true; e.glow_intensity = .35; we.environment = e; w.add_child(we)
	var l := DirectionalLight3D.new(); w.add_child(l); l.rotation = Vector3(-.9, -2.0, 0); l.light_energy = 1.6
	var l2 := DirectionalLight3D.new(); w.add_child(l2); l2.rotation = Vector3(-.2, -.9, 0); l2.light_energy = .5; l2.light_color = Color(.7, .8, 1)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; w.add_child(c); c.current = true
	for id in a.slice(1):
		var g := Arms.find(id); var n := Arms.build(g); w.add_child(n); await process_frame
		Arms.move(n, id, {since = 9.0, n = 1, spin = 0.0, heat = 0.0, on = 0.0, clock = 1.0}, .01)
		var b := Studio.bounds(n); var mid := n.global_transform * b.get_center(); c.size = maxf(b.size.z * n.scale.x * .56, b.size.y * n.scale.x * 1.15); c.position = mid + Vector3(3, .9, 1.0); c.look_at(mid)
		var tris := 0
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): for s in m.mesh.get_surface_count(): var q := m.mesh.surface_get_arrays(s); tris += (q[Mesh.ARRAY_INDEX].size() if q[Mesh.ARRAY_INDEX] != null else q[0].size()) / 3
		for i in 4: await process_frame
		root.get_texture().get_image().save_png(out + "/m_" + id + ".png"); print("%s tris %d tip %s" % [id, tris, n.get_meta("tip", 0)]); n.queue_free(); await process_frame
	quit()
