class_name Stage
## The scenery store for handmade maps. Every piece is built once, the first time somebody asks for it, and kept.
## Fronts face +z. Pieces for a wall have their back at z = 0; marks for the floor lie flat.
## id: [name, how wide it is to walk into (0 = you walk over it), how much it takes to break, kind (s stands, w hangs on a wall, f lies on the floor), what it is]
const CLINIC := {
	optable = ["Operating table", .75, 160, "s", "Stirrups, straps and a drain"], oplight = ["Surgical light", .4, 60, "s", "Lit"], drip = ["Drip stand", .25, 25, "s", "Two bags, one of them clear"], pulse = ["Heart monitor", .35, 40, "s", "Still beeping for somebody"],
	scanner = ["Scanner", 1.3, 400, "s", "You lie down and it swallows you"], specimen = ["Specimen tank", .6, 90, "s", "It moves when you are not looking"], pod = ["Cold sleep pod", .8, 200, "s", "Frost on the inside of the glass"], bloodfridge = ["Blood fridge", .5, 90, "s", "Fully stocked"],
	scrubsink = ["Scrub sink", .65, 110, "s", "Two basins, knee pedals"], scope = ["Microscope bench", .7, 80, "s", ""], morgue = ["Morgue slab", .75, 160, "s", "Occupied"], wheelchair = ["Wheelchair", .45, 50, "s", ""], curtain = ["Privacy screen", .8, 30, "s", "Three panels on wheels"],
	instruments = ["Instrument trolley", .4, 40, "s", "None of it is clean"], incubator = ["Incubator", .55, 60, "s", "Lit, and empty"], drawersm = ["Morgue drawers", .9, 260, "s", "Six of them. One is open"], xray = ["X-ray viewer", 0, 0, "w", "A chest, with something extra in it"], pills = ["Medicine cabinet", 0, 0, "w", "Hangs on a wall"]}
const PLANT := {
	server = ["Server rack", .5, 120, "s", "Blinking"], console = ["Control desk", .9, 180, "s", "Screens, dials and one big red button"], genset = ["Diesel generator", 1.0, 300, "s", "Shakes while it runs"], boiler = ["Boiler", .8, 300, "s", "The door glows"], press = ["Hydraulic press", .75, 400, "s", "Goes up and down"],
	conveyor = ["Conveyor", .9, 200, "s", "Put a few in a row"], robotarm = ["Robot arm", .6, 220, "s", "Still doing its job"], workbench = ["Workbench", .85, 120, "s", "A vice and a wall of tools"], lathe = ["Lathe", .9, 300, "s", ""], bigfan = ["Extractor fan", .7, 120, "s", "Turns"], transformer = ["Transformer", .85, 260, "s", "Humming fins and porcelain"],
	bottles = ["Gas bottles", .5, 60, "s", "Chained up, thankfully"], spool = ["Cable drum", .65, 140, "s", ""], pump = ["Water pump", .7, 200, "s", "Two flanges and a flywheel"], drillp = ["Pillar drill", .45, 160, "s", ""], forklift = ["Forklift", 1.0, 400, "s", "The keys are gone"], welder = ["Welding set", .45, 70, "s", ""], tanker = ["Chemical vat", .85, 260, "s", "Bubbling"], fusebox = ["Fuse box", 0, 0, "w", "Open, half the fuses missing"]}
const STREET := {
	dumpster = ["Dumpster", .95, 260, "s", "One lid open"], hydrant = ["Hydrant", .3, 120, "s", ""], phonebox = ["Phone box", .55, 120, "s", "Lit. It might ring"], streetlight = ["Street light", .25, 200, "s", "Lit"], trafficlight = ["Traffic light", .25, 160, "s", "Changes for nobody"], bench = ["Park bench", .8, 60, "s", ""], busstop = ["Bus stop", 1.0, 120, "s", "No service"],
	tent = ["Tent", 1.0, 60, "s", "Somebody left in a hurry"], campfire = ["Campfire", .5, 80, "s", "Lit, with a pot over it"], sandbags = ["Sandbags", .95, 260, "s", ""], grave = ["Gravestone", .4, 160, "s", ""], tomb = ["Stone cross", .4, 200, "s", "Ivy on it"], deadtree = ["Dead tree", .4, 300, "s", ""], boulder = ["Boulder", .8, 900, "s", ""], bicycle = ["Bicycle", .5, 40, "s", ""],
	shopcart = ["Shopping cart", .45, 50, "s", ""], roadblock = ["Road barrier", .8, 80, "s", "Two lamps, flashing"], loo = ["Portable toilet", .6, 80, "s", "Engaged"], dish = ["Satellite dish", .75, 160, "s", "Listening. Turns slowly"], flagpole = ["Flagpole", .25, 160, "s", "The flag is torn"], fountain = ["Fountain", 1.2, 500, "s", "Running"], well = ["Well", .85, 400, "s", "Do not lean over"], stump = ["Chopping block", .4, 120, "s", "The axe is still in it"], mast = ["Radio mast", .7, 260, "s", "Red light on top"],
	guntruck = ["Gun truck", 1.4, 600, "s", "The one from the way out"], copter = ["Helicopter", 1.5, 900, "s", "The one from the way out"], mailbox = ["Letter box", .3, 100, "s", ""], scarecrow = ["Scarecrow", .3, 40, "s", "Facing the wrong way"]}
const HOUSE := {
	bunk = ["Bunk bed", .9, 100, "s", "Unmade"], locker = ["Lockers", .6, 120, "s", "Three, one hanging open"], desk = ["Office desk", .8, 80, "s", "With a computer that is still on"], books = ["Bookcase", .7, 80, "s", "Full"], piano = ["Piano", .8, 160, "s", "Two keys missing"], fridge = ["Fridge", .5, 100, "s", "Do not open it"], stove = ["Stove", .5, 120, "s", "One ring still hot"],
	toilet = ["Toilet", .35, 60, "s", ""], bath = ["Bathtub", .8, 160, "s", "Full. Not of water"], hearth = ["Fireplace", .9, 300, "s", "Lit"], tallclock = ["Grandfather clock", .4, 70, "s", "Ticking"], pooltable = ["Pool table", 1.1, 160, "s", "A game left half played"], jukebox = ["Jukebox", .5, 90, "s", "Lit, bubbling"], arcade = ["Arcade cabinet", .45, 90, "s", "Insert coin"],
	blackboard = ["Blackboard", .8, 50, "s", "Somebody was counting down"], schooldesk = ["School desk", .45, 40, "s", ""], pew = ["Church pew", .95, 90, "s", ""], safe = ["Safe", .5, 900, "s", "Open, and empty"], cradle = ["Cradle", .4, 40, "s", "Rocking"], rocker = ["Rocking chair", .45, 40, "s", "Rocking, with nobody in it"], vending = ["Vending machine", .55, 120, "s", "Lit"], cooler = ["Water cooler", .3, 40, "s", ""],
	bar = ["Bar", .95, 140, "s", "Taps and bottles"], stool = ["Bar stool", .25, 30, "s", ""], gramophone = ["Gramophone", .35, 40, "s", "Turning"], wardrobe = ["Wardrobe", .7, 90, "s", "Not quite shut"], vanity = ["Dressing mirror", .5, 50, "s", "Cracked"], pulpit = ["Lectern", .4, 60, "s", "The book is open"], washer = ["Washing machine", .45, 100, "s", "Still going round"], christmas = ["Christmas tree", .55, 50, "s", "Lit"]}
