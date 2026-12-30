extends RefCounted
## Everything the map maker can put down: [id, name, one line about it].
const TABS := ["Ground", "Everyday", "Monsters", "Vehicles", "Pickups", "Guns", "Basics", "Rooms", "Locks and goals", "Notes and events", "Cages", "Hazards", "Stairs, lifts", "Turrets", "Nature", "Industrial", "Street", "House", "Dread", "Floor marks", "On walls", "Floors", "Walls", "Spawn points", "Ward", "Lobby", "Scenes", "Evidence", "Yard and park", "Favourites", "Surgery and lab", "Smoke and sparks", "Ceilings, barriers", "Signals, forces", "School", "Prison", "Church", "War", "Farm", "Funfair", "Harbour", "Railway, mine", "Diner", "Space", "Castle", "Wild West"]
## The tray shows these, and under the open one only its own tabs.
const GROUPS := [["Build", [0, 7, 21, 22, 12, 32]], ["Monsters", [2, 23, 10]], ["Gear", [4, 5, 13]], ["Mission", [6, 8, 11, 9, 33, 31]], ["Inside", [1, 24, 30, 25, 17, 15]], ["Outside", [28, 14, 3, 16]], ["Worlds", [34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45]], ["Story", [26, 27, 18, 20, 19]], ["Favourites", [29]]]
const VEHICLES := ["policecar", "ambul", "buswreck", "pickup", "burntcar", "guntruck", "copter", "planetail", "rowboat", "bicycle", "bikerack", "shopcart", "handcart", "barrow"]
const NATURE := ["pine", "oak", "birch", "deadtree", "bramble", "reeds", "wildflow", "shrooms", "fallenlog", "stump", "crag", "boulder", "haybale", "woodpile", "campfire", "snowman"]
const LAB := ["crashcart", "vent_", "anaes", "dialysis", "ultra", "carm", "labbench", "centri", "autocl", "sterile", "organbox", "ironlung"]
static func group(i: int) -> int:
	for j in GROUPS.size(): if i in GROUPS[j][1]: return j
	return 0
static func order() -> Array:
	var o := []; for q: Array in GROUPS: o += q[1]
	return o
static func only(ids: Array) -> Array: return ids.map(func(id: String) -> Array: return [id, Stage.info(id)[0], Stage.info(id)[4]])
static func but(sets: Array, ids: Array) -> Array: return shelf(sets).filter(func(q: Array) -> bool: return q[0] not in ids)
const ROOMS_TAB := 7
const FAVES := 29
const PAINTS := [21, 22]
const HAZARDS := [["h_void", "Void", "A hole with no bottom"], ["h_fire", "Undying fire", "Burns forever"], ["h_faux", "Fake fire", "Looks like fire and does nothing. Everybody walks right through it"], ["h_acid", "Acid", "Eats him, and them"], ["h_lava", "Lava", "Worse"], ["h_steam", "Steam jets", "Scalding. Good with a rhythm"], ["h_shock", "Live floor", "Electric. Holds him where he stands"], ["h_gas", "Toxic gas", "Slows him down and wears him out. A fog repeller keeps it off"]]
const STORY := [["person", "Person", "One of the crew. Can talk, follow him, or guard a place"], ["event", "Event", "Drag a box. Things happen, one after another, when he walks in, or on a signal"], ["secret", "Secret wall", "Drag over floor. Looks like solid wall until he uses it or shoots it"], ["fog", "Fog", "Drag a box. Thick, and any colour"]]
## Things that cover tiles, not stand on a spot.
const AREAS := ["zone", "door", "secdoor", "event", "secret", "fog", "roof", "push", "field"]
## Laid down like paint: any shape, tile by tile.
const PAINTED := ["unseen", "ceil"]
const SHELL := [["ceil", "Ceiling height", "One click sets a whole room: how high its ceiling hangs, or no ceiling at all and the sky above it"], ["unseen", "Invisible barrier", "Stops him, monsters or shots, whichever you choose. Unseen, a field of force or glass, and a signal can take it away"]]
const FORCES := [["a_sound", "Sound", "Comes from this spot, every so often or on a signal"], ["push", "Wind", "Drag a box. Pushes whoever stands in it"], ["field", "Hurt or heal", "Drag a box. Unseen, hurts or heals whoever stands in it"]]
static func paint(id: String) -> bool: return hazard(id) or id in PAINTED
## What gives a false wall away.
const HINTS := [["", "nothing"], ["crack", "a crack"], ["drag", "drag marks"], ["hands", "bloody hands"], ["prints", "footprints"], ["bloodw", "blood on it"], ["ventw", "a loose vent"], ["tally", "a tally"]]
## What can be found in a locker, or handed over by an event.
const LOOT := [["", "nothing"], ["ammo", "ammo"], ["med", "a med kit"], ["plate", "armour"], ["nade", "grenades"], ["cash", "cash"], ["hot", "hot rounds"], ["tin", "a red tin"], ["find", "a part"], ["card_red", "the red card"], ["card_blue", "the blue card"], ["card_green", "the green card"], ["card_yellow", "the yellow card"], ["card_white", "the white card"], ["card_orange", "the orange card"], ["card_purple", "the purple card"], ["w_shotgun", "a shotgun"], ["w_carbine", "a carbine"], ["w_thumper", "a grenade launcher"], ["w_plasma", "a plasma gun"], ["w_crematory", "a flamethrower"]]
const SAYS := ["note", "diary", "photo", "vial", "charm", "tags", "drive", "teddy", "ring", "hand", "radiokey", "recorder", "radioset", "phone", "terminal", "neon", "plaque", "poster", "zonesign", "person"]
const SENDERS := ["note", "diary", "photo", "vial", "charm", "tags", "drive", "teddy", "ring", "hand", "radiokey", "recorder", "radioset", "phone", "terminal", "keypad", "lever", "locker_", "sbox", "powerpost", "switch", "zone", "event", "secret", "door", "person", "cell", "cargo", "cryo", "repel", "s_counter", "s_clock_", "s_delay", "s_dice", "s_gate_"]
const HEARERS := ["door", "light", "portal", "secret", "event", "fog"]
static func mouth(id: String) -> bool: return Stage.MOUTHS.has(id)
static func area(id: String) -> bool: return id in AREAS or paint(id) or Coat.is_(id)
static func hazard(id: String) -> bool: return id in Tale.HAZ
static func sends(t: Dictionary) -> bool: return t.k in SENDERS or Pens.has(t.k) or Stage.POSTS.has(t.k) or Stage.stands(t.k) and not t.k in Stage.WAYS and not mouth(t.k)
static func hears(t: Dictionary) -> bool: return t.k in HEARERS or Gadgets.hears(t.k) or hazard(t.k) or mouth(t.k) or Pens.has(t.k) and t.k != "penbroke" or Stage.POSTS.has(t.k) or Horde.KIND.has(t.k) and t.k != "nest"
static func shelf(sets: Array) -> Array:
	var o := []
	for d: Dictionary in sets:
		for id: String in d: o.append([id, d[id][0], d[id][4]])
	return o
