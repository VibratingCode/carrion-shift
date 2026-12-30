extends SceneTree
## beasts.gd -- <out dir> <models dir> <tag> names...   Holds creatures up to the light: whole body, back, and close to the head. Muted by the caller.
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
		var im := Image.create(2700, 900, false, Image.FORMAT_RGB8)
		k.hi.mm.mesh = load(a[1] + "/%s_0.res" % id); var b := k.hi.mm.mesh.get_aabb(); var eye := Vector3(0, b.end.y - b.size.y * .13, b.end.z * .6)
		if k.meta.has("eyes") and not k.meta.eyes.is_empty(): eye = Vector3(k.meta.eyes[0][0] * .3, k.meta.eyes[0][1], k.meta.eyes[0][2])
		for v in 3:
			var mid := b.get_center(); var far := b.size.length() * 1.75; c.position = mid + Vector3([.55, -.6, .45][v], .25, [1, -1, 1][v]).normalized() * far; c.look_at(mid)
			if v == 2: c.position = eye + Vector3(.5, .12, 1).normalized() * maxf(b.size.y * .72, .5); c.look_at(eye)
			for i in 3: lib.begin(); lib.near = 99; lib.put(k, true, Transform3D(), Lib.frame("idle", .2), 0); lib.finish(); await process_frame
			await RenderingServer.frame_post_draw; var s := root.get_texture().get_image(); s.convert(Image.FORMAT_RGB8); im.blit_rect(s, Rect2i(0, 0, 900, 900), Vector2i(v * 900, 0))
		im.save_jpg(a[0] + "/beast_%s_%s.jpg" % [id, a[2]], .92); print("shot ", id)
	quit()
