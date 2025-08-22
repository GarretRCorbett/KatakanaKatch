extends Sprite2D

var TEX_IDLE  : Texture2D
var TEX_CATCH : Texture2D
var TEX_MISS  : Texture2D

func _ready():
	add_to_group("collector_display") # Registering so ScoreManager autoload can call this
	TEX_IDLE = load("res://assets/collector/collector_saisenbako_idle_256.png")
	TEX_CATCH = load("res://assets/collector/collector_saisenbako_catch_256.png")
	TEX_MISS  = load("res://assets/collector/collector_saisenbako_miss_256.png")


func show_catch():
	texture = TEX_CATCH
	await get_tree().create_timer(0.15).timeout
	texture = TEX_IDLE
	pass

func show_miss():
	texture = TEX_MISS
	await get_tree().create_timer(0.20).timeout
	texture = TEX_IDLE
	pass
