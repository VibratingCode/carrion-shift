class_name Guns
## Issue weapons: plain steel, polymer and paint. The rest of the armoury is in steel.gd. Barrels point along +z, grips sit near the origin; Arms.move() knows the moving parts by name.
# ---------------------------------------------------------------- sidearms
## Service Nine: a clean-room ceramic slide floating over a graphite skeleton.
static func nine(n: Node3D) -> void:
	Smith.on(n, Smith.slab([[-.07, .022], [-.062, -.012], [.09, -.03], [.2, -.03], [.212, -.012], [.212, .022]], .03, .004, .006), "graphite"); Smith.handle(n, Vector3(0, -.018, -.035), "polymer", "grip", .031, .128, .27)
	Smith.on(n, Smith.slab([[.105, -.028], [.2, -.028], [.206, -.05], [.196, -.062], [.115, -.062], [.105, -.05]], .027, .004, .006), "graphite"); Smith.two(n, Smith.bar(.003, .004, .06, .001), "l_green", .0136, -.046, .15)
	Smith.on(n, Smith.turn([[0, .0], [0, .0115], [.012, .0115], [.014, .009], [.008, .008], [.008, 0]], 28, .0008), "satin", Vector3(0, -.046, .196)); Smith.on(n, Forge.ball(.0078, Vector3(1, 1, .4), 18), "l_white", Vector3(0, -.046, .206))
	var s := Forge.hub(n, "Slide"); Smith.on(s, Smith.slab([[-.076, .022], [.222, .022], [.226, .034], [.222, .06], [.205, .071], [-.05, .071], [-.078, .06]], .027, .004, .005), "graphite")
	for x in [-1, 1]:
		# ceramic shells, cut open so the barrel shows
		Smith.on(s, Smith.slab([[-.074, .026], [.03, .026], [.052, .045], [.036, .0675], [-.05, .0675], [-.074, .058]], .006, .0022, .004), "titan", Vector3(x * .0155, 0, 0)); Smith.on(s, Smith.slab([[.125, .026], [.216, .026], [.219, .05], [.206, .0675], [.112, .0675], [.128, .046]], .006, .0022, .004), "titan", Vector3(x * .0155, 0, 0))
		Smith.on(s, Smith.slab([[.136, .03], [.15, .03], [.138, .063], [.124, .063]], .0072, .0008, .001), "alert", Vector3(x * .0155, 0, 0)); Smith.on(s, Smith.slab([[.156, .03], [.161, .03], [.149, .063], [.144, .063]], .0072, .0008, .001), "alert", Vector3(x * .0155, 0, 0))
		for i in 7:
			Smith.on(s, Smith.slab([[0, 0], [.004, 0], [.012, .029], [.008, .029]], .0035, .001, .0006), "ink", Vector3(x * .0186, .032, -.066 + i * .0088))
	Smith.on(s, Smith.turn([[0, .0105], [.1, .0105]], 28), "coppery", Vector3(0, .047, .034)); Smith.on(s, Smith.bar(.02, .003, .044, .001), "satin", Vector3(0, .0705, .07)); Smith.on(s, Smith.bar(.004, .01, .012, .001), "ink", Vector3(0, .075, .205)); Smith.on(s, Forge.ball(.0016, Vector3.ONE, 8), "l_green", Vector3(0, .078, .1985))
	Smith.holo(s, Vector3(0, .0705, -.03), "graphite", "l_green", Color(1, .6, .3), .62)
	Smith.on(n, Smith.turn([[0, .009], [.024, .009], [.024, .0145], [.052, .0145], [.054, .012], [.054, .0068], [.02, .006], [.02, 0]], 32, .0012), "gunblue", Vector3(0, .046, .205))
	for i in 2:
		Smith.two(n, Smith.bar(.002, .012, .006, .0008), "ink", .0142, .046, .237 + i * .01)
	Smith.trigger(n, -.02, .035, "graphite", "alert", .84); Smith.screws(n, .0032, .0152, [[-.04, .008], [.075, -.012], [.19, .006]]); Smith.on(n, Smith.slab([[-.02, 0], [.02, 0], [.016, .008], [-.02, .008]], .036, .0015, .002), "satin", Vector3(0, .008, .05))
	Smith.text(s, "M9", .013, "alert", Vector3(.0188, .049, .002)); Smith.text(n, "SERVICE 9x19  PROPERTY OF THE COMPANY", .0042, "satin", Vector3(.0152, .009, .12)); Smith.text(n, "SERVICE 9x19", .0042, "satin", Vector3(-.0152, .009, .12), -1)
	# the magazine: steel, windows showing the brass, a boot at the bottom. It really comes out
	var well := Forge.hub(n, "Well", Vector3(0, -.018, -.035), Vector3(.27, 0, 0)); var m := Forge.hub(well, "Mag"); magazine(m)
	n.set_meta("tip", .26); n.scale = Vector3.ONE * 1.25
static func magazine(m: Node3D) -> void:
	Smith.on(m, Smith.slab([[-.019, .0], [-.021, -.126], [.019, -.128], [.018, .0], [.012, .006], [-.013, .006]], .0215, .002, .004), "satin")
	Smith.on(m, Smith.slab([[-.025, -.124], [.024, -.128], [.025, -.139], [.018, -.143], [-.022, -.139]], .031, .003, .004), "polymer"); Smith.on(m, Smith.slab([[-.012, -.1385], [.01, -.1405], [.009, -.144], [-.011, -.142]], .02, .001, .001), "alert")
	Smith.on(m, Smith.turn([[0, .0], [0, .0046], [.014, .0046], [.02, .0032], [.023, .0]], 18, .0006), "brassy", Vector3(0, .0085, -.01))
	for x in [-1, 1]: for i in 6: Smith.on(m, Forge.ball(.0022, Vector3(.4, 1, 1), 10), "brassy", Vector3(x * .0109, -.022 - i * .016, .0))
## The Shotgun: a riot door-opener with a heat shield, a saddle of shells and a mouth that bites.
static func shotgun(n: Node3D) -> void:
	Smith.on(n, Smith.slab([[-.13, .012], [-.1, -.036], [.16, -.036], [.2, -.018], [.2, .062], [.18, .074], [-.08, .074], [-.13, .05]], .046, .007, .012), "cast"); Smith.on(n, Smith.slab([[-.06, .004], [.13, .004], [.15, .03], [.13, .056], [-.05, .056]], .051, .003, .008), "gunblue")
	Smith.on(n, Smith.slab([[.005, .022], [.09, .022], [.095, .032], [.09, .052], [.0, .052]], .0535, .0012, .004), "ink"); Smith.on(n, Smith.bar(.02, .02, .078, .003), "mirror", Vector3(-.018, .037, .046))
	# stock: walnut on a steel spine, with a cheek pad and a thick recoil pad
	Smith.on(n, Smith.slab([[-.1, .045], [-.2, .03], [-.42, .028], [-.43, -.09], [-.4, -.098], [-.25, -.045], [-.12, -.02]], .036, .012, .02, 0, 4), "burl"); Smith.on(n, Smith.slab([[-.2, .034], [-.38, .034], [-.385, .012], [-.215, .008]], .044, .008, .01, 0, 4), "hide"); Smith.on(n, Smith.slab([[-.42, .034], [-.45, .03], [-.458, -.09], [-.43, -.1]], .04, .008, .008), "grip"); Smith.on(n, Smith.bar(.041, .13, .006, .002), "brassy", Vector3(0, -.032, -.425), Vector3(-.09, 0, 0))
	for x in [-1, 1]:
		Smith.on(n, Smith.slab([[-.36, -.005], [-.25, .0], [-.27, -.028], [-.36, -.055]], .003, .001, .008), "ink", Vector3(x * .018, 0, 0))
		Smith.on(n, Smith.slab([[-.12, .03], [-.08, .034], [-.08, -.01], [-.11, -.012]], .003, .001, .004), "brassy", Vector3(x * .021, 0, 0))
	Smith.handle(n, Vector3(0, -.028, .0), "burl", "grip", .034, .105, .42)
	# twin tubes under a perforated heat shield
	Smith.barrel(n, .0165, .57, "gunblue", Vector3(0, .052, .2), 0, .72); Smith.on(n, Smith.turn([[0, .0135], [.5, .0135], [.5, .016], [.53, .016], [.535, .01], [.535, 0]], 32, .0015), "gunblue", Vector3(0, .012, .2))
	Smith.on(n, Forge.grid(8, 30, func(u: float, v: float) -> Vector3: var a := lerpf(-.35, PI + .35, 1 - v); return Vector3(cos(a) * .0225, sin(a) * .0225, u * .37)), "satin", Vector3(0, .052, .215)); Smith.on(n, Forge.grid(8, 30, func(u: float, v: float) -> Vector3: var a := lerpf(-.35, PI + .35, v); return Vector3(cos(a) * .0215, sin(a) * .0215, u * .37)), "ink", Vector3(0, .052, .215))
	var hole := Smith.bar(.0075, .0025, .026, .001, .0035)
	for i in 9:
		for a: float in [.1, .82, PI / 2, PI - .82, PI - .1]:
			Smith.on(n, hole, "ink", Vector3(cos(a) * .0221, .052 + sin(a) * .0221, .24 + i * .038), Vector3(0, 0, a - PI / 2))
	for z in [.585, .7]:
		Smith.on(n, Smith.slab([[-.008, -.004], [.008, -.004], [.008, .074], [-.008, .074]], .042, .003, .004), "cast", Vector3(0, 0, z))
		Smith.screws(n, .0035, .021, [[z, .032]])
	# breacher crown
	Smith.on(n, Smith.turn([[0, .0168], [0, .023], [.046, .023], [.046, .013], [.0, .0125]], 32, .0015), "sawsteel", Vector3(0, .052, .752))
	var tooth := Smith.slab([[0, 0], [.022, .001], [.0, .009]], .008, .0012, .0006)
	Smith.ringof(n, 8, .0135, .795, tooth, "sawsteel", .052)
	for i in 6:
		var a := i * TAU / 6 + .5
		Smith.on(n, Smith.bar(.006, .003, .02, .0008, .003), "ink", Vector3(cos(a) * .0226, .052 + sin(a) * .0226, .775), Vector3(0, 0, a - PI / 2))
	# side saddle: six spares, brass out
	Smith.on(n, Smith.slab([[-.07, -.004], [.13, -.004], [.13, .05], [-.07, .05]], .005, .0015, .004), "hide", Vector3(.0275, 0, 0)); var hull := Smith.turn([[-.034, 0], [-.034, .0098], [.02, .0098], [.024, .007], [.024, 0]], 22, .0012); var head := Smith.turn([[-.04, 0], [-.04, .0112], [-.036, .0112], [-.036, .0102], [-.022, .0102], [-.022, 0]], 22, .0006)
	for i in 6:
		var z := -.05 + i * .031
		Smith.on(n, hull, "shellred", Vector3(.0385, .03, z), Smith.UP)
		Smith.on(n, head, "cartridge", Vector3(.0385, .03, z), Smith.UP)
		Smith.on(n, Forge.ring(.0112, .0022, 20), "hide", Vector3(.0385, .026, z), Smith.UP)
	Smith.rail(n, .072, -.07, .17, .02, "cast")
	Smith.on(n, Smith.slab([[0, 0], [.02, 0], [.015, .02], [.008, .02]], .007, .0015, .001), "cast", Vector3(0, .072, .69))
	Smith.on(n, Forge.ball(.0042, Vector3.ONE, 14), "l_red", Vector3(0, .093, .702))
	for x in [-1, 1]:
		Smith.on(n, Smith.slab([[-.012, 0], [.012, 0], [.008, .024], [-.006, .024]], .003, .001, .003), "cast", Vector3(x * .011, .08, -.04))
	Smith.screws(n, .0045, .0232, [[-.09, .045], [-.05, -.02], [.09, -.02], [.17, -.014], [.18, .05]]); Smith.trigger(n, -.034, .058, "cast", "brassy"); Smith.text(n, "M12 RIOT", .013, "brassy", Vector3(-.0262, .013, .03), -1); Smith.text(n, "12 GA", .009, "satin", Vector3(-.0236, -.018, .12), -1)
	var f := Forge.hub(n, "Forend")
	Smith.on(f, Smith.beam([[-.02, -.026], [.02, -.026], [.029, -.012], [.029, .014], [.022, .026], [-.022, .026], [-.029, .014], [-.029, -.012]], .17, .006, .008), "burl", Vector3(0, .008, .325))
	for i in 8:
		Smith.on(f, Smith.beam([[-.022, -.029], [.022, -.029], [.0315, -.013], [.0315, .013], [-.0315, .013], [-.0315, -.013]], .008, .002, .006), "grip", Vector3(0, .008, .345 + i * .0172))
	for z in [.32, .49]:
		Smith.on(f, Smith.beam([[-.022, -.0285], [.022, -.0285], [.031, -.013], [.031, .016], [.024, .0275], [-.024, .0275], [-.031, .016], [-.031, -.013]], .009, .002, .006), "brassy", Vector3(0, .008, z))
	Smith.two(f, Smith.bar(.003, .009, .16, .001), "satin", .02, .012, .25); n.set_meta("tip", .82)