## How much room a thing takes up, from its middle. 0: it can lie under or over anything.
static func wide(id: String) -> float:
	if Stage.has(id): return float(Stage.info(id)[1]) if Stage.stands(id) else .35 if id in Stage.JOB or id in Stage.KEEPS or id in Stage.TALE else 0.0
	if Horde.KIND.has(id): return float(Horde.KIND[id].r) * float(Horde.KIND[id].size)
	if id == "person": return .4
	if Gadgets.mine(id): return 0.0
	if PROPS.any(func(q: Array) -> bool: return q[0] == id): return .5 if id != "car" else 1.3
	return {portal = .9, switch = .7, card = .35, find = .4, body = 0.0, light = 0.0, text = 0.0, fire = 0.0, blood = 0.0}.get(id, 0.0 if area(id) else .35)
const GROUND := [[".", "Floor", "Dig out somewhere to walk"], ["#", "Wall", "Solid, with this place's own wall on it"], ["~", "Water", "A basin you can wade through. They can too"], ["R", "Racks", "Tall storage racks"], ["P", "Thin wall", "A showroom partition"], ["F", "Fence", "Wire, posts and a coil on top"], ["C", "Container", "Shipping containers. Three in a row makes a full one"], ["B", "Barricade", "Concrete blocks with wire on top"], [" ", "Nothing", "Fill it back in"], ["T", "Thicket", "Trees and bushes nobody gets through. For the edge of a map outside"], ["H", "Hedge", "Clipped, and as high as he is"], ["K", "Rocks", "A bank of them"], ["I", "Iron railings", "You see through them, you do not get through them"]]
const PROPS := [["barrel", "Barrel", "Blows up, once you let it break"], ["crate", "Crate", "Usually has something in it, once you let it break"], ["coolant", "Coolant tank", "Once you let it break it bursts, and cools whatever stands next to it"], ["car", "Car", "Solid, two tiles long. R turns it"],
	["sofa", "Sofa", ""], ["armchair", "Armchair", ""], ["table", "Table", ""], ["lamp", "Floor lamp", ""], ["plant", "Plant", ""], ["bed", "Bed", ""], ["drawers", "Drawers", ""], ["chair", "Chair", ""], ["telly", "Television", ""], ["cabinet", "Filing cabinet", ""],
	["cone", "Traffic cone", ""], ["pallet", "Pallet", ""], ["lounger", "Sun lounger", ""], ["float", "Pool float", "Belongs on the water"], ["suitcase", "Suitcase", ""], ["trolley", "Luggage trolley", ""], ["feast", "Party table", ""], ["gift", "Present", ""], ["gurney", "Gurney", ""], ["boards", "Boards", ""], ["tower", "Watch tower", ""]]
