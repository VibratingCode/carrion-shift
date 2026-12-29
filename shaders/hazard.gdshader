shader_type spatial;
render_mode depth_draw_never, cull_back, shadows_disabled;
// Hazards lying on the floor. mask: one texel a tile, white where it is. what: 0 void 1 fire 2 acid 3 lava 4 steam 5 shock 6 gas
uniform int what = 0; uniform sampler2D mask : filter_linear, repeat_disable; uniform float on = 1.0;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float n(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 x) { return n(x) * 0.5 + n(x * 2.1 + 7.0) * 0.27 + n(x * 4.3 + 19.0) * 0.15 + n(x * 8.7 + 3.0) * 0.08; }
float m(vec2 p) { return texture(mask, p / 80.0).r; }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = w.xz; float t = TIME; vec3 c = vec3(0.0), e = vec3(0.0); float a = 1.0, rough = 0.6;
	float edge = m(p) + (fbm(p * 1.7) - 0.5) * 0.34;
	if (what == 0) {
		float r = m(p) + (fbm(p * 2.6) - 0.5) * 0.13; a = smoothstep(0.47, 0.5, r);
		vec3 u = normalize(w - CAMERA_POSITION_WORLD); vec3 q = w; float s = 0.18 / max(0.25, -u.y); float d = 0.0; bool hit = false;
		for (int i = 0; i < 46; i++) { q += u * s; d = -q.y; if (m(q.xz) + (fbm(q.xz * 2.6) - 0.5) * 0.13 < 0.48) { hit = true; break; } }
		float g = fbm(vec2(q.x + q.z, q.y * 1.6) * 1.8); float fall = exp(-d * 0.62);
		c = hit ? mix(vec3(0.05, 0.045, 0.04), vec3(0.3, 0.27, 0.24), g) * fall * (0.6 + 0.6 * step(0.5, fract(q.y * 1.1 + g * 0.5))) : vec3(0.0);
		c += vec3(0.42, 0.38, 0.33) * smoothstep(0.56, 0.49, r); rough = 1.0;
	} else if (what == 1) {
		a = smoothstep(0.38, 0.62, edge); float k = fbm(p * 3.1); float hot = pow(1.0 - abs(fbm(p * 2.2 + vec2(0.0, t * 0.05)) * 2.0 - 1.0), 7.0);
		c = vec3(0.02, 0.016, 0.014) * (0.5 + k); e = vec3(1.0, 0.22, 0.03) * hot * 5.0 * on * (0.6 + 0.4 * n(p * 5.0 + t * 1.6));
	} else if (what == 2) {
		a = smoothstep(0.46, 0.52, edge); float k = fbm(p * 1.3 + vec2(t * 0.09, -t * 0.06)); vec2 cell = floor(p * 3.0); vec2 f = fract(p * 3.0) - 0.5; float r0 = h(cell); float life = fract(t * (0.25 + r0 * 0.4) + r0 * 9.0); float bub = smoothstep(0.05, 0.0, abs(length(f + (vec2(h(cell + 3.0), h(cell + 7.0)) - 0.5) * 0.5) - 0.24 * life)) * step(0.45, r0) * (1.0 - life);
		c = mix(vec3(0.05, 0.13, 0.0), vec3(0.24, 0.5, 0.02), k); e = (vec3(0.3, 0.85, 0.03) * (0.25 + 1.1 * pow(k, 3.0)) + vec3(0.6, 1.0, 0.2) * bub * 0.9 + vec3(0.7, 1.0, 0.2) * smoothstep(0.58, 0.47, edge) * 0.6) * mix(0.15, 1.0, on); rough = 0.05; a *= 0.95;
		float x1 = fbm(p * 2.4 + t * 0.2), x2 = fbm(p * 2.4 + 9.0 - t * 0.17); NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3((x1 - 0.5) * 0.9, 1.0, (x2 - 0.5) * 0.9)), 0.0)).xyz);
	} else if (what == 3) {
		a = smoothstep(0.46, 0.52, edge); vec2 q = p + vec2(t * 0.07, t * 0.04); float crust = smoothstep(0.44, 0.58, fbm(q * 1.5) + 0.12 * n(q * 7.0)); c = vec3(0.03, 0.02, 0.018) * (0.5 + fbm(q * 6.0));
		e = mix(vec3(1.0, 0.32, 0.03) * 4.2 * (0.7 + 0.5 * fbm(p * 2.0 - t * 0.12)), vec3(0.25, 0.02, 0.0), crust) * mix(0.12, 1.0, on); rough = 0.8;
	} else if (what == 4) {
		vec2 f = abs(fract(p * 0.5) - 0.5) * 2.0; float in_ = step(0.5, m((floor(p * 0.5) + 0.5) * 2.0)); float d = max(f.x, f.y); float bars = step(0.42, fract(p.x * 5.0)); a = in_ * smoothstep(0.78, 0.76, d);
		c = d > 0.68 ? vec3(0.55, 0.36, 0.03) * (step(0.5, fract((p.x + p.y) * 2.2)) * 0.9 + 0.08) : mix(vec3(0.0), vec3(0.17), bars); e = vec3(0.5, 0.16, 0.05) * on * (1.0 - bars) * step(d, 0.68) * 0.35; rough = 0.5;
	} else if (what == 5) {
		a = smoothstep(0.42, 0.52, edge) * 0.9; float k = fbm(p * 1.6); c = vec3(0.03, 0.04, 0.05); rough = 0.06; float z = 0.0;
		for (int i = 0; i < 3; i++) { float tt = floor(t * 13.0 + float(i) * 5.0); vec2 o = vec2(h(vec2(tt, float(i))), h(vec2(float(i), tt))) * 20.0; float v = abs(fbm(p * 1.5 + o) - 0.5); z += smoothstep(0.022, 0.0, v) * step(0.35, h(vec2(tt, 3.0))); }
		e = vec3(0.25, 0.6, 1.0) * (z * 5.0 + 0.12 * k) * on;
	} else {
		a = smoothstep(0.25, 0.7, edge) * 0.55 * mix(0.35, 1.0, on); float k = fbm(p * 0.9 + vec2(t * 0.12, t * 0.05)); c = mix(vec3(0.1, 0.13, 0.02), vec3(0.3, 0.36, 0.05), k); e = c * 0.25; a *= 0.4 + k; rough = 1.0;
	}
	ALBEDO = c; EMISSION = e; ROUGHNESS = rough; ALPHA = a; SPECULAR = 0.5;
}
