class_name Suit
## The marine's armour. Every plate is a dense height field laid over his body, with rolled edges, panel lines and vents pressed into it.
## Hubs carry bone names and everything sits in his rest pose. tools/bake_suit.gd presses it into models/marine_suit.res.
const G := .0032 # panel line half width
static var RES := .0034
static func gv(d: float, w := G, k := .0036) -> float: return -k * exp(-(d * d) / (w * w))
static func ss(a: float, b: float, x: float) -> float: return smoothstep(a, b, x)
## Positive inside a rounded box.
static func box2(x: float, y: float, w: float, h: float, r: float) -> float:
	var a := absf(x) - w + r; var b := absf(y) - h + r; return r - Vector2(maxf(a, 0), maxf(b, 0)).length() - minf(maxf(a, b), 0)
## at(u, v) -> {p, n, ...}; edge(q) -> metres inside the outline; press(q, e) -> relief.
static func plate(size: Vector2, at: Callable, edge: Callable, press := Callable(), thick := .012, bev := .008, wrap := false) -> ArrayMesh:
	var nu := clampi(roundi(size.x / RES), 8, 420); var nv := clampi(roundi(size.y / RES), 6, 300); var W := nu + 1; var n := W * (nv + 1)
	# where every grid point sits on the body (P), which way is out (O), how far inside the outline it is (E) and what is pressed into it (H)
	var P := PackedVector3Array(); var O := PackedVector3Array(); var E := PackedFloat32Array(); var H := PackedFloat32Array(); P.resize(n); O.resize(n); E.resize(n); H.resize(n); var k := 0
	var low := -maxf(.004, thick * .5); var cuts := [low, 0.0, bev * .12, bev * .45, bev]
	for j in nv + 1: for i in W:
		var q: Dictionary = at.call(float(i % nu if wrap else i) / nu, float(j) / nv); var e: float = edge.call(q)
		for l: float in cuts: if absf(e - l) < .00006: e = l
		P[k] = q.p; O[k] = q.n; E[k] = e; H[k] = press.call(q, e) if e > 0 and press.is_valid() else 0.0; k += 1
	# the outline is cut exactly, and the rim is rounded in bands that follow it
	var V2 := PackedVector3Array(); var N2 := PackedVector3Array(); var C2 := PackedColorArray(); var I2 := PackedInt32Array(); var had := {}
	var point := func(a: int, b: int, l: int) -> int:
		var id := Vector3i(mini(a, b), maxi(a, b), l)
		if had.has(id): return had[id]
		var lo := id.x; var hi := id.y; var e: float = E[lo] if l < 0 else cuts[l]; var t := 0.0 if l < 0 else (e - E[lo]) / (E[hi] - E[lo])
		var dh := lerpf(H[lo], H[hi], t) * ss(0, bev * .7, e) if e > 0 else 0.0; var x := clampf(e / bev, 0, 1); var off := thick * sqrt(1 - (1 - x) * (1 - x)) + dh if e >= 0 else maxf(-thick * 1.2, e * 2.4)
		var o := O[lo].lerp(O[hi], t).normalized(); V2.append(P[lo].lerp(P[hi], t) + o * off); N2.append(o)
		C2.append(Color(exp(-pow((e - bev * .3) / (bev * .55), 2)) if e > -.002 else 0.0, 0, clampf(-dh / .0034, 0, 1))); had[id] = V2.size() - 1; return had[id]
	var piece := func(a: int, b: int, c: int) -> void:
		var tri := [a, b, c]; var top := maxf(E[a], maxf(E[b], E[c])); var bot := minf(E[a], minf(E[b], E[c]))
		if top <= low: return
		for z in cuts.size():
			var l0: float = cuts[z]; var l1: float = cuts[z + 1] if z + 1 < cuts.size() else INF
			if top <= l0 or bot >= l1: continue
			var ring := PackedInt32Array()
			for s in 3:
				var p: int = tri[s]; var q: int = tri[(s + 1) % 3]
				if E[p] >= l0 and E[p] <= l1: ring.append(point.call(p, p, -1))
				var over := []
				if (E[p] < l0) != (E[q] < l0) and E[p] != l0 and E[q] != l0: over.append(z)
				if (E[p] > l1) != (E[q] > l1) and E[p] != l1 and E[q] != l1: over.append(z + 1)
				if over.size() == 2 and E[p] > E[q]: over.reverse()
				for l: int in over: ring.append(point.call(p, q, l))
			for s in range(1, ring.size() - 1): I2.append(ring[0]); I2.append(ring[s]); I2.append(ring[s + 1])
	for j in nv: for i in nu:
		var a := i + j * W; var b := (0 if wrap and i == nu - 1 else i + 1) + j * W; var c := a + W; var d := b + W
		if (P[b] - P[a]).cross(P[c] - P[a]).dot(O[a]) < 0: piece.call(a, b, c); piece.call(b, d, c)
		else: piece.call(a, c, b); piece.call(b, c, d)
	var sum := PackedVector3Array(); sum.resize(V2.size())
	for f in range(0, I2.size(), 3): var m := (V2[I2[f + 2]] - V2[I2[f]]).cross(V2[I2[f + 1]] - V2[I2[f]]); for s in 3: sum[I2[f + s]] += m
	for f in V2.size(): if sum[f].length_squared() > 1e-22: N2[f] = sum[f].normalized() * (1.0 if sum[f].dot(N2[f]) > -.2 * sum[f].length() else -1.0)
	return Smith.pack(V2, N2, C2, I2)
