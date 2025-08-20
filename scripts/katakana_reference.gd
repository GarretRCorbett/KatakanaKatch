extends Control

var katakana_font := preload("res://fonts/katakana_font.tres")
var text_font := preload("res://fonts/Comfortaa-VariableFont_wght.ttf")
var popup_open := false  # Flag to prevent multiple popups

# UI References
@onready var title_label: Label
@onready var grid_container: GridContainer

@onready var back_button: Button
@onready var romaji_display: Label

func _ready():
	print("Katakana Reference scene ready")
	_setup_ui()
	_create_katakana_grid()

func _setup_ui():
	# Set background color
	var background = ColorRect.new()
	background.color = ColorManager.PAPER_BEIGE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	move_child(background, 0)
	
	# === LAYOUT MARGINS === 
	# Adjust these margins to change overall spacing (good for different screen sizes)
	var margin_container = MarginContainer.new()
	margin_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin_container.add_theme_constant_override("margin_left", 20)    # Change for horizontal spacing
	margin_container.add_theme_constant_override("margin_right", 20)   # Change for horizontal spacing
	margin_container.add_theme_constant_override("margin_top", 30)     # Change for top spacing
	margin_container.add_theme_constant_override("margin_bottom", 30)  # Change for bottom spacing
	add_child(margin_container)
	
	var main_vbox = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 25)  # Change spacing between main sections
	margin_container.add_child(main_vbox)
	
	# === TITLE SECTION ===
	# Customize title appearance here
	title_label = Label.new()
	title_label.text = "Katakana Reference"  # Change title text here
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_override("font", text_font)
	title_label.add_theme_color_override("font_color", ColorManager.TORII_RED)  # Change title color
	title_label.add_theme_font_size_override("font_size", 48)  # Change title size
	main_vbox.add_child(title_label)
	
	# === KATAKANA GRID SECTION ===
	# Grid container with perfect centering using CenterContainer
	var grid_center_container = CenterContainer.new()
	grid_center_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_center_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(grid_center_container)
	
	# Add ScrollContainer for the grid
	var scroll_container = ScrollContainer.new()
	scroll_container.custom_minimum_size = Vector2(475, 750)  # Adjust size as needed
	scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	grid_center_container.add_child(scroll_container)
	
	# Additional container to ensure perfect horizontal centering
	var grid_h_center = HBoxContainer.new()
	grid_h_center.alignment = BoxContainer.ALIGNMENT_CENTER
	scroll_container.add_child(grid_h_center)
	
	# === GRID CONFIGURATION ===
	# Customize grid layout here
	grid_container = GridContainer.new()
	grid_container.columns = 5  # Change number of columns in katakana grid
	grid_container.add_theme_constant_override("h_separation", 15)  # Horizontal spacing between buttons
	grid_container.add_theme_constant_override("v_separation", 15)  # Vertical spacing between buttons
	grid_container.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid_h_center.add_child(grid_container)
	
	
	# === BACK BUTTON SECTION ===
	# Button container for centering
	var button_container = HBoxContainer.new()
	button_container.alignment = BoxContainer.ALIGNMENT_CENTER
	main_vbox.add_child(button_container)
	
	# Customize back button here
	back_button = Button.new()
	back_button.text = "Back to Main Menu"  # Change button text
	back_button.add_theme_font_override("font", text_font)
	back_button.add_theme_font_size_override("font_size", 24)  # Change button text size
	back_button.add_theme_color_override("font_color", ColorManager.PAPER_BEIGE)  # Change button text color
	back_button.custom_minimum_size = Vector2(300, 50)  # Change button size (width, height)
	back_button.pressed.connect(_on_back_pressed)
	
	# === BACK BUTTON STYLING ===
	# Normal button appearance
	var button_style = StyleBoxFlat.new()
	button_style.bg_color = ColorManager.TORII_RED  # Change button background color
	button_style.corner_radius_top_left = 8     # Change button corner roundness
	button_style.corner_radius_top_right = 8
	button_style.corner_radius_bottom_left = 8
	button_style.corner_radius_bottom_right = 8
	back_button.add_theme_stylebox_override("normal", button_style)
	
	# Button hover appearance
	var button_hover = StyleBoxFlat.new()
	button_hover.bg_color = ColorManager.TORII_LIGHT  # Change button hover color
	button_hover.corner_radius_top_left = 8
	button_hover.corner_radius_top_right = 8
	button_hover.corner_radius_bottom_left = 8
	button_hover.corner_radius_bottom_right = 8
	back_button.add_theme_stylebox_override("hover", button_hover)
	
	button_container.add_child(back_button)

