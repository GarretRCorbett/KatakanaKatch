extends Node

# Complete katakana with romaji - centralized data
const KATAKANA_DATA = {
	"ア": "a", "イ": "i", "ウ": "u", "エ": "e", "オ": "o",
	"カ": "ka", "キ": "ki", "ク": "ku", "ケ": "ke", "コ": "ko",
	"サ": "sa", "シ": "shi", "ス": "su", "セ": "se", "ソ": "so",
	"タ": "ta", "チ": "chi", "ツ": "tsu", "テ": "te", "ト": "to",
	"ナ": "na", "ニ": "ni", "ヌ": "nu", "ネ": "ne", "ノ": "no",
	"ハ": "ha", "ヒ": "hi", "フ": "fu", "ヘ": "he", "ホ": "ho",
	"マ": "ma", "ミ": "mi", "ム": "mu", "メ": "me", "モ": "mo",
	"ヤ": "ya", "ユ": "yu", "ヨ": "yo",
	"ラ": "ra", "リ": "ri", "ル": "ru", "レ": "re", "ロ": "ro",
	"ワ": "wa", "ヲ": "wo", "ン": "n"
}

# Helper functions
func get_all_katakana() -> Array:
	return KATAKANA_DATA.keys()

func get_romaji(katakana: String) -> String:
	return KATAKANA_DATA.get(katakana, "")

func get_random_katakana() -> String:
	return KATAKANA_DATA.keys().pick_random()

# Get katakana in traditional grid order (5x10 + extras)
func get_katakana_grid() -> Array:
	return [
		["ア", "イ", "ウ", "エ", "オ"],
		["カ", "キ", "ク", "ケ", "コ"],
		["サ", "シ", "ス", "セ", "ソ"],
		["タ", "チ", "ツ", "テ", "ト"],
		["ナ", "ニ", "ヌ", "ネ", "ノ"],
		["ハ", "ヒ", "フ", "ヘ", "ホ"],
		["マ", "ミ", "ム", "メ", "モ"],
		["ヤ", "", "ユ", "", "ヨ"],
		["ラ", "リ", "ル", "レ", "ロ"],
		["ワ", "", "", "", "ヲ"],
		["ン", "", "", "", ""]
	]
	
# Unlock progression - each array represents a "level" of characters to unlock
const UNLOCK_PROGRESSION = [
		["ア", "イ", "ウ", "エ", "オ"], # Level 1 - vowels
		["カ", "キ", "ク", "ケ", "コ"], # Level 2 - ka row
		["サ", "シ", "ス", "セ", "ソ"], # Level 3 - sa row
		["タ", "チ", "ツ", "テ", "ト"], # Level 4 - ta row
		["ナ", "ニ", "ヌ", "ネ", "ノ"], # Level 5 - na row
		["ハ", "ヒ", "フ", "ヘ", "ホ"], # Level 6 - ha row
		["マ", "ミ", "ム", "メ", "モ"], # Level 7 - ma row
		["ヤ", "", "ユ", "", "ヨ"],     # Level 8 - ya row (yōon)
		["ラ", "リ", "ル", "レ", "ロ"], # Level 9 - ra row
		["ワ", "", "", "", "ヲ"],       # Level 10 - wa row
		["ン", "", "", "", ""]          # Level 11 - n
]

# Player progress (loaded from SaveManager)
var unlocked_levels : int = 1

func load_progress() -> void:
	unlocked_levels = SaveManager.save_data.level

func is_character_unlocked(katakana: String) -> bool:
	for level in range(unlocked_levels):
		if level < UNLOCK_PROGRESSION.size():
			if katakana in UNLOCK_PROGRESSION[level]:
				return true
	return false

func get_unlocked_characters() -> Array:
	var unlocked = []
	for level in range(unlocked_levels):
		if level < UNLOCK_PROGRESSION.size():
			unlocked.append_array(UNLOCK_PROGRESSION[level].filter(func(c): return c != ""))
	return unlocked

func unlock_next_level():
	if unlocked_levels < UNLOCK_PROGRESSION.size():
		unlocked_levels += 1
		# Persist progress to SaveManager (if autoloaded). Use /root lookup to avoid undefined global errors.
		var sm = get_node_or_null("/root/SaveManager")
		if sm:
			sm.save_data.level = unlocked_levels
			if sm.has_method("save_game"):
				sm.save_game()
		print("Unlocked next level. Current unlocked_levels=", unlocked_levels)