## A sleeve round the line a -> b. Rows: [t, half width, front, back]. th = 0 faces front, positive turns outward; q.y runs in metres from a.
static func sleeve(a: Vector3, b: Vector3, rows: Array, front: Vector3, out: float, a0: float, a1: float, y0: float, y1: float) -> Callable:
	var L := a.distance_to(b); var U := (b - a) / L; var F := (front - U * front.dot(U)).normalized(); var S := U.cross(F); if S.x * out < 0: S = -S
	return func(u: float, v: float) -> Dictionary:
		var th := lerpf(a0, a1, u); var y := lerpf(y0, y1, v); var R := row(rows, y / L); var c := cos(th); var s := sin(th); var f := R.y if c > 0 else R.z
		var n := (S * s / R.x + F * c / f).normalized(); return {p = a + U * y + S * s * R.x + F * c * f, n = n, th = th, y = y, x = th * (R.x + f) * .5}
static func row(rows: Array, t: float) -> Vector3:
	var i := 0; while i < rows.size() - 2 and t > rows[i + 1][0]: i += 1
	var a: Array = rows[i]; var b: Array = rows[i + 1]; var k := smoothstep(0, 1, clampf((t - a[0]) / (b[0] - a[0]), 0, 1)); return Vector3(lerpf(a[1], b[1], k), lerpf(a[2], b[2], k), lerpf(a[3], b[3], k))
## Part of an ellipsoid looking along dir. q.a, q.b are metres across it.
static func dome(c: Vector3, dir: Vector3, r: Vector3, ext: float) -> Callable:
	var D := dir.normalized(); var e1 := (Vector3(0, 0, 1) if absf(D.z) < .8 else Vector3(1, 0, 0)); e1 = (e1 - D * e1.dot(D)).normalized(); var e2 := D.cross(e1); if e2.y < 0: e2 = -e2
	return func(u: float, v: float) -> Dictionary:
		var a := (u * 2 - 1) * ext; var b := (v * 2 - 1) * ext; var g := sqrt(a * a + b * b) + 1e-6; var d := D * cos(g) + (e1 * a + e2 * b) * sin(g) / g
		return {p = c + d * r, n = (d / r).normalized(), a = a * r.x, b = b * r.x, g = g * r.x}
static func rivet(n: Node3D, p: Vector3, d: Vector3, r := .0062, f := "satin") -> void:
	var b := Basis.looking_at(-d.normalized(), Vector3(.1, 1, .13).normalized()).get_euler()
	Smith.on(n, Smith.once(["rv", r], func() -> Mesh: return Smith.turn([[-r, r], [r * .35, r], [r * .6, r * .78], [r * .6, r * .5], [r * .15, r * .46], [r * .15, 0]], 20, r * .12)), f, p, b)
static func at(m: Callable, u: float, v: float, off: float) -> Vector3: var q: Dictionary = m.call(u, v); return q.p + q.n * off
static func lamp(n: Node3D, p: Vector3, d: Vector3, r: float, lit: String, rim := "frame") -> void:
	var b := Basis.looking_at(-d.normalized(), Vector3(.1, 1, .13).normalized()).get_euler()
	Smith.on(n, Smith.turn([[-.008, r * 1.5], [.004, r * 1.5], [.007, r * 1.25], [.006, r * 1.04], [-.002, r]], 40, .0014), rim, p, b); Smith.on(n, Smith.turn([[-.003, r], [.002, r], [.005, r * .72], [.006, 0]], 32, .001), lit, p, b)
static func strap(n: Node3D, m: Callable, w: float, f: Variant, size: float) -> void: Smith.on(n, plate(Vector2(size, w * 1.3), m, func(q: Dictionary) -> float: return w * .5 - absf(q.y - q.get("mid", 0.0)), Callable(), .005, .003), f)
const TORSO := [[0.0, .1, .085, .085], [.09, .168, .128, .125], [.2, .212, .166, .152], [.33, .205, .163, .15], [.46, .165, .134, .128], [.56, .15, .124, .12], [.66, .166, .134, .132], [.78, .172, .138, .14], [1.0, .15, .12, .125]] # from y 1.6 down a metre
static func torso(a0: float, a1: float, y0: float, y1: float) -> Callable:
	var m := sleeve(Vector3(0, 1.6, 0), Vector3(0, .6, 0), TORSO, Vector3(0, 0, 1), 1, a0, a1, 1.6 - y0, 1.6 - y1)
	return func(u: float, v: float) -> Dictionary: var q: Dictionary = m.call(u, v); q.y = 1.6 - q.y; return q
static func build(n: Node3D) -> void:
	var B := {}; for b: String in ["root", "spine", "head", "aL", "fL", "tL", "sL", "kL", "aR", "fR", "tR", "sR", "kR", "aL_", "aR_", "spine_"]: B[b] = Forge.hub(n, b)
	chest(B.spine); pack(B["spine_"]); belt(B.root); helmet(B.head)
	for x: float in [1.0, -1.0]: var L := "L" if x > 0 else "R"; arm(B["a" + L + "_"], B["a" + L], B["f" + L], x); leg(B["t" + L], B["s" + L], B["k" + L], x)
