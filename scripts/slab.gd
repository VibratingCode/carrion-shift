class_name Slab extends Button
## Every button, slider and switch in the menus: a cut steel plate that floods with blood when you land on it.
const LIB := "
global uniform vec3 bloodc; global uniform vec3 bloodd;
float h2(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float h1(float x) { return fract(sin(x * 127.1) * 43758.5453); }
float n1(float x) { float i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(h1(i), h1(i + 1.0), f); }
float n2(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 x) { return n2(x) * 0.5 + n2(x * 2.1 + 7.0) * 0.27 + n2(x * 4.3 + 19.0) * 0.15 + n2(x * 8.7 + 3.0) * 0.08; }
vec3 gore(vec3 c) { return pow(clamp(c * 3.0, 0.0, 1.0), vec3(0.4545)); }
vec3 steel(vec2 p) { float g = fbm(p * 0.012); float s = n2(vec2(p.x * 0.012 + p.y * 0.3, p.y * 1.3)) * 0.5 + n2(vec2(p.x * 0.05, p.y * 2.3)) * 0.5; float r = smoothstep(0.52, 0.72, fbm(p * 0.02 + 40.0)); vec3 c = vec3(0.105, 0.098, 0.1) * (0.7 + 0.5 * g + 0.22 * s); return mix(c, vec3(0.17, 0.08, 0.045) * (0.6 + 0.7 * n2(p * 0.4)), r * 0.65); }
"
const BUTTON := "shader_type canvas_item;" + LIB + "
uniform vec2 size = vec2(400.0, 60.0); uniform float flood = 0.0; uniform float hit = 0.0; uniform float sd = 0.0; uniform float lock = 0.0; uniform float fill = -1.0; uniform float on = 0.0;
void fragment() {
	vec2 p = UV * size; float cut = 14.0; float e = min(min(p.x, size.x - p.x), min(p.y, size.y - p.y));
	e = min(e, (p.x + size.y - p.y - cut) * 0.7071); e = min(e, (size.x - p.x + p.y - cut) * 0.7071);
	vec3 c = steel(p + sd * 900.0); float top = smoothstep(3.0, 0.0, e);
	c += top * (p.y < size.y * 0.5 ? 0.13 : -0.05);
	if (fill >= 0.0) { float x0 = size.x * 0.46, w = size.x * 0.4; vec2 b = p - vec2(x0, size.y * 0.5); float in_ = step(0.0, b.x) * step(b.x, w) * step(abs(b.y), 7.0); float k = b.x / w; float wave = fill + 0.006 * sin(p.y * 0.9 + TIME * 4.0); c = mix(c, k < wave ? mix(gore(bloodc), vec3(0.93, 0.88, 0.81), smoothstep(0.012, 0.0, abs(k - wave)) + 0.25 * smoothstep(-2.0, -6.0, b.y)) : vec3(0.02), in_); }
	float x = p.x / size.x; float front = flood * 1.25 - 0.12 - 0.13 * n1(p.y * 0.09 + sd * 30.0) - 0.05 * n1(p.y * 0.33 + TIME * 0.6);
	float w = smoothstep(front, front - 0.012, x) * step(0.01, flood); float rim = smoothstep(0.035, 0.0, abs(x - front + 0.01)) * w;
	vec3 wet = mix(gore(bloodd), gore(bloodc), 0.45 + 0.75 * fbm(p * vec2(0.012, 0.045) - vec2(TIME * 0.12, 0.0) + sd * 9.0));
	float shine = smoothstep(0.6, 0.78, fbm(p * vec2(0.02, 0.09) + vec2(TIME * 0.1, sd * 5.0))) * 0.16;
	bool bar = fill >= 0.0 && p.x > size.x * 0.455 && p.x < size.x * 0.865 && abs(p.y - size.y * 0.5) < 9.0;
	if (!bar) c = mix(c, wet * (1.0 - 0.35 * UV.y) + shine + rim * 0.22, w * 0.93);
	c = mix(c, vec3(0.93, 0.88, 0.81), smoothstep(2.6, 1.4, e) * max(flood, on * 0.7));
	if (lock > 0.0) { float s = step(0.5, fract((p.x + p.y) / 46.0)); c = mix(c * 0.55, mix(vec3(0.03), vec3(0.42, 0.3, 0.03), s), 0.16 + 0.55 * step(size.x - 12.0, p.x)); }
	c += hit * vec3(0.7, 0.6, 0.5);
	COLOR = vec4(c, smoothstep(0.0, 1.2, e) * 0.97 * COLOR.a);
}"
const PLATE := "shader_type canvas_item;" + LIB + "
uniform vec2 size = vec2(900.0, 700.0); uniform float drip = 1.0; uniform float solid = 0.9;
void fragment() {
	vec2 p = UV * size; float cut = 34.0; float e = min(min(p.x, size.x - p.x), min(p.y, size.y - p.y)); e = min(e, (p.x + p.y - cut) * 0.7071); e = min(e, (size.x - p.x + size.y - p.y - cut) * 0.7071);
	vec3 c = steel(p * 0.8 + 300.0) * 0.62; c *= 0.75 + 0.35 * fbm(p * 0.004); vec2 g = abs(fract(p / vec2(300.0, 240.0)) - 0.5) * vec2(300.0, 240.0); float seam = min(150.0 - g.x, 120.0 - g.y);
	c *= 1.0 - 0.0 * seam; c += smoothstep(4.0, 0.0, e) * 0.12; c -= smoothstep(10.0, 5.0, e) * 0.03;
	vec2 q = min(p, size - p); vec2 rv = q - vec2(24.0, 24.0); if (q.x < 60.0 && q.y < 60.0) rv = q - vec2(46.0, 22.0); float r = length(rv); c = mix(c, vec3(0.3, 0.27, 0.25) * (0.5 + 0.5 * smoothstep(5.0, -5.0, rv.y)), smoothstep(7.0, 5.5, r));
	float col = floor(p.x / 9.0); float len = pow(n1(p.x * 0.035 + 5.0), 5.0) * 260.0 * drip * (0.85 + 0.15 * sin(TIME * 0.2 + col * 0.05)); float d = smoothstep(len + 3.0, len - 3.0, p.y - 2.0) * step(8.0, len);
	float edge = n1(p.x * 0.05) * 16.0 * drip; d = max(d, smoothstep(edge + 2.0, edge - 2.0, p.y));
	c = mix(c, mix(gore(bloodd), gore(bloodc), 0.35 + 0.5 * n2(p * 0.05)) * 0.8, d * 0.9);
	COLOR = vec4(c, smoothstep(0.0, 1.5, e) * solid * COLOR.a);
}"
const LOGO := "shader_type canvas_item;" + LIB + "
varying vec2 at; void vertex() { at = VERTEX; }
void fragment() { float a = COLOR.a; float y = at.y / 170.0; float n = fbm(at * vec2(0.012, 0.006) - vec2(0.0, TIME * 0.05)); float run = smoothstep(0.5, 0.72, n2(vec2(at.x * 0.07, at.y * 0.012 - TIME * 0.16)));
	vec3 c = mix(gore(bloodd), gore(bloodc), 0.35 + 0.8 * n) * (1.12 - 0.35 * y); c += vec3(0.25, 0.2, 0.19) * run * 0.55; c = mix(c, vec3(0.05, 0.045, 0.045), smoothstep(0.62, 0.7, fbm(at * 0.05 + 11.0)) * 0.55);
	COLOR = vec4(c, a); }"
const DRIPS := "shader_type canvas_item;" + LIB + "
uniform vec2 size = vec2(600.0, 200.0);
void fragment() { vec2 p = UV * size; float a = 0.0; float hi = 0.0;
	for (int k = 0; k < 3; k++) { float W = 21.0 + float(k) * 16.0; float i = floor(p.x / W + float(k) * 0.37); float r = h1(i + float(k) * 71.0); if (r < 0.5) continue; float cx = (i - float(k) * 0.37 + 0.5) * W; float s = 0.05 + 0.09 * h1(i + 9.0); float t = fract(TIME * s + r * 7.0); float len = size.y * (0.12 + 0.5 * h1(i + 3.0)) * smoothstep(0.0, 0.7, t); float w = (2.0 + 2.6 * h1(i + 5.0)); float dx = abs(p.x - cx); float body = smoothstep(w, w - 1.3, dx + p.y / size.y * 1.5) * step(p.y, len); float bead = smoothstep(w * 1.5, w * 1.5 - 1.4, length(vec2(p.x - cx, (p.y - len) * 0.72))); float fall = smoothstep(0.72, 1.0, t); float drop_ = smoothstep(w * 1.2, w * 1.2 - 1.3, length(vec2(p.x - cx, (p.y - len - fall * fall * size.y) * 0.6))) * step(0.72, t); float m = max(max(body, bead), drop_); a = max(a, m); hi = max(hi, m * smoothstep(1.4, 0.0, abs(p.x - cx + w * 0.4))); }
	COLOR = vec4(mix(gore(bloodd), gore(bloodc), 0.6) + hi * 0.22, a * COLOR.a); }"
const SPLAT := "shader_type canvas_item;" + LIB + "
global uniform vec3 ichorc; global uniform vec3 ichord; uniform float level = 2.0;
float blob(vec2 q, float sd) { float a = atan(q.y, q.x), r = length(q); float lobes = 0.42 + 0.16 * n1(a * 2.6 + sd * 10.0 + 20.0) + 0.22 * pow(n1(a * 7.0 + sd * 31.0 + 50.0), 3.0); float m = smoothstep(lobes, lobes - 0.05, r); for (int i = 0; i < 26; i++) { float k = float(i) + sd * 40.0; float an = h1(k) * 6.283, d = 0.5 + 0.45 * h1(k + 7.0); m = max(m, smoothstep(0.0, -0.015, length(q - vec2(cos(an), sin(an)) * d) - 0.015 - 0.045 * h1(k + 3.0))); } return m; }
void fragment() { vec2 q = (UV - 0.5) * 2.0; vec3 c = steel(UV * 420.0) * 1.5; float k = 0.55 + 0.35 * level;
	float a = blob((q - vec2(-0.12, -0.12)) / k * 1.12, 0.3), b = level < 0.5 ? 0.0 : blob((q - vec2(0.55, 0.58)) / k * 2.3, 0.7); float w = fbm(q * 4.0 + TIME * 0.05);
	c = mix(c, mix(gore(ichorc), gore(ichord), w), b); c = mix(c, mix(gore(bloodc), gore(bloodd), smoothstep(0.35, 0.75, w)), a); float s = smoothstep(0.62, 0.7, fbm(q * vec2(3.0, 5.0) + 3.0 + TIME * 0.04)); c += s * max(a, b) * 0.35;
	float e = min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y)); c = mix(vec3(0.02), c, smoothstep(0.0, 0.012, e)); COLOR = vec4(c, 1.0); }"