const DREAD := {
	altar = ["Altar", .9, 300, "s", "Used"], ribs = ["Rib arch", .9, 260, "s", "Walk round it, not through"], cocoon = ["Cocoon", .5, 50, "s", "Something in it is breathing"], eggs = ["Egg cluster", .6, 50, "s", "Warm"], skulls = ["Skull heap", .55, 90, "s", ""], stakes = ["Stakes", .75, 120, "s", "With one hand left on them"], cage = ["Cage", .6, 160, "s", "The door is bent outwards"], candles = ["Candles", .35, 20, "s", "Lit"],
	bodybag = ["Body bag", .7, 60, "s", "Zipped, mostly"], coffin = ["Coffin", .8, 90, "s", "Scratched, on the inside"], echair = ["Electric chair", .5, 140, "s", "Wired up"], hooks = ["Meat rail", .8, 140, "s", "Swinging"], tentacles = ["Tentacles", .6, 120, "s", "They move"], watcher = ["Watching eye", .5, 90, "s", "It follows you"], heart = ["Heart", .6, 160, "s", "Beating"], totem = ["Bone totem", .4, 120, "s", ""], gallows = ["Gallows", .7, 200, "s", "The rope sways"],
	mouth = ["Floor mouth", .7, 200, "s", "Opens and shuts"], chains = ["Hanging chains", .3, 90, "s", "On a frame, swinging"], guillotine = ["Guillotine", .5, 200, "s", "The blade is up"], roots = ["Vein roots", .7, 120, "s", "Pulsing"], idol = ["Idol", .5, 260, "s", "The eyes are lit"], pyre = ["Pyre", .8, 90, "s", "Burning"], web = ["Web", .5, 20, "s", "Too big for a spider"], dollc = ["Doll on a chair", .4, 30, "s", "Turns its head to you"]}
const FLOORS := {
	arrow = ["Arrow", 0, 0, "f", "Painted on the floor"], hazardf = ["Hazard strip", 0, 0, "f", ""], zebra = ["Crossing", 0, 0, "f", ""], bay = ["Parking bay", 0, 0, "f", ""], helipad = ["Landing pad", 0, 0, "f", ""], radio = ["Radiation sign", 0, 0, "f", ""], biohaz = ["Biohazard sign", 0, 0, "f", ""], chalk = ["Chalk outline", 0, 0, "f", "One arm is too long"], hands = ["Bloody hands", 0, 0, "f", ""], drag = ["Drag marks", 0, 0, "f", "Somebody was pulled along here"], prints = ["Footprints", 0, 0, "f", "Bare feet, in blood"], tally = ["Scratched tally", 0, 0, "f", ""],
	circle = ["Ritual circle", 0, 0, "f", "Glows a little"], spiral = ["Spiral", 0, 0, "f", "Do not follow it"], crack = ["Crack", 0, 0, "f", ""], puddle = ["Puddle", 0, 0, "f", ""], oil = ["Oil", 0, 0, "f", ""], drainf = ["Drain grate", 0, 0, "f", "It gurgles"], rug = ["Rug", 0, 0, "f", ""], papers = ["Loose papers", 0, 0, "f", ""], glassf = ["Broken glass", 0, 0, "f", ""], rubble = ["Rubble", 0, 0, "f", ""], casings = ["Spent casings", 0, 0, "f", "It did not help"], bones = ["Scattered bones", 0, 0, "f", ""], hatchf = ["Floor hatch", 0, 0, "f", "Bolted from this side"], cables = ["Loose cables", 0, 0, "f", ""], leaves = ["Dead leaves", 0, 0, "f", ""]}
const WALLS := {
	exitsign = ["Exit sign", 0, 0, "w", "Lit"], beacon = ["Alarm beacon", 0, 0, "w", "Red, turning"], cctv = ["Camera", 0, 0, "w", "It watches you"], wclock = ["Wall clock", 0, 0, "w", "Runs backwards"], painting = ["Painting", 0, 0, "w", "A landscape, more or less"], portrait = ["Portrait", 0, 0, "w", "The eyes were cut out"], sconce = ["Wall lamp", 0, 0, "w", "Lit"], torchw = ["Torch", 0, 0, "w", "Burning"], speaker = ["Loudspeaker", 0, 0, "w", ""], ventw = ["Vent", 0, 0, "w", "The grille is loose"],
	extinguisher = ["Extinguisher", 0, 0, "w", ""], notices = ["Notice board", 0, 0, "w", "Everybody is missing"], windowb = ["Boarded window", 0, 0, "w", "Light behind it"], trophy = ["Trophy", 0, 0, "w", "Not a deer"], wmirror = ["Mirror", 0, 0, "w", "Cracked"], pipesw = ["Pipes", 0, 0, "w", "One is leaking"], wmap = ["Wall map", 0, 0, "w", "Pins and string"], wtelly = ["Wall screen", 0, 0, "w", "Static"], growth = ["Growth", 0, 0, "w", "Through the plaster"], bloodw = ["Bloody wall", 0, 0, "w", "Handprints, going up"], shelfw = ["Shelf of jars", 0, 0, "w", "Look closer"], cross = ["Crucifix", 0, 0, "w", "Upside down"],
	neon = ["Neon sign", 0, 0, "w", "Your own words, lit"], plaque = ["Steel sign", 0, 0, "w", "Your own words, stamped"], poster = ["Poster", 0, 0, "w", "Your own words, on paper"]}
const TALE := {
	note = ["Note", 0, 0, "s", "Press F to read it. Write what you like on it"], terminal = ["Terminal", .4, 900, "s", "A screen to read"], radioset = ["Radio", .35, 900, "s", "Plays a message"], phone = ["Telephone", .3, 900, "s", "Rings until it is answered"], recorder = ["Tape recorder", 0, 0, "s", "One more recording"],
	lever = ["Lever", .35, 900, "s", "Pull it to send a signal"], keypad = ["Keypad", .3, 900, "s", "Opens with a number you hide somewhere"], save = ["Save point", 0, 0, "s", "He gets up here instead of dying"]}
const DEEP := {
	deadgate = ["Dead security door", 1.0, 900, "s", "Jammed for good. For one that opens, see Mission"], coldbank = ["Cold storage bank", .9, 300, "s", "Bodies in drawers of glass. Numbered"], reactor = ["Reactor", 1.4, 2000, "s", "Turning, and hot"], turbine = ["Turbine", 1.3, 900, "s", "Turns"], coolunit = ["Cooling unit", .8, 300, "s", "Two fans"], column = ["Support column", .6, 2000, "s", "Holds the rock up"],
	piperun = ["Pipe run", .9, 400, "s", "Three pipes and a valve"], railing = ["Railing", .9, 200, "s", ""], arch = ["Scanner arch", .95, 260, "s", "Walk round it"], dropcage = ["Drop cage", 1.2, 900, "s", "How they sent you down here"], drillrig = ["Core drill", 1.0, 700, "s", "Turning"], minecart = ["Ore cart", .7, 260, "s", "Full"], worklight = ["Work lights", .4, 50, "s", "Lit, on a tripod"],
	sensor = ["Motion sensor", .3, 40, "s", "Blinks"], sentry = ["Dead sentry", .5, 160, "s", "Out of bullets"], fogger = ["Fog pump", .6, 200, "s", "Where the fog comes from"], beaconp = ["Warning post", .3, 80, "s", "Amber, turning"], tanks = ["Pressure tanks", .8, 260, "s", ""], stackb = ["Stacked cases", .8, 160, "s", "Strapped down"], relay = ["Relay cabinet", .6, 200, "s", "Hums"],
	hivep = ["Sleeper growth", .7, 160, "s", "They come out of these"], podw = ["Wall pod", 0, 0, "w", "Something slept here"], ducts = ["Cable tray", 0, 0, "w", ""], zonesign = ["Zone sign", 0, 0, "w", "Your own number, lit from above"], glowstick = ["Glow sticks", 0, 0, "f", "Lit. Somebody was here"], floorline = ["Guide line", 0, 0, "f", "Follow it out"], gratef = ["Steel grating", 0, 0, "f", "Dark underneath"]}
## These do something. See Tale.
const JOB := {
	powerpost = ["Power station", .6, 2000, "s", "Dead until somebody brings it a power cell"], locker_ = ["Supply locker", .5, 2000, "s", "Search it with F"], sbox = ["Supply box", .4, 2000, "s", "Search it with F"], wash = ["Wash station", .5, 2000, "s", "Cleans the fog out of him"],
	cell = ["Power cell", 0, 0, "s", "Heavy. Carry it to a power station"], cargo = ["Cargo case", 0, 0, "s", "Heavy. What they sent him for"], cryo = ["Cryo case", 0, 0, "s", "Heavy, and somebody is in it"], repel = ["Fog repeller", 0, 0, "s", "Heavy. The fog keeps away from it"]}