## Judge: a courthouse you can hold. Fluted column for a barrel, a gavel for a hammer.
static func judge(n: Node3D) -> void:
	Smith.on(n, Smith.slab([[-.09, .055], [-.078, .0], [-.05, -.034], [.17, -.036], [.176, -.012], [-.008, -.012], [-.008, .102], [.17, .102], [.176, .118], [.16, .128], [-.045, .128], [-.075, .098]], .048, .008, .008), "park"); Smith.on(n, Smith.slab([[-.082, .05], [-.068, .004], [-.044, -.026], [-.016, -.026], [-.016, .108], [-.04, .12], [-.066, .092]], .053, .003, .008), "cast")
	var g := Forge.hub(n, "", Vector3(0, .008, -.066), Vector3(.52, 0, 0)); Smith.on(g, Smith.slab([[-.026, .03], [-.034, -.02], [-.022, -.06], [-.03, -.13], [-.044, -.165], [.02, -.18], [.036, -.15], [.026, -.09], [.02, -.05], [.03, .0]], .042, .014, .02, 0, 5), "burl"); Smith.on(g, Smith.slab([[-.044, .0], [.022, -.014], [.022, .002], [-.043, .016]], .046, .006, .006), "satin", Vector3(0, -.168, 0)); Smith.on(g, Smith.slab([[-.026, .024], [.026, .008], [.026, .018], [-.026, .036]], .046, .004, .004), "satin")
	# the barrel: base, fluted shaft, capital
	Smith.on(n, Smith.slab([[.166, -.03], [.166, .13], [.2, .132], [.2, -.036]], .054, .005, .005), "cast"); Smith.on(n, Smith.turn([[0, .036], [.012, .038], [.022, .034], [.03, .035], [.04, .0295]], 44, .002), "satin", Vector3(0, .085, .196)); Smith.on(n, Smith.turn([[0, .0255], [.23, .0245]], 44), "gunblue", Vector3(0, .085, .23))
	Smith.ringof(n, 16, .0262, .345, Smith.slab([[-.1, -.002], [.1, -.002], [.1, .0024], [-.1, .0024]], .0056, .0022, .002, 0, 4), "gunblue", .085); Smith.on(n, Smith.turn([[0, .025], [.008, .029], [.016, .027], [.03, .036], [.044, .036], [.046, .034], [.07, .034], [.076, .031], [.076, .016], [.03, .015], [.03, 0]], 44, .0016), "satin", Vector3(0, .085, .452))
	Smith.on(n, Smith.slab([[.2, -.02], [.4, .024], [.5, .04], [.5, .056], [.2, .056]], .026, .006, .006), "park"); Smith.on(n, Smith.slab([[.215, -.004], [.39, .034], [.215, .034]], .029, .0015, .006), "cast"); Smith.on(n, Smith.turn([[0, .008], [.24, .007], [.246, .0]], 24), "satin", Vector3(0, .04, .24))
	Smith.on(n, Smith.slab([[0, 0], [.32, 0], [.32, .008], [0, .01]], .014, .002, .002), "park", Vector3(0, .1185, .18))
	for i in 7:
		Smith.on(n, Smith.slab([[0, 0], [.026, 0], [.022, .008], [.004, .008]], .011, .0015, .001), "satin", Vector3(0, .127, .2 + i * .034))
	Smith.on(n, Smith.slab([[0, 0], [.04, 0], [.034, .026], [.026, .03]], .007, .002, .002), "satin", Vector3(0, .127, .458))
	Smith.on(n, Forge.ball(.0036, Vector3.ONE, 10), "l_white", Vector3(0, .153, .487))
	var c := Forge.hub(n, "Drum", Vector3(0, .045, .08)); Smith.on(c, Smith.turn([[-.07, 0], [-.07, .047], [-.058, .056], [.04, .056], [.07, .045], [.07, 0]], 60, .003), "park"); Smith.on(c, Smith.turn([[-.03, .0562], [-.03, .058], [-.018, .058], [-.018, .0562]], 60, .0006), "satin"); Smith.on(c, Smith.turn([[.066, 0], [.07, .016], [.082, .014], [.082, 0]], 30, .001), "satin")
	var fl := Forge.vase([[-.03, .001], [-.012, .0125], [.04, .0155], [.074, .013]], 14, 20, 1.3); var cup := Smith.turn([[-.077, 0], [-.077, .0135], [-.072, .0138], [-.068, .0128], [-.066, .0128]], 22, .0006); var bore := Smith.turn([[.0705, .0105], [.0705, 0]], 20, 0)
	for i in 6:
		var a := i * TAU / 6
		Smith.on(c, fl, "gunblue", Vector3(cos(a) * .0385, sin(a) * .0385, 0), Vector3(0, 0, a))
		Smith.on(c, cup, "cartridge", Vector3(cos(a + .52) * .035, sin(a + .52) * .035, 0))
		Smith.on(c, Smith.turn([[-.0775, .0055], [-.0775, 0]], 14, 0), "satin", Vector3(cos(a + .52) * .035, sin(a + .52) * .035, 0))
		Smith.on(c, bore, "ink", Vector3(cos(a + .52) * .033, sin(a + .52) * .033, 0))
	var h := Forge.hub(n, "Hammer", Vector3(0, .085, -.065)); Smith.on(h, Smith.slab([[-.012, -.03], [.016, -.03], [.012, .02], [-.012, .04], [-.022, .032], [-.01, .012]], .012, .003, .004), "satin"); Smith.on(h, Smith.turn([[-.026, 0], [-.026, .0125], [-.018, .014], [-.014, .0125], [-.012, .0105], [.012, .0105], [.014, .0125], [.018, .014], [.026, .0125], [.026, 0]], 28, .001), "burl", Vector3(0, .04, -.02), Vector3(.5, 0, 0)); Smith.on(h, Forge.ring(.0126, .0016, 28), "satin", Vector3(0, .046, -.0085), Vector3(.5, 0, 0))
	Smith.trigger(n, -.032, .07, "satin", "satin", 1.05); Smith.screws(n, .005, .0245, [[.1, .114], [.02, -.023], [.13, -.023]], "satin"); Smith.text(n, ".44 MAGNUM", .012, "stencil", Vector3(.0142, .0125, .29)); Smith.text(n, "SERIAL 0044817", .007, "stencil", Vector3(-.0142, .0145, .29), -1); n.set_meta("tip", .55); n.scale = Vector3.ONE * 1.25
