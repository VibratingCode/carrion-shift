extends Kit
## The world outside: trees, streets, a playground, a graveyard and what drove in and never left.
static func bark(k := 1.0) -> Material: return K(Color(.13 * k, .095 * k, .065 * k), .95)
## Bark that is not a smooth pipe: ridges run up it.
static func trunk(n: Node3D, f: Variant, r0: float, r1: float, pts: Array, ridges := 7.0, deep := .12) -> void:
	var c := Curve3D.new()
	for i in pts.size():
		var t: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]) * .18
		c.add_point(pts[i], -t, t)
	var l := c.get_baked_length()
	Smith.on(n, Forge.grid(44, 36, func(u: float, v: float) -> Vector3:
		var t := 1 - u
		var p := c.sample_baked(t * l)
		var d := (c.sample_baked(minf(t * l + .02, l)) - c.sample_baked(maxf(t * l - .02, 0))).normalized()
		var x := d.cross(Vector3.FORWARD if absf(d.z) < .8 else Vector3.RIGHT).normalized()
		var z := x.cross(d)
		var a := v * TAU
		var r := lerpf(r0, r1, pow(t, .7)) * (1 + deep * sin(a * ridges + t * 9) + deep * .6 * sin(a * (ridges * 2 + 1) - t * 23)) * (1 + .7 * pow(1 - t, 14) * (1 + .5 * sin(a * 5)))
		return p + x * cos(a) * r + z * sin(a) * r), fin(f))
static func windows(n: Node3D, x: float, z0: float, z1: float, y0: float, y1: float, broken := false) -> void:
	for s: int in [-1, 1]:
		B(n, glass(Color(.03, .05, .06), .85) if not broken or s < 0 else "ink", Vector3(.02, y1 - y0, z1 - z0), Vector3(s * x, (y0 + y1) / 2, (z0 + z1) / 2))
static func van_(n: Node3D, f: Variant, w: float, prof: Array) -> void: S(n, f, prof, w, Vector3(), Vector3(), .06)
static func wheelset(n: Node3D, x: float, zs: Array, r := .36, flat := -1) -> void:
	var i := 0
	for z: float in zs:
		for s: int in [-1, 1]:
			tyre(n, Vector3(s * x, r - (.06 if i == flat else 0.0), z), r, .22)
			C(n, "ink", r * 1.18, .02, Vector3(s * (x - .1), r + .02, z), Vector3(0, 0, -PI / 2), 34)
			i += 1
static func swing_(n: Node3D, p: Vector3, l: float, k: float, seat: Variant, sp := 1.0) -> Node3D:
	var h := hub(n, ["rock", sp, k], p)
	for s: int in [-1, 1]:
		for i in int(l / .06):
			R(h, "satin", .022, .005, Vector3(s * .2, -i * .06 - .03, 0), Vector3(0, PI / 2 * (i % 2), 0), 10)
	S(h, seat, [[-.1, 0], [.1, 0], [.1, .025], [-.1, .025]], .46, Vector3(0, -l - .02, 0), Vector3(), .008)
	return h
static func grassy(n: Node3D, count: int, r: float, h: float, sd: int, a := Color(.05, .1, .02), b := Color(.16, .2, .05)) -> void:
	leafy(n, count * 3, h * 1.15, sd, func(q: RandomNumberGenerator, _k: float) -> Array: var t := q.randf() * TAU; var d := sqrt(q.randf()) * r; return [Vector3(cos(t) * d, 0, sin(t) * d), Vector3(cos(t) * .2, 1.6, sin(t) * .2), .8], a, b, 1.0, .055)
