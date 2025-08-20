extends Control

@export var katakana_chars := [
	"ア", "イ", "ウ", "エ", "オ",
	"カ", "キ", "ク", "ケ", "コ",
	"サ", "シ", "ス", "セ", "ソ",
	"タ", "チ", "ツ", "テ", "ト",
	"ナ", "ニ", "ヌ", "ネ", "ノ",
	"ハ", "ヒ", "フ", "ヘ", "ホ",
	"マ", "ミ", "ム", "メ", "モ",
	"ヤ", "", "ユ", "", "ヨ",
	"ラ", "リ", "ル", "レ", "ロ",
	"ワ", "", "", "", "ヲ",
	"ン"
]

# Romaji translations
var romaji_map = {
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

var katakana_font := preload("res://fonts/katakana_font.tres")

func _ready():
	# Set background color
	var background = ColorRect.new()
	background.color = Color(0.96, 0.96, 0.86)  # Paper beige
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	move_child(background, 0)  # Put it in the back
	
	# Style the title
	$TitleLabel.text = "Katakana Reference"
	$TitleLabel.add_theme_font_override("font", katakana_font)
	$TitleLabel.add_theme_color_override("font_color", Color(0.82, 0.0, 0.11))  # Torii red
	$TitleLabel.add_theme_font_size_override("font_size", 48)
	
	# Create character grid
	_create_character_grid()
	
	# Style back button
	$BackButton.text = "Back to Game"
	$BackButton.add_theme_color_override("font_color", Color(0.96, 0.96, 0.86))  # Paper beige text
	# Add background color to button (we'll need to create a StyleBox for this)

func _create_character_grid():
	for char in katakana_chars:
		if char == "":
			continue
		
		# Create container for katakana + romaji pair
		var char_container = VBoxContainer.new()
		char_container.custom_minimum_size = Vector2(80, 100)
		
		# Katakana character
		var katakana_label = Label.new()
		katakana_label.text = char
		katakana_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		katakana_label.add_theme_font_override("font", katakana_font)
		katakana_label.add_theme_color_override("font_color", Color(0.17, 0.17, 0.17))  # Dark text
		katakana_label.add_theme_font_size_override("font_size", 48)
		
		# Romaji translation
		var romaji_label = Label.new()
		romaji_label.text = romaji_map.get(char, "")
		romaji_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		romaji_label.add_theme_color_override("font_color", Color(0.55, 0.27, 0.07))  # Wood brown
		romaji_label.add_theme_font_size_override("font_size", 24)
		
		char_container.add_child(katakana_label)
		char_container.add_child(romaji_label)
		$ScrollContainer/VBoxContainer.add_child(char_container)

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/main_game.tscn")
