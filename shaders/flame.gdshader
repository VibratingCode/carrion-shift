shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_add;
// A standing flame that always faces the eye, but stays upright.
uniform float seed = 0.0;
varying float sd;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; vec3 v = normalize((INV_VIEW_MATRIX[3].xyz - o) * vec3(1.0, 0.0, 1.0) + vec3(0.0001)); vec3 r = normalize(cross(vec3(0.0, 1.0, 0.0), v));
	vec2 s = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz)); sd = fract(o.x * 3.7 + o.z * 5.3) * 40.0 + seed;
	vec3 w = o + r * VERTEX.x * s.x + vec3(0.0, 1.0, 0.0) * VERTEX.y * s.y; VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz; NORMAL = vec3(0.0, 0.0, 1.0);
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
}
float h2(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float n2(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1,0)), f.x), mix(h2(i + vec2(0,1)), h2(i + vec2(1,1)), f.x), f.y); }
void fragment() {
	vec2 p = vec2((UV.x - 0.5) * 2.0, 1.0 - UV.y); float t = TIME * 1.9 + sd;
	float a = n2(vec2(p.x * 3.0 + sd, p.y * 2.6 - t * 1.5)) - 0.5, b = n2(vec2(p.x * 7.0 - sd, p.y * 6.0 - t * 2.6)) - 0.5;
	float x = p.x + (a * 0.75 + b * 0.32) * p.y; float w = 0.62 * pow(1.0 - p.y, 0.75) * smoothstep(-0.02, 0.16, p.y);
	float f = smoothstep(0.0, 0.42, w - abs(x) + b * 0.16 * p.y); float core = smoothstep(0.12, 0.6, w - abs(x) * 1.5 - p.y * 0.18);
	vec3 c = mix(vec3(0.75, 0.07, 0.004), vec3(1.5, 0.42, 0.03), f) * f; c += vec3(1.1, 0.75, 0.25) * core * core;
	ALBEDO = c * smoothstep(1.0, 0.72, p.y) * 0.9;
}
