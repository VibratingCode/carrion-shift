class_name Lofts
## How high the ceiling hangs: the whole floor, one room, or nothing up there but the sky.
const N := 40
const T := 2.0
const LOW := 2.5
const HIGH := 24.0
## Reads it off the map, before anything is built.
static func read(L: Level) -> void:
	var m := L.plan
	var under: bool = int(m.get("at", 0)) < m.floors.size() - 1 # another floor stands on top of this one
	var most := 5.0 if under else HIGH
	L.bare = bool(m.get("open", false)) and L.style not in [3, 4]
	L.tall = clampf(float(m.get("tall", 0)), LOW, most) if float(m.get("tall", 0)) > 0 else 0.0
	L.heights = PackedFloat32Array()
	for t: Dictionary in m.things:
		if t.k != "ceil": continue
		if L.heights.is_empty(): L.heights.resize(N * N)
		var h := clampf(float(t.get("y", 5)), LOW, most)
		for c: Vector2i in Tale.tiles(t):
			if c.x >= 0 and c.y >= 0 and c.x < N and c.y < N: L.heights[c.x + c.y * N] = -h if t.get("open", false) else h
## Where the rain does not get to.
static func dry(L: Level) -> ImageTexture:
	var im := Image.create(N, N, false, Image.FORMAT_L8)
	for k in N * N:
		var roofed: bool = L.houses != null and L.houses.under[k] > 0
		if not L.heights.is_empty() and L.heights[k] != 0: roofed = L.heights[k] > 0
		elif not L.sky(): roofed = true
		if roofed: im.set_pixel(k % N, k / N, Color.WHITE)
	return ImageTexture.create_from_image(im)
## How high the walls round a tile go.
static func walls(L: Level, i: int, j: int) -> float:
	if not L.heights.is_empty() and i >= 0 and j >= 0 and i < N and j < N and L.heights[i + j * N] != 0: return absf(L.heights[i + j * N])
	if L.sky(): return maxf(LOW, L.tall)
	return L.top()
static func over(L: Level, i: int, j: int) -> bool: # is there a ceiling
	if not L.heights.is_empty() and L.heights[i + j * N] != 0: return L.heights[i + j * N] > 0
	return not L.sky()
static func raise(L: Level) -> void:
	L.roof = Node3D.new()
	var th: Dictionary = L.upper[2]
	var n0 := L.get_child_count()
	var top := LOW
	for j in N:
		for i in N:
			if L.inner(i, j): top = maxf(top, walls(L, i, j))
	var grow := func(list: Array) -> Array:
		var o := []
		for f: Transform3D in list:
			var c := f.origin + f.basis.z.normalized() * .5
			var h := walls(L, floori(c.x / T), floori(c.z / T))
			var y := LOW
			while y < h - .01:
				o.append(Transform3D(f.basis * Basis.from_scale(Vector3(1, minf(LOW, h - y) / LOW, 1)), f.origin + Vector3.UP * y))
				y += LOW
		return o
	var plain: Array = grow.call(L.upper[1])
	# where a high room meets a low one, the wall over the opening
	for j in N:
		for i in N:
			if not L.inner(i, j): continue
			var h := walls(L, i, j)
			for q: Vector2i in Coat.WAYS:
				if not L.inner(i + q.x, j + q.y): continue
				var y := walls(L, i + q.x, j + q.y)
				if y >= h - .01: continue
				var at := Vector3((i + .5 + q.x * .5) * T, 0, (j + .5 + q.y * .5) * T)
				while y < h - .01:
					plain.append(Transform3D(Basis(Vector3.UP, atan2(-q.x, -q.y)) * Basis.from_scale(Vector3(1, minf(LOW, h - y) / LOW, 1)), at + Vector3.UP * y))
					y += LOW
	L.many(L.upper[0], L.wmat(th.wall * .8, th.flesh * .4), plain, false)
	for id: int in L.upper[3]: L.many(Coat.sheet(L), Coat.skin(L, id), grow.call(L.upper[3][id]), false)
	# the ceilings themselves
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var some := false
	for j in N:
		for i in N:
			if not over(L, i, j): continue
			var h := walls(L, i, j)
			some = true
			var a := Vector3(i * T, h, j * T)
			for v: Vector3 in [Vector3(0, 0, 0), Vector3(T, 0, T), Vector3(T, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, T), Vector3(T, 0, T)]:
				st.set_normal(Vector3.DOWN)
				st.add_vertex(a + v)
	if some:
		var m := L.lid(th)
		var c := MeshInstance3D.new()
		c.mesh = st.commit()
		c.material_override = m
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		L.add_child(c)
	if L.style in [1, 2, 5, 7, 9, 10, 11]: # the tubes the light comes from
		st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		L.box(st, Vector3(), Vector3(1.7, .05, .55) if L.style in [1, 2, 5, 10] else Vector3(.6, .06, .6))
		var at_ := []
		for p: Vector3 in L.lamps:
			var i := clampi(floori(p.x / T), 0, N - 1)
			var j := clampi(floori(p.z / T), 0, N - 1)
			if over(L, i, j): at_.append(Transform3D(Basis(), Vector3(p.x, minf(walls(L, i, j) - .04, 4.2), p.z)))
		L.many(st.commit(), L.wmat(th.lamp, 0, 0, th.lamp, 3.0), at_, false)
	elif L.style == 0: # girders, tile by tile
		st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		L.box(st, Vector3(0, -.05, 0), Vector3(.34, .1, T))
		L.box(st, Vector3(0, -.3, 0), Vector3(.08, .5, T))
		L.box(st, Vector3(0, -.55, 0), Vector3(.34, .08, T))
		var at_ := []
		for i in range(3, N, 3):
			if L.flights.any(func(e: Dictionary) -> bool: return e.up and absf(e.o.x - i * T) < 3.4): continue
			for j in N:
				if over(L, i, j) and over(L, i - 1, j) and is_equal_approx(walls(L, i, j), walls(L, i - 1, j)) and walls(L, i, j) > 3.4: at_.append(Transform3D(Basis(), Vector3(i * T, walls(L, i, j), (j + .5) * T)))
		L.many(st.commit(), steel(L, th), at_, false)
		trim(L, th)
	for n in L.get_children().slice(n0):
		L.remove_child(n)
		L.roof.add_child(n)
	L.add_child(L.roof)
