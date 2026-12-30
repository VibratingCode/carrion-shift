class_name Binds
## Which key or button does what. The rest of the game asks for a deed by name, or gets a press translated into the key it was made for.
## Keys are Godot's key codes, mouse buttons are negative, and the two triggers count as buttons 100 and 101.
const LT := 100
const RT := 101
const ACTS := [ # name, what it says, key, button (-1: only on one of the two)
	["up", "Move up", KEY_W, -1], ["down", "Move down", KEY_S, -1], ["left", "Move left", KEY_A, -1], ["right", "Move right", KEY_D, -1],
	["fire", "Fire", -MOUSE_BUTTON_LEFT, RT], ["nade", "Grenade", -MOUSE_BUTTON_RIGHT, LT], ["dash", "Dash", KEY_SPACE, JOY_BUTTON_LEFT_SHOULDER], ["slam", "Ground slam", KEY_SHIFT, -1],
	["use", "Glory kill, use", KEY_F, JOY_BUTTON_A], ["rage", "Rage", KEY_C, JOY_BUTTON_Y], ["relic", "Use artifact", KEY_Q, JOY_BUTTON_B], ["turret", "Place turret", KEY_E, JOY_BUTTON_X],
	["swap", "Reload, change turret", KEY_R, JOY_BUTTON_BACK], ["next", "Next weapon", 0, JOY_BUTTON_RIGHT_SHOULDER],
	["gun1", "Pistols", KEY_1, JOY_BUTTON_DPAD_UP], ["gun2", "Automatic", KEY_2, JOY_BUTTON_DPAD_RIGHT], ["gun3", "Explosive", KEY_3, JOY_BUTTON_DPAD_DOWN], ["gun4", "Heavy", KEY_4, JOY_BUTTON_DPAD_LEFT],
	["light", "Flashlight", KEY_L, JOY_BUTTON_RIGHT_STICK], ["view", "Change view", KEY_V, JOY_BUTTON_LEFT_STICK], ["sneak", "Sneak", KEY_CTRL, -1], ["build", "Build, in Holdout", KEY_B, -1], ["crew", "Crew orders", KEY_T, -1],
	["turn_l", "Camera left", KEY_COMMA, -1], ["turn_r", "Camera right", KEY_PERIOD, -1], ["tilt_u", "Camera higher", KEY_PAGEUP, -1], ["tilt_d", "Camera lower", KEY_PAGEDOWN, -1], ["zoom_i", "Camera closer", KEY_EQUAL, -1], ["zoom_o", "Camera further", KEY_MINUS, -1], ["home", "Camera reset", KEY_HOME, -1], ["mute", "Sound on, off", KEY_M, -1]]
const FIXED := [KEY_ESCAPE, KEY_F11, KEY_ENTER, KEY_KP_ENTER, KEY_META, KEY_ALT] # these belong to the menus and to Windows
const PAD_NAMES := {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", LT: "LT", RT: "RT", JOY_BUTTON_BACK: "View", JOY_BUTTON_START: "Start", JOY_BUTTON_LEFT_STICK: "Click L stick", JOY_BUTTON_RIGHT_STICK: "Click R stick", JOY_BUTTON_DPAD_UP: "D-pad up", JOY_BUTTON_DPAD_DOWN: "D-pad down", JOY_BUTTON_DPAD_LEFT: "D-pad left", JOY_BUTTON_DPAD_RIGHT: "D-pad right", JOY_BUTTON_PADDLE1: "Paddle 1", JOY_BUTTON_PADDLE2: "Paddle 2", JOY_BUTTON_PADDLE3: "Paddle 3", JOY_BUTTON_PADDLE4: "Paddle 4"}
static var own := [{}, {}] # what has been changed: keys, then buttons
static var now := [{}, {}] # act to code, everything
static var was_ := [{}, {}] # code to the code it stands in for
static func load_(k: Dictionary, p: Dictionary) -> void:
	own = [k, p]
	for w in 2:
		now[w] = {}; was_[w] = {}
		var taken := {}
		for a: Array in ACTS:
			var made: int = a[2 + w]
			if made == [0, -1][w]: continue # not on this one
			var c: int = int(own[w].get(a[0], made))
			if not allowed(w, c) or taken.has(c): c = made
			taken[c] = true; now[w][a[0]] = c
		if taken.size() != now[w].size(): # a file somebody edited by hand: two on one key
			own[w].clear(); load_(own[0], own[1]); return
		for a: String in now[w]: was_[w][now[w][a]] = made_for(a, w)
static func made_for(a: String, w: int) -> int:
	for q: Array in ACTS: if q[0] == a: return q[2 + w]
	return 0
static func allowed(w: int, c: int) -> bool:
	if w == 1: return PAD_NAMES.has(c) and c != JOY_BUTTON_START
	if c < 0: return -c in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_XBUTTON1, MOUSE_BUTTON_XBUTTON2]
	return c > 0 and c not in FIXED
