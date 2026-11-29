extends Node
## Sound for Lari Mamak: level music, ambience (city traffic, jungle, sea ...), sound effects and enemy / boss voices.
## All sounds are the WAV files in res://assets/audio (made by tools/gen_audio.py). Volume and mute are handled by
## settings.gd on the Master bus, so every player here follows them automatically.

const DIR := "res://assets/audio/"
const SCENES: Array[String] = ["city", "mountain", "jungle", "sea", "heritage", "melaka"]
const MUSIC_DB := -15.0           # Lowered from -7.0: softer music background
const AMB_DB := -16.0             # Lowered from -9.0: gentle background ambience
const SFX_BASE_DB := -3.0         # Headroom protection so SFX don't clip or overpower
const INTRO_DB_OFFSET := -6.02   # opening music at half volume (half amplitude = -6 dB)
const SFX_POOL := 14
const TALK_DB_OFFSET := -6.02     # conversation music at half volume
## Where in the mp3 each Mario-based track starts (and loops back to), so the talk music differs from the intro.
const MUSIC_FROM := {"m_talk": 45.0}
## Sounds that are not WAVs in DIR, or remapped to clean, upbeat tracks.
const EXTRA := {
	"m_intro": "res://Mario op sound.mp3",
	"m_talk": "res://Mario op sound.mp3",
	"m_mountain": "res://assets/audio/m_melaka.wav",
	"m_heritage": "res://assets/audio/m_sea.wav",
}

## Which voice each enemy makes.
const VOICE := {
	"monkey": "v_monkey", "cat": "v_cat", "pigeon": "v_bird", "rabbit": "v_rabbit", "squirrel": "v_squirrel",
	"butterfly": "v_flutter", "orangutan": "v_grunt", "turtle": "v_turtle", "hornbill": "v_honk",
	"proboscis": "v_grunt", "elephant": "v_elephant", "kingfisher": "v_bird", "biawak": "v_hiss",
	"seagull": "v_honk", "kancil": "v_kancil", "swiftlet": "v_bird", "pocong": "v_pocong", "singa": "v_roar",
	"barrel": "v_barrel",
}

var cache := {}
var music: AudioStreamPlayer
var amb: AudioStreamPlayer
var pool: Array[AudioStreamPlayer] = []
var next_pool := 0
var music_cur := ""
var music_want := ""
var music_vol := 0.0
var amb_cur := ""
var amb_want := ""
var amb_vol := 0.0
var duck := 1.0              # 1 = normal, lower = music quieter (pause, death)
var prev_state := ""
var jingle_t := 0.0         # music stays quiet while a jingle (win / game over / start) plays


func _ready() -> void:
	music = AudioStreamPlayer.new()
	amb = AudioStreamPlayer.new()
	add_child(music)
	add_child(amb)
	for i in SFX_POOL:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)


func get_stream(nm: String, looped := false) -> AudioStream:
	var key := nm + ("#loop" if looped else "")
	if cache.has(key):
		return cache[key]
	var path: String = str(EXTRA.get(nm, DIR + nm + ".wav"))
	var s: AudioStream = load(path) if ResourceLoader.exists(path) else null
	if s != null and looped and s is AudioStreamMP3:
		var m := (s as AudioStreamMP3).duplicate() as AudioStreamMP3
		m.loop = true
		m.loop_offset = float(MUSIC_FROM.get(nm, 0.0))
		s = m
	elif s != null and looped and s is AudioStreamWAV:
		var w := (s as AudioStreamWAV).duplicate() as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(round(w.get_length() * w.mix_rate))
		s = w
	cache[key] = s
	return s


## One-shot effect. `db` quietens it, `pitch` shifts it; a little random pitch keeps repeats from sounding identical.
func sfx(nm: String, db := 0.0, pitch := 1.0, jitter := 0.03) -> void:
	var s := get_stream(nm)
	if s == null:
		return
	var p: AudioStreamPlayer = null
	for k in SFX_POOL:
		var cand := pool[(next_pool + k) % SFX_POOL]
		if not cand.playing:
			p = cand
			next_pool = (next_pool + k + 1) % SFX_POOL
			break
	if p == null:
		p = pool[next_pool]
		next_pool = (next_pool + 1) % SFX_POOL
	p.stream = s
	p.volume_db = SFX_BASE_DB + db
	p.pitch_scale = pitch * (1.0 + randf_range(-jitter, jitter))
	p.play()


## Effect that fades with distance (enemies, vents, splashes off screen). Silent beyond `max_dist`.
func sfx_at(nm: String, dist: float, max_dist := 900.0, db := 0.0, pitch := 1.0) -> void:
	if dist >= max_dist:
		return
	var v := 1.0 - dist / max_dist
	sfx(nm, db + linear_to_db(v * v), pitch)


func voice_of(animal: String) -> String:
	return str(VOICE.get(animal, ""))


func jingle(nm: String, length: float) -> void:
	sfx(nm, 0.0, 1.0, 0.0)
	jingle_t = length


## Called every frame with what the game is doing. Chooses the music / ambience and fades between them.
func update(dt: float, state: String, level: int, boss_active: bool, boss_done: bool) -> void:
	var lvl := clampi(level, 0, SCENES.size() - 1)
	match state:
		"play", "dead", "talk", "pause", "story_play":
			music_want = "m_boss" if (boss_active and not boss_done) else "m_" + SCENES[lvl]
			amb_want = "a_" + SCENES[lvl]
		"cutscene", "win", "over":
			music_want = ""
			amb_want = ""
		"intro":
			music_want = "m_intro"
			amb_want = "a_rain"
		"story":
			music_want = "m_talk"
			amb_want = ""
		_:
			music_want = "m_title"
			amb_want = ""
	# jingles on screen changes
	if state != prev_state:
		match state:
			"over":
				jingle("over", 8.5)
			"cutscene":
				jingle("win", 5.5)
			"win":
				if prev_state != "cutscene":
					jingle("win", 5.5)
			"play":
				if prev_state in ["story", "menu", "over", "win", "title"]:
					jingle("start", 2.2)
		prev_state = state
	jingle_t = maxf(0.0, jingle_t - dt)
	var target_duck := 1.0
	if state == "pause":
		target_duck = 0.35
	elif state == "dead":
		target_duck = 0.2
	elif jingle_t > 0.0:
		target_duck = 0.25
	duck = move_toward(duck, target_duck, dt * 2.5)
	_fade(music, "music", dt, MUSIC_DB + (INTRO_DB_OFFSET if state == "intro" else (TALK_DB_OFFSET if state == "story" else 0.0)), duck)
	_fade(amb, "amb", dt, AMB_DB + (3.0 if (lvl == 0 and music_want == "m_city") else 0.0), 1.0 if not boss_active else 0.5)


func _fade(p: AudioStreamPlayer, which: String, dt: float, base_db: float, mult: float) -> void:
	var want: String = music_want if which == "music" else amb_want
	var cur: String = music_cur if which == "music" else amb_cur
	var vol: float = music_vol if which == "music" else amb_vol
	if want != cur:
		vol -= dt * 2.2
		if vol <= 0.0:
			vol = 0.0
			cur = want
			if want == "":
				p.stop()
			else:
				var s := get_stream(want, true)
				if s != null:
					p.stream = s
					p.play(float(MUSIC_FROM.get(want, 0.0)))
				else:
					cur = ""
	else:
		vol = minf(1.0, vol + dt * 1.2)
	if which == "music":
		music_cur = cur
		music_vol = vol
	else:
		amb_cur = cur
		amb_vol = vol
	p.volume_db = base_db + linear_to_db(maxf(vol * mult, 0.0001))