# ---------------------------------------------------------------- automatics
## Rattler: scrap yard, snake skin, and a tail that really does shake.
static func rattler(n: Node3D) -> void:
	Smith.on(n, Smith.turn([[-.2, 0], [-.2, .03], [-.19, .035], [.19, .035], [.2, .03], [.2, 0]], 36, .003), "park", Vector3(0, .035, 0)); Smith.on(n, Smith.turn([[-.13, .0355], [-.13, .039], [-.115, .039], [-.115, .0355]], 36, .001), "cast", Vector3(0, .035, 0)); Smith.on(n, Smith.turn([[.13, .0355], [.13, .039], [.145, .039], [.145, .0355]], 36, .001), "cast", Vector3(0, .035, 0))
	Smith.on(n, Smith.slab([[-.13, .02], [-.12, -.036], [.14, -.036], [.17, -.01], [.17, .02]], .044, .006, .008), "cast"); Smith.on(n, Smith.bar(.004, .016, .12, .001), "ink", Vector3(.0345, .038, .03)); Smith.two(n, Smith.slab([[-.1, -.028], [.1, -.028], [.12, .0], [-.09, .0]], .003, .0012, .006), "park", .0225, 0, 0); Smith.screws(n, .0045, .0235, [[-.09, -.014], [.0, -.014], [.1, -.014]])
	Smith.barrel(n, .0125, .25, "park", Vector3(0, .035, .2), 0, .6)
	Smith.on(n, Smith.turn([[0, .022], [.17, .022], [.17, .018], [0, .018]], 32, .001), "park", Vector3(0, .035, .2))
	for i in 6:
		for a in 6:
			Smith.on(n, Smith.once("rh", func() -> Mesh: return Smith.bar(.009, .003, .014, .0008, .004)), "ink", Vector3(cos(a * PI / 3 + i * .5) * .0212, .035 + sin(a * PI / 3 + i * .5) * .0212, .217 + i * .025), Vector3(0, 0, a * PI / 3 + i * .5 - PI / 2))
	Smith.on(n, Smith.turn([[0, .014], [.01, .018], [.045, .018], [.05, .015], [.05, .0075], [.02, .007]], 30, .0015), "satin", Vector3(0, .035, .41))
	for i in 3:
		Smith.two(n, Smith.bar(.002, .014, .0055, .0008), "ink", .0178, .035, .427 + i * .0095)
	Smith.handle(n, Vector3(0, -.03, -.05), "park", "grip", .034, .115, .2)
	# magazine, taped to its twin
	var mg := Smith.slab([[-.024, 0], [-.024, -.12], [-.012, -.24], [.034, -.245], [.024, -.12], [.024, 0]], .024, .004, .004)
	Smith.on(n, mg, "cast", Vector3(-.012, -.03, .12))
	Smith.on(n, Smith.slab([[-.028, 0], [.028, 0], [.028, .05], [-.028, .05]], .038, .004, .004), "cast", Vector3(0, -.075, .12))
	Smith.on(n, mg, "park", Vector3(.0145, -.33, .13), Vector3(PI, 0, 0))
	for i in 5:
		Smith.on(n, Smith.slab([[-.032, 0], [.034, 0], [.034, .012], [-.032, .012]], .056, .004, .006), "grip" if i == 2 else "grip", Vector3(.001, -.2 + i * .011, .122), Vector3(.08, 0, .03 * (i % 2)))
	for i in 3:
		Smith.on(n, Smith.turn([[-.012, 0], [-.012, .0045], [.004, .0045], [.012, .001]], 14, .0006), "cartridge", Vector3(.0145, -.332 - i * .0052, .118 + i * .001))
	# wire stock that ends in the rattle
	for x in [-.022, .022]:
		Smith.on(n, Forge.sweep([Vector3(x, .035, -.17), Vector3(x, .03, -.3), Vector3(x, .022, -.4), Vector3(x * .8, -.06, -.425), Vector3(x * .6, -.1, -.41)], .0052, 12), "satin")
	Smith.on(n, Smith.slab([[-.01, .0], [.008, .0], [.012, -.13], [-.012, -.135]], .05, .006, .008), "polymer", Vector3(0, .03, -.424))
	var b := Forge.hub(n, "Bolt", Vector3(0, .035, .05)); Smith.on(b, Smith.turn([[0, .0065], [.034, .006], [.036, .01], [.05, .012], [.06, .009], [.062, 0]], 24, .0015), "mirror", Vector3(.034, 0, 0), Smith.X); Smith.on(n, Smith.slab([[-.006, 0], [.012, 0], [.006, .026], [0, .026]], .006, .001, .001), "cast", Vector3(0, .066, .17)); Smith.on(n, Smith.slab([[-.01, 0], [.01, 0], [.006, .02], [-.006, .02]], .024, .002, .002), "cast", Vector3(0, .066, -.12)); Smith.trigger(n, -.034, .02, "cast", "satin", .9)
	Smith.text(n, "SMG 9x19", .011, "stencil", Vector3(.0355, .05, -.1)); Smith.text(n, "SAFE  SEMI  AUTO", .0062, "stencil", Vector3(-.0242, -.02, .045), -1); n.set_meta("tip", .46); n.scale = Vector3.ONE * 1.15
## Carbine: the flagship rifle. White ceramic on carbon weave, with a window on the rounds.
static func carbine(n: Node3D) -> void:
	Smith.on(n, Smith.slab([[-.14, .056], [-.12, -.004], [-.06, -.034], [.13, -.034], [.18, -.012], [.5, .004], [.5, .06], [.16, .072], [-.1, .072]], .038, .005, .008), "graphite"); Smith.barrel(n, .0135, .16, "gunblue", Vector3(0, .034, .47), 0, .55)
	for x in [-1, 1]:
		# shells
		Smith.on(n, Smith.slab([[-.125, .058], [-.108, .006], [-.055, -.024], [.03, -.024], [.055, .004], [.12, .006], [.14, .03], [.12, .066], [-.1, .068]], .008, .003, .006), "sand", Vector3(x * .0215, 0, 0)); Smith.on(n, Smith.slab([[.15, -.012], [.24, -.004], [.49, .008], [.495, .026], [.25, .026], [.175, .026]], .009, .003, .005), "sand", Vector3(x * .021, 0, 0)); Smith.on(n, Smith.slab([[.17, .034], [.495, .034], [.49, .056], [.2, .064], [.165, .062]], .008, .003, .004), "weave", Vector3(x * .0205, 0, 0))
		Smith.on(n, Smith.slab([[-.112, .04], [.105, .04], [.1, .047], [-.114, .047]], .0095, .0008, .001), "alert", Vector3(x * .0215, 0, 0)); Smith.on(n, Smith.slab([[.3, .012], [.4, .0148], [.4, .0185], [.3, .0165]], .0105, .0006, .001), "l_orange", Vector3(x * .021, 0, 0)); Smith.on(n, Smith.slab([[.19, .0], [.21, .001], [.2, .02], [.18, .02]], .0105, .0006, .001), "alert", Vector3(x * .021, 0, 0))
	Smith.vents(n, .0246, .048, .225, 7, .036, .022, .008, .0)
	# stock: an open skeleton with a floating cheek rest
	Smith.on(n, Smith.slab([[-.12, .058], [-.41, .05], [-.41, .03], [-.13, .026]], .032, .006, .006), "graphite"); Smith.on(n, Smith.slab([[-.17, .066], [-.36, .064], [-.375, .048], [-.36, .034], [-.19, .032]], .042, .008, .01, 0, 4), "sand"); Smith.on(n, Smith.slab([[-.39, .056], [-.43, .058], [-.445, -.1], [-.41, -.11], [-.395, -.06]], .04, .007, .01), "sand"); Smith.on(n, Smith.slab([[-.13, .004], [-.16, .02], [-.4, -.055], [-.405, -.085]], .02, .005, .006), "graphite"); Smith.on(n, Smith.slab([[-.428, .06], [-.446, .058], [-.462, -.1], [-.443, -.108]], .044, .005, .006), "grip"); Smith.on(n, Smith.slab([[-.2, .056], [-.34, .055], [-.34, .049], [-.2, .049]], .0435, .001, .002), "alert")
	Smith.handle(n, Vector3(0, -.026, -.055), "polymer", "grip", .034, .12, .3); Smith.trigger(n, -.032, .015, "graphite", "alert", .95)
	# magazine with a window
	var mg := Forge.hub(n, "", Vector3(0, -.028, .1))
	Smith.on(mg, Smith.slab([[-.034, .01], [-.03, -.09], [-.006, -.185], [.058, -.17], [.04, -.09], [.036, .01]], .026, .004, .006), "graphite")
	Smith.on(mg, Smith.slab([[-.02, -.02], [-.017, -.09], [.002, -.155], [.028, -.149], [.012, -.09], [.01, -.02]], .0275, .001, .006), "ink")
	for i in 11:
		var y := -.026 - i * .0118
		Smith.on(mg, Smith.turn([[-.015, 0], [-.015, .0048], [.002, .0048], [.006, .0034], [.014, .0006]], 12, .0006), "cartridge", Vector3(0, y, -.005 + .11 * pow(i / 11.0, 2) * .22), Vector3(-.03 - i * .02, 0, 0), Vector3(3.05, 1, 1))
	Smith.on(mg, Smith.slab([[-.01, 0], [.06, .014], [.058, .024], [-.012, .008]], .032, .004, .004), "alert", Vector3(0, -.19, .0))
	Smith.rail(n, .069, -.09, .5); Smith.holo(n, Vector3(0, .078, .03), "graphite", "l_orange", Color(1, .55, .25), 1.15)
	Smith.on(n, Smith.turn([[0, .0145], [0, .02], [.012, .021], [.075, .021], [.085, .017], [.085, .009], [.03, .008]], 8, .0015), "gunblue", Vector3(0, .034, .605))
	for i in 4:
		Smith.two(n, Smith.slab([[-.004, -.01], [.002, -.01], [.006, .01], [0, .01]], .004, .001, .001), "ink", .0192, .034, .622 + i * .0135)
	Smith.on(n, Smith.slab([[.42, .0], [.5, .0], [.52, -.014], [.5, -.034], [.43, -.034], [.41, -.018]], .026, .005, .006), "graphite"); Smith.on(n, Forge.ball(.0085, Vector3(1, 1, .4), 18), "l_white", Vector3(0, -.018, .513)); Smith.screws(n, .0034, .0256, [[-.085, .02], [-.04, -.01], [.11, .02], [.47, .017]]); Smith.screws(n, .0034, .0246, [[.185, .05], [.485, .045]])
	var b := Forge.hub(n, "Bolt", Vector3(.027, .045, .02)); Smith.on(n, Smith.slab([[-.03, .024], [.075, .024], [.07, .06], [-.025, .06]], .0095, .001, .004), "ink", Vector3(.0214, 0, 0)); Smith.on(b, Smith.bar(.004, .026, .07, .0015), "mirror", Vector3(0, -.003, .0)); Smith.on(b, Smith.slab([[-.012, -.005], [.01, -.005], [.004, .005], [-.012, .005]], .018, .002, .002), "alert", Vector3(.009, .0, -.02))
	Smith.text(n, "K-4 CARBINE", .011, "graphite", Vector3(-.0258, .022, .035), -1); Smith.text(n, "04", .024, "alert", Vector3(.0258, .0, -.075)); Smith.text(n, "FIRE  /  SAFE", .0045, "graphite", Vector3(-.0258, -.008, -.03), -1); Smith.text(n, "NOT A TOY", .006, "graphite", Vector3(.0256, .001, .28)); n.set_meta("tip", .69); n.scale = Vector3.ONE * 1.08
