extends SceneTree
## Both vehicles as .glb. export_rides.gd -- <folder>
func _init() -> void: run.call_deferred()
func own(n: Node, r: Node) -> void: for c in n.get_children(): c.owner = r; own(c, r)
func run() -> void:
	for q in [["Technical", Rides.technical()], ["Kite 2", Rides.bird()], ["Searchlight tower", Outside.tower()], ["Coolant tank", Outside.coolant()]]:
		var n: Node3D = q[1]; root.add_child(n)
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): if m.material_override is ShaderMaterial: m.material_override = Arms.steel(Color(.5, .5, .5))
		own(n, n); var d := GLTFDocument.new(); var s := GLTFState.new(); d.append_from_scene(n, s); print(q[0], " ", d.write_to_filesystem(s, OS.get_cmdline_user_args()[0] + "/" + q[0] + ".glb"))
	quit()