## Beams have to be seen against a pale wall as beams, not as bites out of it.
static func steel(L: Level, th: Dictionary) -> ShaderMaterial:
	return L.wmat((th.wall as Color).lerp(Color(.3, .29, .28), .7), th.flesh * .3, .1)
## Where wall and ceiling meet: a channel along the top, and a shoe on the wall under each beam's end.
static func trim(L: Level, th: Dictionary) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	L.box(st, Vector3(0, -.09, .05), Vector3(T + .1, .18, .1))
	L.box(st, Vector3(0, -.2, .035), Vector3(T + .07, .04, .07))
	var shoe := SurfaceTool.new()
	shoe.begin(Mesh.PRIMITIVE_TRIANGLES)
	L.box(shoe, Vector3(0, -.63, .16), Vector3(.5, .08, .32))
	L.box(shoe, Vector3(0, -.86, .05), Vector3(.42, .52, .1))
	L.box(shoe, Vector3(0, -.8, .16), Vector3(.07, .3, .22))
	var runs := []
	var ends := []
	var all: Array = L.upper[1].duplicate()
	for id: int in L.upper[3]: all.append_array(L.upper[3][id])
	for f: Transform3D in all:
		var u := f.basis.z.normalized()
		var c := f.origin + u * .5
		var i := floori(c.x / T)
		var j := floori(c.z / T)
		if not L.inner(i, j) or not over(L, i, j): continue
		var h := walls(L, i, j)
		runs.append(Transform3D(f.basis.orthonormalized(), f.origin + Vector3.UP * h))
		if absf(u.z) < .5 or h <= 3.4: continue
		for x: int in [i, i + 1]: # a beam runs over every third seam
			if x % 3 != 0 or x < 3 or L.flights.any(func(e: Dictionary) -> bool: return e.up and absf(e.o.x - x * T) < 3.4): continue
			if x == i + 1 and L.inner(i + 1, j) and not L.inner(i + 1, j - signi(int(u.z))): continue # the next piece of wall puts it there
			ends.append(Transform3D(f.basis.orthonormalized(), Vector3(x * T, h, f.origin.z)))
	L.many(st.commit(), steel(L, th), runs, false)
	L.many(shoe.commit(), steel(L, th), ends, false)
## Daylight, or whatever is up there, falls into a yard inside a building.
static func shine(L: Level) -> void:
	if L.heights.is_empty() or L.sky(): return
	var a := Skies.now(L)
	var c: Color = (a[8] as Color).lerp(a[4], .5)
	for t: Dictionary in L.plan.things:
		if t.k != "ceil" or not t.get("open", false): continue
		var r := Made.field(Made.rect(t))
		var nx := maxi(1, int(r.size.x / 8))
		var ny := maxi(1, int(r.size.y / 8))
		for y in ny:
			for x in nx:
				var l := OmniLight3D.new()
				l.light_color = c.lightened(.25)
				l.light_energy = 1.1 * float(a[1]) + .5
				l.omni_range = 11
				l.omni_attenuation = .7
				l.position = Vector3(r.position.x + (x + .5) * r.size.x / nx, minf(5.0, float(t.get("y", 5)) + .5), r.position.y + (y + .5) * r.size.y / ny)
				l.distance_fade_enabled = true
				l.distance_fade_begin = 40
				l.add_to_group("skylights")
				L.add_child(l)
