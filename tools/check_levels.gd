extends SceneTree
## Ramp validation for scripts/levels.gd. Run from the project folder:
##   godot --headless --path . -s tools/check_levels.gd
## Exits with code 1 if a level breaks the difficulty ramp or has a layout mistake.

const PLAN := {
	# name: [enemies, gap tiles, power-up blocks, enemy speed, time]
	"Kuala Lumpur": [19, 15, 7, 1.00, 300],
	"Selangor": [20, 16, 7, 1.03, 295],
	"Negeri Sembilan": [22, 17, 6, 1.06, 290],
	"Malacca": [23, 18, 6, 1.09, 285],
}

var errors: Array = []


func fail(msg: String) -> void:
	errors.append(msg)


func widest_gap(gaps: Array) -> int:
	var g := gaps.duplicate()
	g.sort()
	var best := 1 if g.size() > 0 else 0
	var run := 1
	for i in range(1, g.size()):
		run = run + 1 if int(g[i]) == int(g[i - 1]) + 1 else 1
		best = maxi(best, run)
	return best


func _init() -> void:
	var levels: Array = load("res://scripts/levels.gd").all()
	if levels.size() != 16:
		fail("expected 16 levels, found %d" % levels.size())
	var prev := {}
	var built := 0
	print("%-16s %8s %5s %7s %6s %6s %5s %5s" % ["level", "enemies", "gaps", "widest", "power", "speed", "time", "bossHP"])
	var skipped: Array = []
	for i in levels.size():
		var lv: Dictionary = levels[i]
		if not lv["open"]:
			continue
		if not PLAN.has(str(lv["name"])):
			# built, but not yet tuned to the ramp table (e.g. Putrajaya waits for page 4)
			skipped.append(str(lv["name"]))
			continue
		built += 1
		var L: Dictionary = lv["layout"]
		var name := str(lv["name"])
		var enemies := 0
		var occupied := {}
		for kind in L["enemies"]:
			enemies += L["enemies"][kind].size()
		for pp in L["pipes"]:
			occupied[int(pp[0])] = true
			occupied[int(pp[0]) + 1] = true
		for st in L["stairs"]:
			for k in st[1].size():
				occupied[int(st[0]) + k] = true
		var gaps: Array = L["gaps"]
		var power: int = L["power_blocks"].size()
		var speed := float(lv.get("enemy_speed", 1.0))
		var time := float(lv.get("time", 300.0))
		var bhp := int(L["boss"]["hp"])
		var m := {"enemies": enemies, "gaps": gaps.size(), "widest": widest_gap(gaps), "power": power, "speed": speed, "time": time, "boss_hp": bhp}
		print("%-16s %8d %5d %7d %6d %6.2f %5d %5d" % [name, enemies, gaps.size(), m["widest"], power, speed, int(time), bhp])

		# layout mistakes
		for kind in ["drone", "roller"]:
			for x in L["enemies"].get(kind, []):
				if int(x) in gaps or occupied.has(int(x)):
					fail("%s: %s at tile %d stands on a gap, pipe or stair" % [name, kind, int(x)])
		for pp in L["pipes"]:
			if int(pp[0]) in gaps or int(pp[0]) + 1 in gaps:
				fail("%s: pipe at %d overlaps a gap" % [name, int(pp[0])])
		for cp in L["checkpoints"]:
			if int(cp) in gaps or int(cp) + 1 in gaps:
				fail("%s: checkpoint %d is over a gap" % [name, int(cp)])
		for pb in L["power_blocks"]:
			var row_ok := false
			for r in L["rows"]:
				if int(pb[1]) == int(r[1]) and int(pb[0]) >= int(r[0]) and int(pb[0]) < int(r[0]) + str(r[2]).length() and str(r[2])[int(pb[0]) - int(r[0])] == "?":
					row_ok = true
			if not row_ok:
				fail("%s: power-up at (%d,%d) is not inside a ? block" % [name, int(pb[0]), int(pb[1])])
		var bd: Dictionary = L["boss"]
		if int(bd["arena_l"]) <= int(L["stairs"][-1][0]) + L["stairs"][-1][1].size() - 1:
			fail("%s: boss arena starts before the last stair ends" % name)
		if int(bd["trigger"]) <= int(bd["arena_l"]) or int(L["flag_x"]) <= int(bd["trigger"]):
			fail("%s: arena / trigger / flag columns are out of order" % name)
		if not lv.has("enemy_speed") or not lv.has("time"):
			fail("%s: missing enemy_speed or time" % name)
		if not lv.has("theme"):
			fail("%s: missing theme" % name)

		# the plan table
		if PLAN.has(name):
			var want: Array = PLAN[name]
			if enemies != want[0] or gaps.size() != want[1] or power != want[2] or absf(speed - float(want[3])) > 0.001 or int(time) != int(want[4]):
				fail("%s does not match the plan table %s" % [name, str(want)])

		# the ramp: never easier than the level before
		if not prev.is_empty():
			if m["enemies"] < prev["enemies"]:
				fail("%s: fewer enemies than the previous level" % name)
			if m["gaps"] < prev["gaps"]:
				fail("%s: fewer gap tiles than the previous level" % name)
			if m["widest"] < prev["widest"]:
				fail("%s: narrower widest gap than the previous level" % name)
			if m["power"] > prev["power"]:
				fail("%s: more power-up blocks than the previous level" % name)
			if m["speed"] < prev["speed"]:
				fail("%s: enemies slower than the previous level" % name)
			if m["time"] > prev["time"]:
				fail("%s: more time than the previous level" % name)
			if m["boss_hp"] < prev["boss_hp"]:
				fail("%s: boss has less HP than the previous level's boss" % name)
		prev = m

	if errors.is_empty():
		print("OK: %d levels checked, ramp and layout checks passed" % built)
		if skipped.size() > 0:
			print("NOT CHECKED (no plan row yet): ", ", ".join(skipped))
		quit(0)
	else:
		for e in errors:
			print("FAIL: ", e)
		quit(1)