static func chest(n: Node3D) -> void:
	var hole := func(p: Vector3) -> float: return Vector3((absf(p.x) - .262) * .8, p.y - 1.44, p.z).length() - .098
	# breastplate: two pectorals over a keel, vents under them, a round housing for the lamp
	var m := torso(-1.62, 1.62, 1.2, 1.56)
	Smith.on(n, plate(Vector2(.66, .37), m, func(q: Dictionary) -> float: return minf(minf(minf(q.p.y - (1.268 - .035 * pow(maxf(0, cos(q.th)), 5)), 1.532 - .03 * pow(maxf(0, cos(q.th)), 8) - q.p.y), hole.call(q.p)), (1.5 - absf(q.th)) * .19),
		func(q: Dictionary, e: float) -> float:
			var x := absf(q.p.x); var y: float = q.p.y; var h := gv(e - .017); var pec := y - (1.352 - .16 * x + 1.3 * maxf(0, .05 - x)); h += .009 * ss(-.004, .006, pec) + gv(pec + .003, .004, .004); h += gv(x - .006, G, .005) * ss(1.47, 1.45, y) * ss(.05, .058, Vector2(q.p.x, y - 1.41).length())
			var v := box2(x - .083, y - 1.302 - .2 * (x - .083), .04, .019, .006); if v > 0: h -= .008 * ss(0, .003, v) * ss(-.3, .3, sin((y - .2 * x) * TAU / .0125))
			var c := Vector2(q.p.x, y - 1.41).length() - .037; h -= .007 * ss(.002, -.002, c); h += gv(c - .009) + .004 * ss(.012, .008, c) * ss(-.002, .002, c); h += gv(x - .135 + .25 * (y - 1.4)) * ss(.0, .01, pec)
			return h, .02, .013), "hull")
	lamp(n, Vector3(0, 1.41, .183), Vector3(0, .12, 1), .021, "l_orange", "titan")
	for x: float in [1.0, -1.0]:
		for q: Array in [[.055, 1.462], [.165, 1.345], [.152, 1.285], [.052, 1.268]]: var th := asin(clampf(q[0] / .205, -1, 1)); var s: Dictionary = torso(0, x * th, 1.6, q[1]).call(1.0, 1.0); rivet(n, s.p + s.n * (.026 if q[1] > 1.36 else .019), s.n)
		# red shoulder bars, webbing over the top, buckles
		Smith.on(n, plate(Vector2(.05, .1), torso(x * .62, x * .86, 1.42, 1.53), func(q: Dictionary) -> float: return box2((absf(q.th) - .74) * .18, q.p.y - 1.466, .013, .034, .003), Callable(), .023, .003), "hullred")
		Smith.on(n, Forge.sweep([Vector3(x * .1, 1.47, .16), Vector3(x * .118, 1.545, .1), Vector3(x * .125, 1.572, .0), Vector3(x * .118, 1.545, -.1), Vector3(x * .11, 1.47, -.165)], .0105, 10, 60), "webbing", Vector3(), Vector3(), Vector3(1, 1, 1))
		Smith.on(n, Smith.bar(.036, .026, .012, .003, .004), "frame", Vector3(x * .101, 1.482, .162), Vector3(-.35, x * .3, 0)); Smith.on(n, Smith.bar(.022, .012, .014, .002, .002), "titan", Vector3(x * .101, 1.482, .163), Vector3(-.35, x * .3, 0))
		# side plates under the arms
		Smith.on(n, plate(Vector2(.16, .15), torso(x * 1.12, x * 2.02, 1.16, 1.33), func(q: Dictionary) -> float: return box2((absf(q.th) - 1.57) * .19, q.p.y - 1.245, .062, .062, .018), func(q: Dictionary, e: float) -> float: return gv(e - .012) - .006 * ss(0, .003, box2((absf(q.th) - 1.57) * .19, q.p.y - 1.245, .03, .034, .008)) * ss(-.3, .3, sin(q.p.y * TAU / .015)), .012, .008), "frame")
	# back plate
	Smith.on(n, plate(Vector2(.62, .37), torso(PI - 1.55, PI + 1.55, 1.2, 1.56), func(q: Dictionary) -> float: return minf(minf(minf(q.p.y - 1.225, 1.535 - q.p.y), hole.call(q.p)), (1.42 - absf(q.th - PI)) * .19), func(q: Dictionary, e: float) -> float: var x := absf(q.p.x); return gv(e - .017) + gv(x - .15) + .006 * ss(.03, .026, x) + gv(x - .034), .016, .012), "hull")
	# three lames over the belly
	for i in 3:
		var y0 := 1.118 + i * .05; Smith.on(n if i > 0 else n, plate(Vector2(.42, .08), torso(-1.3, 1.3, y0 - .012, y0 + .066), func(q: Dictionary) -> float: var d := .02 * pow(maxf(0, cos(q.th)), 3); return minf(minf(q.p.y - y0 + d, y0 + .054 - d * .6 - q.p.y), (1.22 - absf(q.th)) * .13), func(q: Dictionary, e: float) -> float: return gv(q.p.y - y0 - .014 + .02 * pow(maxf(0, cos(q.th)), 3)) + gv(absf(q.p.x) - .062) + .003 * ss(.058, .054, absf(q.p.x)), .010 + i * .0035, .008), "hull" if i != 1 else "frame")
	# collar ring
	for q: Array in [[1.545, .118, .105, .017, "frame"], [1.572, .108, .097, .012, "hull"], [1.592, .098, .09, .008, "satin"]]:
		Smith.on(n, Forge.grid(72, 16, func(u: float, v: float) -> Vector3: var a := u * TAU; var t := v * TAU; var k: float = q[3]; return Vector3(sin(a) * (q[1] + cos(t) * k), q[0] + sin(t) * k * .8 + .012 * -cos(a), cos(a) * (q[2] + cos(t) * k) + .005)), q[4])
	Smith.text(n, "07", .036, "stencil", Vector3(-.108, 1.392, .1875), 0); var t: Node3D = n.get_child(-1); t.rotation = Vector3(-.12, -.42, 0)
