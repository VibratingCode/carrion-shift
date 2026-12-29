extends SceneTree
## godot --headless --path . -s res://tools/remaster_in.gd -- <out dir> names...   Turns what Blender made (build/remaster) into what the game loads.
const RAW := "res://build/remaster/"
const FMT := (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) | (Mesh.ARRAY_CUSTOM_RG_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT)
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	for k: String in a.slice(1):
		for l in 3:
			ResourceSaver.save(sculpt(RAW + "%s_%d.bin" % [k, l]), a[0] + "/%s_%d.res" % [k, l], ResourceSaver.FLAG_COMPRESS)
		for m: String in ["n", "c"]:
			var d := FileAccess.get_file_as_bytes(RAW + "%s_%s.rgba" % [k, m])
			var s := int(sqrt(d.size() / 4.0))
			var i := Image.create_from_data(s, s, false, Image.FORMAT_RGBA8, d)
			i.generate_mipmaps()
			var e := i.compress(Image.COMPRESS_BPTC)
			if e != OK or not i.is_compressed():
				printerr("ERROR could not compress ", k, " ", e)
			ResourceSaver.save(i, a[0] + "/%s_%s.res" % [k, m], ResourceSaver.FLAG_COMPRESS)
		print("in ", k)
	quit()
func sculpt(path: String) -> ArrayMesh:
	var f := FileAccess.open(path, FileAccess.READ)
	var n := f.get_32()
	var ni := f.get_32()
	var p := f.get_buffer(n * 12).to_float32_array()
	var q := f.get_buffer(n * 12).to_float32_array()
	var b := f.get_buffer(n * 16).to_float32_array()
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	var v := PackedVector3Array(); v.resize(n)
	var nn := PackedVector3Array(); nn.resize(n)
	var u := PackedVector2Array(); u.resize(n)
	var w := PackedVector2Array(); w.resize(n)
	for i in n:
		v[i] = Vector3(p[i * 3], p[i * 3 + 1], p[i * 3 + 2])
		nn[i] = Vector3(q[i * 3], q[i * 3 + 1], q[i * 3 + 2])
		u[i] = Vector2(b[i * 4], b[i * 4 + 1])
		w[i] = Vector2(b[i * 4 + 2], b[i * 4 + 3])
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = nn; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_TEX_UV2] = w
	a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 4)
	var ix := f.get_buffer(ni * 4).to_int32_array()
	for i in range(0, ni, 3): # Blender winds them the other way
		var t := ix[i + 1]
		ix[i + 1] = ix[i + 2]
		ix[i + 2] = t
	a[Mesh.ARRAY_INDEX] = ix
	a[Mesh.ARRAY_CUSTOM1] = f.get_buffer(n * 4)
	a[Mesh.ARRAY_CUSTOM2] = f.get_buffer(n * 8).to_float32_array()
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, FMT)
	return m
