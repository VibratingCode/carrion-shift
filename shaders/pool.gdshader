shader_type spatial;
render_mode diffuse_burley;
#include "res://shaders/coat.gdshaderinc"
uniform sampler2D coats : filter_nearest, repeat_disable; uniform bool coated = false;
// Tiled floor of the pool rooms. The same sheet is used twice: once for the edge, once a step down for the bottom of the basins.
uniform sampler2D basin : filter_nearest, repeat_disable; // red: there is water here
uniform sampler2D gore : filter_linear, repeat_disable;
uniform float world = 80.0;
uniform bool bottom = false;
uniform float water = -0.15;
global uniform vec3 bloodc; global uniform vec3 bloodd; global uniform vec3 ichorc; global uniform vec3 ichord;
uniform sampler2D wells : filter_linear, repeat_disable; // where a staircase comes through
uniform bool holed = false;
global uniform vec4 reveal; global uniform float storey; global uniform vec3 eye; global uniform vec3 hero;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h2(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float n2(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1,0)), f.x), mix(h2(i + vec2(0,1)), h2(i + vec2(1,1)), f.x), f.y); }
float web(vec2 p, float t) { vec2 q = p + vec2(n2(p * 1.3 + t), n2(p * 1.3 - t + 5.0)); return pow(1.0 - abs(n2(q * 1.7 + t * 0.6) * 2.0 - 1.0), 7.0); }
void fragment() {
	if (holed && texture(wells, wp.xz / 80.0).r > 0.5) discard;
	if (wp.y > reveal.w && distance(wp.xz, reveal.xy) + (fract(sin(dot(floor(wp.xz * 5.0), vec2(12.9898, 78.233))) * 43758.5453) - 0.5) * 1.2 > reveal.z) discard;
	vec3 sight = hero - eye; float away = dot(sight, sight);
	if (storey > 0.0 && away > 64.0 && wp.y > hero.y + 0.15) { float t = dot(wp - eye, sight) / away; if (t < 0.99 && smoothstep(1.4, 2.4, length(wp - eye - sight * t)) < fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(0.067, 0.00584))))) discard; }
	bool in_ = texture(basin, wp.xz / world).r > 0.5; if (in_ != bottom) discard;
	vec2 g = fract(wp.xz * 4.0), e = min(g, 1.0 - g); float grout = 1.0 - smoothstep(0.02, 0.05, min(e.x, e.y)); vec2 id = floor(wp.xz * 4.0);
	vec3 c = vec3(0.74, 0.79, 0.78) * (0.88 + 0.14 * h2(id)); float rough = mix(0.16, 0.7, grout);
	vec2 px = vec2(0.125, 0.0) / world; vec2 w = wp.xz / world; // a blue course round every basin
	float rim = max(max(texture(basin, w + px * 2.0).r, texture(basin, w - px * 2.0).r), max(texture(basin, w + px.yx * 2.0).r, texture(basin, w - px.yx * 2.0).r));
	if (!bottom && rim > 0.5) c = vec3(0.03, 0.2, 0.34) * (0.8 + 0.4 * h2(id));
	if (bottom) { float deep = clamp((water - wp.y) / 0.65, 0.0, 1.0); c *= mix(vec3(1.0), vec3(0.42, 0.88, 0.93), deep); if (mod(floor(wp.x), 4.0) < 0.5) c *= vec3(0.35, 0.6, 0.75); EMISSION = vec3(0.35, 0.75, 0.75) * web(wp.xz * 0.9, TIME * 0.5) * 0.5 * deep; }
	c = mix(c, vec3(0.34, 0.38, 0.36) * (bottom ? vec3(0.6, 0.95, 1.0) : vec3(1.0)), grout); c *= 0.85 + 0.25 * n2(wp.xz * 0.5);
	float pw = max(length(dFdx(wp.xz)), length(dFdy(wp.xz))), high = 0.0, met = 0.0; bool on_ = false;
	if (coated && !bottom) { // whatever was painted on here. Grass, mud and snow creep over their edges
		vec2 q = wp.xz + (vec2(cn(wp.xz * 1.9), cn(wp.xz * 1.9 + 31.0)) - 0.5) * 1.5 + (vec2(cn(wp.xz * 9.0), cn(wp.xz * 9.0 + 7.0)) - 0.5) * 0.3;
		int id = int(textureLod(coats, wp.xz / 80.0, 0.0).r * 255.0 + 0.5); int jd = int(textureLod(coats, q / 80.0, 0.0).r * 255.0 + 0.5); if (wild(jd)) id = jd;
		if (id > 0) { on_ = true; c = coat_floor(id, wp.xz, pw, rough, high, met); }
	}
	vec4 b = texture(gore, w); float amt = b.r + b.g; float a = smoothstep(0.10, 0.34, amt + (n2(wp.xz * 9.0) - 0.5) * 0.08), thick = smoothstep(0.35, 1.3, amt);
	c *= 1.0 - 0.85 * smoothstep(0.1, 0.8, b.b); c = mix(c, mix(mix(bloodc, bloodd, thick), mix(ichorc, ichord, thick), b.g / max(amt, 0.001)), a * (bottom ? 0.6 : 0.95));
	float slick = smoothstep(0.45, 0.6, n2(wp.xz * 0.45 + 3.0)); ALBEDO = c; ROUGHNESS = mix(mix(rough, 0.05, on_ ? 0.0 : slick * 0.8), 0.1, a); SPECULAR = 0.6; METALLIC = met * (1.0 - a);
	if (on_) NORMAL = coat_bump(VERTEX, NORMAL, high, pw);
}
