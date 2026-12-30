class_name Outside
## The yard in front of the facility, at night, in the rain. Three lines of defence that did not hold, and the front door.
## what: 3 facade, 4 fence, 5 container, 6 barricade, 7 gate, 8 parked vehicle.
const LINES := [[30, 24], [21, 12], [12, 18]] # row of the barricade, first column of its gate
static func plan(lv: Level) -> void:
	lv.what.fill(3)
	for r in [Rect2i(8, 31, 24, 7), Rect2i(8, 22, 24, 8), Rect2i(8, 13, 24, 8), Rect2i(8, 2, 24, 10)]: lv.rooms.append(r); lv.carve(r)
	for y in range(2, Level.N): for x in Level.N: if not lv.at(x, y): lv.what[x + y * Level.N] = 4
	for q in LINES: for x in range(8, 32): lv.what[x + q[0] * Level.N] = 7 if x >= q[1] and x < q[1] + 4 else 6
	block(lv, Rect2i(11, 33, 2, 3), 8); block(lv, Rect2i(26, 33, 3, 4), 8)
	for r in [1, 2]:
		var o: Vector2i = lv.rooms[r].position; var slots := [Vector2i(2, 2), Vector2i(8, 1), Vector2i(14, 3), Vector2i(20, 1), Vector2i(4, 5), Vector2i(10, 5), Vector2i(16, 6), Vector2i(20, 5)]; var turned := randi() % 2
		for i in slots.size():
			if randf() < .2: continue
			var across := (i + turned) % 2 == 0; var at: Vector2i = o + slots[i]; block(lv, Rect2i(at, Vector2i(3, 1) if across else Vector2i(1, 3 if slots[i].y < 5 else 2)), 5)
	for p in [Vector2i(12, 8), Vector2i(13, 8), Vector2i(17, 10), Vector2i(23, 8), Vector2i(24, 8), Vector2i(27, 6), Vector2i(10, 5), Vector2i(29, 10)]: block(lv, Rect2i(p, Vector2i(1, 1)), 6)
static func block(lv: Level, r: Rect2i, k: int) -> void:
	for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x): lv.open[x + y * Level.N] = 0; lv.what[x + y * Level.N] = k
