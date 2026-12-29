class_name Smith
## The gunsmith: rounded armour plates, turned barrels, screws, vents, optics and lettering, all with painted-in worn edges.
static var fins := {}
static var shader: Shader
static func c(h: String) -> Color: return Color(h)
## name: [base, second colour, worn edge, metal, second metal, rough, wear, lacquer, pattern, pattern scale, bump, glow, power, iridescence]
const FIN := {
	wool = ["2b2622", "15110e", "4a443c", .0, .0, .95, .0, .0, 17, 900, 1.2], canvas = ["5b4b33", "3a2f1f", "8a7a5c", .0, .0, .9, .0, .0, 17, 900, 1.0], apron = ["4a2613", "241007", "9a6a40", .0, .0, .5, .7, .1, 12, 60, .6], strapping = ["2a160b", "140904", "7a5030", .0, .0, .55, .6, .1, 12, 60, .5], bedroll = ["4a1d1a", "2a2a26", "7a6a58", .0, .0, .95, .0, .0, 15, 34, 1.4], paper = ["c8b98f", "a08e62", "d8ccaa", .0, .0, .9, .1, .0, 12, 60, .2], tin = ["6a6f70", "3e4243", "b8bcbc", .9, .9, .42, .8, .0, 16, 60, .4],
	scrub = ["c4c6c0", "9a9c96", "6a6e70", .0, .05, .42, .55, .4, 0, 60, .2], medred = ["8a0c0e", "4a0506", "d8d0c8", .05, .05, .4, .6, .4, 0, 60, .2], medcloth = ["a6aba9", "8c9290", "c4c8c4", .0, .0, .9, .0, .0, 17, 900, .8], ivred = ["4a0204", "2a0102", "a01014", .0, .0, .1, .1, 1.0, 0, 60, .1], ivclear = ["9ab4b8", "6a8488", "e8f4f4", .0, .0, .08, .3, 1.0, 0, 60, .1], teal = ["0f4a4c", "062a2c", "8ab0ac", .1, .1, .4, .6, .3, 0, 60, .2],
	hivis = ["a85814", "8a4410", "e8b890", .0, .0, .85, .0, .0, 17, 900, .8], reflect = ["b9bdb4", "8d918a", "f0f0e8", .55, .55, .3, .3, .2, 3, 420, .4], hathard = ["d08a08", "8a5604", "e8dcc0", .0, .0, .34, .8, .5, 0, 60, .2], cylblue = ["16305a", "0a1830", "b8c4d0", .3, .3, .42, .85, .2, 0, 60, .2], cylgreen = ["1f4a24", "0c2410", "b8c4b0", .3, .3, .42, .85, .2, 0, 60, .2],
	ranger = ["3b3f28", "2e3220", "7a7a5c", .0, .0, .9, .0, .0, 17, 900, 1.0], helmdov = ["3f4530", "262a1c", "9a9a84", .1, .1, .7, .85, .0, 9, 60, .5], scarfred = ["5a0c0a", "2c0504", "8a4a3a", .0, .0, .95, .0, .0, 17, 900, 1.3], brasslink = ["b98a3a", "6a4a18", "f0d89a", 1.0, 1.0, .28, .5, .0, 0, 60, .2],
	cloak = ["3a3826", "1c1d13", "5c5a40", .0, .0, .97, .0, .0, 9, 60, .8], cloak2 = ["4a4028", "2a2415", "6a6244", .0, .0, .97, .0, .0, 17, 900, .8], lining = ["191710", "0e0d09", "2a281e", .0, .0, 1.0, .0, .0, 17, 900, .8], scopelens = ["1a0a30", "3a1650", "8a60c0", .4, .4, .06, .0, 1.0, 0, 60, .0, "4a10a0", .3, .6],
	eyewhite = ["c9bdb0", "a8948a", "c9bdb0", .0, .0, .16, .0, 1.0, 0, 60, .0], pupil = ["020202", "020202", "020202", .0, .0, .06, .0, 1.0, 0, 60, .0], iris_green = ["3f6b3a", "16301a", "3f6b3a", .0, .0, .14, .0, 1.0, 12, 600, .2], iris_brown = ["4a2410", "1c0a04", "4a2410", .0, .0, .14, .0, 1.0, 12, 600, .2], iris_blue = ["4a7c9c", "183040", "4a7c9c", .0, .0, .14, .0, 1.0, 12, 600, .2], iris_dark = ["2c1a0e", "0c0604", "2c1a0e", .0, .0, .14, .0, 1.0, 12, 600, .2], iris_pale = ["8c9a94", "3a4642", "8c9a94", .0, .0, .14, .0, 1.0, 12, 600, .2],
	h_bulwark = ["15223f", "0b1326", "aab2bc", .35, .35, .38, .7, .2, 0, 60, .3], h_carapace = ["241019", "10060b", "a08a78", .15, .15, .26, .4, .8, 8, 60, 1.6], h_echo = ["0a0b10", "14161e", "60d8e8", .6, .6, .16, .35, .9, 0, 60, .2], h_boiler = ["4c2414", "26110a", "b98a50", .55, .55, .6, .9, .0, 12, 60, 1.0], h_magpie = ["0b0c11", "171a28", "cfd4dc", .4, .4, .22, .45, .8, 1, 60, .3],
	hull = ["39402f", "272c20", "8d8b7e", .3, .3, .46, .62, .0, 0, 60, .3], hullred = ["6e130a", "3c0a05", "9a9080", .2, .2, .42, .7, .1, 0, 60, .3], frame = ["24272b", "131518", "9aa0a8", .75, .75, .44, .8, .0, 0, 60, .3], webbing = ["2c2a20", "17160f", "5a5542", .0, .0, .85, .3, .0, 2, 420, 1.0], visor = ["b8480a", "ff8a20", "ffe0b0", .95, .95, .1, .0, 1.0, 0, 60, .0, "ff4a04", .16],
	park = ["2b2d30", "151618", "8f959d", .78, .78, .48, .65, .0, 0, 60, .3], drab = ["34382a", "202318", "8f8b7c", .2, .2, .58, .85, .0, 12, 60, .3], sand = ["6b5f4b", "453c2d", "3a3630", .05, .05, .6, .6, .0, 12, 60, .3], slate = ["3c434a", "23272c", "a9b0b8", .35, .35, .46, .8, .1, 0, 60, .25],
	titan = ["77736c", "4a4744", "d2cdc4", .95, .95, .36, .6, .0, 1, 60, .4], burnt = ["3b3540", "5e4126", "b9a48c", .95, .9, .36, .5, .0, 9, 60, .2], alert = ["8f2c10", "4a1406", "b8b0a4", .1, .1, .45, .9, .1, 0, 60, .2], stencil = ["9d9a8c", "77746a", "9d9a8c", .0, .0, .75, .0, .0, 0, 60, .0],
	ruby = ["2a0402", "4a0803", "ff8060", .0, .0, .2, .0, .8, 11, 60, .2, "ff2008", 3.4], plasm = ["04200e", "083a1c", "c0ffd8", .0, .0, .2, .0, .8, 11, 60, .2, "2cff7a", 2.6], ionic = ["060a24", "0c1648", "d0dcff", .0, .0, .2, .0, .8, 11, 60, .2, "5a7cff", 3.2], magma = ["1c0a04", "ff5208", "ff9040", .2, .0, .75, .0, .0, 14, 60, 1.8, "ff4a08", 4.4],
	graphite = ["2a2d34", "0c0d10", "8d929c", .75, .75, .42, .55, .0, 0, 60, .5], gunblue = ["1e232c", "0b0d12", "a4abb8", .9, .9, .28, .6, .2, 1, 60, .4], satin = ["8b9099", "5b6068", "dfe4ea", .95, .9, .3, .5, .0, 1, 60, .5],
	mirror = ["d5d9e0", "8a8f9a", "ffffff", 1.0, 1.0, .08, .2, .0, 0, 60, .1], ink = ["08090b", "050506", "5a5e66", .3, .3, .55, .4, .0, 0, 60, .4], polymer = ["191b1f", "08080a", "3a3c42", .0, .0, .62, .25, .0, 12, 60, .55], grip = ["0c0d10", "050506", "33353a", .0, .0, .7, .2, .0, 4, 210, 1.6],
	weave = ["0e0f12", "2c2f36", "7c818a", .35, .35, .3, .3, .8, 2, 190, .7], ceramic = ["d8d9d6", "aeb0ae", "55585e", .0, .1, .3, .7, .55, 0, 60, .2], flare = ["d63f0a", "7a1c02", "ded9d0", .1, .1, .3, .8, .7, 0, 60, .2], crimson = ["7a0610", "3a0208", "d2c8c0", .35, .35, .24, .8, .9, 0, 60, .2],
	goldwork = ["f3ae42", "5a2f0a", "fff0c0", 1.0, .9, .2, .6, .0, 13, 300, 1.4], gilt = ["f5b548", "9a5a14", "fff3cc", 1.0, 1.0, .16, .5, .0, 0, 60, .3], silverwork = ["ccd4e2", "1a2030", "ffffff", 1.0, .9, .18, .6, .0, 13, 300, 1.4], pearl = ["e6dccb", "b99d8f", "f7f2ea", .0, .0, .16, .1, 1.0, 10, 60, .1, "", 0, .22],
	brassy = ["b98436", "6d4617", "ffe2a0", 1.0, 1.0, .27, .7, .0, 1, 60, .5], bronze = ["6e4522", "1f3b34", "e0a765", .9, .4, .42, .8, .0, 16, 60, .8], coppery = ["b85a2c", "5a2310", "ffc09a", 1.0, 1.0, .26, .7, .0, 1, 60, .5],
	marble = ["d9d4ca", "6b5f58", "efe9df", .0, .0, .14, .15, .9, 10, 60, .1], blackmarble = ["0d0d12", "b98f4a", "8b8b95", .1, .9, .12, .3, 1.0, 10, 60, .1], folded = ["9aa1ab", "474d57", "f2f5f8", 1.0, 1.0, .25, .5, .0, 6, 34, .8], bluefold = ["2b3d63", "101a33", "a9bfe8", 1.0, 1.0, .22, .7, .2, 6, 34, .8],
	burl = ["4a1f0c", "160803", "8a5a30", .0, .0, .3, .3, .9, 5, 34, .5], oxblood = ["3a0a07", "120302", "7a3a2a", .0, .0, .5, .5, .2, 12, 60, .5], hide = ["3b2010", "180c05", "8b5c38", .0, .0, .6, .6, .0, 12, 60, .45], cord = ["4d3c22", "1c140a", "8d7445", .0, .0, .8, .2, .0, 15, 330, 2.2],
	scale = ["8d7a45", "2b1c0c", "d7c48c", .25, .25, .34, .5, .5, 8, 62, 2.6], belly = ["c9b780", "8a7440", "efe2b8", .0, .0, .4, .3, .3, 15, 70, 2.2], scrap = ["6b5a42", "3b1c0c", "b9b2a4", .8, .2, .55, .9, .0, 16, 60, 1.4],
	hazard = ["f0a806", "0d0d0f", "d6d2c8", .2, .2, .38, .9, .5, 7, 330, .2], dozer = ["e09a08", "8c5404", "bfb9ac", .25, .25, .34, .95, .5, 0, 60, .3], sawsteel = ["b7bdc6", "7a808a", "ffffff", 1.0, 1.0, .16, .4, .0, 1, 60, .6],
	shell = ["1a0d06", "5e2f06", "c98a3a", .55, .6, .2, .5, 1.0, 9, 60, .3, "", 0, .35], comb = ["d98a10", "3b1d02", "ffd97a", .3, .3, .3, .3, .7, 3, 74, 1.6], amberlit = ["2a1402", "3b1d02", "ffd97a", .0, .0, .2, .0, .8, 11, 60, .2, "ff9a1c", 2.6],
	olivedrab = ["3f4526", "272b17", "a59f88", .3, .3, .5, .95, .0, 9, 60, .4], cast = ["34373d", "1a1b20", "a2a8b2", .8, .8, .42, .7, .0, 12, 60, .35], bluing = ["3d4a68", "7a4a86", "e0c890", .95, .95, .2, .5, .1, 0, 60, .2, "", 0, .75],
	storm = ["0b3d47", "04191f", "9fd0cf", .7, .7, .26, .8, .9, 0, 60, .3], verdigris = ["2f7a68", "8a5a2c", "e8b878", .3, .9, .55, .7, .0, 16, 60, 1.2], tempest = ["061a22", "0a3040", "c0f4ff", .1, .1, .15, .0, .9, 11, 60, .2, "38d6ff", 3.0],
	abyss = ["2b0f42", "120520", "b79acb", .6, .6, .24, .8, 1.0, 0, 60, .3, "", 0, .45], barnacle = ["9c9080", "4e463c", "d8d0c0", .0, .0, .7, .3, .0, 12, 60, 2.4], lure = ["2a0218", "4a0828", "ffc0e0", .0, .0, .2, .0, .8, 11, 60, .2, "ff2a90", 3.2],
	voidglass = ["06050c", "2a0c58", "6a5a8c", .55, .2, .07, .3, 1.0, 14, 60, .8, "7a2cff", 3.4, .3], voidskin = ["08070d", "1a1428", "7d74a0", .6, .6, .1, .4, 1.0, 0, 60, .3, "", 0, .5], horizon = ["0c0218", "1a0630", "d0b0ff", .0, .0, .2, .0, .8, 11, 60, .2, "8a3cff", 3.4],
	furnace = ["5a0a06", "240303", "c9a184", .5, .5, .34, .95, .6, 16, 60, .8], soot = ["17120f", "4a2212", "8a7a6c", .7, .4, .68, .5, .0, 16, 60, 1.6], ember = ["1a0502", "ff5a10", "ff9040", .0, .0, .8, .0, .0, 14, 60, 1.8, "ff4a0c", 5.0], flame = ["2a0a02", "4a1402", "ffb060", .0, .0, .3, .0, .3, 11, 60, .2, "ff6a14", 3.4],
	glacier = ["dfe8ee", "a9c4d6", "6f8a9a", .05, .05, .22, .5, 1.0, 16, 60, .5], polar = ["16305a", "0b1830", "a8c8e8", .6, .6, .26, .7, .7, 0, 60, .3], rime = ["e9f6ff", "9fd6f5", "ffffff", .0, .0, .6, .1, .3, 12, 60, 2.4], cryo = ["04202c", "083848", "d0f8ff", .0, .0, .15, .0, .9, 11, 60, .2, "4adcff", 2.8],
	halo = ["ffe9b0", "e0a040", "ffffff", 1.0, 1.0, .12, .3, .0, 1, 60, .3], corona = ["3a2204", "5a3404", "fff0c0", .0, .0, .2, .0, .5, 11, 60, .2, "ffc85a", 4.2], enamel = ["f3efe4", "c8a860", "ffe9b0", .0, 1.0, .18, .6, 1.0, 13, 230, .8],
	cathedral = ["2a1026", "0e050d", "d8a860", .2, .2, .22, .5, .9, 5, 34, .4], relic = ["e6b45a", "3a1c08", "fff2c8", 1.0, .8, .22, .6, .0, 13, 260, 1.4], hymn = ["1a0206", "4a0410", "ffb0a0", .0, .0, .3, .0, .6, 11, 60, .2, "ff1a2c", 3.0],
	hideous = ["3a1016", "12060a", "a07060", .15, .1, .2, .3, .9, 8, 78, 2.8, "", 0, .3], sinew = ["7a1c1c", "3a0608", "d09080", .0, .0, .2, .1, 1.0, 12, 60, 2.6], vein = ["3a0204", "5a0406", "ff8080", .0, .0, .12, .0, 1.0, 11, 60, .4, "e0060a", 1.8], tooth = ["d9cba6", "7a5a34", "f4ecd4", .0, .0, .3, .2, .5, 16, 60, .8],
	lead = ["2b2c30", "1a1b1e", "77797f", .9, .9, .5, .5, .0, 0, 60, .3], cartridge = ["c8902f", "8a5a18", "ffe6a8", 1.0, 1.0, .2, .4, .0, 0, 60, .2], shellred = ["a30d0d", "5a0505", "d86050", .0, .0, .35, .2, .2, 15, 260, .8]}
