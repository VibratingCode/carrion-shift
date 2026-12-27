shader_type spatial;
render_mode diffuse_burley;
// Tiled floor of the pool rooms. The same sheet is used twice: once for the edge, once a step down for the bottom of the basins.
uniform sampler2D basin : filter_nearest, repeat_disable; // red: there is water here
uniform sampler2D gore : filter_linear, repeat_disable;
uniform float world = 80.0;
uniform bool bottom = false;
uniform float water = -0.15;
global uniform vec3 bloodc; global uniform vec3 bloodd; global uniform vec3 ichorc; global uniform vec3 ichord;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h2(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float n2(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1,0)), f.x), mix(h2(i + vec2(0,1)), h2(i + vec2(1,1)), f.x), f.y); }
float web(vec2 p, float t) { vec2 q = p + vec2(n2(p * 1.3 + t), n2(p * 1.3 - t + 5.0)); return pow(1.0 - abs(n2(q * 1.7 + t * 0.6) * 2.0 - 1.0), 7.0); }
void fragment() {
	bool in_ = texture(basin, wp.xz / world).r > 0.5; if (in_ != bottom) discard;
	vec2 g = fract(wp.xz * 4.0), e = min(g, 1.0 - g); float grout = 1.0 - smoothstep(0.02, 0.05, min(e.x, e.y)); vec2 id = floor(wp.xz * 4.0);
	vec3 c = vec3(0.74, 0.79, 0.78) * (0.88 + 0.14 * h2(id)); float rough = mix(0.16, 0.7, grout);
	vec2 px = vec2(0.125, 0.0) / world; vec2 w = wp.xz / world; // a blue course round every basin
	float rim = max(max(texture(basin, w + px * 2.0).r, texture(basin, w - px * 2.0).r), max(texture(basin, w + px.yx * 2.0).r, texture(basin, w - px.yx * 2.0).r));
	if (!bottom && rim > 0.5) c = vec3(0.03, 0.2, 0.34) * (0.8 + 0.4 * h2(id));
	if (bottom) { float deep = clamp((water - wp.y) / 0.65, 0.0, 1.0); c *= mix(vec3(1.0), vec3(0.42, 0.88, 0.93), deep); if (mod(floor(wp.x), 4.0) < 0.5) c *= vec3(0.35, 0.6, 0.75); EMISSION = vec3(0.35, 0.75, 0.75) * web(wp.xz * 0.9, TIME * 0.5) * 0.5 * deep; }
	c = mix(c, vec3(0.34, 0.38, 0.36) * (bottom ? vec3(0.6, 0.95, 1.0) : vec3(1.0)), grout); c *= 0.85 + 0.25 * n2(wp.xz * 0.5);
	vec4 b = texture(gore, w); float amt = b.r + b.g; float a = smoothstep(0.10, 0.34, amt + (n2(wp.xz * 9.0) - 0.5) * 0.08), thick = smoothstep(0.35, 1.3, amt);
	c *= 1.0 - 0.85 * smoothstep(0.1, 0.8, b.b); c = mix(c, mix(mix(bloodc, bloodd, thick), mix(ichorc, ichord, thick), b.g / max(amt, 0.001)), a * (bottom ? 0.6 : 0.95));
	float slick = smoothstep(0.45, 0.6, n2(wp.xz * 0.45 + 3.0)); ALBEDO = c; ROUGHNESS = mix(mix(rough, 0.05, slick * 0.8), 0.1, a); SPECULAR = 0.6;
}
