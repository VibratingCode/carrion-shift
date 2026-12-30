class_name Lib extends Node3D
## Creature library: one MultiMesh per species and detail level, refilled every frame.
const CLIP := {idle = [0, 40], walk = [40, 40], atk = [80, 24], die = [104, 24], two = [128, 24]} # only bosses have a "two"
const KINDS := ["husk", "reaver", "spitter", "brute", "gnawer", "skitter", "marrow", "matriarch", "nest", "marine", "clerk", "stocker", "hound", "lurk", "grin", "medic", "engineer", "quarter", "guard", "scout", "maw", "forkman", "drain", "stoker", "voice", "firstborn", "tangle", "moth", "bather", "porter", "guest", "crush", "landlord"]
const DETAIL := {husk = 30.0, reaver = 26.0, spitter = 24.0, brute = 17.0, gnawer = 46.0, skitter = 38.0, marrow = 60.0, matriarch = 10.0, nest = 14.0, marine = 60.0, clerk = 40.0, stocker = 34.0, hound = 46.0, lurk = 60.0, grin = 20.0, medic = 60.0, engineer = 60.0, quarter = 60.0, guard = 60.0, scout = 60.0, maw = 7.0, forkman = 17.0, drain = 12.0, stoker = 18.0, voice = 46.0, firstborn = 12.0, tangle = 26.0, moth = 44.0, bather = 40.0, porter = 44.0, guest = 40.0, crush = 11.0, landlord = 11.0}
## Which sheet of textures/skins.png a creature wears: 0 skin, 1 hide, 2 shell, 6 crust, 7 strands. People have none, their suits are drawn otherwise.
const SKIN := {husk = 0, reaver = 2, spitter = 1, brute = 1, gnawer = 1, skitter = 2, marrow = 0, matriarch = 2, nest = 1, clerk = 0, stocker = 0, hound = 0, lurk = 7, grin = 7, maw = 1, forkman = 0, drain = 0, stoker = 6, voice = 0, firstborn = 1, tangle = 0, moth = 7, bather = 0, porter = 0, guest = 0, crush = 0, landlord = 7}
## Every species has its own eye: pupil, inner iris, outer iris, white, size of the iris, how much it shines.
const EYES := {
	husk = [0, "ffd070", "d8480c", "d9c8a4", .56, 1.5], reaver = [1, "d8ffff", "0a9fd0", "06222c", .86, 2.4], spitter = [2, "f4ff70", "6f9a08", "2c3208", .84, 1.7], brute = [0, "ff9a30", "c01804", "3a0a06", .7, 2.0],
	gnawer = [1, "fff080", "e07a08", "5a1a06", .8, 1.9], skitter = [3, "ff9ac0", "d0105a", "20040e", .92, 1.7], matriarch = [4, "ffe27a", "e05a08", "4a1408", .82, 2.0], hound = [5, "f2f0e0", "9aa08c", "e6e0cc", .6, .5],
	lurk = [5, "fff0c8", "b08a4a", "1a1510", .8, 1.6], maw = [1, "ffd84a", "d06004", "c8a878", .72, 1.1], forkman = [0, "ffd060", "a84a06", "e0d0b0", .5, 1.3], stoker = [6, "fff4c0", "ff6a08", "3a0c02", .88, 2.6],
	tangle = [0, "c8dce0", "4a7480", "d8c8b0", .55, .9], crush = [0, "ffe0a0", "a86414", "d6c4a4", .5, 1.3], landlord = [0, "fff0a0", "c08a10", "e0d4b0", .6, 1.7],
	voice = [0, "a8c4c8", "4a6a70", "b8a890", .74, .7], firstborn = [1, "ffb040", "d01c04", "200604", .86, 2.3]}
class Batch:
	var mm := MultiMesh.new()
	var node := MultiMeshInstance3D.new()
	var buf := PackedFloat32Array()
	var n := 0
	var cap := 0
class Kind:
	var name := ""
	var meta := {}
	var hi: Batch
	var lo: Batch
	var mid: Batch # what the crowd wears from the usual camera height
	var sh: Batch # the light body again, only for the shadow of the full one
	var flat: Batch # the light body with no shadow, for the ones lying still
	var mat: ShaderMaterial
	var names: Array = []
	var parents: PackedInt32Array = []
	var piv: PackedVector3Array = []
	var cen: PackedVector3Array = []
	var limbs: Array = [] # [mask, centre, name]
	var all := 0
