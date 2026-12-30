# Carrion Shift

An isometric horde shooter in the spirit of the old Alien Shooter games: high-poly monsters, a lot of them, and blood that stays on the floor. Built in Godot 4.7.

![Holding out around the generator](docs/holdout.jpg)

**Very gory.** Gore can be turned down, and the blood can be any colour you like, in the options.

## Launcher and updates

`Carrion Shift.exe` is a launcher. Pick a version, or leave it on "Always the newest", and press play. Each version is a data file, and an update only holds what changed since the one before. All versions share one engine file and your saves. Before a different version starts, your saves are copied to `backups`. The launcher also updates itself: it fetches a newer one, checks it, swaps it in and restarts. If the new one does not start, the old one comes back.

To make a version, export the data, write its notes and run the release tool:

```
godot --headless --path . --export-pack Windows build/CarrionShift.pck
python tools/release.py build/CarrionShift.pck v8 "Title" tools/notes/v8.txt
```

The new files land in `dist/`. `python tools/install.py v15` puts a version into the launcher on this computer, with its picture from `launcher/pics` (`tools/launcher_pic.py` cuts one out of a screenshot). `python tools/public.py v8 v5 v6 v7` then gathers everything one GitHub release needs in `dist/public`. The launcher reads `versions.json` from the latest release, so every release needs one. Only a change to the launcher itself needs `tools/launcher_build.sh`: raise `BUILD` in `launcher/main.gd` first, or nobody gets it. `tools/launcher_update_test.py` tries the update in every good and bad way.

## Play it

Download `CarrionShift-launcher.zip` from the [Releases page](../../releases/latest), unpack it and run `Carrion Shift.exe`. Windows only. Windows may warn you about it, because the file isn't signed.

## Ways to play

- **Campaign**: five sectors down to the thing that lays the eggs. Win it for new game plus, where you keep everything you own.
- **Holdout**: five people and one generator. Build walls and turrets, train the crew, give them orders, and rest between waves.
- **Ändlös**: a furniture store that never ends. Staff are helpful until closing time. After that they call each other over the speakers, sweep the aisles in a line and put their dead back together, unless you burn or blow up the pieces.
- **The Backrooms**: a campaign of eight levels, from the yellow rooms through the car park, the pipe tunnels, the pool rooms, the hotel and the party rooms to whoever owns them. Every level has its own creatures and its own rule.
- **Survival**: one arena, endless waves.

| | |
|---|---|
| ![The store after closing time](docs/store.jpg) | ![The yellow rooms](docs/yellow-rooms.jpg) |
| ![The pool rooms](docs/pool-rooms.jpg) | ![The Landlord](docs/landlord.jpg) |
| ![The crew screen](docs/crew.jpg) | ![The campaign](docs/campaign.jpg) |

## Map maker

`Carrion Shift Map Maker.exe` stands next to the launcher from v16 on, and the launcher has a button for it. Draw a map, press Play to walk into it, press F5 to be back at the table. There are over 550 pieces, twelve worlds of story props from a school to the Wild West, open skies with weather and hours, ceilings as high or low as you like, invisible barriers, smoke and sound, floors on top of each other in one world, signals, waves, bosses, secrets, hazards and spawn points, and maps can be strung together into a campaign. Everything you see can be picked and changed, also the lamps, pipes and doors a place comes with: where it hangs, its size, tilt and colour, and how big, fast or tough each monster is. Props hold against everything until you let them break. Your maps are plain files in the `maps` folder beside it. Help is on the bar at the top.

![The map maker](docs/map-maker.jpg)

## Loadouts

Before each new game you choose a sidearm, a main gun, an artifact, armour and a turret. You start with the basics. Every other piece unlocks with a feat of its own, such as killing six monsters with one grenade or getting through a power cut without firing. The loadout screen shows how, and how far you have come.

![The loadout screen](docs/loadout.jpg)

## Controls

| | Keyboard and mouse | Gamepad |
|---|---|---|
| Move, aim | WASD, mouse | Left stick, right stick |
| Fire, grenade | Left click, right click | RT, LT |
| Dash | Space | LB |
| Ground slam | Shift | A |
| Glory kill, beside a staggered monster | F | A |
| Rage, when the meter is full | C | Y |
| Reload the Service Pistol | R | View |
| Artifact, turret | Q, E | B, X |
| Change turret, with the pistol full or put away | R | View |
| Weapons | 1 to 4, wheel | D-pad, RB |
| Change view | V | Click left stick |
| Turn and tilt the view from above | Hold the wheel and move, or , . and PgUp PgDn | Hold View, right stick |
| Zoom, put the view back | Ctrl and wheel or - and =, Home | Hold View, D-pad or click right stick |
| Loadout: change slot, start | Q and E, click Start | LB and RB, Start |
| Holdout: build | B | View |
| Holdout: talk, start the wave | F | A |
| Holdout: crew and orders | T | Click right stick |

Every key and button can be changed under Options, Controls. The Comfort page has bigger text, colours for colour-blind eyes and captions for important sounds.

## Graphics settings

Low is meant for handhelds: it draws at two thirds of the size, sharpens the picture back up and uses smaller textures. A machine with built-in graphics starts there. High and Ultra spend on light, shadows and reflections.

## Open the project

Open `project.godot` in Godot 4.7.2 or later. The first import takes a minute. Levels, menus, weapons and effects are built by the scripts in `scripts/`, so there is only one scene.

The Holdout crew (names, looks, lines and upgrades) is a plain list at the top of `scripts/camp.gd`.

`tools/` holds what made the assets: `bake/` sculpts the monsters in a browser, `blender/` gives them their skin and paints the floors and materials (`sh tools/blender/all.sh 2048 husk brute`, then `tools/remaster_in.gd`; the husk is sculpted from nothing in `blender/husk`), `synth.py` makes the weapon sounds, `textures.py` paints the floors. `tools/test.sh <godot> crew store back` plays parts of the game by itself and prints what passed.

## Credits

Made by VibratingCode with Claude Code. Runs on [Godot Engine](https://godotengine.org), used under the [MIT license](https://godotengine.org/license). The sculpting tool uses [three.js](https://threejs.org), also MIT.
