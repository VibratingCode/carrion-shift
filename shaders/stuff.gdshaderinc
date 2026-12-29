// What things are made of, painted in Blender (tools/blender/stuff.py): slope, how deep, how rough. Every sheet repeats without a seam.
// 0 ground steel, 1 cast iron, 2 chipped paint, 3 moulded polymer, 4 leather, 5 wood, 6 heavy cloth, 7 concrete, 8 rust, 9 rubber, 10 glaze, 11 stone
uniform sampler2DArray stuff : filter_linear_mipmap_anisotropic, repeat_enable;
vec3 stuff_turn(vec3 a, vec2 s) { return a.x >= a.y && a.x >= a.z ? vec3(0.0, s.y, s.x) : a.y >= a.z ? vec3(s.y, 0.0, s.x) : vec3(s, 0.0); }
