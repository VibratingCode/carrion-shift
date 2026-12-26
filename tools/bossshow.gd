extends SceneTree
## Photographs sculpts in every clip. godot --path . -s res://tools/bossshow.gd -- <out folder> kind,kind [yaw]
func _init() -> void: run.call_deferred()
func run() -> void:
	var a := OS.get_cmdline_user_args(); var v := SubViewport.new(); v.size = Vector2i(560, 520); v.own_world_3d = true; v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(v); var c := Camera3D.new(); c.fov = 30; v.add_child(c)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.09, .075, .075); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.6, .6, .7); e.ambient_light_energy = .5; e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.glow_enabled = true; c.environment = e
	for r in [[Vector3(-.7, .6, 0), 2.0, Color(1, .92, .82)], [Vector3(-.3, 2.6, 0), 2.6, Color(1, .3, .2)], [Vector3(-.4, -1.4, 0), .8, Color(.5, .7, 1)]]: var s := DirectionalLight3D.new(); s.rotation = r[0]; s.light_energy = r[1]; s.light_color = r[2]; s.shadow_enabled = r[1] == 2.0; v.add_child(s)
	var lib := Lib.new(); v.add_child(lib); await create_timer(.5).timeout; var yaw := float(a[2]) if a.size() > 2 else .5
	for n: String in a[1].split(","):
		var k: Lib.Kind = lib.kinds[n]; var h: float = k.meta.h; var sheet := Image.create(560 * 5, 520 * 2, false, Image.FORMAT_RGBA8); var i := 0
		for q in [["idle", .1, yaw], ["idle", .5, yaw + PI], ["walk", .2, yaw], ["walk", .7, yaw + .8], ["atk", .33, yaw], ["atk", .52, yaw], ["two", .33, yaw], ["two", .52, yaw], ["die", .45, yaw], ["die", 1.0, yaw]]:
			lib.begin(); lib.put(k, true, Transform3D(Basis(Vector3.UP, q[2]), Vector3()), Lib.frame(q[0], q[1]), 0, 0, 0, .15 if i > 7 else 0.0, 0); lib.finish()
			var far := h * (3.4 if n in ["maw", "firstborn"] else 2.7); c.position = Vector3(0, h * .75, far); c.look_at(Vector3(0, h * .48, 0))
			for w in 2: await RenderingServer.frame_post_draw
			var im := v.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); sheet.blit_rect(im, Rect2i(0, 0, 560, 520), Vector2i(i % 5 * 560, i / 5 * 520)); i += 1
		sheet.save_jpg(a[0] + "/boss_%s.jpg" % n, .88)
	quit()
