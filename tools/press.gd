extends SceneTree
## godot --headless --path . -s res://tools/press.gd -- <out dir> names...   Packs what remaster_in.gd and bake_suit.gd made into less room:
## points in the order they are drawn and stored in 16 bits, colour in four bits a pixel, and the shade in the creases in a picture of its own.
const RAW := "res://build/remaster/"
const FMT := (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) | (Mesh.ARRAY_CUSTOM_RG_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT)
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	for k: String in a.slice(1):
		if k.ends_with("_kit") or k.ends_with("_suit"):
			kit(k, a[0])
			continue
		for l in 3:
			var p := "res://models/%s_%d.res" % [k, l]
			if ResourceLoader.exists(p):
				ResourceSaver.save(squeeze(load(p)), a[0] + "/%s_%d.res" % [k, l], ResourceSaver.FLAG_COMPRESS)
		var raw := RAW + "%s_c.rgba" % k
		if ResourceLoader.exists("res://models/%s_c.res" % k) and FileAccess.file_exists(raw):
			paint(k, FileAccess.get_file_as_bytes(raw), a[0])
		print("pressed ", k)
	quit()
func paint(k: String, d: PackedByteArray, out: String) -> void:
	var s := int(sqrt(d.size() / 4.0))
	var i := Image.create_from_data(s, s, false, Image.FORMAT_RGBA8, d)
	var c: Image = i.duplicate()
	c.convert(Image.FORMAT_RGB8)
	c.generate_mipmaps()
	var e := c.compress(Image.COMPRESS_S3TC)
	var shade := PackedByteArray(); shade.resize(s * s)
	for n in s * s: shade[n] = d[n * 4 + 3]
	var o := Image.create_from_data(s, s, false, Image.FORMAT_R8, shade)
	o.resize(s / 2, s / 2, Image.INTERPOLATE_BILINEAR)
	o.generate_mipmaps()
	var f := o.compress_from_channels(Image.COMPRESS_S3TC, Image.USED_CHANNELS_R)
	if e != OK or f != OK or c.get_format() != Image.FORMAT_DXT1 or o.get_format() != Image.FORMAT_RGTC_R:
		printerr("ERROR could not press ", k, " ", e, " ", f, " ", c.get_format(), " ", o.get_format())
		return
	ResourceSaver.save(c, out + "/%s_c.res" % k, ResourceSaver.FLAG_COMPRESS)
	ResourceSaver.save(o, out + "/%s_a.res" % k, ResourceSaver.FLAG_COMPRESS)
func kit(k: String, out: String) -> void:
	var n: Node = (load("res://models/%s.scn" % k) as PackedScene).instantiate()
	var done := {}
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if not done.has(m.mesh): done[m.mesh] = squeeze(m.mesh)
		m.mesh = done[m.mesh]
	var p := PackedScene.new()
	p.pack(n)
	ResourceSaver.save(p, out + "/%s.scn" % k, ResourceSaver.FLAG_COMPRESS)
	print("pressed ", k)
	n.free()
## The same triangles and the same smaller versions of itself for far away.
func squeeze(m: ArrayMesh) -> ArrayMesh:
	var out := ArrayMesh.new()
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s)
		var n: int = (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var lods := {}
		var q: Dictionary = m.get("_surfaces")[s]
		var L: Array = q.get("lods", [])
		for i in range(0, L.size(), 2):
			var by: PackedByteArray = L[i + 1]
			var w := PackedInt32Array()
			if n <= 65536:
				w.resize(by.size() / 2)
				for j in w.size(): w[j] = by.decode_u16(j * 2)
			else: w = by.to_int32_array()
			lods[L[i]] = w
		if lods.is_empty():
			var bare := []; bare.resize(Mesh.ARRAY_MAX); bare[Mesh.ARRAY_VERTEX] = a[Mesh.ARRAY_VERTEX]; bare[Mesh.ARRAY_INDEX] = ix
			var st := SurfaceTool.new(); st.create_from_arrays(bare); st.optimize_indices_for_cache(); ix = st.commit_to_arrays()[Mesh.ARRAY_INDEX]
		var to := PackedInt32Array(); to.resize(n); to.fill(-1)
		var back := PackedInt32Array()
		ix = renumber(ix, to, back)
		for e: float in lods: lods[e] = renumber(lods[e], to, back)
		var b := a.duplicate()
		b[Mesh.ARRAY_INDEX] = ix
		for c in Mesh.ARRAY_INDEX:
			if a[c] == null: continue
			if a[c] is PackedByteArray:
				b[c] = order((a[c] as PackedByteArray).to_int32_array(), back, 1).to_byte_array()
			elif a[c] is PackedFloat32Array:
				b[c] = order(a[c], back, a[c].size() / n)
				if c == Mesh.ARRAY_CUSTOM2: # places in the picture: an eighth of a pixel is plenty
					for j in b[c].size(): b[c][j] = roundf(b[c][j] * 16384.0) / 16384.0
			else: b[c] = order(a[c], back, 1)
		var f: int = m.surface_get_format(s) & (0xFFF << Mesh.ARRAY_FORMAT_CUSTOM_BASE)
		out.add_surface_from_arrays(m.surface_get_primitive_type(s), b, [], lods, f | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		out.surface_set_name(s, m.surface_get_name(s))
		out.surface_set_material(s, m.surface_get_material(s))
	return out
func renumber(ix: PackedInt32Array, to: PackedInt32Array, back: PackedInt32Array) -> PackedInt32Array:
	var o := PackedInt32Array(); o.resize(ix.size())
	for i in ix.size():
		var v := ix[i]
		if to[v] < 0:
			to[v] = back.size()
			back.append(v)
		o[i] = to[v]
	return o
func order(src: Variant, back: PackedInt32Array, wide: int) -> Variant:
	var d: Variant = src.duplicate(); d.resize(back.size() * wide)
	for i in back.size():
		for j in wide: d[i * wide + j] = src[back[i] * wide + j]
	return d