static func build(n: Node3D, id: String) -> void:
	match id:
		"pine":
			trunk(n, bark(.9), .17, .02, [Vector3(), Vector3(.03, 1.8, 0), Vector3(-.02, 3.6, .02), Vector3(0, 5.2, 0)])
			for i in 34: # boughs that hang, thick with needles
				var t := i / 33.0
				var a := i * 2.4
				var y := lerpf(.9, 5.0, t)
				var l := lerpf(1.25, .15, pow(t, .85)) * (1 + .15 * sin(i * 5.0))
				var u := Vector3(cos(a), 0, sin(a))
				var e := u * l + Vector3(0, y - .3 * l, 0)
				W(n, bark(.8), func(q: float) -> float: return .02 * (1 - q) + .004, [Vector3(0, y, 0), u * l * .5 + Vector3(0, y + .02, 0), e], 6, 10)
				leafy(n, int(190 * l) + 24, .075, i + 3, func(r: RandomNumberGenerator, _k: float) -> Array:
					var q := pow(r.randf(), .7)
					var side := u.cross(Vector3.UP)
					var w := (1 - q) * .34 * l + .05
					var o := r.randf_range(-1, 1)
					var p := Vector3(0, y, 0).lerp(e, q) + side * o * w + Vector3(0, .03 - .12 * absf(o) * l + .04 * sin(q * PI), 0)
					return [p, u * .9 + side * o * 1.2 + Vector3(0, -.25, 0), .45 + .55 * q], Color(.012, .045, .022), Color(.035, .085, .03), .8)
		"oak":
			var f := bark(1.1)
			trunk(n, f, .24, .15, [Vector3(), Vector3(.05, .9, .02), Vector3(.0, 1.9, .05)], 8, .16)
			var tips := []
			for i in 7:
				var a := i * TAU / 7 + .3
				var e := Vector3(cos(a) * (1.15 + .2 * sin(i * 3.0)), 3.0 + .5 * sin(i * 2.0), sin(a) * (1.15 + .2 * cos(i * 2.0)))
				trunk(n, f, .1, .025, [Vector3(0, 1.75, .05), Vector3(cos(a) * .4, 2.35, sin(a) * .4), e], 6, .13)
				tips.append(e)
			trunk(n, f, .11, .02, [Vector3(0, 1.8, .05), Vector3(.1, 2.8, 0), Vector3(-.05, 3.9, .1)], 6, .13)
			tips.append(Vector3(-.05, 4.0, .1))
			for i in tips.size():
				leafy(n, 720, .13, 40 + i, Wilds.round_(tips[i], Vector3(.85, .58, .85)), Color(.02, .055, .012), Color(.085, .14, .03))
			for i in 5:
				M(n, K(Color(.05, .09, .02), 1), .09, Vector3(cos(i * 1.3) * .24, .06 + .25 * (i % 3), sin(i * 1.3) * .24), Vector3(1, 1.3, .7), .5, i, 16)
			R(n, "strapping", .2, .012, Vector3(.0, 1.25, .03), Vector3(PI / 2, 0, 0), 24) # a rope, with nothing on it
			W(n, "strapping", .011, [Vector3(.2, 1.25, .05), Vector3(.23, .8, .06), Vector3(.22, .5, .05)], 7, 14)
		"birch":
			var f := K(Color(.62, .6, .54), .8)
			for t in 2:
				var x := -.12 + t * .28
				var top := Vector3(x + (.25 if t else -.2), 3.9 - t * .5, .1 - t * .3)
				trunk(n, f, .08, .015, [Vector3(x, 0, 0), Vector3(x + .02, 1.5, .04), top], 5, .04)
				for i in 16:
					var y := .15 + i * .19
					var q := y / top.y
					var p := Vector3(lerpf(x, top.x, q * q), y, lerpf(0, top.z, q * q))
					M(n, K(Color(.03, .028, .025), 1), .034, p + Vector3(cos(i * 2.2) * .062, 0, sin(i * 2.2) * .062) * (1 - .6 * q), Vector3(1.1, .3 + .3 * float(i % 4 == 0), 1.1), .5, i, 12)
				for i in 13:
					var a := i * 2.4 + t
					var y := 1.6 + i * .17
					var q := minf(1, y / top.y)
					var p := Vector3(lerpf(x, top.x, q * q), y, lerpf(0, top.z, q * q))
					var e := p + Vector3(cos(a) * .62, .25, sin(a) * .62) * (1.15 - q * .6)
					W(n, bark(.7), .008, [p, p.lerp(e, .6) + Vector3(0, .08, 0), e, e + Vector3(cos(a) * .05, -.3, sin(a) * .05)], 5, 14)
					leafy(n, 105, .075, i + t * 20, func(r: RandomNumberGenerator, _k: float) -> Array: var k := r.randf(); return [p.lerp(e, .35 + .65 * k) + Vector3(r.randfn(0, .09), -r.randf() * .42 * k, r.randfn(0, .09)), Vector3(r.randfn(0, .4), -.8, r.randfn(0, .4)), .85], Color(.14, .12, .015), Color(.28, .2, .03), 1.6)
		"bramble":
			for i in 5:
				leafy(n, 360, .075, i, Wilds.round_(Vector3(cos(i * 1.4) * .42, .36 + .08 * (i % 2), sin(i * 1.4) * .36), Vector3(.42, .36, .4)), Color(.02, .055, .015), Color(.075, .12, .03), .8)
			for i in 13:
				var a := i * 2.4
				W(n, K(Color(.13, .05, .035)), .007, [Vector3(cos(a) * .15, 0, sin(a) * .15), Vector3(cos(a) * .5, .75 + .1 * sin(i), sin(a) * .5), Vector3(cos(a) * .9, .5, sin(a) * .85), Vector3(cos(a) * 1.0, .12, sin(a) * .95)], 6, 24)
			for i in 26:
				M(n, K([Color(.02, .006, .03), Color(.2, .02, .02)][i % 2], .3), .022, Vector3(cos(i * 2.4) * (.35 + .02 * i), .35 + .3 * absf(sin(i * 3.0)), sin(i * 2.4) * (.32 + .02 * i)), Vector3.ONE, .3, i, 10)
		"reeds":
			for i in 34:
				var a := i * 2.4
				var r := .1 * sqrt(i)
				var p := Vector3(cos(a) * r, 0, sin(a) * r * .8)
				var h := 1.15 + .4 * sin(i * 3.0)
				var e := p + Vector3(cos(a) * .12, h, sin(a) * .12)
				W(n, K(Color(.17, .16, .06)), .006, [p, p.lerp(e, .5), e], 5, 8)
				if i % 2 == 0:
					V(n, K(Color(.12, .06, .025), 1), [[0, .006], [.01, .02], [.17, .02], [.18, .005], [.25, .003]], e - Vector3(0, .05, 0), Vector3(sin(a) * .1, 0, -cos(a) * .1), 12)
			leafy(n, 520, .85, 5, func(q: RandomNumberGenerator, _k: float) -> Array: var t := q.randf() * TAU; var d := sqrt(q.randf()) * .6; return [Vector3(cos(t) * d, 0, sin(t) * d * .8), Vector3(cos(t) * .3, 2.6, sin(t) * .3), .8], Color(.06, .09, .02), Color(.17, .17, .05), 1.4, .03)
			paint(n, 15, Vector2(1.7, 1.4), Color.WHITE, Vector3(0, .031, 0))
		"wildflow":
			grassy(n, 420, .75, .2, 4)
			for i in 34:
				var a := i * 2.4
				var r := .125 * sqrt(i)
				var e := Vector3(cos(a) * r, .24 + .11 * sin(i * 3.0), sin(a) * r)
				L(n, "olive", .003, Vector3(cos(a) * r * .95, 0, sin(a) * r * .95), e)
				var c := K([Color(.62, .08, .05), Color(.65, .62, .55), Color(.65, .45, .04), Color(.2, .16, .5)][i % 4], .7)
				for q in 6:
					O(n, c, .02, e + Vector3(cos(q * TAU / 6) * .021, .003, sin(q * TAU / 6) * .021), Vector3(1, .3, 1), 8)
				O(n, "ink" if i % 4 == 0 else "hazard", .011, e + Vector3(0, .008, 0), Vector3(1, .6, 1), 8)
		"shrooms":
			for i in 15:
				var a := i * 2.4
				var r := .13 * sqrt(i)
				var p := Vector3(cos(a) * r, 0, sin(a) * r)
				var s := .55 + .55 * absf(sin(i * 2.1))
				if i < 2:
					s = 1.7
				V(n, "ivory", [[0, .035 * s], [.02 * s, .025 * s], [.15 * s, .018 * s]], p, Vector3(.1 * sin(i * 3.0), 0, .1 * cos(i * 2.0)), 14)
				var top := p + Vector3(-.15 * s * .1 * cos(i * 2.0), .13 * s, .15 * s * .1 * sin(i * 3.0))
				V(n, K(Color(.5, .035, .02), .35), [[.0, .085 * s], [.012 * s, .09 * s], [.04 * s, .07 * s], [.065 * s, .03 * s], [.07 * s, 0]], top, Vector3(), 26)
				V(n, "ivory", [[-.004 * s, .02 * s], [.006 * s, .083 * s]], top, Vector3(), 26)
				for q in 7:
					var b := q * 2.4
					var d := .02 + .008 * q
					O(n, "ivory", .009 * s, top + Vector3(cos(b) * d * s, (.069 - d * d * 7.5) * s, sin(b) * d * s), Vector3(1, .5, 1), 8)
			grassy(n, 170, .7, .12, 9)
		"fallenlog":
			trunk(n, bark(1.1), .24, .2, [Vector3(-1.05, .2, .1), Vector3(-.3, .22, -.03), Vector3(.45, .2, .03), Vector3(1.05, .22, -.08)], 9, .13)
			for s: int in [-1, 1]:
				for i in 4:
					V(n, K(Color(.3, .2, .1).darkened(.18 * i), .95), [[0, .21 - i * .05], [.006 + i * .002, .2 - i * .05], [.007 + i * .002, 0]], Vector3(s * 1.04, .2 + .01 * s, .1 if s < 0 else -.08), Vector3(0, 0, -s * PI / 2), 28)
			for i in 15:
				M(n, K(Color(.06, .11, .025), 1), .1, Vector3(-.95 + i * .14, .4 + .015 * sin(i * 2.0), .05 * sin(i * 3.0)), Vector3(1.2, .35, 1.1), .7, i, 18)
			for i in 6:
				V(n, K(Color(.45, .26, .09), .7), [[0, .015], [.01, .075], [.022, .07], [.03, .01]], Vector3(-.6 + i * .21, .2 + .06 * sin(i * 3.0), .235), Vector3(.2, 0, 0), 20)
			trunk(n, bark(1.0), .05, .02, [Vector3(.3, .35, 0), Vector3(.42, .6, .05), Vector3(.55, .72, .12)], 5, .1)
			grassy(n, 200, 1.0, .16, 12)
		"crag":
			for i in 7:
				var a := i * 2.4
				var s := [.52, .36, .33, .24, .2, .16, .13][i] as float
				var r := [0, .52, .55, .68, .72, .8, .82][i] as float
				M(n, K(Color(.2, .195, .185).lightened(.04 * (i % 3)), .95), s, Vector3(cos(a) * r, s * .55, sin(a) * r), Vector3(1.1, .95 + .35 * float(i == 0), .9), .38, i + 3, 46)
				M(n, K(Color(.055, .095, .025), 1), s * .55, Vector3(cos(a) * r - .03, s * (1.35 + .35 * float(i == 0)), sin(a) * r), Vector3(1.2, .3, 1), .6, i, 22)
			grassy(n, 260, .98, .2, 14)
		"parkgate":
			for x: int in [-1, 1]:
				B(n, K(Color(.24, .21, .18), .95), Vector3(.42, 2.2, .42), Vector3(x * 1.25, 1.1, 0))
				for i in 6:
					for q in 4:
						B(n, K(Color(.29, .255, .22).darkened(.1 * ((i + q) % 3)), .95), Vector3(.44, .3, .03) if q < 2 else Vector3(.03, .3, .44), Vector3(x * 1.25, .2 + i * .35, 0) + [Vector3(0, 0, .21), Vector3(0, 0, -.21), Vector3(.21, 0, 0), Vector3(-.21, 0, 0)][q])
				V(n, K(Color(.3, .27, .24), .9), [[0, .33], [.08, .34], [.1, .25], [.18, .1], [.2, .16], [.32, .17], [.44, .1], [.47, 0]], Vector3(x * 1.25, 2.2, 0), Vector3(), 26)
				var h := Node3D.new()
				h.position = Vector3(x * 1.02, 0, 0)
				h.rotation.y = x * (1.15 if x > 0 else .3)
				n.add_child(h)
				for i in 8:
					var u := -x * (.06 + i * .125)
					var top := 1.55 + .45 * sin(i / 7.0 * PI / 2)
					L(h, "ink", .012, Vector3(u, .08, 0), Vector3(u, top, 0))
					V(h, "ink", [[0, .012], [.03, .028], [.12, 0]], Vector3(u, top, 0), Vector3(), 10)
				for y: float in [.14, .75, 1.45]:
					B(h, "ink", Vector3(.95, .035, .025), Vector3(-x * .5, y, 0))
				for i in 3:
					W(h, "ink", .008, [Vector3(-x * (.2 + i * .28), .85, .0), Vector3(-x * (.1 + i * .28), 1.05, .0), Vector3(-x * (.22 + i * .28), 1.22, .0), Vector3(-x * (.3 + i * .28), 1.08, .0), Vector3(-x * (.2 + i * .28), 1.02, .0)], 6, 26)
			W(n, "rust", .02, [Vector3(-.15, 1.0, .35), Vector3(-.2, .6, .4), Vector3(-.3, .03, .5), Vector3(-.05, .02, .6)], 7, 24)
		"guardhut":
			B(n, Kit.wood(.19), Vector3(1.4, 2.0, 1.2), Vector3(0, 1.05, 0))
			for q in 2:
				for i in 11:
					B(n, Kit.wood(.17 + .03 * (i % 3)), Vector3(1.44, .16, .02), Vector3(0, .14 + i * .182, (q * 2 - 1) * .61), Vector3((q * 2 - 1) * .05, 0, 0))
					B(n, Kit.wood(.17 + .03 * ((i + 1) % 3)), Vector3(.02, .16, 1.24), Vector3((q * 2 - 1) * .71, .14 + i * .182, 0), Vector3(0, 0, -(q * 2 - 1) * .05))
			B(n, "ink", Vector3(.62, 1.75, .05), Vector3(-.28, .95, .61))
			var d := Node3D.new()
			d.position = Vector3(-.59, .95, .65)
			d.rotation.y = -1.1
			n.add_child(d)
			B(d, Kit.wood(.24), Vector3(.6, 1.72, .04), Vector3(.3, 0, 0))
			for i in 2:
				B(d, Kit.wood(.17), Vector3(.52, .1, .02), Vector3(.3, -.5 + i, .03))
			O(d, "brassy", .025, Vector3(.53, 0, .04))
			B(n, "l_amber", Vector3(.42, .45, .02), Vector3(.36, 1.35, .625))
			for v: Array in [[Vector3(.46, .03, .04), Vector3(.36, 1.35, .63)], [Vector3(.03, .5, .04), Vector3(.36, 1.35, .63)], [Vector3(.52, .05, .1), Vector3(.36, 1.1, .65)], [Vector3(.52, .05, .06), Vector3(.36, 1.6, .64)]]:
				B(n, Kit.wood(.28), v[0], v[1])
			lamp(n, Color(1, .7, .35), 1.6, 4.5, Vector3(.36, 1.35, 1.1))
			for s: int in [-1, 1]:
				B(n, "rust", Vector3(1.7, .04, .95), Vector3(0, 2.32, s * .4), Vector3(s * .42, 0, 0))
				for i in 12:
					L(n, "rust", .02, Vector3(-.8 + i * .145, 2.53, s * .01), Vector3(-.8 + i * .145, 2.16, s * .84))
			C(n, "soot", .06, .7, Vector3(.45, 2.2, -.3))
			V(n, "soot", [[0, .1], [.08, .02]], Vector3(.45, 2.92, -.3))
			B(n, Kit.wood(.16), Vector3(.8, .1, .35), Vector3(-.28, .05, .8))
		"boomgate":
			B(n, "hazard", Vector3(.36, 1.0, .36), Vector3(-1.2, .5, 0))
			B(n, "ink", Vector3(.4, .05, .4), Vector3(-1.2, 1.02, 0))
			var h := Node3D.new() # rammed, and bent
			h.position = Vector3(-1.2, .92, .22)
			n.add_child(h)
			var pts := [Vector3(-.4, 0, 0), Vector3(.8, .02, 0), Vector3(1.3, .05, .12), Vector3(1.6, .3, .42), Vector3(2.3, .62, .75)]
			for i in 4:
				L(h, ["medred", "ceramic", "medred", "ceramic"][i], .045, pts[i], pts[i + 1])
				L(h, "ceramic" if i % 2 == 0 else "medred", .047, (pts[i] as Vector3).lerp(pts[i + 1], .35), (pts[i] as Vector3).lerp(pts[i + 1], .65))
			B(h, "cast", Vector3(.3, .3, .2), Vector3(-.45, 0, 0))
			C(n, "satin", .08, .1, Vector3(-1.2, .92, .16), Vector3(PI / 2, 0, 0))
			var l := hub(n, ["blink", 1.4, .0], Vector3(-1.2, 1.12, 0))
			O(l, "l_red", .06, Vector3())
			lamp(l, Color(1, .1, .05), 1.5, 5, Vector3(0, .2, 0))
			B(n, "ceramic", Vector3(.5, .5, .02), Vector3(-.35, 1.2, .27))
			T(n, "STOP", .17, "medred", Vector3(-.35, 1.14, .285))
			T(n, "STOP", .17, "medred", Vector3(-.35, 1.14, .255), Vector3(0, PI, 0))
			for i in 5:
				B(n, "ink", Vector3(.2, .014, .01), Vector3(-1.2, .3 + i * .034, -.182))
			B(n, "satin", Vector3(.3, .7, .01), Vector3(-1.2, .55, -.18))
		"billboard":
			for x: int in [-1, 1]:
				B(n, "rust", Vector3(.14, 2.0, .14), Vector3(x * .9, 1.0, 0))
				L(n, "rust", .035, Vector3(x * .9, .0, -.75), Vector3(x * .9, 1.9, -.06))
			B(n, "slate", Vector3(2.7, 1.45, .1), Vector3(0, 2.45, 0))
			B(n, K(Color(.36, .5, .5), .8), Vector3(2.56, 1.31, .01), Vector3(0, 2.45, .055))
			S(n, K(Color(.09, .22, .1), .9), [[-1.28, -.65], [1.28, -.65], [1.28, -.3], [.5, -.12], [-.3, -.33], [-1.28, -.18]], .004, Vector3(0, 2.45, .062), Vector3(0, PI / 2, 0), .001)
			O(n, K(Color(.8, .55, .1), .8), .24, Vector3(.85, 2.78, .06), Vector3(1, 1, .03), 34)
			T(n, "COME HOME", .3, "ceramic", Vector3(-.2, 2.52, .066))
			T(n, "to Mercy Falls", .15, "ceramic", Vector3(-.25, 2.3, .066))
			for i in 4: # a strip has come away
				S(n, "paper", [[0, 0], [.24, .02], [.22, -.4 - .1 * i], [.06, -.3 - .08 * i]], .004, Vector3(.45 + i * .18, 3.08 - i * .02, .1 + .02 * (i % 2)), Vector3(-.12, PI / 2 + .1 * i, 0), .001)
			T(n, "IT KNOWS THE WAY", .19, "medred", Vector3(-.1, 1.95, .075), Vector3(0, 0, .05))
			for x: int in [-1, 1]:
				W(n, "ink", .015, [Vector3(x * .8, 3.17, 0), Vector3(x * .8, 3.35, .15), Vector3(x * .8, 3.3, .42)], 7, 14)
				S(n, "ink", [[-.06, 0], [.08, -.02], [.05, .07], [-.05, .06]], .24, Vector3(x * .8, 3.24, .45), Vector3(), .01)
			lamp(n, Color(1, .92, .75), 1.8, 4, Vector3(-.8, 3.1, .6))
			for i in 6:
				B(n, "rust", Vector3(2.5, .05, .05), Vector3(0, 1.85 + i * .24, -.08))
		"waysign":
			L(n, Kit.wood(.16), .06, Vector3(), Vector3(.03, 2.5, 0))
			for i in 5:
				var h := Node3D.new()
				h.position = Vector3(.02, 2.3 - i * .3, 0)
				h.rotation = Vector3(0, [.3, 2.4, -.7, 1.6, .1][i], [.03, -.04, .02, .05, -.62][i])
				n.add_child(h)
				S(h, Kit.wood(.23 + .02 * (i % 3)), [[-.12, -.09], [.62, -.09], [.76, 0], [.62, .09], [-.12, .09]], .035, Vector3(0, 0, .06), Vector3(0, PI / 2, 0), .006)
				for s: int in [-1, 1]:
					T(h, ["TOWN", "HOSPITAL", "LAKE", "CHURCH", "OUT"][i], .1, "ceramic", Vector3(.27, -.035, .06 + s * .021), Vector3(0, 0 if s > 0 else PI, 0))
			M(n, "soot", .09, Vector3(.03, 2.58, 0), Vector3(.8, .85, 1.5), .15, 3, 26) # and a crow on it
			O(n, "soot", .05, Vector3(.03, 2.67, .11), Vector3(1, 1, 1.1), 18)
			V(n, "ink", [[0, .018], [.06, 0]], Vector3(.03, 2.665, .15), Vector3(PI / 2, 0, 0), 10)
			S(n, "soot", [[-.26, .0], [-.08, .01], [-.08, .035], [-.25, .02]], .07, Vector3(.03, 2.54, 0), Vector3(), .005)
			for s: int in [-1, 1]:
				O(n, "l_red", .007, Vector3(.03 + s * .038, 2.685, .135), Vector3.ONE, 8)
			grassy(n, 140, .35, .18, 3)
		"toolshed":
			S(n, "rust", [[-.7, .02], [.6, .02], [.6, 1.84], [-.7, 2.0]], 1.6)
			for i in 17:
				for s: int in [-1, 1]:
					L(n, "rust" if i % 4 else "slate", .03, Vector3(-.8 + i * .1, .04, -.05 + s * .65), Vector3(-.8 + i * .1, 1.83 if s > 0 else 1.99, -.05 + s * .65))
			for i in 13:
				for s: int in [-1, 1]:
					L(n, "rust" if i % 3 else "slate", .03, Vector3(s * .8, .04, -.65 + i * .1), Vector3(s * .8, 1.98 - i * .0123, -.65 + i * .1))
			B(n, "slate", Vector3(1.85, .05, 1.65), Vector3(0, 1.93, 0), Vector3(.12, 0, 0))
			for i in 18:
				L(n, "slate", .024, Vector3(-.88 + i * .104, 2.05, -.8), Vector3(-.88 + i * .104, 1.86, .8))
			B(n, "ink", Vector3(.72, 1.6, .03), Vector3(0, .84, .63))
			B(n, Kit.wood(.2), Vector3(.7, 1.58, .04), Vector3(.02, .84, .66))
			for i in 5:
				B(n, Kit.wood(.18 + .03 * (i % 3)), Vector3(.13, 1.58, .02), Vector3(-.26 + i * .14, .84, .685))
			W(n, "satin", .014, [Vector3(.28, .95, .7), Vector3(.45, .9, .72), Vector3(.52, .98, .7), Vector3(.4, 1.02, .73), Vector3(.28, .97, .7)], 7, 34)
			B(n, "brassy", Vector3(.06, .08, .03), Vector3(.4, .86, .73))
			L(n, Kit.wood(.3), .015, Vector3(-.65, .05, .85), Vector3(-.6, 1.4, .7))
			S(n, "steel", [[-.09, 0], [.09, 0], [.08, .26], [-.08, .26]], .012, Vector3(-.65, .0, .86), Vector3(0, PI / 2, 0), .003)
			for i in 4:
				C(n, "cast", .16 - .01 * i, .05, Vector3(.62, .0 + i * .05, .88), Vector3(), 26)
			rear(n, -.73, .95, 1.1, 1.0, "slate", 0)
		"ambul":
			van_(n, "ceramic", 1.8, [[-2.05, .45], [2.0, .45], [2.1, .62], [2.05, .95], [1.5, 1.1], [1.0, 1.72], [.7, 1.78], [.68, 2.3], [-2.05, 2.3]])
			wheelset(n, .84, [-1.35, 1.3], .37)
			windows(n, .905, .75, 1.3, 1.12, 1.6)
			S(n, glass(Color(.03, .05, .06), .85), [[1.5, 1.13], [1.52, 1.13], [1.06, 1.69], [1.04, 1.69]], 1.6, Vector3(0, .005, .01), Vector3(), .003)
			for s: int in [-1, 1]:
				B(n, "medred", Vector3(.012, .16, 3.6), Vector3(s * .905, .95, -.2))
				B(n, "medred", Vector3(.014, .6, .18), Vector3(s * .906, 1.72, -.8))
				B(n, "medred", Vector3(.014, .18, .6), Vector3(s * .906, 1.72, -.8))
				T(n, "AMBULANCE", .19, "medred", Vector3(s * .912, 1.22, -.75), Vector3(0, s * PI / 2, 0))
				B(n, "l_white", Vector3(.3, .16, .05), Vector3(s * .62, .8, 2.08))
				B(n, "l_red", Vector3(.12, .3, .03), Vector3(s * .82, .9, -2.06))
				L(n, "ink", .02, Vector3(s * .9, 1.25, 1.15), Vector3(s * 1.05, 1.3, 1.18))
				B(n, "ink", Vector3(.05, .24, .14), Vector3(s * 1.08, 1.34, 1.18))
			for i in 6:
				B(n, "ink", Vector3(.8, .025, .03), Vector3(0, .66 + i * .045, 2.09))
			B(n, "graphite", Vector3(1.8, .16, .14), Vector3(0, .5, 2.08))
			B(n, "graphite", Vector3(1.8, .14, .2), Vector3(0, .48, -2.1))
			# the back stands open. Someone was taken out of it, or in
			B(n, "ink", Vector3(1.4, 1.6, .02), Vector3(0, 1.4, -2.06))
			for s: int in [-1, 1]:
				var d := Node3D.new()
				d.position = Vector3(s * .74, 1.38, -2.08)
				d.rotation.y = s * 2.0
				n.add_child(d)
				B(d, "ceramic", Vector3(.7, 1.62, .05), Vector3(-s * .35, 0, 0))
				B(d, glass(Color(.03, .05, .06), .85), Vector3(.44, .5, .06), Vector3(-s * .35, .45, 0))
				B(d, "medred", Vector3(.7, .1, .055), Vector3(-s * .35, -.3, 0))
			lamp(n, Color(.8, 1, .95), 1.6, 3.5, Vector3(0, 1.7, -2.4))
			paint(n, 9, Vector2(.7, 1.3), Color.WHITE, Vector3(0, .034, -2.7))
			for s: int in [-1, 1]:
				var h := hub(n, ["blink", 3.1 if s > 0 else 3.3, .02], Vector3(s * .5, 2.38, .5))
				S(h, "l_red" if s < 0 else "l_blue", [[-.1, 0], [.1, 0], [.07, .1], [-.07, .1]], .5, Vector3(), Vector3(), .02)
				lamp(h, Color(1, .08, .04) if s < 0 else Color(.1, .3, 1), 2.6, 7, Vector3(0, .3, .2))
		"policecar":
			van_(n, "ink", 1.72, [[-2.0, .36], [1.95, .36], [2.02, .52], [1.95, .78], [1.0, .9], [-1.15, .93], [-1.95, .88], [-2.05, .62]])
			S(n, "ceramic", [[-.95, .4], [.72, .4], [.7, .9], [-.95, .92]], 1.745, Vector3(), Vector3(), .02)
			S(n, glass(Color(.03, .05, .06), .88), [[-1.2, .88], [.95, .88], [.38, 1.34], [-.68, 1.38]], 1.46, Vector3(), Vector3(), .05)
			S(n, "ceramic", [[-.72, 1.34], [.42, 1.32], [.36, 1.4], [-.66, 1.43]], 1.38, Vector3(), Vector3(), .03)
			wheelset(n, .8, [-1.25, 1.25], .33, 1)
			for s: int in [-1, 1]:
				T(n, "SHERIFF", .2, "ink", Vector3(s * .878, .6, -.1), Vector3(0, s * PI / 2, 0))
				B(n, "l_white", Vector3(.3, .13, .04), Vector3(s * .62, .66, 1.98))
				B(n, "crimson", Vector3(.34, .13, .04), Vector3(s * .6, .7, -2.0))
				for q: Array in [[.68, .32, 1.36], [-.95, -.62, 1.4], [-.12, -.1, 1.38]]:
					L(n, "ink", .03, Vector3(s * .72, .9, q[0]), Vector3(s * .67, q[2], q[1]))
				var h := hub(n, ["blink", 3.4 if s > 0 else 3.6, .02], Vector3(s * .32, 1.42, -.1))
				S(h, "l_red" if s < 0 else "l_blue", [[-.1, 0], [.1, 0], [.07, .09], [-.07, .09]], .5, Vector3(), Vector3(), .02)
				lamp(h, Color(1, .08, .04) if s < 0 else Color(.1, .3, 1), 2.8, 7, Vector3(0, .3, .1))
			B(n, "graphite", Vector3(1.4, .3, .08), Vector3(0, .6, 2.06))
			B(n, "graphite", Vector3(1.7, .13, .12), Vector3(0, .42, -2.03))
			var d := Node3D.new() # his door was torn open and he is not in it
			d.position = Vector3(.87, .64, .68)
			d.rotation.y = 1.0
			n.add_child(d)
			S(d, "ceramic", [[-.75, -.24], [0, -.24], [0, .26], [-.75, .26]], .05, Vector3(), Vector3(), .015)
			for i in 3:
				L(d, "ink", .012, Vector3(.03, .15 - i * .09, -.6), Vector3(.03, .1 - i * .09, -.25))
			paint(n, 22, Vector2(.9, .8), Color.WHITE, Vector3(1.35, .034, .2))
			for i in 9:
				C(n, "brassy", .009, .03, Vector3(1.2 + .2 * sin(i * 2.4), .014, .75 + .2 * cos(i * 2.4)), Vector3(PI / 2, i, 0), 8)
		"buswreck":
			var h := Node3D.new()
			h.rotation = Vector3(0, 0, .05)
			n.add_child(h)
			var f := K(Color(.55, .36, .04), .55)
			van_(h, f, 2.1, [[-3.2, .5], [3.1, .5], [3.2, .75], [3.15, 2.45], [3.0, 2.6], [-3.1, 2.6], [-3.2, 2.45]])
			wheelset(h, .98, [-2.0, 2.05], .45, 2)
			for s: int in [-1, 1]:
				for i in 7:
					var z := -2.75 + i * .8
					if (i * 3 + s) % 4 == 0: # knocked out, from inside
						B(h, K(Color(.004, .004, .004)), Vector3(.02, .66, .66), Vector3(s * 1.055, 1.85, z))
						for k in 6:
							S(h, glass(Color(.5, .7, .7), .4), [[-.07, 0], [.07, 0], [.02 * sin(k), .1 + .08 * absf(sin(k * 2.0 + i))]], .006, Vector3(s * 1.066, 1.52, z - .27 + k * .11), Vector3(), .001)
					else:
						B(h, glass(Color(.03, .05, .06), .88), Vector3(.02, .66, .66), Vector3(s * 1.055, 1.85, z))
				for y: float in [.85, 1.25]:
					B(h, "ink", Vector3(.02, .05, 6.1), Vector3(s * 1.057, y, 0))
				B(h, "l_amber" if s < 0 else "ink", Vector3(.24, .24, .04), Vector3(s * .78, .95, 3.19))
				B(h, "crimson", Vector3(.16, .3, .03), Vector3(s * .85, 1.0, -3.2))
				T(h, "MERCY FALLS SCHOOL", .2, "ink", Vector3(s * 1.07, .97, -.1), Vector3(0, s * PI / 2, 0))
			B(h, glass(Color(.03, .05, .06), .88), Vector3(1.8, .85, .02), Vector3(0, 1.8, 3.17))
			for i in 9:
				L(h, "chrome", .003, Vector3(.35, 1.75, 3.185), Vector3(.35 + cos(i * .7) * .45, 1.75 + sin(i * .7) * .35, 3.185))
			B(h, "ink", Vector3(1.0, .2, .03), Vector3(0, 2.4, 3.16))
			T(h, "SCHOOL BUS", .12, f, Vector3(0, 2.36, 3.18))
			for i in 7:
				B(h, "ink", Vector3(1.0, .03, .03), Vector3(0, .8 + i * .07, 3.19))
			B(h, "graphite", Vector3(2.1, .2, .15), Vector3(0, .5, 3.2))
			B(h, "graphite", Vector3(2.1, .2, .15), Vector3(0, .5, -3.22))
			B(h, "ink", Vector3(.75, 1.35, .02), Vector3(0, 1.55, -3.2)) # the back way out hangs open
			B(h, f, Vector3(.72, 1.33, .05), Vector3(.62, 1.55, -3.5), Vector3(0, 1.25, 0))
			for i in 9:
				M(h, "rust", .16, Vector3((1 if i % 2 else -1) * 1.0, .62 + .1 * (i % 3), -2.8 + i * .7), Vector3(.35, .8, 1.5), .5, i, 18)
			paint(n, 9, Vector2(.9, 1.4), Color.WHITE, Vector3(-.1, .034, -3.6))
		"pickup":
			var f := K(Color(.06, .16, .2), .5)
			van_(n, f, 1.75, [[-2.2, .5], [2.1, .5], [2.2, .7], [2.15, 1.0], [1.15, 1.1], [-.45, 1.1], [-.45, .75], [-2.2, .75]])
			for s: int in [-1, 1]:
				S(n, f, [[-2.2, .7], [-.4, .7], [-.4, 1.1], [-2.2, 1.08]], .08, Vector3(s * .83, 0, 0), Vector3(), .015)
			S(n, f, [[-2.22, .55], [-2.15, .55], [-2.15, 1.08], [-2.22, 1.08]], 1.7, Vector3(), Vector3(), .015)
			S(n, glass(Color(.03, .05, .06), .88), [[-.45, 1.08], [1.12, 1.08], [.6, 1.64], [-.38, 1.66]], 1.5, Vector3(), Vector3(), .04)
			S(n, f, [[-.42, 1.62], [.62, 1.6], [.56, 1.69], [-.38, 1.71]], 1.45, Vector3(), Vector3(), .025)
			for s: int in [-1, 1]:
				for q: Array in [[1.06, .6, 1.62], [-.42, -.36, 1.66], [.35, .3, 1.64]]:
					L(n, f, .035, Vector3(s * .76, 1.1, q[0]), Vector3(s * .7, q[2], q[1]))
				B(n, "l_white" if s < 0 else "ink", Vector3(.28, .17, .04), Vector3(s * .66, .84, 2.17))
				B(n, "crimson", Vector3(.1, .24, .03), Vector3(s * .8, .9, -2.23))
			wheelset(n, .82, [-1.4, 1.4], .4)
			lamp(n, Color(1, .92, .75), 1.6, 6, Vector3(-.66, .84, 2.7))
			B(n, "ink", Vector3(1.0, .22, .03), Vector3(0, .82, 2.19))
			B(n, "satin", Vector3(1.8, .16, .12), Vector3(0, .58, 2.22))
			B(n, "satin", Vector3(1.75, .12, .12), Vector3(0, .54, -2.27))
			for i in 7: # everything they could carry
				B(n, ["canvas", "hide", "medred", "cylgreen", "paper", "canvas", "cylblue"][i], Vector3(.45, .32, .4) * (.8 + .08 * (i % 4)), Vector3(-.45 + (i % 3) * .45, .92 + .3 * (i / 3), -.8 - .5 * (i % 2) - .15 * (i / 3)), Vector3(0, .3 * sin(i * 3.0), .05 * sin(i)))
			B(n, "canvas", Vector3(1.3, .16, 1.5), Vector3(.05, 1.62, -1.2), Vector3(.12, .1, .06))
			for z: float in [-.8, -1.6]:
				W(n, "strapping", .012, [Vector3(-.86, 1.05, z), Vector3(-.6, 1.72, z), Vector3(.7, 1.78, z), Vector3(.86, 1.05, z)], 6, 24)
		"burntcar":
			var f := K(Color(.045, .035, .03), 1)
			van_(n, f, 1.66, [[-1.9, .32], [1.85, .32], [1.92, .5], [1.85, .7], [.95, .82], [-.95, .85], [-1.85, .82], [-1.95, .55]])
			S(n, K(Color(.004, .004, .004)), [[-1.0, .84], [.85, .82], [.8, .88], [-.95, .9]], 1.35, Vector3(), Vector3(), .01)
			for s: int in [-1, 1]:
				for q: Array in [[.8, .3, 1.24], [-.98, -.6, 1.28], [-.1, -.08, 1.27]]:
					L(n, f, .03, Vector3(s * .7, .82, q[0]), Vector3(s * .62, q[2], q[1]))
				L(n, f, .035, Vector3(s * .62, 1.25, .3), Vector3(s * .62, 1.29, -.62))
				for z: float in [-1.2, 1.2]:
					V(n, "rust", [[-.08, .0], [-.08, .2], [-.05, .22], [.05, .22], [.08, .2], [.08, 0]], Vector3(s * .74, .22, z), Vector3(0, 0, PI / 2), 24)
			for i in 12:
				W(n, "rust", .006, [Vector3(-.35 + (i % 4) * .22, .86, -.55 + (i / 4) * .35), Vector3(-.32 + (i % 4) * .22, 1.0, -.5 + (i / 4) * .35), Vector3(-.35 + (i % 4) * .22, 1.1, -.55 + (i / 4) * .35)], 5, 10)
			R(n, f, .17, .014, Vector3(-.35, 1.02, .45), Vector3(-.5, 0, 0), 28)
			var d := Node3D.new()
			d.position = Vector3(0, .83, .95)
			d.rotation.x = -.95
			n.add_child(d)
			B(d, f, Vector3(1.45, .025, .85), Vector3(0, 0, .42))
			for i in 9:
				M(n, "soot", .15, Vector3(-.4 + (i % 3) * .4, .72, 1.05 + (i / 3) * .25), Vector3(1.2, .6, 1), .7, i, 18)
			fire(n, Vector3(.1, .78, 1.3), .75)
			fire(n, Vector3(-.3, .9, -.3), .45, false)
			stain(n, Color(.012, .01, .009), .95, Vector3(0, .003, 0), Vector3(1.2, 1, 2.1))
		"petrol":
			B(n, "cast", Vector3(1.0, .14, .7), Vector3(0, .07, 0))
			S(n, "medred", [[-.22, 0], [.22, 0], [.2, 1.3], [.16, 1.42], [-.16, 1.42], [-.2, 1.3]], .66, Vector3(0, .14, 0), Vector3(), .03)
			for s: int in [-1, 1]:
				var h := Node3D.new()
				h.rotation.y = 0.0 if s > 0 else PI
				n.add_child(h)
				B(h, "ceramic", Vector3(.54, .42, .02), Vector3(0, 1.2, .215))
				for i in 3:
					B(h, "ink", Vector3(.3, .075, .01), Vector3(0, 1.33 - i * .115, .228))
					T(h, ["66.6", "13.0", "0.00"][i], .055, "l_amber", Vector3(.02, 1.31 - i * .115, .236))
				B(h, "ceramic", Vector3(.54, .34, .015), Vector3(0, .6, .225))
				T(h, "NO. 2", .11, "medred", Vector3(0, .56, .236))
				T(h, "PAY INSIDE", .05, "ceramic", Vector3(0, .87, .226))
			C(n, "ceramic", .22, .1, Vector3(0, 1.8, -.05), Vector3(PI / 2, 0, 0), 34)
			post(n, "satin", Vector3(0, 1.55, 0), .1, .03)
			for s: int in [-1, 1]:
				T(n, "GAS", .14, "medred", Vector3(0, 1.75, s * .055), Vector3(0, 0 if s > 0 else PI, 0))
			W(n, "polymer", .02, [Vector3(.33, 1.2, 0), Vector3(.55, 1.1, .05), Vector3(.6, .5, .2), Vector3(.5, .06, .45), Vector3(.15, .04, .75), Vector3(-.1, .04, .8)], 9, 60) # left where it fell
			S(n, "satin", [[-.05, -.02], [.1, -.02], [.1, .02], [-.05, .03]], .03, Vector3(-.15, .04, .82), Vector3(0, -1.2, 0), .006)
			L(n, "satin", .011, Vector3(-.2, .04, .84), Vector3(-.33, .03, .9))
			paint(n, 16, Vector2(1.1, .8), Color.WHITE, Vector3(-.4, .031, .95))
			lamp(n, Color(1, .3, .15), .9, 3, Vector3(0, 1.8, .5))
		"picnic":
			for i in 5:
				B(n, Kit.wood(.22 + .02 * (i % 3)), Vector3(1.7, .04, .14), Vector3(0, .74, -.3 + i * .15))
			for s: int in [-1, 1]:
				for i in 2:
					B(n, Kit.wood(.22 + .02 * i), Vector3(1.7, .04, .13), Vector3(0, .44, s * (.62 + i * .145)))
				for z: int in [-1, 1]:
					L(n, Kit.wood(.16), .035, Vector3(s * .6, 0, z * .6), Vector3(s * .6, .73, z * .22))
				B(n, Kit.wood(.16), Vector3(.07, .08, 1.5), Vector3(s * .6, .39, 0))
			sheet_(n, "medred", .9, .85, func(x: float, z: float) -> float: return .768 - maxf(0, absf(z) - .37) * 2.6 + .004 * sin(x * 30) * cos(z * 23), Vector3(-.15, 0, 0), Vector3(), 34)
			S(n, Kit.wood(.32), [[-.13, 0], [.13, 0], [.16, .17], [-.16, .17]], .4, Vector3(.45, .765, -.05), Vector3(0, .3, 0), .015)
			W(n, Kit.wood(.32), .01, [Vector3(.27, .93, -.0), Vector3(.35, 1.12, -.03), Vector3(.55, 1.12, -.09), Vector3(.63, .93, -.12)], 7, 20)
			for i in 3:
				V(n, "ceramic", [[0, .05], [.008, .09], [.012, .085], [.006, 0]], Vector3(-.4 + i * .28, .775, .15 - .22 * (i % 2)), Vector3(), 24)
			M(n, K(Color(.13, .16, .08), 1), .05, Vector3(-.4, .8, .15), Vector3(1.2, .6, 1), .8, 3, 18)
			for i in 12:
				M(n, "ink", .006, Vector3(-.5 + i * .06, .782, .24 + .05 * sin(i * 1.4)), Vector3(1, .7, 1.6), .2, i, 6)
			V(n, glass(Color(.05, .3, .08), .6), [[0, .035], [.14, .035], [.18, .014], [.25, .013]], Vector3(.1, .775, -.2), Vector3(), 20)
		"swings":
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					L(n, "cylblue", .035, Vector3(x * 1.3, 0, z * .75), Vector3(x * 1.1, 2.3, 0))
			L(n, "medred", .04, Vector3(-1.15, 2.3, 0), Vector3(1.15, 2.3, 0))
			swing_(n, Vector3(-.5, 2.28, 0), 1.72, .42, "polymer", 1.5) # nobody is on it
			var h := Node3D.new()
			h.position = Vector3(.5, 2.28, 0)
			n.add_child(h)
			for i in 28:
				R(h, "satin", .022, .005, Vector3(-.2, -i * .06 - .03, 0), Vector3(0, PI / 2 * (i % 2), 0), 10)
			for i in 9:
				R(h, "satin", .022, .005, Vector3(.2, -i * .06 - .03, 0), Vector3(0, PI / 2 * (i % 2), 0), 10)
			S(h, "polymer", [[-.1, 0], [.1, 0], [.1, .025], [-.1, .025]], .46, Vector3(-.18, -1.93, 0), Vector3(0, 0, 1.25), .008)
			for x: float in [-.5, .5]:
				M(n, K(Color(.09, .07, .05), 1), .3, Vector3(x, -.02, 0), Vector3(1.2, .12, 1.6), .5, 3, 24)
		"slide":
			for s: int in [-1, 1]:
				L(n, "satin", .025, Vector3(s * .24, 0, -1.0), Vector3(s * .24, 2.25, -.62))
				L(n, "satin", .022, Vector3(s * .24, 0, -.1), Vector3(s * .24, 1.6, -.35))
				W(n, "satin", .02, [Vector3(s * .24, 2.25, -.62), Vector3(s * .24, 2.3, -.4), Vector3(s * .24, 1.75, -.22)], 7, 14)
			for i in 6:
				L(n, "satin", .018, Vector3(-.24, .25 + i * .26, -.96 + i * .044), Vector3(.24, .25 + i * .26, -.96 + i * .044))
			B(n, "medred", Vector3(.5, .03, .42), Vector3(0, 1.6, -.5))
			for flip in 2: # the chute, a trough with rolled edges
				Smith.on(n, Forge.grid(34, 46, func(u: float, v: float) -> Vector3:
					var x := (u - .5) * 2 if flip == 0 else (.5 - u) * 2
					var z := lerpf(-.32, 1.35, v)
					var y := lerpf(1.6, .22, smoothstep(0, .9, v)) + (.0 if v < .9 else 0.0)
					return Vector3(x * .27, y + .13 * pow(absf(x), 6) - .008 * flip, z)), fin("hazard"))
			for s: int in [-1, 1]:
				L(n, "satin", .02, Vector3(s * .2, 0, 1.15), Vector3(s * .2, .25, 1.15))
			paint(n, 9, Vector2(.4, 1.3), Color.WHITE, Vector3(0, .034, 1.9))
			M(n, K(Color(.09, .07, .05), 1), .3, Vector3(0, -.02, 1.5), Vector3(1.2, .12, 1.0), .5, 3, 22)
		"roundabout":
			C(n, "cast", .1, .12, Vector3())
			var h := hub(n, ["spin", .7], Vector3(0, .14, 0)) # still going round
			V(h, "medred", [[0, 0], [0, .92], [.02, .95], [.05, .95], [.06, .92], [.06, 0]], Vector3(), Vector3(), 48)
			for i in 6:
				var a := i * TAU / 6
				S(h, ["hazard", "cylblue", "ceramic"][i % 3], [[.12, 0], [.9, 0], [.9, .006], [.12, .006]], .4, Vector3(0, .06, 0), Vector3(0, a, 0), .001)
				W(h, "satin", .018, [Vector3(cos(a) * .85, .06, sin(a) * .85), Vector3(cos(a) * .85, .75, sin(a) * .85), Vector3(cos(a) * .75, .85, sin(a) * .75), Vector3(cos(a) * .1, .85, sin(a) * .1)], 8, 26)
			C(h, "satin", .05, .85, Vector3(0, .05, 0))
			O(h, "medred", .07, Vector3(0, .92, 0))
			S(h, "crimson", [[-.06, 0], [.08, 0], [.07, .04], [.0, .07], [-.06, .07]], .055, Vector3(.45, .07, .3), Vector3(0, .8, 0), .012) # one small shoe
			for i in 14:
				M(n, K(Color(.09, .07, .05), 1), .16, Vector3(cos(i * .45) * 1.1, -.02, sin(i * .45) * 1.1), Vector3(1.3, .25, 1), .6, i, 14)
		"angel":
			var f := K(Color(.33, .33, .31), .9)
			B(n, f, Vector3(.8, .35, .8), Vector3(0, .17, 0))
			B(n, f, Vector3(.62, .4, .62), Vector3(0, .53, 0))
			T(n, "WE LOOKED AWAY", .055, "ink", Vector3(0, .5, .315))
			var robe := [[0, .27], [.04, .28], [.35, .21], [.75, .15], [.95, .16], [1.08, .17], [1.16, .12], [1.22, .06], [1.28, .05]]
			Smith.on(n, Forge.grid(60, 90, func(u: float, v: float) -> Vector3:
				var t := (1 - u) * (robe.size() - 1.001)
				var i := int(t)
				var r := lerpf(robe[i][1], robe[i + 1][1], t - i)
				var h := lerpf(robe[i][0], robe[i + 1][0], t - i)
				var a := v * TAU
				var fold := .03 * sin(a * 8 + h * 2) * clampf(1.0 - h, 0, 1) + .01 * sin(a * 19 - h * 6) * clampf(1.2 - h, 0, 1)
				return Vector3(cos(a) * (r + fold), .73 + h, -sin(a) * (r + fold) * .8)), fin(f))
			M(n, f, .1, Vector3(0, 2.07, .03), Vector3(.88, 1.12, .95), .04, 4, 36)
			for i in 14:
				W(n, f, .018, [Vector3(cos(i * .5) * .07, 2.17, -.01 - sin(i * .5) * .03), Vector3(cos(i * .5) * .115, 2.05, -.03 - sin(i * .5) * .05), Vector3(cos(i * .5) * .1, 1.88, -.06 - sin(i * .5) * .05)], 7, 14)
			for s: int in [-1, 1]: # hands over the face
				W(n, f, func(t: float) -> float: return .055 - .025 * t, [Vector3(s * .15, 1.86, 0), Vector3(s * .2, 1.68, .15), Vector3(s * .06, 1.98, .14)], 14, 30)
				for i in 4:
					L(n, f, .011, Vector3(s * (.02 + i * .02), 1.99, .135), Vector3(s * (.015 + i * .022), 2.1, .13))
				for i in 13: # each feather
					var t := i / 12.0
					var a := Vector3(s * (.08 + .5 * sin(t * 1.7)), 1.85 + .55 * sin(t * PI * .72), -.16 - .06 * t)
					var e := a + Vector3(s * (.05 + .2 * t), -(.42 + .5 * (1 - t)), -.05)
					Smith.on(n, Forge.horn(a, a.lerp(e, .5) + Vector3(s * .06, .02, 0), e, .06), fin(f))
			for i in 9:
				M(n, K(Color(.07, .1, .03), 1), .09, Vector3(cos(i * 2.4) * .33, .36 + .35 * (i % 3) * float(i % 2), sin(i * 2.4) * .33), Vector3(1.1, .35, 1), .7, i, 16)
			for s: int in [-1, 1]:
				W(n, "soot", .006, [Vector3(s * .035, 2.05, .13), Vector3(s * .04, 1.95, .15), Vector3(s * .05, 1.8, .16)], 5, 14)
		"crypt":
			var f := K(Color(.28, .275, .26), .92)
			B(n, f, Vector3(2.0, .2, 1.8), Vector3(0, .1, 0))
			B(n, f, Vector3(1.7, .14, .4), Vector3(0, .07, 1.0))
			B(n, f, Vector3(1.7, 1.75, 1.4), Vector3(0, 1.05, -.1))
			for i in 5:
				for s: int in [-1, 1]:
					B(n, K(Color(.31, .305, .29).darkened(.08 * (i % 3)), .92), Vector3(.03, .32, 1.36), Vector3(s * .855, .38 + i * .35, -.1))
					B(n, K(Color(.31, .305, .29).darkened(.08 * ((i + 1) % 3)), .92), Vector3(1.68, .32, .03), Vector3(0, .38 + i * .35, -.81))
			for x: int in [-1, 1]:
				V(n, f, [[0, .14], [.06, .14], [.1, .1], [1.5, .09], [1.56, .14], [1.65, .15]], Vector3(x * .7, .2, .72), Vector3(), 26)
			S(n, f, [[-1.05, 0], [1.05, 0], [1.05, .12], [0, .6], [-1.05, .12]], 1.95, Vector3(0, 1.87, 0), Vector3(0, PI / 2, 0), .02)
			T(n, "VEY", .2, "ink", Vector3(0, 2.05, .98))
			B(n, K(Color(.003, .003, .003)), Vector3(.8, 1.4, .02), Vector3(0, .9, .61))
			for s: int in [-1, 1]: # the doors were pushed outwards
				var d := Node3D.new()
				d.position = Vector3(s * .4, .9, .63)
				d.rotation = Vector3(0, s * 1.9 if s > 0 else -.7, 0)
				n.add_child(d)
				B(d, "bronze", Vector3(.4, 1.38, .05), Vector3(-s * .2, 0, 0))
				for y: float in [-.4, .3]:
					B(d, "brassy", Vector3(.28, .5, .02), Vector3(-s * .2, y, .03))
				R(d, "brassy", .05, .01, Vector3(-s * .33, -.05, .05), Vector3(), 20)
			for x: int in [-1, 1]:
				V(n, f, [[0, .1], [.03, .1], [.06, .04], [.12, .12], [.24, .15], [.25, .12], [.15, .08]], Vector3(x * .98, .14, 1.05), Vector3(), 24)
			leafy(n, 700, .08, 5, func(r: RandomNumberGenerator, _k: float) -> Array: var y := r.randf(); return [Vector3(.88 + r.randf_range(-.02, .05), .1 + y * 1.8, -.75 + r.randf() * (1.3 - y * .8)), Vector3(1.2, -.3, 0), .85], Color(.02, .05, .015), Color(.06, .1, .025), .3)
			lamp(n, Color(.3, .8, .5), .9, 2.5, Vector3(0, .8, .9))
		"oldlamp":
			V(n, "ink", [[0, .19], [.05, .2], [.1, .14], [.35, .1], [.4, .13], [.45, .07], [1.2, .05], [1.25, .075], [1.3, .05], [2.6, .038], [2.65, .07], [2.7, .05]], Vector3(), Vector3(), 26)
			L(n, "ink", .016, Vector3(-.25, 2.45, 0), Vector3(.25, 2.45, 0))
			for s: int in [-1, 1]:
				O(n, "ink", .03, Vector3(s * .26, 2.45, 0), Vector3.ONE, 12)
				W(n, "ink", .009, [Vector3(s * .04, 2.2, 0), Vector3(s * .16, 2.25, 0), Vector3(s * .2, 2.38, 0), Vector3(s * .1, 2.4, 0)], 7, 20)
			for i in 6:
				var a := i * TAU / 6
				L(n, "ink", .009, Vector3(cos(a) * .09, 2.72, sin(a) * .09), Vector3(cos(a) * .17, 3.1, sin(a) * .17))
			V(n, glass(Color(1, .85, .5), .25), [[0, .085], [.38, .165]], Vector3(0, 2.72, 0), Vector3(PI, 0, 0) * 0.0, 6)
			V(n, "ink", [[0, .21], [.03, .2], [.14, .08], [.18, .03], [.25, .02], [.27, 0]], Vector3(0, 3.1, 0), Vector3(), 6)
			var h := hub(n, ["flicker", 4.0, .12], Vector3(0, 2.86, 0))
			O(h, "l_amber", .045, Vector3(), Vector3(.8, 1.5, .8), 16)
			lamp(h, Color(1, .72, .35), 3.4, 9, Vector3(0, .05, 0))
		"watertower":
			for i in 4:
				var a := i * PI / 2 + PI / 4
				L(n, "rust", .06, Vector3(cos(a) * 1.25, 0, sin(a) * 1.25), Vector3(cos(a) * .95, 3.0, sin(a) * .95))
				var b := a + PI / 2
				for y in 2:
					var r0 := 1.25 - .15 * y
					var r1 := 1.1 - .15 * y
					L(n, "rust", .02, Vector3(cos(a) * r0, y * 1.5 + .05, sin(a) * r0), Vector3(cos(b) * r1, y * 1.5 + 1.5, sin(b) * r1))
					L(n, "rust", .02, Vector3(cos(b) * r0, y * 1.5 + .05, sin(b) * r0), Vector3(cos(a) * r1, y * 1.5 + 1.5, sin(a) * r1))
					L(n, "rust", .03, Vector3(cos(a) * r1, y * 1.5 + 1.5, sin(a) * r1), Vector3(cos(b) * r1, y * 1.5 + 1.5, sin(b) * r1))
				C(n, "cast", .16, .1, Vector3(cos(a) * 1.25, 0, sin(a) * 1.25))
			V(n, "scrub", [[0, .1], [.25, .8], [.4, 1.12], [1.7, 1.12], [1.75, 1.2], [1.8, 1.12], [2.3, .15], [2.4, .1], [2.42, 0]], Vector3(0, 2.95, 0), Vector3(), 48)
			for y: float in [3.6, 4.1, 4.55]:
				R(n, "rust", 1.125, .02, Vector3(0, y, 0), Vector3(PI / 2, 0, 0), 48)
			C(n, "rust", .09, 3.0, Vector3(0, 0, 0))
			for x: float in [-.18, .18]:
				L(n, "satin", .016, Vector3(x, .3, 1.2), Vector3(x, 4.7, 1.16))
			for i in 18:
				L(n, "satin", .012, Vector3(-.18, .4 + i * .24, 1.2 - i * .002), Vector3(.18, .4 + i * .24, 1.2 - i * .002))
			T(n, "MERCY", .42, "ink", Vector3(-.0, 4.12, -1.14), Vector3(0, PI, 0))
			T(n, "FALLS", .42, "ink", Vector3(0, 3.68, -1.14), Vector3(0, PI, 0))
			for i in 4:
				var q := Node3D.new()
				q.rotation.y = i * 1.7 + .5
				n.add_child(q)
				M(q, "rust", .3, Vector3(0, 3.55 + .3 * (i % 3), 1.09), Vector3(1.1, 1.4, .17), .5, i, 24)
			paint(n, 15, Vector2(1.2, 1.2), Color.WHITE, Vector3(0, .031, 0))
		"windpump":
			for i in 4:
				var a := i * PI / 2 + PI / 4
				var b := a + PI / 2
				L(n, "satin", .03, Vector3(cos(a) * .8, 0, sin(a) * .8), Vector3(cos(a) * .1, 3.6, sin(a) * .1))
				for y in 5:
					var r0 := .8 - .7 * y / 5.0
					var r1 := .8 - .7 * (y + 1) / 5.0
					L(n, "satin", .014, Vector3(cos(a) * r1, (y + 1) * .72, sin(a) * r1), Vector3(cos(b) * r1, (y + 1) * .72, sin(b) * r1))
					L(n, "satin", .01, Vector3(cos(a) * r0, y * .72, sin(a) * r0), Vector3(cos(b) * r1, (y + 1) * .72, sin(b) * r1))
			B(n, "rust", Vector3(.2, .22, .4), Vector3(0, 3.72, 0))
			var h := hub(n, ["spinz", 1.1], Vector3(0, 3.74, .3))
			C(h, "rust", .08, .1, Vector3(0, 0, -.05), Vector3(PI / 2, 0, 0))
			for i in 14:
				if i == 5:
					continue
				var q := Node3D.new()
				q.rotation.z = i * TAU / 14
				h.add_child(q)
				S(q, "satin" if i % 5 else "rust", [[-.03, .22], [.03, .22], [.1, .85], [-.1, .85]], .008, Vector3(), Vector3(0, PI / 2 - .55, 0), .002)
			for r: float in [.35, .7]:
				R(h, "rust", r, .009, Vector3(), Vector3(), 44)
			L(n, "satin", .02, Vector3(0, 3.74, -.2), Vector3(0, 3.78, -1.0))
			S(n, "medred", [[-1.55, -.05], [-.9, -.1], [-.9, .2], [-1.55, .32]], .015, Vector3(0, 3.7, 0), Vector3(), .003)
			L(n, "rust", .02, Vector3(0, 0, 0), Vector3(0, 3.6, 0))
			V(n, "satin", [[0, .5], [.4, .52], [.42, .5], [.06, .47], [.05, 0]], Vector3(1.0, 0, .55), Vector3(), 34)
			C(n, K(Color(.02, .035, .03), .05), .48, .01, Vector3(1.0, .33, .55), Vector3(), 34)
		"haybale":
			var f := K(Color(.4, .29, .1), 1)
			V(n, f, [[-.6, 0], [-.6, .62], [-.55, .7], [.55, .7], [.6, .62], [.6, 0]], Vector3(0, .68, 0), Vector3(0, 0, PI / 2), 44)
			for s: int in [-1, 1]:
				for i in 7:
					R(n, K(Color(.3, .21, .07).lightened(.06 * (i % 2)), 1), .08 + i * .085, .022, Vector3(s * .605, .68, 0), Vector3(0, PI / 2, 0), 34)
			for x in 7:
				R(n, "strapping", .705, .006, Vector3(-.48 + x * .16, .68, 0), Vector3(0, PI / 2, 0), 44)
			leafy(n, 3600, .16, 8, func(r: RandomNumberGenerator, _k: float) -> Array: var a := r.randf() * TAU; return [Vector3(r.randf_range(-.6, .6), .68 + sin(a) * .7, cos(a) * .7), Vector3(r.randfn(0, 1.2), sin(a) * .5 - .4, cos(a) * .5), .9], Color(.3, .2, .06), Color(.5, .37, .13), .1, .03)
			grassy(n, 170, .95, .12, 3, Color(.3, .2, .06), Color(.5, .37, .13))
			L(n, Kit.wood(.24), .018, Vector3(.1, 1.1, .5), Vector3(.35, 1.75, 1.15)) # a fork, driven in to the hilt
			for i in 3:
				L(n, "steel", .008, Vector3(.05 + i * .05, 1.1, .5), Vector3(-.02 + i * .05, .85, .25))
		"rowboat":
			for flip in 2:
				Smith.on(n, Forge.grid(50, 40, func(u: float, v: float) -> Vector3:
					var z := lerpf(-1.15, 1.2, v)
					var t := (z + 1.15) / 2.35
					var w := .5 * pow(sin(clampf(t * .86 + .14, 0, 1) * PI), .55) * (.94 if flip else 1.0)
					var a := (u if flip == 0 else 1 - u) * PI
					var d := .42 + .16 * pow(t, 4) + .05 * pow(1 - t, 3)
					return Vector3(-cos(a) * w, .02 + .02 * flip + d * (1 - pow(sin(a), .7)) + .12 * pow(t, 5), z)), fin(Kit.wood(.2 if flip else .26)))
				Smith.on(n, Forge.grid(8, 24, func(u: float, v: float) -> Vector3: # the stern
					var a := (v if flip == 0 else 1 - v) * PI
					var y := .02 + .47 * (1 - pow(sin(a), .7))
					return Vector3(-cos(a) * .3126, lerpf(.49, y, 1 - u), -1.15 - .015 * flip + .008)), fin(Kit.wood(.24)))
			for s: int in [-1, 1]:
				for k in 3:
					W(n, Kit.wood(.16), .011, range(16).map(func(i: int) -> Vector3:
						var t := i / 15.0
						var w := .5 * pow(sin(clampf(t * .86 + .14, 0, 1) * PI), .55)
						var y := [.0, .33, .6][k] as float
						return Vector3(s * w * (1.0 - y * y * .55) * 1.005, .44 + .16 * pow(t, 4) - y * .4 + .12 * pow(t, 5), lerpf(-1.13, 1.17, t))), 6, 30)
			for z: float in [-.7, .0, .6]:
				B(n, Kit.wood(.28), Vector3(.88, .03, .2), Vector3(0, .32, z))
			for s: int in [-1, 1]:
				L(n, Kit.wood(.3), .018, Vector3(s * .15, .37, -1.0), Vector3(s * .3, .4, .75))
				S(n, Kit.wood(.3), [[0, -.03], [.4, -.06], [.42, .06], [0, .03]], .015, Vector3(s * .3, .4, .72), Vector3(0, s * .09, PI / 2), .004)
			C(n, K(Color(.02, .035, .03), .05), .33, .01, Vector3(0, .12, -.1), Vector3(), 30)
			W(n, "strapping", .014, [Vector3(0, .5, 1.18), Vector3(.15, .1, 1.35), Vector3(.45, .02, 1.3), Vector3(.5, .02, 1.0), Vector3(.75, .02, .9)], 7, 34)
			T(n, "SECOND CHANCE", .07, "ceramic", Vector3(.5, .36, -.2), Vector3(0, PI / 2, 0))
		"barrow":
			S(n, "cylgreen", [[-.42, .5], [.3, .32], [.52, .62], [-.5, .66]], .56, Vector3(), Vector3(), .025)
			for i in 9:
				M(n, K(Color(.1, .075, .05), 1), .17, Vector3(-.16 + (i % 3) * .16, .63 + .06 * (i % 2), -.3 + (i / 3) * .28), Vector3(1.1, .55, 1), .6, i, 22)
			tyre(n, Vector3(0, .19, .62), .19, .09)
			for s: int in [-1, 1]:
				W(n, Kit.wood(.24), .022, [Vector3(s * .06, .19, .62), Vector3(s * .2, .36, .25), Vector3(s * .28, .5, -.4), Vector3(s * .3, .62, -1.0)], 8, 24)
				L(n, "ink", .027, Vector3(s * .295, .59, -.86), Vector3(s * .3, .62, -1.02))
				L(n, "satin", .015, Vector3(s * .24, .45, -.25), Vector3(s * .28, .0, -.32))
			L(n, Kit.wood(.3), .017, Vector3(.05, .75, -.05), Vector3(.35, 1.55, -.3))
			S(n, "steel", [[-.09, 0], [.09, 0], [.08, .25], [-.08, .25]], .012, Vector3(-.03, .5, .02), Vector3(-.3, 1.2, -.35), .003)
			for i in 5: # one hand among the earth
				L(n, "bone", .007, Vector3(-.13, .74, .12), Vector3(-.17 + i * .025, .85 - .01 * absi(i - 2), .14))
		"trashcans":
			for i in 3:
				var h := Node3D.new()
				h.position = Vector3(-.55 + i * .55, 0, .1 * sin(i * 2.0)) if i < 2 else Vector3(.55, .26, .15)
				h.rotation = Vector3(0, .4 * i, 0) if i < 2 else Vector3(PI / 2, .7, 0)
				n.add_child(h)
				V(h, "satin", [[0, .22], [.02, .23], [.3, .25], [.32, .265], [.34, .25], [.62, .265], [.64, .28], [.66, .26], [.6, .24], [.02, .2], [.02, 0]], Vector3(), Vector3(), 34)
				for k in 14:
					L(h, "satin", .008, Vector3(cos(k * TAU / 14) * .236, .04, sin(k * TAU / 14) * .236), Vector3(cos(k * TAU / 14) * .268, .6, sin(k * TAU / 14) * .268))
				for s: int in [-1, 1]:
					W(h, "satin", .01, [Vector3(s * .26, .45, -.07), Vector3(s * .33, .45, -.05), Vector3(s * .33, .45, .05), Vector3(s * .26, .45, .07)], 6, 14)
				if i < 2:
					for k in 5:
						M(h, ["ink", "paper", "ink"][k % 3], .12, Vector3(cos(k * 2.4) * .09, .62 + .05 * (k % 2), sin(k * 2.4) * .09), Vector3.ONE, .5, k + i * 3, 20)
			V(n, "satin", [[0, .29], [.03, .285], [.07, .2], [.09, .05], [.1, 0]], Vector3(-.05, .0, .6), Vector3(), 34)
			W(n, "satin", .01, [Vector3(-.12, .08, .6), Vector3(-.09, .14, .6), Vector3(0, .14, .6), Vector3(.02, .08, .6)], 6, 14)
			for i in 11:
				M(n, ["paper", "gut", "olive", "paper", "tin"][i % 5], .05, Vector3(.75 + .2 * sin(i * 2.4), .03, .55 + .22 * cos(i * 2.4)), Vector3(1.3, .6, 1), .8, i, 14)
			W(n, "bone", .006, [Vector3(.6, .03, .75), Vector3(.72, .035, .8), Vector3(.86, .03, .82)], 6, 14)
			for i in 6:
				L(n, "bone", .0035, Vector3(.64 + i * .035, .033, .74 + i * .005), Vector3(.625 + i * .035, .03, .84 + i * .005))
		"erporch":
			for x: int in [-1, 1]:
				B(n, "ceramic", Vector3(.3, 2.5, .3), Vector3(x * 1.75, 1.25, .8))
				B(n, "medred", Vector3(.32, .3, .32), Vector3(x * 1.75, .6, .8))
				B(n, "cast", Vector3(.4, .18, .4), Vector3(x * 1.75, .09, .8))
				B(n, "l_white", Vector3(.9, .012, .14), Vector3(x * .9, 2.49, .1))
			B(n, "ceramic", Vector3(4.0, .5, 2.2), Vector3(0, 2.75, 0))
			B(n, "graphite", Vector3(3.8, .03, 2.0), Vector3(0, 3.01, 0))
			B(n, "medred", Vector3(3.96, .42, .06), Vector3(0, 2.76, 1.12))
			T(n, "EMERGENCY", .32, "l_white", Vector3(-.0, 2.645, 1.16))
			for x: int in [-1, 1]:
				B(n, "medred", Vector3(.06, .42, 2.16), Vector3(x * 2.0, 2.76, 0))
				T(n, "EMERGENCY", .26, "l_white", Vector3(x * 2.04, 2.67, 0), Vector3(0, x * PI / 2, 0))
			lamp(n, Color(1, .16, .1), 2.0, 6, Vector3(0, 2.75, 1.7))
			var h := hub(n, ["flicker", 6.0, .3], Vector3(0, 2.3, .1))
			lamp(h, Color(.85, 1, .95), 2.6, 6, Vector3())
			for i in 3:
				V(n, "graphite", [[0, .2], [.12, .2], [.2, .08], [.22, 0]], Vector3(-1.2 + i * 1.2, 3.02, -.3), Vector3(), 20)
		"bollards":
			for i in 4:
				var h := Node3D.new()
				h.position = Vector3(-.9 + i * .6, 0, 0)
				h.rotation = Vector3(.42, 0, .12) if i == 2 else Vector3() # something heavy came through here
				n.add_child(h)
				V(h, "hazard", [[-.05, .09], [.85, .09], [.92, .07], [.95, 0]], Vector3(), Vector3(), 26)
				for y: float in [.5, .72]:
					V(h, "ink", [[0, .092], [.09, .092]], Vector3(0, y, 0), Vector3(), 26)
				V(h, "cast", [[0, .16], [.03, .15], [.05, .1]], Vector3(), Vector3(), 26)
			for i in 9:
				M(n, K(Color(.25, .245, .235), .95), .06, Vector3(.3 + .2 * cos(i * 2.4), .02, .17 * sin(i * 2.4)), Vector3(1.2, .6, 1), .7, i, 14)
		"bikerack":
			for i in 5:
				W(n, "satin", .02, [Vector3(-.9 + i * .45, 0, -.2), Vector3(-.9 + i * .45, .75, -.2), Vector3(-.9 + i * .45, .85, 0), Vector3(-.9 + i * .45, .75, .2), Vector3(-.9 + i * .45, 0, .2)], 8, 34)
			for z: float in [-.2, .2]:
				B(n, "satin", Vector3(2.0, .02, .06), Vector3(0, .01, z))
			for k in 2: # one wheel left on a chain, and one whole child's bike
				var x := -.8 if k == 0 else .52
				var r := .33 if k == 0 else .22
				for z: float in ([.0] if k == 0 else [-.33, .33]):
					R(n, "polymer", r, .018, Vector3(x, r + .02, z), Vector3(0, PI / 2, 0), 40)
					R(n, "satin", r - .025, .007, Vector3(x, r + .02, z), Vector3(0, PI / 2, 0), 36)
					for i in 14:
						L(n, "chrome", .0015, Vector3(x, r + .02, z), Vector3(x, r + .02 + sin(i * TAU / 14) * (r - .03), z + cos(i * TAU / 14) * (r - .03)))
					C(n, "satin", .02, .06, Vector3(x + .03, r + .02, z), Vector3(0, 0, PI / 2), 14)
			for q: Array in [[Vector3(.52, .24, -.33), Vector3(.52, .52, -.12)], [Vector3(.52, .24, -.33), Vector3(.52, .24, -.02)], [Vector3(.52, .24, -.02), Vector3(.52, .58, -.14)], [Vector3(.52, .24, -.02), Vector3(.52, .5, .22)], [Vector3(.52, .5, -.12), Vector3(.52, .53, .22)], [Vector3(.52, .24, .33), Vector3(.52, .68, .19)]]:
				L(n, "medred", .014, q[0], q[1])
			S(n, "ink", [[-.1, 0], [.09, 0], [.09, .025], [-.1, .04]], .08, Vector3(.52, .58, -.15), Vector3(), .01)
			W(n, "satin", .011, [Vector3(.33, .72, .1), Vector3(.4, .74, .18), Vector3(.52, .69, .19), Vector3(.64, .74, .18), Vector3(.71, .72, .1)], 7, 20)
			for s: int in [-1, 1]:
				for i in 5:
					W(n, ["l_pink", "ceramic", "cylblue"][i % 3], .002, [Vector3(.52 + s * .19, .72, .1), Vector3(.52 + s * .21, .66, .06 + .02 * i), Vector3(.52 + s * .22, .55, .03 + .025 * i)], 4, 8)
			W(n, "satin", .012, [Vector3(-.8, .3, .1), Vector3(-.9, .5, .15), Vector3(-.98, .3, .05), Vector3(-.85, .2, .1), Vector3(-.8, .3, .1)], 6, 30)
		"manhole":
			C(n, K(Color(.004, .004, .004)), .36, .006, Vector3(), Vector3(), 40)
			R(n, "cast", .4, .035, Vector3(0, .01, 0), Vector3(PI / 2, 0, 0), 48)
			var h := Node3D.new() # pushed aside, from below
			h.position = Vector3(.52, .04, .28)
			h.rotation = Vector3(.05, .5, .1)
			n.add_child(h)
			C(h, "cast", .38, .04, Vector3(), Vector3(), 44)
			for i in 40:
				var a := i * 2.4
				var r := .055 * sqrt(i)
				B(h, "cast", Vector3(.045, .012, .018), Vector3(cos(a) * r, .045, sin(a) * r), Vector3(0, a, 0))
			R(h, "cast", .36, .01, Vector3(0, .042, 0), Vector3(PI / 2, 0, 0), 44)
			for i in 3:
				W(n, "rust", .012, [Vector3(-.12, .005 - i * .003, -.3 + .02 * i), Vector3(-.12, .03, -.24 + .02 * i), Vector3(.12, .03, -.24 + .02 * i), Vector3(.12, .005, -.3 + .02 * i)], 6, 12)
			paint(n, 10, Vector2(.7, .9), Color.WHITE, Vector3(-.15, .034, .75))
			lamp(n, Color(.5, 1, .4), .7, 2.4, Vector3(0, .25, 0))
		"planetail":
			var f := K(Color(.52, .54, .55), .4, .3)
			var h := Node3D.new()
			h.rotation = Vector3(-.12, .0, .13)
			n.add_child(h)
			for flip in 2:
				Smith.on(h, Forge.grid(40, 60, func(u: float, v: float) -> Vector3:
					var a := (v if flip else 1 - v) * TAU
					var z := lerpf(1.3, -2.0, u) + (.22 * sin(a * 5) + .12 * sin(a * 11)) * pow(1 - u, 4)
					var r := lerpf(1.0, .22, smoothstep(.15, 1, u)) - .03 * flip
					return Vector3(cos(a) * r, 1.0 + .45 * smoothstep(.2, 1, u) + sin(a) * r, z)), fin(f if flip == 0 else "graphite"))
			S(h, "medred", [[-2.25, 1.5], [-1.0, 1.65], [-1.75, 3.35], [-2.35, 3.35]], .08, Vector3(), Vector3(), .025)
			S(h, "ceramic", [[-2.24, 2.6], [-1.44, 2.6], [-1.6, 2.95], [-2.3, 2.95]], .09, Vector3(), Vector3(), .02)
			for s: int in [-1, 1]:
				if s > 0:
					S(h, f, [[-2.2, -.0], [-1.45, 0], [-1.8, 1.4], [-2.25, 1.4]], .06, Vector3(.1, 1.5, 0), Vector3(0, 0, -PI / 2 + .06), .02)
				else:
					S(h, f, [[-2.2, -.0], [-1.45, 0], [-1.55, .4], [-1.8, .5], [-1.95, .36], [-2.2, .52]], .06, Vector3(-.1, 1.5, 0), Vector3(0, 0, PI / 2 - .06), .02)
				B(h, "medred", Vector3(.02, .12, 1.4), Vector3(s * .985, 1.05, .1))
				for i in 4:
					S(h, "ink", [[-.09, -.12], [.09, -.12], [.09, .12], [-.09, .12]], .02, Vector3(s * .975, 1.35, .75 - i * .4), Vector3(0, 0, s * .32), .03)
				T(h, "N-0413", .2, "ink", Vector3(s * .87, .72, -.35), Vector3(0, s * (PI / 2 + .2), 0))
			for i in 9:
				var q := (.3 + i * .17) / 3.3
				R(h, "satin", lerpf(1.0, .22, smoothstep(.15, 1, q)) + .004, .009, Vector3(0, 1.0 + .45 * smoothstep(.2, 1, q), 1.0 - i * .17), Vector3(), 44)
			for i in 8:
				W(h, ["medred", "hazard", "ink", "cylblue"][i % 4], .014, [Vector3(cos(i * .8) * .85, 1.0 + sin(i * .8) * .85, 1.0), Vector3(cos(i * .8) * .8, .9 + sin(i * .8) * .75, 1.4), Vector3(cos(i * .8) * .9, .6 + sin(i * .8) * .55, 1.6)], 6, 16)
			for i in 14:
				M(n, K(Color(.12, .09, .06), 1), .24, Vector3(cos(i * 2.4) * (.8 + .03 * i), -.02, .4 + sin(i * 2.4) * (1.0 + .04 * i)), Vector3(1.4, .5, 1), .7, i, 18)
			for i in 9:
				S(n, f, [[-.15, 0], [.12, .03], [.05, .18], [-.1, .14]], .015, Vector3(-1.2 + i * .3, .04, 1.7 + .25 * sin(i * 3.0)), Vector3(PI / 2 - .2, i * 1.1, 0), .003)
			fire(n, Vector3(.5, .1, 1.6), .5)
		"snowman":
			var f := K(Color(.72, .76, .82), .95)
			for q: Array in [[.36, .32], [.27, .82], [.2, 1.2]]:
				M(n, f, q[0], Vector3(0, q[1], 0), Vector3(1, .95, 1), .07, int(q[1] * 10), 44)
			V(n, "flare", [[0, .025], [.2, 0]], Vector3(0, 1.2, .17), Vector3(PI / 2, 0, 0), 14)
			for s: int in [-1, 1]:
				O(n, "soot", .022, Vector3(s * .07, 1.27, .175), Vector3.ONE, 10)
				W(n, bark(.8), .012, [Vector3(s * .22, .9, 0), Vector3(s * .5, 1.05, .05), Vector3(s * .7, 1.0 + .2 * float(s > 0), .1)], 6, 14)
				for i in 3:
					L(n, bark(.8), .006, Vector3(s * .66, 1.0 + .18 * float(s > 0), .09), Vector3(s * (.78 + .02 * i), .95 + .07 * i + .2 * float(s > 0), .1 + .04 * (i - 1)))
			for i in 9:
				O(n, "tooth", .012, Vector3(-.08 + i * .02, 1.12 - .012 * sin(i * PI / 8), .185), Vector3(.8, 1.3, .8), 8) # those are not pebbles
			for i in 3:
				O(n, "soot", .022, Vector3(0, .72 + i * .11, .262 - .01 * absi(i - 1)), Vector3.ONE, 10)
			W(n, "medred", .045, [Vector3(.19, 1.03, .0), Vector3(.05, 1.02, .2), Vector3(-.17, 1.03, .08), Vector3(-.12, 1.03, -.14), Vector3(.12, 1.03, -.14), Vector3(.19, 1.03, 0)], 8, 34)
			W(n, "medred", .038, [Vector3(.1, 1.02, .2), Vector3(.14, .85, .28), Vector3(.13, .62, .31)], 8, 14)
			V(n, "ink", [[0, .24], [.015, .24], [.02, .15], [.22, .14], [.23, 0]], Vector3(.0, 1.36, -.02), Vector3(-.1, 0, .12), 28)
			for i in 11:
				M(n, f, .2, Vector3(cos(i * .57) * .42, -.02, sin(i * .57) * .42), Vector3(1.3, .4, 1), .4, i, 16)
			paint(n, 22, Vector2(.4, .35), Color.WHITE, Vector3(.1, .09, .55))
		"woodpile":
			for y in 5:
				for i in 9 - y:
					var p := Vector3(-.72 + i * .18 + y * .09, .09 + y * .155, .02 * sin(i * 5.0 + y))
					var r := .082 + .01 * sin(i * 3.0 + y * 2.0)
					C(n, bark(1.0 + .25 * sin(i * 2.0 + y)), r, .62, p + Vector3(0, 0, -.31), Vector3(PI / 2, 0, 0), 14)
					for s: int in [-1, 1]:
						C(n, K(Color(.42, .28, .14).darkened(.12 * ((i + y) % 3)), .9), r * .9, .006, p + Vector3(0, 0, .312 if s > 0 else -.318), Vector3(PI / 2, 0, 0), 14)
						C(n, K(Color(.3, .19, .09), .9), r * .45, .008, p + Vector3(0, 0, .313 if s > 0 else -.321), Vector3(PI / 2, 0, 0), 14)
			for x: int in [-1, 1]:
				L(n, Kit.wood(.16), .03, Vector3(x * .88, 0, 0), Vector3(x * .88, .9, 0))
			C(n, bark(1.1), .22, .38, Vector3(.35, 0, .85), Vector3(), 22)
			C(n, K(Color(.4, .27, .13), .9), .205, .006, Vector3(.35, .38, .85), Vector3(), 22)
			L(n, Kit.wood(.32), .018, Vector3(.38, .5, .85), Vector3(.85, .98, .8)) # the axe, and what was last on the block
			S(n, "steel", [[-.03, -.09], [.03, -.07], [.03, .07], [-.03, .09]], .022, Vector3(.33, .45, .85), Vector3(0, PI / 2, -.8), .004)
			paint(n, 22, Vector2(.38, .38), Color.WHITE, Vector3(.35, .39, .85))
			paint(n, 22, Vector2(.7, .6), Color.WHITE, Vector3(.1, .034, 1.05))
		"handcart":
			for i in 6:
				B(n, Kit.wood(.2 + .02 * (i % 3)), Vector3(.15, .04, 1.5), Vector3(-.4 + i * .16, .55, 0))
			for s: int in [-1, 1]:
				for y in 3:
					B(n, Kit.wood(.2 + .03 * y), Vector3(.03, .11, 1.5), Vector3(s * .5, .64 + y * .13, 0), Vector3(0, 0, -s * .1))
				B(n, Kit.wood(.16), Vector3(.06, .07, 2.5), Vector3(s * .4, .5, .5))
				var h := Vector3(s * .62, .45, -.1)
				R(n, Kit.wood(.17), .42, .03, h, Vector3(0, PI / 2, 0), 44)
				R(n, "rust", .452, .008, h, Vector3(0, PI / 2, 0), 44)
				for i in 10:
					if s > 0 and i in [3, 4]:
						continue
					L(n, Kit.wood(.2), .016, h, h + Vector3(0, sin(i * TAU / 10) * .41, cos(i * TAU / 10) * .41))
				C(n, "rust", .06, .12, h + Vector3(.06, 0, 0), Vector3(0, 0, PI / 2), 18)
			L(n, "rust", .02, Vector3(-.62, .45, -.1), Vector3(.62, .45, -.1))
			covered(n, "canvas", Vector3(-.12, .6, -.05), .2, .2, Vector3(0, .1, 0)) # bring out your dead
			M(n, "canvas", .2, Vector3(.28, .72, .1), Vector3(.7, .55, 2.4), .3, 5, 34)
			V(n, "bronze", [[0, .09], [.01, .095], [.08, .055], [.12, .02], [.13, 0]], Vector3(.4, .82, .75), Vector3(), 24)
			L(n, "rust", .012, Vector3(.4, .55, .78), Vector3(.4, .98, .75))
