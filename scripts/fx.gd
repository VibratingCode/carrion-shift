class_name Fx extends Node3D
## Particles (closed-form, GPU animated), tumbling meat, limbs, casings, and the persistent blood map.
class Pool:
	var mm := MultiMesh.new()
	var mat := ShaderMaterial.new()
	var at := 0
	var cap := 0
class Bits:
	var mm := MultiMesh.new()
	var cap := 0
	var at := 0
	var tag := {} # index -> [bleeds, shade], so a new blood colour reaches old meat too
	var live := {} # index -> [pos, vel, basis, axis, spin, size, bleeds]
class Limb:
	var age := 0.0
	var kind: Lib.Kind
	var mask := 0
	var cen := Vector3()
	var pos := Vector3()
	var vel := Vector3()
	var basis := Basis()
	var axis := Vector3.UP
	var spin := 0.0
	var size := 1.0
	var rest := false
	var tint := 0.0
	var ichor := false
	var drip := 0.0
class Painter extends Node2D:
	var q: Array = []
	var tex: Texture2D
	func _draw() -> void:
		for s: Array in q:
			draw_set_transform(s[0], s[2], Vector2.ONE)
			var r: float = s[1]
			draw_texture_rect_region(tex, Rect2(-r, -r, r * 2, r * 2), Rect2((s[4] % 4) * 256, (s[4] / 4) * 256, 256, 256), s[3])
		q.clear()
## Blood colours. "red" is the original look, to the digit; everything else is mixed from one picked colour.
const INKS := [["red", "Red", Color(.62, .02, .015)], ["pink", "Pink", Color(1, .25, .62)], ["orange", "Orange", Color(1, .42, .02)], ["yellow", "Yellow", Color(1, .86, .05)], ["green", "Green", Color(.15, .95, .12)], ["blue", "Blue", Color(.06, .3, 1)], ["purple", "Purple", Color(.55, .08, 1)], ["black", "Oil", Color(0, 0, 0)], ["rain", "Rainbow", Color(1, 0, 1)]]
var red := Color(.15, .003, .002)
var ichor_ := Color(.2, .23, .015)
var meat_c := Color(.24, .018, .013)
var ichor_m := Color(.42, .4, .06)
var rain := false
var gore := 2 # 0 low, 1 medium, 2 high
var amount := 1.0
func set_gore(k: int) -> void: gore = clampi(k, 0, 2); amount = [.22, .55, 1.0][gore]
func some(n: int) -> int: return n if gore == 2 else int(n * amount + randf())
static func wetness(c: Color, k: float) -> Color: var q := c.srgb_to_linear(); return Color(q.r * k, q.g * k, q.b * k)
func set_blood(id: String, pick: Color) -> void:
	rain = id == "rain"; var G := func(n: String, c: Color) -> void: RenderingServer.global_shader_parameter_set(n, Vector3(c.r, c.g, c.b))
	RenderingServer.global_shader_parameter_set("bloodr", 1.0 if rain else 0.0)
	if id == "red":
		red = Color(.15, .003, .002); ichor_ = Color(.2, .23, .015); meat_c = Color(.24, .018, .013); ichor_m = Color(.42, .4, .06)
		G.call("bloodc", Color(.17, .004, .003)); G.call("bloodd", Color(.045, .001, .001)); G.call("ichorc", Color(.3, .32, .02)); G.call("ichord", Color(.1, .13, .01))
	else:
		var c := pick; var e := c; e.h = fposmod(c.h + .07, 1.0); e.v = c.v * .85; var k := .34 + .22 * c.srgb_to_linear().get_luminance()
		red = wetness(c, k * .9); ichor_ = wetness(e, k * .9); meat_c = wetness(c, k * 1.1) + Color(.012, .01, .01); ichor_m = wetness(e, k * 1.2) + Color(.012, .01, .01)
		G.call("bloodc", wetness(c, k)); G.call("bloodd", wetness(c, k * .3)); G.call("ichorc", wetness(e, k)); G.call("ichord", wetness(e, k * .35))
	for i in walls.instance_count: var q := walls.get_instance_custom_data(i); walls.set_instance_color(i, tone(q.g > .5) * q.b)
	for b: Bits in [meat, guts]: for i: int in b.tag: b.mm.set_instance_color(i, Color(chunk_tone(b.tag[i][0] == 2) * float(b.tag[i][1]), 1))
