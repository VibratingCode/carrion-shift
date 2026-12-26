class_name Relics
## Artifacts, turrets and armour: the things that are not held.
static func build(n: Node3D, id: String) -> void:
	match id:
		"clock": clock(n)
		"heart": heart(n)
		"eye": eye(n)
		"nailer": nailer(n)
		"coil": coil(n)
		"butcher": butcher(n)
		"bulwark": bulwark(n)
		"carapace": carapace(n)
		"echo": echo(n)
		"thread": thread(n)
		"bell": bell(n)
		"lantern": lantern(n)
		"undertaker": undertaker(n)
		"boiler": boiler(n)
		"magpie": magpie(n)
static func gear(r: float, teeth: int, w: float) -> ArrayMesh:
	var o := []
	for i in teeth: var b := TAU / teeth; for q in [[0.0, 0.0], [.18, 1.0], [.42, 1.0], [.6, 0.0]]: o.append(Vector2.from_angle((i + q[0]) * b) * (r * (.86 + .14 * q[1])))
	return Forge.plate(o, w, .003)
# ---------------------------------------------------------------- artifacts (about 0.35 across, facing +z)
static func clock(n: Node3D) -> void:
	Forge.put(n, Forge.lathe([[-.05, 0], [-.05, .13], [-.035, .16], [.02, .168], [.035, .16], [.035, .145], [.0, .142], [.0, 0]], 64), "gold"); Forge.put(n, Forge.lathe([[.0, 0], [.0, .141], [.002, .141], [.002, 0]], 64), "obsidian")
	for i in 12: var a := i * TAU / 12; Forge.put(n, Forge.box(.006 if i % 3 else .01, .022 if i % 3 else .034, .006, .002), "g_amber" if i % 3 == 0 else "ivory", Vector3(sin(a) * .122, cos(a) * .122, .006), Vector3(0, 0, -a))
	for q in [["G0", .055, 18, Vector3(-.035, .02, .008), "brass"], ["G1", .036, 12, Vector3(.052, .034, .012), "copper"], ["G2", .045, 15, Vector3(.02, -.055, .01), "chrome"]]: var h := Forge.hub(n, q[0], q[3]); Forge.put(h, gear(q[1], q[2], .008), q[4], Vector3(), Vector3(0, PI / 2, 0)); Forge.put(h, Forge.ball(.008, Vector3(1, 1, .5), 14), "red", Vector3(0, 0, .006)); for k in 4: Forge.put(h, Forge.lathe([[.0045, .0], [.0045, q[1] * .2], [.006, .0]], 14), "black", Vector3(cos(k * PI / 2) * q[1] * .5, sin(k * PI / 2) * q[1] * .5, 0))
	Forge.put(Forge.hub(n, "Hour", Vector3(0, 0, .022)), Forge.plate([[-.012, -.015], [.012, -.015], [.007, .05], [.014, .056], [0, .08], [-.014, .056], [-.007, .05]], .004, .001), "black", Vector3(), Vector3(0, PI / 2, 0)); Forge.put(Forge.hub(n, "Minute", Vector3(0, 0, .027)), Forge.plate([[-.008, -.02], [.008, -.02], [.004, .1], [0, .125], [-.004, .1]], .004, .001), "g_white", Vector3(), Vector3(0, PI / 2, 0))
	Forge.put(n, Forge.grid(12, 48, func(u: float, v: float) -> Vector3: return Vector3(cos(v * TAU) * sin(u * PI / 2) * .147, sin(v * TAU) * sin(u * PI / 2) * .147, .033 + .02 * cos(u * PI / 2))), Forge.glass(Color(.9, .9, 1), .1)); Forge.put(n, Forge.lathe([[0, .018], [.02, .018], [.03, .03], [.05, .03], [.055, .02], [.055, 0]], 24), "gold", Vector3(0, .16, -.01), Vector3(-PI / 2, 0, 0)); Forge.put(n, Forge.ring(.035, .006, 30), "gold", Vector3(0, .24, -.01))
	var c := Forge.hub(n, "Chain", Vector3(0, .27, -.01)); for i in 9: Forge.put(c, Forge.ring(.012, .003, 16), "gold", Vector3(sin(i * .5) * .05, i * .02, -i * .012), Vector3(0, PI / 2 * (i % 2), .4)).scale = Vector3(1, 1.4, 1)
static func heart(n: Node3D) -> void:
	var b := Forge.hub(n, "Beat"); Forge.put(b, Forge.grid(44, 60, func(u: float, v: float) -> Vector3: var d := Vector3(cos(v * TAU) * sin(u * PI), sin(v * TAU) * sin(u * PI), -cos(u * PI)); var w := .115 * (1 + .18 * d.y + .16 * absf(d.x) * maxf(0, d.y) - .2 * maxf(0, -d.y) * absf(d.x)); return Vector3(d.x * w * 1.02, d.y * w * 1.25 - .02 * absf(d.x), d.z * w * .85) + d * .006 * sin(d.x * 19 + d.y * 13)), "flesh")
	for i in 7: var a := -1.5 + i * .5; Forge.put(b, Forge.sweep([Vector3(sin(a) * .04, .12, .05), Vector3(sin(a) * .118, .02, cos(a) * .1), Vector3(sin(a * 1.3) * .07, -.08, cos(a * 1.3) * .075), Vector3(0, -.145, .01)], func(t: float) -> float: return .008 * (1.1 - t) + .001, 8, 40), "g_blood" if i % 2 else "gut")
	for q in [[Vector3(.0, .1, 0), Vector3(.02, .2, .0), Vector3(.1, .24, -.02), .034], [Vector3(-.04, .1, 0), Vector3(-.07, .2, .02), Vector3(-.13, .21, .05), .025], [Vector3(.05, .09, .02), Vector3(.1, .14, .05), Vector3(.16, .13, .05), .02]]: Forge.put(b, Forge.sweep([q[0], q[1], q[2]], q[3], 18, 26), "gut"); Forge.put(b, Forge.ring(q[3], .006, 24), "flesh", q[2], Vector3(0, PI / 2, 0))
	for i in 5: var a := i * TAU / 5; Forge.put(n, Forge.sweep([Vector3(0, -.21, 0), Vector3(cos(a) * .13, -.13, sin(a) * .11), Vector3(cos(a) * .175, .0, sin(a) * .15), Vector3(cos(a) * .12, .13, sin(a) * .1), Vector3(cos(a) * .075, .165, sin(a) * .06)], .0075, 12, 44), "rust"); Forge.put(n, Forge.horn(Vector3(cos(a) * .172, .0, sin(a) * .148), Vector3(cos(a) * .2, .0, sin(a) * .175), Vector3(cos(a) * .225, .015, sin(a) * .2), .01), "steel")
	Forge.put(n, Forge.vase([[0, .002], [.02, .03], [.05, .018], [.09, .004]], 20, 24), "rust", Vector3(0, -.19, 0), Vector3(PI / 2, 0, 0))
