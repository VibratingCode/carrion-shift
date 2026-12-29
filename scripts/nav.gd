class_name Nav extends RefCounted
## Route finding. One solve gives every tile its best next step, so a hundred monsters cost no more than one.
## Runs on a worker thread; the horde keeps using the last finished answer until a new one arrives.
const M := 80
const FAR := 1 << 28
class Field:
	var dist := PackedInt32Array()
	var next := PackedInt32Array()
var link := PackedInt32Array() # eight neighbours a tile, -1 for none; never through a corner
var room := PackedInt32Array() # tiles to the nearest wall, 0 when touching one
var extra := PackedInt32Array() # crates, barrels and barricades
var small := Field.new()
var big := Field.new()
var sly := Field.new() # keeps out of the marine's sight
var home := Field.new() # small and large bodies, towards the camp generator
var home_big := Field.new()
var job := -1
var got: Array = []
var core := Vector2(-1, -1)
var at := -1
var gaze := Vector2()
var dirty := true
static func cell(p: Vector2) -> int: return clampi(int(p.x), 0, M - 1) + clampi(int(p.y), 0, M - 1) * M
static func mid(k: int) -> Vector2: return Vector2(k % M + .5, k / M + .5)
func setup(open: PackedByteArray, n: int) -> void:
	link.resize(M * M * 8); link.fill(-1); room.resize(M * M); room.fill(9); extra.resize(M * M); extra.fill(0)
	var ok := PackedByteArray(); ok.resize(M * M)
	for y in M: for x in M: ok[x + y * M] = open[x / 2 + y / 2 * n]
	var q := PackedInt32Array(); var D := [1, 0, -1, 0, 0, 1, 0, -1, 1, 1, -1, 1, 1, -1, -1, -1]
	for y in range(1, M - 1): for x in range(1, M - 1):
		var k := x + y * M
		if not ok[k]: continue
		for i in 8:
			var dx: int = D[i * 2]; var dy: int = D[i * 2 + 1]; var o := k + dx + dy * M
			if ok[o] and ok[k + dx] and ok[k + dy * M]: link[k * 8 + i] = o
			elif room[k] == 9: room[k] = 0; q.append(k)
	var h := 0
	while h < q.size():
		var k := q[h]; h += 1
		for i in 8: var o := link[k * 8 + i]; if o >= 0 and room[o] == 9 and room[k] < 4: room[o] = room[k] + 1; q.append(o)
## Lines nobody steps over: every link that crosses one is cut.
func fence(rails: Array) -> void:
	for r: Array in rails:
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		for y in range(maxi(1, int(minf(a.y, b.y)) - 2), mini(M - 1, int(maxf(a.y, b.y)) + 3)):
			for x in range(maxi(1, int(minf(a.x, b.x)) - 2), mini(M - 1, int(maxf(a.x, b.x)) + 3)):
				var k := x + y * M
				for i in 8:
					var o := link[k * 8 + i]
					if o >= 0 and Geometry2D.segment_intersects_segment(mid(k), mid(o), a, b) != null:
						link[k * 8 + i] = -1
						room[k] = 0
## Things standing about: [centre, radius, how much of a nuisance]
func clutter(things: Array, bad := PackedByteArray()) -> void:
	var e := PackedInt32Array(); e.resize(M * M)
	for t: Array in things:
		var p: Vector2 = t[0]; var r: float = t[1] + .5
		for y in range(maxi(0, int(p.y - r - .45)), mini(M - 1, int(p.y + r + .45)) + 1): for x in range(maxi(0, int(p.x - r - .45)), mini(M - 1, int(p.x + r + .45)) + 1):
			var l := Vector2(x + .5, y + .5).distance_to(p); var k := x + y * M
			if l < r: e[k] = 120 if e[k] > 0 else maxi(e[k], t[2])
			if l < r + .45 and room[k] == 0: e[k] = 120 # a squeeze between this and a wall
	if not bad.is_empty(): for y in M: for x in M: if bad[x / 2 + y / 2 * (M / 2)]: e[x + y * M] = 300 # fire, acid and holes: any other way is better
	extra = e; dirty = true
## Call every frame. Starts a new solve when he has moved a tile or turned well away.
func track(p: Vector2, aim: Vector2) -> void:
	if job >= 0:
		if not WorkerThreadPool.is_task_completed(job): return
		WorkerThreadPool.wait_for_task_completion(job); job = -1; take()
	var c := cell(p)
	if c == at and gaze.dot(aim) > .4 and not dirty: return
	var again := dirty; at = c; gaze = aim; dirty = false; job = WorkerThreadPool.add_task(solve.bind(p, aim, extra, core if again else Vector2(-1, -1)))
func now(p: Vector2, aim: Vector2) -> void: stop(); at = cell(p); gaze = aim; dirty = false; solve(p, aim, extra, core); take()
func take() -> void: small = got[0]; big = got[1]; sly = got[2]; if got[3]: home = got[3]; home_big = got[4]
func stop() -> void: if job >= 0: WorkerThreadPool.wait_for_task_completion(job); job = -1
func solve(p: Vector2, aim: Vector2, ex: PackedInt32Array, to: Vector2) -> void:
	var c := cell(p); var tight := PackedInt32Array([7, 2, 0, 0, 0, 0, 0, 0, 0, 0]); var wide := PackedInt32Array([70, 9, 2, 0, 0, 0, 0, 0, 0, 0]); var hide := ex.duplicate()
	for y in range(maxi(0, int(p.y) - 14), mini(M, int(p.y) + 15)): for x in range(maxi(0, int(p.x) - 14), mini(M, int(p.x) + 15)):
		var v := Vector2(x + .5, y + .5) - p; var l := v.length()
		if l < 14 and l > 1.5 and v.dot(aim) > l * .45: hide[x + y * M] += 26
	var o := [spread(c, tight, ex), spread(c, wide, ex), spread(c, tight, hide), null, null]
	if to.x >= 0: o[3] = spread(cell(to), tight, ex); o[4] = spread(cell(to), wide, ex)
	got = o
## Dijkstra with buckets: whole-number costs, so no sorting is needed.
func spread(c: int, near: PackedInt32Array, ex: PackedInt32Array) -> Field:
	var f := Field.new(); var dist := PackedInt32Array(); var next := PackedInt32Array(); dist.resize(M * M); dist.fill(FAR); next.resize(M * M); next.fill(-1)
	var B: Array[PackedInt32Array] = []; B.resize(512); dist[c] = 0; B[0] = PackedInt32Array([c]); var left := 1; var e := 0
	while left > 0:
		var list := B[e & 511]
		if list.is_empty(): e += 1; continue
		B[e & 511] = PackedInt32Array(); left -= list.size()
		for k in list:
			if dist[k] != e: continue
			for i in 8:
				var o := link[k * 8 + i]
				if o < 0: continue
				var n := e + (10 if i < 4 else 14) + near[room[o]] + ex[o]
				if n < dist[o]: dist[o] = n; next[o] = k; B[n & 511].append(o); left += 1
	f.dist = dist; f.next = next; return f