## Gives a deed another key. Whatever had that key gets this one's, so nothing is ever left without. Returns what it traded with.
static func set_(w: int, a: String, c: int) -> String:
	if not allowed(w, c) or not now[w].has(a): return "no"
	var old: int = now[w][a]; var other := ""
	for b: String in now[w]: if now[w][b] == c and b != a: other = b
	own[w][a] = c
	if other != "": own[w][other] = old
	for b: String in own[w].keys(): if own[w][b] == made_for(b, w): own[w].erase(b)
	load_(own[0], own[1]); return other
static func reset(w: int) -> void: own[w].clear(); load_(own[0], own[1])
## The key a press stands in for: what the game was written around. Nothing it knows: 0, or -1 for a button.
static func key(c: int) -> int: return was_[0].get(c, 0)
static func button(c: int) -> int: return c if c == JOY_BUTTON_START else was_[1].get(c, -1)
static func down(a: String) -> bool:
	var c: int = now[0].get(a, 0)
	return Input.is_mouse_button_pressed(-c) if c < 0 else c != 0 and Input.is_key_pressed(c)
static func free_key(c: int) -> bool: return not was_[0].has(c)
static func held(a: String, pad: int) -> bool:
	var c: int = now[1].get(a, -1)
	if c >= LT: return Input.get_joy_axis(pad, JOY_AXIS_TRIGGER_LEFT if c == LT else JOY_AXIS_TRIGGER_RIGHT) > (.4 if c == LT else .25)
	return c >= 0 and Input.is_joy_button_pressed(pad, c)
static func called(w: int, c: int) -> String:
	if w == 1: return PAD_NAMES.get(c, "Button %d" % c)
	if c < 0: return {MOUSE_BUTTON_LEFT: "Left click", MOUSE_BUTTON_RIGHT: "Right click", MOUSE_BUTTON_XBUTTON1: "Mouse 4", MOUSE_BUTTON_XBUTTON2: "Mouse 5"}.get(-c, "Mouse")
	return {KEY_COMMA: ",", KEY_PERIOD: ".", KEY_EQUAL: "=", KEY_MINUS: "-", KEY_PAGEUP: "Page up", KEY_PAGEDOWN: "Page down", KEY_SEMICOLON: ";", KEY_APOSTROPHE: "'", KEY_SLASH: "/", KEY_BACKSLASH: "\\", KEY_BRACKETLEFT: "[", KEY_BRACKETRIGHT: "]", KEY_QUOTELEFT: "`"}.get(c, OS.get_keycode_string(c))
## What to press for it, on whatever he is holding.
static func say(a: String, pad: bool) -> String:
	var w := int(pad)
	if pad and a == "slam": a = "use"
	if pad and a == "build": a = "swap"
	if pad and a == "crew": a = "light"
	return called(w, now[w][a]) if now[w].has(a) else ""