const WAYS := {
	stairup = ["Stairs up", 0, 0, "s", "Two flights and a landing, 2 by 3 tiles. He walks up them"], stairdown = ["Stairs down", 0, 0, "s", "Two flights and a landing, 2 by 3 tiles. He walks down them"], liftcab = ["Lift", 1.0, 0, "s", "Any floor. He picks one"], ladderup = ["Ladder up", .3, 0, "s", "To the floor above"], ladderdown = ["Ladder down", .5, 0, "s", "A hatch, and a ladder under it"], shaft = ["Hole in the floor", 0, 0, "f", "Step in and he drops to the floor below"]}
const POSTS := {
	tgun = ["Gun turret", .5, 260, "s", "Quick bullets"], tflame = ["Flame turret", .5, 300, "s", "Close, and nasty"], tlaser = ["Laser turret", .5, 220, "s", "Slow, far and exact"], trocket = ["Rocket turret", .55, 320, "s", "Slow. Move when it fires"], tshock = ["Shock pylon", .5, 280, "s", "Hits everything near it"]}
const KEEPS := {photo = ["Photograph", 0, 0, "s", ""], vial = ["Vial", 0, 0, "s", ""], charm = ["Carved charm", 0, 0, "s", ""], tags = ["Dog tags", 0, 0, "s", ""], drive = ["Hard drive", 0, 0, "s", ""], teddy = ["Teddy bear", 0, 0, "s", ""], ring = ["Ring", 0, 0, "s", ""], hand = ["A hand", 0, 0, "s", ""], diary = ["Diary", 0, 0, "s", ""], radiokey = ["Transmitter", 0, 0, "s", ""]}
## Monsters behind bars. Each holds one of the game's own, alive: see Pens.
const PENS := {
	pencage = ["Monster cage", 1.0, 420, "s", "It paces until you come close"], pentank = ["Monster tank", .95, 260, "s", "It floats, and it looks at you"], penwide = ["Wide tank", 1.3, 340, "s", "Swims up and down behind the glass"], pencell = ["Glass cell", 1.25, 380, "s", "White, bright, and scratched from the inside"], pencrate = ["Transport crate", .85, 300, "s", "Live cargo"], penhang = ["Hanging cage", .5, 160, "s", "Swinging"],
	penpost = ["Chained monster", .8, 200, "s", "As far as the chains go"], pentable = ["Strapped down", 1.0, 220, "s", "On its back on a steel table. It twitches"], penjar = ["Specimen jar", .4, 60, "s", "A small one"], pencryo = ["Frozen monster", .85, 300, "s", "Mid leap. Not dead"], pencart = ["Caged trolley", .55, 90, "s", "On its way somewhere"], penbroke = ["Broken tank", .95, 500, "s", "Whatever it was, it is not in there now"]}
const PASS := {reader = ["Card reader", 0, 0, "w", "Goes beside a card door"], kiosk = ["Card post", .25, 200, "s", "A reader on a stand"], cardrack = ["Card board", 0, 0, "w", "Three are missing"]}
## Where they come in, if the map says so. See Tale.
const MOUTHS := {
	sp_mark = ["Spawn point", 0, 0, "f", "Nothing to see in the game. They climb out of the ground right here"], sp_vent = ["Torn vent", 0, 0, "w", "They crawl out of the wall"], sp_shaft = ["Ceiling shaft", 0, 0, "f", "They drop out of the ceiling"], sp_hatch = ["Open hatch", 0, 0, "f", "They climb out of the floor"], sp_burrow = ["Burrow", 0, 0, "f", "They dig their way up. For outside, or for flesh"], sp_door = ["Forced doors", 0, 0, "w", "They walk out of the dark behind it"]}
const WARD := {
	hbed = ["Hospital bed", .95, 120, "s", "Made, with a drip hung ready"], hbedx = ["Ruined bed", .95, 120, "s", "The straps were cut from the inside"], bedhead = ["Bed wall unit", 0, 0, "w", "Oxygen, sockets, a light and a cord to pull"], overbed = ["Over-bed table", .45, 40, "s", "Lunch, untouched"], nightst = ["Bedside cabinet", .35, 50, "s", "Flowers, long dead. A photograph"], cot = ["Ambulance stretcher", .85, 90, "s", "Orange, on folding legs"], crashcart = ["Crash cart", .45, 70, "s", "Shock paddles, five drawers"], vent_ = ["Ventilator", .4, 70, "s", "Still breathing"], anaes = ["Anaesthesia machine", .55, 140, "s", "Three gases, two screens, one bellows"], dialysis = ["Dialysis machine", .4, 110, "s", "Turning somebody's blood"], ultra = ["Ultrasound", .45, 90, "s", "Nothing on the screen but snow"], carm = ["X-ray arm", .9, 260, "s", "Bends round whoever lies there"], labbench = ["Laboratory bench", .95, 160, "s", "A burner nobody turned off"], centri = ["Centrifuge", .45, 90, "s", "Spinning, with the lid up"], autocl = ["Steriliser", .55, 300, "s", "A round steel door. It is hot"], linen = ["Linen trolley", .6, 60, "s", "Clean"], hamper = ["Laundry bag", .4, 40, "s", "Not clean"], sharps = ["Sharps bin and gloves", 0, 0, "w", "Too full"], chartw = ["Chart rack", 0, 0, "w", "A few are missing"], eyechart = ["Eye chart", 0, 0, "w", "Read it down to the last line"], anatomy = ["Teaching skeleton", .35, 40, "s", "Wearing somebody's hat. Waving"], torso = ["Anatomical torso", .4, 60, "s", "Comes apart"], nursest = ["Nurses' station", 1.15, 260, "s", "A round desk with two screens"], medcart = ["Pill trolley", .4, 70, "s", "Somebody has had theirs"], walker = ["Walking frame", .4, 30, "s", "With a book in its bag"], crutches = ["Crutches", .35, 30, "s", "Three. One is wooden"], oxycart = ["Oxygen trolley", .3, 70, "s", "With a mask"], dentist = ["Dentist's chair", .8, 160, "s", "With straps, and six teeth on the tray"], babywarm = ["Infant warmer", .5, 80, "s", "Lit. Empty blankets"], scales = ["Scales", .35, 60, "s", "For weight, and for height"], traction = ["Man in plaster", .95, 140, "s", "One leg up. Nobody came to take it down"], ironlung = ["Iron lung", .95, 400, "s", "It keeps breathing for him"], bodygurn = ["Covered body", .9, 110, "s", "On a trolley. One arm hangs out"], holdchair = ["Restraint chair", .5, 140, "s", "Leather, steel and scratches"], organbox = ["Organ box", .45, 60, "s", "On ice, and beating"], biobins = ["Waste bins", .75, 90, "s", "Three, one overflowing"], wardboard = ["Ward board", 0, 0, "w", "Everybody was moved. Somebody asks where"], callbell = ["Call light", 0, 0, "w", "Somebody is calling, red over the door"], curtrail = ["Bed curtain", 1.1, 60, "s", "On a rail round one bed. Handprints"], sterile = ["Instrument table", .6, 60, "s", "Laid out in rows, with a saw"]}
