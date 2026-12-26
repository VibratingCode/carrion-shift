extends SceneTree
## Photographs every item model. godot --path . -s res://tools/sheet.gd -- <out folder>
func _init() -> void: run.call_deferred()
func run() -> void:
	var v := SubViewport.new(); v.size = Vector2i(620, 420); v.own_world_3d = true; v.msaa_3d = Viewport.MSAA_4X; root.add_child(v)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; v.add_child(c); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.13, .1, .1); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = .5; e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.glow_enabled = true; Studio.sky(e); c.environment = e
	for r in [Vector3(-.7, .6, 0), Vector3(-.2, -2.4, 0), Vector3(-1.4, 1.8, 0)]: var s := DirectionalLight3D.new(); s.rotation = r; s.light_energy = 1.3; v.add_child(s)
	var all := Arms.all(); var sheet := Image.create(620 * 4, 420 * 6, false, Image.FORMAT_RGBA8); var i := 0; await create_timer(1).timeout
	for w: Dictionary in all:
		var t0 := Time.get_ticks_msec(); var n := Arms.build(w); v.add_child(n); var ms := Time.get_ticks_msec() - t0; var s := {since = 9.0, n = 0, spin = 0.0, heat = 0.0, on = 0.0, up = 1.0, aim = 0.0, clock = 1.3}; Arms.move(n, w.id, s, .016)
		Studio.frame(c, n, w); var tris := 0
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): for q in m.mesh.get_surface_count(): tris += m.mesh.surface_get_arrays(q)[Mesh.ARRAY_INDEX].size() / 3 if m.mesh.surface_get_arrays(q)[Mesh.ARRAY_INDEX] != null else m.mesh.surface_get_arrays(q)[0].size() / 3
		v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; for k in 3: await RenderingServer.frame_post_draw
		print(w.id, " tris ", tris, " ms ", ms); var im := v.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); sheet.blit_rect(im, Rect2i(0, 0, 620, 420), Vector2i(i % 4 * 620, i / 4 * 420)); n.free(); i += 1
	sheet.save_png(OS.get_cmdline_user_args()[0] + "/items.png"); quit()