var kinds := {}
var hi_range := 13.0
var near := 5.0 # the full sculpt is only worth drawing this close to the eye
var eye := Vector3()
var stars := 0 # how many full sculpts this frame; the rest of a crowd wears the middle one
func _init() -> void:
	Stuff.load_all()
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://models/meta.json"))
	for k: String in KINDS:
		var o := Kind.new()
		o.name = k
		o.meta = meta[k]
		o.names = o.meta.names
		for p in o.meta.parents: o.parents.append(int(p))
		for p in o.meta.piv: o.piv.append(Vector3(p[0], p[1], p[2]))
		for p in o.meta.cen: o.cen.append(Vector3(p[0], p[1], p[2]))
		o.mat = ShaderMaterial.new()
		o.mat.shader = preload("res://shaders/creature.gdshader")
		o.mat.set_shader_parameter("bones", load("res://models/%s_bones.res" % k))
		var part := PackedInt32Array(); var piv := o.piv.duplicate()
		for b in o.names.size(): part.append(int(o.meta.part[b]) if o.meta.has("part") else b)
		for b in range(o.names.size(), 64): part.append(0); piv.append(Vector3())
		o.mat.set_shader_parameter("part", part)
		o.mat.set_shader_parameter("piv", piv)
		o.mat.set_shader_parameter("detail", DETAIL[k]); if k == "marine" or k in Folk.WHO: o.mat.set_shader_parameter("cloth", 1.0 if k == "marine" else 2.0)
		if SKIN.has(k): o.mat.set_shader_parameter("skins", preload("res://textures/skins.png")); o.mat.set_shader_parameter("layer", float(SKIN[k])); o.mat.set_shader_parameter("tile", DETAIL[k] / 17.0)
		elif ResourceLoader.exists("res://models/%s_n.res" % k): o.mat.set_shader_parameter("skins", preload("res://textures/skins.png")); o.mat.set_shader_parameter("layer", 5.0); o.mat.set_shader_parameter("tile", DETAIL[k] / 17.0) # their suits, seen from close up
		if EYES.has(k) and o.meta.has("eyes"):
			var e: Array = EYES[k]; var at := PackedVector4Array(); var way := PackedVector3Array()
			for q: Array in o.meta.eyes: at.append(Vector4(q[0], q[1], q[2], q[3])); way.append(Vector3(q[4], q[5], q[6]))
			o.mat.set_shader_parameter("eye_n", at.size()); at.resize(14); way.resize(14); o.mat.set_shader_parameter("eyes", at); o.mat.set_shader_parameter("gaze", way); o.mat.set_shader_parameter("pupil", e[0]); o.mat.set_shader_parameter("lidded", k == "husk")
			o.mat.set_shader_parameter("iris_in", Color(e[1])); o.mat.set_shader_parameter("iris_out", Color(e[2])); o.mat.set_shader_parameter("white_of", Color(e[3])); o.mat.set_shader_parameter("iris_r", e[4]); o.mat.set_shader_parameter("lamp", e[5])
		for b in o.names.size(): o.all |= 1 << part[b]
		if o.meta.has("part"):
			for q in [[1, "Head"], [2, "ForearmL"], [3, "ForearmR"], [4, "ShinL"], [5, "ShinR"]]: o.limbs.append([1 << q[0], o.cen[o.names.find(q[1])], q[1].to_lower()])
		else:
			for b in o.names.size():
				var nm: String = o.names[b]
				if nm in ["root", "spine"] or (nm == "tail" and k in ["husk", "marine"]) or nm in ["kL", "kR"]: continue
				var m := 0
				for c in o.names.size():
					var x := c
					while x >= 0:
						if x == b: m |= 1 << c; break
						x = o.parents[x]
				o.limbs.append([m, o.cen[b], nm])
		var one := k in ["marine", "matriarch", "maw", "forkman", "drain", "stoker", "voice", "firstborn", "crush", "landlord"] or k in Folk.WHO
		o.hi = batch("res://models/%s_0.res" % k, o.mat, 4 if one else 120)
		o.lo = batch("res://models/%s_1.res" % k, o.mat, 60 if one else 420)
		if k in Folk.WHO: o.hi.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.lo.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY # the light body throws the shadow
		else:
			o.sh = batch("res://models/%s_1.res" % k, o.mat, 240 if not one else 4); o.hi.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.sh.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			if not one: o.flat = batch("res://models/%s_1.res" % k, o.mat, 420); o.flat.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.flat.mm.mesh = lighter(o.flat.mm.mesh, 3200)
			if not one: o.mid = batch("res://models/%s_2.res" % k, o.mat, 120); o.mid.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		kinds[k] = o
## Every creature's own skin, painted in Blender. A lighter setting leaves out the largest sizes, so a handheld never has to hold them.
var worn := -1
var plain := false # bodies that have settled throw no shadow, on Low and Medium
func dress(q: int) -> void:
	casting = q >= 1; plain = q <= 1
	if is_inside_tree(): get_tree().set_group("casters", "shadow_enabled", casting)
	var skip: int = [2, 1, 0, 0][q]
	if skip == worn: return
	worn = skip
	for k: String in kinds:
		if not ResourceLoader.exists("res://models/%s_n.res" % k): continue
		var m: ShaderMaterial = kinds[k].mat
		m.set_shader_parameter("worn", true); m.set_shader_parameter("lean", q == 0)
		for t: String in ["n", "c", "a"]: m.set_shader_parameter("worn_" + t, ImageTexture.create_from_image(smaller(load("res://models/%s_%s.res" % [k, t]), skip)))