## Ripsaw: site machinery with the safety certificate torn off.
static func ripsaw(n: Node3D) -> void:
	Smith.on(n, Smith.slab([[-.28, .06], [-.28, -.04], [-.22, -.075], [-.1, -.03], [.2, -.035], [.36, -.05], [.42, -.02], [.42, .045], [.3, .075], [-.1, .09]], .06, .008, .012), "cast")
	for x in [-1, 1]:
		Smith.on(n, Smith.slab([[-.27, .055], [-.27, -.028], [-.215, -.058], [-.1, -.018], [-.06, .0], [-.085, .05], [-.11, .075]], .014, .004, .01), "slate", Vector3(x * .032, 0, 0)); Smith.on(n, Smith.slab([[-.03, -.022], [.19, -.026], [.33, -.04], [.4, -.014], [.4, .036], [.29, .064], [.0, .072], [-.05, .05]], .014, .004, .012), "slate", Vector3(x * .032, 0, 0)); Smith.on(n, Smith.slab([[.12, -.017], [.32, -.028], [.375, -.008], [.375, .006], [.12, .008]], .0155, .001, .003), "hazard", Vector3(x * .032, 0, 0))
		# fork arms and rams
		Smith.on(n, Smith.slab([[.33, -.02], [.62, .012], [.66, .035], [.62, .058], [.33, .06]], .012, .003, .012), "satin", Vector3(x * .052, 0, 0)); Smith.on(n, Smith.slab([[.4, .0], [.56, .02], [.56, .046], [.4, .044]], .0135, .002, .01), "ink", Vector3(x * .052, 0, 0)); Smith.on(n, Smith.turn([[-.008, 0], [-.008, .024], [.004, .024], [.008, .017], [.008, 0]], 6, .002), "slate", Vector3(x * .061, .035, .6), Vector3(0, PI / 2 * x, 0))
		Smith.on(n, Smith.turn([[0, 0], [0, .012], [.13, .012], [.134, .009], [.134, 0]], 24, .0015), "graphite", Vector3(x * .058, .078, .24), Vector3(.12, 0, 0)); Smith.on(n, Smith.turn([[0, .0062], [.16, .0062]], 20), "mirror", Vector3(x * .058, .064, .36), Vector3(.12, 0, 0)); Smith.on(n, Smith.turn([[-.008, 0], [-.008, .0115], [.008, .0115], [.008, 0]], 20, .0015), "satin", Vector3(x * .058, .046, .525), Smith.X); Smith.cable(n, [Vector3(x * .058, .084, .235), Vector3(x * .07, .1, .13), Vector3(x * .045, .03, .06)], .0062, "polymer")
	Smith.screws(n, .0062, .0385, [[-.25, .035], [-.25, -.02], [-.125, .055], [-.09, .0], [.0, .05], [.05, -.012], [.27, .04], [.385, .02]])
	var b := Forge.hub(n, "Blade", Vector3(0, .035, .6)); Smith.on(b, Smith.slab(Forge.disc_outline(.15, 24, .026, .14), .006, .0018, 0), "sawsteel"); Smith.on(b, Smith.turn([[-.0036, 0], [-.0036, .128], [-.0031, .132]], 60, .0004), "sawsteel", Vector3(), Smith.X); Smith.on(b, Smith.turn([[.0031, .132], [.0036, .128], [.0036, 0]], 60, .0004), "sawsteel", Vector3(), Smith.X)
	for i in 6:
		var a := i * TAU / 6
		Smith.on(b, Smith.slab([[-.012, -.016], [.014, -.01], [.01, .018], [-.014, .012]], .0085, .0008, .008), "ink", Vector3(0, sin(a) * .088, cos(a) * .088), Vector3(-a, 0, 0))
	Smith.on(b, Smith.turn([[-.02, 0], [-.02, .026], [-.012, .036], [.012, .036], [.02, .026], [.02, 0]], 36, .002), "satin", Vector3(), Smith.X)
	Smith.on(b, Smith.turn([[-.024, 0], [-.024, .014], [.024, .014], [.024, 0]], 6, .002), "brassy", Vector3(), Smith.X)
	# half guard
	Smith.on(n, Smith.slab([[-.17, .03], [-.16, .1], [-.11, .16], [-.03, .19], [.04, .185], [.045, .172], [-.028, .176], [-.1, .148], [-.146, .096], [-.155, .03]], .05, .003, .008), "slate", Vector3(0, .035, .6)); Smith.on(n, Smith.slab([[-.14, .115], [-.09, .163], [-.082, .156], [-.13, .108]], .052, .001, .001), "hazard", Vector3(0, .035, .6))
	# blade stack in an armoured cage
	var k := Forge.hub(n, "Stack", Vector3(0, .13, .02))
	var disc := Smith.slab(Forge.disc_outline(.072, 20, .014, .1), .006, .0015, 0)
	for i in 6:
		Smith.on(k, disc, "sawsteel", Vector3(-.032 + i * .013, 0, 0), Vector3(i * .1, 0, 0))
	Smith.on(k, Smith.turn([[-.042, 0], [-.042, .02], [.042, .02], [.042, 0]], 6, .002), "brassy", Vector3(), Smith.X)
	for x in [-1, 1]:
		Smith.on(n, Smith.slab([[-.105, -.055], [.105, -.055], [.1, .0], [.06, .072], [.045, .072], [.08, .0], [.075, -.036], [-.075, -.036], [-.08, .0], [-.045, .072], [-.06, .072], [-.1, .0]], .009, .003, .004), "slate", Vector3(x * .05, .13, .02))
	Smith.on(n, Smith.slab([[-.064, .07], [.064, .07], [.05, .092], [-.05, .092]], .11, .004, .006), "slate", Vector3(0, .13, .02)); Smith.on(n, Smith.slab([[-.09, -.03], [.09, -.03], [.09, .0], [.055, .068], [-.055, .068], [-.09, .0]], .088, .003, .004), Forge.glass(Color(1, .55, .15), .14), Vector3(0, .13, .02))
	Smith.on(n, Forge.sweep([Vector3(0, .08, -.22), Vector3(0, .15, -.2), Vector3(0, .165, -.13), Vector3(0, .12, -.085)], .012, 16), "polymer"); Smith.handle(n, Vector3(0, -.03, -.045), "polymer", "grip", .04, .125, .24); Smith.handle(n, Vector3(0, -.05, .32), "polymer", "grip", .034, .1, -.05); Smith.trigger(n, -.032, .02, "cast", "slate")
	# engine: finned block, exhaust, pull cord
	for i in 8:
		Smith.on(n, Smith.bar(.086, .075, .004, .0015, .006), "satin", Vector3(0, .012, -.3 - i * .0095))
	Smith.on(n, Smith.bar(.066, .06, .08, .004), "cast", Vector3(0, .012, -.33))
	Smith.on(n, Forge.sweep([Vector3(.035, .03, -.33), Vector3(.062, .045, -.34), Vector3(.066, .06, -.41)], .011, 16), "soot")
	Smith.on(n, Smith.turn([[0, .0], [0, .024], [.012, .028], [.016, .024], [.016, 0]], 30, .002), "cast", Vector3(-.044, .012, -.335), -Smith.X)
	Smith.on(n, Smith.bar(.012, .01, .036, .004, .004), "alert", Vector3(-.066, .012, -.335))
	Smith.text(n, "DANGER", .026, "ink", Vector3(.0394, .005, .17)); Smith.text(n, "KEEP FINGERS", .014, "ink", Vector3(-.0394, .028, .16), -1); n.set_meta("tip", .78)
