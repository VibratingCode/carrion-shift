shader_type spatial;
render_mode diffuse_burley;
#include "res://shaders/coat.gdshaderinc"
#include "res://shaders/stuff.gdshaderinc"
uniform int coat = 0; // a finish painted on by hand
// A wall opens up only while it hides the marine (veil, worked out in game.gd), and only the part on the camera's side of him.
uniform vec3 tint : source_color = vec3(0.3);
uniform float flesh = 0.0;
uniform int style = 0; // 1 clean showroom, 2 yellow wallpaper, 5 car park, 6 pipe tunnel, 7 pool tile, 8 hotel, 9 party, 10 the red corridor
uniform float metal = 0.4;
uniform vec3 glow : source_color = vec3(0.0);
uniform float glow_power = 0.0;
global uniform vec3 eye;
global uniform vec3 hero;
global uniform float veil;
global uniform float storey; // floors on top of each other
global uniform vec4 reveal; // the one above opens round the stairs: where, how far, and from what height
varying vec3 wp; varying vec3 wn; varying float base;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; base = storey > 0.0 ? floor((NODE_POSITION_WORLD.y + 1.5) / storey) * storey : 0.0; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
float h3(vec3 p) { p = fract(p * 0.3183 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float n3(vec3 x) {
	vec3 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1,0,0)), f.x), mix(h3(i + vec3(0,1,0)), h3(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(h3(i + vec3(0,0,1)), h3(i + vec3(1,0,1)), f.x), mix(h3(i + vec3(0,1,1)), h3(i + vec3(1,1,1)), f.x), f.y), f.z);
}
void fragment() {
	if (wp.y > reveal.w && distance(wp.xz, reveal.xy) + (fract(sin(dot(floor(wp.xz * 5.0), vec2(12.9898, 78.233))) * 43758.5453) - 0.5) * 1.2 > reveal.z) discard;
	vec3 d = hero - eye; float t = dot(wp - eye, d) / dot(d, d);
	if (veil > 0.0 && t < 0.985 && t > 0.0 && wp.y > (storey > 0.0 ? min(0.12, hero.y - 0.9) : 0.12) && dot(wp.xz - hero.xz, normalize(eye.xz - hero.xz)) > 0.1) {
		float r = length(wp - eye - d * t);
		if (mix(1.0, smoothstep(1.2, 2.4, r), veil) < fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(0.067, 0.00584))))) discard;
	}
	vec3 at = wp; at.y -= base;
	float n = n3(at * 1.3) * 0.6 + n3(at * 5.0) * 0.4;
	float drip = n3(vec3(at.x * 5.0, at.y * 0.6, at.z * 5.0));
	vec3 c = tint * (0.55 + 0.75 * n); float rough = 0.45 + 0.4 * n;
	float rust = smoothstep(0.55, 0.75, drip) * smoothstep(2.4, 0.2, at.y) * (style == 0 ? 1.0 : 0.0);
	if (style == 1) { c = tint * (0.86 + 0.16 * n); rough = 0.6; }
	if (style == 2) {
		float u = abs(wn.x) > abs(wn.z) ? at.z : at.x; float v = at.y;
		float zig = abs(fract(u * 2.5) - 0.5) * 0.36; float band = fract((v + zig) * 3.2);
		c = tint * (0.8 + 0.25 * n) * mix(1.0, 0.74, smoothstep(0.42, 0.46, band) * smoothstep(0.62, 0.58, band)) * mix(1.0, 0.85, step(0.94, fract(u * 1.25)));
		c = mix(c, tint * vec3(0.45, 0.36, 0.3), smoothstep(0.55, 0.8, drip) * 0.75); if (v < 0.17) c = vec3(0.23, 0.17, 0.075); rough = 0.85;
	}
	float met = metal;
	if (style > 4) {
		float u = abs(wn.x) > abs(wn.z) ? at.z : at.x; float v = at.y; met = 0.0; bool up = abs(wn.y) > 0.7; vec2 q = up ? at.xz : vec2(u, v);
		if (style == 5) { // bare concrete, board marks, a painted band
			c = tint * (0.62 + 0.55 * n) * (0.94 + 0.06 * step(0.04, fract(v * 1.6))); rough = 0.9;
			float band = step(0.95, v) * step(v, 1.25) * smoothstep(0.32, 0.45, n3(at * 6.0) * 0.6 + n * 0.4);
			c = mix(c, step(0.5, fract((u + v) * 1.6)) > 0.5 ? vec3(0.62, 0.4, 0.02) : vec3(0.025), band * 0.92);
			c *= 1.0 - 0.6 * smoothstep(0.5, 0.75, drip) * smoothstep(0.0, 2.5, v); c *= mix(0.45, 1.0, smoothstep(0.0, 0.35, v));
		}
		if (style == 6) { // brick gone black with soot, rust running down it
			vec2 b = vec2(u * 3.6, v * 9.0); b.x += 0.5 * mod(floor(b.y), 2.0); vec2 e = abs(fract(b) - 0.5); float mortar = max(smoothstep(0.44, 0.48, e.x), smoothstep(0.36, 0.44, e.y));
			c = tint * (0.5 + 0.8 * h3(vec3(floor(b), 3.0))) * (0.6 + 0.6 * n); c = mix(c, vec3(0.075, 0.066, 0.06), mortar * 0.85); rough = 0.8;
			c = mix(c, vec3(0.16, 0.055, 0.014), smoothstep(0.52, 0.78, drip) * 0.75);
		}
		if (style == 7) { // white tile, one blue course
			vec2 g = fract(q * 4.0), e = min(g, 1.0 - g); float grout = 1.0 - smoothstep(0.02, 0.05, min(e.x, e.y)); float id = h3(vec3(floor(q * 4.0), 1.0));
			c = tint * (0.9 + 0.12 * id); if (!up && v > 1.25 && v < 1.5) c = vec3(0.02, 0.17, 0.3) * (0.7 + 0.6 * id); if (v < -0.02) c *= vec3(0.62, 0.92, 0.95);
			c = mix(c, vec3(0.32, 0.36, 0.34), grout); rough = mix(0.13, 0.7, grout); c = mix(c, vec3(0.2, 0.23, 0.13), smoothstep(0.66, 0.85, drip) * 0.35 * grout + smoothstep(0.7, 0.9, drip) * 0.14);
		}
		if (style == 8) { // panelling below, damask above
			if (v < 0.95 && !up) {
				vec2 p = vec2(fract(u) - 0.5, (v - 0.52) / 0.62); float in_ = max(abs(p.x) * 2.0 / 0.78, abs(p.y) * 2.0); float grain = n3(vec3(u * 3.0, v * 26.0, 1.0));
				c = vec3(0.13, 0.05, 0.022) * (0.6 + 0.7 * grain); c *= 1.0 - 0.6 * smoothstep(0.05, 0.0, abs(in_ - 1.0)); c *= in_ < 0.98 ? 1.2 : 0.85; rough = 0.32; if (v > 0.88) c = vec3(0.21, 0.085, 0.035) * (0.7 + 0.5 * grain);
			} else {
				vec2 p = vec2(u * 2.2, v * 1.6); p.x += 0.5 * mod(floor(p.y), 2.0); vec2 f2 = fract(p) - 0.5; float r = length(f2 * vec2(1.25, 1.0)); float a = atan(f2.x, f2.y);
				float leaf = smoothstep(0.02, -0.02, r - 0.27 - 0.13 * cos(a * 6.0) * (0.6 + 0.4 * cos(a))); float eye_ = smoothstep(0.02, -0.02, abs(r - 0.1) - 0.025);
				c = tint * (0.75 + 0.35 * n); c = mix(c, vec3(0.34, 0.2, 0.06) * (0.6 + 0.5 * n), leaf * (1.0 - eye_) * 0.8); rough = mix(0.85, 0.45, leaf); c *= 1.0 - 0.55 * smoothstep(0.55, 0.8, drip);
			}
		}
		if (style == 9) { // painted stripes and a string of flags that never ends
			float k = mod(floor(u * 1.0), 4.0); vec3 s = k < 0.5 ? vec3(0.68, 0.2, 0.22) : k < 1.5 ? vec3(0.74, 0.55, 0.14) : k < 2.5 ? vec3(0.16, 0.42, 0.56) : vec3(0.7, 0.64, 0.5);
			c = s * tint * (0.8 + 0.3 * n); rough = 0.6; float y0 = 2.12 - 0.16 * sin(3.14159 * fract(u * 0.5)); float t2 = fract(u * 3.0); float tri = step(v, y0) * step(y0 - 0.3 * (1.0 - abs(t2 - 0.5) * 2.0), v);
			float i = mod(floor(u * 3.0), 5.0); vec3 fl = i < 0.5 ? vec3(0.85, 0.05, 0.08) : i < 1.5 ? vec3(0.95, 0.7, 0.04) : i < 2.5 ? vec3(0.04, 0.4, 0.85) : i < 3.5 ? vec3(0.08, 0.6, 0.15) : vec3(0.85, 0.82, 0.76); if (!up) c = mix(c, fl, tri); if (!up && abs(v - y0) < 0.012) c = vec3(0.8);
			vec2 h2 = floor(vec2(u, v) * 3.0); vec2 hp = fract(vec2(u, v) * 3.0) - 0.5; float hand = step(0.93, h3(vec3(h2, 9.0))) * step(v, 1.5) * step(length(hp - 0.1) + 0.08 * n, 0.17); c = mix(c, vec3(0.16, 0.012, 0.01), hand); c *= mix(0.6, 1.0, smoothstep(0.0, 0.4, v));
		}
		if (style == 10) { // cream over green, a rail, and marks where people held on
			c = (v < 1.0 ? vec3(0.17, 0.25, 0.2) : tint) * (0.72 + 0.4 * n); if (abs(v - 1.0) < 0.05) c = vec3(0.12, 0.06, 0.03); rough = 0.5;
			float claw = smoothstep(0.62, 0.7, n3(vec3(u * 0.8, v * 14.0, 2.0))) * smoothstep(0.55, 0.7, n3(vec3(u * 0.5, 1.0, 7.0))) * step(0.5, v) * step(v, 1.7); c = mix(c, vec3(0.2, 0.012, 0.01), claw * 0.9); c *= 1.0 - 0.6 * smoothstep(0.55, 0.8, drip);
		}
	}
	c = mix(c, vec3(0.09, 0.035, 0.016), rust * 0.6);
	float f = flesh * smoothstep(0.45, 0.6, n3(at * 0.7 + 3.0) * 0.65 + n3(at * 2.6) * 0.35);
	c = mix(c, vec3(0.19, 0.014, 0.014) * (0.4 + n), f); rough = mix(rough, 0.25, f);
	if (wn.y > 0.7 && at.y > 2.2) { c = tint * (style == 0 ? 0.16 + 0.14 * n : style == 1 ? 0.4 + 0.1 * n : style == 2 ? 0.62 + 0.12 * n : style == 7 ? 0.5 + 0.08 * n : 0.3 + 0.1 * n); rough = 0.8; vec2 g = abs(fract(at.xz * 0.5) - 0.5); if (max(g.x, g.y) > 0.485) c *= 0.4; }
	if (coat == 0) { // the material under the paint
		vec3 aw = abs(wn); vec2 sq = aw.x >= aw.y && aw.x >= aw.z ? at.zy : aw.y >= aw.z ? at.zx : at.xy; sq.y *= aw.y >= max(aw.x, aw.z) ? 1.0 : -1.0;
		int s = style == 0 ? 2 : style == 2 ? 6 : style == 7 ? 10 : style == 8 ? (at.y < 0.95 ? 5 : 6) : style == 9 || style == 10 ? 2 : 7; vec4 s1 = texture(stuff, vec3(sq * (s == 6 ? 2.2 : 1.1), float(s))), s2 = texture(stuff, vec3(sq * 0.31 + 0.4, float(s == 6 || s == 10 ? 7 : s)));
		float k = (style == 1 ? 0.35 : style == 7 ? 0.5 : 0.9) * (1.0 - f * 0.6); vec2 sl = ((s1.xy - 0.5) * 1.1 + (s2.xy - 0.5) * 0.8) * k; if (aw.y < max(aw.x, aw.z)) sl.y = -sl.y;
		c *= mix(1.0, 0.45 + s1.z * 0.55 + s2.z * 0.45, 0.8 * k); rough = clamp(rough + (s1.w * 0.6 + s2.w * 0.4 - 0.6) * 0.5 * k, 0.05, 1.0);
		if (style == 0) { float chip = smoothstep(0.42, 0.34, s2.z) * smoothstep(0.35, 0.5, s2.w); c = mix(c, vec3(0.12, 0.075, 0.05) * (0.6 + n), chip * 0.8); rough = mix(rough, 0.8, chip); }
		NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(stuff_turn(aw, sl), 0.0)).xyz);
	}
	ALBEDO = c; ROUGHNESS = rough; METALLIC = met * (1.0 - f) * (1.0 - rust); EMISSION = glow * glow_power;
	if (coat > 0) {
		float high, pw = max(length(dFdx(at)), length(dFdy(at))); vec3 lit; vec2 q = abs(wn.y) > 0.7 ? at.xz : vec2(abs(wn.x) > abs(wn.z) ? at.z : at.x, at.y);
		ALBEDO = coat_wall(coat, q, abs(wn.y) > 0.7, pw, rough, high, met, lit); ROUGHNESS = rough; METALLIC = met; EMISSION = lit; NORMAL = coat_bump(VERTEX, NORMAL, high, pw);
	}
}