const LIT := {l_white = ["fff2dc", 5.0], l_red = ["ff1408", 6.0], l_orange = ["ff6a10", 5.0], l_amber = ["ffa020", 4.5], l_blue = ["2a8cff", 5.5], l_cyan = ["30e4ff", 4.5], l_pink = ["ff2a90", 6.0], l_violet = ["8a3cff", 6.0], l_green = ["40ff70", 2.6], l_lime = ["a4ff20", 4.0], l_gold = ["ffc85a", 5.0]}
static func fin(id: String) -> Material:
	if fins.has(id): return fins[id]
	if id == "_void": return Items.black()
	if LIT.has(id):
		var g := StandardMaterial3D.new(); g.albedo_color = Color(.05, .05, .05); g.emission_enabled = true; g.emission = Color(LIT[id][0]); g.emission_energy_multiplier = LIT[id][1]; g.roughness = .25; fins[id] = g; return g
	if not FIN.has(id): return Forge.mat(id)
	if shader == null: shader = load("res://shaders/gun.gdshader"); Stuff.load_all()
	if not fins.has("_n"): fins["_n"] = Forge.noise_tex(.016, false, 11)
	var a: Array = FIN[id]; var m := ShaderMaterial.new(); m.shader = shader; var k := ["base", "two", "edge", "metal", "metal2", "rough", "wear", "coat", "pat", "scale", "bump", "glow", "power", "irid"]
	for i in a.size(): m.set_shader_parameter(k[i], (Color(a[i]) if a[i] != "" else Color.BLACK) if a[i] is String else a[i])
	m.set_shader_parameter("grain", Stuff.of(id, a[3], a[7], a[8])); m.set_shader_parameter("nz", fins["_n"]); fins[id] = m; return m
