shader_type spatial;
render_mode cull_disabled;
#include "res://shaders/coat.gdshaderinc"
// Over a building in the open. From above it opens as soon as he is inside.
uniform int kind = 0; // 0 ceiling, 1 tar and gravel, 2 shingles, 3 trim
uniform float gone = 0.0; uniform vec3 tint : source_color = vec3(0.3); uniform vec2 up = vec2(0.0, 1.0);
global uniform vec3 eye; global uniform vec3 hero; global uniform float veil; global uniform float storey; global uniform vec4 reveal;
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	float grain = fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(0.067, 0.00584))));
	if (gone > 0.0 && grain < gone * 1.01) discard;
	if (wp.y > reveal.w && distance(wp.xz, reveal.xy) > reveal.z) discard;
	vec3 d = hero - eye; float t = dot(wp - eye, d) / dot(d, d);
	if (veil > 0.0 && t < 0.985 && t > 0.0 && mix(1.0, smoothstep(1.2, 2.4, length(wp - eye - d * t)), veil) < grain) discard;
	vec2 p = wp.xz; float w = max(length(dFdx(p)), length(dFdy(p))); vec3 c = tint; float r = 0.9, h = 0.0; vec2 k;
	if (kind == 0) { float g = joint(p, vec2(1.0), 0.012, w, k); float s = cn(p * 40.0); c = vec3(0.5, 0.5, 0.48) * (0.75 + 0.2 * cf(p * 0.8) + 0.12 * s * near_(w, 0.03)); float st = smoothstep(0.62, 0.8, cf(p * 0.7 + 9.0)); c = mix(c, c * vec3(0.6, 0.47, 0.3), st); c = mix(c, vec3(0.28), g); if (ch(k + 3.0) > 0.975) c = vec3(0.01); }
	else if (kind == 1) { vec3 s = cell(p * 24.0); c = vec3(0.105, 0.105, 0.11) * (0.6 + 0.7 * s.z * near_(w, 0.05) + 0.3 * cf(p)); float seam = joint(p, vec2(2.4, 30.0), 0.03, w, k); c *= 1.0 - 0.45 * seam; float wet = smoothstep(0.56, 0.62, cf(p * 0.4 + 4.0)); r = mix(0.95, 0.12, wet); c *= 1.0 - 0.45 * wet; }
	else if (kind == 2) { vec2 q = vec2(dot(p, vec2(up.y, up.x)), wp.y * 1.9); float row = floor(q.y / 0.2); vec2 f = vec2(q.x / 0.3 + 0.5 * mod(row, 2.0), q.y / 0.2); float id = ch(floor(f)); float e = smoothstep(0.0, 0.12, fract(f.y)) * smoothstep(0.0, 0.05, 0.5 - abs(fract(f.x) - 0.5)); c = tint * (0.55 + 0.6 * id + 0.2 * cf(p)) * mix(0.8, 0.35 + 0.65 * e, near_(w, 0.15)); c = mix(c, vec3(0.06, 0.09, 0.03), smoothstep(0.62, 0.75, cf(p * 0.9 + 5.0)) * 0.7); h = (1.0 - fract(f.y)) * 0.02; }
	else c *= 0.7 + 0.4 * cf(vec2(p.x + p.y, wp.y) * 3.0);
	ALBEDO = c; ROUGHNESS = r; NORMAL = coat_bump(VERTEX, NORMAL, h, w);
}
