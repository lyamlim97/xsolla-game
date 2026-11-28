extends RefCounted
## Static level data: one entry per Malaysian state / Federal Territory (16 total, 4 pages x 4).
## A level with "open": true must also have a "layout". main.gd reads the layout in build_level().
##
## layout keys (all x / y values are in tiles):
##   gaps         Array[int]            ground columns with no floor
##   rows         [[x, y, "B?B"], ...]  floating block rows (B brick, ? mystery)
##   pipes        [[x, height], ...]
##   stairs       [[x, [h, h, ...]], ...] one column per height, starting at x
##   coin_arcs    [[gap_x, span], ...]  coin arcs over gaps
##   coin_lines   [[x0, x1, y], ...]    coin rows (x1 exclusive, y may be fractional)
##   power_blocks [[x, y, type], ...]
##   enemies      {"drone": [x...], "roller": [x...], "flyer": [x...]}
##   checkpoints  [x, ...]              first one also unlocks the dash
##   flag_x       goal portal column
##   boss         {"arena_l", "trigger", "hp", "spawn_px", "name", "style", "body", "spike",
##                 optional: "size" [w,h], "speed", "cd", "stun", "attacks" [leap|bolt|lob|triple|charge|walk ...],
##                 "special" durian_rain | fire_pillars | stampede | barrage (signature skill)}
##   level keys   "enemy_speed" (multiplier, default 1.0) and "time" (seconds, default 300)
##
## theme keys (read by the draw_* functions in main.gd):
##   sky [top, mid, bottom] hex, sun_y, sun_col, sun_core, skyline [hex...], near [hex...],
##   signs [text...], roof, roof_hi, band, landmarks ("kl" | "putrajaya"),
##   backdrop ("monorail" | "lake"), grass, grass_hi, dirt, dirt2, dirt_line, dirt_seam, dirt_edge, blades (bool)


static func all() -> Array:
	var list: Array = [
		kuala_lumpur(),
		selangor(), negeri_sembilan(), malacca(),
		locked("Perlis"), locked("Kedah"), locked("Penang"), locked("Perak"),
		locked("Kelantan"), locked("Terengganu"), locked("Pahang"), locked("Johor"),
		putrajaya(), locked("Sabah"), locked("Sarawak"), locked("Labuan"),
	]
	return list


static func locked(name: String) -> Dictionary:
	return {"name": name, "desc": "Coming soon", "open": false}


static func kuala_lumpur() -> Dictionary:
	return {
		"name": "Kuala Lumpur",
		"desc": "Neon streets of KL",
		"open": true,
		"enemy_speed": 1.0, "time": 300,
		"theme": {
			"sky": ["5fa8d8", "ffe2b0", "ffb98a"], "sun_y": 250.0, "sun_col": "fff2bf", "sun_core": "fff4c9",
			"skyline": ["8fa9c4", "9db3cb", "a9bdd1", "98aec8"],
			"near": ["f2b48c", "9fd3b4", "f5d77a", "9cc5e3", "eaa3a0"],
			"signs": ["KOPITIAM", "TEH TARIK", "ROTI CANAI", "NASI LEMAK", "KEDAI RUNCIT", "JALAN ALOR", "MEE REBUS", "CENDOL"],
			"roof": "b5553a", "roof_hi": "d9785a", "band": "6b4a3a",
			"landmarks": "kl", "backdrop": "monorail",
			"grass": "6fa84a", "grass_hi": "9ccf6a", "dirt": "9b5a34", "dirt2": "7a4a2a", "dirt_line": "b9783f", "dirt_seam": "7d4727", "dirt_edge": "5e3519", "blades": true,
		},
		"layout": {
			"gaps": [22, 23, 38, 39, 40, 62, 63, 78, 79, 80, 81, 100, 101, 118, 119],
			"rows": [
				[14, 9, "B?B?B"], [18, 6, "?"], [30, 9, "BBB"], [33, 6, "?B?"],
				[44, 9, "B?B"], [52, 8, "BBBBB"], [54, 5, "??"], [66, 9, "B?B?B?B"],
				[86, 9, "?BBB?"], [94, 7, "BBB"], [104, 9, "B?B"], [110, 6, "?B?B?"],
				[122, 9, "BBBB"], [126, 6, "???"],
			],
			"pipes": [[28, 2], [47, 3], [58, 2], [72, 4], [90, 3], [114, 2]],
			"stairs": [[132, [1, 2, 3, 4, 5]], [140, [4, 3, 2, 1]]],
			"coin_arcs": [[22, 2], [38, 3], [62, 2], [78, 4], [100, 2], [118, 2]],
			"coin_lines": [[30, 33, 7.5], [52, 57, 6.5], [86, 91, 7.5], [94, 97, 5.5], [122, 126, 7.5]],
			"power_blocks": [
				[18, 6, "shield"], [33, 6, "magnet"], [35, 6, "speed"], [67, 9, "shield"],
				[86, 9, "speed"], [110, 6, "magnet"], [126, 6, "shield"],
			],
			"enemies": {
				"drone": [16, 34, 50, 75, 97, 112, 124],
				"roller": [26, 42, 56, 68, 84, 106, 129],
				"flyer": [40, 60, 82, 98, 120],
			},
			"checkpoints": [75, 130],
			"flag_x": 150,
			"boss": {
				"arena_l": 144, "trigger": 146, "hp": 3, "spawn_px": 7400.0,
				"name": "RAJA DURIAN", "style": "durian", "body": "b5c24a", "spike": "5f7d27",
				"size": [96, 96], "speed": 1.0, "cd": 1.9, "stun": 1.3, "attacks": ["leap", "bolt"], "special": "durian_rain",
			},
		},
	}


