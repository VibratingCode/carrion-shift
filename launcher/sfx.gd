class_name Sfx extends Node
static var me: Node
static var last := {}
static func play(k: String, db := 0.0, pitch := 1.0, gap := .03) -> void:
	var t := Time.get_ticks_msec() / 1000.0; var f := "res://sounds/%s_1.wav" % k
	if me == null or t - last.get(k, -9.0) < gap or not ResourceLoader.exists(f): return
	last[k] = t; var p := AudioStreamPlayer.new(); p.stream = load(f); p.volume_db = db; p.pitch_scale = pitch; me.add_child(p); p.finished.connect(p.queue_free); p.play()