const MONSTERS := [["nest", "Nest", "Keeps making more until it is destroyed"], ["gnawer", "Gnawer", "Small, fast, never alone"], ["husk", "Husk", "Slow and stubborn"], ["skitter", "Skitter", "Jumps"], ["marrow", "Marrow", "Shoots"], ["spitter", "Spitter", "Spits from far away, bursts when it dies"], ["reaver", "Reaver", "Fast, hits hard"], ["brute", "Brute", "Charges through everything"],
	["clerk", "Clerk", "From the store"], ["stocker", "Stocker", "From the store. Throws boxes"], ["hound", "Hound", "From the yellow rooms"], ["lurk", "Lurk", "Blind. Comes to noise"], ["grin", "Grin", "From the yellow rooms"], ["tangle", "Tangle", "From the car park. Rolls"], ["moth", "Moth", "From the pipes. Comes to the light of your gun"], ["bather", "Bather", "From the pools"], ["porter", "Porter", "From the hotel. Takes your money"], ["guest", "Guest", "From the party"]]
const BOSSES := [["forkman", "Overtime", "Rams. Give it room"], ["drain", "The Drain", "Comes up out of the floor"], ["stoker", "Meltdown", "Beams. It needs pillars to hide behind"], ["voice", "The Understudy", "Copies people"], ["matriarch", "The Matriarch", "Mother of all this. Needs a big room"], ["landlord", "The Landlord", "Changes the wallpaper"]]
const PICKUPS := [["med", "Med kit", ""], ["ammo", "Ammo", "For whatever he is carrying"], ["plate", "Armour", ""], ["nade", "Grenades", ""], ["cash", "Cash", ""], ["hot", "Hot rounds", "Double damage for ten seconds"], ["tin", "Red tin", "Faster for ten seconds"], ["duck", "Golden duck", ""]]
const SPECIAL := [["start", "Start", "Where he walks in. There is only one"], ["exit", "Exit", "The way out. There is only one"], ["zone", "Zone", "Drag a box. Walking in sets off whatever you choose"], ["door", "Door", "Drag across a gap. Opens with a card, a switch or a zone of its colour"], ["card", "Key card", "Opens doors of its colour"], ["switch", "Switch", "Step on it to open doors of its colour"], ["portal", "Portal", "Two of the same colour take you from one to the other"], ["find", "Part", "Collect them all to open the exit"], ["light", "Light", "Any colour, any brightness"], ["text", "Writing", "On the floor or standing up"], ["fire", "Fire", "Burns forever. So does he"], ["blood", "Blood", ""], ["body", "Body", "Somebody who was here before"]]
const FOLK := ["husk", "gnawer", "skitter", "marrow", "spitter", "reaver", "brute", "clerk", "stocker", "hound", "lurk", "grin", "tangle", "moth", "bather", "porter", "guest"]
const HUES := ["fff0d8", "ffd9a0", "ff9a3c", "ff3820", "ff2a90", "a050ff", "3a70ff", "40d8ff", "40ff90", "c8ff40"]
const HUE_NAMES := ["Daylight", "Warm", "Orange", "Red", "Pink", "Violet", "Blue", "Ice", "Green", "Sour"]
## Ready-made rooms. The letters are the ground's own, and these: a thing standing on plain floor.
const KEY := {"n": "nest", "b": "barrel", "c": "crate", "a": "ammo", "m": "med", "l": "light", "h": "husk", "g": "gnawer", "p": "plate", "$": "cash", "k": "coolant"}
const ROOMS := [
	["Small room", ["##########", "#........#", "#.b....c.#", "#........#", "#........#", "#........#", "#.c....b.#", "#........#", "####..####"]],
	["Pillar hall", ["##############", "#............#", "#..##....##..#", "#..##....##..#", "#............#", "......l.......", "..............", "#............#", "#..##....##..#", "#..##....##..#", "#............#", "##############"]],
	["Corridor", ["##########", "..........", "..........", "..........", "##########"]],
	["Corner", ["########", "#.......", "#.......", "#.......", "#...####", "#...#   ", "#...#   ", "#...#   "]],
	["Crossing", ["  #...#  ", "  #...#  ", "###...###", ".........", ".........", ".........", "###...###", "  #...#  ", "  #...#  "]],
	["Ring", ["############", "#..........#", "#..........#", "#..######..#", "#..#    #...", "...#    #...", "...#    #...", "#..#    #..#", "#..######..#", "#..........#", "#..........#", "############"]],
	["Four cells", ["#############", "#..c.#.#.b..#", "#....#.#....#", "#...........#", "#....#.#....#", "######.######", "......l......", "######.######", "#....#.#....#", "#...........#", "#....#.#....#", "#..b.#.#.c..#", "#############"]],
	["Pool hall", ["##############", "#............#", "#.~~~~..~~~~.#", "#.~~~~..~~~~.#", "#.~~~~..~~~~.#", ".....l..l.....", "..............", "#.~~~~..~~~~.#", "#.~~~~..~~~~.#", "#.~~~~..~~~~.#", "#............#", "##############"]],
	["Store aisles", ["############", "#..........#", "#.RRR.RRRR.#", "#..........#", "............", "#.RRRR.RRR.#", "#..........#", "............", "#.RRR.RRRR.#", "#..........#", "############"]],
	["Showrooms", ["PPPPPPPPPPP", "P....P....P", "P....P....P", "P.........P", "PPP..PPP..P", "...........", "PPP..PPP..P", "P....P....P", "P....P....P", "PPPPPPPPPPP"]],
	["Container yard", ["FFFFFFFFFFFFFF", "F............F", "F.CCC...C....F", "F.......C.CCCF", "F..C....C....F", "...C..........", "...C...CCC....", "F............F", "F.CCC......C.F", "F......CCC.C.F", "F..........C.F", "FFFFFFFFFFFFFF"]],
	["Barricades", ["BBBB....BBBB", "............", "............", "....BBBB....", "............", "............", "BBB......BBB"]],
	["Nest chamber", ["############", "#..........#", "#.n......b.#", "#..........#", "#....##....#", "#....##..n.#", "#..........#", "#.b........#", "#..........#", "####....####"]],
	["Supply closet", ["#######", "#a.m.p#", "#.....#", "#$.c.$#", "#.....#", "##...##"]],
	["Round hall", ["     ####     ", "   ##....##   ", "  #........#  ", " #..........# ", " #....##....# ", "#....#  #....#", ".....#  #.....", "..............", " #..........# ", " #..........# ", "  #........#  ", "   ##....##   ", "     ####     "]],
	["Ward", ["############", "#..........#", "#..........#", "#..........#", "#..........#", "#..........#", "#..........#", "#####..#####"], {f = 1, w = 1, out = 0, put = [["hbed", 1.2, 1.2, 0], ["bedhead", 1.2, .55, 0], ["nightst", 2.3, .85, 0], ["hbedx", 4, 1.2, 0], ["bedhead", 4, .55, 0], ["drip", 5, .9, 0], ["hbed", 6.8, 1.2, 0], ["bedhead", 6.8, .55, 0], ["overbed", 7.9, 1.6, 90], ["traction", 9.8, 1.2, 0], ["curtrail", 5.4, 1.4, 0], ["nursest", 2.2, 5.2, 90], ["medcart", 9.9, 5.4, 270], ["wardboard", 9.6, 6.45, 180], ["callbell", 6.6, 6.45, 180], ["linen", 7.8, 5.9, 180], ["walker", 5.5, 4.2, 30], ["sharps", .55, 3.4, 90], ["light", 3, 3.5, 0, {c = "d8ffe8"}], ["light", 8.5, 3.5, 0, {c = "d8ffe8", f = 1}]]}],
	["Operating theatre", ["##########", "#........#", "#........#", "#........#", "#........#", "#........#", "####..####"], {f = 5, w = 6, out = 0, put = [["optable", 4.5, 2.8, 0], ["oplight", 4.5, 2.49, 0], ["anaes", 3, 1.6, 20], ["sterile", 6.2, 2.8, 90], ["crashcart", 7.9, 4.6, 270], ["carm", 2.2, 3.6, 90], ["organbox", 6.6, 4.8, 200], ["vent_", 5.7, 1.2, 0], ["scrubsink", 7.9, 1.3, 270], ["biobins", 1.8, 5, 180], ["monitors", 1.6, 1, 0], ["blood", 4.5, 3.9, 0], ["light", 4.5, 3, 0, {c = "e8fff8"}]]}],
	["Hospital lobby", ["##############", "#............#", "#............#", "#............#", "#............#", "#............#", "#............#", "#............#", "#####....#####"], {f = 6, w = 8, out = 34, put = [["reception", 6.5, 2.2, 0], ["logo", 6.5, .55, 0], ["directory", 3, .55, 0], ["liftdoor", 10.6, .55, 0], ["waitrow", 2, 5.2, 90], ["waitrow", 3.6, 5.2, 270], ["magtable", 2.8, 6.8, 0], ["aquarium", 11.9, 4, 270], ["couch", 10.2, 5.6, 0], ["planter", 1.2, 1.2, 0], ["planter", 11.9, 1.2, 0], ["healer", 6.5, 4.8, 0], ["queue", 4.4, 2.6, 0], ["ropes", 8.7, 3.1, 90], ["cashm", 1, 3.2, 90], ["leaflets", 9.6, 1.6, 0], ["wetsign", 5.2, 6.8, 30], ["handgel", 9.2, 7, 0], ["umbrella", 4, 7.2, 0], ["light", 3, 4, 0, {c = "ffe8c8"}], ["light", 10, 4, 0, {c = "ffe8c8"}]]}],
	["Examination room", ["########", "#......#", "#......#", "#......#", "#......#", "###..###"], {f = 3, w = 3, out = 0, put = [["dentist", 3.4, 2.2, 0], ["eyechart", 5.2, .55, 0], ["anatomy", 1, 1, 30], ["torso", 6, 1.1, 330], ["scales", 1, 3.8, 90], ["labbench", 6.0, 3, 270], ["ultra", 2, 1.3, 20], ["chartw", .55, 2.4, 90], ["light", 3.5, 2.5, 0, {c = "f0ffff", f = 1}]]}],
	["Isolation", ["#########", "#.......#", "#.......#", "#.......#", "#.......#", "#.......#", "####.####"], {f = 18, w = 7, out = 31, put = [["decontent", 2, 2, 0], ["holdchair", 5.8, 1.8, 0], ["ironlung", 6.2, 4.4, 90], ["suits", 2, 5, 180], ["clawwall", 4.4, .55, 0], ["roadflare", 4.2, 4.6, 40], ["light", 4, 3, 0, {c = "ff3820", f = 1}]]}],
	["Quarantined flat", ["##########", "#........#", "#........#", "#........#", "#........#", "#........#", "####..####"], {f = 12, w = 13, out = 27, put = [["supper", 5.6, 2.3, 0], ["kidsden", 2, 4.4, 90], ["childart", .55, 2.6, 90], ["offhook", 2.4, .55, 0], ["calendar", 3.4, .55, 0], ["bookfall", 7.4, 4.8, 0], ["openbag", 5.5, 5, 20], ["tape", 4.5, 5.9, 0], ["light", 5.5, 2.5, 0, {c = "ff9a3c", f = 1}]]}],
	["Street corner", ["..............", "..............", "..............", "..............", "..............", "..............", "..............", ".............."], {f = 35, spots = {r = 34, g = 25}, paint = ["pppppprrrrrrrr", "ggggpprrrrrrrr", "ggggpprrrrrrrr", "pppppprrrrrrrr", "rrrrrrrrrrrrrr", "rrrrrrrrrrrrrr", "rrrrrrrrrrrrrr", "rrrrrrrrrrrrrr"], put = [["oldlamp", 5, 3, 0], ["bench", 2, 3, 0], ["oak", 1.5, 1.2, 0], ["wildflow", 3, 1.6, 0], ["policecar", 8.6, 2, 160], ["burntcar", 10.5, 5.6, 70], ["trashcans", 4.6, .6, 270], ["manhole", 6, 5.6, 0], ["markers", 7.6, 4.4, 0]]}],
	["Clearing", ["TTTTTTTTTTTT", "TTT......TTT", "TT........TT", "T..........T", "T..........T", "TT........TT", "TTT......TTT", "TTTTT..TTTTT"], {f = 32, spots = {g = 25, d = 27}, paint = ["ffffffffffff", "fffffggfffff", "ffffggggffff", "fffggddggfff", "fffggddggfff", "ffffgddgffff", "ffffgddgffff", "fffffddfffff"], put = [["stones", 5.5, 3.3, 0], ["birch", 2.6, 2.2, 0], ["pine", 8.7, 2, 0], ["fallenlog", 2.6, 4.6, 40], ["shrooms", 8.6, 4.4, 0], ["crag", 9, 5.1, 0], ["bramble", 2.6, 5.6, 0]]}],
	["Small park", ["HHHHHHHHHHHH", "H..........H", "H..........H", "H..........H", "H..........H", "H..........H", "H..........H", "HHHHH..HHHHH"], {f = 25, spots = {d = 29}, paint = ["gggggggggggg", "gggggggggggg", "gddddddddddg", "gdggggggggdg", "gdggggggggdg", "gddddddddddg", "gggggddggggg", "gggggddggggg"], put = [["swings", 3.4, 3.6, 0], ["slide", 6.4, 3.4, 0], ["roundabout", 8.6, 3.7, 0], ["oak", 1.6, 1.3, 0], ["picnic", 9.4, 1.4, 0], ["oldlamp", 4.3, 6.1, 0], ["bench", 2.4, 6.3, 180], ["wildflow", 6, 1.2, 0]]}]]