func tone(ichor: bool) -> Color: return wetness(Color.from_hsv(randf(), .95, 1), .42) if rain else (ichor_ if ichor else red)
func chunk_tone(ichor: bool) -> Color: return wetness(Color.from_hsv(randf(), .9, 1), .45) if rain else (ichor_m if ichor else meat_c)
var now := 0.0
var mix: Pool
var glow: Pool
var smoke: Pool
var fire: Pool # what the flamethrower throws
var meat: Bits
var guts: Bits
var brass: Bits
var limbs: Array[Limb] = []
var level: Level
var vp := SubViewport.new()
var painter := Painter.new()
var px := 4096
var walls := MultiMesh.new()
var wall_at := 0
var land := {} # time bucket -> landing splats
var bucket := 0
var lights: Array = []
var wind := 0.0 # on the road everything that is let go of falls behind
func _init() -> void:
	smoke = pool("fx_mix", 900, -1)
	mix = pool("fx_mix", 5000, 0)
	glow = pool("fx_add", 3500, 1)
	fire = pool("fire", 1700, -2)
	meat = bits(chunk_mesh(), wet(), 520)
	guts = bits(gut_mesh(), wet(), 130)
	var cyl := CylinderMesh.new(); cyl.top_radius = .011; cyl.bottom_radius = .013; cyl.height = .075; cyl.radial_segments = 8; cyl.rings = 1
	var bm := StandardMaterial3D.new(); bm.albedo_color = Color(.8, .55, .2); bm.metallic = .9; bm.roughness = .3
	brass = bits(cyl, bm, 320)
	vp.size = Vector2i(px, px); vp.disable_3d = true; vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	vp.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
	add_child(vp)
	painter.tex = load("res://textures/splats.png")
	var cm := CanvasItemMaterial.new(); cm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	painter.material = cm
	vp.add_child(painter)
	walls.transform_format = MultiMesh.TRANSFORM_3D; walls.use_colors = true; walls.use_custom_data = true
	var qm := BoxMesh.new(); walls.mesh = qm; walls.instance_count = 700
	var wm := ShaderMaterial.new(); wm.shader = load("res://shaders/splat3d.gdshader"); wm.set_shader_parameter("atlas", painter.tex)
	var wi := MultiMeshInstance3D.new(); wi.multimesh = walls; wi.material_override = wm; wi.custom_aabb = AABB(Vector3(-20, -5, -20), Vector3(140, 20, 140)); wi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wi)
	for i in 5:
		var l := OmniLight3D.new(); l.visible = false; l.omni_range = 9; Lib.casts(l, i == 0); add_child(l); lights.append([l, 0.0, 1.0, 0.0])
func wet() -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = false; m.roughness = .16; m.metallic_specular = .7
	return m
func pool(sh: String, cap: int, pri: int) -> Pool:
	var p := Pool.new()
	p.cap = cap
	p.mat.shader = load("res://shaders/%s.gdshader" % sh); p.mat.render_priority = pri
	p.mm.transform_format = MultiMesh.TRANSFORM_3D; p.mm.use_colors = true; p.mm.use_custom_data = true
	p.mm.mesh = QuadMesh.new(); p.mm.instance_count = cap
	for i in cap: p.mm.set_instance_transform(i, Transform3D(Vector3(), Vector3(), Vector3(), Vector3(-99, 1, 0)))
	var n := MultiMeshInstance3D.new(); n.multimesh = p.mm; n.material_override = p.mat; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-20, -5, -20), Vector3(140, 30, 140))
	add_child(n)
	return p
