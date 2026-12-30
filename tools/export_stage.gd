extends "res://tools/export_assets.gd"
## The map maker's scenery as .glb, one folder per set. godot --headless --path . -s res://tools/export_stage.gd -- <folder>
const NAMES := ["Clinic", "Plant", "Street", "House", "Dread", "Floor marks", "On walls", "Story", "Keepsakes", "Deep", "Missions", "Stairs and lifts", "Turrets", "Cages", "Card doors", "Spawn points", "Hospital", "Lobby", "Scenes", "Evidence", "Outside", "School", "Prison", "Church", "War", "Farm", "Funfair", "Harbour", "Railway and mine", "Diner", "Space", "Castle", "Wild West", "Fittings"]
func run() -> void:
	var out := OS.get_cmdline_user_args()[0]
	for i in Stage.SETS.size():
		var to: String = out + "/" + NAMES[i]
		DirAccess.make_dir_recursive_absolute(to)
		for id: String in Stage.SETS[i]:
			var n: Node3D = Stage.make(id)
			Stage.words(n, id, {neon = "BAR", plaque = "In memory", poster = "OBEY", zonesign = "ZONE 7"}.get(id, ""))
			own(n, n)
			save(n, to + "/" + String(Stage.info(id)[0]).validate_filename() + ".glb")
			n.free()
	quit()