static func tab(i: int) -> Array:
	match i:
		0: return GROUND
		1: return PROPS
		2: return MONSTERS + BOSSES
		3: return only(VEHICLES)
		4: return PICKUPS + Arms.TURRETS.map(func(w: Dictionary) -> Array: return ["t_" + w.id, w.name, w.blurb])
		5: return Arms.LIST.map(func(w: Dictionary) -> Array: return ["w_" + w.id, w.name, w.blurb])
		6: return SPECIAL
		8: return [["secdoor", "Security door", "Drag across a gap. He has to stand in the scan rings to open it, and they come while he does"]] + shelf([Stage.JOB, Stage.PASS])
		9: return STORY + shelf([Stage.TALE, Stage.KEEPS])
		10: return shelf([Stage.PENS])
		11: return HAZARDS
		12: return shelf([Stage.WAYS])
		13: return shelf([Stage.POSTS])
		14: return only(NATURE)
		15: return shelf([Stage.PLANT, Stage.DEEP])
		16: return but([Stage.STREET], VEHICLES + NATURE)
		17: return shelf([Stage.HOUSE])
		18: return shelf([Stage.DREAD])
		19: return shelf([Stage.FLOORS])
		20: return shelf([Stage.WALLS, Stage.FITS])
		21: return Coat.list(false)
		22: return Coat.list(true)
		23: return shelf([Stage.MOUTHS])
		24: return but([Stage.WARD], LAB)
		25: return shelf([Stage.LOBBY])
		26: return shelf([Stage.SCENE])
		27: return shelf([Stage.TRACE])
		28: return [["roof", "Roof", "Drag a box over a building that stands outside. It gets a ceiling and a roof, and opens up as he walks in"]] + but([Stage.WILD], VEHICLES + NATURE)
		30: return shelf([Stage.CLINIC]) + only(LAB)
		31: return Gadgets.AIR.keys().map(func(q: String) -> Array: return [q] + Gadgets.AIR[q])
		32: return SHELL
		34: return shelf([Stage.SCHOOL])
		35: return shelf([Stage.JAIL])
		36: return shelf([Stage.FAITH])
		37: return shelf([Stage.WAR])
		38: return shelf([Stage.FARM])
		39: return shelf([Stage.FAIR])
		40: return shelf([Stage.SEA])
		41: return shelf([Stage.RAIL])
		42: return shelf([Stage.DINER])
		43: return shelf([Stage.ORBIT])
		44: return shelf([Stage.CASTLE])
		45: return shelf([Stage.WEST])
		33: return Gadgets.LOGIC.keys().map(func(q: String) -> Array: return [q] + Gadgets.LOGIC[q]) + FORCES
	return []
