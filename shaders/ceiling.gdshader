shader_type spatial;
render_mode cull_disabled;
uniform vec3 tint : source_color = vec3(0.2);
uniform vec3 lamp : source_color = vec3(1.0);
uniform int style = 0;
varying vec3 wp;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz; float size = style == 2 ? 1.0 : 2.0;
	vec2 g = abs(fract(p / size) - 0.5) * size; float edge = size * 0.5 - max(g.x, g.y);
	float seam = smoothstep(0.03, 0.012, edge); float n = noise(p * 0.7) * 0.6 + noise(p * 3.1) * 0.4; float grain = noise(p * 26.0);
	vec3 c = tint * mix(0.6, 1.1, n) * mix(0.92, 1.06, grain) * (0.9 + 0.2 * hash(floor(p / size)));
	if (style == 2) { float wet = smoothstep(0.66, 0.8, noise(p * 0.35 + 7.0)); c = mix(c, c * vec3(0.62, 0.5, 0.3), wet * 0.7); }
	if (style == 0) c = mix(c, vec3(0.13, 0.035, 0.02), smoothstep(0.6, 0.85, noise(p * 0.9 + 3.0)) * 0.6);
	c *= 1.0 - seam * 0.75;
	ALBEDO = c; ROUGHNESS = 0.8; METALLIC = style == 0 ? 0.35 : 0.0;
	EMISSION = c * (style == 2 ? 0.22 : style == 1 ? 0.12 : 0.05) * lamp;
}