static func putrajaya() -> Dictionary:
	return {
		"name": "Putrajaya",
		"desc": "Pink domes & the lake",
		"open": true,
		"theme": {
			"sky": ["9fb6e8", "ffd9e8", "ffc4b0"], "sun_y": 340.0, "sun_col": "ffd9d0", "sun_core": "fff0e8",
			"skyline": ["c9b6d6", "d6c4e0", "bfb0d0", "cfc0dc"],
			"near": ["f4d6e0", "d8e8f4", "f8ead0", "e0d8f0", "d0ece4"],
			"signs": ["PUTRA SQUARE", "PERDANA", "TASIK", "PRESINT 8", "ISLAMIC CENTRE", "WAWASAN"],
			"roof": "8f82b0", "roof_hi": "b4a8d2", "band": "8d8798",
			"landmarks": "putrajaya", "backdrop": "lake",
			"grass": "d9d2c0", "grass_hi": "f2ecda", "dirt": "cfc7b4", "dirt2": "b8b09c", "dirt_line": "9a937f", "dirt_seam": "a8a08c", "dirt_edge": "958d7a", "blades": false,
		},
		"layout": {
			# a calm-looking level with wide, evenly spaced gaps (the lake) and lots of flyers
			"gaps": [20, 21, 22, 40, 41, 42, 60, 61, 62, 80, 81, 82, 100, 101, 102, 120, 121, 122],
			"rows": [
				[12, 9, "B?B"], [26, 8, "?BB"], [34, 6, "?"], [46, 9, "B?B?B"],
				[54, 6, "BBB"], [66, 9, "?B?"], [72, 6, "B?B"], [86, 9, "BB?B"],
				[92, 6, "?"], [106, 9, "B?B"], [112, 6, "BB"], [126, 9, "?B?B"],
			],
			"pipes": [[30, 2], [50, 3], [76, 2], [96, 3], [116, 2]],
			"stairs": [[132, [1, 2, 3, 4]], [137, [3, 2, 1]]],
			"coin_arcs": [[20, 3], [40, 3], [60, 3], [80, 3], [100, 3], [120, 3]],
			"coin_lines": [[12, 15, 7.5], [46, 51, 7.5], [66, 69, 7.5], [86, 90, 7.5], [126, 130, 7.5]],
			"power_blocks": [
				[13, 9, "speed"], [34, 6, "shield"], [47, 9, "magnet"], [73, 6, "shield"],
				[92, 6, "speed"], [107, 9, "magnet"], [126, 9, "shield"],
			],
			"enemies": {
				"drone": [16, 56, 98],
				"roller": [26, 46, 66, 86, 106, 128],
				"flyer": [34, 52, 74, 92, 114, 126],
			},
			"checkpoints": [70, 130],
			"flag_x": 150,
			"boss": {
				"arena_l": 144, "trigger": 146, "hp": 5, "spawn_px": 7400.0,
				"name": "BRIDGE WARDEN", "style": "warden", "body": "e58aa8", "spike": "b8527a",
			},
		},
	}