## Put a part on. Unnamed parts are fused with their neighbours later, so detail costs nothing to draw.
static func on(n: Node3D, mesh: Mesh, f: Variant, pos := Vector3(), rot := Vector3(), size := Vector3.ONE) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = mesh; m.material_override = fin(f) if f is String else f; m.transform = Transform3D(Basis.from_euler(rot) * Basis.from_scale(size), pos); m.set_meta("part", true); n.add_child(m); return m
## The same part on both flanks.
static func two(n: Node3D, mesh: Mesh, f: Variant, x: float, y: float, z: float, rot := Vector3()) -> void:
	on(n, mesh, f, Vector3(x, y, z), rot); on(n, mesh, f, Vector3(-x, y, z), Vector3(rot.x, -rot.y, -rot.z))
## strict also keeps shapes with and without an index apart: mixed together, some of them vanish.
static func weld(n: Node3D, strict := false) -> void:
	for k in n.get_children(): if not k is MeshInstance3D: weld(k, strict)
	var by := {}
	for k in n.get_children():
		if not (k is MeshInstance3D and k.has_meta("part")): continue
		for s in k.mesh.get_surface_count():
			var f: int = k.mesh.surface_get_format(s) & (0x101f if strict else 0x1f) if k.mesh is ArrayMesh else 0; var key := [k.material_override, f]
			if not by.has(key): by[key] = []
			by[key].append([k, s])
	var old := []
	for key: Array in by:
		if by[key].size() < 2: continue
		var st := SurfaceTool.new()
		for q: Array in by[key]: st.append_from(q[0].mesh, q[1], q[0].transform); if not q[0] in old: old.append(q[0])
		var m := MeshInstance3D.new(); m.mesh = st.commit(); m.material_override = key[0]; n.add_child(m)
	for k: Node in old: n.remove_child(k); k.free()
