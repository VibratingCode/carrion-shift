shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, depth_draw_never, shadows_disabled, blend_premul_alpha, fog_disabled;
// Thrown fuel. Each gob flies on its own, sags, strikes something, spreads along it and burns down to smoke.
// Basis columns: position, velocity, (size, growth, gravity). Origin: (birth, life, drag). CUSTOM: (when it strikes, seed, kind, heat). COLOR: which way it goes after that.
// Kinds: 0 raw jet, 1 rolling flame, 2 clinging lick, 3 soot.
uniform float now = 0.0;
varying float age; varying vec2 q; varying vec4 cu; varying float len_k; varying float close; varying float cool;
void vertex() {
	vec3 p = MODEL_MATRIX[0].xyz, v = MODEL_MATRIX[1].xyz, s = MODEL_MATRIX[2].xyz, l = MODEL_MATRIX[3].xyz;
	cu = INSTANCE_CUSTOM; float t = now - l.x; age = t / l.y; q = VERTEX.xy * 2.0;
	float a = min(t, cu.x), b = max(0.0, t - cu.x), dr = max(l.z, 0.01);
	vec3 at = p + v * (1.0 - exp(-dr * a)) / dr - vec3(0.0, 0.5 * s.z * a * a, 0.0);
	vec3 vel = v * exp(-dr * a) - vec3(0.0, s.z * a, 0.0);
	if (b > 0.0) { at += COLOR.rgb * (1.0 - exp(-3.5 * b)) / 3.5 + vec3(0.0, 0.9 * b * b, 0.0); vel = COLOR.rgb * exp(-3.5 * b) + vec3(0.0, 1.8 * b, 0.0); }
	cool = cu.z > 0.5 && cu.z < 1.5 ? clamp((a * 0.4 + b * 1.7) / l.y, 0.0, 1.0) : age; // fuel in the air is still feeding the fire
	float size = age < 0.0 || age > 1.0 ? 0.0 : s.x * (1.0 + s.y * (cu.z < 1.5 ? (cu.z < 0.5 ? age : pow(age, 0.92)) : 1.0 - pow(1.0 - age, 1.8)));
	vec3 c = (VIEW_MATRIX * vec4(at, 1.0)).xyz, vv = (VIEW_MATRIX * vec4(vel, 0.0)).xyz;
	float sp = length(vv.xy); vec2 dir = sp > 0.05 ? vv.xy / sp : vec2(0.0, 1.0);
	float len = size * (cu.z < 0.5 ? 1.0 + min(sp * 0.22, 5.0) : 1.0 + min(sp * 0.07, 1.3)); len_k = len / max(size, 0.001);
	float far = length(c); close = smoothstep(0.35, 1.5, far);
	c -= c / max(far, 0.01) * min(size * 0.7, far * 0.3);
	VERTEX = c + vec3(dir * q.x * len + vec2(-dir.y, dir.x) * q.y * size, 0.0);
}
float h2(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float n2(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1,0)), f.x), mix(h2(i + vec2(0,1)), h2(i + vec2(1,1)), f.x), f.y); }
float fbm(vec2 x) { return n2(x) * 0.52 + n2(x * 2.1 + 7.0) * 0.28 + n2(x * 4.4 + 19.0) * 0.2; }
void fragment() {
	float sd = cu.y * 61.0, t = age * 2.4; vec2 k = vec2(q.x * len_k, q.y);
	vec2 w = vec2(fbm(k * 1.1 + vec2(sd - t * 1.3, 3.0)), fbm(k * 1.1 + vec2(8.0, sd + t))) - 0.5; // the flame folds over itself
	float n = fbm(k * 1.5 + w * 2.6 + vec2(sd + t * 1.6, sd)), r = length(q + w * 0.55);
	if (cu.z > 1.5 && cu.z < 2.5) r = length(vec2(q.x * 0.95, q.y * (1.35 + 0.75 * q.x)) + w * 1.15); // licks are pointed at the top
	float body = 1.0 - r;
	vec3 fire; float a, hot;
	if (cu.z < 0.5) { hot = clamp(1.15 - abs(q.y) * 0.8 - age * 0.45, 0.0, 1.0); a = smoothstep(0.0, 0.35, body + (n - 0.5) * 0.5) * (1.0 - age * age); }
	else {
		a = smoothstep(0.02, 0.3, body * 1.15 + (n - 0.55) * (0.7 + age * 0.9)) * smoothstep(0.0, 0.05, age) * smoothstep(1.0, 0.72, age);
		hot = clamp(0.86 - cool * 1.2 + (n - 0.5) * 2.5 + body * 0.25, 0.0, 1.0);
	}
	a *= smoothstep(1.0, 0.72, abs(q.x)) * smoothstep(1.0, 0.72, abs(q.y)); // never show the edge of the card
	fire = mix(vec3(0.35, 0.012, 0.0), vec3(0.95, 0.105, 0.006), smoothstep(0.12, 0.45, hot));
	fire = mix(fire, vec3(1.35, 0.36, 0.025), smoothstep(0.45, 0.78, hot)); fire = mix(fire, vec3(1.75, 0.78, 0.12), smoothstep(0.82, 1.0, hot));
	float burn = cu.z > 2.5 ? smoothstep(0.62, 0.8, n) * smoothstep(0.35, 0.0, age) * 0.5 : smoothstep(0.03, 0.22, hot);
	vec3 soot = vec3(0.012, 0.010, 0.009) * (0.5 + n);
	float thick = cu.z > 2.5 ? 0.34 : mix(0.5, 0.8, burn) * (cu.z < 0.5 ? 1.0 : mix(1.0, 0.6, age)); a *= close;
	ALBEDO = (fire * burn * cu.w + soot) * a * thick; ALPHA = clamp(a * thick, 0.0, 1.0);
}