static func selangor() -> Dictionary:
	return {
		"name": "Selangor",
		"desc": "Blue Mosque & factories",
		"open": true,
		"enemy_speed": 1.03, "time": 295,
		"theme": {
			"sky": ["a9b8c4", "f0dcc0", "e8b890"], "sun_y": 300.0, "sun_col": "ffe0b0", "sun_core": "fff0d0",
			"skyline": ["9aa3ad", "a6aeb7", "b2b9c1", "a0a8b2"],
			"near": ["d8c4a8", "b8c8d0", "e0d090", "c0b8d0", "d4a8a0"],
			"signs": ["BAK KUT TEH", "KLANG", "SHAH ALAM", "SATAY", "KUIH", "PORT KLANG"],
			"roof": "5a6a8a", "roof_hi": "7a8aaa", "band": "5a5560",
			"landmarks": "selangor", "backdrop": "monorail",
			"grass": "6a9a50", "grass_hi": "92c070", "dirt": "8a5a3a", "dirt2": "6e4428", "dirt_line": "a8703f", "dirt_seam": "6e4428", "dirt_edge": "4e2e18", "blades": true,
		},
		"layout": {
			"gaps": [20, 21, 36, 37, 38, 58, 59, 76, 77, 78, 79, 98, 99, 116, 117, 118],
			"rows": [
				[12, 9, "B?B"], [17, 6, "?"], [30, 9, "B?B"], [44, 6, "?B?"], [52, 9, "BBB"],
				[60, 7, "?"], [70, 9, "B?B?B"], [84, 8, "?BB"], [94, 6, "B?B"], [104, 9, "B?B"], [118, 7, "?B?"],
			],
			"pipes": [[28, 2], [42, 3], [46, 2], [50, 4], [62, 2], [66, 3], [90, 3], [112, 2]],
			"stairs": [[132, [1, 2, 3, 4, 5]], [140, [4, 3, 2, 1]]],
			"coin_arcs": [[20, 2], [36, 3], [58, 2], [76, 4], [98, 2], [116, 3]],
			"coin_lines": [[30, 33, 7.5], [52, 55, 7.5], [70, 75, 7.5], [104, 107, 7.5], [118, 121, 5.5]],
			"power_blocks": [
				[13, 9, "speed"], [17, 6, "shield"], [31, 9, "magnet"], [44, 6, "shield"],
				[71, 9, "speed"], [95, 6, "magnet"], [118, 7, "shield"],
			],
			"enemies": {
				"drone": [16, 32, 48, 64, 86, 104, 124],
				"roller": [26, 40, 54, 68, 82, 108, 128],
				"flyer": [38, 56, 76, 92, 114, 122],
			},
			"checkpoints": [66, 130],
			"flag_x": 150,
			"boss": {
				"arena_l": 144, "trigger": 146, "hp": 3, "spawn_px": 7400.0,
				"name": "SMOKESTACK GOLEM", "style": "golem", "body": "8a8f9c", "spike": "ff8a2b",
				"size": [100, 104], "speed": 0.8, "cd": 1.8, "stun": 1.2, "attacks": ["lob", "bolt", "bolt"], "special": "fire_pillars",
			},
		},
	}


static func negeri_sembilan() -> Dictionary:
	return {
		"name": "Negeri Sembilan",
		"desc": "Misty hills & buffalo horns",
		"open": true,
		"enemy_speed": 1.06, "time": 290,
		"theme": {
			"sky": ["8fc4c0", "ffe6c0", "ffc0a0"], "sun_y": 330.0, "sun_col": "ffe0b8", "sun_core": "fff2d8",
			"skyline": ["7fa88a", "8fb496", "9fc0a2", "88b090"],
			"near": ["d8b090", "b0d0a0", "e8c880", "a8c8d8", "e0a890"],
			"signs": ["RENDANG", "SEREMBAN", "SIOPAU", "LEMAK CILI API", "PORT DICKSON", "MINANGKABAU"],
			"roof": "8a3a2a", "roof_hi": "b05a40", "band": "4f5a3f",
			"landmarks": "ns", "backdrop": "none",
			"grass": "5a9a4a", "grass_hi": "86c468", "dirt": "8a5a38", "dirt2": "6e4426", "dirt_line": "a8703f", "dirt_seam": "6e4426", "dirt_edge": "4e2e18", "blades": true,
		},
		"layout": {
			"gaps": [18, 19, 34, 35, 36, 54, 55, 72, 73, 74, 75, 92, 93, 94, 112, 113, 124],
			"rows": [
				[12, 9, "B?B"], [22, 6, "?"], [28, 9, "BBB"], [44, 8, "?B"], [58, 9, "B?B?B"],
				[66, 6, "BB"], [78, 9, "?BB"], [96, 7, "B?B"], [114, 9, "B?B"], [126, 6, "?B?"],
			],
			"pipes": [[26, 2], [62, 3], [108, 2]],
			"stairs": [[40, [1, 2, 3, 2, 1]], [82, [1, 2, 3, 4, 3, 2, 1]], [100, [2, 3, 2]], [132, [1, 2, 3, 4, 5]], [140, [4, 3, 2, 1]]],
			"coin_arcs": [[18, 2], [34, 3], [54, 2], [72, 4], [92, 3], [112, 2], [124, 1]],
			"coin_lines": [[28, 31, 7.5], [58, 63, 7.5], [96, 99, 5.5], [126, 129, 4.5]],
			"power_blocks": [
				[13, 9, "speed"], [22, 6, "shield"], [59, 9, "magnet"],
				[78, 9, "shield"], [97, 7, "speed"], [126, 6, "shield"],
			],
			"enemies": {
				"drone": [14, 30, 50, 68, 96, 120],
				"roller": [24, 38, 48, 60, 66, 90, 104, 116, 128, 130],
				"flyer": [28, 46, 70, 88, 106, 122],
			},
			"checkpoints": [66, 130],
			"flag_x": 150,
			"boss": {
				"arena_l": 144, "trigger": 146, "hp": 3, "spawn_px": 7400.0,
				"name": "BUFFALO HORN", "style": "buffalo", "body": "7a5a48", "spike": "e8dcc0",
				"size": [112, 92], "speed": 1.0, "cd": 2.0, "stun": 1.4, "attacks": ["charge", "walk"], "special": "stampede",
			},
		},
	}