# ---------------------------------------------------------------- shapes
## Rounds the corners of an outline. A corner can carry its own radius as a third number.
static func soften(o: Array, r: float, steps := 4) -> PackedVector2Array:
	var P := []; for q in o: P.append([Vector2(q[0], q[1]), float(q[2]) if q is Array and q.size() > 2 else r])
	var out := PackedVector2Array(); var n := P.size()
	for i in n:
		var a: Vector2 = P[i][0]; var b: Vector2 = P[(i + n - 1) % n][0]; var d: Vector2 = P[(i + 1) % n][0]; var k: float = P[i][1]
		if k <= 0: out.append(a); continue
		var s := a + (b - a).normalized() * minf(k, a.distance_to(b) * .46); var e := a + (d - a).normalized() * minf(k, a.distance_to(d) * .46)
		for j in steps + 1: var t := float(j) / steps; out.append(s.lerp(a, t).lerp(a.lerp(e, t), t))
	if Geometry2D.is_polygon_clockwise(out): out.reverse()
	return out
static func pack(V: PackedVector3Array, N: PackedVector3Array, C: PackedColorArray, I: PackedInt32Array) -> ArrayMesh:
	var A := []; A.resize(Mesh.ARRAY_MAX); A[0] = V; A[1] = N; A[3] = C; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return m
