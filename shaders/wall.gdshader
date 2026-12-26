shader_type spatial;
render_mode diffuse_burley;
// A wall opens up only while it hides the marine (veil, worked out in game.gd), and only the part on the camera's side of him.
uniform vec3 tint : source_color = vec3(0.3);
uniform float flesh = 0.0;
uniform int style = 0; // 1 clean showroom, 2 yellow wallpaper
uniform float metal = 0.4;
uniform vec3 glow : source_color = vec3(0.0);
uniform float glow_power = 0.0;
global uniform vec3 eye;
global uniform vec3 hero;
global uniform float veil;
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
float h3(vec3 p) { p = fract(p * 0.3183 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float n3(vec3 x) {
	vec3 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1,0,0)), f.x), mix(h3(i + vec3(0,1,0)), h3(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(h3(i + vec3(0,0,1)), h3(i + vec3(1,0,1)), f.x), mix(h3(i + vec3(0,1,1)), h3(i + vec3(1,1,1)), f.x), f.y), f.z);
}
void fragment() {
	vec3 d = hero - eye; float t = dot(wp - eye, d) / dot(d, d);
	if (veil > 0.0 && t < 0.985 && t > 0.0 && wp.y > 0.12 && dot(wp.xz - hero.xz, normalize(eye.xz - hero.xz)) > 0.1) {
		float r = length(wp - eye - d * t);
		if (mix(1.0, smoothstep(1.2, 2.4, r), veil) < fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(0.067, 0.00584))))) discard;
	}
	float n = n3(wp * 1.3) * 0.6 + n3(wp * 5.0) * 0.4;
	float drip = n3(vec3(wp.x * 5.0, wp.y * 0.6, wp.z * 5.0));
	vec3 c = tint * (0.55 + 0.75 * n); float rough = 0.45 + 0.4 * n;
	float rust = smoothstep(0.55, 0.75, drip) * smoothstep(2.4, 0.2, wp.y) * (style == 0 ? 1.0 : 0.0);
	if (style == 1) { c = tint * (0.86 + 0.16 * n); rough = 0.6; }
	if (style == 2) {
		float u = abs(wn.x) > abs(wn.z) ? wp.z : wp.x; float v = wp.y;
		float zig = abs(fract(u * 2.5) - 0.5) * 0.36; float band = fract((v + zig) * 3.2);
		c = tint * (0.8 + 0.25 * n) * mix(1.0, 0.74, smoothstep(0.42, 0.46, band) * smoothstep(0.62, 0.58, band)) * mix(1.0, 0.85, step(0.94, fract(u * 1.25)));
		c = mix(c, tint * vec3(0.45, 0.36, 0.3), smoothstep(0.55, 0.8, drip) * 0.75); if (v < 0.17) c = vec3(0.23, 0.17, 0.075); rough = 0.85;
	}
	c = mix(c, vec3(0.09, 0.035, 0.016), rust * 0.6);
	float f = flesh * smoothstep(0.45, 0.6, n3(wp * 0.7 + 3.0) * 0.65 + n3(wp * 2.6) * 0.35);
	c = mix(c, vec3(0.19, 0.014, 0.014) * (0.4 + n), f); rough = mix(rough, 0.25, f);
	if (wn.y > 0.7 && wp.y > 2.2) { c = tint * (style == 0 ? 0.16 + 0.14 * n : style == 1 ? 0.4 + 0.1 * n : 0.62 + 0.12 * n); rough = 0.8; vec2 g = abs(fract(wp.xz * 0.5) - 0.5); if (max(g.x, g.y) > 0.485) c *= 0.4; }
	ALBEDO = c; ROUGHNESS = rough; METALLIC = metal * (1.0 - f) * (1.0 - rust); EMISSION = glow * glow_power;
}
