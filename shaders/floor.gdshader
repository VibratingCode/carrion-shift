shader_type spatial;
render_mode diffuse_burley;
// The whole level's gore lives in one persistent texture: r = blood, g = ichor, b = scorch.
uniform sampler2D tiles : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bump : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gore : filter_linear, repeat_disable;
uniform float world = 80.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform float flesh = 0.0;
uniform float dry = 0.0; // painted concrete and carpet do not shine
uniform float wet = 0.0; // puddles standing on it
global uniform vec3 bloodc; global uniform vec3 bloodd; global uniform vec3 ichorc; global uniform vec3 ichord; global uniform float bloodr;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h2(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float n2(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1,0)), f.x), mix(h2(i + vec2(0,1)), h2(i + vec2(1,1)), f.x), f.y); }
void fragment() {
	vec2 uv = wp.xz / 8.0, g = wp.xz / world;
	vec4 t = texture(tiles, uv);
	float macro = n2(wp.xz * 0.35) * 0.6 + n2(wp.xz * 1.3) * 0.4;
	vec3 c = t.rgb * tint * (0.65 + 0.6 * macro);
	float rough = 0.42 + 0.35 * macro;
	vec3 nm = texture(bump, uv).xyz * 2.0 - 1.0;
	rough = mix(rough, 0.82, dry);
	float f = flesh * smoothstep(0.42, 0.62, n2(wp.xz * 0.6 + 4.0) * 0.7 + n2(wp.xz * 2.6) * 0.3);
	float vein = abs(n2(wp.xz * 2.2) * 2.0 - 1.0);
	c = mix(c, mix(vec3(0.2, 0.012, 0.012), vec3(0.09, 0.016, 0.02), smoothstep(0.0, 0.25, vein)), f); rough = mix(rough, 0.28, f);
	float pud = wet * smoothstep(0.55, 0.62, n2(wp.xz * 0.22 + 9.0) * 0.75 + n2(wp.xz * 0.9) * 0.25); c *= 1.0 - 0.6 * pud; rough = mix(rough, 0.04, pud); nm = mix(nm, vec3(0.0, 0.0, 1.0), pud);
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
	ALBEDO = c; ROUGHNESS = rough; METALLIC = 0.25 * (1.0 - dry) * (1.0 - a) * (1.0 - f); SPECULAR = 0.5;
	vec3 n = normalize(vec3(nm.x, max(nm.z, 0.2), nm.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
