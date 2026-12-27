extends "res://tools/export_assets.gd"
## Furniture, litter and camp pieces as .glb. godot --headless --path . -s res://tools/export_props.gd -- <folder>
func run() -> void:
	var out := OS.get_cmdline_user_args()[0]; var c := Camp.new()
	for k: String in Yard.STORE.keys() + Yard.ROOMS + Yard.BEYOND + ["car0", "car1", "car2", "battery", "valve", "plug", "key", "cake"] + ["flatpack", "fuse", "meatballs", "almond"]: var n := Yard.make(k); own(n, n); save(n, out + "/Models/Props/" + k.capitalize() + ".glb"); n.free()
	for q: Array in [["Barricade", c.model("wall")], ["Spike strip", c.model("spike")], ["Generator", c.generator()]]: own(q[1], q[1]); save(q[1], out + "/Models/Props/" + q[0] + ".glb"); q[1].free()
	c.free(); quit()
