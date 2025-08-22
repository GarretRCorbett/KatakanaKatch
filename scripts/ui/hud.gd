extends Node

var lives_label: Label = null

func _ready() -> void:
	# Find LivesLabel in the current scene (keeps script flexible)
	var scene = get_tree().get_current_scene()
	if scene:
		lives_label = scene.get_node_or_null("LivesLabel")

	var sm = get_node_or_null("/root/ScoreManager")
	if sm:
		sm.connect("lives_changed", Callable(self, "_on_lives_changed"))
		# initialize display
		if lives_label:
			lives_label.text = "Lives: %d" % sm.current_lives()

func _on_lives_changed(new_lives: int) -> void:
	if lives_label:
		lives_label.text = "Lives: %d" % new_lives