static func pack(n: Node3D) -> void:
	for q: Array in [["LIFE SUPPORT", .011, 1.243], ["DO NOT OPEN IN VACUUM", .006, 1.232]]: Smith.text(n, q[0], q[1], "stencil", Vector3(0, q[2] - .005, -.2895), 0); (n.get_child(-1) as Node3D).rotation = Vector3(0, PI, 0)
	Smith.on(n, Smith.slab([[-.155, 1.23], [-.15, 1.54, .02], [-.235, 1.55, .03], [-.29, 1.49, .03], [-.29, 1.25, .03], [-.25, 1.2, .02]], .25, .016, .012), "hull"); Smith.on(n, Smith.slab([[-.2, 1.215], [-.2, 1.5], [-.302, 1.47, .015], [-.302, 1.27, .015]], .15, .007, .008), "frame")
	for i in 7: Smith.on(n, Smith.bar(.12, .0075, .014, .002, .003), "ink" if i % 2 else "titan", Vector3(0, 1.285 + i * .0135, -.3025))
	lamp(n, Vector3(0, 1.425, -.3), Vector3(0, 0, -1), .028, "l_orange", "titan"); for i in 5: var a := i * TAU / 5; Smith.on(n, Smith.bar(.006, .03, .005, .001), "frame", Vector3(cos(a + PI / 2) * .014, 1.425 + sin(a + PI / 2) * .014, -.309), Vector3(0, 0, a))
	for x: float in [1.0, -1.0]:
		var c := Vector3(x * .158, 1.36, -.222); Smith.on(n, Smith.turn([[-.15, 0], [-.15, .02], [-.142, .038], [-.12, .044], [.1, .044], [.125, .038], [.138, .022], [.15, .022], [.156, .026], [.172, .026], [.176, .02], [.176, 0]], 44, .004), "hullred", c, Smith.UP)
		for y: float in [-.095, .02, .085]: Smith.on(n, Smith.turn([[-.009, .043], [-.009, .0485], [.009, .0485], [.009, .043]], 44, .002), "frame", c + Vector3(0, y, 0), Smith.UP); Smith.on(n, Smith.bar(.05, .018, .016, .003), "frame", c + Vector3(-x * .03, y, .02))
		Smith.cable(n, [c + Vector3(0, .17, 0), Vector3(x * .15, 1.6, -.2), Vector3(x * .125, 1.63, -.12), Vector3(x * .1, 1.585, -.06)], .0115, "polymer", "satin"); Smith.cable(n, [Vector3(x * .1, 1.24, -.27), Vector3(x * .19, 1.18, -.2), Vector3(x * .195, 1.17, -.06), Vector3(x * .16, 1.2, .08)], .009, "polymer", "titan")
		Smith.on(n, Smith.bar(.03, .012, .02, .003), "l_red", Vector3(x * .085, 1.515, -.283), Vector3(.6, 0, 0)); for q: Array in [[.1, 1.5], [.1, 1.265]]: rivet(n, Vector3(x * q[0], q[1], -.29), Vector3(0, 0, -1), .007)
	Smith.on(n, Smith.turn([[0, .006], [.02, .006], [.022, .004], [.05, .003], [.27, .0018], [.272, .005], [.28, .005], [.283, 0]], 16, .001), "frame", Vector3(-.09, 1.53, -.25), Vector3(-PI / 2 - .12, 0, 0))
static func belt(n: Node3D) -> void:
	Smith.on(n, plate(Vector2(1.0, .07), torso(-PI, PI, 1.02, 1.088), func(q: Dictionary) -> float: return .025 - absf(q.p.y - 1.054), func(q: Dictionary, e: float) -> float: return gv(e - .008, .002, .002), .014, .004, true), "webbing")
	Smith.on(n, Smith.slab([[.128, 1.022], [.128, 1.088], [.162, 1.082], [.166, 1.03]], .074, .006, .006), "titan"); Smith.on(n, Smith.bar(.05, .036, .01, .003, .005), "frame", Vector3(0, 1.055, .165)); Smith.on(n, Smith.bar(.03, .007, .008, .002), "l_orange", Vector3(0, 1.055, .1685))
	# pouches all the way round, each with a flap and a stud
	for q: Array in [[.62, .052], [1.12, .046], [-.62, .052], [-1.12, .046], [2.35, .06], [-2.35, .06]]:
		var s: Dictionary = torso(0, q[0], 1.6, 1.04).call(1.0, 1.0); var h := Forge.hub(n, "", s.p + s.n * .03, Vector3(0, atan2(s.n.x, s.n.z), 0)); Smith.on(h, Smith.slab([[-.02, -.045], [-.02, .03], [.02, .03], [.024, -.04, .012]], q[1], .006, .006), "webbing"); Smith.on(h, Smith.slab([[-.02, .036], [.022, .036, .01], [.029, .002], [.024, .0], [.018, .026]], q[1] + .005, .003, .003), "polymer"); rivet(h, Vector3(0, .01, .0275), Vector3(0, -.15, 1), .005, "brassy" if Smith.FIN.has("brassy") else "satin")
	# codpiece and rear plate
	Smith.on(n, plate(Vector2(.24, .2), torso(-.9, .9, .84, 1.035), func(q: Dictionary) -> float: return minf(minf(.024 + (q.p.y - .87) * .52 - absf(q.p.x), 1.022 - q.p.y), q.p.y - .872), func(q: Dictionary, e: float) -> float: return gv(e - .013) + .004 * ss(.012, .016, e), .014, .009), "hull")
	Smith.on(n, plate(Vector2(.34, .2), torso(PI - 1.0, PI + 1.0, .86, 1.035), func(q: Dictionary) -> float: return minf(minf(.08 + (q.p.y - .88) * .4 - absf(q.p.x), 1.022 - q.p.y), q.p.y - .885), func(q: Dictionary, e: float) -> float: return gv(e - .013) + gv(q.p.x), .014, .009), "hull")