## Outline in (z, y), thickness along x, with a rounded bevel that wears bright. sink > 0 dishes the faces inwards.
static func slab(o: Array, w: float, bev := .005, r := .006, sink := 0.0, steps := 3) -> ArrayMesh:
	var P := soften(o, r); var n := P.size(); var h := w / 2; var b := minf(bev, h * .92); var f := bev * 1.3
	var E := PackedVector2Array(); var off := PackedVector2Array()
	for i in n: var d := (P[(i + 1) % n] - P[i]).normalized(); E.append(Vector2(d.y, -d.x))
	for i in n: var m := (E[(i + n - 1) % n] + E[i]).normalized(); off.append(-m / maxf(.4, m.dot(E[i])))
	var R := [] # x, inset, lean, edge paint
	R.append([h - sink, b + f, 1.0, 0.0]); R.append([h, b, 1.0, .75])
	for s in range(steps - 1, 0, -1): var a := PI / 2 * s / steps; R.append([h - b + b * sin(a), b * (1 - cos(a)), a / (PI / 2), 1.0])
	R.append([h - b, 0.0, 0.0, .75]); var g := minf(f, (h - b) * .8)
	if g > .0005: R.append([h - b - g, 0.0, 0.0, 0.0])
	var half := R.size(); for k in range(half - 1, -1, -1): var q: Array = R[k]; R.append([-q[0], q[1], -q[2], q[3]])
	var rows := R.size(); var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array()
	for i in n:
		var j := (i + 1) % n; var ea := E[i]; var na := ea; var nb := ea
		if E[(i + n - 1) % n].dot(ea) > .82: na = (E[(i + n - 1) % n] + ea).normalized()
		if E[j].dot(ea) > .82: nb = (E[j] + ea).normalized()
		var at := V.size()
		for q: Array in R:
			var a: float = q[2] * PI / 2; var ca := cos(a); var sa := sin(a); var p: Vector2 = P[i] + off[i] * q[1]; var e: Vector2 = P[j] + off[j] * q[1]; var k := Color(q[3], 0, 0)
			V.append(Vector3(q[0], p.y, p.x)); N.append(Vector3(sa, na.y * ca, na.x * ca)); C.append(k); V.append(Vector3(q[0], e.y, e.x)); N.append(Vector3(sa, nb.y * ca, nb.x * ca)); C.append(k)
		for k in rows - 1: var u := at + k * 2; I.append_array([u, u + 2, u + 1, u + 1, u + 2, u + 3])
	for inset: float in [b + f, b, 0.0]:
		var Q := PackedVector2Array(); for i in n: Q.append(P[i] + off[i] * inset)
		var T := Geometry2D.triangulate_polygon(Q)
		if T.is_empty(): continue
		for s: float in [1.0, -1.0]:
			var at := V.size(); for q in Q: V.append(Vector3((h - (sink if inset > b else 0.0)) * s, q.y, q.x)); N.append(Vector3(s, 0, 0)); C.append(Color(0, 0, 0))
			for i in range(0, T.size(), 3):
				var ccw := (Q[T[i + 1]] - Q[T[i]]).cross(Q[T[i + 2]] - Q[T[i]]) > 0
				if ccw == (s > 0): I.append_array([at + T[i], at + T[i + 1], at + T[i + 2]])
				else: I.append_array([at + T[i], at + T[i + 2], at + T[i + 1]])
		break
	return pack(V, N, C, I)
