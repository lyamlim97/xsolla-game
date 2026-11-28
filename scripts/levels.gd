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
##   boss         {"arena_l", "trigger", "hp", "spawn_px"}


static func all() -> Array:
	var list: Array = [
		kuala_lumpur(),
		locked("Selangor"), locked("Negeri Sembilan"), locked("Malacca"),
		locked("Perlis"), locked("Kedah"), locked("Penang"), locked("Perak"),
		locked("Kelantan"), locked("Terengganu"), locked("Pahang"), locked("Johor"),
		locked("Putrajaya"), locked("Sabah"), locked("Sarawak"), locked("Labuan"),
	]
	return list


static func locked(name: String) -> Dictionary:
	return {"name": name, "desc": "Coming soon", "open": false}


static func kuala_lumpur() -> Dictionary:
	return {
		"name": "Kuala Lumpur",
		"desc": "Neon streets of KL",
		"open": true,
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
			"boss": {"arena_l": 144, "trigger": 146, "hp": 3, "spawn_px": 7400.0},
		},
	}