static func find(id: String) -> Array:
	if known_.is_empty():
		for i in TABS.size():
			for q: Array in tab(i): known_[q[0]] = q
	return known_.get(id, [id, id, ""])
static var known_ := {}
static func home(id: String) -> int:
	for i in TABS.size(): if tab(i).any(func(q: Array) -> bool: return q[0] == id): return i
	return -1
## Other words somebody might look for them by.
const ALSO := {1: "furniture household", 3: "car truck bus boat plane helicopter wheels", 7: "prefab template ready made", 8: "objective key puzzle quest", 9: "trigger script dialogue npc talk letter", 10: "zoo captive specimen", 11: "trap damage danger", 12: "elevator floor level", 14: "tree plant bush rock forest", 15: "factory machine warehouse power", 16: "city road traffic town", 17: "home kitchen bedroom living room bathroom", 18: "horror gore flesh ritual cult", 19: "decal paint sign", 20: "decal sign picture poster", 23: "spawner enemy", 24: "hospital medical bed", 25: "hotel reception waiting", 26: "body corpse dead", 27: "clue detective murder", 28: "garden playground forest graveyard", 30: "hospital medical doctor science", 31: "particle emitter effect fog fire weather steam", 32: "roof height sky open invisible wall block clip collision", 33: "logic trigger timer counter random relay audio noise fan trap", 34: "classroom pupil teacher children gym", 35: "jail cell guard police", 36: "chapel cathedral religion cult priest temple", 37: "army military battlefield soldier trench", 38: "barn field animal countryside", 39: "carnival circus amusement park clown", 40: "ship boat dock port pirate ocean beach fishing", 41: "train station subway metro tunnel cave", 42: "restaurant kitchen food cafe bar", 43: "spaceship station science fiction alien astronaut", 44: "medieval knight dungeon fantasy king", 45: "cowboy saloon desert frontier"}
## Every piece whose name or description has these words in it, the names first.
static func search(s: String) -> Array:
	var a := []; var b := []; s = s.to_lower().strip_edges(); find("")
	for id: String in known_:
		var q: Array = known_[id]
		if String(q[1]).to_lower().contains(s): a.append(q)
		elif String(q[2]).to_lower().contains(s) or (TABS[maxi(0, home(id))] + " " + GROUPS[group(maxi(0, home(id)))][0] + " " + ALSO.get(maxi(0, home(id)), "")).to_lower().contains(s): b.append(q)
	return a + b
