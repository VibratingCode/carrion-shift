shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Living skin and hair for the crew. Colour and gloss come from the sculpt: gloss under 0.32 is hair, over 0.55 is wet.
uniform float soot = 0.0;
instance uniform float lift = 0.0;
instance uniform float gore = 0.0;
varying vec3 p; varying vec3 col; varying float gl;
void vertex() { p = VERTEX; col = CUSTOM0.rgb * CUSTOM0.rgb; gl = UV2.y; }
float h3(vec3 q) { q = fract(q * 0.3183 + 0.1); q *= 17.0; return fract(q.x * q.y * q.z * (q.x + q.y + q.z)); }
float n3(vec3 x) {
	vec3 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1,0,0)), f.x), mix(h3(i + vec3(0,1,0)), h3(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(h3(i + vec3(0,0,1)), h3(i + vec3(1,0,1)), f.x), mix(h3(i + vec3(0,1,1)), h3(i + vec3(1,1,1)), f.x), f.y), f.z);
}
void fragment() {
	float hair = 1.0 - smoothstep(0.3, 0.37, gl); float wet = smoothstep(0.5, 0.58, gl);
	float near = clamp(1.6 - length(fwidth(p)) * 1400.0, 0.0, 1.0);
	float pore = n3(p * 1500.0), mid = n3(p * 420.0), big = n3(p * 60.0);
	vec3 c = col; float flush = 0.0;
	vec3 q = vec3(abs(p.x), p.yz);
	flush = exp(-pow(length((q - vec3(0.046, 1.678, 0.088)) / vec3(0.024, 0.018, 0.03)), 2.0)) * 0.7 + exp(-pow(length((q - vec3(0.0, 1.667, 0.126)) / vec3(0.014, 0.012, 0.014)), 2.0)) * 0.8 + smoothstep(0.076, 0.088, q.x) * 0.7;
	vec3 skin = c * mix(vec3(1.0), vec3(1.12, 0.74, 0.7), flush) * (0.9 + 0.2 * big) * mix(1.0, 0.9 + 0.2 * mid, near);
	float dirt = smoothstep(0.42, 1.0, n3(p * 26.0 + 3.0) * 0.55 + n3(p * 90.0) * 0.25 + n3(p * 260.0) * 0.2 + soot * 0.16) * (0.2 + soot * 0.6);
	skin = mix(skin, vec3(0.03, 0.024, 0.02), dirt * 0.75);
	float strand = n3(p * vec3(900.0, 160.0, 900.0)); vec3 hc = c * mix(1.0, 0.55 + 0.9 * strand, near);
	c = mix(skin, hc, hair);
	float gr = gore > 0.0 ? smoothstep(0.6, 0.68, n3(p * 34.0 + 9.0) * 0.6 + n3(p * 90.0) * 0.25 + gore * 0.45) : 0.0; c = mix(c, vec3(0.13, 0.003, 0.002), gr * 0.9);
	ALBEDO = min(c * (1.0 + lift * 0.5 * (1.0 - gr)), vec3(0.85));
	ROUGHNESS = mix(mix(mix(0.6, 0.44, exp(-pow(q.x / 0.02, 2.0))) + (pore - 0.5) * 0.2 * near, 0.32, wet), 0.6, hair) + dirt * 0.25; ROUGHNESS = mix(ROUGHNESS, 0.15, gr);
	SPECULAR = mix(0.45, 0.35, hair); BACKLIGHT = vec3(0.32, 0.07, 0.035) * (1.0 - hair) * (1.0 - dirt) * 0.55;
	float h = mix((pore * 0.6 + mid * 0.6) * 0.00034, strand * 0.0004, hair) * near;
	vec3 dx = dFdx(VERTEX), dy = dFdy(VERTEX), r1 = cross(dy, NORMAL), r2 = cross(NORMAL, dx); float dt = dot(dx, r1);
	if (abs(dt) > 1e-14) NORMAL = normalize(abs(dt) * NORMAL - sign(dt) * (dFdx(h) * r1 + dFdy(h) * r2));
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = c * rim * vec3(0.5, 0.28, 0.22) * (1.0 + lift) * 0.5 + c * lift * 0.06;
}
