class_name Skies
## The weather over a handmade map in the open.
## name, [sun, its colour], [light from everywhere, its colour], haze, what falls (0 nothing, 1 rain, 2 snow, 3 dust), overhead, at the horizon, clouds, stars, sun or moon
const LIST := [
	["Night, rain", .42, Color(.62, .74, 1), .62, Color(.36, .44, .62), .009, 1],
	["Clear night", .75, Color(.6, .72, 1), .6, Color(.27, .34, .55), .003, 0, Color(.006, .01, .028), Color(.03, .045, .085), .12, 1.0, Color(.8, .88, 1)],
	["Night, snow", .5, Color(.68, .78, 1), .8, Color(.44, .52, .7), .012, 2, Color(.03, .037, .055), Color(.1, .12, .16), .8, 0.0, Color(.5, .55, .65)],
	["Fog", .5, Color(.85, .9, .95), .85, Color(.55, .6, .64), .055, 0, Color(.24, .27, .29), Color(.32, .35, .37), .5, 0.0, Color(.5, .5, .5)],
	["Dusk", 1.15, Color(1, .5, .24), .6, Color(.5, .4, .55), .008, 0, Color(.05, .06, .16), Color(.95, .33, .09), .45, .25, Color(1, .5, .2)],
	["Grey day", 1.1, Color(.86, .92, 1), 1.1, Color(.62, .68, .76), .005, 0, Color(.3, .34, .39), Color(.55, .59, .63), .9, 0.0, Color(.8, .8, .8)],
	["Bright day", 2.3, Color(1, .93, .8), 1.0, Color(.55, .68, .9), .002, 0, Color(.09, .22, .55), Color(.5, .66, .85), .35, 0.0, Color(1, .95, .8)],
	["Dust storm", 1.0, Color(1, .62, .32), .95, Color(.66, .42, .25), .05, 3, Color(.3, .15, .06), Color(.45, .24, .1), .6, 0.0, Color(1, .7, .4)],
	["Red moon", .75, Color(1, .2, .12), .62, Color(.5, .17, .17), .012, 0, Color(.03, .004, .006), Color(.2, .02, .012), .5, .5, Color(1, .12, .05)]]
static func kind(L: Level) -> int:
	return clampi(int(L.plan.get("sky", 0)), 0, LIST.size() - 1) if L and not L.plan.is_empty() else 0
static func light(g: Node) -> void:
	var a: Array = LIST[kind(g.level)]
	g.sun.light_energy = a[1]
	g.sun.light_color = a[2]
	g.env.ambient_light_energy = a[3]
	g.env.ambient_light_color = a[4]
	g.env.volumetric_fog_density = a[5]
static var sky_: Sky
static func over(L: Level) -> Sky:
	var i := kind(L)
	if i == 0:
		return Outside.sky()
	if sky_ == null:
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = "shader_type sky; uniform vec3 high : source_color; uniform vec3 low : source_color; uniform vec3 disc : source_color; uniform float cloud; uniform float stars; uniform float big;
float h(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); } float n(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); } float fbm(vec2 x) { return n(x) * 0.5 + n(x * 2.1 + 3.0) * 0.27 + n(x * 4.3 + 7.0) * 0.15 + n(x * 8.7) * 0.08; }
void sky() { vec3 e = EYEDIR; float y = max(e.y, 0.0); vec3 c = mix(low, high, pow(smoothstep(0.0, 0.55, y), 0.55)); vec3 md = normalize(vec3(-0.45, 0.42, 0.5)); float a = dot(e, md); vec2 p = e.xz / (y + 0.16); float k = smoothstep(0.62 - 0.4 * cloud, 0.85 - 0.2 * cloud, fbm(p * 1.1 + 3.0)) * smoothstep(0.02, 0.2, e.y);
vec2 s = e.xz / (1.0 + y) * 160.0; float st = step(0.988, h(floor(s))) * smoothstep(0.45, 0.1, length(fract(s) - 0.5)); c += st * stars * (0.4 + h(floor(s) + 5.0)) * smoothstep(0.05, 0.3, y); float r = big; c += disc * (smoothstep(r - 0.0004, r, a) * 1.6 + pow(max(a, 0.0), 60.0) * 0.22); c = mix(c, mix(low * 0.85 + high * 0.3, disc * 0.4 + low * 0.4, pow(max(a, 0.0), 6.0) * 0.6), k * 0.85); if (e.y < 0.0) c = low * 0.45; COLOR = c; }"
		sky_ = Sky.new()
		sky_.sky_material = m
		sky_.radiance_size = Sky.RADIANCE_SIZE_64
	var a: Array = LIST[i]
	var m := sky_.sky_material as ShaderMaterial
	m.set_shader_parameter("high", a[7])
	m.set_shader_parameter("low", a[8])
	m.set_shader_parameter("cloud", a[9])
	m.set_shader_parameter("stars", a[10])
	m.set_shader_parameter("disc", a[11])
	m.set_shader_parameter("big", .9945 if i == 8 else .9988)
	return sky_
## What falls, over this floor.
static func fall(g: Node) -> void:
	var n: MultiMeshInstance3D = g.story.drops_
	if n == null:
		return
	var L: Level = g.level
	var what: int = LIST[kind(L)][6] if L.sky() else 0
	n.visible = what > 0
	var m := n.material_override as ShaderMaterial
	m.set_shader_parameter("blow", [Vector3(1.4, -19, .8), Vector3(1.4, -19, .8), Vector3(.5, -1.5, .35), Vector3(15, -1.1, 6)][what])
	m.set_shader_parameter("shape", [Vector2(.55, .011), Vector2(.55, .011), Vector2(.035, .035), Vector2(.4, .02)][what])
	m.set_shader_parameter("hue", [Color(.25, .29, .35), Color(.25, .29, .35), Color(.9, .95, 1), Color(.35, .2, .09)][what])
	m.set_shader_parameter("roofed", L.houses != null)
	if L.houses:
		m.set_shader_parameter("dry", L.houses.dry())
