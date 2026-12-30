class_name Skies
## The weather over a handmade map in the open.
## name, [sun, its colour], [light from everywhere, its colour], haze, what falls (0 nothing, 1 rain, 2 snow, 3 dust, 4 ash, 5 blood, 6 cinders, 7 heavy snow), overhead, at the horizon, clouds, stars, sun or moon
const LIST := [
	["Night, rain", .42, Color(.62, .74, 1), .62, Color(.36, .44, .62), .009, 1],
	["Clear night", .75, Color(.6, .72, 1), .6, Color(.27, .34, .55), .003, 0, Color(.006, .01, .028), Color(.03, .045, .085), .12, 1.0, Color(.8, .88, 1)],
	["Night, snow", .5, Color(.68, .78, 1), .8, Color(.44, .52, .7), .012, 2, Color(.03, .037, .055), Color(.1, .12, .16), .8, 0.0, Color(.5, .55, .65)],
	["Fog", .5, Color(.85, .9, .95), .85, Color(.55, .6, .64), .055, 0, Color(.24, .27, .29), Color(.32, .35, .37), .5, 0.0, Color(.5, .5, .5)],
	["Dusk", 1.15, Color(1, .5, .24), .6, Color(.5, .4, .55), .008, 0, Color(.05, .06, .16), Color(.95, .33, .09), .45, .25, Color(1, .5, .2)],
	["Grey day", 1.1, Color(.86, .92, 1), 1.1, Color(.62, .68, .76), .005, 0, Color(.3, .34, .39), Color(.55, .59, .63), .9, 0.0, Color(.8, .8, .8)],
	["Bright day", 2.3, Color(1, .93, .8), 1.0, Color(.55, .68, .9), .002, 0, Color(.09, .22, .55), Color(.5, .66, .85), .35, 0.0, Color(1, .95, .8)],
	["Dust storm", 1.0, Color(1, .62, .32), .95, Color(.66, .42, .25), .05, 3, Color(.3, .15, .06), Color(.45, .24, .1), .6, 0.0, Color(1, .7, .4)],
	["Red moon", .75, Color(1, .2, .12), .62, Color(.5, .17, .17), .012, 0, Color(.03, .004, .006), Color(.2, .02, .012), .5, .5, Color(1, .12, .05)],
	["Thunderstorm", .6, Color(.6, .68, .85), .72, Color(.35, .4, .5), .014, 1, Color(.055, .065, .085), Color(.17, .19, .22), .98, 0.0, Color(.3, .32, .36)],
	["Rainy day", .85, Color(.8, .86, .95), .95, Color(.52, .57, .64), .011, 1, Color(.24, .27, .31), Color(.45, .48, .51), .95, 0.0, Color(.6, .6, .6)],
	["Blizzard", .75, Color(.85, .9, 1), 1.0, Color(.68, .74, .82), .042, 7, Color(.42, .46, .52), Color(.6, .64, .69), .9, 0.0, Color(.7, .7, .7)],
	["Sunrise", 1.0, Color(1, .62, .42), .72, Color(.58, .48, .6), .012, 0, Color(.12, .17, .36), Color(1, .5, .3), .4, .08, Color(1, .62, .4)],
	["Golden evening", 1.7, Color(1, .7, .36), .85, Color(.66, .55, .5), .006, 0, Color(.16, .27, .5), Color(1, .62, .26), .32, 0.0, Color(1, .75, .4)],
	["Moonlit mist", .7, Color(.62, .74, 1), .7, Color(.38, .46, .62), .038, 0, Color(.03, .045, .08), Color(.14, .18, .25), .2, .5, Color(.8, .9, 1)],
	["Ash fall", .55, Color(.8, .72, .66), .75, Color(.42, .39, .38), .03, 4, Color(.12, .115, .115), Color(.27, .24, .22), .85, 0.0, Color(.5, .35, .25)],
	["Burning sky", .9, Color(1, .4, .14), .7, Color(.56, .27, .17), .022, 6, Color(.09, .02, .012), Color(.85, .2, .03), .8, 0.0, Color(1, .3, .05)],
	["Blood rain", .6, Color(1, .4, .34), .6, Color(.48, .2, .2), .014, 5, Color(.07, .01, .012), Color(.27, .035, .03), .9, 0.0, Color(.5, .1, .08)],
	["Poisoned air", .75, Color(.72, 1, .4), .75, Color(.4, .52, .24), .034, 0, Color(.07, .11, .03), Color(.3, .4, .09), .75, 0.0, Color(.7, .9, .3)],
	["Northern lights", .6, Color(.6, 1, .85), .66, Color(.25, .42, .46), .003, 0, Color(.005, .012, .03), Color(.02, .06, .075), .05, 1.0, Color(.75, .85, 1)],
	["Open space", .9, Color(1, .98, .95), .5, Color(.3, .32, .42), .0, 0, Color(.001, .001, .003), Color(.004, .004, .01), .0, 2.2, Color(1, .97, .9)]]