static func at3(x: float, z: float, y := 0.0) -> Vector3: return Vector3(x * 2, y, z * 2)
static func soft(c: Color, r := .9) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = r; return m
## Fences, containers and barricades, wherever the plan says.
static func pieces(lv: Level, _th: Dictionary) -> void:
	var N := Level.N; var bars := []; var mesh := []
	for y in N: for x in N:
		if lv.at(x, y): continue
		match lv.what[x + y * N]:
			6: bars.append(Transform3D(Basis(Vector3.UP, PI / 2 if not lv.plan.is_empty() and lv.what[x - 1 + y * N] != 6 and lv.what[x + 1 + y * N] != 6 and (lv.what[x + (y - 1) * N] == 6 or lv.what[x + (y + 1) * N] == 6) else 0.0), at3(x + .5, y + .5)))
			4: for q in [[1, 0], [-1, 0], [0, 1], [0, -1]]: if lv.at(x + q[0], y + q[1]): mesh.append(Transform3D(Basis(Vector3.UP, atan2(q[0], q[1])), at3(x + .5 + q[0] * .45, y + .5 + q[1] * .45)))
	var cargo := {0: [], 1: [], 2: [], 3: []}; var used := {}; var short := []
	for y in N: for x in N:
		if lv.what[x + y * N] != 5 or lv.at(x, y) or used.has(Vector2i(x, y)): continue
		var across: bool = lv.what[x + 1 + y * N] == 5 and not lv.at(x + 1, y); var n := 0; while not lv.at(x + (n if across else 0), y + (0 if across else n)) and lv.what[x + (n if across else 0) + (y + (0 if across else n)) * N] == 5: used[Vector2i(x + (n if across else 0), y + (0 if across else n))] = true; n += 1
		var t := Transform3D(Basis(Vector3.UP, 0.0 if across else PI / 2), at3(x + (n * .5 if across else .5), y + (.5 if across else n * .5))); if n == 3: cargo[randi() % 4].append(t)
		else: short.append(Transform3D(t.basis * Basis.from_scale(Vector3(n / 3.0, 1, 1)), t.origin))
	for k: int in cargo: container(lv, cargo[k] + (short if k == 1 else []), [Color(.34, .1, .05), Color(.08, .17, .2), Color(.3, .25, .12), Color(.16, .19, .14)][k])
	# concrete blocks, two high, wire on top
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var jersey := Smith.slab([[-.42, 0], [.42, 0], [.4, .16], [.18, .42], [.13, 1.08], [-.13, 1.08], [-.18, .42], [-.4, .16]], 1.94, .02, .02)
	st.append_from(jersey, 0, Transform3D(Basis(), Vector3())); st.append_from(jersey, 0, Transform3D(Basis.from_scale(Vector3(.98, .9, .9)), Vector3(.03, 1.06, 0))); lv.many(st.commit(), steel(lv, Color(.34, .34, .33), 0, 0), bars)
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.append_from(Forge.coil(.3, .012, 2.0, 5), 0, Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-1.0, 2.3, 0))); var wire := st.commit(); lv.many(wire, steel(lv, Color(.5, .5, .5), 0, .9), bars)
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); for x in [-1.0]: lv.box(st, Vector3(x, 1.6, 0), Vector3(.09, 3.2, .09))
	lv.box(st, Vector3(0, 3.1, 0), Vector3(2, .05, .05)); lv.box(st, Vector3(0, .08, 0), Vector3(2, .05, .05)); lv.many(st.commit(), steel(lv, Color(.36, .37, .38), 0, .8), mesh); lv.many(wire, steel(lv, Color(.5, .5, .5), 0, .9), mesh.map(func(t: Transform3D) -> Transform3D: return t.translated(Vector3(0, 1.0, 0))))
	var net := PlaneMesh.new(); net.size = Vector2(2, 3); net.orientation = PlaneMesh.FACE_Z; var nm := ShaderMaterial.new(); nm.shader = Shader.new(); nm.shader.code = "shader_type spatial; render_mode cull_disabled; void fragment() { vec2 p = UV * vec2(2.0, 3.0) * 9.0; vec2 q = abs(fract(vec2(p.x + p.y, p.x - p.y)) - 0.5); float w = fwidth(p.x) * 0.9; float a = smoothstep(0.44 - w, 0.47, max(q.x, q.y)); ALBEDO = vec3(0.32, 0.33, 0.34); METALLIC = 0.7; ROUGHNESS = 0.45; ALPHA = a * 0.85; }"
	lv.many(net, nm, mesh.map(func(t: Transform3D) -> Transform3D: return t.translated(Vector3(0, 1.6, 0))), false)
static func dress(lv: Level, th: Dictionary) -> void:
	pieces(lv, th); var wall: Color = th.wall; var posts := []; var st: SurfaceTool
	facade(lv, wall); woods(lv, [])
	# light: floods over each line, aimed down at the yard
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); lv.box(st, Vector3(0, 2.6, 0), Vector3(.14, 5.2, .14)); lv.box(st, Vector3(0, 5.2, .25), Vector3(.9, .28, .3)); var glow := SurfaceTool.new(); glow.begin(Mesh.PRIMITIVE_TRIANGLES); for x in [-.22, .22]: lv.box(glow, Vector3(x, 5.17, .42), Vector3(.36, .2, .02))
	for q in LINES: for x in [9.5, 16.5, 23.0, 30.5]: posts.append(Transform3D(Basis(), at3(x, q[0] + .5))); lv.lamps.append(at3(x, q[0] + 1.6, 4.6))
	for x in [10.5, 20.0, 29.5]: lv.lamps.append(at3(x, 3.4, 4.8)); lv.lamps.append(at3(x, 36.0, 4.6))
	lv.many(st.commit(), lv.wmat(Color(.2, .21, .22), 0, .8), posts); lv.many(glow.commit(), lv.wmat(th.lamp, 0, 0, th.lamp, 6.0), posts, false)
	for p: Vector3 in lv.lamps: var l := OmniLight3D.new(); l.position = p; l.light_color = th.lamp; l.light_energy = 3.0; l.omni_range = 13; l.omni_attenuation = 1.2; l.distance_fade_enabled = true; l.distance_fade_begin = 34; l.distance_fade_length = 8; l.light_volumetric_fog_energy = 1.2; l.set_meta("bad", false); lv.add_child(l); l.add_to_group("lamps")
	for i in 3: gate(lv, i)
	var a := Rides.technical(); a.position = at3(12, 34.5); a.rotation.y = .06; lv.add_child(a); var b := Rides.bird(); b.position = at3(27.5, 35.4); b.rotation.y = PI * .96; lv.add_child(b)