## A new thing, as it comes out of the tray.
## Scenery that shots and blasts could take apart.
static func breaks(id: String) -> bool:
	if id == "car" or Stage.TALE.has(id): return false
	return PROPS.any(func(q: Array) -> bool: return q[0] == id) or Stage.stands(id) and int(Stage.info(id)[2]) > 0 and int(Stage.info(id)[2]) < 2000
static func make(id: String, p: Vector2) -> Dictionary:
	var t := {k = id, p = [snappedf(p.x, .01), snappedf(p.y, .01)], r = 0}
	if breaks(id) and not Pens.has(id) and not Stage.POSTS.has(id): t.hard = true # holds until its maker says it can break. Cages and guns are there to be broken
	match id:
		"zone": t.merge({q = [0, 0, 1, 1], say = "", lock = false, waves = 1, mobs = [["gnawer", 6]], opens = ""})
		"door": t.merge({q = [0, 0, 1, 1], c = "red"})
		"card", "switch": t.c = "red"
		"portal": t.c = "blue"
		"light": t.merge({c = "ffd9a0", e = 3.0, s = 9.0, f = 0, y = 2.7})
		"text": t.merge({say = "Do not go in", c = "red", s = 1.0, up = false})
		"fire", "blood": t.s = 1.0
		"body": t.w = "husk"
		"secdoor": t.merge({k = "door", q = [0, 0, 1, 1], c = "red", style = 3, how = "scan", scans = 3, card = false, mobs = [["gnawer", 5], ["husk", 2]]}, true)
		"event": t.merge({q = [0, 0, 1, 1], when = "enter", acts = [{a = "say", v = "Something is wrong here", n = 1}], again = false, secs = 30})
		"secret": t.merge({q = [0, 0, 1, 1], hint = "crack", how = 0, quiet = false})
		"roof": t.merge({q = [0, 0, 1, 1], up = 1, style = 0})
		"fog": t.merge({q = [0, 0, 1, 1], s = 2, c = "white", off = false})
		"ceil": t.merge({q = [0, 0, 1, 1], mask = "", y = 5.0, open = false})
		"unseen": t.merge({q = [0, 0, 1, 1], mask = "", him = true, them = true, shots = false, look = 0, c = "blue", y = 2.5, off = false})
		"push": t.merge({q = [0, 0, 1, 1], s = 4.0, him = true, them = true, off = false})
		"field": t.merge({q = [0, 0, 1, 1], n = -10.0, him = true, them = false, off = false})
		"a_sound": t.merge({w = "it_creak", every = 12, loud = 0.0, off = false})
		"s_counter": t.merge({n = 3, again = false, tell = true})
		"s_clock_": t.merge({every = 5.0, off = false})
		"s_delay": t.secs = 3.0
		"s_dice": t.merge({b = 0, c = 0})
		"s_gate_": t.merge({key = 0, off = true})
		"person": t.merge({w = "guard", role = 0, say = "You made it|Keep your voice down", must = 0})
		"keypad": t.merge({code = "1234", wrong = 0})
		"terminal": t.merge({name = "", cmd = "", say = "Shift log|Nobody has come back up since Tuesday"})
		"note", "diary": t.say = "They told us it was a drill"
		"recorder", "radioset", "phone": t.say = "Is anybody there?|Do not use the lift"
		"neon", "plaque", "poster", "zonesign": t.say = {neon = "OPEN", plaque = "In memory", poster = "OBEY", zonesign = "ZONE 7"}[id]
		"locker_", "sbox": t.w = "ammo"
		"reader", "kiosk": t.c = "red"
	if Gadgets.is_air(id): t.merge({s = 1.0, e = 2, y = {a_steamjet = 1.0, a_sparks = 2.0, a_dustfall = 2.6, a_drip = 2.5, a_bleed = 2.5, a_confetti = 2.8}.get(id, 0.0), beat = 0, off = false})
	if id == "a_smoke": t.c = "grey"
	if id == "a_mist": t.c = "white"
	if id == "a_steamjet": t.tilt = 1.0
	if mouth(id): t.merge({no = 0, w = "", every = 0, least = 6, sly = false, off = false})
	if hazard(id): t.merge({q = [0, 0, 1, 1], mask = "", dmg = Tale.USUAL[id], beat = 0, off = false})
	if Pens.has(id) and id != "penbroke": t.merge({w = Pens.HOLD[id][3], out = 0})
	if Stage.POSTS.has(id): t.merge({side = 0, s = Tale.ROUND[id][0], arc = 360, hit = 1.0, off = false, then = 0})
	if Horde.KIND.has(id) and id != "nest" and not Made.BOSSES.has(id): t.merge({n = 1, wake = 0, s = 10.0})
	return t
