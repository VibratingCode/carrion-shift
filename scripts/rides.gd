class_name Rides
## Two ways out: a pickup with a heavy machine gun on the bed, and a transport helicopter with a minigun in the door.
## Both are built facing +z, standing on y = 0. gun: a pivot that turns, tip: where the flash is.
static func gun_mount(spin: bool) -> Node3D:
	var g := Node3D.new(); g.name = "gun"; var n := Node3D.new(); g.add_child(n)
	if not spin: # a fifty: long, heavy, simple
		Smith.on(n, Smith.slab([[-.42, -.07], [.32, -.07], [.32, .07], [.26, .095], [-.36, .095], [-.42, .06]], .13, .008, .012), "park")
		Smith.on(n, Smith.slab([[-.34, .09], [.24, .09], [.2, .125], [-.3, .125]], .1, .006, .01), "graphite"); Smith.screws(n, .008, .067, [[-.35, .05], [.25, .05], [-.35, -.04], [.25, -.04], [-.05, .05]])
		Smith.on(n, Smith.turn([[.3, 0], [.3, .052], [.78, .05], [.8, .03], [.82, 0]], 30), "satin"); for i in 9: for k in 6: var a := k * TAU / 6 + i % 2 * .5; Smith.on(n, Forge.ball(.012, Vector3(1, 1, 1.7), 10), "ink", Vector3(cos(a) * .05, sin(a) * .05, .36 + i * .046))
		Smith.on(n, Smith.turn([[.8, .02], [.8, .027], [1.42, .022], [1.42, .036], [1.55, .034], [1.55, .013], [1.4, .012]], 26), "gunblue"); for z in [1.45, 1.49, 1.53]: Smith.on(n, Forge.ring(.036, .004, 24), "ink", Vector3(0, 0, z), Vector3(PI / 2, 0, 0))
		for x in [-.055, .055]: Smith.on(n, Smith.turn([[-.07, 0], [-.07, .017], [.07, .017], [.07, 0]], 16), "grip", Vector3(x * 1.6, .0, -.52), Vector3(PI / 2, 0, 0)); Smith.on(n, Smith.bar(.02, .02, .14), "graphite", Vector3(x * 1.6, .07, -.47)); Smith.on(n, Smith.bar(.02, .02, .14), "graphite", Vector3(x * 1.6, -.07, -.47))
		Smith.on(n, Smith.bar(.2, .24, .34, .008), "olivedrab", Vector3(.2, -.12, .02)); Smith.text(n, "12.7 x 99", .035, "stencil", Vector3(.301, -.12, .02))
		for i in 11: var a := i / 10.0 * 1.5; Smith.on(n, Smith.turn([[-.06, 0], [-.06, .011], [.03, .011], [.06, .003], [.075, 0]], 10), "brassy", Vector3(.2 - .12 * sin(a), .02 + .06 * sin(a * 2), .02 - .0), Vector3(0, 0, a))
		Smith.on(n, Forge.ring(.045, .005, 26), "graphite", Vector3(0, .2, .2), Vector3(PI / 2, 0, 0)); Smith.on(n, Smith.bar(.01, .08, .01), "graphite", Vector3(0, .15, .2))
		for x in [-.29, .29]: Smith.on(n, Smith.slab([[-.02, -.26], [.0, -.26], [.0, .3], [-.02, .3]], .42, .004, .01), "hull", Vector3(x, 0, .36), Vector3(0, -x * .7, 0))
	else:
		var b := Node3D.new(); b.name = "barrels"; g.add_child(b)
		for i in 6: var a := i * TAU / 6; Smith.on(b, Smith.turn([[.2, .009], [.2, .017], [1.2, .015], [1.2, .008]], 16), "gunblue", Vector3(cos(a) * .052, sin(a) * .052, 0))
		for z in [.42, .8, 1.14]: Smith.on(b, Smith.turn([[z - .015, .02], [z - .015, .076], [z + .015, .076], [z + .015, .02]], 30), "satin")
		Smith.weld(b); Smith.on(n, Smith.turn([[-.3, 0], [-.3, .08], [-.22, .1], [.1, .1], [.18, .085], [.24, .085], [.24, 0]], 34), "park"); Smith.on(n, Smith.turn([[-.2, 0], [-.2, .055], [.12, .055], [.12, 0]], 24), "graphite", Vector3(0, .13, -.05))
		for x in [-.1, .1]: Smith.on(n, Smith.turn([[-.07, 0], [-.07, .018], [.07, .018], [.07, 0]], 16), "grip", Vector3(x, -.02, -.44), Vector3(PI / 2, 0, 0)); Smith.on(n, Smith.bar(.025, .16, .03), "park", Vector3(x, -.02, -.4))
		Smith.on(n, Smith.bar(.24, .03, .04), "park", Vector3(0, .06, -.38)); Smith.on(n, Smith.bar(.24, .03, .04), "park", Vector3(0, -.1, -.38)); Smith.on(n, Smith.bar(.05, .12, .3), "park", Vector3(0, -.05, -.3)); Smith.on(n, Forge.ball(.014), "l_red", Vector3(0, .085, -.35))
		Smith.cable(n, [Vector3(.08, -.02, 0), Vector3(.24, -.12, -.1), Vector3(.34, -.4, -.2), Vector3(.5, -.7, -.1)], .045, "brasslink")
	Smith.weld(n)
	var tip := Marker3D.new(); tip.name = "tip"; tip.position = Vector3(0, 0, 1.62 if not spin else 1.26); g.add_child(tip); return g
