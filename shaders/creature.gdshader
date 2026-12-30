shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Bone poses come from a baked texture, one row per animation frame, so hundreds of
// sculpted monsters animate on the GPU. INSTANCE_CUSTOM = frame, severed-part bits, flash, tint.
// Instance COLOR = wounds, hue, how far it has faded away, unused. Tint: >0 frozen, <0 burnt.
uniform sampler2D bones : filter_nearest, repeat_disable;
uniform int part[64];
uniform vec3 piv[64];
uniform float detail = 30.0;
uniform float cloth = 0.0; // 1: woven suit with rubber joints instead of skin, 2: cloth and leather
uniform vec3 blood : source_color = vec3(0.45, 0.01, 0.008);
uniform sampler2DArray skins : filter_linear_mipmap, repeat_enable; // slope xy, cavity, roughness
uniform bool lean = false; // on Low: what is painted is enough, nothing is worked out on top of it
uniform float layer = -1.0; // which sheet this creature's own skin is; below zero means none (suits)
uniform float tile = 2.0;
uniform vec4 eyes[14]; uniform vec3 gaze[14]; uniform int eye_n = 0; uniform bool lidded = false; // lidded: the eyes are round bodies of their own, and the lids are not painted as eye // centre and radius, and which way each one points
uniform int pupil = 0; // 0 round, 1 slit, 2 bar, 3 facets, 4 cuttlefish W, 5 pinprick, 6 split star
uniform vec3 iris_in : source_color = vec3(1.0, 0.8, 0.3); uniform vec3 iris_out : source_color = vec3(0.8, 0.2, 0.02); uniform vec3 white_of : source_color = vec3(0.8, 0.72, 0.6);
uniform float iris_r = 0.66; uniform float lamp = 1.6;
// A skin of its own, baked in Blender: which way it looks in the bind pose and how rough; colour and how deep in a crease.
uniform bool worn = false; uniform sampler2D worn_n : filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D worn_a : filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D worn_c : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
varying vec2 flat_uv;
varying vec4 stuff; varying vec3 bn; varying mat3 turn; // bone, muscle, cloth, bare
varying vec4 skin; varying vec4 inst; varying vec3 bind; varying vec3 stump; varying float gloss; varying float gone;
mat4 bone(int b, int f) {
	vec4 r0 = texelFetch(bones, ivec2(b * 3, f), 0), r1 = texelFetch(bones, ivec2(b * 3 + 1, f), 0), r2 = texelFetch(bones, ivec2(b * 3 + 2, f), 0);
	return transpose(mat4(r0, r1, r2, vec4(0.0, 0.0, 0.0, 1.0)));
}
bool cut(int b, int m) { return ((m >> part[b]) & 1) == 1; }
void vertex() {
	int b0 = int(UV.x + 0.5), b1 = int(UV.y + 0.5), f = int(INSTANCE_CUSTOM.x + 0.5), m = int(INSTANCE_CUSTOM.y + 0.5);
	bind = VERTEX; bn = NORMAL; stuff = CUSTOM1; turn = mat3(1.0);
	mat4 a = bone(b0, f), b = bone(b1, f);
	float w = UV2.x;
	stump = vec3(0.0);
	if (cut(b0, m)) {
		bool edge = !cut(b1, m);
		stump = vec3(1.0, edge ? 0.0 : 1.0, 0.0);
		VERTEX = (b * vec4(piv[max(b0, b1)], 1.0)).xyz;
		NORMAL = normalize(mat3(b) * NORMAL);
	} else {
		if (cut(b1, m)) w = 1.0;
		mat4 s = a * w + b * (1.0 - w); turn = mat3(MODELVIEW_MATRIX) * mat3(s);
		VERTEX = (s * vec4(VERTEX, 1.0)).xyz;
		NORMAL = normalize(mat3(s) * NORMAL);
	}
	skin = vec4(CUSTOM0.rgb * CUSTOM0.rgb, CUSTOM0.a);
	gloss = UV2.y; flat_uv = CUSTOM2.xy;
	inst = vec4(INSTANCE_CUSTOM.zw, COLOR.r, COLOR.g); gone = COLOR.b;
}
float h3(vec3 p) { p = fract(p * 0.3183 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float n3(vec3 x) {
	vec3 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1,0,0)), f.x), mix(h3(i + vec3(0,1,0)), h3(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(h3(i + vec3(0,0,1)), h3(i + vec3(1,0,1)), f.x), mix(h3(i + vec3(0,1,1)), h3(i + vec3(1,1,1)), f.x), f.y), f.z);
}
// One sheet laid on from three sides. Returns the push on the surface in xyz of the bind pose; cavity and roughness come back in extra.
vec3 lay(float l, vec3 p, vec3 dx, vec3 dy, vec3 w, float k, inout vec2 extra) {
	vec3 g = vec3(0.0); vec2 e = vec2(0.0);
	if (w.x > 0.12) { vec4 t = textureGrad(skins, vec3(p.yz, l), dx.yz, dy.yz); g.yz += (t.xy - 0.5) * w.x; e += (t.zw - 0.5) * w.x; }
	if (w.y > 0.12) { vec4 t = textureGrad(skins, vec3(p.zx, l), dx.zx, dy.zx); g.zx += (t.xy - 0.5) * w.y; e += (t.zw - 0.5) * w.y; }
	if (w.z > 0.12) { vec4 t = textureGrad(skins, vec3(p.yx, l), dx.yx, dy.yx); g.yx += (t.xy - 0.5) * w.z; e += (t.zw - 0.5) * w.z; }
	extra += e * k; return g * k;
}
// Draws one eyeball. q is where on it we are, seen from the front, -1 to 1. Colour, and how much it shines by itself.
vec4 eyeball(vec2 q, float sd) {
	float r = length(q), a = atan(q.y, q.x), aa = fwidth(r) + 0.01, ir = iris_r;
	float vein = smoothstep(0.1, 0.0, abs(n3(vec3(q * 5.0, sd)) - 0.5)) * smoothstep(ir, 1.0, r);
	vec3 c = mix(white_of, vec3(0.45, 0.02, 0.01), vein * 0.75 + smoothstep(0.75, 1.05, r) * 0.55);
	float in_ = smoothstep(ir + aa, ir - aa, r), k = r / ir, ray = 0.62 + 0.55 * n3(vec3(a * 7.0, k * 2.0, sd + 4.0)) * (0.6 + 0.4 * sin(a * 34.0));
	vec3 i = mix(iris_in, iris_out, smoothstep(0.25, 0.95, k)) * ray; i *= 1.0 - 0.85 * smoothstep(0.78, 1.0, k);
	float p;
	if (pupil == 0) p = r - 0.27;
	else if (pupil == 1) p = (abs(q.x) + 0.0) - 0.17 * sqrt(max(0.0, 1.0 - pow(q.y / (ir * 0.92), 2.0)));
	else if (pupil == 2) p = max(abs(q.y) - 0.15, abs(q.x) - ir * 0.72);
	else if (pupil == 3) { vec2 g = q * 5.0; g.x += 0.5 * mod(floor(g.y), 2.0); vec2 f = abs(fract(g) - 0.5); i *= 0.45 + 1.1 * smoothstep(0.5, 0.3, max(f.x, f.y)); p = r - 0.2; }
	else if (pupil == 4) p = abs(q.y - 0.16 * cos(q.x * 11.0)) - 0.11 + smoothstep(ir * 0.6, ir * 0.9, abs(q.x));
	else if (pupil == 5) p = r - 0.13;
	else p = r - 0.16 - 0.3 * pow(abs(cos(a * 2.0)), 10.0);
	float hole = smoothstep(-aa, aa, p); c = mix(c, i * hole, in_);
	return vec4(c, in_ * hole * lamp);
}
void fragment() {
	if (stump.x > 0.985) discard;
	float left = 1.0; // an old body is eaten away, thin places first
	if (gone > 0.0) { left = n3(bind * detail * 0.3 + 3.0) * 0.65 + n3(bind * detail) * 0.35 - gone * 1.05 + 0.02; if (left < 0.0) discard; }
	float px = length(fwidth(bind)) * detail;
	bool bare = lean && worn; bool hurt = inst.z > 0.02 || inst.y != 0.0 || stump.x > 0.02 || gone > 0.0;
	float n = bare && !hurt ? 0.5 : n3(bind * detail), fine = bare ? 0.5 : n3(bind * detail * 2.7);
	vec3 push = vec3(0.0); vec2 extra = vec2(0.0); float own = 0.0;
	vec4 wn = worn ? texture(worn_n, flat_uv) : vec4(0.0), wc = worn ? texture(worn_c, flat_uv) : vec4(0.0);
	if (worn && !lean) {
		vec3 q = bind * tile, dx = dFdx(q), dy = dFdy(q); float close = clamp(1.6 - length(dx) * 800.0, 0.0, 1.0); own = clamp(1.0 - stuff.x - stuff.y - stuff.z - stuff.w, 0.0, 1.0);
		if (close > 0.05) { // finer than any texture: only for a face right in front of yours
			vec3 a3 = abs(bn); float l = own > 0.5 ? max(layer, 0.0) : stuff.x > 0.5 ? 4.0 : stuff.y > 0.5 ? 3.0 : 5.0, g = close * 0.75 * (1.0 - stuff.w);
			if (a3.x > a3.y && a3.x > a3.z) { vec4 t = textureGrad(skins, vec3(q.zy * 5.3, l), dx.zy * 5.3, dy.zy * 5.3) - 0.5; push.zy += t.xy * g; extra += t.zw * g; }
			else if (a3.y > a3.z) { vec4 t = textureGrad(skins, vec3(q.xz * 5.3, l), dx.xz * 5.3, dy.xz * 5.3) - 0.5; push.xz += t.xy * g; extra += t.zw * g; }
			else { vec4 t = textureGrad(skins, vec3(q.xy * 5.3, l), dx.xy * 5.3, dy.xy * 5.3) - 0.5; push.xy += t.xy * g; extra += t.zw * g; }
		}
	} else if (!worn && layer > -0.5) {
		vec3 q = bind * tile, dx = dFdx(q), dy = dFdy(q), w3 = pow(abs(normalize(bn)), vec3(5.0)); w3 /= w3.x + w3.y + w3.z; w3 *= step(vec3(0.12), w3); w3 /= w3.x + w3.y + w3.z;
		vec4 k = smoothstep(vec4(0.38), vec4(0.62), stuff + (n - 0.5) * 0.25 * step(0.03, stuff)); own = clamp(1.0 - k.x - k.y - k.z - k.w, 0.0, 1.0);
		if (own > 0.06) push += lay(layer, q, dx, dy, w3, own, extra);
		float close = clamp(1.6 - length(dx) * 700.0, 0.0, 1.0); // pores within the folds, once you are near enough to see them
		if (close > 0.05) { // one side only, this fine nobody sees the seam
			float l = own > 0.5 ? layer : k.x > 0.5 ? 4.0 : k.y > 0.5 ? 3.0 : 5.0, g = close * 0.55 * (1.0 - k.w); vec3 a3 = abs(bn);
			if (a3.x > a3.y && a3.x > a3.z) { vec4 t = textureGrad(skins, vec3(q.zy * 3.7, l), dx.zy * 3.7, dy.zy * 3.7) - 0.5; push.zy += t.xy * g; extra += t.zw * g; }
			else if (a3.y > a3.z) { vec4 t = textureGrad(skins, vec3(q.xz * 3.7, l), dx.xz * 3.7, dy.xz * 3.7) - 0.5; push.xz += t.xy * g; extra += t.zw * g; }
			else { vec4 t = textureGrad(skins, vec3(q.xy * 3.7, l), dx.xy * 3.7, dy.xy * 3.7) - 0.5; push.xy += t.xy * g; extra += t.zw * g; }
		}
		if (k.x > 0.06) push += lay(4.0, q * 1.4, dx * 1.4, dy * 1.4, w3, k.x, extra);
		if (k.y > 0.06) push += lay(3.0, q * 1.2, dx * 1.2, dy * 1.2, w3, k.y, extra);
		if (k.z > 0.06) push += lay(5.0, q * 1.5, dx * 1.5, dy * 1.5, w3, k.z, extra);
	}
	vec3 c = skin.rgb * mix(1.0, 0.72 + 0.56 * n, clamp(1.4 - px, 0.0, 1.0) * (layer > -0.5 ? 0.55 : 1.0)) * (1.0 + extra.x * 2.3);
	c = mix(c, c * vec3(1.12, 0.86, 0.84), clamp(-extra.x * 2.4, 0.0, 1.0) * own * (1.0 - skin.a)); // creases hold blood
	if (worn) c = wc.rgb * (1.0 + extra.x * 1.2) * 1.05;
	c = mix(c, c.gbr, inst.w * 0.35) * 0.72;
	float rough = mix(0.82, 0.2, gloss) + (fine - 0.5) * 0.16 + extra.y * 0.55 - extra.x * 0.12;
	if (worn) rough = wn.a + extra.y * 0.4;
	// wounds spread through noise as health drops
	float wound = inst.z > 0.02 ? smoothstep(0.03, 0.1, inst.z * 1.1 - n3(bind * detail * 0.22 + 7.0)) : 0.0;
	c = mix(c, blood * (0.3 + 0.8 * n), wound * 0.9); rough = mix(rough, 0.14, wound);
	float st = smoothstep(0.02, 0.3, stump.x);
	c = mix(c, mix(blood, vec3(0.5, 0.36, 0.25), smoothstep(0.82, 0.95, stump.x)) * (0.5 + n), st); rough = mix(rough, 0.12, st);
	float shine = 1.0; vec3 lit = vec3(0.0); bool ball = false;
	for (int i = 0; i < eye_n; i++) {
		vec3 d = bind - eyes[i].xyz; float r = eyes[i].w, l = length(d);
		if (l > r * 2.1) continue;
		if (l < r * (lidded ? 1.03 : 1.16)) { // on the ball: it looks a little towards whoever is watching
			vec3 to = normalize(transpose(turn) * VIEW), f = normalize(gaze[i] + to * 0.7 * step(0.0, dot(to, gaze[i]))), rt = normalize(cross(vec3(0.0, 1.0, 0.0), f)), u = d / l;
			vec4 e = eyeball(vec2(dot(u, rt), dot(u, cross(f, rt))) + step(dot(u, f), 0.0) * 2.0, float(i) * 3.7);
			float keep = 1.0 - st; c = mix(c, e.rgb, keep); lit = e.rgb * e.a * keep; rough = mix(rough, 0.07, keep); shine = 0.0; ball = st < 0.5; push = u; extra = vec2(0.0); break;
		}
		float ring = smoothstep(r * 1.9, r * 1.16, l); c *= 1.0 - 0.88 * ring; shine = min(shine, 1.0 - smoothstep(r * 2.1, r * 1.7, l)); // dark wet lids so the ball stands out
	}
	c = mix(c, blood * 0.35, gone > 0.0 ? smoothstep(0.14, 0.0, left) : 0.0);
	float ice = max(inst.y, 0.0), burn = max(-inst.y, 0.0);
	c = mix(c, vec3(0.34, 0.6, 0.78) * (0.6 + 0.7 * n), ice * 0.85); rough = mix(rough, 0.08, ice);
	c = mix(c, vec3(0.012, 0.01, 0.009), burn * 0.94); rough = mix(rough, 0.8, burn);
	ALBEDO = c; ROUGHNESS = clamp(rough, 0.06, 1.0); SPECULAR = 0.55;
	if (worn) { AO = mix(1.0, 0.35 + 0.65 * smoothstep(0.0, 0.75, texture(worn_a, flat_uv).r), 1.0 - wound); AO_LIGHT_AFFECT = 0.25; }
	float h = worn ? wound * n * 0.006 : (n * 0.7 + fine * 0.3) * 0.011 * clamp(1.6 - px, 0.0, 1.0) * (30.0 / detail) * (layer > -0.5 ? 0.3 : 1.0);
	if (cloth > 0.0 && !bare) {
		float rub = smoothstep(0.3, 0.45, gloss); vec3 k = bind * 330.0; float near = clamp(1.5 - length(fwidth(k)) * 0.5, 0.0, 1.0);
		float weave = sin(k.x + k.z + k.y) * sin(k.y - k.x + k.z); float rib = pow(abs(sin(bind.y * 230.0)), 0.6); float far = clamp(1.5 - length(fwidth(bind)) * 200.0, 0.0, 1.0);
		if (cloth > 1.5) { rub = smoothstep(0.3, 0.45, gloss); rib = 0.55 + 0.45 * n3(bind * 260.0); k = bind * 1500.0; near = clamp(1.3 - length(fwidth(k)) * 0.6, 0.0, 1.0); weave = (sin(k.x + k.z + k.y) * sin(k.y - k.x + k.z)) * 0.7 + (n3(bind * 420.0) - 0.5) * 0.6; } // the crew wear leather, not rubber
		h = mix(weave * 0.0006 * near + n3(bind * vec3(9.0, 26.0, 9.0)) * 0.012, rib * 0.0035 * far, rub);
		ALBEDO *= mix(0.86 + 0.24 * weave * near, 0.45 + 0.75 * rib * far, rub);
	}
	vec3 sx = dFdx(VERTEX), sy = dFdy(VERTEX), r1 = cross(sy, NORMAL), r2 = cross(NORMAL, sx);
	float det = dot(sx, r1);
	NORMAL = normalize(abs(det) * NORMAL - sign(det) * (dFdx(h) * r1 + dFdy(h) * r2));
	if (worn && !ball) { vec3 b3 = normalize(bn), k3 = normalize(wn.xyz * 2.0 - 1.0); k3 = normalize(k3 + (push - b3 * dot(push, b3))); vec3 own_n = normalize(turn * k3); NORMAL = normalize(mix(own_n, NORMAL, clamp(st + ice * 0.7 + wound * 0.35, 0.0, 1.0))); }
	else if (ball) NORMAL = normalize(turn * push);
	else if (layer > -0.5) { vec3 b3 = normalize(bn); push -= b3 * dot(push, b3); NORMAL = normalize(NORMAL + turn * push * (1.7 / max(length(turn * b3), 0.001)) * (1.0 - st) * (1.0 - ice * 0.7)); }
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float ember = burn <= 0.0 ? 0.0 : burn * 0.5 * smoothstep(0.68, 0.95, n3(bind * detail * 0.35 + vec3(0.0, -TIME * 0.4, 0.0)));
	EMISSION = (skin.rgb * skin.a * 3.2 * shine + lit) * (1.0 - ice) * (1.0 - burn) * (1.0 - st) + rim * vec3(0.05, 0.035, 0.035) + vec3(1.0, 0.75, 0.6) * inst.x * 0.12 + vec3(1.6, 0.35, 0.03) * ember + ice * rim * vec3(0.2, 0.5, 0.8);
}