#LOBBY
const LOBBY := {
	reception = ["Reception desk", 1.3, 300, "s", "Slats, marble and a bell. Blood by the bell"], waitrow = ["Waiting seats", 1.05, 120, "s", "Four in a row. One torn, one with a handbag"], couch = ["Curved lounge seat", 1.0, 140, "s", "Somebody has slept here"], magtable = ["Magazine table", .45, 40, "s", "Glass, and last year's news"], planter = ["Lobby tree", .45, 120, "s", "Real leaves, a few on the floor"], queue = ["Ticket machine", .3, 60, "s", "Take a number"], nowserv = ["Now serving", 0, 0, "w", "Zero. Room 13"], directory = ["Directory", 0, 0, "w", "Every floor. The lowest is scratched out"], logo = ["Hospital sign", 0, 0, "w", "Lit, with a snake on a staff"], handgel = ["Hand gel stand", .25, 30, "s", "Wash"], turnstile = ["Turnstiles", .95, 300, "s", "One green, one red"], revolve = ["Revolving door", 1.35, 400, "s", "Still turning. Somebody was in it"], cashm = ["Cash machine", .45, 250, "s", "Paying out, to nobody"], giftst = ["Flower stand", .7, 60, "s", "Get well soon. One balloon still up"], leaflets = ["Leaflet rack", .3, 30, "s", "Turns by itself"], ropes = ["Velvet rope", .95, 50, "s", "Two brass posts"], wetsign = ["Wet floor sign", .25, 20, "s", "Not water"], litterb = ["Litter bin", .25, 40, "s", "Full of cups"], aquarium = ["Aquarium", .75, 70, "s", "All but one are floating"], healer = ["Statue of the healer", .55, 500, "s", "We never close. The face is gone"], coffee = ["Coffee machine", .4, 90, "s", "Still pouring"], liftdoor = ["Shut lift doors", 0, 0, "w", "Fingers in the gap. It came from -2"], donate = ["Donation box", .3, 50, "s", "Coins, teeth and a ring"], wallphones = ["Wall telephones", 0, 0, "w", "Three. One hangs off its hook"], playcorner = ["Children's corner", .8, 60, "s", "The rocking horse is rocking. Read the blocks"], umbrella = ["Umbrella stand", .22, 30, "s", "Five, still dripping"]}
#SCENE
const SCENE := {
	supper = ["Last supper", 1.1, 140, "s", "Four guests, candles still lit"], barrier = ["Barricade", 1.1, 260, "s", "A table, a cabinet, chairs and planks"], lastpost = ["Last gunner", 1.0, 200, "s", "Still at his gun, in all his brass"], wallsit = ["Against the wall", .0, 40, "s", "He wrote one word"], crawler = ["Nearly there", .0, 40, "s", "The key is just out of reach"], holding = ["Two who held on", .0, 40, "s", "Under one blanket"], deskend = ["Last page", .9, 160, "s", "Asleep on his papers"], chess = ["Chess with nobody", .5, 70, "s", "His move"], commandt = ["Map table", 1.0, 150, "s", "Flags, a red line and a cross"], interro = ["Questioning room", .75, 140, "s", "The tape still runs"], shrine = ["Shrine of photographs", .75, 80, "s", "Everybody they lost. One is crossed out"], bagpile = ["Pile of bags", 1.0, 110, "s", "Six, strapped down"], decontent = ["Quarantine tent", 1.05, 90, "s", "Plastic walls and one bed"], checkpt = ["Guard booth", .75, 220, "s", "A hole in the glass"], monitors = ["Wall of screens", 1.0, 200, "s", "Nine. One is dead"], burnbar = ["Burning papers", .35, 120, "s", "Somebody was in a hurry"], kidsden = ["Blanket den", 1.0, 50, "s", "No monsters, it says"], teaparty = ["Dolls' tea party", .75, 40, "s", "One of the guests is not a doll"], suits = ["Protective suits", .9, 60, "s", "Three. One hook is empty"], openpod = ["Broken tank", .65, 180, "s", "Subject 9 left this way"], projector = ["Film projector", .4, 60, "s", "Still showing"], beartrap = ["Bear trap", .0, 30, "f", "Shut, with something in it"], tickbomb = ["Bomb", .35, 60, "s", "Stopped at 0:41, or not"], supply = ["Dropped crate", .8, 180, "s", "Not for us. Under its parachute"], crashdrone = ["Crashed drone", .5, 50, "s", "One rotor still turns"], vaultd = ["Vault door", 1.05, 900, "s", "Open. From the inside"], stones = ["Ring of stones", 1.0, 400, "s", "Something floats in the middle"], spacesuit = ["Empty pressure suit", .45, 90, "s", "The visor is cracked. Nobody inside"], wiretrial = ["Chair in the coils", .95, 220, "s", "His boots are still there"], loottable = ["Weapons on felt", .8, 120, "s", "One is missing"], phonetree = ["Telephone post", .35, 100, "s", "Nine telephones. One is ringing"], wreckbed = ["Somebody's nest", .0, 40, "s", "Clothes, tins and a book"]}
#TRACE
const TRACE := {
	caseboard = ["Case board", 0, 0, "w", "Eleven clues and a lot of red string"], missing = ["Missing posters", 0, 0, "w", "Always the same face"], childart = ["Child's drawings", 0, 0, "w", "The family gets one bigger each time"], clawwall = ["Claw marks", 0, 0, "w", "A claw is still in the wall"], bulletw = ["Bullet holes", 0, 0, "w", "A long burst, and a stain"], shoes = ["Pile of shoes", .0, 20, "s", "Nobody came back for them"], openbag = ["Open suitcase", .0, 30, "s", "Packed in a hurry"], lostdoll = ["Broken doll", .0, 15, "f", "One arm lies apart"], wedding = ["Wedding picture", .0, 15, "f", "She was scratched out"], oldcake = ["Birthday cake", .0, 15, "s", "Seven today. One candle burns"], mugs = ["Mugs and ash", .0, 15, "f", "Five cups, one tipped over"], pillspill = ["Spilled pills", .0, 10, "f", "Some were counted into a row"], needles = ["Syringes", .0, 10, "f", "Something green in a few"], gasmask = ["Gas mask", .0, 20, "f", "Cracked on one side"], lonehelm = ["Helmet", .0, 30, "f", "A hole in it, and letters to his mother"], brokegun = ["Broken rifle", .0, 20, "f", "Snapped at the stock"], rucksack = ["Rucksack", .0, 30, "s", "With a bedroll and a bear"], lunchbox = ["Lunch box", .0, 15, "f", "Be good. Mum"], roadflare = ["Burning flare", .0, 15, "f", "Red light all round it"], laptop = ["Laptop", .0, 15, "f", "Still on"], openmap = ["Open map", .0, 10, "f", "A route, a ring and a compass"], bookfall = ["Fallen books", .0, 20, "f", "A shelf's worth"], calendar = ["Calendar", 0, 0, "w", "Crossed off up to the 23rd"], offhook = ["Telephone off the hook", 0, 0, "w", "Still swinging. Do not answer"], markers = ["Evidence markers", .0, 15, "f", "Six, and an outline with too many arms"], tape = ["Do not cross", .95, 20, "s", "Two posts and yellow tape"], flowersfor = ["Flowers and candles", .0, 15, "s", "For somebody"], shedskin = ["Shed skin", .0, 20, "f", "Much too big"], slimeway = ["Slime trail", .0, 15, "f", "With small bones in it"], teethrow = ["Teeth in rows", .0, 10, "f", "One short"], tapeplay = ["Tape recorder", .0, 15, "f", "Day 1 to 23"]}