static func eye(n: Node3D) -> void:
	var b := Forge.hub(n, "Ball"); Forge.put(b, Forge.ball(.12, Vector3.ONE, 60), "ivory"); for i in 14: var a := i * 2.4; Forge.put(b, Forge.sweep([Vector3(cos(a) * .035, sin(a) * .035, -.116), Vector3(cos(a + .3) * .1, sin(a + .3) * .1, -.068), Vector3(cos(a + .1) * .118, sin(a + .1) * .118, .025), Vector3(cos(a + .4) * .09, sin(a + .4) * .09, .081)], func(t: float) -> float: return .0035 * (1.2 - t), 6, 24), "red")
	Forge.put(b, Forge.grid(10, 60, func(u: float, v: float) -> Vector3: var r := .022 + u * .042; return Vector3(cos(v * TAU) * r, sin(v * TAU) * r, sqrt(.0149 - r * r) + .001 + .002 * sin(v * 200) * u)), "g_mint"); Forge.put(b, Forge.ball(.026, Vector3(.38, 1.3, .3)), "black", Vector3(0, 0, .119)); Forge.put(b, Forge.ball(.068, Vector3(1, 1, .45)), Forge.glass(Color(.6, 1, .85), .12), Vector3(0, 0, .1))
	for i in 2: var h := Forge.hub(n, "Lid%d" % i); Forge.put(h, Forge.grid(16, 40, func(u: float, v: float) -> Vector3: var a := u * PI * .5; var p := v * PI; return Vector3(cos(p) * .13, sin(p) * sin(a) * .13 * (1 if i == 0 else -1), sin(p) * cos(a) * .13 * (1 if i == 0 else -1) * (1 if i == 0 else -1))), lid_mat())
	for i in 7: var a := i * TAU / 7 + .2; Forge.put(Forge.hub(n, "Arm%d" % i, Vector3(cos(a) * .07, sin(a) * .07, -.1), Vector3(0, 0, a)), Forge.sweep([Vector3(-.02, 0, 0), Vector3(.05, .01, -.07), Vector3(.13, .03, -.05), Vector3(.17, .06, .03), Vector3(.14, .09, .07)], func(t: float) -> float: return .024 * pow(1.02 - t, .8) + .002, 14, 40), "teal")
	for i in 12: var a := i * 2.1; Forge.put(n, Forge.vase([[0, .016], [.012, .012], [.016, .006], [.008, .004]], 8, 14), "bone", Vector3(cos(a) * .09, sin(a) * .09, -.09 - .02 * sin(i * 3.0)), Vector3(.6 * sin(a), PI + .6 * cos(a), 0))
static func lid_mat() -> StandardMaterial3D:
	if not Forge.mats.has("_lid"): var m: StandardMaterial3D = Forge.mat("teal").duplicate(); m.cull_mode = BaseMaterial3D.CULL_DISABLED; Forge.mats["_lid"] = m
	return Forge.mats["_lid"]
static func thread(n: Node3D) -> void:
	var s := Forge.hub(n, "Spool", Vector3(), Vector3(-PI / 2, 0, 0)); Forge.put(s, Forge.lathe([[-.14, 0], [-.14, .085], [-.125, .1], [-.11, .1], [-.1, .05], [.1, .05], [.11, .1], [.125, .1], [.14, .085], [.14, 0]], 48), "bone")
	for k in 3: Forge.put(s, Forge.coil(.057 + k * .011, .0065, .19 - k * .02, 15 - k), "red" if k < 2 else "g_blood", Vector3(0, 0, -.095 + k * .01))
	for z in [-.142, .142]: for i in 6: var a := i * TAU / 6; Forge.put(s, Forge.ball(.011, Vector3(1, 1, .5), 12), "black", Vector3(cos(a) * .058, sin(a) * .058, z))
	var q := Forge.hub(n, "Needle", Vector3(.0, .0, .0), Vector3(0, 0, -.7)); Forge.put(q, Forge.lathe([[-.27, .0], [-.24, .007], [-.05, .011], [.14, .012], [.17, .009]], 18), "chrome", Vector3(0, 0, .115), Vector3(PI / 2, 0, 0)); Forge.put(q, Forge.ring(.018, .006, 26), "chrome", Vector3(0, -.187, .115)).scale = Vector3(.8, 1.7, 1)
	Forge.put(q, Forge.sweep([Vector3(0, -.19, .115), Vector3(.09, -.24, .12), Vector3(.16, -.12, .1), Vector3(.1, .02, .06)], .005, 10, 40), "g_blood"); Forge.put(n, Forge.sweep([Vector3(-.06, .05, .05), Vector3(-.16, .08, .08), Vector3(-.2, -.05, .05), Vector3(-.15, -.19, .02), Vector3(-.2, -.27, .0)], .0055, 10, 50), "g_blood", Vector3(), Vector3(), "Tail")
static func bell(n: Node3D) -> void:
	for x in [-1, 1]: Forge.put(n, Forge.plate([[-.02, -.05], [.02, -.05], [.03, .15], [.0, .2], [-.03, .15]], .025, .006), "rust", Vector3(x * .15, .1, 0)); Forge.put(n, Forge.rod(.014, .06), "brass", Vector3(x * .15, .2, 0), Vector3(0, PI / 2, 0))
	Forge.put(n, Forge.sweep([Vector3(-.16, .22, 0), Vector3(-.09, .31, 0), Vector3(.09, .31, 0), Vector3(.16, .22, 0)], .018, 14, 30), "rust"); Forge.put(n, Forge.ring(.03, .008, 24), "rust", Vector3(0, .335, 0))
	var s := Forge.hub(n, "Swing", Vector3(0, .2, 0)); Forge.put(s, Forge.rod(.018, .3), "walnut", Vector3(), Vector3(0, PI / 2, 0)); Forge.put(s, Forge.lathe([[.0, .0], [.0, .05], [-.025, .085], [-.1, .1], [-.19, .118], [-.25, .155], [-.275, .182], [-.285, .18], [-.27, .15], [-.18, .105], [-.03, .07]], 72), "copper", Vector3(0, -.01, 0), Vector3(-PI / 2, 0, 0))
	for y in [-.06, -.205, -.25]: Forge.put(s, Forge.ring([.099, .127, .162][[-.06, -.205, -.25].find(y)], .0055, 60), "gold", Vector3(0, y, 0), Vector3(PI / 2, 0, 0))
	for i in 9: var a := i * TAU / 9; Forge.put(s, Forge.lathe([[0, .016], [.008, .013], [.012, 0]], 5), "g_violet" if i % 3 == 0 else "gold", Vector3(sin(a) * .106, -.13, cos(a) * .106), Vector3(0, a, 0))
	Forge.put(s, Forge.sweep([Vector3(.06, -.27, .165), Vector3(.045, -.2, .125), Vector3(.075, -.15, .098), Vector3(.05, -.09, .088)], .0035, 6, 24), "black"); var c := Forge.hub(s, "Clap", Vector3(0, -.05, 0)); Forge.put(c, Forge.rod(.008, .2), "steel", Vector3(0, -.1, 0), Vector3(PI / 2, 0, 0)); Forge.put(c, Forge.ball(.036), "bone", Vector3(0, -.22, 0))