const STORMS := [0, 9]
## These keep their colours at any hour, only the strength of the light follows it.
const OWN := [7, 8, 15, 16, 17, 18, 20]
static func kind(L: Level) -> int:
	return clampi(int(L.plan.get("sky", 0)), 0, LIST.size() - 1) if L and not L.plan.is_empty() else 0
## Everything about the light up there right now, with the hour worked in.
static func now(L: Level) -> Array:
	var i := kind(L)
	var a: Array = LIST[i]
	if a.size() < 12: a = a + [Color(.03, .037, .055), Color(.1, .12, .16), .8, 0.0, Color(.55, .62, .72)]
	var h := float(L.plan.get("hour", -1)) if L and not L.plan.is_empty() else -1.0
	if h < 0: return a
	a = a.duplicate()
	var el := sin((h - 6) / 12 * PI)
	var day := smoothstep(-.06, .4, el)
	var dusk := exp(-pow(el / .2, 2))
	if i in OWN:
		a[1] *= lerpf(.55, 1.25, day)
		a[3] *= lerpf(.65, 1.15, day)
		a[7] = (a[7] as Color) * lerpf(.45, 1.2, day)
		a[8] = (a[8] as Color) * lerpf(.5, 1.2, day)
		return a
	var grey := smoothstep(.55, .95, float(a[9]))
	var snow := float(int(a[6]) in [2, 7])
	a[1] = lerpf(.72, lerpf(2.3, 1.0, grey), day) * (1 - .15 * dusk)
	a[2] = Color(.6, .72, 1).lerp(Color(1, .93, .8).lerp(Color(.86, .92, 1), grey), day).lerp(Color(1, .52, .26), dusk * .85 * (1 - grey * .6))
	a[3] = lerpf(.62, 1.05, day) + .12 * snow
	a[4] = Color(.3, .38, .58).lerp(Color(.56, .68, .88).lerp(Color(.62, .68, .75), grey), day).lerp(Color(.55, .42, .5), dusk * .5)
	a[7] = Color(.006, .01, .028).lerp(Color(.028, .034, .05), grey).lerp(Color(.09, .22, .55).lerp(Color(.29, .33, .38), grey), day).lerp(Color(.09, .11, .27), dusk * .5)
	a[8] = Color(.03, .045, .085).lerp(Color(.09, .11, .15), grey).lerp(Color(.5, .66, .85).lerp(Color(.54, .58, .62), grey), day).lerp(Color(1, .42, .14), dusk * (1 - grey * .7) * .85)
	a[10] = (1 - day) * (1 - grey) * maxf(1.0, float(a[10]))
	a[11] = Color(.8, .88, 1).lerp(Color(1, .95, .8), day).lerp(Color(1, .55, .25), dusk) * (1 - grey * .6)
	return a
static func light(g: Node) -> void:
	var a := now(g.level)
	var open: bool = g.level.sky()
	if open:
		g.sun.light_energy = a[1]
		g.sun.light_color = a[2]
		g.env.ambient_light_energy = a[3]
		g.env.ambient_light_color = a[4]
	g.env.volumetric_fog_density = a[5] if open else minf(a[5], .014)
	for l: OmniLight3D in g.get_tree().get_nodes_in_group("skylights"):
		l.light_color = ((a[8] as Color).lerp(a[4], .5)).lightened(.25)
		l.light_energy = 1.1 * float(a[1]) + .5
	if sky_ and (kind(g.level) != 0 or float(g.level.plan.get("hour", -1)) >= 0): colour(g.level)
