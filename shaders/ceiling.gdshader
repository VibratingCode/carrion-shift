shader_type spatial;
render_mode cull_disabled;
uniform vec3 tint : source_color = vec3(0.2);
uniform vec3 lamp : source_color = vec3(1.0);
uniform int style = 0;
uniform sampler2D wells : filter_linear, repeat_disable; // where a staircase comes through
uniform bool holed = false;
varying vec3 wp;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (holed && texture(wells, wp.xz / 80.0).r > 0.5) discard;
	vec2 p = wp.xz; float size = style == 2 ? 1.0 : 2.0;
	vec2 g = abs(fract(p / size) - 0.5) * size; float edge = size * 0.5 - max(g.x, g.y);
	float seam = smoothstep(0.03, 0.012, edge); float n = noise(p * 0.7) * 0.6 + noise(p * 3.1) * 0.4; float grain = noise(p * 26.0);
	vec3 c = tint * mix(0.6, 1.1, n) * mix(0.92, 1.06, grain) * (0.9 + 0.2 * hash(floor(p / size)));
	if (style == 2) { float wet = smoothstep(0.66, 0.8, noise(p * 0.35 + 7.0)); c = mix(c, c * vec3(0.62, 0.5, 0.3), wet * 0.7); }
	if (style == 0) c = mix(c, vec3(0.13, 0.035, 0.02), smoothstep(0.6, 0.85, noise(p * 0.9 + 3.0)) * 0.6);
	if (style == 5) { vec2 b = abs(fract(p / 5.0) - 0.5) * 5.0; c = tint * mix(0.55, 1.1, n) * grain * 1.4; seam = smoothstep(2.2, 2.3, max(b.x, b.y)) * 0.55; }
	if (style == 6) { c = tint * mix(0.4, 1.1, n); seam = smoothstep(0.42, 0.5, abs(fract(p.x * 1.7) - 0.5)); }
	if (style == 7) { vec2 t = fract(p * 4.0); seam = 1.0 - smoothstep(0.02, 0.05, min(min(t.x, 1.0 - t.x), min(t.y, 1.0 - t.y))); c = tint * (0.9 + 0.1 * n); }
	if (style == 8) { vec2 b = abs(fract(p / 2.0) - 0.5) * 2.0; seam = smoothstep(0.03, 0.0, abs(max(b.x, b.y) - 0.72)) * 0.6; c = tint * mix(0.75, 1.05, n); }
	if (style == 9) { float k = mod(floor(p.x / size) + 2.0 * floor(p.y / size), 4.0); c = (k < 0.5 ? vec3(0.6, 0.2, 0.22) : k < 1.5 ? vec3(0.66, 0.5, 0.15) : k < 2.5 ? vec3(0.16, 0.36, 0.5) : tint) * mix(0.7, 1.1, n); }
	c *= 1.0 - seam * 0.75;
	ALBEDO = c; ROUGHNESS = 0.8; METALLIC = style == 0 ? 0.35 : 0.0;
	EMISSION = c * (style == 2 ? 0.22 : style == 1 ? 0.12 : style == 7 ? 0.3 : style > 7 ? 0.16 : style > 4 ? 0.07 : 0.05) * lamp;
}
