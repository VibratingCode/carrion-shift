extends SceneTree
## Product shots: view.gd -- <out dir> ids...   Two angles each, like holding it up to the light.
func _init() -> void: go.call_deferred()
func go() -> void:
	var a := OS.get_cmdline_user_args(); root.size = Vector2i(1500, 1000); root.msaa_3d = Viewport.MSAA_4X
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.055, .055, .065); e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.ambient_light_energy = .5; e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.glow_enabled = true; e.glow_intensity = .5; e.glow_hdr_threshold = 1.2; Studio.sky(e); e.ssao_enabled = true; e.ssao_radius = .04
	var we := WorldEnvironment.new(); we.environment = e; root.add_child(we); var c := Camera3D.new(); c.near = .02; c.fov = 28; root.add_child(c)
	for r in [[Vector3(-.7, 1.0, 0), 1.3], [Vector3(-.3, -2.2, 0), .8], [Vector3(-1.2, 2.6, 0), 1.0]]: var s := DirectionalLight3D.new(); s.rotation = r[0]; s.light_energy = r[1]; root.add_child(s)
	for id in a.slice(1):
		var t := Time.get_ticks_msec(); var w := Arms.find(id); var n := Arms.build(w); t = Time.get_ticks_msec() - t; root.add_child(n); Arms.move(n, id, {since = 9.0, n = 0, spin = 0.0, heat = 0.0, on = 0.0, up = 1.0, aim = 0.0, clock = 1.3}, .016)
		var tri := 0; var parts := 0; for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): parts += 1; for s in m.mesh.get_surface_count(): var ar := m.mesh.surface_get_arrays(s); tri += (ar[Mesh.ARRAY_INDEX].size() if ar[Mesh.ARRAY_INDEX] else ar[0].size()) / 3
		var b := Studio.bounds(n); var g := Vector3.ONE * n.scale.x; var mid := b.get_center() * g; print("%s  %d ms  %d triangles  %d draws  size %s tip %.2f" % [id, t, tri, parts, b.size, n.get_meta("tip")])
		var far := maxf(b.size.z * 1.0, b.size.y * 1.5) * g.x * 1.62; var im := Image.create(1500, 2000, false, Image.FORMAT_RGB8)
		for v in 2:
			c.position = mid + (Vector3(-.93, .3, .28) if v == 0 else Vector3(.62, .42, -.72)).normalized() * far * (1.0 if v == 0 else .92); c.look_at(mid); for k in 5: await process_frame
			await RenderingServer.frame_post_draw; var s := root.get_texture().get_image(); s.convert(Image.FORMAT_RGB8); im.blit_rect(s, Rect2i(0, 0, 1500, 1000), Vector2i(0, v * 1000))
		im.save_jpg(a[0] + "/arms_" + id + ".jpg", .9); n.free()
	quit()