func bits(mesh: Mesh, mat: Material, cap: int) -> Bits:
	var b := Bits.new(); b.cap = cap
	b.mm.transform_format = MultiMesh.TRANSFORM_3D; b.mm.use_colors = true; b.mm.mesh = mesh; b.mm.instance_count = cap
	for i in cap: b.mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .0001), Vector3(0, -50, 0)))
	var n := MultiMeshInstance3D.new(); n.multimesh = b.mm; n.material_override = mat; n.custom_aabb = AABB(Vector3(-20, -60, -20), Vector3(140, 90, 140))
	add_child(n)
	return b
func chunk_mesh() -> ArrayMesh:
	var s := SphereMesh.new(); s.radius = 1; s.height = 2; s.radial_segments = 18; s.rings = 10
	var a := s.get_mesh_arrays(); var v: PackedVector3Array = a[0]; var c := PackedColorArray(); var f := FastNoiseLite.new(); f.frequency = .8; f.seed = 4
	for i in v.size():
		var p := v[i]; var q := f.get_noise_3dv(p); var r := f.get_noise_3dv(p * 2.7 + Vector3(9, 0, 0))
		v[i] = Vector3(p.x, p.y * .62, p.z * 1.25) * (1 + q * .85 + r * .35)
		c.append(Color(.75, .62, .45) if r > .27 else Color(.95, .5, .4).lerp(Color(1.0, .9, .85), clampf(q + .5, 0, 1)))
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in v.size(): st.set_color(c[i]); st.set_smooth_group(0); st.add_vertex(v[i])
	for i: int in a[Mesh.ARRAY_INDEX]: st.add_index(i)
	st.generate_normals()
	return st.commit()
func gut_mesh() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var N := 54; var R := 9; var pts := []
	for i in N + 1:
		var t := i / float(N) * 9.0
		pts.append(Vector3(sin(t * 1.1) * .8 + sin(t * 2.3) * .3, .2 + .15 * sin(t * 3.1), t * .3 - 1.35 + cos(t * 1.7) * .5))
	for i in N + 1:
		var d: Vector3 = (pts[mini(i + 1, N)] - pts[maxi(i - 1, 0)]).normalized(); var x := d.cross(Vector3.UP).normalized(); var y := x.cross(d)
		var r := .15 * (1 + .28 * absf(sin(i * .9))) * (sin(i / float(N) * PI) * .5 + .5)
		for j in R:
			var a := j * TAU / R; st.set_color(Color(1, .62, .5) * (.8 + .2 * absf(sin(i * .9)))); st.set_smooth_group(0); st.add_vertex(pts[i] + (x * cos(a) + y * sin(a)) * r)
	for i in N:
		for j in R:
			var a := i * R + j; var b := i * R + (j + 1) % R
			for q in [a, b, a + R, b, b + R, a + R]: st.add_index(q)
	st.generate_normals()
	return st.commit()
func reset(l: Level) -> void:
	for i in fire.cap: fire.mm.set_instance_transform(i, Transform3D(Vector3(), Vector3(), Vector3(), Vector3(-99, 1, 0)))
	level = l; wind = 0; limbs.clear(); land.clear(); painter.q.clear()
	for b: Bits in [meat, guts, brass]:
		b.live.clear()
		for i in b.cap: b.mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .0001), Vector3(0, -50, 0)))
	for i in walls.instance_count: walls.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .0001), Vector3(0, -50, 0)))
	vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE
	painter.queue_redraw(); vp.render_target_update_mode = SubViewport.UPDATE_ONCE
## Every floor of a map has a sheet of its own for what gets spilt on it.
var pages := {}
var page_at := 0
func turn_to(i: int) -> void:
	if i == page_at:
		return
	pages[page_at] = [vp, painter]
	if not pages.has(i):
		var v := SubViewport.new()
		v.size = Vector2i(px, px)
		v.disable_3d = true
		v.transparent_bg = true
		v.render_target_update_mode = SubViewport.UPDATE_DISABLED
		v.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
		add_child(v)
		var q := Painter.new()
		q.tex = painter.tex
		q.material = painter.material
		v.add_child(q)
		pages[i] = [v, q]
	vp = pages[i][0]
	painter = pages[i][1]
	page_at = i