#WILD
const WILD := {
	pine = ["Pine", .4, 400, "s", "Real needles, bough by bough"], oak = ["Oak", .4, 500, "s", "Broad, with a rope round it"], birch = ["Birch", .35, 300, "s", "Two white trunks, yellow leaves"], bramble = ["Brambles", .0, 60, "s", "Berries and thorns"], reeds = ["Reeds", .0, 30, "s", "Standing in water"], wildflow = ["Wild flowers", .0, 15, "f", "A patch in the grass"], shrooms = ["Toadstools", .0, 15, "f", "Red with white spots"], fallenlog = ["Fallen tree", 1.0, 260, "s", "Moss and shelf fungus"], crag = ["Mossy rocks", .9, 900, "s", "Seven stones"], parkgate = ["Iron gate", 1.4, 400, "s", "Hangs open between stone posts"], guardhut = ["Watchman's hut", .95, 300, "s", "A light in the window"], boomgate = ["Barrier", .5, 120, "s", "Somebody drove through it"], billboard = ["Billboard", 1.0, 300, "s", "Come home"], waysign = ["Signpost", .2, 60, "s", "Five ways, and a crow"], toolshed = ["Tin shed", 1.05, 260, "s", "Chained shut"], ambul = ["Ambulance", 1.5, 700, "s", "Lights going, back doors open"], policecar = ["Sheriff's car", 1.4, 500, "s", "The door was torn open"], buswreck = ["School bus", 2.0, 900, "s", "Windows broken from inside"], pickup = ["Loaded pickup", 1.5, 600, "s", "Everything they could carry"], burntcar = ["Burning car", 1.3, 300, "s", "Still on fire"], petrol = ["Petrol pump", .55, 160, "s", "The hose is on the ground"], picnic = ["Picnic table", 1.0, 90, "s", "Lunch, and ants"], swings = ["Swings", 1.2, 180, "s", "One is moving. Nobody is on it"], slide = ["Slide", .8, 160, "s", "A trail leads away from it"], roundabout = ["Roundabout", 1.0, 200, "s", "Still going round"], angel = ["Weeping angel", .5, 500, "s", "We looked away"], crypt = ["Family tomb", 1.2, 900, "s", "The doors were pushed outwards"], oldlamp = ["Old street lamp", .25, 160, "s", "Warm light, a little unsteady"], watertower = ["Water tower", 1.4, 900, "s", "Mercy Falls"], windpump = ["Wind pump", .9, 300, "s", "Turning, over a trough"], haybale = ["Round bale", .75, 120, "s", "With a fork driven in"], rowboat = ["Rowing boat", 1.0, 140, "s", "Second Chance"], barrow = ["Wheelbarrow", .6, 70, "s", "Earth, and a hand"], trashcans = ["Dustbins", .8, 80, "s", "One rolled over"], erporch = ["Emergency entrance", .0, 900, "s", "A lit roof on two posts. Walk right under it"], bollards = ["Bollards", 1.0, 200, "s", "One was knocked over"], bikerack = ["Bicycle rack", .95, 90, "s", "One wheel, and a child's bike"], manhole = ["Open manhole", .0, 60, "f", "Pushed aside from below"], planetail = ["Tail of an airliner", 1.6, 900, "s", "Torn off and still smoking"], snowman = ["Snowman", .4, 40, "s", "Look at his smile"], woodpile = ["Firewood", .9, 140, "s", "With an axe in the block"], handcart = ["Dead cart", .85, 130, "s", "With a bell"]}
## The story sets: one place or time each. Their files share lore.gd.
const SCHOOL := {
	sch_globe = ["Globe", 0.32, 96, "s", "Three continents nobody has heard of"],
	sch_lab = ["Chemistry bench", 0.58, 174, "s", "Flasks still bubbling over the flame"],
	sch_frogs = ["Dissection table", 0.5, 150, "s", "Two frogs. The third tray only says WHERE"],
	sch_lockers = ["School lockers", 0.65, 195, "s", "One hangs open. Something is written on another"],
	sch_podium = ["Winners' steps", 0.55, 165, "s", "The cup is still there. It is not full of wine"],
	sch_hoop = ["Basketball hoop", 0.82, 245, "s", "And the ball"],
	sch_vault = ["Vaulting box", 0.69, 206, "s", "The landing went wrong"],
	sch_board = ["Chalkboard on wheels", 0.53, 159, "s", "Lines on one side. The other side answers"],
	sch_cubby = ["Named cubby holes", 0.45, 135, "s", "Hats, socks and bags. One name is only question marks"],
	sch_bus = ["School bus stop", 0.46, 138, "s", "The bags are here. The children are not"],
	sch_trophies = ["Trophy case", 0.47, 141, "s", "Glory days, behind glass"],
	sch_puppets = ["Puppet theatre", 0.43, 129, "s", "The show goes on without anybody"]}
const JAIL := {
	jail_front = ["Cell front", 0.69, 206, "s", "Bars and a door. Somebody left it open"],
	jail_bunk = ["Prison bunk", 0.66, 198, "s", "One slept in, one bled in. A tally on the wall"],
	jail_loo = ["Cell toilet", 0.32, 96, "s", "Something is on its way out of it"],
	jail_visit = ["Visiting booth", 0.87, 261, "s", "Glass between, a telephone on each side, a hand on the glass"],
	jail_tower = ["Prison watch tower", 0.95, 285, "s", "The light still turns"],
	jail_ball = ["Ball and chain", 0.47, 141, "s", "The ankle is still in it"],
	jail_stocks = ["Stocks", 0.7, 210, "s", "He did wait, until his head came off"],
	jail_dig = ["Way out", 0.9, 270, "s", "A tunnel, a spoon, and the plan"],
	jail_laundry = ["Orange suits", 0.62, 186, "s", "Six on the rail, the rest in the basket"],
	jail_gym = ["Weight bench", 0.74, 222, "s", "The last lift was too much"],
	jail_chairwheel = ["Restraint chair", 0.41, 122, "s", "On wheels, with every strap used"],
	jail_keys = ["Key board", 0, 0, "w", "Two sets are missing. A note says who has them"]}
const FAITH := {
	holy_organ = ["Pipe organ", 0.77, 231, "s", "One key is held down"],
	holy_bell = ["Church bell", 0.65, 195, "s", "In its frame, with the rope"],
	holy_font = ["Font", 0.43, 129, "s", "The water has turned. A hand reaches out of it"],
	holy_confess = ["Confessional", 0.71, 213, "s", "Curtains drawn. Somebody is listening"],
	holy_window = ["Stained glass window", 0.47, 141, "s", "The shape in the middle is not part of the glass"],
	holy_monks = ["Hooded circle", 0.98, 294, "s", "Five of them, round something drawn on the floor"],
	holy_lectern = ["Eagle lectern", 0.32, 96, "s", "Gold, and the page is marked"],
	holy_offer = ["Offering table", 0.47, 141, "s", "Bread, wine, fruit and a heart"],
	holy_statue = ["Weeping statue", 0.43, 129, "s", "Those are not tears"],
	holy_censer = ["Censer", 0.32, 96, "s", "Still swinging"],
	holy_tablets = ["Stone tablets", 0.53, 159, "s", "Do not dig. Do not listen"],
	holy_reliquary = ["Reliquary", 0.45, 135, "s", "A golden house with a hand in it"]}
const WAR := {
	war_howitzer = ["Field gun", 1.39, 416, "s", "With three shells left"],
	war_trench = ["Trench wall", 0.76, 228, "s", "Boards, sandbags and a bench. Put a few in a row"],
	war_wire = ["Barbed wire", 0.72, 216, "s", "Somebody got halfway"],
	war_mines = ["Minefield", 0.61, 183, "s", "The sign came too late"],
	war_ammo = ["Shell store", 0.68, 204, "s", "Crates, and three stood out ready"],
	war_radio = ["Field radio", 0.59, 177, "s", "Aerial up, dial still glowing"],
	war_tankwreck = ["Tank wreck", 1.48, 444, "s", "Rusted through, and still burning"],
	war_cots = ["Field hospital beds", 0.96, 288, "s", "One under a sheet"],
	war_flag = ["Raised flag", 0.76, 228, "s", "Three holes in it"],
	war_crosses = ["Field graves", 0.84, 252, "s", "Six, four with a helmet"],
	war_bunker = ["Pillbox", 0.99, 297, "s", "A slit, and something behind it"],
	war_sandpost = ["Machine gun nest", 0.84, 252, "s", "Out of belts"]}
const FARM := {
	farm_tractor = ["Tractor", 1.05, 315, "s", "Parked for good"],
	farm_trough = ["Feeding trough", 0.51, 153, "s", "They were given something new"],
	farm_coop = ["Hen house", 0.88, 264, "s", "Feathers outside, eyes inside"],
	farm_scale = ["Meat scale", 0.47, 141, "s", "A little over"],
	farm_beehives = ["Beehives", 0.65, 195, "s", "Three, with honey running out and bees about"],
	farm_plough = ["Plough", 0.81, 243, "s", "Horse drawn. No horse"],
	farm_silo = ["Grain silo", 1.13, 338, "s", "Something is knocking inside"],
	farm_churns = ["Milk churns", 0.74, 222, "s", "One has tipped over. Not milk"],
	farm_haystack = ["Hay bales", 0.72, 216, "s", "With a pitchfork, and a boot sticking out"],
	farm_scythe = ["Tools on a rack", 0.51, 153, "s", "The scythe is dripping"],
	farm_pens = ["Pig pen", 0.85, 255, "s", "It did not get out in time"],
	farm_windvane = ["Weather vane", 0.52, 156, "s", "Turns with the wind, and without it"]}
