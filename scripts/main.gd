extends Node2D
## LARI MAMAK! - a Mario-style platformer starring a mamak uncle running through Kuala Lumpur.
## Everything (level, physics, graphics) is generated in code.

const T := 48                # tile size
const W := 240               # level width in tiles
const H := 15                # level height in tiles
const SCREEN_W := 1280.0
const GROUND_Y := 13         # first ground row
const GRAVITY := 1900.0
<<<<<<< HEAD
const FLAG_X := 230
const LEVEL_TIME := 150.0   # 2 min 30 s per level
=======
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3

const PLAYER_SIZE := Vector2(56, 104)
const PLAYER_SCALE := 1.95
const ENEMY_SIZE := Vector2(80, 72)
const ENEMY_SCALE := 2.0     # enemy art is drawn at 40x36, then scaled up to the hitbox

<<<<<<< HEAD
# boss arena: one full flat screen at the end of the road
const BOSS_SIZE := Vector2(180, 180)
const BOSS_HP := 3
const ARENA_L := float(W) * T - SCREEN_W   # the boss room is one full screen wide, so there is space to dodge
const BOSS_TRIGGER_X := ARENA_L + 1.0 * T
=======
# boss arena: flat ground after the stairs
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3

var flag_x := 150            # goal portal column (set per level in build_level)
var boss_hp := 3
var arena_l := 144.0 * T
var boss_trigger_x := 146.0 * T
var boss_spawn_x := 7400.0
var checkpoint_cols: Array = []   # tile columns of the checkpoints (first one unlocks dash)
var theme: Dictionary = {}   # visual theme of the current level (see levels.gd)
var boss_name := "RAJA DURIAN"
var boss_style := "durian"
var boss_body := Color("b5c24a")
var boss_spike := Color("5f7d27")
var boss_size := Vector2(96, 96)
var boss_speed := 1.0
var boss_cd := 1.9           # seconds between attacks (shrinks as the boss is hurt)
var boss_stun := 1.3
var boss_attacks: Array = ["leap", "bolt"]
var boss_special := ""       # signature skill: durian_rain | fire_pillars | stampede | barrage
var boss_hazards: Array = [] # telegraphed hazards: {kind, skin, x, y, t, tele, fired}
var enemy_speed := 1.0
var level_time := 300.0
var grid := {}               # Vector2i -> String tile type
var bumps := {}              # Vector2i -> remaining bump anim time
var coins: Array = []        # Vector2 positions (each one is a piece of food)
var coin_kind: Array = []    # food type per coin, same order as coins
var enemies: Array = []      # Dictionaries
var particles: Array = []    # Dictionaries
var popups: Array = []       # floating score text
var boss := {}               # end-of-level boss state (see reset_boss)
var boss_shots: Array = []   # plasma bolts fired by the boss

var state := "intro"         # intro, profiles, name, title, menu, settings, help, pause, play, dead, over, win, cutscene

# level select
const PER_PAGE := 4
const COLS := 2
<<<<<<< HEAD
const LEVEL_COUNT := 6      # one per region (2 menu pages)
var levels: Array = []
=======
const LEVEL_COUNT := 16     # 4 pages x 4 levels
var levels: Array = []
var unlocked := 0            # highest level index the player may start (saved to user://progress.cfg)
const SAVE_PATH := "user://progress.cfg"
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
var menu_sel := 0
var cur_level := 0
var t := 0.0
var cam_x := 0.0

var p_pos := Vector2.ZERO
var p_vel := Vector2.ZERO
var p_on_floor := false
var p_face := 1
var p_anim := 0.0
var coyote := 0.0
var jump_buffer := 0.0
var jump_prev := false
var checkpoint := Vector2.ZERO
var dead_timer := 0.0

var score := 0
var coin_count := 0
var lives := 3
var time_left := 150.0

# abilities / power-ups
var air_jumps := 1
var dash_unlocked := false
var dash_t := 0.0
var dash_cd := 0.0
var dash_prev := false
var scoop_prev := false
var has_throw := false      # thrown roti is only usable after the first roti pickup
var weapon_hint_cd := 0.0
var walk_dist := 0.0          # total distance walked, drives the footsteps
var jump_latch := false      # a jump key press seen by _input between two frames
var scoop_latch := false
var throw_latch := false
var dash_latch := false
var jump_hold_t := 0.0
var throw_prev := false
const SWING_TIME := 0.16    # duration of the paddle attack animation
var scoop_t := 0.0          # >0 while the paddle swing is active
var scoop_cd := 0.0
var scoop_hit := {}         # enemies already hit by this swing
var roti_ammo := 0          # thrown roti left
var thrown: Array = []      # roti flying through the air
var wall_t := 0.0           # invisible-wall power-up (seconds left)
var ghost_t := 0.0          # fast-foot / extra powers: generic timers per level theme
var star_t := 0.0
var haste_t := 0.0
var shield := false
var invuln := 0.0
var speed_t := 0.0
var magnet_t := 0.0
var powerups: Array = []     # {p: Vector2, type: String}
var power_blocks := {}       # Vector2i -> power-up type hidden in that ? block

# touch controls
var touches := {}            # finger index -> screen position
var show_touch := false

var font: Font
var settings: Node           # settings.gd: key bindings, volume, mute, god mode
var audio: Node              # audio.gd: music, ambience, sound effects, enemy voices
var voice_cd := {}           # enemy -> seconds until it may make a sound again
var step_t := 0.0

# main menu / pause / settings screens
const TITLE_ITEMS: Array[String] = ["PLAY", "SETTINGS", "HELP", "QUIT"]
const PAUSE_ITEMS: Array[String] = ["RESUME", "SETTINGS / CONTROLS", "HELP", "RESTART LEVEL", "LEVEL SELECT"]

# intro story: one panel per entry, typed out, auto-advances (ENTER = next, ESC = skip)
const INTRO_TEXT: Array[String] = [
	"Before dawn in Kuala Lumpur, Arjun lifts the shutter of his family mamak shop and finds every shelf EMPTY. A note on the counter: 'Thanks for the food. Signed, King Durian. P.S. Your Wi-Fi password is too easy.'",
	"From Genting to Sarawak, Sabah, Penang and Melaka, King Durian's five generals guard the stolen food. Each one holds a state. Each one is very, very smelly.",
	"Arjun has no sword. Only a paddle, a tray of roti canai and a very angry stomach. So he RUNS. Six states. Six bosses. One breakfast to save.",
]
# NPCs standing in the level. Walk up to one to talk (ENTER = next line).
const NPCS := [
	{"x": 13, "name": "Aunty Limah", "role": "Nasi Lemak Seller", "badge": "c75b7a",
	 "look": {"sprite": "kak_limah", "shirt": "c75b7a", "skirt": "8a3f5a", "style": "tudung", "hair": "e8d9c8", "skin": "c98f5c"}, "lines": [
		["Aunty Limah", "Arjun! Why are you running so early? Somebody chasing you, or are you chasing somebody?"],
		["Arjun", "Aunty, King Durian stole all the food from our food stall!"],
		["Aunty Limah", "Oh no, that durian again? Last month he stole my cekodok. I only found the plate."],
		["Arjun", "...How did he even carry a plate?"],
		["Aunty Limah", "Do not ask. Just run. And mind the drains, they have no manners."]]},
	{"x": 30, "name": "Ah Seng", "role": "Coffee Shop Uncle", "badge": "4f78b5",
	 "look": {"sprite": "ah_seng", "shirt": "f2efe6", "pants": "4a4a52", "style": "short", "hair": "2a2a2e", "skin": "e0b890", "extra": "glasses"}, "lines": [
		["Ah Seng", "Eh Arjun, iced coffee? Today special, only RM2. Yesterday special also RM2."],
		["Arjun", "Uncle Seng, every day is special?"],
		["Ah Seng", "Of course! Everything special, except the customer's complaint. That one, no special."],
		["Arjun", "I need to catch King Durian."],
		["Ah Seng", "Durian? Not in my shop. Smell stays three days. Go go, jump over the bins!"]]},
	{"x": 49, "name": "Mr Samad", "role": "Retired Runner", "badge": "5f8f6a",
	 "look": {"sprite": "pak_samad", "shirt": "7a8a4a", "pants": "5a5a50", "style": "songkok", "hair": "1c1714", "skin": "b98450", "extra": "beard"}, "lines": [
		["Mr Samad", "Eh, Arjun! Sit sit. I was a famous runner in my days, you know."],
		["Arjun", "Sir, I am in a hurry. The King is waiting."],
		["Mr Samad", "Once I ran from KL to Klang. By bus. Because I missed my bus."],
		["Arjun", "That is not running, Sir."],
		["Mr Samad", "Same destination, less sweat. Free advice: jump twice if once is not enough. No GST."]]},
	{"x": 70, "name": "Mei Ling", "role": "Cendol Stall Owner", "badge": "d09a2e",
	 "look": {"sprite": "mei_ling", "shirt": "e6c34a", "pants": "3a3a4a", "style": "long", "hair": "14110f", "skin": "e6c29c"}, "lines": [
		["Mei Ling", "Arjun! Cendol or ais kacang? Quick, the queue is longer than the LRT."],
		["Arjun", "No time! Have you seen a big durian with a crown?"],
		["Mei Ling", "The loud one? He asked me for a discount. On stolen goods."],
		["Arjun", "What did you say?"],
		["Mei Ling", "I said no. Ten percent only for regulars. Go, I will save you a bowl."]]},
	{"x": 90, "name": "Jasvir Singh", "role": "Lorry Driver", "badge": "c8602a",
	 "look": {"sprite": "jasvir", "shirt": "e0903a", "pants": "2f3a52", "style": "turban", "hair": "2f5fa8", "skin": "b98450", "extra": "beard"}, "lines": [
		["Jasvir", "Oi Arjun! My lorry is stuck. Not engine problem, parking problem."],
		["Arjun", "Uncle Jas, who parked in front of you?"],
		["Jasvir", "Nobody. I parked myself. Now I cannot get out. Very clever, no?"],
		["Arjun", "...Should I push?"],
		["Jasvir", "No no, run! King Durian is faster than my lorry. And he does not pay toll."]]},
	{"x": 104, "name": "Little Danial", "role": "Primary School Boy", "badge": "d97a2a",
	 "look": {"sprite": "danial", "shirt": "d97a2a", "pants": "2a3f6a", "style": "short", "hair": "1c1714", "skin": "d09a68", "extra": "kids"}, "lines": [
		["Little Danial", "Abang! I saw the King! He is SO big. And he smells like Pasar Malam!"],
		["Arjun", "Danial, why are you not in school?"],
		["Little Danial", "Field trip. Research on durian. Very serious."],
		["Arjun", "Does Mak know?"],
		["Little Danial", "...The boss room is at the end of the road. Once you go in, no coming out. Good luck. I did not see you."]]},
	{"x": 135, "name": "Uncle Raju", "role": "Teh Tarik Master", "badge": "2f5fa8",
	 "look": {"sprite": "raju", "shirt": "e8e8e8", "pants": "2f5fa8", "style": "short", "hair": "1c1714", "skin": "9a6238", "extra": "beard"}, "lines": [
		["Uncle Raju", "Arjun! Careful ahead, got many spikes. The council says it is 'decorative'."],
		["Arjun", "Decorative? They hurt!"],
		["Uncle Raju", "That is why it is called 'sharp design'. Jump early, jumping is free. Unlike the parking."],
		["Arjun", "Thanks Uncle. Wait, why is there a spike on a pavement?"],
		["Uncle Raju", "Nobody knows. We stopped asking in 2009."]]},
	{"x": 165, "name": "Priya", "role": "Night Nurse", "badge": "3a9a8a",
	 "look": {"sprite": "priya", "shirt": "3a9a8a", "skirt": "e6c34a", "style": "long", "hair": "14110f", "skin": "9a6238", "extra": "bindi"}, "lines": [
		["Priya", "Arjun! You are bleeding. Oh wait, that is sambal. You are fine."],
		["Arjun", "I tripped on a chair, Aunty Priya."],
		["Priya", "Everyone trips on the chairs. We should put a sign. 'Warning: Chair'."],
		["Arjun", "That sign would also be a chair."],
		["Priya", "Then the system works. Drink water, run slowly, fight the durian bravely."]]},
	{"x": 182, "name": "Dayang", "role": "Tour Guide, Sarawak", "badge": "8a3f5a",
	 "look": {"sprite": "dayang", "shirt": "8a3f5a", "skirt": "2a2a3a", "style": "bun", "hair": "1c1714", "skin": "d0a070", "extra": "sash"}, "lines": [
		["Dayang", "Hello Arjun! I came all the way from Kuching to see the Petronas Towers."],
		["Arjun", "They are behind you, Dayang."],
		["Dayang", "Ah! So tall! In Sarawak we only have tall stories. This one is real."],
		["Arjun", "Do you want a photo?"],
		["Dayang", "Later! First, defeat the durian. Then I will post: 'KL has a durian king'."]]},
	{"x": 194, "name": "Teacher Aina", "role": "Secondary Teacher", "badge": "7a5aa8",
	 "look": {"sprite": "cikgu_aina", "shirt": "7a5aa8", "skirt": "4a3a68", "style": "tudung", "hair": "d9a0c0", "skin": "c98f5c"}, "lines": [
		["Teacher Aina", "Arjun! Good to see you. Did you do your homework?"],
		["Arjun", "Teacher, I am running from a durian king."],
		["Teacher Aina", "Excuses. The durian is 'late', you are 'late'. Same thing."],
		["Arjun", "...That does not make sense."],
		["Teacher Aina", "Neither does the boss room. Go on. I will mark you after. Pass or fail, depends on the roti."]]},
]
# Each level has a KL landmark theme, its own palette and exactly 3 NPCs: [cast index, tile column].
const THEMES := [
	{"name": "KLCC Twin Towers", "desc": "Kuala Lumpur", "seed": 11, "hazard": "hole", "scene": "city", "powers": ["roti", "speed", "wall"], "boss_hp": 8, "boss": "monkey", "boss_name": "GENERAL MONKEY", "tint": ["7a5233", "e8c9a0"],
	 "sky": ["8fb4cf", "dfe6e4", "efe1cc"], "far": ["b4c3cf", "bcc9d3", "c3ced7", "b9c7d2"],
	 "near": ["c4b8aa", "beb2a4", "c9bdae", "b8ac9f", "c1b5a7"], "ground": "7d7164",
	 "foods": ["nasi", "satay"], "animals": ["monkey", "cat", "pigeon"], "ai": "jump", "shot": ["f2d83a", "a8883a"], "lob": "f2d83a",
	 "lm": [["petronas", 600], ["kl_tower", 1450], ["merdeka118", 2050]],
	 "npcs": [
	 [0, 13, "Aunty Limah", "Nasi Lemak Seller", [
		["Aunty Limah", "Arjun! Why are you running so early? In KL, only taxis and thieves are awake at this hour."],
		["Arjun", "Aunty, King Durian stole our whole food stall stock!"],
		["Aunty Limah", "That durian again? Last week he stole my sambal. I only found the spoon."],
		["Aunty Limah", "Go up the road, past the Twin Towers. Follow the smell. You cannot miss it."]]],
	 [7, 85, "Priya", "LRT Station Master", [
		["Priya", "Arjun! Mind the gap. Not the platform gap. The gap in your plan."],
		["Arjun", "I do not have a plan, Aunty Priya."],
		["Priya", "Then you are on schedule. Even the train is late today. Go go, KLCC is straight ahead."]]],
	 [6, 135, "Uncle Raju", "Teh Tarik Master", [
		["Uncle Raju", "Arjun! Careful, got many spikes ahead. The council says they are 'decorative'."],
		["Arjun", "Decorative? They hurt!"],
		["Uncle Raju", "That is why it is called sharp design. Jump early, jumping is free. Unlike the parking."]]]]},
	{"name": "Genting Skyworld", "desc": "Genting Highlands", "seed": 23, "hazard": "clay", "scene": "mountain", "powers": ["roti", "haste", "magnet"], "boss_hp": 9, "terrain": "grass", "boss": "strawberry", "boss_name": "GENERAL STRAWBERRY", "tint": ["e0405a", "3f9a3a"],
	 "sky": ["7f9fb0", "c9d9da", "e6eeee"], "far": ["9fb4b8", "a9bdc0", "b3c6c8", "a5babd"],
	 "near": ["aab8ae", "a2b0a6", "b2bfb4", "9aa89e", "a8b6ac"], "ground": "5f6e66",
	 "foods": ["strawberry", "steamboat"], "animals": ["rabbit", "squirrel", "butterfly"], "ai": "jump", "shot": ["e0405a", "3f9a3a"], "lob": "e0405a",
	 "lm": [["genting_hill", 500], ["cable", 1200], ["genting_hotel", 1850]],
	 "npcs": [
	 [3, 22, "Mei Ling", "Cable Car Operator", [
		["Mei Ling", "Arjun! The cable car is broken, but do not worry. I give you a discount on the thing that does not work."],
		["Arjun", "No time, Aunty! Someone stole my food again."],
		["Mei Ling", "King Strawberry? Last week durian, this week strawberry. Everybody wants to be king in the cold."]]],
	 [5, 95, "Little Danial", "Snow World Visitor", [
		["Little Danial", "Abang! It is SO cold. My nose is a fridge. My sneeze froze in the air!"],
		["Arjun", "Danial, where is your teacher?"],
		["Little Danial", "In the casino. I mean, the museum. Please do not tell Mak."]]],
	 [4, 170, "Jasvir Singh", "Highland Bus Driver", [
		["Jasvir Singh", "Eh Arjun! Genting road has 21 corners. I count every one. Yesterday I counted 22. Cannot be, so I closed my eyes."],
		["Arjun", "Uncle, you are scaring me."],
		["Jasvir Singh", "Relax. The Strawberry King is easy. His head is soft. Only seeds inside."]]]]},
	{"name": "Kuching Waterfront", "desc": "Sarawak", "seed": 37, "hazard": "river", "scene": "jungle", "powers": ["roti", "star", "shield"], "boss_hp": 10, "terrain": "plank", "boss": "crocodile", "boss_name": "GENERAL CROCODILE", "tint": ["f2efe4", "e8742a"],
	 "sky": ["86a8a0", "d9e2cc", "f1e6c4"], "far": ["98b0a0", "a3b8a8", "aebfae", "9db4a4"],
	 "near": ["b8a888", "b0a080", "c0b090", "a89878", "b4a484"], "ground": "7a6a50",
	 "foods": ["kolo", "laksa_sw"], "animals": ["orangutan", "turtle", "hornbill"], "ai": "charge", "shot": ["8a5a2b", "5f7d27"], "lob": "8a7a4a",
	 "lm": [["longhouse", 450], ["dun", 1250], ["cat", 1900]],
	 "npcs": [
	 [8, 30, "Dayang", "Longhouse Host", [
		["Dayang", "Welcome to Sarawak, Arjun! Please leave your shoes outside. And your hurry."],
		["Arjun", "I cannot, Dayang! The King took my food!"],
		["Dayang", "In the longhouse, nobody runs before kolo mee. But fine, go. Mind the crocodile. He is hungry, just like you."]]],
	 [2, 105, "Mr Ibrahim", "Layer Cake Baker", [
		["Mr Ibrahim", "Arjun! Try my Sarawak layer cake. Forty layers, one for every time my wife said I was wrong."],
		["Arjun", "That is a lot of layers, Sir."],
		["Mr Ibrahim", "She is a very patient woman. And I am a very wrong man."]]],
	 [9, 180, "Teacher Aina", "Hornbill Guide", [
		["Teacher Aina", "Look up, Arjun! The hornbill, our state bird. He is the king of the sky."],
		["Arjun", "Teacher, everybody is a king today."],
		["Teacher Aina", "Then be the prince of Sarawak! Beat Tok Buaya and I will give you extra marks."]]]]},
	{"name": "Kinabalu Park", "desc": "Sabah", "seed": 41, "hazard": "sea", "scene": "sea", "powers": ["roti", "wall", "speed"], "boss_hp": 11, "terrain": "grass", "boss": "rafflesia", "boss_name": "GENERAL RAFFLESIA", "tint": ["e6c23a", "7a8a2a"],
	 "sky": ["6f95bd", "c7dbe6", "eaf0ee"], "far": ["8fa4bc", "9aaec4", "a5b8cc", "95a9c0"],
	 "near": ["b4b0a6", "aca89e", "bcb8ae", "a4a096", "b0aca2"], "ground": "6a6860",
	 "foods": ["latok", "tuaran"], "animals": ["proboscis", "elephant", "kingfisher"], "ai": "jump", "shot": ["c8372d", "f4e0c0"], "lob": "c8372d",
	 "lm": [["kinabalu", 800], ["stilt", 1500], ["kinabalu", 2200]],
	 "npcs": [
	 [1, 28, "Ah Seng", "Tea Estate Guide", [
		["Ah Seng", "Arjun! Sabah Tea. Grown in the highlands, very tall. Taller than my bank debt."],
		["Arjun", "Uncle Seng, why are you in Sabah?"],
		["Ah Seng", "Business is business, tea is tea. Go up the mountain. Got a giant flower. She is not friendly."]]],
	 [3, 100, "Mei Ling", "Kinabalu Porter", [
		["Mei Ling", "Arjun! I carry bags up Mount Kinabalu. Four thousand metres. The customers only carry their opinions."],
		["Arjun", "How do you stay so fit?"],
		["Mei Ling", "Every time I stop, a monkey steals my snack. Very good motivation."]]],
	 [6, 175, "Uncle Raju", "Park Ranger", [
		["Uncle Raju", "Careful, Arjun. Ahead is the Rafflesia. Biggest flower in the world. Smells like my cooking."],
		["Arjun", "That bad?"],
		["Uncle Raju", "Worse. Hold your breath and stomp her three times."]]]]},
	{"name": "George Town Street Art", "desc": "Penang", "seed": 53, "hazard": "tar", "scene": "heritage", "powers": ["roti", "ghost", "haste"], "boss_hp": 12, "boss": "wok", "boss_name": "GENERAL WOK", "tint": ["3a3a44", "c8502a"],
	 "sky": ["a4b4c0", "e6e2d6", "f2e4d0"], "far": ["c0b8b0", "c8c0b6", "d0c8bc", "c4bcb2"],
	 "near": ["c9b9a0", "bcae98", "d2c4aa", "b4a690", "c6b69c"], "ground": "857868",
	 "foods": ["ckt", "assam"], "animals": ["biawak", "cat", "seagull"], "ai": "charge", "shot": ["8a5a2b", "5f7d27"], "lob": "f08a3a",
	 "lm": [["komtar", 500], ["pagoda", 1300], ["komtar", 2000]],
	 "npcs": [
	 [1, 26, "Ah Seng", "Char Kuey Teow Hawker", [
		["Ah Seng", "Arjun! Char kuey teow. Wok hei, fire two metres high. My eyebrows are a distant memory."],
		["Arjun", "Uncle, someone stole my food!"],
		["Ah Seng", "In Penang nobody steals food. We argue about it for three hours instead."]]],
	 [3, 98, "Mei Ling", "Heritage Trail Guide", [
		["Mei Ling", "Look, Arjun! Street art! The bicycle kids! Everybody takes a photo here."],
		["Arjun", "I am running from a durian king!"],
		["Mei Ling", "Photo first, durian later. Your Instagram needs this."]]],
	 [7, 172, "Priya", "Nasi Kandar Boss", [
		["Priya", "Arjun! Nasi kandar. The gravy is mixed three times. Never ask which curry. Just say banjir."],
		["Arjun", "Banjir?"],
		["Priya", "Flood! Flood the rice! Now run, the Bos is waiting."]]]]},
	{"name": "A Famosa, Melaka", "desc": "Melaka", "seed": 67, "hazard": "river", "scene": "melaka", "powers": ["roti", "star", "wall"], "boss_hp": 18, "boss": "durian", "boss_name": "KING DURIAN", "tint": ["b5c24a", "5f7d27"],
	 "sky": ["b09a90", "ecd8c4", "f4e2cc"], "far": ["c8a898", "d0b0a0", "d8b8a8", "ccac9c"],
	 "near": ["bf9c8a", "b49282", "c8a692", "aa8878", "bc9886"], "ground": "7e6254",
	 "foods": ["dodol", "cendol_gm"], "animals": ["kancil", "monkey", "swiftlet"], "ai": "jump", "shot": ["8a5a2b", "5f7d27"], "lob": "7fd88a",
	 "lm": [["famosa", 500], ["stadthuys", 1250], ["taming", 2000]],
	 "npcs": [
	 [2, 24, "Mr Samad", "Trishaw Rider", [
		["Mr Samad", "Arjun! Trishaw ride, RM20. Flowers, music, free Hello Kitty. Very Melaka."],
		["Arjun", "No time, Sir! The last boss waits at the fort."],
		["Mr Samad", "Everybody is in a hurry here. Even the Dutch, 400 years ago. They also lost."]]],
	 [0, 100, "Aunty Limah", "Dodol Maker", [
		["Aunty Limah", "Arjun! Dodol, stirred for six hours. My arm is now stronger than your King."],
		["Arjun", "Aunty, I hope so."],
		["Aunty Limah", "Eat first. A hero must be sticky, not skinny. Sticky wins."]]],
	 [9, 178, "Teacher Aina", "History Teacher", [
		["Teacher Aina", "Arjun! Here the Portuguese, Dutch and British all fought for Melaka. Now you fight for breakfast."],
		["Arjun", "Same energy, Teacher."],
		["Teacher Aina", "Exactly. History repeats. Go write the next chapter, and bring me cendol."]]]]},
]
const STORY := {
	"pre": [
		[   # level 1: Kuala Lumpur, General Monkey
			["NARRATOR", "Kuala Lumpur. The night market is silent. Somewhere above the Twin Towers, a hundred stolen roti float away in a monkey's sack.", "dark"],
			["GENERAL MONKEY", "Hee hee! King Durian promised me a banana for every mamak I scare. Tonight I scare the BEST mamak in KL.", "dark"],
			["ARJUN", "Give back my roti, monkey. My customers are not scary, but my Mak is.", "calm"],
		],
		[   # level 2: Genting, General Strawberry
			["NARRATOR", "Genting Highlands. Mist hangs on the pines. Behind Monkey's fall, a trail of red footprints leads up the cable car line.", "calm"],
			["GENERAL STRAWBERRY", "So you beat my cousin the monkey. He was always the dumb one. I am sweet. I am cold. And I will turn you into jam.", "dark"],
			["ARJUN", "Another fruit with a title. Does King Durian only hire snacks?", "calm"],
		],
		[   # level 3: Sarawak, General Buaya
			["NARRATOR", "Sarawak. The river is wide and brown. The strawberry's last words were a name: Buaya, the crocodile general of the longhouse rivers.", "dark"],
			["GENERAL CROCODILE", "The strawberry melted. How sad. I do not melt. I EAT. And tonight, mamak, you are the special.", "dark"],
			["ARJUN", "Uncle Croc, I am too spicy to eat. Ask anyone in Penang.", "calm"],
		],
		[   # level 4: Sabah, General Rafflesia
			["NARRATOR", "Sabah. Past the sea, on Mount Kinabalu, the biggest flower in the world is blooming. It smells like trouble.", "calm"],
			["GENERAL RAFFLESIA", "Sarawak's crocodile fell. Everyone forgets the flower, because I only bloom once. Tonight is my night.", "dark"],
			["ARJUN", "Petals are pretty. Poison is not. Where is the roti?", "calm"],
		],
		[   # level 5: Penang, General Wok
			["NARRATOR", "Penang. George Town burns with wok fire. Four generals are down. Only the Wok stands between Arjun and the King's last stronghold.", "storm"],
			["GENERAL WOK", "I have fried a thousand heroes. Wok hei, mamak! You will taste my fire and beg for water.", "dark"],
			["ARJUN", "I make teh tarik at two metres high. Your fire is warm, not hot.", "calm"],
		],
		[   # level 6: Melaka, the King
			["NARRATOR", "Melaka. A Famosa stands ruined against a blood-red sky. At the top of the fort, on a throne of stolen food, sits the Overlord himself.", "storm"],
			["KING DURIAN", "FIVE GENERALS. FIVE. And you walk up my fort in sandals. Mamak, I have ruled this land for a thousand smells.", "storm"],
			["ARJUN", "Give my family's food back, King. Or I throw you into the sea.", "calm"],
			["KING DURIAN", "Then come, little mamak. Come die among my minions. This is where every dinner ends.", "storm"],
		],
	],
	"post": [
		[   # after level 1
			["ARJUN", "Monkey is down. And in his sack... a map with five red marks. Genting is next.", "calm"],
			["NARRATOR", "High above KL, the King's laughter echoes. His first general has fallen. The second one is already awake.", "dark"],
		],
		[   # after level 2
			["ARJUN", "Strawberry jam, finally. The trail of seeds points to the east. Sarawak.", "calm"],
			["NARRATOR", "In the longhouse rivers, something very large and very old opens one yellow eye.", "dark"],
		],
		[   # after level 3
			["ARJUN", "Crocodile down. There is a flower petal stuck to his tooth. Sabah, then.", "calm"],
			["NARRATOR", "On the mountain, a giant flower turns slowly to face the north, where it can smell Arjun coming.", "dark"],
		],
		[   # after level 4
			["ARJUN", "The flower is quiet at last. One more fire to put out. Penang.", "calm"],
			["NARRATOR", "In George Town, a wok the size of a lorry catches flame. The King's last general is ready.", "storm"],
		],
		[   # after level 5
			["ARJUN", "Four generals gone, the Wok gone. All the red marks lead to one place. Melaka.", "calm"],
			["NARRATOR", "The sky over A Famosa turns red. The Overlord rises from his throne. He knows the mamak is coming. He is waiting.", "storm"],
		],
	],
	"epilogue": [
		["NARRATOR", "King Durian falls. The stench lifts from Malaysia for the first time in a thousand years.", "calm"],
		["ARJUN", "Aunty Limah, Uncle Raju, everybody... the food is back. Open the shutters. Breakfast is on me.", "calm"],
		["NARRATOR", "And so, as the sun rises over a hundred roti canai, the whole street queues up. Another morning at the mamak shop. THE END.", "calm"],
	],
}
const TALK_RANGE := 110.0
var talk_npc := -1
var talk_line := 0
var talk_t := 0.0
var talked := {}
var lvl_cast: Array = []     # the 3 NPCs of the current level
var npc_x: Array = []        # tile column of each NPC after safe placement

const INTRO_T := 9.0          # seconds per panel
const INTRO_CPS := 30.0       # typewriter speed (characters per second)
const HELP_TITLES: Array[String] = ["CONTROLS", "HOW TO PLAY", "ENEMIES & BOSSES", "POWER-UPS & ITEMS"]
const VOL_BAR := Rect2(690, 0, 190, 12)   # y is filled in per row
var title_sel := 0
var pause_sel := 0
var set_sel := 0
var title_art: Texture2D = null
var set_back := "title"      # screen to return to from settings: title or pause
var rebinding := ""          # action waiting for a key press ("" = none)
var touch_seen := false      # a real touch happened: ignore emulated mouse clicks
var profiles: Node           # profiles.gd: 3 save slots
var prof_sel := 0
var win_sel := 0              # selected button on the level-clear screen
var del_confirm := -1        # slot waiting for "really erase?"
var name_slot := 0
var name_text := ""
var intro_t := 0.0
var help_page := 0
var help_back := "title"
var run_open := false
var climbing := false
var story_beats: Array = []   # [speaker, text, mood] for the story scene being played
var story_i := 0
var story_t := 0.0
var story_after := ""         # what happens when the scene ends: "play", "next" or "end"
var story_kind := "pre"
var barrel_spawns: Array = []
var hazard_cols := {}        # tile columns with no ground: filled with a deadly road hole / tar / river / sea
var drown_kind := ""         # set while the player is sinking into a hazard
var drown_t := 0.0        # a run is in progress and its result is not saved yet


func _ready() -> void:
<<<<<<< HEAD
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC   # big hi-res sprites shrink smoothly
	Input.use_accumulated_input = false   # deliver every input event, none are merged between frames
	for i in LEVEL_COUNT:
		if i < THEMES.size():
			levels.append({"name": THEMES[i]["name"], "desc": THEMES[i]["desc"], "open": true})
		else:
			levels.append({"name": "Level %d" % (i + 1), "desc": "Coming soon", "open": false})
	font = load("res://fonts/LilitaOne-Regular.ttf")
	if ResourceLoader.exists("res://assets/intro_kl_wide.png"):
		intro_tex = load("res://assets/intro_kl_wide.png")
	settings = preload("res://scripts/settings.gd").new()
	add_child(settings)
	audio = preload("res://scripts/audio.gd").new()
	add_child(audio)
	profiles = preload("res://scripts/profiles.gd").new()
	add_child(profiles)
	show_touch = (OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")) and DisplayServer.is_touchscreen_available()
=======
	levels = preload("res://scripts/levels.gd").all()
	font = ThemeDB.fallback_font
	settings = preload("res://scripts/settings.gd").new()
	add_child(settings)
	show_touch = DisplayServer.is_touchscreen_available()
	load_progress()
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
	build_level()
	reset_player()


# ---------------------------------------------------------------- level ---

func set_t(x: int, y: int, k: String) -> void:
	grid[Vector2i(x, y)] = k


func rand_row(rng: RandomNumberGenerator, n: int, q: float) -> String:
	var out := ""
	for i in n:
		out += "?" if rng.randf() < q else "B"
	return out


func build_level() -> void:
	grid.clear()
	coins.clear()
	enemies.clear()
<<<<<<< HEAD
	sky_drops.clear()
	sky_cd = 2.5
	powerups.clear()
	power_blocks.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = int(th()["seed"])
	var diff := clampi(cur_level, 0, 5)
	var keep: Array = [75, 155, 210]
	for pair: Array in th()["npcs"]:
		keep.append(int(pair[1]))
	var gaps := {}
	var houses := 0
	var x := 22
	while x < 188:
		var near_keep := false
		for kx: int in keep:
			if x + 14 > kx - 4 and x < kx + 4:
				near_keep = true
		if near_keep:
			x += 4
			continue
		var roll := rng.randi() % 100
		var span := 8
		if roll < 32:
			# a hole in the road: nothing floats over it, just food in an arc to jump for
			var w := 2 + rng.randi() % 2
			for k in w:
				gaps[x + 2 + k] = true
				var arc := sin(float(k + 1) / float(w + 1) * PI)
				coins.append(Vector2((x + 2 + k + 0.5) * T, (GROUND_Y - 2.0) * T - arc * 90.0))
			span = w + 5
		elif roll < 44:
			# a street mailbox hung in the middle of a clear stretch of road: head-butt it for a power-up
			set_t(x + 4, 8, "M")
			for k in 3:
				coins.append(Vector2((x + 3 + k + 0.5) * T, (GROUND_Y - 1.4) * T))
			span = 8
		elif roll < 56:
			obstacle(x + 1, 2, "BN" if rng.randf() < 0.5 else "CH")
			for k in 2:
				coins.append(Vector2((x + 1 + k + 0.5) * T, (GROUND_Y - 4.2) * T))
			span = 7
		elif roll < 64 and diff >= 1:
			set_t(x + 1, GROUND_Y - 1, "X")
			set_t(x + 2, GROUND_Y - 1, "X")
			for k in 4:
				var arc2 := sin(float(k + 1) / 5.0 * PI)
				coins.append(Vector2((x + k + 0.5) * T, (GROUND_Y - 2.0) * T - arc2 * 110.0))
			span = 6
		elif roll < 86 and houses < 8 and x + 14 < 188:
			# a building in the way of the road: climb the stairs, cross the roof, walk down the other side
			houses += 1
			for i in 4:
				for j in i + 1:
					set_t(x + i, GROUND_Y - 1 - j, "ST")
					set_t(x + 12 - i, GROUND_Y - 1 - j, "ST")
			for bx in range(x + 4, x + 9):
				for by in range(9, GROUND_Y):
					set_t(bx, by, "R")
			for k in 5:
				coins.append(Vector2((x + 4 + k + 0.5) * T, 8.4 * T))
			span = 14
		elif roll < 93:
			# steam / fire vent: erupts on a timer. Wait for it to go quiet, then jump across
			set_t(x + 2, GROUND_Y - 1, "F")
			set_t(x + 3, GROUND_Y - 1, "F")
			for k in 4:
				coins.append(Vector2((x + 1 + k + 0.5) * T, (GROUND_Y - 3.0) * T - sin(float(k) / 3.0 * PI) * 50.0))
			span = 7
		else:
			# a barrel rolls in from the right: jump it, or hit it with a roti
			add_enemy(x + 6, "barrel")
			span = 8
		x += span

	for cx in range(116, 126):
		gaps.erase(cx)
	hazard_cols = gaps.duplicate()
	water_spots.clear()
	if str(th()["hazard"]) in ["river", "sea"]:
		var run_start := -1
		for gx in range(0, W + 1):
			if gaps.has(gx) and run_start < 0:
				run_start = gx
			elif not gaps.has(gx) and run_start >= 0:
				water_spots.append((float(run_start + gx) * 0.5) * T)
				run_start = -1
	for gx in range(W):
		if gaps.has(gx):
			continue
		set_t(gx, GROUND_Y, "G")
		set_t(gx, GROUND_Y + 1, "D")

	# enemies: more of them, and nastier kinds, as the regions go on
	var step := 9 - mini(diff, 3) - (2 if cur_level >= 5 else 0)
	var ex := 16
	while ex < 205:
		var skip := false
		for kx: int in keep:
			if absi(ex - kx) < 5:
				skip = true
		if not skip:
			var er := rng.randi() % 100
			if cur_level >= 5:
				er = 20 + er * 80 / 100 if er % 3 != 0 else er   # more rollers and flyers on the last level
			if er < 45 or diff == 0 and er < 70:
				add_enemy(ex, "drone")
			elif er < 75:
				add_enemy(ex, "roller")
			else:
				add_enemy(ex, "flyer")
		ex += step + rng.randi() % 3

	guard_name = "pocong"
	add_enemy(98, "guard")
	guard_name = "singa"
	add_enemy(168, "guard")
	for ci in range(coins.size() - 1, -1, -1):
		if ci % 2 == 1:
			coins.remove_at(ci)
	# the ends of the road stay open: nothing is built at the edges, only ground (blocks live in the middle)
	for tp: Vector2i in grid.keys().duplicate():
		var gk: String = grid[tp]
		if (tp.x < 20 or tp.x >= 190) and gk != "G" and gk != "D":
			grid.erase(tp)
			power_blocks.erase(tp)
	for tp: Vector2i in grid.keys().duplicate():
		if grid[tp] == "F" and tp.x >= 112 and tp.x <= 130:
			grid.erase(tp)
	for ci in range(coins.size() - 1, -1, -1):
		if coins[ci].x < 20 * T or coins[ci].x > 190 * T:
			coins.remove_at(ci)
	clear_obstacle_headroom()
	clear_spring_headroom()
	fix_blocks()
	# mailboxes hold every power-up: make sure there are at least 6 on clear, flat road, then deal the power-ups out
	var mails: Array = []
	for mtp: Vector2i in grid.keys():
		if grid[mtp] == "M":
			mails.append(mtp)
	var mcx := 30
	while mails.size() < 6 and mcx < 185:
		var okc := true
		for kx2: int in keep:
			if absi(mcx - kx2) < 6:
				okc = false
		for mt: Vector2i in mails:
			if absi(mt.x - mcx) < 14:
				okc = false
		for dx in range(-3, 4):
			if grid.get(Vector2i(mcx + dx, GROUND_Y), "") != "G" or hazard_cols.has(mcx + dx):
				okc = false
			for dy in range(1, GROUND_Y):
				if grid.has(Vector2i(mcx + dx, GROUND_Y - dy)):
					okc = false
		if okc:
			set_t(mcx, 8, "M")
			mails.append(Vector2i(mcx, 8))
			mcx += 14
		else:
			mcx += 1
	var pw: Array = th()["powers"]
	for mi in mails.size():
		power_blocks[mails[mi]] = pw[0] if mi % 2 == 0 else pw[1 + (mi / 2) % 2]
	clear_unreachable_food()
	# a few foods in the open on solid ground (ground-level lines, never over a hazard)
	var fx := 16
	while fx < 205:
		if not hazard_cols.has(fx) and not hazard_cols.has(fx + 1) and not hazard_cols.has(fx + 2) and grid.has(Vector2i(fx, GROUND_Y)) and rng.randf() < 0.5:
			var fy := (GROUND_Y - 1.4) * T
			var free := true
			for q in 3:
				if grid.has(Vector2i(fx + q, GROUND_Y - 1)) or grid.has(Vector2i(fx + q, GROUND_Y - 2)):
					free = false
			if free:
				for q in 3:
					coins.append(Vector2((fx + q + 0.5) * T, fy))
		fx += 12 + rng.randi() % 6
	fill_empty_road(rng)
	sanitize_level()
=======
	var L: Dictionary = levels[cur_level]["layout"]
	flag_x = int(L["flag_x"])
	var gaps: Array = L["gaps"]
	for x in W:
		if x in gaps:
			continue
		set_t(x, GROUND_Y, "G")
		set_t(x, GROUND_Y + 1, "D")

	# floating block rows
	for r in L["rows"]:
		block_row(int(r[0]), int(r[1]), str(r[2]))

	# conduits (pipes)
	for pp in L["pipes"]:
		pipe(int(pp[0]), int(pp[1]))

	# stairs: one column per height
	for st in L["stairs"]:
		var heights: Array = st[1]
		for i in heights.size():
			for j in int(heights[i]):
				set_t(int(st[0]) + i, GROUND_Y - 1 - j, "S")

	# coins: arcs over gaps and lines above blocks
	for arc_def in L["coin_arcs"]:
		var g := int(arc_def[0])
		var span := int(arc_def[1])
		for k in span:
			var cx: float = (g + k + 0.5) * T
			var arc := sin(float(k + 1) / float(span + 1) * PI)
			coins.append(Vector2(cx, (GROUND_Y - 2.0) * T - arc * 90.0))
	for ln in L["coin_lines"]:
		for x in range(int(ln[0]), int(ln[1])):
			coins.append(Vector2((x + 0.5) * T, float(ln[2]) * T))

	# power-ups hidden in some ? blocks
	powerups.clear()
	power_blocks = {}
	for pb in L["power_blocks"]:
		power_blocks[Vector2i(int(pb[0]), int(pb[1]))] = str(pb[2])

	# enemies: walking drones, rolling wheel robots, flying bots
	for kind in L["enemies"]:
		for ex in L["enemies"][kind]:
			add_enemy(int(ex), str(kind))

	checkpoint_cols = L["checkpoints"]
	var bd: Dictionary = L["boss"]
	arena_l = float(bd["arena_l"]) * T
	boss_trigger_x = float(bd["trigger"]) * T
	boss_hp = int(bd["hp"])
	boss_spawn_x = float(bd["spawn_px"])
	boss_name = str(bd["name"])
	boss_style = str(bd["style"])
	boss_body = Color(str(bd["body"]))
	boss_spike = Color(str(bd["spike"]))
	var bs: Array = bd.get("size", [96, 96])
	boss_size = Vector2(float(bs[0]), float(bs[1]))
	boss_speed = float(bd.get("speed", 1.0))
	boss_cd = float(bd.get("cd", 1.9))
	boss_stun = float(bd.get("stun", 1.3))
	boss_attacks = bd.get("attacks", ["leap", "bolt"])
	boss_special = str(bd.get("special", ""))
	enemy_speed = float(levels[cur_level].get("enemy_speed", 1.0))
	level_time = float(levels[cur_level].get("time", 300.0))
	theme = levels[cur_level]["theme"]
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
	assign_foods()
	reset_boss()
	powerups.append({"p": Vector2(5 * T + 6, GROUND_Y * T - 46), "type": "roti"})
	powerups.append({"p": Vector2(8 * T + 6, GROUND_Y * T - 46), "type": "dash"})


## Breakable bricks (and ? blocks) must be reachable by a head-butt: there has to be
## standing room under them, and the jump has to be able to get the head up to them.
## Anything that fails becomes a plain solid block, so platforms still work.
## Bins and chairs: nothing may hang within 4 tiles above them or one column beside them,
## otherwise the player lands on top and gets wedged under a brick.
func fill_empty_road(rng: RandomNumberGenerator) -> void:
	var guard_x: Array = [98, 168]
	var busy := {}
	for tp: Vector2i in grid.keys():
		if grid[tp] != "G" and grid[tp] != "D":
			busy[tp.x] = true
	for c: Vector2 in coins:
		busy[int(c.x / T)] = true
	for e in enemies:
		busy[int(e["p"].x / T)] = true
	for kx: int in hazard_cols.keys():
		busy[kx] = true
	for pair: Array in th()["npcs"]:
		busy[int(pair[1])] = true
	var run := 0
	for cx in range(20, 191):
		if busy.has(cx):
			run = 0
			continue
		run += 1
		if run >= 7:
			# 7 empty tiles in a row: put a line of food in the middle of them and, every other time, a walker
			var mx := cx - 3
			for q in 3:
				coins.append(Vector2((mx - 1 + q + 0.5) * T, (GROUND_Y - 1.4) * T))
			if rng.randf() < 0.5 and not guard_x.has(mx):
				add_enemy(mx + 2, "drone" if rng.randf() < 0.6 else "roller")
			for q in range(mx - 2, cx + 1):
				busy[q] = true
			run = 0


func clear_obstacle_headroom() -> void:
	var drop: Array = []
	for tp: Vector2i in grid.keys():
		var k: String = grid[tp]
		if k != "BN" and k != "CH":
			continue
		if grid.get(Vector2i(tp.x, tp.y - 1), "") in ["BN", "CH"]:
			continue   # only look above the top tile of the stack
		for dx in range(-2, 3):
			for dy in range(1, 6):
				var q := Vector2i(tp.x + dx, tp.y - dy)
				var qk: String = grid.get(q, "")
				if qk == "B" or qk == "?" or qk == "U" or qk == "M" or qk == "MU":
					drop.append(q)
	for q: Vector2i in drop:
		grid.erase(q)
		power_blocks.erase(q)


## Food or items floating high above a gap or a removed brick can't be reached: delete them.
## Springs launch the player about 5 tiles high: anything within 2 tiles sideways of one and
## up to 9 tiles above it would be hit by the launch, so it is removed. This keeps the bounce clear.
func clear_spring_headroom() -> void:
	var drop: Array = []
	for tp: Vector2i in grid.keys():
		if grid[tp] != "J":
			continue
		for dx in range(-2, 3):
			for dy in range(1, 10):
				var q := Vector2i(tp.x + dx, tp.y - dy)
				var qk: String = grid.get(q, "")
				if qk == "B" or qk == "?" or qk == "U" or qk == "M" or qk == "MU":
					drop.append(q)
	for q: Vector2i in drop:
		grid.erase(q)
		power_blocks.erase(q)


func clear_unreachable_food() -> void:
	for i in range(coins.size() - 1, -1, -1):
		var cp: Vector2 = coins[i]
		if cp.y > (GROUND_Y - 2.6) * T:
			continue   # low arcs over a gap are collected by jumping
		var col := floori(cp.x / T)
		var supported := false
		for dy in range(0, 6):
			var kk: String = grid.get(Vector2i(col, floori(cp.y / T) + dy), "")
			if kk != "" and kk != "L":
				supported = true
				break
		if not supported:
			coins.remove_at(i)


func block_reachable(tp: Vector2i) -> bool:
	var bottom := float(tp.y + 1) * T
	var ty := tp.y + 1
	while ty <= GROUND_Y + 1:
		var kk: String = grid.get(Vector2i(tp.x, ty), "")
		if kk != "" and kk != "L":
			var clearance := float(ty) * T - bottom
			# the hero fits under it, he has to JUMP to hit it (standing head < clearance), and a jump can reach it
			return clearance >= PLAYER_SIZE.y + 24.0 and clearance <= PLAYER_SIZE.y + 150.0
		ty += 1
	return false


## Breakable bricks and ? blocks that nobody can reach (hanging over a pit or water with nothing
## to stand on, or too high / too low) are removed. A block over a pit survives only if another
## block or platform under it gives something to stand on.
func fix_blocks() -> void:
	for pass_n in 3:
		var drop: Array = []
		for tp: Vector2i in grid.keys():
			var k: String = grid[tp]
			if (k == "B" or k == "?" or k == "M") and not block_reachable(tp):
				drop.append(tp)
		if drop.is_empty():
			break
		for tp: Vector2i in drop:
			grid.erase(tp)
			power_blocks.erase(tp)


## True when no tile of any kind (wall, obstacle, trap, ladder) overlaps the rectangle.
func area_clear(rc: Rect2) -> bool:
	for ty in range(floori(rc.position.y / T), floori((rc.end.y - 0.01) / T) + 1):
		for tx in range(floori(rc.position.x / T), floori((rc.end.x - 0.01) / T) + 1):
			if grid.has(Vector2i(tx, ty)):
				return false
	return true


func has_ground(x0: float, x1: float) -> bool:
	for tx in range(floori(x0 / T), floori((x1 - 0.01) / T) + 1):
		if not grid.has(Vector2i(tx, GROUND_Y)):
			return false
	return true


const SHIFTS: Array[int] = [0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7, 8, -8, 9, -9, 10, -10]


## Runs after the level is built: nothing may spawn inside a wall, obstacle, trap or ladder.
func sanitize_level() -> void:
	# food never sits inside a solid tile
	for i in range(coins.size() - 1, -1, -1):
		var cp: Vector2 = coins[i]
		var ck: String = grid.get(Vector2i(floori(cp.x / T), floori(cp.y / T)), "")
		if ck != "" and ck != "L":
			coins.remove_at(i)
	# enemies: slide sideways (or up for flyers) to the nearest free spot
	for e in enemies:
		var ep: Vector2 = e["p"]
		var flyer: bool = e["type"] == "flyer"
		var placed := false
		for dy in ([0, -1, -2, -3] if flyer else [0]):
			for sh in SHIFTS:
				var nx: float = ep.x + sh * T
				var ny: float = ep.y + dy * T
				var esz0: Vector2 = enemy_size(e)
				var rc := Rect2(nx, ny, esz0.x, esz0.y)
				if flyer:
					rc = Rect2(nx - 160.0, ny - 40.0, esz0.x + 320.0, esz0.y + 80.0)
				if area_clear(rc) and (flyer or has_ground(nx - T, nx + esz0.x + T)):
					e["p"] = Vector2(nx, ny)
					e["ox"] = nx
					e["oy"] = ny
					placed = true
					break
			if placed:
				break
		if not placed:
			e["alive"] = false
			e["squash"] = 0.0
	# ground enemies never spawn on top of each other (an unavoidable stack): drop the ordinary one, keep guards and barrels
	for ei in enemies.size():
		var ea: Dictionary = enemies[ei]
		if not ea["alive"] or ea["type"] == "flyer":
			continue
		for ej in ei:
			var eb: Dictionary = enemies[ej]
			if not eb["alive"] or eb["type"] == "flyer":
				continue
			var gap_r := Rect2(ea["p"], enemy_size(ea)).grow(T)
			if gap_r.intersects(Rect2(eb["p"], enemy_size(eb))):
				var keep_a: bool = ea["type"] in ["guard", "barrel"]
				var loser: Dictionary = eb if keep_a else ea
				loser["alive"] = false
				loser["squash"] = 0.0
				if not keep_a:
					break
	# NPCs: nearest column with 3 free tiles of height, 3 of width and solid ground underneath
	npc_x.clear()
	lvl_cast.clear()
	for pair: Array in th()["npcs"]:
		var d: Dictionary = (NPCS[pair[0]] as Dictionary).duplicate()
		d["x"] = pair[1]
		d["name"] = pair[2]
		d["role"] = pair[3]
		d["lines"] = pair[4]
		lvl_cast.append(d)
	for n in lvl_cast:
		var base: int = n["x"]
		var pick := base
		for sh in SHIFTS:
			var tx: int = base + sh
			var ok := true
			for dx in range(-1, 2):
				for ty in range(GROUND_Y - 3, GROUND_Y):
					if grid.has(Vector2i(tx + dx, ty)):
						ok = false
				if not grid.has(Vector2i(tx + dx, GROUND_Y)):
					ok = false
			if ok:
				pick = tx
				break
		npc_x.append(pick)


var guard_name := "pocong"
var sky_drops: Array = []
var sky_cd := 2.5
var water_spots: Array = []     # x centres of road holes that have something leaping out of them


func add_enemy(tx: int, kind: String) -> void:
	var y := GROUND_Y * T - int(ENEMY_SIZE.y) - 1
	if kind == "flyer":
		y = int((GROUND_Y - 4.5) * T)
	var al: Array = th()["animals"]
	var an: String = al[0] if kind == "drone" else (al[1] if kind == "roller" else al[2])
	if kind == "barrel":
		an = "barrel"
	elif kind == "guard":
		an = guard_name
	var sz: Vector2 = ANIMAL_SIZE.get(an, ENEMY_SIZE)
	y = int((GROUND_Y - 4.5) * T) if kind == "flyer" else GROUND_Y * T - int(sz.y) - 1
	enemies.append({
		"p": Vector2(tx * T, y),
		"sz": sz,
		"animal": an,
		"type": kind,
		"dir": -1,
		"alive": true,
		"squash": 0.0,
		"vy": 0.0,
		"ox": float(tx * T),
		"oy": float(y),
	})


func block_row(x0: int, y: int, s: String) -> void:
	for i in s.length():
		set_t(x0 + i, y, s[i])


func obstacle(x: int, h: int, kind: String) -> void:
	for dx in 2:
		for j in h:
			set_t(x + dx, GROUND_Y - 1 - j, kind)


func is_solid(tx: int, ty: int) -> bool:
	if tx < 0 or tx >= W:
		return true
	if ty < 0 or ty >= H:
		return false
	return grid.has(Vector2i(tx, ty)) and not (grid[Vector2i(tx, ty)] in ["L", "X", "J", "F"])


## Axis-separated AABB vs. tile grid movement.
func move_box(p: Vector2, sz: Vector2, v: Vector2, dt: float) -> Dictionary:
	var on_floor := false
	var wall := false
	var heads: Array = []
	var vx0 := v.x
	p.x += v.x * dt
	var x0 := floori(p.x / T)
	var x1 := floori((p.x + sz.x - 0.01) / T)
	var y0 := floori(p.y / T)
	var y1 := floori((p.y + sz.y - 0.01) / T)
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			if is_solid(tx, ty):
				if vx0 > 0:
					p.x = tx * T - sz.x
				elif vx0 < 0:
					p.x = (tx + 1) * T
				v.x = 0
				wall = true
	var vy0 := v.y
	p.y += v.y * dt
	x0 = floori(p.x / T)
	x1 = floori((p.x + sz.x - 0.01) / T)
	y0 = floori(p.y / T)
	y1 = floori((p.y + sz.y - 0.01) / T)
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			if is_solid(tx, ty):
				if vy0 > 0:
					p.y = ty * T - sz.y
					on_floor = true
				elif vy0 < 0:
					p.y = (ty + 1) * T
					heads.append(Vector2i(tx, ty))
				v.y = 0
	return {"p": p, "v": v, "floor": on_floor, "wall": wall, "heads": heads}


# ----------------------------------------------------------------- game ---

func reset_player() -> void:
	checkpoint = Vector2(2 * T, GROUND_Y * T - PLAYER_SIZE.y - 1.0)
	respawn()


func respawn() -> void:
	if not boss["done"]:
		var keep_hp: int = boss["hp"]
		reset_boss()   # the fight restarts, but his damage is kept
		boss["hp"] = keep_hp
	p_pos = checkpoint
	p_vel = Vector2.ZERO
	climbing = false
	p_face = 1
	shield = false
	speed_t = 0.0
	magnet_t = 0.0
	dash_t = 0.0
	scoop_t = 0.0
	wall_t = 0.0
	air_jumps = 1
	invuln = 1.0
	expr_t = 0.0
	cam_x = clampf(p_pos.x - 400.0, 0.0, W * T - SCREEN_W)


func page_count() -> int:
	return ceili(float(levels.size()) / PER_PAGE)


func card_rect(i: int) -> Rect2:
	var local := i % PER_PAGE
	return Rect2(285 + (local % COLS) * 370, 200 + (local / COLS) * 200, 340, 180)


func arrow_rect(dir: int) -> Rect2:
	return Rect2(190 if dir < 0 else 1030, 340, 60, 100)


func change_page(dir: int) -> void:
	var page := menu_sel / PER_PAGE + dir
	if page < 0 or page >= page_count():
		return
	menu_sel = mini(page * PER_PAGE + menu_sel % PER_PAGE, levels.size() - 1)


func menu_move(dx: int, dy: int) -> void:
	var local := menu_sel % PER_PAGE
	var page := menu_sel / PER_PAGE
	var col := local % COLS
	var row := local / COLS
	if dx != 0:
		var nc := col + dx
		if nc >= 0 and nc < COLS:
			menu_sel = mini(menu_sel + dx, levels.size() - 1)
		elif dx > 0 and page + 1 < page_count():
			menu_sel = mini((page + 1) * PER_PAGE + row * COLS, levels.size() - 1)
		elif dx < 0 and page > 0:
			menu_sel = (page - 1) * PER_PAGE + row * COLS + COLS - 1
	elif dy != 0:
		var nl := local + dy * COLS
		if nl >= 0 and nl < PER_PAGE and page * PER_PAGE + nl < levels.size():
			menu_sel = page * PER_PAGE + nl


func open_menu() -> void:
<<<<<<< HEAD
	finish_run()
=======
	menu_sel = mini(unlocked, levels.size() - 1)
	while menu_sel > 0 and not levels[menu_sel]["open"]:
		menu_sel -= 1
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
	state = "menu"
	touches.clear()


<<<<<<< HEAD
func is_level_unlocked(i: int) -> bool:
	if i < 0 or i >= levels.size():
		return false
	if not levels[i].get("open", false):
		return false
	if i == 0:
		return true
	return profiles != null and profiles.is_cleared(i - 1)


func start_level(i: int) -> void:
	if not is_level_unlocked(i):
		audio.sfx("bonk")
=======
## A level can be started if it is built and reached (or "Unlock all levels" is ticked in settings).
func level_playable(i: int) -> bool:
	return levels[i]["open"] and (i <= unlocked or settings.unlock_all)


func load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		unlocked = clampi(int(cfg.get_value("progress", "unlocked", 0)), 0, levels.size() - 1)


func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "unlocked", unlocked)
	cfg.save(SAVE_PATH)


## Beating a level opens the next one.
func unlock_next() -> void:
	if cur_level + 1 < levels.size() and cur_level + 1 > unlocked:
		unlocked = cur_level + 1
		save_progress()


func has_next_level() -> bool:
	return cur_level + 1 < levels.size() and level_playable(cur_level + 1)


## Win screen: ENTER / tap goes on to the next level, or replays the last one.
func advance_from_win() -> void:
	if has_next_level():
		cur_level += 1
	new_game()


func start_level(i: int) -> void:
	if not level_playable(i):
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
		return
	cur_level = i
	play_story("pre", i, "play")


## Opens a story scene. `after` is "play" (start the level), "next" (go to the next level) or "menu".
func play_story(kind: String, lvl: int, after: String) -> void:
	story_kind = kind
	if kind == "epilogue":
		story_beats = (STORY["epilogue"] as Array).duplicate()
	else:
		story_beats = ((STORY[kind] as Array)[clampi(lvl, 0, 5)] as Array).duplicate()
	story_i = 0
	story_t = 0.0
	story_after = after
	state = "story"
	touches.clear()


func story_next() -> void:
	if story_i >= story_beats.size():
		return
	var full: String = story_beats[story_i][1]
	if story_t * 38.0 < full.length():
		story_t = 999.0   # first press shows the whole line
		return
	story_i += 1
	story_t = 0.0
	if story_i >= story_beats.size():
		story_finish()


func story_finish() -> void:
	match story_after:
		"play":
			new_game()
		"next":
			if has_next_level():
				cur_level += 1
				play_story("pre", cur_level, "play")
			else:
				play_story("epilogue", 5, "menu")
		_:
			open_menu()


func story_skip() -> void:
	story_i = story_beats.size()
	story_finish()


func menu_click(pos: Vector2) -> void:
	audio.sfx("click")
	if arrow_rect(-1).has_point(pos):
		change_page(-1)
		return
	if arrow_rect(1).has_point(pos):
		change_page(1)
		return
	var first := menu_sel / PER_PAGE * PER_PAGE
	for i in range(first, mini(first + PER_PAGE, levels.size())):
		if card_rect(i).has_point(pos):
			menu_sel = i
			start_level(i)
			return


func new_game() -> void:
	finish_run()
	run_open = true
	dash_unlocked = false
	has_throw = false
	weapon_hint_cd = 0.0
	score = 0
	coin_count = 0
	lives = 3
	time_left = LEVEL_TIME
	cut_t = 0.0
	expr_t = 0.0
	talked.clear()
	drown_kind = ""
	scoop_t = 0.0
	scoop_cd = 0.0
	roti_ammo = 0
	thrown.clear()
	wall_t = 0.0
	ghost_t = 0.0
	star_t = 0.0
	haste_t = 0.0
	climbing = false
	bumps.clear()
	particles.clear()
	popups.clear()
	build_level()
	time_left = level_time
	reset_player()
	state = "play"


func open_title() -> void:
	state = "title"
	title_sel = 0
	touches.clear()


func open_profiles() -> void:
	state = "profiles"
	del_confirm = -1
	touches.clear()


func open_intro() -> void:
	state = "intro"
	intro_t = 0.0
	intro_fired.clear()
	touches.clear()


func open_help(back: String) -> void:
	help_back = back
	help_page = 0
	state = "help"
	touches.clear()


func open_settings(back: String) -> void:
	set_back = back
	state = "settings"
	set_sel = 0
	rebinding = ""
	touches.clear()


func open_pause() -> void:
	audio.sfx("select")
	state = "pause"
	pause_sel = 0
	touches.clear()


func title_choose(i: int) -> void:
	match i:
		0: open_menu()
		1: open_settings("title")
		2: open_help("title")
		3: get_tree().quit()


func pause_choose(i: int) -> void:
	audio.sfx("click")
	match i:
		0: state = "play"
		1: open_settings("pause")
		2: open_help("pause")
		3: new_game()
		4: open_menu()


func settings_back() -> void:
	rebinding = ""
	state = "pause" if set_back == "pause" else "title"


func help_close() -> void:
	state = "pause" if help_back == "pause" else "title"


## True on screens drawn over the scrolling city (no level, no player).
func talk_next() -> void:
	if talk_npc < 0 or talk_npc >= lvl_cast.size() or talk_line >= (lvl_cast[talk_npc]["lines"] as Array).size():
		state = "play"
		return
	var full: String = lvl_cast[talk_npc]["lines"][talk_line][1]
	if talk_t * 45.0 < full.length():
		talk_t = 999.0   # first press finishes the typing
		return
	talk_line += 1
	talk_t = 0.0
	if talk_line >= lvl_cast[talk_npc]["lines"].size():
		state = "play"


func menu_bg() -> bool:
	if state in ["intro", "profiles", "name", "title", "menu"]:
		return true
	return (state == "settings" and set_back == "title") or (state == "help" and help_back == "title")


# ------------------------------------------------------------ profiles ---

func prof_rect(i: int) -> Rect2:
	return Rect2(90 + i * 390, 200, 340, 330)


func prof_del_rect(i: int) -> Rect2:
	var r := prof_rect(i)
	return Rect2(r.end.x - 48, r.position.y + 8, 40, 40)


func yes_rect() -> Rect2:
	return Rect2(440, 400, 190, 54)


func no_rect() -> Rect2:
	return Rect2(650, 400, 190, 54)


func prof_choose(i: int) -> void:
	prof_sel = i
	if profiles.exists(i):
		profiles.current = i
		open_title()
	else:
		name_slot = i
		name_text = ""
		state = "name"
		touches.clear()
		if touch_seen:
			DisplayServer.virtual_keyboard_show("")


func name_ok_rect() -> Rect2:
	return Rect2(440, 480, 190, 54)


func name_cancel_rect() -> Rect2:
	return Rect2(650, 480, 190, 54)


func name_confirm() -> void:
	if name_text.strip_edges() == "":
		return
	profiles.create(name_slot, name_text)
	profiles.current = name_slot
	DisplayServer.virtual_keyboard_hide()
	open_title()


func name_cancel() -> void:
	DisplayServer.virtual_keyboard_hide()
	open_profiles()


# ---------------------------------------------------------------- intro ---

func intro_panel() -> int:
	return int(intro_t / INTRO_T)


func intro_typed() -> int:
	return int((intro_t - intro_panel() * INTRO_T) * INTRO_CPS)


## ENTER / click: finish typing the current panel, or go to the next one.
func intro_next() -> void:
	var i := intro_panel()
	if i >= INTRO_TEXT.size():
		return
	if intro_typed() < INTRO_TEXT[i].length():
		intro_t = i * INTRO_T + INTRO_TEXT[i].length() / INTRO_CPS + 0.05
	else:
		intro_t = (i + 1) * INTRO_T


# ------------------------------------------------------------- run save ---

## Saves the finished (or abandoned) run to the current profile. Safe to call more than once.
func finish_run() -> void:
	if not run_open:
		return
	run_open = false
	profiles.record_run(cur_level, score, coin_count, state == "win" or state == "cutscene")


## Level-clear buttons: 0 = next level (or the ending after the last one), 1 = replay this level, 2 = menu.
func win_rect(i: int) -> Rect2:
	return Rect2(230.0 + i * 280.0, 598.0, 260.0, 58.0)


func win_choose(i: int) -> void:
	audio.sfx("click")
	match i:
		0:
			if has_next_level():
				play_story("post", cur_level, "next")
			else:
				play_story("epilogue", cur_level, "menu")
		1:
			new_game()
		_:
			open_menu()


func skip_cutscene() -> void:
	cut_t = CUT_ZOOM + CUT_BODY
	state = "win"
	win_sel = 0
	finish_run()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		finish_run()


## Rows on the settings screen: 0 volume, 1 mute, 2 god mode, 3.. one per action, then reset, then back.
func set_rows() -> int:
	return 3 + settings.ACTIONS.size() + 2


func set_row_rect(i: int) -> Rect2:
	return Rect2(270, 168 + i * 36 + (26 if i >= 3 else 0) + (14 if i >= 9 else 0), 740, 34)


func set_activate(i: int) -> void:
	var n: int = settings.ACTIONS.size()
	if i == 1:
		settings.set_muted(not settings.muted)
	elif i == 2:
		settings.god_mode = not settings.god_mode
	elif i >= 3 and i < 3 + n:
		rebinding = settings.ACTIONS[i - 3]
	elif i == 3 + n:
		settings.reset_keys()
	elif i == 4 + n:
		settings_back()


func settings_click(pos: Vector2) -> void:
	for i in set_rows():
		if not set_row_rect(i).has_point(pos):
			continue
		set_sel = i
		if i == 0:
			var vr := Rect2(VOL_BAR.position.x, set_row_rect(0).position.y, VOL_BAR.size.x, 40)
			if vr.grow(8).has_point(pos):
				settings.set_volume(roundi((pos.x - vr.position.x) / vr.size.x * 100.0))
		else:
			set_activate(i)
		return


## One handler for mouse clicks and real touches on every menu-like screen.
func click(pos: Vector2) -> void:
	match state:
		"story":
			story_next()
		"talk":
			talk_next()
		"intro":
			intro_next()
		"profiles":
			if del_confirm >= 0:
				if yes_rect().has_point(pos):
					profiles.delete(del_confirm)
					del_confirm = -1
				elif no_rect().has_point(pos):
					del_confirm = -1
				return
			for i: int in profiles.SLOTS:
				if profiles.exists(i) and prof_del_rect(i).has_point(pos):
					prof_sel = i
					del_confirm = i
					return
				if prof_rect(i).has_point(pos):
					prof_choose(i)
					return
		"name":
			if name_ok_rect().has_point(pos):
				name_confirm()
			elif name_cancel_rect().has_point(pos):
				name_cancel()
			elif touch_seen:
				DisplayServer.virtual_keyboard_show(name_text)
		"title":
			for i in TITLE_ITEMS.size():
				if title_rect(i).has_point(pos):
					title_sel = i
					title_choose(i)
		"pause":
			for i in PAUSE_ITEMS.size():
				if pause_rect(i).has_point(pos):
					pause_sel = i
					pause_choose(i)
		"settings":
			settings_click(pos)
		"help":
			if help_arrow_rect(-1).has_point(pos):
				help_page = maxi(0, help_page - 1)
			elif help_arrow_rect(1).has_point(pos):
				if help_page < HELP_TITLES.size() - 1:
					help_page += 1
				else:
					help_close()
			elif help_close_rect().has_point(pos):
				help_close()
		"play":
			if pause_btn().has_point(pos):
				open_pause()
		"menu":
			menu_click(pos)
		"cutscene":
			skip_cutscene()
		"over":
			new_game()
		"win":
			for i in 3:
				if win_rect(i).has_point(pos):
					win_sel = i
					win_choose(i)


func _input(event: InputEvent) -> void:
	# a key press while waiting for a new binding is captured first
	if rebinding != "" and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode != KEY_ESCAPE:
			settings.rebind(rebinding, event.keycode)
		rebinding = ""
		get_viewport().set_input_as_handled()
		return
	# typing a profile name
	if state == "name" and event is InputEventKey and event.pressed:
		var nk: int = event.keycode
		if nk == KEY_ENTER or nk == KEY_KP_ENTER:
			if not event.echo:
				name_confirm()
		elif nk == KEY_ESCAPE:
			if not event.echo:
				name_cancel()
		elif nk == KEY_BACKSPACE:
			name_text = name_text.left(name_text.length() - 1)
		elif event.unicode >= 32 and event.unicode != 127 and name_text.length() < profiles.MAX_NAME:
			name_text += char(event.unicode)
		get_viewport().set_input_as_handled()
		return
	# every key press is latched the moment it arrives, so a tap shorter than one frame still counts
	if event is InputEventKey and event.pressed and not event.echo:
		if not (OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")):
			show_touch = false
	if event is InputEventKey and event.pressed and not event.echo and state == "play":
		var lk: int = event.keycode
		if settings.matches("jump", lk):
			jump_latch = true
		if settings.matches("throw", lk):
			throw_latch = true
		if settings.matches("scoop", lk):
			scoop_latch = true
		if settings.matches("dash", lk):
			dash_latch = true
	# touch devices also emit fake mouse clicks: only handle the real touch
	if event is InputEventMouseButton and touch_seen and event.device == -1:
		return
	if event is InputEventScreenTouch:
		show_touch = true
		touch_seen = true
		if event.pressed:
			touches[event.index] = event.position
<<<<<<< HEAD
			click(event.position)
=======
			if state == "title":
				open_menu()
			elif state == "menu":
				menu_click(event.position)
			elif state == "cutscene":
				cut_t = CUT_ZOOM + CUT_BODY
				state = "win"
			elif state == "win":
				advance_from_win()
			elif state == "over":
				new_game()
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
		else:
			touches.erase(event.index)
		return
	if event is InputEventScreenDrag:
		touches[event.index] = event.position
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		click(event.position)
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = event.keycode
		var confirm := k == KEY_ENTER or k == KEY_SPACE or k == KEY_KP_ENTER
<<<<<<< HEAD
		var up := k == KEY_UP or k == KEY_W
		var dn := k == KEY_DOWN or k == KEY_S
		var lf := k == KEY_LEFT or k == KEY_A
		var rt := k == KEY_RIGHT or k == KEY_D
		match state:
			"intro":
				if k == KEY_ESCAPE:
					open_profiles()
				elif confirm:
					intro_next()
			"profiles":
				if del_confirm >= 0:
					if k == KEY_ESCAPE or k == KEY_N:
						del_confirm = -1
					elif k == KEY_Y or confirm:
						profiles.delete(del_confirm)
						del_confirm = -1
				elif lf:
					prof_sel = (prof_sel + profiles.SLOTS - 1) % profiles.SLOTS
				elif rt:
					prof_sel = (prof_sel + 1) % profiles.SLOTS
				elif confirm:
					prof_choose(prof_sel)
				elif (k == KEY_DELETE or k == KEY_X) and profiles.exists(prof_sel):
					del_confirm = prof_sel
				elif k == KEY_ESCAPE:
					open_intro()
			"title":
				if lf or up:
					title_sel = (title_sel + TITLE_ITEMS.size() - 1) % TITLE_ITEMS.size()
				elif rt or dn:
					title_sel = (title_sel + 1) % TITLE_ITEMS.size()
				elif confirm:
					title_choose(title_sel)
				elif k == KEY_ESCAPE:
					open_profiles()
			"help":
				if k == KEY_ESCAPE:
					help_close()
				elif lf:
					help_page = maxi(0, help_page - 1)
				elif rt or confirm:
					if help_page < HELP_TITLES.size() - 1:
						help_page += 1
					elif confirm:
						help_close()
			"play":
				if k == KEY_ESCAPE or settings.matches("pause", k):
					open_pause()
			"pause":
				if up:
					pause_sel = (pause_sel + PAUSE_ITEMS.size() - 1) % PAUSE_ITEMS.size()
				elif dn:
					pause_sel = (pause_sel + 1) % PAUSE_ITEMS.size()
				elif confirm:
					pause_choose(pause_sel)
				elif k == KEY_ESCAPE or settings.matches("pause", k):
					state = "play"
			"settings":
				if k == KEY_ESCAPE:
					settings_back()
				elif up:
					set_sel = (set_sel + set_rows() - 1) % set_rows()
				elif dn:
					set_sel = (set_sel + 1) % set_rows()
				elif set_sel == 0 and lf:
					settings.set_volume(settings.volume - 5)
				elif set_sel == 0 and rt:
					settings.set_volume(settings.volume + 5)
				elif (set_sel == 1 or set_sel == 2) and (lf or rt):
					set_activate(set_sel)
				elif confirm and set_sel != 0:
					set_activate(set_sel)
			"menu":
				if k == KEY_ESCAPE:
					open_title()
				elif lf:
					menu_move(-1, 0)
				elif rt:
					menu_move(1, 0)
				elif up:
					menu_move(0, -1)
				elif dn:
					menu_move(0, 1)
				elif k == KEY_PAGEUP:
					change_page(-1)
				elif k == KEY_PAGEDOWN:
					change_page(1)
				elif confirm:
					start_level(menu_sel)
			"story":
				if k == KEY_ESCAPE:
					story_skip()
				elif confirm or k == KEY_Z or settings.matches("scoop", k):
					story_next()
			"talk":
				if k == KEY_ESCAPE:
					state = "play"
				elif confirm or k == KEY_Z or settings.matches("scoop", k):
					talk_next()
			"cutscene":
				if confirm:
					skip_cutscene()
			"dead":
				if k == KEY_ESCAPE:
					open_menu()
			"over", "win":
				if k == KEY_M or k == KEY_ESCAPE:
					open_menu()
				elif state == "win" and (lf or rt):
					win_sel = clampi(win_sel + (1 if rt else -1), 0, 2)
				elif confirm:
					if state == "win":
						win_choose(win_sel)
					else:
						new_game()
=======
		if k == KEY_ESCAPE:
			if state == "title":
				get_tree().quit()
			elif state == "menu":
				state = "title"
			else:
				open_menu()
		elif state == "title" and confirm:
			open_menu()
		elif state == "menu":
			if k == KEY_LEFT or k == KEY_A:
				menu_move(-1, 0)
			elif k == KEY_RIGHT or k == KEY_D:
				menu_move(1, 0)
			elif k == KEY_UP or k == KEY_W:
				menu_move(0, -1)
			elif k == KEY_DOWN or k == KEY_S:
				menu_move(0, 1)
			elif k == KEY_PAGEUP:
				change_page(-1)
			elif k == KEY_PAGEDOWN:
				change_page(1)
			elif confirm:
				start_level(menu_sel)
		elif state == "cutscene" and confirm:
			cut_t = CUT_ZOOM + CUT_BODY
			state = "win"
		elif state == "over" or state == "win":
			if k == KEY_M:
				open_menu()
			elif confirm:
				if state == "win":
					advance_from_win()
				else:
					new_game()
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3


func _process(delta: float) -> void:
	var dt := minf(delta, 0.033)
	t += dt
	update_effects(dt)
	expr_t = maxf(0.0, expr_t - dt)
	audio.update(dt, state, cur_level, bool(boss.get("active", false)), bool(boss.get("done", false)))
	match state:
		"intro", "profiles", "name", "title", "menu", "settings", "help":
			if menu_bg():
				cam_x = fposmod(t * 120.0, W * T - SCREEN_W)
			if state == "intro":
				intro_t += dt
				if intro_t >= INTRO_T * INTRO_TEXT.size():
					open_profiles()
		"play":
			var steps := clampi(ceili(dt / 0.0085), 1, 4)
			for _i in steps:
				if state != "play":
					break
				update_play(dt / float(steps))
		"talk":
			talk_t += dt
		"story":
			story_t += dt
		"cutscene":
			update_cutscene(dt)
		"dead":
			dead_timer -= dt
			if drown_kind != "":
				drown_t += dt
				var sink := 70.0 if (drown_kind == "tar" or drown_kind == "clay") else (260.0 if drown_kind == "hole" else 130.0)
				p_vel.y = move_toward(p_vel.y, sink, 600.0 * dt)
				p_vel.x = move_toward(p_vel.x, 0.0, 300.0 * dt)
				if drown_kind != "hole" and randf() < 0.35:
					particles.append({"pos": Vector2(p_pos.x + randf_range(4, 40), GROUND_Y * T + 24.0), "vel": Vector2(randf_range(-20, 20), randf_range(-90, -30)), "life": 0.7, "col": Color(0.9, 0.97, 1.0, 0.9) if (drown_kind != "tar" and drown_kind != "clay") else (Color(0.2, 0.18, 0.2) if drown_kind == "tar" else Color(0.6, 0.38, 0.22)), "size": randf_range(4.0, 8.0), "grav": false})
			else:
				p_vel.y += GRAVITY * dt
			p_pos += p_vel * dt
			if dead_timer <= 0.0:
				if lives <= 0:
					state = "over"
					finish_run()
				else:
					respawn()
					state = "play"
					drown_kind = ""
	queue_redraw()


func title_rect(i: int) -> Rect2:
	return Rect2(130 + i * 285, 628, 260, 46)


func pause_rect(i: int) -> Rect2:
	return Rect2(470, 230 + i * 64, 340, 54)


func pause_btn() -> Rect2:
	return Rect2(1096, 30, 56, 44)


func btn_left() -> Rect2:
	return Rect2(30, 530, 170, 170)


func btn_right() -> Rect2:
	return Rect2(210, 530, 170, 170)


func btn_jump() -> Rect2:
	return Rect2(1080, 530, 170, 170)


func btn_scoop() -> Rect2:
	return Rect2(740, 570, 140, 140)


func btn_throw() -> Rect2:
	return Rect2(590, 600, 120, 110)


func btn_dash() -> Rect2:
	return Rect2(910, 560, 150, 150)


func touch_in(r: Rect2) -> bool:
	for k in touches:
		if r.has_point(touches[k]):
			return true
	return false


func jump_down() -> bool:
	return settings.down("jump") or touch_in(btn_jump())


func update_play(dt: float) -> void:
	time_left -= dt
	if time_left <= 0.0:
		kill_player(true)
<<<<<<< HEAD
		time_left = LEVEL_TIME
=======
		time_left = level_time
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
		return

	var left: bool = settings.down("left") or touch_in(btn_left())
	var right: bool = settings.down("right") or touch_in(btn_right())
	var run: bool = settings.down("run") or (show_touch and not Input.is_anything_pressed())
	var jump_tap := jump_latch
	var jump_held := jump_down() or jump_latch or jump_hold_t > 0.0
	if jump_latch:
		jump_hold_t = 0.09
	jump_latch = false
	jump_hold_t = maxf(0.0, jump_hold_t - dt)
	var dir := int(right) - int(left)

	invuln = maxf(0.0, invuln - dt)
	speed_t = maxf(0.0, speed_t - dt)
	magnet_t = maxf(0.0, magnet_t - dt)
	dash_cd = maxf(0.0, dash_cd - dt)

	# dash (unlocked halfway through the level)
	var dash_held: bool = settings.down("dash") or dash_latch or (dash_unlocked and touch_in(btn_dash()))
	dash_latch = false
	weapon_hint_cd = maxf(0.0, weapon_hint_cd - dt)
	if dash_held and not dash_prev and not dash_unlocked and weapon_hint_cd <= 0.0:
		weapon_hint_cd = 1.2
		popups.append({"pos": p_pos + Vector2(-60, -70), "text": "PICK UP TARIK DASH FIRST!", "life": 1.2, "col": Color(1, 0.8, 0.5)})
	if dash_held and not dash_prev and dash_unlocked and dash_cd <= 0.0 and dash_t <= 0.0:
		dash_t = 0.18
		audio.sfx("dash")
		dash_cd = 0.7
		burst(p_pos + PLAYER_SIZE * 0.5, Color(1, 0.75, 0.3), 12, 200.0)
	dash_prev = dash_held
	dash_t = maxf(0.0, dash_t - dt)

	# roti scoop (melee) and thrown roti (ranged)
	scoop_cd = maxf(0.0, scoop_cd - dt)
	scoop_t = maxf(0.0, scoop_t - dt)
	wall_t = maxf(0.0, wall_t - dt)
	ghost_t = maxf(0.0, ghost_t - dt)
	star_t = maxf(0.0, star_t - dt)
	haste_t = maxf(0.0, haste_t - dt)
	var scoop_held: bool = settings.down("scoop") or scoop_latch or touch_in(btn_scoop())
	scoop_latch = false
	if scoop_held and not scoop_prev and scoop_cd <= 0.0:
		scoop_t = SWING_TIME
		audio.sfx("swing", 0.0, 1.15)
		scoop_cd = 0.5 if haste_t > 0.0 else 0.8   # responsive recharge: strong swing with quick recovery
		scoop_hit.clear()
	scoop_prev = scoop_held
	var throw_held: bool = settings.down("throw") or throw_latch or touch_in(btn_throw())
	throw_latch = false
	if throw_held and not throw_prev and (not has_throw or roti_ammo <= 0) and weapon_hint_cd <= 0.0:
		weapon_hint_cd = 1.2
		popups.append({"pos": p_pos + Vector2(-50, -70), "text": "PICK UP ROTI FIRST!" if not has_throw else "NO ROTI LEFT!", "life": 1.2, "col": Color(1, 0.8, 0.5)})
	if throw_held and not throw_prev and has_throw and roti_ammo > 0:
		roti_ammo -= 1
		audio.sfx("throw")
		thrown.append({"p": p_pos + Vector2(PLAYER_SIZE.x * 0.5 + p_face * 26.0, PLAYER_SIZE.y * 0.38), "v": Vector2(p_face * 760.0, -30.0), "rot": 0.0, "life": 1.3})
		burst(p_pos + Vector2(PLAYER_SIZE.x * 0.5 + p_face * 30.0, PLAYER_SIZE.y * 0.38), Color(0.95, 0.8, 0.45), 5, 120.0)
	throw_prev = throw_held
	update_weapons(dt)

	var max_speed := 340.0 if run else 230.0
	if speed_t > 0.0:
		max_speed *= 1.5
		if randf() < 0.5:
			burst(p_pos + Vector2(PLAYER_SIZE.x * 0.5, PLAYER_SIZE.y - 4), Color(1, 0.5, 0.15), 1, 60.0)
	elif run and p_on_floor and absf(p_vel.x) > 240.0:
		if randf() < 0.25:
			burst(p_pos + Vector2(PLAYER_SIZE.x * 0.5 - p_face * 10.0, PLAYER_SIZE.y - 2.0), Color(0.9, 0.9, 0.9, 0.5), 1, 30.0)
	var accel := 2600.0 if p_on_floor else 2100.0
	if dir == 0:
		p_vel.x = move_toward(p_vel.x, 0.0, (2600.0 if p_on_floor else 900.0) * dt)
	else:
		p_vel.x = move_toward(p_vel.x, dir * max_speed, accel * dt)
		p_face = dir

	# ladders: hold UP / W (or DOWN / S) next to one to climb
	var lc := Vector2i(floori((p_pos.x + PLAYER_SIZE.x * 0.5) / T), floori((p_pos.y + PLAYER_SIZE.y * 0.5) / T))
	var on_ladder: bool = grid.get(lc, "") == "L"
	var up_k := Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W)
	var dn_k := Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S)
	if on_ladder and (up_k or dn_k) and not climbing and dir == 0:
		climbing = true
		p_vel = Vector2.ZERO
	if climbing:
		p_vel = Vector2.ZERO
		p_pos.x = lc.x * T + (T - PLAYER_SIZE.x) * 0.5
		p_pos.y += float(int(dn_k) - int(up_k)) * 230.0 * dt
		p_anim += dt * 6.0 if (up_k or dn_k) else 0.0
		var c2 := Vector2i(lc.x, floori((p_pos.y + PLAYER_SIZE.y * 0.5) / T))
		if grid.get(c2, "") != "L":
			climbing = false
			if up_k:      # topped out: step onto the roof
				p_pos = Vector2(p_pos.x + 36.0, (c2.y + 1) * T - PLAYER_SIZE.y)
		elif p_pos.y + PLAYER_SIZE.y >= GROUND_Y * T:
			p_pos.y = GROUND_Y * T - PLAYER_SIZE.y
			climbing = false
		elif dir != 0:
			climbing = false
		if climbing:
			p_on_floor = false
			update_coins(dt)
			update_powerups()
			update_enemies(dt)
			cam_x = lerpf(cam_x, cam_goal(p_pos.x - 440.0), minf(1.0, dt * 8.0))
			return

	# jump (with coyote time + input buffering)
	if (jump_held and not jump_prev) or jump_tap:
		jump_buffer = 0.2
	jump_prev = jump_held
	jump_buffer = maxf(0.0, jump_buffer - dt)
	coyote = 0.18 if p_on_floor else maxf(0.0, coyote - dt)
	if p_on_floor:
		air_jumps = 1
	if jump_buffer > 0.0 and coyote > 0.0:
		p_vel.y = -780.0
		audio.sfx("jump")
		jump_buffer = 0.0
		coyote = 0.0
		p_on_floor = false
		burst(p_pos + Vector2(PLAYER_SIZE.x * 0.5, PLAYER_SIZE.y), Color(1, 0.95, 0.8), 6, 120.0)
	elif jump_buffer > 0.0 and air_jumps > 0:
		# double jump
		air_jumps -= 1
		audio.sfx("djump")
		p_vel.y = -740.0
		jump_buffer = 0.0
		burst(p_pos + Vector2(PLAYER_SIZE.x * 0.5, PLAYER_SIZE.y), Color(1, 0.9, 0.5), 14, 180.0)

	var g := GRAVITY
	if p_vel.y < 0.0 and not jump_held:
		g = 5200.0  # short hop
	elif absf(p_vel.y) < 140.0 and jump_held:
		g = GRAVITY * 0.62  # floaty apex: easier to land precise jumps
	elif p_vel.y > 0.0:
		g = GRAVITY * 1.2   # snappy fall
	p_vel.y = minf(p_vel.y + g * dt, 900.0)

	if dash_t > 0.0:
		p_vel.x = p_face * 760.0
		p_vel.y = 0.0
		particles.append({
			"pos": p_pos + PLAYER_SIZE * 0.5, "vel": Vector2.ZERO,
			"life": 0.25, "col": Color(1, 0.75, 0.3), "size": 14.0, "grav": false,
		})

	# corner correction: slide round the edge of a block clipped by the head instead of bonking
	if p_vel.y < 0.0:
		var hy := floori((p_pos.y - 6.0) / T)
		var lx := floori(p_pos.x / T)
		var rx := floori((p_pos.x + PLAYER_SIZE.x - 0.01) / T)
		var lt: bool = is_solid(lx, hy) and not (grid.get(Vector2i(lx, hy), "") in ["?", "M"])
		var rt: bool = is_solid(rx, hy) and not (grid.get(Vector2i(rx, hy), "") in ["?", "M"])
		if lt and not is_solid(rx, hy) and (lx + 1) * T - p_pos.x <= 14.0:
			p_pos.x = (lx + 1) * T + 0.5
		elif rt and not is_solid(lx, hy) and p_pos.x + PLAYER_SIZE.x - rx * T <= 14.0:
			p_pos.x = rx * T - PLAYER_SIZE.x - 0.5
	# hazards and springs (checked on the cells the body overlaps)
	var hb := Rect2(p_pos + Vector2(8, 14), PLAYER_SIZE - Vector2(16, 14))
	for hy in range(floori(hb.position.y / T), floori((hb.end.y - 0.01) / T) + 1):
		for hx in range(floori(hb.position.x / T), floori((hb.end.x - 0.01) / T) + 1):
			var hk: String = grid.get(Vector2i(hx, hy), "")
			if hk == "X" and hb.end.y > hy * T + 20.0:
				kill_player()
				if state != "play":
					return
			elif hk == "F" and vent_active(hx) and hb.end.y > hy * T + 6.0 and ghost_t <= 0.0:
				kill_player()
				if state != "play":
					return
			elif hk == "J" and p_vel.y >= 0.0 and hb.end.y > hy * T + 16.0:
				p_vel.y = -1150.0
				audio.sfx("spring")
				p_on_floor = false
				air_jumps = 1
				bumps[Vector2i(hx, hy)] = 0.2
				burst(p_pos + Vector2(PLAYER_SIZE.x * 0.5, PLAYER_SIZE.y), Color(1, 0.55, 0.4), 12, 220.0)
				set_expr("happy", 0.6)
	var res := move_box(p_pos, PLAYER_SIZE, p_vel, dt)
	p_pos = res["p"]
	p_vel = res["v"]
	var was_floor := p_on_floor
	p_on_floor = res["floor"]
	if p_on_floor and not was_floor:
		burst(p_pos + Vector2(PLAYER_SIZE.x * 0.5, PLAYER_SIZE.y), Color(0.95, 0.85, 0.65), 5, 90.0)
		audio.sfx("thud", -10.0)

	# head bumps
	var heads: Array = res["heads"]
	if heads.size() > 0:
		var best: Vector2i = heads[0]
		var cx := p_pos.x + PLAYER_SIZE.x * 0.5
		for hv in heads:
			if absf((hv.x + 0.5) * T - cx) < absf((best.x + 0.5) * T - cx):
				best = hv
		hit_block(best)

	if p_on_floor and absf(p_vel.x) > 10.0:
		p_anim += dt * absf(p_vel.x) * 0.05
		walk_dist += dt * absf(p_vel.x)
		step_t -= dt * absf(p_vel.x)
		if step_t <= 0.0:
			step_t = 118.0
			audio.sfx("step", -11.0, 1.0, 0.12)
	elif not p_on_floor:
		p_anim = 1.5

<<<<<<< HEAD
	# checkpoint
	if p_pos.x > 120 * T and checkpoint.x < 120 * T:
		checkpoint = Vector2(121 * T, GROUND_Y * T - PLAYER_SIZE.y - 1.0)
		popups.append({"pos": p_pos + Vector2(0, -50), "text": "CHECKPOINT!", "life": 1.6, "col": Color(0.6, 1, 0.5)})
		audio.sfx("checkpoint")
		set_expr("happy", 1.0)
		burst(Vector2(121 * T, GROUND_Y * T - 20.0), Color(1, 0.85, 0.4), 18, 260.0)
=======
	# checkpoints (the first one also unlocks the dash)
	for ci in checkpoint_cols.size():
		var cc: int = checkpoint_cols[ci]
		if p_pos.x > cc * T and checkpoint.x < cc * T:
			checkpoint = Vector2((cc + 1) * T, (GROUND_Y - 1) * T - 4)
			popups.append({"pos": p_pos + Vector2(0, -50), "text": "CHECKPOINT!", "life": 1.4, "col": Color(0.6, 1, 0.5)})
			if ci == 0:
				set_expr("happy", 1.0)
				if not dash_unlocked:
					dash_unlocked = true
					popups.append({"pos": p_pos + Vector2(-30, -85), "text": "TARIK DASH UNLOCKED! (C / button)", "life": 2.8, "col": Color(1, 0.7, 0.3)})
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3

	# hazard: falling into a road hole / tar / clay / river / sea is deadly
	var hcol := floori((p_pos.x + PLAYER_SIZE.x * 0.5) / T)
	if hazard_cols.has(hcol) and p_pos.y + PLAYER_SIZE.y > GROUND_Y * T + 22.0 and drown_kind == "":
		if settings.god_mode:
			p_pos = checkpoint
			p_vel = Vector2.ZERO
			invuln = 1.0
			return
		start_drown(Vector2(p_pos.x + PLAYER_SIZE.x * 0.5, GROUND_Y * T + 18.0))
		return
	# fall in a pit
	if p_pos.y > H * T + 60:
		if settings.god_mode:
			p_pos = checkpoint
			p_vel = Vector2.ZERO
			invuln = 1.0
			return
		kill_player(true)
		return

	for ni in lvl_cast.size():
		if not talked.has(ni) and absf(p_pos.x - npc_x[ni] * T) < TALK_RANGE and p_on_floor:
			talked[ni] = true
			talk_npc = ni
			talk_line = 0
			talk_t = 0.0
			state = "talk"
			p_vel.x = 0.0
			touches.clear()
			set_expr("happy", 1.5)
			return
	update_coins(dt)
	update_powerups()
	update_enemies(dt)
	update_sky_and_water(dt)
	vent_sounds()
	update_boss(dt)

	# goal (only open once the boss is beaten)
	if p_pos.x > flag_x * T and state == "play" and boss["done"]:
		var bonus := int(time_left) * 10
		score += 1000 + bonus
		popups.append({"pos": p_pos + Vector2(0, -60), "text": "+%d" % (1000 + bonus), "life": 2.0, "col": Color(1, 0.85, 0.2)})
		state = "cutscene"
		unlock_next()
		cut_t = 0.0
		p_vel = Vector2.ZERO
		touches.clear()

	cam_x = lerpf(cam_x, cam_goal(p_pos.x - 440.0 + p_vel.x * 0.25), minf(1.0, dt * 8.0))


## Where the camera wants to be. While the boss fight runs it stays on the arena, so the whole room is always on screen.
func cam_goal(want: float) -> float:
	if boss.get("active", false) and not boss.get("done", false):
		return float(W * T) - SCREEN_W
	return clampf(want, 0.0, W * T - SCREEN_W)


func wall_rect() -> Rect2:
	return Rect2(p_pos.x + p_face * 44.0 - 22.0, p_pos.y - 12.0, 44.0, PLAYER_SIZE.y + 24.0)


func scoop_rect() -> Rect2:
	var fx := p_pos.x + PLAYER_SIZE.x * 0.5
	var w := 104.0
	return Rect2(fx + (0.0 if p_face > 0 else -w), p_pos.y - 6.0, w, PLAYER_SIZE.y + 12.0)


func hurt_enemy_with_roti(e: Dictionary) -> void:
	squash_enemy(e)
	score += 50


func update_weapons(dt: float) -> void:
	if scoop_t > 0.0:
		var sr := scoop_rect()
		for e in enemies:
			if e["alive"] and not scoop_hit.has(e) and sr.intersects(Rect2(e["p"], enemy_size(e))):
				scoop_hit[e] = true
				hurt_enemy_with_roti(e)
		if boss["active"] and not boss["done"] and boss["dying"] <= 0.0 and not scoop_hit.has("boss") and float(boss["hurt_cd"]) <= 0.0 and sr.intersects(Rect2(boss["p"], BOSS_SIZE)):
			scoop_hit["boss"] = true
			hit_boss()
	for i in range(thrown.size() - 1, -1, -1):
		var th_r: Dictionary = thrown[i]
		th_r["p"] += th_r["v"] * dt
		th_r["rot"] += dt * 16.0
		th_r["life"] -= dt
		var rc := Rect2(th_r["p"] - Vector2(16, 16), Vector2(32, 32))
		var gone: bool = th_r["life"] <= 0.0
		for e in enemies:
			if e["alive"] and rc.intersects(Rect2(e["p"], enemy_size(e))):
				hurt_enemy_with_roti(e)
				gone = true
				break
		if not gone and boss["active"] and not boss["done"] and boss["dying"] <= 0.0 and float(boss["hurt_cd"]) <= 0.0 and rc.intersects(Rect2(boss["p"], BOSS_SIZE)):
			hit_boss()
			gone = true
		if not gone and is_solid(floori(th_r["p"].x / T), floori(th_r["p"].y / T)):
			gone = true
		if gone:
			burst(th_r["p"], Color(0.95, 0.8, 0.45), 6, 140.0)
			thrown.remove_at(i)


func hit_block(tp: Vector2i) -> void:
	var k: String = grid.get(tp, "")
	if k == "?":
		grid[tp] = "U"
		bumps[tp] = 0.2
		if power_blocks.has(tp):
			powerups.append({"p": Vector2(tp.x * T + 6, (tp.y - 1) * T + 6), "type": power_blocks[tp]})
			burst(Vector2((tp.x + 0.5) * T, tp.y * T), Color(1, 0.85, 0.4), 14, 240.0)
		else:
			var bk := food_pick(tp.x * 31 + tp.y * 7)
			var bpts: int = food_pts(bk)
			var bname: String = FOOD_INFO[bk]["name"]
			coin_count += 1
			score += bpts * 2
			popups.append({"pos": Vector2((tp.x + 0.5) * T - 40, tp.y * T - 8), "text": "%s +%d" % [bname, bpts * 2], "life": 1.1, "col": Color(1, 0.95, 0.5)})
			burst(Vector2((tp.x + 0.5) * T, tp.y * T), Color(1, 0.9, 0.2), 10, 220.0)
		kill_enemies_above(tp)
	elif k == "B":
		grid.erase(tp)
		score += 50
		for i in 8:
			particles.append({
				"pos": Vector2((tp.x + 0.5) * T, (tp.y + 0.5) * T),
				"vel": Vector2(randf_range(-240, 240), randf_range(-520, -200)),
				"life": 1.0, "col": Color(1, 0.5, 0.2), "size": 9.0, "grav": true,
			})
		kill_enemies_above(tp)
	elif k == "M":
		grid[tp] = "MU"
		audio.sfx("bonk")
		bumps[tp] = 0.2
		if power_blocks.has(tp):
			# the power-up drops out of the box right onto the head that bonked it
			powerups.append({"p": Vector2(tp.x * T + 6, (tp.y + 1) * T + 4), "type": power_blocks[tp]})
		burst(Vector2((tp.x + 0.5) * T, (tp.y + 1) * T), Color(1, 0.85, 0.4), 14, 240.0)
		kill_enemies_above(tp)
	elif k == "U" or k == "MU" or k == "S" or k == "G":
		audio.sfx("thud", -8.0)
		bumps[tp] = 0.12


func kill_enemies_above(tp: Vector2i) -> void:
	var r := Rect2(tp.x * T - 4, (tp.y - 1) * T, T + 8, T)
	for e in enemies:
		if e["alive"] and Rect2(e["p"], enemy_size(e)).intersects(r):
			squash_enemy(e)


func update_powerups() -> void:
	var pr := Rect2(p_pos, PLAYER_SIZE)
	var names := {"shield": "TEH TARIK SHIELD!", "speed": "HOT SAMBAL! SPEED UP!", "magnet": "LUCKY MONEY!", "roti": "ROTI CANAI +5!", "dash": "TARIK DASH!", "wall": "INVISIBLE WALL 5s!", "haste": "FAST HANDS!", "ghost": "GHOST SHIELD 5s!", "star": "FIGHTING SPIRIT!"}
	for i in range(powerups.size() - 1, -1, -1):
		var pu: Dictionary = powerups[i]
		var pp: Vector2 = pu["p"]
		if not pr.intersects(Rect2(pp, Vector2(36, 36))):
			continue
		var kind: String = pu["type"]
		match kind:
			"shield":
				shield = true
			"speed":
				speed_t = 8.0
			"magnet":
				magnet_t = 10.0
			"roti":
				roti_ammo = mini(roti_ammo + 5, 9)
				if not has_throw:
					has_throw = true
					popups.append({"pos": pp + Vector2(-70, -60), "text": "ROTI THROW UNLOCKED! PRESS %s" % clean_key_name("throw"), "life": 2.4, "col": Color(0.95, 0.8, 0.45)})
			"dash":
				if not dash_unlocked:
					dash_unlocked = true
					popups.append({"pos": pp + Vector2(-70, -60), "text": "TARIK DASH UNLOCKED! PRESS %s" % clean_key_name("dash"), "life": 2.4, "col": Color(1, 0.7, 0.3)})
			"wall":
				wall_t = 5.0
			"haste":
				haste_t = 8.0
			"ghost":
				ghost_t = 5.0
			"star":
				star_t = 6.0
		score += 300
		audio.sfx("shield" if kind == "shield" else "powerup")
		popups.append({"pos": pp + Vector2(-20, -10), "text": names[kind], "life": 1.4, "col": Color(1, 0.95, 0.7)})
		match kind:
			"shield":
				set_expr("smug", 1.4)
			"magnet":
				set_expr("stars", 1.6)
			"speed":
				set_expr("chili", 1.2)
			_:
				set_expr("happy", 1.2)
		burst(pp + Vector2(18, 18), Color(1, 0.85, 0.4), 16, 240.0)
		powerups.remove_at(i)


func update_coins(dt: float) -> void:
	var pc := p_pos + PLAYER_SIZE * 0.5
	if magnet_t > 0.0:
		for i in coins.size():
			var cpos: Vector2 = coins[i]
			if cpos.distance_to(pc) < 260.0:
				coins[i] = cpos.move_toward(pc, 560.0 * dt)
	for i in range(coins.size() - 1, -1, -1):
		if coins[i].distance_to(pc) < 30.0:
			var fk: String = coin_kind[i]
			var fpts: int = food_pts(fk)
			var fname: String = FOOD_INFO[fk]["name"]
			burst(coins[i], Color(1, 0.9, 0.5), 8, 160.0)
			audio.sfx("coin", -4.0, 1.0 + 0.04 * float(coin_count % 6), 0.0)
			popups.append({"pos": coins[i] + Vector2(-30, -20), "text": "%s +%d" % [fname, fpts], "life": 0.8, "col": Color(1, 0.95, 0.7)})
			coins.remove_at(i)
			coin_kind.remove_at(i)
			coin_count += 1
			score += fpts
			if coin_count % 10 == 0:
				lives += 1
				audio.sfx("oneup")
				popups.append({"pos": p_pos + Vector2(0, -40), "text": "1UP!", "life": 1.2, "col": Color(0.4, 1, 0.5)})
				set_expr("happy", 1.0)


func update_enemies(dt: float) -> void:
	var pr := Rect2(p_pos, PLAYER_SIZE)
	for e in enemies:
		if not e["alive"]:
			e["squash"] -= dt
			continue
		var ep: Vector2 = e["p"]
		var esz: Vector2 = enemy_size(e)
		if absf(ep.x - (cam_x + SCREEN_W * 0.5)) > 1000.0:
			continue
		# voice: a call now and then, quieter the further from the player; guards and barrels are on a faster timer
		voice_cd[e] = float(voice_cd.get(e, randf_range(0.5, 4.0))) - dt
		if voice_cd[e] <= 0.0:
			var vn: String = audio.voice_of(str(e.get("animal", "")))
			var cd_min := 2.5 if e["type"] == "guard" else (1.1 if e["type"] == "barrel" else 5.0)
			voice_cd[e] = randf_range(cd_min, cd_min + 4.0)
			if vn != "":
				audio.sfx_at(vn, absf(ep.x - p_pos.x), 800.0, -4.0 if e["type"] != "guard" else 0.0)
		if e["type"] == "flyer":
			# flying bot: hovers back and forth, ignores terrain
<<<<<<< HEAD
			var fnx: float = ep.x + e["dir"] * 90.0 * dt
			var fny: float = e["oy"] + sin(t * 2.5 + e["ox"] * 0.01) * 30.0
			if absf(fnx - e["ox"]) > 160.0 or not area_clear(Rect2(fnx, fny, esz.x, esz.y)):
=======
			ep.x += e["dir"] * 90.0 * enemy_speed * dt
			if absf(ep.x - e["ox"]) > 160.0:
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
				e["dir"] = -e["dir"]
				fnx = ep.x
			e["p"] = Vector2(fnx, fny)
		else:
			# walking drone (slow) / rolling wheel robot (fast)
<<<<<<< HEAD
			var spd := 150.0 if e["type"] == "roller" else 70.0
			if e["type"] == "barrel":
				spd = 185.0
			elif e["type"] == "guard":
				spd = 62.0 if e["animal"] == "pocong" else 48.0
				if absf(ep.x - e["ox"]) > 5.0 * T and signf(ep.x - e["ox"]) == float(e["dir"]):
					e["dir"] = -e["dir"]
				if e["animal"] == "pocong" and e["vy"] == 0.0 and fposmod(t + e["ox"] * 0.013, 1.9) < dt:
					e["vy"] = -640.0
			if e.get("minion", false):
				spd = 230.0
=======
			var spd := (150.0 if e["type"] == "roller" else 70.0) * enemy_speed
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
			var vy: float = e["vy"] + GRAVITY * dt
			if e["vy"] == 0.0:
				# standing on the ground: never walk off an edge. Look one stride ahead of the leading foot.
				var lead: float = ep.x + esz.x * 0.5 + e["dir"] * (esz.x * 0.5 + spd * dt + 4.0)
				var lead_col := floori(lead / T)
				if not grid.has(Vector2i(lead_col, GROUND_Y)) or hazard_cols.has(lead_col):
					e["dir"] = -e["dir"]
			var res := move_box(ep, esz, Vector2(e["dir"] * spd, vy), dt)
			e["p"] = res["p"]
			e["vy"] = 0.0 if res["floor"] else res["v"].y
			if res["wall"]:
				e["dir"] = -e["dir"]
			var ahead := floori((e["p"].x + esz.x * 0.5 + e["dir"] * (esz.x * 0.5 + 6.0)) / T)
			for arow in [GROUND_Y - 1, GROUND_Y - 2]:
				if grid.get(Vector2i(ahead, arow), "") in ["X", "J", "L", "F"]:
					e["dir"] = -e["dir"]
					break
			var ecol := floori((e["p"].x + esz.x * 0.5) / T)
			if hazard_cols.has(ecol) and e["p"].y + esz.y > GROUND_Y * T + 26.0:
				e["alive"] = false
				e["squash"] = 0.0
				for q in 8:
					particles.append({"pos": Vector2(e["p"].x + 40.0, GROUND_Y * T + 20.0), "vel": Vector2(randf_range(-120, 120), randf_range(-380, -140)), "life": 0.7, "col": Color(0.75, 0.9, 1.0) if (str(th()["hazard"]) != "tar" and str(th()["hazard"]) != "clay") else Color(0.45, 0.3, 0.2), "size": 7.0, "grav": true})
				continue
			if e["p"].y > H * T + 100:
				e["alive"] = false
				e["squash"] = 0.0
				continue
		if e["type"] != "flyer" and not e.get("minion", false):
			# ground walkers never pile up: two that meet turn back, so a jump never faces a stack of them
			var er := Rect2(e["p"], enemy_size(e))
			for o in enemies:
				if o == e or not o["alive"] or o["type"] == "flyer":
					continue
				if er.intersects(Rect2(o["p"], enemy_size(o))):
					var away: float = signf(e["p"].x - o["p"].x)
					if away == 0.0:
						away = 1.0 if enemies.find(e) < enemies.find(o) else -1.0
					e["dir"] = int(away)
					e["p"] = Vector2(e["p"].x + away * 3.0, e["p"].y)
					break
		if wall_t > 0.0 and wall_rect().intersects(Rect2(e["p"], enemy_size(e))):
			squash_enemy(e)
			continue
		if pr.intersects(Rect2(e["p"], enemy_size(e))):
			var feet := p_pos.y + PLAYER_SIZE.y
			if dash_t > 0.0 or star_t > 0.0:
				squash_enemy(e)
			else:
				kill_player()
				return


# ----------------------------------------------------------------- boss ---

func reset_boss() -> void:
	boss = {
<<<<<<< HEAD
		"p": Vector2(W * T - 6.0 * T - BOSS_SIZE.x, GROUND_Y * T - BOSS_SIZE.y),
		"vy": 0.0, "jvx": 0.0, "on_floor": true,
		"hp": int(th()["boss_hp"]), "max": int(th()["boss_hp"]), "hurt_cd": 0.0, "active": false, "stun": 0.0,
		"dir": -1, "cd": 1.5, "dying": 0.0, "done": false,
		"kind": str(th()["boss"]), "ai": str(th()["ai"]), "wind": 0.0, "charging": false,
=======
		"p": Vector2(boss_spawn_x, GROUND_Y * T - boss_size.y),
		"vy": 0.0, "jvx": 0.0, "on_floor": true,
		"hp": boss_hp, "active": false, "stun": 0.0,
		"dir": -1, "cd": 1.5, "dying": 0.0, "done": false,
		"tele": 0.0, "rush": false, "salvo": 0, "salvo_t": 0.0,
		"chain": 0, "pending": false, "rage_seen": 0,
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
	}
	boss_shots.clear()
	boss_hazards.clear()


func update_boss(dt: float) -> void:
	if boss["done"] or state != "play":
		return
	if not boss["active"]:
		if p_pos.x > boss_trigger_x:
			boss["active"] = true
<<<<<<< HEAD
			audio.sfx("boss_appear")
			audio.sfx("b_%d" % clampi(cur_level, 0, 5), 0.0, 1.0, 0.0)
			popups.append({"pos": Vector2(p_pos.x - 80, 200), "text": ("BIG BOSS: %s" % th()["boss_name"]) if cur_level >= 5 else ("%s  (%d/5)" % [th()["boss_name"], cur_level + 1]), "life": 2.6, "col": Color(1, 0.4, 0.5)})
			powerups.append({"p": Vector2(ARENA_L + 260.0, (GROUND_Y - 2) * T), "type": "roti"})
=======
			popups.append({"pos": Vector2(p_pos.x - 80, 200), "text": "BOSS: " + boss_name, "life": 2.2, "col": Color(1, 0.4, 0.5)})
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
		return

	# energy barrier keeps the player in the arena
	p_pos.x = clampf(p_pos.x, arena_l, W * T - PLAYER_SIZE.x)

	var bp: Vector2 = boss["p"]
	if boss["dying"] > 0.0:
		boss["dying"] -= dt
		boss_hazards.clear()
		burst(bp + Vector2(randf() * boss_size.x, randf() * boss_size.y), Color(1, 0.6, 0.2), 3, 260.0)
		if boss["dying"] <= 0.0:
			boss["done"] = true
			for me in enemies:
				if me.get("minion", false):
					me["alive"] = false
					me["squash"] = 0.0
			score += 5000
			burst(bp + boss_size * 0.5, Color(1, 0.9, 0.3), 60, 420.0)
			popups.append({"pos": bp + Vector2(0, -20), "text": "BOSS DEFEATED! +5000", "life": 2.5, "col": Color(1, 1, 0.3)})
		return

<<<<<<< HEAD
	var rage: int = clampi(int(3.0 * float(boss["max"] - boss["hp"]) / float(boss["max"])), 0, 2)   # boss gets nastier as it is hurt
	boss["hurt_cd"] = maxf(0.0, float(boss["hurt_cd"]) - dt)
=======
	# 3 phases by share of HP lost, so any boss HP works (rage 0..2)
	var rage: int = clampi(int(float(boss_hp - int(boss["hp"])) / float(boss_hp) * 3.0), 0, 2)
	if rage > int(boss["rage_seen"]):
		boss["rage_seen"] = rage
		boss["pending"] = boss_special != ""   # use the signature skill next
	if update_hazards(dt):
		return
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
	boss["stun"] = maxf(0.0, boss["stun"] - dt)
	boss["cd"] -= dt
	if cur_level >= 5:
		boss["minion_cd"] = float(boss.get("minion_cd", 5.0)) - dt
		if float(boss["minion_cd"]) <= 0.0 and boss["stun"] <= 0.0:
			boss["minion_cd"] = 8.0 - rage * 1.5
			summon_minions(rage)
	var stunned: bool = boss["stun"] > 0.0
	var to_player := signf((p_pos.x + PLAYER_SIZE.x * 0.5) - (bp.x + boss_size.x * 0.5))

	var vx := 0.0
	if stunned:
		boss["rush"] = false
		boss["tele"] = 0.0
		boss["salvo"] = 0
		boss["chain"] = 0
	else:
		if boss["rush"]:
			vx = boss["dir"] * (520.0 + rage * 60.0) * boss_speed
		elif boss["tele"] > 0.0:
			boss["tele"] -= dt
			if boss["tele"] <= 0.0:
				boss["rush"] = true
		elif boss["on_floor"]:
			if to_player != 0.0:
				boss["dir"] = int(to_player)
<<<<<<< HEAD
			vx = boss["dir"] * (45.0 + rage * 20.0)
			if boss["ai"] == "charge":
				# charger: lobs jelly in arcs, or winds up and CHARGES across the arena
				if boss["wind"] > 0.0:
					vx = 0.0
					boss["wind"] -= dt
					if boss["wind"] <= 0.0:
						boss["charging"] = true
				elif boss["charging"]:
					vx = boss["dir"] * (430.0 + rage * 50.0)
				elif boss["cd"] <= 0.0:
					if randf() < 0.5:
						boss_lob(rage)
						boss["cd"] = 2.4 - rage * 0.2
					else:
						boss["wind"] = 0.9
						audio.sfx("b_%d" % clampi(cur_level, 0, 5), 0.0, 0.85)
						popups.append({"pos": bp + Vector2(0, -30), "text": "!!", "life": 0.8, "col": Color(1, 0.4, 0.3)})
						boss["cd"] = 3.2
			elif boss["cd"] <= 0.0:
				if randf() < 0.35:
					boss["vy"] = -950.0               # leap towards the player
					boss["jvx"] = boss["dir"] * (150.0 + rage * 30.0)
					boss["on_floor"] = false
				else:
					boss_shoot(rage)
				boss["cd"] = 2.8 - rage * 0.3
=======
			vx = boss["dir"] * (60.0 + rage * 35.0) * boss_speed
			if boss["cd"] <= 0.0:
				var pick := str(boss_attacks.pick_random())
				if boss_special != "" and (boss["pending"] or (rage >= 1 and randf() < 0.35)):
					pick = boss_special
					boss["pending"] = false
				boss_attack(pick, rage)
				boss["cd"] = maxf(0.6, boss_cd - rage * 0.35)
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
		else:
			vx = boss["jvx"]
		if boss["salvo"] > 0:
			boss["salvo_t"] -= dt
			if boss["salvo_t"] <= 0.0:
				boss_shoot("bolt", rage)
				boss["salvo"] -= 1
				boss["salvo_t"] = 0.28

	var vy: float = boss["vy"] + GRAVITY * dt
	var res := move_box(bp, boss_size, Vector2(vx, vy), dt)
	bp = res["p"]
	bp.x = clampf(bp.x, arena_l, W * T - boss_size.x)
	boss["p"] = bp
	if boss["charging"] and (res["wall"] or bp.x <= ARENA_L + 1.0 or bp.x >= W * T - BOSS_SIZE.x - 1.0):
		boss["charging"] = false
		boss["stun"] = 1.2
		boss["cd"] = 1.5
		burst(bp + BOSS_SIZE * 0.5, Color(1, 0.95, 0.8), 20, 300.0)
		popups.append({"pos": bp + Vector2(0, -30), "text": "KEPALA PUSING!", "life": 1.2, "col": Color(1, 0.9, 0.4)})
	var landed: bool = res["floor"] and not boss["on_floor"]
	boss["on_floor"] = res["floor"]
	boss["vy"] = 0.0 if res["floor"] else res["v"].y
	if landed:
		burst(bp + Vector2(boss_size.x * 0.5, boss_size.y), Color(1, 0.8, 1), 14, 220.0)
	var at_wall: bool = (boss["dir"] < 0 and bp.x <= arena_l + 1.0) or (boss["dir"] > 0 and bp.x >= W * T - boss_size.x - 1.0)
	if boss["rush"] and (res["wall"] or at_wall):
		boss["rush"] = false
		burst(bp + Vector2(boss_size.x * (0.0 if boss["dir"] < 0 else 1.0), boss_size.y * 0.5), Color(1, 0.8, 0.4), 22, 320.0)
		if boss_special == "stampede":
			var rxs := hazard_xs(3, 130.0)
			for k in 3:
				spawn_hazard("drop", rxs[k], 0.7 + k * 0.12, "rock")
		if boss["chain"] > 0:
			boss["chain"] -= 1
			boss["dir"] = -boss["dir"]
			boss["tele"] = 0.35        # turn around and charge again
		else:
			boss["stun"] = boss_stun * 1.8
			boss["cd"] = boss_cd

	# plasma bolts
	for i in range(boss_shots.size() - 1, -1, -1):
		var b: Dictionary = boss_shots[i]
		if b.has("g"):
			b["v"].y += float(b["g"]) * dt
		b["p"] += b["v"] * dt
<<<<<<< HEAD
		if b["p"].x < ARENA_L - 20.0 or b["p"].x > W * T + 20.0 or b["p"].y > GROUND_Y * T:
=======
		b["v"].y += float(b.get("g", 0.0)) * dt
		if b["p"].x < arena_l - 20.0 or b["p"].x > W * T + 20.0:
			boss_shots.remove_at(i)
		elif b.has("g") and b["p"].y > GROUND_Y * T - 8.0:
			burst(b["p"], boss_spike, 10, 200.0)
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
			boss_shots.remove_at(i)
		elif wall_t > 0.0 and wall_rect().intersects(Rect2(b["p"] - Vector2(10, 10), Vector2(20, 20))):
			boss_shots.remove_at(i)
			burst(b["p"], Color(0.6, 0.9, 1.0), 8, 160.0)
		elif Rect2(p_pos, PLAYER_SIZE).intersects(Rect2(b["p"] - Vector2(10, 10), Vector2(20, 20))):
			boss_shots.remove_at(i)
			kill_player()
			return

	# touching the boss: stomp (or dash) it, otherwise it hurts. A stunned boss is harmless.
	if Rect2(p_pos, PLAYER_SIZE).intersects(Rect2(bp, boss_size)):
		var feet := p_pos.y + PLAYER_SIZE.y
		if stunned:
			pass   # a dazed boss is harmless
		elif dash_t > 0.0 and float(boss["hurt_cd"]) <= 0.0:
			hit_boss()
			dash_t = 0.0
		elif star_t > 0.0:
			pass
		else:
			kill_player()


<<<<<<< HEAD
func boss_lob(rage: int) -> void:
	audio.sfx("boss_shot")
	var bp: Vector2 = boss["p"]
	var d: int = boss["dir"]
	var tx := (p_pos.x + PLAYER_SIZE.x * 0.5) - (bp.x + BOSS_SIZE.x * 0.5)
	for k in 1 + (1 if rage >= 2 else 0):
		boss_shots.append({
			"p": Vector2(bp.x + BOSS_SIZE.x * 0.5 + d * 40.0, bp.y + 20.0),
			"v": Vector2(clampf(tx * 0.55, -420.0, 420.0) + (k * 120.0 * d), -620.0 - k * 90.0),
			"g": 1100.0, "kind": "jelly",
		})


## The King calls minions: fast animals that rush the player. Only on the final level.
func summon_minions(rage: int) -> void:
	audio.sfx("b_5", 0.0, 1.1)
	var n := 2 + rage
	var al: Array = th()["animals"]
	for i in n:
		var side := 1 if randf() < 0.5 else -1
		var mx: float = clampf(p_pos.x + side * randf_range(420.0, 620.0), ARENA_L + 60.0, W * T - 140.0)
		enemies.append({
			"p": Vector2(mx, GROUND_Y * T - int((ANIMAL_SIZE.get(al[i % 2], ENEMY_SIZE) as Vector2).y) - 1),
			"sz": ANIMAL_SIZE.get(al[i % 2], ENEMY_SIZE),
			"animal": al[i % 2], "type": "roller", "dir": -side, "alive": true, "squash": 0.0, "vy": 0.0,
			"ox": mx, "oy": float(GROUND_Y * T - int((ANIMAL_SIZE.get(al[i % 2], ENEMY_SIZE) as Vector2).y) - 1), "minion": true,
		})
	popups.append({"pos": Vector2(p_pos.x - 90, 190), "text": "KING CALLS HIS MINIONS!", "life": 1.4, "col": Color(1, 0.45, 0.35)})
	burst(boss["p"] + BOSS_SIZE * 0.5, Color(0.9, 0.3, 0.2), 20, 260.0)


func boss_shoot(rage: int) -> void:
	audio.sfx("boss_shot", 0.0, 0.8)
	var bp: Vector2 = boss["p"]
	var d: int = boss["dir"]
	if (rage >= 2 and randf() < 0.35) or (boss["kind"] == "durian" and rage >= 1 and randf() < 0.5):
		# durians rain from the ceiling around the player
		for i in 2 + (1 if boss["kind"] == "durian" else 0):
			boss_shots.append({
				"p": Vector2(clampf(p_pos.x + randf_range(-260.0, 260.0), ARENA_L + 20.0, W * T - 20.0), -20.0 - i * 90.0),
				"v": Vector2(0.0, 300.0),
			})
		popups.append({"pos": Vector2(p_pos.x - 70, 180), "text": "DURIAN RAIN!", "life": 1.0, "col": Color(1, 0.6, 0.3)})
		return
	boss_shots.append({
		"p": Vector2(bp.x + BOSS_SIZE.x * 0.5 + d * 60.0, GROUND_Y * T - 26.0),
		"v": Vector2(d * (220.0 + rage * 40.0), 0.0),
=======
func boss_attack(kind: String, rage: int) -> void:
	match kind:
		"leap":
			boss["vy"] = -950.0
			boss["jvx"] = boss["dir"] * (200.0 + rage * 60.0) * boss_speed
			boss["on_floor"] = false
		"bolt", "lob":
			boss_shoot(kind, rage)
		"triple":
			boss["salvo"] = 3
			boss["salvo_t"] = 0.0
		"charge":
			boss["tele"] = maxf(0.35, 0.7 - rage * 0.12)   # warning shake, then the rush
		"stampede":
			boss["chain"] = 1 + rage                        # extra charges, turning at each wall
			boss["tele"] = maxf(0.35, 0.7 - rage * 0.12)
			skill_popup("STAMPEDE!")
		"durian_rain":
			var dxs := hazard_xs(3 + rage, 120.0)
			for k in dxs.size():
				spawn_hazard("drop", dxs[k], 0.9 + k * 0.1, "durian")
			skill_popup("DURIAN RAIN!")
		"fire_pillars":
			var pxs := hazard_xs(3 + rage, 140.0)
			for k in pxs.size():
				spawn_hazard("pillar", pxs[k], 0.8 + k * 0.15, "fire")
			skill_popup("FURNACE PILLARS!")
		"barrage":
			var bxs := hazard_xs(3 + mini(rage, 1), 190.0)
			for k in bxs.size():
				spawn_hazard("blast", bxs[k], 0.8 + k * 0.3, "shell")
			skill_popup("MORTAR BARRAGE!")


func skill_popup(text: String) -> void:
	var bp: Vector2 = boss["p"]
	popups.append({"pos": bp + Vector2(-20, -60), "text": text, "life": 1.6, "col": Color(1, 0.55, 0.25)})


## Hazard columns for a skill: one aimed at the player, the others alternating left/right of it.
## `spacing` must leave a gap wider than the player between neighbouring hazards.
func hazard_xs(count: int, spacing: float) -> Array:
	var offs: Array = [0.0]
	var step := 1
	while offs.size() < count:
		offs.append(-float(step) * spacing)
		if offs.size() < count:
			offs.append(float(step) * spacing)
		step += 1
	var lo := 0.0
	var hi := 0.0
	for o in offs:
		lo = minf(lo, float(o))
		hi = maxf(hi, float(o))
	var px := p_pos.x + PLAYER_SIZE.x * 0.5
	var shift := 0.0
	if px + lo < arena_l + 50.0:
		shift = arena_l + 50.0 - (px + lo)
	elif px + hi > W * T - 50.0:
		shift = W * T - 50.0 - (px + hi)
	var xs: Array = []
	for o in offs:
		xs.append(px + float(o) + shift)
	return xs


func spawn_hazard(kind: String, x: float, tele: float, skin: String) -> void:
	boss_hazards.append({"kind": kind, "skin": skin, "x": x,
		"y": -40.0, "t": 0.0, "tele": tele, "fired": false})


## Advances telegraphed hazards. Returns true if one hit the player.
func update_hazards(dt: float) -> bool:
	var gy := GROUND_Y * T
	var pr := Rect2(p_pos, PLAYER_SIZE)
	for i in range(boss_hazards.size() - 1, -1, -1):
		var h: Dictionary = boss_hazards[i]
		h["t"] += dt
		if h["t"] < h["tele"]:
			continue
		var x: float = h["x"]
		var hit := false
		match h["kind"]:
			"drop":
				h["y"] += 950.0 * dt
				if h["y"] >= gy - 14.0:
					burst(Vector2(x, gy - 10.0), boss_spike, 10, 220.0)
					boss_hazards.remove_at(i)
					continue
				hit = pr.intersects(Rect2(x - 14.0, h["y"] - 14.0, 28.0, 28.0))
			"pillar":
				if not h["fired"]:
					h["fired"] = true
					burst(Vector2(x, gy - 10.0), Color(1, 0.6, 0.2), 14, 260.0)
				if h["t"] > h["tele"] + 0.9:
					boss_hazards.remove_at(i)
					continue
				hit = pr.intersects(Rect2(x - 22.0, gy - 230.0, 44.0, 230.0))
			"blast":
				if not h["fired"]:
					h["fired"] = true
					burst(Vector2(x, gy - 30.0), Color(1, 0.6, 0.15), 26, 380.0)
				if h["t"] > h["tele"] + 0.4:
					boss_hazards.remove_at(i)
					continue
				hit = pr.intersects(Rect2(x - 55.0, gy - 100.0, 110.0, 100.0))
		if hit:
			kill_player()
			return true
	return false


func boss_shoot(kind: String, rage: int) -> void:
	var bp: Vector2 = boss["p"]
	var d: int = boss["dir"]
	if kind == "lob":
		# arcing shot aimed at where the player stands now (lands ~1.1 s later)
		var top := Vector2(bp.x + boss_size.x * 0.5 + d * 30.0, bp.y)
		var dx := (p_pos.x + PLAYER_SIZE.x * 0.5) - top.x
		boss_shots.append({"p": top, "v": Vector2(clampf(dx / 1.1, -420.0, 420.0), -620.0), "g": 1100.0})
		return
	boss_shots.append({
		"p": Vector2(bp.x + boss_size.x * 0.5 + d * 60.0, GROUND_Y * T - 26.0),
		"v": Vector2(d * (300.0 + rage * 80.0), 0.0),
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
	})


func hit_boss() -> void:
	var bp: Vector2 = boss["p"]
	boss["hp"] -= 1
<<<<<<< HEAD
	audio.sfx("boss_hit")
	if boss["hp"] > 0:
		audio.sfx("b_%d" % clampi(cur_level, 0, 5), -6.0, 1.25)
	boss["hurt_cd"] = 0.5
	boss["stun"] = 0.5
	boss["charging"] = false
	boss["wind"] = 0.0
=======
	boss["stun"] = boss_stun
	boss["rush"] = false
	boss["tele"] = 0.0
	boss["salvo"] = 0
	boss["chain"] = 0
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
	boss["vy"] = -300.0
	boss["on_floor"] = false
	boss["jvx"] = 0.0
	score += 500
<<<<<<< HEAD
	boss["stun"] = 0.5 if boss["hp"] > 0 else 2.6   # short window after a hit; the killing blow still freezes it
	burst(bp + BOSS_SIZE * 0.5, Color(1, 0.5, 0.2), 24, 320.0)
=======
	burst(bp + boss_size * 0.5, Color(1, 0.5, 0.2), 24, 320.0)
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
	popups.append({"pos": bp + Vector2(0, -30), "text": "HIT! +500", "life": 1.0, "col": Color(1, 0.9, 0.3)})
	if boss["hp"] <= 0:
		audio.sfx("boss_die")
		boss["dying"] = 1.6
		boss_shots.clear()
		boss_hazards.clear()


## Steam vents erupt on a timer (each tile has its own phase). A short puff warns you just before.
const SKY_KIND := ["pot", "rock", "coconut", "coconut", "pot", "rock"]


## Things that drop from the sky (a red shadow warns you first) and creatures that leap out of rivers and the sea.
func update_sky_and_water(dt: float) -> void:
	var pr := Rect2(p_pos + Vector2(8, 10), PLAYER_SIZE - Vector2(16, 14))
	if not boss["active"] and p_pos.x > 22.0 * T and p_pos.x < 188.0 * T:
		sky_cd -= dt
		if sky_cd <= 0.0:
			sky_cd = maxf(1.7, 3.4 - 0.25 * cur_level) + randf() * 1.4
			var dx := p_pos.x + 160.0 + randf() * 520.0
			if not hazard_cols.has(floori(dx / T)):
				sky_drops.append({"x": dx, "y": -80.0, "state": 0, "t": 0.0, "kind": SKY_KIND[clampi(cur_level, 0, 5)]})
	for i in range(sky_drops.size() - 1, -1, -1):
		var d: Dictionary = sky_drops[i]
		d["t"] += dt
		if d["state"] == 0:
			if d["t"] >= 1.0:
				d["state"] = 1
		elif d["state"] == 1:
			d["y"] += 980.0 * dt
			if Rect2(d["x"] - 22.0, d["y"] - 22.0, 44.0, 44.0).intersects(pr):
				kill_player()
				if state != "play":
					return
			if d["y"] >= GROUND_Y * T - 20.0:
				burst(Vector2(d["x"], GROUND_Y * T - 10.0), Color(0.8, 0.65, 0.4), 10, 200.0)
				audio.sfx_at("drop", absf(d["x"] - p_pos.x), 900.0, -3.0)
				d["state"] = 2
				d["t"] = 0.0
		else:
			if d["t"] > 0.25:
				sky_drops.remove_at(i)
	for wx: float in water_spots:
		if absf(wx - p_pos.x) > 900.0:
			continue
		var ph := water_phase(wx)
		if ph < 1.25:
			var pos := water_pos(wx, ph)
			if Rect2(pos.x - 22.0, pos.y - 22.0, 44.0, 44.0).intersects(pr):
				kill_player()
				if state != "play":
					return


func water_phase(wx: float) -> float:
	return fposmod(t * 0.8 + wx * 0.0137, 2.7)


func water_pos(wx: float, ph: float) -> Vector2:
	var h := 175.0 * sin(PI * ph / 1.25)
	return Vector2(wx + sin(ph * 2.0) * 10.0, GROUND_Y * T + 18.0 - h)


func draw_sky_and_water() -> void:
	for d: Dictionary in sky_drops:
		var gy2 := float(GROUND_Y * T)
		if d["state"] == 0:
			var k := clampf(float(d["t"]), 0.0, 1.0)
			var blink := 0.5 + 0.5 * sin(t * 24.0)
			draw_colored_polygon(ellipse_pts(Vector2(d["x"], gy2 + 3.0), 20.0 + 18.0 * k, 6.0 + 3.0 * k), Color(1.0, 0.15, 0.1, 0.25 + 0.3 * k * blink))
			draw_rect(Rect2(d["x"] - 2.0, gy2 - 90.0, 4.0, 80.0 * k), Color(1.0, 0.25, 0.15, 0.25))
		elif d["state"] == 1:
			var tex := animal_sprite("it_" + str(d["kind"]))
			if tex != null:
				var outer := xf
				set_xf(outer * Transform2D(float(d["t"]) * 5.0, Vector2.ONE, 0.0, Vector2(d["x"], d["y"])))
				draw_texture_rect_region(tex, Rect2(-32, -32, 64, 64), Rect2(0, 0, tex.get_height(), tex.get_height()))
				set_xf(outer)
	var jelly: bool = str(th()["hazard"]) == "sea"
	var wtex := animal_sprite("it_jelly" if jelly else "it_fish")
	if wtex == null:
		return
	for wx: float in water_spots:
		if absf(wx - (cam_x + SCREEN_W * 0.5)) > 900.0:
			continue
		var ph := water_phase(wx)
		if ph < 1.25:
			var pos := water_pos(wx, ph)
			var outer := xf
			var tilt := cos(PI * ph / 1.25) * (0.5 if not jelly else 0.12)
			set_xf(outer * Transform2D(tilt, Vector2.ONE, 0.0, pos))
			draw_texture_rect_region(wtex, Rect2(-34, -34, 68, 68), Rect2(0, 0, wtex.get_height(), wtex.get_height()))
			set_xf(outer)
		elif ph < 1.55 or ph > 2.55:
			draw_arc(Vector2(wx, GROUND_Y * T + 22.0), 20.0 + (ph if ph < 1.55 else 0.0) * 6.0, PI, TAU, 14, Color(1, 1, 1, 0.5), 3.0)


func vent_phase(tx: int) -> float:
	return fposmod(t + float(tx / 2) * 0.9, 3.4)


## Plays the steam hiss when a vent near the player begins to erupt.
func vent_sounds() -> void:
	for tp: Vector2i in grid.keys():
		if grid[tp] != "F" or absf((tp.x + 0.5) * T - p_pos.x) > 700.0:
			continue
		var ph := vent_phase(tp.x)
		var was := fposmod(ph - 0.034, 3.4)
		if was < 2.3 and ph >= 2.3:
			audio.sfx_at("vent", absf((tp.x + 0.5) * T - p_pos.x), 700.0, -2.0)


func vent_active(tx: int) -> bool:
	var ph := vent_phase(tx)
	return ph > 2.3 and ph < 3.3


func squash_enemy(e: Dictionary) -> void:
	if e["type"] == "guard":
		burst(e["p"] + Vector2(20, 40), Color(1, 1, 1), 6, 120.0)   # invincible: nothing hurts it
		return
	e["alive"] = false
	e["squash"] = 0.5
	audio.sfx("stomp")
	var dv: String = audio.voice_of(str(e.get("animal", "")))
	if dv != "":
		audio.sfx(dv, -5.0, 1.5)
	set_expr("happy", 0.4)
	score += 100
	popups.append({"pos": e["p"] + Vector2(0, -10), "text": "+100", "life": 0.8, "col": Color(1, 1, 1)})
	burst(e["p"] + Vector2(20, 20), Color(1, 0.5, 0.2), 10, 200.0)


func start_drown(at: Vector2) -> void:
	var kind := str(th()["hazard"])
	audio.sfx("splash" if kind in ["river", "sea", "hole"] else "drop")
	kill_player(true)
	drown_kind = kind
	drown_t = 0.0
	p_vel = Vector2(p_vel.x * 0.2, 60.0)
	set_expr("hurt", 1.6)
	var col := Color(0.7, 0.88, 1.0)
	var n := 22
	match kind:
		"tar":
			col = Color(0.1, 0.09, 0.1)
			n = 12
		"clay":
			col = Color(0.62, 0.38, 0.22)
			n = 16
		"hole":
			col = Color(0.55, 0.5, 0.45)
			n = 16
		"sea":
			col = Color(0.75, 0.95, 1.0)
			n = 28
	for i in n:
		particles.append({
			"pos": at + Vector2(randf_range(-18, 18), 0), "vel": Vector2(randf_range(-170, 170), randf_range(-520, -180)),
			"life": randf_range(0.6, 1.1), "col": col, "size": randf_range(5.0, 11.0), "grav": true,
		})
	popups.append({"pos": at + Vector2(-60, -90), "text": {"tar": "TERPERANGKAP DALAM TAR!", "clay": "TERPERANGKAP DALAM LUMPUR!", "hole": "LUBANG JALAN!", "river": "HANYUT DI SUNGAI!", "sea": "TENGGELAM!"}.get(kind, "JATUH!"), "life": 1.4, "col": Color(1, 0.8, 0.5)})


func kill_player(force := false) -> void:
	if state != "play":
		return
	if not force:
		if settings.god_mode or invuln > 0.0 or ghost_t > 0.0:
			return
		if shield:
			# the shield absorbs one hit
			shield = false
			audio.sfx("shield", 0.0, 0.7)
			invuln = 1.5
			p_vel.y = -420.0
			burst(p_pos + PLAYER_SIZE * 0.5, Color(1, 0.8, 0.4), 24, 300.0)
			popups.append({"pos": p_pos + Vector2(-10, -50), "text": "TEH TUMPAH!", "life": 1.0, "col": Color(1, 0.8, 0.4)})
			set_expr("hurt", 0.8)
			return
	lives -= 1
	audio.sfx("hurt")
	state = "dead"
	dead_timer = 1.6
	p_vel = Vector2(0, -700)
	if str(th().get("hazard", "")) != "" and hazard_cols.has(floori((p_pos.x + PLAYER_SIZE.x * 0.5) / T)) and p_pos.y + PLAYER_SIZE.y > GROUND_Y * T:
		p_vel = Vector2(0, 60)
	else:
		burst(p_pos + PLAYER_SIZE * 0.5, Color(1, 0.6, 0.3), 20, 320.0)


func burst(pos: Vector2, col: Color, n: int, speed: float) -> void:
	for i in n:
		var a := randf() * TAU
		particles.append({
			"pos": pos,
			"vel": Vector2(cos(a), sin(a)) * randf_range(0.3, 1.0) * speed,
			"life": randf_range(0.3, 0.7), "col": col, "size": randf_range(3.0, 6.0), "grav": false,
		})


func update_effects(dt: float) -> void:
	for i in range(particles.size() - 1, -1, -1):
		var p: Dictionary = particles[i]
		p["life"] -= dt
		if p["grav"]:
			p["vel"].y += 1500.0 * dt
		p["pos"] += p["vel"] * dt
		if p["life"] <= 0.0:
			particles.remove_at(i)
	for i in range(popups.size() - 1, -1, -1):
		popups[i]["life"] -= dt
		popups[i]["pos"].y -= 40.0 * dt
		if popups[i]["life"] <= 0.0:
			popups.remove_at(i)
	for tp in bumps.keys():
		bumps[tp] -= dt
		if bumps[tp] <= 0.0:
			bumps.erase(tp)


# -------------------------------------------------------------- drawing ---
## Visual theme: sunny, hand-painted Kuala Lumpur. Warm palette, shophouses,
## coffee shop signboards and a mamak uncle hero with facial expressions.

const INK := Color("3b2418")
const CREAM := Color("fff1d6")
const SKIN := Color("c88a5a")
const SKIN_D := Color("9b6038")
const RED := Color("c8372d")
const GOLD := Color("f2b632")
const WOOD := Color("7a4a2a")
const WOOD_D := Color("4f2f1a")
const NAVY := Color("1c2f7a")

const CUT_ZOOM := 1.1        # seconds of zoom-in before the close-up
const CUT_BODY := 8.2        # seconds of close-up (teh tarik, roti canai, finale)

var cut_t := 0.0
var expr := ""
var expr_t := 0.0
var xf := Transform2D.IDENTITY
var outfit := {}   # look used by draw_mamak() (empty = hero Arjun)
var sprite_tex := {}              # animal name -> 4-frame strip texture (160x160 frames)
var intro_tex: Texture2D = null   # photographic opening shot
var bust_only := false   # draw only head and shoulders (chat avatars)


func set_xf(m: Transform2D) -> void:
	xf = m
	draw_set_transform_matrix(m)


func world_xf(zoom: float, shift: Vector2) -> Transform2D:
	return Transform2D(0.0, Vector2(zoom, zoom), 0.0, Vector2(-cam_x * zoom, 0.0) + shift)


func set_expr(kind: String, dur: float) -> void:
	expr = kind
	expr_t = dur


func cur_expr() -> String:
	if state == "dead" or state == "over":
		return "dizzy"
	if state == "cutscene" or state == "win":
		return "happy"
	if expr_t > 0.0:
		return expr
	if speed_t > 0.0:
		return "chili"
	if dash_t > 0.0:
		return "dash"
	if shield:
		return "smug"
	if not p_on_floor:
		return "jump"
	return "idle"


func th() -> Dictionary:
	return THEMES[clampi(cur_level, 0, THEMES.size() - 1)]


func tone(list: Array) -> Array:
	var out: Array = []
	for h in list:
		out.append(Color(str(h)))
	return out


func has_next_level() -> bool:
	return cur_level + 1 < levels.size() and is_level_unlocked(cur_level + 1)


func action_key_name(action: String) -> String:
	if settings != null and settings.binds.has(action) and not settings.binds[action].is_empty():
		return OS.get_keycode_string(settings.binds[action][0])
	return "?"


func clean_key_name(action: String) -> String:
	var k := action_key_name(action).to_upper()
	match k:
		"SPACE": return "SPC"
		"SHIFT": return "SHFT"
		"CONTROL": return "CTRL"
		"ESCAPE": return "ESC"
		"RETURN", "ENTER": return "ENT"
		"RIGHT": return "RGT"
		"LEFT": return "LFT"
		"UP": return "UP"
		"DOWN": return "DN"
		_: return k


## Plain text with a little extra space between letters and a wider gap between words.
## No outline: only a faint soft shadow, so names stay clean and easy to read.
func txt_sp(str_in: String, pos: Vector2, size: int, col: Color, align := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, shadow := true) -> void:
	txt_core(str_in, pos, size, col, align, w, false, shadow)


## Chunky logo lettering: thick outline, a 3D slab underneath, then the fill colour.
func logo_text(str_in: String, centre_x: float, y: float, size: int, fill: Color, edge: Color, slab: Color, track := 4.0) -> void:
	var widths: Array[float] = []
	var total := 0.0
	for i in str_in.length():
		var wch := font.get_string_size(str_in[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		if str_in[i] == " ":
			wch = size * 0.3
		widths.append(wch)
		total += wch + track
	var x := centre_x - total * 0.5
	for i in str_in.length():
		var ch := str_in[i]
		if ch != " ":
			for dy in range(14, 0, -2):
				draw_string_outline(font, Vector2(x, y + dy), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, maxi(6, size / 7), slab)
			draw_string_outline(font, Vector2(x, y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, maxi(8, size / 6), edge)
			draw_string(font, Vector2(x, y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, fill)
		x += widths[i] + track


## Bunga raya (hibiscus), Malaysia's national flower.
func draw_hibiscus(c: Vector2, r: float) -> void:
	for k in 5:
		var a := -PI * 0.5 + k * TAU / 5.0
		var pc := c + Vector2(cos(a), sin(a)) * r * 0.55
		draw_colored_polygon(ellipse_pts(pc, r * 0.52, r * 0.52), Color("e0303c"))
		draw_arc(pc, r * 0.52, 0, TAU, 14, Color("8a1a24"), 2.0)
	draw_circle(c, r * 0.3, Color("a8202a"))
	draw_line(c, c + Vector2(r * 0.7, -r * 0.7), Color("f2c53a"), 3.0)
	for k in 3:
		draw_circle(c + Vector2(r * (0.5 + k * 0.1), -r * (0.5 + k * 0.1)), 3.0, Color("f2c53a"))


func hash01(n: int) -> float:
	return fposmod(sin(float(n) * 12.9898) * 43758.5453, 1.0)


func lum(c: Color) -> float:
	return 0.299 * c.r + 0.587 * c.g + 0.114 * c.b


const WORD_GAP := 0.32      # width of a space, as a fraction of the font size
const LETTER_GAP := 0.03   # extra space between letters


func text_w(str_in: String, size: int) -> float:
	var track := maxf(1.0, size * LETTER_GAP)
	var total := 0.0
	for i in str_in.length():
		var ch := str_in[i]
		total += (size * WORD_GAP if ch == " " else font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x) + track
	return total


## Core text routine. Light text gets a dark outline; dark text gets a bright outline so it
## stays readable on any background.
func txt_core(str_in: String, pos: Vector2, size: int, col: Color, align: int, w: float, outline: bool, shadow: bool) -> void:
	var track := maxf(1.0, size * LETTER_GAP)
	var total := text_w(str_in, size)
	var x := pos.x
	if align == HORIZONTAL_ALIGNMENT_CENTER and w > 0.0:
		x = pos.x + (w - total) * 0.5
	elif align == HORIZONTAL_ALIGNMENT_RIGHT and w > 0.0:
		x = pos.x + w - total
	var dark := lum(col) < 0.5
	var oc := Color(1.0, 0.97, 0.86, minf(1.0, col.a + 0.1)) if dark else Color(0.08, 0.13, 0.25, col.a)
	var osz := maxi(3, size / 6)
	for i in str_in.length():
		var ch := str_in[i]
		if ch == " ":
			x += size * WORD_GAP + track
			continue
		if outline or dark:
			draw_string_outline(font, Vector2(x, pos.y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, osz, oc)
		elif shadow:
			draw_string(font, Vector2(x + 1.0, pos.y + 2.0), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, 0.4 * col.a))
		draw_string(font, Vector2(x, pos.y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
		x += font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + track


func txt(s: String, pos: Vector2, size: int, col: Color, align := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void:
	txt_core(s, pos, size, col, align, w, true, false)


## Greedy word wrap using the same spacing as txt(). Returns the lines.
func wrap_lines(str_in: String, size: int, width: float) -> Array:
	var lines: Array = []
	var cur := ""
	for word in str_in.split(" "):
		var trial := word if cur == "" else cur + " " + word
		if cur != "" and text_w(trial, size) > width:
			lines.append(cur)
			cur = word
		else:
			cur = trial
	if cur != "":
		lines.append(cur)
	return lines


## Typed paragraph: wraps the FULL text first, then reveals `count` characters, so words never jump lines.
func para(full: String, pos: Vector2, size: int, col: Color, width: float, line_h: float, count: int, align := HORIZONTAL_ALIGNMENT_LEFT, outline := false) -> void:
	var left := count
	var y := pos.y
	for ln: String in wrap_lines(full, size, width):
		if left <= 0:
			break
		var piece: String = ln.left(left)
		var lx := pos.x
		if align == HORIZONTAL_ALIGNMENT_CENTER:
			lx = pos.x + (width - text_w(ln, size)) * 0.5   # centre on the full line so it doesn't slide
		txt_core(piece, Vector2(lx, y), size, col, HORIZONTAL_ALIGNMENT_LEFT, -1.0, outline, false)
		left -= ln.length() + 1
		y += line_h


func ellipse_pts(c: Vector2, rx: float, ry: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 33:
		var a := TAU * float(i) / 32.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func star_pts(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var rr := r if i % 2 == 0 else r * 0.45
		var a := -PI * 0.5 + TAU * float(i) / 10.0
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	return pts


func _draw() -> void:
	set_xf(Transform2D.IDENTITY)
	var closeup := (state == "cutscene" and cut_t > CUT_ZOOM) or state == "win"
	if closeup:
		draw_victory()
		if state == "cutscene" and cut_t < CUT_ZOOM + 0.4:
			draw_rect(Rect2(0, 0, SCREEN_W, 720), Color(1, 0.95, 0.8, 1.0 - (cut_t - CUT_ZOOM) / 0.4))
		# no play HUD here: the victory screen has its own banner, score line and buttons, and the HUD would sit on top of them
		return

	if state == "story":
		draw_story()
		return
	draw_backdrop()

	var z := 1.0
	var shift := Vector2.ZERO
	if state == "cutscene":
		var k := clampf(cut_t / CUT_ZOOM, 0.0, 1.0)
		k = k * k * (3.0 - 2.0 * k)
		z = lerpf(1.0, 2.4, k)
		var fs := Vector2(p_pos.x + PLAYER_SIZE.x * 0.5 - cam_x, p_pos.y + 20.0)
		shift = Vector2(640.0, 400.0) - fs * z
	set_xf(world_xf(z, shift))
	draw_tiles()
	draw_coins()
	draw_powerups()
	draw_stall()
	draw_checkpoint_flags()
	draw_npcs()
	draw_sky_and_water()
	if boss["active"] and not boss["done"]:
<<<<<<< HEAD
		# energy barrier: a soft shimmering curtain with drifting sparks, not a hard line
		var bpulse := 0.5 + 0.5 * sin(t * 4.0)
		for bi in 8:
			var bx2 := ARENA_L - 2.0 - bi * 7.0
			draw_rect(Rect2(bx2, 0, 7, GROUND_Y * T), Color(1, 0.75, 0.3, (0.16 - bi * 0.018) * (0.7 + 0.3 * bpulse)))
		for bk in 14:
			var by2 := fposmod(hash01(bk) * GROUND_Y * T - t * (40.0 + hash01(bk + 7) * 50.0), float(GROUND_Y * T))
			draw_circle(Vector2(ARENA_L - 3.0 + sin(t * 3.0 + bk) * 4.0, by2), 2.5, Color(1, 0.9, 0.5, 0.6))
	draw_boss()
	draw_roti_weapons()
=======
		draw_rect(Rect2(arena_l - 4.0, 0, 6, GROUND_Y * T), Color(1, 0.75, 0.3, 0.35 + 0.15 * sin(t * 6.0)))
	draw_boss()
	draw_boss_hazards()
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
	for e in enemies:
		draw_enemy(e)
	if not menu_bg():
		draw_colored_polygon(ellipse_pts(p_pos + Vector2(PLAYER_SIZE.x * 0.5, PLAYER_SIZE.y + 1.0), 34.0, 7.0), Color(0, 0, 0, 0.22))
		draw_player()
	draw_hazards()
	for p in particles:
		var a: float = clampf(p["life"] * 2.0, 0.0, 1.0)
		var c: Color = p["col"]
		draw_rect(Rect2(p["pos"] - Vector2(p["size"], p["size"]) * 0.5, Vector2(p["size"], p["size"])), Color(c.r, c.g, c.b, a))
	for pu in popups:
		var c2: Color = pu["col"]
		txt(pu["text"], pu["pos"], 22, Color(c2.r, c2.g, c2.b, clampf(pu["life"] * 2.0, 0.0, 1.0)))
	set_xf(Transform2D.IDENTITY)
	if state == "cutscene" and cut_t > CUT_ZOOM - 0.35:
		draw_rect(Rect2(0, 0, SCREEN_W, 720), Color(1, 0.95, 0.8, (cut_t - (CUT_ZOOM - 0.35)) / 0.35))

	if not menu_bg():
		for vi in 6:
			var va := 0.035 * (6 - vi)
			draw_rect(Rect2(0, vi * 14, SCREEN_W, 14), Color(0.05, 0.08, 0.15, va))
			draw_rect(Rect2(0, 720 - (vi + 1) * 14, SCREEN_W, 14), Color(0.05, 0.08, 0.15, va))
	draw_hud()
	if state == "talk":
		draw_talk_box()


# ------------------------------------------------------------------ npc ---

const CHECKPOINTS := [120]


## Two flag poles frame each checkpoint. The flags droop in grey until reached, then fly the Jalur Gemilang.
func draw_checkpoint_flags() -> void:
	var gy := float(GROUND_Y * T)
	for cp: int in CHECKPOINTS:
		var reached := checkpoint.x >= cp * T
		for side in [-1, 2]:
			var x: float = (cp + side) * T + T * 0.5
			if absf(x - cam_x - SCREEN_W * 0.5) > 760.0:
				continue
			var ph := 190.0
			draw_colored_polygon(ellipse_pts(Vector2(x, gy), 22.0, 5.0), Color(0, 0, 0, 0.2))
			draw_rect(Rect2(x - 12, gy - 10, 24, 10), Color("6f6c66"))
			draw_rect(Rect2(x - 3, gy - ph, 6, ph - 8), Color("e4e0d4"))
			draw_rect(Rect2(x + 0, gy - ph, 3, ph - 8), Color("c4bfb0"))
			draw_circle(Vector2(x, gy - ph - 2), 5.0, GOLD)
			var wave := sin(t * 3.0 + x * 0.02)
			if reached:
				var fw := 62.0
				var fh := 36.0
				var fp := Vector2(x + 3, gy - ph + 4)
				var sh := fh / 14.0
				for i in 14:
					var off := sin(t * 5.0 + i * 0.35 + x * 0.01) * 3.0
					draw_rect(Rect2(fp.x + off * 0.4, fp.y + i * sh + off * 0.2, fw, sh + 0.6), RED if i % 2 == 0 else Color.WHITE)
				draw_rect(Rect2(fp.x, fp.y, fw * 0.5, sh * 8.0), NAVY)
				draw_circle(fp + Vector2(fw * 0.2, sh * 4.0), sh * 2.6, GOLD)
				draw_circle(fp + Vector2(fw * 0.24, sh * 4.0), sh * 2.2, NAVY)
			else:
				var fp2 := Vector2(x + 3, gy - ph * 0.55)
				draw_colored_polygon(PackedVector2Array([fp2, fp2 + Vector2(40 + wave * 3.0, 6.0), fp2 + Vector2(6 + wave, 28)]), Color("8a8f98"))
				draw_line(Vector2(x + 3, gy - ph), Vector2(x + 3, gy - ph * 0.55), Color("e4e0d4"), 2.0)


func draw_npcs() -> void:
	for ni in lvl_cast.size():
		var n: Dictionary = lvl_cast[ni]
		var x: float = npc_x[ni] * T + T * 0.5
		if absf(x - cam_x - SCREEN_W * 0.5) > 800.0:
			continue
		var gy := float(GROUND_Y * T)
		var cyc := fposmod(t + ni * 2.7, 7.0)
		var hop := 0.0
		if cyc < 0.5:
			hop = absf(sin(cyc / 0.5 * PI)) * 12.0
		var face := 1.0 if p_pos.x > x else -1.0
		draw_colored_polygon(ellipse_pts(Vector2(x, gy), 26.0, 6.0), Color(0, 0, 0, 0.2))
		outfit = n["look"]
		draw_mamak(Vector2(x, gy - hop), PLAYER_SCALE * 0.98, face, t * 2.0, "happy" if cyc > 3.0 and cyc < 4.2 else "idle", false, false, false)
		outfit = {}
		if absf(p_pos.x - x) < 260.0:
			txt_sp(str(n["name"]), Vector2(x - 110, gy - float(CHAR_HEIGHT_PX.get(str(n["look"].get("sprite", "")), 126.0)) - 52.0), 22, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 220.0)
		if not talked.has(ni):
			var by := gy - float(CHAR_HEIGHT_PX.get(str(n["look"].get("sprite", "")), 126.0)) - 20.0 - absf(sin(t * 4.0)) * 6.0 - absf(sin(t * 4.0)) * 6.0
			rbox(Rect2(x - 17, by - 17, 34, 34), Color.WHITE, Color("23324a"), 17, 3)
			txt("!", Vector2(x - 20, by + 10), 26, Color("c8372d"), HORIZONTAL_ALIGNMENT_CENTER, 40.0)


func rbox(r: Rect2, fill: Color, border: Color, radius: int, bw := 5) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 6)
	draw_style_box(sb, r)


func draw_talk_box() -> void:
	var n: Dictionary = lvl_cast[talk_npc]
	var line: Array = n["lines"][talk_line]
	var who: String = line[0]
	var full: String = line[1]
	var hero := who == "Arjun"
	var shown := full.left(int(talk_t * 45.0))
	var accent := Color("2e8b82") if hero else Color(str(n["badge"]))
	var role := "Runner, Mamak Owner" if hero else str(n["role"])
	var typing := talk_t * 45.0 < full.length()
	var skey: String = "arjun" if hero else str(n["look"].get("sprite", ""))
	# letterbox bars + skip hint
	draw_rect(Rect2(0, 0, SCREEN_W, 46), Color.BLACK)
	draw_rect(Rect2(0, 674, SCREEN_W, 46), Color.BLACK)
	txt("Skip", Vector2(20, 33), 24, Color.WHITE)
	rbox(Rect2(86, 11, 54, 26), Color("6a6e74"), Color("2a2c30"), 6, 2)
	txt("ESC", Vector2(86, 31), 17, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 54.0)
	# dim the world a little so the panel reads clearly
	draw_rect(Rect2(0, 46, SCREEN_W, 628), Color(0.03, 0.06, 0.1, 0.35))
	# panel at the bottom, above the lower bar
	var pnl := Rect2(100, 470, 1080, 190)
	rbox(pnl, Color(0.17, 0.31, 0.35, 0.97), Color("0f1f23"), 24, 5)
	draw_rect(Rect2(pnl.position.x + 18, pnl.position.y + 8, pnl.size.x - 36, 3), Color(1, 1, 1, 0.12))
	# avatar: a big framed FACE that pops out of the top-left of the panel
	var fr := Rect2(pnl.position.x + 18, pnl.position.y - 56, 200, 200)
	rbox(fr, accent.lightened(0.6), Color("e4efec"), 18, 5)
	var tb := absf(sin(t * 9.0)) * 3.0 if typing else sin(t * 2.0) * 1.5
	var inner := Rect2(fr.position.x + 8, fr.position.y + 8 - tb * 0.5, fr.size.x - 16, fr.size.y - 16)
	if not draw_face_portrait(skey, inner, not hero):
		outfit = {} if hero else n["look"]
		bust_only = true
		draw_mamak(Vector2(fr.position.x + 100, fr.position.y + 280), 3.4, 1.0 if hero else -1.0, 0.0, "happy", false, false, true)
		bust_only = false
		outfit = {}
	rbox(fr, Color(0, 0, 0, 0), Color("e4efec"), 18, 5)    # re-draw the frame border over the picture
	# name scroll sits on the panel's top edge, to the right of the avatar
	var nm := Rect2(pnl.position.x + 240, pnl.position.y - 20, 260, 42)
	draw_rect(Rect2(nm.position.x - 10, nm.position.y + 4, 16, nm.size.y - 6), Color("c9a24a"))
	draw_rect(Rect2(nm.end.x - 6, nm.position.y + 4, 16, nm.size.y - 6), Color("c9a24a"))
	rbox(nm, Color("f4dc92"), Color("5a3a12"), 6, 3)
	txt_sp(who, Vector2(nm.position.x, nm.position.y + 30), 26, Color("4a2e0e"), HORIZONTAL_ALIGNMENT_CENTER, nm.size.x, false)
	# designation: top right of the panel
	txt_sp(role, Vector2(pnl.end.x - 380, pnl.position.y + 40), 21, Color("a8d8cf"), HORIZONTAL_ALIGNMENT_RIGHT, 356.0, false)
	para(full, Vector2(pnl.position.x + 240, pnl.position.y + 78), 30, Color("f2f8f6"), 800.0, 38.0, shown.length(), HORIZONTAL_ALIGNMENT_LEFT, true)
	if not typing:
		var bn := absf(sin(t * 5.0)) * 3.0
		txt("Next", Vector2(pnl.end.x - 190, pnl.end.y - 22), 26, Color("f2f8f6"), HORIZONTAL_ALIGNMENT_RIGHT, 100.0)
		rbox(Rect2(pnl.end.x - 78, pnl.end.y - 48 + bn, 50, 34), Color("e4efec"), Color("0f1f23"), 8, 3)
		txt("E", Vector2(pnl.end.x - 78, pnl.end.y - 22 + bn), 24, Color("1d2a44"), HORIZONTAL_ALIGNMENT_CENTER, 50.0)
	txt("%d / %d" % [talk_line + 1, n["lines"].size()], Vector2(pnl.position.x + 28, pnl.end.y - 12), 18, Color("8fb8b0"))


# ------------------------------------------------------------ backdrop ---

func draw_cloud(p: Vector2, s: float) -> void:
	var c := Color(1, 1, 1, 0.7)
	var sh := Color(0.78, 0.86, 0.94, 0.6)
	draw_rect(Rect2(p + Vector2(-2, 12) * s, Vector2(70, 14) * s), sh)
	draw_circle(p, 26.0 * s, c)
	draw_circle(p + Vector2(30, -12) * s, 34.0 * s, c)
	draw_circle(p + Vector2(66, 0) * s, 26.0 * s, c)
	draw_rect(Rect2(p, Vector2(66, 26) * s), c)
	draw_rect(Rect2(p + Vector2(-8, 18) * s, Vector2(82, 8) * s), sh)


## Hand-drawn level backdrop (assets/bg/bg<level>.png), mirrored-tiled and scrolled in parallax; falls back to the
## old drawn scenery if the picture is missing.
func draw_backdrop() -> void:
	var tex := animal_bg(clampi(cur_level, 0, 5))
	if tex == null:
		draw_sky()
		draw_far_skyline()
		draw_landmarks()
		draw_scene_near()
		return
	var tw := 1240.0
	var off := cam_x * 0.22
	var first := floori(off / tw)
	for i in range(first, first + 3):
		var x := i * tw - off
		var flip := (i % 2 + 2) % 2 == 1
		var outer_b := xf
		if flip:
			set_xf(outer_b * Transform2D(0.0, Vector2(-1.0, 1.0), 0.0, Vector2(x + tw, 0.0)))
		else:
			set_xf(outer_b * Transform2D(0.0, Vector2.ONE, 0.0, Vector2(x, 0.0)))
		draw_texture_rect_region(tex, Rect2(0, 0, tw + 1.0, 640.0), Rect2(0, tex.get_height() * 0.06, tex.get_width(), tex.get_height() * 0.80))
		set_xf(outer_b)
	draw_rect(Rect2(0, 626, SCREEN_W, 94), Color(str(THEMES[clampi(cur_level, 0, 5)]["ground"])).darkened(0.1))


func animal_bg(i: int) -> Texture2D:
	var nm := "bg%d" % i
	if sprite_tex.has(nm):
		return sprite_tex[nm]
	var path := "res://assets/bg/%s.png" % nm
	var tex: Texture2D = load(path) if ResourceLoader.exists(path) else null
	sprite_tex[nm] = tex
	return tex


func tc(key: String) -> Color:
	return Color(str(theme[key]))


func draw_sky() -> void:
<<<<<<< HEAD
	var skyc := tone(th()["sky"])
	var top: Color = skyc[0]
	var mid: Color = skyc[1]
	var bot: Color = skyc[2]
=======
	var sky: Array = theme["sky"]
	var top := Color(str(sky[0]))
	var mid := Color(str(sky[1]))
	var bot := Color(str(sky[2]))
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
	var bands := 36
	var bh := (H * T) / float(bands) + 1.0
	for i in bands:
		var f := float(i) / float(bands - 1)
		var c := top.lerp(mid, minf(f * 1.6, 1.0)) if f < 0.625 else mid.lerp(bot, (f - 0.625) / 0.375)
		draw_rect(Rect2(0, i * (H * T) / float(bands), SCREEN_W, bh), c)
	# sun
<<<<<<< HEAD
	var sun := Vector2(930 - cam_x * 0.03, 250)
	draw_circle(sun, 90, Color(1, 1, 0.92, 0.35))
=======
	var sun := Vector2(930 - cam_x * 0.03, float(theme["sun_y"]))
	var sc := tc("sun_col")
	draw_circle(sun, 150, Color(sc.r, sc.g, sc.b, 0.2))
	draw_circle(sun, 105, Color(sc.r, sc.g, sc.b, 0.38))
	draw_circle(sun, 70, tc("sun_core"))
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
	# drifting clouds
	for i in 3:
		var cx := fposmod(hash01(i + 40) * (SCREEN_W + 400.0) - cam_x * (0.04 + hash01(i) * 0.03) + t * 6.0, SCREEN_W + 400.0) - 200.0
		var cy := 60.0 + hash01(i + 90) * 200.0
		draw_cloud(Vector2(cx, cy), 0.8 + hash01(i + 7) * 0.8)
	# birds
	for i in 0:
		var bx := fposmod(t * (30.0 + i * 8.0) + i * 300.0, SCREEN_W + 100.0) - 50.0
		var by := 120.0 + i * 45.0 + sin(t * 2.0 + i) * 8.0
		var fl := sin(t * 8.0 + i) * 4.0
		draw_polyline(PackedVector2Array([Vector2(bx - 8, by - 4 + fl), Vector2(bx, by), Vector2(bx + 8, by - 4 + fl)]), Color(0.25, 0.2, 0.3, 0.6), 2.0)


func draw_scene_near() -> void:
	match str(th()["scene"]):
		"mountain": scene_mountain()
		"jungle": scene_jungle()
		"sea": scene_sea()
		"heritage": scene_heritage()
		"melaka": scene_melaka()
		_: draw_near_buildings()


func tree_pine(x: float, gy: float, h: float, col: Color) -> void:
	draw_rect(Rect2(x - 4, gy - h * 0.25, 8, h * 0.25), Color("4a3622"))
	for k in 4:
		var w := h * (0.42 - k * 0.07)
		var y := gy - h * 0.2 - k * h * 0.2
		draw_colored_polygon(PackedVector2Array([Vector2(x - w, y), Vector2(x + w, y), Vector2(x, y - h * 0.34)]), col.darkened(0.06 * k))


func ground_band(col: Color) -> void:
	draw_rect(Rect2(0, 626, SCREEN_W, 94), col)


## Genting: misty pine ridges, a cable car line and a small theme park (ferris wheel + big top).
func scene_mountain() -> void:
	var gy := 640.0
	for layer in 3:
		var f := 0.25 + layer * 0.15
		var col := Color("a6bcc0").lerp(Color("5f7a70"), layer * 0.4)
		var sp := 170.0
		var start := floori(cam_x * f / sp)
		for i in range(start - 1, start + 9):
			var bx := i * sp - cam_x * f
			var h := 150.0 + hash01(i + layer * 31) * 150.0 + layer * 20.0
			draw_colored_polygon(PackedVector2Array([Vector2(bx - 110, gy), Vector2(bx, gy - h), Vector2(bx + 110, gy)]), col)
			tree_pine(bx + 20.0, gy, 60.0 + layer * 14.0, col.darkened(0.25))
	# mist
	for k in 3:
		draw_rect(Rect2(0, 470 + k * 50, SCREEN_W, 40), Color(1, 1, 1, 0.12))
	# theme park, parallax 0.55
	var f2 := 0.55
	var period := 1700.0
	var k0 := floori(cam_x * f2 / period)
	for k in range(k0 - 1, k0 + 2):
		var ox := k * period - cam_x * f2
		var fx := ox + 520.0
		var cc := Vector2(fx, gy - 190.0)
		draw_arc(cc, 130.0, 0, TAU, 40, Color("c9503a"), 6.0)
		draw_arc(cc, 80.0, 0, TAU, 32, Color("c9503a"), 3.0)
		for sk in 12:
			var sa := t * 0.2 + sk * TAU / 12.0
			draw_line(cc, cc + Vector2(cos(sa), sin(sa)) * 130.0, Color("d9705a"), 3.0)
			var gp := cc + Vector2(cos(sa), sin(sa)) * 130.0
			draw_rect(Rect2(gp + Vector2(-12, 0), Vector2(24, 20)), [Color("e8c23a"), Color("3a8ad0"), Color("e0505a")][sk % 3])
		draw_colored_polygon(PackedVector2Array([Vector2(fx - 70, gy), Vector2(fx, gy - 190), Vector2(fx + 70, gy)]), Color("a8493a"))
		draw_colored_polygon(PackedVector2Array([Vector2(fx + 190, gy), Vector2(fx + 190, gy - 90), Vector2(fx + 320, gy - 90), Vector2(fx + 320, gy)]), Color("e8dcc0"))
		draw_colored_polygon(PackedVector2Array([Vector2(fx + 176, gy - 90), Vector2(fx + 255, gy - 160), Vector2(fx + 334, gy - 90)]), Color("e0505a"))
		for fl in 6:
			draw_colored_polygon(PackedVector2Array([Vector2(fx + 190 + fl * 22.0, gy - 90), Vector2(fx + 212 + fl * 22.0, gy - 90), Vector2(fx + 201 + fl * 22.0, gy - 70)]), [Color("e8c23a"), Color("3a8ad0")][fl % 2])
	ground_band(Color("4f6258"))


## Sarawak: rainforest. Layered canopy, tall trunks, hanging vines and a river haze.
func scene_jungle() -> void:
	var gy := 640.0
	for layer in 3:
		var f := 0.2 + layer * 0.18
		var col := Color("5f8a62").lerp(Color("1f4a32"), layer * 0.5)
		var sp := 140.0
		var start := floori(cam_x * f / sp)
		for i in range(start - 1, start + 11):
			var bx := i * sp - cam_x * f
			var h := 150.0 + hash01(i + layer * 17) * 160.0 + layer * 30.0
			draw_rect(Rect2(bx - 8, gy - h, 16, h), col.darkened(0.35))
			for lf in 5:
				var lx := bx + (lf - 2) * 26.0
				draw_colored_polygon(ellipse_pts(Vector2(lx, gy - h + abs(lf - 2) * 10.0), 62.0, 30.0), col.lightened(0.05 * lf))
	for k in 3:
		draw_rect(Rect2(0, 480 + k * 40, SCREEN_W, 36), Color(0.85, 1.0, 0.9, 0.08))
	# vines + ferns in front, parallax 0.7
	var f3 := 0.7
	var sp3 := 210.0
	var start3 := floori(cam_x * f3 / sp3)
	for i in range(start3 - 1, start3 + 8):
		var bx := i * sp3 - cam_x * f3
		var vh := 90.0 + hash01(i + 9) * 170.0
		draw_line(Vector2(bx, 0), Vector2(bx + sin(t * 0.8 + i) * 6.0, vh), Color("2f6a3a"), 4.0)
		draw_colored_polygon(ellipse_pts(Vector2(bx + sin(t * 0.8 + i) * 6.0, vh), 7.0, 11.0), Color("3f8a4a"))
		var fx := bx + 90.0
		for fr in 6:
			var fa := -PI * 0.9 + fr * 0.3
			draw_line(Vector2(fx, gy - 4), Vector2(fx, gy - 4) + Vector2(cos(fa), sin(fa)) * 46.0, Color("3f8a4a"), 5.0)
	ground_band(Color("3a4a32"))


## Sabah: tropical sea. Horizon line, rolling waves, a sailboat, palms and a coral beach.
func scene_sea() -> void:
	var gy := 640.0
	var hy := 430.0
	for k in 14:
		var f := float(k) / 13.0
		draw_rect(Rect2(0, hy + k * 15.0, SCREEN_W, 16.0), Color("3a9ac4").lerp(Color("1a5a8a"), f))
	for row in 6:
		var yy := hy + 14.0 + row * 30.0
		var amp := 3.0 + row
		var wp := PackedVector2Array()
		var off := cam_x * (0.2 + row * 0.06) + t * (18.0 + row * 6.0)
		for xx in range(0, 1341, 20):
			wp.append(Vector2(xx, yy + sin((xx + off) * 0.02 + row) * amp))
		draw_polyline(wp, Color(1, 1, 1, 0.35 - row * 0.03), 2.0)
	for k in 3:
		var bx := fposmod(300.0 + k * 520.0 - cam_x * 0.12, 1800.0) - 260.0
		var by := hy - 6.0 + sin(t * 1.2 + k) * 3.0
		draw_colored_polygon(PackedVector2Array([Vector2(bx - 40, by), Vector2(bx + 40, by), Vector2(bx + 28, by + 14), Vector2(bx - 28, by + 14)]), Color("e8e0d0"))
		draw_line(Vector2(bx, by), Vector2(bx, by - 78), Color("6a5a48"), 3.0)
		draw_colored_polygon(PackedVector2Array([Vector2(bx + 2, by - 74), Vector2(bx + 2, by - 6), Vector2(bx + 44, by - 6)]), Color("f4f1ea") if k % 2 == 0 else Color("e0505a"))
	# islands
	for k in 4:
		var ix := fposmod(120.0 + k * 480.0 - cam_x * 0.1, 1900.0) - 300.0
		draw_colored_polygon(PackedVector2Array([Vector2(ix - 160, hy + 4), Vector2(ix - 60, hy - 54), Vector2(ix + 40, hy - 70), Vector2(ix + 150, hy + 4)]), Color("4a8a6a"))
	# beach + palms, parallax 0.6
	draw_rect(Rect2(0, 596, SCREEN_W, 44), Color("e8d4a0"))
	draw_rect(Rect2(0, 596, SCREEN_W, 5), Color("f6ecc8"))
	var f3 := 0.6
	var sp3 := 360.0
	var start3 := floori(cam_x * f3 / sp3)
	for i in range(start3 - 1, start3 + 5):
		var px := i * sp3 - cam_x * f3 + hash01(i) * 80.0
		var ph := 140.0 + hash01(i + 4) * 70.0
		var sway := sin(t * 1.4 + i) * 5.0
		draw_polyline(PackedVector2Array([Vector2(px, 616), Vector2(px + 12 + sway * 0.5, 616 - ph * 0.5), Vector2(px + 22 + sway, 616 - ph)]), Color("8a6a3a"), 8.0)
		for fr in 6:
			var fa := -PI * 0.5 + (fr - 2.5) * 0.55
			draw_colored_polygon(PackedVector2Array([Vector2(px + 22 + sway, 616 - ph), Vector2(px + 22 + sway, 616 - ph) + Vector2(cos(fa - 0.12), sin(fa - 0.12) + 0.35) * 58.0, Vector2(px + 22 + sway, 616 - ph) + Vector2(cos(fa + 0.12), sin(fa + 0.12) + 0.35) * 58.0]), Color("3f9a4a"))
	ground_band(Color("b89a68"))


func shophouse(bx: float, base: float, w: float, floors: int, wall: Color, trim: Color, shutter: Color, arch: bool) -> void:
	var fh := 80.0
	var bh := floors * fh + 20.0
	draw_rect(Rect2(bx, base - bh, w, bh), wall)
	draw_rect(Rect2(bx - 6, base - bh - 10, w + 12, 12), trim)
	if arch:
		draw_arc(Vector2(bx + w * 0.5, base - bh - 10), w * 0.28, PI, TAU, 14, trim, 10.0)
	for fl in floors:
		var fy := base - bh + 14.0 + fl * fh
		var n := 2 if w < 180.0 else 3
		for k in n:
			var wx := bx + 18.0 + k * (w - 36.0) / n
			var ww := (w - 36.0) / n - 14.0
			if fl == floors - 1:
				draw_rect(Rect2(wx, fy + 18, ww, fh - 22), shutter.darkened(0.3))
				draw_arc(Vector2(wx + ww * 0.5, fy + 18), ww * 0.5, PI, TAU, 10, trim, 5.0)
			else:
				draw_rect(Rect2(wx, fy + 10, ww, 48), shutter)
				draw_rect(Rect2(wx + 3, fy + 13, ww - 6, 42), Color("e8dfc8"))
				draw_line(Vector2(wx + ww * 0.5, fy + 13), Vector2(wx + ww * 0.5, fy + 55), shutter, 2.0)
				draw_rect(Rect2(wx - 4, fy + 56, ww + 8, 5), trim)
	draw_rect(Rect2(bx, base - 12, w, 12), trim.darkened(0.15))


## Penang: colourful-but-muted heritage shophouses, five-foot-way arches, street art and lanterns.
func scene_heritage() -> void:
	var f := 0.6
	var sp := 270.0
	var start := floori(cam_x * f / sp)
	var base := 640.0
	var pals := [["d6c4a0", "a8946a"], ["c9d4c0", "8aa090"], ["dcc0b0", "a8806a"], ["c0ccd4", "8a9aa8"], ["e0d4b0", "b0a070"]]
	for i in range(start - 1, start + 6):
		var bx := i * sp - cam_x * f
		var pal: Array = pals[((i % 5) + 5) % 5]
		var fl := 2 + int(hash01(i + 5) * 2.0)
		shophouse(bx, base, 230.0, fl, Color(str(pal[0])), Color(str(pal[1])), Color("6a8a8a") if i % 2 == 0 else Color("8a6a5a"), true)
		if fl >= 2 and hash01(i + 13) > 0.25:
			penang_mural(int(hash01(i + 31) * 5.0), Rect2(bx + 30.0, base - fl * 80.0 + 24.0, 170.0, fl * 80.0 - 60.0))
		var sway := sin(t * 2.0 + i) * 2.0
		for lx in [bx + 30.0, bx + 200.0]:
			draw_line(Vector2(lx, base - fl * 80.0 - 8.0), Vector2(lx + sway, base - fl * 80.0 + 10.0), Color("5a3a22"), 2.0)
			draw_circle(Vector2(lx + sway, base - fl * 80.0 + 20.0), 9.0, Color("c8372d"))
	ground_band(Color("7a6c5c"))


## George Town street art: simple painted takes on the famous murals (kids on a bicycle, kids on a motorbike, wire
## stick-figures, the cat, the trishaw) framed on the shophouse walls.
func penang_mural(kind: int, r: Rect2) -> void:
	var ink := Color("2a2a2e")
	var sky: Color = [Color("f0e2b8"), Color("b8d8e0"), Color("f4d0b0"), Color("d8e4c0"), Color("e8c8d0")][kind]
	draw_rect(Rect2(r.position - Vector2(5, 5), r.size + Vector2(10, 10)), Color("3a2a22"))
	draw_rect(r, sky)
	var c := r.get_center()
	var u := minf(r.size.x, r.size.y) / 100.0
	draw_rect(Rect2(r.position.x, r.end.y - 14.0 * u, r.size.x, 14.0 * u), Color("8a7a66"))
	match kind:
		0:   # children on a bicycle (Zacharevic)
			var by := r.end.y - 22.0 * u
			for wx in [c.x - 28.0 * u, c.x + 28.0 * u]:
				draw_arc(Vector2(wx, by), 16.0 * u, 0, TAU, 18, ink, 3.0)
			draw_polyline(PackedVector2Array([Vector2(c.x - 28 * u, by), Vector2(c.x - 4 * u, by - 22 * u), Vector2(c.x + 28 * u, by)]), ink, 3.0)
			draw_circle(Vector2(c.x - 6 * u, by - 46 * u), 9.0 * u, Color("e0b090"))
			draw_rect(Rect2(c.x - 14 * u, by - 38 * u, 16 * u, 22 * u), Color("2e5a8a"))
			draw_circle(Vector2(c.x + 16 * u, by - 40 * u), 7.0 * u, Color("e0b090"))
			draw_rect(Rect2(c.x + 10 * u, by - 33 * u, 12 * u, 17 * u), Color("c8372d"))
		1:   # boy on a motorbike
			var by := r.end.y - 22.0 * u
			for wx in [c.x - 26.0 * u, c.x + 26.0 * u]:
				draw_circle(Vector2(wx, by), 14.0 * u, ink)
				draw_circle(Vector2(wx, by), 7.0 * u, Color("c8c8c8"))
			draw_rect(Rect2(c.x - 22 * u, by - 22 * u, 48 * u, 12 * u), Color("c8372d"))
			draw_circle(Vector2(c.x - 2 * u, by - 46 * u), 8.0 * u, Color("e0b090"))
			draw_rect(Rect2(c.x - 9 * u, by - 38 * u, 14 * u, 18 * u), Color("e6c34a"))
		2:   # wire stick-figures
			for k in 3:
				var fx := r.position.x + (22.0 + k * 28.0) * u
				var fy := r.end.y - 16.0 * u
				draw_circle(Vector2(fx, fy - 56 * u), 6.0 * u, ink)
				draw_line(Vector2(fx, fy - 50 * u), Vector2(fx, fy - 22 * u), ink, 2.5)
				draw_line(Vector2(fx, fy - 22 * u), Vector2(fx - 8 * u, fy), ink, 2.5)
				draw_line(Vector2(fx, fy - 22 * u), Vector2(fx + 8 * u, fy), ink, 2.5)
				draw_line(Vector2(fx, fy - 42 * u), Vector2(fx + (10.0 if k % 2 == 0 else -10.0) * u, fy - 52 * u), Color("c8372d"), 2.5)
			draw_circle(Vector2(r.end.x - 18 * u, r.position.y + 22 * u), 11.0 * u, Color("f2c14a"))
		3:   # the street cat
			draw_colored_polygon(ellipse_pts(Vector2(c.x, r.end.y - 34 * u), 30.0 * u, 20.0 * u), Color("e08a3a"))
			draw_circle(Vector2(c.x + 24 * u, r.end.y - 52 * u), 13.0 * u, Color("e08a3a"))
			draw_colored_polygon(PackedVector2Array([Vector2(c.x + 14 * u, r.end.y - 60 * u), Vector2(c.x + 16 * u, r.end.y - 74 * u), Vector2(c.x + 24 * u, r.end.y - 63 * u)]), Color("e08a3a"))
			draw_colored_polygon(PackedVector2Array([Vector2(c.x + 28 * u, r.end.y - 63 * u), Vector2(c.x + 34 * u, r.end.y - 74 * u), Vector2(c.x + 36 * u, r.end.y - 58 * u)]), Color("e08a3a"))
			draw_circle(Vector2(c.x + 28 * u, r.end.y - 53 * u), 2.0 * u, ink)
			draw_arc(Vector2(c.x - 30 * u, r.end.y - 44 * u), 14.0 * u, PI * 0.5, PI * 1.8, 10, Color("e08a3a"), 5.0)
		_:   # trishaw
			var by := r.end.y - 22.0 * u
			draw_arc(Vector2(c.x - 24 * u, by), 14.0 * u, 0, TAU, 16, ink, 3.0)
			draw_arc(Vector2(c.x + 28 * u, by), 14.0 * u, 0, TAU, 16, ink, 3.0)
			draw_rect(Rect2(c.x - 40 * u, by - 34 * u, 34 * u, 20 * u), Color("c8372d"))
			draw_arc(Vector2(c.x - 24 * u, by - 34 * u), 18.0 * u, PI, TAU, 12, Color("e6c34a"), 6.0)
			draw_circle(Vector2(c.x + 22 * u, by - 42 * u), 7.0 * u, Color("e0b090"))
			draw_line(Vector2(c.x + 22 * u, by - 34 * u), Vector2(c.x + 28 * u, by), ink, 3.0)


## Melaka: red Stadthuys-style colonial buildings, a windmill, the A Famosa gate and old cannon.
func scene_melaka() -> void:
	var f := 0.6
	var sp := 330.0
	var start := floori(cam_x * f / sp)
	var base := 640.0
	for i in range(start - 1, start + 5):
		var bx := i * sp - cam_x * f
		var kind := ((i % 3) + 3) % 3
		if kind == 0:
			# red colonial hall with white trim and arched windows
			draw_rect(Rect2(bx, base - 220, 280, 220), Color("b0503a"))
			draw_rect(Rect2(bx - 8, base - 232, 296, 14), Color("e8dcc8"))
			for k in 4:
				draw_rect(Rect2(bx + 24 + k * 64.0, base - 190, 36, 66), Color("e8dcc8"))
				draw_arc(Vector2(bx + 42 + k * 64.0, base - 190), 18.0, PI, TAU, 10, Color("e8dcc8"), 6.0)
				draw_rect(Rect2(bx + 30 + k * 64.0, base - 182, 24, 54), Color("4a2a22"))
			draw_rect(Rect2(bx + 110, base - 90, 60, 90), Color("5a3a2a"))
			draw_colored_polygon(PackedVector2Array([Vector2(bx + 80, base - 232), Vector2(bx + 200, base - 232), Vector2(bx + 140, base - 290)]), Color("e8dcc8"))
		elif kind == 1:
			# Dutch windmill-style tower
			draw_colored_polygon(PackedVector2Array([Vector2(bx + 40, base), Vector2(bx + 220, base), Vector2(bx + 190, base - 250), Vector2(bx + 70, base - 250)]), Color("e0d4bc"))
			draw_colored_polygon(PackedVector2Array([Vector2(bx + 60, base - 250), Vector2(bx + 200, base - 250), Vector2(bx + 130, base - 320)]), Color("8a5a3a"))
			var hc := Vector2(bx + 130, base - 214)
			for sk in 4:
				var sa := t * 0.3 + sk * PI * 0.5
				draw_line(hc, hc + Vector2(cos(sa), sin(sa)) * 110.0, Color("6a4a2a"), 6.0)
				draw_rect(Rect2(hc + Vector2(cos(sa), sin(sa)) * 70.0 - Vector2(10, 10), Vector2(20, 20)), Color("f2ead8"))
			draw_circle(hc, 8.0, Color("3a2a1a"))
		else:
			# old fort wall with cannons
			draw_rect(Rect2(bx, base - 150, 300, 150), Color("a8825a"))
			for k in 8:
				draw_rect(Rect2(bx + 8 + k * 36.0, base - 168, 22, 20), Color("a8825a"))
			draw_arc(Vector2(bx + 150, base - 60), 40.0, PI, TAU, 14, Color("3a2a22"), 80.0)
			draw_rect(Rect2(bx + 110, base - 60, 80, 60), Color("3a2a22"))
			draw_line(Vector2(bx + 40, base - 150), Vector2(bx + 80, base - 168), Color("2a2a2e"), 9.0)
			draw_circle(Vector2(bx + 38, base - 146), 9.0, Color("3a3a42"))
	ground_band(Color("7e6254"))


## The cover art brought to life: the picture is drawn in thin vertical strips that sway, so the allies cheer and bounce,
## Arjun runs on the spot, the villains heave and menace, the river flows and the flames flicker; a hornbill, roti,
## petals, clouds and sparks move over the top. (A live in-engine "video": no video file is needed.)
func cover_animated(dst: Rect2, src: Rect2, overlay: bool) -> void:
	var n := 128
	var sw := src.size.x / float(n)
	var dw := dst.size.x / float(n)
	var k_y := src.size.y / dst.size.y
	for i in n:
		var sx := src.position.x + i * sw
		var cx := (sx / 1668.0)           # position across the full art 0..1
		var amp := 0.0
		var ph := 0.0
		# allies + orangutan (left): bouncing cheer
		amp += 7.0 * exp(-pow((cx - 0.12) / 0.11, 2.0)) * absf(sin(t * 3.2 + cx * 6.0))
		# Arjun (centre): running bounce
		amp += 9.0 * exp(-pow((cx - 0.40) / 0.08, 2.0)) * absf(sin(t * 5.5))
		# villains (right): heavy breathing and a menacing heave
		amp += 5.0 * exp(-pow((cx - 0.80) / 0.15, 2.0)) * (0.5 + 0.5 * sin(t * 2.2 + cx * 9.0))
		# flames (bottom right) flicker sideways, river ripples
		var dy := -amp
		var dx := 0.0
		dx += 2.5 * exp(-pow((cx - 0.92) / 0.07, 2.0)) * sin(t * 9.0 + cx * 40.0)
		var sy0 := src.position.y
		var col_dst := Rect2(dst.position.x + i * dw - 0.5 + dx, dst.position.y + dy, dw + 1.0, dst.size.y - dy)
		draw_texture_rect_region(title_art, col_dst, Rect2(sx, sy0, sw + 0.6, src.size.y))
	# fix the exposed edge at the top/bottom of lifted strips by overdrawing nothing: strips bob upward only (hidden by borders)
	if not overlay:
		return
	# drifting clouds of light + falling petals + sparks
	for k in 26:
		var px := fposmod(hash01(k) * 1400.0 + t * (10.0 + hash01(k + 5) * 16.0), 1360.0) - 40.0
		var py := fposmod(hash01(k + 30) * 760.0 + t * (22.0 + hash01(k + 8) * 20.0), 760.0) - 20.0
		var pc := Color(1.0, 0.45, 0.5, 0.75) if k % 2 == 0 else Color(1.0, 0.85, 0.4, 0.6)
		draw_colored_polygon(ellipse_pts(Vector2(px, py), 6.0, 3.5), pc)
	# the hornbill flies a loop across the sky
	var hb := animal_sprite("hornbill")
	if hb != null:
		var hx := fposmod(t * 55.0, 1500.0) - 110.0
		var hy := 170.0 + sin(t * 1.3) * 40.0 + hx * 0.05
		var fr := int(t * 8.0) % 4
		draw_texture_rect_region(hb, Rect2(hx, hy, 110, 110), Rect2(fr * 160, 0, 160, 160))
	# flying roti glints
	var rc := Vector2(715.0 + 18.0 * sin(t * 3.0), 352.0 + 14.0 * cos(t * 3.0))
	for g in 5:
		var ga := t * 4.0 + g * 1.256
		draw_circle(rc + Vector2(cos(ga), sin(ga)) * 38.0, 2.5, Color(1, 0.95, 0.6, 0.8))
	# fire sparks rising from the wok
	for k in 22:
		var fx := 1130.0 + hash01(k + 400) * 120.0
		var fy := 700.0 - fposmod(t * (60.0 + hash01(k + 410) * 80.0) + hash01(k + 420) * 300.0, 280.0)
		draw_circle(Vector2(fx, fy), 2.0 + hash01(k + 430) * 2.0, Color(1.0, 0.6 + 0.3 * hash01(k), 0.15, 0.85))
	# title pulse: a gentle glow on the logo
	draw_rect(Rect2(280, 10, 740, 150), Color(1, 0.95, 0.5, 0.03 + 0.03 * sin(t * 3.0)))
	# press start blinks
	draw_rect(Rect2(500, 640, 280, 70), Color(1, 1, 1, 0.07 * (0.5 + 0.5 * sin(t * 5.0))))


func draw_far_skyline() -> void:
	if str(th()["scene"]) != "city":
		return
	var f := 0.15
	var base := 650.0
	var start := floori(cam_x * f / 70.0)
<<<<<<< HEAD
	var pal := tone(th()["far"])
=======
	var pal: Array = []
	for hx in theme["skyline"]:
		pal.append(Color(str(hx)))
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
	for i in range(start, start + 21):
		var bx := i * 70.0 - cam_x * f
		var bw := 50.0 + hash01(i) * 36.0
		var bh := 140.0 + hash01(i + 77) * 200.0
		var c: Color = pal[((i % pal.size()) + pal.size()) % pal.size()]
		draw_rect(Rect2(bx, base - bh, bw, bh), c)
		draw_rect(Rect2(bx, base - bh, bw, 4), c.lightened(0.25))
		var rows := int(bh / 20.0)
		for r in rows:
			for cc in 3:
				if false:
					draw_rect(Rect2(bx + 8 + cc * (bw - 16) / 3.0, base - bh + 12 + r * 20, 6, 8), Color(1, 1, 1, 0.45))


func draw_landmarks() -> void:
	var f := 0.35
	var period := 2400.0
	var k0 := floori(cam_x * f / period)
	for k in range(k0 - 1, k0 + 2):
		var ox := k * period - cam_x * f
<<<<<<< HEAD
		for lm: Array in th()["lm"]:
			var lx: float = ox + float(lm[1])
			match str(lm[0]):
				"petronas": draw_petronas(lx, 660.0)
				"kl_tower": draw_kl_tower(lx, 660.0)
				"merdeka118": draw_merdeka(lx, 660.0)
				"samad": draw_sultan_samad(lx, 660.0)
				"masjid": draw_masjid_negara(lx, 660.0)
				"flagpole": draw_flagpole(lx, 660.0)
				"genting_hill": draw_hill(lx, 660.0, Color("8fa69c"), 420.0)
				"genting_hotel": draw_genting_hotel(lx, 660.0)
				"cable": draw_cable(lx, 660.0)
				"longhouse": draw_longhouse(lx, 660.0)
				"dun": draw_dun(lx, 660.0)
				"cat": draw_cat_statue(lx, 660.0)
				"kinabalu": draw_hill(lx, 660.0, Color("8a9ab4"), 560.0)
				"stilt": draw_longhouse(lx, 660.0)
				"komtar": draw_komtar(lx, 660.0)
				"pagoda": draw_pagoda(lx, 660.0)
				"famosa": draw_famosa(lx, 660.0)
				"stadthuys": draw_stadthuys(lx, 660.0)
				"taming": draw_taming(lx, 660.0)


## A big soft mountain (Genting range / Mount Kinabalu).
func draw_hill(x: float, gy: float, col: Color, h: float) -> void:
	var pts := PackedVector2Array([Vector2(x - 380, gy)])
	for k in 15:
		var u := float(k) / 14.0
		var peak := sin(u * PI)
		pts.append(Vector2(x - 380.0 + u * 760.0, gy - peak * h * (1.0 - 0.25 * sin(u * 17.0) * peak) - (h * 0.18 if absf(u - 0.5) < 0.1 else 0.0)))
	pts.append(Vector2(x + 380, gy))
	draw_colored_polygon(pts, col)
	draw_colored_polygon(PackedVector2Array([Vector2(x - 40, gy - h + 8), Vector2(x - 12, gy - h + 70), Vector2(x + 14, gy - h + 50), Vector2(x + 38, gy - h + 90), Vector2(x + 50, gy - h + 40)]), col.lightened(0.28))


func draw_genting_hotel(x: float, gy: float) -> void:
	var wall := Color("c4c8d0")
	draw_rect(Rect2(x - 120, gy - 130, 240, 130), wall)
	draw_rect(Rect2(x - 120, gy - 130, 240, 8), Color("a8acb6"))
	for k in 8:
		draw_rect(Rect2(x - 108 + k * 28.0, gy - 112, 16, 90), Color("aeb4be"))
	draw_rect(Rect2(x - 40, gy - 230, 80, 100), Color("b8bcc6"))
	draw_rect(Rect2(x - 40, gy - 230, 80, 6), Color("e0e4ea"))
	for rw in 5:
		draw_line(Vector2(x - 40, gy - 218 + rw * 18.0), Vector2(x + 40, gy - 218 + rw * 18.0), Color("a0a6b0"), 2.0)
	draw_line(Vector2(x, gy - 230), Vector2(x, gy - 262), Color("e0e4ea"), 3.0)


func draw_cable(x: float, gy: float) -> void:
	var y0 := gy - 380.0
	var y1 := gy - 150.0
	draw_line(Vector2(x - 420, y1), Vector2(x + 420, y0), Color("6f7a86"), 3.0)
	for gx in [-250.0, 40.0, 300.0]:
		var gp := fposmod(gx + t * 20.0 + 420.0, 840.0) - 420.0
		var gyy := lerpf(y1, y0, (gp + 420.0) / 840.0)
		draw_line(Vector2(x + gp, gyy), Vector2(x + gp, gyy + 18), Color("6f7a86"), 2.0)
		draw_rect(Rect2(x + gp - 18, gyy + 18, 36, 26), Color("d9503a"))
		draw_rect(Rect2(x + gp - 14, gyy + 22, 28, 12), Color("e8f0f4"))
	draw_rect(Rect2(x - 430, y1 - 6, 14, gy - y1 + 6), Color("8a929c"))
	draw_rect(Rect2(x + 416, y0 - 6, 14, gy - y0 + 6), Color("8a929c"))


func draw_longhouse(x: float, gy: float) -> void:
	var wood := Color("8a6a48")
	draw_rect(Rect2(x - 150, gy - 100, 300, 14), wood.darkened(0.2))
	for k in 8:
		draw_rect(Rect2(x - 144 + k * 40.0, gy - 86, 8, 86), wood.darkened(0.35))
	draw_rect(Rect2(x - 150, gy - 190, 300, 90), wood)
	draw_colored_polygon(PackedVector2Array([Vector2(x - 170, gy - 190), Vector2(x + 170, gy - 190), Vector2(x + 120, gy - 250), Vector2(x - 120, gy - 250)]), Color("6a5238"))
	for k in 6:
		draw_rect(Rect2(x - 130 + k * 44.0, gy - 170, 28, 44), Color("3a2a1a"))


func draw_dun(x: float, gy: float) -> void:
	var wall := Color("d8d0b8")
	draw_rect(Rect2(x - 120, gy - 80, 240, 80), wall)
	for k in 8:
		draw_rect(Rect2(x - 108 + k * 28.0, gy - 66, 14, 50), wall.darkened(0.12))
	draw_rect(Rect2(x - 30, gy - 150, 60, 74), wall)
	draw_colored_polygon(PackedVector2Array([Vector2(x - 120, gy - 150), Vector2(x + 120, gy - 150), Vector2(x, gy - 290)]), Color("c9a24a"))
	draw_colored_polygon(PackedVector2Array([Vector2(x - 60, gy - 150), Vector2(x + 60, gy - 150), Vector2(x, gy - 290)]), Color("dcb85a"))
	draw_line(Vector2(x, gy - 290), Vector2(x, gy - 330), Color("c9a24a"), 4.0)


func draw_cat_statue(x: float, gy: float) -> void:
	var w := Color("e8e4d6")
	draw_rect(Rect2(x - 44, gy - 46, 88, 46), Color("b8b4a4"))
	draw_colored_polygon(ellipse_pts(Vector2(x, gy - 90), 36.0, 44.0), w)
	draw_colored_polygon(ellipse_pts(Vector2(x, gy - 150), 30.0, 28.0), w)
	draw_colored_polygon(PackedVector2Array([Vector2(x - 28, gy - 162), Vector2(x - 16, gy - 190), Vector2(x - 6, gy - 168)]), w)
	draw_colored_polygon(PackedVector2Array([Vector2(x + 28, gy - 162), Vector2(x + 16, gy - 190), Vector2(x + 6, gy - 168)]), w)
	for e in [-10.0, 10.0]:
		draw_circle(Vector2(x + e, gy - 152), 4.0, Color("3a3a42"))
	draw_arc(Vector2(x + 44, gy - 70), 30.0, -PI * 0.5, PI * 0.4, 12, w, 9.0)


func draw_komtar(x: float, gy: float) -> void:
	draw_rect(Rect2(x - 60, gy - 90, 120, 90), Color("c0bcb2"))
	draw_rect(Rect2(x - 30, gy - 440, 60, 350), Color("cfcbc0"))
	draw_rect(Rect2(x + 10, gy - 440, 20, 350), Color("aaa69c"))
	for rw in 22:
		draw_line(Vector2(x - 30, gy - 100 - rw * 15.0), Vector2(x + 30, gy - 100 - rw * 15.0), Color(0.3, 0.3, 0.35, 0.22), 2.0)
	draw_circle(Vector2(x, gy - 450), 36.0, Color("cfcbc0"))
	draw_circle(Vector2(x, gy - 450), 24.0, Color("aaa69c"))
	draw_line(Vector2(x, gy - 486), Vector2(x, gy - 520), Color("e6e6ea"), 3.0)


func draw_pagoda(x: float, gy: float) -> void:
	var tiers := 7
	for k in tiers:
		var w := 90.0 - k * 9.0
		var y := gy - 40.0 - k * 52.0
		draw_rect(Rect2(x - w * 0.5, y - 40, w, 40), Color("e0d4b0"))
		draw_colored_polygon(PackedVector2Array([Vector2(x - w * 0.5 - 16, y - 40), Vector2(x + w * 0.5 + 16, y - 40), Vector2(x + w * 0.5, y - 54), Vector2(x - w * 0.5, y - 54)]), Color("b0502a"))
		draw_rect(Rect2(x - 6, y - 28, 12, 20), Color("8a3a1a"))
	draw_rect(Rect2(x - 70, gy - 40, 140, 40), Color("d8cca8"))
	draw_line(Vector2(x, gy - 40 - tiers * 52.0 - 14), Vector2(x, gy - 40 - tiers * 52.0 - 54), Color("d4a83a"), 4.0)


func draw_famosa(x: float, gy: float) -> void:
	var st := Color("b08a6a")
	draw_rect(Rect2(x - 80, gy - 150, 160, 150), st)
	draw_rect(Rect2(x - 80, gy - 150, 160, 10), st.lightened(0.15))
	draw_arc(Vector2(x, gy - 62), 34.0, PI, TAU, 14, Color("3a2a22"), 68.0)
	draw_rect(Rect2(x - 34, gy - 62, 68, 62), Color("3a2a22"))
	for k in 5:
		draw_rect(Rect2(x - 80 + k * 36.0, gy - 166, 22, 18), st)
	draw_rect(Rect2(x - 170, gy - 90, 90, 90), st.darkened(0.08))
	draw_rect(Rect2(x + 80, gy - 90, 90, 90), st.darkened(0.08))


func draw_stadthuys(x: float, gy: float) -> void:
	var red := Color("b0503a")
	draw_rect(Rect2(x - 130, gy - 120, 260, 120), red)
	draw_rect(Rect2(x - 130, gy - 120, 260, 8), Color("e8dcc8"))
	for k in 6:
		draw_rect(Rect2(x - 112 + k * 40.0, gy - 96, 20, 36), Color("e8dcc8"))
		draw_rect(Rect2(x - 112 + k * 40.0, gy - 50, 20, 40), Color("e8dcc8"))
	draw_colored_polygon(PackedVector2Array([Vector2(x - 40, gy - 120), Vector2(x + 40, gy - 120), Vector2(x, gy - 168)]), Color("e8dcc8"))
	draw_rect(Rect2(x - 8, gy - 60, 16, 60), Color("5a3a2a"))


func draw_taming(x: float, gy: float) -> void:
	draw_rect(Rect2(x - 7, gy - 380, 14, 380), Color("d0ccc0"))
	draw_rect(Rect2(x + 1, gy - 380, 6, 380), Color("aaa69a"))
	var ry := gy - 250.0 - 60.0 * (0.5 + 0.5 * sin(t * 0.6))
	draw_circle(Vector2(x, ry), 26.0, Color("c8372d"))
	draw_circle(Vector2(x, ry), 16.0, Color("f0e6d0"))
	draw_rect(Rect2(x - 34, ry - 4, 68, 8), Color("c8372d"))
	draw_line(Vector2(x, gy - 380), Vector2(x, gy - 420), Color("e6e6ea"), 3.0)


## The 95 m flagpole of Dataran Merdeka.
func draw_flagpole(x: float, gy: float) -> void:
	draw_rect(Rect2(x - 4, gy - 470, 8, 470), Color("e4e0d4"))
	draw_rect(Rect2(x + 1, gy - 470, 3, 470), Color("c4bfb0"))
	draw_rect(Rect2(x - 16, gy - 26, 32, 26), Color("b8ab95"))
	var wave := sin(t * 2.0) * 3.0
	draw_jalur(Vector2(x + 4, gy - 466 + wave * 0.3), 110.0, 62.0)
=======
		var lm: String = theme["landmarks"]
		if lm == "putrajaya":
			draw_putra_mosque(ox + 700.0, 660.0)
			draw_seri_wawasan(ox + 1500.0, 660.0)
			draw_perdana_putra(ox + 2050.0, 660.0)
		elif lm == "selangor":
			draw_blue_mosque(ox + 800.0, 660.0)
			draw_factory(ox + 1500.0, 660.0)
			draw_factory(ox + 2000.0, 660.0)
		elif lm == "ns":
			draw_minang_roof(ox + 760.0, 660.0)
			draw_hill(ox + 1450.0, 660.0, 380.0, 230.0)
			draw_minang_roof(ox + 2050.0, 660.0)
		elif lm == "malacca":
			draw_famosa(ox + 760.0, 660.0)
			draw_stadthuys(ox + 1300.0, 660.0)
			draw_taming_sari(ox + 2000.0, 660.0)
		else:
			draw_petronas(ox + 700.0, 660.0)
			draw_kl_tower(ox + 1500.0, 660.0)
			draw_merdeka(ox + 2050.0, 660.0)


func dome_pts(c: Vector2, rx: float, ry: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 17:
		var a := PI + PI * float(i) / 16.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


## Putrajaya: the pink-domed Putra Mosque with its tall minaret.
func draw_putra_mosque(x: float, gy: float) -> void:
	var wall := Color("f3dfe2")
	var pink := Color("e79ab8")
	var pink_d := Color("c97a9a")
	draw_rect(Rect2(x - 110, gy - 96, 220, 96), wall)
	draw_rect(Rect2(x - 110, gy - 96, 220, 6), pink_d)
	for i in 7:
		draw_rect(Rect2(x - 96 + i * 28, gy - 70, 14, 44), pink_d)
	draw_colored_polygon(dome_pts(Vector2(x, gy - 96), 76.0, 96.0), pink)
	for k in range(-2, 3):
		draw_line(Vector2(x + k * 30.0, gy - 96), Vector2(x + k * 8.0, gy - 186), pink_d, 2.0)
	draw_line(Vector2(x, gy - 192), Vector2(x, gy - 228), Color("f4f7fb"), 3.0)
	draw_rect(Rect2(x + 138, gy - 330, 18, 330), wall)
	draw_rect(Rect2(x + 148, gy - 330, 8, 330), Color("dcc4ca"))
	draw_rect(Rect2(x + 132, gy - 290, 30, 8), pink_d)
	draw_colored_polygon(PackedVector2Array([Vector2(x + 135, gy - 330), Vector2(x + 159, gy - 330), Vector2(x + 147, gy - 368)]), pink)


## Putrajaya: Seri Wawasan, the cable-stayed bridge with a single mast.
func draw_seri_wawasan(x: float, gy: float) -> void:
	var deck_y := gy - 110.0
	draw_rect(Rect2(x - 300, deck_y, 600, 10), Color("e8e4f0"))
	draw_rect(Rect2(x - 300, deck_y + 10, 600, 4), Color("b8b0cc"))
	for px in [-270.0, -150.0, 150.0, 270.0]:
		draw_rect(Rect2(x + px, deck_y + 14, 12, 110), Color("c9c2d8"))
	draw_colored_polygon(PackedVector2Array([Vector2(x - 10, deck_y), Vector2(x + 10, deck_y), Vector2(x + 4, gy - 440), Vector2(x - 4, gy - 440)]), Color("f4f1fa"))
	for i in 8:
		var cy := gy - 430.0 + i * 14.0
		draw_line(Vector2(x, cy), Vector2(x - 40.0 - i * 32.0, deck_y), Color("fbfaff"), 2.0)
		draw_line(Vector2(x, cy), Vector2(x + 40.0 + i * 32.0, deck_y), Color("fbfaff"), 2.0)


## Putrajaya: Perdana Putra, the green-domed office of the Prime Minister.
func draw_perdana_putra(x: float, gy: float) -> void:
	draw_rect(Rect2(x - 90, gy - 80, 180, 80), Color("e9e2cf"))
	draw_rect(Rect2(x - 90, gy - 80, 180, 5), Color("c9bfa4"))
	for i in 6:
		draw_rect(Rect2(x - 78 + i * 28, gy - 58, 12, 38), Color("b8ae92"))
	draw_colored_polygon(dome_pts(Vector2(x, gy - 80), 44.0, 58.0), Color("5fae7e"))
	draw_line(Vector2(x, gy - 138), Vector2(x, gy - 160), Color("f4f7fb"), 3.0)


## Selangor: the Sultan Salahuddin Abdul Aziz Shah (Blue) Mosque, big blue dome and four minarets.
func draw_blue_mosque(x: float, gy: float) -> void:
	var wall := Color("e8eef6")
	var blue := Color("3f6fc8")
	draw_rect(Rect2(x - 120, gy - 100, 240, 100), wall)
	draw_rect(Rect2(x - 120, gy - 100, 240, 6), blue)
	for i in 7:
		draw_rect(Rect2(x - 104 + i * 30, gy - 76, 14, 48), Color("c4d0e4"))
	draw_colored_polygon(dome_pts(Vector2(x, gy - 100), 84.0, 100.0), blue)
	for k in range(-2, 3):
		draw_line(Vector2(x + k * 32.0, gy - 100), Vector2(x + k * 9.0, gy - 196), Color("2a4f9a"), 2.0)
	draw_line(Vector2(x, gy - 200), Vector2(x, gy - 236), Color("f4f7fb"), 3.0)
	for mx in [-170.0, -140.0, 140.0, 170.0]:
		var h := 300.0 if absf(mx) > 150.0 else 250.0
		draw_rect(Rect2(x + mx - 7, gy - h, 14, h), wall)
		draw_rect(Rect2(x + mx - 10, gy - h + 40, 20, 6), blue)
		draw_colored_polygon(PackedVector2Array([Vector2(x + mx - 9, gy - h), Vector2(x + mx + 9, gy - h), Vector2(x + mx, gy - h - 30)]), blue)


## Selangor: a factory with stacks and drifting smoke.
func draw_factory(x: float, gy: float) -> void:
	draw_rect(Rect2(x - 110, gy - 90, 220, 90), Color("8f939e"))
	draw_rect(Rect2(x - 110, gy - 90, 220, 6), Color("6c707c"))
	for i in 5:
		draw_rect(Rect2(x - 96 + i * 42, gy - 62, 22, 26), Color("c8d4e0"))
	for sx in [-70.0, 20.0, 70.0]:
		draw_rect(Rect2(x + sx - 12, gy - 220, 24, 130), Color("a8abb4"))
		draw_rect(Rect2(x + sx - 12, gy - 220, 24, 10), RED)
		for k in 4:
			var ph := fposmod(t * 0.4 + k * 0.25 + sx * 0.01, 1.0)
			draw_circle(Vector2(x + sx + ph * 40.0, gy - 230.0 - ph * 90.0), 12.0 + ph * 16.0, Color(0.75, 0.75, 0.78, 0.5 * (1.0 - ph)))


func draw_hill(x: float, gy: float, w: float, h: float) -> void:
	var pts := PackedVector2Array()
	for i in 21:
		var u := float(i) / 20.0
		pts.append(Vector2(x - w * 0.5 + u * w, gy - sin(u * PI) * h))
	pts.append(Vector2(x + w * 0.5, gy))
	pts.append(Vector2(x - w * 0.5, gy))
	draw_colored_polygon(pts, Color("6f9a72"))
	draw_polyline(pts.slice(0, 21), Color("86b088"), 3.0)


## Negeri Sembilan: a Minangkabau rumah gadang, the roof curves up into two horns.
func draw_minang_roof(x: float, gy: float) -> void:
	draw_rect(Rect2(x - 90, gy - 70, 180, 70), Color("a8683a"))
	for i in 6:
		draw_rect(Rect2(x - 80 + i * 30, gy - 60, 16, 56), Color("6e4026"))
	var roof := PackedVector2Array([
		Vector2(x - 130, gy - 190), Vector2(x - 100, gy - 130), Vector2(x - 70, gy - 90), Vector2(x - 90, gy - 70),
		Vector2(x + 90, gy - 70), Vector2(x + 70, gy - 90), Vector2(x + 100, gy - 130), Vector2(x + 130, gy - 190),
		Vector2(x + 60, gy - 120), Vector2(x, gy - 112), Vector2(x - 60, gy - 120),
	])
	draw_colored_polygon(roof, Color("8a2f22"))
	draw_polyline(roof, Color("e8c060"), 3.0)


## Malacca: A Famosa, the old Portuguese gate.
func draw_famosa(x: float, gy: float) -> void:
	draw_rect(Rect2(x - 70, gy - 130, 140, 130), Color("c89070"))
	draw_rect(Rect2(x - 70, gy - 130, 140, 8), Color("a06a4a"))
	for i in 5:
		draw_rect(Rect2(x - 70 + i * 32, gy - 146, 22, 16), Color("c89070"))
	draw_colored_polygon(PackedVector2Array([Vector2(x - 28, gy), Vector2(x - 28, gy - 64)]) + dome_pts(Vector2(x, gy - 64), 28.0, 28.0), Color("3a2a22"))
	draw_rect(Rect2(x - 28, gy - 64, 56, 64), Color("3a2a22"))


## Malacca: the red Stadthuys.
func draw_stadthuys(x: float, gy: float) -> void:
	draw_rect(Rect2(x - 150, gy - 110, 300, 110), Color("c8503a"))
	draw_rect(Rect2(x - 150, gy - 118, 300, 10), Color("8a2f22"))
	for i in 7:
		draw_rect(Rect2(x - 130 + i * 40, gy - 90, 18, 40), Color("f0e0c0"))
		draw_rect(Rect2(x - 130 + i * 40, gy - 90, 18, 40), Color("6a2a18"), false, 2.0)
	draw_rect(Rect2(x - 22, gy - 56, 44, 56), Color("6a2a18"))
	draw_colored_polygon(PackedVector2Array([Vector2(x - 30, gy - 118), Vector2(x + 30, gy - 118), Vector2(x, gy - 160)]), Color("f0e0c0"))


## Malacca: Menara Taming Sari, the revolving tower with its ring-shaped cabin.
func draw_taming_sari(x: float, gy: float) -> void:
	draw_rect(Rect2(x - 8, gy - 360, 16, 360), Color("d8d4c8"))
	draw_rect(Rect2(x - 22, gy - 24, 44, 24), Color("b8b2a2"))
	var cab := gy - 210.0 - 70.0 * (0.5 + 0.5 * sin(t * 0.5))
	draw_rect(Rect2(x - 40, cab, 80, 34), Color("5f8fa8"))
	draw_rect(Rect2(x - 40, cab, 80, 34), Color("2a4a5a"), false, 3.0)
	draw_circle(Vector2(x, gy - 366), 8.0, RED)
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3


func draw_petronas(x: float, gy: float) -> void:
	var tiers := [[38, 190], [32, 280], [27, 350], [21, 405], [15, 445], [9, 475]]
	for cx in [x - 48.0, x + 48.0]:
		var prev := 0.0
		for i in tiers.size():
			var hw: float = tiers[i][0]
			var hh: float = tiers[i][1]
			draw_rect(Rect2(cx - hw, gy - hh, hw * 2, hh - prev), Color("c3d0e2"))
			draw_rect(Rect2(cx - hw, gy - hh, hw * 1.1, hh - prev), Color("e3ecf8"))
			draw_rect(Rect2(cx + hw * 0.7, gy - hh, hw * 0.3, hh - prev), Color("9fb0c8"))
			var yy := prev
			while yy < hh:
				draw_line(Vector2(cx - hw, gy - yy), Vector2(cx + hw, gy - yy), Color(0.3, 0.4, 0.55, 0.22), 2.0)
				yy += 12.0
			prev = hh
		draw_line(Vector2(cx, gy - 475), Vector2(cx, gy - 545), Color("f4f7fb"), 3.0)
		draw_circle(Vector2(cx, gy - 548), 4.0, Color(1, 0.4, 0.3, 0.6 + 0.4 * sin(t * 4.0)))
	# sky bridge
	draw_rect(Rect2(x - 22, gy - 268, 44, 16), Color("aab8cc"))
	draw_rect(Rect2(x - 22, gy - 268, 44, 4), Color("eef3fa"))


func draw_kl_tower(x: float, gy: float) -> void:
	var shaft := Color("efe8d8")
	draw_colored_polygon(PackedVector2Array([Vector2(x - 11, gy), Vector2(x + 11, gy), Vector2(x + 4, gy - 300), Vector2(x - 4, gy - 300)]), shaft)
	draw_colored_polygon(PackedVector2Array([Vector2(x + 2, gy), Vector2(x + 11, gy), Vector2(x + 4, gy - 300), Vector2(x + 1, gy - 300)]), Color("cfc5ae"))
	draw_circle(Vector2(x, gy - 312), 24, Color("b9ab95"))
	draw_circle(Vector2(x, gy - 312), 17, Color("f6ead2"))
	draw_rect(Rect2(x - 26, gy - 316, 52, 8), Color("b9ab95"))
	draw_rect(Rect2(x - 7, gy - 345, 14, 22), shaft)
	draw_line(Vector2(x, gy - 345), Vector2(x, gy - 450), Color("f4f7fb"), 3.0)
	draw_circle(Vector2(x, gy - 452), 4.0, Color(1, 0.3, 0.2, 0.5 + 0.5 * sin(t * 5.0)))


func draw_merdeka(x: float, gy: float) -> void:
	var left := PackedVector2Array([Vector2(x - 34, gy), Vector2(x, gy), Vector2(x, gy - 520), Vector2(x - 8, gy - 430)])
	var right := PackedVector2Array([Vector2(x, gy), Vector2(x + 34, gy), Vector2(x + 8, gy - 430), Vector2(x, gy - 520)])
	draw_colored_polygon(left, Color("a3b0b8"))
	draw_colored_polygon(right, Color("bcc7cd"))
	draw_line(Vector2(x, gy - 520), Vector2(x, gy - 580), Color("f4f7fb"), 3.0)
	var yy := 20.0
	while yy < 420.0:
		draw_line(Vector2(x - 30 + yy * 0.06, gy - yy), Vector2(x + 30 - yy * 0.06, gy - yy), Color(1, 1, 1, 0.3), 2.0)
		yy += 16.0


## Sultan Abdul Samad Building: long arcaded front, clock tower, copper domes.
func draw_sultan_samad(x: float, gy: float) -> void:
	var wall := Color("c9b9a0")
	var wall_d := Color("a99a82")
	var dome := Color("9d8068")
	draw_rect(Rect2(x - 150, gy - 120, 300, 120), wall)
	draw_rect(Rect2(x - 150, gy - 120, 300, 8), wall_d)
	for k in 12:
		var ax := x - 140.0 + k * 24.0
		draw_rect(Rect2(ax, gy - 84, 14, 58), wall_d)
		draw_arc(Vector2(ax + 7, gy - 84), 7.0, PI, TAU, 8, wall_d, 7.0)
		draw_rect(Rect2(ax + 3, gy - 80, 8, 54), Color("e4d8c4"))
	for dx in [-110.0, 110.0]:
		draw_rect(Rect2(x + dx - 18, gy - 150, 36, 40), wall)
		draw_colored_polygon(ellipse_pts(Vector2(x + dx, gy - 150), 20.0, 24.0), dome)
		draw_line(Vector2(x + dx, gy - 172), Vector2(x + dx, gy - 190), wall_d, 3.0)
	# clock tower
	draw_rect(Rect2(x - 22, gy - 280, 44, 160), wall)
	draw_rect(Rect2(x + 8, gy - 280, 14, 160), wall_d)
	draw_circle(Vector2(x, gy - 238), 15.0, Color("f1ead9"))
	draw_arc(Vector2(x, gy - 238), 15.0, 0, TAU, 20, wall_d, 3.0)
	draw_line(Vector2(x, gy - 238), Vector2(x, gy - 248), Color("3a3a42"), 2.0)
	draw_line(Vector2(x, gy - 238), Vector2(x + 7, gy - 234), Color("3a3a42"), 2.0)
	draw_colored_polygon(ellipse_pts(Vector2(x, gy - 284), 24.0, 30.0), dome)
	draw_line(Vector2(x, gy - 312), Vector2(x, gy - 340), wall_d, 3.0)


## Masjid Negara: folded-plate umbrella roof and a tall minaret.
func draw_masjid_negara(x: float, gy: float) -> void:
	var base := Color("c7ccd2")
	var roof := Color("93a3b4")
	var roof_l := Color("aebccb")
	draw_rect(Rect2(x - 130, gy - 70, 260, 70), base)
	for k in 8:
		var ax := x - 120.0 + k * 32.0
		draw_rect(Rect2(ax, gy - 56, 12, 50), Color("a7aeb7"))
	# folded umbrella roof
	var pts := PackedVector2Array([Vector2(x - 110, gy - 70)])
	for k in 9:
		var rx := x - 110.0 + k * 27.5
		pts.append(Vector2(rx + 13.0, gy - 130.0))
		pts.append(Vector2(rx + 27.5, gy - 70.0))
	draw_colored_polygon(pts, roof)
	for k in 8:
		var rx2 := x - 110.0 + k * 27.5
		draw_colored_polygon(PackedVector2Array([Vector2(rx2, gy - 70), Vector2(rx2 + 13.0, gy - 130), Vector2(rx2 + 13.0, gy - 70)]), roof_l)
	draw_line(Vector2(x, gy - 130), Vector2(x, gy - 170), roof, 3.0)
	# minaret
	draw_rect(Rect2(x + 150, gy - 230, 14, 230), base)
	draw_rect(Rect2(x + 158, gy - 230, 6, 230), Color("a7aeb7"))
	draw_colored_polygon(PackedVector2Array([Vector2(x + 140, gy - 230), Vector2(x + 174, gy - 230), Vector2(x + 157, gy - 262)]), roof)
	draw_line(Vector2(x + 157, gy - 262), Vector2(x + 157, gy - 290), roof, 3.0)


## Jalur Gemilang (Malaysian flag).
func draw_jalur(p: Vector2, w: float, h: float) -> void:
	var sh := h / 14.0
	for i in 14:
		draw_rect(Rect2(p.x, p.y + i * sh, w, sh + 0.5), RED if i % 2 == 0 else Color.WHITE)
	draw_rect(Rect2(p.x, p.y, w * 0.5, sh * 8.0), NAVY)
	draw_circle(p + Vector2(w * 0.2, sh * 4.0), sh * 2.6, GOLD)
	draw_circle(p + Vector2(w * 0.24, sh * 4.0), sh * 2.2, NAVY)
	draw_circle(p + Vector2(w * 0.33, sh * 4.0), sh * 1.0, GOLD)


func draw_near_buildings() -> void:
	var f := 0.6
	var sp := 280.0
	var start := floori(cam_x * f / sp)
<<<<<<< HEAD
	var pal := tone(th()["near"])
	var signs := ["KOPITIAM", "TEH TARIK", "ROTI CANAI", "NASI LEMAK", "KEDAI RUNCIT", "JALAN ALOR", "MEE REBUS", "CENDOL"]
=======
	var pal: Array = []
	for hx in theme["near"]:
		pal.append(Color(str(hx)))
	var signs: Array = theme["signs"]
	var roof := tc("roof")
	var roof_hi := tc("roof_hi")
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
	var base := 640.0
	# brick boundary wall, kerb and rope posts between the buildings
	draw_rect(Rect2(0, 572, SCREEN_W, 68), Color("a89686"))
	draw_rect(Rect2(0, 572, SCREEN_W, 6), Color("c2b3a3"))
	var wo := fposmod(-cam_x * f, 48.0)
	for row in 4:
		var yy := 580.0 + row * 15.0
		draw_line(Vector2(0, yy), Vector2(SCREEN_W, yy), Color("8a7968"), 2.0)
		var off := 0.0 if row % 2 == 0 else 24.0
		var vx := wo - 48.0 + off
		while vx < SCREEN_W:
			draw_line(Vector2(vx, yy), Vector2(vx, yy + 15.0), Color("8a7968"), 2.0)
			vx += 48.0
	for i in range(start, start + 6):
		var bx := i * sp - cam_x * f
		var bw := 210.0 + hash01(i + 3) * 40.0
		var floors := 2 + int(hash01(i + 9) * 2.0)
		var fh := 84.0
		var bh := floors * fh + 24.0
		var c: Color = pal[((i % pal.size()) + pal.size()) % pal.size()]
		draw_rect(Rect2(bx, base - bh, bw, bh), c)
		draw_rect(Rect2(bx, base - bh, bw, bh), c.darkened(0.25), false, 3.0)
		# tiled roof edge
<<<<<<< HEAD
		draw_rect(Rect2(bx - 8, base - bh - 14, bw + 16, 14), Color("9a8a7a"))
		draw_rect(Rect2(bx - 8, base - bh - 14, bw + 16, 4), Color("b0a090"))
=======
		draw_rect(Rect2(bx - 8, base - bh - 14, bw + 16, 14), roof)
		draw_rect(Rect2(bx - 8, base - bh - 14, bw + 16, 4), roof_hi)
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
		for fl in floors:
			var fy := base - bh + 14.0 + fl * fh
			if fl < floors - 1:
				# shuttered windows
				var cw := (bw - 44.0) / 3.0
				for k in 3:
					var wx := bx + 22.0 + k * cw
					var ww := cw - 16.0
					draw_rect(Rect2(wx, fy + 14, ww, 50), Color("7d7164"))
					var glass := Color("d6cbb8") if hash01(i * 31 + fl * 7 + k) > 0.45 else Color("a9b0b3")
					draw_rect(Rect2(wx + 3, fy + 17, ww - 6, 44), glass)
					for l in 5:
						draw_line(Vector2(wx + 3, fy + 22 + l * 8), Vector2(wx + ww - 3, fy + 22 + l * 8), Color("8f8374"), 2.0)
			else:
				# shopfront with striped awning
				draw_rect(Rect2(bx + 12, fy + 10, bw - 24, fh - 10), Color("8a7e70"))
				draw_rect(Rect2(bx + 20, fy + 26, bw - 40, fh - 26), Color("d3c8b6"))
				var aw := (bw - 16.0) / 8.0
				for s in 8:
					draw_rect(Rect2(bx + 8 + s * aw, fy + 2, aw, 18), Color("a39585") if s % 2 == 0 else Color("d9cfc0"))
		continue
		# hanging coffee shop signboard
		var sg: String = signs[((i % signs.size()) + signs.size()) % signs.size()]
		var sx := bx + bw * 0.5 - 66.0
		var sy := base - fh - 52.0
		draw_line(Vector2(sx + 14, sy), Vector2(sx + 14, sy - 10), WOOD_D, 3.0)
		draw_line(Vector2(sx + 118, sy), Vector2(sx + 118, sy - 10), WOOD_D, 3.0)
		draw_rect(Rect2(sx, sy, 132, 28), WOOD_D)
		draw_rect(Rect2(sx + 3, sy + 3, 126, 22), RED)
		draw_string(font, Vector2(sx + 3, sy + 21), sg, HORIZONTAL_ALIGNMENT_CENTER, 126, 17, Color("ffe9a8"))
		# lanterns
		var sway := sin(t * 2.0 + i) * 2.0
		for lx in [bx + 14.0, bx + bw - 14.0]:
			draw_line(Vector2(lx, base - bh + 2), Vector2(lx + sway, base - bh + 18), WOOD_D, 2.0)
			draw_circle(Vector2(lx + sway, base - bh + 28), 10.0, RED)
			draw_rect(Rect2(lx + sway - 4, base - bh + 17, 8, 3), GOLD)
		# some roofs fly the Jalur Gemilang
		if hash01(i + 55) > 0.55:
			draw_rect(Rect2(bx + bw * 0.5, base - bh - 66, 3, 52), Color("d8d4c8"))
			draw_jalur(Vector2(bx + bw * 0.5 + 3, base - bh - 66), 40.0, 22.0)
<<<<<<< HEAD
	# ground band behind the playfield
	draw_rect(Rect2(0, 626, SCREEN_W, 94), Color(str(th()["ground"])))
=======
	# ground band behind the playfield (water on lake levels, so pits look like the lake)
	if theme["backdrop"] == "lake":
		draw_lake()
	elif theme["backdrop"] == "river":
		draw_river()
	else:
		draw_rect(Rect2(0, 626, SCREEN_W, 94), tc("band"))


func draw_river() -> void:
	var w := tc("water")
	draw_rect(Rect2(0, 626, SCREEN_W, 94), w)
	draw_rect(Rect2(0, 626, SCREEN_W, 6), w.lightened(0.3))
	draw_rect(Rect2(0, 672, SCREEN_W, 48), w.darkened(0.2))
	for i in 22:
		var wx := fposmod(hash01(i + 500) * (SCREEN_W + 200.0) - cam_x * 0.5 + sin(t + i) * 5.0, SCREEN_W + 200.0) - 100.0
		draw_rect(Rect2(wx, 640.0 + hash01(i + 550) * 70.0, 20.0 + hash01(i) * 20.0, 3), Color(1, 1, 1, 0.2 + 0.2 * sin(t * 2.0 + i)))


## Malacca: little river boats drifting in the monorail slot.
func draw_boats() -> void:
	var f := 0.8
	for i in 4:
		var bx := fposmod(i * 420.0 - cam_x * f * 0.5 + t * 14.0, SCREEN_W + 300.0) - 150.0
		var by := 330.0 + (i % 2) * 22.0
		draw_colored_polygon(PackedVector2Array([Vector2(bx, by), Vector2(bx + 120, by), Vector2(bx + 100, by + 18), Vector2(bx + 20, by + 18)]), Color("6a3a22"))
		draw_rect(Rect2(bx + 56, by - 54, 4, 54), Color("4a2a18"))
		draw_colored_polygon(PackedVector2Array([Vector2(bx + 60, by - 54), Vector2(bx + 104, by - 8), Vector2(bx + 60, by - 8)]), Color("f0e0c0") if i % 2 == 0 else RED)


func draw_lake() -> void:
	draw_rect(Rect2(0, 626, SCREEN_W, 94), Color("5fb0d0"))
	draw_rect(Rect2(0, 626, SCREEN_W, 6), Color("a8dcea"))
	draw_rect(Rect2(0, 668, SCREEN_W, 52), Color("4a98ba"))
	for i in 26:
		var wx := fposmod(hash01(i + 300) * (SCREEN_W + 200.0) - cam_x * 0.5 + sin(t + i) * 6.0, SCREEN_W + 200.0) - 100.0
		var wy := 640.0 + hash01(i + 350) * 70.0
		var wa := 0.25 + 0.3 * (0.5 + 0.5 * sin(t * 2.5 + i * 1.7))
		draw_rect(Rect2(wx, wy, 22.0 + hash01(i) * 22.0, 3), Color(1, 1, 1, wa))
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3


func draw_monorail() -> void:
	var bd: String = theme["backdrop"]
	if bd == "lake":
		draw_bridge_backdrop()
		return
	if bd == "none":
		return
	if bd == "river":
		draw_boats()
		return
	var f := 0.8
	var ty := 300.0
	draw_rect(Rect2(0, ty, SCREEN_W, 10), Color("bdb5a6"))
	draw_rect(Rect2(0, ty + 10, SCREEN_W, 3), Color("8f8777"))
	var sp := 240.0
	var start := floori(cam_x * f / sp)
	for i in range(start, start + 7):
		var px := i * sp - cam_x * f
		draw_rect(Rect2(px, ty + 13, 14, 340), Color("a9a291"))
		draw_rect(Rect2(px - 10, ty + 13, 34, 8), Color("c9c2b2"))
	var tx := fposmod(t * 220.0, SCREEN_W + 700.0) - 600.0
	for car in 3:
		var cx := tx + car * 188.0
		draw_rect(Rect2(cx, ty - 40, 180, 40), Color("f4f1ea"))
		draw_rect(Rect2(cx, ty - 40, 180, 4), Color("d9d4c6"))
		draw_rect(Rect2(cx, ty - 14, 180, 10), RED)
		for w in 6:
			draw_rect(Rect2(cx + 10 + w * 28, ty - 32, 20, 12), Color("5f8fa8"))
	draw_colored_polygon(PackedVector2Array([Vector2(tx - 20, ty), Vector2(tx, ty - 40), Vector2(tx, ty)]), RED)


## Putrajaya: a long low bridge in the monorail slot, with lamp posts.
func draw_bridge_backdrop() -> void:
	var f := 0.8
	var ty := 300.0
	draw_rect(Rect2(0, ty, SCREEN_W, 10), Color("e3dcef"))
	draw_rect(Rect2(0, ty + 10, SCREEN_W, 3), Color("b8b0cc"))
	var sp := 240.0
	var start := floori(cam_x * f / sp)
	for i in range(start, start + 7):
		var px := i * sp - cam_x * f
		draw_rect(Rect2(px, ty + 13, 14, 340), Color("c9c2d8"))
		draw_rect(Rect2(px - 10, ty + 13, 34, 8), Color("ddd7ea"))
		draw_line(Vector2(px + 7, ty), Vector2(px + 7, ty - 34), Color("a89fc0"), 3.0)
		draw_circle(Vector2(px + 7, ty - 38), 6.0, Color("ffe9a8"))


# --------------------------------------------------------------- world ---

func tile_rect(tp: Vector2i) -> Rect2:
	var off := 0.0
	if bumps.has(tp):
		off = -sin(bumps[tp] / 0.2 * PI) * 10.0
	return Rect2(tp.x * T, tp.y * T + off, T, T)


func draw_tiles() -> void:
	var x0 := maxi(0, floori(cam_x / T) - 1)
	var x1 := mini(W - 1, floori((cam_x + SCREEN_W) / T) + 1)
	for ty in H:
		for tx in range(x0, x1 + 1):
			var tp := Vector2i(tx, ty)
			if not grid.has(tp):
				continue
			var r := tile_rect(tp)
			match grid[tp]:
				"G":
<<<<<<< HEAD
					var ter := str(th().get("terrain", "paving"))
					var gp := r.position
					if ter == "grass":
						draw_rect(r, Color("8a5a34"))
						draw_rect(Rect2(gp, Vector2(T, 15)), Color("5fae3a"))
						draw_rect(Rect2(gp, Vector2(T, 5)), Color("92d65c"))
						draw_rect(Rect2(gp + Vector2(0, 15), Vector2(T, 3)), Color("3f7a2a"))
						for k in 4:
							var gx := gp.x + 4.0 + k * 12.0 + (tx % 2) * 3.0
							draw_colored_polygon(PackedVector2Array([Vector2(gx, gp.y + 17), Vector2(gx + 6, gp.y + 17), Vector2(gx + 3, gp.y + 25)]), Color("5fae3a"))
						draw_line(gp, gp + Vector2(T, 0), Color("2a4a1a"), 3.0)
						for k in 3:
							draw_rect(Rect2(gp.x + hash01(tx * 7 + k) * 36.0 + 3.0, gp.y + 28.0 + hash01(tx * 3 + k * 5) * 14.0, 5, 4), Color("a8744a") if k % 2 == 0 else Color("6e4424"))
					elif ter == "plank":
						draw_rect(r, Color("a37a4c"))
						draw_rect(Rect2(gp, Vector2(T, 5)), Color("d0a468"))
						draw_line(gp, gp + Vector2(T, 0), Color("4a3018"), 3.0)
						draw_line(gp + Vector2(0, 16), gp + Vector2(T, 16), Color("6a4a28"), 2.0)
						draw_line(gp + Vector2(0, 32), gp + Vector2(T, 32), Color("6a4a28"), 2.0)
						draw_line(gp + Vector2(((tx * 17) % 36) + 6.0, 0), gp + Vector2(((tx * 17) % 36) + 6.0, 16), Color("6a4a28"), 2.0)
						draw_circle(gp + Vector2(8, 9), 1.6, Color("4a3018"))
						draw_circle(gp + Vector2(T - 8, 9), 1.6, Color("4a3018"))
					else:
						draw_rect(r, Color("8f8c86"))
						draw_rect(Rect2(gp, Vector2(T, 14)), Color("c9c5bb"))
						draw_rect(Rect2(gp, Vector2(T, 4)), Color("e2ded3"))
						draw_rect(Rect2(gp + Vector2(0, 14), Vector2(T, 3)), Color("6f6c66"))
						draw_line(gp + Vector2(T / 2.0, 4), gp + Vector2(T / 2.0, 14), Color("a9a59a"), 2.0)
						draw_rect(Rect2(gp + Vector2(0, 17), Vector2(T, T - 17)), Color("84817a"))
						draw_line(gp + Vector2(0, 32), gp + Vector2(T, 32), Color("76736d"), 2.0)
						draw_line(gp, gp + Vector2(T, 0), Color("4a4842"), 3.0)
						if (tx / 3) % 2 == 0:
							draw_rect(Rect2(gp + Vector2(0, 14), Vector2(T, 3)), Color("e0b53a"))
				"D":
					var ter2 := str(th().get("terrain", "paving"))
					if ter2 == "grass":
						draw_rect(r, Color("7a4c2a"))
						for k in 5:
							draw_rect(Rect2(r.position.x + hash01(tx * 9 + k + ty) * 40.0, r.position.y + hash01(tx * 5 + k * 3 + ty) * 40.0, 6, 5), Color("a8744a") if k % 2 == 0 else Color("5e3a1e"))
					elif ter2 == "plank":
						draw_rect(r, Color("4a3624"))
						draw_rect(Rect2(r.position + Vector2(14, 0), Vector2(8, T)), Color("5e4630"))
						draw_rect(Rect2(r.position + Vector2(T - 22, 0), Vector2(8, T)), Color("5e4630"))
					else:
						draw_rect(r, Color("4c4c54"))
						for k in 6:
							var sx := r.position.x + hash01(tx * 9 + k) * (T - 4.0)
							var sy := r.position.y + hash01(tx * 5 + k * 3) * (T - 4.0)
							draw_rect(Rect2(sx, sy, 3, 2), Color("5d5d66"))
						if tx % 2 == 0:
							draw_rect(Rect2(r.position + Vector2(8, 20), Vector2(T - 16, 4)), Color("d9d3c0"))
=======
					draw_rect(r, tc("dirt"))
					draw_rect(Rect2(r.position, Vector2(T, 11)), tc("grass"))
					draw_rect(Rect2(r.position, Vector2(T, 4)), tc("grass_hi"))
					if theme["blades"]:
						for k in 4:
							var gx := r.position.x + 6.0 + k * 12.0
							draw_colored_polygon(PackedVector2Array([Vector2(gx, r.position.y + 11), Vector2(gx + 4, r.position.y + 11), Vector2(gx + 2, r.position.y + 17)]), tc("grass"))
					draw_line(r.position + Vector2(T / 2.0, 22), r.position + Vector2(T / 2.0, T), tc("dirt_seam"), 2.0)
				"D":
					draw_rect(r, tc("dirt2"))
					draw_rect(r, tc("dirt_edge"), false, 2.0)
					var m := r.position + Vector2(T / 2.0, T / 2.0)
					draw_polyline(PackedVector2Array([m + Vector2(0, -14), m + Vector2(14, 0), m + Vector2(0, 14), m + Vector2(-14, 0), m + Vector2(0, -14)]), tc("dirt_line"), 2.0)
					draw_circle(m, 3.0, Color("d9a05f"))
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
				"B":
					var btex := animal_sprite("tile_brick")
					if btex != null:
						draw_texture_rect(btex, r.grow(1.0), false)
						continue
					# every breakable brick is the same wooden food crate with a bao on the front
					draw_rect(r, Color("c89a56"))
					draw_rect(r, Color("5e3d1c"), false, 3.0)
					draw_rect(Rect2(r.position + Vector2(3, 3), Vector2(T - 6, 5)), Color("e6bf7c"))
					draw_line(r.position + Vector2(0, T * 0.5), r.position + Vector2(T, T * 0.5), Color("8a6230"), 2.0)
					var bc := r.position + Vector2(T * 0.5, T * 0.55)
					draw_circle(bc, 12.0, Color("fffaf0"))
					draw_arc(bc, 12.0, 0, TAU, 18, Color("c9b99a"), 2.0)
					for bk in 5:
						var ba := -PI * 0.5 + bk * TAU / 5.0
						draw_line(bc + Vector2(0, -4), bc + Vector2(cos(ba), sin(ba)) * 8.0 + Vector2(0, -3), Color("e3d6b8"), 1.4)
					draw_circle(bc + Vector2(0, -4), 1.8, Color("e3d6b8"))
				"?":
					var glow := 0.75 + 0.25 * sin(t * 6.0 + tx)
					draw_rect(r, Color("e8b030").lerp(Color("ffd25a"), glow - 0.55))
					draw_rect(r, Color("7a4a10"), false, 3.0)
					draw_rect(Rect2(r.position + Vector2(3, 3), Vector2(T - 6, 5)), Color(1, 1, 1, 0.5))
					var qc := r.position + Vector2(T / 2.0, T / 2.0 + 1.0)
					draw_circle(qc, 17.0, Color(1, 0.97, 0.85))
					draw_arc(qc, 17.0, 0, TAU, 22, Color("7a4a10"), 2.5)
					draw_power_icon(str(power_blocks.get(tp, "food")), qc, 0.75)
				"U":
					draw_rect(r, Color("a48a6a"))
					draw_rect(r, Color("5e4a30"), false, 3.0)
					draw_rect(Rect2(r.position + Vector2(3, 3), Vector2(T - 6, 5)), Color("c9b08e"))
				"S":
					draw_rect(r, Color("d9c3a0"))
					draw_rect(r, Color("8f7650"), false, 3.0)
					draw_rect(Rect2(r.position + Vector2(3, 3), Vector2(T - 6, 6)), Color("f0e0c0"))
					draw_line(r.position + Vector2(8, T - 10), r.position + Vector2(T - 8, T - 10), Color("c0a47c"), 2.0)
				"L":
					var lp := r.position
					draw_rect(Rect2(lp + Vector2(10, 0), Vector2(5, T)), Color("6f7a86"))
					draw_rect(Rect2(lp + Vector2(T - 15, 0), Vector2(5, T)), Color("6f7a86"))
					draw_rect(Rect2(lp + Vector2(10, 0), Vector2(2, T)), Color("a9b4c0"))
					for k in 3:
						draw_rect(Rect2(lp + Vector2(10, 6 + k * 16), Vector2(T - 20, 4)), Color("8a96a3"))
				"R":
					var rp := r.position
					var roof: bool = grid.get(Vector2i(tx, ty - 1), "") != "R"
					draw_rect(r, Color("c9bdae"))
					draw_rect(r, Color("8d8174"), false, 2.0)
					if roof:
						draw_rect(Rect2(rp + Vector2(-2, 0), Vector2(T + 4, 12)), Color("8d7f70"))
						draw_rect(Rect2(rp + Vector2(-2, 0), Vector2(T + 4, 4)), Color("b2a595"))
					elif ty < GROUND_Y - 1:
						draw_rect(Rect2(rp + Vector2(8, 8), Vector2(T - 16, 30)), Color("7d7164"))
						draw_rect(Rect2(rp + Vector2(11, 11), Vector2(T - 22, 24)), Color("d6cbb8") if (tx + ty) % 2 == 0 else Color("a9b0b3"))
						draw_line(rp + Vector2(T / 2.0, 11), rp + Vector2(T / 2.0, 35), Color("7d7164"), 2.0)
					else:
						draw_rect(Rect2(rp + Vector2(6, 10), Vector2(T - 12, T - 10)), Color("8a7e70"))
						draw_rect(Rect2(rp + Vector2(10, 16), Vector2(T - 20, T - 16)), Color("d3c8b6"))
				"X":
					var xp := r.position
					var stex := animal_sprite("tile_spikes")
					if stex != null:
						if grid.get(Vector2i(tp.x - 1, tp.y), "") == "X":
							continue
						var sw2 := 2.0 * T
						var sh2 := sw2 * float(stex.get_height()) / float(stex.get_width())
						draw_texture_rect(stex, Rect2(xp.x, xp.y + T - sh2, sw2, sh2), false)
						continue
					for k in 4:
						var bx2 := xp.x + k * 12.0
						draw_colored_polygon(PackedVector2Array([Vector2(bx2, xp.y + T), Vector2(bx2 + 12, xp.y + T), Vector2(bx2 + 6, xp.y + 16)]), Color("c9ced6"))
						draw_colored_polygon(PackedVector2Array([Vector2(bx2 + 6, xp.y + T), Vector2(bx2 + 12, xp.y + T), Vector2(bx2 + 6, xp.y + 16)]), Color("8e95a1"))
					draw_rect(Rect2(xp + Vector2(0, T - 5), Vector2(T, 5)), Color("5a5f6a"))
				"J":
					var jp := r.position
					var sq := 1.0
					if bumps.has(tp):
						sq = 0.5 + 0.5 * (1.0 - bumps[tp] / 0.2)
					draw_rect(Rect2(jp + Vector2(6, T - 8), Vector2(T - 12, 8)), Color("4a4f5c"))
					for k in 3:
						var cy := jp.y + T - 8.0 - (k + 1) * 8.0 * sq
						draw_line(Vector2(jp.x + 10, cy + 8.0 * sq), Vector2(jp.x + T - 10, cy), Color("aab2bf"), 3.0)
					draw_rect(Rect2(jp + Vector2(2, T - 8.0 - 28.0 * sq), Vector2(T - 4, 8)), Color("e0503a"))
					draw_rect(Rect2(jp + Vector2(2, T - 8.0 - 28.0 * sq), Vector2(T - 4, 3)), Color("ff8a70"))
				"F":
					var vp := r.position
					var ph := vent_phase(tp.x)
					var vtex := animal_sprite("tile_vent")
					if vtex != null:
						draw_texture_rect(vtex, Rect2(vp.x - 4.0, vp.y + T - 30.0, T + 8.0, 34.0), false)
					else:
						draw_rect(Rect2(vp + Vector2(2, T - 12), Vector2(T - 4, 12)), Color("4a4f5c"))
						draw_rect(Rect2(vp + Vector2(2, T - 12), Vector2(T - 4, 4)), Color("8a909c"))
					if ph > 1.7 and ph <= 2.3:     # warning puffs
						for pk in 3:
							draw_circle(vp + Vector2(12 + pk * 12, T - 18 - (ph - 1.7) * 30.0 - pk * 3.0), 5.0 + pk, Color(1, 1, 1, 0.6))
					elif ph > 2.3 and ph < 3.3:   # eruption
						var hgt := minf(1.0, (ph - 2.3) * 5.0) * 120.0
						draw_colored_polygon(PackedVector2Array([vp + Vector2(6, T - 12), vp + Vector2(T - 6, T - 12), vp + Vector2(T - 14, T - 12 - hgt), vp + Vector2(14, T - 12 - hgt)]), Color(1.0, 0.45, 0.12, 0.85))
						draw_colored_polygon(PackedVector2Array([vp + Vector2(14, T - 12), vp + Vector2(T - 14, T - 12), vp + Vector2(T - 20, T - 12 - hgt * 0.7), vp + Vector2(20, T - 12 - hgt * 0.7)]), Color(1.0, 0.9, 0.4, 0.9))
				"M", "MU":
					var mp := r.position
					var used: bool = grid[tp] == "MU"
					var mtex := animal_sprite("tile_mailbox")
					if mtex != null:
						var mh := T * 1.25
						var mw := mh * float(mtex.get_width()) / float(mtex.get_height())
						var mdst := Rect2(mp.x + (T - mw) * 0.5, mp.y + T - mh + 2.0, mw, mh)
						draw_texture_rect(mtex, mdst, false, Color(0.55, 0.55, 0.6) if used else Color.WHITE)
						continue
					var mc := Color("8a8f98") if used else Color("d8352a")
					var mdk := mc.darkened(0.4)
					draw_rect(Rect2(mp + Vector2(2, 6), Vector2(T - 4, T - 10)), mc)
					draw_colored_polygon(ellipse_pts(mp + Vector2(T * 0.5, 8), T * 0.5 - 2.0, 8.0), mc.lightened(0.12))
					draw_rect(Rect2(mp + Vector2(2, 6), Vector2(T - 4, T - 10)), mdk, false, 2.5)
					draw_rect(Rect2(mp + Vector2(10, 18), Vector2(T - 20, 5)), Color("2a1a1a"))
					draw_rect(Rect2(mp + Vector2(2, T - 10), Vector2(T - 4, 6)), mdk)
					if not used:
						draw_rect(Rect2(mp + Vector2(T - 8, -2), Vector2(4, 16)), Color("f2b632"))
						draw_rect(Rect2(mp + Vector2(T - 8, -2), Vector2(12, 7)), Color("f2b632"))
						draw_rect(Rect2(mp + Vector2(8, 28), Vector2(T - 16, 8)), Color("f4f1ea"))
				"ST":
					var sp := r.position
					draw_rect(r, Color("b9b2a4"))
					draw_rect(r, Color("6f6a60"), false, 2.0)
					if grid.get(Vector2i(tx, ty - 1), "") != "ST":
						draw_rect(Rect2(sp, Vector2(T, 8)), Color("e2ddd0"))
						draw_rect(Rect2(sp + Vector2(0, 8), Vector2(T, 3)), Color("8f8a7e"))
					draw_line(sp + Vector2(0, T * 0.5), sp + Vector2(T, T * 0.5), Color("a39d90"), 1.5)
				"CH":
					draw_chair_tile(tp, r)
				"BN":
					draw_bin_tile(tp, r)


## One picture per obstacle: the whole 2-wide block is a single bin or chair, drawn once from its top-left tile.
func draw_obstacle_picture(item: String, key: String, tp: Vector2i, r: Rect2) -> bool:
	var tex := animal_sprite("it_" + item)
	if tex == null:
		return false
	if grid.get(Vector2i(tp.x - 1, tp.y), "") == key or grid.get(Vector2i(tp.x, tp.y - 1), "") == key:
		return true       # not the origin tile: the picture is drawn from the origin
	var h := 1
	while grid.get(Vector2i(tp.x, tp.y + h), "") == key:
		h += 1
	var w := 2
	while grid.get(Vector2i(tp.x + w, tp.y), "") == key and w < 4:
		w += 1
	var box := Rect2(r.position, Vector2(w * T, h * T))
	# the art is square with padding: fit it to the block, keep the proportions, stand it on the ground
	var side := maxf(box.size.y * 1.12, box.size.x)
	var dst := Rect2(box.position.x + (box.size.x - side) * 0.5, box.end.y - side * 0.97, side, side)
	draw_texture_rect_region(tex, dst, Rect2(0, 0, 160, 160))
	return true


func draw_chair_tile(tp: Vector2i, r: Rect2) -> void:
	if draw_obstacle_picture("table", "CH", tp, r):
		return
	var c := Color("c8483c") if (tp.x + tp.y) % 2 == 0 else Color("3f6fb0")
	var dk := c.darkened(0.45)
	var p := r.position
	draw_colored_polygon(PackedVector2Array([p + Vector2(8, 2), p + Vector2(17, 2), p + Vector2(22, 26), p + Vector2(13, 26)]), c)
	draw_rect(Rect2(p + Vector2(10, 24), Vector2(32, 6)), c.lightened(0.15))
	draw_rect(Rect2(p + Vector2(10, 24), Vector2(32, 6)), dk, false, 2.0)
	draw_line(p + Vector2(14, 30), p + Vector2(12, T), dk, 4.0)
	draw_line(p + Vector2(38, 30), p + Vector2(40, T), dk, 4.0)
	draw_line(p + Vector2(8, 2), p + Vector2(13, 26), dk, 2.0)


func draw_bin_tile(tp: Vector2i, r: Rect2) -> void:
	if draw_obstacle_picture("bin", "BN", tp, r):
		return
	var p := r.position
	var top: bool = grid.get(Vector2i(tp.x, tp.y - 1), "") != "BN"
	var bottom: bool = grid.get(Vector2i(tp.x, tp.y + 1), "") != "BN"
	var body := Color("3f7f5a")
	draw_rect(Rect2(p + Vector2(5, 0), Vector2(T - 10, T)), body)
	draw_rect(Rect2(p + Vector2(5, 0), Vector2(7, T)), body.lightened(0.18))
	draw_rect(Rect2(p + Vector2(T - 12, 0), Vector2(7, T)), body.darkened(0.2))
	draw_line(p + Vector2(5, 0), p + Vector2(5, T), body.darkened(0.5), 2.0)
	draw_line(p + Vector2(T - 5, 0), p + Vector2(T - 5, T), body.darkened(0.5), 2.0)
	if top:
		draw_rect(Rect2(p + Vector2(2, 0), Vector2(T - 4, 10)), body.darkened(0.3))
		draw_rect(Rect2(p + Vector2(2, 0), Vector2(T - 4, 3)), body.lightened(0.1))
		draw_rect(Rect2(p + Vector2(14, -3), Vector2(20, 4)), body.darkened(0.45))
	else:
		draw_line(p + Vector2(5, 20), p + Vector2(T - 5, 20), body.darkened(0.25), 2.0)
	if bottom:
		draw_circle(p + Vector2(T / 2.0, 22), 7.0, Color(1, 1, 1, 0.8))
		draw_circle(p + Vector2(T / 2.0, 22), 4.0, body)
		draw_circle(p + Vector2(11, T - 3), 4.0, Color("2a2a2e"))
		draw_circle(p + Vector2(T - 11, T - 3), 4.0, Color("2a2a2e"))


func draw_tingkat(c: Vector2) -> void:
	for i in 3:
		var y := c.y - 14.0 + i * 10.0
		draw_rect(Rect2(c.x - 11, y, 22, 9), Color("c9ccd0"))
		draw_rect(Rect2(c.x - 11, y, 22, 9), Color("5a5f66"), false, 1.5)
		draw_rect(Rect2(c.x - 11, y, 22, 3), Color("eef0f2"))
	draw_line(c + Vector2(-10, -14), c + Vector2(10, -14), Color("5a5f66"), 2.0)
	draw_arc(c + Vector2(0, -14), 7.0, PI, TAU, 10, Color("5a5f66"), 2.5)


func draw_bungkus(c: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(-15, 12), c + Vector2(15, 12), c + Vector2(10, -6), c + Vector2(0, -14), c + Vector2(-10, -6)]), Color("e8d4a8"))
	draw_polyline(PackedVector2Array([c + Vector2(-15, 12), c + Vector2(-10, -6), c + Vector2(0, -14), c + Vector2(10, -6), c + Vector2(15, 12), c + Vector2(-15, 12)]), Color("7a5a30"), 2.0)
	draw_line(c + Vector2(-12, 2), c + Vector2(12, 2), Color("c8372d"), 2.5)
	draw_line(c + Vector2(0, -12), c + Vector2(0, 12), Color("a8885a"), 1.5)


func draw_coins() -> void:
	for i in coins.size():
		var cp: Vector2 = coins[i]
		if cp.x < cam_x - 40.0 or cp.x > cam_x + SCREEN_W + 40.0:
			continue
		var y := cp.y + sin(t * 3.0 + cp.x * 0.02) * 3.0
		draw_circle(Vector2(cp.x, y), 24.0, Color(1, 0.9, 0.5, 0.25))
		draw_circle(Vector2(cp.x, y), 20.0, Color(1, 0.95, 0.82, 0.92))
		draw_arc(Vector2(cp.x, y), 20.0, 0, TAU, 24, WOOD, 2.0)
		draw_food(Vector2(cp.x, y), coin_kind[i])


## The finish line: a food stall mamak with the Jalur Gemilang flying over it.
func draw_stall() -> void:
<<<<<<< HEAD
	if not boss["done"] and state != "cutscene" and state != "win":
		return    # the stall is the prize: it appears when the boss falls
	var x := FLAG_X * T + 24.0
=======
	var x := flag_x * T + 24.0
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
	var gy := float(GROUND_Y * T)
	draw_rect(Rect2(x + 108, gy - 330, 5, 330), Color("d8d4c8"))
	draw_circle(Vector2(x + 110.5, gy - 334), 6, GOLD)
	draw_jalur(Vector2(x + 113, gy - 324), 84, 42)
	draw_rect(Rect2(x - 100, gy - 190, 190, 190), Color("f1dcb0"))
	draw_rect(Rect2(x - 100, gy - 190, 190, 190), WOOD_D, false, 4.0)
	draw_rect(Rect2(x - 100, gy - 70, 190, 70), WOOD)
	draw_rect(Rect2(x - 108, gy - 78, 206, 10), Color("a86a3a"))
	for i in 8:
		draw_rect(Rect2(x - 112 + i * 28.0, gy - 232, 28, 46), RED if i % 2 == 0 else CREAM)
		draw_circle(Vector2(x - 98 + i * 28.0, gy - 186), 14, RED if i % 2 == 0 else CREAM)
	draw_rect(Rect2(x - 112, gy - 238, 224, 8), WOOD_D)
	draw_rect(Rect2(x - 92, gy - 285, 184, 40), WOOD_D)
	draw_rect(Rect2(x - 88, gy - 281, 176, 32), RED)
	draw_string(font, Vector2(x - 88, gy - 257), "WARUNG MAMAK", HORIZONTAL_ALIGNMENT_CENTER, 176, 19, Color("ffe9a8"))
	# tea urn with steam
	draw_rect(Rect2(x + 40, gy - 136, 38, 58), Color("c9ccd2"))
	draw_rect(Rect2(x + 40, gy - 136, 10, 58), Color("eef0f4"))
	draw_rect(Rect2(x + 36, gy - 144, 46, 10), Color("9a9ea8"))
	for i in 3:
		var ph := fposmod(t * 0.8 + i * 0.33, 1.0)
		draw_circle(Vector2(x + 59 + sin(t * 2.0 + i) * 6.0, gy - 150 - ph * 50.0), 4.0 + ph * 6.0, Color(1, 1, 1, (1.0 - ph) * 0.6))
	# glasses of teh tarik on the counter
	draw_cup(Vector2(x - 66, gy - 98), 0.0, 0.55, 0.7)
	draw_cup(Vector2(x - 24, gy - 98), 0.0, 0.55, 0.7)


func draw_cup(c: Vector2, rot: float, s: float, fill: float) -> void:
	var outer := xf
	set_xf(outer * Transform2D(rot, Vector2(s, s), 0.0, c))
	var body := PackedVector2Array([Vector2(-22, -38), Vector2(22, -38), Vector2(17, 38), Vector2(-17, 38)])
	draw_colored_polygon(body, Color(1, 1, 1, 0.4))
	var fy := 38.0 - 76.0 * fill
	var fw := lerpf(17.0, 22.0, fill)
	draw_colored_polygon(PackedVector2Array([Vector2(-fw, fy), Vector2(fw, fy), Vector2(17, 38), Vector2(-17, 38)]), Color("b8702f"))
	draw_colored_polygon(ellipse_pts(Vector2(0, fy), fw, 5.0), Color("f6e3bd"))
	draw_polyline(PackedVector2Array([body[0], body[3], body[2], body[1]]), INK, 3.0)
	draw_line(Vector2(-22, -38), Vector2(22, -38), INK, 3.0)
	draw_line(Vector2(-15, -30), Vector2(-12, 28), Color(1, 1, 1, 0.55), 3.0)
	set_xf(outer)


func draw_chili(c: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(6, -12), c + Vector2(11, -7), c + Vector2(4, 6), c + Vector2(-10, 13), c + Vector2(-6, 4), c + Vector2(1, -6)]), Color("d9261c"))
	draw_line(c + Vector2(3, -8), c + Vector2(-5, 7), Color("ff8a7a"), 2.0)
	draw_rect(Rect2(c + Vector2(4, -17), Vector2(5, 7)), Color("3f9a3a"))


func draw_envelope(c: Vector2, s: float) -> void:
	draw_rect(Rect2(c - Vector2(12, 8) * s, Vector2(24, 16) * s), Color("2f9a5a"))
	draw_rect(Rect2(c - Vector2(12, 8) * s, Vector2(24, 16) * s), Color("17613a"), false, 2.0)
	draw_polyline(PackedVector2Array([c + Vector2(-12, -8) * s, c + Vector2(0, 1) * s, c + Vector2(12, -8) * s]), Color("17613a"), 2.0)
	draw_circle(c + Vector2(0, 3) * s, 3.2 * s, GOLD)


func draw_power_icon(kind: String, c: Vector2, k: float) -> void:
	var outer := xf
	set_xf(outer * Transform2D(0.0, Vector2(k, k), 0.0, c * (1.0 - k)))
	if kind in ["roti", "wall", "haste", "ghost", "dash"] and draw_item_icon(kind, c, 44.0):
		set_xf(outer)
		return
	match kind:
		"shield":
			draw_cup(c, 0.0, 0.34, 0.7)
		"speed":
			draw_chili(c)
		"magnet":
			draw_envelope(c, 0.8)
		"roti":
			draw_roti(c, 15.0, t * 2.0)
		"wall":
			draw_arc(c, 13.0, 0, TAU, 16, Color("3a8ad0"), 4.0)
			draw_rect(Rect2(c + Vector2(-8, -11), Vector2(16, 22)), Color(0.55, 0.85, 1.0, 0.7))
			draw_rect(Rect2(c + Vector2(-8, -11), Vector2(16, 22)), Color("3a8ad0"), false, 2.0)
			draw_line(c + Vector2(-4, -6), c + Vector2(2, -9), Color.WHITE, 2.0)
		"haste":
			draw_colored_polygon(PackedVector2Array([c + Vector2(3, -15), c + Vector2(-8, 2), c + Vector2(-1, 2), c + Vector2(-4, 15), c + Vector2(9, -3), c + Vector2(2, -3)]), Color("ffb02a"))
			draw_polyline(PackedVector2Array([c + Vector2(3, -15), c + Vector2(-8, 2), c + Vector2(-1, 2), c + Vector2(-4, 15), c + Vector2(9, -3), c + Vector2(2, -3), c + Vector2(3, -15)]), INK, 1.5)
		"ghost":
			draw_circle(c + Vector2(0, -3), 10.0, Color("f4f6ff"))
			draw_rect(Rect2(c + Vector2(-10, -3), Vector2(20, 13)), Color("f4f6ff"))
			for gk in 3:
				draw_circle(c + Vector2(-6.0 + gk * 6.0, 10), 3.2, Color("f4f6ff"))
			draw_circle(c + Vector2(-4, -4), 2.0, INK)
			draw_circle(c + Vector2(4, -4), 2.0, INK)
		"dash":
			draw_cup(c + Vector2(4, 0), 0.0, 0.3, 0.8)
			for dk in 3:
				draw_line(c + Vector2(-16, -8.0 + dk * 8.0), c + Vector2(-6.0 - dk * 2.0, -8.0 + dk * 8.0), Color("ffb347"), 2.5)
		"star":
			draw_colored_polygon(star_pts(c, 15.0), Color("ffd23a"))
			draw_polyline(star_pts(c, 15.0), Color("a8741a"), 1.5)
		_:
			# no power-up inside: the block holds a food item, shown as the level's own food
			draw_food(c, str((th()["foods"] as Array)[1]))
	set_xf(outer)


func draw_powerups() -> void:
	for pu in powerups:
		var p: Vector2 = pu["p"]
		var c := p + Vector2(18, 18 + sin(t * 4.0 + p.x) * 3.0)
		draw_circle(c, 25, Color(1, 0.9, 0.5, 0.3))
		draw_circle(c, 21, CREAM)
		draw_arc(c, 21, 0, TAU, 28, WOOD, 3.0)
		draw_power_icon(str(pu["type"]), c, 1.0)


## End-of-level boss: King Durian, a giant spiky durian king.
const BOSS_SPRITE := {"monkey": "boss_monkey", "strawberry": "boss_strawberry", "crocodile": "boss_crocodile", "rafflesia": "boss_rafflesia", "wok": "boss_wok", "durian": "boss_durian", "cendol": "boss_durian"}


## Animated 2D boss: breathing, a lean into charges, shaking before an attack, flashing and swaying when hit.
func draw_boss_sprite() -> bool:
	var tex := animal_sprite(str(BOSS_SPRITE.get(str(boss["kind"]), "")))
	if tex == null:
		return false
	var o: Vector2 = boss["p"]
	var d: int = boss["dir"]
	var feet := Vector2(o.x + BOSS_SIZE.x * 0.5, o.y + BOSS_SIZE.y)
	var br := sin(t * 2.6)
	var sx := 1.0 - br * 0.012
	var sy := 1.0 + br * 0.02
	var lean := 0.0
	var shake := Vector2.ZERO
	if boss["wind"] > 0.0:
		shake = Vector2(randf_range(-4.0, 4.0), 0.0)
		sy = 0.93; sx = 1.06
	elif boss["charging"]:
		lean = 0.16 * d
		sx = 1.08; sy = 0.95
	if boss["stun"] > 0.0:
		lean = sin(t * 14.0) * 0.1
	if boss["dying"] > 0.0:
		shake = Vector2(randf_range(-6.0, 6.0), randf_range(-3.0, 3.0))
		lean = sin(t * 20.0) * 0.12
	if not boss["on_floor"]:
		sy *= 1.05
		sx *= 0.96
	var flash: bool = (boss["stun"] > 0.0 and int(t * 16.0) % 2 == 0) or float(boss["hurt_cd"]) > 0.3
	var tint := Color(2.2, 2.2, 2.2, 1.0) if flash else Color.WHITE
	var size := BOSS_SIZE.x * 1.25
	var outer := xf
	draw_colored_polygon(ellipse_pts(feet + Vector2(0, 2), BOSS_SIZE.x * 0.42, 8.0), Color(0, 0, 0, 0.25))
	# art faces right by default; flip when the boss faces left
	var flip := -1.0 if d < 0 else 1.0
	set_xf(outer * Transform2D(lean, Vector2(sx * flip, sy), 0.0, feet + shake))
	draw_texture_rect_region(tex, Rect2(-size * 0.5, -size * 1.0 + size * 0.03, size, size), Rect2(0, 0, tex.get_width(), tex.get_width()), tint)
	set_xf(outer)
	return true


func draw_boss() -> void:
	if boss["done"]:
		return
	var outer := xf
	var k := BOSS_SIZE.x / 96.0
	var bo: Vector2 = boss["p"]
	if draw_boss_sprite():
		draw_boss_shots()
		return
	set_xf(outer * Transform2D(0.0, Vector2(k, k), 0.0, bo * (1.0 - k)))
	match str(boss["kind"]):
		"cendol": draw_boss_cendol()
		"monkey": draw_boss_monkey()
		"strawberry": draw_boss_strawberry()
		"crocodile": draw_boss_croc()
		"rafflesia": draw_boss_rafflesia()
		"wok": draw_boss_wok()
		_: draw_boss_art()
	set_xf(outer)
	draw_boss_shots()


func draw_boss_art() -> void:
	var o: Vector2 = boss["p"]
	if boss["dying"] > 0.0:
		o += Vector2(randf_range(-4, 4), randf_range(-3, 3))
	if boss["tele"] > 0.0:
		o.x += randf_range(-3.0, 3.0)
		txt("!", o + Vector2(40, -26), 40, Color("ff3f5a"))
	var d: int = boss["dir"]
	var stunned: bool = boss["stun"] > 0.0
	var flash := stunned and int(t * 16.0) % 2 == 0
<<<<<<< HEAD
	var tint: Array = th()["tint"]
	var body := Color("f6f6d0") if flash else Color(str(tint[0]))
	var spike := Color("e8e8b0") if flash else Color(str(tint[1]))
=======
	var body := Color("f6f6d0") if flash else boss_body
	var spike := Color("e8e8b0") if flash else boss_spike
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
	var c := o + Vector2(48, 54)
	if boss_style != "durian":
		match boss_style:
			"warden":
				draw_boss_warden(o, d, stunned, body, spike)
			"golem":
				draw_boss_golem(o, d, stunned, body, spike)
			"buffalo":
				draw_boss_buffalo(o, d, stunned, body, spike)
			"cannon":
				draw_boss_cannon(o, d, stunned, body, spike)
		draw_boss_shots()
		return
	# feet
	draw_rect(Rect2(o + Vector2(14, 86), Vector2(28, 10)), WOOD_D)
	draw_rect(Rect2(o + Vector2(54, 86), Vector2(28, 10)), WOOD_D)
	# spikes
	for i in 16:
		var a := float(i) * TAU / 16.0 + sin(t * 2.0) * 0.04
		draw_colored_polygon(PackedVector2Array([c + Vector2(cos(a - 0.14), sin(a - 0.14)) * 40.0, c + Vector2(cos(a), sin(a)) * 58.0, c + Vector2(cos(a + 0.14), sin(a + 0.14)) * 40.0]), spike)
	draw_circle(c, 44.0, body)
	draw_circle(c + Vector2(-12, -14), 18.0, body.lightened(0.25))
	draw_arc(c, 44.0, 0, TAU, 32, spike, 3.0)
	# gold crown
	var cr := o + Vector2(48, 6)
	draw_colored_polygon(PackedVector2Array([cr + Vector2(-22, 8), cr + Vector2(-22, -14), cr + Vector2(-11, -2), cr + Vector2(0, -20), cr + Vector2(11, -2), cr + Vector2(22, -14), cr + Vector2(22, 8)]), GOLD)
	draw_polyline(PackedVector2Array([cr + Vector2(-22, 8), cr + Vector2(-22, -14), cr + Vector2(-11, -2), cr + Vector2(0, -20), cr + Vector2(11, -2), cr + Vector2(22, -14), cr + Vector2(22, 8), cr + Vector2(-22, 8)]), Color("a8741a"), 2.5)
	draw_circle(cr + Vector2(0, -2), 4.0, RED)
	# face
	if boss["active"]:
		for s in [-1.0, 1.0]:
			var side: float = s
			var ec := c + Vector2(side * 16.0, -6)
			draw_circle(ec, 10.0, Color.WHITE)
			draw_circle(ec + Vector2(d * 4.0, 1), 5.0, INK)
			draw_line(ec + Vector2(side * 13.0, -15), ec + Vector2(-side * 9.0, -6), INK, 4.0)
	else:
		for s in [-1.0, 1.0]:
			var side2: float = s
			draw_line(c + Vector2(side2 * 16.0 - 8, -6), c + Vector2(side2 * 16.0 + 8, -6), INK, 3.0)
	# toothy mouth
	if stunned:
		draw_colored_polygon(ellipse_pts(c + Vector2(0, 22), 10.0, 8.0), Color("5a1f1a"))
		for i in 3:
			draw_colored_polygon(star_pts(c + Vector2(cos(t * 5.0 + i * 2.1) * 30.0, -52.0 + sin(t * 5.0 + i * 2.1) * 4.0), 6.0), GOLD)
	else:
		draw_colored_polygon(PackedVector2Array([c + Vector2(-22, 14), c + Vector2(22, 14), c + Vector2(16, 32), c + Vector2(-16, 32)]), Color("5a1f1a"))
		for i in 5:
			draw_colored_polygon(PackedVector2Array([c + Vector2(-18.0 + i * 9.0, 14), c + Vector2(-10.0 + i * 9.0, 14), c + Vector2(-14.0 + i * 9.0, 22)]), Color.WHITE)
<<<<<<< HEAD


func boss_face(c: Vector2, d: int, stunned: bool, spread := 16.0) -> void:
	if boss["active"] and not stunned:
		for s2 in [-1.0, 1.0]:
			var side: float = s2
			var ec := c + Vector2(side * spread, -6)
			draw_circle(ec, 10.0, Color.WHITE)
			draw_circle(ec + Vector2(d * 4.0, 1), 5.0, INK)
			draw_line(ec + Vector2(side * 13.0, -15), ec + Vector2(-side * 9.0, -6), INK, 4.0)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-18, 14), c + Vector2(18, 14), c + Vector2(13, 28), c + Vector2(-13, 28)]), Color("5a1f1a"))
		for i in 4:
			draw_colored_polygon(PackedVector2Array([c + Vector2(-14.0 + i * 9.0, 14), c + Vector2(-7.0 + i * 9.0, 14), c + Vector2(-10.0 + i * 9.0, 21)]), Color.WHITE)
	else:
		for s3 in [-1.0, 1.0]:
			var side2: float = s3
			draw_line(c + Vector2(side2 * spread - 8, -6), c + Vector2(side2 * spread + 8, -6), INK, 3.0)
		draw_colored_polygon(ellipse_pts(c + Vector2(0, 20), 9.0, 7.0), Color("5a1f1a"))
	if stunned:
		for i in 3:
			draw_colored_polygon(star_pts(c + Vector2(cos(t * 5.0 + i * 2.1) * 30.0, -60.0 + sin(t * 5.0 + i * 2.1) * 4.0), 6.0), GOLD)


func boss_pose() -> Dictionary:
	var o: Vector2 = boss["p"]
	if boss["dying"] > 0.0:
		o += Vector2(randf_range(-4, 4), randf_range(-3, 3))
	if boss["wind"] > 0.0:
		o += Vector2(randf_range(-2, 2), 0)
	var stunned: bool = boss["stun"] > 0.0
	var flash: bool = (stunned and int(t * 16.0) % 2 == 0) or (boss["wind"] > 0.0 and int(t * 20.0) % 2 == 0)
	return {"o": o, "d": int(boss["dir"]), "stun": stunned, "flash": flash}


func draw_boss_monkey() -> void:
	var bp := boss_pose()
	var o: Vector2 = bp["o"]
	var d: int = bp["d"]
	var k := 3.3
	var outer := xf
	set_xf(outer * Transform2D(0.0, Vector2(k, k), 0.0, o + Vector2(48, 58) - Vector2(20, 18) * k))
	draw_animal({"p": Vector2.ZERO, "animal": "monkey", "dir": d, "alive": true, "squash": 0.0})
	# general's cap and medals
	var hx := 10.0 * d
	draw_rect(Rect2(hx - 8, -24, 18, 6), Color("1c2f7a"))
	draw_rect(Rect2(hx - 5, -30, 12, 8), Color("1c2f7a"))
	draw_circle(Vector2(hx + 1, -26), 2.0, GOLD)
	draw_circle(Vector2(-4, 6), 2.2, GOLD)
	draw_circle(Vector2(2, 8), 2.2, Color("c8372d"))
	set_xf(outer)
	if bp["flash"]:
		draw_circle(o + Vector2(48, 58), 56.0, Color(1, 1, 1, 0.5))
	if bp["stun"]:
		for i in 3:
			draw_colored_polygon(star_pts(o + Vector2(48, 58) + Vector2(cos(t * 5.0 + i * 2.1) * 30.0, -66.0 + sin(t * 5.0 + i * 2.1) * 4.0), 6.0), GOLD)


func draw_boss_strawberry() -> void:
	var bp := boss_pose()
	var o: Vector2 = bp["o"]
	var c := o + Vector2(48, 54)
	var flash: bool = bp["flash"]
	var body := Color("fff0f0") if flash else Color("e0303c")
	draw_rect(Rect2(o + Vector2(14, 86), Vector2(28, 10)), WOOD_D)
	draw_rect(Rect2(o + Vector2(54, 86), Vector2(28, 10)), WOOD_D)
	var berry := PackedVector2Array([c + Vector2(-44, -18), c + Vector2(-30, -38), c + Vector2(0, -42), c + Vector2(30, -38), c + Vector2(44, -18), c + Vector2(36, 12), c + Vector2(18, 34), c + Vector2(0, 42), c + Vector2(-18, 34), c + Vector2(-36, 12)])
	draw_colored_polygon(berry, body)
	draw_polyline(berry + PackedVector2Array([berry[0]]), Color("8a1a24"), 3.0)
	draw_colored_polygon(ellipse_pts(c + Vector2(-16, -22), 14.0, 9.0), body.lightened(0.28))
	for k in 14:
		var sp := c + Vector2(-32.0 + (k % 5) * 16.0 + (k / 5) * 6.0, -24.0 + (k / 5) * 22.0)
		draw_colored_polygon(ellipse_pts(sp, 2.4, 3.4), Color("ffe58a"))
	for k in 6:
		var lx := -26.0 + k * 10.4
		draw_colored_polygon(PackedVector2Array([c + Vector2(lx - 7, -38), c + Vector2(lx + 7, -38), c + Vector2(lx, -58 - (k % 2) * 8.0)]), Color("3f9a3a"))
	boss_face(c + Vector2(0, 4), bp["d"], bp["stun"], 16.0)


func draw_boss_croc() -> void:
	var bp := boss_pose()
	var o: Vector2 = bp["o"]
	var d: int = bp["d"]
	var stunned: bool = bp["stun"]
	var flash: bool = bp["flash"]
	var g := Color("e8f0d8") if flash else Color("4a8a3a")
	var gl := Color("f6fbe8") if flash else Color("b8d88a")
	var gd := Color("2f5a28")
	var c := o + Vector2(48, 54)
	var outer := xf
	set_xf(outer * Transform2D(0.0, Vector2(float(d), 1.0), 0.0, c))
	var tw := sin(t * 3.0) * 4.0
	draw_colored_polygon(PackedVector2Array([Vector2(-26, 14), Vector2(-58, 30 + tw), Vector2(-58, 40 + tw), Vector2(-24, 38)]), g)
	draw_rect(Rect2(-24, 36, 18, 14), gd)
	draw_rect(Rect2(6, 36, 18, 14), gd)
	draw_colored_polygon(ellipse_pts(Vector2(0, 8), 36.0, 36.0), g)
	draw_colored_polygon(ellipse_pts(Vector2(8, 16), 24.0, 26.0), gl)
	for k in 5:
		draw_colored_polygon(PackedVector2Array([Vector2(-26.0 + k * 9.0, -24 + abs(k - 2) * 4.0), Vector2(-20.0 + k * 9.0, -34 + abs(k - 2) * 4.0), Vector2(-14.0 + k * 9.0, -24 + abs(k - 2) * 4.0)]), gd)
	var jaw := 0.0 if stunned else 9.0 + sin(t * 4.0) * 4.0
	draw_colored_polygon(PackedVector2Array([Vector2(8, -22), Vector2(54, -14), Vector2(54, -2), Vector2(8, 0)]), g)
	draw_colored_polygon(PackedVector2Array([Vector2(8, 2 + jaw), Vector2(52, 2 + jaw), Vector2(48, 14 + jaw), Vector2(8, 14 + jaw)]), g.darkened(0.08))
	if jaw > 0.0:
		draw_colored_polygon(PackedVector2Array([Vector2(10, 0), Vector2(52, -1), Vector2(52, 3 + jaw), Vector2(10, 3 + jaw)]), Color("7a1f2a"))
		for k in 5:
			draw_colored_polygon(PackedVector2Array([Vector2(14.0 + k * 8.0, 0), Vector2(19.0 + k * 8.0, 0), Vector2(16.5 + k * 8.0, 7)]), Color.WHITE)
			draw_colored_polygon(PackedVector2Array([Vector2(16.0 + k * 8.0, 2 + jaw), Vector2(21.0 + k * 8.0, 2 + jaw), Vector2(18.5 + k * 8.0, -5 + jaw)]), Color.WHITE)
	draw_circle(Vector2(50, -12), 2.2, gd)
	draw_circle(Vector2(18, -26), 9.0, g)
	if stunned:
		draw_line(Vector2(13, -30), Vector2(23, -22), INK, 3.0)
		draw_line(Vector2(13, -22), Vector2(23, -30), INK, 3.0)
	else:
		draw_circle(Vector2(18, -26), 7.0, Color("f2d83a"))
		draw_rect(Rect2(16, -33, 4, 14), INK)
		draw_line(Vector2(9, -36), Vector2(27, -30), INK, 4.0)
	set_xf(outer)
	if stunned:
		for i in 3:
			draw_colored_polygon(star_pts(c + Vector2(cos(t * 5.0 + i * 2.1) * 30.0, -62.0 + sin(t * 5.0 + i * 2.1) * 4.0), 6.0), GOLD)


func draw_boss_rafflesia() -> void:
	var bp := boss_pose()
	var o: Vector2 = bp["o"]
	var flash: bool = bp["flash"]
	var c := o + Vector2(48, 50)
	var pet := Color("ffe0e0") if flash else Color("c8372d")
	draw_rect(Rect2(o + Vector2(14, 86), Vector2(28, 10)), Color("4a6a2a"))
	draw_rect(Rect2(o + Vector2(54, 86), Vector2(28, 10)), Color("4a6a2a"))
	for k in 5:
		var a := -PI * 0.5 + k * TAU / 5.0 + sin(t * 1.6) * 0.04
		var pc := c + Vector2(cos(a), sin(a)) * 30.0
		draw_colored_polygon(ellipse_pts(pc, 24.0, 24.0), pet)
		draw_arc(pc, 24.0, 0, TAU, 20, Color("7a1a1a"), 2.5)
		for sp in 5:
			draw_circle(pc + Vector2(cos(sp * 1.3 + k) * 11.0, sin(sp * 2.1 + k) * 11.0), 3.2, Color("fbe8c8"))
	draw_circle(c, 26.0, Color("7a1a1a"))
	draw_arc(c, 26.0, 0, TAU, 24, Color("e0a090"), 3.0)
	for k in 10:
		var ta := k * TAU / 10.0
		draw_colored_polygon(PackedVector2Array([c + Vector2(cos(ta - 0.15), sin(ta - 0.15)) * 26.0, c + Vector2(cos(ta), sin(ta)) * 33.0, c + Vector2(cos(ta + 0.15), sin(ta + 0.15)) * 26.0]), Color("f2d0b0"))
	boss_face(c + Vector2(0, 4), bp["d"], bp["stun"], 11.0)


func draw_boss_wok() -> void:
	var bp := boss_pose()
	var o: Vector2 = bp["o"]
	var d: int = bp["d"]
	var flash: bool = bp["flash"]
	var c := o + Vector2(48, 58)
	var iron := Color("c8c8d0") if flash else Color("2e2e36")
	for k in 6:
		var fx := o.x + 20.0 + k * 11.0
		var fh := 12.0 + absf(sin(t * 9.0 + k * 1.7)) * 12.0
		draw_colored_polygon(PackedVector2Array([Vector2(fx - 6, o.y + 96), Vector2(fx + 6, o.y + 96), Vector2(fx, o.y + 96 - fh)]), Color("f08a1c") if k % 2 == 0 else Color("ffd23a"))
	var bowl := PackedVector2Array()
	for k in 17:
		var a := PI * float(k) / 16.0
		bowl.append(c + Vector2(-cos(a) * 46.0, -8.0 + sin(a) * 36.0))
	draw_colored_polygon(bowl, iron)
	draw_polyline(bowl, Color("12121a"), 3.0)
	draw_rect(Rect2(c + Vector2(-d * 46.0 - (30.0 if d > 0 else 0.0) * 0.0, -14), Vector2(0, 0)), iron)
	draw_line(c + Vector2(d * 44.0, -6), c + Vector2(d * 74.0, -22), Color("5a3a22"), 7.0)
	draw_colored_polygon(ellipse_pts(c + Vector2(0, -10), 46.0, 12.0), Color("7a4a22"))
	for k in 8:
		draw_arc(c + Vector2(-34.0 + k * 9.5, -12 + sin(t * 3.0 + k) * 2.0), 6.0, 0.2, PI - 0.2, 8, Color("e8c060"), 3.0)
	draw_circle(c + Vector2(-14, -16), 4.0, Color("d9261c"))
	draw_circle(c + Vector2(18, -15), 4.5, Color("fffaf0"))
	draw_circle(c + Vector2(4, -18), 3.0, Color("4fbf5a"))
	for k in 3:
		draw_circle(c + Vector2(-18.0 + k * 18.0, -62.0 + (k % 2) * -4.0), 13.0, Color.WHITE)
	draw_rect(Rect2(c + Vector2(-28, -60), Vector2(56, 20)), Color.WHITE)
	draw_rect(Rect2(c + Vector2(-28, -42), Vector2(56, 6)), Color("e0e0e8"))
	boss_face(c + Vector2(0, 14), d, bp["stun"], 14.0)


func draw_boss_cendol() -> void:
	var o: Vector2 = boss["p"]
	if boss["dying"] > 0.0:
		o += Vector2(randf_range(-4, 4), randf_range(-3, 3))
	if boss["wind"] > 0.0:
		o += Vector2(randf_range(-2, 2), 0)
	var d: int = boss["dir"]
	var stunned: bool = boss["stun"] > 0.0
	var flash: bool = (stunned and int(t * 16.0) % 2 == 0) or (boss["wind"] > 0.0 and int(t * 20.0) % 2 == 0)
	var tint: Array = th()["tint"]
	var bowl := Color("fff4e6") if flash else Color(str(tint[0]))
	var rim := Color("b9a88c")
	var c := o + Vector2(48, 60)
	var lean := 0.0
	if boss["charging"]:
		lean = d * 8.0
	# bowl (a squat trapezoid) with a red band
	draw_colored_polygon(PackedVector2Array([o + Vector2(4 + lean, 44), o + Vector2(92 + lean, 44), o + Vector2(76, 92), o + Vector2(20, 92)]), bowl)
	draw_colored_polygon(PackedVector2Array([o + Vector2(10 + lean * 0.8, 62), o + Vector2(86 + lean * 0.8, 62), o + Vector2(82, 72), o + Vector2(14, 72)]), Color(str(tint[1])))
	draw_polyline(PackedVector2Array([o + Vector2(4 + lean, 44), o + Vector2(20, 92), o + Vector2(76, 92), o + Vector2(92 + lean, 44)]), rim, 3.0)
	draw_rect(Rect2(o + Vector2(24, 92), Vector2(48, 6)), WOOD_D)
	# shaved ice, jelly and gula melaka on top
	draw_colored_polygon(ellipse_pts(o + Vector2(48 + lean, 44), 44.0, 12.0), Color("fffaf0"))
	for i in 9:
		var jx := 14.0 + i * 8.5
		draw_line(o + Vector2(jx + lean, 38), o + Vector2(jx + 3.0 + lean + sin(t * 4.0 + i) * 2.0, 50), Color("4fbf5a"), 4.0)
	draw_circle(o + Vector2(48 + lean, 28), 18.0, Color("7a3f1a"))
	draw_circle(o + Vector2(42 + lean, 22), 7.0, Color("a5642e"))
	for bx in [18.0, 78.0, 30.0, 66.0]:
		draw_circle(o + Vector2(bx + lean, 38), 4.0, Color("a8203a"))
	# captain's cap
	draw_rect(Rect2(o + Vector2(28 + lean, 2), Vector2(40, 12)), Color("1c2f7a"))
	draw_rect(Rect2(o + Vector2(24 + lean, 12), Vector2(48, 5)), Color("e6e6f0"))
	draw_circle(o + Vector2(48 + lean, 8), 4.0, GOLD)
	# face
	if boss["active"] and not stunned:
		for s in [-1.0, 1.0]:
			var side: float = s
			var ec := o + Vector2(48 + lean + side * 18.0, 66)
			draw_circle(ec, 9.0, Color.WHITE)
			draw_circle(ec + Vector2(d * 3.5, 1), 4.5, INK)
			draw_line(ec + Vector2(side * 12.0, -13), ec + Vector2(-side * 8.0, -5), INK, 4.0)
		draw_rect(Rect2(o + Vector2(36 + lean, 80), Vector2(24, 5)), Color("5a1f1a"))
	else:
		for s in [-1.0, 1.0]:
			var side2: float = s
			draw_line(o + Vector2(48 + lean + side2 * 18.0 - 6, 66), o + Vector2(48 + lean + side2 * 18.0 + 6, 66), INK, 3.0)
		draw_colored_polygon(ellipse_pts(o + Vector2(48 + lean, 82), 7.0, 5.0), Color("5a1f1a"))
	if stunned:
		for i in 3:
			draw_colored_polygon(star_pts(c + Vector2(cos(t * 5.0 + i * 2.1) * 32.0, -62.0 + sin(t * 5.0 + i * 2.1) * 4.0), 6.0), GOLD)
=======
	draw_boss_shots()


func draw_boss_hazards() -> void:
	var gy := float(GROUND_Y * T)
	for h in boss_hazards:
		var x: float = h["x"]
		var tele: float = h["tele"]
		var tt: float = h["t"]
		var warn := 0.35 + 0.35 * sin(t * 18.0)
		if tt < tele:
			var f := tt / tele
			match h["kind"]:
				"drop":
					draw_colored_polygon(ellipse_pts(Vector2(x, gy - 4.0), 26.0, 7.0), Color(1, 0.2, 0.2, warn))
					draw_line(Vector2(x, 60.0), Vector2(x, gy), Color(1, 0.3, 0.3, 0.12), 2.0)
				"pillar":
					draw_rect(Rect2(x - 22.0, gy - 8.0, 44.0, 8.0), Color(1, 0.5, 0.1, warn + 0.2))
					draw_colored_polygon(ellipse_pts(Vector2(x, gy - 4.0), 22.0 + f * 6.0, 6.0), Color(1, 0.3, 0.1, 0.4))
				"blast":
					draw_polyline(ellipse_pts(Vector2(x, gy - 6.0), 55.0 * f + 8.0, 12.0 * f + 3.0), Color(1, 0.3, 0.2, 0.85), 3.0)
					draw_circle(Vector2(x, lerpf(-40.0, gy - 14.0, f * f)), 11.0, Color("2a2630"))
			continue
		match h["kind"]:
			"drop":
				var c := Vector2(x, h["y"])
				if h["skin"] == "durian":
					for i in 8:
						var a := float(i) * TAU / 8.0
						draw_colored_polygon(PackedVector2Array([c + Vector2(cos(a - 0.3), sin(a - 0.3)) * 10.0, c + Vector2(cos(a), sin(a)) * 19.0, c + Vector2(cos(a + 0.3), sin(a + 0.3)) * 10.0]), Color("5f7d27"))
					draw_circle(c, 13.0, Color("b5c24a"))
					draw_circle(c + Vector2(-4, -4), 4.0, Color("e8eca0"))
				else:
					draw_colored_polygon(PackedVector2Array([c + Vector2(-14, 8), c + Vector2(-10, -10), c + Vector2(6, -14), c + Vector2(15, 2), c + Vector2(8, 13)]), Color("8a7f72"))
					draw_polyline(PackedVector2Array([c + Vector2(-14, 8), c + Vector2(-10, -10), c + Vector2(6, -14), c + Vector2(15, 2), c + Vector2(8, 13), c + Vector2(-14, 8)]), Color("4a4238"), 2.0)
			"pillar":
				var fl := 0.8 + 0.2 * sin(t * 30.0 + x)
				draw_rect(Rect2(x - 22.0, gy - 230.0, 44.0, 230.0), Color(1, 0.4, 0.1, 0.85 * fl))
				draw_rect(Rect2(x - 12.0, gy - 230.0, 24.0, 230.0), Color(1, 0.85, 0.3, 0.9 * fl))
				draw_rect(Rect2(x - 4.0, gy - 230.0, 8.0, 230.0), Color(1, 1, 0.8, 0.9))
			"blast":
				var k := (tt - tele) / 0.4
				draw_colored_polygon(ellipse_pts(Vector2(x, gy - 40.0), 55.0 * (0.7 + 0.3 * k), 55.0), Color(1, 0.5, 0.1, 0.75 * (1.0 - k * 0.5)))
				draw_colored_polygon(ellipse_pts(Vector2(x, gy - 40.0), 34.0, 34.0), Color(1, 0.9, 0.4, 0.9 * (1.0 - k)))
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3


func draw_boss_shots() -> void:
	for b in boss_shots:
		var bp: Vector2 = b["p"]
<<<<<<< HEAD
		if b.get("kind", "") == "jelly":
			for i in 5:
				var a3 := t * 6.0 + i * 1.3
				draw_line(bp + Vector2(cos(a3), sin(a3)) * 5.0, bp + Vector2(cos(a3 + 1.0), sin(a3 + 1.0)) * 13.0, Color("4fbf5a"), 4.0)
			draw_circle(bp, 9.0, Color(str(th()["lob"])))
			draw_circle(bp + Vector2(-3, -3), 3.5, Color(str(th()["lob"])).lightened(0.5))
			continue
		var shc: Array = th()["shot"]
=======
		if boss_style == "golem":
			draw_circle(bp, 15.0, Color(1.0, 0.5, 0.1, 0.35))
			draw_circle(bp, 10.0, boss_spike)
			draw_circle(bp, 5.0, Color("fff2b0"))
			continue
		if boss_style == "cannon":
			draw_circle(bp, 11.0, Color("2a2630"))
			draw_circle(bp + Vector2(-3, -3), 4.0, Color("6a6470"))
			continue
		if boss_style == "buffalo":
			draw_circle(bp, 10.0, Color("e8dcc0"))
			continue
		if boss_style == "warden":
			# glowing cable-pulse orb
			draw_circle(bp, 15.0, Color(boss_body.r, boss_body.g, boss_body.b, 0.35))
			draw_circle(bp, 10.0, boss_spike)
			draw_circle(bp, 5.0, Color.WHITE)
			continue
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
		for i in 8:
			var a2 := t * 8.0 + float(i) * TAU / 8.0
			draw_colored_polygon(PackedVector2Array([bp + Vector2(cos(a2 - 0.3), sin(a2 - 0.3)) * 8.0, bp + Vector2(cos(a2), sin(a2)) * 15.0, bp + Vector2(cos(a2 + 0.3), sin(a2 + 0.3)) * 8.0]), Color(str(shc[1])))
		draw_circle(bp, 10.0, Color(str(shc[0])))
		draw_circle(bp + Vector2(-3, -3), 4.0, Color(str(shc[0])).lightened(0.35))

## Smokestack Golem (Selangor): a riveted iron brute with a smoking stack on its back.
func draw_boss_golem(o: Vector2, d: int, stunned: bool, body: Color, glow: Color) -> void:
	var w := boss_size.x
	draw_rect(Rect2(o + Vector2(w * 0.12, boss_size.y - 18), Vector2(w * 0.28, 18)), WOOD_D)
	draw_rect(Rect2(o + Vector2(w * 0.6, boss_size.y - 18), Vector2(w * 0.28, 18)), WOOD_D)
	# smokestack
	var sx := o.x + w * (0.22 if d > 0 else 0.78)
	draw_rect(Rect2(sx - 9, o.y - 24, 18, 44), Color("6a6e7a"))
	draw_rect(Rect2(sx - 9, o.y - 24, 18, 7), RED)
	for k in 3:
		var ph := fposmod(t * 0.7 + k * 0.33, 1.0)
		draw_circle(Vector2(sx + ph * 14.0, o.y - 30.0 - ph * 50.0), 9.0 + ph * 12.0, Color(0.7, 0.7, 0.74, 0.55 * (1.0 - ph)))
	# torso and head
	draw_rect(Rect2(o + Vector2(w * 0.08, 30), Vector2(w * 0.84, boss_size.y - 46)), body)
	draw_rect(Rect2(o + Vector2(w * 0.08, 30), Vector2(w * 0.84, 6)), body.lightened(0.25))
	for i in 5:
		draw_circle(o + Vector2(w * 0.16 + i * w * 0.17, 42), 3.0, body.darkened(0.35))
	draw_rect(Rect2(o + Vector2(w * 0.24, 0), Vector2(w * 0.52, 36)), body.lightened(0.1))
	# furnace belly
	draw_rect(Rect2(o + Vector2(w * 0.32, 58), Vector2(w * 0.36, 26)), INK)
	draw_rect(Rect2(o + Vector2(w * 0.36, 62), Vector2(w * 0.28, 18)), glow if not stunned else glow.darkened(0.5))
	# eyes
	var ec := glow if boss["active"] and not stunned else Color("8a8a94")
	draw_rect(Rect2(o + Vector2(w * 0.32 + d * 3.0, 12), Vector2(12, 9)), ec)
	draw_rect(Rect2(o + Vector2(w * 0.58 + d * 3.0, 12), Vector2(12, 9)), ec)
	if stunned:
		for i in 3:
			draw_colored_polygon(star_pts(o + Vector2(w * 0.5 + cos(t * 5.0 + i * 2.1) * 30.0, -30.0 + sin(t * 5.0 + i * 2.1) * 4.0), 6.0), GOLD)


## Buffalo Horn (Negeri Sembilan): a water buffalo with swept-back horns; it charges.
func draw_boss_buffalo(o: Vector2, d: int, stunned: bool, body: Color, horn: Color) -> void:
	var w := boss_size.x
	var h := boss_size.y
	var f := float(d)                       # which way it faces
	var cx := o.x + w * 0.5
	# legs
	for lx in [0.14, 0.3, 0.62, 0.78]:
		draw_rect(Rect2(o.x + w * lx - 7, o.y + h - 26, 14, 26), body.darkened(0.3))
	# body
	draw_colored_polygon(ellipse_pts(Vector2(cx - f * 8.0, o.y + h * 0.52), w * 0.44, h * 0.34), body)
	# head, out in front
	var hc := Vector2(cx + f * w * 0.34, o.y + h * 0.42)
	draw_colored_polygon(ellipse_pts(hc, 26.0, 24.0), body.lightened(0.08))
	draw_colored_polygon(ellipse_pts(hc + Vector2(f * 14.0, 10.0), 14.0, 11.0), body.lightened(0.3))
	# horns sweeping up and back
	for sgn in [-1.0, 1.0]:
		var side: float = sgn
		var root := hc + Vector2(-f * 6.0, -14.0 + side * 4.0)
		draw_polyline(PackedVector2Array([root, root + Vector2(-f * 14.0, -16.0 + side * 2.0), root + Vector2(-f * 4.0, -34.0 + side * 2.0)]), horn, 6.0)
	# eye
	if boss["active"] and not stunned:
		draw_circle(hc + Vector2(f * 6.0, -6.0), 5.0, Color("ff3f5a"))
	else:
		draw_line(hc + Vector2(f * 2.0, -6.0), hc + Vector2(f * 10.0, -6.0), INK, 3.0)
	if boss["rush"]:
		for k in 3:
			draw_line(Vector2(o.x + w * 0.5 - f * (w * 0.5 + 12.0 + k * 14.0), o.y + 24.0 + k * 26.0), Vector2(o.x + w * 0.5 - f * (w * 0.5 + 40.0 + k * 14.0), o.y + 24.0 + k * 26.0), Color(1, 1, 1, 0.6), 3.0)
	if stunned:
		for i in 3:
			draw_colored_polygon(star_pts(Vector2(cx + cos(t * 5.0 + i * 2.1) * 30.0, o.y - 6.0 + sin(t * 5.0 + i * 2.1) * 4.0), 6.0), GOLD)


## Portuguese Cannon (Malacca): a wheeled bronze cannon with a gunner's cap.
func draw_boss_cannon(o: Vector2, d: int, stunned: bool, body: Color, brass: Color) -> void:
	var w := boss_size.x
	var h := boss_size.y
	var f := float(d)
	var cx := o.x + w * 0.5
	# wheels
	for wx in [0.28, 0.72]:
		var wc := Vector2(o.x + w * wx, o.y + h - 20.0)
		draw_circle(wc, 20.0, WOOD_D)
		draw_circle(wc, 14.0, WOOD)
		draw_circle(wc, 4.0, brass)
		for k in 4:
			var a := t * 0.0 + float(k) * PI / 4.0
			draw_line(wc + Vector2(cos(a), sin(a)) * 14.0, wc - Vector2(cos(a), sin(a)) * 14.0, WOOD_D, 2.0)
	# carriage and barrel pointing the way it faces
	draw_rect(Rect2(o + Vector2(w * 0.18, h * 0.42), Vector2(w * 0.64, 22)), WOOD)
	var muzzle := Vector2(cx + f * w * 0.62, o.y + h * 0.36)
	draw_line(Vector2(cx - f * w * 0.1, o.y + h * 0.46), muzzle, body, 26.0)
	draw_line(Vector2(cx - f * w * 0.1, o.y + h * 0.46), muzzle, body.lightened(0.2), 8.0)
	draw_circle(muzzle, 15.0, brass)
	draw_circle(muzzle, 9.0, INK)
	# gunner: round head with a red cap
	var hc := Vector2(cx - f * w * 0.22, o.y + h * 0.18)
	draw_circle(hc, 20.0, SKIN)
	draw_rect(Rect2(hc + Vector2(-20, -22), Vector2(40, 16)), RED)
	draw_rect(Rect2(hc + Vector2(-22, -10), Vector2(44, 5)), GOLD)
	if boss["active"] and not stunned:
		draw_circle(hc + Vector2(f * 7.0, 0), 4.0, INK)
		draw_line(hc + Vector2(f * 14.0 - 8.0, -9.0), hc + Vector2(f * 14.0 + 2.0, -5.0), INK, 3.0)
	else:
		draw_line(hc + Vector2(-8, 0), hc + Vector2(8, 0), INK, 3.0)
	if stunned:
		for i in 3:
			draw_colored_polygon(star_pts(Vector2(cx + cos(t * 5.0 + i * 2.1) * 30.0, o.y - 16.0 + sin(t * 5.0 + i * 2.1) * 4.0), 6.0), GOLD)


## Bridge Warden (Putrajaya): a domed guardian with taut cables fanning from its head.
func draw_boss_warden(o: Vector2, d: int, stunned: bool, body: Color, accent: Color) -> void:
	# feet
	draw_rect(Rect2(o + Vector2(14, 86), Vector2(28, 10)), WOOD_D)
	draw_rect(Rect2(o + Vector2(54, 86), Vector2(28, 10)), WOOD_D)
	# cables fanning out like the bridge it guards
	for k in 5:
		var tx := -6.0 + k * 26.0
		draw_line(o + Vector2(48, 4), o + Vector2(tx, 70), accent, 3.0)
	# torso
	draw_rect(Rect2(o + Vector2(16, 40), Vector2(64, 48)), body)
	draw_rect(Rect2(o + Vector2(16, 40), Vector2(64, 6)), accent)
	draw_rect(Rect2(o + Vector2(16, 82), Vector2(64, 6)), accent)
	draw_circle(o + Vector2(48, 64), 9.0, accent)
	draw_circle(o + Vector2(48, 64), 4.0, Color.WHITE)
	# dome head with a finial
	draw_colored_polygon(dome_pts(o + Vector2(48, 42), 34.0, 38.0), body.lightened(0.1))
	draw_polyline(dome_pts(o + Vector2(48, 42), 34.0, 38.0), accent, 3.0)
	draw_line(o + Vector2(48, 4), o + Vector2(48, -14), Color("f4f7fb"), 3.0)
	draw_circle(o + Vector2(48, -16), 4.0, GOLD)
	# visor and eyes
	draw_rect(Rect2(o + Vector2(26, 22), Vector2(44, 14)), INK)
	if boss["active"] and not stunned:
		draw_rect(Rect2(o + Vector2(30 + d * 3, 25), Vector2(12, 8)), Color("ff3f5a"))
		draw_rect(Rect2(o + Vector2(54 + d * 3, 25), Vector2(12, 8)), Color("ff3f5a"))
	else:
		draw_line(o + Vector2(30, 29), o + Vector2(42, 29), Color("8a7a9a"), 3.0)
		draw_line(o + Vector2(54, 29), o + Vector2(66, 29), Color("8a7a9a"), 3.0)
	if stunned:
		for i in 3:
			draw_colored_polygon(star_pts(o + Vector2(48 + cos(t * 5.0 + i * 2.1) * 30.0, -22.0 + sin(t * 5.0 + i * 2.1) * 4.0), 6.0), GOLD)


# ------------------------------------------------------------- enemies ---

func draw_enemy(e: Dictionary) -> void:
	if e["type"] == "barrel":
		var bt := animal_sprite("it_barrel")
		if bt != null and e["alive"]:
			var bc: Vector2 = e["p"] + Vector2(23, 23)
			var outer_b := xf
			set_xf(outer_b * Transform2D(-float(e["dir"]) * e["p"].x * 0.045, Vector2.ONE, 0.0, bc))
			draw_texture_rect_region(bt, Rect2(-30, -30, 60, 60), Rect2(0, 0, bt.get_width(), bt.get_height()))
			set_xf(outer_b)
		return
	if e["type"] == "guard":
		var gt := animal_sprite(str(e["animal"]))
		if gt != null:
			var gsz: Vector2 = enemy_size(e)
			var gbb: Rect2 = SPRITE_BB.get(str(e["animal"]), Rect2(0, 0, 160, 160))
			var gcell: float = minf(gsz.x / gbb.size.x, gsz.y / gbb.size.y) * 160.0
			var gfeet := Vector2(e["p"].x + gsz.x * 0.5, e["p"].y + gsz.y)
			var gl := 0.5 + 0.5 * sin(t * 5.0)
			draw_circle(gfeet + Vector2(0, -gsz.y * 0.5), gsz.y * (0.7 + 0.05 * gl), Color(1.0, 0.1, 0.1, 0.10 + 0.06 * gl))   # danger aura
			draw_colored_polygon(ellipse_pts(gfeet + Vector2(0, 1), gsz.x * 0.45, 5.0), Color(0, 0, 0, 0.25))
			draw_sprite_frame(gt, gfeet, gcell, 0, int(e["dir"]) > 0 and str(e["animal"]) == "singa")
		return
	if e.has("animal") and animal_sprite(str(e["animal"])) != null:
		draw_animal(e)   # sprite animals are drawn in world pixels at their real size
		return
	var outer := xf
	var ep: Vector2 = e["p"]
	var org := Vector2(ep.x + ENEMY_SIZE.x * 0.5, ep.y + ENEMY_SIZE.y) - ENEMY_SCALE * Vector2(ep.x + 20.0, ep.y + 36.0)
	set_xf(outer * Transform2D(0.0, Vector2(ENEMY_SCALE, ENEMY_SCALE), 0.0, org))
	draw_enemy_art(e)
	set_xf(outer)


func draw_enemy_art(e: Dictionary) -> void:
	if e.has("animal"):
		draw_animal(e)
		return
	if e["alive"]:
		if e["type"] == "flyer":
			draw_wau(e)
			return
		if e["type"] == "roller":
			draw_durian(e)
			return
	draw_cone(e)


## Body size of each animal as [width, height] in pixels. The hero is 120 px for ~1.7 m, so ~70 px per metre.
## Small animals are kept above a minimum so they are still easy to see and hit.
const ANIMAL_SIZE := {
	"monkey": Vector2(70, 76), "cat": Vector2(64, 50), "pigeon": Vector2(50, 48), "rabbit": Vector2(54, 60),
	"squirrel": Vector2(56, 58), "butterfly": Vector2(56, 52), "orangutan": Vector2(100, 110), "turtle": Vector2(80, 54),
	"hornbill": Vector2(94, 66), "proboscis": Vector2(76, 94), "elephant": Vector2(170, 134), "kingfisher": Vector2(54, 48),
	"biawak": Vector2(106, 46), "pocong": Vector2(46, 96), "singa": Vector2(84, 92), "barrel": Vector2(46, 46), "seagull": Vector2(76, 56), "kancil": Vector2(72, 72), "swiftlet": Vector2(54, 42),
}


func enemy_size(e: Dictionary) -> Vector2:
	return ANIMAL_SIZE.get(str(e.get("animal", "")), ENEMY_SIZE)


const ANIMAL_COL := {
	"monkey": "7a5233", "cat": "e0903a", "pigeon": "8a93a6", "rabbit": "f4f1ea", "squirrel": "a8602a",
	"butterfly": "f08a3a", "orangutan": "c8602a", "turtle": "5a8a4a", "hornbill": "222228",
	"proboscis": "b87a48", "elephant": "8a8f9a", "kingfisher": "2a8ad0", "biawak": "6a7a3a",
	"seagull": "f4f4f4", "kancil": "c89a62", "swiftlet": "5a4a3a",
}


## Roti canai: golden flaky flatbread with a spiral of layers.
func draw_roti(c: Vector2, rad: float, rot: float) -> void:
	var rtex := animal_sprite("it_roti")
	if rtex != null:
		var outer_r := xf
		set_xf(outer_r * Transform2D(rot, Vector2.ONE, 0.0, c))
		draw_texture_rect_region(rtex, Rect2(-rad * 1.5, -rad * 1.5, rad * 3.0, rad * 3.0), Rect2(0, 0, 160, 160))
		set_xf(outer_r)
		return
	draw_circle(c, rad, Color("c98a30"))
	draw_circle(c, rad * 0.9, Color("efc472"))
	for k in 3:
		draw_arc(c, rad * (0.25 + 0.2 * k), rot + k * 1.3, rot + k * 1.3 + 4.2, 12, Color("c0852e"), maxf(1.5, rad * 0.1))
	for k in 5:
		var a := rot * 0.7 + k * 1.26
		draw_circle(c + Vector2(cos(a), sin(a)) * rad * 0.58, rad * 0.09, Color("a8661a"))
	draw_arc(c, rad, 0, TAU, 22, Color("8a5a1a"), maxf(1.5, rad * 0.1))


const SPRITE_BB := {
	"singa": Rect2(29, 2, 101, 156),
	"pocong": Rect2(44, 2, 71, 156),
	"biawak": Rect2(0, 94, 160, 63),
	"ah_seng": Rect2(40, 2, 79, 156),
	"arjun": Rect2(34, 1, 91, 157),
	"arjun_walk": Rect2(41, 1, 76, 157),
	"arjun_walk8": Rect2(41, 1, 76, 157),
	"boss_crocodile": Rect2(7, 2, 146, 157),
	"boss_durian": Rect2(10, 1, 140, 158),
	"boss_monkey": Rect2(14, 1, 132, 158),
	"boss_rafflesia": Rect2(4, 2, 152, 157),
	"boss_strawberry": Rect2(3, 1, 154, 158),
	"boss_wok": Rect2(9, 1, 141, 158),
	"butterfly": Rect2(10, 0, 140, 160),
	"cat": Rect2(1, 59, 147, 100),
	"cikgu_aina": Rect2(52, 2, 55, 156),
	"danial": Rect2(38, 2, 84, 156),
	"dayang": Rect2(31, 2, 97, 156),
	"elephant": Rect2(0, 31, 160, 128),
	"hornbill": Rect2(0, 12, 160, 148),
	"jasvir": Rect2(43, 2, 73, 156),
	"kak_limah": Rect2(41, 2, 75, 156),
	"kancil": Rect2(9, 4, 138, 155),
	"kingfisher": Rect2(0, 0, 159, 160),
	"mei_ling": Rect2(45, 2, 68, 156),
	"monkey": Rect2(0, 34, 160, 126),
	"orangutan": Rect2(1, 4, 157, 153),
	"pak_samad": Rect2(37, 8, 83, 144),
	"pigeon": Rect2(11, 0, 138, 160),
	"priya": Rect2(43, 2, 73, 156),
	"proboscis": Rect2(8, 4, 144, 155),
	"rabbit": Rect2(1, 18, 159, 141),
	"raju": Rect2(43, 2, 73, 156),
	"seagull": Rect2(0, 5, 160, 155),
	"squirrel": Rect2(1, 26, 154, 132),
	"swiftlet": Rect2(0, 0, 160, 160),
	"turtle": Rect2(0, 47, 158, 110),
}

## Real-world heights in metres, at ~70 px per metre (the hero is 1.7 m = 120 px).
const CHAR_HEIGHT_PX := {
	"arjun": 104.0, "kak_limah": 102.0, "ah_seng": 108.0, "pak_samad": 106.0, "mei_ling": 102.0, "jasvir": 116.0,
	"danial": 70.0, "raju": 110.0, "priya": 104.0, "dayang": 102.0, "cikgu_aina": 104.0,
}


## Look up the animated 2D sprite strip for an animal, if one was made (assets/sprites/<name>.png).
func animal_sprite(nm: String) -> Texture2D:
	if sprite_tex.has(nm):
		return sprite_tex[nm]
	var path := "res://assets/sprites/%s.png" % nm
	var tex: Texture2D = load(path) if ResourceLoader.exists(path) else null
	sprite_tex[nm] = tex
	return tex


## Draw one frame of an animated sprite strip. Feet sit on `feet`, the sprite faces +x unless `flip`.
func draw_sprite_frame(tex: Texture2D, feet: Vector2, size: float, frame: int, flip: bool, tint := Color.WHITE) -> void:
	var fw := float(tex.get_height())
	var nfr := maxi(1, int(tex.get_width() / fw))
	var src := Rect2((frame % nfr) * fw, 0.0, fw, fw)
	var dst := Rect2(feet.x - size * 0.5, feet.y - size + size * 0.025, size, size)
	if flip:
		var outer := xf
		set_xf(outer * Transform2D(0.0, Vector2(-1.0, 1.0), 0.0, Vector2(feet.x * 2.0, 0.0)))
		draw_texture_rect_region(tex, dst, src, tint)
		set_xf(outer)
	else:
		draw_texture_rect_region(tex, dst, src, tint)


func ae(c: Vector2, r := 3.0) -> void:
	draw_circle(c, r, Color.WHITE)
	draw_circle(c + Vector2(r * 0.4, 0.3), r * 0.5, INK)
	draw_line(c + Vector2(-r, -r * 1.2), c + Vector2(r, -r * 0.5), INK, 1.8)


## Cartoon animals of Malaysia used as the enemies. Origin = centre of a 40x36 box, facing +x.
func draw_animal(e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var nm := str(e["animal"])
	var tex := animal_sprite(nm)
	if tex != null:
		var sz: Vector2 = enemy_size(e)
		var feet := Vector2(p.x + sz.x * 0.5, p.y + sz.y)
		# scale the 160 cell so the visible animal (its measured bounding box) matches the hitbox
		var abb: Rect2 = SPRITE_BB.get(nm, Rect2(0, 0, 160, 160))
		var cell: float = minf(sz.x / abb.size.x, sz.y / abb.size.y) * 160.0
		if not e["alive"]:
			if e["squash"] > 0.0:
				var k: float = clampf(float(e["squash"]) / 0.5, 0.0, 1.0)
				var outer := xf
				var sy := k * 0.4 + 0.05
				set_xf(outer * Transform2D(0.0, Vector2(1.0, sy), 0.0, Vector2(0.0, feet.y * (1.0 - sy))))
				draw_sprite_frame(tex, feet, cell, 1, int(e["dir"]) < 0, Color(1, 1, 1, k))
				set_xf(outer)
			return
		# a steady walk cycle: the frame steps at a fixed rate (it used to depend on x, which flickered),
		# and the body bobs and rocks once per stride so it looks like it is really stepping
		var ph0: float = t * 12.0 + float(e.get("ox", 0.0)) * 0.017
		var fr := int(ph0) % 4
		var flying: bool = e["type"] == "flyer"
		var step_bob := 0.0 if flying else -absf(sin(ph0 * 0.5 * PI)) * 6.0
		var rock := sin(ph0 * 0.5 * PI) * (0.05 if flying else 0.08) * float(e["dir"])
		draw_colored_polygon(ellipse_pts(feet + Vector2(0, 1), sz.x * 0.42, 5.0), Color(0, 0, 0, 0.22))
		# evil: a faint pulsing red aura, a glowing red outline and a darker, sinister tint
		var evil_pulse := 0.5 + 0.5 * sin(t * 5.0 + float(e.get("ox", 0.0)) * 0.01)
		draw_circle(feet + Vector2(0, -sz.y * 0.5), maxf(sz.x, sz.y) * 0.6, Color(0.9, 0.05, 0.05, 0.06 + 0.05 * evil_pulse))
		var outer_a := xf
		set_xf(outer_a * Transform2D(rock, Vector2.ONE, 0.0, feet + Vector2(0, step_bob)))
		var flip_e: bool = int(e["dir"]) < 0
		var glow_a := 0.45 + 0.3 * evil_pulse
		for off in [Vector2(-3, 0), Vector2(3, 0), Vector2(0, -3), Vector2(0, 3)]:
			var o_xf := xf
			set_xf(o_xf * Transform2D(0.0, Vector2.ONE, 0.0, off))
			draw_sprite_frame(tex, Vector2.ZERO, cell, fr, flip_e, Color(1.0, 0.1, 0.05, glow_a))
			set_xf(o_xf)
		draw_sprite_frame(tex, Vector2.ZERO, cell, fr, flip_e, Color(0.78, 0.66, 0.72))
		set_xf(outer_a)
		return
	if not e["alive"]:
		if e["squash"] > 0.0:
			draw_colored_polygon(ellipse_pts(Vector2(p.x + 20, p.y + 31), 18.0, 5.0), Color(str(ANIMAL_COL.get(nm, "888888"))))
		return
	var c := p + Vector2(20, 18)
	var d: int = e["dir"]
	var outer := xf
	set_xf(outer * Transform2D(0.0, Vector2(float(d), 1.0), 0.0, c))
	var ph := t * 11.0 + p.x * 0.1
	var st := sin(ph) * 3.0
	var bob := absf(sin(ph)) * -1.5
	var col := Color(str(ANIMAL_COL.get(nm, "888888")))
	var dk := col.darkened(0.3)
	var lt := col.lightened(0.3)
	var flap := sin(t * 14.0 + p.x)
	match nm:
		"monkey":
			draw_polyline(PackedVector2Array([Vector2(-10, 8), Vector2(-20, 4), Vector2(-22, -6), Vector2(-16, -12)]), col, 4.0)
			draw_rect(Rect2(-8, 10, 5, 8 + st * 0.3), dk)
			draw_rect(Rect2(3, 10, 5, 8 - st * 0.3), dk)
			draw_circle(Vector2(-1, 3 + bob), 11.0, col)
			draw_circle(Vector2(10, -6 + bob), 9.0, col)
			draw_circle(Vector2(12, -4 + bob), 6.0, Color("e8c9a0"))
			draw_circle(Vector2(3, -9 + bob), 3.5, Color("e8c9a0"))
			ae(Vector2(11, -8 + bob))
			draw_line(Vector2(10, -1 + bob), Vector2(15, -1 + bob), INK, 1.6)
		"cat":
			draw_polyline(PackedVector2Array([Vector2(-12, 6), Vector2(-20, 2), Vector2(-21, -8)]), col, 4.0)
			draw_rect(Rect2(-9, 11, 5, 7 + st * 0.3), dk)
			draw_rect(Rect2(5, 11, 5, 7 - st * 0.3), dk)
			draw_colored_polygon(ellipse_pts(Vector2(0, 5 + bob), 14.0, 9.0), col)
			for k in 3:
				draw_line(Vector2(-6.0 + k * 5.0, -1 + bob), Vector2(-6.0 + k * 5.0, 5 + bob), dk, 1.8)
			draw_circle(Vector2(11, -4 + bob), 9.0, col)
			draw_colored_polygon(PackedVector2Array([Vector2(5, -10 + bob), Vector2(6, -19 + bob), Vector2(11, -12 + bob)]), col)
			draw_colored_polygon(PackedVector2Array([Vector2(12, -12 + bob), Vector2(17, -19 + bob), Vector2(18, -9 + bob)]), col)
			ae(Vector2(13, -6 + bob), 2.6)
			draw_circle(Vector2(19, -3 + bob), 1.6, Color("e0697a"))
		"pigeon":
			draw_line(Vector2(-3, 11), Vector2(-3 + st * 0.3, 18), Color("e0697a"), 2.0)
			draw_line(Vector2(4, 11), Vector2(4 - st * 0.3, 18), Color("e0697a"), 2.0)
			draw_colored_polygon(ellipse_pts(Vector2(-1, 2 + bob), 15.0, 10.0), col)
			draw_colored_polygon(ellipse_pts(Vector2(-4, 3 + bob), 9.0, 6.0), dk)
			draw_circle(Vector2(9, -3 + bob), 4.5, Color("5fb89a"))
			draw_circle(Vector2(12, -7 + bob), 6.0, col)
			draw_colored_polygon(PackedVector2Array([Vector2(16, -8 + bob), Vector2(23, -6 + bob), Vector2(16, -4 + bob)]), Color("f2b632"))
			draw_circle(Vector2(13, -9 + bob), 2.2, Color("d9261c"))
		"rabbit":
			draw_circle(Vector2(-14, 6), 4.5, Color.WHITE)
			draw_colored_polygon(ellipse_pts(Vector2(-1, 5 + bob), 13.0, 10.0), col)
			draw_rect(Rect2(3, 12, 6, 6 + st * 0.3), Color("dcd6c8"))
			draw_circle(Vector2(10, -3 + bob), 8.0, col)
			draw_colored_polygon(ellipse_pts(Vector2(7, -17 + bob), 3.2, 9.0), col)
			draw_colored_polygon(ellipse_pts(Vector2(7, -17 + bob), 1.6, 6.5), Color("f4a0b0"))
			draw_colored_polygon(ellipse_pts(Vector2(13, -16 + bob), 3.2, 9.0), col)
			ae(Vector2(12, -5 + bob), 2.4)
			draw_circle(Vector2(17, -2 + bob), 1.6, Color("f4a0b0"))
		"squirrel":
			draw_colored_polygon(ellipse_pts(Vector2(-14, -2 + bob), 8.0, 15.0), lt)
			draw_colored_polygon(ellipse_pts(Vector2(-1, 5 + bob), 11.0, 10.0), col)
			draw_colored_polygon(ellipse_pts(Vector2(3, 7 + bob), 6.0, 6.0), Color("f0dcc0"))
			draw_rect(Rect2(2, 12, 5, 6 + st * 0.3), dk)
			draw_circle(Vector2(9, -5 + bob), 8.0, col)
			draw_colored_polygon(PackedVector2Array([Vector2(7, -11 + bob), Vector2(8, -18 + bob), Vector2(12, -12 + bob)]), dk)
			ae(Vector2(11, -7 + bob), 2.4)
			draw_circle(Vector2(16, -3 + bob), 1.6, INK)
		"butterfly":
			var wf := 0.35 + absf(flap) * 0.65
			for sd in [-1.0, 1.0]:
				draw_colored_polygon(ellipse_pts(Vector2(-3.0 * sd, -6.0 * wf - 3.0), 9.0, 12.0 * wf), col)
				draw_colored_polygon(ellipse_pts(Vector2(-1.0 * sd, 7.0 * wf), 6.0, 7.0 * wf), Color("e0505a"))
				draw_circle(Vector2(-3.0 * sd, -8.0 * wf - 3.0), 3.0, Color("3a6ad0"))
			draw_colored_polygon(ellipse_pts(Vector2(0, 0), 3.0, 11.0), INK)
			draw_line(Vector2(0, -10), Vector2(6, -18), INK, 1.5)
			draw_line(Vector2(0, -10), Vector2(-4, -18), INK, 1.5)
			ae(Vector2(2, -6), 2.2)
		"orangutan":
			draw_line(Vector2(-10, 0), Vector2(-16, 14 + st * 0.4), dk, 5.0)
			draw_line(Vector2(10, 0), Vector2(16, 14 - st * 0.4), dk, 5.0)
			draw_circle(Vector2(-16, 15 + st * 0.4), 3.5, dk)
			draw_circle(Vector2(16, 15 - st * 0.4), 3.5, dk)
			draw_rect(Rect2(-8, 11, 6, 7), dk)
			draw_rect(Rect2(3, 11, 6, 7), dk)
			draw_circle(Vector2(0, 3 + bob), 13.0, col)
			for k in 5:
				draw_line(Vector2(-10.0 + k * 5.0, 8 + bob), Vector2(-12.0 + k * 5.0, 14 + bob), dk, 2.0)
			draw_circle(Vector2(8, -9 + bob), 9.5, col)
			draw_circle(Vector2(10, -7 + bob), 6.5, Color("c89868"))
			draw_circle(Vector2(13, -4 + bob), 3.5, Color("e8c9a0"))
			ae(Vector2(10, -10 + bob), 2.4)
		"turtle":
			draw_rect(Rect2(-12, 12, 6, 6 + st * 0.2), Color("7aa860"))
			draw_rect(Rect2(6, 12, 6, 6 - st * 0.2), Color("7aa860"))
			draw_circle(Vector2(17, 6 + bob), 6.0, Color("8ab870"))
			ae(Vector2(19, 4 + bob), 2.2)
			var shell := PackedVector2Array()
			for k in 13:
				var a := PI + PI * float(k) / 12.0
				shell.append(Vector2(cos(a) * 17.0, 13.0 + sin(a) * 17.0))
			draw_colored_polygon(shell, col)
			draw_polyline(shell, dk, 2.5)
			draw_line(Vector2(0, -4), Vector2(0, 13), dk, 2.0)
			draw_line(Vector2(-9, 2), Vector2(-9, 13), dk, 2.0)
			draw_line(Vector2(9, 2), Vector2(9, 13), dk, 2.0)
			draw_line(Vector2(-14, 8), Vector2(14, 8), dk, 2.0)
		"hornbill":
			var wy := flap * 6.0
			draw_colored_polygon(PackedVector2Array([Vector2(-14, 0), Vector2(-26, -4), Vector2(-26, 8), Vector2(-14, 6)]), Color.WHITE)
			draw_colored_polygon(ellipse_pts(Vector2(-2, 2), 15.0, 9.0), col)
			draw_colored_polygon(PackedVector2Array([Vector2(-4, 0), Vector2(-14, -10 - wy), Vector2(4, -3)]), dk.lightened(0.1))
			draw_circle(Vector2(11, -3), 6.5, col)
			draw_colored_polygon(PackedVector2Array([Vector2(14, -6), Vector2(31, -2), Vector2(15, 4)]), Color("f2b632"))
			draw_colored_polygon(PackedVector2Array([Vector2(15, -6), Vector2(25, -12), Vector2(27, -4)]), Color("e0602a"))
			draw_circle(Vector2(12, -5), 1.8, Color.WHITE)
		"proboscis":
			draw_polyline(PackedVector2Array([Vector2(-10, 6), Vector2(-20, 8), Vector2(-24, 0)]), col, 3.0)
			draw_rect(Rect2(-8, 11, 5, 7 + st * 0.3), dk)
			draw_rect(Rect2(3, 11, 5, 7 - st * 0.3), dk)
			draw_circle(Vector2(0, 5 + bob), 12.0, col)
			draw_circle(Vector2(2, 8 + bob), 9.0, Color("e0b890"))
			draw_circle(Vector2(8, -6 + bob), 8.5, Color("d9a070"))
			draw_circle(Vector2(15, -2 + bob), 6.5, Color("e8a07a"))
			draw_circle(Vector2(17, 0 + bob), 2.0, Color("c07a58"))
			ae(Vector2(9, -8 + bob), 2.4)
		"elephant":
			draw_rect(Rect2(-12, 10, 7, 8 + st * 0.3), dk)
			draw_rect(Rect2(-2, 10, 7, 8 - st * 0.3), dk)
			draw_rect(Rect2(8, 10, 6, 8 + st * 0.3), dk)
			draw_colored_polygon(ellipse_pts(Vector2(-2, 3 + bob), 15.0, 11.0), col)
			draw_circle(Vector2(12, -3 + bob), 9.0, col)
			draw_circle(Vector2(6, -2 + bob), 7.0, lt)
			draw_polyline(PackedVector2Array([Vector2(18, 0 + bob), Vector2(24, 8 + bob), Vector2(21, 16 + bob)]), col, 5.0)
			draw_colored_polygon(PackedVector2Array([Vector2(17, 4 + bob), Vector2(24, 6 + bob), Vector2(18, 8 + bob)]), Color.WHITE)
			ae(Vector2(13, -6 + bob), 2.2)
		"kingfisher":
			var kw := flap * 5.0
			draw_colored_polygon(ellipse_pts(Vector2(-1, 2), 13.0, 9.0), col)
			draw_colored_polygon(ellipse_pts(Vector2(2, 6), 9.0, 5.0), Color("f08a3a"))
			draw_colored_polygon(PackedVector2Array([Vector2(-6, 0), Vector2(-16, -10 - kw), Vector2(2, -3)]), Color("1a5aa0"))
			draw_colored_polygon(PackedVector2Array([Vector2(-12, 2), Vector2(-22, 6), Vector2(-12, 7)]), Color("1a5aa0"))
			draw_circle(Vector2(10, -4), 6.5, col)
			draw_colored_polygon(PackedVector2Array([Vector2(14, -7), Vector2(30, -3), Vector2(14, -1)]), Color("2a2a2e"))
			draw_circle(Vector2(11, -6), 2.0, Color.WHITE)
			draw_circle(Vector2(11.6, -6), 1.0, INK)
		"biawak":
			draw_polyline(PackedVector2Array([Vector2(-14, 9), Vector2(-24, 12), Vector2(-30, 7)]), col, 4.0)
			draw_line(Vector2(-8, 11), Vector2(-12, 17 + st * 0.4), dk, 3.0)
			draw_line(Vector2(8, 11), Vector2(12, 17 - st * 0.4), dk, 3.0)
			draw_colored_polygon(ellipse_pts(Vector2(0, 8 + bob), 18.0, 6.5), col)
			for k in 5:
				draw_circle(Vector2(-10.0 + k * 5.0, 7 + bob), 1.6, lt)
			draw_colored_polygon(ellipse_pts(Vector2(18, 6 + bob), 7.0, 4.5), col)
			draw_line(Vector2(24, 6 + bob), Vector2(30, 5 + sin(t * 12.0) * 2.0), Color("d9261c"), 1.6)
			ae(Vector2(19, 4 + bob), 2.0)
		"seagull":
			var gw := flap * 6.0
			draw_colored_polygon(ellipse_pts(Vector2(-1, 2), 13.0, 8.0), Color.WHITE)
			draw_colored_polygon(PackedVector2Array([Vector2(-4, 0), Vector2(-16, -10 - gw), Vector2(2, -3)]), Color("a8aeb8"))
			draw_colored_polygon(PackedVector2Array([Vector2(-12, 2), Vector2(-22, 5), Vector2(-12, 7)]), Color("a8aeb8"))
			draw_circle(Vector2(10, -4), 6.0, Color.WHITE)
			draw_colored_polygon(PackedVector2Array([Vector2(14, -6), Vector2(23, -3), Vector2(14, -1)]), Color("f2b632"))
			ae(Vector2(11, -6), 2.0)
		"kancil":
			for lx in [-8.0, -3.0, 5.0, 10.0]:
				draw_line(Vector2(lx, 8), Vector2(lx + sin(ph + lx) * 2.0, 18), dk, 2.2)
			draw_colored_polygon(ellipse_pts(Vector2(0, 3 + bob), 12.0, 8.0), col)
			for k in 4:
				draw_circle(Vector2(-6.0 + k * 4.0, 1 + bob + (k % 2) * 3.0), 1.4, Color("f4e8d0"))
			draw_polyline(PackedVector2Array([Vector2(8, 0 + bob), Vector2(12, -8 + bob)]), col, 5.0)
			draw_circle(Vector2(13, -9 + bob), 5.5, col)
			draw_colored_polygon(PackedVector2Array([Vector2(16, -9 + bob), Vector2(22, -6 + bob), Vector2(15, -5 + bob)]), lt)
			draw_colored_polygon(ellipse_pts(Vector2(10, -16 + bob), 2.6, 5.5), col)
			ae(Vector2(14, -10 + bob), 2.0)
		"swiftlet":
			var sw2 := flap * 7.0
			draw_colored_polygon(ellipse_pts(Vector2(0, 2), 11.0, 6.0), col)
			draw_colored_polygon(ellipse_pts(Vector2(2, 4), 7.0, 3.0), Color("c8b8a0"))
			draw_colored_polygon(PackedVector2Array([Vector2(-2, 1), Vector2(-4, -3 - sw2 * 0.5), Vector2(-22, -8 - sw2)]), dk)
			draw_colored_polygon(PackedVector2Array([Vector2(-10, 0), Vector2(-24, 2), Vector2(-10, 7)]), dk)
			draw_colored_polygon(PackedVector2Array([Vector2(-10, 4), Vector2(-24, 10), Vector2(-9, 9)]), dk)
			draw_circle(Vector2(9, -1), 4.5, col)
			draw_colored_polygon(PackedVector2Array([Vector2(12, -2), Vector2(17, 0), Vector2(12, 1)]), Color("e8c87a"))
			ae(Vector2(10, -2), 1.8)
		_:
			draw_circle(Vector2.ZERO, 14.0, col)
			ae(Vector2(6, -3))
	set_xf(outer)


func draw_eyes_angry(c: Vector2, d: int, spread: float, r: float) -> void:
	for s in [-1.0, 1.0]:
		var side: float = s
		var ec := c + Vector2(side * spread + d * 1.5, 0)
		draw_circle(ec, r, Color.WHITE)
		draw_circle(ec + Vector2(d * r * 0.4, 1), r * 0.5, INK)
		draw_line(ec + Vector2(side * r * 1.3, -r * 1.6), ec + Vector2(-side * r * 1.0, -r * 0.7), INK, 2.5)


## Walking traffic cone ("Cone Jam").
func draw_cone(e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	if not e["alive"]:
		if e["squash"] > 0.0:
			draw_rect(Rect2(p.x + 2, p.y + 30, 36, 6), Color("3a3a44"))
			draw_colored_polygon(ellipse_pts(Vector2(p.x + 20, p.y + 29), 17.0, 4.0), Color("f26a1b"))
		return
	var cx := p.x + 20
	var d: int = e["dir"]
	var bob := sin(t * 10.0 + p.x) * 1.5
	draw_rect(Rect2(p.x + 2, p.y + 30, 36, 6), Color("3a3a44"))
	draw_colored_polygon(PackedVector2Array([Vector2(cx, p.y + bob), Vector2(cx + 15, p.y + 30), Vector2(cx - 15, p.y + 30)]), Color("f26a1b"))
	var h1 := 15.0 * 9.0 / 30.0
	var h2 := 15.0 * 14.0 / 30.0
	draw_colored_polygon(PackedVector2Array([Vector2(cx - h1, p.y + 9 + bob), Vector2(cx + h1, p.y + 9 + bob), Vector2(cx + h2, p.y + 14 + bob), Vector2(cx - h2, p.y + 14 + bob)]), Color.WHITE)
	draw_eyes_angry(Vector2(cx, p.y + 21), d, 5.0, 3.6)
	draw_line(Vector2(cx - 4, p.y + 27), Vector2(cx + 4, p.y + 27), INK, 2.0)
	var step := sin(t * 14.0 + p.x) * 2.0
	draw_rect(Rect2(p.x + 6 + step, p.y + 33, 10, 4), INK)
	draw_rect(Rect2(p.x + 24 - step, p.y + 33, 10, 4), INK)


## Rolling durian.
func draw_durian(e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var c := p + Vector2(20, 18)
	var d: int = e["dir"]
	var ang: float = p.x / 18.0
	for i in 10:
		var a := ang + float(i) * TAU / 10.0
		draw_colored_polygon(PackedVector2Array([c + Vector2(cos(a - 0.2), sin(a - 0.2)) * 14.0, c + Vector2(cos(a), sin(a)) * 23.0, c + Vector2(cos(a + 0.2), sin(a + 0.2)) * 14.0]), Color("5f7d27"))
	draw_circle(c, 17.0, Color("b5c24a"))
	draw_circle(c + Vector2(-4, -5), 7.0, Color("d3dc78"))
	draw_eyes_angry(c + Vector2(0, -2), d, 6.0, 4.0)
	draw_line(c + Vector2(-4, 9), c + Vector2(4, 9), INK, 2.0)


## Flying wau (kite).
func draw_wau(e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var c := p + Vector2(20, 18)
	var d: int = e["dir"]
	# tail
	var tail := PackedVector2Array()
	for i in 8:
		tail.append(c + Vector2(-d * i * 4.0 + sin(t * 6.0 + i * 0.8) * 3.0, 20.0 + i * 5.0))
	draw_polyline(tail, Color("e0793a"), 2.5)
	for i in range(2, 8, 2):
		draw_circle(tail[i], 3.0, RED)
	# kite body: red top, yellow bottom
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -24), c + Vector2(20, 0), c + Vector2(-20, 0)]), RED)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-20, 0), c + Vector2(20, 0), c + Vector2(0, 24)]), GOLD)
	draw_line(c + Vector2(0, -24), c + Vector2(0, 24), INK, 2.0)
	draw_line(c + Vector2(-20, 0), c + Vector2(20, 0), INK, 2.0)
	draw_polyline(PackedVector2Array([c + Vector2(0, -24), c + Vector2(20, 0), c + Vector2(0, 24), c + Vector2(-20, 0), c + Vector2(0, -24)]), INK, 2.5)
	draw_eyes_angry(c + Vector2(0, -3), d, 5.0, 3.4)


# -------------------------------------------------------------- player ---

func draw_hazards() -> void:
	var kind := str(th()["hazard"])
	var x0 := maxi(0, floori(cam_x / T) - 1)
	var x1 := mini(W - 1, floori((cam_x + SCREEN_W) / T) + 1)
	var top := GROUND_Y * T + 16.0
	for cx in range(x0, x1 + 1):
		if not hazard_cols.has(cx):
			continue
		var r := Rect2(cx * T, top, T, H * T - top + 40.0)
		var left_open := not hazard_cols.has(cx - 1)
		var right_open := not hazard_cols.has(cx + 1)
		match kind:
			"hole":
				draw_rect(r, Color("0d0d12"))
				draw_rect(Rect2(r.position, Vector2(T, 10)), Color("23232b"))
				for k in 4:
					var ya := r.position.y + 24.0 + k * 20.0
					draw_rect(Rect2(r.position.x, ya, T, 3), Color(0.15, 0.14, 0.2, 0.7))
				# road hole edge: broken asphalt with hazard stripes
				if (cx % 2) == 0:
					draw_rect(Rect2(r.position.x, top - 16.0, T, 6), Color("f2c53a"))
				else:
					draw_rect(Rect2(r.position.x, top - 16.0, T, 6), Color("2a2a2e"))
			"clay":
				draw_rect(r, Color("6a3f26"))
				var wobc := sin(t * 1.3 + cx * 0.8) * 2.5
				draw_rect(Rect2(r.position.x, top + wobc, T, 14), Color("a8623a"))
				draw_rect(Rect2(r.position.x, top + wobc, T, 4), Color("d08a58"))
				for k in 3:
					draw_line(Vector2(r.position.x + 6.0 + k * 14.0, top + 22.0), Vector2(r.position.x + 12.0 + k * 14.0, top + 44.0 + k * 4.0), Color("4a2a18"), 2.0)
				var cph := fposmod(t * 0.5 + hash01(cx * 7) * 3.0, 1.8)
				if cph < 0.6:
					draw_circle(Vector2(r.position.x + 18.0, top + 4.0 - cph * 16.0), 4.5 * (1.0 - cph), Color("c07a4a"))
			"tar":
				draw_rect(r, Color("111014"))
				var wob := sin(t * 1.6 + cx * 0.9) * 3.0
				draw_rect(Rect2(r.position.x, top + wob, T, 10), Color("2a272c"))
				draw_rect(Rect2(r.position.x, top + wob, T, 3), Color("55505a"))
				for b in 2:
					var bph := fposmod(t * 0.6 + hash01(cx * 5 + b) * 3.0, 1.6)
					if bph < 0.5:
						draw_circle(Vector2(r.position.x + 10.0 + b * 24.0, top + 4.0 - bph * 18.0), 4.0 * (1.0 - bph), Color("3a363e"))
			_:
				var deep := Color("1c5f8a") if kind == "river" else Color("12608e")
				var mid := Color("2f86b0") if kind == "river" else Color("2a9ac4")
				if kind == "river":
					deep = Color("3a6a48")
					mid = Color("5a8a5c")
				draw_rect(r, deep)
				var wob2 := sin(t * 2.4 + cx * 0.7) * 3.0
				draw_rect(Rect2(r.position.x, top + wob2, T, 22), mid)
				draw_rect(Rect2(r.position.x, top + wob2, T, 3), Color(1, 1, 1, 0.55))
				var crest := sin(t * 3.0 + cx * 1.3) * 4.0
				draw_line(Vector2(r.position.x, top + 10.0 + crest), Vector2(r.end.x, top + 10.0 - crest), Color(1, 1, 1, 0.3), 2.0)
				for k in 3:
					var ya2 := top + 30.0 + k * 14.0
					draw_line(Vector2(r.position.x + 4.0, ya2), Vector2(r.end.x - 4.0, ya2 + sin(t * 2.0 + k + cx) * 2.0), Color(1, 1, 1, 0.12), 2.0)
		if left_open:
			draw_rect(Rect2(r.position.x, r.position.y - 16.0, 3, H * T), Color(0, 0, 0, 0.35))
		if right_open:
			draw_rect(Rect2(r.end.x - 3, r.position.y - 16.0, 3, H * T), Color(0, 0, 0, 0.35))


func draw_roti_weapons() -> void:
	for th_r in thrown:
		draw_roti(th_r["p"], 15.0, th_r["rot"])
	if scoop_t > 0.0:
		var k := 1.0 - scoop_t / SWING_TIME
		var fx := p_pos.x + PLAYER_SIZE.x * 0.5
		var cy := p_pos.y + PLAYER_SIZE.y * 0.42
		var f := float(p_face)
		var a0 := -1.7
		var a1 := 1.0
		var ang := lerpf(a0, a1, k)
		var tip := Vector2(fx, cy) + Vector2(cos(ang) * f, sin(ang)) * 72.0
		var mid := Vector2(fx, cy) + Vector2(cos(ang) * f, sin(ang)) * 38.0
		draw_arc(Vector2(fx, cy), 76.0, (a0 if f > 0 else PI - a1), (a1 if f > 0 else PI - a0), 16, Color(1, 0.92, 0.6, 0.5 * (1.0 - k)), 14.0)
		draw_line(Vector2(fx, cy) + Vector2(cos(ang) * f, sin(ang)) * 10.0, tip, Color("6a4a28"), 7.0)
		draw_circle(tip, 17.0, Color("c0c4cc"))
		draw_circle(tip, 17.0, Color("7a7e88"), false, 3.0)
		draw_circle(mid, 4.0, Color("efc472"))


func draw_player() -> void:
	if invuln > 0.0 and state == "play" and int(t * 20.0) % 2 == 0:
		return
	var mid := p_pos + PLAYER_SIZE * 0.5
	var head := p_pos + Vector2(PLAYER_SIZE.x * 0.5, 6)
	var moving := p_on_floor and absf(p_vel.x) > 10.0
	# sambal pedas: speed lines behind, steam from the ears
	if speed_t > 0.0:
		for i in 3:
			var o := float(i) * 10.0
			draw_line(mid + Vector2(-p_face * (22.0 + o), -12.0 + o), mid + Vector2(-p_face * (38.0 + o * 1.4), -12.0 + o), Color(1, 0.5, 0.15, 0.6), 3.0)
		for i in 3:
			var ph := fposmod(t * 1.8 + i * 0.33, 1.0)
			draw_circle(head + Vector2((i - 1) * 16.0, -ph * 28.0), 3.0 + ph * 5.0, Color(1, 1, 1, (1.0 - ph) * 0.7))
	if shield:
		draw_circle(mid, 36.0, Color(1, 0.78, 0.35, 0.2))
		draw_arc(mid, 36.0, 0, TAU, 32, Color(GOLD.r, GOLD.g, GOLD.b, 0.9), 3.0)
		for i in 3:
			var wx := mid.x - 14.0 + i * 14.0
			var pts := PackedVector2Array()
			for k in 6:
				pts.append(Vector2(wx + sin(t * 3.0 + i + k * 0.9) * 3.0, mid.y - 34.0 - k * 5.0))
			draw_polyline(pts, Color(1, 1, 1, 0.6), 2.0)
	if wall_t > 0.0:
		var wr := wall_rect()
		var wa := 0.25 + 0.15 * sin(t * 10.0)
		if wall_t < 1.5 and int(t * 12.0) % 2 == 0:
			wa *= 0.3
		draw_rect(wr, Color(0.6, 0.9, 1.0, wa))
		draw_rect(wr, Color(0.8, 0.95, 1.0, wa * 2.2), false, 3.0)
		for k in 4:
			var yy := wr.position.y + fposmod(t * 90.0 + k * 40.0, wr.size.y)
			draw_line(Vector2(wr.position.x, yy), Vector2(wr.end.x, yy - 14.0), Color(1, 1, 1, wa * 1.6), 2.0)
	draw_mamak(p_pos + Vector2(PLAYER_SIZE.x * 0.5, PLAYER_SIZE.y + 1), PLAYER_SCALE, float(p_face), p_anim, cur_expr(), moving, not p_on_floor)
	if magnet_t > 0.0:
		for i in 3:
			var a := t * 3.0 + i * TAU / 3.0
			draw_envelope(mid + Vector2(cos(a) * 44.0, sin(a) * 26.0), 0.55)


## The mamak uncle. Origin `o` = bottom centre of the feet, local units ~1px at sc 1.
## `ex` picks the facial expression: idle, jump, happy, hurt, dizzy, chili, smug, stars, dash.
func char_key() -> String:
	var of: Dictionary = outfit
	return "arjun" if of.is_empty() else str(of.get("sprite", ""))


## Generated 2D character art, animated in code (idle breathing, walk bob + lean, jump stretch).
## Returns false when no sprite exists for this character so the vector drawing is used instead.
const HUMAN_KEYS := ["arjun", "kak_limah", "ah_seng", "pak_samad", "mei_ling", "jasvir", "danial", "raju", "priya", "dayang", "cikgu_aina"]


## A real walk cycle from a single picture. The picture is cut at the ankles: the upper part (body and clothes)
## bobs up on each step, and the foot strip is split into a left and a right foot that take turns: one lifts and
## swings forward while the other stays planted and slides back.
func draw_char_walking(tex: Texture2D, key: String, bbr: Rect2, o: Vector2, size: float, foot_off: float, face: float, anim: float) -> void:
	var outer := xf
	var ph := anim * 2.0                       # one full cycle = two steps
	var step := sin(ph)                        # +1: right foot forward, -1: left foot forward
	var bob := absf(cos(ph)) * 0.035 * size    # body is highest mid-stride, lowest as a foot lands
	var sway := step * 0.025
	var u := size / 160.0                      # pixels per texture pixel
	# split lines inside the 160 cell (texture pixels)
	var fy: float = bbr.position.y + bbr.size.y * 0.90      # ankle line: everything below is "foot"
	var cx: float = bbr.position.x + bbr.size.x * 0.5       # centre line between the feet
	var by: float = bbr.position.y + bbr.size.y
	set_xf(outer * Transform2D(0.0, Vector2(face, 1.0), 0.0, o + Vector2(0, foot_off)))
	# body: everything above the ankles, with a bob and a small sway
	var body_off := Vector2(-size * 0.5, -size - bob)
	var b_outer := xf
	set_xf(b_outer * Transform2D(sway, Vector2.ONE, 0.0, Vector2(0.0, -bob)))
	draw_texture_rect_region(tex, Rect2(-size * 0.5, -size, size, fy * u), Rect2(0, 0, 160.0, fy))
	set_xf(b_outer)
	# feet: two halves of the foot strip. Each one lifts and swings forward in turn.
	var strip_h: float = by - fy
	for side in [0, 1]:
		var lead: float = step if side == 0 else -step                 # +1 = this foot is forward
		var swing: float = lead * 0.11 * size                           # forward / back travel
		var lift: float = maxf(0.0, cos(ph + (0.0 if side == 0 else PI)) ) * 0.05 * size    # only the foot that is moving up
		var sx0: float = bbr.position.x if side == 0 else cx
		var sw: float = (cx - bbr.position.x) if side == 0 else (bbr.position.x + bbr.size.x - cx)
		var dst := Rect2(-size * 0.5 + sx0 * u + swing, -size + fy * u - lift, sw * u, strip_h * u)
		draw_texture_rect_region(tex, dst, Rect2(sx0, fy, sw, strip_h))
	set_xf(outer)


## Plays a 4-frame side-view walk strip. The frame follows the distance walked (anim), so the feet plant instead of
## sliding, and the body gets a small bounce on each footfall.
func draw_walk_strip(wtex: Texture2D, wkey: String, o: Vector2, size: float, face: float, anim: float) -> void:
	var wbb: Rect2 = SPRITE_BB.get(wkey, Rect2(0, 0, 160, 160))
	var dist: float = walk_dist / 52.0                 # one new pose every 52 px walked: the feet plant, they don't slide
	var fr := int(floor(dist)) % 4                      # heel-strike, passing, heel-strike, passing
	var step_phase := fposmod(dist, 1.0)
	var bounce := sin(step_phase * PI) * 0.022 * size   # a small rise between footfalls
	# scale so this strip's figure is as tall as the standing sprite
	var h2: float = size
	var foot_pad: float = (160.0 - (wbb.position.y + wbb.size.y)) / 160.0 * h2
	var outer := xf
	set_xf(outer * Transform2D(0.0, Vector2(face, 1.0), 0.0, o + Vector2(0, foot_pad - bounce)))
	var wc := float(wtex.get_height())
	draw_texture_rect_region(wtex, Rect2(-h2 * 0.5, -h2, h2, h2), Rect2(fr * wc, 0, wc, wc))
	set_xf(outer)


## The face crop of a character sprite: a square around the head and shoulders, taken from the figure's real
## bounding box so it works for every character whatever their proportions. Returns false if there is no sprite.
func draw_face_portrait(key: String, rc: Rect2, flip := false, tint := Color.WHITE) -> bool:
	var ftex := animal_sprite(key + "_face")
	var src := Rect2(0, 0, 256, 256)
	var tex := ftex
	if tex == null:
		tex = animal_sprite(key)
		if tex == null:
			return false
		var bbr: Rect2 = SPRITE_BB.get(key, Rect2(0, 0, 160, 160))
		var side: float = bbr.size.y * 0.30
		src = Rect2(bbr.position.x + bbr.size.x * 0.5 - side * 0.5, bbr.position.y - side * 0.04, side, side)
	if flip:
		var outer := xf
		set_xf(outer * Transform2D(0.0, Vector2(-1.0, 1.0), 0.0, Vector2(rc.position.x * 2.0 + rc.size.x, 0.0)))
		draw_texture_rect_region(tex, rc, src, tint)
		set_xf(outer)
	else:
		draw_texture_rect_region(tex, rc, src, tint)
	return true


func draw_char_sprite(o: Vector2, sc: float, face: float, anim: float, ex: String, moving: bool, air: bool, bust: bool) -> bool:
	var key := char_key()
	if key == "":
		return false
	var tex := animal_sprite(key)
	if tex == null:
		return false
	var bbr: Rect2 = SPRITE_BB.get(key, Rect2(0, 0, 160, 160))
	var want: float = float(CHAR_HEIGHT_PX.get(key, 110.0)) * (sc / PLAYER_SCALE)   # pixels of visible character
	var h: float = want * 160.0 / bbr.size.y                                       # whole 160 cell, scaled so the figure is `want` tall
	var bob := 0.0
	var lean := 0.0
	var sx := 1.0
	var sy := 1.0
	if air:
		sy = 1.07; sx = 0.94
		lean = 0.06
	elif moving:
		var ph := anim * 2.0
		bob = absf(sin(ph)) * 0.05 * h
		lean = sin(ph) * 0.07
		sy = 1.0 + sin(ph * 2.0) * 0.025
		sx = 1.0 - sin(ph * 2.0) * 0.025
	else:
		var br := sin(t * 2.2)
		sy = 1.0 + br * 0.012
		sx = 1.0 - br * 0.008
		var cyc := fposmod(t + float(key.hash() % 7), 9.0)
		if cyc < 0.5:
			bob = absf(sin(cyc / 0.5 * PI)) * 0.04 * h      # an occasional little hop
		lean = sin(t * 1.3) * 0.015
	if ex == "hurt" or ex == "dizzy":
		lean = sin(t * 18.0) * 0.08
	var size := h
	var outer := xf
	var foot_off: float = (160.0 - (bbr.position.y + bbr.size.y)) / 160.0 * size   # padding under the feet
	if moving and not air and not bust:
		var wtex := animal_sprite(key + "_walk8")
		if wtex != null:
			draw_walk_strip(wtex, key + "_walk8", o, size, face, anim)
			return true
	set_xf(outer * Transform2D(lean * face, Vector2(face * sx, sy), 0.0, o + Vector2(0, -bob + foot_off)))
	var cell := Vector2(float(tex.get_height()), float(tex.get_height()))
	if bust:
		# head and shoulders only, centred on the figure
		var head_h: float = bbr.size.y * 0.5
		draw_texture_rect_region(tex, Rect2(-size * 0.5, -size * 0.985, size, size * 0.5), Rect2(0, 0, cell.x, cell.y * 0.5))
	else:
		draw_texture_rect_region(tex, Rect2(-size * 0.5, -size, size, size), Rect2(0, 0, cell.x, cell.y))
	set_xf(outer)
	return true


func draw_mamak(o: Vector2, sc: float, face: float, anim: float, ex: String, moving: bool, air: bool, front := false, arms := true) -> void:
	if draw_char_sprite(o, sc, face, anim, ex, moving, air, bust_only):
		return
	var outer := xf
	set_xf(outer * Transform2D(0.0, Vector2(face * sc, sc), 0.0, o))
	var of: Dictionary = outfit
	var hero := of.is_empty()
	var skin := Color(str(of.get("skin", "9a6238" if hero else "c98f5c")))
	var skin_d := skin.darkened(0.2)
	var shirt := Color(str(of.get("shirt", "f4efe2" if hero else "2e8b82")))
	var shirt_l := shirt.lightened(0.3)
	var jeans := Color(str(of.get("pants", "3a4a68")))
	var hair_col := Color(str(of.get("hair", "14110f" if hero else "1c1714")))
	var hair_kind := str(of.get("style", "short"))
	var idle := not moving and not air
	var sw := 0.0
	if air:
		sw = 5.0
	elif moving:
		sw = sin(anim * 2.0) * 6.0
	# gentle life: breathing, plus an occasional wave / stretch while standing still
	var breathe := sin(t * 2.2) * 0.8 if idle else 0.0
	var cyc := fposmod(t, 9.0)
	var wave := idle and cyc < 1.4 and ex != "dizzy" and ex != "hurt"
	var look := idle and cyc > 4.0 and cyc < 5.2     # glances around
	var bob := absf(sin(anim * 2.0)) * 1.5 if moving else 0.0
	# legs + sneakers
	if not bust_only and hero:
		# bare legs, leather sandals and a checked lungi folded at the waist
		draw_rect(Rect2(-6.5 + sw * 0.6, -14, 5.5, 12), skin_d)
		draw_rect(Rect2(1.0 - sw * 0.6, -14, 5.5, 12), skin)
		draw_rect(Rect2(-9 + sw, -3.5, 10, 3.5), Color("6a4226"))
		draw_rect(Rect2(-1 - sw, -3.5, 10, 3.5), Color("6a4226"))
		var lsw := sin(t * 2.0) * 0.6 if idle else sw * 0.2
		var lungi := PackedVector2Array([Vector2(-11, -26), Vector2(11, -26), Vector2(13 + lsw, -9), Vector2(-13 + lsw, -9)])
		draw_colored_polygon(lungi, Color("2a5a9a"))
		for lk in 4:
			draw_line(Vector2(-9.0 + lk * 6.0, -25), Vector2(-10.5 + lk * 6.0 + lsw, -10), Color("7ab0e8"), 1.4)
		for lk in 2:
			draw_line(Vector2(-12, -22.0 + lk * 6.0), Vector2(12 + lsw, -22.0 + lk * 6.0), Color("e8f0ff"), 1.2)
		draw_rect(Rect2(-13 + lsw, -10.5, 26, 2.5), Color("e6c34a"))
	elif not bust_only:
		draw_rect(Rect2(-7 + sw * 0.6, -22, 6.5, 19), jeans.darkened(0.15))
		draw_rect(Rect2(0.5 - sw * 0.6, -22, 6.5, 19), jeans)
		draw_rect(Rect2(-9 + sw, -5, 10, 5), Color("f4f1ea"))
		draw_rect(Rect2(-9 + sw, -1.5, 10, 1.5), Color("c8372d"))
		draw_rect(Rect2(-1 - sw, -5, 10, 5), Color("f4f1ea"))
		draw_rect(Rect2(-1 - sw, -1.5, 10, 1.5), Color("c8372d"))
	# batik shirt with a plain belt line
	var ty := -42.0 + breathe - bob
	draw_rect(Rect2(-10.5, ty, 21, (16.0 if bust_only else 22.0 - breathe + bob)), shirt)
	if not bust_only:
		draw_rect(Rect2(-10.5, ty + 19 - breathe + bob, 21, 3), jeans.darkened(0.3))
	for row in (0 if hero else 2):
		for k in 3:
			var cx := -6.0 + k * 6.0 + (3.0 if row == 1 else 0.0)
			var cy := ty + 6.0 + row * 7.0
			draw_colored_polygon(PackedVector2Array([Vector2(cx, cy - 2.2), Vector2(cx + 2.2, cy), Vector2(cx, cy + 2.2), Vector2(cx - 2.2, cy)]), shirt_l)
	var skirt := str(of.get("skirt", ""))
	if skirt != "" and not bust_only:
		var sk_col := Color(skirt)
		var sway := sin(t * 2.0) * 0.8 if idle else sw * 0.25
		draw_colored_polygon(PackedVector2Array([Vector2(-10.5, ty + 17), Vector2(10.5, ty + 17), Vector2(14 + sway, -4), Vector2(-14 + sway, -4)]), sk_col)
		draw_line(Vector2(-3, ty + 18), Vector2(-5 + sway, -5), sk_col.darkened(0.25), 1.5)
		draw_line(Vector2(4, ty + 18), Vector2(6 + sway, -5), sk_col.darkened(0.25), 1.5)
		draw_rect(Rect2(-14 + sway, -6, 28, 2.5), sk_col.lightened(0.25))
		draw_rect(Rect2(-6 + sw, -4, 5, 4), Color("f4f1ea"))
		draw_rect(Rect2(1 - sw, -4, 5, 4), Color("f4f1ea"))
	draw_colored_polygon(PackedVector2Array([Vector2(-4, ty), Vector2(0, ty + 5), Vector2(4, ty)]), skin_d)
	if hero:
		# red-and-white mamak towel over the shoulder, shirt pocket
		draw_rect(Rect2(3.5, ty - 1.0, 7.0, 17.0), Color("c8372d"))
		for tk in 3:
			draw_line(Vector2(3.5, ty + 2.0 + tk * 5.0), Vector2(10.5, ty + 2.0 + tk * 5.0), Color.WHITE, 1.4)
		draw_rect(Rect2(-8, ty + 5.0, 5, 5), Color("d8d0bc"), false, 1.0)
	if of.get("extra", "") == "sash":
		draw_line(Vector2(-10, ty + 1), Vector2(10, ty + 18), Color("e6c34a"), 3.0)
	# arms
	if arms and not bust_only:
		var sh_l := Vector2(-10, ty + 4)
		var sh_r := Vector2(10, ty + 4)
		var lh := Vector2(-13.0 - sw * 0.15, ty + 19.0 + sw * 0.6)
		var rh := Vector2(13.0 + sw * 0.15, ty + 19.0 - sw * 0.6)
		if air:
			lh = Vector2(-15.0, ty - 6.0)
			rh = Vector2(15.0, ty - 6.0)
		elif wave:
			rh = Vector2(15.0 + sin(t * 12.0) * 3.0, ty - 12.0)
		draw_line(sh_l, lh, skin_d, 5.0)
		draw_line(sh_r, rh, skin, 5.0)
		draw_line(sh_l, sh_l.lerp(lh, 0.4), shirt, 6.0)
		draw_line(sh_r, sh_r.lerp(rh, 0.4), shirt, 6.0)
		draw_circle(lh, 3.0, skin_d)
		draw_circle(rh, 3.0, skin)
	# neck + head
	var hc := Vector2(0, -51.0 + breathe - bob)
	draw_rect(Rect2(-3, ty - 3, 6, 5), skin_d)
	draw_circle(hc + Vector2(-9.2, 1.0), 3.0, skin)
	draw_circle(hc + Vector2(9.2, 1.0), 3.0, skin)
	draw_circle(hc, 9.8, skin)
	draw_arc(hc, 9.8, 0, TAU, 28, skin_d, 1.0)
	var hb := sin(anim * 2.0) * 0.8 if moving else 0.0
	if hair_kind == "tudung":
		draw_circle(hc + Vector2(0, -1), 12.6, hair_col)
		draw_colored_polygon(PackedVector2Array([hc + Vector2(-12, 0), hc + Vector2(12, 0), hc + Vector2(11, 16), hc + Vector2(0, 19), hc + Vector2(-11, 16)]), hair_col)
		draw_circle(hc, 8.6, skin)
		draw_arc(hc, 8.6, 0, TAU, 24, skin_d, 1.0)
		draw_arc(hc + Vector2(0, -2), 9.6, PI + 0.3, TAU - 0.3, 10, hair_col.darkened(0.25), 2.4)
	elif hair_kind == "long":
		draw_rect(Rect2(hc + Vector2(-12.5, -3), Vector2(5, 24)), hair_col)
		draw_rect(Rect2(hc + Vector2(7.5, -3), Vector2(5, 24)), hair_col)
		var lp := PackedVector2Array()
		for i in 15:
			var a3 := PI + PI * float(i) / 14.0
			lp.append(hc + Vector2(cos(a3) * 11.6, sin(a3) * 11.2))
		lp.append(hc + Vector2(8.5, -2.0))
		lp.append(hc + Vector2(0.0, -6.5))
		lp.append(hc + Vector2(-8.5, -2.0))
		draw_colored_polygon(lp, hair_col)
	elif hair_kind == "bun":
		draw_circle(hc + Vector2(0, -13), 5.5, hair_col)
		var bp := PackedVector2Array()
		for i in 15:
			var a4 := PI + PI * float(i) / 14.0
			bp.append(hc + Vector2(cos(a4) * 10.8, sin(a4) * 10.4))
		bp.append(hc + Vector2(8.0, -3.0))
		bp.append(hc + Vector2(-8.0, -3.0))
		draw_colored_polygon(bp, hair_col)
	elif hair_kind == "turban":
		draw_circle(hc + Vector2(0, -6), 11.6, hair_col)
		draw_circle(hc + Vector2(0, -13), 6.5, hair_col.lightened(0.1))
		draw_arc(hc + Vector2(0, -6), 11.6, PI + 0.2, TAU - 0.2, 12, hair_col.darkened(0.3), 1.6)
		draw_arc(hc + Vector2(0, -9), 9.0, PI + 0.3, TAU - 0.3, 12, hair_col.darkened(0.3), 1.4)
		draw_rect(Rect2(hc + Vector2(-10, -4), Vector2(20, 3)), hair_col.darkened(0.2))
	elif hair_kind == "songkok":
		draw_rect(Rect2(hc + Vector2(-9.5, -15), Vector2(19, 10)), Color("1c1714"))
		draw_rect(Rect2(hc + Vector2(-9.5, -15), Vector2(19, 3)), Color("3a302a"))
		draw_rect(Rect2(hc + Vector2(-9.5, -7), Vector2(19, 2)), Color("e6c34a"))
	elif hair_kind == "cap":
		var cp := PackedVector2Array()
		for i in 15:
			var a2 := PI + PI * float(i) / 14.0
			cp.append(hc + Vector2(cos(a2) * 10.8, sin(a2) * 10.0 - 1.0))
		draw_colored_polygon(cp, hair_col)
		draw_rect(Rect2(hc + Vector2(-1, -4), Vector2(14, 3.5)), hair_col.darkened(0.25))
	else:
		var hair := PackedVector2Array()
		for i in 15:
			var a := PI + PI * float(i) / 14.0
			hair.append(hc + Vector2(cos(a) * 10.8, sin(a) * 10.6 + hb))
		hair.append(hc + Vector2(10.0, -2.5))
		hair.append(hc + Vector2(5.0, -6.0 + hb))
		hair.append(hc + Vector2(-1.0, -4.0))
		hair.append(hc + Vector2(-6.0, -6.5 + hb))
		hair.append(hc + Vector2(-10.0, -2.5))
		draw_colored_polygon(hair, hair_col)
		draw_arc(hc + Vector2(2, -5), 6.0, PI + 0.4, TAU - 0.3, 8, hair_col.lightened(0.15), 1.4)
	var gl := 1.5 if look else 0.0
	var fx2 := (0.0 if front else 2.8) + gl * sin(t * 3.0)
	draw_face(ex, fx2, hc)
	if hero:
		draw_colored_polygon(PackedVector2Array([hc + Vector2(fx2 - 6.0, 3.0), hc + Vector2(fx2 - 2.0, 1.6), hc + Vector2(fx2, 2.4), hc + Vector2(fx2 + 2.0, 1.6), hc + Vector2(fx2 + 6.0, 3.0), hc + Vector2(fx2 + 3.0, 4.8), hc + Vector2(fx2, 3.8), hc + Vector2(fx2 - 3.0, 4.8)]), Color("0e0b0a"))
		draw_line(hc + Vector2(fx2, -9.0), hc + Vector2(fx2, -5.0), Color("d9261c"), 2.2)
		draw_circle(hc + Vector2(fx2, -3.8), 1.3, Color("d9261c"))
	match str(of.get("extra", "")):
		"bindi":
			draw_circle(hc + Vector2(fx2, -5.2), 1.5, Color("c8372d"))
		"glasses":
			for gx in [-3.4, 3.4]:
				draw_arc(hc + Vector2(fx2 + gx, -1.0), 3.2, 0, TAU, 12, Color("23324a"), 1.2)
			draw_line(hc + Vector2(fx2 - 0.2, -1.0), hc + Vector2(fx2 + 0.2, -1.0), Color("23324a"), 1.2)
		"beard":
			draw_arc(hc + Vector2(fx2, 2.0), 7.6, 0.3, PI - 0.3, 12, Color("2a2420"), 3.5)
			draw_rect(Rect2(hc + Vector2(fx2 - 4.0, 3.2), Vector2(8, 1.8)), Color("2a2420"))
		"kids":
			draw_circle(hc + Vector2(fx2 - 6.0, 3.5), 1.6, Color(1, 0.5, 0.5, 0.5))
			draw_circle(hc + Vector2(fx2 + 6.0, 3.5), 1.6, Color(1, 0.5, 0.5, 0.5))
	set_xf(outer)


func draw_face(ex: String, fx: float, hc: Vector2) -> void:
	var ey := hc.y - 1.0
	var e1 := Vector2(hc.x + fx - 3.4, ey)
	var e2 := Vector2(hc.x + fx + 3.4, ey)
	var blink := fposmod(t, 3.4) < 0.12
	var dark := Color("5a1f1a")
	var eye_kind := "open"
	var brow := 0
	var mouth_kind := "smile"
	match ex:
		"happy":
			eye_kind = "happy"
			mouth_kind = "grin"
		"jump":
			eye_kind = "wide"
			brow = 1
			mouth_kind = "o"
		"dash":
			brow = 2
			mouth_kind = "flat"
		"chili":
			eye_kind = "wide"
			brow = 2
			mouth_kind = "yell"
		"smug":
			eye_kind = "lid"
			brow = 3
			mouth_kind = "smirk"
		"stars":
			eye_kind = "star"
			mouth_kind = "grin"
		"hurt":
			eye_kind = "ouch"
			mouth_kind = "wobble"
		"dizzy":
			eye_kind = "x"
			mouth_kind = "tongue"
		_:
			if blink:
				eye_kind = "blink"
	if ex == "chili":
		draw_circle(hc, 8.6, Color(1, 0.2, 0.1, 0.5))
	# nose
	draw_circle(Vector2(hc.x + fx, hc.y + 1.6), 1.7, SKIN_D)
	# eyes
	for ev in [e1, e2]:
		var ep: Vector2 = ev
		var inner := ep.x - (hc.x + fx)
		match eye_kind:
			"open":
				draw_circle(ep, 2.4, Color.WHITE)
				draw_circle(ep + Vector2(0.6, 0.2), 1.2, INK)
			"wide":
				draw_circle(ep, 3.0, Color.WHITE)
				draw_circle(ep + Vector2(0.6, 0.2), 1.5, INK)
			"blink":
				draw_line(ep + Vector2(-2, 0), ep + Vector2(2, 0), INK, 1.5)
			"happy":
				draw_arc(ep + Vector2(0, 1.2), 2.4, PI, TAU, 8, INK, 1.7)
				draw_circle(ep + Vector2(signf(inner) * 1.8, 4.0), 1.8, Color(1, 0.45, 0.45, 0.55))
			"lid":
				draw_circle(ep, 2.4, Color.WHITE)
				draw_circle(ep + Vector2(0.8, 0.8), 1.2, INK)
				draw_rect(Rect2(ep.x - 2.6, ep.y - 2.8, 5.2, 2.7), SKIN)
				draw_line(ep + Vector2(-2.6, -0.1), ep + Vector2(2.6, -0.1), INK, 1.3)
			"star":
				draw_colored_polygon(star_pts(ep, 3.8), GOLD)
				draw_polyline(star_pts(ep, 3.8), Color("a8741a"), 0.8)
			"ouch":
				var sgn := 1.0 if inner < 0.0 else -1.0
				draw_polyline(PackedVector2Array([ep + Vector2(sgn * -2.0, -2.4), ep + Vector2(sgn * 1.6, 0), ep + Vector2(sgn * -2.0, 2.4)]), INK, 1.6)
			"x":
				draw_line(ep + Vector2(-2, -2), ep + Vector2(2, 2), INK, 1.6)
				draw_line(ep + Vector2(-2, 2), ep + Vector2(2, -2), INK, 1.6)
	# eyebrows
	for sv in [-1.0, 1.0]:
		var side: float = sv
		var bc := Vector2(hc.x + fx + side * 3.4, ey - 3.8)
		match brow:
			0:
				draw_line(bc + Vector2(-2.2, 0.2), bc + Vector2(2.2, -0.2), INK, 1.3)
			1:
				draw_line(bc + Vector2(-2.2, -1.0), bc + Vector2(2.2, -1.6), INK, 1.3)
			2:
				draw_line(bc + Vector2(side * 2.6, -1.6), bc + Vector2(-side * 2.6, 1.2), INK, 1.7)
			3:
				if side > 0.0:
					draw_line(bc + Vector2(-2.2, 0.4), bc + Vector2(2.2, -2.4), INK, 1.3)
				else:
					draw_line(bc + Vector2(-2.2, 0.4), bc + Vector2(2.2, 0.4), INK, 1.3)
	var mc := Vector2(hc.x + fx, hc.y + 3.6)
	# mouth
	var m := Vector2(hc.x + fx, hc.y + 5.8)
	match mouth_kind:
		"smile":
			draw_arc(m + Vector2(0, -0.6), 2.4, 0.25, PI - 0.25, 8, dark, 1.3)
		"grin":
			var pts := PackedVector2Array()
			for i in 9:
				var a := PI * float(i) / 8.0
				pts.append(m + Vector2(cos(a) * 3.4, sin(a) * 3.0 - 0.6))
			draw_colored_polygon(pts, dark)
			draw_circle(m + Vector2(0, 1.6), 1.3, Color("e0697a"))
		"o":
			draw_colored_polygon(ellipse_pts(m + Vector2(0, 0.6), 1.8, 2.3), dark)
		"flat":
			draw_line(m + Vector2(-2.4, 0.4), m + Vector2(2.4, 0.4), dark, 1.5)
		"yell":
			draw_colored_polygon(ellipse_pts(m + Vector2(0, 0.8), 3.2, 2.8), dark)
			draw_colored_polygon(ellipse_pts(m + Vector2(0, 1.8), 1.8, 1.0), Color("e0697a"))
		"smirk":
			draw_polyline(PackedVector2Array([m + Vector2(-2.4, 0.6), m + Vector2(0, 1.2), m + Vector2(2.6, -0.8)]), dark, 1.4)
		"wobble":
			draw_polyline(PackedVector2Array([m + Vector2(-3, 0.8), m + Vector2(-1.5, -0.4), m + Vector2(0, 0.8), m + Vector2(1.5, -0.4), m + Vector2(3, 0.8)]), dark, 1.3)
		"tongue":
			draw_colored_polygon(ellipse_pts(m + Vector2(0, 0.4), 2.2, 1.8), dark)
			draw_rect(Rect2(m.x - 1.2, m.y + 0.8, 2.4, 3.6), Color("e0697a"))
	# extras
	if ex == "hurt":
		draw_colored_polygon(PackedVector2Array([hc + Vector2(9.5, -6), hc + Vector2(11.5, -2), hc + Vector2(7.5, -2)]), Color("6bc3ff"))
		draw_circle(hc + Vector2(9.5, -1.2), 2.2, Color("6bc3ff"))
	if ex == "dizzy":
		for i in 3:
			var a2 := t * 5.0 + float(i) * 2.1
			draw_colored_polygon(star_pts(hc + Vector2(cos(a2) * 12.0, -9.0 + sin(a2) * 3.0), 2.6), GOLD)


# ----------------------------------------------------------------- HUD ---

const UI_NAVY := Color("16213e")
const UI_NAVY_L := Color("22335c")
const UI_TEAL := Color("2ec4b6")
const UI_GREEN := Color("5ee05a")
const UI_YELLOW := Color("ffd23a")


## A parallelogram (slanted) polygon, the shape used for the bars in the reference UI.
func slant(rc: Rect2, sk: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(rc.position.x + sk, rc.position.y), Vector2(rc.end.x + sk, rc.position.y), Vector2(rc.end.x - sk, rc.end.y), Vector2(rc.position.x - sk, rc.end.y)])


func hex_pts(c: Vector2, rad: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in 6:
		var a := -PI * 0.5 + k * TAU / 6.0
		pts.append(c + Vector2(cos(a), sin(a)) * rad)
	return pts


func ui_bar(rc: Rect2, frac: float, fill: Color, segments: int, label := "") -> void:
	var sk := rc.size.y * 0.55
	draw_colored_polygon(slant(rc.grow(4), sk), Color("0b1226"))
	draw_colored_polygon(slant(rc, sk), Color(0.05, 0.08, 0.16, 0.95))
	var f := clampf(frac, 0.0, 1.0)
	if f > 0.0:
		var fr := Rect2(rc.position.x, rc.position.y, rc.size.x * f, rc.size.y)
		draw_colored_polygon(slant(fr, sk), fill)
		draw_colored_polygon(slant(Rect2(fr.position.x, fr.position.y, fr.size.x, fr.size.y * 0.38), sk * 0.4), fill.lightened(0.35))
	for i in range(1, segments):
		var sx := rc.position.x + rc.size.x * float(i) / float(segments)
		draw_line(Vector2(sx + sk * 0.5, rc.position.y), Vector2(sx - sk * 0.5, rc.end.y), Color(0, 0, 0, 0.55), 2.0)
	draw_polyline(slant(rc, sk) + PackedVector2Array([slant(rc, sk)[0]]), Color("dfe8ff"), 2.0)
	if label != "":
		txt_sp(label, Vector2(rc.position.x, rc.end.y - rc.size.y * 0.2), int(rc.size.y * 0.7), Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, rc.size.x, false)


## A key hint pill, right-aligned to `right_x`. Its width comes from the label, so text never
## runs over the key circle or the neighbouring pill.
func ui_chip(right_x: float, y: float, key: String, label: String, ready := true) -> void:
	var tw := text_w(label, 18)
	var kw := maxf(28.0, text_w(key, 16) + 12.0)
	var w := 12.0 + kw + 10.0 + tw + 16.0
	var rc := Rect2(right_x - w, y - 18.0, w, 36.0)
	rbox(rc, Color(0.07, 0.11, 0.22, 0.92), Color("0b1226"), 18, 2)
	var col := UI_TEAL if ready else Color(0.5, 0.55, 0.62)
	var badge_r := Rect2(rc.position.x + 10.0, y - 13.0, kw, 26.0)
	rbox(badge_r, col, Color("0b1226"), 13, 2)
	txt_core(key, Vector2(badge_r.position.x, y + 6.0), 16, UI_NAVY, HORIZONTAL_ALIGNMENT_CENTER, kw, false, false)
	txt_core(label, Vector2(badge_r.end.x + 10.0, y + 7.0), 18, Color.WHITE if ready else Color(1, 1, 1, 0.45), HORIZONTAL_ALIGNMENT_LEFT, -1.0, false, false)


func draw_play_hud() -> void:
	# left: hero portrait in a ring, name plate, slanted lives bar, score diamond
	var pc := Vector2(70, 70)
	draw_circle(pc, 58.0, Color("0b1226"))
	draw_circle(pc, 54.0, UI_NAVY_L)
	draw_circle(pc, 54.0, UI_TEAL, false, 5.0)
	draw_circle(pc, 62.0, Color(UI_TEAL.r, UI_TEAL.g, UI_TEAL.b, 0.25), false, 3.0)
	if not draw_face_portrait("arjun", Rect2(pc.x - 48.0, pc.y - 48.0, 96.0, 96.0)):
		bust_only = true
		outfit = {}
		draw_mamak(Vector2(pc.x, pc.y + 98.0), 1.9, 1.0, 0.0, "happy" if invuln > 0.0 else "idle", false, false, true)
		bust_only = false
	draw_arc(pc, 58.0, 0, TAU, 40, Color("0b1226"), 8.0)
	draw_arc(pc, 54.0, 0, TAU, 40, UI_TEAL, 5.0)
	draw_circle(pc + Vector2(44, 44), 17.0, Color("0b1226"))
	draw_circle(pc + Vector2(44, 44), 15.0, Color("c8372d"))
	txt_sp("%d" % maxi(lives, 0), Vector2(pc.x + 29.0, pc.y + 51.0), 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 30.0, false)
	var bar := Rect2(150, 32, 330, 24)
	ui_bar(bar, float(maxi(lives, 0)) / 5.0, UI_GREEN, 5)
	txt_sp("ARJUN", Vector2(150, 24), 18, Color("c4d4f8"))
	# score counter in a diamond plate
	draw_colored_polygon(PackedVector2Array([Vector2(150, 90), Vector2(168, 74), Vector2(186, 90), Vector2(168, 106)]), Color("0b1226"))
	draw_colored_polygon(PackedVector2Array([Vector2(154, 90), Vector2(168, 78), Vector2(182, 90), Vector2(168, 102)]), Color("e0505a"))
	var sc := Rect2(192, 74, 200, 32)
	draw_colored_polygon(slant(sc.grow(3), 12.0), Color("0b1226"))
	draw_colored_polygon(slant(sc, 12.0), UI_NAVY_L)
	txt_sp("%06d" % score, Vector2(sc.position.x, sc.end.y - 7.0), 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, sc.size.x, false)
	# food counter with a battery-like row of segments
	var food_x := 408.0
	draw_circle(Vector2(food_x + 8.0, 90.0), 10.0, Color("0b1226"))
	draw_roti(Vector2(food_x + 8.0, 90.0), 8.0, 0.0)
	for k in 5:
		var fil := (coin_count % 10) > k * 2
		draw_rect(Rect2(food_x + 26.0 + k * 16.0, 80.0, 13.0, 20.0), Color("0b1226"))
		draw_rect(Rect2(food_x + 28.0 + k * 16.0, 82.0, 9.0, 16.0), UI_YELLOW if fil else Color(0.25, 0.28, 0.2))
	# top centre: level + timer scoreboard
	var sb := Rect2(520, 8, 240, 46)
	draw_colored_polygon(slant(sb.grow(4), 16.0), Color("0b1226"))
	draw_colored_polygon(PackedVector2Array([Vector2(sb.position.x + 16, sb.position.y), Vector2(sb.position.x + 128, sb.position.y), Vector2(sb.position.x + 112, sb.end.y), Vector2(sb.position.x - 16, sb.end.y)]), Color("2a5ac8"))
	draw_colored_polygon(PackedVector2Array([Vector2(sb.position.x + 128, sb.position.y), Vector2(sb.end.x + 16, sb.position.y), Vector2(sb.end.x - 16, sb.end.y), Vector2(sb.position.x + 112, sb.end.y)]), Color("c8372d"))
	txt_sp("%d/%d" % [cur_level + 1, LEVEL_COUNT], Vector2(sb.position.x, sb.end.y - 13.0), 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 110.0, false)
	var tl := maxi(0, int(time_left))
	txt_sp("%d:%02d" % [tl / 60, tl % 60], Vector2(sb.position.x + 118.0, sb.end.y - 13.0), 24, Color.WHITE if tl > 30 else Color("ffd0d0"), HORIZONTAL_ALIGNMENT_CENTER, 122.0, false)
	txt_sp(str(levels[cur_level]["desc"]).to_upper(), Vector2(520, 76), 18, Color("e8f0ff"), HORIZONTAL_ALIGNMENT_CENTER, 240.0)
	# top right: hexagon badge for the current region + key hints
	var hc := Vector2(1222, 54)
	draw_colored_polygon(hex_pts(hc, 40.0), Color("0b1226"))
	draw_colored_polygon(hex_pts(hc, 35.0), Color("7a3ad0"))
	draw_polyline(hex_pts(hc, 35.0) + PackedVector2Array([hex_pts(hc, 35.0)[0]]), Color("e8d0ff"), 3.0)
	txt_sp("%d" % (cur_level + 1), Vector2(hc.x - 20.0, hc.y + 12.0), 34, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 40.0, false)
	ui_chip(1268.0, 128.0, clean_key_name("throw"), ("ROTI x%d" % roti_ammo) if has_throw else "LOCKED", has_throw and roti_ammo > 0)
	ui_chip(1268.0, 172.0, clean_key_name("dash"), "DASH" if dash_unlocked else "LOCKED", dash_unlocked and dash_cd <= 0.0)
	ui_chip(1268.0, 216.0, clean_key_name("scoop"), "SWING" if scoop_cd <= 0.0 else "...", scoop_cd <= 0.0)

	# active effects under the bar as round timers
	var ex := 30.0
	var ey := 166.0
	var effects := []
	if shield:
		effects.append(["TEH TARIK", 1.0, Color("ffd24a")])
	if speed_t > 0.0:
		effects.append(["SAMBAL", speed_t / 8.0, Color("ff7a5a")])
	if magnet_t > 0.0:
		effects.append(["LUCKY MONEY", magnet_t / 10.0, Color("7be0a0")])
	if wall_t > 0.0:
		effects.append(["DINDING", wall_t / 5.0, Color("9ae0ff")])
	if ghost_t > 0.0:
		effects.append(["SHIELD", ghost_t / 5.0, Color("f4f6ff")])
	if star_t > 0.0:
		effects.append(["BINTANG", star_t / 6.0, Color("ffd23a")])
	if haste_t > 0.0:
		effects.append(["RAPID", haste_t / 8.0, Color("ff9a6a")])
	for eff: Array in effects:
		var ec := Vector2(ex + 22.0, ey)
		draw_circle(ec, 22.0, Color("0b1226"))
		draw_arc(ec, 18.0, -PI * 0.5, -PI * 0.5 + TAU * clampf(float(eff[1]), 0.0, 1.0), 24, eff[2], 6.0)
		draw_circle(ec, 11.0, UI_NAVY_L)
		txt_sp(str(eff[0]), Vector2(ex + 50.0, ey + 7.0), 17, Color.WHITE)
		ex += 66.0 + str(eff[0]).length() * 9.0


func draw_hud() -> void:
<<<<<<< HEAD
	if state == "story":
		draw_story()
		return
	if state == "intro":
		draw_intro()
		return
	if state == "profiles":
		draw_profiles()
		return
	if state == "name":
		draw_name_entry()
		return
	if state == "help":
		draw_help()
		return
	draw_play_hud()

	# boss health bar
	if boss["active"] and not boss["done"]:
		var bb := Rect2(420, 126, 440, 24)
		ui_bar(bb, float(maxi(boss["hp"], 0)) / float(boss["max"]), Color("ff3f5a"), mini(int(boss["max"]), 12))
=======
	draw_rect(Rect2(0, 0, SCREEN_W, 52), WOOD_D)
	draw_rect(Rect2(0, 0, SCREEN_W, 4), Color("a86a3a"))
	draw_rect(Rect2(0, 49, SCREEN_W, 3), GOLD)
	txt("MARKAH", Vector2(30, 22), 16, Color("ffd9a0"))
	txt("%06d" % score, Vector2(30, 46), 26, Color.WHITE)
	txt("MAKANAN", Vector2(260, 22), 16, Color("ffe14a"))
	txt("x %02d" % coin_count, Vector2(260, 46), 26, Color.WHITE)
	txt("NEGERI", Vector2(500, 22), 16, Color("b8e6a0"))
	txt(str(levels[cur_level]["name"]).to_upper(), Vector2(500, 46), 26, Color.WHITE)
	txt("MASA", Vector2(800, 22), 16, Color("9ad8ff"))
	txt("%03d" % maxi(0, int(time_left)), Vector2(800, 46), 26, Color.WHITE)
	txt("NYAWA", Vector2(990, 22), 16, Color("ff9a9a"))
	txt("x %d" % maxi(lives, 0), Vector2(990, 46), 26, Color.WHITE)

	# boss health bar
	if boss["active"] and not boss["done"]:
		var bw := 420.0
		var bx := (SCREEN_W - bw) * 0.5
		txt(boss_name, Vector2(bx, 82), 18, Color("ff6a7a"), HORIZONTAL_ALIGNMENT_CENTER, bw)
		draw_rect(Rect2(bx - 3, 90, bw + 6, 20), Color(0, 0, 0, 0.7))
		draw_rect(Rect2(bx, 93, bw * float(maxi(boss["hp"], 0)) / boss_hp, 14), Color("ff3f5a"))
		for i in range(1, boss_hp):
			draw_rect(Rect2(bx + bw * i / boss_hp - 1, 93, 2, 14), Color(0, 0, 0, 0.8))
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3

	if state == "play":   # pause button (also reachable with Esc / P)
		var pb := pause_btn()
		draw_rect(pb, Color(0.3, 0.15, 0.05, 0.55))
		draw_rect(pb, Color(1, 0.94, 0.8, 0.7), false, 3.0)
		draw_rect(Rect2(pb.position + Vector2(17, 11), Vector2(7, 22)), CREAM)
		draw_rect(Rect2(pb.position + Vector2(32, 11), Vector2(7, 22)), CREAM)

	if show_touch and state == "play":
		var btns := [[btn_left(), "<"], [btn_right(), ">"], [btn_jump(), "JUMP"], [btn_scoop(), "SWING"]]
		if dash_unlocked:
			btns.append([btn_dash(), "DASH"])
		if has_throw:
			btns.append([btn_throw(), "ROTI"])
		for b in btns:
			var r: Rect2 = b[0]
			var down := touch_in(r)
			draw_rect(r, Color(0.3, 0.15, 0.05, 0.5 if down else 0.28))
			draw_rect(r, Color(1, 0.94, 0.8, 0.7), false, 3.0)
			txt(b[1], Vector2(r.position.x, r.position.y + r.size.y * 0.62), 44, Color(1, 0.94, 0.8, 0.9), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)

	if state == "cutscene":
		txt("ENTER: skip", Vector2(0, 704), 18, Color(1, 1, 1, 0.6), HORIZONTAL_ALIGNMENT_RIGHT, SCREEN_W - 20.0)

	if state == "title":
		# front page = the hand-inked Lari Mamak key art, with the menu laid along the bottom
		var pulse := 0.5 + 0.5 * sin(t * 4.0)
		if title_art == null:
			title_art = load("res://assets/ui/lari_mamak.png") as Texture2D
		if title_art != null:
			cover_animated(Rect2(0, 0, SCREEN_W, 720), Rect2(0, 0, 1668, 943), true)
		for k in 8:
			draw_rect(Rect2(0, 600 + k * 15, SCREEN_W, 15), Color(0.05, 0.08, 0.16, 0.12 * (k + 1) * 0.8))
		for i in TITLE_ITEMS.size():
			draw_button(title_rect(i), TITLE_ITEMS[i], i == title_sel, pulse)
		txt("Profile: %s     LEFT / RIGHT: choose    ENTER / CLICK: select    ESC: change profile" % profiles.player_name().to_upper(), Vector2(0, 694), 18, Color(1, 1, 1, 0.85 + pulse * 0.15), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
	elif state == "settings":
		draw_settings()
	elif state == "pause":
		draw_rect(Rect2(0, 0, SCREEN_W, 720), Color(0.25, 0.1, 0.02, 0.62))
		txt("PAUSED", Vector2(0, 170), 70, CREAM, HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
		for i in PAUSE_ITEMS.size():
			draw_button(pause_rect(i), PAUSE_ITEMS[i], i == pause_sel, 0.5 + 0.5 * sin(t * 4.0))
		txt("UP / DOWN: choose     ENTER: select     ESC: resume", Vector2(0, 695), 20, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
	elif state == "menu":
		draw_rect(Rect2(0, 0, SCREEN_W, 720), Color(0.25, 0.1, 0.02, 0.62))
		txt("CHOOSE LEVEL", Vector2(0, 140), 70, CREAM, HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
		var cur_page := menu_sel / PER_PAGE
		var first := cur_page * PER_PAGE
		for i in range(first, mini(first + PER_PAGE, levels.size())):
			var r := card_rect(i)
			var lv: Dictionary = levels[i]
<<<<<<< HEAD
			var open: bool = is_level_unlocked(i)
=======
			var open: bool = level_playable(i)
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3
			var sel := i == menu_sel
			var pop := 1.0 + (0.04 * (0.5 + 0.5 * sin(t * 6.0)) if sel else 0.0)
			var rr := Rect2(r.get_center() - r.size * pop * 0.5, r.size * pop)
			draw_rect(rr, CREAM if open else Color(0.5, 0.42, 0.34))
			draw_rect(rr, RED if sel else WOOD, false, 6.0 if sel else 3.0)
			draw_rect(Rect2(rr.position + Vector2(10, 10), Vector2(rr.size.x - 20, 80)), RED if open else Color(0.35, 0.3, 0.26))
			for k in 6:
				var dx := rr.position.x + 40.0 + k * ((rr.size.x - 80.0) / 5.0)
				draw_polyline(PackedVector2Array([Vector2(dx, rr.position.y + 78), Vector2(dx + 8, rr.position.y + 70), Vector2(dx, rr.position.y + 62), Vector2(dx - 8, rr.position.y + 70), Vector2(dx, rr.position.y + 78)]), Color(1, 0.85, 0.5, 0.35), 2.0)
			txt(str(i + 1), rr.position + Vector2(0, 74), 60, Color.WHITE if open else Color(1, 1, 1, 0.35), HORIZONTAL_ALIGNMENT_CENTER, rr.size.x)
			txt(str(lv["name"]), rr.position + Vector2(0, 130), 30, WOOD_D if open else Color(1, 1, 1, 0.4), HORIZONTAL_ALIGNMENT_CENTER, rr.size.x)
			if profiles.is_cleared(i):
				txt("CLEARED", rr.position + Vector2(rr.size.x - 120, 40), 22, GOLD, HORIZONTAL_ALIGNMENT_RIGHT, 110.0)
			txt(str(lv["desc"]) if open else "LOCKED", rr.position + Vector2(0, 162), 20, RED if open else Color(1, 1, 1, 0.4), HORIZONTAL_ALIGNMENT_CENTER, rr.size.x)
		for d: int in [-1, 1]:
			var ar := arrow_rect(d)
			var can: bool = cur_page + d >= 0 and cur_page + d < page_count()
			var ac := GOLD if can else Color(1, 1, 1, 0.2)
			var m := ar.get_center()
			var pts := PackedVector2Array([m + Vector2(d * 18, 0), m + Vector2(-d * 18, -34), m + Vector2(-d * 18, 34)])
			draw_colored_polygon(pts, ac)
		txt("PAGE %d / %d" % [cur_page + 1, page_count()], Vector2(0, 640), 28, Color("ffe14a"), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
		txt("ARROWS: choose / change page     ENTER / SPACE / CLICK / TAP: play     ESC: main menu", Vector2(0, 685), 20, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
	elif state == "over":
		draw_rect(Rect2(0, 0, SCREEN_W, 720), Color(0.2, 0.05, 0.02, 0.7))
		draw_mamak(Vector2(640, 520), 4.0, 1.0, 0.0, "dizzy", false, false, true)
<<<<<<< HEAD
		txt("GAME OVER!", Vector2(0, 170), 90, Color("ff6a5a"), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
		txt("Score %06d  -  ENTER: try again     M: menu" % score, Vector2(0, 230), 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)


## Wooden-sign button in the same style as the level cards.
func draw_button(r: Rect2, label: String, sel: bool, pulse: float) -> void:
	var pop := 1.0 + (0.04 * pulse if sel else 0.0)
	var rr := Rect2(r.get_center() - r.size * pop * 0.5, r.size * pop)
	var sk := rr.size.y * 0.3
	draw_colored_polygon(slant(Rect2(rr.position + Vector2(0, 5), rr.size).grow(3), sk), Color("0b1226"))
	draw_colored_polygon(slant(rr.grow(3), sk), Color("0b1226"))
	draw_colored_polygon(slant(rr, sk), UI_TEAL if sel else UI_NAVY_L)
	draw_colored_polygon(slant(Rect2(rr.position.x, rr.position.y, rr.size.x, rr.size.y * 0.42), sk * 0.5), Color(1, 1, 1, 0.16 if sel else 0.07))
	draw_polyline(slant(rr, sk) + PackedVector2Array([slant(rr, sk)[0]]), Color("e8f6ff") if sel else Color("6a7ab0"), 3.0)
	txt_sp(label, Vector2(rr.position.x, rr.position.y + rr.size.y * 0.68), 26, UI_NAVY if sel else Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, rr.size.x, not sel)


## "<  value  >" with the arrows at fixed x positions; the value is centred between them.
func draw_adjust(right_x: float, ty: float, value: String, col: Color) -> void:
	var w := 170.0
	var x0 := right_x - w
	txt_core("<", Vector2(x0, ty), 24, col, HORIZONTAL_ALIGNMENT_LEFT, -1.0, false, false)
	txt_core(">", Vector2(right_x - 16.0, ty), 24, col, HORIZONTAL_ALIGNMENT_LEFT, -1.0, false, false)
	txt_core(value, Vector2(x0 + 24.0, ty), 24, col, HORIZONTAL_ALIGNMENT_CENTER, w - 48.0, false, false)


func draw_settings() -> void:
	# night-sky gradient with a snowy mountain and glowing crystals
	for k in 30:
		var f := float(k) / 29.0
		draw_rect(Rect2(0, k * 24.0, SCREEN_W, 25.0), Color("171a3c").lerp(Color("45407a"), f * f))
	for k in 40:
		draw_circle(Vector2(hash01(k) * SCREEN_W, hash01(k + 40) * 380.0), 1.2 + hash01(k + 9) * 1.4, Color(1, 1, 1, 0.25 + 0.3 * hash01(k + 3)))
	var mt := PackedVector2Array([Vector2(300, 720), Vector2(520, 360), Vector2(600, 250), Vector2(640, 140), Vector2(690, 250), Vector2(760, 380), Vector2(980, 720)])
	draw_colored_polygon(mt, Color("4a4d8a"))
	draw_colored_polygon(PackedVector2Array([Vector2(640, 140), Vector2(690, 250), Vector2(660, 235), Vector2(640, 275), Vector2(615, 232), Vector2(600, 250)]), Color("c9d0f4"))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 720), Vector2(0, 600), Vector2(220, 560), Vector2(420, 610), Vector2(640, 570), Vector2(860, 620), Vector2(1100, 570), Vector2(1280, 610), Vector2(1280, 720)]), Color("2c2f68"))
	for cx in [430.0, 470.0, 820.0, 860.0, 900.0]:
		var cy := 590.0 + hash01(int(cx)) * 40.0
		draw_colored_polygon(PackedVector2Array([Vector2(cx, cy - 26), Vector2(cx + 8, cy), Vector2(cx, cy + 10), Vector2(cx - 8, cy)]), Color("7be0d0") if int(cx) % 40 == 0 else Color("e08ad0"))
	draw_rect(Rect2(0, 0, SCREEN_W, 720), Color(0.04, 0.05, 0.14, 0.4))
	txt("OPTIONS", Vector2(0, 118), 62, Color("c4c9f2"), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
	var n: int = settings.ACTIONS.size()
	var green := Color("a6e84a")
	var white := Color("f4f1ea")
	var dim := Color("9aa0cc")
	txt("AUDIO & GAME", set_row_rect(0).position + Vector2(0, -8), 17, dim)
	txt("CONTROLS", set_row_rect(3).position + Vector2(0, -8), 17, dim)
	for i in set_rows():
		var r := set_row_rect(i)
		var sel := i == set_sel
		var col := green if sel else white
		var ty := r.position.y + 26.0
		var lx := r.position.x + 6.0
		var rx := r.end.x - 6.0
		if i == 0:
			txt("Volume", Vector2(lx, ty), 26, col)
			var bar := Rect2(VOL_BAR.position.x - 40.0, r.position.y + 14.0, VOL_BAR.size.x, VOL_BAR.size.y)
			draw_rect(bar, Color(0, 0, 0, 0.45))
			draw_rect(Rect2(bar.position, Vector2(bar.size.x * settings.volume / 100.0, bar.size.y)), col)
			draw_adjust(rx, ty, "%d%%" % settings.volume, col)
		elif i == 1:
			txt("Mute", Vector2(lx, ty), 26, col)
			draw_adjust(rx, ty, "ON" if settings.muted else "OFF", col)
		elif i == 2:
			txt("God mode (no damage)", Vector2(lx, ty), 26, col)
			draw_adjust(rx, ty, "ON" if settings.god_mode else "OFF", col)
		elif i < 3 + n:
			var a: String = settings.ACTIONS[i - 3]
			txt(settings.LABELS[a], Vector2(lx, ty), 26, col)
			var shown: String = "Press a key..." if rebinding == a else settings.key_text(a)
			txt(shown, Vector2(rx - 300.0, ty), 22, col if rebinding == "" else Color("ffe14a"), HORIZONTAL_ALIGNMENT_RIGHT, 300.0)
		elif i == 3 + n:
			txt("Reset keys to defaults", Vector2(lx, ty), 26, col)
		else:
			txt("Back", Vector2(lx, ty), 26, col)
	var hint := "Press the new key  (ESC cancels)" if rebinding != "" else "UP / DOWN: choose    ENTER / CLICK: change    LEFT / RIGHT: adjust    ESC: back"
	txt(hint, Vector2(0, 700), 18, Color(1, 1, 1, 0.65), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)


func help_arrow_rect(dir: int) -> Rect2:
	return Rect2(40 if dir < 0 else 1180, 330, 60, 100)


func help_close_rect() -> Rect2:
	return Rect2(1070, 34, 170, 46)


func dim_bg(a: float) -> void:
	draw_rect(Rect2(0, 0, SCREEN_W, 720), Color(0.25, 0.1, 0.02, a))


## Scales everything drawn next around origin `o` (used to show enemy / item art bigger).
func scaled(o: Vector2, s: float) -> void:
	set_xf(Transform2D(0.0, Vector2(s, s), 0.0, o))


func panel_box(r: Rect2) -> void:
	draw_rect(Rect2(r.position + Vector2(0, 6), r.size), Color("0b1226"))
	draw_rect(r, UI_NAVY)
	draw_rect(Rect2(r.position, Vector2(r.size.x, 8)), UI_TEAL)
	draw_rect(r, Color("6a7ab0"), false, 3.0)


# ---------------------------------------------------------------- intro ---

func sil_petronas(x: float, gy: float, col: Color) -> void:
	for cx in [x - 34.0, x + 34.0]:
		draw_rect(Rect2(cx - 26, gy - 170, 52, 170), col)
		draw_rect(Rect2(cx - 20, gy - 260, 40, 100), col)
		draw_rect(Rect2(cx - 13, gy - 320, 26, 70), col)
		draw_rect(Rect2(cx - 6, gy - 360, 12, 50), col)
		draw_line(Vector2(cx, gy - 360), Vector2(cx, gy - 395), col, 3.0)
	draw_rect(Rect2(x - 12, gy - 190, 24, 12), col)


func sil_skyline(gy: float, col: Color, shift: float, seed_n: int) -> void:
	for i in 16:
		var bx := fposmod(i * 120.0 - shift, SCREEN_W + 240.0) - 120.0
		var bh := 90.0 + hash01(i + seed_n) * 190.0
		draw_rect(Rect2(bx, gy - bh, 70.0 + hash01(i + seed_n + 9) * 40.0, bh), col)


## Dark silhouettes of the five generals (origin = their feet).
func intro_general(gk: int, gx: float, gyy: float) -> void:
	var tone2 := Color(0.04, 0.05, 0.1, 1.0)
	match gk:
		0:
			draw_circle(Vector2(gx, gyy - 70), 42.0, tone2)
			draw_circle(Vector2(gx - 40, gyy - 80), 14.0, tone2)
			draw_circle(Vector2(gx + 40, gyy - 80), 14.0, tone2)
			draw_rect(Rect2(gx - 36, gyy - 60, 72, 60), tone2)
			draw_rect(Rect2(gx - 24, gyy - 122, 48, 14), tone2)
		1:
			draw_colored_polygon(PackedVector2Array([Vector2(gx - 50, gyy - 120), Vector2(gx + 50, gyy - 120), Vector2(gx + 28, gyy - 30), Vector2(gx, gyy), Vector2(gx - 28, gyy - 30)]), tone2)
			draw_colored_polygon(PackedVector2Array([Vector2(gx - 24, gyy - 120), Vector2(gx, gyy - 150), Vector2(gx + 24, gyy - 120)]), tone2)
		2:
			draw_colored_polygon(ellipse_pts(Vector2(gx, gyy - 40), 70.0, 34.0), tone2)
			draw_colored_polygon(PackedVector2Array([Vector2(gx + 30, gyy - 56), Vector2(gx + 96, gyy - 48), Vector2(gx + 96, gyy - 34), Vector2(gx + 30, gyy - 30)]), tone2)
			draw_colored_polygon(PackedVector2Array([Vector2(gx - 60, gyy - 44), Vector2(gx - 104, gyy - 18), Vector2(gx - 60, gyy - 24)]), tone2)
		3:
			for pk in 5:
				var pa := pk * TAU / 5.0 - PI * 0.5
				draw_circle(Vector2(gx, gyy - 70) + Vector2(cos(pa), sin(pa)) * 40.0, 30.0, tone2)
			draw_circle(Vector2(gx, gyy - 70), 30.0, tone2)
		4:
			var bw2 := PackedVector2Array()
			for bk in 13:
				var ba := PI * float(bk) / 12.0
				bw2.append(Vector2(gx - cos(ba) * 60.0, gyy - 66.0 + sin(ba) * 50.0))
			draw_colored_polygon(bw2, tone2)
			draw_line(Vector2(gx + 58, gyy - 70), Vector2(gx + 100, gyy - 96), tone2, 8.0)
	var pulse := 0.7 + 0.3 * sin(t * 6.0)
	draw_circle(Vector2(gx - 14, gyy - 74), 7.0, Color(1.0, 0.85, 0.3, pulse))
	draw_circle(Vector2(gx + 14, gyy - 74), 7.0, Color(1.0, 0.85, 0.3, pulse))


func intro_durian(cx: float, cy: float) -> void:
	var sil := Color("0a0e1c")
	var rc := Vector2(cx, cy)
	draw_circle(rc, 150.0, Color(0.9, 0.2, 0.1, 0.07 + 0.03 * sin(t * 3.0)))
	for k in 18:
		var sa := k * TAU / 18.0
		draw_colored_polygon(PackedVector2Array([rc + Vector2(cos(sa - 0.14), sin(sa - 0.14)) * 84.0, rc + Vector2(cos(sa), sin(sa)) * 122.0, rc + Vector2(cos(sa + 0.14), sin(sa + 0.14)) * 84.0]), sil)
	draw_circle(rc, 88.0, sil)
	draw_colored_polygon(PackedVector2Array([rc + Vector2(-44, -78), rc + Vector2(-44, -118), rc + Vector2(-22, -96), rc + Vector2(0, -130), rc + Vector2(22, -96), rc + Vector2(44, -118), rc + Vector2(44, -78)]), Color("3a2e10"))
	for ex in [-30.0, 30.0]:
		draw_circle(rc + Vector2(ex, -8), 11.0, Color(1.0, 0.25, 0.15))
		draw_circle(rc + Vector2(ex, -8), 4.0, Color(1, 0.9, 0.5))


func story_backdrop(mood: String, u: float) -> void:
	var lvl := cur_level
	var keep_cam := cam_x
	var keep_lvl := cur_level
	cur_level = clampi(lvl, 0, 5)
	cam_x = 600.0 + cur_level * 700.0 + u * 70.0     # slow pan across the level's scenery
	draw_backdrop()
	cur_level = keep_lvl
	cam_x = keep_cam
	# ground strip
	draw_rect(Rect2(0, 452, SCREEN_W, 268), Color(str(THEMES[clampi(lvl, 0, 5)]["ground"])).darkened(0.3))
	draw_rect(Rect2(0, 452, SCREEN_W, 6), Color(str(THEMES[clampi(lvl, 0, 5)]["ground"])).lightened(0.15))
	match mood:
		"dark":
			draw_rect(Rect2(0, 0, SCREEN_W, 720), Color(0.03, 0.04, 0.12, 0.55))
		"storm":
			draw_rect(Rect2(0, 0, SCREEN_W, 720), Color(0.22, 0.03, 0.05, 0.5))
			for k in 60:
				var rx := fposmod(hash01(k) * 1500.0 - t * 220.0, 1400.0) - 60.0
				var ry := fposmod(hash01(k + 90) * 800.0 + t * 1000.0, 760.0)
				draw_line(Vector2(rx, ry), Vector2(rx - 8.0, ry + 24.0), Color(0.9, 0.7, 0.7, 0.2), 1.4)
			if fposmod(t, 4.3) < 0.12:
				draw_rect(Rect2(0, 0, SCREEN_W, 720), Color(1, 1, 1, 0.55))
		_:
			draw_rect(Rect2(0, 0, SCREEN_W, 720), Color(0.05, 0.07, 0.14, 0.12))
	for v in 8:
		draw_rect(Rect2(0, v * 10.0, SCREEN_W, 10.0), Color(0, 0, 0, 0.05 * (8 - v)))
		draw_rect(Rect2(0, 720.0 - (v + 1) * 10.0, SCREEN_W, 10.0), Color(0, 0, 0, 0.05 * (8 - v)))


func story_actor(who: String, x: float, face: float, talking: bool, u: float, gy_in := 462.0, hop := 0.0) -> void:
	var gy := gy_in                      # feet line: on the ground strip, just above the dialogue panel
	var bob := absf(sin(u * 9.0)) * 4.0 if talking else sin(u * 2.0) * 2.0
	var key := ""
	var hgt := 300.0
	match who:
		"ARJUN":
			key = "arjun"; hgt = 300.0
		"KING DURIAN":
			key = "boss_durian"; hgt = 330.0
		"GENERAL MONKEY":
			key = "boss_monkey"; hgt = 290.0
		"GENERAL STRAWBERRY":
			key = "boss_strawberry"; hgt = 290.0
		"GENERAL CROCODILE":
			key = "boss_crocodile"; hgt = 310.0
		"GENERAL RAFFLESIA":
			key = "boss_rafflesia"; hgt = 300.0
		"GENERAL WOK":
			key = "boss_wok"; hgt = 300.0
	var tex := animal_sprite(key) if key != "" else null
	if tex == null:
		return
	var bbr: Rect2 = SPRITE_BB.get(key, Rect2(0, 0, 160, 160))
	var size: float = hgt * 160.0 / bbr.size.y
	var foot_off: float = (160.0 - (bbr.position.y + bbr.size.y)) / 160.0 * size
	var lean := sin(u * 1.6) * 0.02 + (sin(u * 11.0) * 0.015 if talking else 0.0)
	var sy := 1.0 + sin(u * 2.4) * 0.012
	var outer := xf
	draw_colored_polygon(ellipse_pts(Vector2(x, gy + 4.0), hgt * 0.3, 12.0), Color(0, 0, 0, 0.3))
	# art faces right; the speaker on the right faces left
	set_xf(outer * Transform2D(lean, Vector2(face, sy), 0.0, Vector2(x, gy - bob - hop + foot_off)))
	var tint := Color.WHITE if talking else Color(0.78, 0.8, 0.9, 1.0)
	draw_texture_rect_region(tex, Rect2(-size * 0.5, -size, size, size), Rect2(0, 0, tex.get_width(), tex.get_width()), tint)
	set_xf(outer)


func draw_story() -> void:
	if story_i >= story_beats.size():
		return
	var beat: Array = story_beats[story_i]
	var who: String = beat[0]
	var full: String = beat[1]
	var mood: String = beat[2]
	var u := story_t
	story_backdrop(mood, float(story_i) * 6.0 + u)
	# cast: Arjun on the left, the speaker (or the general of this chapter) on the right
	var talking_arjun := who == "ARJUN"
	story_actor("ARJUN", 330.0, 1.0, talking_arjun, u)
	var foe: String = "KING DURIAN" if cur_level >= 5 else ["GENERAL MONKEY", "GENERAL STRAWBERRY", "GENERAL CROCODILE", "GENERAL RAFFLESIA", "GENERAL WOK"][clampi(cur_level, 0, 4)]
	if story_kind == "post":
		foe = ""
	elif story_kind == "epilogue":
		foe = ""
	if foe != "":
		story_actor(foe, 950.0, -1.0, who == foe, u)
	# King's minions in the final chapter: a whole crowd
	if cur_level >= 5 and story_kind == "pre":
		for mk in 6:
			var mx := 520.0 + mk * 74.0 + sin(u * 2.0 + mk) * 6.0
			var mb := absf(sin(u * 5.0 + mk * 1.3)) * 8.0
			draw_circle(Vector2(mx, 430.0 - mb), 22.0, Color(0.05, 0.06, 0.1))
			draw_circle(Vector2(mx - 7, 426.0 - mb), 3.0, Color(1.0, 0.3, 0.2))
			draw_circle(Vector2(mx + 7, 426.0 - mb), 3.0, Color(1.0, 0.3, 0.2))
	draw_hibiscus(Vector2(60, 110), 36.0)
	draw_hibiscus(Vector2(1220, 110), 36.0)
	# letterbox bars + subtitle panel
	draw_rect(Rect2(0, 0, SCREEN_W, 56), Color.BLACK)
	draw_rect(Rect2(0, 664, SCREEN_W, 56), Color.BLACK)
	var title: String = ""
	if story_kind == "pre":
		title = "CHAPTER %d  -  %s" % [cur_level + 1, str(levels[clampi(cur_level, 0, 5)]["desc"]).to_upper()]
	elif story_kind == "post":
		title = "CHAPTER %d  COMPLETE" % [cur_level + 1]
	else:
		title = "EPILOGUE"
	txt_core(title, Vector2(0, 38), 24, Color("ffd9a0"), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W, false, true)
	var pnl := Rect2(120, 470, 1040, 170)
	var accent := Color("c8372d") if who.begins_with("GENERAL") or who == "KING DURIAN" else (Color("2ec4b6") if who == "ARJUN" else Color("c9a24a"))
	rbox(pnl, Color(0.08, 0.1, 0.18, 0.92), Color("0b1226"), 20, 5)
	draw_rect(Rect2(pnl.position.x + 16, pnl.position.y + 8, pnl.size.x - 32, 4), accent)
	var tag := Rect2(150, 444, 300, 40)
	rbox(tag, accent, Color("0b1226"), 12, 3)
	txt_core(who, Vector2(tag.position.x, tag.position.y + 29), 22, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, tag.size.x, false, false)
	var typed := int(story_t * 38.0)
	para(full, Vector2(160, 530), 28, Color("f2f6ff"), 960.0, 36.0, typed, HORIZONTAL_ALIGNMENT_LEFT, true)
	if typed >= full.length():
		var bn := absf(sin(t * 5.0)) * 3.0
		draw_colored_polygon(PackedVector2Array([Vector2(1110, 612 + bn), Vector2(1134, 612 + bn), Vector2(1122, 628 + bn)]), Color("ffd23a"))
	txt_core("ENTER / CLICK: next     ESC: skip", Vector2(0, 700), 16, Color(1, 1, 1, 0.5), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W, false, false)


## ---- Animated opening (three dramatic beats) ----------------------------------------------------------------------
## 1) Rainy night in KL: Arjun reaches his shop, the shutter rises on empty shelves, lightning, a note drops, close-up.
## 2) Darkness: two red eyes, the five generals struck out of the black by lightning, then King Durian rises.
## 3) Close-up of Arjun's resolve, smash cut to a sunrise sprint, the title slams in.
## Everything is drawn live; sounds are fired from the same timeline by intro_cue().

var intro_fired := {}


## Fires a sound once when the panel timeline passes `at` (ignored if it is already stale, e.g. after a skip).
func intro_cue(i: int, u: float, at: float, snd: String, db := 0.0, pitch := 1.0) -> void:
	if u < at or u > at + 1.2:
		return
	var key := "%d_%s_%.2f" % [i, snd, at]
	if intro_fired.has(key):
		return
	intro_fired[key] = true
	audio.sfx(snd, db, pitch, 0.0)


## Lightning brightness 0..1 at time u for a list of strike times (a quick double flicker, then a fade).
func intro_flash(u: float, strikes: Array) -> float:
	var v := 0.0
	for s: float in strikes:
		var d := u - s
		if d < 0.0 or d > 0.55:
			continue
		var f := pow(1.0 - d / 0.55, 2.0)
		if d > 0.11 and d < 0.19:
			f *= 0.35
		v = maxf(v, f)
	return v


func intro_rain(u: float, amount: int, slant: float) -> void:
	for k in amount:
		var x := fposmod(hash01(k) * 1500.0 - u * 140.0 * slant, 1340.0) - 30.0
		var y := 56.0 + fposmod(hash01(k + 77) * 480.0 + u * (780.0 + hash01(k + 5) * 400.0), 420.0)
		draw_line(Vector2(x, y), Vector2(x - 7.0 * slant, y + 24.0), Color(0.72, 0.82, 1.0, 0.16 + 0.22 * hash01(k + 9)), 1.6)


func intro_bolt(x0: float, seed_n: int, a: float) -> void:
	if a <= 0.02:
		return
	var pts := PackedVector2Array()
	var x := x0
	var y := 56.0
	while y < 440.0:
		pts.append(Vector2(x, y))
		x += (hash01(seed_n + int(y)) - 0.5) * 90.0
		y += 34.0
	pts.append(Vector2(x, 462.0))
	draw_polyline(pts, Color(0.7, 0.8, 1.0, 0.25 * a), 16.0)
	draw_polyline(pts, Color(1, 1, 1, a), 4.0)
	var br := PackedVector2Array([pts[3], pts[3] + Vector2(60, 40), pts[3] + Vector2(80, 110)])
	draw_polyline(br, Color(1, 1, 1, a * 0.8), 2.5)


## Dark vignette that pulses (heartbeat) in a given colour.
func intro_vignette(col: Color, strength: float) -> void:
	for k in 9:
		var g := float(k) * 16.0
		draw_rect(Rect2(g, 56.0 + g * 0.7, SCREEN_W - g * 2.0, 414.0 - g * 1.4), Color(col.r, col.g, col.b, strength * (1.0 - float(k) / 9.0) * 0.18), false, 18.0)


## Glowing angry eyes in the dark.
func intro_eyes(c: Vector2, spread: float, r: float, a: float) -> void:
	for s in [-1.0, 1.0]:
		var p: Vector2 = c + Vector2(s * spread, 0.0)
		draw_circle(p, r * 3.4, Color(1.0, 0.1, 0.05, 0.14 * a))
		draw_circle(p, r * 2.0, Color(1.0, 0.15, 0.05, 0.22 * a))
		draw_colored_polygon(PackedVector2Array([p + Vector2(s * r * 1.8, -r * 0.7), p + Vector2(0, -r * 0.5), p + Vector2(-s * r * 1.8, r * 0.55), p + Vector2(0, r * 0.8)]), Color(1.0, 0.28, 0.08, a))
		draw_line(p + Vector2(0, -r * 0.35), p + Vector2(0, r * 0.55), Color(0.1, 0.0, 0.0, a), maxf(2.0, r * 0.35))


## Camera shake for the beats where something huge lands.
func intro_shake(i: int, u: float) -> Vector2:
	var amp := 0.0
	if i == 0:
		if u > 4.7 and u < 5.2:
			amp = 10.0 * (1.0 - (u - 4.7) / 0.5)
	elif i == 1:
		for tm: float in [2.0, 3.0, 4.0, 5.0, 5.8]:
			if u >= tm and u < tm + 0.45:
				amp = maxf(amp, 6.0 * (1.0 - (u - tm) / 0.45))
		if u > 6.7 and u < 7.4:
			amp = maxf(amp, 13.0 * (1.0 - (u - 6.7) / 0.7))
	else:
		if u > 2.9 and u < 3.3:
			amp = 9.0 * (1.0 - (u - 2.9) / 0.4)
		elif u > 6.2 and u < 6.6:
			amp = 8.0 * (1.0 - (u - 6.2) / 0.4)
		elif u >= 3.3:
			amp = 1.8
	return Vector2(randf_range(-1.0, 1.0), randf_range(-0.7, 0.7)) * amp


func intro_scene(i: int, u: float) -> void:
	var gy := 462.0
	var base_xf := xf
	set_xf(base_xf * Transform2D(0.0, Vector2.ONE, 0.0, intro_shake(i, u)))
	var outer := xf
	var flash := 0.0
	if i == 0:
		# ---------------- 1: rainy night, the empty shop
		flash = intro_flash(u, [1.1, 3.7, 4.7])
		for k in 24:
			draw_rect(Rect2(0, 56.0 + k * 18.0, SCREEN_W, 19.0), Color("04070e").lerp(Color("1b2a46"), float(k) / 23.0).lerp(Color(0.8, 0.85, 1.0), flash * 0.55))
		sil_skyline(gy, Color("0d1424").lerp(Color("48587e"), flash), u * 4.0, 3)
		sil_petronas(940.0, gy, Color("121a2e").lerp(Color("6a7aa0"), flash))
		intro_bolt(820.0, 11, intro_flash(u, [1.1]))
		intro_bolt(300.0, 29, intro_flash(u, [4.7]) * 1.2)
		draw_rect(Rect2(0, gy, SCREEN_W, 12), Color("0a0f1c").lerp(Color("3a4a70"), flash * 0.6))
		# the shop: sign, a shutter that rolls up, an empty glowing interior
		var shop := Rect2(560, 250, 400, 212)
		draw_rect(shop, Color("1c2640").lerp(Color("5a6a90"), flash * 0.7))
		draw_rect(Rect2(shop.position.x - 10, shop.position.y - 12, shop.size.x + 20, 16), Color("0c1222"))
		var up_k := clampf((u - 3.4) / 1.0, 0.0, 1.0)
		up_k = up_k * up_k * (3.0 - 2.0 * up_k)
		var door := Rect2(600, 330, 320, 132)
		draw_rect(door, Color("0b0f18").lerp(Color("5a3a1a"), up_k * 0.85))
		for sh in 3:
			draw_rect(Rect2(door.position.x + 14, door.position.y + 22 + sh * 36.0, door.size.x - 28, 5), Color("2a1c10").lerp(Color("8a5a2a"), up_k))
		var sh_h := (1.0 - up_k) * door.size.y
		draw_rect(Rect2(door.position, Vector2(door.size.x, sh_h)), Color("5a6270"))
		for ln in int(sh_h / 10.0):
			draw_line(door.position + Vector2(0, ln * 10.0), door.position + Vector2(door.size.x, ln * 10.0), Color("3a424e"), 2.0)
		draw_rect(Rect2(620, 262, 280, 40), Color("8a1c1c"))
		txt_core("WARUNG MAMAK", Vector2(620, 292), 26, Color("ffe9a8"), HORIZONTAL_ALIGNMENT_CENTER, 280.0, false, false)
		if up_k > 0.0:
			draw_colored_polygon(PackedVector2Array([Vector2(610, gy), Vector2(910, gy), Vector2(1020, gy + 8), Vector2(500, gy + 8)]), Color(1.0, 0.7, 0.3, 0.16 * up_k))
		intro_rain(u, 130, 1.0)
		# Arjun trudges in, stops, then reels back when lightning shows the empty shelves
		var ax := lerpf(-130.0, 440.0, 1.0 - pow(1.0 - clampf(u / 3.4, 0.0, 1.0), 2.0))
		if u > 4.7:
			ax -= 22.0 * exp(-(u - 4.7) * 3.0) * cos((u - 4.7) * 18.0)
		var wtex := animal_sprite("arjun_walk")
		draw_colored_polygon(ellipse_pts(Vector2(ax, gy + 6.0), 80.0, 10.0), Color(0, 0, 0, 0.35))
		if u < 3.4 and wtex != null:
			walk_dist = u * 300.0
			draw_walk_strip(wtex, "arjun_walk", Vector2(ax, gy), 306.0, 1.0, 0.0)
		else:
			story_actor("ARJUN", ax, 1.0, u > 4.7, u * 0.5)
		if u > 4.8 and u < 6.6:
			txt_core("!?", Vector2(ax + 40.0, 176.0 - absf(sin(u * 14.0)) * 7.0), 96, Color(1, 0.9, 0.3), HORIZONTAL_ALIGNMENT_LEFT, -1.0, true, false)
		# the note flutters down
		if u > 5.0:
			var ny := minf(130.0 + (u - 5.0) * 120.0, 440.0)
			var nx := 700.0 + sin((u - 5.0) * 2.6) * 60.0 * clampf((440.0 - ny) / 300.0, 0.0, 1.0)
			var nout := xf
			set_xf(nout * Transform2D(sin((u - 5.0) * 3.0) * 0.5 * clampf((440.0 - ny) / 300.0, 0.0, 1.0), Vector2.ONE, 0.0, Vector2(nx, ny)))
			draw_rect(Rect2(-20, -26, 40, 52), Color("f2e8cc"))
			draw_rect(Rect2(-20, -26, 40, 52), Color("8a7a50"), false, 2.0)
			draw_circle(Vector2(0, 14), 8.0, Color("c8302a"))
			for ln in 3:
				draw_line(Vector2(-12, -16 + ln * 9.0), Vector2(12, -16 + ln * 9.0), Color("6a5a40"), 1.5)
			set_xf(nout)
		intro_cue(i, u, 1.1, "thunder", -3.0)
		intro_cue(i, u, 3.5, "step", -4.0)
		intro_cue(i, u, 4.7, "thunder", 0.0)
		intro_cue(i, u, 4.75, "slam", -4.0)
		intro_cue(i, u, 4.85, "boss_appear", -10.0, 1.6)
		# cut to the close-up
		if u > 6.7:
			var ck := clampf((u - 6.7) / 2.3, 0.0, 1.0)
			draw_rect(Rect2(0, 56, SCREEN_W, 414), Color("05070d"))
			var pulse := 0.5 + 0.5 * sin((u - 6.7) * 8.0)
			draw_circle(Vector2(640, 262), 250.0 + 20.0 * pulse, Color(0.5, 0.05, 0.05, 0.18 + 0.1 * pulse))
			var fs := lerpf(330.0, 430.0, ck)
			draw_face_portrait("arjun", Rect2(640.0 - fs * 0.5, 262.0 - fs * 0.5, fs, fs), false, Color(0.9, 0.92, 1.0))
			intro_rain(u, 60, 1.0)
			intro_vignette(Color(0.9, 0.05, 0.05), 0.6 + 0.4 * pulse)
			draw_rect(Rect2(0, 56, SCREEN_W, 414), Color(1, 1, 1, clampf(1.0 - (u - 6.7) / 0.25, 0.0, 1.0) * 0.8))
			intro_cue(i, u, 6.7, "heartbeat", -2.0)
			intro_cue(i, u, 7.5, "heartbeat", -2.0)
			intro_cue(i, u, 8.3, "heartbeat", -1.0)
	elif i == 1:
		# ---------------- 2: the generals out of the dark
		var strikes := [2.0, 3.0, 4.0, 5.0, 5.8, 6.7]
		flash = intro_flash(u, strikes)
		var king_k := clampf((u - 6.7) / 1.3, 0.0, 1.0)
		king_k = 1.0 - pow(1.0 - king_k, 3.0)
		for k in 24:
			var base := Color("07030a").lerp(Color("3a0a14"), float(k) / 23.0 * (0.4 + 0.6 * king_k))
			draw_rect(Rect2(0, 56.0 + k * 18.0, SCREEN_W, 19.0), base.lerp(Color(1.0, 0.7, 0.6), flash * 0.45))
		draw_circle(Vector2(640, 250), 240.0 + sin(u * 3.0) * 14.0, Color(0.95, 0.2, 0.1, 0.16 * king_k + 0.05))
		draw_rect(Rect2(0, gy, SCREEN_W, 12), Color("120408"))
		for k in 46:
			var ex := fposmod(hash01(k) * SCREEN_W + sin(u + k) * 24.0, SCREEN_W)
			var ey := 470.0 - fposmod(hash01(k + 60) * 420.0 + u * (24.0 + hash01(k + 9) * 40.0), 414.0)
			draw_circle(Vector2(ex, ey), 1.5 + hash01(k + 20) * 2.0, Color(1.0, 0.55, 0.2, 0.3 + 0.3 * hash01(k + 40)))
		# two red eyes open in the dark, then the king is revealed over them
		if u < 6.7:
			var ea := clampf((u - 0.5) / 1.2, 0.0, 1.0) * (0.85 + 0.15 * sin(u * 9.0))
			intro_eyes(Vector2(640, 176), 17.0, 7.0, ea)
		var gens := ["GENERAL MONKEY", "GENERAL STRAWBERRY", "GENERAL CROCODILE", "GENERAL RAFFLESIA", "GENERAL WOK"]
		var gxs := [120.0, 300.0, 905.0, 1050.0, 1195.0]
		var gtimes := [2.0, 3.0, 4.0, 5.0, 5.8]
		if king_k > 0.0:
			var ks := 1.15 + (u - 6.7) * 0.015
			var kout := xf
			set_xf(kout * Transform2D(0.0, Vector2(ks, ks), 0.0, Vector2(640.0, gy + (1.0 - king_k) * 430.0) * (1.0 - ks)))
			story_actor("KING DURIAN", 640.0, -1.0, true, u, gy + (1.0 - king_k) * 430.0 / ks)
			set_xf(kout)
		for gi in gens.size():
			var gu := u - float(gtimes[gi])
			if gu < 0.0:
				continue
			var kk := clampf(gu / 0.3, 0.0, 1.0)
			var gout := xf
			var gs := 0.62
			var gdrop := pow(1.0 - kk, 2.0) * -90.0
			set_xf(gout * Transform2D(0.0, Vector2(gs, gs), 0.0, Vector2(gxs[gi], gy) * (1.0 - gs)))
			story_actor(gens[gi], gxs[gi], 1.0 if gi < 2 else -1.0, gu < 0.9, u + gi, gy + gdrop)
			set_xf(gout)
			intro_cue(i, u, float(gtimes[gi]), "thunder", -6.0)
			intro_cue(i, u, float(gtimes[gi]) + 0.02, "slam", -2.0)
		for gi in 3:
			intro_bolt(180.0 + gi * 420.0, 40 + gi, intro_flash(u, [float(gtimes[gi + 1])]) * 0.8)
		intro_cue(i, u, 0.5, "b_5", -4.0, 0.6)
		intro_cue(i, u, 1.5, "heartbeat", -3.0)
		intro_cue(i, u, 6.7, "thunder", 1.0, 0.7)
		intro_cue(i, u, 6.72, "slam", 0.0, 0.8)
		intro_cue(i, u, 6.9, "b_5", 0.0, 0.8)
		intro_vignette(Color(0.7, 0.0, 0.0), 0.5 + 0.5 * king_k)
	else:
		# ---------------- 3: resolve, then the run, then the title
		var rise := clampf(u / 8.0, 0.0, 1.0)
		if u < 2.9:
			var ck := clampf(u / 2.9, 0.0, 1.0)
			for k in 24:
				draw_rect(Rect2(0, 56.0 + k * 18.0, SCREEN_W, 19.0), Color("070b18").lerp(Color("b4502a"), pow(float(k) / 23.0, 2.5) * (0.4 + 0.6 * ck)))
			draw_circle(Vector2(640, 300), 190.0 + 40.0 * ck, Color(1.0, 0.6, 0.25, 0.14 + 0.16 * ck))
			var fs := lerpf(290.0, 380.0, ck)
			draw_face_portrait("arjun", Rect2(640.0 - fs * 0.5, 268.0 - fs * 0.5, fs, fs), false, Color(1.0, 0.95, 0.9))
			for k in 14:
				var ly := 90.0 + hash01(k) * 360.0
				var lx := fposmod(hash01(k + 30) * 1500.0 + u * (500.0 + hash01(k + 2) * 500.0), 1500.0) - 100.0
				draw_line(Vector2(lx, ly), Vector2(lx + 90.0, ly), Color(1, 1, 1, 0.14), 2.0)
			intro_vignette(Color(0.0, 0.0, 0.0), 1.4)
			intro_cue(i, u, 0.3, "heartbeat", -3.0)
			intro_cue(i, u, 1.5, "heartbeat", -2.0)
		else:
			var ru := u - 2.9
			flash = maxf(0.0, 1.0 - ru / 0.3) * 0.9
			for k in 24:
				draw_rect(Rect2(0, 56.0 + k * 18.0, SCREEN_W, 19.0), Color("1c2040").lerp(Color("f6a45a"), pow(float(k) / 23.0, 1.4) * (0.35 + 0.65 * rise)))
			var sun := Vector2(980.0, gy - 60.0 - rise * 120.0)
			draw_circle(sun, 200.0, Color(1.0, 0.8, 0.45, 0.16))
			draw_circle(sun, 120.0, Color(1.0, 0.85, 0.5, 0.28))
			draw_circle(sun, 66.0, Color(1.0, 0.96, 0.78, 0.95))
			sil_skyline(gy, Color("2a2c4a"), u * 90.0, 21)
			sil_petronas(760.0 - u * 20.0, gy, Color("1f2240"))
			draw_rect(Rect2(0, gy, SCREEN_W, 12), Color("141626"))
			for k in 9:
				var lx := fposmod(u * 1100.0 + k * 170.0, SCREEN_W + 300.0)
				draw_line(Vector2(SCREEN_W - lx, 110.0 + k * 40.0), Vector2(SCREEN_W - lx + 220, 110.0 + k * 40.0), Color(1, 1, 1, 0.2), 3.0)
			var rt := fposmod(ru * 0.8, 1.0)
			draw_roti(Vector2(lerpf(-80.0, SCREEN_W + 80.0, rt), 120.0 + sin(rt * PI) * -50.0), 40.0, u * 9.0)
			var run_k := clampf(ru / 1.2, 0.0, 1.0)
			var rx := lerpf(-170.0, 330.0, 1.0 - pow(1.0 - run_k, 3.0))
			var wtex2 := animal_sprite("arjun_walk")
			draw_colored_polygon(ellipse_pts(Vector2(rx, gy + 6.0), 90.0, 11.0), Color(0, 0, 0, 0.3))
			if wtex2 != null:
				walk_dist = u * 520.0
				draw_walk_strip(wtex2, "arjun_walk", Vector2(rx, gy), 306.0, 1.0, 0.0)
			for k in 6:
				var dp := fposmod(u * 2.2 + k * 0.17, 1.0)
				draw_circle(Vector2(rx - 60.0 - dp * 130.0, gy - 6.0 - dp * 22.0), 5.0 + dp * 12.0, Color(0.85, 0.75, 0.6, 0.35 * (1.0 - dp)))
			# the title slams in
			if u > 6.2:
				var tk := clampf((u - 6.2) / 0.28, 0.0, 1.0)
				var ts := lerpf(2.4, 1.0, 1.0 - pow(1.0 - tk, 3.0))
				var tout := xf
				set_xf(tout * Transform2D(0.0, Vector2(ts, ts), 0.0, Vector2(760.0, 168.0) * (1.0 - ts)))
				logo_text("LARI MAMAK", 760.0, 168.0, 92, Color("ffd23a"), Color("6a1608"), Color("c8402a"), 5.0)
				set_xf(tout)
				if u > 6.9:
					var ra := clampf((u - 6.9) / 0.4, 0.0, 1.0)
					rbox(Rect2(580, 192, 360, 46), Color(0.78, 0.12, 0.1, ra), Color(1, 0.94, 0.8, ra), 10, 3)
					txt_core("WIN BACK THE FEAST!", Vector2(580, 225), 28, Color(1, 0.96, 0.85, ra), HORIZONTAL_ALIGNMENT_CENTER, 360.0, false, false)
			intro_cue(i, u, 2.9, "slam", 0.0)
			intro_cue(i, u, 3.0, "dash", -2.0)
			intro_cue(i, u, 6.2, "slam", 0.0, 1.1)
			intro_cue(i, u, 6.25, "powerup", -3.0)
	# film grade: soft top/bottom shading and any lightning flash over everything
	for v in 5:
		draw_rect(Rect2(0, 56.0, SCREEN_W, 6.0 + v * 6.0), Color(0, 0, 0, 0.1))
	if flash > 0.0:
		draw_rect(Rect2(0, 56, SCREEN_W, 414), Color(0.95, 0.97, 1.0, flash * 0.55))
	set_xf(base_xf)


func draw_intro() -> void:
	var i := mini(intro_panel(), INTRO_TEXT.size() - 1)
	var sc: int = [0, 1, 3][i]
	var u := intro_t - intro_panel() * INTRO_T
	var fade := clampf(minf(u / 1.0, (INTRO_T - u) / 0.8), 0.0, 1.0)
	# moody gradient: each scene has its own tint, like the cold blues of a Hollow Knight opening
	var tops := [Color("0a1226"), Color("070a14"), Color("120f24"), Color("141c34")]
	sc = clampi(sc, 0, 3)
	var intro_tex_ok := intro_tex != null
	var bots := [Color("2a3a5c"), Color("1a2238"), Color("2c2848"), Color("5a5a78")]
	for k in 30:
		var f := float(k) / 29.0
		draw_rect(Rect2(0, k * 24.0, SCREEN_W, 25.0), (tops[sc] as Color).lerp(bots[sc], f * f))
	var zoom := 1.0 + u * 0.012   # slow push-in
	var gy := 440.0
	var c := Vector2(SCREEN_W * 0.5, gy)
	set_xf(Transform2D(0.0, Vector2(zoom, zoom), 0.0, Vector2(SCREEN_W * 0.5, 360.0) * (1.0 - zoom)))
	if title_art == null:
		title_art = load("res://assets/ui/lari_mamak.png") as Texture2D
	intro_scene(i, u)
	sc = -2
	if false and title_art != null:
		# every intro scene is a slow camera move across the Lari Mamak key art (aspect 3.09 windows)
		var wins := [
			[Rect2(0, 60, 1669, 540), Rect2(0, 330, 880, 285)],       # whole land -> the allies cheering
			[Rect2(760, 120, 909, 294), Rect2(900, 90, 769, 249)],  # the villains -> King Durian
			[Rect2(300, 380, 1100, 356), Rect2(400, 340, 780, 252)],   # Arjun charges
		]
		var wk: Array = wins[clampi(i, 0, 2)]
		var ease_t := clampf(u / INTRO_T, 0.0, 1.0)
		ease_t = ease_t * ease_t * (3.0 - 2.0 * ease_t)
		var r0: Rect2 = wk[0]
		var r1: Rect2 = wk[1]
		var src := Rect2(r0.position.lerp(r1.position, ease_t), r0.size.lerp(r1.size, ease_t))
		cover_animated(Rect2(0, 56, SCREEN_W, 414), src, false)
		for k in 40:
			var fx := fposmod(hash01(k) * 1400.0 + t * (14.0 + hash01(k + 5) * 20.0), 1340.0) - 30.0
			var fy := 56.0 + fposmod(hash01(k + 30) * 420.0 - t * 12.0, 414.0)
			draw_circle(Vector2(fx, fy), 2.0, Color(1, 0.95, 0.7, 0.35))
		sc = -2
	match sc:
		-1:   # (old illustrated opening, replaced by the photo)
			sil_skyline(gy, Color("141c32"), u * 6.0, 3)
			sil_petronas(930.0, gy, Color("1a2440"))
			draw_rect(Rect2(250, gy - 170, 300, 170), Color("22304e"))
			draw_rect(Rect2(250, gy - 180, 300, 14), Color("2e4066"))
			draw_rect(Rect2(280, gy - 120, 240, 100), Color("0d1424"))
			for k in 3:
				draw_circle(Vector2(330 + k * 70, gy - 70 - 3 * k), 70.0 + sin(u * 2.0 + k) * 4.0, Color(1, 0.8, 0.45, 0.05))
			draw_circle(Vector2(400, gy - 150), 60.0, Color(1, 0.78, 0.4, 0.10 + 0.03 * sin(u * 3.0)))
			draw_circle(Vector2(400, gy - 150), 9.0, Color("ffd68a"))
			draw_rect(Rect2(0, gy, SCREEN_W, 160), Color("0b101e"))
			outfit = {}
			draw_mamak(Vector2(600.0 - minf(u, 3.0) * 8.0, gy + 6.0), 2.6, -1.0, 0.0, "hurt" if u > 3.2 else "idle", false, false, true)
		1:   # montage: each general in his own state, then the overlord in Melaka
			var seg := mini(int(u / 1.5), 5)
			var su := u - seg * 1.5
			var keep_lvl := cur_level
			var keep_cam := cam_x
			cur_level = seg
			cam_x = 700.0 + seg * 900.0 + su * 110.0
			draw_backdrop()
			cur_level = keep_lvl
			cam_x = keep_cam
			draw_rect(Rect2(0, 0, SCREEN_W, 720), Color(0.02, 0.03, 0.08, 0.5))
			for k in 8:
				draw_rect(Rect2(0, 720.0 - k * 36.0, SCREEN_W, 36.0), Color(0, 0, 0, 0.06 * (8 - k)))
			var mid_x := 940.0 - su * 30.0
			var gyy := 450.0
			var big := 1.25 if seg < 5 else 1.5
			var outer1 := xf
			set_xf(outer1 * Transform2D(0.0, Vector2(big, big), 0.0, Vector2(mid_x, gyy) * (1.0 - big)))
			if seg < 5:
				intro_general(seg, mid_x, gyy)
			else:
				intro_durian(mid_x - 40.0, gyy - 105.0)
			set_xf(outer1)
			var seg_fade := clampf(minf(su / 0.25, (1.5 - su) / 0.2), 0.0, 1.0)
			var place: String = ["KUALA LUMPUR", "GENTING HIGHLANDS", "SARAWAK", "SABAH", "PENANG", "MELAKA"][seg]
			var gen: String = ["GENERAL MONKEY", "GENERAL STRAWBERRY", "GENERAL CROCODILE", "GENERAL RAFFLESIA", "GENERAL WOK", "KING DURIAN"][seg]
			txt_core(place, Vector2(70, 120), 26, Color(1, 1, 1, seg_fade), HORIZONTAL_ALIGNMENT_LEFT, -1.0, false, true)
			draw_rect(Rect2(70, 130, 90.0 * seg_fade, 4), Color(0.9, 0.2, 0.15, seg_fade))
			txt_core(gen, Vector2(70, 176), 40, Color(1.0, 0.82 if seg == 5 else 0.92, 0.3 if seg == 5 else 0.9, seg_fade), HORIZONTAL_ALIGNMENT_LEFT, -1.0, false, true)
			var fl := clampf(1.0 - su / 0.18, 0.0, 1.0) * 0.55
			draw_rect(Rect2(0, 0, SCREEN_W, 720), Color(1, 1, 1, fl))
		2:   # (unused scene: Arjun and the roti canai)
			var tb := Rect2(c.x - 220, gy - 30, 440, 14)
			draw_rect(Rect2(tb.position.x + 10, tb.end.y, 14, 60), Color("2a1c12"))
			draw_rect(Rect2(tb.end.x - 24, tb.end.y, 14, 60), Color("2a1c12"))
			draw_rect(tb, Color("5a3a22"))
			for rk in 4:
				draw_roti(Vector2(c.x - 150 + rk * 100, gy - 40), 34.0, 0.0)
			var fy := 220.0 - absf(sin(u * 1.6)) * 80.0
			draw_circle(Vector2(c.x, fy), 120.0, Color(1, 0.8, 0.4, 0.08))
			draw_roti(Vector2(c.x, fy), 82.0, u * 5.0)
			for sk in 6:
				var sa2 := u * 2.0 + sk * 1.05
				draw_circle(Vector2(c.x, fy) + Vector2(cos(sa2), sin(sa2)) * 110.0, 3.0, Color(1, 0.9, 0.6, 0.5))
			draw_rect(Rect2(0, gy, SCREEN_W, 160), Color("080b16"))
			draw_mamak(Vector2(c.x - 300, gy + 6.0), 2.7, 1.0, 0.0, "smug", false, false, true)
		3:   # sunrise on the road: he runs
			var rise := clampf(u / 6.0, 0.0, 1.0)
			draw_circle(Vector2(900, gy - 40.0 - rise * 70.0), 130.0, Color(1, 0.82, 0.55, 0.10 + 0.12 * rise))
			draw_circle(Vector2(900, gy - 40.0 - rise * 70.0), 60.0, Color(1, 0.9, 0.7, 0.35 + 0.3 * rise))
			sil_skyline(gy, Color("2a2c4a"), u * 40.0, 21)
			sil_petronas(1000.0 - u * 12.0, gy, Color("1f2240"))
			draw_rect(Rect2(0, gy, SCREEN_W, 160), Color("141626"))
			for k in 5:
				var lx := fposmod(u * 700.0 + k * 260.0, SCREEN_W + 200.0)
				draw_line(Vector2(SCREEN_W - lx, gy + 40 + k * 22), Vector2(SCREEN_W - lx + 80, gy + 40 + k * 22), Color(1, 1, 1, 0.12), 3.0)
			draw_mamak(Vector2(520.0 + minf(u, 5.0) * 10.0, gy + 6.0), 2.8, 1.0, u * 9.0, "happy", true, false)
	set_xf(Transform2D.IDENTITY)
	# floating motes
	for k in 36:
		var mx := fposmod(hash01(k) * SCREEN_W + sin(t * 0.4 + k) * 30.0, SCREEN_W)
		var my := fposmod(hash01(k + 50) * 700.0 - t * (8.0 + hash01(k + 9) * 14.0), 720.0)
		draw_circle(Vector2(mx, my), 1.5 + hash01(k + 20) * 1.6, Color(0.8, 0.9, 1.0, 0.18 + 0.2 * hash01(k + 70)))
	# ---- layout bands: 0-56 top bar | 56-470 picture | 470-664 caption panel | 664-720 footer
	for v in 6:
		draw_rect(Rect2(0, 56.0 + v * 8.0, SCREEN_W, 8.0), Color(0, 0, 0, 0.06 * (6 - v)))
		draw_rect(Rect2(0, 470.0 - (v + 1) * 8.0, SCREEN_W, 8.0), Color(0, 0, 0, 0.06 * (6 - v)))
	draw_rect(Rect2(0, 0, SCREEN_W, 56), Color.BLACK)                 # top bar
	draw_rect(Rect2(0, 470, SCREEN_W, 250), Color("0a0e1a"))          # opaque caption + footer area: hides anything drawn under it
	draw_rect(Rect2(0, 470, SCREEN_W, 4), Color("2ec4b6"))
	# title card sits in the top bar, so it never covers the picture or the caption
	if i == 0:
		var ta := clampf(minf((u - 0.3) / 0.8, (8.0 - u) / 0.8), 0.0, 1.0)
		txt_core("LARI  MAMAK", Vector2(0, 40), 34, Color(0.95, 0.97, 1.0, ta), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W, true, false)
	else:
		txt_core("SCENE  %d  OF  %d" % [i + 1, INTRO_TEXT.size()], Vector2(0, 38), 22, Color(0.8, 0.88, 1.0, 0.8), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W, false, false)
	# caption: wrapped inside the panel, with room for 5 lines at 30 px
	var text: String = INTRO_TEXT[i]
	var shown_n := intro_typed()
	var col := Color(0.95, 0.97, 1.0, 1.0)
	para(text, Vector2(150, 520), 28, col, 980.0, 38.0, shown_n, HORIZONTAL_ALIGNMENT_LEFT, false)
	var done := shown_n >= text.length()
	if done:
		var bn := absf(sin(t * 5.0)) * 3.0
		draw_colored_polygon(PackedVector2Array([Vector2(1150, 626 + bn), Vector2(1174, 626 + bn), Vector2(1162, 642 + bn)]), Color("ffd23a"))
	for k in INTRO_TEXT.size():
		draw_circle(Vector2(640 + (k - (INTRO_TEXT.size() - 1) * 0.5) * 22.0, 690), 4.0, Color(1, 1, 1, 0.85 if k == i else 0.25))
	txt_core("ENTER / CLICK: %s     ESC: skip" % ("next" if done else "show all"), Vector2(0, 710), 16, Color(1, 1, 1, 0.5), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W, false, false)


# ------------------------------------------------------------- profiles ---

func draw_profiles() -> void:
	dim_bg(0.6)
	txt("CHOOSE PROFILE", Vector2(0, 130), 70, CREAM, HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
	txt("Each profile keeps its own name, best score and cleared levels", Vector2(0, 175), 24, Color("ffe14a"), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
	for i: int in profiles.SLOTS:
		var r := prof_rect(i)
		var sel: bool = i == prof_sel
		var has: bool = profiles.exists(i)
		var pop := 1.0 + (0.03 * (0.5 + 0.5 * sin(t * 6.0)) if sel else 0.0)
		var rr := Rect2(r.get_center() - r.size * pop * 0.5, r.size * pop)
		draw_rect(Rect2(rr.position + Vector2(0, 6), rr.size), WOOD_D)
		draw_rect(rr, CREAM if has else Color("e3c99a"))
		draw_rect(rr, RED if sel else WOOD, false, 6.0 if sel else 3.0)
		draw_rect(Rect2(rr.position + Vector2(10, 10), Vector2(rr.size.x - 20, 60)), RED if has else Color("9b8466"))
		txt("PROFIL %d" % (i + 1), rr.position + Vector2(0, 52), 34, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, rr.size.x - 60.0)
		if has:
			draw_mamak(rr.position + Vector2(rr.size.x * 0.5, 215), 1.7, 1.0, 0.0, "happy" if sel else "idle", false, false, true)
			txt(str(profiles.slots[i]["name"]).to_upper(), rr.position + Vector2(0, 252), 32, WOOD_D, HORIZONTAL_ALIGNMENT_CENTER, rr.size.x)
			txt("Best %06d" % profiles.best_score(i), rr.position + Vector2(0, 286), 22, RED, HORIZONTAL_ALIGNMENT_CENTER, rr.size.x)
			txt("Food %d    Cleared %d" % [profiles.food_total(i), profiles.cleared_count(i)], rr.position + Vector2(0, 314), 20, WOOD, HORIZONTAL_ALIGNMENT_CENTER, rr.size.x)
			var d := prof_del_rect(i)
			draw_rect(d, Color(0.3, 0.1, 0.05, 0.85))
			draw_line(d.position + Vector2(12, 12), d.end - Vector2(12, 12), CREAM, 4.0)
			draw_line(d.position + Vector2(d.size.x - 12, 12), d.position + Vector2(12, d.size.y - 12), CREAM, 4.0)
		else:
			txt("+", rr.position + Vector2(0, 205), 110, Color(WOOD.r, WOOD.g, WOOD.b, 0.55), HORIZONTAL_ALIGNMENT_CENTER, rr.size.x)
			txt("KOSONG", rr.position + Vector2(0, 252), 32, WOOD, HORIZONTAL_ALIGNMENT_CENTER, rr.size.x)
			txt("Empty - new game", rr.position + Vector2(0, 290), 22, WOOD, HORIZONTAL_ALIGNMENT_CENTER, rr.size.x)
	txt("LEFT / RIGHT: choose    ENTER / CLICK: play or create    DEL / X: erase    ESC: intro", Vector2(0, 695), 20, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
	if del_confirm >= 0:
		dim_bg(0.75)
		var box := Rect2(330, 250, 620, 240)
		panel_box(box)
		txt("Erase \"%s\"?" % profiles.slots[del_confirm]["name"], box.position + Vector2(0, 80), 38, WOOD_D, HORIZONTAL_ALIGNMENT_CENTER, box.size.x)
		txt("All saved progress in this profile is lost.", box.position + Vector2(0, 122), 22, RED, HORIZONTAL_ALIGNMENT_CENTER, box.size.x)
		draw_button(yes_rect(), "YES, ERASE", false, 0.0)
		draw_button(no_rect(), "NO", true, 0.5 + 0.5 * sin(t * 4.0))


func draw_name_entry() -> void:
	dim_bg(0.7)
	var box := Rect2(290, 150, 700, 440)
	panel_box(box)
	txt("PROFIL %d" % (name_slot + 1), box.position + Vector2(0, 66), 46, RED, HORIZONTAL_ALIGNMENT_CENTER, box.size.x)
	txt("What is your name?", box.position + Vector2(0, 118), 28, WOOD_D, HORIZONTAL_ALIGNMENT_CENTER, box.size.x)
	var field := Rect2(box.position.x + 110, box.position.y + 150, box.size.x - 220, 70)
	draw_rect(field, Color.WHITE)
	draw_rect(field, WOOD, false, 4.0)
	var caret := "|" if int(t * 2.0) % 2 == 0 else " "
	txt(name_text + caret, Vector2(field.position.x, field.position.y + 50), 40, INK, HORIZONTAL_ALIGNMENT_CENTER, field.size.x)
	txt("%d / %d" % [name_text.length(), profiles.MAX_NAME], Vector2(field.position.x, field.end.y + 28), 20, WOOD, HORIZONTAL_ALIGNMENT_RIGHT, field.size.x)
	draw_mamak(Vector2(box.position.x + 90, box.position.y + 235), 1.5, 1.0, 0.0, "happy", false, false, true)
	draw_button(name_ok_rect(), "START", name_text.strip_edges() != "", 0.5 + 0.5 * sin(t * 4.0))
	draw_button(name_cancel_rect(), "BACK", false, 0.0)
	txt("Type your name    ENTER: start    ESC: back", Vector2(0, 695), 20, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)


# ----------------------------------------------------------------- help ---

func draw_help() -> void:
	dim_bg(0.78)
	txt("PANDUAN  -  HELP", Vector2(40, 74), 44, CREAM)
	draw_button(help_close_rect(), "CLOSE", false, 0.0)
	var box := Rect2(120, 110, 1040, 530)
	panel_box(box)
	txt(HELP_TITLES[help_page], box.position + Vector2(0, 56), 40, RED, HORIZONTAL_ALIGNMENT_CENTER, box.size.x)
	var x := box.position.x + 50.0
	var y := box.position.y + 110.0
	match help_page:
		0:
			var rows := [
				["Move left / right", "left", "right"],
				["Jump  (press again in the air = DOUBLE JUMP)", "jump", ""],
				["Run faster", "run", ""],
				["Melee swing  (slow recharge)", "scoop", ""],
				["Throw Roti  (pick up roti first)", "throw", ""],
				["Tarik Dash  (pick up the tarik first)", "dash", ""],
				["Pause", "pause", ""],
			]
			for row in rows:
				txt(row[0], Vector2(x, y), 24, WOOD_D)
				var keys: String = settings.key_text(row[1])
				if row[2] != "":
					keys += "   |   " + settings.key_text(row[2])
				txt(keys, Vector2(x, y + 30), 22, RED)
				y += 64.0
			txt("Esc also pauses.  Change any key in SETTINGS / CONTROLS.", Vector2(x, y + 6), 22, WOOD)
			txt("Touch screen: on-screen buttons appear while you play.", Vector2(x, y + 36), 22, WOOD)
		1:
			var sk: String = action_key_name("scoop")
			var tk: String = action_key_name("throw")
			var dk: String = action_key_name("dash")
			var lines := [
				"Chase King Durian across Malaysia through 6 regions to reclaim your stolen stall food!",
				"Collect 2 regional foods in each stage: common foods give 100 pts, specialities 300 pts.",
				"Every 10 foods collected grants an extra life (1UP).",
				"Head-butt red mailboxes from below to collect power-ups, roti ammo and dash abilities.",
				"Swing (%s) hits nearby foes. Throw roti (%s) from range. Tarik Dash (%s) smashes through them." % [sk, tk, dk],
				"Touching enemies or spikes costs a life — NO stomping! Defeat foes with weapons or dash.",
				"Falling into road pits, river/sea water, or getting hit by falling sky objects costs a life.",
				"You start each level with 3 lives and 2:30 on the timer. Checkpoints save your progress.",
				"Defeat the regional boss using Swing (%s), Roti (%s), or Dash (%s) to open the finish line!" % [sk, tk, dk],
				"Your best scores, collected foods, and cleared levels are automatically saved to your profile.",
			]
			for ln in lines:
				draw_circle(Vector2(x + 6, y - 8), 5.0, GOLD)
				txt(ln, Vector2(x + 24, y), 23, WOOD_D)
				y += 46.0
		2:
			var sk: String = action_key_name("scoop")
			var tk: String = action_key_name("throw")
			var dk: String = action_key_name("dash")
			txt("REGIONAL ENEMIES & HAZARDS", Vector2(x, y), 28, RED)
			var ey := y + 80.0
			scaled(Vector2(x + 10, ey - 30), 1.5)
			draw_cone({"p": Vector2.ZERO, "alive": true, "dir": 1, "squash": 0.0})
			scaled(Vector2(x + 10, ey + 45), 1.5)
			draw_durian({"p": Vector2.ZERO, "dir": 1})
			scaled(Vector2(x + 10, ey + 120), 1.5)
			draw_wau({"p": Vector2.ZERO, "dir": 1})
			set_xf(Transform2D.IDENTITY)
			txt("Ground Walkers: cones & street animals (monkeys, cats, rabbits...)", Vector2(x + 90, ey - 18), 21, WOOD_D)
			txt("Hit with Swing (%s), Thrown Roti (%s), or Dash (%s)" % [sk, tk, dk], Vector2(x + 90, ey + 6), 19, RED)

			txt("Rolling Threats: fast durians, rolling barrels & heavy foes", Vector2(x + 90, ey + 57), 21, WOOD_D)
			txt("Throw roti (%s) from afar or dash (%s) through them" % [tk, dk], Vector2(x + 90, ey + 81), 19, RED)

			txt("Airborne Threats: wau kites, hornbills & birds swooping from above", Vector2(x + 90, ey + 132), 21, WOOD_D)
			txt("Time your jump or swing (%s) to strike while airborne" % sk, Vector2(x + 90, ey + 156), 19, RED)

			txt("NO STOMPING! Touching enemies directly costs a life.", Vector2(x, ey + 225), 23, RED)
			txt("5 Regional Generals: Monkey, Strawberry, Crocodile, Rafflesia, and Wok!", Vector2(x, ey + 260), 21, GOLD)
			txt("Final Showdown: The Overlord King Durian awaits in Melaka!", Vector2(x, ey + 292), 21, WOOD_D)
		3:
			var tk: String = action_key_name("throw")
			var dk: String = action_key_name("dash")
			txt("POWER-UPS & ITEMS  (from red street mailboxes)", Vector2(x, y), 28, RED)
			var py := y + 54.0
			var items := [
				["roti", "Roti Canai (+5 ammo)", "Throw with %s to take down enemies from range" % tk],
				["dash", "Tarik Dash", "Smash through enemies and cross wide gaps with %s" % dk],
				["shield", "Teh Tarik Cup", "Protective shield absorbs one enemy or hazard hit"],
				["speed", "Hot Sambal", "Super spicy boost gives 1.5x run speed for 8 seconds"],
				["magnet", "Duit Raya (Lucky Money)", "Magnetic aura pulls all nearby food to you for 10 seconds"],
				["star", "Fighting Spirit (Star)", "Temporary invincibility that crushes any enemy on contact!"],
			]
			for item in items:
				draw_power_icon(item[0], Vector2(x + 24, py + 12), 1.0)
				txt(item[1], Vector2(x + 64, py), 22, RED)
				txt(item[2], Vector2(x + 64, py + 24), 19, WOOD_D)
				py += 56.0
			txt("Head-butt red mailboxes from below! Each mailbox also awards +300 bonus score.", Vector2(x, py + 14), 21, WOOD)
	for d: int in [-1, 1]:
		var can: bool = help_page + d >= 0 and help_page + d < HELP_TITLES.size()
		var m := help_arrow_rect(d).get_center()
		draw_colored_polygon(PackedVector2Array([m + Vector2(d * 18, 0), m + Vector2(-d * 18, -34), m + Vector2(-d * 18, 34)]), GOLD if can else Color(1, 1, 1, 0.2))
	txt("PAGE %d / %d" % [help_page + 1, HELP_TITLES.size()], Vector2(0, 672), 26, Color("ffe14a"), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
	txt("LEFT / RIGHT: page     ESC: back", Vector2(0, 704), 20, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
=======
		txt("TAMAT!", Vector2(0, 170), 90, Color("ff6a5a"), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
		txt("Markah %06d  -  ENTER: cuba lagi     M: menu" % score, Vector2(0, 230), 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
	elif state == "win":
		txt("Markah %06d   -   Makanan %d" % [score, coin_count], Vector2(0, 640), 30, CREAM, HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
		var again := "ENTER: level seterusnya" if has_next_level() else "ENTER: main lagi"
		txt(again + "     M: menu", Vector2(0, 685), 22, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
>>>>>>> 0fcb284f9302396e56a8d845caea2602a4a897d3


# ------------------------------------------------------------- cutscene ---

func draw_arm(s: Vector2, h: Vector2) -> void:
	draw_line(s, h, SKIN, 30.0)
	draw_circle(s, 15.0, Color("f6f3ea"))


## End-of-level close-up: the mamak pulls teh tarik, then tosses roti canai.
## Level-clear scene for the region just won: its own backdrop, Arjun hopping with joy, the region's NPCs cheering
## and the defeated boss of that level dizzy on the ground. Everything keeps moving while the screen waits.
func draw_victory() -> void:
	var u := maxf(cut_t - CUT_ZOOM, 0.0)
	set_xf(Transform2D.IDENTITY)
	var keep_cam := cam_x
	cam_x = 1400.0 + cur_level * 500.0 + t * 45.0
	draw_backdrop()
	cam_x = keep_cam
	draw_rect(Rect2(0, 0, SCREEN_W, 720), Color(1.0, 0.9, 0.6, 0.10))
	# sunburst behind the hero
	for k in 14:
		var a0 := t * 0.25 + float(k) * TAU / 14.0
		draw_colored_polygon(PackedVector2Array([Vector2(560, 360), Vector2(560, 360) + Vector2(cos(a0), sin(a0)) * 900.0, Vector2(560, 360) + Vector2(cos(a0 + 0.12), sin(a0 + 0.12)) * 900.0]), Color(1, 0.9, 0.5, 0.07))
	var gy := 540.0
	draw_rect(Rect2(0, gy, SCREEN_W, 180), Color(0.16, 0.1, 0.07, 0.92))
	draw_rect(Rect2(0, gy, SCREEN_W, 8), Color(1, 0.85, 0.45, 0.9))
	var ease_in := clampf(u / 1.0, 0.0, 1.0)
	ease_in = 1.0 - pow(1.0 - ease_in, 3.0)
	# the region's own cast cheering at the back
	for ni in lvl_cast.size():
		var look: Dictionary = lvl_cast[ni].get("look", {})
		var nk := str(look.get("sprite", ""))
		var ntex := animal_sprite(nk) if nk != "" else null
		if ntex == null:
			continue
		var nbb: Rect2 = SPRITE_BB.get(nk, Rect2(0, 0, 160, 160))
		var nh: float = float(CHAR_HEIGHT_PX.get(nk, 100.0)) * 1.9
		var nsize := nh * 160.0 / nbb.size.y
		var nfoot := (160.0 - (nbb.position.y + nbb.size.y)) / 160.0 * nsize
		var nx := lerpf(-100.0, 130.0 + ni * 140.0, ease_in)
		var nhop := absf(sin(t * 6.0 + ni * 1.7)) * 26.0
		var nout := xf
		draw_colored_polygon(ellipse_pts(Vector2(nx, gy + 6.0), nh * 0.28, 9.0), Color(0, 0, 0, 0.3))
		set_xf(nout * Transform2D(sin(t * 6.0 + ni) * 0.05, Vector2.ONE, 0.0, Vector2(nx, gy - nhop + nfoot)))
		draw_texture_rect_region(ntex, Rect2(-nsize * 0.5, -nsize, nsize, nsize), Rect2(0, 0, ntex.get_width(), ntex.get_width()))
		set_xf(nout)
	# the defeated boss of this level: knocked over, dizzy, drooping
	var bkey := str(BOSS_SPRITE.get(str(th()["boss"]), "boss_durian"))
	var btex := animal_sprite(bkey)
	var bx := lerpf(SCREEN_W + 250.0, 1030.0, ease_in)
	if btex != null:
		var bbb: Rect2 = SPRITE_BB.get(bkey, Rect2(0, 0, 160, 160))
		var bh := 260.0
		var bsize := bh * 160.0 / bbb.size.y
		var bfoot := (160.0 - (bbb.position.y + bbb.size.y)) / 160.0 * bsize
		var bout := xf
		draw_colored_polygon(ellipse_pts(Vector2(bx, gy + 6.0), bh * 0.4, 11.0), Color(0, 0, 0, 0.3))
		set_xf(bout * Transform2D(0.28 + sin(t * 2.5) * 0.04, Vector2(-1.0, 1.0 + sin(t * 3.0) * 0.015), 0.0, Vector2(bx, gy + bfoot)))
		draw_texture_rect_region(btex, Rect2(-bsize * 0.5, -bsize, bsize, bsize), Rect2(0, 0, btex.get_width(), btex.get_width()), Color(0.72, 0.72, 0.82))
		set_xf(bout)
		for k in 4:
			var sa := t * 3.0 + float(k) * TAU / 4.0
			draw_colored_polygon(star_pts(Vector2(bx + 40.0 + cos(sa) * 80.0, gy - bh * 0.78 + sin(sa) * 18.0), 11.0), Color(1, 0.9, 0.3, 0.95))
	# Arjun hops for joy
	var ax := lerpf(-160.0, 560.0, ease_in)
	story_actor("ARJUN", ax, 1.0, true, t, gy, absf(sin(t * 5.0)) * 42.0)
	# confetti
	var ccols := [Color("ff5a5a"), Color("ffd23a"), Color("3ad0a0"), Color("5aa0ff"), Color("ff8ad0")]
	for k in 80:
		var cx := fposmod(hash01(k) * SCREEN_W + sin(t * 2.0 + k) * 36.0, SCREEN_W)
		var cy := fposmod(hash01(k + 90) * 760.0 + t * (90.0 + hash01(k + 3) * 130.0), 760.0) - 40.0
		draw_rect(Rect2(cx, cy, 9.0, 3.0 + 6.0 * absf(sin(t * 6.0 + k))), ccols[k % 5])
	# banner
	var ta := clampf((u - 0.3) / 0.5, 0.0, 1.0)
	draw_rect(Rect2(0, 52, SCREEN_W, 150), Color(0.18, 0.07, 0.04, 0.82 * ta))
	draw_rect(Rect2(0, 200, SCREEN_W, 4), Color(1, 0.85, 0.4, ta))
	txt("LEVEL COMPLETE!", Vector2(0, 128), 64 + int(4.0 * sin(t * 5.0)), Color(1, 0.88, 0.4, ta), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
	txt("%s DEFEATED!   %s is safe." % [str(th()["boss_name"]), str(th()["desc"])], Vector2(0, 176), 26, Color(1, 0.94, 0.8, ta), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
	# score line and the three buttons (only once the scene has settled: during the cutscene the stall is still walking in)
	if state == "win":
		txt("Score %06d   -   Food %d" % [score, coin_count], Vector2(0, 584), 30, CREAM, HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
		var labels := ["NEXT LEVEL" if has_next_level() else "FINISH", "REPLAY", "MENU"]
		for bi in 3:
			draw_button(win_rect(bi), labels[bi], bi == win_sel, 0.5 + 0.5 * sin(t * 6.0))
		txt("ARROWS: choose     ENTER / CLICK: go     M: menu", Vector2(0, 700), 20, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)


func draw_closeup() -> void:
	var u := cut_t - CUT_ZOOM
	# warm wall
	for i in 12:
		draw_rect(Rect2(0, i * 60, SCREEN_W, 61), Color("f6d79c").lerp(Color("e8a766"), float(i) / 11.0))
	for gx in 17:
		for gy2 in 8:
			var c0 := Vector2(gx * 80.0 + (40.0 if gy2 % 2 == 1 else 0.0), 220.0 + gy2 * 48.0)
			draw_polyline(PackedVector2Array([c0 + Vector2(0, -14), c0 + Vector2(14, 0), c0 + Vector2(0, 14), c0 + Vector2(-14, 0), c0 + Vector2(0, -14)]), Color(0.65, 0.35, 0.15, 0.16), 2.0)
	# bunting
	var line_pts := PackedVector2Array()
	for i in 33:
		var bx := float(i) * SCREEN_W / 32.0
		line_pts.append(Vector2(bx, 18.0 + sin(bx / SCREEN_W * PI) * 30.0))
	draw_polyline(line_pts, WOOD_D, 2.0)
	var bcols := [RED, CREAM, NAVY, GOLD]
	for i in 19:
		var bx2 := 20.0 + i * 66.0
		var by2 := 18.0 + sin(bx2 / SCREEN_W * PI) * 30.0
		var bc: Color = bcols[i % 4]
		draw_colored_polygon(PackedVector2Array([Vector2(bx2, by2), Vector2(bx2 + 34, by2), Vector2(bx2 + 17, by2 + 38)]), bc)
	# signboard
	draw_line(Vector2(430, 100), Vector2(430, 50), WOOD_D, 4.0)
	draw_line(Vector2(850, 100), Vector2(850, 50), WOOD_D, 4.0)
	draw_rect(Rect2(380, 95, 520, 92), WOOD_D)
	draw_rect(Rect2(388, 103, 504, 76), RED)
	txt("WARUNG MAMAK", Vector2(380, 146), 54, Color("ffe9a8"), HORIZONTAL_ALIGNMENT_CENTER, 520.0)
	txt("Teh Tarik  •  Roti Canai  •  24 Jam", Vector2(380, 177), 20, CREAM, HORIZONTAL_ALIGNMENT_CENTER, 520.0)
	# lanterns
	for lx in [170.0, 1110.0]:
		var lsw := sin(t * 2.0 + lx) * 6.0
		draw_line(Vector2(lx, 40), Vector2(lx + lsw, 120), WOOD_D, 3.0)
		draw_circle(Vector2(lx + lsw, 160), 46.0, Color(1, 0.8, 0.4, 0.25))
		draw_colored_polygon(ellipse_pts(Vector2(lx + lsw, 160), 34.0, 40.0), RED)
		draw_rect(Rect2(lx + lsw - 16, 116, 32, 8), GOLD)
		draw_rect(Rect2(lx + lsw - 16, 196, 32, 8), GOLD)
		draw_line(Vector2(lx + lsw, 204), Vector2(lx + lsw, 232), GOLD, 3.0)
	# shelf with kuih jars (left) and steel urn (right)
	draw_rect(Rect2(50, 380, 250, 12), WOOD)
	for i in 4:
		var jx := 62.0 + i * 60.0
		draw_rect(Rect2(jx, 322, 46, 58), Color(1, 1, 1, 0.55))
		draw_rect(Rect2(jx, 322, 46, 58), WOOD_D, false, 3.0)
		draw_rect(Rect2(jx - 3, 312, 52, 12), GOLD)
		var kc: Color = [Color("e9a0c0"), Color("7fc79a"), Color("f5d77a"), Color("e58b6a")][i]
		for k in 3:
			draw_circle(Vector2(jx + 12 + k * 11.0, 366), 8.0, kc)
	draw_rect(Rect2(985, 330, 110, 200), Color("c9ccd2"))
	draw_rect(Rect2(985, 330, 28, 200), Color("eef0f4"))
	draw_rect(Rect2(975, 316, 130, 20), Color("9a9ea8"))
	draw_rect(Rect2(1090, 470, 36, 12), Color("9a9ea8"))
	for i in 4:
		var ph := fposmod(t * 0.7 + i * 0.25, 1.0)
		draw_circle(Vector2(1040 + sin(t * 2.0 + i) * 12.0, 300 - ph * 90.0), 10.0 + ph * 14.0, Color(1, 1, 1, (1.0 - ph) * 0.5))

	# the mamak
	var o := Vector2(640, 700)
	var sc := 7.0
	var mex := "happy"
	if u >= 3.6 and u < 7.3:
		mex = "smug"
	elif u >= 7.3:
		mex = "stars"
	draw_mamak(o, sc, 1.0, 0.0, mex, false, false, true, false)
	var sl := o + Vector2(-9.0 * sc, -37.0 * sc)
	var sr := o + Vector2(9.0 * sc, -37.0 * sc)
	# counter
	draw_rect(Rect2(0, 585, SCREEN_W, 135), WOOD)
	for i in 11:
		draw_line(Vector2(i * 120.0, 600), Vector2(i * 120.0, 720), WOOD_D, 3.0)
	draw_rect(Rect2(0, 578, SCREEN_W, 16), Color("b87a46"))

	if u < 3.6:
		# ---- teh tarik: pull the tea between two cups
		var tt := maxf(u, 0.0)
		var k := 0.5 + 0.5 * sin(tt * 2.6)
		var spread := 170.0 + 50.0 * minf(tt / 3.0, 1.0)
		var ya := lerpf(520.0, 250.0, k)
		var yb := lerpf(520.0, 250.0, 1.0 - k)
		var pa := Vector2(640.0 - spread, ya)
		var pb := Vector2(640.0 + spread, yb)
		var ta := clampf((yb - ya) / 270.0, 0.0, 1.0) * 0.85
		var tb := -clampf((ya - yb) / 270.0, 0.0, 1.0) * 0.85
		var ha := pa + Vector2(-34, 20).rotated(ta)
		var hb := pb + Vector2(34, 20).rotated(tb)
		draw_arm(sl, ha)
		draw_arm(sr, hb)
		var from_p := Vector2.ZERO
		var to_p := Vector2.ZERO
		if ya < yb:
			from_p = pa + Vector2(33, -57).rotated(ta)
			to_p = pb + Vector2(0, -50)
		else:
			from_p = pb + Vector2(-33, -57).rotated(tb)
			to_p = pa + Vector2(0, -50)
		var stream := PackedVector2Array()
		for i in 25:
			var f := float(i) / 24.0
			stream.append(Vector2(lerpf(from_p.x, to_p.x, f), lerpf(from_p.y, to_p.y, f * f)))
		draw_polyline(stream, Color("a8642a"), 12.0)
		draw_polyline(stream, Color("d9a05f"), 5.0)
		for i in 6:
			var f2 := fposmod(tt * 1.5 + float(i) / 6.0, 1.0)
			draw_circle(Vector2(lerpf(from_p.x, to_p.x, f2), lerpf(from_p.y, to_p.y, f2 * f2)), 4.0, Color("fbebc8"))
		draw_cup(pa, ta, 1.5, lerpf(0.75, 0.35, k))
		draw_cup(pb, tb, 1.5, lerpf(0.75, 0.35, 1.0 - k))
		draw_circle(ha, 20.0, SKIN)
		draw_circle(hb, 20.0, SKIN)
		if tt < 3.0:
			txt("TARIK! TARIK!", Vector2(0, 234), 40 + int(8.0 * sin(tt * 9.0)), GOLD, HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
		else:
			txt("TEH TARIK SIAP!", Vector2(0, 234), 52, CREAM, HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
	elif u < 7.3:
		# ---- roti canai: knead, toss, stretch, land on the griddle
		var rt := u - 3.6
		draw_colored_polygon(ellipse_pts(Vector2(640, 604), 240.0, 44.0), Color("2b2b33"))
		draw_colored_polygon(ellipse_pts(Vector2(640, 600), 220.0, 36.0), Color("45454f"))
		var lh := Vector2(590, 500)
		var rh := Vector2(690, 500)
		if rt < 0.6:
			var ky := 500.0 + sin(rt * 18.0) * 8.0
			lh = Vector2(590, ky)
			rh = Vector2(690, ky)
			draw_arm(sl, lh)
			draw_arm(sr, rh)
			draw_circle(Vector2(640, ky - 6.0), 40.0, Color("f3dca6"))
			draw_arc(Vector2(640, ky - 6.0), 40.0, 0, TAU, 24, Color("d7ae66"), 4.0)
			draw_circle(lh, 20.0, SKIN)
			draw_circle(rh, 20.0, SKIN)
		elif rt < 2.9:
			var tc := (rt - 0.6) / 2.3
			var ph := fposmod(tc * 3.0, 1.0)
			var h := sin(ph * PI) * 210.0
			var base_r := 42.0 + 120.0 * tc
			var spin := tc * 34.0
			var ry := maxf(6.0, base_r * (0.12 + 0.88 * absf(cos(spin))))
			var pos := Vector2(640.0, 470.0 - h)
			var spr := minf(60.0 + base_r * 0.5, 230.0)
			lh = Vector2(640.0 - spr, 490.0 - h * 0.3)
			rh = Vector2(640.0 + spr, 490.0 - h * 0.3)
			draw_arm(sl, lh)
			draw_arm(sr, rh)
			draw_colored_polygon(ellipse_pts(Vector2(640, 602), base_r * 0.9, 12.0), Color(0, 0, 0, 0.25))
			var outer := xf
			set_xf(outer * Transform2D(sin(spin * 0.5) * 0.35, Vector2.ONE, 0.0, pos))
			draw_colored_polygon(ellipse_pts(Vector2.ZERO, base_r, ry), Color("f3dca6"))
			for j in 3:
				var kk := 0.3 + 0.2 * j
				draw_polyline(ellipse_pts(Vector2.ZERO, base_r * kk, ry * kk), Color(0.85, 0.7, 0.4, 0.55), 2.0)
			draw_polyline(ellipse_pts(Vector2.ZERO, base_r, ry), Color("d7ae66"), 4.0)
			set_xf(outer)
			draw_circle(lh, 20.0, SKIN)
			draw_circle(rh, 20.0, SKIN)
			txt("TEBAR! TEBAR!", Vector2(0, 234), 40 + int(8.0 * sin(rt * 9.0)), GOLD, HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
		else:
			lh = Vector2(500, 560)
			rh = Vector2(780, 560)
			draw_arm(sl, lh)
			draw_arm(sr, rh)
			draw_circle(lh, 20.0, SKIN)
			draw_circle(rh, 20.0, SKIN)
			draw_colored_polygon(ellipse_pts(Vector2(640, 596), 205.0, 36.0), Color("e8c27a"))
			draw_polyline(ellipse_pts(Vector2(640, 596), 205.0, 36.0), Color("c08a3a"), 4.0)
			for j in 3:
				var kk2 := 0.3 + 0.22 * j
				draw_polyline(ellipse_pts(Vector2(640, 596), 205.0 * kk2, 36.0 * kk2), Color(0.75, 0.5, 0.2, 0.5), 2.0)
			for j in 9:
				draw_circle(Vector2(640.0 + (hash01(j) - 0.5) * 300.0, 596.0 + (hash01(j + 20) - 0.5) * 36.0), 4.0, Color("c0782a"))
			for j in 5:
				var sph := fposmod(t * 0.9 + j * 0.2, 1.0)
				draw_circle(Vector2(540.0 + j * 50.0 + sin(t * 3.0 + j) * 8.0, 580.0 - sph * 90.0), 6.0 + sph * 10.0, Color(1, 1, 1, (1.0 - sph) * 0.5))
			txt("ROTI CANAI SIAP!", Vector2(0, 234), 52, CREAM, HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
	else:
		# ---- finale: arms up, teh tarik + roti canai on the counter
		var wv := sin(t * 6.0) * 14.0
		var lh2 := Vector2(450, 330 + wv)
		var rh2 := Vector2(830, 330 - wv)
		draw_arm(sl, lh2)
		draw_arm(sr, rh2)
		draw_circle(lh2, 20.0, SKIN)
		draw_circle(rh2, 20.0, SKIN)
		draw_cup(Vector2(260, 524), 0.0, 1.4, 0.75)
		draw_colored_polygon(ellipse_pts(Vector2(1000, 600), 170.0, 30.0), Color("f4f1ea"))
		draw_colored_polygon(ellipse_pts(Vector2(1000, 594), 140.0, 24.0), Color("e8c27a"))
		draw_polyline(ellipse_pts(Vector2(1000, 594), 140.0, 24.0), Color("c08a3a"), 3.0)
		draw_colored_polygon(ellipse_pts(Vector2(1135, 570), 44.0, 22.0), Color("8a3a1a"))
		draw_polyline(ellipse_pts(Vector2(1135, 570), 44.0, 22.0), Color("f4f1ea"), 5.0)
		for j in 8:
			var a := t * 1.5 + float(j) * TAU / 8.0
			draw_colored_polygon(star_pts(Vector2(640.0 + cos(a) * 360.0, 330.0 + sin(a) * 150.0), 10.0 + 4.0 * sin(t * 5.0 + j)), Color(GOLD.r, GOLD.g, GOLD.b, 0.8))
		var fa := clampf((u - 7.3) / 0.5, 0.0, 1.0)
		draw_rect(Rect2(0, 196, SCREEN_W, 92), Color(0.23, 0.09, 0.05, 0.85 * fa))
		txt("LEVEL COMPLETE!", Vector2(0, 252), 64, Color(1, 0.88, 0.4, fa), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)
		txt("Teh tarik dan roti canai, siap! Yummy!", Vector2(0, 280), 22, Color(1, 0.94, 0.8, fa), HORIZONTAL_ALIGNMENT_CENTER, SCREEN_W)


func update_cutscene(dt: float) -> void:
	cut_t += dt
	p_face = 1
	p_vel = Vector2.ZERO
	var stall_x := flag_x * T + 36.0
	p_pos.x = move_toward(p_pos.x, stall_x, 140.0 * dt)
	p_pos.y = move_toward(p_pos.y, float(GROUND_Y * T) - PLAYER_SIZE.y, 900.0 * dt)
	p_on_floor = true
	if cut_t >= CUT_ZOOM + CUT_BODY:
		cut_t = CUT_ZOOM + CUT_BODY
		state = "win"
		win_sel = 0
		finish_run()


# ----------------------------------------------------------------- food ---

const FOOD_INFO := {
	"kuih": {"name": "KUIH LAPIS", "pts": 100}, "satay": {"name": "SATAY", "pts": 150},
	"nasi": {"name": "NASI LEMAK", "pts": 200}, "cendol": {"name": "CENDOL", "pts": 300},
	"pau": {"name": "PAU", "pts": 100}, "strawberry": {"name": "STRAWBERRY", "pts": 150},
	"corn": {"name": "JAGUNG", "pts": 200}, "steamboat": {"name": "STEAMBOAT", "pts": 300},
	"kek": {"name": "KEK LAPIS SARAWAK", "pts": 100}, "kolo": {"name": "KOLO MEE", "pts": 150},
	"laksa_sw": {"name": "LAKSA SARAWAK", "pts": 200}, "pansuh": {"name": "AYAM PANSUH", "pts": 300},
	"latok": {"name": "LATOK", "pts": 100}, "tuaran": {"name": "MEE TUARAN", "pts": 150},
	"hinava": {"name": "HINAVA", "pts": 200}, "tea": {"name": "TEH SABAH", "pts": 300},
	"apom": {"name": "APAM BALIK", "pts": 100}, "ckt": {"name": "CHAR KUEY TEOW", "pts": 150},
	"assam": {"name": "ASSAM LAKSA", "pts": 200}, "kandar": {"name": "NASI KANDAR", "pts": 300},
	"dodol": {"name": "DODOL", "pts": 100}, "rice_ball": {"name": "NASI AYAM", "pts": 150},
	"celup": {"name": "SATAY CELUP", "pts": 200}, "cendol_gm": {"name": "CENDOL GULA MELAKA", "pts": 300},
}


## Common food (tier 0) is cheap, the regional speciality (tier 3) is rare and worth the most.
func food_pick(seed_n: int) -> String:
	var list: Array = th()["foods"]
	return list[0] if int(hash01(seed_n) * 10.0) < 7 else list[1]


## The common regional food is worth 100, the speciality 300.
func food_pts(id: String) -> int:
	return 100 if id == (th()["foods"] as Array)[0] else 300


func assign_foods() -> void:
	coin_kind.clear()
	for c in coins:
		var cp: Vector2 = c
		coin_kind.append(food_pick(int(cp.x) + int(cp.y) * 7))


## Hand-inked item icon (assets/sprites/it_<name>.png); returns false when no picture exists so the vector fallback draws.
func draw_item_icon(name: String, c: Vector2, size: float) -> bool:
	var tex := animal_sprite("it_" + name)
	if tex == null:
		return false
	draw_texture_rect_region(tex, Rect2(c - Vector2(size, size) * 0.5, Vector2(size, size)), Rect2(0, 0, 160, 160))
	return true


func draw_food(c: Vector2, kind: String) -> void:
	if draw_item_icon("cendol_gm" if kind == "cendol" else kind, c, 46.0):
		return
	match kind:
		"kuih":
			# kuih lapis: layered pink and cream steamed cake
			for i in 6:
				draw_rect(Rect2(c + Vector2(-15, -11 + i * 3.6), Vector2(30, 3.6)), Color("e9608f") if i % 2 == 0 else Color("fff0e0"))
			draw_rect(Rect2(c + Vector2(-15, -11), Vector2(30, 22)), INK, false, 2.0)
		"satay":
			# satay: three skewered meat pieces
			draw_line(c + Vector2(-17, 12), c + Vector2(17, -12), Color("d9b87a"), 3.0)
			for i in 3:
				var sp := c + Vector2(-7.0 + i * 8.0, 6.0 - i * 5.6)
				draw_circle(sp, 6.0, Color("a85a2a"))
				draw_circle(sp + Vector2(-1.5, -1.5), 2.5, Color("d98a4a"))
				draw_line(sp + Vector2(-4, 1), sp + Vector2(4, -1), Color("5e3519"), 1.5)
		"nasi":
			# nasi lemak on a banana leaf
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -17), c + Vector2(18, 0), c + Vector2(0, 14), c + Vector2(-18, 0)]), Color("3f9a4a"))
			draw_polyline(PackedVector2Array([c + Vector2(0, -17), c + Vector2(18, 0), c + Vector2(0, 14), c + Vector2(-18, 0), c + Vector2(0, -17)]), Color("23602c"), 2.0)
			draw_circle(c + Vector2(0, -1), 8.0, Color("fffaf0"))
			draw_circle(c + Vector2(-3, -3), 3.0, RED)
			draw_colored_polygon(ellipse_pts(c + Vector2(7, 5), 5.0, 3.5), Color.WHITE)
			draw_circle(c + Vector2(7, 5), 1.8, GOLD)
			draw_circle(c + Vector2(-8, 5), 2.0, Color("9bd68a"))
		"cendol", "cendol_gm":
			# cendol: bowl of coconut milk, green jelly, gula melaka
			draw_colored_polygon(PackedVector2Array([c + Vector2(-15, -3), c + Vector2(15, -3), c + Vector2(10, 12), c + Vector2(-10, 12)]), Color("f4f1ea"))
			draw_colored_polygon(ellipse_pts(c + Vector2(0, -4), 15.0, 6.0), Color("fffaf0"))
			for i in 5:
				draw_line(c + Vector2(-9.0 + i * 4.5, -6), c + Vector2(-7.0 + i * 4.5, -1), Color("4fbf5a"), 2.5)
			draw_circle(c + Vector2(0, -9), 5.0, Color("7a3f1a"))
			draw_circle(c + Vector2(-8, -7), 2.0, Color("a8203a"))
			draw_circle(c + Vector2(8, -7), 2.0, Color("a8203a"))
			draw_polyline(PackedVector2Array([c + Vector2(-15, -3), c + Vector2(-10, 12), c + Vector2(10, 12), c + Vector2(15, -3)]), INK, 2.0)
		"pau":
			draw_circle(c + Vector2(0, 2), 15.0, Color("fffaf0"))
			draw_arc(c + Vector2(0, 2), 15.0, 0, TAU, 20, Color("c9b99a"), 2.0)
			for k in 5:
				var pa := -PI * 0.5 + k * TAU / 5.0
				draw_line(c + Vector2(0, -4), c + Vector2(cos(pa), sin(pa)) * 9.0 + Vector2(0, -2), Color("e3d6b8"), 1.5)
			draw_circle(c + Vector2(0, -4), 2.0, Color("e3d6b8"))
		"strawberry":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-13, -7), c + Vector2(-8, -12), c + Vector2(8, -12), c + Vector2(13, -7), c + Vector2(5, 13), c + Vector2(-5, 13)]), Color("e0303c"))
			draw_polyline(PackedVector2Array([c + Vector2(-13, -7), c + Vector2(-5, 13), c + Vector2(5, 13), c + Vector2(13, -7)]), INK, 2.0)
			for k in 6:
				draw_circle(c + Vector2(-7.0 + (k % 3) * 7.0, -3.0 + (k / 3) * 8.0), 1.2, Color("ffe58a"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -12), c + Vector2(0, -8), c + Vector2(9, -12), c + Vector2(0, -19)]), Color("3f9a3a"))
		"corn":
			draw_colored_polygon(ellipse_pts(c, 8.0, 15.0), Color("f2c53a"))
			for k in 4:
				draw_line(c + Vector2(-8, -9.0 + k * 6.0), c + Vector2(8, -9.0 + k * 6.0), Color("c99a1a"), 1.2)
			draw_line(c + Vector2(0, -15), c + Vector2(0, 15), Color("c99a1a"), 1.2)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-12, 14), c + Vector2(-3, -4), c + Vector2(0, 14)]), Color("5fb04a"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(12, 14), c + Vector2(3, -4), c + Vector2(0, 14)]), Color("4a9a3a"))
		"steamboat":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-16, -2), c + Vector2(16, -2), c + Vector2(12, 13), c + Vector2(-12, 13)]), Color("3a3a44"))
			draw_colored_polygon(ellipse_pts(c + Vector2(0, -2), 16.0, 5.0), Color("c8372d"))
			draw_circle(c + Vector2(-5, -3), 2.0, Color("ffd24a"))
			draw_circle(c + Vector2(5, -2), 2.5, Color("fff0d0"))
			for k in 3:
				draw_arc(c + Vector2(-8.0 + k * 8.0, -12.0 - sin(t * 3.0 + k) * 2.0), 4.0, PI * 0.5, PI * 1.5, 8, Color(1, 1, 1, 0.7), 2.0)
		"kek":
			var cols := [Color("5a3018"), Color("e0903a"), Color("f6e3bd"), Color("c8372d"), Color("5a3018")]
			for k in 5:
				draw_rect(Rect2(c + Vector2(-16, -12 + k * 4.8), Vector2(32, 4.8)), cols[k])
			draw_rect(Rect2(c + Vector2(-16, -12), Vector2(32, 24)), INK, false, 2.0)
		"kolo":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-16, -2), c + Vector2(16, -2), c + Vector2(11, 13), c + Vector2(-11, 13)]), Color("f4f1ea"))
			draw_colored_polygon(ellipse_pts(c + Vector2(0, -3), 15.0, 7.0), Color("e8c87a"))
			for k in 4:
				draw_arc(c + Vector2(-7.0 + k * 4.5, -3), 4.0, 0.3, PI - 0.3, 6, Color("c9a050"), 1.5)
			for k in 2:
				draw_rect(Rect2(c + Vector2(-6.0 + k * 9.0, -8), Vector2(6, 3)), Color("b0302a"))
			draw_polyline(PackedVector2Array([c + Vector2(-16, -2), c + Vector2(-11, 13), c + Vector2(11, 13), c + Vector2(16, -2)]), INK, 2.0)
		"laksa_sw":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-16, -2), c + Vector2(16, -2), c + Vector2(11, 13), c + Vector2(-11, 13)]), Color("f4f1ea"))
			draw_colored_polygon(ellipse_pts(c + Vector2(0, -3), 15.0, 7.0), Color("e8742a"))
			draw_arc(c + Vector2(-3, -4), 6.0, PI, TAU, 8, Color("ff9a8a"), 4.0)
			draw_circle(c + Vector2(7, -4), 3.0, Color("c9e070"))
			draw_polyline(PackedVector2Array([c + Vector2(-16, -2), c + Vector2(-11, 13), c + Vector2(11, 13), c + Vector2(16, -2)]), INK, 2.0)
		"pansuh":
			for k in 2:
				var bx := c.x - 10.0 + k * 14.0
				draw_rect(Rect2(bx, c.y - 14, 9, 28), Color("9ab84a"))
				draw_rect(Rect2(bx, c.y - 14, 9, 28), INK, false, 1.5)
				draw_line(Vector2(bx, c.y - 2), Vector2(bx + 9, c.y - 2), Color("5a7a1a"), 2.0)
				draw_line(Vector2(bx, c.y + 8), Vector2(bx + 9, c.y + 8), Color("5a7a1a"), 2.0)
			draw_arc(c + Vector2(-5, -18), 3.5, PI * 0.5, PI * 1.5, 6, Color(1, 1, 1, 0.7), 2.0)
		"latok":
			draw_line(c + Vector2(0, 14), c + Vector2(0, -6), Color("2f7a3a"), 3.0)
			for k in 12:
				var pa := hash01(k * 7) * TAU
				var pr := hash01(k * 3 + 1) * 11.0
				draw_circle(c + Vector2(cos(pa) * pr, -6.0 + sin(pa) * pr * 0.7), 3.6, Color("5fc86a") if k % 2 == 0 else Color("8fe08a"))
		"tuaran":
			draw_colored_polygon(ellipse_pts(c + Vector2(0, 4), 16.0, 9.0), Color("f4f1ea"))
			for k in 4:
				draw_arc(c + Vector2(0, 2), 4.0 + k * 3.0, 0.2, PI - 0.2, 8, Color("d9a84a"), 2.0)
			draw_circle(c + Vector2(0, -4), 5.5, Color("fffaf0"))
			draw_circle(c + Vector2(0, -4), 2.6, Color("f2b632"))
		"hinava":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-16, -2), c + Vector2(16, -2), c + Vector2(11, 13), c + Vector2(-11, 13)]), Color("c9d8dc"))
			for k in 5:
				draw_rect(Rect2(c + Vector2(-11.0 + k * 5.0, -8.0 + (k % 2) * 3.0), Vector2(5, 5)), Color("fffaf0"))
			draw_circle(c + Vector2(-6, -6), 2.0, Color("d9261c"))
			draw_circle(c + Vector2(7, -3), 2.0, Color("d9261c"))
			draw_circle(c + Vector2(10, -8), 3.4, Color("9bd03a"))
		"tea":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-11, -11), c + Vector2(11, -11), c + Vector2(8, 13), c + Vector2(-8, 13)]), Color("c4782a"))
			draw_colored_polygon(ellipse_pts(c + Vector2(0, -11), 11.0, 4.0), Color("f6e3bd"))
			draw_arc(c + Vector2(12, 0), 6.0, -PI * 0.5, PI * 0.5, 8, INK, 2.0)
			draw_polyline(PackedVector2Array([c + Vector2(-11, -11), c + Vector2(-8, 13), c + Vector2(8, 13), c + Vector2(11, -11)]), INK, 2.0)
		"apom":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-16, 6), c + Vector2(-10, -8), c + Vector2(0, -12), c + Vector2(10, -8), c + Vector2(16, 6)]), Color("e0a84a"))
			draw_line(c + Vector2(-16, 6), c + Vector2(16, 6), Color("8a5a1a"), 2.5)
			for k in 5:
				draw_circle(c + Vector2(-8.0 + k * 4.0, -2.0 - sin(k * 1.4) * 4.0), 1.6, Color("fff0c0"))
		"ckt":
			draw_colored_polygon(ellipse_pts(c + Vector2(0, 5), 17.0, 8.0), Color("f4f1ea"))
			draw_colored_polygon(ellipse_pts(c + Vector2(0, 3), 13.0, 6.0), Color("6a3a1a"))
			for k in 4:
				draw_arc(c + Vector2(-8.0 + k * 5.0, 3), 3.0, 0.3, PI - 0.3, 6, Color("a0642a"), 1.5)
			draw_circle(c + Vector2(6, -2), 4.0, Color("f08a4a"))
			draw_circle(c + Vector2(-6, -1), 2.0, Color("fff0d0"))
		"assam":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-16, -2), c + Vector2(16, -2), c + Vector2(11, 13), c + Vector2(-11, 13)]), Color("f4f1ea"))
			draw_colored_polygon(ellipse_pts(c + Vector2(0, -3), 15.0, 7.0), Color("9a6a5a"))
			draw_rect(Rect2(c + Vector2(2, -8), Vector2(6, 5)), Color("f2c53a"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -3), c + Vector2(-4, -11), c + Vector2(-1, -3)]), Color("4fbf5a"))
			draw_polyline(PackedVector2Array([c + Vector2(-16, -2), c + Vector2(-11, 13), c + Vector2(11, 13), c + Vector2(16, -2)]), INK, 2.0)
		"kandar":
			draw_colored_polygon(ellipse_pts(c + Vector2(0, 5), 17.0, 8.0), Color("f4f1ea"))
			draw_colored_polygon(ellipse_pts(c + Vector2(-4, 2), 9.0, 6.0), Color("fffaf0"))
			draw_colored_polygon(ellipse_pts(c + Vector2(2, 4), 7.0, 4.0), Color("c8502a"))
			draw_colored_polygon(ellipse_pts(c + Vector2(8, 0), 6.0, 4.0), Color("b8782a"))
			draw_circle(c + Vector2(-9, 6), 2.5, Color("4fbf5a"))
		"dodol":
			draw_rect(Rect2(c + Vector2(-15, -9), Vector2(30, 18)), Color("4a2a18"))
			draw_rect(Rect2(c + Vector2(-15, -9), Vector2(30, 5)), Color("6a4228"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-19, -9), c + Vector2(-15, -9), c + Vector2(-15, 9), c + Vector2(-19, 12)]), Color("5fb04a"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(19, -9), c + Vector2(15, -9), c + Vector2(15, 9), c + Vector2(19, 12)]), Color("5fb04a"))
			draw_rect(Rect2(c + Vector2(-15, -9), Vector2(30, 18)), INK, false, 2.0)
		"rice_ball":
			for k in 3:
				draw_circle(c + Vector2(-11.0 + k * 11.0, 5), 6.5, Color("fff3c8"))
				draw_arc(c + Vector2(-11.0 + k * 11.0, 5), 6.5, 0, TAU, 10, Color("d9c48a"), 1.5)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-14, -2), c + Vector2(14, -2), c + Vector2(12, -9), c + Vector2(-12, -9)]), Color("e8c27a"))
			draw_line(c + Vector2(-12, -5), c + Vector2(12, -5), Color("b08a3a"), 1.5)
		"celup":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-15, 0), c + Vector2(15, 0), c + Vector2(11, 14), c + Vector2(-11, 14)]), Color("5a3a28"))
			draw_colored_polygon(ellipse_pts(c + Vector2(0, 0), 15.0, 4.5), Color("a85a2a"))
			for k in 3:
				draw_line(c + Vector2(-8.0 + k * 8.0, 2), c + Vector2(-5.0 + k * 8.0, -17), Color("d9b87a"), 2.0)
				draw_circle(c + Vector2(-5.0 + k * 8.0, -13), 3.0, [Color("e07a8a"), Color("a8c85a"), Color("e8c87a")][k])


## Woven food cover (tudung saji): replaces the "?" on surprise blocks.
func draw_tudung(c: Vector2) -> void:
	var base := c + Vector2(0, 7)
	var pts := PackedVector2Array()
	for i in 17:
		var a := PI + PI * float(i) / 16.0
		pts.append(base + Vector2(cos(a) * 16.0, sin(a) * 16.0))
	draw_colored_polygon(pts, RED)
	for k in 3:
		draw_arc(base, 5.0 + k * 5.0, PI, TAU, 14, Color(1, 0.85, 0.4, 0.9), 1.6)
	draw_line(base, base + Vector2(0, -16), Color(1, 0.85, 0.4, 0.9), 1.6)
	draw_line(base, base + Vector2(-11, -11), Color(1, 0.85, 0.4, 0.9), 1.6)
	draw_line(base, base + Vector2(11, -11), Color(1, 0.85, 0.4, 0.9), 1.6)
	draw_rect(Rect2(base + Vector2(-18, -1), Vector2(36, 5)), WOOD_D)
	draw_circle(base + Vector2(0, -18), 3.5, GOLD)