func one_page() -> void:
	if pages.is_empty():
		page_at = 0
		return
	pages[page_at] = [vp, painter]
	var keep: int = pages.keys()[0]
	for i: int in pages:
		if i != keep:
			pages[i][0].queue_free()
	vp = pages[keep][0]
	painter = pages[keep][1]
	pages.clear()
	page_at = 0
## The floors have changed places by this much: what lies and flies about goes along.
func shift(dy: float) -> void:
	land.clear()
	for b: Bits in [meat, guts, brass]:
		b.live.clear()
		lift_(b.mm, b.cap, dy, -45.0, 90.0)
	lift_(walls, walls.instance_count, dy, -45.0, 90.0)
	for l in limbs:
		l.pos.y += dy
		l.rest = true
	for p: Pool in [smoke, mix, glow, fire]:
		for i in mini(260, p.cap):
			var k := posmod(p.at - i, p.cap)
			var x := p.mm.get_instance_transform(k)
			x.basis.x.y += dy
			p.mm.set_instance_transform(k, x)
	for e: Array in lights:
		e[0].position.y += dy
static func lift_(mm: MultiMesh, n: int, dy: float, from: float, to: float) -> void:
	for i in n:
		var x := mm.get_instance_transform(i)
		if x.origin.y > from and x.origin.y < to:
			x.origin.y += dy
			mm.set_instance_transform(i, x)
## What lies on the floor above is out of sight until that floor is.
func park(away: bool, tall: float) -> void:
	for b: Bits in [meat, guts, brass]:
		lift_(b.mm, b.cap, 500.0 if away else -500.0, tall - 1.0 if away else 400.0, 90.0 if away else 900.0)
	lift_(walls, walls.instance_count, 500.0 if away else -500.0, tall - 1.0 if away else 400.0, 90.0 if away else 900.0)
func spawn(p: Pool, pos: Vector3, vel: Vector3, size: float, life: float, col: Color, shape := 0.0, stretch := 0.0, grav := 0.0, drag := 0.0, grow := 0.0, power := 0.0) -> void:
	p.at = (p.at + 1) % p.cap
	if wind > 0 and p != glow: vel.z -= wind
	p.mm.set_instance_transform(p.at, Transform3D(pos, vel, Vector3(size, stretch, grav), Vector3(now, life, drag)))
	p.mm.set_instance_color(p.at, col)
	p.mm.set_instance_custom_data(p.at, Color(shape, randf(), grow, power))
## A gob of burning fuel, let go of a moment ago. It strikes something after `hit` seconds and carries on along `then`.
func gob(kind: int, pos: Vector3, vel: Vector3, size: float, grow: float, life: float, grav: float, drag: float, hit: float, then: Vector3, heat := 1.0, ago := 0.0) -> void:
	fire.at = (fire.at + 1) % fire.cap
	fire.mm.set_instance_transform(fire.at, Transform3D(pos, vel, Vector3(size, grow, grav), Vector3(now - ago, life, drag)))
	fire.mm.set_instance_color(fire.at, Color(then.x, then.y, then.z, 1)); fire.mm.set_instance_custom_data(fire.at, Color(hit, randf(), kind, heat))
## ---------- blood ----------
func splat(x: float, z: float, r: float, ichor := false, a := .55, big := true) -> void:
	if wind > 0: return
	if gore < 2: r *= [.5, .75][gore]; a *= [.55, .8][gore]
	painter.q.append([Vector2(x, z) * (px / Level.SIZE), r * px / Level.SIZE * 1.9, randf() * TAU, Color(0, 1, 0, a) if ichor else Color(1, 0, 0, a), randi() % 10 if big else 10 + randi() % 6])
func scorch(x: float, z: float, r: float) -> void:
	if wind > 0: return
	painter.q.append([Vector2(x, z) * (px / Level.SIZE), r * px / Level.SIZE * 1.6, randf() * TAU, Color(0, 0, 1, .75), randi() % 10])