## Grinder: six barrels, a finned motor, a drum of brass and a grin painted on the side.
static func grinder(n: Node3D) -> void:
	var s := Forge.hub(n, "Spin", Vector3(0, 0, .2)); var hot: StandardMaterial3D = Forge.mat("steel").duplicate(); hot.emission_enabled = true; hot.emission = Color(1, .12, .01); hot.emission_energy_multiplier = 0; hot.albedo_color = Color(.34, .36, .4)
	var tube := Smith.turn([[0, 0], [0, .021], [.36, .021], [.365, .0185], [.5, .0185], [.505, .025], [.56, .025], [.575, .0275], [.6, .0275], [.6, .014], [.45, .013], [.45, 0]], 26, .0015)
	for i in 6:
		var a := i * TAU / 6
		Forge.put(s, tube, hot, Vector3(cos(a) * .062, sin(a) * .062, 0), Vector3(), "Hot%d" % i)
		for k in 4:
			Smith.on(s, Smith.once("gs", func() -> Mesh: return Smith.bar(.0045, .004, .05, .001, .002)), "ink", Vector3(cos(a) * .0815, sin(a) * .0815, .11 + k * .07 + .05 * float(k > 1)), Vector3(0, 0, a - PI / 2))
	for z in [.05, .285, .5]:
		Smith.on(s, Smith.turn([[-.018, .02], [-.018, .086], [-.01, .097], [.01, .097], [.018, .086], [.018, .02]], 48, .002), "cast", Vector3(0, 0, z))
		Smith.on(s, Smith.turn([[-.004, .0972], [-.004, .0995], [.004, .0995], [.004, .0972]], 48, .0006), "cast" if z > .4 else "park", Vector3(0, 0, z))
		for i in 6:
			var a := (i + .5) * TAU / 6
			Smith.on(s, Smith.once("gb", func() -> Mesh: return Smith.turn([[0, .0075], [.005, .0075], [.007, .005], [.007, 0]], 6, .0006)), "satin", Vector3(cos(a) * .074, sin(a) * .074, z + .017))
	Smith.on(s, Smith.turn([[0, .016], [.6, .016], [.61, .01], [.612, 0]], 24), "park")
	Smith.on(n, Smith.turn([[-.2, 0], [-.2, .05], [-.185, .085], [-.16, .1], [-.02, .112], [.0, .13], [.11, .13], [.13, .118], [.2, .118], [.205, .112], [.205, .1]], 56, .004), "drab"); Smith.on(n, Smith.turn([[.05, .1305], [.05, .134], [.075, .134], [.075, .1305]], 56, .0012), "cast")
	Smith.ringof(n, 20, .108, -.085, Smith.slab([[-.065, -.008], [.055, -.004], [.055, .014], [-.05, .012], [-.065, .002]], .006, .0018, .003), "cast"); Smith.on(n, Smith.turn([[-.24, 0], [-.24, .03], [-.225, .045], [-.2, .05]], 40, .003), "cast"); Smith.gem(n, .014, Vector3(0, 0, -.24), "l_red", "satin", Vector3(PI, 0, 0))
	# drive motor and its cables
	Smith.on(n, Smith.turn([[-.07, 0], [-.07, .042], [-.055, .052], [.05, .052], [.06, .04], [.06, .02], [.085, .02], [.085, 0]], 36, .003), "park", Vector3(.1, .1, -.1))
	for i in 5:
		Smith.on(n, Smith.turn([[-.003, .05], [-.003, .06], [.003, .06], [.003, .05]], 36, .001), "satin", Vector3(.1, .1, -.13 + i * .014))
	Smith.cable(n, [Vector3(.1, .1, -.17), Vector3(.09, .07, -.24), Vector3(.03, .02, -.23)], .008, "polymer")
	Smith.cable(n, [Vector3(.125, .115, -.165), Vector3(.14, .06, -.22), Vector3(.09, -.05, -.16)], .006, "polymer")
	# ammo box with a feed chute
	Smith.on(n, Smith.slab([[-.13, -.19], [.09, -.19], [.105, -.17], [.105, -.01], [-.145, -.01], [-.145, -.17]], .15, .012, .014), "drab", Vector3(-.2, .0, 0))
	Smith.on(n, Smith.slab([[-.11, -.165], [.07, -.165], [.08, -.15], [.08, -.04], [-.12, -.04], [-.12, -.15]], .156, .003, .012, .002), "cast", Vector3(-.2, .0, 0))
	Smith.on(n, Smith.slab([[-.15, -.012], [.11, -.012], [.11, .008], [-.15, .008]], .16, .005, .005), "cast", Vector3(-.2, 0, 0))
	for z in [-.1, .06]:
		Smith.on(n, Smith.bar(.008, .035, .022, .002, .004), "satin", Vector3(-.281, -.012, z))
	for i in 4:
		Smith.on(n, Smith.bar(.004, .1, .012, .0015, .004), "drab", Vector3(-.2785, -.1, -.08 + i * .04))
	Smith.text(n, "4000 RDS", .02, "stencil", Vector3(-.2815, -.165, -.02), -1)
	var belt := Forge.hub(n, "Belt")
	var rd := Smith.turn([[-.04, 0], [-.04, .0092], [-.037, .0092], [-.036, .008], [-.034, .0088], [.012, .0088], [.02, .0058], [.024, .0056], [.042, .001]], 16, .0006)
	for i in 13:
		var t := i / 12.0
		var at := Vector3(-.2, .02, 0).lerp(Vector3(-.085, .07, 0), t) + Vector3(0, .05 * sin(t * PI), 0)
		Smith.on(belt, rd, "cartridge", at)
		Smith.on(belt, Smith.bar(.012, .021, .008, .001, .002), "satin", at + Vector3(0, 0, -.012), Vector3(0, 0, -.4 + t))
		Smith.on(belt, Smith.bar(.012, .021, .006, .001, .002), "satin", at + Vector3(0, 0, .006), Vector3(0, 0, -.4 + t))
	# carry handle, spade grip
	for z in [-.12, .07]:
		Smith.on(n, Smith.slab([[-.018, 0], [.018, 0], [.01, .1], [-.01, .1]], .026, .005, .004), "cast", Vector3(0, .11, z))
	Smith.on(n, Forge.sweep([Vector3(0, .2, -.14), Vector3(0, .214, -.1), Vector3(0, .216, .05), Vector3(0, .202, .09)], .0165, 20), "grip")
	for z in [-.135, .085]:
		Smith.on(n, Smith.turn([[-.008, 0], [-.008, .021], [.008, .021], [.008, 0]], 24, .002), "park", Vector3(0, .204, z))
	Smith.on(n, Smith.bar(.012, .012, .024, .002), "polymer", Vector3(0, .232, .03))
	n.set_meta("tip", .84)
