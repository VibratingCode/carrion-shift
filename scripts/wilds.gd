class_name Wilds
## What grows and stands along the edge of a map in the open: thickets, hedges, rocks and iron railings.
const N := 40
const T := 2.0
const KINDS := [11, 12, 13, 14]
static var kept := {}
static func once(k: String, f: Callable) -> Variant:
	if not kept.has(k):
		kept[k] = f.call()
	return kept[k]
static func green(a: Color, b: Color, wind := 1.0) -> ShaderMaterial:
	return once("g%s%s" % [a.to_html(), b.to_html()], func() -> ShaderMaterial:
		var m := ShaderMaterial.new()
		m.shader = once("leafsh", func() -> Shader:
			var s := Shader.new()
			s.code = "shader_type spatial; render_mode cull_disabled, diffuse_burley; uniform vec3 a : source_color; uniform vec3 b : source_color; uniform float wind = 1.0;
void vertex() { vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; VERTEX.xz += wind * 0.02 * vec2(sin(TIME * 1.7 + w.x * 2.0 + w.y), cos(TIME * 1.3 + w.z * 2.0)) * smoothstep(0.1, 2.0, VERTEX.y) * (0.5 + UV.y); }
void fragment() { float v = abs(UV.x - 0.5); if (v > 0.5 * sin(3.1416 * pow(UV.y, 0.8)) + 0.02) discard; ALBEDO = mix(a, b, COLOR.r) * (0.75 + 0.35 * UV.y) * (1.0 - 0.35 * smoothstep(0.05, 0.0, v)) * COLOR.g; ROUGHNESS = 0.62; BACKLIGHT = ALBEDO * 0.6; SPECULAR = 0.12; }"
			return s)
		m.set_shader_parameter("a", a)
		m.set_shader_parameter("b", b)
		m.set_shader_parameter("wind", wind)
		return m)
## Real leaves, each one a small folded blade. where() gives a place and the way out from it.
static func leaves(n: int, size: float, sd: int, where: Callable, wide := .3) -> ArrayMesh:
	var r := RandomNumberGenerator.new()
	r.seed = sd
	var V := PackedVector3Array()
	var M := PackedVector3Array()
	var U := PackedVector2Array()
	var C := PackedColorArray()
	for i in n:
		var q: Array = where.call(r, i / float(n))
		var p: Vector3 = q[0]
		var o: Vector3 = (q[1] as Vector3).normalized()
		var tip := (o + Vector3(r.randfn(0, .5), r.randfn(0, .5) - .15, r.randfn(0, .5))).normalized() * size * r.randf_range(.7, 1.4)
		var side := tip.cross(Vector3(r.randfn(0, 1), r.randfn(0, 1), r.randfn(0, 1))).normalized() * size * wide
		var nm := (o * 1.4 + side.cross(tip).normalized() * .6).normalized()
		var c := Color(r.randf(), q[2] if q.size() > 2 else 1.0, 0)
		for k: Array in [[-1, 0], [1, 0], [1, 1], [-1, 0], [1, 1], [-1, 1]]:
			V.append(p + side * float(k[0]) + tip * float(k[1]))
			M.append(nm)
			U.append(Vector2(k[0] * .5 + .5, k[1]))
			C.append(c)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = V
	a[Mesh.ARRAY_NORMAL] = M
	a[Mesh.ARRAY_TEX_UV] = U
	a[Mesh.ARRAY_COLOR] = C
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m
static func round_(c: Vector3, s: Vector3) -> Callable:
	return func(r: RandomNumberGenerator, _k: float) -> Array:
		var u := Vector3(r.randfn(0, 1), r.randfn(0, 1), r.randfn(0, 1)).normalized()
		var d := pow(r.randf(), .35)
		return [c + u * s * d, u, .3 + .7 * d * (.65 + .35 * u.y)]
static func boxy(s: Vector3) -> Callable: # over the outside of a clipped hedge
	return func(r: RandomNumberGenerator, _k: float) -> Array:
		var a := r.randf() * (s.x * s.y * 2 + s.z * s.y * 2 + s.x * s.z)
		var x := r.randf_range(-.5, .5)
		var y := r.randf_range(.02, 1)
		var z := r.randf_range(-.5, .5)
		var f := 1.0 if r.randf() < .5 else -1.0
		var u := Vector3.UP
		if a < s.x * s.y * 2:
			z = f * .5
			u = Vector3(0, .2, f)
		elif a < s.x * s.y * 2 + s.z * s.y * 2:
			x = f * .5
			u = Vector3(f, .2, 0)
		else:
			y = 1
		return [Vector3(x * s.x, y * s.y, z * s.z) + u * r.randf_range(-.06, .03), u, .55 + .45 * y]
