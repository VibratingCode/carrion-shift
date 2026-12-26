extends SceneTree
## Offline tool: turns the baked sculpts, the Last Orbit alien and its guns into compact resources.
## godot --headless --path . -s res://scripts/build_assets.gd -- <path to viewmodel.glb>
const RAW := "tools/bake/raw/"
const FMT := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
const FMT1 := FMT | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) # the second one says what the skin is made of
func _init() -> void:
	run.call_deferred()
func run() -> void:
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(RAW + "meta.json"))
	var only := ""
	for q in OS.get_cmdline_user_args():
		if q.begins_with("only="): only = q.substr(5)
	for n: String in meta:
		if only != "" and n not in only.split(","): continue
		var m: Dictionary = meta[n]
		for l in 3:
			if FileAccess.file_exists("%s%s_%d.bin" % [RAW, n, l]): ResourceSaver.save(sculpt("%s%s_%d.bin" % [RAW, n, l]), "res://models/%s_%d.res" % [n, l], ResourceSaver.FLAG_COMPRESS)
		var t := FileAccess.get_file_as_bytes(RAW + n + ".tex")
		ResourceSaver.save(ImageTexture.create_from_image(Image.create_from_data(m.names.size() * 3, int(m.frames), false, Image.FORMAT_RGBAF, t)), "res://models/%s_bones.res" % n, ResourceSaver.FLAG_COMPRESS)
	for n in only.split(",", false): # faces are plain meshes without bones of their own
		if n.begins_with("face_"): for l in 2: ResourceSaver.save(sculpt("%s%s_%d.bin" % [RAW, n, l]), "res://models/%s_%d.res" % [n, l], ResourceSaver.FLAG_COMPRESS)
	var f := FileAccess.open("res://models/meta.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(meta))
	f.close()
	var a := OS.get_cmdline_user_args()
	if a.size() > 0 and only == "": guns(a[0])
	quit()
func sculpt(path: String) -> ArrayMesh:
	var f := FileAccess.open(path, FileAccess.READ)
	var n := f.get_32()
	var ni := f.get_32()
	var p := f.get_buffer(n * 12).to_float32_array()
	var q := f.get_buffer(n * 12).to_float32_array()
	var b := f.get_buffer(n * 16).to_float32_array()
	var c := f.get_buffer(n * 4)
	var ix := f.get_buffer(ni * 4).to_int32_array()
	var stuff := f.get_buffer(n * 4)
	var v := PackedVector3Array(); v.resize(n)
	var nn := PackedVector3Array(); nn.resize(n)
	var u := PackedVector2Array(); u.resize(n)
	var w := PackedVector2Array(); w.resize(n)
	for i in n:
		v[i] = Vector3(p[i * 3], p[i * 3 + 1], p[i * 3 + 2])
		nn[i] = Vector3(q[i * 3], q[i * 3 + 1], q[i * 3 + 2])
		u[i] = Vector2(b[i * 4], b[i * 4 + 1])
		w[i] = Vector2(b[i * 4 + 2], b[i * 4 + 3])
	return pack(v, nn, u, w, c, ix, stuff)
func pack(v: PackedVector3Array, n: PackedVector3Array, u: PackedVector2Array, w: PackedVector2Array, c: PackedByteArray, ix: PackedInt32Array, stuff := PackedByteArray()) -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_TEX_UV2] = w; a[Mesh.ARRAY_CUSTOM0] = c; a[Mesh.ARRAY_INDEX] = ix
	var rich := stuff.size() == v.size() * 4 and stuff.count(0) < stuff.size()
	if rich: a[Mesh.ARRAY_CUSTOM1] = stuff
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, FMT1 if rich else FMT)
	print("  mesh ", v.size(), " verts ", ix.size() / 3, " tris ", m.get_aabb())
	return m
## Quadric decimation through the importer's own LOD builder; returns the level nearest the target.
func thin(arr: Array, target: int) -> PackedInt32Array:
	var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	if ix.size() / 3 <= target: return ix
	var s := []; s.resize(Mesh.ARRAY_MAX)
	s[Mesh.ARRAY_VERTEX] = arr[Mesh.ARRAY_VERTEX]; s[Mesh.ARRAY_NORMAL] = arr[Mesh.ARRAY_NORMAL]; s[Mesh.ARRAY_INDEX] = ix
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, s)
	im.generate_lods(60, 25, [])
	var best := ix
	for l in im.get_surface_lod_count(0):
		var k := im.get_surface_lod_indices(0, l)
		if absi(k.size() / 3 - target) < absi(best.size() / 3 - target): best = k
	return best
