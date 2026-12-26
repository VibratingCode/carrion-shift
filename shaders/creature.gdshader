shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Bone poses come from a baked texture, one row per animation frame, so hundreds of
// sculpted monsters animate on the GPU. INSTANCE_CUSTOM = frame, severed-part bits, flash, tint.
// Instance COLOR = wounds, hue, unused, unused. Tint: >0 frozen, <0 burnt.
uniform sampler2D bones : filter_nearest, repeat_disable;
uniform int part[64];
uniform vec3 piv[64];
uniform float detail = 30.0;
uniform float cloth = 0.0; // 1: woven suit with rubber joints instead of skin, 2: cloth and leather
uniform vec3 blood : source_color = vec3(0.45, 0.01, 0.008);
varying vec4 skin; varying vec4 inst; varying vec3 bind; varying vec3 stump; varying float gloss;
mat4 bone(int b, int f) {
	vec4 r0 = texelFetch(bones, ivec2(b * 3, f), 0), r1 = texelFetch(bones, ivec2(b * 3 + 1, f), 0), r2 = texelFetch(bones, ivec2(b * 3 + 2, f), 0);
	return transpose(mat4(r0, r1, r2, vec4(0.0, 0.0, 0.0, 1.0)));
}
bool cut(int b, int m) { return ((m >> part[b]) & 1) == 1; }
void vertex() {
	int b0 = int(UV.x + 0.5), b1 = int(UV.y + 0.5), f = int(INSTANCE_CUSTOM.x + 0.5), m = int(INSTANCE_CUSTOM.y + 0.5);
	bind = VERTEX;
	mat4 a = bone(b0, f), b = bone(b1, f);
	float w = UV2.x;
	stump = vec3(0.0);
	if (cut(b0, m)) {
		bool edge = !cut(b1, m);
		stump = vec3(1.0, edge ? 0.0 : 1.0, 0.0);
		VERTEX = (b * vec4(piv[max(b0, b1)], 1.0)).xyz;
		NORMAL = normalize(mat3(b) * NORMAL);
	} else {
		if (cut(b1, m)) w = 1.0;
		mat4 s = a * w + b * (1.0 - w);
		VERTEX = (s * vec4(VERTEX, 1.0)).xyz;
		NORMAL = normalize(mat3(s) * NORMAL);
	}
	skin = vec4(CUSTOM0.rgb * CUSTOM0.rgb, CUSTOM0.a);
	gloss = UV2.y;
	inst = vec4(INSTANCE_CUSTOM.zw, COLOR.r, COLOR.g);
}
float h3(vec3 p) { p = fract(p * 0.3183 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float n3(vec3 x) {
	vec3 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1,0,0)), f.x), mix(h3(i + vec3(0,1,0)), h3(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(h3(i + vec3(0,0,1)), h3(i + vec3(1,0,1)), f.x), mix(h3(i + vec3(0,1,1)), h3(i + vec3(1,1,1)), f.x), f.y), f.z);
}
void fragment() {
	if (stump.x > 0.985) discard;
	float px = length(fwidth(bind)) * detail;
	float n = n3(bind * detail), fine = n3(bind * detail * 2.7);
	vec3 c = skin.rgb * mix(1.0, 0.72 + 0.56 * n, clamp(1.4 - px, 0.0, 1.0));
	c = mix(c, c.gbr, inst.w * 0.35) * 0.72;
	float rough = mix(0.82, 0.2, gloss) + (fine - 0.5) * 0.16;
	// wounds spread through noise as health drops
	float wound = smoothstep(0.03, 0.1, inst.z * 1.1 - n3(bind * detail * 0.22 + 7.0));
	c = mix(c, blood * (0.3 + 0.8 * n), wound * 0.9); rough = mix(rough, 0.14, wound);
	float st = smoothstep(0.02, 0.3, stump.x);
	c = mix(c, mix(blood, vec3(0.5, 0.36, 0.25), smoothstep(0.82, 0.95, stump.x)) * (0.5 + n), st); rough = mix(rough, 0.12, st);
	float ice = max(inst.y, 0.0), burn = max(-inst.y, 0.0);
	c = mix(c, vec3(0.34, 0.6, 0.78) * (0.6 + 0.7 * n), ice * 0.85); rough = mix(rough, 0.08, ice);
	c = mix(c, vec3(0.012, 0.01, 0.009), burn * 0.94); rough = mix(rough, 0.8, burn);
	ALBEDO = c; ROUGHNESS = clamp(rough, 0.06, 1.0); SPECULAR = 0.55;
	float h = (n * 0.7 + fine * 0.3) * 0.011 * clamp(1.6 - px, 0.0, 1.0) * (30.0 / detail);
	if (cloth > 0.0) {
		float rub = smoothstep(0.3, 0.45, gloss); vec3 k = bind * 330.0; float near = clamp(1.5 - length(fwidth(k)) * 0.5, 0.0, 1.0);
		float weave = sin(k.x + k.z + k.y) * sin(k.y - k.x + k.z); float rib = pow(abs(sin(bind.y * 230.0)), 0.6); float far = clamp(1.5 - length(fwidth(bind)) * 200.0, 0.0, 1.0);
		if (cloth > 1.5) { rub = smoothstep(0.3, 0.45, gloss); rib = 0.55 + 0.45 * n3(bind * 260.0); k = bind * 1500.0; near = clamp(1.3 - length(fwidth(k)) * 0.6, 0.0, 1.0); weave = (sin(k.x + k.z + k.y) * sin(k.y - k.x + k.z)) * 0.7 + (n3(bind * 420.0) - 0.5) * 0.6; } // the crew wear leather, not rubber
		h = mix(weave * 0.0006 * near + n3(bind * vec3(9.0, 26.0, 9.0)) * 0.012, rib * 0.0035 * far, rub);
		ALBEDO *= mix(0.86 + 0.24 * weave * near, 0.45 + 0.75 * rib * far, rub);
	}
	vec3 sx = dFdx(VERTEX), sy = dFdy(VERTEX), r1 = cross(sy, NORMAL), r2 = cross(NORMAL, sx);
	float det = dot(sx, r1);
	NORMAL = normalize(abs(det) * NORMAL - sign(det) * (dFdx(h) * r1 + dFdy(h) * r2));
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float ember = burn * 0.5 * smoothstep(0.68, 0.95, n3(bind * detail * 0.35 + vec3(0.0, -TIME * 0.4, 0.0)));
	EMISSION = skin.rgb * skin.a * 3.2 * (1.0 - ice) * (1.0 - burn) * (1.0 - st) + rim * vec3(0.05, 0.035, 0.035) + vec3(1.0, 0.75, 0.6) * inst.x * 0.12 + vec3(1.6, 0.35, 0.03) * ember + ice * rim * vec3(0.2, 0.5, 0.8);
}
