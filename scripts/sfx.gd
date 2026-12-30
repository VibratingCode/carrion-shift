class_name Sfx extends Node
## Random takes, throttled per sound so a hundred deaths in a frame stay a crunch and not a wall of noise.
static var me: Sfx
static var hear := Callable() # whoever writes down what there was to hear
var takes := {}
var last := {}
var pool: Array[AudioStreamPlayer] = []
var at := 0
var calm := AudioStreamPlayer.new()
var hot := AudioStreamPlayer.new()
var flame := AudioStreamPlayer.new()
var shop := AudioStreamPlayer.new() # muzak, while the store is open
var hum := AudioStreamPlayer.new() # the lights in the yellow rooms
var tune := 0.0
var place := AudioStreamPlayer.new() # what a level further in sounds like
var room := ""
var amb := 0.0
var buzz := 0.0
var heat := 0.0
var want := 0.0
var ear := Vector2()
func _init() -> void:
	me = self
	process_mode = PROCESS_MODE_ALWAYS
	for b in ["Music", "Effects"]: if AudioServer.get_bus_index(b) < 0: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	for f in ResourceLoader.list_directory("res://sounds"):
		if f.ends_with(".wav"):
			var k := f.substr(0, f.rfind("_"))
			if not takes.has(k): takes[k] = []
			takes[k].append(load("res://sounds/" + f))
	for i in 40:
		var p := AudioStreamPlayer.new(); p.bus = "Effects"; add_child(p); pool.append(p)
	for q in [[calm, "calm"], [hot, "hot"], [shop, "muzak"], [hum, "hum"]]:
		var s: AudioStreamWAV = load("res://music/%s.wav" % q[1])
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(s.get_length() * s.mix_rate)
		q[0].stream = s; q[0].volume_db = -60; q[0].bus = "Music"; add_child(q[0])
func _ready() -> void:
	place.volume_db = -60; add_child(place); calm.play(); hot.play(); hum.bus = "Effects"
static func loud(bus: String, k: float) -> void: var i := AudioServer.get_bus_index(bus); AudioServer.set_bus_volume_db(i, linear_to_db(maxf(.0001, k * k))); AudioServer.set_bus_mute(i, k <= 0)
func hush() -> void:
	set_process(false)
	for p in pool + [calm, hot, flame, shop, hum, place]: p.stop(); p.stream = null
	takes.clear(); hear = Callable()
func _process(d: float) -> void:
	heat = move_toward(heat, want, d * (.8 if want > heat else .15))
	for q in [[shop, tune, -11], [hum, buzz, -20]]:
		if q[1] > 0 and not q[0].playing: q[0].play()
		elif q[1] <= 0 and q[0].playing: q[0].stop()
		q[0].volume_db = linear_to_db(maxf(.001, q[1])) + q[2]
	if room == "" and place.playing: place.stop()
	elif room != "": place.volume_db = linear_to_db(clampf(move_toward(db_to_linear(place.volume_db + 9), amb, d * (9 if room == "party" else 1)), .001, 1)) - 9
	shop.pitch_scale = clampf(tune, .35, 1.0)
	calm.volume_db = linear_to_db(maxf(.001, (1 - heat * .8) * (1 - maxf(maxf(tune, buzz * .6), amb * .75 * float(room != ""))))) - 9
	hot.volume_db = linear_to_db(maxf(.001, heat)) - 7
## Each place has its own loop.
func enter(k: String) -> void:
	room = k; amb = 0; place.stop(); if k == "": return
	var s: AudioStreamWAV = load("res://music/%s.wav" % k); s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(s.get_length() * s.mix_rate); place.stream = s; place.bus = "Music" if k in ["party", "waltz"] else "Effects"; place.volume_db = -60; place.play()
static func play(k: String, db := 0.0, pitch := 1.0, gap := .035) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	if not me.takes.has(k) or t - me.last.get(k, -9.0) < gap: return
	me.last[k] = t
	if hear.is_valid(): hear.call(k)
	me.at = (me.at + 1) % me.pool.size()
	var p := me.pool[me.at]
	p.stream = me.takes[k].pick_random(); p.volume_db = db; p.pitch_scale = pitch * randf_range(.94, 1.06); p.play()
static func hit(k: String, pos: Vector2, db := 0.0, pitch := 1.0, gap := .05) -> void:
	var d := pos.distance_to(me.ear)
	if d < 32 and hear.is_valid(): hear.call(k, pos)
	if d < 32: play(k, db - d * .7, pitch, gap)