# ---------------------------------------------------------------- turrets (standing on y = 0, facing +z)
static func nailer(n: Node3D) -> void:
	for i in 3: var a := i * TAU / 3 + PI; var y := Forge.hub(n, "Y%d" % i, Vector3(0, .5, 0), Vector3(0, a, 0)); var h := Forge.hub(y, "Leg", Vector3(0, 0, .06)); Forge.put(h, Forge.plate([[0, .04], [.28, .06], [.33, .03], [.3, -.01], [.02, -.04]], .07, .014), "yellow"); var k := Forge.hub(h, "Shin", Vector3(0, .02, .3)); Forge.put(k, Forge.plate([[-.03, .03], [.03, .03], [.045, -.4], [.0, -.5], [-.02, -.4]], .05, .012), "gun"); Forge.put(k, Forge.horn(Vector3(0, -.42, .01), Vector3(0, -.5, .02), Vector3(0, -.56, .03), .03), "chrome"); Forge.put(h, Forge.rod(.012, .26), "chrome", Vector3(0, -.04, .16), Vector3(.25, 0, 0)); Forge.put(k, Forge.rod(.036, .085), "steel", Vector3(), Vector3(0, PI / 2, 0))
	Forge.put(n, Forge.lathe([[-.09, 0], [-.09, .09], [-.06, .12], [.05, .12], [.08, .08], [.13, .07], [.13, 0]], 40), "gun", Vector3(0, .5, 0), Vector3(-PI / 2, 0, 0)); var t := Forge.hub(n, "Head", Vector3(0, .76, 0))
	Forge.put(t, Forge.plate([[-.24, -.08], [.12, -.1], [.2, -.05], [.2, .06], [.1, .12], [-.2, .13], [-.27, .05]], .2, .03), "yellow"); for i in 4: Forge.put(t, Forge.plate([[0, 0], [.03, 0], [.06, .1], [.03, .1]], .206, .002), "black", Vector3(0, -.04, -.18 + i * .07))
	for s in [-1, 1]:
		var g := Forge.hub(t, "GunL" if s < 0 else "GunR", Vector3(s * .15, .0, .08)); Forge.put(g, Forge.lathe([[-.2, 0], [-.2, .045], [-.02, .05], [0, .03], [.4, .03], [.42, .042], [.5, .042], [.5, .018], [.3, .018]], 28), "gun"); Forge.put(g, Forge.coil(.041, .007, .3, 9), "chrome", Vector3(0, 0, .04)); Forge.put(t, Forge.lathe([[-.05, 0], [-.05, .1], [-.04, .115], [.04, .115], [.05, .1], [.05, 0]], 40), "olive", Vector3(s * .2, .16, -.12), Vector3(0, PI / 2, 0)); for i in 6: Forge.put(t, Forge.lathe([[-.05, .004], [.05, .004], [.07, 0]], 8), "chrome", Vector3(s * (.17 - .004 * i), .1 - i * .012, -.02 + i * .012), Vector3(0, PI / 2, 0))
	Forge.put(t, Forge.lathe([[0, .04], [.05, .04], [.06, .032], [.04, .028]], 28), "black", Vector3(0, .02, .19)); Forge.put(t, Forge.ball(.028, Vector3(1, 1, .6)), "g_red", Vector3(0, .02, .22)); Forge.put(t, Forge.sweep([Vector3(.06, .12, -.2), Vector3(.07, .3, -.22), Vector3(.05, .42, -.24)], .005, 8), "black"); Forge.put(t, Forge.ball(.012), "g_amber", Vector3(.05, .42, -.24))
static func coil(n: Node3D) -> void:
	Forge.put(n, Forge.lathe([[0, .36], [.05, .36], [.08, .32], [.1, .22], [.2, .19], [.22, .15], [.22, 0]], 56), "gun", Vector3(), Vector3(-PI / 2, 0, 0)); for i in 6: var a := i * TAU / 6; Forge.put(n, Forge.horn(Vector3(cos(a) * .3, .06, sin(a) * .3), Vector3(cos(a) * .42, .08, sin(a) * .42), Vector3(cos(a) * .47, .0, sin(a) * .47), .035), "copper"); Forge.put(n, Forge.vase([[0, .03], [.02, .045], [.04, .03], [.06, .042], [.08, .028], [.1, .02]], 26, 20), "white", Vector3(cos(a) * .24, .1, sin(a) * .24), Vector3(-PI / 2, 0, 0))
	for i in 3: var h := Forge.hub(n, "Seg%d" % i, Vector3(0, .2 + i * .3, 0)); Forge.put(h, Forge.lathe([[0, .1 - i * .02], [.32, .09 - i * .02]], 32), "navy", Vector3(), Vector3(-PI / 2, 0, 0)); Forge.put(h, Forge.coil(.112 - i * .02, .012, .3, 9), "copper", Vector3(), Vector3(-PI / 2, 0, 0)); Forge.put(h, Forge.lathe([[-.015, .05], [-.015, .15 - i * .02], [.015, .15 - i * .02], [.015, .05]], 36), "white", Vector3(0, .31, 0), Vector3(-PI / 2, 0, 0))
	var t := Forge.hub(n, "Top", Vector3(0, 1.18, 0)); for i in 3: Forge.put(Forge.hub(t, "Tor%d" % i, Vector3(0, i * .1, 0)), Forge.ring(.26 - i * .06, .042 - i * .006, 64), "chrome", Vector3(), Vector3(PI / 2, 0, 0)); for k in 3: Forge.put(t.get_node("Tor%d" % i), Forge.rod(.011, .5 - i * .12), "copper", Vector3(), Vector3(0, k * PI / 3, 0))
	Forge.put(t, Forge.ball(.075), "g_blue", Vector3(0, .32, 0)); Forge.put(t, Forge.rod(.016, .34), "copper", Vector3(0, .15, 0), Vector3(PI / 2, 0, 0))