static func gate(lv: Level, i: int) -> void:
	var n := Node3D.new(); n.position = at3(LINES[i][1] + 2, LINES[i][0] + .5); lv.add_child(n); var s := Node3D.new(); s.name = "Leaf"; n.add_child(s)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); lv.box(st, Vector3(0, 1.25, 0), Vector3(7.9, 2.4, .1)); for k in 17: lv.box(st, Vector3(-3.9 + k * .4875, 1.25, 0), Vector3(.1, 2.5, .22))
	for y in [.15, 1.3, 2.45]: lv.box(st, Vector3(0, y, 0), Vector3(7.95, .14, .26))
	var m := MeshInstance3D.new(); m.mesh = st.commit(); m.material_override = lv.wmat(Color(.28, .29, .3), 0, .7); s.add_child(m); Smith.on(s, Smith.bar(7.8, .34, .24, .01), "hazard", Vector3(0, 1.85, .02))
	for x in [-4.1, 4.1]: Smith.on(n, Smith.bar(.36, 3.3, .5, .03), "hazard", Vector3(x, 1.6, 0)); var l := MeshInstance3D.new(); l.name = "Lamp%d" % int(x > 0); l.mesh = Forge.ball(.13); l.material_override = Smith.fin("l_red"); l.position = Vector3(x, 3.4, 0); n.add_child(l)
	lv.gates.append(n)
## Yard things stay steel and concrete, also where the walls are tiled or papered.
static func steel(lv: Level, c: Color, flesh: float, metal: float) -> ShaderMaterial: var m := lv.wmat(c, flesh, metal); m.set_shader_parameter("style", 0); return m
static func container(lv: Level, xs: Array, c: Color) -> void:
	if xs.is_empty(): return
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var L := 5.9; var H := 2.55; var W := 1.9
	lv.box(st, Vector3(0, H / 2 + .05, 0), Vector3(L - .16, H - .16, W - .16))
	for k in 23: for z in [-1, 1]: lv.box(st, Vector3(-L / 2 + .3 + k * (L - .6) / 22, H / 2 + .05, z * (W / 2 - .05)), Vector3(.12, H - .3, .08))
	for x in [-1, 1]:
		for z in [-1, 1]: lv.box(st, Vector3(x * (L / 2 - .06), H / 2 + .05, z * (W / 2 - .06)), Vector3(.14, H, .14)); lv.box(st, Vector3(x * (L / 2 - .02), H / 2, z * .22), Vector3(.05, H - .3, .05)); lv.box(st, Vector3(x * (L / 2 - .02), H / 2, z * .62), Vector3(.05, H - .3, .05))
		for y in [.1, H]: lv.box(st, Vector3(x * (L / 2 - .06), y, 0), Vector3(.14, .16, W))
	for z in [-1, 1]: for y in [.1, H]: lv.box(st, Vector3(0, y, z * (W / 2 - .06)), Vector3(L, .16, .14))
	for k in 11: lv.box(st, Vector3(-L / 2 + .45 + k * .5, H + .02, 0), Vector3(.16, .05, W - .2))
	lv.many(st.commit(), steel(lv, c, 0, .35), xs)