const FAIR := {
	fair_carousel = ["Carousel", 1.47, 441, "s", "Turning, with nobody at the switch"],
	fair_balloons = ["Balloon cart", 0.47, 141, "s", "Free, it says"],
	fair_shooting = ["Shooting gallery", 0.94, 282, "s", "Ducks in a row, and one bigger prize"],
	fair_hammer = ["Strength tester", 0.44, 132, "s", "Ring the bell"],
	fair_teller = ["Fortune teller", 0.39, 117, "s", "She turns to look at you"],
	fair_clownbox = ["Jack in the box", 0.45, 135, "s", "Far too big"],
	fair_popcorn = ["Popcorn cart", 0.35, 105, "s", "Still warm"],
	fair_bumper = ["Bumper cars", 1, 300, "s", "Two, and one driver"],
	fair_mirrors = ["Crooked mirrors", 0.7, 210, "s", "One has marks on it from the inside"],
	fair_wheel = ["Ferris wheel", 0.97, 291, "s", "A small one, still turning"],
	fair_ticket = ["Ticket booth", 0.61, 183, "s", "One way only"],
	fair_cannon = ["Human cannon", 0.7, 210, "s", "The Great Nobody. Boots still showing"]}
const SEA := {
	sea_anchor = ["Anchor", 0.62, 186, "s", "With its chain, and barnacles"],
	sea_wheel = ["Ship's wheel", 0.46, 138, "s", "A hand still holds on"],
	sea_crabpots = ["Crab pots", 0.5, 150, "s", "A crab, and what it was eating"],
	sea_lighthouse = ["Small lighthouse", 0.81, 243, "s", "Its light goes round and round"],
	sea_barrelfish = ["Fish barrels", 0.58, 174, "s", "Something was in with the fish"],
	sea_net = ["Drying nets", 0.63, 189, "s", "They caught a bone"],
	sea_figure = ["Figurehead", 0.55, 165, "s", "She came off a ship nobody found"],
	sea_diver = ["Diving suit", 0.52, 156, "s", "Standing by itself, hose and all"],
	sea_buoy = ["Bell buoy", 0.46, 138, "s", "Rocks, rings and blinks"],
	sea_crane = ["Dock crane", 0.72, 216, "s", "With its load still on"],
	sea_container = ["Refrigerated container", 1.11, 333, "s", "Keep frozen. There are fingers at the grille"]}
const RAIL := {
	rail_track = ["Track", 0, 0, "f", "Sleepers, rails and gravel. Put them end to end"],
	rail_train = ["Underground train", 1.06, 318, "s", "Not in service. The windscreen shows why"],
	rail_bench = ["Platform bench", 0.52, 156, "s", "Two bags and a newspaper"],
	rail_map = ["Line map", 0, 0, "w", "You are here. Nobody else is"],
	rail_signal = ["Signal", 0.25, 75, "s", "Red. It has been red for years"],
	rail_handcar = ["Handcar", 0.64, 192, "s", "Two men, one lever"],
	rail_buffer = ["Buffer stop", 0.81, 243, "s", "End of the line for somebody"],
	rail_gates = ["Ticket gates", 0.85, 255, "s", "One is broken through"],
	rail_minecart = ["Crystal cart", 0.57, 170, "s", "Whatever they dug up, it glows"],
	rail_props = ["Mine props", 0.71, 213, "s", "Timber, a lamp, and a little of the roof"]}
const DINER := {
	din_booth = ["Diner booth", 0.75, 225, "s", "Two seats, two plates, one of them bleeding"],
	din_counter = ["Diner counter", 0.77, 231, "s", "Three stools, cake under glass"],
	din_grill = ["Grill", 0.54, 162, "s", "Whatever that is, it is well done"],
	din_sign = ["Diner sign", 0.55, 165, "s", "Open 24 hours"],
	din_shake = ["Milkshake bar", 0.36, 108, "s", "Three mixers and two shakes ready"],
	din_meatrail = ["Butcher's rail", 0.7, 210, "s", "Four hang here. One is wrapped"],
	din_freezer = ["Chest freezer", 0.6, 180, "s", "Ice cream, and an arm"],
	din_menu = ["Menu board", 0, 0, "w", "The cook is sold out"],
	din_dumpster = ["Full skip", 0.82, 245, "s", "A sleeve hangs out"]}
const ORBIT := {
	orb_cryo = ["Sleeper bay", 0.74, 222, "s", "Three pods. The middle one is empty"],
	orb_airlock = ["Airlock", 0.61, 183, "s", "There is nothing on the other side"],
	orb_rover = ["Rover", 0.91, 273, "s", "Six wheels and red dust"],
	orb_console = ["Bridge console", 0.96, 288, "s", "Three screens and a chair, all still on"],
	orb_hydro = ["Growing racks", 0.51, 153, "s", "On the top shelf they look back"],
	orb_reactor = ["Ship core", 0.76, 228, "s", "Two strands, winding round and round"],
	orb_dish = ["Deep space dish", 1, 300, "s", "Something answered"],
	orb_suitrack = ["Space suits", 0.55, 165, "s", "Two there, one gone"],
	orb_pod = ["Escape pod", 1.41, 423, "s", "It came back, and somebody crawled out"],
	orb_holo = ["Star map", 0.71, 213, "s", "One star is blinking"]}
const CASTLE := {
	cas_throne = ["Throne", 0.81, 243, "s", "Stone, velvet and skulls"],
	cas_armour = ["Suit of armour", 0.37, 111, "s", "The visor is warm"],
	cas_maiden = ["Iron maiden", 0.58, 174, "s", "Open. For now"],
	cas_banquet = ["Banquet", 0.66, 198, "s", "Candles lit, goblets filled, nobody seated"],
	cas_catapult = ["Catapult", 0.94, 282, "s", "Loaded, with heads"],
	cas_well = ["Castle well", 0.76, 228, "s", "A hand on the rim"],
	cas_forge = ["Smithy", 0.79, 237, "s", "The iron is still red"],
	cas_gibbet = ["Gibbet", 0.44, 132, "s", "A warning, much visited by crows"],
	cas_banner = ["Banner", 0, 0, "w", "A wheel with eight hooks"],
	cas_library = ["Old library", 0.68, 204, "s", "Books on both sides, and a ladder"]}
const WEST := {
	west_wagon = ["Covered wagon", 1.23, 369, "s", "It got this far. Three arrows"],
	west_bar = ["Saloon bar", 0.76, 228, "s", "Bottles, bullet holes and a spittoon"],
	west_poker = ["Card table", 1.18, 354, "s", "Four chairs. One left in a hurry"],
	west_gallows = ["Gallows", 0.94, 282, "s", "The trap is open"],
	west_cactus = ["Cactus", 0.48, 144, "s", "In flower, over a skull"],
	west_trough = ["Hitching post", 0.73, 219, "s", "The rope was chewed through. Do not water the horses"],
	west_wanted = ["Wanted board", 0, 0, "w", "Three posters, one with a knife in it"],
	west_safe = ["Open safe", 0.62, 186, "s", "They dropped some on the way out"],
	west_coffins = ["Coffins in a row", 0.65, 195, "s", "Two taken, one waiting"],
	west_piano = ["Saloon piano", 0.65, 195, "s", "The stool is still warm"]}