static func butcher(n: Node3D) -> void:
	Forge.put(n, Forge.lathe([[0, .3], [.04, .32], [.07, .3], [.1, .16], [.42, .11], [.44, .16], [.5, .16], [.52, .12], [.52, 0]], 48), "rust", Vector3(), Vector3(-PI / 2, 0, 0)); for i in 8: var a := i * TAU / 8; Forge.put(n, Forge.lathe([[0, .024], [.02, .024], [.03, .012], [.03, 0]], 6), "steel", Vector3(cos(a) * .25, .055, sin(a) * .25), Vector3(-PI / 2, 0, 0))
	for i in 3: var a := i * TAU / 3; Forge.put(n, Forge.sweep([Vector3(cos(a) * .24, .06, sin(a) * .24), Vector3(cos(a) * .2, .25, sin(a) * .2), Vector3(cos(a) * .1, .4, sin(a) * .1)], .022, 12), "red")
	var h := Forge.hub(n, "Rotor", Vector3(0, .6, 0)); Forge.put(h, Forge.lathe([[-.06, 0], [-.06, .13], [-.03, .16], [.05, .16], [.09, .1], [.1, 0]], 40), "red", Vector3(), Vector3(-PI / 2, 0, 0))
	for s in 2: var a := Forge.hub(h, "Arm%d" % s, Vector3(), Vector3(0, s * PI, 0)); Forge.put(a, Forge.plate([[.1, -.03], [.5, -.02], [.54, 0], [.5, .02], [.1, .04]], .06, .012), "gun"); var b := Forge.hub(a, "Blade", Vector3(0, 0, .52)); Forge.put(b, Forge.plate([[-.05, -.05], [.12, -.06], [.34, .03], [.52, .22], [.6, .42], [.44, .24], [.26, .12], [.06, .08], [-.05, .06]], .016, .006), "chrome", Vector3(), Vector3(0, 0, PI / 2)); Forge.put(b, Forge.plate([[.14, -.045], [.34, .045], [.5, .22], [.34, .1], [.16, .0]], .02, .002), "flesh", Vector3(), Vector3(0, 0, PI / 2)); Forge.put(b, Forge.rod(.035, .09), "brass", Vector3(), Vector3(PI / 2, 0, 0)); Forge.put(a, Forge.rod(.016, .3), "chrome", Vector3(.05, .0, .3))
	var k := Forge.hub(h, "Skull", Vector3(0, .2, 0)); Forge.put(k, Forge.grid(30, 40, func(u: float, v: float) -> Vector3: var d := Vector3(cos(v * TAU) * sin(u * PI), sin(v * TAU) * sin(u * PI), -cos(u * PI)); var p := d * .12; p.z *= 1.15; var low := smoothstep(0.0, -.25, d.y); p.x *= 1 - .28 * low; p.y *= 1 + .15 * low; p -= d * .035 * exp(-pow((Vector2(absf(d.x), d.y) - Vector2(.4, .02)).length() * 5, 2.0)) * float(d.z > 0); return p), "bone"); for s in [-1, 1]: Forge.put(k, Forge.ball(.02), "g_red", Vector3(s * .047, .004, .1)); Forge.put(k, Forge.horn(Vector3(s * .08, .06, 0), Vector3(s * .19, .1, .02), Vector3(s * .21, .23, .07), .03), "bone")
static func lantern(n: Node3D) -> void:
	Forge.put(n, Forge.lathe([[0, .22], [.03, .24], [.06, .2], [.09, .12], [.14, .1], [.2, .055], [.28, .06], [.31, .04]], 8), "black", Vector3(), Vector3(-PI / 2, 0, 0)); for i in 4: var a := i * TAU / 4 + PI / 4; Forge.put(n, Forge.sweep([Vector3(cos(a) * .08, .2, sin(a) * .08), Vector3(cos(a) * .2, .16, sin(a) * .2), Vector3(cos(a) * .24, .03, sin(a) * .24), Vector3(cos(a) * .32, .02, sin(a) * .32)], .018, 10, 26), "black")
	var p := Forge.hub(n, "Post", Vector3(0, .28, 0)); Forge.put(p, Forge.lathe([[0, .038], [.35, .03], [.37, .045], [.4, .045], [.42, .028], [.95, .022]], 20), "black", Vector3(), Vector3(-PI / 2, 0, 0)); Forge.put(p, Forge.sweep([Vector3(0, .9, 0), Vector3(0, 1.12, 0), Vector3(.0, 1.2, .14), Vector3(0, 1.12, .27), Vector3(0, 1.04, .26)], .018, 12, 40), "black"); Forge.put(p, Forge.sweep([Vector3(0, .7, .02), Vector3(0, .78, .16), Vector3(0, .95, .14), Vector3(0, .92, .05)], .01, 8, 30), "brass")
	var l := Forge.hub(p, "Lamp", Vector3(0, 1.02, .26)); Forge.put(l, Forge.lathe([[-.02, 0], [-.02, .13], [-.0, .14], [.03, .07], [.06, .03], [.08, .012]], 6), "brass", Vector3(), Vector3(-PI / 2, 0, 0)); Forge.put(l, Forge.lathe([[-.27, 0], [-.27, .06], [-.24, .085], [-.225, .085], [-.225, 0]], 6), "brass", Vector3(), Vector3(-PI / 2, 0, 0)); Forge.put(l, Forge.lathe([[-.225, .078], [-.02, .118]], 6), Forge.glass(Color(1, .75, .3), .22), Vector3(), Vector3(-PI / 2, 0, 0))
	for i in 6: var a := i * TAU / 6; Forge.put(l, Forge.sweep([Vector3(cos(a) * .08, -.226, sin(a) * .08), Vector3(cos(a) * .12, -.02, sin(a) * .12)], .007, 8, 6), "brass")
	Forge.put(l, Forge.vase([[-.06, .001], [-.045, .028], [.0, .024], [.05, .008], [.08, .0]], 18, 20), "g_amber", Vector3(0, -.14, 0), Vector3(-PI / 2, 0, 0), "Flame")
	for i in 4: var m := Forge.hub(l, "Moth%d" % i); Forge.put(m, Forge.ball(.008, Vector3(.7, .7, 2.0), 10), "leather"); for x in [-1, 1]: Forge.put(Forge.hub(m, "W%d" % (x + 1)), Forge.plate([[-.022, .0], [.012, .0], [.022, .036], [-.012, .03]], .002, .0005), "ivory", Vector3(), Vector3(0, 0, -x * PI / 2))
static func coffin(n: Node3D, k := 1.0) -> void:
	Forge.put(n, Forge.plate([[-.17 * k, -.05 * k], [.09 * k, -.075 * k], [.17 * k, -.045 * k], [.17 * k, .045 * k], [.09 * k, .075 * k], [-.17 * k, .05 * k]], .075 * k, .008 * k), "walnut", Vector3(), Vector3(0, 0, PI / 2)); Forge.put(n, Forge.box(.012 * k, .008 * k, .2 * k, .002 * k), "gold", Vector3(0, .041 * k, 0)); Forge.put(n, Forge.box(.07 * k, .008 * k, .012 * k, .002 * k), "gold", Vector3(0, .041 * k, .055 * k))
