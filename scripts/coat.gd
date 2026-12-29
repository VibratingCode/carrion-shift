class_name Coat
## Finishes for floors and walls that somebody painted on by hand, in any place. How they look is in shaders/coat.gdshaderinc.
## A floor keeps one letter a tile in "fl", and four a tile in "wl": one for each side of a wall, in the order of WAYS.
const N := 40
const T := 2.0
const WAYS := [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]
const FLOOR := [
	["Hospital vinyl", "Pale green sheet, welded at the seams"], ["Blue vinyl", "The other ward"], ["Checked lino", "Old, green and cream"], ["White tile", "Hospital, bathroom, kitchen"], ["Green mosaic", "Operating theatres"], ["Terrazzo", "A lobby, with brass strips"],
	["Marble", "Polished slabs"], ["Black and white marble", "For making an entrance"], ["Carpet tiles", "Any office"], ["Red carpet", "Patterned"], ["Oak boards", ""], ["Dark parquet", "Herringbone"], ["Worn planks", "You can see down between them"], ["Painted concrete", "Scuffed through"], ["Bare concrete", "Cracked and stained"],
	["Tread plate", "Steel"], ["Steel grating", "Dark underneath"], ["White resin", "A laboratory. Very shiny"], ["Studded rubber", ""], ["Brick floor", ""], ["Quarry tile", "Kitchens"], ["Rusted plate", ""], ["Flesh", "It has grown over whatever was here"], ["Hexagon tile", "An old washroom"],
	["Grass", "Creeps over its edges"], ["Dead grass", "Creeps over its edges"], ["Dirt", "Creeps over its edges"], ["Mud", "Wet"], ["Gravel", ""], ["Sand", ""], ["Snow", ""], ["Forest floor", "Leaves and twigs"], ["Ash", "Something large burned here"],
	["Asphalt", "Roads and car parks"], ["Pavement", "Slabs"], ["Cobbles", ""], ["Decking", ""], ["Concrete yard", "Big slabs, weeds in the joints"], ["Flagstones", "Moss between them"], ["Ice", ""]]
const WALL := [
	["Hospital green", "Green below, cream above, and a rail"], ["Hospital blue", "Blue below, cream above, and a rail"], ["Ward white", "White, with a wooden rail"], ["White tile", "To the ceiling"], ["Asylum tile", "Green tile halfway up"], ["Steel panels", "Operating theatres, kitchens"], ["Padded", "For his own safety"],
	["Wooden slats", "A lobby"], ["Marble", "A lobby"], ["White plaster", "Clean"], ["Cracked plaster", "Bricks showing through"], ["Peeling paint", ""], ["Flowered paper", ""], ["Striped paper", ""], ["Red brick", ""], ["White brick", "Painted over"], ["Concrete block", ""], ["Bare concrete", ""],
	["Corrugated steel", ""], ["Rusted sheets", ""], ["Barn boards", ""], ["Logs", "A cabin"], ["Rough stone", ""], ["Cut stone", ""], ["Glass front", "Dark glass in steel frames"], ["White siding", "A house, peeling"], ["Stucco", ""], ["Nursery", "Ducks. They are all smiling"], ["Flesh", ""], ["Burnt", ""], ["Lead panels", "X-ray rooms"], ["Sound foam", "Nobody will hear"],
	["Brick front, windows", "A house from outside. Some are lit"], ["Hospital front, windows", "From outside. Some are lit"], ["Shop front", "Dark glass and a striped awning"]]
const WILD := [23, 25, 26, 27, 28, 29, 30, 31, 32, 33]
static func is_(id: String) -> bool: return id.begins_with("cf_") or id.begins_with("cw_")
static func letter(id: String) -> int: return 64 + int(id.substr(3))
static func list(walls: bool) -> Array:
	var o := [["cw_0" if walls else "cf_0", "None", "Back to what this place has"]]
	var L := WALL if walls else FLOOR
	for i in L.size():
		o.append([("cw_%d" if walls else "cf_%d") % (i + 1), L[i][0], L[i][1]])
	return o
## Cuts what does not belong in there: "" if nothing is painted at all.
static func mend(s: Variant, walls: bool) -> String:
	var n := N * N * (4 if walls else 1)
	if not s is String or s.length() != n or s.strip_edges() == "":
		return ""
	var most := 64 + (WALL.size() if walls else FLOOR.size())
	var b := (s as String).to_ascii_buffer()
	for i in n:
		if b[i] < 65 or b[i] > most:
			b[i] = 32
	return b.get_string_from_ascii()
static func on_floor(L: Level, i: int, j: int) -> int:
	var s: String = L.plan.get("fl", "")
	return 0 if s == "" else maxi(0, s.unicode_at(i + j * N) - 64)
## What the wall at (i, j) wears on the side that looks along q. A false wall wears what its neighbours do, or it would give itself away.
static func on_wall(L: Level, i: int, j: int, q: Vector2i) -> int:
	var s: String = L.plan.get("wl", "")
	if s == "" or i < 0 or j < 0 or i >= N or j >= N:
		return 0
	var d := WAYS.find(q)
	var c := s.unicode_at((i + j * N) * 4 + d)
	if c > 64:
		return c - 64
	if L.plan.tiles[i + j * N] in [".", "~"]:
		for u: int in [1, -1]:
			for k in range(1, 6):
				var w := Vector2i(i, j) + Vector2i(q.y, q.x) * u * k
				if w.x < 1 or w.y < 1 or w.x > N - 2 or w.y > N - 2 or L.at(w.x, w.y):
					break
				c = s.unicode_at((w.x + w.y * N) * 4 + d)
				if c > 64:
					return c - 64
	return 0
static func floor_map(L: Level) -> ImageTexture:
	var s: String = L.plan.fl
	var im := Image.create(N, N, false, Image.FORMAT_R8)
	for k in N * N:
		var id := maxi(0, s.unicode_at(k) - 64)
		if id in WILD and L.plan.tiles[k] in ["#", "P"]: # what grows under a wall does not come up inside
			for y in range(maxi(0, k / N - 1), mini(N, k / N + 2)):
				for x in range(maxi(0, k % N - 1), mini(N, k % N + 2)):
					var o := maxi(0, s.unicode_at(x + y * N) - 64)
					if o > 0 and not o in WILD and L.plan.tiles[x + y * N] in [".", "~"]:
						id = o
		im.set_pixel(k % N, k / N, Color8(id, 0, 0))
	return ImageTexture.create_from_image(im)
static func spread(L: Level, m: Material) -> void:
	if L.plan.get("fl", "") != "" and m is ShaderMaterial:
		m.set_shader_parameter("coats", floor_map(L))
		m.set_shader_parameter("coated", true)
static func skin(L: Level, id: int) -> ShaderMaterial:
	var m := L.wmat(Color.WHITE, 0, 0)
	m.set_shader_parameter("style", 1)
	m.set_shader_parameter("coat", id)
	return m
static func sheet(L: Level) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	L.box(st, Vector3(0, 1.25, -.03), Vector3(T, 2.5, .06))
	L.box(st, Vector3(0, .07, .01), Vector3(T, .14, .035))
	return st.commit()
## by: finish -> where its walls stand.
static func hang(L: Level, by: Dictionary) -> void:
	for id: int in by:
		L.many(sheet(L), skin(L, id), by[id])
