class_name Forge
## The workshop: turned, bevelled, swept and grown geometry, and the materials it is made of.
static var mats := {}
static func noise_tex(freq: float, normal: bool, seed_ := 1) -> NoiseTexture2D:
	var t := NoiseTexture2D.new(); var n := FastNoiseLite.new(); n.frequency = freq; n.seed = seed_; n.fractal_octaves = 4
	t.width = 256; t.height = 256; t.seamless = true; t.noise = n; t.as_normal_map = normal; t.bump_strength = 3.0; t.generate_mipmaps = true; return t
static func mat(id: String) -> StandardMaterial3D:
	if mats.has(id): return mats[id]
	# colour, metal, rough, glow colour, glow strength, grain
	var T := {
		gun = [Color(.13, .135, .155), .9, .38], steel = [Color(.52, .54, .57), .95, .28], chrome = [Color(.82, .84, .88), 1.0, .1], black = [Color(.035, .035, .04), .2, .62],
		brass = [Color(.78, .52, .18), 1.0, .24], copper = [Color(.75, .31, .14), 1.0, .26], gold = [Color(1, .68, .2), 1.0, .17], rust = [Color(.3, .12, .05), .55, .75],
		ivory = [Color(.8, .72, .56), .0, .32], bone = [Color(.62, .53, .38), .0, .5], walnut = [Color(.17, .065, .03), .0, .3], leather = [Color(.08, .035, .02), .0, .55],
		red = [Color(.5, .02, .015), .55, .25], olive = [Color(.13, .16, .07), .4, .5], yellow = [Color(.85, .5, .02), .4, .32], white = [Color(.8, .83, .86), .25, .25], navy = [Color(.05, .1, .22), .6, .3], violet = [Color(.12, .03, .2), .7, .22], teal = [Color(.02, .18, .18), .6, .25],
		flesh = [Color(.38, .05, .045), .0, .2], gut = [Color(.55, .19, .15), .0, .16], chitin = [Color(.09, .025, .05), .35, .2], obsidian = [Color(.03, .025, .05), .5, .06],
		g_amber = [Color(.3, .12, .02), .0, .3, Color(1, .5, .08), 5.0], g_red = [Color(.3, .01, .01), .0, .3, Color(1, .05, .03), 6.0], g_pink = [Color(.3, .02, .15), .0, .3, Color(1, .08, .5), 6.0], g_violet = [Color(.1, .02, .3), .0, .3, Color(.5, .15, 1), 6.0],
		g_blue = [Color(.03, .1, .3), .0, .2, Color(.15, .5, 1), 5.0], g_cyan = [Color(.03, .2, .25), .0, .2, Color(.15, .95, 1), 4.0], g_lime = [Color(.1, .2, .02), .0, .3, Color(.6, 1, .1), 4.0], g_white = [Color(.6, .6, .5), .0, .2, Color(1, .9, .7), 5.0], g_honey = [Color(.4, .2, .02), .0, .15, Color(1, .62, .05), 2.2], g_blood = [Color(.35, .01, .01), .0, .1, Color(.9, .02, .01), 1.3], g_mint = [Color(.02, .2, .1), .0, .2, Color(.2, 1, .55), 4.0]}
	var a: Array = T[id]; var m := StandardMaterial3D.new(); m.albedo_color = a[0]; m.metallic = a[1]; m.roughness = a[2]
	if a.size() > 3: m.emission_enabled = true; m.emission = a[3]; m.emission_energy_multiplier = a[4]
	else:
		if not mats.has("_n"): mats["_n"] = noise_tex(.03, true); mats["_r"] = noise_tex(.02, false, 7)
		m.uv1_triplanar = true; m.uv1_scale = Vector3.ONE * (9.0 if a[1] > .3 else 14.0); m.normal_enabled = true; m.normal_texture = mats["_n"]; m.normal_scale = .07 if a[1] > .3 else .5; m.metallic = a[1] * .8
		if id in ["flesh", "gut", "leather", "bone", "rust"]: m.normal_scale = 1.1
		m.roughness_texture = mats["_r"]; m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED; m.roughness = minf(1, a[2] * 1.7)
		if id in ["chitin", "red", "navy", "violet", "teal", "yellow", "white"]: m.clearcoat_enabled = true; m.clearcoat = .7; m.clearcoat_roughness = .12
		if id in ["flesh", "gut"]: m.rim_enabled = true; m.rim = .6; m.rim_tint = .7
		if Stuff.FORGE.get(id, "") != "": Stuff.dress(m, Stuff.FORGE[id], 5.0, .5)
	mats[id] = m; return m
static func glass(c: Color, a := .28) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = Color(c, a); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = .04; m.metallic_specular = 1; m.rim_enabled = true; m.rim = 1; m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = .25; return m
static func put(n: Node3D, mesh: Mesh, material: Variant, pos := Vector3(), rot := Vector3(), name := "") -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = mesh; m.material_override = mat(material) if material is String else material; m.position = pos; m.rotation = rot; if name != "": m.name = name
	n.add_child(m); return m