## How far into a wall it looks for something to stick to: a thin wall stands in the middle of its tile.
const DEEP := 1.4
func wall_splat(p: Vector3, n: Vector2, r: float, ichor: bool) -> void:
	wall_at = (wall_at + 1) % walls.instance_count
	var z := Vector3(n.x, 0, n.y); var x := Vector3.UP.cross(z); var a := randf() * TAU
	var b := Basis(x * cos(a) + Vector3.UP * sin(a), Vector3.UP * cos(a) - x * sin(a), z) * Basis.from_scale(Vector3(r * 3, r * 3, DEEP))
	walls.set_instance_transform(wall_at, Transform3D(b, p + z * (.2 - DEEP / 2)))
	var sh := randf_range(.35, .8); walls.set_instance_color(wall_at, tone(ichor) * sh); walls.set_instance_custom_data(wall_at, Color(randi() % 16, 1 if ichor else 0, sh))
## Droplets fly ballistically; where they will land is known the moment they are thrown.
func spray(pos: Vector3, dir: Vector3, n: int, speed: float, ichor := false, wide := .5, size := .05) -> void:
	var c := tone(ichor)
	for i in some(n):
		if rain: c = tone(ichor)
		var v := (dir + Vector3(randfn(0, wide), randfn(.25, wide * .8), randfn(0, wide))) * speed * randf_range(.25, 1.15)
		var s := size * randf_range(.4, 1.5); var t := (v.y + sqrt(maxf(0, v.y * v.y + 2 * 12.0 * maxf(pos.y, .02)))) / 12.0
		var flat := Vector2(v.x, v.z); var d := flat.length() * t; var hit := level.ray(Vector2(pos.x, pos.z), flat.normalized(), d, false, true) if d > .1 else []
		if not hit.is_empty() and hit[0] < d:
			var th: float = hit[0] / flat.length(); var y := pos.y + v.y * th - 6 * th * th
			if y > .1 and y < 2.4 and s > size * .8: wall_splat(Vector3(pos.x + v.x * th, y, pos.z + v.z * th), hit[1], s * randf_range(2.5, 6), ichor)
			t = th
		else:
			var k := int((now + t) * 20)
			if not land.has(k): land[k] = []
			land[k].append([pos.x + v.x * t, pos.z + v.z * t, s * randf_range(1.6, 4.2), ichor])
		spawn(mix, pos, v, s * .45, maxf(t, .03), c * randf_range(.6, 1.3), 0, .03, 12.0)
func mist(pos: Vector3, dir: Vector3, size: float, ichor := false) -> void:
	for i in [1, 2, 3][gore]: spawn(mix, pos, dir * randf_range(.5, 2.5) + Vector3(randfn(0, .4), randf_range(0, .7), randfn(0, .4)), size * randf_range(.6, 1.2), randf_range(.25, .55), Color(tone(ichor), .6), 1, 0, 1.5, 3, 1.4)
func chunks(pos: Vector3, dir: Vector3, n: int, force: float, ichor := false, size := .09, ice := false) -> void:
	for i in (n if ice else (0 if gore == 0 else some(n))):
		var g := not ice and i % 7 == 6
		var b := guts if g else meat
		var sh := randf_range(.6, 1.3); var c := Color(.35, .62, .8) if ice else chunk_tone(ichor) * sh
		var v := (dir * randf_range(.1, .9) + Vector3(randfn(0, .45), randf_range(.35, 1.1), randfn(0, .45))) * force * randf_range(.5, 1.1)
		throw_bit(b, pos + Vector3(randfn(0, .15), randfn(0, .15), randfn(0, .15)), v, size * randf_range(.45, 1.5) * (1.6 if g else 1.0), c, 0 if ice else (2 if ichor else 1))
		if ice: b.tag.erase(b.at)
		else: b.tag[b.at] = [2 if ichor else 1, sh]
func throw_bit(b: Bits, pos: Vector3, vel: Vector3, size: float, col: Color, bleed: int) -> void:
	b.at = (b.at + 1) % b.cap
	b.mm.set_instance_color(b.at, Color(col.r, col.g, col.b, 1))
	b.live[b.at] = [pos, vel, Basis(Vector3(randfn(0, 1), randfn(0, 1), randfn(.1, 1)).normalized(), randf() * TAU), Vector3(randfn(0, 1), randfn(0, 1), randfn(.1, 1)).normalized(), randf_range(4, 16), size, bleed]
