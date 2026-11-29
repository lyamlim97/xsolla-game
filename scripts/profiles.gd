extends Node
## Three save slots. Each profile keeps a name, best score, total food eaten and cleared levels.
## Saved to user://profiles.cfg (separate from settings, so keys/volume are shared by all profiles).

const PATH := "user://profiles.cfg"
const SLOTS := 3
const MAX_NAME := 12

var slots: Array = [{}, {}, {}]   # empty Dictionary = empty slot
var current := -1                 # slot in use, -1 = none chosen yet


func _ready() -> void:
	load_all()


func exists(i: int) -> bool:
	return not (slots[i] as Dictionary).is_empty()


func create(i: int, new_name: String) -> void:
	slots[i] = {"name": new_name.strip_edges().left(MAX_NAME), "best": 0, "food": 0, "cleared": []}
	save_all()


func delete(i: int) -> void:
	slots[i] = {}
	if current == i:
		current = -1
	save_all()


func player_name() -> String:
	return str(slots[current]["name"]) if current >= 0 and exists(current) else ""


func best_score(i: int) -> int:
	return int(slots[i].get("best", 0))


func food_total(i: int) -> int:
	return int(slots[i].get("food", 0))


func cleared_count(i: int) -> int:
	return (slots[i].get("cleared", []) as Array).size()


func is_cleared(level: int) -> bool:
	return current >= 0 and exists(current) and level in (slots[current]["cleared"] as Array)


## Called once at the end of every run (cleared, game over or abandoned).
func record_run(level: int, score: int, food: int, cleared: bool) -> void:
	if current < 0 or not exists(current):
		return
	var p: Dictionary = slots[current]
	p["best"] = maxi(int(p["best"]), score)
	p["food"] = int(p["food"]) + food
	if cleared and not level in (p["cleared"] as Array):
		(p["cleared"] as Array).append(level)
	save_all()


func save_all() -> void:
	var cf := ConfigFile.new()
	for i in SLOTS:
		if exists(i):
			for k: String in slots[i]:
				cf.set_value("slot%d" % i, k, slots[i][k])
	cf.save(PATH)


func load_all() -> void:
	var cf := ConfigFile.new()
	if cf.load(PATH) != OK:
		return
	for i in SLOTS:
		var sec := "slot%d" % i
		if not cf.has_section(sec):
			continue
		var cleared: Array = []
		var raw: Variant = cf.get_value(sec, "cleared", [])
		if raw is Array:
			for v: Variant in raw:
				if v is int:
					cleared.append(v)
		slots[i] = {
			"name": str(cf.get_value(sec, "name", "Player")).left(MAX_NAME),
			"best": maxi(0, int(cf.get_value(sec, "best", 0))),
			"food": maxi(0, int(cf.get_value(sec, "food", 0))),
			"cleared": cleared,
		}
