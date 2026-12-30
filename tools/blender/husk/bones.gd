extends SceneTree
## godot --headless --path . -s res://tools/blender/husk/bones.gd   The husk's baked movement, after hinge.py
func _init() -> void:
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://models/meta.json")).husk
	var i := Image.create_from_data(m.names.size() * 3, int(m.frames), false, Image.FORMAT_RGBAF, FileAccess.get_file_as_bytes("res://tools/bake/raw/husk.tex"))
	print("bones ", ResourceSaver.save(ImageTexture.create_from_image(i), "res://models/husk_bones.res", ResourceSaver.FLAG_COMPRESS))
	quit()