static func undertaker(n: Node3D) -> void:
	Forge.put(n, Forge.box(.52, .1, .62, .025), "black", Vector3(0, .2, 0)); Forge.put(n, Forge.box(.54, .02, .64, .006), "gold", Vector3(0, .255, 0))
	for x in [-1, 1]: for z in [-1, 1]: var w := Forge.hub(n, "Wheel%d%d" % [x + 1, z + 1], Vector3(x * .3, .15, z * .21)); Forge.put(w, Forge.ring(.135, .016, 40), "rust", Vector3(), Vector3(0, PI / 2, 0)); Forge.put(w, Forge.rod(.028, .06), "brass", Vector3(), Vector3(0, PI / 2, 0)); for i in 4: Forge.put(w, Forge.rod(.008, .26), "rust", Vector3(), Vector3(i * PI / 4, 0, 0))
	var h := Forge.hub(n, "Head", Vector3(0, .3, 0)); Forge.put(h, Forge.lathe([[-.04, .0], [-.04, .2], [.0, .22], [.03, .2], [.03, 0]], 40), "gun", Vector3(), Vector3(-PI / 2, 0, 0)); for x in [-1, 1]: Forge.put(h, Forge.plate([[-.12, 0], [.1, 0], [.05, .26], [-.05, .28]], .03, .008), "black", Vector3(x * .15, 0, 0))
	var t := Forge.hub(h, "Tube", Vector3(0, .22, 0), Vector3(-.95, 0, 0)); Forge.put(t, Forge.lathe([[-.2, 0], [-.2, .08], [-.16, .115], [.1, .11], [.12, .125], [.3, .125], [.34, .15], [.38, .15], [.38, .105], [.0, .095]], 6), "gun"); for z in [-.1, .06, .24]: Forge.put(t, Forge.lathe([[-.012, .1], [-.012, .134], [.012, .134], [.012, .1]], 6), "gold", Vector3(0, 0, z))
	for i in 3: coffin(Forge.hub(h, "Box%d" % i, Vector3(.29, .06 + i * .085, -.04), Vector3(0, .06 * (i - 1), 0)), .95)
	var e := Forge.hub(h, "Hat", Vector3(-.23, .32, -.06)); Forge.put(e, Forge.lathe([[0, 0], [0, .11], [.012, .112], [.014, .068], [.12, .074], [.13, .07], [.13, 0]], 40), "black", Vector3(), Vector3(-PI / 2, 0, 0)); Forge.put(e, Forge.lathe([[.016, .069], [.036, .0705]], 40), "red", Vector3(), Vector3(-PI / 2, 0, 0)); Forge.put(h, Forge.rod(.012, .3), "steel", Vector3(-.23, .17, -.06), Vector3(PI / 2, 0, 0)); Forge.put(e, Forge.ball(.02), "g_lime", Vector3(0, -.03, .05))
# ---------------------------------------------------------------- armour, sculpted on the marine's body; hubs are named after bones
static func bone(n: Node3D, b: String) -> Node3D: return Forge.hub(n, b)
static func shell(c: Vector3, r: Vector3, a0: float, a1: float, b0: float, b1: float, thick := .02, wave := 0.0) -> ArrayMesh:
	# closed curved plate: part of an ellipsoid, a = around y (0 faces +z), b = height angle
	return Forge.grid(24, 20, func(u: float, v: float) -> Vector3:
		var w := fposmod(v, 1.0) * 2; var top := w < 1; var s := w if top else 2 - w; var uu := lerpf(.0, 1.0, u); var a := lerpf(a0, a1, s); var b := lerpf(b0, b1, uu); var e := pow(sin(clampf(uu, .001, .999) * PI), .3) * pow(sin(clampf(s, .001, .999) * PI), .3)
		var k := 1.0 + ((thick * e) if top else -.01) / maxf(r.x, .05) + wave * sin(b * 22) * e * float(top)
		return c + Vector3(sin(a) * cos(b) * r.x, sin(b) * r.y, cos(a) * cos(b) * r.z) * k)
static func two(id: String) -> StandardMaterial3D:
	if not Forge.mats.has("2" + id): var m: StandardMaterial3D = Forge.mat(id).duplicate(); m.cull_mode = BaseMaterial3D.CULL_DISABLED; Forge.mats["2" + id] = m
	return Forge.mats["2" + id]
static func bulwark(n: Node3D) -> void:
	var s := bone(n, "spine"); var c := Vector3(0, 1.33, -.01); var i := 0
	for q in [[-.78, -.04, -.1, .8], [.04, .78, -.1, .8], [-.6, .6, -.75, -.14], [PI - .85, PI - .05, -.5, .75], [PI + .05, PI + .85, -.5, .75]]: var h := Forge.hub(s, "P%d" % i, Vector3()); h.set_meta("out", Vector3(sin((q[0] + q[1]) / 2), .1, cos((q[0] + q[1]) / 2))); Forge.put(h, shell(c, Vector3(.25, .27, .215), q[0], q[1], q[2], q[3], .05), two("navy")); i += 1
	Forge.put(s, Forge.lathe([[-.02, 0], [-.02, .05], [.0, .06], [.012, .05], [.012, .035]], 6), "steel", Vector3(0, 1.36, .23)); Forge.put(s, Forge.lathe([[0, .034], [.012, .03], [.014, 0]], 6), "g_blue", Vector3(0, 1.36, .235))
	for x in [-1, 1]:
		for k in 3: var h := Forge.hub(s, "P%d" % i, Vector3()); h.set_meta("out", Vector3(x, .4 - k * .4, 0)); Forge.put(h, shell(Vector3(x * (.3 + k * .015), 1.5 - k * .075, 0), Vector3(.17 - k * .02, .13, .18 - k * .015), x * PI / 2 - 1.5, x * PI / 2 + 1.5, -.25, 1.25 if k == 0 else .7, .035), two("navy" if k != 1 else "yellow")); i += 1
		Forge.put(s, Forge.box(.01, .03, .09, .003), "g_blue", Vector3(x * .487, 1.49, 0)); Forge.put(s, Forge.lathe([[-.12, 0], [-.12, .05], [-.1, .065], [.1, .065], [.13, .03], [.13, 0]], 28), "steel", Vector3(x * .1, 1.33, -.28), Vector3(-PI / 2, 0, 0)); Forge.put(s, Forge.ring(.067, .008), "g_blue", Vector3(x * .1, 1.36, -.28), Vector3(PI / 2, 0, 0))
	Forge.put(s, shell(Vector3(0, 1.55, .0), Vector3(.17, .12, .17), -2.2, 2.2, -.3, .5, .03), two("steel")); var hd := bone(n, "head"); Forge.put(hd, Forge.plate([[-.12, .0], [.06, .04], [.13, .0], [.1, .055], [-.02, .1], [-.14, .06]], .035, .01), "yellow", Vector3(0, 1.79, .0))
