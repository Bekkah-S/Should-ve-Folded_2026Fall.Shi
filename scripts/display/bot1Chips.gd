extends Label


@onready var bot_1: Node = $"../../GameManager/GameAction/Bot1"

func _process(_delta: float) -> void:
	text = "Total chips: " + str(bot_1.bot_chips)
