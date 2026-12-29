shader_type spatial;
render_mode diffuse_burley;
#include "res://shaders/coat.gdshaderinc"
#include "res://shaders/stuff.gdshaderinc"
uniform sampler2D coats : filter_nearest, repeat_disable; uniform bool coated = false; // finishes painted on by hand, one dot a tile
// The whole level's gore lives in one persistent texture: r = blood, g = ichor, b = scorch.
uniform sampler2D tiles : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bump : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gore : filter_linear, repeat_disable;
uniform sampler2D basin : filter_nearest, repeat_disable; // where water has been let into it
uniform bool cut = false;
uniform float world = 80.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform float flesh = 0.0;
uniform float dry = 0.0; // painted concrete and carpet do not shine
uniform float wet = 0.0; // puddles standing on it
global uniform vec3 bloodc; global uniform vec3 bloodd; global uniform vec3 ichorc; global uniform vec3 ichord; global uniform float bloodr;
uniform sampler2D wells : filter_linear, repeat_disable; // where a staircase comes through
uniform bool holed = false;
global uniform vec4 reveal; global uniform float storey; global uniform vec3 eye; global uniform vec3 hero;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h2(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float n2(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1,0)), f.x), mix(h2(i + vec2(0,1)), h2(i + vec2(1,1)), f.x), f.y); }
void fragment() {
	if (holed && texture(wells, wp.xz / 80.0).r > 0.5) discard;
	if (wp.y > reveal.w && distance(wp.xz, reveal.xy) + (fract(sin(dot(floor(wp.xz * 5.0), vec2(12.9898, 78.233))) * 43758.5453) - 0.5) * 1.2 > reveal.z) discard;
	vec3 sight = hero - eye; float away = dot(sight, sight);
	if (storey > 0.0 && away > 64.0 && wp.y > hero.y + 0.15) { float t = dot(wp - eye, sight) / away; if (t < 0.99 && smoothstep(1.4, 2.4, length(wp - eye - sight * t)) < fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(0.067, 0.00584))))) discard; }
	vec2 uv = wp.xz / 8.0, g = wp.xz / world;
	if (cut && texture(basin, g).r > 0.5) discard;
	vec4 t = texture(tiles, uv);
	float macro = n2(wp.xz * 0.35) * 0.6 + n2(wp.xz * 1.3) * 0.4;
	vec3 c = t.rgb * tint * (0.65 + 0.6 * macro);
	float rough = 0.42 + 0.35 * macro;
	vec3 nm = texture(bump, uv).xyz * 2.0 - 1.0;
	rough = clamp(t.a + 0.16 * (macro - 0.5), 0.05, 1.0);
	{ float s = dry > 0.5 ? 7.0 : 2.0; vec4 s1 = texture(stuff, vec3(wp.xz * 0.9, s)), s2 = texture(stuff, vec3(wp.xz * 0.23 + 0.4, 7.0)); nm.xy += (s1.xy - 0.5) * 0.4 + (s2.xy - 0.5) * 0.3; c *= 0.7 + s1.z * 0.4 + s2.z * 0.14; rough = clamp(rough + (s1.w - 0.62) * 0.2, 0.05, 1.0); }
	float f = flesh * smoothstep(0.42, 0.62, n2(wp.xz * 0.6 + 4.0) * 0.7 + n2(wp.xz * 2.6) * 0.3);
	float vein = abs(n2(wp.xz * 2.2) * 2.0 - 1.0);
	c = mix(c, mix(vec3(0.2, 0.012, 0.012), vec3(0.09, 0.016, 0.02), smoothstep(0.0, 0.25, vein)), f); rough = mix(rough, 0.28, f);
	float pud = wet * smoothstep(0.55, 0.62, n2(wp.xz * 0.22 + 9.0) * 0.75 + n2(wp.xz * 0.9) * 0.25); c *= 1.0 - 0.6 * pud; rough = mix(rough, 0.04, pud); nm = mix(nm, vec3(0.0, 0.0, 1.0), pud);
	float pw = max(length(dFdx(wp.xz)), length(dFdy(wp.xz))), high = 0.0, met = -1.0;
	if (coated) { // whatever was painted on here. Grass, mud and snow creep over their edges
		vec2 q = wp.xz + (vec2(cn(wp.xz * 1.9), cn(wp.xz * 1.9 + 31.0)) - 0.5) * 1.5 + (vec2(cn(wp.xz * 9.0), cn(wp.xz * 9.0 + 7.0)) - 0.5) * 0.3;
		int id = int(textureLod(coats, wp.xz / 80.0, 0.0).r * 255.0 + 0.5); int jd = int(textureLod(coats, q / 80.0, 0.0).r * 255.0 + 0.5); if (wild(jd)) id = jd;
		if (id > 0) { c = coat_floor(id, wp.xz, pw, rough, high, met); nm = vec3(0.0, 0.0, 1.0); }
	}
	float e = 1.0 / 2048.0;
	vec4 b = texture(gore, g);
	float amt = b.r + b.g;
	vec2 gr = vec2(dot(texture(gore, g + vec2(e, 0)).rg, vec2(1.0)) - dot(texture(gore, g - vec2(e, 0)).rg, vec2(1.0)), dot(texture(gore, g + vec2(0, e)).rg, vec2(1.0)) - dot(texture(gore, g - vec2(0, e)).rg, vec2(1.0)));
	float a = smoothstep(0.10, 0.34, amt + (n2(wp.xz * 9.0) - 0.5) * 0.08), thick = smoothstep(0.35, 1.3, amt);
	vec3 gorec = mix(mix(bloodc, bloodd, thick), mix(ichorc, ichord, thick), b.g / max(amt, 0.001));
	if (bloodr > 0.5) { float hu = n2(wp.xz * 0.5) * 1.6 + n2(wp.xz * 1.9) * 0.5; gorec = pow(clamp(abs(fract(hu + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0), vec3(2.0)) * mix(0.42, 0.14, thick) + 0.004; }
	c *= 1.0 - 0.85 * smoothstep(0.1, 0.8, b.b); rough = mix(rough, 0.95, smoothstep(0.1, 0.8, b.b));
	c = mix(c, gorec, a * 0.95); rough = mix(rough, 0.09 + 0.12 * n2(wp.xz * 5.0), a);
	nm = mix(nm, vec3(0.0, 0.0, 1.0), a * 0.75);
	nm.xy -= gr * 1.5 * a;
	ALBEDO = c; ROUGHNESS = rough; METALLIC = met >= 0.0 ? met * (1.0 - a) : 0.35 * (1.0 - dry) * (1.0 - smoothstep(0.6, 0.8, rough)) * (1.0 - a) * (1.0 - f); SPECULAR = 0.5;
	vec3 n = normalize(vec3(nm.x, max(nm.z, 0.2), nm.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	if (coated) NORMAL = coat_bump(VERTEX, NORMAL, high * (1.0 - a * 0.7), pw);
}
