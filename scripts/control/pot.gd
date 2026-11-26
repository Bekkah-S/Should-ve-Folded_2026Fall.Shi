extends Label

@onready var game_status: Node = $"../../GameManager/GameAction/GameStatus"

func _ready() -> void:
	game_status.pot_changed.connect(_on_pot_changed)
	_on_pot_changed(game_status.pot)
	
func _on_pot_changed(new_pot):
	print(new_pot)
	text = "Pot: "+ str(new_pot)