static func malacca() -> Dictionary:
	return {
		"name": "Malacca",
		"desc": "Red old town & the river",
		"open": true,
		"enemy_speed": 1.09, "time": 285,
		"theme": {
			"sky": ["e8a070", "ffd09a", "f0907a"], "sun_y": 380.0, "sun_col": "ffc080", "sun_core": "ffe2b0",
			"skyline": ["b87a6a", "c48a78", "aa6e60", "bc806e"],
			"near": ["c8503a", "e8b878", "d89a5a", "a84a38", "e0c090"],
			"signs": ["CHICKEN RICE BALL", "CENDOL", "A FAMOSA", "JONKER", "PERANAKAN", "TAMING SARI"],
			"roof": "7a2a22", "roof_hi": "a04a38", "band": "5a2f28", "water": "6a8a8a",
			"landmarks": "malacca", "backdrop": "river",
			"grass": "c0703c", "grass_hi": "d98c52", "dirt": "a84e30", "dirt2": "8a3c24", "dirt_line": "c8683c", "dirt_seam": "6a2a18", "dirt_edge": "4a1a0e", "blades": false,
		},
		"layout": {
			"gaps": [18, 19, 20, 36, 37, 52, 53, 54, 55, 70, 71, 88, 89, 90, 91, 106, 107, 120],
			"rows": [
				[12, 9, "B?B"], [24, 6, "?B?"], [30, 9, "BBB"], [42, 8, "B?B"], [53, 10, "BB"], [60, 6, "?"],
				[64, 9, "B?B?B"], [76, 8, "?BB"], [89, 10, "BB"], [96, 6, "B?B"], [110, 9, "?B?"], [124, 7, "B?B"],
			],
			"pipes": [[28, 2], [46, 3], [58, 2], [82, 3], [100, 2], [114, 3]],
			"stairs": [[132, [1, 2, 3, 4, 5]], [140, [4, 3, 2, 1]]],
			"coin_arcs": [[18, 3], [36, 2], [52, 4], [70, 2], [88, 4], [106, 2], [120, 1]],
			"coin_lines": [[30, 33, 7.5], [60, 64, 5.5], [96, 99, 5.5], [110, 113, 7.5]],
			"power_blocks": [
				[13, 9, "speed"], [24, 6, "shield"], [43, 8, "magnet"],
				[65, 9, "shield"], [97, 6, "speed"], [125, 7, "shield"],
			],
			"enemies": {
				"drone": [16, 32, 40, 62, 94, 118],
				"roller": [22, 34, 44, 56, 68, 78, 98, 108, 126],
				"flyer": [26, 48, 66, 74, 86, 104, 116, 122],
			},
			"checkpoints": [75, 130],
			"flag_x": 150,
			"boss": {
				"arena_l": 144, "trigger": 146, "hp": 4, "spawn_px": 7400.0,
				"name": "PORTUGUESE CANNON", "style": "cannon", "body": "5a5560", "spike": "c8a050",
				"size": [112, 92], "speed": 0.7, "cd": 1.7, "stun": 1.2, "attacks": ["triple", "lob", "leap"], "special": "barrage",
			},
		},
	}
