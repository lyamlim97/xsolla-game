extends Node
## Player settings: rebindable keys, volume, mute, god mode.
## Keys / volume / mute are saved to user://settings.cfg. The screens are drawn by main.gd.

<<<<<<< HEAD
const PATH := "user://settings.cfg"
const MAX_KEYS := 4
const VERSION := 5   # bump when default keys change: older saved keys are then ignored
const ACTIONS: Array[String] = ["left", "right", "jump", "run", "dash", "throw", "scoop", "pause"]
const LABELS := {
	"left": "Move Left",
	"right": "Move Right",
	"jump": "Jump (again in air = double jump)",
	"run": "Run",
	"dash": "Tarik Dash (pick up first)",
	"throw": "Throw Roti (pick up roti first)",
	"scoop": "Melee Swing (slow recharge)",
	"pause": "Pause  (Esc always works)",
}
const DEFAULTS := {
	"left": [KEY_LEFT, KEY_A],
	"right": [KEY_RIGHT, KEY_D],
	"jump": [KEY_SPACE, KEY_UP, KEY_W],
	"run": [KEY_SHIFT],
	"dash": [KEY_C],
	"throw": [KEY_X],
	"scoop": [KEY_Z],
	"pause": [KEY_P],
}

var binds := {}
var volume := 20
var muted := false
var god_mode := false   # read by main.gd: no damage from enemies or shots (not saved)
=======
var gear: Button
var panel: PanelContainer
var slider: HSlider
var value_label: Label
var mute_box: CheckBox
var god_box: CheckBox
var god_mode := false   # read by main.gd: no damage from enemies or shots
var unlock_all := false  # read by main.gd: every built level can be started
var unlock_box: CheckBox
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3


func _ready() -> void:
	reset_keys(false)
	load_settings()
	apply_audio()

	unlock_box = CheckBox.new()
	unlock_box.text = "Unlock all levels"
	unlock_box.focus_mode = Control.FOCUS_NONE
	unlock_box.toggled.connect(func(on: bool) -> void: unlock_all = on)
	box.add_child(unlock_box)


func reset_keys(write := true) -> void:
	for a: String in ACTIONS:
		binds[a] = DEFAULTS[a].duplicate()
	if write:
		save_settings()


## True while any key bound to the action is held.
func down(action: String) -> bool:
	for k: int in binds[action]:
		if Input.is_key_pressed(k) or Input.is_physical_key_pressed(k):
			return true
	return false


## True if this keycode is bound to the action (for one-shot key events).
func matches(action: String, keycode: int) -> bool:
	return keycode in binds[action]


func key_text(action: String) -> String:
	var names: Array[String] = []
	for k: int in binds[action]:
		names.append(OS.get_keycode_string(k))
	return "  /  ".join(names)


## The new key becomes the action's primary key; it is taken away from any other action.
func rebind(action: String, code: int) -> void:
	for a: String in ACTIONS:
		var kept: Array = binds[a].filter(func(k: int) -> bool: return k != code)
		if kept.is_empty() and a != action:
			for d: int in DEFAULTS[a]:   # never leave an action without a key
				if d != code:
					kept.append(d)
					break
		binds[a] = kept
	var mine: Array = [code]
	mine.append_array(binds[action])
	binds[action] = mine.slice(0, MAX_KEYS)
	save_settings()


func set_volume(v: int) -> void:
	volume = clampi(v, 0, 100)
	apply_audio()
	save_settings()


func set_muted(m: bool) -> void:
	muted = m
	apply_audio()
	save_settings()


func apply_audio() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume / 100.0, 0.0001)))
	AudioServer.set_bus_mute(0, muted)


func save_settings() -> void:
	var cf := ConfigFile.new()
	cf.set_value("audio", "volume", volume)
	cf.set_value("meta", "version", VERSION)
	for a: String in ACTIONS:
		cf.set_value("keys", a, binds[a])
	cf.save(PATH)


func load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load(PATH) != OK:
		return
	volume = clampi(int(cf.get_value("audio", "volume", 20)), 0, 100)
	muted = false   # mute is not remembered: every launch starts with sound, at the saved volume
	if int(cf.get_value("meta", "version", 1)) < VERSION:
		return   # old key layout: keep the new defaults
	for a: String in ACTIONS:
		var saved: Variant = cf.get_value("keys", a, null)
		if saved is Array:
			var keys: Array = []
			for k: Variant in saved:
				if k is int and keys.size() < MAX_KEYS:
					keys.append(k)
			if not keys.is_empty():
				binds[a] = keys