static func helmet(n: Node3D) -> void:
	var C := Vector3(0, 1.708, .012); var R := Vector3(.134, .143, .16)
	var egg := func(k: float) -> Callable: return func(u: float, v: float) -> Dictionary: var t := u * TAU; var a := (v - .5) * PI; var d := Vector3(cos(a) * sin(t), sin(a), cos(a) * cos(t)); return {p = C + d * R * k, n = (d / R).normalized(), t = t}
	var eye := func(p: Vector3) -> float: return box2(p.x, p.y - 1.712 + .12 * absf(p.x) * float(p.y < 1.71), .112, .038, .02) if p.z > .02 else -.1 # the visor's outline
	# skull: heavy shell cut back round the visor, crest groove, side panels
	Smith.on(n, plate(Vector2(.92, .46), egg.call(1.0), func(q: Dictionary) -> float: var p: Vector3 = q.p; return minf(minf(-eye.call(p) - .004, p.y - (1.665 - .5 * maxf(0, .06 - p.z) * 0 - .075 * ss(.05, -.02, p.z))), 9.0),
		func(q: Dictionary, e: float) -> float:
			var p: Vector3 = q.p; var x := absf(p.x); var h := gv(e - .012) + gv(x - .031) * ss(1.72, 1.74, p.y) + .0065 * ss(.029, .025, x) * ss(1.74, 1.76, p.y); if x < .02 and p.y > 1.79: h -= .005 * ss(-.3, .3, sin(p.z * TAU / .02)) * ss(.02, .017, x)
			h += gv(p.z + .035 + .25 * (p.y - 1.7)) * ss(.05, .06, x); h += .004 * ss(.0, .004, box2(p.z + .075, p.y - 1.735, .035, .032, .01)) * ss(.08, .09, x); return h, .014, .010, true), "hull")
	Smith.on(n, plate(Vector2(.36, .3), dome(C, Vector3(0, 0, 1), R * .985, 1.3), func(q: Dictionary) -> float: return eye.call(q.p) + .002, Callable(), .004, .004), "visor")
	# armoured rim round the glass, heavier brow
	var rim := []; for i in 33: var a := i * TAU / 32; var c := cos(a); var s := sin(a); var x := signf(c) * pow(absf(c), .45) * .114; var y := signf(s) * pow(absf(s), .6) * .04 + 1.712 - (.12 * absf(x) if s < 0 else 0.0); var k := 1 - pow(x / R.x, 2) - pow((y - C.y) / R.y, 2); rim.append(Vector3(x, y, C.z + R.z * sqrt(maxf(.02, k)) + .006))
	Smith.on(n, Forge.sweep(rim, .0085, 12, 150), "frame")
	Smith.on(n, plate(Vector2(.34, .06), dome(C, Vector3(0, .36, 1), R * 1.045, 1.05), func(q: Dictionary) -> float: return minf(.118 - absf(q.p.x), .015 - absf(q.p.y - 1.768 + .5 * q.p.x * q.p.x)), func(q: Dictionary, e: float) -> float: return gv(absf(q.p.x) - .036), .014, .007), "hull")
	# jaw: a wedge with a grille, and two filters
	Smith.on(n, plate(Vector2(.36, .15), dome(Vector3(0, 1.665, .02), Vector3(0, -.12, 1), Vector3(.112, .115, .148), 1.35), func(q: Dictionary) -> float: var p: Vector3 = q.p; return minf(minf(1.668 - .12 * absf(p.x) - p.y, p.y - 1.572 - .22 * absf(p.x)), p.z - .0), func(q: Dictionary, e: float) -> float:
		var p: Vector3 = q.p; var h := gv(e - .011) + gv(absf(p.x) - .036); var g := box2(p.x, p.y - 1.617, .024, .024, .006); if g > 0: h -= .008 * ss(0, .003, g) * ss(-.3, .3, sin(p.y * TAU / .011))
		return h, .018, .010), "frame")
	for x: float in [1.0, -1.0]:
		var d := Vector3(x * .72, -.25, .8).normalized(); var f := Vector3(x * .068, 1.612, .128); var e := Basis.looking_at(-d, Vector3.UP).get_euler(); Smith.on(n, Smith.turn([[-.02, .024], [.008, .024], [.011, .029], [.034, .029], [.038, .025], [.038, .019], [.033, .017], [.033, 0]], 36, .003), "titan", f, e); for i in 10: var a := i * TAU / 10; Smith.on(n, Smith.once("knob", func() -> Mesh: return Smith.bar(.005, .005, .018, .0015)), "frame", f + Basis.from_euler(e) * Vector3(cos(a) * .029, sin(a) * .029, .022), e)
		Smith.on(n, Smith.turn([[0, .006], [.003, .006], [.003, 0]], 16, .001), "ink", f + d * .033, e); for i in 6: var a := i * TAU / 6; Smith.on(n, Smith.turn([[0, .0032], [.0015, 0]], 10, .0003), "ink", f + Basis.from_euler(e) * Vector3(cos(a) * .0115, sin(a) * .0115, .0333), e)
		# ear: radio housing with a lit ring; lamp on the left, aerial on the right
		var c := Vector3(x * .128, 1.705, -.002); var r := Vector3(0, PI / 2 * x, 0); Smith.on(n, Smith.turn([[-.03, .05], [.012, .05], [.02, .044], [.02, .034], [.014, .032], [.014, .024], [.026, .022], [.03, .016], [.03, 0]], 44, .003), "frame", c, r); Smith.on(n, Smith.turn([[.012, .0325], [.0165, .0315], [.0165, .026], [.012, .025]], 40, .0008), "l_orange", c, r); for i in 4: var a := i * TAU / 4 + .78; rivet(n, c + Vector3(x * .015, sin(a) * .0425, cos(a) * .0425), Vector3(x, 0, 0), .0045)
	Smith.on(n, Smith.turn([[-.03, 0], [-.03, .014], [-.02, .018], [.03, .02], [.036, .024], [.05, .024], [.052, .02], [.046, .018], [.046, 0]], 30, .002), "frame", Vector3(.139, 1.79, .03), Vector3(0, .06, 0)); Smith.on(n, Smith.turn([[0, .018], [.003, .012], [.004, 0]], 24, .0008), "l_white", Vector3(.142, 1.79, .076), Vector3(0, .06, 0)); Smith.on(n, Smith.bar(.02, .05, .03, .004), "frame", Vector3(.131, 1.765, .025))
	Smith.on(n, Smith.turn([[0, .007], [.03, .007], [.034, .004], [.05, .003], [.19, .0016], [.192, .004], [.2, .004], [.202, 0]], 16, .001), "frame", Vector3(-.142, 1.73, -.02), Vector3(-PI / 2 - .3, 0, 0))
	# nape: a second shell over the first, with vents, a red band and a data port
	Smith.on(n, plate(Vector2(.4, .22), dome(C, Vector3(0, -.12, -1), R * 1.05, 1.15), func(q: Dictionary) -> float: var p: Vector3 = q.p; return minf(minf(1.745 - .25 * absf(p.x) - p.y, p.y - 1.585 - .2 * absf(p.x)), .122 - absf(p.x)), func(q: Dictionary, e: float) -> float:
		var p: Vector3 = q.p; var h := gv(e - .012) + gv(absf(p.x) - .034); var g := box2(absf(p.x) - .068, p.y - 1.665, .02, .03, .006); if g > 0: h -= .007 * ss(0, .003, g) * ss(-.3, .3, sin(p.y * TAU / .013))
		return h, .014, .010), "frame")
	Smith.on(n, plate(Vector2(.05, .2), dome(C, Vector3(0, .9, -.55), R, .75), func(q: Dictionary) -> float: return box2(q.p.x, q.b, .019, .062, .004), Callable(), .024, .004), "hullred"); lamp(n, Vector3(0, 1.665, -.166), Vector3(0, -.05, -1), .011, "l_orange", "titan")
	for x: float in [1.0, -1.0]: for q: Array in [[.03, .52], [-.06, .75], [-.1, .35]]: var d := Vector3(x * cos(q[1]) * .8, sin(q[1]), q[0] * 6).normalized(); rivet(n, C + d * R + (d / R).normalized() * .013, d / R, .0048)