static func carapace(n: Node3D) -> void:
	var s := bone(n, "spine"); for i in 6: Forge.put(s, shell(Vector3(0, 1.56 - i * .085, -.05), Vector3(.27 - absf(i - 1.5) * .025, .09, .21 - i * .008), PI - 1.45, PI + 1.45, -.4, 1.0, .05, .012), two("chitin")); for x in [-1, 1]: Forge.put(s, Forge.sweep([Vector3(x * .02, 1.5 - i * .06, .2), Vector3(x * .14, 1.49 - i * .062, .205 - i * .004), Vector3(x * .245, 1.46 - i * .06, .08), Vector3(x * .22, 1.47 - i * .06, -.1)], func(t: float) -> float: return .021 * (1 - t * .4), 12, 30), "bone")
	Forge.put(s, Forge.lump(.055, Vector3(1, 1.5, .6), .3, 8), "g_blood", Vector3(0, 1.34, .195), Vector3(), "Gland")
	var k := 0
	for i in 5: for x in ([-1, 1] if i % 2 else [0]): var h := Forge.hub(s, "Sp%d" % k, Vector3(x * .12, 1.56 - i * .1, -.22)); Forge.put(h, Forge.horn(Vector3(0, 0, .06), Vector3(x * .05, .06, -.12), Vector3(x * .09, .2 - i * .015, -.24), .034), "bone"); k += 1
	for x in [-1, 1]:
		Forge.put(s, shell(Vector3(x * .29, 1.47, -.01), Vector3(.17, .14, .18), x * PI / 2 - 1.6, x * PI / 2 + 1.6, -.5, 1.3, .05, .015), two("chitin")); for q in 3: var h := Forge.hub(s, "Sp%d" % k, Vector3(x * .38, 1.56 - q * .02, .09 - q * .09)); Forge.put(h, Forge.horn(Vector3(x * -.04, -.03, 0), Vector3(x * .07, .07, 0), Vector3(x * .11, .19, -.05 + .03 * (1 - q)), .03), "bone"); k += 1
	var hd := bone(n, "head"); Forge.put(hd, shell(Vector3(0, 1.72, .0), Vector3(.15, .15, .17), 1.9, TAU - 1.9, -.6, 1.4, .03, .01), two("chitin")); for x in [-1, 1]: Forge.put(hd, Forge.horn(Vector3(x * .1, 1.78, -.02), Vector3(x * .2, 1.88, -.08), Vector3(x * .17, 2.0, .03), .032), "bone"); Forge.put(hd, Forge.sweep([Vector3(x * .13, 1.66, .02), Vector3(x * .13, 1.6, .13), Vector3(x * .04, 1.59, .19)], func(t: float) -> float: return .018 * (1.05 - t), 10), "chitin")
	for q in [["t", .76, .115, .2], ["s", .37, .1, .2]]: for x in [-1, 1]: var b := bone(n, q[0] + ("L" if x > 0 else "R")); Forge.put(b, Forge.horn(Vector3(x * .17, q[1] + .08, .08), Vector3(x * .22, q[1] + .13, .17), Vector3(x * .2, q[1] + .23, .2), .024), "bone")
static func echo(n: Node3D) -> void:
	var s := bone(n, "spine"); Forge.put(s, shell(Vector3(0, 1.33, 0), Vector3(.245, .28, .205), -1.1, 1.1, -.6, .85, .025), two("obsidian")); for x in [-1, 1]: Forge.put(s, Forge.sweep([Vector3(x * .03, 1.17, .22), Vector3(x * .09, 1.3, .235), Vector3(x * .16, 1.44, .19), Vector3(x * .2, 1.55, .08)], .008, 8, 30), "g_cyan")
	for i in 2: var h := Forge.hub(s, "Halo%d" % i, Vector3(0, 1.4, -.3 - i * .05)); Forge.put(h, Forge.ring(.24 - i * .09, .012, 72), "g_cyan" if i else "chrome"); for k in 6 - i * 2: var a := k * TAU / (6 - i * 2); Forge.put(h, Forge.plate([[-.012, 0], [.012, 0], [.02, .09], [-.008, .13]], .03, .006), "obsidian", Vector3(cos(a) * (.24 - i * .09), sin(a) * (.24 - i * .09), 0), Vector3(0, 0, a - PI / 2 - .5))
	Forge.put(s, Forge.rod(.045, .16), "obsidian", Vector3(0, 1.4, -.26)); Forge.put(s, Forge.ball(.035), "g_pink", Vector3(0, 1.4, -.37))
	for x in [-1, 1]:
		for k in 3: var h := Forge.hub(s, "Fin%s%d" % ["R" if x < 0 else "L", k], Vector3(x * .26, 1.52 - k * .05, -.02)); h.set_meta("x", x); Forge.put(h, Forge.plate([[.07, -.02], [.05, .05], [-.12, .1], [-.34 + k * .06, .16 - k * .04], [-.14, .0], [-.02, -.05]], .02, .007), "obsidian", Vector3(x * .06, 0, 0), Vector3(0, x * .35, -x * (.5 + k * .4))); Forge.put(h, Forge.sweep([Vector3(x * .075, .05, .03), Vector3(x * .1, .1, -.1), Vector3(x * (.12 + k * .03), .13, -.24)], .005, 8), "g_cyan")
	var hd := bone(n, "head"); Forge.put(hd, Forge.plate([[.1, .0], [.0, .07], [-.16, .13], [-.3, .13], [-.16, .05], [-.13, -.06], [-.02, .0]], .022, .008), "obsidian", Vector3(0, 1.8, .02)); Forge.put(hd, shell(Vector3(0, 1.69, .02), Vector3(.135, .05, .155), -1.2, 1.2, -.5, .5, .012), two("g_cyan"))
	for q in [["t", .76, .11, .17], ["s", .36, .095, .2]]: for x in [-1, 1]: var b := bone(n, q[0] + ("L" if x > 0 else "R")); Forge.put(b, Forge.plate([[0, -.1], [.03, 0], [-.05, .16], [-.12, .2], [-.03, .02]], .014, .004), "chrome", Vector3(x * .235, q[1], -.02))