static func bar(x: float, y: float, z: float, bev := .003, r := .003) -> ArrayMesh: return slab([[-z / 2, -y / 2], [z / 2, -y / 2], [z / 2, y / 2], [-z / 2, y / 2]], x, bev, r, 0.0, 2)
## A cross-section in (x, y) run along z from 0 to len.
static func beam(o: Array, len: float, bev := .004, r := .004) -> ArrayMesh:
	var m := slab(o, len, bev, r); var st := SurfaceTool.new(); st.append_from(m, 0, Transform3D(Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(1, 0, 0)), Vector3(0, 0, len / 2)))
	var a := st.commit_to_arrays(); var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]; for i in range(0, I.size(), 3): var t := I[i]; I[i] = I[i + 1]; I[i + 1] = t
	return pack(a[0], a[1], a[3], I)
## A turned part about z: [[z, r], ...]. Corners are broken and polished. Twelve sides or fewer stay faceted.
static func turn(pr: Array, seg := 40, bev := .002, sx := 1.0, sy := 1.0) -> ArrayMesh:
	var L := []; var n := pr.size() # points: pos, paint
	for i in n:
		var p := Vector2(pr[i][0], pr[i][1])
		if i == 0 or i == n - 1: L.append([p, 0.0]); continue
		var a := Vector2(pr[i - 1][0], pr[i - 1][1]); var b := Vector2(pr[i + 1][0], pr[i + 1][1]); var da := p.distance_to(a); var db := p.distance_to(b)
		if (p - a).normalized().dot((b - p).normalized()) > .97: L.append([p, 0.0]); continue
		var k := minf(bev, minf(da, db) * .4); var ua := (a - p) / da; var ub := (b - p) / db
		if da > k * 5: L.append([p + ua * k * 2.4, 0.0])
		for t: float in [0.0, .33, .67, 1.0]: L.append([(p + ua * k).lerp(p, t).lerp(p.lerp(p + ub * k, t), t), 1.0])
		if db > k * 5: L.append([p + ub * k * 2.4, 0.0])
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var flat := seg <= 12; var m := L.size(); var S := []
	for i in m - 1: var d: Vector2 = L[i + 1][0] - L[i][0]; S.append(Vector2(d.y, -d.x).normalized() * -1.0 if d.length() > 1e-7 else (S[-1] if S.size() > 0 else Vector2(0, 1)))
	var cs := []; for j in seg + 1: cs.append(Vector2.from_angle(j * TAU / seg))
	for i in m - 1:
		var na: Vector2 = S[i]; var nb: Vector2 = S[i]
		if i > 0 and S[i - 1].dot(na) > .7: na = (S[i - 1] + na).normalized()
		if i < m - 2 and S[i + 1].dot(nb) > .7: nb = (S[i + 1] + nb).normalized()
		var p: Vector2 = L[i][0]; var q: Vector2 = L[i + 1][0]; var ka := Color(L[i][1], 0, 0); var kb := Color(L[i + 1][1], 0, 0); var at := V.size()
		if flat:
			for j in seg:
				var u := Vector2.from_angle((j + .5) * TAU / seg)
				for x: Vector2 in [cs[j], cs[j + 1]]: V.append(Vector3(x.x * p.y * sx, x.y * p.y * sy, p.x)); N.append(Vector3(u.x * na.y, u.y * na.y, na.x)); C.append(ka); V.append(Vector3(x.x * q.y * sx, x.y * q.y * sy, q.x)); N.append(Vector3(u.x * nb.y, u.y * nb.y, nb.x)); C.append(kb)
				var o := at + j * 4; I.append_array([o, o + 1, o + 2, o + 2, o + 1, o + 3])
		else:
			for x: Vector2 in cs: V.append(Vector3(x.x * p.y * sx, x.y * p.y * sy, p.x)); N.append(Vector3(x.x * na.y / sx, x.y * na.y / sy, na.x).normalized()); C.append(ka); V.append(Vector3(x.x * q.y * sx, x.y * q.y * sy, q.x)); N.append(Vector3(x.x * nb.y / sx, x.y * nb.y / sy, nb.x).normalized()); C.append(kb)
			for j in seg: var o := at + j * 2; I.append_array([o, o + 1, o + 2, o + 2, o + 1, o + 3])
	return pack(V, N, C, I)
