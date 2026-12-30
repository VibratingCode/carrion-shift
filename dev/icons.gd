extends Control
## The small drawn signs of the map maker. Everything is drawn on a field of 24 by 24, so they stay sharp at any size.
var id := ""
var tint := Color.WHITE
var bold := 1.9
static func make(id_: String, s := 22.0, c := Color.WHITE) -> Control:
	var o: Control = load("res://dev/icons.gd").new()
	o.id = id_
	o.tint = c
	o.custom_minimum_size = Vector2(s, s)
	o.size = Vector2(s, s)
	o.mouse_filter = MOUSE_FILTER_IGNORE
	return o
func be(id_: String) -> void:
	if id == id_: return
	id = id_
	queue_redraw()
func ink(c: Color) -> void:
	if tint == c: return
	tint = c
	queue_redraw()
## A line through these points: x, y, x, y...
func path(p: Array, shut := false) -> void:
	var o := PackedVector2Array()
	for i in range(0, p.size(), 2): o.append(Vector2(p[i], p[i + 1]))
	if shut: o.append(o[0])
	draw_polyline(o, tint, bold, true)
	for q: Vector2 in o: draw_circle(q, bold * .5, tint, true, -1, true)
func body(p: Array, a := 1.0) -> void:
	var o := PackedVector2Array()
	for i in range(0, p.size(), 2): o.append(Vector2(p[i], p[i + 1]))
	draw_colored_polygon(o, Color(tint, tint.a * a))
func dot(x: float, y: float, r: float) -> void: draw_circle(Vector2(x, y), r, tint, true, -1, true)
func hoop(x: float, y: float, r: float, a := 0.0, b := TAU) -> void: draw_arc(Vector2(x, y), r, a, b, 40, tint, bold, true)
func block(x: float, y: float, w: float, h: float, a := 1.0) -> void: draw_rect(Rect2(x, y, w, h), Color(tint, tint.a * a))
func star(x: float, y: float, r: float) -> void:
	var o := []
	for i in 10:
		var q := Vector2.from_angle(-PI / 2 + i * PI / 5) * (r if i % 2 == 0 else r * .44)
		o.append_array([x + q.x, y + q.y])
	body(o)