static func facade(lv: Level, wall: Color) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var Z := 3.9; var H := 15.0
	for s in [-1, 1]: lv.box(st, Vector3(40 + s * 25, H / 2, Z - 2), Vector3(40, H, 4))
	lv.box(st, Vector3(40, H - 3.8, Z - 2), Vector3(12, 7.6, 4)); lv.box(st, Vector3(40, H + .4, Z - 1.6), Vector3(90, .8, 4.4))
	for k in 23: var x := 2.0 + k * 3.45; if absf(x - 40) > 5.5: lv.box(st, Vector3(x, H / 2, Z + .15), Vector3(.7, H, .5)); lv.box(st, Vector3(x, .5, Z + .3), Vector3(1.1, 1, .8))
	for y in [3.6, 7.4, 11.2]: for s in [-1, 1]: lv.box(st, Vector3(40 + s * 25.5, y, Z + .1), Vector3(39, .3, .4))
	for s in [-1, 1]: lv.box(st, Vector3(40 + s * 5.4, 3.7, Z + .35), Vector3(1.2, 7.4, 1.2))
	lv.box(st, Vector3(40, 7.8, Z + .35), Vector3(12, 1.0, 1.2)); lv.many(st.commit(), lv.wmat(wall, .0, .3), [Transform3D()])
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); for q in [[8.0, .5], [9.4, .35], [68.0, .5], [70.0, .7], [24.0, .3]]: var c := CylinderMesh.new(); c.top_radius = q[1]; c.bottom_radius = q[1]; c.height = H; c.radial_segments = 20; st.append_from(c, 0, Transform3D(Basis(), Vector3(q[0], H / 2, Z + .8)))
	for y in [2.0, 6.0, 10.0]: for q in [8.0, 69.0]: lv.box(st, Vector3(q + .7, y, Z + .7), Vector3(3.4, .2, 1.7))
	lv.many(st.commit(), lv.wmat(Color(.3, .2, .13), 0, .6), [Transform3D()])
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); for k in 22: var x := 3.8 + k * 3.45; if absf(x - 40) > 7 and k % 5 != 2: for y in [5.4, 9.2]: if (k * 7 + int(y)) % 3: lv.box(st, Vector3(x, y, Z + .03), Vector3(1.7, .7, .06))
	lv.many(st.commit(), lv.wmat(Color(.5, .3, .1), 0, 0, Color(1, .62, .25), 1.7), [Transform3D()], false)
	var dark := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(11, 8, .1); dark.mesh = bm; dark.material_override = soft(Color(.01, .002, .002)); dark.position = Vector3(40, 4, Z - 3.6); lv.add_child(dark); var red := OmniLight3D.new(); red.position = Vector3(40, 3.4, Z - 1.2); red.light_color = Color(1, .08, .03); red.light_energy = 7; red.omni_range = 9; lv.add_child(red)
	for x in [36.0, 44.0]: for k in 5: var f := MeshInstance3D.new(); f.mesh = Forge.lump(.9, Vector3(.7, 1.3, .6), .35, k + int(x)); f.material_override = Forge.mat("flesh"); f.position = Vector3(x + randf_range(-.6, .6), .6 + k * 1.5, Z + .5); f.rotation.z = randf() * 3; lv.add_child(f)
	var sign_ := Label3D.new(); sign_.text = "RECEIVING"; var fo := SystemFont.new(); fo.font_names = PackedStringArray(["Impact", "Bahnschrift", "Arial Black"]); sign_.font = fo; sign_.font_size = 220; sign_.pixel_size = .011; sign_.modulate = Color(.62, .5, .36); sign_.outline_size = 0; sign_.position = Vector3(40, 9.6, Z + .1); sign_.shaded = false; lv.add_child(sign_)
## Bare pines. spots: where to put them, or [] for all round the fence.
static func pine() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.append_from(Forge.sweep([Vector3(), Vector3(.08, 4, .05), Vector3(0, 9.5, 0)], func(t: float) -> float: return .2 * (1 - t) + .015, 8, 12), 0, Transform3D())
	for i in 34: var y := 1.8 + i * .22; var a := i * 2.4; var l := (10 - y) * .27 * (.7 + .5 * absf(sin(i * 7.3))); var o := Vector3(.05, y, .03); var e := o + Vector3(cos(a) * l, -l * .28, sin(a) * l); st.append_from(Forge.sweep([o, o.lerp(e, .5) + Vector3(0, .12, 0), e], func(t: float) -> float: return .035 * (1 - t) + .006, 4, 4), 0, Transform3D())
	return st.commit()
