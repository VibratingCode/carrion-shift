class_name Hues
## The colours that mean something, for eyes that do not tell red from green, or blue from yellow.
static var mode := 0
const NAMES := ["Normal", "Red and green", "Blue and yellow"]
const SET := { # normal, hard to tell red from green, hard to tell blue from yellow
	foe = [Color(1, .15, .1), Color(1, .62, .05), Color(1, .12, .2)],
	friend = [Color(.3, 1, .4), Color(.35, .65, 1), Color(.35, 1, .95)],
	nest = [Color(1, .55, .1), Color(1, .95, .6), Color(1, .6, .75)],
	way = [Color(.2, 1, .4), Color(.45, .8, 1), Color(.2, 1, .9)],
	acid = [Color(.6, .95, .1), Color(.95, .95, 1), Color(.75, 1, .95)]}
const WARN := [[Vector3(1.7, .08, .03), Vector3(2.8, .7, .1)], [Vector3(.1, .65, 2.6), Vector3(.2, .75, 2.2)], [Vector3(2.3, .05, .75), Vector3(2.1, .15, 1.0)]] # a warning on the floor: just begun, about to land
static func set_(m: int) -> void: mode = clampi(m, 0, 2)
static func of(k: String) -> Color: return SET[k][mode]