func _create_katakana_grid():
	var grid = KatakanaData.get_katakana_grid()
	
	for row in grid:
		for character in row:
			# === KATAKANA BUTTON CREATION ===
			var char_button = Button.new()
			char_button.custom_minimum_size = Vector2(80, 80)  # Change individual button size
			char_button.add_theme_font_override("font", text_font)
			char_button.add_theme_font_size_override("font_size", 36)  # Change katakana character size
			
			if character == "":
				# Empty cell (invisible placeholder)
				char_button.text = ""
				char_button.disabled = true
				char_button.modulate = Color.TRANSPARENT
			else:
				char_button.text = character
				
				if KatakanaData.is_character_unlocked(character):
					# === UNLOCKED CHARACTER STYLING ===
					char_button.add_theme_color_override("font_color", ColorManager.TEXT_DARK)  # Unlocked text color
					char_button.modulate = Color.WHITE
					
					# Unlocked button background
					var unlocked_style = StyleBoxFlat.new()
					unlocked_style.bg_color = ColorManager.WOOD_LIGHT  # Change unlocked button color
					unlocked_style.corner_radius_top_left = 8      # Change button roundness
					unlocked_style.corner_radius_top_right = 8
					unlocked_style.corner_radius_bottom_left = 8
					unlocked_style.corner_radius_bottom_right = 8
					char_button.add_theme_stylebox_override("normal", unlocked_style)
					
					# Unlocked button hover effect
					var hover_style = StyleBoxFlat.new()
					hover_style.bg_color = ColorManager.ACCENT_GOLD  # Change hover color
					hover_style.corner_radius_top_left = 8
					hover_style.corner_radius_top_right = 8
					hover_style.corner_radius_bottom_left = 8
					hover_style.corner_radius_bottom_right = 8
					char_button.add_theme_stylebox_override("hover", hover_style)
					
					char_button.pressed.connect(_on_character_clicked.bind(character))
				else:
					# === LOCKED CHARACTER STYLING ===
					char_button.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))  # Locked text color
					char_button.modulate = Color(0.7, 0.7, 0.7)  # Overall locked appearance
					char_button.disabled = true
					
					# Locked button background
					var locked_style = StyleBoxFlat.new()
					locked_style.bg_color = Color(0.6, 0.6, 0.6)  # Change locked button color
					locked_style.corner_radius_top_left = 8
					locked_style.corner_radius_top_right = 8
					locked_style.corner_radius_bottom_left = 8
					locked_style.corner_radius_bottom_right = 8
					char_button.add_theme_stylebox_override("normal", locked_style)
			
			grid_container.add_child(char_button)

func _on_character_clicked(character: String):
	# === POPUP PREVENTION ===
	# Prevent multiple popups from opening at once
	if popup_open:
		return
		
	var romaji = KatakanaData.get_romaji(character)
	_show_character_popup(character, romaji)
	print("Character clicked: ", character, " (", romaji, ")")