static func woods(lv: Node3D, spots: Array) -> void:
	var xs := spots
	if xs.is_empty():
		for k in 210:
			var p := Vector2(randf_range(-22, 102), randf_range(4, 104))
			if not Rect2(13, 0, 54, 79).has_point(p): xs.append(Transform3D(Basis(Vector3.UP, randf() * TAU) * Basis.from_scale(Vector3.ONE * randf_range(.7, 1.35)), Vector3(p.x, -.1, p.y)))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = pine(); mm.instance_count = xs.size(); for i in xs.size(): mm.set_instance_transform(i, xs[i])
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = soft(Color(.055, .045, .04)); n.name = "Woods"; lv.add_child(n)
	if lv is Level and not lv.plan.is_empty() and lv.plan.floors.size() > 1: # nothing may lie under a floor that has another one below it
		for q: Rect2 in [Rect2(-170, -170, 170, 420), Rect2(80, -170, 170, 420), Rect2(0, -170, 80, 170), Rect2(0, 80, 80, 170)]:
			var pm := PlaneMesh.new()
			pm.size = q.size
			var e := MeshInstance3D.new()
			e.mesh = pm
			e.material_override = soft(Color(.075, .068, .055), .95)
			e.position = Vector3(q.get_center().x, -.06, q.get_center().y)
			lv.add_child(e)
		return
	var gm := PlaneMesh.new(); gm.size = Vector2(420, 420); var g := MeshInstance3D.new(); g.mesh = gm; var m := soft(Color(.075, .068, .055), .95); g.material_override = m; g.position = Vector3(40, -.06, 40); lv.add_child(g)
## Streaks that wrap round whatever the camera looks at.
static func rain() -> MultiMeshInstance3D:
	var q := QuadMesh.new(); q.size = Vector2(1, 1); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q; mm.instance_count = 2600; for i in 2600: mm.set_instance_transform(i, Transform3D(Basis(), Vector3(randf(), randf(), randf())))
	var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = "shader_type spatial; render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, skip_vertex_transform, blend_add, fog_disabled;
uniform vec3 at; uniform vec3 blow = vec3(1.4, -19.0, 0.8); uniform vec2 shape = vec2(0.55, 0.011); uniform vec3 hue = vec3(0.25, 0.29, 0.35); uniform sampler2D dry : filter_nearest, repeat_disable; uniform bool roofed = false; uniform float under = 2.7; uniform float wide = 26.0; varying float k;
void vertex() { vec3 s = MODEL_MATRIX[3].xyz; vec3 b = vec3(wide, 15.0, wide); vec3 p = mod(s * b * 3.0 + blow * TIME * (0.85 + 0.3 * fract(s.x * 91.0)) - at, b) - b * 0.5 + at + vec3(0.0, 1.0, 0.0); vec3 d = normalize(blow); vec3 side = normalize(cross(d, CAMERA_POSITION_WORLD - p)); vec3 v = p + d * VERTEX.y * shape.x + side * VERTEX.x * shape.y; k = step(0.0, p.y) * smoothstep(1.0, 3.0, distance(p, CAMERA_POSITION_WORLD)); if (roofed && p.y < under && textureLod(dry, p.xz / 80.0, 0.0).r > 0.5) k = 0.0; VERTEX = (VIEW_MATRIX * vec4(v, 1.0)).xyz; }
void fragment() { ALBEDO = hue; ALPHA = k * 0.3 * (shape.x < 0.1 ? 2.6 * smoothstep(0.5, 0.1, length(UV - 0.5)) : 1.0 - abs(UV.y * 2.0 - 1.0)); }"
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = m; n.custom_aabb = AABB(Vector3(-300, -50, -300), Vector3(700, 100, 700)); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return n
static var sky_: Sky
static func sky() -> Sky:
	if sky_: return sky_
	var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = "shader_type sky; uniform float bolt = 0.0; uniform float burn = 0.0;