static var sky_: Sky
static func over(L: Level) -> Sky:
	var i := kind(L)
	if i == 0 and float(L.plan.get("hour", -1) if L and not L.plan.is_empty() else -1) < 0:
		return Outside.sky()
	if sky_ == null:
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = "shader_type sky; uniform vec3 high : source_color; uniform vec3 low : source_color; uniform vec3 disc : source_color; uniform float cloud; uniform float stars; uniform float big; uniform float aurora = 0.0; uniform float space = 0.0; uniform float bolt = 0.0;
float h(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); } float n(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); } float fbm(vec2 x) { return n(x) * 0.5 + n(x * 2.1 + 3.0) * 0.27 + n(x * 4.3 + 7.0) * 0.15 + n(x * 8.7) * 0.08; }
void sky() { vec3 e = EYEDIR; float y = max(e.y, 0.0); vec3 c = mix(low, high, pow(smoothstep(0.0, 0.55, y), 0.55)); vec3 md = normalize(vec3(-0.45, 0.42, 0.5)); float a = dot(e, md); vec2 p = e.xz / (y + 0.16); float k = smoothstep(0.62 - 0.4 * cloud, 0.85 - 0.2 * cloud, fbm(p * 1.1 + 3.0)) * smoothstep(0.02, 0.2, e.y);
vec2 s = e.xz / (1.0 + y) * 160.0; float st = step(0.988, h(floor(s))) * smoothstep(0.45, 0.1, length(fract(s) - 0.5)); c += st * stars * (0.4 + h(floor(s) + 5.0)) * smoothstep(0.05, 0.3, y); float r = big; c += disc * (smoothstep(r - 0.0004, r, a) * 1.6 + pow(max(a, 0.0), 60.0) * 0.22); c = mix(c, mix(low * 0.85 + high * 0.3, disc * 0.4 + low * 0.4, pow(max(a, 0.0), 6.0) * 0.6), k * 0.85); if (aurora > 0.0 && e.y > 0.02) { vec2 q = e.xz / (y + 0.25); float band = 0.0; for (int o = 0; o < 3; o++) { float x = q.x * 0.9 + float(o) * 1.7 + n(vec2(q.y * 0.6 + TIME * 0.03, float(o) * 9.0)) * 2.4; band += pow(max(0.0, 1.0 - abs(fract(x * 0.32) - 0.5) * 5.0), 2.0) * (0.5 + 0.8 * n(vec2(q.y * 5.0, x * 2.0 + TIME * 0.15))); } c += mix(vec3(0.05, 0.75, 0.35), vec3(0.35, 0.12, 0.7), smoothstep(0.15, 0.75, y)) * band * 0.5 * smoothstep(0.03, 0.3, y); }
 if (space > 0.0) { vec2 q = e.xz / (1.0 + y); float neb = fbm(q * 2.3 + 5.0) * fbm(q * 4.0 - 2.0); c += mix(vec3(0.25, 0.05, 0.35), vec3(0.03, 0.15, 0.4), n(q * 1.7)) * smoothstep(0.2, 0.5, neb) * 0.45; vec3 pd = normalize(vec3(0.6, 0.35, -0.6)); float pa = dot(e, pd); float rim = smoothstep(0.955, 0.96, pa); vec3 pn = (e - pd * pa) * 3.4; float lit = clamp(dot(normalize(pn + pd * 0.6), normalize(vec3(-0.6, 0.6, 0.2))), 0.0, 1.0); c = mix(c, vec3(0.5, 0.28, 0.16) * (0.5 + 0.8 * fbm(vec2(pn.y * 9.0, pn.x * 2.0))) * lit, rim); }
 c += vec3(0.55, 0.62, 0.85) * bolt * (0.25 + k);
 if (e.y < 0.0) c = low * 0.45; COLOR = c; }"
		sky_ = Sky.new()
		sky_.sky_material = m
		sky_.radiance_size = Sky.RADIANCE_SIZE_64
	colour(L)
	return sky_
static func colour(L: Level) -> void:
	var a := now(L)
	var i := kind(L)
	var m := sky_.sky_material as ShaderMaterial
	for q: Array in [["high", a[7]], ["low", a[8]], ["cloud", a[9]], ["stars", a[10]], ["disc", a[11]], ["big", .9945 if i == 8 else .9988], ["aurora", 1.0 if i == 19 else 0.0], ["space", 1.0 if i == 20 else 0.0]]:
		m.set_shader_parameter(q[0], q[1])
## What falls, over this floor.
static func fall(g: Node) -> void:
	var n: MultiMeshInstance3D = g.story.drops_
	if n == null:
		return
	var L: Level = g.level
	var what: int = LIST[kind(L)][6] if L.airy() else 0
	n.visible = what > 0
	var m := n.material_override as ShaderMaterial
	m.set_shader_parameter("blow", [Vector3(1.4, -19, .8), Vector3(1.4, -19, .8), Vector3(.5, -1.5, .35), Vector3(15, -1.1, 6), Vector3(.7, -.9, .3), Vector3(1.0, -17, .6), Vector3(1.6, 1.3, .8), Vector3(12, -4, 5)][what])
	m.set_shader_parameter("shape", [Vector2(.55, .011), Vector2(.55, .011), Vector2(.035, .035), Vector2(.4, .02), Vector2(.04, .04), Vector2(.5, .016), Vector2(.022, .022), Vector2(.05, .05)][what])
	m.set_shader_parameter("hue", [Color(.25, .29, .35), Color(.25, .29, .35), Color(.9, .95, 1), Color(.35, .2, .09), Color(.3, .29, .28), Color(.45, .02, .015), Color(2.2, .7, .1), Color(.8, .85, .9)][what])
	var some: bool = L.houses != null or not L.heights.is_empty()
	m.set_shader_parameter("roofed", some)
	m.set_shader_parameter("under", 60.0 if not L.sky() else 2.7) # through a hole in a ceiling, nothing falls beside it at any height
	if some:
		m.set_shader_parameter("dry", Lofts.dry(L))