func _show_character_popup(character: String, romaji: String):
	# === POPUP CREATION ===
	# Set popup flag to prevent multiple popups
	popup_open = true
	
	# Create semi-transparent background overlay
	var popup_overlay = ColorRect.new()
	popup_overlay.color = Color(0, 0, 0, 0.7)  # Change overlay transparency here (last number)
	popup_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup_overlay.name = "PopupOverlay"
	add_child(popup_overlay)
	
	# === POPUP PANEL POSITIONING ===
	# Create popup panel positioned manually for perfect centering
	var popup_panel = Panel.new()
	popup_panel.custom_minimum_size = Vector2(350, 250)  # Change popup size (width, height)
	# Calculate exact center position for 540x960 screen
	var screen_center = Vector2(270, 480)  # Screen center point (540/2, 960/2)
	var panel_center = popup_panel.custom_minimum_size / 2
	popup_panel.position = screen_center - panel_center
	popup_overlay.add_child(popup_panel)
	
	# === POPUP PANEL STYLING ===
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = ColorManager.PAPER_BEIGE  # Change popup background color
	panel_style.corner_radius_top_left = 15      # Change popup corner roundness
	panel_style.corner_radius_top_right = 15
	panel_style.corner_radius_bottom_left = 15
	panel_style.corner_radius_bottom_right = 15
	panel_style.border_width_left = 3            # Change border thickness
	panel_style.border_width_right = 3
	panel_style.border_width_top = 3
	panel_style.border_width_bottom = 3
	panel_style.border_color = ColorManager.TORII_RED  # Change border color
	popup_panel.add_theme_stylebox_override("panel", panel_style)
	
	# === POPUP CONTENT LAYOUT ===
	# Popup content with margins
	var margin_container = MarginContainer.new()
	margin_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin_container.add_theme_constant_override("margin_left", 30)    # Change popup internal margins
	margin_container.add_theme_constant_override("margin_right", 30)
	margin_container.add_theme_constant_override("margin_top", 30)
	margin_container.add_theme_constant_override("margin_bottom", 30)
	popup_panel.add_child(margin_container)
	
	var popup_vbox = VBoxContainer.new()
	popup_vbox.add_theme_constant_override("separation", 20)  # Change spacing between popup elements
	margin_container.add_child(popup_vbox)
	
	# === POPUP CHARACTER DISPLAY ===
	# Large character display
	var char_label = Label.new()
	char_label.text = character
	char_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	char_label.add_theme_font_override("font", text_font)
	char_label.add_theme_color_override("font_color", ColorManager.TORII_RED)  # Change character color in popup
	char_label.add_theme_font_size_override("font_size", 72)  # Change character size in popup
	popup_vbox.add_child(char_label)
	
	# === POPUP ROMAJI DISPLAY ===
	var romaji_label = Label.new()
	romaji_label.text = "Romaji: " + romaji  # Change romaji label format
	romaji_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	romaji_label.add_theme_font_override("font", text_font)  # Add missing font override
	romaji_label.add_theme_color_override("font_color", ColorManager.TEXT_DARK)  # Change romaji color
	romaji_label.add_theme_font_size_override("font_size", 28)  # Change romaji text size
	popup_vbox.add_child(romaji_label)
	
	# === POPUP PRONUNCIATION HINT ===
	var pronunciation_label = Label.new()
	pronunciation_label.text = "Pronunciation: \"" + romaji + "\""  # Change pronunciation format
	pronunciation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pronunciation_label.add_theme_font_override("font", text_font)  # Add missing font override
	pronunciation_label.add_theme_color_override("font_color", ColorManager.WOOD_BROWN)  # Change pronunciation color
	pronunciation_label.add_theme_font_size_override("font_size", 20)  # Change pronunciation text size
	popup_vbox.add_child(pronunciation_label)
	
	# === POPUP CLOSE BUTTON ===
	var close_button = Button.new()
	close_button.text = "Close"  # Change close button text
	close_button.add_theme_font_override("font", text_font)  # Add missing font override
	close_button.add_theme_font_size_override("font_size", 20)  # Change close button text size
	close_button.add_theme_color_override("font_color", ColorManager.PAPER_BEIGE)  # Change close button text color
	close_button.custom_minimum_size = Vector2(120, 40)  # Change close button size
	close_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_button.pressed.connect(_close_popup.bind(popup_overlay))
	
	# === CLOSE BUTTON STYLING ===
	# Normal close button appearance
	var close_style = StyleBoxFlat.new()
	close_style.bg_color = ColorManager.WOOD_BROWN  # Change close button background
	close_style.corner_radius_top_left = 8
	close_style.corner_radius_top_right = 8
	close_style.corner_radius_bottom_left = 8
	close_style.corner_radius_bottom_right = 8
	close_button.add_theme_stylebox_override("normal", close_style)
	
	# Close button hover appearance
	var close_hover = StyleBoxFlat.new()
	close_hover.bg_color = ColorManager.WOOD_DARK  # Change close button hover color
	close_hover.corner_radius_top_left = 8
	close_hover.corner_radius_top_right = 8
	close_hover.corner_radius_bottom_left = 8
	close_hover.corner_radius_bottom_right = 8
	close_button.add_theme_stylebox_override("hover", close_hover)
	
	popup_vbox.add_child(close_button)
	
	# === POPUP INTERACTION ===
	# Allow clicking outside popup to close it
	popup_overlay.gui_input.connect(_on_popup_input.bind(popup_overlay))

func _close_popup(popup_overlay: ColorRect):
	# === POPUP CLEANUP ===
	if is_instance_valid(popup_overlay):
		popup_overlay.queue_free()
		popup_open = false  # Reset popup flag to allow new popups

func _on_popup_input(event: InputEvent, popup_overlay: ColorRect):
	# === CLICK-OUTSIDE-TO-CLOSE FUNCTIONALITY ===
	if event is InputEventMouseButton and event.pressed:
		# Check if click was on the overlay (outside the panel)
		var popup_panel = popup_overlay.get_child(0)
		var global_click_pos = event.global_position
		var panel_rect = popup_panel.get_global_rect()
		
		if not panel_rect.has_point(global_click_pos):
			_close_popup(popup_overlay)

func _on_back_pressed():
	# === SCENE TRANSITION ===
	# Change this path to go to different scenes
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