static func wheel(n: Node3D, name: String, p: Vector3, r: float, w: float) -> void:
	var h := Node3D.new(); h.name = name; h.position = p; n.add_child(h); var up := Vector3(0, PI / 2, 0)
	Smith.on(h, Smith.turn([[-w / 2, r * .5], [-w / 2, r * .86], [-w * .38, r * .98], [w * .38, r * .98], [w / 2, r * .86], [w / 2, r * .5]], 40, .012), "polymer", Vector3(), up)
	for i in 22: var a := i * TAU / 22; for s in [-1, 1]: Smith.on(h, Smith.bar(w * .46, .035, .06, .006), "polymer", Vector3(s * w * .24, sin(a) * r * .98, cos(a) * r * .98), Vector3(-a + PI / 2, .3 * s, 0))
	Smith.on(h, Smith.turn([[-w * .42, 0], [-w * .42, r * .5], [w * .42, r * .5], [w * .42, 0]], 30, .01), "graphite", Vector3(), up); for i in 6: var a := i * TAU / 6; for s in [-1, 1]: Smith.on(h, Forge.ball(.022, Vector3.ONE, 10), "satin", Vector3(s * w * .43, sin(a) * r * .28, cos(a) * r * .28))
	Smith.weld(h)
static func technical() -> Node3D:
	var root := Node3D.new(); var n := Node3D.new(); n.name = "body"; root.add_child(n); var P := "sand"
	# nose, cab and bed as three pressed shapes
	Smith.on(n, Smith.slab([[.95, .5], [2.5, .5], [2.62, .62], [2.6, 1.0], [2.45, 1.12], [1.0, 1.2], [.9, 1.1]], 1.8, .05, .08), P)
	Smith.on(n, Smith.slab([[-.62, .5], [1.05, .5], [1.05, 1.2], [.42, 1.78], [.3, 1.84], [-.5, 1.84], [-.6, 1.76]], 1.78, .05, .06), P)
	Smith.on(n, Smith.slab([[-.5, 1.2], [.86, 1.2], [.36, 1.72], [-.5, 1.72]], 1.82, .02, .05), "ink"); Smith.on(n, Smith.slab([[1.075, 1.25], [.49, 1.79], [.45, 1.75], [1.04, 1.21]], 1.56, .008, .01), "ink"); Smith.on(n, Smith.bar(1.5, .42, .04, .02), "ink", Vector3(0, 1.48, -.6)); for x in [-.905, .905]: Smith.on(n, Smith.bar(.012, .66, .02), "ink", Vector3(x, .86, -.52)); Smith.on(n, Smith.bar(.012, .66, .02), "ink", Vector3(x, .86, .9)); Smith.on(n, Smith.bar(.012, .02, 1.42), "ink", Vector3(x, .54, .19))
	for x in [-.4, .4]: Smith.on(n, Smith.bar(.6, .012, .022), "polymer", Vector3(x, 1.27, 1.07), Vector3(0, .25, 0))
	Smith.on(n, Smith.bar(1.8, .1, 2.2, .02, .02), "frame", Vector3(0, .9, -1.72)); for x in [-.88, .88]: Smith.on(n, Smith.slab([[-2.8, .55], [-.62, .55], [-.62, 1.3], [-2.8, 1.3]], .07, .02, .04), P, Vector3(x, 0, 0)); Smith.on(n, Smith.bar(.1, .05, 2.2, .01), "frame", Vector3(x, 1.32, -1.71))
	Smith.on(n, Smith.bar(1.8, .5, .06, .015, .03), P, Vector3(0, .98, -2.8)); Smith.text(n, "WEYMARK", .13, "stencil", Vector3(-.925, 1.12, -1.0), -1); Smith.text(n, "WEYMARK", .13, "stencil", Vector3(.925, 1.12, -1.0))
	Smith.on(n, Smith.bar(1.2, .24, 4.9, .02), "frame", Vector3(0, .5, -.1)); for z in [2.68, -2.9]: Smith.on(n, Smith.bar(1.9, .18, .12, .02, .03), "frame", Vector3(0, .55, z))
	for x in [-.62, .62]:
		Smith.on(n, Smith.turn([[0, 0], [0, .12], [.05, .11], [.06, 0]], 24), "l_white", Vector3(x, .88, 2.58)); Smith.on(n, Smith.bar(.18, .1, .04), "l_red", Vector3(x * 1.25, 1.05, -2.84)); Smith.on(n, Smith.slab([[1.32, .55], [1.45, .95], [2.15, .95], [2.3, .55], [2.42, .55], [2.25, 1.06], [1.36, 1.06], [1.2, .55]], .14, .02, .03), "polymer", Vector3(x * 1.46, 0, 0)); Smith.on(n, Smith.slab([[-2.45, .55], [-2.3, .95], [-1.6, .95], [-1.45, .55], [-1.35, .55], [-1.52, 1.06], [-2.38, 1.06], [-2.57, .55]], .14, .02, .03), "polymer", Vector3(x * 1.46, 0, 0))
		Smith.on(n, Smith.bar(.14, .12, .22, .02), "polymer", Vector3(x * 1.62, 1.3, .75)); Smith.on(n, Smith.bar(.02, .03, .16), "satin", Vector3(x * 1.46, 1.1, -.35)); Smith.on(n, Forge.rod(.035, 1.0), "frame", Vector3(x * 1.35, 1.75, -.72), Vector3(PI / 2, 0, 0))
	Smith.on(n, Forge.rod(.035, 1.7), "frame", Vector3(0, 2.24, -.72), Vector3(0, PI / 2, 0)); for x in [-.55, -.2, .2, .55]: Smith.on(n, Smith.turn([[0, 0], [0, .09], [.1, .07], [.1, 0]], 20), "graphite", Vector3(x, 2.36, -.72)); Smith.on(n, Forge.ball(.075, Vector3(1, 1, .4)), "l_white", Vector3(x, 2.36, -.73))
	for i in 7: Smith.on(n, Smith.bar(1.3, .03, .03), "ink", Vector3(0, .68 + i * .05, 2.6))
	Smith.on(n, Forge.rod(.055, 1.05), "park", Vector3(0, 1.5, -1.95), Vector3(PI / 2, 0, 0)); Smith.on(n, Smith.turn([[0, 0], [0, .3], [.03, .3], [.08, .1], [.08, 0]], 30), "park", Vector3(0, .94, -1.95), Vector3(-PI / 2, 0, 0)); for i in 4: Smith.on(n, Smith.bar(.34, .22, .2, .01), "olivedrab", Vector3(-.6 + .0 * i, 1.08 + (i % 2) * .23, -.85 - (i / 2) * .3))
	Smith.weld(n)
	for q in [["w0", .84, 1.8], ["w1", -.84, 1.8], ["w2", .84, -1.95], ["w3", -.84, -1.95]]: wheel(root, q[0], Vector3(q[1], .42, q[2]), .42, .28)
	var g := gun_mount(false); g.position = Vector3(0, 2.12, -1.95); g.rotation.y = PI; root.add_child(g); return root
