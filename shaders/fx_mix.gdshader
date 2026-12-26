shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, depth_draw_never, shadows_disabled, blend_mix;
// Ballistic particles solved in closed form: the CPU only touches one when it is born.
// Instance basis columns: position, velocity, (size, stretch, gravity). Origin: (birth, life, drag).
uniform float now = 0.0;
varying float age; varying vec4 col; varying vec4 cu; varying vec2 q;
void vertex() {
	vec3 p = MODEL_MATRIX[0].xyz, v = MODEL_MATRIX[1].xyz, s = MODEL_MATRIX[2].xyz, l = MODEL_MATRIX[3].xyz;
	float t = now - l.x; age = t / l.y; col = COLOR; cu = INSTANCE_CUSTOM; q = VERTEX.xy * 2.0;
	float k = l.z > 0.01 ? (1.0 - exp(-l.z * t)) / l.z : t;
	vec3 pos = p + v * k - vec3(0.0, 0.5 * s.z * t * t, 0.0);
	vec3 vel = v * (l.z > 0.01 ? exp(-l.z * t) : 1.0) - vec3(0.0, s.z * t, 0.0);
	vec3 c = (VIEW_MATRIX * vec4(pos, 1.0)).xyz, vv = (VIEW_MATRIX * vec4(vel, 0.0)).xyz;
	float size = s.x * (1.0 + cu.z * age); if (age < 0.0 || age > 1.0) size = 0.0;
	vec2 dir = length(vv.xy) > 0.001 && s.y > 0.0 ? normalize(vv.xy) : vec2(cos(cu.y * 6.283), sin(cu.y * 6.283));
	if (cu.x < 0.5) size *= smoothstep(0.25, 1.8, -c.z);
	float len = size + (size > 0.0 ? length(vv.xy) * s.y * smoothstep(0.2, 2.2, -c.z) : 0.0);
	if (cu.x > 0.5) c -= normalize(c) * size * 0.8;
	VERTEX = c + vec3(dir * q.x * len + vec2(-dir.y, dir.x) * q.y * size, 0.0);
}
float h2(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float n2(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1,0)), f.x), mix(h2(i + vec2(0,1)), h2(i + vec2(1,1)), f.x), f.y); }
void fragment() {
	float r = length(q), a;
	if (cu.x < 0.5) a = smoothstep(1.0, 0.7, r);
	else if (cu.x < 1.5) { float n = n2(q * 2.2 + cu.y * 40.0) * 0.6 + n2(q * 5.0 + cu.y * 90.0 + age) * 0.4; a = smoothstep(1.0, 0.15, r) * smoothstep(0.25 + age * 0.45, 0.75, n) * (1.0 - age); }
	else if (cu.x < 2.5) a = pow(max(0.0, 1.0 - r), 2.0) * (1.0 - age);
	else { float n = n2(q * 2.5 + cu.y * 40.0 + vec2(0.0, age * 3.0)); a = smoothstep(1.0, 0.0, r) * smoothstep(age * 0.9, age * 0.9 + 0.35, n) ; }
	ALBEDO = col.rgb * 1.0; ALPHA = clamp(a * col.a, 0.0, 1.0);
}
