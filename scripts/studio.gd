class_name Studio
## Lighting and framing for product shots of the gear.
static var pano: Sky
static func sky(e: Environment) -> void:
	if pano == null:
		pano = Sky.new(); var m := ProceduralSkyMaterial.new(); m.sky_top_color = Color(.55, .62, .75); m.sky_horizon_color = Color(1, .85, .7); m.ground_bottom_color = Color(.16, .1, .1); m.ground_horizon_color = Color(.5, .22, .16); m.sun_angle_max = 40; pano.sky_material = m; pano.radiance_size = Sky.RADIANCE_SIZE_128
	e.sky = pano; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
static func bounds(n: Node3D) -> AABB:
	var b := AABB(); var first := true; var inv := n.global_transform.affine_inverse()
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		var a := inv * m.global_transform * m.get_aabb(); b = a if first else b.merge(a); first = false
	return b
static func frame(c: Camera3D, n: Node3D, w: Dictionary) -> void:
	var b := bounds(n); var mid := n.global_transform * b.get_center(); var gun: bool = w.group < 4
	c.size = maxf(b.size.z * .66, b.size.y * 1.15) * n.scale.x if gun else maxf(b.size.x * .8, b.size.y * 1.12); c.position = mid + (Vector3(-3, 1.0, .9) if gun else Vector3(1.4, 1.0, 3)); c.look_at(mid)