static func hub(n: Node3D, name: String, pos := Vector3(), rot := Vector3()) -> Node3D:
	var h := Node3D.new(); if name != "": h.name = name
	h.position = pos; h.rotation = rot; h.set_meta("home", h.transform); n.add_child(h); return h
## Profile [[z, radius], ...] turned about +z. Corners stay crisp because each run gets its own normals.
static func lathe(pr: Array, seg := 40, sx := 1.0, sy := 1.0) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in pr.size() - 1:
		var z0: float = pr[i][0]; var r0: float = pr[i][1]; var z1: float = pr[i + 1][0]; var r1: float = pr[i + 1][1]; var nr := z1 - z0; var nz := r0 - r1
		for j in seg:
			var a := j * TAU / seg; var b := (j + 1) * TAU / seg
			for q in [[a, 0], [a, 1], [b, 0], [b, 0], [a, 1], [b, 1]]:
				var r := r1 if q[1] else r0; var c := cos(q[0]); var s := sin(q[0])
				st.set_normal(Vector3(c * nr / sx, s * nr / sy, nz).normalized() if absf(nr) + absf(nz) > .00001 else Vector3(0, 0, 1)); st.set_uv(Vector2(q[0] / TAU, float(i + q[1]) / pr.size())); st.add_vertex(Vector3(c * r * sx, s * r * sy, z1 if q[1] else z0))
	return st.commit()
## Smooth lathe: profile is splined so it reads as grown or cast rather than turned.
static func vase(pr: Array, seg := 40, rows := 48, sx := 1.0, sy := 1.0) -> ArrayMesh:
	var c := Curve2D.new()
	for i in pr.size():
		var p := Vector2(pr[i][0], pr[i][1]); var t := (Vector2(pr[mini(i + 1, pr.size() - 1)][0], pr[mini(i + 1, pr.size() - 1)][1]) - Vector2(pr[maxi(i - 1, 0)][0], pr[maxi(i - 1, 0)][1])) / 6; c.add_point(p, -t, t)
	c.bake_interval = .004; var L := c.get_baked_length()
	return grid(rows, seg, func(u: float, v: float) -> Vector3: var p := c.sample_baked(u * L); return Vector3(cos(v * TAU) * maxf(p.y, 0) * sx, sin(v * TAU) * maxf(p.y, 0) * sy, p.x))
## Any smooth parametric skin, normals worked out from the surface itself.
static func grid(nu: int, nv: int, f: Callable, col := Callable()) -> ArrayMesh:
	var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var e := .002
	for i in nu + 1: for j in nv + 1:
		var u := float(i) / nu; var v := float(j) / nv; var p: Vector3 = f.call(u, v)
		var du: Vector3 = f.call(minf(1, u + e), v) - f.call(maxf(0, u - e), v); var dv: Vector3 = f.call(u, v + e) - f.call(u, v - e); var n := dv.cross(du)
		if n.length_squared() < 1e-14:
			var u2 := clampf(u, .012, .988); du = f.call(u2 + e, v) - f.call(u2 - e, v); dv = f.call(u2, v + e) - f.call(u2, v - e); n = dv.cross(du)
		V.append(p); N.append(n.normalized() if n.length_squared() > 0 else Vector3.UP); U.append(Vector2(v, u)); if col.is_valid(): C.append(col.call(u, v))
	for i in nu: for j in nv:
		var a := i * (nv + 1) + j; I.append_array([a, a + nv + 1, a + 1, a + 1, a + nv + 1, a + nv + 2])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[0] = V; A[1] = N; A[4] = U; A[Mesh.ARRAY_INDEX] = I; if C.size() > 0: A[3] = C
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return m
## Tube along points; rad(t) gives thickness.
static func sweep(pts: Array, rad: Variant, seg := 14, rows := 0) -> ArrayMesh:
	var c := Curve3D.new(); c.bake_interval = .01
	for i in pts.size(): var t: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]) / 6; c.add_point(pts[i], -t, t)
	var L := c.get_baked_length(); if rows == 0: rows = clampi(int(L * 90), 10, 90)
	var fr: Array = []; var up := Vector3(.13, .97, .21).normalized()
	for i in 101:
		var a := c.sample_baked(maxf(0, i / 100.0 - .004) * L); var b := c.sample_baked(minf(1, i / 100.0 + .004) * L); var d := (b - a).normalized(); var x := up.cross(d).normalized(); up = d.cross(x); fr.append([x, up])
	return grid(rows, seg, func(u: float, v: float) -> Vector3:
		var k: Array = fr[int(u * 100)]; var r: float = rad.call(u) if rad is Callable else float(rad)
		return c.sample_baked(u * L) + (k[0] * cos(v * TAU) + k[1] * sin(v * TAU)) * r)
static func coil(r: float, wire: float, len: float, turns: float) -> ArrayMesh:
	var p := []; for i in int(turns * 12) + 1: var a := i * TAU / 12; p.append(Vector3(cos(a) * r, sin(a) * r, len * i / (turns * 12)))
	return sweep(p, wire, 8, int(turns * 24))
