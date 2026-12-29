extends SceneTree
func _init() -> void:
	for f in OS.get_cmdline_user_args():
		var s: GDScript = load("res://scripts/stage/%s.gd" % f); print(f, " ", s != null and s.can_instantiate())
	quit()