static func bird() -> Node3D:
	var root := Node3D.new(); var n := Node3D.new(); n.name = "body"; root.add_child(n); var P := "hull"
	var skin := func(f0: float, f1: float, open_: bool) -> Mesh: return Forge.grid(60, 44, func(u: float, v: float) -> Vector3:
		var z := lerpf(-2.1, 3.3, u); var nose := smoothstep(1.2, 3.3, z); var tail := smoothstep(-1.2, -2.1, z); var w := 1.18 * sqrt(maxf(0, 1 - nose * nose * .97)) * (1 - tail * .45); var h := 1.02 * sqrt(maxf(0, 1 - nose * nose * .96)) * (1 - tail * .4); var a := lerpf(f0, f1, v); var c := cos(a); var s := sin(a)
		return Vector3(signf(s) * pow(absf(s), .62) * w, 1.45 - nose * .25 + tail * .3 + signf(c) * pow(absf(c), .62) * h, z))
	# roof and belly are whole, the flanks have a door each
	Smith.on(n, skin.call(-.72, .72, true), P); Smith.on(n, skin.call(PI - .62, PI + .62, true), P)
	for s in [-1.0, 1.0]: for q in [[1.05, 3.3], [-2.1, -.95]]:
		Smith.on(n, Forge.grid(30, 24, func(u: float, v: float) -> Vector3:
			var z := lerpf(q[0], q[1], u); var nose := smoothstep(1.2, 3.3, z); var tail := smoothstep(-1.2, -2.1, z); var w := 1.18 * sqrt(maxf(0, 1 - nose * nose * .97)) * (1 - tail * .45); var h := 1.02 * sqrt(maxf(0, 1 - nose * nose * .96)) * (1 - tail * .4); var a: float = lerpf(.7, PI - .6, v if s < 0 else 1 - v) * s; var c := cos(a); var si := sin(a)
			return Vector3(signf(si) * pow(absf(si), .62) * w, 1.45 - nose * .25 + tail * .3 + signf(c) * pow(absf(c), .62) * h, z)), P if q[0] < 0 else "ink")
	# window frames follow the shell of the nose
	var shell := func(z: float, a: float) -> Vector3: var nose := smoothstep(1.2, 3.3, z); var w := 1.2 * sqrt(maxf(0, 1 - nose * nose * .97)); var h := 1.04 * sqrt(maxf(0, 1 - nose * nose * .96)); return Vector3(signf(sin(a)) * pow(absf(sin(a)), .62) * w, 1.45 - nose * .25 + signf(cos(a)) * pow(absf(cos(a)), .62) * h, z)
	for a in [-2.45, -1.75, -.72, 0.0, .72, 1.75, 2.45]: var ps := []; for i in 14: ps.append(shell.call(lerpf(1.05, 3.27, i / 13.0), a)); Smith.on(n, Forge.sweep(ps, .035, 8, 30), P)
	for z in [1.07, 2.0]: var ps := []; for i in 25: ps.append(shell.call(z, lerpf(-2.5, 2.5, i / 24.0))); Smith.on(n, Forge.sweep(ps, .04, 8, 50), P)
	Smith.on(n, Forge.ball(.12, Vector3(1, .8, 1)), "satin", Vector3(0, .62, 2.9)); Smith.on(n, Forge.ball(.07), "l_white", Vector3(0, .58, 2.99))
	Smith.on(n, Smith.bar(2.1, .08, 3.6, .02), "frame", Vector3(0, .52, .0)); Smith.on(n, Smith.bar(1.9, 1.6, .06, .02), "frame", Vector3(0, 1.4, 1.1)); Smith.on(n, Smith.bar(1.15, 1.6, .06, .02), "frame", Vector3(-.3, 1.4, -1.0)); Smith.on(n, Smith.bar(1.7, .4, .45, .03), "webbing", Vector3(0, .8, .8))
	Smith.on(n, Smith.slab([[-1.9, 2.3], [1.2, 2.3], [1.5, 2.45], [1.2, 2.8], [.4, 2.95], [-1.2, 2.9], [-2.0, 2.6]], .95, .08, .1), P); for x in [-.56, .56]: Smith.on(n, Smith.turn([[-1.7, 0], [-1.7, .2], [-1.6, .24], [.9, .26], [1.05, .22], [1.05, .1], [.9, 0]], 30), "slate", Vector3(x, 2.58, 0)); Smith.on(n, Forge.ring(.16, .02, 24), "burnt", Vector3(x, 2.58, -1.72), Vector3(PI / 2, 0, 0))
	Smith.on(n, Forge.sweep([Vector3(0, 1.9, -1.7), Vector3(0, 2.05, -4), Vector3(0, 2.2, -7.4)], func(t: float) -> float: return lerpf(.5, .16, pow(t, .7)), 24, 40), P); Smith.on(n, Smith.slab([[-7.6, 2.1], [-7.0, 2.1], [-7.6, 3.6], [-8.15, 3.6]], .1, .02, .04), P); Smith.on(n, Smith.slab([[-6.9, 2.16], [-6.3, 2.16], [-6.5, 2.22], [-6.9, 2.22]], 2.2, .01, .02), P)
	for x in [-1.05, 1.05]:
		Smith.on(n, Forge.sweep([Vector3(x, .06, -1.9), Vector3(x, .05, 0), Vector3(x, .05, 2.0), Vector3(x, .3, 2.5)], .05, 12, 30), "park"); for z in [-1.0, 1.1]: Smith.on(n, Forge.sweep([Vector3(x, .05, z), Vector3(x * .92, .35, z), Vector3(x * .5, .55, z)], .04, 10, 14), "park")
		Smith.on(n, Forge.ball(.05), "l_red" if x < 0 else "l_green", Vector3(x * 1.12, 1.5, -1.6)); Smith.text(n, "KITE 2", .3, "stencil", Vector3(x * 1.13, 1.9, -1.45), 1 if x > 0 else -1)
	Smith.on(n, Forge.rod(.09, .8), "satin", Vector3(0, 3.1, .1), Vector3(PI / 2, 0, 0)); Smith.weld(n)
	var r := Node3D.new(); r.name = "rotor"; r.position = Vector3(0, 3.5, .1); root.add_child(r); for i in 4: var a := i * PI / 2; Smith.on(r, Smith.bar(.32, .025, 5.6, .008), "graphite", Vector3(sin(a), 0, cos(a)) * 3.0, Vector3(0, a, 0))
	Smith.on(r, Smith.turn([[-.12, 0], [-.12, .22], [.1, .2], [.12, 0]], 24), "satin", Vector3(), Vector3(PI / 2, 0, 0)); Smith.weld(r)
	var t := Node3D.new(); t.name = "tail"; t.position = Vector3(.16, 3.0, -7.75); root.add_child(t); for i in 2: Smith.on(t, Smith.bar(.02, 1.7, .14, .004), "graphite", Vector3(), Vector3(i * PI / 2, 0, 0))
	Smith.weld(t)
	var g := gun_mount(true); g.position = Vector3(1.12, 1.62, .05); g.rotation.y = PI / 2; root.add_child(g); Smith.on(root, Forge.rod(.04, 1.05), "park", Vector3(1.12, 1.05, .05), Vector3(PI / 2, 0, 0)); return root