static func arm(n: Node3D, m_: Node3D, f: Node3D, x: float) -> void:
	# pauldron: a cap, a rolled ridge and two lames sliding under it
	var c := Vector3(x * .262, 1.44, 0); var D := Vector3(x * .9, .43, 0); var m := dome(c, D, Vector3(.118, .118, .122), 1.55)
	Smith.on(n, plate(Vector2(.4, .4), m, func(q: Dictionary) -> float: return box2(q.a, q.b - .008, .135, .128, .05), func(q: Dictionary, e: float) -> float: return gv(e - .018, G, .0045) + .004 * ss(.02, .026, e) + (gv(absf(q.a) - .026) if e > .02 else 0.0), .016, .013), "hull")
	Smith.on(n, plate(Vector2(.07, .2), dome(c, D, Vector3(.118, .118, .122), .8), func(q: Dictionary) -> float: return box2(q.a, q.b - .008, .019, .078, .003), Callable(), .0225, .003), "hullred")
	for q: Array in [[.17, .3], [.83, .3], [.17, .74], [.83, .74]]: var s: Dictionary = m.call(lerpf(.5, q[0], .78), lerpf(.54, q[1], .78)); rivet(n, s.p + s.n * .019, s.n, .0075)
	var A := Vector3(x * .262, 1.45, 0); var E := Vector3(x * .33, 1.2, .1); var rows := [[0, .09, .092, .09], [.45, .08, .08, .076], [.8, .066, .066, .064], [1, .064, .064, .062]]
	for i in 2: var y0 := .1 + i * .04; Smith.on(m_, plate(Vector2(.26, .08), sleeve(A, E, rows, Vector3(0, 0, 1), x, -.35, 3.0, y0 - .01, y0 + .068), func(q: Dictionary) -> float: return minf(minf(q.y - y0, y0 + .056 - q.y), (1.45 - absf(q.th - 1.33)) * .08), func(q: Dictionary, e: float) -> float: return gv(q.y - y0 - .044), .016 - i * .005, .008), "hull" if i == 0 else "frame")
	Smith.on(n, Forge.sweep([Vector3(x * .33, 1.31, -.02), Vector3(x * .375, 1.25, .0), Vector3(x * .385, 1.2, .06)], .007, 10, 30), "polymer")
	# elbow cop, vambrace in two halves, wrist seal
	var H := Vector3(.1, 1.2, .52) if x > 0 else Vector3(-.17, 1.17, .24); var U := (H - E).normalized(); var L := E.distance_to(H); var out := (Vector3(x, 0, 0) - U * U.x * x).normalized(); var back := (out * .75 - U * .8 + Vector3(0, -.1, 0)).normalized()
	Smith.on(f, plate(Vector2(.2, .2), dome(E, back, Vector3.ONE * .066, 1.3), func(q: Dictionary) -> float: return .072 - q.g, func(q: Dictionary, e: float) -> float: return gv(q.g - .03) + .005 * ss(.028, .022, q.g), .014, .009), "hull"); rivet(f, E + back * .086, back, .012, "titan")
	var fr := [[0, .062, .062, .062], [.3, .068, .066, .066], [.75, .052, .05, .05], [1, .044, .042, .042]]; var y1 := L - .062; var a := sleeve(E, H, fr, Vector3.UP, x, -1.75, 1.75, .045, y1)
	Smith.on(f, plate(Vector2(.24, y1 - .04), a, func(q: Dictionary) -> float: return minf(minf(q.y - .055 - .012 * absf(q.th), y1 - .006 - q.y), (1.66 - absf(q.th)) * .06), func(q: Dictionary, e: float) -> float: return gv(e - .011) + .005 * ss(.42, .36, absf(q.th)) + gv(absf(q.th) - .46, .05, .0035) + gv(q.y - y1 + .03), .014, .009), "hull")
	Smith.on(f, plate(Vector2(.2, y1 - .05), sleeve(E, H, fr, Vector3.DOWN, x, -1.4, 1.4, .05, y1), func(q: Dictionary) -> float: return minf(minf(q.y - .06, y1 - .014 - q.y), (1.3 - absf(q.th)) * .06), func(q: Dictionary, e: float) -> float: return gv(e - .009) - .004 * ss(-.3, .3, sin(q.y * TAU / .02)) * ss(.02, .024, e), .008, .006), "frame")
	Smith.on(f, Smith.turn([[-.016, .04], [-.016, .05], [.012, .05], [.016, .046], [.016, .04]], 40, .003), "titan", E + U * (L - .052), Basis.looking_at(-U, Vector3.UP).get_euler())
	var W := Basis.looking_at(-U, Vector3.UP); var w := Forge.hub(f, "", E + U * (y1 * .56) + W.y * .078, W.get_euler()) # +z runs to the hand
	if x > 0: Smith.on(w, Smith.bar(.05, .012, .078, .003, .006), "frame", Vector3(0, .003, 0)); Smith.on(w, Smith.bar(.038, .003, .056, .001, .003), "visor", Vector3(0, .0095, .004)); for i in 3: Smith.on(w, Smith.bar(.008, .004, .006, .001), "l_orange" if i == 0 else "titan", Vector3(-.013 + i * .013, .009, -.031))
	else: Smith.on(w, Smith.bar(.014, .012, .07, .003, .004), "hullred", Vector3(0, .0, .0))
	# back of the hand and knuckles; the outer side of the fist
	var g := Forge.hub(f, "", H, W.get_euler()); var o := signf((W.x).dot(Vector3(x, 0, 0))); Smith.on(g, Smith.slab([[-.03, -.036], [-.034, .036], [.02, .04], [.026, -.036]], .014, .005, .008), "hull", Vector3(o * .046, 0, 0)); for i in 4: Smith.on(g, Smith.slab([[-.018, -.0095], [-.018, .0095], [.016, .0085], [.016, -.0085]], .012, .004, .004), "frame", Vector3(o * .043, .034 - i * .0225, .046), Vector3(0, o * -.25, 0))