const ROOM := "shader_type canvas_item;" + LIB + "
uniform vec2 size = vec2(1600.0, 900.0);
void fragment() { vec2 p = UV * size; float sway = sin(TIME * 0.7) * 26.0 + sin(TIME * 0.31) * 12.0; vec2 lamp = vec2(size.x * 0.27 + sway, -30.0); vec2 d = p - lamp; float ang = abs(d.x - sway * d.y / 700.0) / max(d.y, 1.0); float cone = smoothstep(0.62, 0.12, ang) * smoothstep(1000.0, 60.0, d.y);
	float fl = 0.93 + 0.07 * n1(TIME * 9.0) - 0.35 * step(0.985, n1(TIME * 1.7)); float floor_ = smoothstep(size.y * 0.69, size.y * 0.695, p.y);
	vec2 w = p / vec2(260.0, 208.0); vec2 g = abs(fract(w) - 0.5); float seam = smoothstep(0.485, 0.497, max(g.x * 1.0, g.y)); vec3 c = steel(p * 0.7) * (0.75 + 0.3 * h2(floor(w))); c *= 1.0 - 0.6 * seam;
	vec2 rv = (abs(fract(w) - 0.5) - vec2(0.455, 0.445)) * vec2(260.0, 208.0); c += smoothstep(5.0, 3.0, length(rv)) * 0.07;
	vec2 fp = vec2((p.x - size.x * 0.27) / (p.y - size.y * 0.55) * 220.0, 60000.0 / (p.y - size.y * 0.55)); vec3 fc = steel(fp * 1.7 + 77.0) * 0.8; float tl = smoothstep(0.47, 0.5, max(abs(fract(fp.x / 150.0) - 0.5), abs(fract(fp.y / 110.0) - 0.5))); fc *= 1.0 - 0.6 * tl; float pool = smoothstep(0.52, 0.6, fbm(fp * 0.011 + 3.0)); fc = mix(fc, gore(bloodd) * 0.9, pool * 0.9); fc += pool * 0.12 * smoothstep(0.55, 0.75, fbm(fp * 0.03 + TIME * 0.03)); c = mix(c, fc, floor_);
	float haz = step(size.y * 0.665, p.y) * step(p.y, size.y * 0.69); c = mix(c, mix(vec3(0.03), vec3(0.42, 0.29, 0.04), step(0.5, fract((p.x + p.y) / 52.0))) * (0.5 + 0.6 * fbm(p * 0.03)), haz);
	float s = pow(n1(p.x * 0.021 + 90.0), 6.0) * 420.0; c = mix(c, gore(bloodd) * 0.7, smoothstep(s + 4.0, s - 4.0, p.y) * 0.75 * (1.0 - floor_));
	float lit = 0.32 + 2.3 * cone * fl; c *= lit * vec3(1.06, 0.97, 0.86); c += cone * fl * vec3(0.05, 0.043, 0.03); float dust = smoothstep(0.993, 1.0, h2(floor((p + vec2(TIME * 7.0, TIME * 11.0)) / 3.0))) * cone; c += dust * 0.16;
	float v = length((UV - 0.5) * vec2(1.1, 1.0)); COLOR = vec4(c * (1.0 - 0.75 * smoothstep(0.35, 0.8, v)), 1.0); }"
