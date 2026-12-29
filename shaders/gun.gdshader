shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// One finish for everything made in the gunsmith's shop: base, pattern, worn edges, lacquer and moving light.
#include "res://shaders/stuff.gdshaderinc"
uniform int grain = -1; // which sheet of real material it is made of
uniform vec3 base : source_color = vec3(0.2);
uniform vec3 two : source_color = vec3(0.1);
uniform vec3 edge : source_color = vec3(0.6);
uniform vec3 glow : source_color = vec3(0.0);
uniform float power = 0.0;
uniform float metal = 0.8;
uniform float metal2 = 0.8;
uniform float rough = 0.35;
uniform float wear = 0.5;
uniform float coat = 0.0;
uniform float irid = 0.0;
uniform float scale = 60.0;
uniform float bump = 0.5;
uniform int pat = 0;
uniform float mirror = 0.45;
instance uniform float lift = 0.0; // keeps his colours readable in dark rooms
instance uniform float gore = 0.0; // blood on the marine's plates
uniform sampler2D nz : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 p; varying vec3 on;
void vertex() { p = VERTEX; on = NORMAL; }
float hx(vec2 q) { q = abs(q); return max(dot(q, vec2(0.5, 0.8660254)), q.x); }
vec2 hexd(vec2 q) { vec2 s = vec2(1.0, 1.7320508); vec2 a = mod(q, s) - s * 0.5; vec2 b = mod(q - s * 0.5, s) - s * 0.5; vec2 g = dot(a, a) < dot(b, b) ? a : b; vec2 id = q - g; return vec2(0.5 - hx(g), fract(sin(dot(id, vec2(12.99, 78.2))) * 43758.5)); }
void fragment() {
	vec3 a = abs(on); vec2 q = a.x >= a.y && a.x >= a.z ? p.zy : (a.y >= a.z ? p.zx : p.xy);
	float n = texture(nz, q * 3.1).r; float fine = texture(nz, q * 17.0).r; float big = texture(nz, q * 0.9 + 0.3).r;
	vec2 s = q * scale; float w = max(fwidth(s.x), fwidth(s.y)); float near = 1.0 - smoothstep(0.35, 0.9, w); float aa = max(w, 0.02);
	float m = 0.0; float h = 0.0; float r = rough; float e = 0.0; vec3 b = base;
	if (pat == 1) { float st = texture(nz, vec2(q.x * 0.7, q.y * 26.0)).r; r += (st - 0.5) * 0.35; b *= 0.86 + 0.28 * st; h = st * 0.25; } // brushed
	else if (pat == 2) { vec2 c = floor(s); float over = mod(c.x + c.y + step(1.0, mod(c.y, 2.0)) * 0.0, 2.0); vec2 f = fract(s) - 0.5; float t = over > 0.5 ? f.y : f.x; m = over * 0.8 * near + 0.4 * (1.0 - near); h = (1.0 - 4.0 * t * t) * 0.6; r += over * 0.12; } // carbon weave
	else if (pat == 3) { vec2 c = hexd(s); m = 1.0 - smoothstep(0.05, 0.05 + aa * 1.5, c.x); h = smoothstep(0.0, 0.12, c.x); b *= 0.9 + 0.2 * c.y; } // honeycomb
	else if (pat == 4) { vec2 f = abs(fract(vec2(s.x + s.y, s.x - s.y)) - 0.5); h = min(f.x, f.y) * 2.4; b *= mix(0.8, 0.55 + 0.9 * min(f.x, f.y) * 2.0, near); } // knurling
	else if (pat == 5) { float g = sin((q.y * 2.6 + big * 0.16 + n * 0.03) * scale); m = smoothstep(-0.3, 0.9, g) * 0.75 + fine * 0.25; h = texture(nz, vec2(q.x * 2.0, q.y * 30.0)).r * 0.35; } // figured wood
	else if (pat == 6) { float g = sin((big * 1.4 + n * 0.5) * scale); m = smoothstep(-0.15, 0.15, g); h = m * 0.15; r += m * 0.08; } // folded steel
	else if (pat == 7) { float g = fract((q.x + q.y) * scale * 0.1); m = smoothstep(0.5 - aa * 0.1, 0.5 + aa * 0.1, g) * (1.0 - smoothstep(1.0 - aa * 0.1, 1.0, g)); } // hazard
	else if (pat == 8) { vec2 g = vec2(s.x, s.y * 1.25); float row = floor(g.x); vec2 f = vec2(fract(g.x), fract(g.y + 0.5 * mod(row, 2.0)) - 0.5); float d = length(vec2(f.x * 0.9, f.y * 1.5)); h = 1.0 - smoothstep(0.1, 0.95, d); m = smoothstep(0.45, 0.6, sin(q.x * scale * 0.42 + sin(q.y * scale * 0.5) * 1.3) * 0.5 + 0.5); b *= 0.55 + 0.6 * h; } // scales
	else if (pat == 9) { float g = big * 0.6 + n * 0.4; m = smoothstep(0.5, 0.5 + 0.015, g); b = mix(b, b * 0.55, smoothstep(0.4, 0.415, texture(nz, q * 1.4 + 0.7).r)); } // splinter
	else if (pat == 10) { float v = abs(sin((q.x + q.y * 0.6) * 14.0 + big * 13.0 + n * 3.0)); m = pow(1.0 - v, 5.0) * 0.9; } // marble
	else if (pat == 11) { float f = texture(nz, q * vec2(2.2, 5.0) - vec2(TIME * 0.22, 0.0)).r; float f2 = texture(nz, q * vec2(4.0, 7.0) + vec2(-TIME * 0.35, 0.3)).r; e = pow(clamp(f * 0.7 + f2 * 0.6, 0.0, 1.4), 3.0) * 1.6; e *= 0.85 + 0.15 * sin(TIME * 3.0 + p.z * 20.0); } // living light
	else if (pat == 12) { h = texture(nz, q * 9.0).r * 1.4; b *= 0.8 + 0.4 * n; } // cast iron
	else if (pat == 13) { vec2 c = s * 0.32; c += 0.55 * vec2(sin(c.y * 1.9), cos(c.x * 1.7)); c += 0.35 * vec2(sin(c.y * 3.1 + 1.0), cos(c.x * 2.9)); float g = abs(sin(c.x * 1.6) * cos(c.y * 1.6)); m = 1.0 - smoothstep(0.075, 0.075 + aa * 0.8, g); h = 1.0 - m; } // engraved scrolls
	else if (pat == 14) { float g = abs(big - 0.5) * 2.0; float g2 = abs(n - 0.5) * 2.0; float k = 1.0 - smoothstep(0.02, 0.09, min(g, g2 * 1.6)); m = k; e = k * (0.7 + 0.5 * sin(TIME * 2.2 + p.z * 14.0)); h = 1.0 - k; } // glowing cracks
	else if (pat == 15) { float g = fract(s.x); h = smoothstep(0.0, 0.25, g) * (1.0 - smoothstep(0.75, 1.0, g)); b *= mix(1.0, 0.6 + 0.5 * h, near); } // ribs
	else if (pat == 16) { m = smoothstep(0.45, 0.75, n * 0.5 + big * 0.5 + max(on.y, 0.0) * 0.12); r = mix(r, 0.8, m); h = fine * m; } // frost and dust
	else if (pat == 17) { float cl = 1.0 - smoothstep(0.12, 0.34, w); vec2 t = sin(s * 6.283); float wv = t.x * t.y; m = clamp(0.35 + 0.3 * wv * cl + (big - 0.5) * 1.6, 0.0, 1.0); h = (wv * 0.5 + 0.5) * cl + fine * 0.3; } // plain cloth
	m *= mix(0.75, 1.0, near);
	vec3 c = mix(b, two, m); float me = mix(metal, metal2, m);
	float ed = COLOR.g > 0.5 ? 0.0 : COLOR.r; // meshes from other shops carry no edge paint
	float wn = smoothstep(0.62, 0.8, ed * 0.62 + (n * 0.5 + fine * 0.5) * 0.62 * step(0.02, ed)) * wear;
	float dirt = smoothstep(0.45, 0.8, big * 0.5 + n * 0.5) * 0.22 * (1.0 - coat * 0.6);
	c *= 1.0 - dirt; if (COLOR.g < 0.5) { c *= 1.0 - 0.8 * COLOR.b; r = mix(r, 0.8, COLOR.b * 0.7); } // blue: grime in the panel lines
	 r += dirt * 0.35 + (fine - 0.5) * 0.05;
	c = mix(c, edge, wn); me = mix(me, 0.95, wn); r = mix(r, 0.28, wn); e *= 1.0 - wn;
	float gr = gore > 0.0 ? smoothstep(0.62, 0.72, big * 0.55 + n * 0.3 + gore * 0.42) : 0.0; c = mix(c, vec3(0.13, 0.003, 0.002), gr * 0.92); me = mix(me, 0.0, gr); r = mix(r, 0.16, gr);
	vec3 lean = vec3(0.0);
	if (grain >= 0) { // the real thing, close up and at arm's length
		vec4 s1 = texture(stuff, vec3(q * 11.0, float(grain))), s2 = texture(stuff, vec3(q * 2.6 + 0.37, float(grain))); float bare = 1.0 - gr;
		lean = stuff_turn(a, (s1.xy - 0.5) * 1.3 + (s2.xy - 0.5) * 0.7) * bare * (grain == 1 ? 0.45 : grain == 5 ? 0.6 : 1.0) * mix(1.0, 0.55, metal * (1.0 - coat)); float deep = s1.z * 0.6 + s2.z * 0.4;
		c *= mix(1.0, 0.45 + deep, 0.7 * bare); r = clamp(r + ((s1.w * 0.6 + s2.w * 0.4) - 0.55) * (coat > 0.5 ? 0.3 : 0.6) * bare, 0.05, 1.0);
		if (grain == 2) { float chip = smoothstep(0.42, 0.34, s2.z) * smoothstep(0.35, 0.5, s2.w) * wear * bare; c = mix(c, edge * 0.55, chip); me = mix(me, 0.85, chip); r = mix(r, 0.42, chip); }
	}
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.5);
	if (irid > 0.0) c = mix(c, c * (0.6 + 1.3 * (0.5 + 0.5 * cos(6.283 * (vec3(0.0, 0.33, 0.67) + f * 1.3 + n * 0.15)))) , irid);
	float H = (h * near + fine * 0.02 * near) * bump * 0.0016; vec3 dx = dFdx(VERTEX), dy = dFdy(VERTEX); vec3 r1 = cross(dy, NORMAL), r2 = cross(NORMAL, dx); float dt = dot(dx, r1);
	vec3 g = sign(dt) * (dFdx(H) * r1 + dFdy(H) * r2); if (abs(dt) > 1e-12) NORMAL = normalize(abs(dt) * NORMAL - g);
	if (grain >= 0) NORMAL = normalize(NORMAL + (VIEW_MATRIX * MODEL_MATRIX * vec4(lean, 0.0)).xyz / max(length(MODEL_MATRIX[0].xyz), 0.001));
	c *= 1.0 + lift * (1.0 - gr) * (1.0 - wn);
	ALBEDO = min(c, vec3(0.9)); METALLIC = me; ROUGHNESS = clamp(r, 0.05, 1.0); CLEARCOAT = coat * (1.0 - wn); CLEARCOAT_ROUGHNESS = 0.08;
	// a little studio of its own to mirror, so metal never goes dead black in a dark corridor
	vec3 R = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz; float up = R.y * 0.5 + 0.5; float soft = mix(0.05, 0.5, r);
	vec3 room = mix(vec3(0.10, 0.045, 0.035), vec3(0.34, 0.42, 0.55), smoothstep(0.5 - soft, 0.5 + soft, up)) + vec3(1.0, 0.9, 0.78) * smoothstep(0.75 - soft * 0.5, 0.85 + soft * 0.4, R.x * 0.35 + up * 0.8) * (1.0 - r * 0.7);
	vec3 F = mix(vec3(0.04 + 0.05 * coat), c, me); F += (1.0 - F) * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0) * (1.0 - r);
	EMISSION = room * F * mirror * (1.0 + lift * (1.0 - wn)) + glow * power * ((pat == 11 || pat == 14) ? e : 1.0);
}
