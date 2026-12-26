shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform float hurt = 0.0;
uniform float low = 0.0;
uniform vec3 tide = vec3(0.5, 0.0, 0.0);
void fragment() {
	vec2 c = SCREEN_UV - 0.5; float d = dot(c, c);
	vec2 o = c * d * (0.006 + hurt * 0.05);
	vec3 k = vec3(texture(screen, SCREEN_UV + o).r, texture(screen, SCREEN_UV).g, texture(screen, SCREEN_UV - o).b);
	k *= 1.0 - d * 0.95;
	float g = dot(k, vec3(0.3, 0.6, 0.1));
	k = mix(k, vec3(g * 1.1, g * 0.55, g * 0.5), low * 0.6);
	k = mix(k, tide, smoothstep(0.12, 0.6, d) * clamp(hurt + low * (0.25 + 0.12 * sin(TIME * 7.0)), 0.0, 1.0));
	k += (fract(sin(dot(SCREEN_UV + fract(TIME), vec2(12.9, 78.2))) * 43758.5) - 0.5) * 0.022;
	COLOR = vec4(k, 1.0);
}