## What comes with a place on its walls. Built by Rooms, in the colours of wherever they hang.
const FITS := {
	f_pipes = ["Wall pipes", 0, 0, "w", "Three, and a valve box"], f_lines = ["Pipe bundle", 0, 0, "w", "Runs along the wall. Put a few in a row"], f_hot = ["Hot pipe", 0, 0, "w", "Glows a little"], f_growth = ["Growth", 0, 0, "w", "Swollen, and wet"],
	f_hdoor = ["Hotel door", 0, 0, "w", "Shut. It was always shut"], f_ldoor = ["Heavy door", 0, 0, "w", "Dark wood. Nobody opens"], f_rail = ["Hand rail", 0, 0, "w", "Runs along the wall. Put a few in a row"],
	f_ball0 = ["Red balloons", 0, 0, "w", "Two, tied to the wall"], f_ball1 = ["Orange balloons", 0, 0, "w", "Two, tied to the wall"], f_ball2 = ["Blue balloons", 0, 0, "w", "Two, tied to the wall"], f_ball3 = ["Green balloons", 0, 0, "w", "Two, tied to the wall"]}
const SETS := [CLINIC, PLANT, STREET, HOUSE, DREAD, FLOORS, WALLS, TALE, KEEPS, DEEP, JOB, WAYS, POSTS, PENS, PASS, MOUTHS, WARD, LOBBY, SCENE, TRACE, WILD, SCHOOL, JAIL, FAITH, WAR, FARM, FAIR, SEA, RAIL, DINER, ORBIT, CASTLE, WEST, FITS]
const SHOPS := ["clinic", "plant", "street", "house", "dread", "marks", "marks", "tale", "tale", "deep", "deep", "deep", "deep", "cells", "cells", "mouths", "ward", "lobby", "scene", "trace", "wild", "school", "jail", "faith", "war", "farm", "fair", "sea", "rail", "diner", "orbit", "castle", "west", "fits"]
static var all_ := {}
static func info(id: String) -> Array:
	if all_.is_empty(): for d: Dictionary in SETS: all_.merge(d)
	return all_.get(id, [])
static func has(id: String) -> bool: return not info(id).is_empty()
static func stands(id: String) -> bool: return has(id) and info(id)[1] > 0
static func on_wall(id: String) -> bool: return has(id) and info(id)[3] == "w"
static func flat(id: String) -> bool: return has(id) and info(id)[3] == "f"
## ---------- getting one ----------
static var stamp_ := ""
static func key(id: String) -> String:
	if stamp_ == "":
		var t := ""
		for f: String in ["stage", "clinic", "plant", "street", "house", "dread", "marks", "tale", "deep", "cells", "mouths", "kit", "ward", "lobby", "scene", "trace", "wild", "backs", "lore", "school", "jail", "faith", "war", "farm", "fair", "sea", "rail", "diner", "orbit", "castle", "west"]:
			for e: String in [".gdc", ".gd"]:
				if FileAccess.file_exists("res://scripts/stage/" + f + e):
					t += FileAccess.get_md5("res://scripts/stage/" + f + e)
					break
		stamp_ = t.md5_text().substr(0, 10) if t != "" else "-"
	return "stage_%s_%s" % [stamp_, id]
static func stock(g: Node, id: String) -> Node3D:
	if FITS.has(id): return Rooms.fitting_node(g.level, id)
	if g.meshes.has(id): return g.meshes[id]
	if not has(id): return null
	var n: Node3D = Arms.shelf_get(key(id))
	if n == null: n = make(id); Arms.shelf_put(key(id), n)
	g.meshes[id] = n; return n
static func make(id: String) -> Node3D:
	if FITS.has(id): return Rooms.fitting_node(null, id)
	var n := Node3D.new(); var at := 0
	for i in SETS.size(): if SETS[i].has(id): at = i
	var shop: GDScript = load("res://scripts/stage/%s.gd" % SHOPS[at]); shop.build(n, id); (load("res://scripts/stage/backs.gd") as GDScript).finish(n, id); Smith.weld(n, true); return n
## The node inside a piece that is meant to be turned or moved by somebody, by name.
static func part(n: Node, what: String) -> Node3D:
	if n.has_meta("live") and n.get_meta("live")[0] == what: return n
	for c in n.get_children():
		var f := part(c, what)
		if f: return f
	return null
## The user's own words on a sign.
static func words(n: Node3D, id: String, s: String) -> void:
	s = s.strip_edges(); if s == "": return
	var L_ := s.split("\n"); var m := 1; for l in L_: m = maxi(m, l.length())
	match id:
		"neon": T(n, s, minf(.34, 2.6 / m), "l_pink", Vector3(0, 1.75, .07))
		"plaque": T(n, s, minf(.085, 1.05 / m), "gilt", Vector3(0, 1.5, .04))
		"poster": T(n, s, minf(.13, .95 / m), "ink", Vector3(0, 1.28, .012))
		"zonesign": T(n, s, minf(.42, 1.75 / m), "stencil", Vector3(0, 1.72, .07))
## ---------- things that move: a node says how with a note called "live" ----------
static func lives(n: Node) -> Array:
	var o := []; if n.has_meta("live"): o.append([n, n.get_meta("live"), (n as Node3D).transform])
	for c in n.get_children(): o.append_array(lives(c))
	return o
static func hub(n: Node3D, how: Array, p := Vector3(), r := Vector3()) -> Node3D:
	var h := Node3D.new(); h.position = p; h.rotation = r; h.set_meta("live", how); n.add_child(h); return h
static func move(list: Array, t: float, see: Vector3) -> void:
	for q: Array in list:
		if not is_instance_valid(q[0]): continue
		var n: Node3D = q[0]; if not n.is_inside_tree(): continue
		var h: Array = q[1]; var a: Transform3D = q[2]; var s: float = h[1]; var k: float = h[2] if h.size() > 2 else 1.0
		match h[0]:
			"spin": n.transform = a * Transform3D(Basis(Vector3.UP, t * s), Vector3())
			"spinz": n.transform = a * Transform3D(Basis(Vector3.BACK, t * s), Vector3())
			"spinx": n.transform = a * Transform3D(Basis(Vector3.RIGHT, t * s), Vector3())
			"swing": n.transform = a * Transform3D(Basis(Vector3.BACK, sin(t * s) * k), Vector3())
			"rock": n.transform = a * Transform3D(Basis(Vector3.RIGHT, sin(t * s) * k), Vector3())
			"beat": var b := pow(maxf(0, sin(t * s)), 6) + .55 * pow(maxf(0, sin(t * s - .7)), 6); n.transform = a * Transform3D(Basis.from_scale(Vector3(1 + b * k, 1 + b * k * .6, 1 + b * k)), Vector3())
			"slide": n.transform = a * Transform3D(Basis(), Vector3(0, (.5 + .5 * sin(t * s)) * k, 0))
			"shake": n.transform = a * Transform3D(Basis(), Vector3(sin(t * s) * k, sin(t * s * 1.31) * k, sin(t * s * .77) * k))
			"blink": n.visible = fposmod(t * s + k, 1.0) < .5
			"third": n.visible = int(fposmod(t * s, 6.0)) in ([0, 1, 2] if k < 1 else [3, 4] if k < 2 else [5])
			"flicker": n.scale = Vector3.ONE * (.85 + .15 * sin(t * s + k) * sin(t * s * 1.7 + k * 3)) * Vector3(1, 1.0 + .25 * sin(t * s * 1.3 + k), 1)
			"sweep": n.transform = a * Transform3D(Basis(Vector3.UP, sin(t * s) * k), Vector3())
			"look":
				var w := n.get_parent_node_3d().global_transform * a; var u := w.affine_inverse() * see; var yaw := clampf(atan2(u.x, u.z), -k, k); var up := clampf(atan2(u.y, Vector2(u.x, u.z).length()), -.6, .6)
				var was: Vector2 = n.get_meta("at") if n.has_meta("at") else Vector2(); was = was.lerp(Vector2(yaw, up), .08 * s); n.set_meta("at", was); n.transform = a * Transform3D(Basis(Vector3.UP, was.x) * Basis(Vector3.RIGHT, -was.y), Vector3())