static func stamp(i: int) -> Dictionary:
	var rows: Array = ROOMS[i][1]; var w := 0; for s: String in rows: w = maxi(w, s.length())
	var o := {name = ROOMS[i][0], w = w, h = rows.size(), rows = [], things = []}
	for y in rows.size():
		var s := ""
		for x in w:
			var c: String = String(rows[y]).rpad(w)[x]
			if KEY.has(c): var t := make(KEY[c], Vector2(x + .5, y + .5) * 2); o.things.append(t); c = "."
			s += c
		o.rows.append(s)
	if ROOMS[i].size() < 3: return o
	var d: Dictionary = ROOMS[i][2]; o.fl = []; o.wl = []
	for y in rows.size():
		var f := ""; var q := ""
		for x in w:
			var c: String = o.rows[y][x]; var n: int = d.get("spots", {}).get(d.paint[y][x], d.f) if d.has("paint") else d.f
			f += " " if c == "#" else char(64 + n)
			for k in 4:
				var u: Vector2i = Vector2i(x, y) + Coat.WAYS[k]; var inn: bool = u.x >= 0 and u.y >= 0 and u.x < w and u.y < rows.size() and o.rows[u.y][u.x] in [".", "~"]
				var z: int = 0 if c != "#" else d.get("w", 0) if inn else d.get("out", 0)
				q += char(64 + z) if z else " "
		o.fl.append(f); o.wl.append(q)
	for a: Array in d.put:
		var t := make(a[0], Vector2(a[1] + .5, a[2] + .5) * 2); t.r = a[3]
		if a.size() > 4: t.merge(a[4], true)
		o.things.append(t)
	return o
