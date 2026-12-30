extends RefCounted
## Photographs every piece of scenery onto one sheet per set.
static func go(g: Node, k: Node, sets: Array) -> void:
	k.desk.visible = false; while k.desk.pic_view != null: await g.get_tree().process_frame
	var b: Array = k.desk.booth(); var v: SubViewport = b[0]; var c: Camera3D = b[1]; v.size = Vector2i(300, 270); var lib := Lib.new(); v.add_child(lib); v.reparent(g); c.get_parent()
	for i: int in sets:
		var ids: Array = Stage.SETS[i].keys(); var cols := 6; var sheet := Image.create(cols * 300, ceili(ids.size() / float(cols)) * 270, false, Image.FORMAT_RGBA8); sheet.fill(Color(.16, .15, .15)); var j := 0; var t0 := Time.get_ticks_msec(); var worst := [0, ""]; var tris := 0
		for id: String in ids:
			var t1 := Time.get_ticks_msec(); var n := Stage.make(id); var ms := Time.get_ticks_msec() - t1; if ms > worst[0]: worst = [ms, id]
			for q: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): for s in q.mesh.get_surface_count(): var a: Variant = q.mesh.surface_get_arrays(s); tris += (a[Mesh.ARRAY_INDEX].size() if a[Mesh.ARRAY_INDEX] else a[Mesh.ARRAY_VERTEX].size()) / 3
			Stage.words(n, id, {neon = "BAR", plaque = "In memory", poster = "OBEY", zonesign = "ZONE 7"}.get(id, "")); v.add_child(n); Stage.move(Stage.lives(n), .37, Vector3(1, 1, 4))
			lib.begin(); if Pens.has(id): Pens.put(lib, Stage.part(n, "beast"), {k = id}, 3.0, Vector3(1, 1, 9), {})
			lib.finish()
			for l in n.find_children("*", "Light3D", true, false): l.light_energy *= .5
			var a := Studio.bounds(n); var mid := a.get_center(); c.size = maxf(maxf(a.size.x, a.size.z) * 1.0, a.size.y * 1.25) + .1; c.position = mid + Vector3(1.6, 1.7 if a.size.y > .3 else 5.0, 3.4) * 4; c.look_at(mid)
			v.render_target_update_mode = SubViewport.UPDATE_ONCE; await RenderingServer.frame_post_draw; var im := v.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); sheet.blend_rect(im, Rect2i(0, 0, 300, 270), Vector2i(j % cols * 300, j / cols * 270)); j += 1; n.queue_free(); await g.get_tree().process_frame
		sheet.save_png(g.shot_dir + "/set_%d.png" % i); print("set %d: %d pieces in %d ms, slowest %s %d ms, %d triangles each" % [i, ids.size(), Time.get_ticks_msec() - t0, worst[1], worst[0], tris / ids.size()])
	g.tell("photographed", true)