static func boiler(n: Node3D) -> void:
	var s := bone(n, "spine"); Forge.put(s, shell(Vector3(0, 1.32, 0), Vector3(.255, .29, .215), -1.25, 1.25, -.7, .8, .04), two("rust")); Forge.put(s, Forge.lathe([[0, .1], [.012, .1], [.02, .09], [.02, .075], [.0, .07]], 36), "brass", Vector3(0, 1.32, .215)); Forge.put(s, Forge.ball(.07, Vector3(1, 1, .3)), "g_amber", Vector3(0, 1.32, .222), Vector3(), "Fire")
	for i in 5: Forge.put(s, Forge.rod(.006, .14), "black", Vector3(-.05 + i * .025, 1.32, .245), Vector3(PI / 2, 0, 0))
	Forge.put(s, Forge.lathe([[-.2, 0], [-.2, .1], [-.16, .15], [.15, .15], [.2, .1], [.2, 0]], 40), "copper", Vector3(0, 1.36, -.3), Vector3(-PI / 2, 0, 0)); for y in [-.12, 0.0, .12]: Forge.put(s, Forge.ring(.152, .009, 44), "brass", Vector3(0, 1.36 + y, -.3), Vector3(PI / 2, 0, 0))
	for x in [-1, 1]:
		var c := Forge.hub(s, "Stack%d" % (x + 1), Vector3(x * .13, 1.5, -.34), Vector3(-.18, 0, -x * .16)); Forge.put(c, Forge.lathe([[0, .038], [.26, .034], [.28, .055], [.33, .06], [.33, .045], [.2, .026]], 26), "gun", Vector3(), Vector3(-PI / 2, 0, 0)); Forge.put(c, Forge.ring(.04, .008), "copper", Vector3(0, .15, 0), Vector3(PI / 2, 0, 0))
		Forge.put(s, shell(Vector3(x * .295, 1.49, 0), Vector3(.165, .12, .17), x * PI / 2 - 1.5, x * PI / 2 + 1.5, -.3, 1.3, .035), two("rust")); for i in 5: Forge.put(s, Forge.ball(.012, Vector3.ONE, 12), "brass", Vector3(x * (.31 + .13 * sin(i * .7 + .15)), 1.49 + .02, .16 * cos(i * .7 + .15)))
		Forge.put(s, Forge.sweep([Vector3(x * .12, 1.26, -.2), Vector3(x * .26, 1.22, -.1), Vector3(x * .25, 1.2, .1), Vector3(x * .1, 1.27, .215)], .017, 12, 40), "copper")
	var g := Forge.hub(s, "Gauge", Vector3(.13, 1.47, .19), Vector3(-.2, .35, 0)); Forge.put(g, Forge.lathe([[0, 0], [0, .04], [.014, .042], [.016, .034], [.01, .034], [.01, 0]], 28), "brass"); Forge.put(g, Forge.lathe([[.0, .0], [.011, .033], [.012, 0]], 28), "ivory"); Forge.put(Forge.hub(g, "Hand", Vector3(0, 0, .016)), Forge.box(.005, .03, .003, .001), "g_red", Vector3(0, .012, 0))
	var hd := bone(n, "head"); Forge.put(hd, shell(Vector3(0, 1.72, .0), Vector3(.145, .15, .165), 1.5, TAU - 1.5, -.4, 1.5, .025), two("rust")); Forge.put(hd, shell(Vector3(0, 1.79, .0), Vector3(.15, .05, .2), -1.4, 1.4, -.1, .6, .012), two("brass"))
	for q in [["t", .76, .115, .19], ["s", .36, .105, .2]]: for x in [-1, 1]: var b := bone(n, q[0] + ("L" if x > 0 else "R")); if q[0] == "s": Forge.put(b, Forge.rod(.02, .22), "copper", Vector3(x * .25, .37, -.02), Vector3(PI / 2, 0, 0)); Forge.put(b, Forge.rod(.011, .34), "chrome", Vector3(x * .25, .42, -.02), Vector3(PI / 2, 0, 0))
static func quill(l: float) -> ArrayMesh: return Forge.plate([[-.0, .012], [l * .35, .034], [l * .8, .026], [l, 0], [l * .75, -.022], [l * .3, -.028], [0, -.01]], .007, .002)
static func magpie(n: Node3D) -> void:
	var s := bone(n, "spine"); Forge.put(s, shell(Vector3(0, 1.33, 0), Vector3(.243, .285, .205), -1.2, 1.2, -.6, .8, .02), two("obsidian")); Forge.put(s, shell(Vector3(0, 1.36, .012), Vector3(.235, .15, .21), -.65, .65, -.8, .8, .02), two("white"))
	for row in 3: for i in 9: # the mantle: three rows down the back
		var a := PI - 1.35 + i * .3375; Forge.put(s, quill(.2 + .05 * row), "obsidian" if (i + row) % 4 else "navy", Vector3(sin(a) * (.24 + row * .012), 1.54 - row * .12, cos(a) * (.2 + row * .014)), Vector3(PI / 2 - .3, 0, 0) + Vector3(0, a, 0))
	var k := 0
	for x in [-1, 1]:
		Forge.put(s, shell(Vector3(x * .285, 1.5, -.01), Vector3(.15, .11, .16), x * PI / 2 - 1.5, x * PI / 2 + 1.5, -.3, 1.2, .025), two("obsidian"))
		for i in 6: var h := Forge.hub(s, "F%d" % k, Vector3(x * (.33 + i * .012), 1.55 - i * .012, .06 - i * .045), Vector3(.25 - i * .3, x * (.9 + i * .28), 0)); Forge.put(h, quill(.3 + .035 * i), "chrome"); Forge.put(h, Forge.rod(.004, .24 + .03 * i), "gold", Vector3(0, 0, .13)); k += 1
	for i in 7: var a := -.9 + i * .3; Forge.put(s, Forge.lathe([[-.004, 0], [-.004, .021], [.004, .021], [.004, 0]], 26), "gold", Vector3(sin(a) * .2, 1.49 - .05 * cos(a * 1.6), cos(a) * .22), Vector3(-.2, a, 0))
	var hd := bone(n, "head"); Forge.put(hd, shell(Vector3(0, 1.72, -.01), Vector3(.15, .16, .175), 1.05, TAU - 1.05, -.7, 1.5, .02), two("obsidian")); Forge.put(hd, Forge.horn(Vector3(0, 1.69, .11), Vector3(0, 1.7, .23), Vector3(0, 1.62, .34), .052), "black"); for x in [-1, 1]: Forge.put(hd, Forge.lathe([[-.01, 0], [-.01, .034], [.01, .034], [.012, .024], [.006, 0]], 26), "gold", Vector3(x * .062, 1.73, .135), Vector3(0, x * .35, 0)); Forge.put(hd, Forge.ball(.022, Vector3(1, 1, .5)), "g_white", Vector3(x * .064, 1.73, .143))
	for q in [["t", .74, .11, .18], ["s", .38, .092, .2]]: for x in [-1, 1]: var b := bone(n, q[0] + ("L" if x > 0 else "R")); for i in 3: Forge.put(b, quill(.15), "navy", Vector3(x * .245, q[1] + .1 - i * .07, .0), Vector3(PI / 2 - .25, x * PI / 2, 0))
