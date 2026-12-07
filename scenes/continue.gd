extends Button

@onready var continue_play: Button = $"."
@onready var game_over: Panel = $".."

func _ready() -> void:
	continue_play.visible = false



func _on_pressed() -> void:
	game_over.visible = false