static func build(L: Level) -> void:
	var by := {11: [], 12: [], 13: [], 14: []}
	for k in N * N:
		if by.has(L.what[k]) and not L.at(k % N, k / N):
			by[L.what[k]].append(Vector2i(k % N, k / N))
	var place := func(c: Vector2i, s := 1.0, off := .0) -> Transform3D: return Transform3D(Basis(Vector3.UP, randf() * TAU) * Basis.from_scale(Vector3(s, s, s)), Vector3((c.x + .5) * T + randf_range(-off, off), 0, (c.y + .5) * T + randf_range(-off, off)))
	if not by[11].is_empty():
		var trunks := []
		var bush := []
		var fern := []
		for c: Vector2i in by[11]:
			var deep: bool = by[11].has(c + Vector2i.UP) and by[11].has(c + Vector2i.DOWN) and by[11].has(c + Vector2i.LEFT) and by[11].has(c + Vector2i.RIGHT)
			for k in 1 + int(deep):
				trunks.append(place.call(c, randf_range(.6, 1.1), .6))
			bush.append(place.call(c, randf_range(.85, 1.2), .25))
			fern.append(place.call(c, randf_range(.7, 1.2), .8))
		L.many(Outside.pine(), Outside.soft(Color(.07, .055, .045)), trunks)
		L.many(once("bush", func() -> Mesh: return leaves(900, .17, 5, round_(Vector3(0, .75, 0), Vector3(1.15, .95, 1.15)))), green(Color(.018, .04, .012), Color(.05, .085, .025)), bush)
		L.many(once("fern", func() -> Mesh: return leaves(130, .55, 6, func(r: RandomNumberGenerator, _k: float) -> Array: var a := r.randf() * TAU; return [Vector3(cos(a), .3, sin(a)) * .12, Vector3(cos(a), .8, sin(a)), .8])), green(Color(.03, .06, .015), Color(.09, .12, .035)), fern)
	if not by[12].is_empty():
		var xs := []
		for c: Vector2i in by[12]:
			xs.append(Transform3D(Basis(), Vector3((c.x + .5) * T, 0, (c.y + .5) * T)))
		L.many(once("hedge", func() -> Mesh: return leaves(2400, .085, 8, boxy(Vector3(2.0, 1.95, 1.9)))), green(Color(.02, .055, .014), Color(.06, .12, .03)), xs)
		var st := Roofs.begin()
		L.box(st, Vector3(0, .95, 0), Vector3(1.92, 1.82, 1.82))
		L.many(st.commit(), Outside.soft(Color(.008, .016, .005)), xs)
	if not by[13].is_empty():
		for v in 3:
			var xs := []
			var small := []
			for c: Vector2i in by[13]:
				if (c.x * 7 + c.y * 5) % 3 == v:
					xs.append(Transform3D(Basis(Vector3.UP, randf() * TAU) * Basis.from_scale(Vector3(1.05, randf_range(.85, 1.25), 1.05)), Vector3((c.x + .5) * T, randf_range(.5, .85), (c.y + .5) * T)))
					small.append(place.call(c, randf_range(.18, .34), 1.0))
			if xs.is_empty():
				continue
			var m: Mesh = once("rock%d" % v, func() -> Mesh: return Forge.lump(1.32, Vector3(1.0, 1.15, 1.0), .42, 31 + v * 7, 46))
			L.many(m, Stage.K(Color(.17, .165, .155), 1.0), xs)
			L.many(m, Stage.K(Color(.17, .165, .155), 1.0), small)
	if not by[14].is_empty():
		var bars := []
		var posts := []
		for c: Vector2i in by[14]:
			var o := Vector3((c.x + .5) * T, 0, (c.y + .5) * T)
			var some := 0
			for q: Vector2i in Coat.WAYS:
				if by[14].has(c + q) or L.what[clampi(c.x + q.x, 0, N - 1) + clampi(c.y + q.y, 0, N - 1) * N] == 0 and not L.at(c.x + q.x, c.y + q.y):
					bars.append(Transform3D(Basis(Vector3.UP, atan2(q.x, q.y)), o))
					some += 1
			if some == 0:
				for q: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT]:
					bars.append(Transform3D(Basis(Vector3.UP, atan2(q.x, q.y)), o))
			posts.append(Transform3D(Basis(), o))
		var iron := Smith.fin("cast")
		L.many(once("rail", func() -> Mesh:
			var st := Roofs.begin()
			for y: float in [.42, 1.75]:
				L.box(st, Vector3(0, y, .5), Vector3(.035, .05, 1.0))
			for k in 6:
				st.append_from(Forge.rod(.014, 1.62), 0, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 1.16, .1 + k * .165)))
				st.append_from(Forge.lathe([[0, .0], [.03, .032], [.06, .02], [.17, 0]], 8), 0, Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(0, 1.94, .1 + k * .165)))
			return st.commit()), iron, bars)
		L.many(once("railb", func() -> Mesh:
			var st := Roofs.begin()
			L.box(st, Vector3(0, .15, .5), Vector3(.3, .3, 1.0))
			L.box(st, Vector3(0, .32, .5), Vector3(.36, .06, 1.0))
			return st.commit()), Stage.K(Color(.26, .25, .23)), bars)
		L.many(once("railp", func() -> Mesh:
			var st := Roofs.begin()
			L.box(st, Vector3(0, .17, 0), Vector3(.34, .36, .34))
			st.append_from(Smith.turn([[0, .0], [0, .05], [.3, .05], [.33, .07], [.37, .05], [1.9, .04], [1.94, .075], [2.0, .06], [2.06, .075], [2.16, .05], [2.24, 0]], 14, .003), 0, Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3()))
			return st.commit()), iron, posts)
