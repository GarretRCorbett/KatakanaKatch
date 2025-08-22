extends Area2D

# This Area2D should be placed at the bottom of the playfield to catch falling chars.
func _ready() -> void:
	# Connect to body_entered (falling characters may be bodies)
	if has_signal("body_entered"):
		body_entered.connect(_on_body_entered)
	# Also connect to area_entered in case falling pieces are Area2D
	if has_signal("area_entered"):
		area_entered.connect(_on_area_entered)	

func _get_glyph_from_node(node: Node) -> String:
	if node == null:
		return ""
	if node.has_meta("katakana_char"):
		return str(node.get_meta("katakana_char"))
	if node.has_method("get_meta"):
		return str(node.get_meta("katakana_char", ""))
	return ""

func _on_body_entered(body: Node) -> void:
	var glyph := _get_glyph_from_node(body)
	var sm = get_node_or_null("/root/ScoreManager")
	if sm:
		print("[MissZone] body entered glyph='", glyph, "' ScoreManager target='", sm.current_target_glyph(), "'")
		if glyph == sm.current_target_glyph():
			print("[MissZone] glyph matches current target — calling on_miss_target()")
			sm.on_miss_target()
	# Always free the falling character
	if body and body.has_method("queue_free"):
		body.queue_free()

func _on_area_entered(area: Node) -> void:
	var glyph := _get_glyph_from_node(area)
	var sm = get_node_or_null("/root/ScoreManager")
	if sm:
		print("[MissZone] area entered glyph='", glyph, "' ScoreManager target='", sm.current_target_glyph(), "'")
		if glyph == sm.current_target_glyph():
			print("[MissZone] glyph matches current target — calling on_miss_target()")
			sm.on_miss_target()
	if area and area.has_method("queue_free"):
		area.queue_free()
