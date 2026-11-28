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
##                 optional: "size" [w,h], "speed", "cd", "stun", "attacks" [leap|bolt|lob|triple|charge|walk ...]}
##   level keys   "enemy_speed" (multiplier, default 1.0) and "time" (seconds, default 300)
##
## theme keys (read by the draw_* functions in main.gd):
##   sky [top, mid, bottom] hex, sun_y, sun_col, sun_core, skyline [hex...], near [hex...],
##   signs [text...], roof, roof_hi, band, landmarks ("kl" | "putrajaya"),
##   backdrop ("monorail" | "lake"), grass, grass_hi, dirt, dirt2, dirt_line, dirt_seam, dirt_edge, blades (bool)


static func all() -> Array:
	var list: Array = [
		kuala_lumpur(),
		locked("Selangor"), locked("Negeri Sembilan"), locked("Malacca"),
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
				"size": [96, 96], "speed": 1.0, "cd": 1.9, "stun": 1.3, "attacks": ["leap", "bolt"],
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