static func ring(r: float, t: float, seg := 48) -> ArrayMesh: return grid(seg, 14, func(u: float, v: float) -> Vector3: var a := u * TAU; var k := r + cos(v * TAU) * t; return Vector3(cos(a) * k, sin(a) * k, -sin(v * TAU) * t))
static func ball(r: float, s := Vector3.ONE, seg := 36) -> ArrayMesh: return grid(seg / 2, seg, func(u: float, v: float) -> Vector3: return Vector3(cos(v * TAU) * sin(u * PI), sin(v * TAU) * sin(u * PI), -cos(u * PI)) * r * s)
## A lump: a sphere pushed about by noise and folds.
static func lump(r: float, s: Vector3, rough: float, seed_ := 3, seg := 56) -> ArrayMesh:
	var f := FastNoiseLite.new(); f.seed = seed_; f.frequency = 1.1
	return grid(seg / 2, seg, func(u: float, v: float) -> Vector3:
		var d := Vector3(cos(v * TAU) * sin(u * PI), sin(v * TAU) * sin(u * PI), -cos(u * PI)); return d * r * s * (1 + rough * f.get_noise_3dv(d * 1.3) + rough * .35 * absf(f.get_noise_3dv(d * 3.7))))
## Outline in (z, y), thickness along x, chamfered all round: frames, grips, blades, plates.
static func plate(o: Array, w: float, bev := .008) -> ArrayMesh:
	var P := PackedVector2Array(); for q in o: P.append(q if q is Vector2 else Vector2(q[0], q[1]))
	if Geometry2D.is_polygon_clockwise(P): P.reverse()
	var inner := P.duplicate(); var k := Geometry2D.offset_polygon(P, -bev, Geometry2D.JOIN_MITER)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := P.size()
	if k.size() > 0 and k[0].size() == n:
		var best := 0; for i in n: if k[0][i].distance_to(P[0]) < k[0][best].distance_to(P[0]): best = i
		for i in n: inner[i] = k[0][(best + i) % n]
	var tri := Geometry2D.triangulate_polygon(inner); var h := w / 2; var b := minf(bev, h * .8)
	var quad := func(a: Vector3, c: Vector3, d: Vector3, e: Vector3, out: Vector3) -> void:
		var nn := (c - a).cross(d - a).normalized(); var f := nn.dot(out) < 0; if f: nn = -nn
		for v in ([a, c, d, a, d, e] if f else [a, d, c, a, e, d]): st.set_normal(nn); st.add_vertex(v)
	for s in [1.0, -1.0]:
		for i in range(0, tri.size(), 3):
			var t := [inner[tri[i]], inner[tri[i + 1]], inner[tri[i + 2]]]; var nn := Vector3(s, 0, 0); var v := t.map(func(q: Vector2) -> Vector3: return Vector3(h * s, q.y, q.x))
			if ((v[1] - v[0]) as Vector3).cross(v[2] - v[0]).dot(nn) > 0: v.reverse()
			for q: Vector3 in v: st.set_normal(nn); st.add_vertex(q)
	for i in n:
		var a := P[i]; var c := P[(i + 1) % n]; var ia: Vector2 = inner[i]; var ic: Vector2 = inner[(i + 1) % n]; var e := (c - a).normalized(); var out := Vector3(0, -e.x, e.y)
		quad.call(Vector3(h - b, a.y, a.x), Vector3(h - b, c.y, c.x), Vector3(b - h, c.y, c.x), Vector3(b - h, a.y, a.x), out)
		for s in [1.0, -1.0]: quad.call(Vector3(h * s, ia.y, ia.x), Vector3(h * s, ic.y, ic.x), Vector3((h - b) * s, c.y, c.x), Vector3((h - b) * s, a.y, a.x), out + Vector3(s, 0, 0))
	return st.commit()
static func box(x: float, y: float, z: float, bev := .008) -> ArrayMesh: return plate([[-z / 2, -y / 2], [z / 2, -y / 2], [z / 2, y / 2], [-z / 2, y / 2]], x, bev)
static func disc_outline(r: float, teeth: int, depth: float, hook := 0.0) -> Array:
	var o := []
	for i in teeth: var a := i * TAU / teeth; var b := TAU / teeth; o.append(Vector2.from_angle(a) * r); o.append(Vector2.from_angle(a + b * (.25 + hook)) * (r + depth)); o.append(Vector2.from_angle(a + b * .55) * r)
	return o
static func rod(r: float, l: float) -> ArrayMesh: var b := minf(r * .3, .008); return lathe([[-l / 2, 0], [-l / 2, r - b], [-l / 2 + b, r], [l / 2 - b, r], [l / 2, r - b], [l / 2, 0]], 28)
static func horn(base: Vector3, mid: Vector3, end: Vector3, r: float) -> ArrayMesh: return sweep([base, mid, end], func(t: float) -> float: return r * pow(1 - t, .75) + .001, 12, 22)
static func bolts(n: Node3D, mt: String, r: float, at: Array) -> void: for p: Vector3 in at: put(n, ball(r, Vector3.ONE, 12), mt, p)
