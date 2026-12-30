shader_type spatial;
// Blood that is painted on: a flat box round the hit, and whatever surface lies inside it and faces the right way takes the colour.
render_mode cull_front, depth_draw_never, depth_test_disabled, shadows_disabled;
uniform sampler2D atlas : filter_linear_mipmap, repeat_disable;
uniform sampler2D deep : hint_depth_texture, filter_nearest, repeat_disable;
varying flat vec4 cu; varying flat vec4 ic; varying flat vec3 mid; varying flat vec3 ax; varying flat vec3 ay; varying flat vec3 az;
void vertex() {
	cu = INSTANCE_CUSTOM; ic = COLOR; mid = MODEL_MATRIX[3].xyz;
	ax = MODEL_MATRIX[0].xyz; ay = MODEL_MATRIX[1].xyz; az = MODEL_MATRIX[2].xyz;
	ax /= max(dot(ax, ax), 1e-6); ay /= max(dot(ay, ay), 1e-6); az /= max(dot(az, az), 1e-6);
}
void fragment() {
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(deep, SCREEN_UV).r, 1.0); v.xyz /= v.w;
	vec3 w = (INV_VIEW_MATRIX * vec4(v.xyz, 1.0)).xyz; vec3 q = vec3(dot(w - mid, ax), dot(w - mid, ay), dot(w - mid, az));
	vec3 n = normalize(cross(dFdy(v.xyz), dFdx(v.xyz))); if (dot(n, v.xyz) > 0.0) n = -n;
	vec3 out_ = normalize((VIEW_MATRIX * vec4(az, 0.0)).xyz);
	if (abs(q.x) > 0.5 || abs(q.y) > 0.5 || abs(q.z) > 0.5 || dot(n, out_) < 0.45) discard;
	vec2 uv = vec2(q.x + 0.5, 0.5 - q.y); float lod = log2(max(1.0, length(max(abs(dFdx(w)), abs(dFdy(w)))) * length(ax) * 256.0));
	float a = textureLod(atlas, (uv + vec2(mod(cu.x, 4.0), floor(cu.x / 4.0))) / 4.0, min(lod, 4.0)).a;
	NORMAL = n; LIGHT_VERTEX = v.xyz;
	ALBEDO = ic.rgb; ROUGHNESS = 0.12; ALPHA = smoothstep(0.15, 0.4, a) * 0.94;
}