# ---------------------------------------------------------------- motion. s.since: since last use or shot; s.on: active; s.up: 0..1 deployed; s.aim: head yaw
static func move(n: Node3D, id: String, s: Dictionary, d: float) -> void:
	var t: float = s.since; var c: float = s.clock; var e := exp(-t * 3)
	match id:
		"clock": var k: float = 0.0 if s.on > 0 else 1.0; for i in 3: n.get_node("G%d" % i).rotation.z += d * [1.0, -1.5, 1.2][i] * k; n.get_node("Hour").rotation.z = -floorf(c) * .06; n.get_node("Minute").rotation.z = (-c * .5) if k > 0 else sin(c * 70) * .05; n.get_node("Chain").rotation.z = sin(c * 1.7) * .3
		"heart": var b := pow(maxf(0, sin(c * (5 + 9 * s.on))), 8) * .16 + pow(maxf(0, sin(c * (5 + 9 * s.on) - .9)), 8) * .1; n.get_node("Beat").scale = Vector3(1 + b, 1 - b * .5, 1 + b)
		"eye":
			var b: Node3D = n.get_node("Ball"); var q := floorf(c * 1.3); b.rotation = b.rotation.lerp(Vector3(sin(q * 7.1) * .4, sin(q * 3.7) * .6, 0) * (1 - s.on), minf(1, d * 16)); var bl: float = maxf(pow(maxf(0, sin(c * .9)), 60), 0.0) * (1 - s.on); n.get_node("Lid0").rotation.x = lerpf(-.95, .1, bl) - .35 * s.on; n.get_node("Lid1").rotation.x = lerpf(.95, -.1, bl) + .35 * s.on
			for i in 7: n.get_node("Arm%d" % i).rotation.x = sin(c * 2.2 + i * 1.7) * .35 * (1 + s.on); n.get_node("Arm%d" % i).scale = Vector3.ONE * (1 + .3 * s.on)
		"nailer":
			for i in 3: var f := clampf(s.up * 2.2 - i * .3, 0, 1); var l: Node3D = n.get_node("Y%d/Leg" % i); l.rotation.x = lerpf(1.45, 0, ease(f, .4)); l.get_node("Shin").rotation.x = lerpf(-2.6, 0, ease(f, .4))
			var h: Node3D = n.get_node("Head"); h.rotation.y = s.aim; h.position.y = .76 * clampf(s.up * 1.3, .3, 1); h.get_node("GunL").position.z = .08 - .13 * (exp(-t * 18) if int(s.n) % 2 == 0 else 0.0); h.get_node("GunR").position.z = .08 - .13 * (exp(-t * 18) if int(s.n) % 2 else 0.0)
		"coil":
			for i in 3: n.get_node("Seg%d" % i).position.y = .2 + i * .3 * clampf(s.up * 3 - i * .6, .12, 1)
			var h: Node3D = n.get_node("Top"); h.position.y = lerpf(.5, 1.18, ease(clampf(s.up * 1.4 - .4, 0, 1), .3)) + .05 * exp(-t * 10); for i in 3: h.get_node("Tor%d" % i).rotation = Vector3(sin(c * 2 + i) * .22 * s.up, c * (1.4 + i) * (1 if i % 2 else -1), 0); h.get_node("Tor%d" % i).position.y = i * .1 + .05 * exp(-t * 7) * i
		"butcher":
			s.w = lerpf(s.get("w", 0.0), 17.0 if s.on > 0 else 1.2, minf(1, d * 5)); var r: Node3D = n.get_node("Rotor"); r.rotation.y += d * s.w * s.up; r.position.y = .6 * s.up + .03 * sin(c * 40) * s.on; for i in 2: r.get_node("Arm%d/Blade" % i).rotation.y = lerpf(-2.3, 0, clampf(s.w / 14, 0, 1)) if i < 2 else 0.0
			r.get_node("Skull").rotation.y = -r.rotation.y * .9 + s.aim; r.get_node("Skull").rotation.x = .2 * sin(c * 3)
		"thread": n.get_node("Spool").rotation.z += d * (.5 + 13 * s.on); n.get_node("Needle").rotation = Vector3(sin(c * 1.3) * .15, s.on * c * 9, -.7 + .12 * sin(c * 2.1)); n.get_node("Tail").rotation.z = .14 * sin(c * 1.6)
		"bell": var a := sin(c * 2.0) * .07 + sin(t * 6.2) * .95 * exp(-t * .55) * float(t < 6); n.get_node("Swing").rotation.x = a; n.get_node("Swing/Clap").rotation.x = -a * 1.35
		"lantern":
			n.get_node("Post").scale.y = clampf(s.up * 1.5, .15, 1); var l: Node3D = n.get_node("Post/Lamp"); l.rotation = Vector3(.09 * sin(c * 1.7), 0, .07 * sin(c * 2.3)); l.get_node("Flame").scale = Vector3.ONE * (s.up * (1 + .16 * sin(c * 19) + .1 * sin(c * 31)))
			for i in 4: var m: Node3D = l.get_node("Moth%d" % i); var w := c * (2.1 + i * .37) + i * 1.7; m.position = Vector3(cos(w) * (.17 + .05 * sin(c * 3 + i)), -.12 + .11 * sin(c * 1.9 + i * 2.2), sin(w) * (.17 + .05 * sin(c * 3 + i))); m.rotation.y = -w; for x in [0, 2]: m.get_node("W%d" % x).rotation.z = (1 - x) * .9 * sin(c * 38 + i)
		"undertaker":
			var h: Node3D = n.get_node("Head"); h.rotation.y = s.aim; h.position.y = .3 * s.up; h.get_node("Tube").rotation.x = lerpf(-.1, -.95, clampf(s.up * 1.6 - .5, 0, 1)) - .12 * exp(-t * 8); h.get_node("Tube").position = Vector3(0, .22 - .07 * exp(-t * 9), -.05 * exp(-t * 9)); h.get_node("Hat").position.y = .32 + .14 * exp(-t * 5) * absf(sin(t * 11)); h.get_node("Hat").rotation.z = .3 * exp(-t * 4) * sin(t * 14)
			for i in 3: h.get_node("Box%d" % i).position.y = .06 + i * .085 + .085 * clampf(1 - t * 1.3, 0, 1)
			for q in n.get_children(): if q.name.begins_with("Wheel"): q.rotation.x = .25 * exp(-t * 4) * sin(t * 9)
		"boiler":
			var k: float = s.get("n", 0) / 100.0; n.get_node("spine/Gauge/Hand").rotation.z = 2.2 - 4.4 * k + .1 * sin(c * 50) * k; n.get_node("spine/Fire").scale = Vector3.ONE * (.75 + .35 * k + .06 * sin(c * 17)); for i in [0, 2]: n.get_node("spine/Stack%d" % i).scale = Vector3(1 + .25 * e, 1 - .2 * e + .03 * k * sin(c * 44 + i), 1 + .25 * e)
		"magpie": for i in 12: var h: Node3D = n.get_node("spine/F%d" % i); h.scale = h.scale.lerp(Vector3.ONE * (1.0 if i < int(s.get("n", 12)) else .001), minf(1, d * 14)); h.rotation.x = .25 - (i % 6) * .3 + .07 * sin(c * 2.4 + i)
		"bulwark":
			var k := sin(clampf(t / .9, 0, 1) * PI) * pow(1 - clampf(t / .9, 0, 1), .6); for h in n.get_node("spine").get_children(): if h.has_meta("out"): h.position = (h.get_meta("out") as Vector3) * (.42 * k + .004 * sin(c * 2.2)); h.rotation = (h.get_meta("out") as Vector3).cross(Vector3.UP) * k * 1.2
		"carapace":
			var k := .82 + .1 * sin(c * 2.6) + 1.1 * exp(-t * 6); for h in n.get_node("spine").get_children(): if h.name.begins_with("Sp"): h.scale = Vector3.ONE * k
			n.get_node("spine/Gland").scale = Vector3.ONE * (1 + .16 * sin(c * 2.6 + 1))
		"echo":
			n.get_node("spine/Halo0").rotation.z += d * (1.1 + 16 * e); n.get_node("spine/Halo1").rotation.z -= d * (2.1 + 22 * e); for h in n.get_node("spine").get_children(): if h.has_meta("x"): h.rotation = Vector3(-.6 * e, 0, h.get_meta("x") * (.08 * sin(c * 2) + .7 * e))
