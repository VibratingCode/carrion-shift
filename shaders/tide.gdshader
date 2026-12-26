shader_type spatial;
render_mode diffuse_burley, cull_disabled;
// The womb growing up through the building: a front that follows the corridors, or on the waste floor, what was in the tanks.
uniform sampler2D far : filter_linear, repeat_disable;
uniform float front = -10.0; uniform float acid = 0.0;
varying float k; varying vec3 wp;
vec2 h2(vec2 p) { p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3))); return fract(sin(p) * 43758.5) * 2.0 - 1.0; }
float n2(vec2 x) { vec2 i = floor(x), f = fract(x), u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return 0.5 + 0.62 * mix(mix(dot(h2(i), f), dot(h2(i + vec2(1,0)), f - vec2(1,0)), u.x), mix(dot(h2(i + vec2(0,1)), f - vec2(0,1)), dot(h2(i + vec2(1,1)), f - vec2(1,1)), u.x), u.y); }
// ropes of muscle: ridges that wander and cross
float rope(vec2 p) { p += vec2(n2(p * 0.7), n2(p * 0.7 + 9.0)) * 1.6; float a = 1.0 - abs(n2(p * vec2(1.1, 2.0)) * 2.0 - 1.0); float b = 1.0 - abs(n2(p * vec2(2.3, 1.2) + 5.0) * 2.0 - 1.0); return max(pow(a, 7.0), pow(b, 9.0) * 0.8); }
float swell(vec2 p) { float a = n2(p * 0.8 + TIME * 0.06); return mix(a * a * 0.42 + rope(p) * 0.2 + n2(p * 5.0) * 0.05, 0.05 + 0.03 * n2(p * 2.0 + TIME * 0.5) + 0.02 * n2(p * 4.0 - TIME * 0.7), acid); }
float at(vec2 p) { float d = texture(far, p / 80.0).r + (n2(p * 0.8) - 0.5) * 5.0 + (n2(p * 3.0) - 0.5) * 1.6; return smoothstep(front + 0.6, front - 3.5, d); }
void vertex() { vec2 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; k = at(p); VERTEX.y = mix(-0.12, 0.05 + swell(p), k); wp = vec3(p.x, VERTEX.y, p.y); }
void fragment() {
	float e = at(wp.xz); if (e < 0.05) discard;
	float s = swell(wp.xz); vec2 q = vec2(0.03, 0.0); vec3 n = normalize(vec3(s - swell(wp.xz + q.xy), 0.03, s - swell(wp.xz + q.yx)));
	float fine = n2(wp.xz * 11.0) * 0.6 + n2(wp.xz * 29.0) * 0.4; float ro = rope(wp.xz); float vein = smoothstep(0.93, 0.985, 1.0 - abs(n2(wp.xz * 1.9 + 3.0) * 2.0 - 1.0));
	vec3 c = mix(vec3(0.07, 0.006, 0.008), vec3(0.24, 0.035, 0.028), smoothstep(0.05, 0.35, s)) * (0.4 + 1.1 * fine); c = mix(c, vec3(0.34, 0.12, 0.085), ro * 0.55); c = mix(c, vec3(0.045, 0.006, 0.03), vein * 0.8);
	vec3 ac = mix(vec3(0.03, 0.055, 0.004), vec3(0.11, 0.17, 0.012), n2(wp.xz * 1.7 + TIME * 0.3)); c = mix(c, ac, acid);
	ALBEDO = c; ROUGHNESS = mix(0.2 + 0.25 * fine, 0.06, acid); SPECULAR = 0.6; float rim = smoothstep(0.5, 0.05, e);
	EMISSION = mix(vec3(0.55, 0.03, 0.01), vec3(0.35, 0.6, 0.02), acid) * (rim * 0.55 + mix(vein * 0.12 * (0.6 + 0.4 * sin(TIME * 3.0 + wp.x)), 0.05, acid));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