func casing(pos: Vector3, side: Vector3, shell := false) -> void:
	throw_bit(brass, pos, side * randf_range(1.2, 2.4) + Vector3(0, randf_range(1.5, 2.6), 0), 1.9 if shell else 1.0, Color(1, .25, .18) if shell else Color.WHITE, 0)
func throw_limb(k: Lib.Kind, limb: Array, x: Transform3D, size: float, vel: Vector3, tint: float, ichor: bool) -> void:
	var l := Limb.new()
	l.kind = k; l.mask = k.all & ~int(limb[0]); l.cen = limb[1]; l.pos = x * l.cen; l.basis = x.basis.orthonormalized(); l.size = size; l.vel = vel; l.tint = tint; l.ichor = ichor
	l.axis = Vector3(randfn(0, 1), randfn(0, 1), randfn(.1, 1)).normalized(); l.spin = randf_range(3, 13)
	limbs.append(l)
	if limbs.size() > 170: limbs.pop_front()
## ---------- fire and light ----------
func flash(pos: Vector3, col: Color, power: float, life := .07, reach := 9.0) -> void:
	var e: Array = lights[0]
	for l in lights: if l[1] < e[1]: e = l
	var o: OmniLight3D = e[0]
	o.position = pos; o.light_color = col; o.omni_range = reach; o.visible = true; e[1] = life; e[2] = life; e[3] = power
func sparks(pos: Vector3, dir: Vector3, n: int, col := Color(1, .6, .2), speed := 7.0) -> void:
	for i in n: spawn(glow, pos, (dir + Vector3(randfn(0, .5), randf_range(-.1, .9), randfn(0, .5))) * speed * randf_range(.3, 1), .016, randf_range(.15, .5), col, 0, .035, 11, .6, 0, 3)
func puff(pos: Vector3, size: float, col := Color(.12, .11, .1, .5), life := 1.2, vel := Vector3(0, .7, 0)) -> void:
	spawn(smoke, pos, vel + Vector3(randfn(0, .25), 0, randfn(0, .25)), size, life * randf_range(.7, 1.3), col, 1, 0, -.2, 1.0, 1.8)
func tracer(a: Vector3, b: Vector3, col: Color, w := .022) -> void:
	var d := b - a; var l := d.length()
	if l > .3: spawn(glow, (a + b) / 2, d / l * .01, w, .055, col, 2 if w > .05 else 0, l * 50.0 * .62, 0, 0, 0, 2.5)
func boom(pos: Vector3, r: float, col := Color(1, .5, .16)) -> void:
	flash(pos + Vector3.UP * .8, col, 6, .35, r * 4); scorch(pos.x, pos.z, r * .55)
	for i in 26:
		var v := Vector3(randfn(0, 1), randf_range(0, 1.2), randfn(0, 1)) * r * 1.6
		spawn(glow, pos + Vector3.UP * .3, v, r * randf_range(.18, .4), randf_range(.25, .6), col * randf_range(.5, 1), 3, 0, -1, 3.5, 1.2, .3)
	for i in 12: puff(pos + Vector3(randfn(0, .3), .4, randfn(0, .3)) * r, r * .35, Color(.07, .06, .055, .6), 1.7, Vector3(randfn(0, .8), 1.5, randfn(0, .8)))
	spawn(glow, pos + Vector3.UP * .4, Vector3(), r * 1.5, .14, col, 2, 0, 0, 0, .5, .4)
	sparks(pos + Vector3.UP * .3, Vector3.UP * .4, 34, col, 15)