static func leg(t: Node3D, s: Node3D, k: Node3D, x: float) -> void:
	var A := Vector3(x * .112, .95, 0); var B := Vector3(x * .13, .53, .03); var tr := [[0, .1, .108, .105], [.35, .096, .112, .1], [.75, .08, .09, .083], [1, .072, .078, .07]]; var L := A.distance_to(B)
	# hip plate, cuisse, back plate with a strap
	Smith.on(t, plate(Vector2(.2, .19), sleeve(A, B, [[0, .118, .118, .12], [1, .112, .11, .11]], Vector3(0, 0, 1), x, .55, 2.5, -.045, .15), func(q: Dictionary) -> float: return box2((q.th - 1.5) * .115, q.y - .052, .078 - .12 * maxf(0, q.y - .05), .078, .02), func(q: Dictionary, e: float) -> float: return gv(e - .014) + gv((q.th - 1.5) * .115 - .0) * ss(.02, .024, e) * 0, .014, .009), "hull")
	Smith.on(t, plate(Vector2(.32, .3), sleeve(A, B, tr, Vector3(0, 0, 1), x, -1.15, 2.0, .085, .4), func(q: Dictionary) -> float: return minf(minf(q.y - .105 - .02 * absf(q.th), .372 - .025 * cos(q.th) - q.y), (1.35 - absf(q.th - .4)) * .09), func(q: Dictionary, e: float) -> float:
		var h := gv(e - .015) + gv(q.th * .09 - .055) + .004 * ss(.05, .046, absf(q.th * .09 - .005)); var v := box2(q.th * .09 - .098, q.y - .235, .014, .055, .005); if v > 0: h -= .006 * ss(0, .003, v) * ss(-.3, .3, sin(q.y * TAU / .016))
		return h, .018, .012), "hull")
	var fm := sleeve(A, B, tr, Vector3(0, 0, 1), x, -1.15, 2.0, .085, .4); for q: Array in [[.24, .28], [.24, .78], [.62, .26], [.62, .82]]: var r: Dictionary = fm.call(q[0], q[1]); rivet(t, r.p + r.n * .02, r.n, .0062)
	Smith.on(t, plate(Vector2(.26, .2), sleeve(A, B, tr, Vector3(0, 0, -1), x, -1.1, 1.1, .14, .37), func(q: Dictionary) -> float: return minf(minf(q.y - .16, .35 - q.y), (.88 - absf(q.th)) * .09), func(q: Dictionary, e: float) -> float: return gv(e - .012) + gv(absf(q.x) - .022) + .004 * ss(.02, .016, absf(q.x)), .011, .009), "frame")
	for y: float in [.19, .3]: Smith.on(t, plate(Vector2(.4, .035), sleeve(A, B, tr, Vector3(0, 0, -1), x, -2.3, 2.3, y - .016, y + .016), func(q: Dictionary) -> float: return .011 - absf(q.y - y), Callable(), .008, .003), "webbing")
	if x < 0: var h := Forge.hub(t, "", Vector3(x * .232, .79, .0), Vector3(-.05, 0, x * .05)); Smith.on(h, Smith.slab([[-.032, .07], [.04, .07], [.03, -.02], [.022, -.1], [-.018, -.1], [-.03, -.02]], .038, .007, .01), "polymer"); Smith.on(h, Smith.slab([[-.028, .06], [-.022, .115], [-.058, .16], [-.075, .14], [-.05, .07]], .026, .006, .008), "grip"); Smith.on(h, Smith.bar(.042, .014, .076, .003), "webbing", Vector3(0, .04, .003))
	else: # knife in a sheath
		var h := Forge.hub(t, "", Vector3(x * .222, .78, .02), Vector3(-.08, 0, x * .06)); Smith.on(h, Smith.slab([[-.018, .06], [.018, .06], [.016, -.1], [0, -.122], [-.016, -.1]], .016, .004, .004), "polymer"); Smith.on(h, Smith.slab([[-.01, .066], [-.012, .15], [-.006, .156], [.012, .152], [.01, .066]], .018, .005, .004), "grip"); Smith.on(h, Smith.bar(.022, .01, .05, .003), "satin", Vector3(0, .064, 0)); Smith.on(h, Smith.bar(.02, .012, .04, .002), "webbing", Vector3(0, .0, 0))
	# knee: a cap over a hinge
	var K := Vector3(x * .13, .515, .035); Smith.on(s, plate(Vector2(.22, .22), dome(K, Vector3(0, .05, 1), Vector3(.076, .086, .074), 1.35), func(q: Dictionary) -> float: return box2(q.a, q.b, .062 - .1 * maxf(0, -q.b), .078, .03), func(q: Dictionary, e: float) -> float: return gv(e - .013) + .006 * ss(.02, .026, e) + gv(q.b) * ss(.024, .028, e), .018, .012), "hull"); for z: float in [-1.0, 1.0]: Smith.on(s, Smith.turn([[-.02, .034], [.006, .034], [.012, .028], [.012, .018], [.006, .016], [.006, 0]], 32, .003), "titan", K + Vector3(z * .07, 0, -.02), Vector3(0, PI / 2 * z, 0))
	# greave with a keel, calf plate, straps
	var S := Vector3(x * .13, .48, .025); var F := Vector3(x * .13, .12, -.02); var sr := [[0, .066, .072, .066], [.35, .072, .07, .082], [.8, .058, .058, .062], [1, .056, .058, .058]]
	Smith.on(s, plate(Vector2(.3, .34), sleeve(S, F, sr, Vector3(0, 0, 1), x, -1.75, 1.75, .02, .35), func(q: Dictionary) -> float: return minf(minf(q.y - .045 - .012 * absf(q.th), .335 - q.y), (1.6 - absf(q.th)) * .07), func(q: Dictionary, e: float) -> float: return gv(e - .013) + .012 * pow(maxf(0, 1 - absf(q.x) / .03), 1.5) * ss(.33, .28, q.y) + gv(absf(q.x) - .045) + gv(q.y - .27), .015, .010), "hull")
	Smith.on(s, plate(Vector2(.05, .1), sleeve(S, F, sr, Vector3(0, 0, 1), x, .72, 1.2, .1, .22), func(q: Dictionary) -> float: return box2((q.th - .96) * .07, q.y - .16, .008, .04, .002), Callable(), .019, .003), "hullred")
	Smith.on(s, plate(Vector2(.24, .24), sleeve(S, F, sr, Vector3(0, 0, -1), x, -1.4, 1.4, .06, .31), func(q: Dictionary) -> float: return minf(minf(q.y - .08, .295 - q.y), (1.2 - absf(q.th)) * .07), func(q: Dictionary, e: float) -> float: return gv(e - .011) - .005 * ss(-.3, .3, sin(q.y * TAU / .022)) * ss(.018, .024, e), .011, .008), "frame")
	# boot: lugged sole, toe cap, ankle plates, buckles
	var c := x * .135; Smith.on(k, Smith.slab([[-.105, .0, .006], [-.108, .03, .008], [.165, .03, .012], [.178, .018, .01], [.165, .0, .012], [.05, .003], [.04, .010], [-.02, .010], [-.03, .0]], .122, .008, .004), "grip", Vector3(c, 0, 0)); for i in 9: Smith.on(k, Smith.bar(.126, .012, .012, .003), "polymer", Vector3(c, .009, -.092 + i * .031 if i < 3 else -.03 + i * .022))
	Smith.on(k, Smith.slab([[-.098, .028], [-.1, .1, .02], [-.075, .165, .012], [.045, .165, .02], [.06, .115, .04], [.12, .09, .03], [.16, .055, .02], [.165, .028]], .112, .026, .008, 0, 5), "polymer", Vector3(c, 0, 0)); Smith.on(k, Smith.slab([[.075, .024], [.07, .104, .008], [.115, .098, .03], [.168, .062, .03], [.176, .024]], .122, .024, .006, 0, 5), "hull", Vector3(c, 0, 0)); Smith.on(k, Smith.slab([[-.106, .026], [-.108, .1, .014], [-.055, .092, .014], [-.045, .026]], .12, .018, .006, 0, 4), "hull", Vector3(c, 0, 0))
	for z: float in [-1.0, 1.0]: Smith.on(k, Smith.turn([[-.01, .03], [.006, .03], [.011, .024], [.011, .012], [.007, .01], [.007, 0]], 30, .003), "titan", Vector3(c + z * .056, .115, -.018), Vector3(0, PI / 2 * z, 0))
	for i in 2: Smith.on(k, Smith.bar(.124, .016, .012, .004), "webbing", Vector3(c, .092 + i * .028, .07 - i * .02), Vector3(-.6, 0, 0)); Smith.on(k, Smith.bar(.02, .022, .012, .003), "titan", Vector3(c + x * .03, .096 + i * .028, .074 - i * .02), Vector3(-.6, 0, 0))
