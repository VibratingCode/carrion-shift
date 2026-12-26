shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D atlas : filter_linear_mipmap, repeat_disable;
global uniform vec3 eye;
global uniform vec3 hero;
global uniform float veil;
varying vec3 wp; varying flat vec4 cu; varying flat vec4 ic;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; cu = INSTANCE_CUSTOM; ic = COLOR; }
void fragment() {
	vec3 d = hero - eye; float t = dot(wp - eye, d) / dot(d, d);
	if (veil > 0.0 && dot(wp.xz - hero.xz, normalize(eye.xz - hero.xz)) > 0.1 && t < 0.985 && length(wp - eye - d * t) < 1.9 * veil) discard;
	if (wp.y < 0.0 || wp.y > 2.55) discard;
	float a = texture(atlas, (UV + vec2(mod(cu.x, 4.0), floor(cu.x / 4.0))) / 4.0).a;
	ALBEDO = ic.rgb; ROUGHNESS = 0.12; ALPHA = smoothstep(0.15, 0.4, a) * 0.94;
}