# ---------------------------------------------------------------- explosives
## Thumper: a gentleman's elephant gun that fires bombs. Oxblood leather, bronze and engraved steel.
static func thumper(n: Node3D) -> void:
	Smith.on(n, Smith.slab([[-.1, .046], [-.2, .024], [-.32, .02], [-.4, .02], [-.412, -.11], [-.385, -.122], [-.3, -.085], [-.24, -.05], [-.1, -.045]], .046, .018, .024, 0, 5), "polymer"); Smith.on(n, Smith.slab([[-.392, .024], [-.41, .022], [-.424, -.115], [-.405, -.126]], .05, .006, .006), "park"); Smith.on(n, Smith.slab([[-.408, .018], [-.43, .016], [-.442, -.112], [-.42, -.12]], .046, .009, .01), "grip")
	Smith.on(n, Smith.slab([[-.3, .025], [-.385, .024], [-.395, -.075], [-.375, -.09], [-.31, -.06]], .052, .006, .012), "grip")
	for i in 4:
		Smith.on(n, Smith.turn([[-.02, 0], [-.02, .0145], [.0, .0145], [.012, .006], [.014, 0]], 18, .0015), "cartridge", Vector3(.031, -.03, -.374 + i * .0225), Smith.UP)
	for i in 4:
		Smith.on(n, Smith.bar(.008, .014, .024, .002, .004), "polymer", Vector3(.041, -.036, -.374 + i * .0225))
	Smith.on(n, Smith.slab([[-.115, .055], [-.125, .0], [-.115, -.05], [.03, -.062], [.09, -.054], [.09, -.018], [.034, -.002], [.024, .058], [-.08, .066]], .056, .007, .01), "park"); Smith.on(n, Smith.slab([[-.1, .044], [-.108, .0], [-.098, -.038], [.02, -.048], [.022, .0], [.014, .046]], .0605, .002, .012), "cast"); Smith.screws(n, .0055, .029, [[.06, -.036], [-.108, .05]], "satin")
	Smith.handle(n, Vector3(0, -.046, -.07), "polymer", "grip", .04, .105, .42); Smith.on(n, Forge.sweep([Vector3(0, -.055, -.02), Vector3(0, -.1, -.004), Vector3(0, -.108, .03), Vector3(0, -.09, .058), Vector3(0, -.055, .066)], .0062, 14, 40), "satin"); Smith.trigger(n, -.052, .02, "satin", "satin", .8)
	var b := Forge.hub(n, "Barrel", Vector3(0, -.03, .08)); Smith.on(b, Smith.turn([[-.055, .045], [-.055, .064], [-.04, .068], [.02, .068], [.03, .062], [.2, .058], [.21, .062], [.23, .062], [.24, .058], [.29, .058], [.3, .07], [.345, .072], [.352, .068], [.352, .052], [.33, .048], [0, .046], [-.055, .046]], 60, .003), "park", Vector3(0, .055, 0))
	for i in 8:
		var a := i * TAU / 8
		Smith.on(b, Smith.once("rif", func() -> Mesh: return Smith.bar(.012, .004, .2, .001)), "park", Vector3(cos(a) * .0452, .055 + sin(a) * .0452, .235), Vector3(0, 0, a + PI / 2)) # rifling you can see
	for q in [[-.036, .0684], [.206, .0624]]:
		Smith.on(b, Smith.turn([[0, q[1]], [0, q[1] + .0035], [.018, q[1] + .0035], [.018, q[1]]], 56, .001), "cast", Vector3(0, .055, q[0]))
	Smith.on(b, Smith.turn([[.306, .0712], [.309, .0742], [.336, .075], [.339, .0722]], 56, .001), "cast", Vector3(0, .055, 0))
	Smith.on(b, Smith.beam([[-.03, .0], [-.02, -.018], [.02, -.018], [.03, .0], [.034, .022], [-.034, .022]], .16, .006, .008), "polymer", Vector3(0, -.022, .045))
	for i in 7:
		Smith.on(b, Smith.beam([[-.0325, .0], [-.0215, -.0205], [.0215, -.0205], [.0325, .0], [.036, .02], [-.036, .02]], .014, .005, .008), "grip", Vector3(0, -.022, .062 + i * .0175))
	for z in [.05, .195]:
		Smith.on(b, Smith.beam([[-.033, .0], [-.022, -.021], [.022, -.021], [.033, .0], [.037, .022], [-.037, .022]], .008, .002, .008), "satin", Vector3(0, -.022, z))
	# flip-up quadrant sight
	Smith.on(b, Smith.slab([[0, 0], [.05, 0], [.046, .01], [.004, .01]], .03, .003, .003), "park", Vector3(0, .117, .05))
	for x in [-1, 1]:
		Smith.on(b, Smith.bar(.004, .066, .008, .0015), "park", Vector3(x * .015, .155, .06))
	for i in 5:
		Smith.on(b, Smith.bar(.03, .0022 if i < 4 else .006, .005, .0008), "park", Vector3(0, .134 + i * .0125, .06))
	Smith.on(b, Smith.slab([[0, 0], [.03, 0], [.02, .03], [.012, .034]], .008, .002, .003), "satin", Vector3(0, .124, .305))
	Smith.on(b, Forge.ball(.0045, Vector3.ONE, 14), "l_white", Vector3(0, .16, .318))
	var sh := Forge.hub(b, "Shell", Vector3(0, .055, -.05)); Smith.on(sh, Smith.turn([[-.012, 0], [-.012, .047], [-.005, .047], [-.004, .043], [.0, .0435], [.055, .0435], [.058, .041]], 44, .0012), "cartridge"); Smith.on(sh, Smith.turn([[.05, .042], [.075, .038], [.1, .02], [.11, 0]], 40, .004), "olivedrab"); Smith.on(sh, Smith.turn([[-.0125, .012], [-.0145, .011], [-.0145, 0]], 24, .001), "coppery"); Smith.text(sh, "HE 40x46 MM  LOT 117", .0058, "ink", Vector3(0, .0432, .026), 0)
	Smith.on(n, Smith.turn([[-.036, 0], [-.036, .013], [-.03, .017], [.03, .017], [.036, .013], [.036, 0]], 30, .002), "satin", Vector3(0, -.03, .08), Smith.X); var l := Forge.hub(n, "Lever", Vector3(0, .062, -.04)); Smith.on(l, Smith.slab([[-.07, .0], [.02, .0], [.024, .008], [-.02, .012], [-.06, .016], [-.074, .01]], .013, .003, .005), "satin"); Smith.on(l, Smith.turn([[-.002, 0], [-.002, .0115], [.013, .0115], [.013, 0]], 24, .0015), "park", Vector3(0, .0, 0), Smith.UP)
	Smith.text(n, "40 MM", .016, "stencil", Vector3(.0306, -.026, -.05)); Smith.text(n, "40 MM", .016, "stencil", Vector3(-.0306, -.026, -.02), -1); n.set_meta("tip", .44); n.scale = Vector3.ONE * 1.12
## Rainmaker: a storm-chaser's cannon. Verdigris, lightning rods and a barometer that only reads "worse".
static func rainmaker(n: Node3D) -> void:
	Smith.on(n, Smith.turn([[-.02, .06], [-.02, .088], [0, .1], [.045, .1], [.06, .086], [.33, .08], [.345, .096], [.385, .096], [.4, .09], [.45, .112], [.475, .13], [.488, .131], [.492, .124], [.46, .1], [.38, .075], [.05, .07]], 64, .004), "drab", Vector3(0, .04, .16))
	for i in 8:
		var a := (i + .5) * TAU / 8
		Smith.on(n, Smith.once("rmr", func() -> Mesh: return Smith.slab([[-.12, 0], [.12, 0], [.128, .012], [.11, .02], [-.11, .02], [-.128, .012]], .013, .004, .005)), "park", Vector3(cos(a) * .08, .04 + sin(a) * .08, .355), Vector3(0, 0, a - PI / 2))
		Smith.on(n, Smith.once("rmt", func() -> Mesh: return Smith.bar(.02, .004, .2, .0012, .002)), "ink", Vector3(cos(a + PI / 8) * .0835, .04 + sin(a + PI / 8) * .0835, .35), Vector3(0, 0, a + PI / 8 - PI / 2))
	for z in [.17, .52]:
		Smith.on(n, Smith.turn([[0, .1], [0, .1045], [.026, .1045], [.026, .1]], 60, .0014), "cast", Vector3(0, .04, z))
	Smith.on(n, Smith.turn([[0, .0], [0, .074]], 48, 0), "ink", Vector3(0, .04, .5))
	var d := Forge.hub(n, "Drum", Vector3(0, .02, .04)); Smith.on(d, Smith.turn([[-.1, 0], [-.1, .104], [-.088, .122], [.086, .122], [.1, .108], [.1, 0]], 60, .004), "park"); Smith.on(d, Smith.turn([[-.03, .1222], [-.03, .1255], [.03, .1255], [.03, .1222]], 60, .0012), "cast"); Smith.on(d, Smith.turn([[-.12, 0], [-.12, .016], [-.1, .022]], 6, .002), "satin")
	for i in 5:
		var a := i * TAU / 5
		var at := Vector3(cos(a) * .074, sin(a) * .074, 0)
		Smith.on(d, Smith.turn([[-.116, 0], [-.116, .034], [-.108, .036], [-.1, .036]], 34, .0014), "cartridge", at)
		Smith.on(d, Smith.turn([[-.1185, 0], [-.1185, .011], [-.115, .012]], 20, .001), "l_white", at)
		Smith.on(d, Forge.vase([[-.075, .001], [-.055, .02], [.05, .022], [.072, .001]], 18, 24), "ink", Vector3(cos(a + .63) * .112, sin(a + .63) * .112, 0))
		Smith.text(d, "%d" % (i + 1), .02, "satin", Vector3(cos(a) * .1218, sin(a) * .1218, .062), 0)
	Smith.on(n, Smith.slab([[-.07, .13], [.18, .13], [.18, .15], [-.05, .15], [-.085, .12], [-.085, .06], [-.07, .06]], .04, .006, .008), "drab"); Smith.on(n, Smith.slab([[-.085, .07], [-.115, .06], [-.115, -.06], [-.07, -.085], [.16, -.1], [.17, -.085], [-.06, -.068], [-.085, -.05]], .05, .006, .008), "drab")
	Smith.on(n, Smith.slab([[-.1, .06], [-.2, .046], [-.34, .05], [-.4, .07], [-.42, -.07], [-.37, -.085], [-.25, -.03], [-.1, -.035]], .046, .016, .02, 0, 5), "polymer"); Smith.on(n, Smith.slab([[-.392, .074], [-.41, .076], [-.434, -.07], [-.412, -.084]], .052, .006, .006), "park"); Smith.on(n, Smith.slab([[-.17, .055], [-.2, .052], [-.205, -.028], [-.17, -.034]], .05, .004, .006), "cast"); Smith.handle(n, Vector3(0, -.06, -.075), "polymer", "park", .04, .115, .36); Smith.trigger(n, -.07, .0, "satin", "satin")
	# the barometer
	Smith.on(n, Smith.turn([[0, 0], [0, .032], [.014, .032], [.018, .028], [.015, .0265]], 40, .0016), "satin", Vector3(.022, .1, -.04), Smith.X)
	Smith.on(n, Smith.turn([[0, .027], [.0006, 0]], 36), "stencil", Vector3(.036, .1, -.04), Smith.X)
	for i in 9:
		var a := -.7 + i * .57
		Smith.on(n, Smith.bar(.001, .006, .0012, .0002), "ink", Vector3(.0372, .1 + sin(a) * .022, -.04 + cos(a) * .022), Vector3(-a + PI / 2, 0, 0))
	Smith.on(n, Smith.slab([[-.004, -.0014], [.02, 0], [-.004, .0014]], .001, .0002, 0), "l_red", Vector3(.0378, .1, -.04), Vector3(.6, 0, 0))
	Smith.on(n, Smith.turn([[0, .0265], [.003, .02], [.005, 0]], 30), Forge.glass(Color(.7, .95, 1), .1), Vector3(.0365, .1, -.04), Smith.X)
	var r := Forge.hub(n, "Sight", Vector3(.0, .15, .1)); Smith.on(r, Smith.slab([[-.012, 0], [.02, 0], [.014, .09], [-.004, .09]], .034, .004, .004), "park"); Smith.on(r, Smith.bar(.022, .06, .03, .002, .006), "ink", Vector3(0, .05, .004)); Smith.on(r, Forge.ring(.022, .0045, 34), "satin", Vector3(0, .108, .005)); Smith.on(r, Smith.turn([[0, .021], [.001, 0]], 30), Forge.glass(Color(.2, .9, 1), .2), Vector3(0, .108, .005)); Smith.on(r, Smith.bar(.0012, .04, .001, .0003), "l_white", Vector3(0, .108, .006)); Smith.on(r, Smith.bar(.04, .0012, .001, .0003), "l_white", Vector3(0, .108, .006))
	Smith.on(n, Smith.turn([[-.08, 0], [-.08, .019], [-.07, .022], [.07, .022], [.08, .019], [.08, 0]], 30, .003), "polymer", Vector3(0, -.085, .33))
	for z in [.25, .41]:
		Smith.on(n, Smith.slab([[-.01, -.022], [.01, -.022], [.014, .03], [-.014, .03]], .026, .004, .005), "satin", Vector3(0, -.075, z))
	Smith.text(n, "81 MM", .024, "stencil", Vector3(0, .1445, .355), 0)
	n.set_meta("tip", .68)