vec2 h2(vec2 p) { p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3))); return fract(sin(p) * 43758.5) * 2.0 - 1.0; } float n2(vec2 x) { vec2 i = floor(x), f = fract(x), u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return 0.5 + 0.7 * mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y); } float fbm(vec2 x) { return n2(x) * 0.5 + n2(x * 2.1) * 0.27 + n2(x * 4.3) * 0.15 + n2(x * 8.7) * 0.08; }
void sky() { float y = max(EYEDIR.y, 0.0); vec2 p = EYEDIR.xz / (y + 0.16); float c = fbm(p * 1.3 + 3.0); float e = fbm(p * 3.1 - 7.0); vec3 col = mix(vec3(0.016, 0.021, 0.034), vec3(0.075, 0.088, 0.115), smoothstep(0.35, 0.75, c)) * (0.7 + 0.6 * e); vec3 md = normalize(vec3(-0.45, 0.42, 0.5)); float a = dot(EYEDIR, md); col += vec3(0.55, 0.62, 0.72) * (smoothstep(0.9988, 0.9992, a) * 1.2 + pow(max(a, 0.0), 90.0) * 0.35) * (1.0 - 0.75 * smoothstep(0.4, 0.7, c)); col += vec3(0.55, 0.62, 0.85) * bolt * smoothstep(0.3, 0.8, c) * 1.5; float g = pow(max(dot(normalize(EYEDIR + vec3(0.0, 0.0001, 0.0)), vec3(0.0, 0.0, -1.0)), 0.0), 7.0) * exp(-y * 5.0); col += vec3(1.0, 0.3, 0.06) * g * burn * (0.5 + e); col = mix(vec3(0.03, 0.036, 0.05) + vec3(0.5, 0.13, 0.03) * burn * pow(max(-EYEDIR.z, 0.0), 5.0), col, smoothstep(0.0, 0.16, EYEDIR.y)); COLOR = col; }"
	sky_ = Sky.new(); sky_.sky_material = m; sky_.radiance_size = Sky.RADIANCE_SIZE_64; return sky_
## A searchlight tower. Shoot the generator at its foot.
static func tower() -> Node3D:
	var n := Node3D.new(); for x in [-.42, .42]: for z in [-.42, .42]: Smith.on(n, Smith.bar(.08, 6.0, .08, .01), "park", Vector3(x, 3, z))
	for y in [1.2, 2.4, 3.6, 4.8]: for s in [-1, 1]: Smith.on(n, Smith.bar(1.2, .04, .04), "park", Vector3(0, y, s * .42), Vector3(0, 0, .8 * s)); Smith.on(n, Smith.bar(.04, .04, 1.2), "park", Vector3(s * .42, y, 0), Vector3(.8 * s, 0, 0))
	Smith.on(n, Smith.bar(1.5, .1, 1.5, .02), "park", Vector3(0, 6, 0)); Smith.on(n, Smith.bar(.7, .7, .7, .03), "hazard", Vector3(0, .4, 0)); Smith.on(n, Forge.ball(.07), "l_red", Vector3(0, .85, .2)); Smith.on(n, Smith.turn([[-.3, 0], [-.3, .3], [.2, .38], [.25, .36], [.2, 0]], 30), "slate", Vector3(0, 6.6, 0)); Smith.weld(n); return n
static func coolant() -> Node3D:
	var n := Node3D.new(); Smith.on(n, Smith.turn([[0, 0], [0, .5], [.06, .54], [1.7, .54], [1.95, .4], [2.05, .15], [2.05, 0]], 36, .02), "glacier", Vector3(), Vector3(-PI / 2, 0, 0)); for y in [.35, 1.35]: Smith.on(n, Forge.ring(.55, .035), "polar", Vector3(0, y, 0))
	for k in 3: Smith.on(n, Smith.bar(.18, .7, .03), "l_cyan", Vector3(sin(k * 2.1) * .55, .9, cos(k * 2.1) * .55), Vector3(0, k * 2.1, 0))
	Smith.on(n, Forge.ring(.14, .02), "l_red", Vector3(0, 2.15, 0)); Smith.on(n, Forge.rod(.04, .2), "satin", Vector3(0, 2.08, 0), Vector3(PI / 2, 0, 0)); Smith.weld(n); return n
