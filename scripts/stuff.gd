class_name Stuff extends RefCounted
## Hands the material sheets from Blender to every surface that was built rather than born.
const SHEET := {steel = 0, cast = 1, chipped = 2, polymer = 3, leather = 4, wood = 5, weave = 6, concrete = 7, rust = 8, rubber = 9, glaze = 10, stone = 11}
## Finishes that are not what their pattern suggests; -1 has no grain at all: eyes, lenses, light and living things.
const ODD := {apron = 4, strapping = 4, oxblood = 4, hide = 4, polymer = 3, grip = 3, stencil = 2, webbing = 6, cloak = 6, bedroll = 6, cord = 6, paper = -1, burl = 5, cathedral = 5, sand = 1, drab = 1, barnacle = 7, h_boiler = 1, h_bulwark = 2, h_carapace = -1, scrap = 8, soot = 8, verdigris = 8, furnace = 8, rime = -1, glacier = -1, helmdov = 2, olivedrab = 2, ink = 3, weave = -1,
	ceramic = 10, enamel = 10, marble = 10, blackmarble = 10, pearl = 10, scopelens = -1, visor = -1, eyewhite = -1, pupil = -1, ivclear = -1, ivred = -1, sinew = -1, hideous = -1, vein = -1, tooth = -1, scale = -1, belly = -1, voidskin = -1, voidglass = -1, abyss = -1, shell = -1, mirror = -1, shellred = 3, reflect = 6, scrub = 10, comb = -1}
static var ready := false
static func load_all() -> void:
	if ready: return
	ready = true
	for f: String in ["gun", "wall", "floor", "ceiling"]: (load("res://shaders/%s.gdshader" % f) as Shader).set_default_texture_parameter("stuff", load("res://textures/stuff.png"))
static func of(id: String, metal: float, coat: float, pat: int) -> int:
	if ODD.has(id): return ODD[id]
	if id.begins_with("iris") or pat in [11, 14]: return -1
	if pat == 17: return 6
	if pat == 12: return 1
	if pat == 16: return 8 if metal > .3 else -1
	return 0 if metal > .5 and coat < .3 else 2
## One sheet by itself, for the plain materials.
static var single := {}
static func one(k: String) -> Texture2D:
	if not single.has(k): single[k] = ImageTexture.create_from_image((load("res://textures/stuff.png") as TextureLayered).get_layer_data(SHEET[k]))
	return single[k]
static func dress(m: StandardMaterial3D, k: String, size: float, deep := .7) -> void:
	m.uv1_triplanar = true; m.uv1_scale = Vector3.ONE * size; m.normal_enabled = true; m.normal_texture = one(k); m.normal_scale = deep
	m.roughness_texture = one(k); m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_ALPHA; m.roughness = minf(1, m.roughness * 1.45); m.ao_enabled = true; m.ao_texture = one(k); m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE; m.ao_light_affect = .6
const FORGE := {gun = "steel", steel = "steel", chrome = "", black = "polymer", brass = "steel", copper = "steel", gold = "", rust = "rust", walnut = "wood", leather = "leather", red = "chipped", olive = "chipped", yellow = "chipped", white = "chipped", navy = "chipped", violet = "chipped", teal = "chipped"}