## One sticky mine, spines and all.
static func mine(n: Node3D, k: float) -> void:
	Smith.on(n, Smith.turn([[-.03 * k, 0], [-.03 * k, .048 * k], [-.018 * k, .06 * k], [.004 * k, .06 * k], [.022 * k, .042 * k], [.028 * k, .024 * k], [.028 * k, 0]], 36, .002 * k), "bronze"); Smith.on(n, Smith.turn([[-.012 * k, .0605 * k], [-.012 * k, .063 * k], [-.004 * k, .063 * k], [-.004 * k, .0605 * k]], 36, .0006 * k), "lure"); Smith.on(n, Forge.ball(.019 * k, Vector3(1, 1, .6), 20), "l_pink", Vector3(0, 0, .028 * k)); Smith.on(n, Forge.ring(.022 * k, .004 * k, 28), "gilt", Vector3(0, 0, .027 * k))
	for i in 6:
		var a := i * TAU / 6
		Smith.on(n, Forge.horn(Vector3(cos(a), sin(a), 0) * .045 * k + Vector3(0, 0, .012 * k), Vector3(cos(a), sin(a), 0) * .058 * k + Vector3(0, 0, .018 * k), Vector3(cos(a), sin(a), 0) * .066 * k + Vector3(0, 0, .034 * k), .006 * k), "satin")
# ---------------------------------------------------------------- heavies
## Crematory: a furnace that learned to point. The fire is already lit, look through the grate.
static func crematory(n: Node3D) -> void:
	for x in [-.075, .075]:
		Smith.on(n, Smith.turn([[-.27, 0], [-.27, .02], [-.255, .044], [-.225, .064], [.13, .064], [.165, .048], [.185, .024], [.2, .018], [.235, .018], [.24, .013], [.24, 0]], 52, .003), "drab", Vector3(x, -.07, .02))
		for z in [-.2, -.03, .13]:
			Smith.on(n, Smith.turn([[-.01, .062], [-.01, .0695], [.01, .0695], [.01, .062]], 52, .0016), "satin", Vector3(x, -.07, z))
			Smith.on(n, Smith.bar(.012, .018, .026, .003), "satin", Vector3(x * 1.88, -.07, z))
			Smith.on(n, Smith.turn([[0, .0], [0, .008], [.006, .008], [.006, 0]], 6, .001), "satin", Vector3(x * 1.96, -.07, z), Smith.X * signf(x))
		Smith.on(n, Smith.turn([[0, 0], [0, .012], [.005, .012], [.005, .024], [.013, .024], [.013, 0]], 10, .0016), "alert", Vector3(x, -.07, .25)); Smith.cable(n, [Vector3(x, -.07, .262), Vector3(x * 1.25, -.02, .33), Vector3(x * .75, .02, .39)], .0105, "titan", "satin")
		Smith.text(n, "FLAMMABLE", .02, "stencil", Vector3(x * 1.86, -.082, -.115), 1 if x > 0 else -1)
	# firebox: iron ribs, coals glowing between them
	Smith.on(n, Smith.turn([[-.2, 0], [-.2, .036], [-.185, .046], [.09, .046], [.1, .036], [.1, 0]], 40, .002), "park", Vector3(0, .045, 0))
	for z in [-.2, -.105, -.01, .085]:
		Smith.on(n, Smith.turn([[-.008, .044], [-.008, .056], [.008, .056], [.008, .044]], 12, .002), "cast", Vector3(0, .045, z))
	Smith.ringof(n, 12, .0505, -.055, Smith.bar(.0055, .006, .28, .0015), "cast", .045)
	Smith.on(n, Smith.turn([[-.03, 0], [-.03, .03], [-.012, .056], [0, .057]], 12, .003), "cast", Vector3(0, .045, -.2))
	Smith.on(n, Smith.turn([[.09, .026], [.12, .034], [.36, .034], [.37, .026], [.56, .026]], 36, .003), "cast", Vector3(0, .03, 0))
	for i in 13:
		Smith.on(n, Smith.turn([[-.0035, .03], [-.0035, .058 - .001 * i], [.0035, .058 - .001 * i], [.0035, .03]], 40, .0012), "titan", Vector3(0, .03, .13 + i * .0165))
	# the nozzle: flared shroud, slotted, with a fuel jet inside
	var d := Forge.hub(n, "", Vector3(0, .03, .55)); Smith.on(d, Smith.turn([[-.03, .024], [-.02, .034], [.03, .036], [.05, .046], [.15, .05], [.156, .048], [.156, .041], [.05, .036], [.02, .024], [.02, 0]], 40, .002), "burnt")
	for i in 10:
		var a := i * TAU / 10
		Smith.on(d, Smith.once("fsl", func() -> Mesh: return Smith.bar(.008, .004, .06, .001, .004)), "ink", Vector3(cos(a) * .0475, sin(a) * .0475, .095), Vector3(0, 0, a - PI / 2))
	Smith.on(d, Smith.turn([[.0, .012], [.09, .012], [.1, .007], [.1, 0]], 24, .002), "satin"); Smith.on(d, Smith.turn([[.021, .036], [.022, .012]], 30), "ink")
	Smith.on(d, Smith.slab([[-.02, .036], [.03, .036], [.03, .05], [-.02, .056]], .02, .003, .004), "cast"); Smith.on(d, Smith.slab([[.0, 0], [.02, 0], [.014, .024], [.006, .024]], .006, .001, .001), "cast", Vector3(0, .048, 0))
	Smith.on(n, Forge.sweep([Vector3(0, -.03, .3), Vector3(0, -.065, .45), Vector3(0, -.058, .6), Vector3(0, -.052, .7)], .0068, 12), "titan"); var p := Forge.hub(n, "Pilot", Vector3(0, -.05, .72)); Smith.on(p, Forge.vase([[-.02, .001], [.0, .013], [.03, .008], [.06, .0]], 18, 20), "l_blue"); Smith.on(n, Smith.turn([[-.02, .006], [-.015, .012], [.0, .013], [.0, .009]], 20, .001), "satin", Vector3(0, -.05, .71))
	var v := Forge.hub(n, "Valve", Vector3(0, .115, -.05), Vector3(-PI / 2, 0, 0))
	Smith.on(v, Forge.ring(.045, .0075, 48), "alert")
	for i in 5:
		Smith.on(v, Smith.slab([[-.0045, .008], [.0045, .008], [.003, .043], [-.003, .043]], .007, .002, .002), "alert", Vector3(), Vector3(0, PI / 2, 0) + Vector3(0, 0, 0)).transform = Transform3D(Basis(Vector3(0, 0, 1), i * TAU / 5) * Basis(Vector3.UP, PI / 2), Vector3())
	Smith.on(v, Smith.turn([[-.02, .008], [-.004, .008], [-.004, .013], [.006, .013], [.01, .008], [.01, 0]], 22, .0015), "satin")
	var g := Forge.hub(n, "Needle", Vector3(.062, .085, .05)); Smith.on(n, Smith.turn([[-.016, 0], [-.016, .032], [-.002, .036], [.004, .034], [.004, .029], [.0, .0285]], 40, .0016), "satin", Vector3(.062, .085, .05), Smith.UP); Smith.on(n, Smith.turn([[0, .029], [.0006, 0]], 34), "stencil", Vector3(.062, .0835, .05), Smith.UP); Smith.on(g, Smith.slab([[-.006, -.002], [.024, 0], [-.006, .002]], .0012, .0003, 0), "l_red", Vector3(0, .0022, 0), Vector3(0, 0, PI / 2)); Smith.cable(n, [Vector3(.062, .07, .05), Vector3(.075, .03, .05), Vector3(.075, .0, .03)], .005, "titan", "satin")
	Smith.handle(n, Vector3(0, -.02, -.135), "polymer", "grip", .038, .13, .34); Smith.trigger(n, -.02, -.055, "satin", "satin"); n.set_meta("tip", .74)
