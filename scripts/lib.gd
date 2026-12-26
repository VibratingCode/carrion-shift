class_name Lib extends Node3D
## Creature library: one MultiMesh per species and detail level, refilled every frame.
const CLIP := {idle = [0, 40], walk = [40, 40], atk = [80, 24], die = [104, 24]}
const KINDS := ["husk", "reaver", "spitter", "brute", "gnawer", "skitter", "marrow", "matriarch", "nest", "marine", "clerk", "stocker", "hound", "lurk", "grin", "medic", "engineer", "quarter", "guard", "scout"]
const DETAIL := {husk = 30.0, reaver = 26.0, spitter = 24.0, brute = 17.0, gnawer = 46.0, skitter = 38.0, marrow = 60.0, matriarch = 10.0, nest = 14.0, marine = 60.0, clerk = 40.0, stocker = 34.0, hound = 46.0, lurk = 60.0, grin = 20.0, medic = 60.0, engineer = 60.0, quarter = 60.0, guard = 60.0, scout = 60.0}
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
	var mat: ShaderMaterial
	var names: Array = []
	var parents: PackedInt32Array = []
	var piv: PackedVector3Array = []
	var cen: PackedVector3Array = []
	var limbs: Array = [] # [mask, centre, name]
	var all := 0
var kinds := {}
var hi_range := 13.0
func _init() -> void:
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
		var one := k in ["marine", "matriarch"] or k in Folk.WHO
		o.hi = batch("res://models/%s_0.res" % k, o.mat, 4 if one else 120)
		o.lo = batch("res://models/%s_1.res" % k, o.mat, 60 if one else 420)
		if k in Folk.WHO: o.hi.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.lo.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY # the light body throws the shadow
		kinds[k] = o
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
	for k: Kind in kinds.values(): k.hi.n = 0; k.lo.n = 0
func put(k: Kind, hi: bool, x: Transform3D, frame: float, mask: int, flash := 0.0, tint := 0.0, wound := 0.0, hue := 0.0) -> void:
	var b := k.hi if hi and k.hi.n < k.hi.cap else k.lo
	if b.n >= b.cap: return
	var o := b.n * 20
	var f := b.buf
	var B := x.basis
	f[o] = B.x.x; f[o + 1] = B.y.x; f[o + 2] = B.z.x; f[o + 3] = x.origin.x
	f[o + 4] = B.x.y; f[o + 5] = B.y.y; f[o + 6] = B.z.y; f[o + 7] = x.origin.y
	f[o + 8] = B.x.z; f[o + 9] = B.y.z; f[o + 10] = B.z.z; f[o + 11] = x.origin.z
	f[o + 12] = wound; f[o + 13] = hue; f[o + 14] = 0; f[o + 15] = 1
	f[o + 16] = frame; f[o + 17] = mask; f[o + 18] = flash; f[o + 19] = tint
	b.n += 1
func finish() -> void:
	for k: Kind in kinds.values():
		for b: Batch in [k.hi, k.lo]:
			if b.n > 0: b.mm.buffer = b.buf
			if b.mm.visible_instance_count != b.n: b.mm.visible_instance_count = b.n
static func frame(clip: String, t: float) -> float:
	var c: Array = CLIP[clip]
	return c[0] + (int(fposmod(t, 1.0) * c[1]) if clip in ["idle", "walk"] else int(clampf(t, 0, 1) * (c[1] - 1)))