func _draw() -> void:
	draw_set_transform(Vector2(), 0, size / 24.0)
	match id:
		# tools
		"pick": body([6, 3, 18.5, 13, 12.6, 13.6, 15.6, 20, 12.9, 21.2, 10, 14.7, 6, 18.6])
		"brush":
			path([20, 4, 11, 13])
			body([10.6, 11.4, 13, 13.8, 11.5, 17.5, 7.5, 20, 3.5, 20.2, 5.4, 17.8, 6.4, 13.6])
		"box": block(4.5, 4.5, 15, 15, .85)
		"frame":
			path([4, 4, 20, 4, 20, 20, 15.5, 20])
			path([8.5, 20, 4, 20, 4, 4])
			block(7.5, 7.5, 9, 9, .35)
		"line":
			path([5, 19, 19, 5])
			dot(5, 19, 2.6)
			dot(19, 5, 2.6)
		"fill":
			path([11, 3.6, 19.4, 12, 11.4, 20, 3, 11.6], true)
			body([4.6, 12, 17.8, 12, 11.4, 18.6], .75)
			body([21, 14.6, 22.8, 18.6, 21, 20.6, 19.2, 18.6])
		"wipe":
			path([13.6, 4, 20.4, 10.8, 11.6, 19.6, 7.4, 19.6, 3.8, 16, 3.8, 13.8], true)
			body([13.6, 4, 20.4, 10.8, 15.6, 15.6, 8.8, 8.8], .85)
			path([11, 20.6, 21, 20.6])
		"copy":
			path([15.5, 8.5, 15.5, 4, 4, 4, 4, 15.5, 8.5, 15.5])
			path([8.5, 8.5, 20, 8.5, 20, 20, 8.5, 20], true)
			block(11, 11, 6.5, 6.5, .4)
		"scatter": for q: Array in [[6, 7, 2.3], [13, 4.6, 1.6], [18.6, 9, 2.4], [11.4, 12, 2.6], [5, 16, 1.7], [17, 17.6, 2.1], [10.6, 19.6, 1.5]]: dot(q[0], q[1], q[2])
		"wire":
			hoop(5.8, 17.6, 3.2)
			hoop(18.2, 6.4, 3.2)
			path([8.4, 15.6, 11.4, 15.2, 12.6, 8.8, 15.4, 8.2])
		# kinds of pieces
		"g0":
			for y in 3: for x in 3: block(3.5 + x * 7 - (3.5 if y == 1 else 0.0) + (0.0 if x or y != 1 else 3.5), 4.5 + y * 5.4, 6 if x or y != 1 else 2.5, 4.4)
			block(20.5, 9.9, 0, 4.4)
		"g1": # a skull with jaws
			body([12, 2.8, 17, 4.2, 20, 8, 20, 12.4, 17.6, 15.4, 17, 18, 7, 18, 6.4, 15.4, 4, 12.4, 4, 8, 7, 4.2])
			for x in [8.6, 15.4]: draw_circle(Vector2(x, 11), 2.3, Color(.07, .06, .065), true, -1, true)
			for x in [9, 12, 15]: path([x, 18, x, 21])
		"g2":
			body([3, 7, 19.4, 7, 21, 8.6, 21, 11.4, 12.6, 11.4, 11.2, 14.4, 9, 14.4, 7.6, 20, 3, 20, 4.8, 13, 3, 10.6])
		"g3":
			path([5.5, 3.5, 5.5, 21])
			body([6.5, 4, 19.5, 5.4, 16.2, 9, 19.5, 12.8, 6.5, 13.8])
		"g4": # a chair by a lamp
			path([4, 20, 4, 10, 6.5, 10, 6.5, 14.5, 13.5, 14.5, 13.5, 20])
			block(4, 14.2, 9.6, 3)
			body([15.4, 9, 17.4, 3.6, 20, 3.6, 22, 9])
			path([18.7, 9, 18.7, 20.4])
			path([16.4, 20.6, 21, 20.6])
		"g5":
			body([12, 2, 17.4, 9, 14.6, 9, 19.4, 15.6, 4.6, 15.6, 9.4, 9, 6.6, 9])
			block(10.8, 15, 2.4, 6.4)
		"g6":
			hoop(12, 12, 8.8)
			path([3.4, 12, 20.6, 12])
			var o := PackedVector2Array()
			for i in 33: o.append(Vector2(12, 12) + Vector2(cos(i * TAU / 32) * 4, sin(i * TAU / 32) * 8.8))
			draw_polyline(o, tint, bold, true)
		"g7":
			path([12, 6.4, 8.4, 4.6, 3.4, 4.8, 3.4, 18.4, 8.4, 18.2, 12, 20, 15.6, 18.2, 20.6, 18.4, 20.6, 4.8, 15.6, 4.6, 12, 6.4, 12, 20])
			for y in [9, 12.4]:
				path([5.8, y, 9.2, y + .4])
				path([14.8, y + .4, 18.2, y])
		"g8": star(12, 12.6, 10)
		# drawn pieces of the tray
		"p_ceil":
			path([4, 20, 4, 6, 20, 6, 20, 20])
			path([12, 18, 12, 9.4])
			path([9.4, 12, 12, 9.4, 14.6, 12])
			path([9.4, 15.6, 12, 18.2, 14.6, 15.6])
		"p_unseen":
			for x in [4, 9.3, 14.6, 20]: path([x, 4, x, 20])
			block(4, 4, 16, 16, .16)
			path([2, 20, 22, 20])
			path([8, 8, 16, 16])
			path([16, 8, 8, 16])
		"p_push":
			for q in [[7, 15], [12, 20], [17, 13]]:
				path([3, q[0], q[1], q[0]])
				path([q[1] - 2.6, q[0] - 2.4, q[1], q[0], q[1] - 2.6, q[0] + 2.4])
		"p_field":
			for x in range(4, 21, 4):
				path([x, 4, x + 1.6, 4])
				path([x, 20, x + 1.6, 20])
				path([4, x, 4, x + 1.6])
				path([20, x, 20, x + 1.6])
			block(10.6, 7.4, 2.8, 9.2)
			block(7.4, 10.6, 9.2, 2.8)
		"p_a_smoke", "p_a_mist":
			var low := id == "p_a_mist"
			for q in ([[7, 18, 2.6], [10, 14, 3.4], [14.5, 9.5, 4.4], [9, 7.5, 3.4]] if not low else [[5, 16, 3], [10, 14.4, 4], [15.4, 15, 3.8], [19.6, 17, 2.6]]):
				draw_circle(Vector2(q[0], q[1]), q[2], Color(tint, .3), true, -1, true)
				hoop(q[0], q[1], q[2])
		"p_a_steamjet":
			block(3, 9, 5, 6)
			for a in [-.45, -.15, .15, .45]: path([10, 12 + a * 4, 20.6, 12 + a * 16])
		"p_a_sparks":
			body([13.4, 3, 7, 13, 11.4, 13, 9.8, 21, 17, 10.4, 12.4, 10.4])
			for q in [[5, 7], [19.4, 6], [19, 17], [4.6, 17.6]]: dot(q[0], q[1], 1)
		"p_a_embers", "p_a_fireflies", "p_a_flies":
			for q in [[6, 17, 1.6], [10, 12, 1.2], [15, 16, 1.9], [18, 8, 1.3], [8, 6, 1], [13, 5, 1.5], [19, 14, .9], [4.6, 10, .9]]:
				dot(q[0], q[1], q[2])
				if id == "p_a_fireflies": draw_circle(Vector2(q[0], q[1]), q[2] * 2.2, Color(tint, .22), true, -1, true)
				if id == "p_a_flies": path([q[0] - 2, q[1] - 1.8, q[0], q[1], q[0] + 2, q[1] - 1.8])
		"p_a_dustfall":
			path([3, 4, 21, 4])
			for i in 26: dot(12 + sin(i * 7.7) * (1.2 + i * .12), 5.6 + i * .6, .5 + .25 * (i % 3))
		"p_a_drip", "p_a_bleed":
			path([4, 4, 20, 4])
			body([12, 7, 15.6, 13.4, 14.6, 16.4, 12, 17.4, 9.4, 16.4, 8.4, 13.4])
			path([7, 20.6, 17, 20.6])
		"p_a_leaves", "p_a_confetti":
			for i in 9:
				var c := Vector2(4.4 + (i * 7) % 16, 4.6 + (i * 5) % 15)
				var u := Vector2.from_angle(i * 1.3) * (2.6 if id == "p_a_leaves" else 1.7)
				var w := u.orthogonal() * .45
				draw_colored_polygon(PackedVector2Array([c - u, c + w, c + u, c - w]), tint if id == "p_a_leaves" else Color.from_hsv(i / 9.0, .7, 1))
		"p_a_sound":
			body([3, 9.4, 7, 9.4, 12, 5, 12, 19, 7, 14.6, 3, 14.6])
			for x in [3.4, 6.6, 9.8]: hoop(12, 12, x, -.8, .8)
		"p_s_counter":
			for x in [5, 9, 13, 17]: path([x, 5, x, 19])
			path([2.6, 16, 20, 8])
		"p_s_clock_":
			hoop(12, 12, 9)
			path([12, 6.6, 12, 12, 16, 14])
		"p_s_delay":
			path([5, 3.4, 19, 3.4])
			path([5, 20.6, 19, 20.6])
			path([7, 3.4, 7, 7, 12, 12, 7, 17, 7, 20.6])
			path([17, 3.4, 17, 7, 12, 12, 17, 17, 17, 20.6])
			body([8.6, 19.8, 12, 15.4, 15.4, 19.8])
		"p_s_dice":
			path([4, 4, 20, 4, 20, 20, 4, 20], true)
			for q in [[8, 8], [16, 8], [12, 12], [8, 16], [16, 16]]: dot(q[0], q[1], 1.6)
		"p_s_gate_":
			path([5, 11, 19, 11, 19, 20.4, 5, 20.4], true)
			draw_arc(Vector2(12, 10), 4.6, PI, TAU, 24, tint, bold, true)
			dot(12, 15, 1.5)
		# the bar
		"menu": for y in [6, 12, 18]: path([4, y, 20, y])
		"undo":
			path([9, 4, 4.4, 8.6, 9, 13.2])
			path([4.8, 8.6, 14, 8.6, 18, 10.4, 19.4, 14, 18, 17.6, 14, 19.4, 8.6, 19.4])
		"redo":
			path([15, 4, 19.6, 8.6, 15, 13.2])
			path([19.2, 8.6, 10, 8.6, 6, 10.4, 4.6, 14, 6, 17.6, 10, 19.4, 15.4, 19.4])
		"play": body([6, 3.4, 20.4, 12, 6, 20.6])
		"stop": block(5.5, 5.5, 13, 13)
		"up": path([5, 15.4, 12, 8.4, 19, 15.4])
		"down": path([5, 8.6, 12, 15.6, 19, 8.6])
		"left": path([15.4, 5, 8.4, 12, 15.4, 19])
		"right": path([8.6, 5, 15.6, 12, 8.6, 19])
		"view":
			var o := PackedVector2Array()
			for i in 25: o.append(Vector2(2.6 + i * .783, 12 - 6.2 * sin(i * PI / 24)))
			for i in 25: o.append(Vector2(21.4 - i * .783, 12 + 6.2 * sin(i * PI / 24)))
			draw_polyline(o, tint, bold, true)
			dot(12, 12, 3)
		"good":
			hoop(12, 12, 9)
			path([7.6, 12.4, 10.8, 15.6, 16.6, 8.8])
		"bad":
			path([12, 3, 21.6, 20, 2.4, 20], true)
			path([12, 9, 12, 14])
			dot(12, 17, 1.4)
		"find":
			hoop(10.2, 10.2, 6.4)
			path([15, 15, 20.6, 20.6])
		"save":
			path([4, 4, 16.6, 4, 20, 7.4, 20, 20, 4, 20], true)
			block(7.4, 13, 9.2, 7, .85)
			block(8, 4, 7, 5, .85)
		"floors":
			path([12, 3.6, 21, 8.4, 12, 13.2, 3, 8.4], true)
			path([3, 12.6, 12, 17.4, 21, 12.6])
			path([3, 16.6, 12, 21.4, 21, 16.6])
		"keep":
			path([6, 3.6, 18, 3.6, 18, 20.6, 12, 16, 6, 20.6], true)
		"turn":
			hoop(12, 12.6, 7.6, -PI * .35, PI * 1.3)
			body([13.2, 1.6, 18.8, 5.4, 12.6, 8.8])
		"mirror":
			path([12, 3, 12, 21])
			body([9.4, 6, 9.4, 18, 3, 18])
			path([14.6, 6, 14.6, 18, 21, 18], true)
		"snap":
			path([5, 4, 5, 13, 7.4, 17.6, 12, 19.4, 16.6, 17.6, 19, 13, 19, 4])
			block(3.4, 3, 3.4, 4)
			block(17.2, 3, 3.4, 4)
		"size":
			hoop(12, 12, 8.8)
			dot(12, 12, 3.4)
		"cling":
			block(3, 3, 3.6, 18)
			path([20.6, 12, 10.4, 12])
			path([14, 8.2, 10.2, 12, 14, 15.8])
