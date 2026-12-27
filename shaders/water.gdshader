shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, specular_schlick_ggx;
uniform sampler2D basin : filter_nearest, repeat_disable;
uniform sampler2D gore : filter_linear, repeat_disable;
uniform float world = 80.0;
uniform float full = 1.0;
uniform vec4 rings[12]; // x, z, age, strength
global uniform vec3 bloodc;
varying vec3 wp;
float h2(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float n2(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1,0)), f.x), mix(h2(i + vec2(0,1)), h2(i + vec2(1,1)), f.x), f.y); }
float high(vec2 p) {
	float o = n2(p * 1.6 + TIME * 0.35) * 0.5 + n2(p * 3.7 - TIME * 0.5) * 0.25;
	for (int i = 0; i < 12; i++) { if (rings[i].w <= 0.0) continue; float r = distance(p, rings[i].xy); float front = rings[i].z * 2.6; o += sin((r - front) * 14.0) * exp(-abs(r - front) * 2.6) * rings[i].w * exp(-rings[i].z * 1.6) * 0.8; }
	return o;
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 w = wp.xz / world; if (texture(basin, w).r < 0.5 || full < 0.03) discard;
	float a = high(wp.xz); vec2 g = vec2(high(wp.xz + vec2(0.04, 0.0)) - a, high(wp.xz + vec2(0.0, 0.04)) - a) / 0.04;
	vec3 n = normalize(vec3(-g.x * 0.3, 1.0, -g.y * 0.3)); NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); float f = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 4.0);
	float red = clamp((texture(gore, w).r + texture(gore, w + vec2(0.006, 0.004)).r + texture(gore, w - vec2(0.005, 0.007)).r) * 0.5, 0.0, 1.0);
	vec3 c = mix(vec3(0.05, 0.4, 0.43), bloodc * 0.9, red * 0.85); ALBEDO = mix(c, vec3(0.7, 0.9, 0.9), f * 0.6); ROUGHNESS = 0.04; SPECULAR = 0.75; ALPHA = clamp(0.4 + 0.45 * f + 0.35 * red + a * 0.12, 0.0, 0.92) * smoothstep(0.0, 0.2, full);
}
