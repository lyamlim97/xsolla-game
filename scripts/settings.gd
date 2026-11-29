extends Node
## Player settings: rebindable keys, volume, mute, god mode.
## Keys / volume / mute are saved to user://settings.cfg. The screens are drawn by main.gd.

const PATH := "user://settings.cfg"
const DEFAULT_VOLUME := 20
const MAX_KEYS := 1
const VERSION := 6   # bump when default keys change: older saved keys are then refreshed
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
	"left": [KEY_LEFT],
	"right": [KEY_RIGHT],
	"jump": [KEY_SPACE],
	"run": [KEY_SHIFT],
	"dash": [KEY_C],
	"throw": [KEY_X],
	"scoop": [KEY_Z],
	"pause": [KEY_P],
}

var binds := {}
var volume := DEFAULT_VOLUME
var muted := false
var god_mode := false   # read by main.gd: no damage from enemies or shots (not saved)


func _ready() -> void:
	reset_keys(false)
	load_settings()
	apply_audio()


func reset_keys(write := true) -> void:
	for a: String in ACTIONS:
		binds[a] = DEFAULTS[a].duplicate()
	volume = DEFAULT_VOLUME
	muted = false
	apply_audio()
	if write:
		save_settings()


## True while the single key bound to the action is held.
func down(action: String) -> bool:
	if not binds.has(action) or binds[action].is_empty():
		return false
	var k: int = binds[action][0]
	return Input.is_key_pressed(k) or Input.is_physical_key_pressed(k)


## True if this keycode is bound to the action (for one-shot key events).
func matches(action: String, keycode: int) -> bool:
	if not binds.has(action) or binds[action].is_empty():
		return false
	return binds[action][0] == keycode


func key_text(action: String) -> String:
	if not binds.has(action) or binds[action].is_empty():
		return "-"
	return OS.get_keycode_string(binds[action][0])


## Rebinds action to exactly one key. If the key was already bound to another action,
## they cleanly swap keys so each action always maintains exactly one unique key.
func rebind(action: String, code: int) -> void:
	if code == KEY_NONE or code == KEY_ESCAPE:
		return
	var old_code: int = binds[action][0] if (binds.has(action) and not binds[action].is_empty()) else DEFAULTS[action][0]
	for a: String in ACTIONS:
		if a != action and binds.has(a) and binds[a].has(code):
			binds[a] = [old_code]
	binds[action] = [code]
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
	volume = clampi(int(cf.get_value("audio", "volume", DEFAULT_VOLUME)), 0, 100)
	muted = false   # mute is not remembered: every launch starts with sound, at the saved volume
	if int(cf.get_value("meta", "version", 1)) < VERSION:
		reset_keys(true)
		return   # refreshed to clean single-key defaults
	for a: String in ACTIONS:
		var saved: Variant = cf.get_value("keys", a, null)
		if saved is Array:
			var valid_key := -1
			for k: Variant in saved:
				if k is int and k > 0:
					valid_key = k
					break
			if valid_key > 0:
				binds[a] = [valid_key]
		elif saved is int and saved > 0:
			binds[a] = [saved]