# ---------------------------------------------------------------- fittings
const X := Vector3(0, PI / 2, 0)
const UP := Vector3(-PI / 2, 0, 0)
static var parts := {}
static func once(k: Variant, f: Callable) -> Mesh:
	if not parts.has(k): parts[k] = f.call()
	return parts[k]
## Socket-head screws on both flanks.
static func screws(n: Node3D, r: float, x: float, at: Array, f: Variant = "satin") -> void:
	var a := once(["scr", r], func() -> Mesh: return turn([[-r * .6, r], [r * .35, r], [r * .55, r * .8], [r * .55, r * .52], [r * .1, r * .5], [r * .1, 0]], 18, r * .1)); var b := once(["hex", r], func() -> Mesh: return turn([[0, r * .5], [r * .12, r * .5], [r * .12, 0]], 6, r * .02))
	for q in at:
		for s in [1, -1]: on(n, a, f, Vector3(x * s, q[1], q[0]), Vector3(0, PI / 2 * s, 0)); on(n, b, "ink", Vector3(x * s, q[1], q[0]), Vector3(0, PI / 2 * s, .3))
## A top rail with proper cross slots, from z0 to z1.
static func rail(n: Node3D, y: float, z0: float, z1: float, w := .021, f: Variant = "graphite") -> void:
	var L := z1 - z0; on(n, beam([[-w * .34, 0], [w * .34, 0], [w * .34, .004], [w * .5, .0065], [w * .5, .0085], [-w * .5, .0085], [-w * .5, .0065], [-w * .34, .004]], L, .0008, 0), f, Vector3(0, y, z0))
	var k := int(L / .0105); var t := once(["tooth", w], func() -> Mesh: return slab([[-.0027, 0], [.0027, 0], [.0027, .0042], [-.0027, .0042]], w, .0009, .0006, 0, 2))
	for i in k: on(n, t, f, Vector3(0, y + .008, z0 + (i + .5) * L / k))
## Slanted cooling slots with a dark throat, on both flanks.
static func vents(n: Node3D, x: float, y: float, z: float, k: int, step: float, len: float, h: float, lean := .35, f: Variant = "ink", lip: Variant = "satin") -> void:
	var a := once(["v", len, h], func() -> Mesh: return bar(.004, h, len, .0012, h * .48)); var b := once(["vl", len, h], func() -> Mesh: return bar(.003, h + .005, len + .005, .0012, h * .6))
	for i in k:
		if lip: two(n, b, lip, x - .0006, y, z + i * step, Vector3(lean, 0, 0))
		two(n, a, f, x + .0002, y, z + i * step, Vector3(lean, 0, 0))
## Trigger, guard and all.
static func trigger(n: Node3D, y: float, z: float, f: Variant = "graphite", t: Variant = "satin", big := 1.0) -> void:
	on(n, Forge.sweep([Vector3(0, y, z - .038 * big), Vector3(0, y - .038 * big, z - .03 * big), Vector3(0, y - .05 * big, z), Vector3(0, y - .042 * big, z + .035 * big), Vector3(0, y, z + .045 * big)], .0046, 12, 40), f, Vector3(), Vector3(), Vector3(1.6, 1, 1))
	on(n, slab([[-.004, .004], [.007, .004], [.004, -.012], [.007, -.026], [.012, -.032], [.004, -.032], [-.002, -.022], [-.005, -.01]], .009, .0025, .003), t, Vector3(0, y, z - .002))
## Raised lettering. side 1 reads on the gun's left flank (+x), -1 on the right, 0 on top.
static func text(n: Node3D, s: String, h: float, f: Variant, pos: Vector3, side := 1, font := "Franklin Gothic Medium") -> void:
	var t := TextMesh.new(); var F := SystemFont.new(); F.font_names = PackedStringArray([font, "Arial", "Segoe UI"]); F.font_weight = 400 if font == "Franklin Gothic Medium" else 700; t.font = F; t.font_size = 24; t.pixel_size = .05; t.depth = .0012 * 1.2 / h; t.text = s; t.curve_step = 2.0
	var st := SurfaceTool.new(); st.append_from(t, 0, Transform3D(Basis.from_scale(Vector3.ONE * h / 1.2), Vector3())); on(n, st.commit(), f, pos, Vector3(0, PI / 2 * side, 0) if side != 0 else Vector3(-PI / 2, PI / 2, 0))
