extends SceneTree
## Both ways out, muted. rideshow.gd -- <out dir>
func _init() -> void: go.call_deferred()
func go() -> void:
	var a := OS.get_cmdline_user_args(); root.size = Vector2i(1500, 900); root.msaa_3d = Viewport.MSAA_4X; var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.09, .09, .1); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.6, .65, .75); e.ambient_light_energy = .5; e.tonemap_mode = Environment.TONE_MAPPER_ACES
	var we := WorldEnvironment.new(); we.environment = e; root.add_child(we); var c := Camera3D.new(); c.fov = 32; root.add_child(c)
	for r in [[Vector3(-.7, .6, 0), 1.4], [Vector3(-.3, -2.2, 0), .7]]: var s := DirectionalLight3D.new(); s.rotation = r[0]; s.light_energy = r[1]; root.add_child(s)
	for id in ["truck", "bird"]:
		var n := Rides.technical() if id == "truck" else Rides.bird(); root.add_child(n); var k := 9.5 if id == "truck" else 14.0
		for v in 3:
			c.position = Vector3(0, 1.4, -.5 if id == "truck" else -1.5) + [Vector3(.8, .3, .8), Vector3(.9, .45, -.75), Vector3(.62, .1, .2)][v].normalized() * k * [1, 1, .55][v]; c.look_at(Vector3(0, 1.2 if id == "truck" else 1.7, -.3 if id == "truck" else -1.5 * float(v < 2))); for i in 4: await process_frame
			await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/show_%s_%d.png" % [a[0], id, v])
		n.free()
	quit()