static func smaller(i: Image, skip: int) -> Image:
	if skip == 0: return i
	return Image.create_from_data(i.get_width() >> skip, i.get_height() >> skip, true, i.get_format(), i.get_data().slice(i.get_mipmap_offset(skip)))
## The same body with fewer triangles, on the same points, for the ones lying about in heaps.
static func lighter(m: Mesh, want: int) -> Mesh:
	var a := m.surface_get_arrays(0); var st := SurfaceTool.new(); st.create_from(m, 0); var few := st.generate_lod(.04, want * 3)
	if few.size() < 300 or few.size() >= (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size(): return m
	a[Mesh.ARRAY_INDEX] = few; var o := ArrayMesh.new(); o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, (m as ArrayMesh).surface_get_format(0) & (0xFFF << Mesh.ARRAY_FORMAT_CUSTOM_BASE)); return o
## A lamp that throws shadows draws every body in the place again, once for each side it has. On Low they do without.
static var casting := true
static func casts(l: Light3D, on := true) -> void:
	l.shadow_enabled = on and casting
	if on: l.add_to_group("casters")
func batch(path: String, mat: Material, cap: int) -> Batch:
	var b := Batch.new()
	b.cap = cap
	b.mm.transform_format = MultiMesh.TRANSFORM_3D
	b.mm.use_colors = true
	b.mm.use_custom_data = true
	b.mm.mesh = load(path)
	b.mm.instance_count = cap
	b.mm.visible_instance_count = 0
	b.buf.resize(cap * 20)
	b.node.multimesh = b.mm
	b.node.material_override = mat
	b.node.custom_aabb = AABB(Vector3(-20, -5, -20), Vector3(140, 20, 140))
	add_child(b.node)
	return b
func begin() -> void:
	var c := get_viewport().get_camera_3d() if is_inside_tree() else null
	if c: eye = c.global_position
	stars = 0
	for k: Kind in kinds.values():
		k.hi.n = 0; k.lo.n = 0
		if k.mid: k.mid.n = 0
		if k.sh: k.sh.n = 0
		if k.flat: k.flat.n = 0
func put(k: Kind, hi: bool, x: Transform3D, frame: float, mask: int, flash := 0.0, tint := 0.0, wound := 0.0, hue := 0.0, gone := 0.0, down := false) -> void:
	if down and plain and not hi and k.flat and k.flat.n < k.flat.cap: fill(k.flat, x, frame, mask, flash, tint, wound, hue, gone); return
	var b := k.hi if hi and k.hi.n < k.hi.cap else k.lo
	if b == k.hi and k.mid and (stars >= 6 or eye.distance_to(x.origin) > near) and k.mid.n < k.mid.cap: b = k.mid
	elif b == k.hi: stars += 1
	if b.n >= b.cap: return
	if b != k.lo and k.sh: fill(k.sh, x, frame, mask, flash, tint, wound, hue, gone)
	fill(b, x, frame, mask, flash, tint, wound, hue, gone)
func fill(b: Batch, x: Transform3D, frame: float, mask: int, flash: float, tint: float, wound: float, hue: float, gone: float) -> void:
	var o := b.n * 20
	var f := b.buf
	var B := x.basis
	f[o] = B.x.x; f[o + 1] = B.y.x; f[o + 2] = B.z.x; f[o + 3] = x.origin.x
	f[o + 4] = B.x.y; f[o + 5] = B.y.y; f[o + 6] = B.z.y; f[o + 7] = x.origin.y
	f[o + 8] = B.x.z; f[o + 9] = B.y.z; f[o + 10] = B.z.z; f[o + 11] = x.origin.z
	f[o + 12] = wound; f[o + 13] = hue; f[o + 14] = gone; f[o + 15] = 1
	f[o + 16] = frame; f[o + 17] = mask; f[o + 18] = flash; f[o + 19] = tint
	b.n += 1
func finish() -> void:
	for k: Kind in kinds.values():
		for b: Batch in [k.hi, k.lo, k.sh, k.mid, k.flat]:
			if b == null: continue
			if b.n > 0: b.mm.buffer = b.buf
			if b.mm.visible_instance_count != b.n: b.mm.visible_instance_count = b.n
static func frame(clip: String, t: float) -> float:
	var c: Array = CLIP[clip]
	return c[0] + (int(fposmod(t, 1.0) * c[1]) if clip in ["idle", "walk"] else int(clampf(t, 0, 1) * (c[1] - 1)))