func load_glb(path: String) -> Node:
	var d := GLTFDocument.new(); var s := GLTFState.new()
	var e := d.append_from_file(path, s)
	if e != OK: push_error("glb %s %d" % [path, e]); return null
	var r := d.generate_scene(s)
	root.add_child(r)
	return r
func part_of(n: String) -> int:
	if n in ["Neck", "Head"]: return 1
	var side := 1 if n.ends_with("R") else 0
	for k in ["Thigh", "Shin", "Foot", "Toes"]: if n.begins_with(k): return 4 + side
	if n in ["Hips", "Spine", "Chest"]: return 0
	return 2 + side
func visitor() -> Dictionary:
	print("grey")
	var r := load_glb(ProjectSettings.globalize_path("res://tools/visitor.glb"))
	var sk: Skeleton3D = r.find_children("*", "Skeleton3D", true, false)[0]
	var ap: AnimationPlayer = r.find_children("*", "AnimationPlayer", true, false)[0]
	var nb := sk.get_bone_count()
	sk.reset_bone_poses()
	await process_frame
	var inv := []
	for b in nb: inv.append(sk.get_bone_global_rest(b).affine_inverse())
	var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array(); var w := PackedVector2Array(); var c := PackedByteArray(); var ix := PackedInt32Array()
	for m: MeshInstance3D in r.find_children("*", "MeshInstance3D", true, false):
		if String(m.name).contains("Glass"): continue
		var skin := m.skin
		var map := []
		if skin:
			for i in skin.get_bind_count(): map.append(sk.find_bone(skin.get_bind_name(i)) if skin.get_bind_name(i) != &"" else skin.get_bind_bone(i))
		var hand := sk.find_bone("HandR")
		var xf := Transform3D.IDENTITY
		if skin == null: xf = sk.global_transform.affine_inverse() * m.global_transform
		for s in m.mesh.get_surface_count():
			var a := m.mesh.surface_get_arrays(s)
			var mt: BaseMaterial3D = m.get_active_material(s)
			if mt.transparency != 0 or mt.resource_name == "Glass": continue
			var base := v.size()
			var V: PackedVector3Array = a[0]; var N: PackedVector3Array = a[1]
			var K: Variant = a[Mesh.ARRAY_COLOR]
			var per := 0
			if skin: per = (a[Mesh.ARRAY_BONES] as PackedInt32Array).size() / V.size()
			var glow: float = {"Eye": .5, "Plasma": 1.0}.get(mt.resource_name, 0.0)
			for i in V.size():
				var b0 := hand; var b1 := hand; var w0 := 1.0; var w1 := 0.0
				var p := V[i]; var q := N[i]
				if skin:
					w0 = 0.0
					for j in per:
						var bw: float = a[Mesh.ARRAY_WEIGHTS][i * per + j]
						var bb: int = map[a[Mesh.ARRAY_BONES][i * per + j]]
						if bw > w0: b1 = b0; w1 = w0; b0 = bb; w0 = bw
						elif bw > w1: b1 = bb; w1 = bw
					if w1 <= 0.0: b1 = b0
				else:
					p = xf * p; q = (xf.basis * q).normalized()
				v.append(p); n.append(q); u.append(Vector2(b0, b1)); w.append(Vector2(w0 / maxf(w0 + w1, .001), 1.0 - mt.roughness))
				var col: Color = mt.albedo_color
				if K != null and mt.resource_name not in ["Eye", "Plasma"]: col = col * (K as PackedColorArray)[i]
				if glow > 0: col = Color(1, .3, .05) if mt.resource_name == "Eye" else Color(.3, 1, .35)
				for e in 3: c.append(int(clampf(sqrt(maxf(0, col[e])), 0, 1) * 255))
				c.append(int(glow * 255))
			for i in thin(a, int((a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3.0 * .6)): ix.append(base + i)
	ResourceSaver.save(pack(v, n, u, w, c, ix), "res://models/grey_0.res", ResourceSaver.FLAG_COMPRESS)
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[0] = v; arr[1] = n; arr[Mesh.ARRAY_INDEX] = ix
	ResourceSaver.save(pack(v, n, u, w, c, thin(arr, 14000)), "res://models/grey_1.res", ResourceSaver.FLAG_COMPRESS)
	var F := PackedFloat32Array(); F.resize(128 * nb * 12)
	for clip in [["Ready", 0, 40, true], ["Stalk", 40, 40, true], ["Fire", 80, 24, false], ["Fall", 104, 24, false]]:
		var an := ap.get_animation(clip[0])
		ap.play(clip[0])
		for i in clip[2]:
			ap.seek(an.length * i / (float(clip[2]) if clip[3] else clip[2] - 1.0), true)
			for b in nb:
				var t: Transform3D = sk.get_bone_global_pose(b) * inv[b]
				var o: int = ((clip[1] + i) * nb + b) * 12
				for e in 3:
					F[o + e * 4] = t.basis.x[e]; F[o + e * 4 + 1] = t.basis.y[e]; F[o + e * 4 + 2] = t.basis.z[e]; F[o + e * 4 + 3] = t.origin[e]
	ResourceSaver.save(ImageTexture.create_from_image(Image.create_from_data(nb * 3, 128, false, Image.FORMAT_RGBAF, F.to_byte_array())), "res://models/grey_bones.res", ResourceSaver.FLAG_COMPRESS)
	var d := {names = [], parents = [], piv = [], cen = [], part = [], h = 1.45, frames = 128}
	for b in nb:
		var o := sk.get_bone_global_rest(b).origin
		d.names.append(sk.get_bone_name(b)); d.parents.append(sk.get_bone_parent(b)); d.piv.append([o.x, o.y, o.z]); d.cen.append([o.x, o.y, o.z]); d.part.append(part_of(sk.get_bone_name(b)))
	r.free()
	return d
func guns(path: String) -> void:
	print("guns ", path)
	var r := load_glb(path)
	if r == null: return
	for g in ["Pistol", "Shotgun", "Rifle", "RayGun"]:
		var node := r.find_child(g, true, false) as Node3D
		if node == null: print("missing ", g); continue
		var by := {}
		var inv := node.global_transform.affine_inverse()
		for m: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
			if m.skin: continue
			for s in m.mesh.get_surface_count():
				var a := m.mesh.surface_get_arrays(s)
				if (a[0] as PackedVector3Array).size() < 3: continue
				var mt := m.get_active_material(s) as BaseMaterial3D
				if mt == null or mt.transparency != 0: continue
				if not by.has(mt): by[mt] = [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedInt32Array()]
				var o: Array = by[mt]; var base: int = o[0].size()
				var V: PackedVector3Array = a[0]; var x: Transform3D = inv * m.global_transform
				var ix: PackedInt32Array = thin(a, maxi(80, int((a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3.0 * .12)))
				var re := {}
				for i in ix:
					if not re.has(i):
						re[i] = base + re.size()
						o[0].append(x * V[i]); o[1].append((x.basis * a[1][i]).normalized())
						o[2].append(a[Mesh.ARRAY_COLOR][i] if a[Mesh.ARRAY_COLOR] != null else Color.WHITE)
					o[3].append(re[i])
		var out := ArrayMesh.new(); var tris := 0
		for mt: BaseMaterial3D in by:
			var o: Array = by[mt]; var a := []; a.resize(Mesh.ARRAY_MAX)
			a[0] = o[0]; a[1] = o[1]; a[Mesh.ARRAY_COLOR] = o[2]; a[Mesh.ARRAY_INDEX] = o[3]; tris += o[3].size() / 3
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			var k := StandardMaterial3D.new()
			k.vertex_color_use_as_albedo = true; k.albedo_color = mt.albedo_color; k.metallic = mt.metallic; k.roughness = mt.roughness
			if mt.albedo_texture:
				var im := mt.albedo_texture.get_image()
				if im.is_compressed(): im.decompress()
				im.resize(1, 1, Image.INTERPOLATE_LANCZOS); k.albedo_color = mt.albedo_color * im.get_pixel(0, 0)
			if mt.emission_enabled: k.emission_enabled = true; k.emission = mt.emission; k.emission_energy_multiplier = 2.0
			out.surface_set_material(out.get_surface_count() - 1, k)
		print(g, " tris ", tris, " surfaces ", out.get_surface_count(), " ", out.get_aabb())
		ResourceSaver.save(out, "res://models/gun_%s.res" % g.to_lower(), ResourceSaver.FLAG_COMPRESS)