static func cable(n: Node3D, pts: Array, r: float, f: Variant, cap: Variant = "satin") -> void:
	on(n, Forge.sweep(pts, r, 12, 40), f)
	for e in [[pts[0], pts[1]], [pts[-1], pts[-2]]]: on(n, once(["cap", r], func() -> Mesh: return turn([[-r, 0], [-r, r * 1.7], [r * 1.6, r * 1.7], [r * 2.2, r * 1.15], [r * 2.2, 0]], 16, r * .2)), cap, e[0], Basis.looking_at(e[0] - e[1], Vector3(.1, 1, .05)).get_euler())
## A pistol grip: raked, finger-grooved, with inlaid panels.
static func handle(n: Node3D, pos: Vector3, f: Variant, inlay: Variant, w := .036, len := .13, rake := .32) -> void:
	var k := Forge.hub(n, "", pos, Vector3(rake, 0, 0)); on(k, slab([[-.026, .012], [-.029, -.02], [-.024, -.05], [-.027, -len + .012], [-.024, -len], [.024, -len - .004], [.027, -len + .014], [.02, -len * .74], [.026, -len * .6], [.02, -len * .46], [.026, -len * .32], [.022, -.012], [.03, .012]], w, .011, .008, 0, 4), f)
	on(k, slab([[-.016, -.018], [.012, -.018], [.014, -len * .5], [.012, -len + .022], [-.015, -len + .022], [-.016, -.05]], w + .004, .003, .007), inlay); on(k, slab([[-.027, 0], [.027, 0], [.027, .009], [-.027, .009]], w + .003, .003, .003), "graphite", Vector3(0, -len - .006, 0))
static func gem(n: Node3D, r: float, pos: Vector3, lit: Variant, rim: Variant = "gilt", rot := Vector3()) -> void:
	on(n, once(["bez", r], func() -> Mesh: return turn([[-r * .5, r * 1.1], [-r * .3, r * 1.35], [r * .15, r * 1.35], [r * .35, r * 1.15], [r * .1, r]], 28, r * .08)), rim, pos, rot); on(n, once(["gem", r], func() -> Mesh: return Forge.ball(r, Vector3(1, 1, .55), 24)), lit, pos, rot)
## A holographic sight with a lit reticle in real glass.
static func holo(n: Node3D, pos: Vector3, body: Variant, lit: Variant, tint: Color, s := 1.0) -> void:
	var h := Forge.hub(n, "", pos); h.scale = Vector3.ONE * s; on(h, slab([[-.03, 0], [.034, 0], [.034, .012], [.022, .016], [-.03, .013]], .034, .003, .003), body)
	on(h, beam([[-.019, 0], [.019, 0], [.019, .034], [.012, .041], [-.012, .041], [-.019, .034]], .004, .001, .003), Forge.glass(tint, .16), Vector3(0, .012, .014))
	for x in [-1, 1]: on(h, slab([[.004, 0], [.03, 0], [.026, .034], [.012, .04], [.004, .03]], .004, .0015, .004), body, Vector3(x * .0205, .01, 0))
	on(h, bar(.045, .004, .016, .0015, .001), body, Vector3(0, .052, .018)); on(h, Forge.ring(.007, .0006, 28), lit, Vector3(0, .031, .0135)); on(h, Forge.ball(.0012, Vector3.ONE, 8), lit, Vector3(0, .031, .0135)); on(h, turn([[0, .005], [.004, .005], [.004, 0]], 16, .0008), "satin", Vector3(.0175, .007, -.012), X); on(h, bar(.003, .003, .008, .0008), lit, Vector3(-.0175, .007, -.016))
## Fluted, ported barrel with a deep bore. Runs from 0 to len.
static func barrel(n: Node3D, r: float, len: float, f: Variant, pos: Vector3, flutes := 6, bore := .55) -> void:
	on(n, turn([[0, 0], [0, r], [len, r], [len, r * bore], [len - r * 4, r * bore], [len - r * 4, 0]], 36, r * .1), f, pos)
	for i in flutes: var a := (i + .5) * TAU / flutes; on(n, once(["fl", r, len], func() -> Mesh: return bar(r * .32, r * .2, len * .62, r * .09, r * .15)), "ink", pos + Vector3(cos(a) * r * .97, sin(a) * r * .97, len * .45), Vector3(0, 0, a + PI / 2))
	on(n, turn([[len - r * 3.9, r * bore * .98], [len - r * 3.9, 0]], 24, 0), "ink", pos)
static func ringof(n: Node3D, k: int, r: float, z: float, mesh: Mesh, f: Variant, y := 0.0, from := 0.0) -> void:
	for i in k: var a := from + i * TAU / k; on(n, mesh, f, Vector3(cos(a) * r, y + sin(a) * r, z), Vector3(0, 0, a - PI / 2))
