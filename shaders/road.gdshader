shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D tiles : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D bump : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float run = 0.0; uniform float tar = 0.0; varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = vec2(wp.x, wp.z + run); vec4 t = texture(tiles, p / 9.0); vec4 b = texture(tiles, p / 31.0 + 0.3); vec3 c = t.rgb * (0.5 + b.g * 1.1); float rough = mix(0.8, 0.28, smoothstep(0.5, 0.2, b.g));
	vec3 n = texture(bump, p / 9.0).xyz * 2.0 - 1.0;
	if (tar < 0.5) { c = c * vec3(0.62, 0.5, 0.36) * 0.8; rough = 0.92; }
	else { float x = abs(wp.x - 40.0); float line = smoothstep(0.09, 0.07, x) * step(fract(p.y / 9.0), 0.45) + smoothstep(0.08, 0.06, abs(x - 4.7)); c = mix(c * 0.75, vec3(0.55, 0.5, 0.38), clamp(line, 0.0, 1.0) * smoothstep(0.15, 0.4, t.g) * 0.8); }
	ALBEDO = c; ROUGHNESS = rough; SPECULAR = 0.5; NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(n.x, max(n.z, 0.3), n.y)), 0.0)).xyz);
}