## Winter: a white rifle nobody has been able to warm up.
static func winter(n: Node3D) -> void:
	Smith.on(n, Smith.slab([[-.24, .06], [-.25, -.03], [-.1, -.055], [.26, -.045], [.3, .0], [.29, .065], [.1, .09], [-.1, .1]], .066, .012, .016, 0, 4), "park")
	for x in [-1, 1]:
		Smith.on(n, Smith.slab([[-.26, .068], [-.27, .0], [-.2, -.04], [-.09, -.044], [-.05, .0], [-.09, .098], [-.16, .1]], .018, .006, .012, 0, 4), "slate", Vector3(x * .038, 0, 0)); Smith.on(n, Smith.slab([[-.03, -.012], [.24, -.03], [.31, .0], [.3, .03], [.1, .034], [-.01, .03]], .018, .006, .012, 0, 4), "slate", Vector3(x * .038, 0, 0)); Smith.on(n, Smith.slab([[-.03, .046], [.1, .048], [.29, .044], [.26, .074], [.09, .098], [-.06, .1]], .018, .006, .012, 0, 4), "slate", Vector3(x * .036, 0, 0))
		Smith.on(n, Smith.slab([[-.02, .034], [.29, .034], [.29, .042], [-.02, .042]], .012, .001, .003), "cryo", Vector3(x * .036, 0, 0))
		for i in 3:
			Smith.on(n, Smith.slab([[0, 0], [.008, 0], [-.006, .034], [-.014, .034]], .0195, .001, .002), "park", Vector3(x * .038, .055, -.17 + i * .018))
		Smith.on(n, Smith.slab([[.05, -.014], [.2, -.022], [.255, -.004], [.24, .012], [.07, .016]], .0195, .0015, .008, .002), "park", Vector3(x * .038, 0, 0)); Smith.cable(n, [Vector3(x * .03, -.08, .215), Vector3(x * .055, -.055, .27), Vector3(x * .034, .0, .305)], .0072, "park", "satin"); Smith.on(n, Forge.sweep([Vector3(x * .026, -.115, -.1), Vector3(x * .062, -.11, .0), Vector3(x * .062, -.11, .12), Vector3(x * .026, -.115, .22)], .0048, 10, 40), "satin")
	# cryo tank and its screw
	Smith.on(n, Smith.turn([[-.15, 0], [-.15, .036], [-.135, .053], [.135, .053], [.15, .036], [.15, 0]], 44, .003), Forge.glass(Color(.3, .8, 1), .2), Vector3(0, -.08, .06)); var h := Forge.hub(n, "Screw", Vector3(0, -.08, -.07)); Smith.on(h, Forge.coil(.032, .006, .26, 7), "cryo"); Smith.on(h, Smith.turn([[0, .009], [.26, .009]], 20), "satin")
	for z in [-.1, .06, .215]:
		Smith.on(n, Smith.turn([[-.018, .048], [-.018, .06], [-.01, .064], [.01, .064], [.018, .06], [.018, .048]] if z != .06 else [[-.006, .052], [-.006, .058], [.006, .058], [.006, .052]], 44, .0018), "satin", Vector3(0, -.08, z))
		for i in 8:
			var a := i * TAU / 8
			if z != .06: Smith.on(n, Forge.ball(.0036, Vector3.ONE, 10), "park", Vector3(cos(a) * .064, -.08 + sin(a) * .064, z))
	# muzzle: heat lance ringed by petals
	Smith.on(n, Smith.turn([[0, .04], [.02, .042], [.03, .034], [.2, .026], [.21, .03], [.23, .03], [.24, .025], [.32, .022], [.32, .013], [.26, .012], [.26, 0]], 44, .002), "satin", Vector3(0, .03, .29))
	for i in 6:
		Smith.on(n, Forge.ring(.0335 - i * .0012, .0032, 40), "cryo" if i % 2 else "park", Vector3(0, .03, .34 + i * .022))
	for i in 6:
		var a := i * TAU / 6
		var pet := Forge.hub(n, "Fin%d" % i, Vector3(cos(a) * .03, .03 + sin(a) * .03, .42), Vector3(0, 0, a - PI / 2))
		Smith.on(pet, Smith.slab([[-.07, .0], [-.03, .034], [.02, .054], [.1, .046], [.17, .022], [.2, -.004], [.12, .012], [.03, .01]], .014, .004, .006, 0, 4), "slate")
		Smith.on(pet, Smith.slab([[-.03, .018], [.02, .038], [.09, .034], [.15, .014], [.09, .02], [.02, .022]], .0155, .001, .003), "cryo")
		Smith.on(pet, Smith.slab([[-.07, .0], [-.04, .0], [-.02, .02], [-.045, .022]], .018, .003, .003), "park")
	Smith.handle(n, Vector3(0, -.035, -.165), "park", "grip", .04, .125, .32); Smith.trigger(n, -.042, -.1, "satin", "cryo"); Smith.text(n, "CRYO", .02, "stencil", Vector3(.0476, .012, -.2)); Smith.text(n, "CRYO", .02, "stencil", Vector3(-.0476, .012, -.2), -1); n.set_meta("tip", .64)
# ---------------------------------------------------------------- his own two hands
## A fist closed round an upright bar at the origin: back of the hand at -x, fingers over +z, thumb behind.
static func fist() -> Node3D:
	var n := Node3D.new(); var seg := Smith.turn([[0, .0], [.001, .0085], [.006, .0108], [.022, .0104], [.028, .0082], [.0285, 0]], 20, .002)
	var plate := Smith.slab([[.002, -.0085], [.026, -.0075], [.026, .0075], [.002, .0085]], .007, .0022, .002)
	for i in 4:
		var y := (1.5 - i) * .0222; var r: float = [.0325, .034, .0335, .031][i]; var k: float = [.96, 1.04, 1.0, .88][i]
		var at := Vector2(-.024, .012); var a := PI * .5 - .35 # (x, z), heading
		for j in 4:
			var u := Vector2(cos(a), sin(a)); var len: float = [.024, .027, .022, .02][j] * k
			var b := Basis(Vector3.UP, atan2(u.x, u.y)); var p := Vector3(at.x, y, at.y)
			Smith.on(n, seg, "weave" if j % 2 else "ink", p, b.get_euler(), Vector3(1, 1, len / .0275))
			if j < 3: Smith.on(n, plate, "gunblue" if j else "graphite", p + b * Vector3(-.0095, 0, 0), b.get_euler(), Vector3(1, 1, len / .03))
			at += u * len * .92; a -= 1.02 if j else 1.12
		Smith.on(n, Smith.turn([[-.012, 0], [-.0115, .008], [-.004, .0125], [.004, .0125], [.0115, .008], [.012, 0]], 18, .002), "satin", Vector3(-r * .92, y, .018), Vector3(PI / 2, 0, 0))
	# palm, back plate with a lit seam, thumb
	Smith.on(n, Smith.slab(Smith.soften([[-.045, -.044], [.012, -.046], [.02, .0], [.012, .046], [-.045, .04]], .012), .03, .008, .008), "weave", Vector3(-.03, 0, -.004))
	Smith.on(n, Smith.slab(Smith.soften([[-.046, -.03], [.004, -.042], [.012, .0], [.004, .042], [-.046, .03]], .006), .013, .004, .004, .0015), "gunblue", Vector3(-.047, 0, -.002))
	Smith.on(n, Smith.slab(Smith.soften([[-.034, -.016], [-.002, -.024], [.004, .0], [-.002, .024], [-.034, .016]], .004), .008, .003, .003), "satin", Vector3(-.054, 0, -.004))
	Smith.on(n, Smith.bar(.004, .006, .026, .001, .001), "l_orange", Vector3(-.0585, 0, -.018))
	for y: float in [-.03, .03]: Smith.on(n, Smith.turn([[0, 0], [.0005, .0032], [.002, .0036], [.003, .0026], [.003, 0]], 14, .0006), "brassy", Vector3(-.0535, y, -.034 + absf(y) * .1), Vector3(0, -PI / 2, 0))
	var th := Vector3(-.014, .034, -.03); var dir := [Vector3(.75, .35, .1), Vector3(.8, -.1, .55), Vector3(.5, -.3, .8)]
	for j in 3:
		var u: Vector3 = (dir[j] as Vector3).normalized(); var b := Basis.looking_at(-u, Vector3.UP); Smith.on(n, seg, "ink" if j == 1 else "weave", th, b.get_euler(), Vector3(1.2, 1.2, [.03, .028, .024][j] / .0275))
		if j < 2: Smith.on(n, plate, "gunblue", th + b * Vector3(0, .0115, 0), (b * Basis(Vector3(0, 0, 1), PI / 2)).get_euler(), Vector3(1, 1, 1.0))
		th += u * [.028, .026, .02][j]
	Smith.weld(n); return n
## Wrist at the origin, elbow down -z, the armoured side up.
static func forearm() -> Node3D:
	var n := Node3D.new()
	Smith.on(n, Smith.turn([[-.34, .055], [-.2, .054], [-.08, .041], [-.01, .033], [.03, .031]], 40, .002), "weave")
	for z: float in [-.012, -.002, .008, .018]: Smith.on(n, Smith.turn([[-.004, .03], [-.003, .0365], [.003, .0365], [.004, .03]], 40, .0015), "ink", Vector3(0, 0, z))
	Smith.on(n, Smith.turn([[-.046, .038], [-.045, .047], [-.026, .046], [-.022, .0395], [-.0215, .034]], 48, .002), "gunblue")
	Smith.on(n, Smith.turn([[-.0385, .044], [-.038, .0483], [-.034, .0483], [-.0335, .044]], 48, .0008), "brassy")
	# bracer: three overlapping plates round the top, straps and light
	for i in 3:
		var z := -.075 - i * .078; var r := .049 + i * .0055
		for a: float in [-1.05, 0.0, 1.05]:
			var b := Basis(Vector3(0, 0, 1), a); var w := .052 + i * .005
			var m := Smith.beam([[-w / 2, 0], [w / 2, 0], [w / 2 - .005, .009], [w / 2 - .016, .013], [-w / 2 + .016, .013], [-w / 2 + .005, .009]], .086, .003, .002)
			Smith.on(n, m, "hull", b * Vector3(0, r - .006, 0) + Vector3(0, 0, z - .045), (b * Basis(Vector3.RIGHT, .07)).get_euler())
			if a != 0: Smith.on(n, Smith.turn([[0, 0], [.0005, .0036], [.002, .004], [.0034, .003], [.0034, 0]], 14, .0006), "brassy", b * Vector3(0, r + .0085, 0) + Vector3(0, 0, z + .026), (b * Basis(Vector3.RIGHT, -PI / 2)).get_euler())
		Smith.on(n, Smith.bar(.01, .003, .05, .001, .001), "l_orange", Vector3(0, r + .0085, z), Vector3(.07, 0, 0))
		for x: float in [-.013, .013]: Smith.on(n, Smith.bar(.0025, .003, .064, .0008, .0008), "satin", Vector3(x, r + .0082, z), Vector3(.07, 0, 0))
	for z: float in [-.115, -.193]: Smith.on(n, Smith.turn([[-.007, .046], [-.006, .0555], [.006, .0555], [.007, .046]], 40, .0015), "ink", Vector3(0, -.004, z))
	Smith.weld(n); return n
