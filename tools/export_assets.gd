extends SceneTree
## Writes every model as a .glb: monsters rigged with their clips, items in their parts. godot --headless --path . -s res://tools/export_assets.gd -- <folder>
func _init() -> void: run.call_deferred()
func save(n: Node3D, path: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir()); var d := GLTFDocument.new(); var s := GLTFState.new(); var e := d.append_from_scene(n, s)
	if e == OK: e = d.write_to_filesystem(s, path)
	print("GLB " if e == OK else "ERROR ", path.get_file(), " ", e)
func own(n: Node, r: Node) -> void: for c in n.get_children(): c.owner = r; own(c, r)
func run() -> void:
	var out := OS.get_cmdline_user_args()[0]; var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://models/meta.json"))
	var only: PackedStringArray = OS.get_cmdline_user_args()[1].split(",") if OS.get_cmdline_user_args().size() > 1 else PackedStringArray()
	for k: String in meta: if only.is_empty() or k in only: creature(k, meta[k], out + "/Models/" + ("Hero" if k in ["marine", "medic", "engineer", "quarter", "guard", "scout"] else "Monsters") + (" v17" if not only.is_empty() else ""))
	if not only.is_empty(): quit(); return
	var G := ["Sidearms", "Automatics", "Explosives", "Heavies", "Artifacts", "Turrets", "Armour"]
	for w: Dictionary in Arms.all():
		var n := Arms.build(w); root.add_child(n); Arms.move(n, w.id, {since = 9.0, n = 0, spin = 0.0, heat = 0.0, on = 0.0, up = 1.0, aim = 0.0, clock = 1.3}, .016); n.name = String(w.name).validate_node_name()
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): if m.material_override is ShaderMaterial: m.material_override = Arms.steel(Color(.5, .5, .5))
		own(n, n); save(n, "%s/Models/Items/%s/%s.glb" % [out, G[w.group], String(w.name).validate_filename()]); n.free()
	DirAccess.make_dir_recursive_absolute(out + "/Shaders/Effects"); DirAccess.make_dir_recursive_absolute(out + "/Shaders/Menus")
	var put := func(path: String, code: String) -> void: var f := FileAccess.open(path, FileAccess.WRITE); f.store_string(code); f.close()
	for k: String in Vfx.S: var n := Vfx.node(k, SphereMesh.new() if Vfx.S[k][0] == "mesh" else null); var m: ShaderMaterial = n.material_override; put.call("%s/Shaders/Effects/%s.gdshader" % [out, k], m.shader.code); n.free()
	for q in [["button", Slab.BUTTON], ["plate", Slab.PLATE], ["logo", Slab.LOGO], ["drips", Slab.DRIPS], ["splat", Slab.SPLAT], ["armoury_room", Slab.ROOM], ["blood_curtain", Ui.CURTAIN]]: put.call("%s/Shaders/Menus/%s.gdshader" % [out, q[0]], q[1])
	quit()
static func bare(src: Mesh) -> ArrayMesh: # the wear mask lives in vertex colour; other programs would paint with it
	var o := ArrayMesh.new()
	for s in src.get_surface_count():
		var a := src.surface_get_arrays(s); a[Mesh.ARRAY_COLOR] = null; o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); o.surface_set_material(s, src.surface_get_material(s))
		if src is ArrayMesh: o.surface_set_name(s, src.surface_get_name(s))
	return o
func plain(id: String, done: Dictionary) -> StandardMaterial3D:
	if done.has(id): return done[id]
	var f := Smith.fin(id); var s := StandardMaterial3D.new(); s.resource_name = id
	if f is ShaderMaterial:
		s.albedo_color = f.get_shader_parameter("base"); s.metallic = f.get_shader_parameter("metal"); s.roughness = f.get_shader_parameter("rough"); var g: Variant = f.get_shader_parameter("glow")
		if g is Color and g != Color.BLACK: s.emission_enabled = true; s.emission = g
	elif f is StandardMaterial3D: s.albedo_color = f.albedo_color; s.metallic = f.metallic; s.roughness = f.roughness; s.emission_enabled = f.emission_enabled; s.emission = f.emission
	done[id] = s; return s
