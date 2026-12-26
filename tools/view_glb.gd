extends SceneTree
## Loads exported .glb files back and photographs them mid-animation. godot --path . -s res://tools/view_glb.gd -- <assets folder> <out png>
func _init() -> void: run.call_deferred()
func files(d: String) -> Array:
	var o := []
	for f in DirAccess.get_files_at(d): o.append(d + "/" + f)
	for q in DirAccess.get_directories_at(d): o.append_array(files(d + "/" + q))
	return o
func run() -> void:
	var a := OS.get_cmdline_user_args(); var L := files(a[0] + "/Models"); var S := 240 if L.size() > 12 else 460; var v := SubViewport.new(); v.size = Vector2i(S, S); v.own_world_3d = true; root.add_child(v); var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; v.add_child(c)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.3, .3, .33); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; c.environment = e; var s := DirectionalLight3D.new(); s.rotation = Vector3(-.7, .6, 0); s.light_energy = 2; v.add_child(s)
	var im := Image.create(S * (9 if S < 300 else 5), S * ceili(L.size() / (9.0 if S < 300 else 5.0)), false, Image.FORMAT_RGBA8); var i := 0
	for f: String in L:
		var d := GLTFDocument.new(); var st := GLTFState.new(); if d.append_from_file(f, st) != OK: print("ERROR ", f); continue
		var n: Node3D = d.generate_scene(st); v.add_child(n); var p: AnimationPlayer = n.find_child("AnimationPlayer", true, false); if p: p.play(a[2] if a.size() > 2 else "walk"); p.seek(.4, true)
		await process_frame; var b := AABB(); var first := true
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): var q := m.global_transform * m.get_aabb(); b = q if first else b.merge(q); first = false; var sm := m.mesh.surface_get_material(0) as StandardMaterial3D; if p and sm: sm.vertex_color_use_as_albedo = true
		var h := b.get_center(); c.size = b.size.length() * .95; c.position = h + Vector3(1, .6, 1.4).normalized() * 12; c.look_at(h); v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; for k in 2: await RenderingServer.frame_post_draw
		var g := v.get_texture().get_image(); g.convert(Image.FORMAT_RGBA8); im.blit_rect(g, Rect2i(0, 0, S, S), Vector2i(i % (9 if S < 300 else 5) * S, i / (9 if S < 300 else 5) * S)); i += 1; print(f.get_file(), " clips ", p.get_animation_list() if p else []); n.free()
	im.save_png(a[1]); quit()