# ---------------------------------------------------------------- wearing it
## A copy to put on a body: one child per bone, named after it.
static func wear(bias := 1.0) -> Node3D:
	var n := (load("res://models/marine_suit.scn") as PackedScene).instantiate() as Node3D
	for m: MeshInstance3D in n.find_children("Plates", "MeshInstance3D", true, false):
		m.lod_bias = bias
		for i in m.mesh.get_surface_count(): m.set_surface_override_material(i, Smith.fin(m.mesh.surface_get_name(i)))
	return n
## A bone's place in one frame of the baked clips.
static func bone(im: Image, b: int, f: int) -> Transform3D:
	var r := []; for i in 3: r.append(im.get_pixel(b * 3 + i, f))
	return Transform3D(Vector3(r[0].r, r[1].r, r[2].r), Vector3(r[0].g, r[1].g, r[2].g), Vector3(r[0].b, r[1].b, r[2].b), Vector3(r[0].a, r[1].a, r[2].a))
## Bought armour repaints his plates in its own metal and takes the place of what it would bury.
static func under(n: Node3D, id: String) -> void:
	for b: Node3D in n.get_children(): b.visible = not String(b.name).ends_with("_") or id == "" or id == "echo" and b.name != &"spine_"
	for m: MeshInstance3D in n.find_children("Plates", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count(): if m.mesh.surface_get_name(i) == "hull": m.set_surface_override_material(i, Smith.fin("hull" if id == "" else "h_" + id))
## Hubs ending in _ share a bone with their namesake but come off on their own.
static func which(b: Node, names: Array) -> int: return names.find(String(b.name).trim_suffix("_"))