func tick(d: float, lib: Lib, cam: Vector3) -> void:
	now += d
	if rain: var c := wetness(Color.from_hsv(fmod(now * .12, 1), .9, 1), .42); for q in [["bloodc", 1.0], ["bloodd", .3]]: RenderingServer.global_shader_parameter_set(q[0], Vector3(c.r, c.g, c.b) * q[1])
	for p: Pool in [mix, glow, smoke, fire]: p.mat.set_shader_parameter("now", now)
	var b := int(now * 20)
	while bucket < b:
		bucket += 1
		if land.has(bucket):
			for s in land[bucket]: splat(s[0], s[1], s[2], s[3], .5, s[2] > .16)
			land.erase(bucket)
	for q: Bits in [meat, guts, brass]:
		for i: int in q.live.keys():
			var s: Array = q.live[i]
			var v: Vector3 = s[1]; var p: Vector3 = s[0]
			v.y -= 14 * d
			var np := p + v * d; np.z -= wind * d
			if wind > 0 and np.z < 2: q.live.erase(i); q.mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .0001), Vector3(0, -50, 0))); continue
			if level.solid(np.x, np.z): v.x *= -.4; v.z *= -.4; np.x = p.x; np.z = p.z
			var flr: float = s[5] * (.45 if q != brass else .02)
			if not level.flights.is_empty(): flr += level.climb(Vector2(np.x, np.z))
			if np.y < flr:
				np.y = flr
				if s[6] > 0 and v.y < -1.5: splat(np.x, np.z, s[5] * randf_range(1.5, 3), s[6] == 2, .6)
				if v.y > -1.3:
					if wind <= 0: q.live.erase(i)
					v = Vector3()
				else: v = Vector3(v.x * .5, -v.y * .32, v.z * .5); s[4] *= .6
			s[0] = np; s[1] = v
			if q.live.has(i): s[2] = (Basis(s[3], s[4] * d) * (s[2] as Basis)).orthonormalized()
			q.mm.set_instance_transform(i, Transform3D((s[2] as Basis) * Basis.from_scale(Vector3.ONE * s[5]), np))
	if limbs.any(func(l: Limb) -> bool: return l.age >= Horde.STAY + Horde.GOES): limbs.assign(limbs.filter(func(l: Limb) -> bool: return l.age < Horde.STAY + Horde.GOES))
	for l in limbs:
		l.age += d
		if wind > 0: l.pos.z -= wind * d
		if not l.rest:
			l.vel.y -= 14 * d
			var np := l.pos + l.vel * d
			if level.solid(np.x, np.z): l.vel.x *= -.4; l.vel.z *= -.4; np.x = l.pos.x; np.z = l.pos.z
			l.basis = (Basis(l.axis, l.spin * d) * l.basis).orthonormalized()
			l.drip -= d
			if l.drip < 0 and l.tint <= 0: l.drip = .035; spray(np, Vector3(), 2, 1.2, l.ichor, .6, .035)
			var fl := .09 * l.size
			if not level.flights.is_empty(): fl += level.climb(Vector2(np.x, np.z))
			if np.y < fl:
				np.y = fl
				if l.vel.y < -1.4: splat(np.x, np.z, .2 * l.size, l.ichor, .6); l.vel = Vector3(l.vel.x * .55, -l.vel.y * .3, l.vel.z * .55); l.spin *= .55
				else: l.rest = true; splat(np.x, np.z, .3 * l.size, l.ichor, .7)
			l.pos = np
		if absf(l.pos.x - cam.x) + absf(l.pos.z - cam.z) < (34 if wind <= 0 else 70):
			var B := l.basis * Basis.from_scale(Vector3.ONE * l.size)
			lib.put(l.kind, false, Transform3D(B, l.pos - B * l.cen), 0, l.mask, 0, l.tint, .5, 0, clampf((l.age - Horde.STAY) / Horde.GOES, 0, 1))
	for e: Array in lights:
		if e[1] > 0:
			e[1] -= d; (e[0] as OmniLight3D).light_energy = e[3] * maxf(0, e[1] / e[2])
			if e[1] <= 0: e[0].visible = false
	if painter.q.size() > 0: painter.queue_redraw(); vp.render_target_update_mode = SubViewport.UPDATE_ONCE
func boom_dust(p: Vector3) -> void:
	for i in 9: puff(p + Vector3(randfn(0, .4), .15, randfn(0, .4)), .6, Color(.13, .11, .1, .5), 1.0, Vector3(randfn(0, 1.4), .5, randfn(0, 1.4)))