## Every piece from the front, the side, the back and above, on sheets of twenty four.
static func round_(g: Node, k: Node, from: int, to: int, only := [], tag := "x") -> void:
	k.desk.visible = false
	while k.desk.pic_view != null:
		await g.get_tree().process_frame
	var b: Array = k.desk.booth()
	var v: SubViewport = b[0]
	var c: Camera3D = b[1]
	v.size = Vector2i(230, 230)
	v.reparent(g)
	var lib := Lib.new()
	v.add_child(lib)
	var ids := []
	for s: Dictionary in Stage.SETS:
		ids.append_array(s.keys())
	if not only.is_empty():
		ids = only
	var sheet: Image = null
	for i in range(from, mini(to, ids.size())):
		var j := (i - from) % 24
		if j == 0:
			sheet = Image.create(1860, 12 * 230, false, Image.FORMAT_RGBA8)
			sheet.fill(Color(.16, .15, .15))
		var id: String = ids[i]
		var n: Node3D = Stage.make(id)
		Stage.words(n, id, {neon = "BAR", plaque = "In memory", poster = "OBEY", zonesign = "ZONE 7"}.get(id, ""))
		v.add_child(n)
		Stage.move(Stage.lives(n), .37, Vector3(1, 1, 4))
		lib.begin()
		if Pens.has(id):
			Pens.put(lib, Stage.part(n, "beast"), {k = id}, 3.0, Vector3(1, 1, 9), {})
		lib.finish()
		for l in n.find_children("*", "Light3D", true, false):
			l.light_energy *= .5
		var a := Studio.bounds(n)
		var mid := a.get_center()
		print("SIZE %s %.2f %.2f %.2f low %.2f" % [id, a.size.x, a.size.y, a.size.z, a.position.y])
		c.size = a.size.length() * .82 + .1
		for w in 4:
			var u: Vector3 = [Vector3(1.2, 1.0, 3.0), Vector3(3.2, .5, -.6), Vector3(-1.2, .8, -3.0), Vector3(.3, 4.0, 1.6)][w]
			c.position = mid + u * 4
			c.look_at(mid)
			v.render_target_update_mode = SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			var im := v.get_texture().get_image()
			im.convert(Image.FORMAT_RGBA8)
			sheet.blend_rect(im, Rect2i(0, 0, 230, 230), Vector2i((j % 2) * 940 + w * 230, j / 2 * 230))
		n.queue_free()
		await g.get_tree().process_frame
		if j == 23 or i == mini(to, ids.size()) - 1:
			sheet.save_png("%s/round_%s%02d.png" % [g.shot_dir, tag if not only.is_empty() else "", i / 24])
			print("SHEET %d: %s" % [i / 24, ", ".join(ids.slice(i - j, i + 1))])
	g.tell("photographed", true)
## Every floor and wall finish.
static func finishes(g: Node, k: Node) -> void:
	k.desk.visible = false
	while k.desk.pic_view != null or not k.desk.pics.has("cw_0"):
		await g.get_tree().process_frame
	for walls: bool in [false, true]:
		var L := Coat.list(walls)
		var sheet := Image.create(8 * 220, ceili(L.size() / 8.0) * 180, false, Image.FORMAT_RGBA8)
		for i in L.size():
			var im: Image = k.desk.pics[L[i][0]].get_image()
			im.convert(Image.FORMAT_RGBA8)
			sheet.blit_rect(im, Rect2i(0, 0, 220, 180), Vector2i(i % 8 * 220, i / 8 * 180))
		sheet.save_png(g.shot_dir + ("/fin_wall.png" if walls else "/fin_floor.png"))
	g.tell("photographed", true)
## Staircases, large, from every side, in a few places' own materials.
static func steps(g: Node, k: Node, styles: Array) -> void:
	k.desk.visible = false
	while k.desk.pic_view != null:
		await g.get_tree().process_frame
	var b: Array = k.desk.booth()
	var v: SubViewport = b[0]
	var c: Camera3D = b[1]
	v.size = Vector2i(640, 640)
	v.reparent(g)
	for st: int in styles:
		var sheet := Image.create(1920, 1280, false, Image.FORMAT_RGBA8)
		sheet.fill(Color(.16, .15, .15))
		var n: Node3D = load("res://scripts/stage/stairs.gd").whole(st, 0.0)
		v.add_child(n)
		for l in n.find_children("*", "Light3D", true, false):
			l.light_energy *= .6
		for w in 6:
			var u: Vector3 = [Vector3(-1.2, .9, 3.0), Vector3(3.2, .5, -.6), Vector3(-1.2, .8, -3.0), Vector3(.3, 4.0, 1.6), Vector3(-1.4, .7, 3.0), Vector3(-3, .4, .5)][w]
			c.size = 8.6 if w != 4 else 3.4
			var mid := Vector3(0, 3.0, 0) if w != 4 else Vector3(-.8, 1.0, 2.4)
			c.position = mid + u * 4
			c.look_at(mid)
			v.render_target_update_mode = SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			var im := v.get_texture().get_image()
			im.convert(Image.FORMAT_RGBA8)
			sheet.blend_rect(im, Rect2i(0, 0, 640, 640), Vector2i(w % 3 * 640, w / 3 * 640))
		n.queue_free()
		sheet.save_png("res://shots/steps_%d.png" % st)
	v.queue_free()
## One of the story sets, from all sides: "worlds_School" and so on.
static func world(g: Node, k: Node, i: int) -> void: await round_(g, k, 0, 99, Stage.SETS[21 + i].keys(), "w%d_" % i)
