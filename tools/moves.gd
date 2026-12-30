extends SceneTree
## moves.gd -- <out dir> <models dir> <tag> names...   Creatures walking, striking, dying, with limbs gone, and as they are drawn from further off. Muted by the caller.
func _init() -> void: go.call_deferred()
func go() -> void:
	var a := OS.get_cmdline_user_args(); root.size = Vector2i(900, 900); root.msaa_3d = Viewport.MSAA_4X
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.05, .05, .06); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.5, .5, .56); e.ambient_light_energy = .55; e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.tonemap_exposure = 1.25; e.ssao_enabled = true
	var we := WorldEnvironment.new(); we.environment = e; root.add_child(we); var c := Camera3D.new(); c.near = .02; c.fov = 30; root.add_child(c)
	for r in [[Vector3(-.75, .7, 0), 1.7, Color(1, .95, .88)], [Vector3(-.2, -2.3, 0), 1.3, Color(.6, .75, 1)], [Vector3(-1.2, 2.6, 0), .5, Color.WHITE]]: var s := DirectionalLight3D.new(); s.rotation = r[0]; s.light_energy = r[1]; s.light_color = r[2]; s.shadow_enabled = r[1] > 1; root.add_child(s)
	var lib := Lib.new(); root.add_child(lib); await process_frame
	for id: String in a.slice(3):
		var k: Lib.Kind = lib.kinds[id]; var mt: ShaderMaterial = k.mat
		if FileAccess.file_exists(a[1] + "/%s_n.res" % id): mt.set_shader_parameter("worn", true); for m in ["n", "c", "a"]: mt.set_shader_parameter("worn_" + m, ImageTexture.create_from_image(load(a[1] + "/%s_%s.res" % [id, m])))
		var im := Image.create(3600, 2700, false, Image.FORMAT_RGB8); k.hi.mm.mesh = load(a[1] + "/%s_0.res" % id)
		var b := k.hi.mm.mesh.get_aabb(); var mid := Vector3(0, b.size.y * .5, 0); var i := 0
		# what is drawn: clip, how far into it, the side he is seen from, limbs gone, which body (0 full, 1 middle, 2 light)
		for q in [["walk", .15, 1, 0, 0], ["walk", .55, 1, 0, 0], ["walk", .85, -1, 0, 0], ["atk", .2, 1, 0, 0], ["atk", .5, 1, 0, 0], ["atk", .75, 1, 0, 0], ["die", .35, 1, 0, 0], ["die", .98, 1, 0, 0], ["walk", .3, 1, (1 << 5) | (1 << 6), 0], ["walk", .3, 1, (1 << 2) | (1 << 3), 0], ["idle", .2, 1, 0, 1], ["idle", .2, 1, 0, 2]]:
			c.position = mid + Vector3(.6, .3, q[2]).normalized() * b.size.length() * 2.0; c.look_at(mid)
			for z in 3: lib.begin(); lib.near = 99.0 if q[4] == 0 else .01; lib.eye = c.position; lib.put(k, q[4] < 2, Transform3D(), Lib.frame(q[0], q[1]) if q[0] != "die" else k.meta.clips.die[0] + q[1] * (k.meta.clips.die[1] - 1), q[3]); lib.finish(); await process_frame
			await RenderingServer.frame_post_draw; var s := root.get_texture().get_image(); s.convert(Image.FORMAT_RGB8); im.blit_rect(s, Rect2i(0, 0, 900, 900), Vector2i(i % 4 * 900, i / 4 * 900)); i += 1
		im.save_jpg(a[0] + "/moves_%s_%s.jpg" % [id, a[2]], .92); print("shot ", id)
	quit()