func creature(k: String, o: Dictionary, dir: String) -> void:
	var src: ArrayMesh = load("res://models/%s_0.res" % k); var a := src.surface_get_arrays(0); var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]; var u2: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]; var c0: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
	var B := PackedInt32Array(); var W := PackedFloat32Array(); var C := PackedColorArray()
	for i in uv.size():
		B.append_array([roundi(uv[i].x), roundi(uv[i].y), 0, 0]); W.append_array([u2[i].x, 1 - u2[i].x, 0, 0]); var q := Vector3(c0[i * 4], c0[i * 4 + 1], c0[i * 4 + 2]) / 255.0; C.append(Color(q.x * q.x * .72, q.y * q.y * .72, q.z * q.z * .72))
	var z := []; z.resize(Mesh.ARRAY_MAX); for i in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_INDEX]: z[i] = a[i]
	var skinned := ResourceLoader.exists("res://models/%s_c.res" % k) # painted in Blender: it has a layout of its own
	if skinned:
		var fl: PackedFloat32Array = a[Mesh.ARRAY_CUSTOM2]; var U := PackedVector2Array(); U.resize(uv.size())
		for i in uv.size(): U[i] = Vector2(fl[i * 2], fl[i * 2 + 1])
		z[Mesh.ARRAY_TEX_UV] = U
	z[Mesh.ARRAY_BONES] = B; z[Mesh.ARRAY_WEIGHTS] = W; z[Mesh.ARRAY_COLOR] = C; var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, z)
	var mat := StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true; mat.roughness = .45; mesh.surface_set_material(0, mat)
	if skinned:
		var ci: Image = (load("res://models/%s_c.res" % k) as Image).duplicate(); var ni: Image = (load("res://models/%s_n.res" % k) as Image).duplicate(); ci.decompress(); ni.decompress(); ci.clear_mipmaps(); ni.clear_mipmaps(); ci.convert(Image.FORMAT_RGBA8); ni.convert(Image.FORMAT_RGBA8)
		var ai: Image = (load("res://models/%s_a.res" % k) as Image).duplicate(); ai.decompress(); ai.clear_mipmaps(); ai.convert(Image.FORMAT_R8); ai.resize(ci.get_width(), ci.get_height(), Image.INTERPOLATE_BILINEAR); var ad := ai.get_data()
		DirAccess.make_dir_recursive_absolute(dir + "/Textures"); var cd := ci.get_data(); var nd := ni.get_data(); var rd := PackedByteArray(); rd.resize(cd.size() / 4 * 3)
		for i in cd.size() / 4: rd[i * 3] = ad[i]; rd[i * 3 + 1] = nd[i * 4 + 3]; rd[i * 3 + 2] = 0 # shade in the creases, roughness, no metal
		var orm := Image.create_from_data(ci.get_width(), ci.get_height(), false, Image.FORMAT_RGB8, rd); ci.convert(Image.FORMAT_RGB8); ni.convert(Image.FORMAT_RGB8); ci.save_png("%s/Textures/%s colour.png" % [dir, k]); ni.save_png("%s/Textures/%s normal, object space.png" % [dir, k]); orm.save_png("%s/Textures/%s shade and roughness.png" % [dir, k])
		mat.vertex_color_use_as_albedo = false; z[Mesh.ARRAY_COLOR] = null; mesh = ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, z); mesh.surface_set_material(0, mat); mat.albedo_texture = ImageTexture.create_from_image(ci); mat.roughness = 1; mat.roughness_texture = ImageTexture.create_from_image(orm); mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	var r := Node3D.new(); r.name = k.capitalize(); var sk := Skeleton3D.new(); sk.name = "Skeleton3D"; r.add_child(sk); var skin := Skin.new(); var N: int = o.names.size()
	for b in N: var p := Vector3(o.piv[b][0], o.piv[b][1], o.piv[b][2]); sk.add_bone(o.names[b]); sk.set_bone_rest(b, Transform3D(Basis(), p)); skin.add_bind(b, Transform3D(Basis(), -p))
	sk.reset_bone_poses(); var mi := MeshInstance3D.new(); mi.name = "Body"; mi.mesh = mesh; mi.skin = skin; sk.add_child(mi); mi.skeleton = NodePath("..")
	if k == "marine" or k in Folk.WHO: # armour or kit, one piece per bone
		var suit := Suit.wear() if k == "marine" else Folk.wear(k); var std := {}
		for h: Node3D in suit.get_children():
			var b := Suit.which(h, o.names); var at := BoneAttachment3D.new(); at.name = "Armour_" + String(h.name); sk.add_child(at); at.bone_name = o.names[b]; var m := MeshInstance3D.new(); m.mesh = bare((h.get_node("Plates") as MeshInstance3D).mesh); m.name = "Plates_" + String(h.name); m.position = -Vector3(o.piv[b][0], o.piv[b][1], o.piv[b][2]); at.add_child(m)
			for i in m.mesh.get_surface_count(): m.mesh.surface_set_material(i, plain(m.mesh.surface_get_name(i), std))
			if h.has_node("Face0"): # the face keeps its painted colours
				var fs: ArrayMesh = (h.get_node("Face0") as MeshInstance3D).mesh; var fa := fs.surface_get_arrays(0); var fc: PackedByteArray = fa[Mesh.ARRAY_CUSTOM0]; var FC := PackedColorArray()
				for i in fa[Mesh.ARRAY_VERTEX].size(): var q := Vector3(fc[i * 4], fc[i * 4 + 1], fc[i * 4 + 2]) / 255.0; FC.append(Color(q.x * q.x, q.y * q.y, q.z * q.z))
				var fz := []; fz.resize(Mesh.ARRAY_MAX); for i in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_INDEX]: fz[i] = fa[i]
				fz[Mesh.ARRAY_COLOR] = FC; var fm := ArrayMesh.new(); fm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, fz); var ft := StandardMaterial3D.new(); ft.vertex_color_use_as_albedo = true; ft.roughness = .55; fm.surface_set_material(0, ft); var fi := MeshInstance3D.new(); fi.name = "Face"; fi.mesh = fm; fi.position = m.position; at.add_child(fi)
		suit.free()
	var im: Image = (load("res://models/%s_bones.res" % k) as Texture2D).get_image(); var lib := AnimationLibrary.new()
	for n: String in o.clips:
		var an := Animation.new(); var f0 := int(o.clips[n][0]); var fn := int(o.clips[n][1]); var loop := n in ["idle", "walk"]; an.length = fn / 24.0 if loop else (fn - 1) / 24.0; an.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
		for b in N:
			var tp := an.add_track(Animation.TYPE_POSITION_3D); an.track_set_path(tp, "Skeleton3D:" + o.names[b]); var tr := an.add_track(Animation.TYPE_ROTATION_3D); an.track_set_path(tr, "Skeleton3D:" + o.names[b]); var p := Vector3(o.piv[b][0], o.piv[b][1], o.piv[b][2])
			for f in fn + (1 if loop else 0):
				var y := f0 + f % fn; var x := im.get_pixel(b * 3, y); var g := im.get_pixel(b * 3 + 1, y); var h := im.get_pixel(b * 3 + 2, y); var m := Transform3D(Basis(Vector3(x.r, g.r, h.r), Vector3(x.g, g.g, h.g), Vector3(x.b, g.b, h.b)), Vector3(x.a, g.a, h.a))
				an.position_track_insert_key(tp, f / 24.0, m * p); an.rotation_track_insert_key(tr, f / 24.0, m.basis.orthonormalized().get_rotation_quaternion())
		lib.add_animation(n, an)
	var ap := AnimationPlayer.new(); ap.name = "AnimationPlayer"; ap.add_animation_library("", lib); r.add_child(ap); root.add_child(r); own(r, r); save(r, "%s/%s.glb" % [dir, k.capitalize()]); r.free()