static func wipe() -> void: paints.clear(); plains.clear(); screens.clear(); glassy.clear(); all_ = {}
static var plains := {}
## A plain, dull surface: stone, plaster, paint.
static func K(c: Color, rough := .9, metal := 0.0) -> Material:
	var k := "%s%.2f%.2f" % [c.to_html(), rough, metal]
	if not plains.has(k): var m: StandardMaterial3D = Arms.steel(c, metal, rough); Stuff.dress(m, ("steel" if rough < .5 else "cast") if metal > .5 else "chipped" if rough < .5 else "polymer" if rough < .8 else "rubber", 2.4); plains[k] = m
	return plains[k]
static var GREEN: Material:
	get: return K(Color(.105, .13, .085), .45)
static func stone(k := .3) -> Material: return K(Color(k, k * .97, k * .92))
## ---------- the tools they are made with ----------
static func bv(s: Vector3) -> float: return clampf(minf(s.x, minf(s.y, s.z)) * .16, .0008, .018)
## Finishes made for small gun parts look wrong on furniture, so the big things get plain ones.
static func fin(f: Variant) -> Variant:
	if f is String:
		match f:
			"enamel": return K(Color(.8, .79, .75), .22)
			"burl": return K(Color(.23, .125, .065), .5)
			"blackmarble": return K(Color(.018, .017, .02), .12)
	return f
static func B(n: Node3D, f: Variant, s: Vector3, p: Vector3, r := Vector3()) -> MeshInstance3D: return Smith.on(n, Smith.bar(s.x, s.y, s.z, bv(s), bv(s)), fin(f), p, r)
## A profile [[height, radius], ...] turned about the vertical.
static func V(n: Node3D, f: Variant, pr: Array, p := Vector3(), r := Vector3(), seg := 30) -> MeshInstance3D:
	var m := Smith.on(n, Smith.turn(pr, seg, .004), fin(f)); m.transform = Transform3D(Basis.from_euler(r) * Basis(Vector3.RIGHT, -PI / 2), p); return m
static func C(n: Node3D, f: Variant, rad: float, h: float, p: Vector3, r := Vector3(), seg := 26) -> MeshInstance3D: var b := minf(rad, h) * .12; return V(n, f, [[0, 0], [0, rad - b], [b, rad], [h - b, rad], [h, rad - b], [h, 0]], p, r, seg)
## A straight bar from one point to another.
static func L(n: Node3D, f: Variant, rad: float, a: Vector3, b: Vector3) -> MeshInstance3D: var u := (b - a).normalized(); return Smith.on(n, Forge.rod(rad, a.distance_to(b)), fin(f), (a + b) / 2, Basis.looking_at(u, Vector3(.02, 1, .03) if absf(u.y) < .98 else Vector3(1, 0, .02)).get_euler())
static func W(n: Node3D, f: Variant, rad: Variant, pts: Array, seg := 10, rows := 30) -> MeshInstance3D: return Smith.on(n, Forge.sweep(pts, rad, seg, rows), fin(f))
static func S(n: Node3D, f: Variant, o: Array, w: float, p := Vector3(), r := Vector3(), bev := .012) -> MeshInstance3D: return Smith.on(n, Smith.slab(o, w, bev, bev), fin(f), p, r)
static func O(n: Node3D, f: Variant, rad: float, p: Vector3, s := Vector3.ONE, seg := 24) -> MeshInstance3D: return Smith.on(n, Forge.ball(rad, s, seg), fin(f), p)
static func M(n: Node3D, f: Variant, rad: float, p: Vector3, s := Vector3.ONE, rough := .4, sd := 3, seg := 40) -> MeshInstance3D: return Smith.on(n, Forge.lump(rad, s, rough * .5, sd, seg), fin(f), p)
static func R(n: Node3D, f: Variant, rad: float, th: float, p: Vector3, r := Vector3(), seg := 34) -> MeshInstance3D: return Smith.on(n, Forge.ring(rad, th, seg), fin(f), p, r)
static func lamp(n: Node3D, c: Color, e: float, far: float, p: Vector3) -> OmniLight3D: var l := OmniLight3D.new(); l.light_color = c; l.light_energy = e; l.omni_range = far; l.omni_attenuation = 1.3; l.position = p; l.distance_fade_enabled = true; l.distance_fade_begin = 38; n.add_child(l); return l
static func T(n: Node3D, s: String, h: float, f: Variant, p: Vector3, r := Vector3()) -> void: var k := Node3D.new(); k.position = p; k.rotation = r; n.add_child(k); Smith.text(k, s, h, f, Vector3(), 0); k.get_child(0).rotation = Vector3()
static func bolts(n: Node3D, f: Variant, rad: float, at: Array) -> void: for p: Vector3 in at: Smith.on(n, Smith.once(["bolt", rad], func() -> Mesh: return Forge.ball(rad, Vector3(1, 1, 1), 10)), f, p)
static var glassy := {}
static func glass(c: Color, a := .22) -> Material:
	var k := "%s%.2f" % [c.to_html(), a]; if not glassy.has(k): glassy[k] = Forge.glass(c, a); glassy[k].emission_energy_multiplier = .08; glassy[k].cull_mode = BaseMaterial3D.CULL_DISABLED
	return glassy[k]
static var paints := {}
## Something painted on a surface. what: see shaders/paint.gdshader.
static func paint(n: Node3D, what: int, size: Vector2, c: Color, p := Vector3(0, .032, 0), upright := false, lit := 0.0) -> MeshInstance3D:
	var k := "%d%s%s%.1f" % [what, c.to_html(), size, lit]
	if not paints.has(k): var m := ShaderMaterial.new(); m.shader = load("res://shaders/paint.gdshader"); m.set_shader_parameter("what", what); m.set_shader_parameter("tint", c); m.set_shader_parameter("size", size); m.set_shader_parameter("lit", lit); m.render_priority = 1; paints[k] = m
	var q := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = size; if upright: pm.orientation = PlaneMesh.FACE_Z
	q.mesh = pm; q.material_override = paints[k]; q.position = p; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(q); return q
static var screens := {}
## A lit screen. what: 0 pulse, 1 text, 2 static, 3 radar, 4 bars, 5 a game, 6 a map, 7 bubbles, 8 bones.
static func screen(n: Node3D, what: int, size: Vector2, c: Color, p: Vector3, r := Vector3(), k := 1.0) -> MeshInstance3D:
	var id := "%d%s%s%.1f" % [what, c.to_html(), size, k]
	if not screens.has(id): var m := ShaderMaterial.new(); m.shader = load("res://shaders/screen.gdshader"); m.set_shader_parameter("what", what); m.set_shader_parameter("tint", c); m.set_shader_parameter("ratio", size.x / size.y); m.set_shader_parameter("power", k); screens[id] = m
	var q := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = size; pm.orientation = PlaneMesh.FACE_Z; q.mesh = pm; q.material_override = screens[id]; q.position = p; q.rotation = r; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(q); return q
## Fire that keeps moving. Each tongue is a sheet that turns to face you.
static func fire(n: Node3D, p: Vector3, s: float, light := true) -> void:
	if not paints.has("flame"): var m := ShaderMaterial.new(); m.shader = load("res://shaders/flame.gdshader"); m.render_priority = -4; m.next_pass = ShaderMaterial.new(); m.next_pass.shader = load("res://shaders/flame_depth.gdshader"); m.next_pass.render_priority = -3; paints["flame"] = m # flames first, then smoke, which can then lie over them
	if not paints.has("flameq"): var qm := QuadMesh.new(); qm.size = Vector2(1, 1); qm.center_offset = Vector3(0, .5, 0); paints["flameq"] = qm
	for i in 3:
		var q := MeshInstance3D.new(); q.mesh = paints["flameq"]; q.material_override = paints["flame"]; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.custom_aabb = AABB(Vector3(-1, 0, -1), Vector3(2, 1.2, 2))
		q.position = p + Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * .07 * s; q.scale = Vector3(.32 + .05 * i, .62 - .1 * i, .32) * s; n.add_child(q)
	if light: lamp(n, Color(1, .45, .13), 2.0 * sqrt(s), 5.0 + 2 * s, p + Vector3(0, .45 * s, 0))