static var shaders := {}
static func skin(code: String) -> ShaderMaterial:
	if not shaders.has(code): var s := Shader.new(); s.code = code; shaders[code] = s
	var m := ShaderMaterial.new(); m.shader = shaders[code]; return m
## A rectangle painted by one of the shaders above; it always knows its own size.
static func pane(code: String, full := false) -> ColorRect:
	var r := ColorRect.new(); r.material = skin(code); r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.resized.connect(func() -> void: r.material.set_shader_parameter("size", r.size))
	if full: r.set_anchors_preset(PRESET_FULL_RECT)
	return r
var bg: ColorRect
var cap := Label.new()
var val := Label.new()
var f := 0.0
var hit := 0.0
var seen := false
var inset := 26.0
var slip := 14.0 # how far the words move over when it lights up
var step := Callable() # (direction) for switches and sliders
var slide := false
var level := 0.0
var quiet := false
var tone := "ui_ok"
func _init(t := "", size_ := 26, h := 58.0) -> void:
	for s in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]: add_theme_stylebox_override(s, StyleBoxEmpty.new())
	custom_minimum_size.y = h; bg = pane(BUTTON, true); bg.show_behind_parent = true; bg.material.set_shader_parameter("sd", randf()); add_child(bg)
	for a: Label in [cap, val]: a.set_anchors_preset(PRESET_FULL_RECT); a.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; a.mouse_filter = Control.MOUSE_FILTER_IGNORE; a.add_theme_font_size_override("font_size", size_); add_child(a)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; val.offset_right = -24; cap.text = t; cap.offset_left = inset
	focus_entered.connect(func() -> void: if not quiet: Sfx.play("it_ui_move", -12, 1, .02))
	mouse_entered.connect(func() -> void: if not disabled and focus_mode != FOCUS_NONE: grab_focus())
	pressed.connect(func() -> void: hit = 1.0; Sfx.play("it_" + tone, -7))
func _process(d: float) -> void:
	if not is_visible_in_tree(): return
	var want := 1.0 if has_focus() or is_hovered() and focus_mode == FOCUS_NONE else 0.0; f = lerpf(f, want, 1 - exp(-d * (13 if want > f else 8))); hit = maxf(0, hit - d * 5)
	if absf(f - want) < .003: f = want
	bg.material.set_shader_parameter("flood", f); bg.material.set_shader_parameter("hit", hit * .5); cap.offset_left = inset + slip * f
	if slide: bg.material.set_shader_parameter("fill", level)
func _gui_input(e: InputEvent) -> void:
	if not step.is_valid(): return
	for q in [["ui_left", -1], ["ui_right", 1]]:
		if e.is_action_pressed(q[0], true): step.call(q[1]); hit = .4; Sfx.play("it_ui_tick", -10, 1 + level * .5 if slide else 1.0, .02); accept_event()
	if slide and (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT or e is InputEventMouseMotion and e.button_mask & 1):
		var x := clampf((e.position.x - size.x * .46) / (size.x * .4), 0, 1); step.call(x); accept_event()
