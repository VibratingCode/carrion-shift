class_name Pens
## The animals in the cages and tanks. They are the game's own monsters, alive, drawn at whatever size fits.
## how: stand, float, swim, crouch, hang, bound, lie, jar, ice. [how, room to the sides, headroom, usual occupant]
const HOLD := {pencage = ["stand", .56, 2.35, "reaver"], pentank = ["float", .62, 1.75, "spitter"], penwide = ["swim", .8, 1.7, "bather"], pencell = ["stand", 1.0, 2.4, "husk"], pencrate = ["crouch", .62, 1.55, "hound"], penhang = ["hang", .38, 1.4, "marrow"], penpost = ["bound", .75, 2.2, "porter"], pentable = ["lie", .5, 1.9, "clerk"], penjar = ["jar", .22, .6, "gnawer"], pencryo = ["ice", .6, 2.1, "brute"], pencart = ["crouch", .3, .78, "skitter"]}
const KINDS := ["husk", "gnawer", "skitter", "marrow", "spitter", "reaver", "brute", "clerk", "stocker", "hound", "lurk", "grin", "tangle", "moth", "bather", "porter", "guest", "forkman", "drain", "stoker", "voice", "matriarch", "landlord"]
static func has(id: String) -> bool: return HOLD.has(id)
static func who(t: Dictionary) -> String: var w: String = t.get("w", ""); return w if w in KINDS else HOLD[t.k][3]
static func fit(lib: Lib, t: Dictionary) -> float:
	var h: Array = HOLD[t.k]; var w := who(t); return minf(Horde.KIND[w].size, minf(h[2] / float(lib.kinds[w].meta.h), h[1] / (float(Horde.KIND[w].r) * 1.25)))
## see: where he is. mad: how worked up it is, 0 to 1. Returns true at the moment it hits the bars.
static func put(lib: Lib, hub: Node3D, t: Dictionary, clock: float, see: Vector3, s: Dictionary) -> bool:
	if not is_instance_valid(hub) or not hub.is_inside_tree(): return false
	var how: String = HOLD[t.k][0]; var w := who(t); var z := fit(lib, t); var at := hub.global_transform; var sd := fposmod(at.origin.x * 3.1 + at.origin.z * 1.7, 10.0); var c := clock + sd; var u := at.affine_inverse() * see; var far := Vector2(u.x, u.z).length()
	var near := clampf((5.0 - far) / 2.0, 0, 1) if how not in ["ice", "jar"] else 0.0; s.mad = move_toward(s.get("mad", 0.0), near, .02); var mad: float = s.mad
	var f := Lib.frame("idle", c * .3); var x := Transform3D(); var yaw := sin(c * .23) * 1.1 + sin(c * .11) * 1.3; var hit := false; var beat := fposmod(c * .55, 1.0)
	if mad > .5 and how in ["stand", "crouch", "float", "swim", "bound", "hang"]:
		f = Lib.frame("atk", clampf(beat * 1.6, 0, 1)) if beat < .62 else Lib.frame("idle", c); hit = beat > .3 and s.get("was", 1.0) <= .3
	s.was = beat; s.yaw = lerp_angle(s.get("yaw", yaw), lerp_angle(yaw, atan2(u.x, u.z), minf(1, mad * 1.6)), .07); yaw = s.yaw
	match how:
		"stand":
			var pace := (1 - mad) * maxf(0, HOLD[t.k][1] - .2 - float(Horde.KIND[w].r) * z * 1.5); var a := sin(c * .5) * pace; if pace > .15 and mad < .1: f = Lib.frame("walk", c * .42); yaw = PI / 2 * signf(cos(c * .5)); s.yaw = lerp_angle(s.yaw, yaw, .1); yaw = s.yaw
			x = Transform3D(Basis(Vector3.UP, yaw), Vector3(a, 0, 0) + (Vector3(sin(yaw), 0, cos(yaw)) * .16 * maxf(0, sin(beat * PI)) if mad > .5 else Vector3()))
		"crouch": x = Transform3D(Basis(Vector3.UP, lerp_angle(sin(c * .3) * .4, atan2(u.x, u.z), mad * .5)), Vector3(0, 0, .12 * mad * sin(beat * PI)))
		"float": x = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, .16 * sin(c * .5)) * Basis(Vector3.BACK, .12 * sin(c * .37)), Vector3(0, .12 + .1 * sin(c * .7), 0))
		"swim": var a := c * .35; var r := maxf(0, 1.15 - float(lib.kinds[w].meta.h) * z * .42) * (1 - mad * .4); x = Transform3D(Basis(Vector3.UP, lerp_angle(PI / 2 * signf(cos(a)), atan2(u.x, u.z), mad)) * Basis(Vector3.RIGHT, .3 * (1 - mad)), Vector3(sin(a) * r, .1 + .14 * sin(c * .8), 0)); if mad < .2: f = Lib.frame("walk", c * .3)
		"hang": x = Transform3D(Basis(Vector3.UP, yaw), Vector3())
		"bound": x = Transform3D(Basis(Vector3.UP, clampf(atan2(u.x, u.z), -.7, .7) * mad), Vector3(0, 0, .12 * mad * sin(beat * PI)))
		"lie": x = Transform3D(Basis(Vector3.UP, PI / 2) * Basis(Vector3.RIGHT, -PI / 2), Vector3(float(lib.kinds[w].meta.h) * z * .5, .06 + .02 * absf(sin(c * 7)) * float(fposmod(c * .3, 1.0) < .2), 0)); f = Lib.frame("idle", c * (.3 if fposmod(c * .3, 1.0) > .2 else 2.0))
		"jar": x = Transform3D(Basis(Vector3.UP, c * .25) * Basis(Vector3.RIGHT, -.5), Vector3(0, .1 + .03 * sin(c * .9), 0))
		"ice": f = Lib.frame("atk", .35); x = Transform3D(Basis(), Vector3())
	lib.put(lib.kinds[w], true, at * x * Transform3D(Basis.from_scale(Vector3.ONE * z), Vector3()), f, 0, 0, 1.0 if how == "ice" else 0.0, .35 if how == "lie" else 0.0, fposmod(sd, .4)); return hit