## A quarter turn, or a mirror image.
static func turned(s: Dictionary) -> Dictionary:
	var o := s.duplicate(true); o.w = s.h; o.h = s.w; o.rows = []
	for y in s.w:
		var r := ""; for x in s.h: r += s.rows[s.h - 1 - x][y]
		o.rows.append(r)
	for key: String in ["fl", "wl"]:
		if not s.has(key): continue
		o[key] = []
		for y in s.w:
			var r := ""
			for x in s.h:
				var c: String = s[key][s.h - 1 - x]
				if key == "fl": r += c[y]
				else: for d in 4: r += c[y * 4 + (d + 1) % 4]
			o[key].append(r)
	for t: Dictionary in o.things:
		t.p = [s.h * 2 - t.p[1], t.p[0]]; t.r = fposmod(t.get("r", 0) - 90, 360)
		if t.get("mask", "") != "":
			var w := int(t.q[2]); var h := int(t.q[3]); var k := ""
			for y in w: for x in h: k += t.mask[(h - 1 - x) * w + y]
			t.mask = k
		if t.has("q"): t.q = [s.h - t.q[1] - t.q[3], t.q[0], t.q[3], t.q[2]]
	return o
static func flipped(s: Dictionary) -> Dictionary:
	var o := s.duplicate(true); o.rows = s.rows.map(func(r: String) -> String: return r.reverse())
	if s.has("fl"): o.fl = s.fl.map(func(r: String) -> String: return r.reverse())
	if s.has("wl"):
		o.wl = []
		for r: String in s.wl:
			var q := ""
			for x in range(int(s.w) - 1, -1, -1): q += r[x * 4] + r[x * 4 + 3] + r[x * 4 + 2] + r[x * 4 + 1]
			o.wl.append(q)
	for t: Dictionary in o.things:
		t.p = [s.w * 2 - t.p[0], t.p[1]]; t.r = fposmod(-t.get("r", 0), 360)
		if t.get("mask", "") != "":
			var w := int(t.q[2]); var k := ""
			for y in int(t.q[3]): k += String(t.mask).substr(y * w, w).reverse()
			t.mask = k
		if t.has("q"): t.q = [s.w - t.q[0] - t.q[2], t.q[1], t.q[2], t.q[3]]
	return o
