extends SceneTree
## Presses the marine's armour, or a crew member's kit, into one mesh per bone, with levels of detail.
## godot -s tools/bake_suit.gd [-- medic|engineer|quarter|guard|scout] (needs a window for lettering)
func _initialize() -> void: run()
func gather(n: Node3D, x: Transform3D, by: Dictionary, names: Dictionary) -> void:
	for c: Node3D in n.get_children():
		var t := x * c.transform
		if c is MeshInstance3D:
			var id: String = names[c.material_override]; if not by.has(id): by[id] = []
			for s in c.mesh.get_surface_count(): by[id].append([c.mesh, s, t])
		gather(c, t, by, names)
func run() -> void:
	await process_frame
	var who := "" if OS.get_cmdline_user_args().is_empty() else OS.get_cmdline_user_args()[0]; var n := Node3D.new(); if who == "": Suit.build(n)
	else: Folk.build(n, who)
	var names := {}; for k: String in Smith.fins: names[Smith.fins[k]] = k
	for k: String in Forge.mats: names[Forge.mats[k]] = k
	var out := Node3D.new(); out.name = "Suit"; var total := 0
	for b: Node3D in n.get_children():
		var by := {}; gather(b, Transform3D(), by, names); var im := ImporterMesh.new()
		if by.is_empty(): continue
		for id: String in by:
			var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array()
			for q: Array in by[id]:
				var a: Array = (q[0] as Mesh).surface_get_arrays(q[1]); var x: Transform3D = q[2]; var base := V.size(); var nb := x.basis.inverse().transposed(); var c: Variant = a[Mesh.ARRAY_COLOR]; var ix: Variant = a[Mesh.ARRAY_INDEX]
				for v: Vector3 in a[0]: V.append(x * v)
				for v: Vector3 in a[1]: N.append((nb * v).normalized())
				for i in a[0].size(): C.append(c[i] if c != null and c.size() > 0 else Color(0, 0, 0))
				if ix != null and ix.size() > 0: for i: int in ix: I.append(base + i)
				else: for i in a[0].size(): I.append(base + i)
			var A := []; A.resize(Mesh.ARRAY_MAX); A[0] = V; A[1] = N; A[3] = C; A[Mesh.ARRAY_INDEX] = I; im.add_surface(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, null, id); total += I.size() / 3
		im.generate_lods(25, 60, []); var m := MeshInstance3D.new(); m.mesh = im.get_mesh(); var h := Node3D.new(); h.name = b.name; h.add_child(m); m.name = "Plates"; out.add_child(h); h.owner = out; m.owner = out
		# one plain, light mesh to throw the shadow
		var V := PackedVector3Array(); var N := PackedVector3Array(); var I := PackedInt32Array()
		for s in im.get_surface_count(): var a := im.get_surface_arrays(s); var base := V.size(); V.append_array(a[0]); N.append_array(a[1]); for i: int in a[Mesh.ARRAY_INDEX]: I.append(base + i)
		var A := []; A.resize(Mesh.ARRAY_MAX); A[0] = V; A[1] = N; A[Mesh.ARRAY_INDEX] = I; var sm := ImporterMesh.new(); sm.add_surface(Mesh.PRIMITIVE_TRIANGLES, A); sm.generate_lods(60, 25, []); var best := I
		for l in sm.get_surface_lod_count(0): var q := sm.get_surface_lod_indices(0, l); if q.size() / 3 > 900 and q.size() < best.size(): best = q
		var re := {}; var V2 := PackedVector3Array(); var I2 := PackedInt32Array()
		for i in best:
			if not re.has(i): re[i] = V2.size(); V2.append(V[i])
			I2.append(re[i])
		A = []; A.resize(Mesh.ARRAY_MAX); A[0] = V2; A[Mesh.ARRAY_INDEX] = I2; var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
		var sh := MeshInstance3D.new(); sh.name = "Shade"; sh.mesh = am; sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; h.add_child(sh); sh.owner = out; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var p := PackedScene.new(); p.pack(out); print("suit tris ", who, " ", total, " saved ", ResourceSaver.save(p, "res://models/%s.scn" % ("marine_suit" if who == "" else who + "_kit"), ResourceSaver.FLAG_COMPRESS)); quit()
